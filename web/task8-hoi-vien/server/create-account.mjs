import { randomBytes } from 'node:crypto';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { hashToken, validateIdentities } from './auth.mjs';
const [role, rawId, rawBranch] = process.argv.slice(2);
try {
  const token = randomBytes(32).toString('base64url');
  const actor = { role, tokenHash: hashToken(token), ...(role === 'HoiVien' ? { maHV: Number(rawId) }
    : role === 'ThietBi' ? { maThietBi: Number(rawId) } : { maNV: Number(rawId), maCN: Number(rawBranch) }) };
  let identities = [];
  try { identities = JSON.parse(await readFile('.local/identities.json', 'utf8')); } catch(e) { if (e.code !== 'ENOENT') throw e; }
  const checked = validateIdentities([...identities, actor]);
  await mkdir('.local', { recursive: true });
  const path = resolve(`.local/token-${role}-${rawId}-${randomBytes(4).toString('hex')}.txt`);
  await writeFile(path, token + '\n', { flag: 'wx', mode: 0o600 });
  await writeFile('.local/identities.json', JSON.stringify(checked, null, 2) + '\n', { mode: 0o600 });
  process.stdout.write(`Đã cấp token demo. Mở ${path} để lấy token; không đưa file lên Git. Khởi động lại API sau khi cấp.\n`);
} catch { process.stderr.write('Dùng: npm run account -- HoiVien <MaHV> | ThietBi <MaThietBi> | LeTan <MaNV> <MaCN> | QuanLy <MaNV> <MaCN>\n'); process.exitCode = 1; }
