// Bán hàng: CSDL GUID riêng cho bộ thử voucher/hóa đơn màn lễ tân.
// Dựng từ Final.sql, cài thủ tục thật theo thứ tự trong huong-dan-task7-hoa-don.md, nạp fixture.sql,
// mở backend chung trên cổng ngẫu nhiên rồi xóa đúng CSDL đó khi đóng. Không đụng CSDL dùng chung.
import assert from 'node:assert/strict';
import { randomBytes, randomUUID, createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { createApp } from '../../src/app.mjs';
import { connectDatabase } from '../../src/db/database.mjs';
import { createBanGoiRepository } from '../../src/modules/ban-goi/repository.mjs';
import { createMemberRepository } from '../../src/modules/hoi-vien/repository.mjs';
import { createSessionRepository } from '../../src/db/session-repository.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';

// Giữ fetch gốc: bộ thử React thay globalThis.fetch để trỏ về server thử.
const nativeFetch = globalThis.fetch;

const SQL_FILES = [
  '04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql',
  '05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql',
  '04-procedure-function/sp-thanh-toan-chung-hoa-don.sql',
  '04-procedure-function/sp-thanh-toan-goi-hoa-don.sql',
  '04-procedure-function/task7-tra-cuu-ban-goi.sql',
  '04-procedure-function/task7-kho-loyalty.sql',
];

export async function createSalesWebFixture() {
  const database = 'FitLife_Sales_Web_' + randomUUID().replaceAll('-', '');
  const env = { ...process.env, MSSQL_DRIVER: process.env.MSSQL_DRIVER || 'msnodesqlv8', MSSQL_SERVER: process.env.MSSQL_SERVER || 'localhost',
    MSSQL_TRUSTED_CONNECTION: process.env.MSSQL_TRUSTED_CONNECTION || 'true', MSSQL_ENCRYPT: 'true', MSSQL_TRUST_SERVER_CERTIFICATE: 'true' };
  const sourceHashes = {};
  let master, connection, server, created = false;
  const close = async () => {
    if (server) { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); server = null; }
    await connection?.pool.close(); connection = null;
    if (created) {
      assert.match(database, /^FitLife_Sales_Web_[a-f0-9]{32}$/);
      await master.pool.request().batch(`ALTER DATABASE [${database}] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [${database}];`);
      created = false;
    }
    await master?.pool.close(); master = null;
  };
  try {
    master = await connectDatabase({ ...env, MSSQL_DATABASE: 'master' });
    await master.pool.request().batch(`CREATE DATABASE [${database}]; ALTER DATABASE [${database}] SET COMPATIBILITY_LEVEL = 160;`);
    created = true;
    connection = await connectDatabase({ ...env, MSSQL_DATABASE: database });
    const query = async (text, inputs = {}) => {
      const request = connection.pool.request();
      for (const [name, value] of Object.entries(inputs)) request.input(name, connection.sql.Int, value);
      return (await request.query(text)).recordset;
    };
    const source = async path => {
      const bytes = await readFile(new URL(path, import.meta.url));
      sourceHashes[path] = createHash('sha256').update(bytes).digest('hex');
      return bytes.toString('utf8');
    };
    const batches = async text => { for (const part of text.split(/^\s*GO\s*\r?$/im)) if (part.trim()) await connection.pool.request().batch(part); };

    const raw = await source('../../../../sql/01-schema/Final.sql');
    const prefix = /^\s*USE\s+master\s*;?\s*GO\s*(?:if\s+DB_ID\('FitLifeHubDB'\)\s+is\s+not\s+null\s+drop\s+database\s+FitLifeHubDB\s*;\s*)?CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*GO\s*USE\s+FitLifeHubDB\s*;?\s*GO\s*/i;
    assert.ok(prefix.test(raw), 'Final.sql phải bắt đầu bằng khối USE/CREATE DATABASE như bản hiện hành');
    const ddl = raw.replace(prefix, '');
    assert.ok(!/\b(?:USE\s|CREATE\s+DATABASE)/i.test(ddl));
    await batches(ddl);
    for (const name of SQL_FILES) await batches(await source('../../../../sql/' + name));
    await batches(await source('./fixture.sql'));
    for (const path of ['./web-fixture.mjs', './web-sql.test.mjs', '../../src/modules/ban-goi/router.mjs', '../../src/modules/ban-goi/repository.mjs',
      '../../src/modules/ban-goi/errors.mjs', '../../../frontend/src/features/ban-goi/BanGoiPage.jsx', '../../../frontend/src/features/ban-goi/api.js', '../../../frontend/src/features/thanh-toan/XacNhanThanhToan.jsx']) await source(path);

    const tokens = { leTanCN1: randomBytes(32).toString('base64url'), leTanCN2: randomBytes(32).toString('base64url') };
    const app = createApp({
      identities: [
        { role: 'LeTan', maNV: 1, maCN: 1, tokenHash: hashToken(tokens.leTanCN1) },
        { role: 'LeTan', maNV: 2, maCN: 2, tokenHash: hashToken(tokens.leTanCN2) },
      ],
      banGoiRepository: createBanGoiRepository(connection.pool, connection.sql),
      memberRepository: createMemberRepository(connection.pool, connection.sql),
      sessionRepository: createSessionRepository(connection.pool, connection.sql),
    });
    server = await new Promise(resolve => { const s = app.listen(0, '127.0.0.1', () => resolve(s)); });
    const version = (await query("SELECT CONVERT(VARCHAR(128), SERVERPROPERTY('ProductVersion')) AS version, compatibility_level AS compatibility FROM sys.databases WHERE name = DB_NAME();"))[0];
    const baseUrl = `http://127.0.0.1:${server.address().port}`;
    return {
      database, tokens, baseUrl, query, close,
      // Gọi API như web: trả { status, body }.
      api: async (path, { token = tokens.leTanCN1, method = 'GET', body } = {}) => {
        const response = await nativeFetch(baseUrl + '/api/ban-goi' + path, { method, headers: {
          Authorization: `Bearer ${token}`, ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}) },
          ...(body !== undefined ? { body: JSON.stringify(body) } : {}) });
        return { status: response.status, body: await response.json() };
      },
      metadata: { createdAtUTC: new Date().toISOString(), server: env.MSSQL_SERVER, ...version, database, sqlFiles: SQL_FILES, sourceHashes,
        scope: 'CSDL GUID riêng từ Final.sql + thủ tục thật + fixture.sql; không dùng seed chung FitLife_Task5_Chung.' },
      // Trạng thái dùng đối soát trước/sau mỗi ca.
      snapshot: async () => ({
        hoaDon: await query('SELECT MaHD, MaHV, MaCN, MaNV, KenhBan, PhuongThucTT, TongTien, GiamGia, ThanhTien, MaDoi FROM dbo.HOA_DON ORDER BY MaHD;'),
        chiTiet: (await query('SELECT COUNT(*) AS n FROM dbo.CHI_TIET_HOA_DON;'))[0].n,
        dangKy: (await query('SELECT COUNT(*) AS n FROM dbo.DANG_KY_GOI;'))[0].n,
        diem: await query('SELECT MaHV, DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY ORDER BY MaHV;'),
        lichSuDiem: (await query('SELECT COUNT(*) AS n FROM dbo.LICH_SU_TICH_DIEM;'))[0].n,
        chiTieu: await query('SELECT MaHV, Nam, Thang, TongChiTieu FROM dbo.CHI_TIEU_THANG_HOI_VIEN ORDER BY MaHV, Nam, Thang;'),
      }),
    };
  } catch (error) { await close(); throw error; }
}
