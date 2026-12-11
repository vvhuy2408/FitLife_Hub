import assert from 'node:assert/strict';
import { randomBytes, randomUUID } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { fileURLToPath } from 'node:url';
import { connectDatabase } from '../../src/db/database.mjs';
import { createMemberRepository } from '../../src/modules/hoi-vien/repository.mjs';
import { createCheckInRepository } from '../../src/modules/check-in/repository.mjs';
import { createBanGoiRepository } from '../../src/modules/ban-goi/repository.mjs';
import { createSessionRepository } from '../../src/db/session-repository.mjs';
import { createApp } from '../../src/app.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';
import { hashPassword } from '../../src/modules/auth/accounts.mjs';
import { prepareSpaFixture } from './spa-fixture-data.mjs';
import { createSqlPtRepository } from '../../src/modules/pt/repository.mjs';
import { prepareRenewalFixture } from './renewal-fixture-data.mjs';
import { prepareReportsFixture } from './reports-fixture-data.mjs';

// Chỉ tạo/xóa CSDL GUID riêng, không đọc .env hay sửa CSDL đang dùng.
export async function registrationFixture({ origin, sharedSeed = false, withSpa = false, withRenewal = false, withReports = false } = {}) {
  const database = 'FitLife_CN01_Test_' + randomUUID().replaceAll('-', '');
  const env = { ...process.env, MSSQL_DRIVER: process.env.MSSQL_DRIVER || 'msnodesqlv8',
    MSSQL_SERVER: process.env.MSSQL_SERVER || 'localhost', MSSQL_TRUSTED_CONNECTION: process.env.MSSQL_TRUSTED_CONNECTION || 'true',
    MSSQL_ENCRYPT: 'true', MSSQL_TRUST_SERVER_CERTIFICATE: 'true' };
  let master, connection, server, created = false;
  const close = async () => {
    if (server) { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); server = null; }
    await connection?.pool.close(); connection = null;
    if (created) {
      assert.match(database, /^FitLife_CN01_Test_[a-f0-9]{32}$/);
      await master.pool.request().batch(`IF DB_ID(N'${database}') IS NOT NULL BEGIN ALTER DATABASE [${database}] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [${database}]; END;`);
      created = false;
    }
    await master?.pool.close(); master = null;
  };
  try {
    master = await connectDatabase({ ...env, MSSQL_DATABASE: 'master' });
    if (sharedSeed) {
      assert.equal(env.MSSQL_TRUSTED_CONNECTION, 'true', 'Shared-seed runner uses Windows Authentication.');
      created = true;
      await promisify(execFile)('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File',
        fileURLToPath(new URL('../../../../scripts/nap-task5-chung.ps1', import.meta.url)),
        '-ServerInstance', env.MSSQL_SERVER, '-TenCsdl', database], { windowsHide: true, timeout: 120000 });
    } else {
      await master.pool.request().batch(`CREATE DATABASE [${database}]; ALTER DATABASE [${database}] SET COMPATIBILITY_LEVEL=160;`); created = true;
    }
    connection = await connectDatabase({ ...env, MSSQL_DATABASE: database });
    const file = path => readFile(new URL(path, import.meta.url), 'utf8');
    const batches = async source => { for (const batch of source.split(/^\s*GO\s*\r?$/im)) if (batch.trim()) await connection.pool.request().batch(batch); };
    if (!sharedSeed) {
      const ddl = await file('../../../../sql/01-schema/Final.sql');
      const prefix = /^\s*USE\s+master\s*;?\s*GO\s*(?:if\s+DB_ID\('FitLifeHubDB'\)\s+is\s+not\s+null\s+drop\s+database\s+FitLifeHubDB\s*;\s*)?CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*GO\s*USE\s+FitLifeHubDB\s*;?\s*GO\s*/i;
      assert.ok(prefix.test(ddl)); const body = ddl.replace(prefix, ''); assert.ok(!/\b(?:USE\s|CREATE\s+DATABASE)/i.test(body)); await batches(body);
    }
    for (const name of ['sp-kiem-tra-check-in-hoi-vien.sql', 'sp-tao-dang-ky-goi-hoi-vien.sql', 'sp-thanh-toan-chung-hoa-don.sql',
      'sp-thanh-toan-goi-hoa-don.sql', 'sp-gui-danh-gia-pt.sql', 'task7-hoi-vien-the.sql', 'task7-tra-cuu-ban-goi.sql'])
      await batches(await file('../../../../sql/04-procedure-function/' + name));
    if (!sharedSeed) {
      await batches(await file('./fixture.sql'));
      await batches("UPDATE dbo.HANG_HOI_VIEN SET TenHang=N'Silver' WHERE MaHang=1;");
    }
    const staffId = sharedSeed ? 49 : 1;
    const query = async text => (await connection.pool.request().query(text)).recordset;
    const gateId = (await query("SELECT TOP(1) MaThietBi FROM dbo.THIET_BI WHERE MaCN=1 AND Loai=N'ThietBiCong' AND TrangThai=N'DangHoatDong' ORDER BY MaThietBi"))[0].MaThietBi;
    const packageId = (await query("SELECT TOP(1) MaGoi FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'TronGoi' AND GiaTien>0 ORDER BY MaGoi"))[0].MaGoi;
    await batches(await file('../../src/modules/hoi-vien/quyen-service-hoi-vien.sql'));
    await batches(await file('../../src/modules/hoi-vien/quyen-service-cn01.sql'));
    const spaData = withSpa ? await prepareSpaFixture({ ...connection, file, batches, staffId }) : null;
    const renewalData = withRenewal ? await prepareRenewalFixture({ ...connection, staffId }) : null;
    let reportsData = null;
    if (withReports) {
      await batches(await file('../../../../sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql'));
      await batches(await file('../../src/modules/check-in/quyen-service-reports.sql'));
      reportsData = await prepareReportsFixture({ ...connection, staffId });
    }
    const memberId = renewalData?.MaHV ?? spaData?.MaHV ?? 1, otherId = renewalData?.OtherHV ?? spaData?.OtherHV ?? 2;
    const tokens = { staff: randomBytes(32).toString('base64url'), member: randomBytes(32).toString('base64url'), other: randomBytes(32).toString('base64url') };
    if (withReports) { tokens.manager = randomBytes(32).toString('base64url'); tokens.manager2 = randomBytes(32).toString('base64url'); }
    const credentials = { username: 'cn01-staff', password: randomBytes(18).toString('base64url'), memberUsername: withRenewal ? 'cn03-member' : 'cn06-member', memberPassword: randomBytes(18).toString('base64url') };
    if (withReports) { credentials.managerUsername = 'cn04-manager'; credentials.managerPassword = randomBytes(18).toString('base64url'); }
    const app = createApp({
      identities: [{ role: 'LeTan', maNV: staffId, maCN: 1, tokenHash: hashToken(tokens.staff) },
        { role: 'HoiVien', maHV: memberId, tokenHash: hashToken(tokens.member) },
        { role: 'HoiVien', maHV: otherId, tokenHash: hashToken(tokens.other) },
        ...(withReports ? [{ role: 'QuanLy', maNV: reportsData.Manager1, maCN: 1, tokenHash: hashToken(tokens.manager) },
          { role: 'QuanLy', maNV: reportsData.Manager2, maCN: 2, tokenHash: hashToken(tokens.manager2) }] : [])],
      ...(origin ? { browserAuth: { origin, accounts: [
        { username: credentials.username, kind: 'NhanSu', id: staffId, passwordHash: await hashPassword(credentials.password) },
        ...(withSpa || withRenewal ? [{ username: credentials.memberUsername, kind: 'HoiVien', id: memberId, passwordHash: await hashPassword(credentials.memberPassword) }] : []),
        ...(withReports ? [{ username: credentials.managerUsername, kind: 'NhanSu', id: reportsData.Manager1, passwordHash: await hashPassword(credentials.managerPassword) }] : [])] } } : {}),
      ...(withSpa || withRenewal ? { ptRepository: createSqlPtRepository(connection.pool, connection.sql) } : {}),
      memberRepository: createMemberRepository(connection.pool, connection.sql),
      checkInRepository: createCheckInRepository(connection.pool, connection.sql),
      banGoiRepository: createBanGoiRepository(connection.pool, connection.sql),
      sessionRepository: createSessionRepository(connection.pool, connection.sql),
    });
    server = app.listen(0, '127.0.0.1'); await new Promise(resolve => server.once('listening', resolve));
    const baseUrl = `http://127.0.0.1:${server.address().port}`;
    const api = async (path, { method = 'GET', body, actor = 'staff' } = {}) => {
      const response = await fetch(baseUrl + '/api' + path, { method, headers: { Authorization: `Bearer ${tokens[actor]}`,
        ...(body ? { 'Content-Type': 'application/json' } : {}) }, ...(body ? { body: JSON.stringify(body) } : {}) });
      return { status: response.status, ...(await response.json()) };
    };
    const version = (await query("SELECT CONVERT(VARCHAR(128),SERVERPROPERTY('ProductVersion')) AS Version,compatibility_level AS Compatibility FROM sys.databases WHERE name=DB_NAME();"))[0];
    return { database, baseUrl, credentials, api, query, close, ...connection, version, sharedSeed, gateId, packageId, spaData, renewalData, reportsData };
  } catch (error) { await close(); throw error; }
}
