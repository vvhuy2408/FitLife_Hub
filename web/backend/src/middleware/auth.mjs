import { createHash, timingSafeEqual } from 'node:crypto';
import { readFile } from 'node:fs/promises';

export const hashToken = token => createHash('sha256').update(token).digest('hex');

export function validateIdentities(identities) {
  if (!Array.isArray(identities) || !identities.length || identities.length > 100) {
    throw new Error('Cần 1–100 danh tính demo do máy chủ cấu hình.');
  }
  const hashes = new Set();
  return identities.map(identity => {
    const idField = { HoiVien: 'maHV', PT: 'maHLV', LeTan: 'maNV', QuanLy: 'maNV', NhanVienBanHang: 'maNV', GiamDoc: 'maNV', ThietBi: 'maThietBi' }[identity.role];
    const id = idField && identity[idField];
    // NhanVienBanHang: thêm cho màn bán lẻ CN11 (Quyên, 27/11/2026).
    const branchScoped = ['LeTan', 'QuanLy', 'NhanVienBanHang'].includes(identity.role);
    if (!idField || !Number.isInteger(id) || id <= 0 || id > 2147483647 ||
        (branchScoped && (!Number.isInteger(identity.maCN) || identity.maCN <= 0 || identity.maCN > 2147483647)) ||
        !/^[a-f0-9]{64}$/i.test(identity.tokenHash) || hashes.has(identity.tokenHash.toLowerCase())) {
      throw new Error('Danh tính demo không hợp lệ hoặc trùng token.');
    }
    hashes.add(identity.tokenHash.toLowerCase());
    return { tokenHash: identity.tokenHash.toLowerCase(), role: identity.role, [idField]: id, ...(branchScoped ? { maCN: identity.maCN } : {}) };
  });
}

export async function readIdentities(path) {
  return validateIdentities(JSON.parse(await readFile(path, 'utf8')));
}

// Chỉ dùng cho bản demo local. Khung chung có thể thay bằng session/JWT đã xác thực.
// Không lấy vai trò/mã chủ thể từ body, query hoặc header do client tự khai.
export function createDemoAuthentication(identities) {
  const allowed = validateIdentities(identities);
  return (req, res, next) => {
    res.set('Cache-Control', 'no-store');
    const authorization = req.get('Authorization') || '';
    const match = /^Bearer ([A-Za-z0-9_-]{32,256})$/.exec(authorization);
    const candidate = Buffer.from(hashToken(match ? match[1] : ''), 'hex');
    let principal;
    for (const identity of allowed) {
      if (timingSafeEqual(candidate, Buffer.from(identity.tokenHash, 'hex')) && match) {
        const { tokenHash: ignored, ...verified } = identity;
        principal = verified;
      }
    }
    if (!principal) {
      return res.status(401).json({ error: { code: 'UNAUTHENTICATED', message: 'Vui lòng xác thực trước khi thao tác.' } });
    }
    req.principal = Object.freeze(principal);
    next();
  };
}
