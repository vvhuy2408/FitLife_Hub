import { Router, json } from 'express';
import { ApiError, errorHandler } from '../../utils/api-errors.mjs';
import { fields, id } from '../../utils/request-validation.mjs';
import { requireIdentitySession } from '../../middleware/identity-session.mjs';
import { toLoyaltyError } from './errors.mjs';

// API Loyalty của hội viên (Quyên, CN12–CN13). Chỉ vai trò HoiVien; MaHV luôn lấy từ phiên
// đăng nhập, không nhận từ URL/body nên hội viên chỉ xem và đổi điểm của chính mình (BR-REV01, BR-LOY07).
export function createLoyaltyRouter({ repository, sessionRepository, authenticate }) {
  if (!repository || typeof authenticate !== 'function') throw new TypeError('Cần repository và authenticate.');
  const router = Router();
  router.use(json({ limit: '2kb', strict: true }));
  router.use(authenticate, requireIdentitySession(sessionRepository));
  router.use((req, _res, next) => {
    if (req.principal.role !== 'HoiVien')
      throw new ApiError(403, 'FORBIDDEN', 'Chỉ hội viên được xem và đổi điểm Loyalty của mình.');
    next();
  });

  // CN12: tổng quan hạng, điểm, chi tiêu 12 tháng, lịch sử điểm, hóa đơn, lịch sử đổi hạng.
  router.get('/cua-toi', async (req, res) => {
    fields(req.query, ['soDong']);
    let soDong = 50;
    if (req.query.soDong !== undefined) {
      if (typeof req.query.soDong !== 'string' || !/^[1-9]\d{0,2}$/.test(req.query.soDong) || Number(req.query.soDong) > 500)
        throw new ApiError(400, 'VALIDATION', 'Số dòng lịch sử phải từ 1 đến 500.');
      soDong = Number(req.query.soDong);
    }
    res.json({ data: await repository.traCuuLoyalty(req.principal.maHV, soDong) });
  });

  // CN13: ưu đãi đang mở đổi (DuDiem = 1 khi đủ điểm).
  router.get('/uu-dai', async (req, res) => {
    fields(req.query, []);
    res.json({ data: await repository.danhSachUuDai(req.principal.maHV) });
  });

  // Voucher đã đổi, còn hạn, chưa dùng.
  router.get('/voucher', async (req, res) => {
    fields(req.query, []);
    res.json({ data: await repository.voucherDaDoi(req.principal.maHV) });
  });

  router.post('/doi-voucher', async (req, res) => {
    fields(req.query, []);
    fields(req.body, ['maUuDai']);
    res.status(201).json({ data: await repository.doiVoucher(req.principal.maHV, id(req.body.maUuDai)) });
  });

  // Hóa đơn của chính hội viên, phân trang và lọc trong SQL (mặc định 10 hóa đơn/trang).
  router.get('/hoa-don', async (req, res) => {
    const q = req.query;
    fields(q, ['trang', 'soDong', 'kenhBan', 'tuNgay', 'denNgay', 'tuKhoa']);
    const soNguyen = (value, min, max, fallback, message) => {
      if (value === undefined) return fallback;
      if (typeof value !== 'string' || !/^\d{1,6}$/.test(value) || Number(value) < min || Number(value) > max)
        throw new ApiError(400, 'VALIDATION', message);
      return Number(value);
    };
    const ngay = value => {
      if (value === undefined || value === '') return null;
      const parsed = typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value) ? new Date(value + 'T00:00:00Z') : null;
      if (!parsed || !Number.isFinite(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== value)
        throw new ApiError(400, 'VALIDATION', 'Ngày phải hợp lệ, dạng YYYY-MM-DD.');
      return value;
    };
    const kenhBan = q.kenhBan === undefined || q.kenhBan === '' ? null : q.kenhBan;
    if (kenhBan !== null && !['TaiQuay', 'Online'].includes(kenhBan))
      throw new ApiError(400, 'VALIDATION', 'Kênh bán phải là TaiQuay hoặc Online.');
    const tuKhoa = typeof q.tuKhoa === 'string' ? q.tuKhoa.trim() : q.tuKhoa === undefined ? '' : null;
    if (tuKhoa === null || tuKhoa.length > 100) throw new ApiError(400, 'VALIDATION', 'Từ khóa tối đa 100 ký tự.');
    const loc = {
      trang: soNguyen(q.trang, 1, 100000, 1, 'Số trang phải là số nguyên dương.'),
      soDong: soNguyen(q.soDong, 1, 50, 10, 'Số hóa đơn mỗi trang phải từ 1 đến 50.'),
      kenhBan, tuNgay: ngay(q.tuNgay), denNgay: ngay(q.denNgay), tuKhoa: tuKhoa || null,
    };
    if (loc.tuNgay && loc.denNgay && loc.tuNgay > loc.denNgay)
      throw new ApiError(400, 'VALIDATION', 'Từ ngày không được lớn hơn đến ngày.');
    res.json({ data: await repository.traCuuHoaDon(req.principal.maHV, loc) });
  });

  router.use((error, _req, _res, next) => next(toLoyaltyError(error)));
  router.use(errorHandler);
  return router;
}
