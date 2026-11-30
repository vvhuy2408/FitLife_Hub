import { resolve } from 'node:path';
import { createApp } from './app.mjs';
import { readIdentities } from './middleware/auth.mjs';
import { connectDatabase } from './db/database.mjs';
import { createSqlPtRepository } from './modules/pt/repository.mjs';
import { createCheckInRepository } from './modules/check-in/repository.mjs';
import { createMemberRepository } from './modules/hoi-vien/repository.mjs';
import { createBanGoiRepository } from './modules/ban-goi/repository.mjs';
import { createBanLeRepository } from './modules/ban-le/repository.mjs';
import { createBaoCaoRepository } from './modules/bao-cao/repository.mjs';
import { createLoyaltyRepository } from './modules/loyalty/repository.mjs';
import { createSessionRepository } from './db/session-repository.mjs';
import { readAccounts, replacePassword } from './modules/auth/accounts.mjs';

async function readOptional(read, explicitPath, defaultPath) {
  try { return await read(resolve(explicitPath || defaultPath)); }
  catch (error) { if (explicitPath || error.code !== 'ENOENT') throw error; }
}

let pool;
try {
  const identities = await readOptional(readIdentities,
    process.env.DEMO_IDENTITIES_FILE || process.env.PT_DEMO_IDENTITIES_FILE || process.env.HUY_IDENTITIES_FILE,
    '.local/identities.json');
  const accounts = await readOptional(readAccounts, process.env.AUTH_ACCOUNTS_FILE, '.local/accounts.json');
  const accountsFile = resolve(process.env.AUTH_ACCOUNTS_FILE || '.local/accounts.json');
  if (!identities && !accounts) throw new Error('Cần tài khoản đăng nhập hoặc danh tính token demo.');
  const connection = await connectDatabase();
  pool = connection.pool;
  const app = createApp({
    identities,
    browserAuth: accounts && { accounts, origin: process.env.AUTH_ORIGIN,
      ttlMinutes: Number(process.env.AUTH_SESSION_MINUTES ?? 120), secure: process.env.AUTH_SECURE_COOKIE === 'true',
      demoMail: process.env.AUTH_DEMO_MAIL === 'true',
      persistPassword: (previous, updated) => replacePassword(accountsFile, previous, updated),
    },
    ptRepository: createSqlPtRepository(pool, connection.sql),
    checkInRepository: createCheckInRepository(pool, connection.sql),
    memberRepository: createMemberRepository(pool, connection.sql),
    banGoiRepository: createBanGoiRepository(pool, connection.sql),
    banLeRepository: createBanLeRepository(pool, connection.sql),
    baoCaoRepository: createBaoCaoRepository(pool, connection.sql),
    loyaltyRepository: createLoyaltyRepository(pool, connection.sql),
    sessionRepository: createSessionRepository(pool, connection.sql),
  });
  const port = Number(process.env.PORT || 3000);
  if (!Number.isInteger(port) || port < 1 || port > 65535) throw new Error('PORT không hợp lệ.');
  const server = app.listen(port, '127.0.0.1', () => {
    process.stdout.write(`Backend local: http://127.0.0.1:${port}/api (PT, check-in, hội viên, bán gói, bán lẻ, loyalty, báo cáo)\n`);
  });
  server.on('error', async () => {
    process.stderr.write('Không mở được cổng backend. Kiểm tra PORT.\n');
    await pool.close();
    process.exitCode = 1;
  });
  let closing = false;
  const stop = async () => {
    if (closing) return;
    closing = true;
    server.close();
    await pool.close();
  };
  process.once('SIGINT', stop);
  process.once('SIGTERM', stop);
} catch {
  await pool?.close();
  process.stderr.write('Chưa khởi động được backend. Kiểm tra .env, driver, quyền SQL và cấu hình đăng nhập hoặc token demo theo README.\n');
  process.exitCode = 1;
}
