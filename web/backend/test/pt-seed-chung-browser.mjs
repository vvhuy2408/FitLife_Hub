// Chạy qua scripts/test-task8-pt-seed-chung.ps1; không dùng .env, token hay DB sẵn có.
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
import { createSqlPtRepository } from '../src/modules/pt/repository.mjs';
import { createCheckInRepository } from '../src/modules/check-in/repository.mjs';
import { createMemberRepository } from '../src/modules/hoi-vien/repository.mjs';
import { createBanGoiRepository } from '../src/modules/ban-goi/repository.mjs';
import { createBanLeRepository } from '../src/modules/ban-le/repository.mjs';
import { createBaoCaoRepository } from '../src/modules/bao-cao/repository.mjs';
import { verifyPtExtensions } from './pt-extensions-browser.mjs';

const repo = resolve(dirname(fileURLToPath(import.meta.url)), '../../..');
const frontend = join(repo, 'web/frontend');
const output = resolve(process.env.PT_CHUNG_EVIDENCE_DIR || '');
const database = process.env.MSSQL_DATABASE;
assert.match(database || '', /^FitLife_Task8_PT_Chung_[a-f0-9]{32}$/);
assert.ok(output.startsWith(repo + sep), 'Evidence phải nằm trong repository.');
const day = process.env.PT_CHUNG_NGAY_TAP;
assert.match(day || '', /^\d{4}-\d{2}-\d{2}$/);
const evidence = {
  status: 'RUNNING', createdUTC: new Date().toISOString(), timezone: 'Asia/Ho_Chi_Minh',
  commit: execFileSync('git', ['rev-parse', 'HEAD'], { cwd: repo, encoding: 'utf8', windowsHide: true }).trim(),
  server: process.env.MSSQL_SERVER, database, businessDay: day,
  seed: 'Task 5 chung, scripts/nap-task5-chung.ps1; không thay bộ đếm hoặc giá nguồn để tạo kết quả.',
  authentication: 'Form đăng nhập React, cookie HttpOnly/SameSite Strict; không Bearer; tài khoản hash chỉ trong bộ nhớ lượt chạy.',
  scope: 'Phần Vỹ KB2/KB6, hồ sơ/tiến độ và CN08/09/10/20 trong backend chung; chưa kết luận nghiệm thu toàn hệ thống hoặc HTTP qua SQL service login ít quyền.',
  queries: [], cases: [], captures: [], sourceFiles: [], pageErrors: [], bearerObserved: false,
};
let pool, sql, apiServer, vite, browser, workTemp;
const originalCwd = process.cwd();
const previousAuthMode = process.env.VITE_AUTH_MODE;
const previousPtMock = process.env.VITE_PT_USE_MOCK;
const previousHuyMock = process.env.VITE_HUY_USE_MOCK;
const digest = bytes => createHash('sha256').update(bytes).digest('hex');
await mkdir(output, { recursive: true });
const save = () => writeFile(join(output, 'doi-soat-sql.json'), JSON.stringify(evidence, null, 2) + '\n');
async function query(label, statement, parameters = {}) {
  const request = pool.request();
  for (const [name, value] of Object.entries(parameters)) request.input(name, value);
  const startedUTC = new Date().toISOString();
  const result = await request.query(statement);
  const clock = await pool.request().query('SELECT CONVERT(varchar(33),SYSUTCDATETIME(),126) AS CheckedUTC');
  const entry = { id: evidence.queries.length + 1, label, statement, parameters, startedUTC,
    checkedUTC: clock.recordset[0].CheckedUTC + 'Z', rows: result.recordset || [] };
  evidence.queries.push(entry); await save(); return entry.rows;
}
async function note(name, details = {}) {
  evidence.cases.push({ name, status: 'PASS', checkedUTC: new Date().toISOString(), ...details });
  await save(); console.log('PASS ' + name);
}
async function snapshot(label) {
  const [row] = await query(label, `SELECT
    (SELECT * FROM dbo.LICH_HEN_PT ORDER BY MaLichHen FOR JSON PATH) AS Lich,
    (SELECT * FROM dbo.DANG_KY_GOI ORDER BY MaDK FOR JSON PATH) AS DangKy,
    (SELECT * FROM dbo.CHI_TIET_BUOI_TAP ORDER BY MaBuoiTap FOR JSON PATH) AS Buoi,
    (SELECT * FROM dbo.CHI_SO_THE_HINH ORDER BY MaInBody FOR JSON PATH) AS InBody,
    (SELECT * FROM dbo.HOA_HONG_BUOI_TAP ORDER BY MaHoaHong FOR JSON PATH) AS HoaHong,
    (SELECT * FROM dbo.MUC_TIEU_TAP_LUYEN ORDER BY MaMucTieu FOR JSON PATH) AS MucTieu,
    (SELECT * FROM dbo.DANH_GIA_PT ORDER BY MaDanhGia FOR JSON PATH) AS DanhGia;`);
  return Object.fromEntries(Object.entries(row).map(([k, v]) => [k, JSON.parse(v)]));
}
async function api(page, path, method = 'GET', body) {
  return page.evaluate(async ({ path, method, body }) => {
    const response = await fetch('/api' + path, { method, credentials: 'same-origin',
      headers: body === undefined ? {} : { 'Content-Type': 'application/json' },
      ...(body === undefined ? {} : { body: JSON.stringify(body) }) });
    return { status: response.status, body: await response.json() };
  }, { path, method, body });
}
async function denied(page, path, method, body, expected, code) {
  const before = await snapshot('Trước ca từ chối ' + path);
  const response = await api(page, path, method, body);
  assert.equal(response.status, expected, JSON.stringify(response.body));
  if (code) assert.equal(response.body.error.code, code);
  assert.deepEqual(await snapshot('Sau ca từ chối ' + path), before);
  return { status: response.status, code: response.body.error.code };
}
async function state(schedule, label) {
  return (await query(label, `SELECT l.MaLichHen,l.MaHV,l.MaHLV,l.MaDK,l.TrangThai,d.SoBuoiConLai,
    b.MaBuoiTap,
    (SELECT COUNT(*) FROM dbo.CHI_TIET_BUOI_TAP x WHERE x.MaLichHen=l.MaLichHen) AS SoChiTiet,
    (SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP h WHERE h.MaBuoiTap=b.MaBuoiTap) AS SoHoaHong,
    (SELECT SUM(h.SoTienHoaHong) FROM dbo.HOA_HONG_BUOI_TAP h WHERE h.MaBuoiTap=b.MaBuoiTap) AS TienHoaHong,
    (SELECT COUNT(*) FROM dbo.CHI_SO_THE_HINH i WHERE i.MaBuoiTap=b.MaBuoiTap) AS SoLanDo
    FROM dbo.LICH_HEN_PT l JOIN dbo.DANG_KY_GOI d ON d.MaDK=l.MaDK
    LEFT JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaLichHen=l.MaLichHen WHERE l.MaLichHen=@schedule;`, { schedule }))[0];
}
let lastCaptureQuery = 0;
async function capture(page, name) {
  const queryIds = evidence.queries.slice(lastCaptureQuery).map(q => q.id);
  assert.ok(queryIds.length, 'Ảnh phải có đối soát SQL trước khi chụp.');
  const file = name + '.png';
  const screenshotStartedUTC = new Date().toISOString();
  await page.screenshot({ path: join(output, file), fullPage: true, animations: 'disabled' });
  evidence.captures.push({ file, sha256: digest(await readFile(join(output, file))), reconciledQueryIds: queryIds,
    screenshotStartedUTC, screenshotCompletedUTC: new Date().toISOString() });
  lastCaptureQuery = evidence.queries.length; await save();
}
async function posted(page, locator, path, method = 'POST', expected = 200) {
  // Đợi lượt tải trước kết thúc để response được ghép với đúng thao tác vừa bấm.
  await locator.waitFor({ state: 'visible' });
  await page.waitForFunction(element => !element.disabled, await locator.elementHandle());
  const pending = page.waitForResponse(r => new URL(r.url()).pathname === '/api' + path && r.request().method() === method);
  await locator.click();
  const result = await pending; const body = await result.json();
  assert.equal(result.status(), expected, JSON.stringify(body)); return body.data;
}
try {
  ({ pool, sql } = await connectDatabase());
  [evidence.sqlServer] = await query('Môi trường', `SELECT CONVERT(varchar(128),SERVERPROPERTY('ProductVersion')) AS Version,
    CONVERT(varchar(128),SERVERPROPERTY('Edition')) AS Edition,compatibility_level AS Compatibility
    FROM sys.databases WHERE name=DB_NAME();`);
  assert.match(evidence.sqlServer.Version, /^16\./); assert.equal(evidence.sqlServer.Compatibility, 160);
  const registrations = await query('Mã đăng ký từ seed chung', `SELECT dk.MaDK,dk.MaHV,dk.MaCN,dk.SoBuoiTong,dk.SoBuoiConLai,
    ct.DonGia AS DonGiaLucBan,hv.SDT FROM dbo.DANG_KY_GOI dk JOIN dbo.HOI_VIEN hv ON hv.MaHV=dk.MaHV
    JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD=dk.MaHD AND ct.MaGoi=dk.MaGoi
    WHERE hv.SDT IN ('0990000505','0990000506') ORDER BY hv.SDT;`);
  assert.equal(registrations.length, 2);
  const [a, b] = registrations;
  assert.equal(a.SoBuoiConLai, 12); assert.equal(b.SoBuoiConLai, 12);
  const [slot] = await query('Ca 17–18 từ danh mục chung', "SELECT MaCa FROM dbo.CA_DAY WHERE GioBatDau='17:00' AND GioKetThuc='18:00';");
  const ptIds = await query('PT từ hồ sơ/công tác seed chung', `SELECT ns.MaNV,ns.MaCN_HienTai,h.HangHLV
    FROM dbo.NHAN_SU ns JOIN dbo.HUAN_LUYEN_VIEN h ON h.MaHLV=ns.MaNV WHERE ns.MaNV IN (18,36) ORDER BY ns.MaNV;`);
  assert.equal(ptIds.length, 2); assert.ok(ptIds.every(p => p.MaCN_HienTai === a.MaCN));
  evidence.fixture = { memberA: a, memberB: b, ptA: ptIds[0].MaNV, ptB: ptIds[1].MaNV, maCa: slot.MaCa };
  const staff = await query('Quản lý và giám đốc từ seed chung', `SELECT ns.MaNV,ns.MaCN_HienTai,cv.TenCV
    FROM dbo.NHAN_SU ns JOIN dbo.CHUC_VU cv ON cv.MaChucVu=ns.MaChucVu
    WHERE cv.TenCV=N'GiamDoc' OR (cv.TenCV=N'QuanLy' AND ns.MaCN_HienTai=@branch)
    ORDER BY cv.TenCV,ns.MaNV;`, { branch: a.MaCN });
  const manager = staff.find(s => s.TenCV === 'QuanLy');
  const director = staff.find(s => s.TenCV === 'GiamDoc');
  assert.ok(manager && director, 'Seed chung phải có quản lý và giám đốc thật.');
  const identities = [
    { username: 'task8-vy-member-a', kind: 'HoiVien', id: a.MaHV },
    { username: 'task8-vy-member-b', kind: 'HoiVien', id: b.MaHV },
    { username: 'task8-vy-pt-a', kind: 'NhanSu', id: ptIds[0].MaNV },
    { username: 'task8-vy-pt-b', kind: 'NhanSu', id: ptIds[1].MaNV },
    { username: 'task8-vy-manager', kind: 'NhanSu', id: manager.MaNV },
    { username: 'task8-vy-director', kind: 'NhanSu', id: director.MaNV },
  ];
  for (const identity of identities) { identity.password = randomBytes(24).toString('base64url'); identity.passwordHash = await hashPassword(identity.password); }
  apiServer = createServer();
  await new Promise((accept, reject) => { apiServer.once('error', reject); apiServer.listen(0, '127.0.0.1', accept); });
  workTemp = await mkdtemp(join(tmpdir(), 'fitlife-task8-pt-chung-'));
  process.env.VITE_AUTH_MODE = 'cookie'; process.env.VITE_PT_USE_MOCK = 'false'; process.env.VITE_HUY_USE_MOCK = 'false';
  process.chdir(frontend);
  const { createServer: createViteServer } = await import(pathToFileURL(join(frontend, 'node_modules/vite/dist/node/index.js')));
  vite = await createViteServer({ root: frontend, configFile: join(frontend, 'vite.config.js'), cacheDir: join(workTemp, 'vite-cache'),
    logLevel: 'error', server: { host: '127.0.0.1', port: 0, strictPort: false, hmr: false,
      proxy: { '/api': { target: `http://127.0.0.1:${apiServer.address().port}`, changeOrigin: true } } } });
  await vite.listen();
  const origin = `http://127.0.0.1:${vite.httpServer.address().port}`;
  apiServer.on('request', createApp({
    ptRepository: createSqlPtRepository(pool, sql), checkInRepository: createCheckInRepository(pool, sql),
    memberRepository: createMemberRepository(pool, sql), banGoiRepository: createBanGoiRepository(pool, sql),
    banLeRepository: createBanLeRepository(pool, sql), baoCaoRepository: createBaoCaoRepository(pool, sql),
    sessionRepository: createSessionRepository(pool, sql),
    browserAuth: { accounts: identities.map(({ password, ...entry }) => entry), origin, secure: false },
  }));
  browser = await chromium.launch({ executablePath: process.env.PT_BROWSER_PATH || 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe', headless: true });
  async function login(identity, navigation) {
    const context = await browser.newContext({ viewport: { width: 1440, height: 1120 }, timezoneId: 'Asia/Ho_Chi_Minh', locale: 'vi-VN' });
    const page = await context.newPage(); page.setDefaultTimeout(30000);
    page.on('pageerror', error => evidence.pageErrors.push(error.message));
    page.on('request', request => { if (new URL(request.url()).pathname.startsWith('/api') && request.headers().authorization) evidence.bearerObserved = true; });
    await context.route('**/*', route => new URL(route.request().url()).hostname === '127.0.0.1' ? route.continue() : route.abort());
    await page.goto(origin, { waitUntil: 'networkidle' });
    await page.getByLabel('Tên đăng nhập').fill(identity.username); await page.getByLabel('Mật khẩu', { exact: true }).fill(identity.password);
    await posted(page, page.getByRole('button', { name: 'Đăng nhập', exact: true }), '/auth/login');
    const cookie = (await context.cookies()).find(c => c.name === 'fitlife_session');
    assert.ok(cookie?.httpOnly && cookie.sameSite === 'Strict' && cookie.path === '/api');
    await page.locator('aside nav').getByText(navigation, { exact: true }).click();
    return page;
  }
  const memberA = await login(identities[0], 'Hội Viên (KB2 & KB7)');
  const memberB = await login(identities[1], 'Hội Viên (KB2 & KB7)');
  const ptA = await login(identities[2], 'Lịch Dạy PT (KB6)');
  const ptB = await login(identities[3], 'Lịch Dạy PT (KB6)');
  await note('Bốn tài khoản đăng nhập qua form, cookie HttpOnly; danh tính lấy từ SQL chung', { memberA: a.MaHV, memberB: b.MaHV, ptA: identities[2].id, ptB: identities[3].id });
  const ownA = await api(memberA, '/pt/dang-ky'), ownB = await api(memberB, '/pt/dang-ky');
  assert.equal(ownA.status, 200); assert.equal(ownB.status, 200);
  assert.ok(ownA.body.data.every(r => r.MaHV === a.MaHV)); assert.ok(ownB.body.data.every(r => r.MaHV === b.MaHV));
  await note('Danh sách đăng ký chỉ thuộc hội viên đăng nhập', { memberA: ownA.body.data, memberB: ownB.body.data });
  await denied(memberA, `/pt/lich-day?ngayTap=${day}`, 'GET', undefined, 403);
  await denied(memberB, `/pt/ca-trong?maDK=${a.MaDK}&ngayTap=${day}`, 'GET', undefined, 404);
  await note('Sai vai trò hoặc tra đăng ký của người khác bị từ chối, SQL giữ nguyên');
  await memberA.getByTestId('booking-date').fill(day);
  await memberA.getByTestId('booking-package').selectOption(String(a.MaDK));
  async function bookUi() {
    await memberA.getByTestId(`booking-slot-${identities[2].id}-${slot.MaCa}`).check();
    return posted(memberA, memberA.getByTestId('booking-submit'), '/pt/lich-hen', 'POST', 201);
  }
  const booking = await bookUi(); const cancelledId = booking.MaLichHen;
  const initial = await state(cancelledId, 'Đặt lịch React giữ nguyên buổi');
  assert.equal(initial.TrangThai, 'DaDat'); assert.equal(initial.SoBuoiConLai, 12); assert.equal(initial.SoChiTiet, 0);
  await memberA.getByTestId(`booking-${cancelledId}`).filter({ hasText: 'DaDat' }).waitFor();
  await capture(memberA, '01-dat-lich-cookie'); await note('Đặt lịch từ React trên seed chung, chưa trừ buổi', { state: initial });
  await denied(memberB, `/pt/lich-hen/${cancelledId}/huy`, 'POST', {}, 403, '56102');
  const bookingBody = { maDK: b.MaDK, maHLV: identities[2].id, maCN: b.MaCN, ngayTap: day, maCa: slot.MaCa };
  const conflict = await denied(memberB, '/pt/lich-hen', 'POST', bookingBody, 409);
  await note('Sai chủ không hủy được; ca đã có người đặt trả 409 và SQL không đổi', { conflict });
  await posted(memberA, memberA.getByTestId(`booking-${cancelledId}`).getByRole('button', { name: 'Hủy lịch' }), `/pt/lich-hen/${cancelledId}/huy`);
  const cancelled = await state(cancelledId, 'Hủy từ React giữ số buổi');
  assert.equal(cancelled.TrangThai, 'DaHuy'); assert.equal(cancelled.SoBuoiConLai, 12);
  await memberA.getByTestId(`booking-${cancelledId}`).filter({ hasText: 'DaHuy' }).waitFor();
  await capture(memberA, '02-huy-lich-cookie'); await note('Hủy đúng hạn từ React giải phóng ca, không cộng/trừ buổi', { state: cancelled });
  const rebook = await bookUi(); const schedule = rebook.MaLichHen;
  const beforeComplete = await state(schedule, 'Trước hoàn thành');
  const scheduleB = await api(ptB, `/pt/lich-day?ngayTap=${day}`);
  assert.equal(scheduleB.status, 200); assert.ok(scheduleB.body.data.every(l => l.MaHLV === identities[3].id));
  await denied(ptB, `/pt/lich-hen/${schedule}/hoan-thanh`, 'POST', {}, 403, '58003');
  await note('PT chỉ thấy lịch của mình và không hoàn thành buổi PT khác');
  await ptA.getByTestId('pt-date').fill(day); await ptA.getByTestId(`pt-lesson-${schedule}`).click();
  await ptA.getByTestId('complete-content').fill('Task08 seed chung: squat và kiểm tra kỹ thuật');
  await ptA.getByTestId('complete-progress').fill('Đối soát qua cookie với seed Task5 chung');
  const completedResponse = await posted(ptA, ptA.getByTestId('complete-submit'), `/pt/lich-hen/${schedule}/hoan-thanh`);
  const completed = await state(schedule, 'Sau hoàn thành từ React');
  assert.equal(completed.TrangThai, 'HoanThanh'); assert.equal(completed.SoBuoiConLai, beforeComplete.SoBuoiConLai - 1);
  assert.equal(completed.SoChiTiet, 1); assert.equal(completed.SoHoaHong, 1); assert.equal(completed.MaBuoiTap, completedResponse.MaBuoiTap);
  const expectedCommission = Math.round(a.DonGiaLucBan * 0.1 / a.SoBuoiTong);
  assert.equal(completed.TienHoaHong, expectedCommission);
  await ptA.getByTestId(`pt-lesson-${schedule}`).filter({ hasText: 'HoanThanh' }).waitFor();
  await capture(ptA, '03-hoan-thanh-cookie'); await note('PT hoàn thành từ React: trừ đúng một buổi, một chi tiết/một hoa hồng theo giá bán', { state: completed, expectedCommission });
  await denied(ptA, `/pt/lich-hen/${schedule}/hoan-thanh`, 'POST', {}, 409, '58004');
  await note('Gọi hoàn thành lần hai trả 409, mọi dữ liệu nghiệp vụ giữ nguyên');
  const session = completed.MaBuoiTap;
  const measure = { maHV: a.MaHV, ngayDo: day, chieuCao: '170', canNang: '65', tyLeMoPBF: '18', khoiLuongCoSMM: '30' };
  await denied(ptB, `/pt/buoi-tap/${session}/inbody`, 'POST', measure, 403);
  await denied(ptA, `/pt/buoi-tap/${session}/inbody`, 'POST', { ...measure, maHV: b.MaHV }, 403);
  await note('InBody sai PT hoặc sai học viên bị từ chối, SQL không đổi');
  for (const [key, value] of Object.entries(measure).filter(([key]) => key !== 'maHV')) await ptA.getByTestId(`inbody-${key}`).fill(value);
  const addedResponse = await posted(ptA, ptA.getByTestId('inbody-submit'), `/pt/buoi-tap/${session}/inbody`, 'POST', 201);
  const inbody = addedResponse.MaInBody;
  const added = await state(schedule, 'Sau thêm InBody từ React');
  const [addedMeasure] = await query('Số đo sau thêm', 'SELECT MaInBody,MaHV,MaHLV,BMI,CanNang FROM dbo.CHI_SO_THE_HINH WHERE MaInBody=@inbody;', { inbody });
  assert.deepEqual(added, { ...completed, SoLanDo: 1 }); assert.equal(addedMeasure.BMI, 22.49);
  await ptA.getByTestId(`inbody-row-${inbody}`).filter({ hasText: '22.49' }).waitFor();
  await capture(ptA, '04-inbody-cookie'); await note('Thêm InBody qua React/cookie: BMI 22,49, giữ nguyên buổi và hoa hồng', { state: added, measure: addedMeasure });
  await ptA.getByTestId(`inbody-edit-${inbody}`).click(); await ptA.getByTestId('inbody-canNang').fill('68');
  await posted(ptA, ptA.getByTestId('inbody-submit'), `/pt/buoi-tap/${session}/inbody/${inbody}`, 'PUT');
  const updated = await state(schedule, 'Sau sửa InBody từ React');
  const [updatedMeasure] = await query('Số đo sau sửa', 'SELECT MaInBody,MaHV,MaHLV,BMI,CanNang FROM dbo.CHI_SO_THE_HINH WHERE MaInBody=@inbody;', { inbody });
  assert.deepEqual(updated, added); assert.equal(updatedMeasure.BMI, 23.53); assert.equal(updatedMeasure.CanNang, 68);
  await ptA.getByTestId(`inbody-row-${inbody}`).filter({ hasText: '23.53' }).waitFor();
  await capture(ptA, '05-sua-inbody-cookie'); await note('Sửa cùng InBody qua React/cookie: BMI 23,53, không tạo thêm buổi/hoa hồng/lần đo', { state: updated, measure: updatedMeasure });
  await verifyPtExtensions({ memberA, memberB, ptA, ptB, a, b, day, session, schedule,
    ptId: identities[2].id, identities, login, api, denied, query, note, state, capture, posted });
  const raceDay = new Date(day + 'T00:00:00Z'); raceDay.setUTCDate(raceDay.getUTCDate() + 1);
  const raceDate = raceDay.toISOString().slice(0, 10);
  const beforeRace = await snapshot('Trước hai cookie tranh ca');
  const race = await Promise.all([
    api(memberA, '/pt/lich-hen', 'POST', { ...bookingBody, maDK: a.MaDK, ngayTap: raceDate }),
    api(memberB, '/pt/lich-hen', 'POST', { ...bookingBody, ngayTap: raceDate }),
  ]);
  assert.deepEqual(race.map(r => r.status).sort(), [201, 409]);
  const afterRace = await snapshot('Sau hai cookie tranh ca');
  assert.deepEqual(afterRace.DangKy, beforeRace.DangKy);
  const raceRows = await query('Đối soát ca đồng thời cookie', `SELECT MaLichHen,MaHV,MaHLV,MaDK,TrangThai FROM dbo.LICH_HEN_PT
    WHERE MaHLV=@pt AND MaCa=@slot AND NgayTap=@day AND TrangThai<>N'DaHuy';`, { pt: identities[2].id, slot: slot.MaCa, day: raceDate });
  assert.equal(raceRows.length, 1);
  await note('Hai phiên cookie đồng thời tranh một PT/ngày/ca: một 201, một 409; một lịch và không trừ buổi', { responses: race.map(r => ({ status: r.status, code: r.body.error?.code })), rows: raceRows });
  assert.equal(evidence.bearerObserved, false); assert.deepEqual(evidence.pageErrors, []);
  await note('Không dùng Bearer và không có lỗi JavaScript ở các màn đã thử');
  const sourcePaths = [
    'sql/01-schema/Final.sql','scripts/nap-task5-chung.ps1','scripts/test-task8-pt-seed-chung.ps1','web/backend/test/pt-seed-chung-browser.mjs',
    'web/backend/src/app.mjs','web/backend/src/modules/auth/browser-session.mjs','web/backend/src/modules/auth/accounts.mjs','web/backend/src/db/session-repository.mjs',
    'web/backend/src/modules/pt/router.mjs','web/backend/src/modules/pt/repository.mjs','web/backend/src/modules/pt/errors.mjs','web/backend/src/modules/pt/validation.mjs',
    'web/frontend/src/features/hoi-vien/DatLichPTTab.jsx','web/frontend/src/features/hoi-vien/api-pt.js','web/frontend/src/features/pt/PtPage.jsx',
    'web/frontend/src/features/pt/api.js','web/frontend/src/features/pt/client.js','web/frontend/src/features/auth-mode.js',
    'web/backend/test/pt-extensions-browser.mjs','web/frontend/src/features/pt/PtExtensionTabs.jsx',
    'web/frontend/src/features/pt/MucTieuTapLuyenTab.jsx','web/frontend/src/features/hoi-vien/HoiVienPage.jsx',
    'web/frontend/src/features/bao-cao/BaoCaoPage.jsx','sql/04-procedure-function/task7-truy-van-pt.sql',
    'sql/04-procedure-function/task7-muc-tieu-pt.sql','web/backend/src/modules/pt/quyen-service-pt.sql',
    'sql/04-procedure-function/sp-dat-lich-hen-pt.sql','sql/04-procedure-function/sp-huy-lich-hen-pt.sql',
    'sql/04-procedure-function/sp-hoan-thanh-buoi-pt.sql','sql/04-procedure-function/sp-luu-inbody.sql','sql/05-trigger/task7-bao-ve-pt.sql',
  ];
  evidence.sourceFiles = await Promise.all(sourcePaths.map(async path => ({ path, sha256: digest(await readFile(join(repo, path))) })));
  evidence.status = 'PASS'; evidence.completedUTC = new Date().toISOString(); await save();
  await writeFile(join(output, 'manifest.json'), JSON.stringify({ status: evidence.status, database, sqlServer: evidence.sqlServer,
    cases: evidence.cases.length, sqlQueries: evidence.queries.length, screenshots: evidence.captures.length,
    files: ['doi-soat-sql.json','runner.log','cleanup.json',...evidence.captures.map(c => c.file)], sourceFiles: evidence.sourceFiles }, null, 2) + '\n');
  console.log(`PASS tổng: ${evidence.cases.length} ca, ${evidence.queries.length} truy vấn SQL, ${evidence.captures.length} ảnh.`);
} catch (error) {
  evidence.status = 'FAIL'; evidence.error = { name: error.name, message: error.message, stack: error.stack }; await save(); throw error;
} finally {
  await browser?.close(); await vite?.close();
  if (apiServer?.listening) { apiServer.closeAllConnections(); await new Promise(resolve => apiServer.close(resolve)); }
  await pool?.close(); process.chdir(originalCwd);
  for (const [name, value] of [['VITE_AUTH_MODE',previousAuthMode],['VITE_PT_USE_MOCK',previousPtMock],['VITE_HUY_USE_MOCK',previousHuyMock]]) {
    if (value === undefined) delete process.env[name]; else process.env[name] = value;
  }
  if (workTemp) { assert.ok(resolve(workTemp).startsWith(resolve(tmpdir()) + sep)); assert.ok(relative(tmpdir(), workTemp).startsWith('fitlife-task8-pt-chung-')); await rm(workTemp, { recursive: true, force: true }); }
  console.log('PASS cleanup: API/Vite/Edge/pool/cache của lượt chạy đã đóng và dọn.');
}
