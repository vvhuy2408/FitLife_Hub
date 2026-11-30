import { Router } from 'express';
import { ApiError, errorHandler } from '../../utils/api-errors.mjs';
import { fields, id } from '../../utils/huy-validation.mjs';
import { toBanLeError } from './errors.mjs';

// API báo cáo tồn kho CN15 (Quyên). Quản lý chi nhánh xem chi nhánh mình; giám đốc chọn chi nhánh bất kỳ.
// MaNV lấy từ phiên đăng nhập; sp_BaoCaoTonKho kiểm tra lại vai trò và công tác (59803, 59804).
export function createTonKhoRouter({ repository, sessionRepository, authenticate }) {
  if (!repository?.baoCaoTonKho || !sessionRepository?.getSession || typeof authenticate !== 'function')
    throw new TypeError('Cần repository tồn kho, session repository và authenticate.');
  const router = Router();
  router.use(authenticate, async (req, _res, next) => {
    const p = req.principal;
    if (!p) throw new ApiError(401, 'UNAUTHENTICATED', 'Vui lòng xác thực trước khi xem báo cáo.');
    if (!['GiamDoc', 'QuanLy'].includes(p.role))
      throw new ApiError(403, 59803, 'Chỉ quản lý chi nhánh hoặc giám đốc được xem báo cáo tồn kho.');
    id(p.maNV);
    if (p.role === 'QuanLy') id(p.maCN);
    if (!await sessionRepository.getSession(p))
      throw new ApiError(403, 'INVALID_IDENTITY', 'Tài khoản hoặc công tác hiện tại không còn phù hợp.');
    next();
  });

  router.get('/bao-cao', async (req, res) => {
    fields(req.query, ['maCN', 'maDM', 'nguongSapHet']);
    const p = req.principal;
    const maCN = req.query.maCN === undefined || req.query.maCN === '' ? p.maCN : id(req.query.maCN, true);
    if (!Number.isInteger(maCN)) throw new ApiError(400, 'VALIDATION', 'Chọn chi nhánh cần xem tồn kho.');
    if (p.role === 'QuanLy' && maCN !== p.maCN)
      throw new ApiError(403, 59804, 'Quản lý chỉ xem tồn kho của chi nhánh mình đang công tác.');
    const maDM = req.query.maDM === undefined || req.query.maDM === '' ? null : id(req.query.maDM, true);
    let nguongSapHet = null;
    if (req.query.nguongSapHet !== undefined && req.query.nguongSapHet !== '') {
      if (!/^\d{1,6}$/.test(req.query.nguongSapHet))
        throw new ApiError(400, 59801, 'Ngưỡng sắp hết phải là số nguyên không âm.');
      nguongSapHet = Number(req.query.nguongSapHet);
    }
    res.json({ data: await repository.baoCaoTonKho({ maNV: p.maNV, maCN, maDM, nguongSapHet }) });
  });

  router.use((error, _req, _res, next) => next(toBanLeError(error)));
  router.use(errorHandler);
  return router;
}
