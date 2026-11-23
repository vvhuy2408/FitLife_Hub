import { randomBytes } from 'node:crypto';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { resolve, dirname } from 'node:path';
import { hashToken, validateIdentities } from '../middleware/auth.mjs';

// Chạy từ thư mục web/backend. Mã phải lấy từ seed thật; script không tạo hội viên/PT.
const [role, rawId] = process.argv.slice(2);
const id = Number(rawId);
if (!['HoiVien', 'PT'].includes(role) || !Number.isInteger(id) || id <= 0 || id > 2147483647) {
  process.stderr.write('Dùng: npm run account -- HoiVien <MaHV> hoặc npm run account -- PT <MaHLV>\n');
  process.exitCode = 1;
} else {
  const file = resolve('.local/identities.json');
  let identities = [];
  try { identities = JSON.parse(await readFile(file, 'utf8')); }
  catch (error) { if (error.code !== 'ENOENT') throw error; }
  const token = randomBytes(32).toString('base64url');
  const identity = { role, [role === 'HoiVien' ? 'maHV' : 'maHLV']: id, tokenHash: hashToken(token) };
  const checked = validateIdentities([...identities, identity]);
  const tokenFile = resolve(`.local/token-${role}-${id}-${randomBytes(4).toString('hex')}.txt`);
  await mkdir(dirname(file), { recursive: true });
  await writeFile(tokenFile, token + '\n', { flag: 'wx', mode: 0o600 });
  await writeFile(file, JSON.stringify(checked, null, 2) + '\n', { mode: 0o600 });
  process.stdout.write(`Đã tạo danh tính ${role} mã ${id}. Mở file ${tokenFile} để lấy token demo; không đưa file này vào Git.\n`);
}
