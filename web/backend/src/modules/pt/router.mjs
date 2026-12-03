import { Router } from 'express';
import { ApiError, ptErrorHandler } from './errors.mjs';
import { fields, intId, dateOnly, dateRange, optionalText, inBodyInput, optionalDate, performanceInput, goalInput } from './validation.mjs';

// authenticate phải xác thực credential ở server và gắn principal tin cậy.
// Không lấy role/maHV/maHLV từ body, query hoặc header định danh của client.
export function createPtRouter({ repository, authenticate }) {
  if (!repository || typeof authenticate !== 'function') throw new TypeError('Cần repository và middleware xác thực tin cậy.');
  const router = Router();
  router.use(authenticate);
  router.use((req, _res, next) => {
    const identity = req.principal;
    if (!identity || !['HoiVien', 'PT', 'QuanLy', 'GiamDoc'].includes(identity.role)) return next(new ApiError(401, 'UNAUTHENTICATED', 'Cần đăng nhập để dùng phân hệ PT.'));
    const id = identity.role === 'HoiVien' ? identity.maHV : identity.role === 'PT' ? identity.maHLV : identity.maNV;
    if (!Number.isInteger(id) || id <= 0 || id > 2147483647) return next(new ApiError(401, 'UNAUTHENTICATED', 'Danh tính đăng nhập không hợp lệ.'));
    if (identity.role === 'QuanLy' && (!Number.isInteger(identity.maCN) || identity.maCN <= 0 || identity.maCN > 2147483647))
      return next(new ApiError(401, 'UNAUTHENTICATED', 'Quản lý cần danh tính chi nhánh hợp lệ.'));
    next();
  });
  const role = (...expected) => (req, _res, next) => expected.includes(req.principal.role)
    ? next() : next(new ApiError(403, 'FORBIDDEN', 'Vai trò hiện tại không được thực hiện thao tác này.'));
  const answer = (res, data, status = 200) => res.status(status).json({ data });

  router.get('/session', (req, res) => {
    fields(req.query, []);
    const { role: currentRole, maHV, maHLV, maNV, maCN } = req.principal;
    answer(res, currentRole === 'HoiVien' ? { role: currentRole, maHV }
      : currentRole === 'PT' ? { role: currentRole, maHLV } : { role: currentRole, maNV, maCN: maCN ?? null });
  });
  router.get('/ho-so', role('HoiVien'), async (req, res) => {
    fields(req.query, ['maCN', 'ngayTap']);
    answer(res, await repository.getProfiles({ maCN: intId(req.query.maCN, 'Mã chi nhánh', true), ngayTap: dateOnly(req.query.ngayTap, 'Ngày tập') }));
  });
  router.get('/hieu-suat', role('PT'), async (req, res) => {
    fields(req.query, ['nam', 'thang', 'ngayBaoCao']);
    answer(res, await repository.getPerformance(req.principal.maHLV, performanceInput(req.query)));
  });
  router.get('/hoc-vien', role('PT'), async (req, res) => {
    fields(req.query, ['ngayXem']);
    answer(res, await repository.getStudents(req.principal.maHLV, optionalDate(req.query.ngayXem, 'Ngày xem')));
  });
  router.get('/hieu-suat-chi-nhanh', role('QuanLy', 'GiamDoc'), async (req, res) => {
    fields(req.query, ['maCN', 'nam', 'thang', 'ngayBaoCao']);
    const maCN = intId(req.query.maCN, 'Mã chi nhánh', true);
    if (req.principal.role === 'QuanLy' && maCN !== req.principal.maCN)
      throw new ApiError(403, 'FORBIDDEN', 'Quản lý chỉ được xem hiệu suất PT trong chi nhánh của mình.');
    answer(res, await repository.getBranchPerformance(req.principal.maNV, { maCN, ...performanceInput(req.query) }));
  });
  router.get('/muc-tieu', role('HoiVien'), async (req, res) => {
    fields(req.query, []);
    answer(res, await repository.getGoals(req.principal.maHV));
  });
  router.post('/muc-tieu', role('HoiVien'), async (req, res) => {
    fields(req.query, []);
    answer(res, await repository.saveGoal(req.principal.maHV, { ...goalInput(req.body, true), maMucTieu: null }), 201);
  });
  router.put('/muc-tieu/:maMucTieu', role('HoiVien'), async (req, res) => {
    fields(req.query, []);
    answer(res, await repository.saveGoal(req.principal.maHV, { ...goalInput(req.body), maMucTieu: intId(req.params.maMucTieu, 'Mã mục tiêu', true) }));
  });
  router.put('/buoi-tap/:maBuoiTap/tien-do', role('PT'), async (req, res) => {
    fields(req.query, []); fields(req.body, ['noiDungTap', 'ghiChuTienDo']);
    answer(res, await repository.updateProgress(req.principal.maHLV, {
      maBuoiTap: intId(req.params.maBuoiTap, 'Mã buổi tập', true),
      noiDungTap: optionalText(req.body.noiDungTap, 500, 'Nội dung tập'),
      ghiChuTienDo: optionalText(req.body.ghiChuTienDo, 500, 'Ghi chú tiến độ'),
    }));
  });
  router.get('/dang-ky', role('HoiVien'), async (req, res) => {
    fields(req.query, []);
    answer(res, await repository.getRegistrations(req.principal.maHV));
  });
  router.get('/lich-hen', role('HoiVien'), async (req, res) => {
    fields(req.query, ['tuNgay', 'denNgay']);
    const range = dateRange(req.query.tuNgay, req.query.denNgay);
    answer(res, await repository.getMemberBookings(req.principal.maHV, range));
  });
  router.get('/ca-trong', role('HoiVien'), async (req, res) => {
    fields(req.query, ['maDK', 'ngayTap']);
    const input = { maDK: intId(req.query.maDK, 'Mã đăng ký', true), ngayTap: dateOnly(req.query.ngayTap, 'Ngày tập') };
    answer(res, await repository.getAvailableSlots(req.principal.maHV, input));
  });
  router.post('/lich-hen', role('HoiVien'), async (req, res) => {
    fields(req.query, []);
    fields(req.body, ['maDK', 'maHLV', 'maCN', 'ngayTap', 'maCa']);
    const input = {
      maDK: intId(req.body.maDK, 'Mã đăng ký'), maHLV: intId(req.body.maHLV, 'Mã PT được chọn'),
      maCN: intId(req.body.maCN, 'Mã chi nhánh'), ngayTap: dateOnly(req.body.ngayTap, 'Ngày tập'), maCa: intId(req.body.maCa, 'Mã ca'),
    };
    answer(res, await repository.book(req.principal.maHV, input), 201);
  });
  router.post('/lich-hen/:maLichHen/huy', role('HoiVien'), async (req, res) => {
    fields(req.query, []); fields(req.body ?? {}, []);
    answer(res, await repository.cancel(req.principal.maHV, intId(req.params.maLichHen, 'Mã lịch hẹn', true)));
  });
  router.get('/lich-day', role('PT'), async (req, res) => {
    fields(req.query, ['ngayTap']);
    answer(res, await repository.getTeachingSchedule(req.principal.maHLV, dateOnly(req.query.ngayTap, 'Ngày tập')));
  });
  router.get('/lich-day-gan-nhat', role('PT'), async (req, res) => {
    fields(req.query, ['tuNgay']);
    answer(res, await repository.getNextTeachingDay(req.principal.maHLV, dateOnly(req.query.tuNgay, 'Từ ngày')));
  });
  router.post('/lich-hen/:maLichHen/hoan-thanh', role('PT'), async (req, res) => {
    fields(req.query, []); fields(req.body ?? {}, ['noiDungTap', 'ghiChuTienDo']);
    const body = req.body ?? {};
    answer(res, await repository.complete(req.principal.maHLV, {
      maLichHen: intId(req.params.maLichHen, 'Mã lịch hẹn', true),
      noiDungTap: optionalText(body.noiDungTap, 500, 'Nội dung tập'),
      ghiChuTienDo: optionalText(body.ghiChuTienDo, 500, 'Ghi chú tiến độ'),
    }));
  });
  router.get('/buoi-tap/:maBuoiTap/inbody', role('PT'), async (req, res) => {
    fields(req.query, []);
    answer(res, await repository.getInBody(req.principal.maHLV, intId(req.params.maBuoiTap, 'Mã buổi tập', true)));
  });
  router.post('/buoi-tap/:maBuoiTap/inbody', role('PT'), async (req, res) => {
    fields(req.query, []);
    const input = { ...inBodyInput(req.body), maBuoiTap: intId(req.params.maBuoiTap, 'Mã buổi tập', true), maInBody: null };
    answer(res, await repository.saveInBody(req.principal.maHLV, input), 201);
  });
  router.put('/buoi-tap/:maBuoiTap/inbody/:maInBody', role('PT'), async (req, res) => {
    fields(req.query, []);
    const input = { ...inBodyInput(req.body), maBuoiTap: intId(req.params.maBuoiTap, 'Mã buổi tập', true), maInBody: intId(req.params.maInBody, 'Mã lần đo', true) };
    answer(res, await repository.saveInBody(req.principal.maHLV, input));
  });
  router.use((_req, _res, next) => next(new ApiError(404, 'NOT_FOUND', 'Không tìm thấy API PT.')));
  router.use(ptErrorHandler);
  return router;
}
