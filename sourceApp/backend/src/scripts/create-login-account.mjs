import { randomBytes } from 'node:crypto';
import { resolve } from 'node:path';
import { connectDatabase } from '../db/database.mjs';
import { createSessionRepository } from '../db/session-repository.mjs';
import { hashPassword, normalizeUsername, updateAccounts } from '../modules/auth/accounts.mjs';

async function createAccount(username, kind, id) {
  if (!/^[a-z0-9][a-z0-9._-]{2,63}$/.test(username) || !['HoiVien', 'NhanSu'].includes(kind) ||
      !Number.isInteger(id) || id < 1 || id > 2147483647) {
    throw new Error('Dùng: npm run login-account -- <ten-dang-nhap> <HoiVien|NhanSu> <MaHV|MaNV>');
  }
  const { pool, sql } = await connectDatabase();
  let identity;
  try { identity = await createSessionRepository(pool, sql).getLoginIdentity(kind, id); }
  finally { await pool.close(); }
  if (!identity) throw new Error('Mã không có trong seed đã cấu hình hoặc vai trò hiện tại không hỗ trợ đăng nhập.');

  const file = resolve(process.env.AUTH_ACCOUNTS_FILE || '.local/accounts.json');
  const password = randomBytes(18).toString('base64url');
  const passwordHash = await hashPassword(password);
  await updateAccounts(file, accounts => {
    if (accounts.has(username)) throw new Error('Tên đăng nhập đã được tạo.');
    accounts.set(username, { username, kind, id, passwordHash });
  });
  process.stderr.write(`Đã tạo ${username} (${identity.role}, mã ${id}). Mật khẩu demo được hiển thị một lần.\n`);
  process.stdout.write(password + '\n');
}

const [username, kind, id] = process.argv.slice(2);
try { await createAccount(normalizeUsername(username), kind, Number(id)); }
catch (error) { process.stderr.write(`${error.message}\n`); process.exitCode = 1; }
