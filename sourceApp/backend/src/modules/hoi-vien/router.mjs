import { Router, json } from 'express';
import { ApiError, errorHandler } from '../../utils/api-errors.mjs';
import { fields, id, dateRange } from '../../utils/request-validation.mjs';
import { requireIdentitySession } from '../../middleware/identity-session.mjs';
import { mountRegistrationRoutes } from './registration.mjs';
import { mountLookupRoutes } from './lookup.mjs';
import { mountSpaRoutes } from '../spa/router.mjs';

export function createMemberRouter({ repository, sessionRepository, authenticate }) {
  if (!repository || typeof authenticate !== 'function') throw new TypeError('Cần repository và authenticate.');
  const router = Router();
  // Chỉ nhận route hội viên và danh tính; các module khác đi tiếp tới router tương ứng.
  const owns = /^\/(?:(?:identity|huy)\/session|hoi-vien(?:\/(?:tim-ten|tra-cuu)|\/[^/]+\/(?:dang-ky|check-in|buoi-tap|inbody|the))?|buoi-tap\/[^/]+\/danh-gia|spa(?:\/[^/]+){1,3})\/?$/;
  router.use((req, _res, next) => next(owns.test(req.path) ? undefined : 'router'));
  router.use(json({ limit: '8kb', strict: true }));
  router.use(authenticate, requireIdentitySession(sessionRepository));
  mountRegistrationRoutes(router, repository);
  mountLookupRoutes(router, repository);
  if (repository.spa) mountSpaRoutes(router, repository.spa);
  const member = req => {
    if (req.principal.role !== 'HoiVien') throw new ApiError(403, 'FORBIDDEN', 'Lịch sử và đánh giá chỉ dành cho hội viên đang đăng nhập.');
    if (req.params.maHV !== undefined && id(req.params.maHV, true) !== req.principal.maHV)
      throw new ApiError(403, 'FORBIDDEN', 'Bạn chỉ được xem dữ liệu của mình.');
    return req.principal.maHV;
  };
  // Alias cũ phục vụ các bản frontend đã phát hành.
  router.get(['/identity/session', '/huy/session'], (req, res) => { fields(req.query, []); res.json({ data: req.sessionInfo }); });
  router.get('/hoi-vien/:maHV/dang-ky', async (req, res) => {
    const maHV = member(req); fields(req.query, []);
    res.json({ data: await repository.getRegistrations(maHV) });
  });
  for (const [path, method] of [['check-in', 'getCheckInHistory'], ['buoi-tap', 'getSessions'], ['inbody', 'getInBody']]) {
    router.get(`/hoi-vien/:maHV/${path}`, async (req, res) => {
      const maHV = member(req), range = dateRange(req.query);
      res.json({ data: await repository[method](maHV, range) });
    });
  }
  router.post('/buoi-tap/:maBuoiTap/danh-gia', async (req, res) => {
    const maHV = member(req); fields(req.query, []); fields(req.body, ['soSao', 'nhanXet']);
    const { soSao, nhanXet = null } = req.body;
    if (!Number.isInteger(soSao) || soSao < 1 || soSao > 5 || (nhanXet !== null && (typeof nhanXet !== 'string' || nhanXet.length > 500)))
      throw new ApiError(400, 'VALIDATION', 'Số sao phải từ 1 đến 5; nhận xét tối đa 500 ký tự.');
    res.status(201).json({ data: await repository.rate(maHV, { maBuoiTap: id(req.params.maBuoiTap, true), soSao, nhanXet }) });
  });
  router.use(errorHandler);
  return router;
}
