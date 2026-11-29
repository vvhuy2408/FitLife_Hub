import { Router, json } from 'express';
import { ApiError, errorHandler } from '../../utils/api-errors.mjs';
import { fields, id } from '../../utils/huy-validation.mjs';
import { requireHuySession } from '../../middleware/huy-session.mjs';
import { sqlErrorNumber } from '../ban-goi/errors.mjs';
import { toBanLeError } from './errors.mjs';

const PHUONG_THUC = ['TienMat', 'The', 'VNPay'];

// API bán lẻ sản phẩm tại quầy (Quyên, CN11). Chỉ nhân viên bán hàng (BR-BILL02).
// MaNV/MaCN lấy từ token đã xác thực, không nhận từ form; thủ tục kiểm tra lại công tác.
export function createBanLeRouter({ repository, sessionRepository, authenticate }) {
  if (!repository || typeof authenticate !== 'function') throw new TypeError('Cần repository và authenticate.');
  const router = Router();
  router.use(json({ limit: '16kb', strict: true }));
  router.use(authenticate, requireHuySession(sessionRepository));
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
