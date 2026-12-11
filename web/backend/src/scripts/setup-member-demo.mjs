import { access, mkdir, writeFile, readFile } from 'node:fs/promises';
import { randomBytes, randomUUID } from 'node:crypto';
import { resolve } from 'node:path';
import { connectDatabase } from '../db/database.mjs';
import { hashToken } from '../middleware/auth.mjs';

// Dựng một CSDL demo mới, không nạp/sửa FitLife_Task5_Chung hay CSDL người dùng.
const name = 'FitLife_Member_Demo_' + randomUUID().replaceAll('-', '');
const env = { ...process.env, MSSQL_DRIVER: process.env.MSSQL_DRIVER || 'msnodesqlv8', MSSQL_SERVER: process.env.MSSQL_SERVER || 'localhost',
  MSSQL_TRUSTED_CONNECTION: process.env.MSSQL_TRUSTED_CONNECTION || 'true', MSSQL_ENCRYPT: 'true', MSSQL_TRUST_SERVER_CERTIFICATE: 'true' };
let master, connection, created = false, completed = false;
try {
  if (env.MSSQL_DRIVER !== 'msnodesqlv8' || env.MSSQL_TRUSTED_CONNECTION !== 'true' || env.MSSQL_PASSWORD)
    throw new Error('Dựng demo tự động dùng Windows Authentication; cấu hình SQL login thủ công theo README.');
  try { await access('.env'); throw new Error('Đã có .env. Giữ nguyên cấu hình đó; setup chỉ dành cho thư mục chưa cấu hình.'); }
  catch (e) { if (e.code !== 'ENOENT') throw e; }
  await mkdir('.local', { recursive: true });
  master = await connectDatabase({ ...env, MSSQL_DATABASE: 'master' });
  await master.pool.request().batch(`CREATE DATABASE [${name}]; ALTER DATABASE [${name}] SET COMPATIBILITY_LEVEL=160;`); created = true;
  connection = await connectDatabase({ ...env, MSSQL_DATABASE: name });
  const batches = async text => { for (const part of text.split(/^\s*GO\s*\r?$/im)) if (part.trim()) await connection.pool.request().batch(part); };
  const ddl = await readFile(new URL('../../../../sql/01-schema/Final.sql', import.meta.url), 'utf8');
  const prefix = /^\s*USE\s+master\s*;?\s*GO\s*(?:if\s+DB_ID\('FitLifeHubDB'\)\s+is\s+not\s+null\s+drop\s+database\s+FitLifeHubDB\s*;\s*)?CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*GO\s*USE\s+FitLifeHubDB\s*;?\s*GO\s*/i;
  if (!prefix.test(ddl) || /\b(?:USE\s|CREATE\s+DATABASE)/i.test(ddl.replace(prefix, ''))) throw new Error('Preamble Final.sql đã đổi. Cần kiểm tra trước khi dựng demo.');
  await batches(ddl.replace(prefix, ''));
  for (const path of ['sp-kiem-tra-check-in-hoi-vien.sql','sp-tao-dang-ky-goi-hoi-vien.sql','sp-thanh-toan-chung-hoa-don.sql','sp-thanh-toan-goi-hoa-don.sql','sp-gui-danh-gia-pt.sql','task7-hoi-vien-the.sql','task7-tra-cuu-ban-goi.sql','task7-tra-cuu-hoi-vien.sql','sp-dat-lich-hen-spa.sql','sp-huy-lich-hen-spa.sql'])
    await batches(await readFile(new URL('../../../../sql/04-procedure-function/'+path, import.meta.url), 'utf8'));
  await batches(await readFile(new URL('../../test/member-services/fixture.sql', import.meta.url), 'utf8'));
  await batches("UPDATE dbo.HANG_HOI_VIEN SET TenHang=N'Silver' WHERE TenHang=N'Test' AND ChiTieuTu=0;");
  await batches(await readFile(new URL('../../../../data-gen/danh-muc-dich-vu-spa.sql', import.meta.url), 'utf8'));
  await batches(await readFile(new URL('../../../../sql/05-trigger/trg-giu-phan-cong-lich-spa.sql', import.meta.url), 'utf8'));
  const identities = [];
  for (const actor of [{ role:'LeTan',maNV:1,maCN:1 },{ role:'HoiVien',maHV:1 },{ role:'HoiVien',maHV:2 },{ role:'HoiVien',maHV:3 },{ role:'ThietBi',maThietBi:2 }]) {
    const token = randomBytes(32).toString('base64url');
    identities.push({ ...actor, tokenHash:hashToken(token) });
    await writeFile(`.local/demo-token-${actor.role}-${actor.maNV || actor.maHV || actor.maThietBi}.txt`, token+'\n', { flag:'wx',mode:0o600 });
  }
  await writeFile('.local/identities.json',JSON.stringify(identities,null,2)+'\n',{ flag:'wx',mode:0o600 });
  await writeFile('.local/demo.json',JSON.stringify({ database:name,server:env.MSSQL_SERVER,createdAt:new Date().toISOString() },null,2)+'\n',{flag:'wx'});
  const settings = ['PORT=3000',...Object.entries(env).filter(([key])=>key.startsWith('MSSQL_')&& !['MSSQL_DATABASE','MSSQL_PASSWORD'].includes(key)).map(([key,value])=>`${key}=${value}`),`MSSQL_DATABASE=${name}`,'DEMO_IDENTITIES_FILE=.local/identities.json'];
  await writeFile('.env',settings.join('\n')+'\n',{flag:'wx',mode:0o600});
  completed = true;
  process.stdout.write(`Đã dựng ${name}.\nCấu hình: ${resolve('.env')}\nToken riêng: ${resolve('.local')}\nChạy npm run server; QR TASK8-A bị từ chối, TASK8-B được vào ở cổng A, TASK8-LOCKED bị khóa.\n`);
} catch(e) { process.stderr.write(e.message+'\n');process.exitCode=1; }
finally {
  await connection?.pool.close();
  if(created && !completed) {
    if(!/^FitLife_Member_Demo_[a-f0-9]{32}$/.test(name)) throw new Error('Tên CSDL demo sai.');
    await master.pool.request().batch(`ALTER DATABASE [${name}] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [${name}];`);
  }
  await master?.pool.close();
}
