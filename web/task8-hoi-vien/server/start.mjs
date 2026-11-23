import { readFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { connectDatabase } from './database.mjs';
import { createSqlRepository } from './repository.mjs';
import { createApp } from './app.mjs';
let pool;
try {
  const identities = JSON.parse(await readFile(resolve(process.env.HUY_IDENTITIES_FILE || '.local/identities.json'), 'utf8'));
  const connection = await connectDatabase(); pool = connection.pool;
  const port = Number(process.env.PORT || 3000);
  if (!Number.isInteger(port) || port < 1 || port > 65535) throw new Error('PORT sai.');
  const app = createApp({ identities, repository: createSqlRepository(pool, connection.sql) });
  const server = app.listen(port, '127.0.0.1', () => process.stdout.write(`API Huy: http://127.0.0.1:${port}/api\n`));
  server.on('error', async () => { process.stderr.write('Không mở được cổng API. Kiểm tra PORT.\n'); await pool.close(); process.exitCode = 1; });
  let closing = false;
  const close = async () => { if (closing) return; closing = true; server.close(); await pool.close(); };
  process.once('SIGINT', close); process.once('SIGTERM', close);
} catch {
  await pool?.close(); process.stderr.write('Chưa khởi động được API Huy. Kiểm tra .env, SQL và danh tính demo theo README.\n'); process.exitCode = 1;
}
