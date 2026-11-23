import express from 'express';
import { ApiError, errorHandler } from './errors.mjs';
import { fields, id, qr, dateRange } from './validation.mjs';
import { createAuthentication } from './auth.mjs';

// Backend chung có thể mount router sau JSON parser, dùng middleware xác thực của Mỹ.
export function createHuyRouter({ repository, authenticate }) {
  if (!repository || typeof authenticate !== 'function') throw new TypeError('Cần repository và authenticate.');
  const router = express.Router();
  // Không chặn API bán gói/PT/báo cáo khi Mỹ mount nhiều router cùng /api.
  const owns = /^\/(?:huy\/session|check-in(?:\/(?:thiet-bi|log))?|hoi-vien\/[^/]+\/(?:dang-ky|check-in|buoi-tap|inbody)|buoi-tap\/[^/]+\/danh-gia)\/?$/;
  router.use((req, _res, next) => next(owns.test(req.path) ? undefined : 'router'));
  router.use(authenticate);
  router.use(async (req, _res, next) => {
    const p = req.principal;
    if (!p || !['HoiVien', 'LeTan', 'QuanLy', 'ThietBi'].includes(p.role)) throw new ApiError(401, 'UNAUTHENTICATED', 'Danh tính không hợp lệ.');
    if (p.role === 'HoiVien') id(p.maHV);
    else if (p.role === 'ThietBi') id(p.maThietBi);
    else { id(p.maNV); id(p.maCN); }
    req.sessionInfo = await repository.getSession(p);
    if (!req.sessionInfo) throw new ApiError(403, 'INVALID_IDENTITY', 'Tài khoản, công tác hoặc thiết bị không còn phù hợp.');
    next();
  });
  const answer = (res, data, status = 200) => res.status(status).json({ data });
  const member = req => {
    if (req.principal.role !== 'HoiVien') throw new ApiError(403, 'FORBIDDEN', 'Lịch sử và đánh giá chỉ dành cho hội viên đang đăng nhập.');
    if (req.params.maHV !== undefined && id(req.params.maHV, true) !== req.principal.maHV)
      throw new ApiError(403, 'FORBIDDEN', 'Bạn chỉ được xem dữ liệu của mình.');
    return req.principal.maHV;
  };
  const gate = async (req, gateId) => {
    if (!['LeTan', 'QuanLy', 'ThietBi'].includes(req.principal.role)) throw new ApiError(403, 'FORBIDDEN', 'Vai trò hiện tại không được vận hành cổng.');
    const gates = await repository.getGates(req.principal);
    if (!gates.some(g => g.MaThietBi === gateId)) throw new ApiError(403, 'GATE_FORBIDDEN', 'Cổng không thuộc phạm vi được cấp.');
  };
  router.get('/huy/session', (req, res) => { fields(req.query, []); answer(res, req.sessionInfo); });
  router.get('/check-in/thiet-bi', async (req, res) => {
    fields(req.query, []);
    if (req.principal.role === 'HoiVien') throw new ApiError(403, 'FORBIDDEN', 'Hội viên không được vận hành cổng.');
    answer(res, await repository.getGates(req.principal));
  });
  router.post('/check-in', async (req, res) => {
    fields(req.query, []); fields(req.body, ['MaQR', 'MaThietBi']);
    const input = { MaQR: qr(req.body.MaQR), MaThietBi: id(req.body.MaThietBi) };
    await gate(req, input.MaThietBi);
    // SP tự commit đúng một log. Không bao transaction hoặc tự retry ở API.
    answer(res, await repository.checkIn(input));
  });
  router.get('/check-in/log', async (req, res) => {
    fields(req.query, ['MaThietBi']);
    const gateId = id(req.query.MaThietBi, true);
    await gate(req, gateId);
    answer(res, await repository.getGateLog(gateId));
  });
  router.get('/hoi-vien/:maHV/dang-ky', async (req, res) => {
    const maHV = member(req); fields(req.query, []);
    answer(res, await repository.getRegistrations(maHV));
  });
  for (const [path, method] of [['check-in', 'getCheckInHistory'], ['buoi-tap', 'getSessions'], ['inbody', 'getInBody']]) {
    router.get(`/hoi-vien/:maHV/${path}`, async (req, res) => {
      const maHV = member(req), range = dateRange(req.query);
      answer(res, await repository[method](maHV, range));
    });
  }
  router.post('/buoi-tap/:maBuoiTap/danh-gia', async (req, res) => {
    const maHV = member(req); fields(req.query, []); fields(req.body, ['soSao', 'nhanXet']);
    const { soSao, nhanXet = null } = req.body;
    if (!Number.isInteger(soSao) || soSao < 1 || soSao > 5 || (nhanXet !== null && (typeof nhanXet !== 'string' || nhanXet.length > 500)))
      throw new ApiError(400, 'VALIDATION', 'Số sao phải từ 1 đến 5; nhận xét tối đa 500 ký tự.');
    answer(res, await repository.rate(maHV, { maBuoiTap: id(req.params.maBuoiTap, true), soSao, nhanXet }), 201);
  });
  router.use(errorHandler);
  return router;
}
export function createApp({ repository, identities, authenticate }) {
  const app = express();
  app.disable('x-powered-by');
  app.use((_req, res, next) => { res.set('Cache-Control', 'no-store'); res.set('X-Content-Type-Options', 'nosniff'); next(); });
  app.use('/api', express.json({ limit: '8kb', strict: true }));
  app.use('/api', createHuyRouter({ repository, authenticate: authenticate || createAuthentication(identities) }));
  app.use((_req, _res, next) => next(new ApiError(404, 'NOT_FOUND', 'Không tìm thấy API.')));
  app.use(errorHandler);
  return app;
}
