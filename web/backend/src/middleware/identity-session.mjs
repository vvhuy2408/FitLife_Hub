import { ApiError } from '../utils/api-errors.mjs';
import { id } from '../utils/request-validation.mjs';

// Được dùng sau middleware xác thực chung; không tin mã người gọi từ client.
export function requireIdentitySession(repository) {
  if (!repository?.getSession) throw new TypeError('Cần session repository.');
  return async (req, _res, next) => {
    const p = req.principal;
    if (!p) throw new ApiError(401, 'UNAUTHENTICATED', 'Cần xác thực trước khi sử dụng.');
    if (!['HoiVien', 'LeTan', 'QuanLy', 'NhanVienBanHang', 'ThietBi'].includes(p.role)) throw new ApiError(403, 'FORBIDDEN', 'Vai trò hiện tại không dùng phân hệ này.');
    if (p.role === 'HoiVien') id(p.maHV);
    else if (p.role === 'ThietBi') id(p.maThietBi);
    else { id(p.maNV); id(p.maCN); }
    req.sessionInfo = await repository.getSession(p);
    if (!req.sessionInfo) throw new ApiError(403, 'INVALID_IDENTITY', 'Tài khoản, công tác hoặc thiết bị không còn phù hợp.');
    next();
  };
}
