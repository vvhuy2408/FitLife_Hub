// Chạy qua scripts/test-task8-phan-he-4-chung.ps1; không dùng .env, token hay DB sẵn có.
import assert from 'node:assert/strict';
import { createHash, randomBytes } from 'node:crypto';
import { createServer } from 'node:http';
import { mkdir, mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { dirname, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { execFileSync } from 'node:child_process';
import { chromium } from 'playwright-core';
import { connectDatabase } from '../src/db/database.mjs';
import { createApp } from '../src/app.mjs';
import { hashPassword } from '../src/modules/auth/accounts.mjs';
import { createSessionRepository } from '../src/db/session-repository.mjs';
import { createBaoCaoRepository } from '../src/modules/bao-cao/repository.mjs';

const repo = resolve(dirname(fileURLToPath(import.meta.url)), '../../..');
const frontend = join(repo, 'web/frontend');
const output = resolve(process.env.MY_EVIDENCE_DIR || '');
const database = process.env.MSSQL_DATABASE;
assert.match(database || '', /^FitLife_Task8_My_Chung_[a-f0-9]{32}$/);
assert.ok(output.startsWith(repo + sep), 'Evidence phải nằm trong repository.');

const evidence = {
  status: 'RUNNING',
  createdUTC: new Date().toISOString(),
  timezone: 'Asia/Ho_Chi_Minh',
  commit: execFileSync('git', ['rev-parse', 'HEAD'], { cwd: repo, encoding: 'utf8', windowsHide: true }).trim(),
  server: process.env.MSSQL_SERVER,
  database,
  seed: 'Task 5 chung (scripts/nap-task5-chung.ps1) + 1 buổi PT hoàn thành qua sp_HoanThanhBuoiPT + 1 lịch DaDat tương lai qua sp_DatLichHenPT.',
  authentication: 'Form đăng nhập React, cookie HttpOnly/SameSite Strict; không Bearer; tài khoản hash chỉ trong bộ nhớ lượt chạy.',
  scope: 'Phân hệ 4 (Mỹ): KB5, KB8, KB4 (Điều chuyển + Hoa hồng), CN14, CN16, CN18, CN19, Chính sách hoa hồng và Job 01:00 trong app chung.',
  queries: [],
  cases: [],
  captures: [],
  sourceFiles: [],
  pageErrors: [],
  bearerObserved: false,
};

let pool, sql, apiServer, vite, browser, workTemp;
const originalCwd = process.cwd();
const previousAuthMode = process.env.VITE_AUTH_MODE;
const digest = bytes => createHash('sha256').update(bytes).digest('hex');

await mkdir(output, { recursive: true });
const save = () => writeFile(join(output, 'doi-soat-sql.json'), JSON.stringify(evidence, null, 2) + '\n');

async function query(label, statement, parameters = {}) {
  const request = pool.request();
  for (const [name, value] of Object.entries(parameters)) request.input(name, value);
  const startedUTC = new Date().toISOString();
  const result = await request.query(statement);
  const clock = await pool.request().query('SELECT CONVERT(varchar(33),SYSUTCDATETIME(),126) AS CheckedUTC');
  const entry = {
    id: evidence.queries.length + 1,
    label,
    statement,
    parameters,
    startedUTC,
    checkedUTC: clock.recordset[0].CheckedUTC + 'Z',
    rows: result.recordset || [],
  };
  evidence.queries.push(entry);
  await save();
  return entry.rows;
}

async function note(name, details = {}) {
  evidence.cases.push({ name, status: 'PASS', checkedUTC: new Date().toISOString(), ...details });
  await save();
  console.log('PASS ' + name);
}

async function apiCall(page, path, method = 'GET', body) {
  return page.evaluate(async ({ path, method, body }) => {
    const response = await fetch('/api' + path, {
      method,
      credentials: 'same-origin',
      headers: body === undefined ? {} : { 'Content-Type': 'application/json' },
      ...(body === undefined ? {} : { body: JSON.stringify(body) }),
    });
    return { status: response.status, body: await response.json() };
  }, { path, method, body });
}

let lastCaptureQuery = 0;
async function clearToasts(page) {
  const buttons = page.locator('div.fixed.top-4.right-4.z-50 button');
  while ((await buttons.count()) > 0) {
    await buttons.first().click();
  }
}
async function capture(page, name, { animations = 'disabled' } = {}) {
  const queryIds = evidence.queries.slice(lastCaptureQuery).map(q => q.id);
  assert.ok(queryIds.length > 0, `Ảnh ${name} phải có đối soát SQL trước khi chụp.`);
  await clearToasts(page);
  const file = name + '.png';
  const screenshotStartedUTC = new Date().toISOString();
  await page.screenshot({ path: join(output, file), fullPage: true, animations });
  evidence.captures.push({
    file,
    sha256: digest(await readFile(join(output, file))),
    reconciledQueryIds: queryIds,
    screenshotStartedUTC,
    screenshotCompletedUTC: new Date().toISOString(),
  });
  lastCaptureQuery = evidence.queries.length;
  await save();
}

async function clickAndWaitApi(page, locator, pathPrefix, method = 'GET') {
  await locator.waitFor({ state: 'visible' });
  const pending = page.waitForResponse(
    r => new URL(r.url()).pathname.startsWith('/api' + pathPrefix) && r.request().method() === method
  );
  await locator.click();
  const res = await pending;
  const body = await res.json();
  return { status: res.status(), body };
}

try {
  ({ pool, sql } = await connectDatabase());
  [evidence.sqlServer] = await query(
    'Môi trường SQL Server',
    `SELECT CONVERT(varchar(128),SERVERPROPERTY('ProductVersion')) AS Version,
            CONVERT(varchar(128),SERVERPROPERTY('Edition')) AS Edition,
            compatibility_level AS Compatibility
     FROM sys.databases WHERE name = DB_NAME();`
  );

  const staffRows = await query(
    'Nhân sự thật cho đăng nhập (GiamDoc, QuanLy CN1, LeTan CN1)',
    `SELECT ns.MaNV, ns.HoTen, ns.MaCN_HienTai, cv.TenCV
     FROM dbo.NHAN_SU ns
     JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
     WHERE ns.MaNV IN (1, 3, 49)
     ORDER BY ns.MaNV;`
  );
  assert.equal(staffRows.length, 3);

  const identities = [
    { username: 'task8-my-giamdoc', kind: 'NhanSu', id: 1 },
    { username: 'task8-my-quanly1', kind: 'NhanSu', id: 3 },
    { username: 'task8-my-letan1', kind: 'NhanSu', id: 49 },
  ];
  for (const identity of identities) {
    identity.password = randomBytes(24).toString('base64url');
    identity.passwordHash = await hashPassword(identity.password);
  }

  apiServer = createServer();
  await new Promise((accept, reject) => {
    apiServer.once('error', reject);
    apiServer.listen(0, '127.0.0.1', accept);
  });

  workTemp = await mkdtemp(join(tmpdir(), 'fitlife-task8-my-chung-'));
  process.env.VITE_AUTH_MODE = 'cookie';
  process.chdir(frontend);

  const { createServer: createViteServer } = await import(
    pathToFileURL(join(frontend, 'node_modules/vite/dist/node/index.js'))
  );
  vite = await createViteServer({
    root: frontend,
    configFile: join(frontend, 'vite.config.js'),
    cacheDir: join(workTemp, 'vite-cache'),
    logLevel: 'error',
    server: {
      host: '127.0.0.1',
      port: 0,
      strictPort: false,
      hmr: false,
      proxy: { '/api': { target: `http://127.0.0.1:${apiServer.address().port}`, changeOrigin: true } },
    },
  });
  await vite.listen();
  const origin = `http://127.0.0.1:${vite.httpServer.address().port}`;

  apiServer.on('request', createApp({
    baoCaoRepository: createBaoCaoRepository(pool, sql),
    sessionRepository: createSessionRepository(pool, sql),
    browserAuth: {
      accounts: identities.map(({ password, ...entry }) => entry),
      origin,
      secure: false,
    },
  }));

  const browserPath = process.env.MY_BROWSER_PATH || 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe';
  browser = await chromium.launch({ executablePath: browserPath, headless: true });

  async function loginAs(identity) {
    const context = await browser.newContext({
      viewport: { width: 1440, height: 1120 },
      timezoneId: 'Asia/Ho_Chi_Minh',
      locale: 'vi-VN',
    });
    const page = await context.newPage();
    page.setDefaultTimeout(30000);
    page.on('pageerror', error => evidence.pageErrors.push(error.message));
    page.on('request', request => {
      if (new URL(request.url()).pathname.startsWith('/api') && request.headers().authorization) {
        evidence.bearerObserved = true;
      }
    });
    await context.route('**/*', route =>
      new URL(route.request().url()).hostname === '127.0.0.1' ? route.continue() : route.abort()
    );
    await page.goto(origin, { waitUntil: 'networkidle' });
    await page.getByLabel('Tên đăng nhập').fill(identity.username);
    await page.getByLabel('Mật khẩu', { exact: true }).fill(identity.password);
    const loginResp = await clickAndWaitApi(
      page,
      page.getByRole('button', { name: 'Đăng nhập', exact: true }),
      '/auth/login',
      'POST'
    );
    assert.equal(loginResp.status, 200);
    const cookie = (await context.cookies()).find(c => c.name === 'fitlife_session');
    assert.ok(cookie?.httpOnly && cookie.sameSite === 'Strict' && cookie.path === '/api');
    return page;
  }

  const directorPage = await loginAs(identities[0]);
  const managerPage = await loginAs(identities[1]);
  const receptionistPage = await loginAs(identities[2]);

  await note('Đăng nhập qua form React với cookie HttpOnly cho Giám đốc (1), Quản lý CN1 (3) và Lễ tân (49)');

  // 0. Kiểm thử phân quyền API âm tính (403)
  const letanDeny = await apiCall(receptionistPage, '/bao-cao/lap-day-doanh-thu?MaCN=1');
  assert.equal(letanDeny.status, 403);
  const qlDenyChain = await apiCall(managerPage, '/bao-cao/12-chi-nhanh-6-thang?NgayChot=2026-11-30');
  assert.equal(qlDenyChain.status, 403);
  const qlDenyOtherBranch = await apiCall(managerPage, '/bao-cao/lap-day-doanh-thu?MaCN=2');
  assert.equal(qlDenyOtherBranch.status, 403);
  const qlDenyJob = await apiCall(managerPage, '/bao-cao/tong-hop-kb5', 'POST', { TuNgay: '2026-10-01', DenNgay: '2026-11-30' });
  assert.equal(qlDenyJob.status, 403);
  await note('Kiểm tra rào phân quyền HTTP 403: Lễ tân bị chặn báo cáo; Quản lý CN1 bị chặn toàn chuỗi, CN2 và Job 01:00', {
    letanDeny: letanDeny.status,
    qlDenyChain: qlDenyChain.status,
    qlDenyOtherBranch: qlDenyOtherBranch.status,
    qlDenyJob: qlDenyJob.status,
  });

  // Đảm bảo Giám đốc đang ở tab Báo Cáo & Phân Tích
  await directorPage.getByRole('button', { name: 'Lấp đầy & Doanh thu (KB5)', exact: true }).waitFor();

  // 1. Job 01:00 & Đối soát tổng hợp KB5 (Tab 8)
  await directorPage.getByRole('button', { name: 'Job 01:00 & Đối soát', exact: true }).click();
  const jobInputs = directorPage.locator('input[type="date"]');
  await jobInputs.nth(0).fill('2026-08-01');
  await jobInputs.nth(1).fill('2026-11-30');
  const jobResp = await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: /Kích hoạt làm mới/i }),
    '/bao-cao/tong-hop-kb5',
    'POST'
  );
  assert.equal(jobResp.status, 200);
  assert.equal(jobResp.body.success, true);

  const [reconcileRev] = await query(
    'Đối soát TONG_HOP_DOANH_THU_NGAY vs HOA_DON [2026-08-01..2026-11-30]',
    `WITH Nguon AS (
       SELECT CASE WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN ELSE hd.MaCN END AS MaCN,
              CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap)) AS Ngay,
              SUM(hd.ThanhTien) AS TongDoanhThu, COUNT(hd.MaHD) AS SoHoaDon
       FROM dbo.HOA_DON hd LEFT JOIN dbo.HOI_VIEN hv ON hd.MaHV = hv.MaHV
       WHERE hd.NgayLap >= '2026-07-31 17:00:00' AND hd.NgayLap < '2026-11-30 17:00:00'
       GROUP BY CASE WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN ELSE hd.MaCN END,
                CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap))
     ),
     Dich AS (
       SELECT MaCN, Ngay, TongDoanhThu, SoHoaDon
       FROM dbo.TONG_HOP_DOANH_THU_NGAY WHERE Ngay BETWEEN '2026-08-01' AND '2026-11-30'
     )
     SELECT (SELECT ISNULL(SUM(TongDoanhThu),0) FROM Nguon) AS NguonDoanhThu,
            (SELECT ISNULL(SUM(TongDoanhThu),0) FROM Dich) AS DichDoanhThu,
            (SELECT ISNULL(SUM(SoHoaDon),0) FROM Nguon) AS NguonHoaDon,
            (SELECT ISNULL(SUM(SoHoaDon),0) FROM Dich) AS DichHoaDon;`
  );
  assert.equal(reconcileRev.NguonDoanhThu, reconcileRev.DichDoanhThu);
  assert.equal(reconcileRev.NguonHoaDon, reconcileRev.DichHoaDon);

  const [reconcileCheckin] = await query(
    'Đối soát TONG_HOP_CHECKIN_GIO vs LICH_SU_CHECKIN [2026-08-01..2026-11-30]',
    `SELECT
       (SELECT COUNT(*) FROM dbo.LICH_SU_CHECKIN WHERE GioVao >= '2026-07-31 17:00:00' AND GioVao < '2026-11-30 17:00:00') AS NguonLuot,
       (SELECT ISNULL(SUM(SoLuotCheckIn),0) FROM dbo.TONG_HOP_CHECKIN_GIO WHERE Ngay BETWEEN '2026-08-01' AND '2026-11-30') AS DichLuot;`
  );
  assert.equal(reconcileCheckin.NguonLuot, reconcileCheckin.DichLuot);
  await directorPage.getByText(/Đồng bộ dữ liệu bảng tổng hợp KB5 thành công/i).first().waitFor();
  await capture(directorPage, '01-job-01h-tong-hop-kb5');
  await note('Job 01:00 tổng hợp KB5 khớp 100% dữ liệu nguồn (Delta doanh thu = 0, Delta check-in = 0)', {
    reconcileRev,
    reconcileCheckin,
    apiData: jobResp.body.data,
  });

  // 2. KB5: Lấp đầy & Doanh thu (Tab 0)
  await directorPage.getByRole('button', { name: 'Lấp đầy & Doanh thu (KB5)', exact: true }).click();
  const kb5Dates = directorPage.locator('input[type="date"]');
  await kb5Dates.nth(0).fill('2026-08-01');
  await kb5Dates.nth(1).fill('2026-11-30');
  const kb5Resp = await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: 'Xem báo cáo', exact: true }),
    '/bao-cao/lap-day-doanh-thu',
    'GET'
  );
  assert.equal(kb5Resp.status, 200);
  assert.equal(kb5Resp.body.success, true);

  const [sqlKb5] = await query(
    'Đối soát KB5 CN1 [2026-08-01..2026-11-30]',
    `SELECT ISNULL(SUM(SoHoaDon),0) AS TongSoHoaDon, ISNULL(SUM(TongDoanhThu),0) AS TongDoanhThu
     FROM dbo.TONG_HOP_DOANH_THU_NGAY
     WHERE MaCN = 1 AND Ngay BETWEEN '2026-08-01' AND '2026-11-30';`
  );
  const uiKb5Invoices = kb5Resp.body.doanhThu.reduce((s, r) => s + Number(r.TongSoHoaDon), 0);
  const uiKb5Revenue = kb5Resp.body.doanhThu.reduce((s, r) => s + Number(r.TongDoanhThu), 0);
  assert.equal(uiKb5Invoices, sqlKb5.TongSoHoaDon);
  assert.equal(uiKb5Revenue, Number(sqlKb5.TongDoanhThu));
  await directorPage.getByText('Chỉ số Doanh thu').waitFor();
  await capture(directorPage, '02-kb5-lap-day-doanh-thu');
  await note('KB5 Lấp đầy & Doanh thu CN1 khớp SQL tổng hợp', { sqlKb5, uiKb5Invoices, uiKb5Revenue, kpiDoanhThu: kb5Resp.body.kpiDoanhThu });

  // 3. KB8: So sánh 12 Chi nhánh 6 tháng (Tab 1)
  await directorPage.getByRole('button', { name: 'So sánh 12 Chi nhánh (KB8)', exact: true }).click();
  await directorPage.locator('input[type="date"]').nth(0).fill('2026-11-30');
  const kb8Resp = await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: 'So sánh 12 CN', exact: true }),
    '/bao-cao/12-chi-nhanh-6-thang',
    'GET'
  );
  assert.equal(kb8Resp.status, 200);
  assert.equal(kb8Resp.body.chiNhanh.length, 12);

  const sqlKb8 = await query(
    'Đối soát KB8 doanh thu 12 CN kỳ 6 tháng chốt 2026-11-30',
    `SELECT cn.MaCN, cn.TenCN, COUNT(hd.MaHD) AS SoHoaDon, ISNULL(SUM(hd.ThanhTien), 0) AS TongDoanhThu
     FROM dbo.CHI_NHANH cn
     LEFT JOIN (
       SELECT hd.MaHD, hd.ThanhTien,
              CASE WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN ELSE hd.MaCN END AS MaCN_GhiNhan
       FROM dbo.HOA_DON hd LEFT JOIN dbo.HOI_VIEN hv ON hd.MaHV = hv.MaHV
       WHERE hd.NgayLap >= '2026-05-31 17:00:00' AND hd.NgayLap <= '2026-11-30 16:59:59'
     ) hd ON hd.MaCN_GhiNhan = cn.MaCN
     GROUP BY cn.MaCN, cn.TenCN
     ORDER BY TongDoanhThu DESC, cn.MaCN ASC;`
  );
  const sumUiKb8 = kb8Resp.body.chiNhanh.reduce((s, r) => s + Number(r.TongDoanhThu), 0);
  const sumSqlKb8 = sqlKb8.reduce((s, r) => s + Number(r.TongDoanhThu), 0);
  assert.equal(sumUiKb8, sumSqlKb8);
  await directorPage.getByText('Doanh thu 12 Chi nhánh').waitFor();
  await capture(directorPage, '03-kb8-so-sanh-12-chi-nhanh');
  await note('KB8 So sánh 12 chi nhánh 6 tháng khớp tổng doanh thu toàn chuỗi từ HOA_DON', {
    sumUiKb8,
    sumSqlKb8,
    topBranch: kb8Resp.body.chiNhanh[0],
  });

  // 4. KB4: Điều chuyển & Hoa hồng (Tab 2)
  await directorPage.getByRole('button', { name: 'Điều chuyển & Hoa hồng (KB4)', exact: true }).click();
  // 4a. Test xung đột lịch PT RB-REL-03 (54007) với MaNV = 36 (đang có lịch DaDat 2026-12-05 tại CN1)
  await directorPage.getByPlaceholder('Ví dụ: 77704').fill('36');
  await directorPage.locator('div:has(> label:text-is("Chi nhánh tiếp nhận mới")) select').selectOption('2');
  await directorPage.locator('div:has(> label:text-is("Ngày bắt đầu")) input[type="date"]').fill('2026-12-03');
  const dcConflict = await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: 'Thực hiện điều chuyển', exact: true }),
    '/nhan-su/dieu-chuyen',
    'POST'
  );
  assert.equal(dcConflict.status, 400);
  assert.equal(dcConflict.body.code, '54007');
  await directorPage.getByText('Xung đột lịch PT (RB-REL-03)').first().waitFor();
  const [pt36AfterDeny] = await query('Kiểm tra MaNV 36 vẫn ở CN1 sau lỗi 54007', 'SELECT MaNV, MaCN_HienTai FROM dbo.NHAN_SU WHERE MaNV = 36;');
  assert.equal(pt36AfterDeny.MaCN_HienTai, 1);
  await directorPage.getByRole('button', { name: 'Đóng', exact: true }).click();

  // 4b. Điều chuyển hợp lệ MaNV = 19 (CN2 -> CN3 ngày 2026-12-03)
  await directorPage.getByPlaceholder('Ví dụ: 77704').fill('19');
  await directorPage.locator('div:has(> label:text-is("Chi nhánh tiếp nhận mới")) select').selectOption('3');
  await directorPage.locator('div:has(> label:text-is("Ngày bắt đầu")) input[type="date"]').fill('2026-12-03');
  const dcOk = await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: 'Thực hiện điều chuyển', exact: true }),
    '/nhan-su/dieu-chuyen',
    'POST'
  );
  assert.equal(dcOk.status, 200);
  assert.equal(dcOk.body.success, true);

  const [pt19After] = await query(
    'Đối soát NHAN_SU và LICH_SU_DIEU_CHUYEN sau điều chuyển MaNV 19',
    `SELECT ns.MaNV, ns.MaCN_HienTai,
            (SELECT COUNT(*) FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = 19 AND NgayKetThuc IS NULL AND MaCN = 3) AS BanGhiMoCN3,
            (SELECT COUNT(*) FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = 19 AND NgayKetThuc = '2026-12-02' AND MaCN = 2) AS BanGhiDongCN2
     FROM dbo.NHAN_SU ns WHERE ns.MaNV = 19;`
  );
  assert.equal(pt19After.MaCN_HienTai, 3);
  assert.equal(pt19After.BanGhiMoCN3, 1);
  assert.equal(pt19After.BanGhiDongCN2, 1);
  await directorPage.getByText('Thành công:').first().waitFor();

  // 4c. Xem hoa hồng tháng 11/2026
  await directorPage.locator('div:has(> label:text-is("Tháng")) input').fill('11');
  await directorPage.locator('div:has(> label:text-is("Năm")) input').fill('2026');
  const hhResp = await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: 'Xem hoa hồng tháng', exact: true }),
    '/bao-cao/hoa-hong-thang',
    'GET'
  );
  assert.equal(hhResp.status, 200);
  const sqlHh = await query(
    'Đối soát hoa hồng tháng 11/2026 trong HOA_HONG_BUOI_TAP',
    `SELECT hh.MaHLV, ns.HoTen, hh.MaCN, COUNT(*) AS SoBuoi, SUM(hh.SoTienHoaHong) AS TongHoaHong
     FROM dbo.HOA_HONG_BUOI_TAP hh
     JOIN dbo.NHAN_SU ns ON ns.MaNV = hh.MaHLV
     JOIN dbo.CHI_TIET_BUOI_TAP ct ON ct.MaBuoiTap = hh.MaBuoiTap
     JOIN dbo.LICH_HEN_PT lh ON lh.MaLichHen = ct.MaLichHen
     WHERE lh.NgayTap >= '2026-11-01' AND lh.NgayTap <= '2026-11-30'
     GROUP BY hh.MaHLV, ns.HoTen, hh.MaCN;`
  );
  assert.equal(hhResp.body.tongHop.length, sqlHh.length);
  assert.equal(Number(hhResp.body.tongHop[0].TongHoaHong), Number(sqlHh[0].TongHoaHong));
  await directorPage.locator('tbody tr').first().waitFor();
  await capture(directorPage, '04-kb4-dieu-chuyen-va-hoa-hong');
  await note('KB4: Chặn điều chuyển xung đột PT (54007), điều chuyển MaNV 19 (CN2 -> CN3) và đối soát hoa hồng tháng 11/2026 khớp SQL', {
    pt19After,
    sqlHh,
  });

  // 5. CN14: Top Bán chạy (Tab 3)
  await directorPage.getByRole('button', { name: 'Top Bán chạy (CN14)', exact: true }).click();
  const cn14Dates = directorPage.locator('input[type="date"]');
  await cn14Dates.nth(0).fill('2026-07-01');
  await cn14Dates.nth(1).fill('2026-11-30');
  const cn14Resp = await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: 'Xem Top bán chạy', exact: true }),
    '/bao-cao/ban-chay',
    'GET'
  );
  assert.equal(cn14Resp.status, 200);
  const sqlCn14 = await query(
    'Đối soát CN14 top gói bán chạy [2026-07-01..2026-11-30]',
    `SELECT TOP 5 g.MaGoi, g.TenGoi, SUM(ct.SoLuong) AS TongSoLuongBan
     FROM dbo.CHI_TIET_HOA_DON ct
     JOIN dbo.HOA_DON hd ON hd.MaHD = ct.MaHD
     JOIN dbo.GOI_DICH_VU g ON g.MaGoi = ct.MaGoi
     WHERE ct.MaGoi IS NOT NULL AND hd.NgayLap >= '2026-06-30 17:00:00' AND hd.NgayLap < '2026-11-30 17:00:00'
     GROUP BY g.MaGoi, g.TenGoi
     ORDER BY TongSoLuongBan DESC, g.MaGoi ASC;`
  );
  assert.ok(cn14Resp.body.topGoi.length > 0 && sqlCn14.length > 0);
  assert.equal(cn14Resp.body.topGoi[0].MaGoi, sqlCn14[0].MaGoi);
  await directorPage.getByText('Top Gói Dịch Vụ').waitFor();
  await capture(directorPage, '05-cn14-top-ban-chay');
  await note('CN14 Top Gói & Sản phẩm bán chạy khớp SQL', { topGoiSql: sqlCn14[0], topGoiApi: cn14Resp.body.topGoi[0] });

  // 6. CN16: Hạng Hội viên (Tab 4)
  await directorPage.getByRole('button', { name: 'Hạng Hội viên (CN16)', exact: true }).click();
  const cn16Resp = await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: 'Xem phân bổ hạng', exact: true }),
    '/bao-cao/phan-bo-hang',
    'GET'
  );
  assert.equal(cn16Resp.status, 200);
  const [sqlCn16Total] = await query(
    'Đối soát CN16 tổng số tài khoản Loyalty',
    'SELECT COUNT(*) AS TongSoHoiVienLoyalty FROM dbo.TAI_KHOAN_LOYALTY;'
  );
  assert.equal(cn16Resp.body.tongQuan.TongSoHoiVienLoyalty, sqlCn16Total.TongSoHoiVienLoyalty);
  await directorPage.getByText('Chi tiết Tiêu chí & Hạng Hội viên').waitFor();
  await directorPage.waitForTimeout(1600);
  await capture(directorPage, '06-cn16-phan-bo-hang-hoi-vien', { animations: 'allow' });
  await note('CN16 Phân bổ hạng hội viên Loyalty khớp SQL', { sqlCn16Total, phanBo: cn16Resp.body.phanBoHang });

  // 7. CN18: Nhân sự & Lịch sử Điều chuyển (Tab 5)
  await directorPage.getByRole('button', { name: 'Nhân sự & Lịch sử (CN18)', exact: true }).click();
  await directorPage.locator('div:has(> label:text-is("Chi nhánh")) select').selectOption('');
  const cn18Resp = await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: 'Tra cứu nhân sự', exact: true }),
    '/bao-cao/nhan-su-dieu-chuyen',
    'GET'
  );
  assert.equal(cn18Resp.status, 200);
  const [sqlCn18] = await query(
    'Đối soát CN18 tổng nhân sự và số bản ghi điều chuyển',
    `SELECT (SELECT COUNT(*) FROM dbo.NHAN_SU) AS TongNhanSu,
            (SELECT COUNT(*) FROM dbo.LICH_SU_DIEU_CHUYEN) AS TongLichSu;`
  );
  assert.equal(cn18Resp.body.nhanSuHienTai.length, sqlCn18.TongNhanSu);
  assert.equal(cn18Resp.body.lichSuDieuChuyen.length, sqlCn18.TongLichSu);
  await directorPage.getByText('Lịch sử Biến động Điều chuyển (BR-CN18-02)').waitFor();
  await capture(directorPage, '07-cn18-nhan-su-va-lich-su');
  await note('CN18 Nhân sự đang công tác và lịch sử điều chuyển khớp SQL', { sqlCn18 });

  // 8. CN19: Thiết bị & Bảo trì trên vai trò Quản lý CN1 (Tab 6)
  await managerPage.getByRole('button', { name: 'Thiết bị & Bảo trì (CN19)', exact: true }).click();
  const cn19Resp = await clickAndWaitApi(
    managerPage,
    managerPage.getByRole('button', { name: 'Xem danh sách thiết bị', exact: true }),
    '/bao-cao/thiet-bi',
    'GET'
  );
  assert.equal(cn19Resp.status, 200);
  assert.ok(cn19Resp.body.danhSachThietBi.length > 0);
  assert.ok(cn19Resp.body.danhSachThietBi.every(tb => tb.MaChiNhanh === 1));

  // Cập nhật thiết bị đầu tiên ở CN1 sang BaoTri qua Modal
  const targetTb = cn19Resp.body.danhSachThietBi[0];
  await managerPage.locator('tbody tr').first().getByRole('button', { name: 'Sửa', exact: true }).click();
  await managerPage.locator('div:has(> label:text-is("Trạng thái mới")) select').selectOption('BaoTri');
  await managerPage.locator('div:has(> label:text-is("Ngày bảo trì gần nhất")) input[type="date"]').fill('2026-12-02');
  await managerPage.locator('div:has(> label:text-is("Hạn bảo trì tiếp theo")) input[type="date"]').fill('2027-03-02');
  const saveTbResp = await clickAndWaitApi(
    managerPage,
    managerPage.getByRole('button', { name: 'Lưu cập nhật', exact: true }),
    '/bao-cao/thiet-bi/cap-nhat',
    'POST'
  );
  assert.equal(saveTbResp.status, 200);
  const [tbAfter] = await query(
    'Đối soát THIET_BI sau cập nhật từ Quản lý CN1',
    'SELECT MaThietBi, MaCN, TrangThai, CONVERT(CHAR(10),NgayBaoTriGanNhat,23) AS NgayBaoTriGanNhat FROM dbo.THIET_BI WHERE MaThietBi = @id;',
    { id: targetTb.MaThietBi }
  );
  assert.equal(tbAfter.TrangThai, 'BaoTri');
  assert.equal(tbAfter.NgayBaoTriGanNhat, '2026-12-02');
  await managerPage.waitForTimeout(300);
  await capture(managerPage, '08-cn19-thiet-bi-bao-tri-quan-ly');
  await note('CN19 Quản lý CN1 xem đúng thiết bị CN1 và cập nhật trạng thái BaoTri khớp SQL', { tbAfter });

  // 9. Chính sách Hoa hồng (Tab 7): Quản lý CN1 đề xuất -> Giám đốc kiểm tra chồng lấn (54001) -> Đóng chính sách cũ -> Duyệt chính sách mới
  await managerPage.getByRole('button', { name: 'Chính sách Hoa hồng', exact: true }).click();
  await managerPage.locator('div:has(> label:text-is("Tỷ lệ hoa hồng (%)")) input').fill('12');
  await managerPage.locator('div:has(> label:text-is("Ngày hiệu lực")) input').fill('2027-01-01');
  const proposeResp = await clickAndWaitApi(
    managerPage,
    managerPage.getByRole('button', { name: 'Gửi đề xuất chính sách', exact: true }),
    '/bao-cao/chinh-sach-hoa-hong/lap',
    'POST'
  );
  assert.equal(proposeResp.status, 200);
  const newPolicyId = proposeResp.body.data[0].MaChinhSach;

  await directorPage.getByRole('button', { name: 'Chính sách Hoa hồng', exact: true }).click();
  await clickAndWaitApi(
    directorPage,
    directorPage.getByRole('button', { name: 'Tải danh sách chính sách', exact: true }),
    '/bao-cao/chinh-sach-hoa-hong',
    'GET'
  );

  // Thử duyệt ngay khi chính sách cũ CN1 (MaChinhSach = 1) còn hiệu lực -> Trigger chặn 54001
  const newPolicyRow = directorPage.locator('tbody tr').filter({
    has: directorPage.locator('td:first-child', { hasText: new RegExp(`^${newPolicyId}$`) }),
  });
  const overlapDeny = await clickAndWaitApi(
    directorPage,
    newPolicyRow.getByRole('button', { name: 'Duyệt', exact: true }),
    '/bao-cao/chinh-sach-hoa-hong/duyet',
    'POST'
  );
  assert.equal(overlapDeny.status, 400);
  assert.equal(overlapDeny.body.code, '54001');

  // Đóng chính sách cũ CN1 (MaChinhSach = 1) rồi duyệt chính sách mới
  const oldPolicyRow = directorPage.locator('tbody tr').filter({ has: directorPage.locator('td:first-child', { hasText: /^1$/ }) });
  const closeOld = await clickAndWaitApi(
    directorPage,
    oldPolicyRow.getByRole('button', { name: 'Đóng', exact: true }),
    '/bao-cao/chinh-sach-hoa-hong/duyet',
    'POST'
  );
  assert.equal(closeOld.status, 200);

  const approveNew = await clickAndWaitApi(
    directorPage,
    newPolicyRow.getByRole('button', { name: 'Duyệt', exact: true }),
    '/bao-cao/chinh-sach-hoa-hong/duyet',
    'POST'
  );
  assert.equal(approveNew.status, 200);

  const policySql = await query(
    'Đối soát CHINH_SACH_HOA_HONG CN1 sau đóng chính sách cũ và duyệt chính sách mới',
    `SELECT MaChinhSach, MaCN, LoaiGoi, TyLeHoaHong,
            CONVERT(CHAR(10),NgayHieuLuc,23) AS NgayHieuLuc,
            CONVERT(CHAR(10),NgayHetHieuLuc,23) AS NgayHetHieuLuc,
            TrangThai
     FROM dbo.CHINH_SACH_HOA_HONG
     WHERE MaCN = 1 AND LoaiGoi = N'GoiPT'
     ORDER BY MaChinhSach;`
  );
  const oldRowSql = policySql.find(r => r.MaChinhSach === 1);
  const newRowSql = policySql.find(r => r.MaChinhSach === newPolicyId);
  assert.equal(oldRowSql.TrangThai, 'HetHieuLuc');
  assert.equal(newRowSql.TrangThai, 'HieuLuc');
  assert.equal(Number(newRowSql.TyLeHoaHong), 12);
  await newPolicyRow.getByText('HieuLuc', { exact: true }).waitFor();
  await capture(directorPage, '09-chinh-sach-hoa-hong');
  await note('Chính sách hoa hồng: Quản lý đề xuất ChoDuyet -> trigger RB-TUP-07 chặn 54001 khi chồng lấn -> Giám đốc đóng cũ & duyệt mới thành HieuLuc', {
    overlapCode: overlapDeny.body.code,
    policySql,
  });

  assert.equal(evidence.bearerObserved, false);
  assert.deepEqual(evidence.pageErrors, []);
  await note('Không dùng Bearer và không có lỗi JavaScript ở tất cả màn hình Phân hệ 4');

  const sourcePaths = [
    'sql/01-schema/Final.sql',
    'scripts/nap-task5-chung.ps1',
    'scripts/test-task8-phan-he-4-chung.ps1',
    'web/backend/test/phan-he-4-seed-chung-browser.mjs',
    'web/backend/src/app.mjs',
    'web/backend/src/modules/auth/browser-session.mjs',
    'web/backend/src/modules/bao-cao/router.mjs',
    'web/backend/src/modules/bao-cao/repository.mjs',
    'web/frontend/src/features/bao-cao/BaoCaoPage.jsx',
    'web/frontend/src/features/bao-cao/api.js',
  ];
  evidence.sourceFiles = await Promise.all(
    sourcePaths.map(async path => ({ path, sha256: digest(await readFile(join(repo, path))) }))
  );
  evidence.status = 'PASS';
  evidence.completedUTC = new Date().toISOString();
  await save();

  await writeFile(
    join(output, 'manifest.json'),
    JSON.stringify({
      status: evidence.status,
      database,
      sqlServer: evidence.sqlServer,
      cases: evidence.cases.length,
      sqlQueries: evidence.queries.length,
      screenshots: evidence.captures.length,
      files: ['doi-soat-sql.json', 'runner.log', 'cleanup.json', 'ket-qua-thu.md', ...evidence.captures.map(c => c.file)],
      sourceFiles: evidence.sourceFiles,
    }, null, 2) + '\n'
  );

  const summaryLines = [
    '# Kết quả xác minh SQL thật và chụp ảnh Phân hệ 4 (Mỹ)',
    '',
    `- **Trạng thái:** ${evidence.status}`,
    `- **Commit:** \`${evidence.commit}\``,
    `- **SQL Server:** \`${evidence.sqlServer.Version}\` (${evidence.sqlServer.Edition}), compatibility \`${evidence.sqlServer.Compatibility}\``,
    `- **CSDL thử:** \`${database}\` (đã dọn dẹp sau khi chạy, xem \`cleanup.json\`)`,
    `- **Nguồn dữ liệu:** ${evidence.seed}`,
    `- **Xác thực:** ${evidence.authentication}`,
    `- **Tổng hợp:** ${evidence.cases.length} ca PASS, ${evidence.queries.length} truy vấn đối soát SQL, ${evidence.captures.length} ảnh chụp UI, 0 lỗi JS.`,
    '',
    '## Danh sách ảnh chụp và truy vấn SQL đối soát',
    '',
    '| STT | Ảnh giao diện | Query IDs đối soát | SHA-256 (12 ký tự đầu) |',
    '| :---: | :--- | :--- | :--- |',
    ...evidence.captures.map((c, idx) => `| ${idx + 1} | [${c.file}](${c.file}) | ${c.reconciledQueryIds.join(', ')} | \`${c.sha256.slice(0, 12)}\` |`),
    '',
    '## Các ca kiểm chứng đã đạt',
    '',
    ...evidence.cases.map((c, idx) => `${idx + 1}. **${c.name}** — \`${c.status}\``),
    '',
    'Xem chi tiết đầy đủ câu truy vấn, tham số và kết quả từng bước tại [doi-soat-sql.json](doi-soat-sql.json).',
    '',
  ];
  await writeFile(join(output, 'ket-qua-thu.md'), summaryLines.join('\n'), 'utf8');

  console.log(`PASS tổng Phân hệ 4: ${evidence.cases.length} ca, ${evidence.queries.length} truy vấn SQL, ${evidence.captures.length} ảnh.`);
} catch (error) {
  evidence.status = 'FAIL';
  evidence.error = { name: error.name, message: error.message, stack: error.stack };
  await save();
  throw error;
} finally {
  await browser?.close();
  await vite?.close();
  if (apiServer?.listening) {
    apiServer.closeAllConnections();
    await new Promise(resolve => apiServer.close(resolve));
  }
  await pool?.close();
  process.chdir(originalCwd);
  if (previousAuthMode === undefined) delete process.env.VITE_AUTH_MODE;
  else process.env.VITE_AUTH_MODE = previousAuthMode;
  if (workTemp) {
    assert.ok(resolve(workTemp).startsWith(resolve(tmpdir()) + sep));
    assert.ok(relative(tmpdir(), workTemp).startsWith('fitlife-task8-my-chung-'));
    await rm(workTemp, { recursive: true, force: true });
  }
  console.log('PASS cleanup: API/Vite/Edge/pool/cache của lượt chạy đã đóng và dọn.');
}
