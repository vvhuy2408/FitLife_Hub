import { Router, json } from 'express';
import { ApiError, errorHandler } from '../../utils/api-errors.mjs';
import { fields, id } from '../../utils/request-validation.mjs';
import { requireIdentitySession } from '../../middleware/identity-session.mjs';
import { sqlErrorNumber, toBanGoiError } from './errors.mjs';

const LOAI_GOI = ['TronGoi', 'GoiPT', 'VeSpaLe'];
const PHUONG_THUC = ['TienMat', 'The', 'VNPay'];

// API bán gói. Lễ tân bán tại quầy; hội viên tự gia hạn Online.
// MaNV/MaCN/MaHV của người gọi lấy từ token đã xác thực, không nhận từ form (BR-BILL02, BR-BILL03).
export function createBanGoiRouter({ repository, sessionRepository, authenticate }) {
  if (!repository || typeof authenticate !== 'function') throw new TypeError('Cần repository và authenticate.');
  const router = Router();
  router.use(json({ limit: '8kb', strict: true }));
  router.use(authenticate, requireIdentitySession(sessionRepository));
  router.use((req, _res, next) => {
    if (!['LeTan', 'HoiVien'].includes(req.principal.role))
      throw new ApiError(403, 'FORBIDDEN', 'Chỉ lễ tân hoặc hội viên được dùng chức năng bán gói.');
    next();
  });
  const leTan = req => {
    if (req.principal.role !== 'LeTan') throw new ApiError(403, 'FORBIDDEN', 'Chức năng này chỉ dành cho lễ tân.');
  };
  // Lễ tân thao tác cho hội viên bất kỳ; hội viên chỉ được dùng mã của chính mình.
  const hoiVienDuocXem = req => {
    const maHV = id(req.params.maHV, true);
    if (req.principal.role === 'HoiVien' && maHV !== req.principal.maHV)
      throw new ApiError(403, 'FORBIDDEN', 'Bạn chỉ được xem dữ liệu của mình.');
    return maHV;
  };
  const optionalId = value => (value === undefined || value === null ? null : id(value));

  router.get('/hoi-vien', async (req, res) => {
    leTan(req); fields(req.query, ['tuKhoa']);
    const tuKhoa = typeof req.query.tuKhoa === 'string' ? req.query.tuKhoa.trim() : '';
    if (tuKhoa.length < 2 || tuKhoa.length > 100)
      throw new ApiError(400, 'VALIDATION', 'Nhập 2–100 ký tự (SĐT, CCCD hoặc họ tên) để tìm hội viên.');
    res.json({ data: await repository.timHoiVien(tuKhoa) });
  });

  router.get('/goi', async (req, res) => {
    fields(req.query, ['loaiGoi']);
    const loaiGoi = req.query.loaiGoi ?? null;
    if (loaiGoi !== null && !LOAI_GOI.includes(loaiGoi))
      throw new ApiError(400, 'VALIDATION', 'Loại gói phải là TronGoi, GoiPT hoặc VeSpaLe.');
    res.json({ data: await repository.danhSachGoi(loaiGoi) });
  });

  router.get('/hoi-vien/:maHV/voucher', async (req, res) => {
    const maHV = hoiVienDuocXem(req); fields(req.query, []);
    res.json({ data: await repository.voucherDungDuoc(maHV) });
  });

  router.get('/hoi-vien/:maHV/gia-han', async (req, res) => {
    const maHV = hoiVienDuocXem(req); fields(req.query, []);
    res.json({ data: await repository.dangKyGiaHan(maHV) });
  });

  // Hóa đơn gần đây của hội viên (SCRUM-90). Lễ tân chỉ thấy hóa đơn chi nhánh mình,
  // cùng phạm vi với GET /hoa-don/:maHD; hội viên thấy hóa đơn của mình ở mọi chi nhánh.
  router.get('/hoi-vien/:maHV/hoa-don', async (req, res) => {
    const maHV = hoiVienDuocXem(req); fields(req.query, ['soDong']);
    let soDong = 10;
    if (req.query.soDong !== undefined) {
      if (typeof req.query.soDong !== 'string' || !/^[1-9]\d?$/.test(req.query.soDong) || Number(req.query.soDong) > 50)
        throw new ApiError(400, 'VALIDATION', 'Số hóa đơn cần xem phải từ 1 đến 50.');
      soDong = Number(req.query.soDong);
    }
    const maCN = req.principal.role === 'LeTan' ? req.principal.maCN : null;
    res.json({ data: await repository.hoaDonCuaHoiVien(maHV, maCN, soDong) });
  });

  router.post('/hoa-don', async (req, res) => {
    const p = req.principal;
    fields(req.query, []);
    fields(req.body, p.role === 'LeTan'
      ? ['maHV', 'phuongThucTT', 'danhSachGoi', 'maDoi', 'maDKGiaHan']
      : ['phuongThucTT', 'danhSachGoi', 'maDoi', 'maDKGiaHan']);
    const { phuongThucTT, danhSachGoi } = req.body;
    if (!PHUONG_THUC.includes(phuongThucTT))
      throw new ApiError(400, 'VALIDATION', 'Phương thức thanh toán phải là TienMat, The hoặc VNPay.');
    if (!Array.isArray(danhSachGoi) || danhSachGoi.length < 1 || danhSachGoi.length > 20)
      throw new ApiError(400, 'VALIDATION', 'Chọn từ 1 đến 20 dòng gói.');
    const dong = danhSachGoi.map(item => {
      fields(item, ['maGoi', 'soLuong']);
      if (!Number.isInteger(item.soLuong) || item.soLuong < 1 || item.soLuong > 100)
        throw new ApiError(400, 'VALIDATION', 'Số lượng mỗi gói phải là số nguyên từ 1 đến 100.');
      return { maGoi: id(item.maGoi), soLuong: item.soLuong };
    });
    const input = p.role === 'LeTan'
      ? { maHV: id(req.body.maHV), kenhBan: 'TaiQuay', maCN: p.maCN, maNV: p.maNV }
      : { maHV: p.maHV, kenhBan: 'Online', maCN: null, maNV: null };
    Object.assign(input, { phuongThucTT, danhSachGoi: dong, maDoi: optionalId(req.body.maDoi), maDKGiaHan: optionalId(req.body.maDKGiaHan) });
    if (input.kenhBan === 'Online' && (input.maDKGiaHan === null || input.phuongThucTT === 'TienMat'))
      throw new ApiError(400, 'VALIDATION', 'Hội viên chỉ tự gia hạn: cần chọn đăng ký cũ và thanh toán bằng Thẻ hoặc VNPay.');

    const ghi = await repository.lapHoaDonGoi(input);
    // Hóa đơn đã commit. Nếu đọc lại lỗi vẫn trả MaHD để lễ tân không lập lại lần hai.
    let hoaDon = null;
    try { hoaDon = await repository.xemHoaDon(ghi.MaHD); } catch { hoaDon = null; }
    res.status(201).json({ data: hoaDon
      ? { ...hoaDon, SoDangKyTao: ghi.SoDangKyTao }
      : { MaHD: ghi.MaHD, SoDangKyTao: ghi.SoDangKyTao, ChiTiet: null, DangKyMoi: null,
          CanhBao: 'Đã lập hóa đơn nhưng chưa tải được chi tiết. Mở lại hóa đơn theo mã, không thanh toán lại.' } });
  });

  router.get('/hoa-don/:maHD', async (req, res) => {
    fields(req.query, []);
    const p = req.principal;
    let hoaDon;
    try { hoaDon = await repository.xemHoaDon(id(req.params.maHD, true)); }
    catch (error) { if (sqlErrorNumber(error) !== 59402) throw error; hoaDon = null; }
    // Cùng một thông báo cho "không tồn tại" và "ngoài phạm vi" để không lộ mã hóa đơn người khác.
    if (!hoaDon || (p.role === 'LeTan' ? hoaDon.MaCN !== p.maCN : hoaDon.MaHV !== p.maHV))
      throw new ApiError(404, 'NOT_FOUND', 'Hóa đơn không tồn tại hoặc ngoài phạm vi được xem.');
    res.json({ data: hoaDon });
  });

  router.use((error, _req, _res, next) => next(toBanGoiError(error)));
  router.use(errorHandler);
  return router;
}
