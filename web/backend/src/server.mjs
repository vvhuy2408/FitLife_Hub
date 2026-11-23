import { resolve } from 'node:path';
import { createApp } from './app.mjs';
import { readIdentities } from './middleware/auth.mjs';
import { connectDatabase } from './db/database.mjs';
import { createSqlPtRepository } from './modules/pt/repository.mjs';

let pool;
try {
  const identities = await readIdentities(resolve(process.env.PT_DEMO_IDENTITIES_FILE || '.local/identities.json'));
  const connection = await connectDatabase();
  pool = connection.pool;
  const app = createApp({ identities, repository: createSqlPtRepository(pool, connection.sql) });
  const port = Number(process.env.PORT || 3000);
  if (!Number.isInteger(port) || port < 1 || port > 65535) throw new Error('PORT không hợp lệ.');
  const server = app.listen(port, '127.0.0.1', () => {
    process.stdout.write(`Backend local: http://127.0.0.1:${port}/api/pt\n`);
  });
  server.on('error', async () => {
    process.stderr.write('Không mở được cổng API PT. Kiểm tra PORT.\n');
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
  process.stderr.write('Chưa khởi động được API PT. Kiểm tra .env, driver, quyền SQL và file danh tính demo theo README.\n');
  process.exitCode = 1;
}
