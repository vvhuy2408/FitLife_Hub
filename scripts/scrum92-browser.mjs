import assert from 'node:assert/strict';
import { spawn, execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { mkdir, rm, writeFile } from 'node:fs/promises';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { join, resolve } from 'node:path';



const source = resolve(process.env.SCRUM92_SOURCE_DIR || fileURLToPath(new URL('../', import.meta.url)));
const root = resolve(process.env.SCRUM92_OUTPUT_DIR || join(source, '.local', 'scrum92'));
const { chromium } = await import(pathToFileURL(join(source, 'web/backend/node_modules/playwright-core/index.mjs')));
const { connectDatabase } = await import(pathToFileURL(join(source, 'web/backend/src/db/database.mjs')));
assert.match(process.env.SCRUM92_DATABASE || '', /^FitLife_Task7_Scrum92_SQL2022_[A-Za-z0-9_]+$/);
assert.match(process.env.SCRUM92_COMMIT || '', /^[a-f0-9]{40}$/);
const backend = join(source, 'web', 'backend');
const frontend = join(source, 'web', 'frontend');
const images = join(root, 'images');
const origin = 'http://127.0.0.1:5317';
const accounts = join(root, 'demo-accounts.json');
const env = { ...process.env, MSSQL_DRIVER: 'msnodesqlv8', MSSQL_SERVER: process.env.SCRUM92_SERVER || 'localhost\\MSSQL2022',
  MSSQL_DATABASE: process.env.SCRUM92_DATABASE, MSSQL_TRUSTED_CONNECTION: 'true',
  MSSQL_ENCRYPT: 'true', MSSQL_TRUST_SERVER_CERTIFICATE: 'true', PORT: '3117',
  AUTH_ORIGIN: origin, AUTH_ACCOUNTS_FILE: accounts, AUTH_SECURE_COOKIE: 'false',
  API_PROXY_TARGET: 'http://127.0.0.1:3117', VITE_AUTH_MODE: 'cookie', VITE_HUY_USE_MOCK: 'false',
  VITE_PT_USE_MOCK: 'false' };
const evidence = { commit: process.env.SCRUM92_COMMIT, date: new Date().toISOString(), sourceDirectory: source, server: env.MSSQL_SERVER,
  database: env.MSSQL_DATABASE, seed: 'Task 5 chung (seed nhỏ Task 7) + phần SQL đã merge cho Task 7/8',
  login: 'Tài khoản chung qua form và cookie', queries: [], captures: [], cases: [] };
const children = [];
let browser, pool, page;
await mkdir(images, { recursive: true });
const save = () => writeFile(join(root, 'doi-soat-sql.json'), JSON.stringify(evidence, null, 2) + '\n');
const note = async (name, data) => { evidence.cases.push({ name, ...data }); await save(); console.log('PASS ' + name); };
let queryStart = 0;
const sql = async (query, parameters = {}) => {
  const request = pool.request();
  for (const [key, value] of Object.entries(parameters)) request.input(key, value);
  const startedUTC = new Date().toISOString();
  const result = await request.query(query);
  const clock = await pool.request().query('SELECT CONVERT(varchar(33),SYSUTCDATETIME(),126) AS CheckedUTC');
  const entry = { id: evidence.queries.length + 1, query, parameters, startedUTC,
    checkedUTC: clock.recordset[0].CheckedUTC + 'Z', completedUTC: new Date().toISOString(), rows: result.recordset ?? [] };
  evidence.queries.push(entry);
  await save();
  return entry.rows;
};
const screenshot = async (p, key) => {
  const queryIds = evidence.queries.slice(queryStart).map(row => row.id);
  assert.ok(queryIds.length > 0, 'Each screenshot requires prior SQL reconciliation');
  const startedUTC = new Date().toISOString();
  await p.screenshot({ path: join(images, key + '.png'), animations: 'disabled' });
  evidence.captures.push({ file: 'images/' + key + '.png', reconciledQueryIds: queryIds,
    screenshotStartedUTC: startedUTC, screenshotCompletedUTC: new Date().toISOString() });
  queryStart = evidence.queries.length;
  await save();
};
const ps = promisify(execFile);
function service(cwd, args) {
  const child = spawn(process.execPath, args, { cwd, env, windowsHide: true });
  children.push(child);
  child.stdout.on('data', data => process.stdout.write(data));
  child.stderr.on('data', data => process.stderr.write(data));
  return child;
}
async function ready(url, child) {
  for (let attempt = 0; attempt < 65; attempt++) {
    assert.equal(child.exitCode, null, 'Service exited before responding: ' + url);
    try { await fetch(url); return; } catch {}
    await new Promise(resolve => setTimeout(resolve, 300));
  }
  throw new Error('Service did not respond: ' + url);
}
function response(p, path, method = 'POST') {
  return p.waitForResponse(r => new URL(r.url()).pathname === path && r.request().method() === method);
}
async function data(result, expected) {
  const payload = await result.json();
  assert.equal(result.status(), expected, JSON.stringify(payload));
  return payload.data;
}
const button = (p, name) => p.getByRole('button', { name, exact: true });
const nav = (p, name) => p.locator('aside nav').getByText(name, { exact: true });
const gateNav = 'Kiểm Soát Cổng (KB1)';
const memberNav = 'Hội Viên (KB2 & KB7)';
const saleNav = 'Bán Gói Dịch Vụ (KB3)';
const qr = 'T5-HUY-TRON_HET_HAN';
const listLogs = member => sql('SELECT CONVERT(varchar(20),MaCheckIn) AS MaCheckIn,MaHV,MaCN,MaThietBi,GioVao FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@MaHV ORDER BY GioVao DESC,MaCheckIn DESC', { MaHV: member });
async function scan(p, gate, scanQr = qr) {
  await nav(p, gateNav).click();
  await p.locator('select').selectOption(String(gate));
  await p.getByPlaceholder(qr).fill(scanQr);
  const posted = response(p, '/api/check-in');
  await button(p, 'Quét mã QR').click();
  return data(await posted, 200);
}
try {
  ({ pool } = await connectDatabase(env));
  [evidence.sqlServer] = await sql("SELECT CONVERT(varchar,SERVERPROPERTY('ProductVersion')) Version,CONVERT(varchar(100),SERVERPROPERTY('Edition')) Edition,compatibility_level Compatibility FROM sys.databases WHERE name=DB_NAME()");
  assert.ok(evidence.sqlServer.Version.startsWith('16.'), 'Expected native SQL Server 2022');
  const staffId = 49;
  const target = 6;
  const other = 2;
  const run = process.argv[2] || 'all';
  const suffix = Date.now().toString(36);
  const staff = { username: 'scrum92-letan-' + suffix, kind: 'NhanSu', id: staffId };
  const owner = { username: 'scrum92-hoivien-a-' + suffix, kind: 'HoiVien', id: target };
  const control = { username: 'scrum92-hoivien-b-' + suffix, kind: 'HoiVien', id: other };
  // The first account creates the local account file. Subsequent logins add more before service start.
  for (const a of [staff, owner, control]) {
    const { stdout } = await ps(process.execPath,
      ['src/scripts/create-login-account.mjs', a.username, a.kind, String(a.id)], { cwd: backend, env, windowsHide: true });
    a.password = stdout.trim();
  }
  const server = service(backend, ['src/server.mjs']);
  await ready('http://127.0.0.1:3117/api/auth/me', server);
  const vite = service(frontend, ['node_modules/vite/bin/vite.js', '--host', '127.0.0.1', '--port', '5317', '--strictPort']);
  await ready(origin, vite);
  browser = await chromium.launch({ channel: 'msedge', headless: true });
  async function enter(a, navigation) {
    const context = await browser.newContext({ viewport: { width: 1440, height: 1120 }, timezoneId: 'Asia/Ho_Chi_Minh' });
    page = await context.newPage();
    page.setDefaultTimeout(30000);
    await context.route(/.*/, route => new URL(route.request().url()).hostname === '127.0.0.1' ? route.continue() : route.abort());
    await page.goto(origin, { waitUntil: 'domcontentloaded', timeout: 60000 });
    await page.getByLabel('Tên đăng nhập').fill(a.username);
    await page.getByLabel('Mật khẩu').fill(a.password);
    const posted = response(page, '/api/auth/login');
    await button(page, 'Đăng nhập').click();
    await data(await posted, 200);
    assert.equal((await page.request.get(origin + '/api/auth/me')).status(), 200);
    assert.ok((await context.cookies()).some(cookie => cookie.httpOnly && cookie.path === '/api' && cookie.sameSite === 'Strict'));
    await nav(page, navigation).waitFor();
    return page;
  }
  if (run !== 'member') {
    const desk = await enter(staff, gateNav);
    const gates = await data(await desk.request.get(origin + '/api/check-in/thiet-bi'), 200);
    assert.ok(gates.some(g => g.MaThietBi === 1), JSON.stringify(gates));
    const gate = 1;
    const regsQuery = 'SELECT MaDK,MaHV,MaGoi,MaHD,CONVERT(char(10),NgayBatDau,23) NgayBatDau,CONVERT(char(10),NgayHetHan,23) NgayHetHan,TrangThai FROM dbo.DANG_KY_GOI WHERE MaHV=6 ORDER BY MaDK';
    const beforeRegs = await sql(regsQuery);
    const before = await listLogs(target);
    const expired = await scan(desk, gate);
    await desk.getByText('TỪ CHỐI VÀO CỔNG', { exact: true }).waitFor();
    assert.equal(expired.MaKetQua, 'GOI_KHONG_DU_DIEU_KIEN');
    assert.ok(!expired.DuocVao);
    assert.deepEqual(await listLogs(target), before);
    assert.ok(beforeRegs.some(x => x.TrangThai === 'HetHan'));
    await screenshot(desk, '01-goi-het-han');
    await note('Gói hết hạn bị từ chối và không thêm nhật ký', { expired, beforeRegs, before, after: await listLogs(target) });

    await nav(desk, saleNav).click();
    await desk.getByPlaceholder('Số điện thoại, CCCD hoặc họ tên').fill('0990000503');
    await button(desk, 'Tìm').click();
    await desk.getByText('T5 Huy - Trọn gói hết hạn', { exact: true }).waitFor();
    await desk.getByText('T5-HUY Trọn gói 3 tháng', { exact: true }).first().click();
    await button(desk, 'Thanh toán').click();
    await button(desk, 'Đúng số tiền').click();
    const sold = response(desk, '/api/ban-goi/hoa-don');
    await button(desk, 'Xác nhận đã thu tiền').click();
    const invoice = await data(await sold, 201);
    const invoiceNo = Number(invoice.MaHD);
    assert.ok(Number.isInteger(invoiceNo) && invoiceNo > 0);
    await desk.getByRole('heading', { name: 'Hóa đơn #' + invoiceNo }).waitFor();
    const [invoiceSql] = await sql('SELECT MaHD,MaHV,MaCN,ThanhTien FROM dbo.HOA_DON WHERE MaHD=' + invoiceNo);
    const lines = await sql('SELECT MaHD,MaGoi,SoLuong FROM dbo.CHI_TIET_HOA_DON WHERE MaHD=' + invoiceNo);
    const afterRegs = await sql(regsQuery);
    assert.equal(invoiceSql.MaHV, target);
    assert.equal(invoiceSql.MaCN, 1);
    assert.equal(Number(invoiceSql.ThanhTien), Number(invoice.ThanhTien));
    assert.deepEqual(lines, [{ MaHD: invoiceNo, MaGoi: 1, SoLuong: 1 }]);
    assert.equal(afterRegs.length, beforeRegs.length + 1);
    const newReg = afterRegs.at(-1);
    assert.equal(newReg.MaHD, invoiceNo);
    assert.equal(newReg.TrangThai, 'DangHoatDong');
    await screenshot(desk, '02-hoa-don-goi-moi');
    await note('Lễ tân mua gói mới qua web và SQL có đúng hóa đơn/đăng ký', { invoice: invoiceSql, lines, newReg });

    const accepted = await scan(desk, gate);
    await desk.getByText('ĐƯỢC PHÉP VÀO (OK)', { exact: true }).waitFor();
    await desk.getByText('Giờ vào (UTC+7)', { exact: true }).first().waitFor();
    assert.equal(accepted.MaKetQua, 'OK');
    assert.ok(accepted.DuocVao);
    const after = await listLogs(target);
    assert.equal(after.length, before.length + 1);
    assert.equal(String(accepted.MaCheckIn), after[0].MaCheckIn);
    assert.equal(after[0].MaThietBi, gate);
    await screenshot(desk, '03-check-in-goi-vua-mua');
    await note('Cùng QR được vào ngay sau khi mua và SQL có đúng một log mới', { accepted, newReg, log: after[0] });
    const ptBefore = await listLogs(other);
    const balanceBefore = await sql('SELECT MaDK,SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaHV=@MaHV AND SoBuoiConLai IS NOT NULL ORDER BY MaDK', { MaHV: other });
    const pt = await scan(desk, gate, 'T5-HUY-PT_B');
    await desk.getByText('ĐƯỢC PHÉP VÀO (OK)', { exact: true }).waitFor();
    await desk.getByText('Giờ vào (UTC+7)', { exact: true }).first().waitFor();
    assert.equal(pt.MaKetQua, 'OK');
    assert.ok(pt.DuocVao);
    const ptAfter = await listLogs(other);
    assert.equal(ptAfter.length, ptBefore.length + 1);
    assert.equal(String(pt.MaCheckIn), ptAfter[0].MaCheckIn);
    const balanceAfter = await sql('SELECT MaDK,SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaHV=@MaHV AND SoBuoiConLai IS NOT NULL ORDER BY MaDK', { MaHV: other });
    assert.deepEqual(balanceAfter, balanceBefore);
    await screenshot(desk, '03b-check-in-goi-pt');
    await note('Hội viên đối chứng dùng gói PT tại đúng chi nhánh, có log riêng', { pt, log: ptAfter[0], balanceBefore, balanceAfter });

  }

  const a = await enter(owner, memberNav);
  const b = await enter(control, memberNav);
  // The screens start at the same current Vietnamese date range. Compare exact IDs for both owners.
  const day = offset => new Date(Date.now() + 7 * 3600000 + offset * 86400000).toISOString().slice(0, 10);
  const range = new URLSearchParams({ tuNgay: day(-89), denNgay: day(0) });
  const history = id => origin + '/api/hoi-vien/' + id + '/check-in?' + range;
  for (const [p, id, label] of [[a, target, '04-lich-su-hoi-vien-6'], [b, other, '05-lich-su-hoi-vien-2']]) {
    await nav(p, memberNav).click();
    await button(p, 'Lịch sử Check-in').click();
    const heading = p.getByRole('heading', { name: 'Lịch sử Check-in', exact: true });
    await heading.waitFor();
    const ids = await heading.locator('..').locator('tbody tr td:first-child').allTextContents();
    const expected = (await listLogs(id)).filter(row => {
      const d = new Date(new Date(row.GioVao).getTime() + 7 * 3600000).toISOString().slice(0, 10);
      return d >= range.get('tuNgay') && d <= range.get('denNgay');
    });
    const api = await data(await p.request.get(history(id)), 200);
    assert.ok(expected.length > 0, 'Need a non-empty history for both accounts');
    assert.deepEqual(ids, expected.map(x => x.MaCheckIn));
    assert.deepEqual(api.map(x => String(x.MaCheckIn)), ids);
    const crossed = await p.request.get(history(id === target ? other : target));
    assert.equal(crossed.status(), 403);
    await screenshot(p, label);
    await note('Lịch sử đúng hội viên ' + id + ' và truy cập lịch sử tài khoản kia trả 403', { maHV: id, dateRange: Object.fromEntries(range), expected, shown: ids, crossStatus: crossed.status() });
  }

  page = b;
  await button(b, 'Buổi tập, Đánh giá & InBody').click();
  await b.getByText('T7-DEMO Buổi kiểm tra B', { exact: true }).waitFor();
  assert.equal(await b.getByText('T7-DEMO Buổi đối chứng A', { exact: true }).count(), 0);
  const rating = 'SCRUM-92 demo: đã hướng dẫn đúng bài tập.';
  const ratingQuery = 'SELECT dg.MaDanhGia,dg.MaBuoiTap,lh.MaHV,dg.SoSao,dg.NhanXet FROM dbo.DANH_GIA_PT dg JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaBuoiTap=dg.MaBuoiTap JOIN dbo.LICH_HEN_PT lh ON lh.MaLichHen=bt.MaLichHen WHERE dg.MaBuoiTap=2';
  assert.deepEqual(await sql(ratingQuery), []);
  await button(b, 'Gửi đánh giá').click();
  await b.getByPlaceholder('Nhập nhận xét về buổi tập...').fill(rating);
  const posted = response(b, '/api/buoi-tap/2/danh-gia');
  await button(b, 'Gửi đánh giá').last().click();
  await data(await posted, 201);
  await b.getByText('Đã đánh giá · 5/5', { exact: true }).waitFor();
  const ratings = await sql(ratingQuery);
  assert.equal(ratings.length, 1);
  assert.deepEqual([ratings[0].MaHV, ratings[0].MaBuoiTap, ratings[0].SoSao, ratings[0].NhanXet], [other, 2, 5, rating]);
  const inBodyHeading = b.getByRole('heading', { name: 'Lịch sử đo InBody', exact: true });
  const display = await inBodyHeading.locator('..').locator('tbody tr').allTextContents();
  const inBody = await data(await b.request.get(origin + '/api/hoi-vien/2/inbody?' + range), 200);
  assert.deepEqual(inBody.map(x => x.MaInBody).sort((x,y) => x-y), [2, 3]);
  assert.equal(display.length, 2);
  assert.ok(display.every(x => x.includes('175')));
  const sqlInBody = await sql('SELECT MaInBody,MaHV,MaBuoiTap,ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM FROM dbo.CHI_SO_THE_HINH WHERE MaHV=@MaHV ORDER BY MaInBody', { MaHV: other });
  assert.deepEqual(sqlInBody.map(row => row.MaInBody), [2,3]);
  for (const row of sqlInBody) {
    const apiRow = inBody.find(item => item.MaInBody === row.MaInBody);
    for (const key of Object.keys(row)) assert.equal(apiRow[key], row[key]);
  }
  await screenshot(b, '06-danh-gia-va-inbody');
  await note('Đánh giá PT lưu đúng buổi và InBody hiển thị hai dòng đúng hội viên', { ratings, inBody, visibleInBodyCount: display.length });
  const snapshotRating = () => sql('SELECT MaDanhGia,MaBuoiTap,SoSao,NhanXet,NgayDanhGia FROM dbo.DANH_GIA_PT ORDER BY MaDanhGia');
  async function rejectRating(p, maBuoiTap, status, code, label) {
    const before = await snapshotRating();
    const res = await p.request.post(origin + '/api/buoi-tap/' + maBuoiTap + '/danh-gia', {
      headers: { Origin: origin },
      data: { soSao: 4, nhanXet: 'SCRUM-92 negative test' }
    });
    const body = await res.json();
    assert.equal(res.status(), status, JSON.stringify(body));
    assert.ok(JSON.stringify(body).includes(code), JSON.stringify(body));
    const after = await snapshotRating();
    assert.deepEqual(after, before);
    await note(label, { maBuoiTap, status: res.status(), body, before, after, transport: 'HTTP qua cookie đã đăng nhập từ trình duyệt' });
  }
  await rejectRating(b, 2, 409, '58206', 'Đánh giá lặp trả 409/58206 và SQL giữ nguyên');
  await rejectRating(a, 2, 403, '58204', 'Đánh giá buổi của hội viên khác trả 403/58204 và SQL giữ nguyên');

  // A real, future appointment has no completed-session record.
  const bookingDay = day(1);
  const book = await b.request.post(origin + '/api/pt/lich-hen', {
    headers: { Origin: origin },
    data: { maDK: 6, maHLV: 18, maCN: 1, ngayTap: bookingDay, maCa: 1 }
  });
  const booking = await data(book, 201);
  const pending = await sql('SELECT lh.MaLichHen,lh.MaHV,lh.TrangThai,bt.MaBuoiTap FROM dbo.LICH_HEN_PT lh LEFT JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen WHERE lh.MaHV=@MaHV AND lh.NgayTap=@NgayTap', { MaHV: other, NgayTap: bookingDay });
  assert.equal(pending.length, 1);
  assert.equal(pending[0].TrangThai, 'DaDat');
  assert.equal(pending[0].MaBuoiTap, null);
  const sessions = await data(await b.request.get(origin + '/api/hoi-vien/2/buoi-tap?' + new URLSearchParams({ tuNgay: day(-89), denNgay: bookingDay })), 200);
  assert.deepEqual(sessions.map(row => row.MaBuoiTap), [2]);
  const missingSession = await sql('SELECT COALESCE(MAX(MaBuoiTap),0)+1 AS MissingId FROM dbo.CHI_TIET_BUOI_TAP');
  await rejectRating(b, missingSession[0].MissingId, 404, '58202', 'Buổi chưa hoàn thành chưa có mã buổi để đánh giá, API từ chối mã chưa tồn tại');
  evidence.unfinishedAppointment = { booking, pending, returnedCompletedSessionIds: sessions.map(row => row.MaBuoiTap),
    expected: 'Lịch DaDat chưa có CHI_TIET_BUOI_TAP. API đánh giá nhận MaBuoiTap nên từ chối mã chưa tồn tại bằng 58202.' };
  const guardQuery = [
    'SET XACT_ABORT ON; DECLARE @Observed int;',
    'BEGIN TRY',
    "INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen,NoiDungTap) VALUES(@MaLichHen,N'SCRUM92 unfinished guard');",
    'END TRY BEGIN CATCH',
    'SET @Observed=ERROR_NUMBER(); IF XACT_STATE()<>0 ROLLBACK;',
    'END CATCH;',
    "IF @Observed IS NULL THROW 52999,'Unexpected completed detail for unfinished appointment.',1;",
    'SELECT @Observed AS ErrorNumber,',
    '(SELECT COUNT(*) FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen=@MaLichHen) AS DetailCount,',
    '(SELECT COUNT(*) FROM dbo.DANH_GIA_PT) AS RatingCount,',
    '(SELECT TrangThai FROM dbo.LICH_HEN_PT WHERE MaLichHen=@MaLichHen) AS AppointmentStatus;'
  ].join('\n');
  const blockedDetail = await sql(guardQuery, { MaLichHen: pending[0].MaLichHen });
  assert.deepEqual(blockedDetail, [{ ErrorNumber: 58602, DetailCount: 0, RatingCount: 1, AppointmentStatus: 'DaDat' }]);
  await note('SQL chặn tạo chi tiết cho lịch chưa hoàn thành bằng 58602, không tạo thêm buổi/đánh giá', { blockedDetail });
  evidence.status = 'pass';
} catch (error) {
  evidence.status = 'failed';
  evidence.error = String(error);
  if (page && !(await page.getByLabel('Mật khẩu').isVisible().catch(() => false))) {
    await screenshot(page, 'debug-failed').catch(() => {});
  }
  throw error;
} finally {
  await save();
  await browser?.close();
  for (const child of children.reverse()) child.kill();
  await pool?.close();
  await rm(accounts, { force: true });
}
