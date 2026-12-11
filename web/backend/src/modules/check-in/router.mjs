import { Router } from 'express';
import { ApiError, errorHandler } from '../../utils/api-errors.mjs';
import { fields, id, qr } from '../../utils/request-validation.mjs';
import { requireIdentitySession } from '../../middleware/identity-session.mjs';
import { mountCheckInReportRoutes } from './reports.mjs';

export function createCheckInRouter({ repository, sessionRepository, authenticate }) {
  if (!repository || typeof authenticate !== 'function') throw new TypeError('Cần repository và authenticate.');
  const router = Router();
  router.use(authenticate, requireIdentitySession(sessionRepository));
  mountCheckInReportRoutes(router, repository);
  const gate = async (req, gateId) => {
    if (!['LeTan', 'QuanLy', 'ThietBi'].includes(req.principal.role)) throw new ApiError(403, 'FORBIDDEN', 'Vai trò hiện tại không được vận hành cổng.');
    const gates = await repository.getGates(req.principal);
    if (!gates.some(g => g.MaThietBi === gateId)) throw new ApiError(403, 'GATE_FORBIDDEN', 'Cổng không thuộc phạm vi được cấp.');
  };
  router.get('/thiet-bi', async (req, res) => {
    fields(req.query, []);
    if (req.principal.role === 'HoiVien') throw new ApiError(403, 'FORBIDDEN', 'Hội viên không được vận hành cổng.');
    res.json({ data: await repository.getGates(req.principal) });
  });
  router.post('/', async (req, res) => {
    fields(req.query, []); fields(req.body, ['MaQR', 'MaThietBi']);
    const input = { MaQR: qr(req.body.MaQR), MaThietBi: id(req.body.MaThietBi) };
    await gate(req, input.MaThietBi);
    // SP tự commit đúng một log; API không bao transaction hoặc tự retry.
    res.json({ data: await repository.checkIn(input) });
  });
  router.get('/log', async (req, res) => {
    fields(req.query, ['MaThietBi']);
    const gateId = id(req.query.MaThietBi, true);
    await gate(req, gateId);
    res.json({ data: await repository.getGateLog(gateId) });
  });
  router.use(errorHandler);
  return router;
}
