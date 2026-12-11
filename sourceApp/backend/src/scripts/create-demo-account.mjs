import { randomBytes } from 'node:crypto';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { resolve, dirname } from 'node:path';
import { hashToken, validateIdentities } from '../middleware/auth.mjs';

// Chạy từ thư mục sourceApp/backend. Mã phải lấy từ seed thật; script không tạo hội viên/PT.
const [role, rawId, rawBranch] = process.argv.slice(2);
const id = Number(rawId);
const branchScoped = ['LeTan', 'QuanLy', 'NhanVienBanHang'].includes(role);
const maCN = Number(rawBranch);
if (!['HoiVien', 'PT', 'LeTan', 'QuanLy', 'NhanVienBanHang', 'GiamDoc', 'ThietBi'].includes(role) || !Number.isInteger(id) || id <= 0 || id > 2147483647 ||
    (branchScoped && (!Number.isInteger(maCN) || maCN <= 0 || maCN > 2147483647))) {
  process.stderr.write('Dùng: npm run account -- HoiVien <MaHV> | PT <MaHLV> | LeTan <MaNV> <MaCN> | QuanLy <MaNV> <MaCN> | NhanVienBanHang <MaNV> <MaCN> | GiamDoc <MaNV> | ThietBi <MaThietBi>\n');
  process.exitCode = 1;
} else {
  const file = resolve('.local/identities.json');
  let identities = [];
  try { identities = JSON.parse(await readFile(file, 'utf8')); }
  catch (error) { if (error.code !== 'ENOENT') throw error; }
  const token = randomBytes(32).toString('base64url');
  const idField = { HoiVien: 'maHV', PT: 'maHLV', LeTan: 'maNV', QuanLy: 'maNV', NhanVienBanHang: 'maNV', GiamDoc: 'maNV', ThietBi: 'maThietBi' }[role];
  const identity = { role, [idField]: id, tokenHash: hashToken(token), ...(branchScoped ? { maCN } : {}) };
  const checked = validateIdentities([...identities, identity]);
  const tokenFile = resolve(`.local/token-${role}-${id}-${randomBytes(4).toString('hex')}.txt`);
  await mkdir(dirname(file), { recursive: true });
  await writeFile(tokenFile, token + '\n', { flag: 'wx', mode: 0o600 });
  await writeFile(file, JSON.stringify(checked, null, 2) + '\n', { mode: 0o600 });
  process.stdout.write(`Đã tạo danh tính ${role} mã ${id}. Mở file ${tokenFile} để lấy token demo; không đưa file này vào Git.\n`);
}
