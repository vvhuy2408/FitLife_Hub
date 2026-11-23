import { createHash, timingSafeEqual } from 'node:crypto';
import { ApiError } from './errors.mjs';
import { id } from './validation.mjs';
export const hashToken = token => createHash('sha256').update(token).digest('hex');
export function validateIdentities(items) {
  if (!Array.isArray(items) || !items.length || items.length > 100) throw new Error('Cần 1–100 danh tính demo.');
  const hashes = new Set();
  return items.map(item => {
    if (!/^[a-f0-9]{64}$/.test(item.tokenHash) || hashes.has(item.tokenHash)) throw new Error('Hash token sai hoặc trùng.');
    hashes.add(item.tokenHash);
    if (item.role === 'HoiVien') return { role: item.role, maHV: id(item.maHV), tokenHash: item.tokenHash };
    if (item.role === 'ThietBi') return { role: item.role, maThietBi: id(item.maThietBi), tokenHash: item.tokenHash };
    if (['LeTan', 'QuanLy'].includes(item.role)) return { role: item.role, maNV: id(item.maNV), maCN: id(item.maCN), tokenHash: item.tokenHash };
    throw new Error('Vai trò demo không được hỗ trợ.');
  });
}
export function createAuthentication(items) {
  const identities = validateIdentities(items);
  return (req, _res, next) => {
    const match = /^Bearer ([A-Za-z0-9_-]{32,256})$/.exec(req.get('Authorization') || '');
    const hash = Buffer.from(hashToken(match?.[1] || ''), 'hex');
    let principal;
    for (const item of identities) if (timingSafeEqual(hash, Buffer.from(item.tokenHash, 'hex')) && match) {
      const { tokenHash, ...identity } = item;
      principal = Object.freeze(identity);
    }
    if (!principal) return next(new ApiError(401, 'UNAUTHENTICATED', 'Cần kết nối bằng token đã cấp để sử dụng dữ liệu thật.'));
    req.principal = principal;
    next();
  };
}
