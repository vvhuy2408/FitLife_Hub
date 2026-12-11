import { Router, json } from 'express';
import { ApiError, errorHandler } from '../../utils/api-errors.mjs';
import { fields, id } from '../../utils/request-validation.mjs';
import { requireIdentitySession } from '../../middleware/identity-session.mjs';
import { sqlErrorNumber } from '../ban-goi/errors.mjs';
import { toBanLeError } from './errors.mjs';

const PHUONG_THUC = ['TienMat', 'The', 'VNPay'];
const LOAI_PHIEU = ['Nhap', 'DieuChinh'];

// API bán lẻ sản phẩm tại quầy (Quyên, CN11). Chỉ nhân viên bán hàng (BR-BILL02).
// MaNV/MaCN lấy từ token đã xác thực, không nhận từ form; thủ tục kiểm tra lại công tác.
export function createBanLeRouter({ repository, sessionRepository, authenticate }) {
  if (!repository || typeof authenticate !== 'function') throw new TypeError('Cần repository và authenticate.');
  const router = Router();
  router.use(json({ limit: '16kb', strict: true }));
  router.use(authenticate, requireIdentitySession(sessionRepository));
  router.use((req, _res, next) => {
    if (req.principal.role !== 'NhanVienBanHang')
      throw new ApiError(403, 'FORBIDDEN', 'Chỉ nhân viên bán hàng được dùng chức năng bán lẻ.');
    next();
  });
  const optionalId = value => (value === undefined || value === null ? null : id(value));
  const tuKhoa = (value, min, max) => {
    if (value === undefined || value === '') return null;
    if (typeof value !== 'string' || value.trim().length < min || value.trim().length > max)
      throw new ApiError(400, 'VALIDATION', `Từ khóa cần ${min}–${max} ký tự.`);
    return value.trim();
  };

  router.get('/san-pham', async (req, res) => {
    fields(req.query, ['tuKhoa', 'maDM']);
    const p = req.principal;
    const maDM = req.query.maDM === undefined ? null : id(req.query.maDM, true);
    res.json({ data: await repository.traCuuTonKho(p.maNV, p.maCN, maDM, tuKhoa(req.query.tuKhoa, 1, 100)) });
  });

  router.get('/hoi-vien', async (req, res) => {
    fields(req.query, ['tuKhoa']);
    const q = tuKhoa(req.query.tuKhoa, 2, 100);
    if (!q) throw new ApiError(400, 'VALIDATION', 'Nhập 2–100 ký tự (SĐT, CCCD hoặc họ tên) để tìm hội viên.');
    res.json({ data: await repository.timHoiVien(q) });
  });

  router.get('/hoi-vien/:maHV/voucher', async (req, res) => {
    fields(req.query, []);
    res.json({ data: await repository.voucherDungDuoc(id(req.params.maHV, true)) });
  });

  router.post('/hoa-don', async (req, res) => {
    const p = req.principal;
    fields(req.query, []);
    fields(req.body, ['maHV', 'phuongThucTT', 'danhSachSP', 'maDoi']);
    const { phuongThucTT, danhSachSP } = req.body;
    if (!PHUONG_THUC.includes(phuongThucTT))
      throw new ApiError(400, 'VALIDATION', 'Phương thức thanh toán phải là TienMat, The hoặc VNPay.');
    if (!Array.isArray(danhSachSP) || danhSachSP.length < 1 || danhSachSP.length > 50)
      throw new ApiError(400, 'VALIDATION', 'Chọn từ 1 đến 50 dòng sản phẩm.');
    const dong = danhSachSP.map(item => {
      fields(item, ['maSP', 'soLuong']);
      if (!Number.isInteger(item.soLuong) || item.soLuong < 1 || item.soLuong > 1000)
        throw new ApiError(400, 'VALIDATION', 'Số lượng mỗi sản phẩm phải là số nguyên từ 1 đến 1000.');
      return { maSP: id(item.maSP), soLuong: item.soLuong };
    });
    if (new Set(dong.map(d => d.maSP)).size !== dong.length)
      throw new ApiError(400, 'VALIDATION', 'Mỗi sản phẩm chỉ xuất hiện một lần; hãy tăng số lượng thay vì thêm dòng.');
    const maHV = optionalId(req.body.maHV), maDoi = optionalId(req.body.maDoi);
    if (maDoi !== null && maHV === null)
      throw new ApiError(400, 'VALIDATION', 'Khách vãng lai không được dùng voucher.');

    const ghi = await repository.lapHoaDonBanLe({ maCN: p.maCN, maNV: p.maNV, phuongThucTT, danhSachSP: dong, maHV, maDoi });
    // Hóa đơn đã commit. Nếu đọc lại lỗi vẫn trả MaHD để không lập lại lần hai.
    let hoaDon = null;
    try { hoaDon = await repository.xemHoaDon(ghi.MaHD); } catch { hoaDon = null; }
    res.status(201).json({ data: hoaDon ?? { MaHD: ghi.MaHD, ChiTiet: null, DangKyMoi: null,
      CanhBao: 'Đã lập hóa đơn nhưng chưa tải được chi tiết. Mở lại hóa đơn theo mã, không thanh toán lại.' } });
  });

  // CN17: tra cứu phiếu kho của chi nhánh đang công tác. Mặc định 30 ngày gần nhất (SQL tự đặt).
  router.get('/phieu-kho', async (req, res) => {
    const p = req.principal;
    fields(req.query, ['tuNgay', 'denNgay', 'loaiPhieu', 'maPhieu']);
    const q = req.query;
    const ngay = v => {
      if (v === undefined || v === '') return null;
      const d = typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v) ? new Date(v + 'T00:00:00Z') : null;
      if (!d || !Number.isFinite(d.getTime()) || d.toISOString().slice(0, 10) !== v)
        throw new ApiError(400, 'VALIDATION', 'Ngày phải hợp lệ, dạng YYYY-MM-DD.');
      return v;
    };
    const tuNgay = ngay(q.tuNgay), denNgay = ngay(q.denNgay);
    if (tuNgay && denNgay && (tuNgay > denNgay || (new Date(denNgay) - new Date(tuNgay)) / 86400000 > 365))
      throw new ApiError(400, 59631, 'Khoảng ngày không hợp lệ: từ ngày không được sau đến ngày, tối đa 366 ngày.');
    const loaiPhieu = q.loaiPhieu === undefined || q.loaiPhieu === '' ? null : q.loaiPhieu;
    if (loaiPhieu !== null && !LOAI_PHIEU.includes(loaiPhieu))
      throw new ApiError(400, 59632, 'Loại phiếu phải là Nhập kho hoặc Điều chỉnh.');
    const maPhieu = q.maPhieu === undefined || q.maPhieu === '' ? null : id(q.maPhieu, true);
    res.json({ data: await repository.traCuuPhieuKho({ maNV: p.maNV, maCN: p.maCN, tuNgay, denNgay, loaiPhieu, maPhieu }) });
  });

  // CN17: lập phiếu nhập/điều chỉnh kho. Chi nhánh và người lập lấy từ phiên đăng nhập, không nhận từ form.
  router.post('/phieu-kho', async (req, res) => {
    const p = req.principal;
    fields(req.query, []);
    fields(req.body, ['loaiPhieu', 'lyDo', 'danhSach']);
    const { loaiPhieu, danhSach } = req.body;
    if (!LOAI_PHIEU.includes(loaiPhieu))
      throw new ApiError(400, 59611, 'Loại phiếu phải là Nhập kho hoặc Điều chỉnh.');
    let lyDo = req.body.lyDo;
    if (lyDo !== undefined && lyDo !== null && typeof lyDo !== 'string')
      throw new ApiError(400, 'VALIDATION', 'Lý do phải là chuỗi.');
    lyDo = lyDo?.trim() || null;
    if (lyDo && lyDo.length > 255) throw new ApiError(400, 'VALIDATION', 'Lý do tối đa 255 ký tự.');
    if (loaiPhieu === 'DieuChinh' && !lyDo)
      throw new ApiError(400, 59612, 'Phiếu điều chỉnh bắt buộc ghi lý do.');
    if (!Array.isArray(danhSach) || danhSach.length < 1 || danhSach.length > 50)
      throw new ApiError(400, 59613, 'Phiếu kho cần từ 1 đến 50 dòng sản phẩm.');
    const dong = danhSach.map(item => {
      fields(item, ['maSP', 'soLuong']);
      const sl = item.soLuong;
      if (!Number.isInteger(sl) || Math.abs(sl) > 100000)
        throw new ApiError(400, 'VALIDATION', 'Số lượng phải là số nguyên, tối đa 100.000.');
      if (loaiPhieu === 'Nhap' && sl < 1) throw new ApiError(400, 59615, 'Số lượng nhập kho phải lớn hơn 0.');
      if (loaiPhieu === 'DieuChinh' && sl === 0) throw new ApiError(400, 59616, 'Số lượng điều chỉnh phải khác 0.');
      return { maSP: id(item.maSP), soLuong: sl };
    });
    if (new Set(dong.map(d => d.maSP)).size !== dong.length)
      throw new ApiError(400, 59617, 'Mỗi sản phẩm chỉ xuất hiện một dòng trong một phiếu.');
    const phieu = await repository.lapPhieuKho({ maCN: p.maCN, maNV: p.maNV, loaiPhieu, lyDo, danhSach: dong });
    res.status(201).json({ data: phieu });
  });

  router.get('/hoa-don/:maHD', async (req, res) => {
    fields(req.query, []);
    let hoaDon;
    try { hoaDon = await repository.xemHoaDon(id(req.params.maHD, true)); }
    catch (error) { if (sqlErrorNumber(error) !== 59402) throw error; hoaDon = null; }
    if (!hoaDon || hoaDon.MaCN !== req.principal.maCN)
      throw new ApiError(404, 'NOT_FOUND', 'Hóa đơn không tồn tại hoặc ngoài phạm vi được xem.');
    res.json({ data: hoaDon });
  });

  router.use((error, _req, _res, next) => next(toBanLeError(error)));
  router.use(errorHandler);
  return router;
}
