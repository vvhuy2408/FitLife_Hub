// Chạy qua scripts/test-task8-pt.ps1 -CaptureUi, trên đúng CSDL GUID của lượt thử.
// Token chỉ ở bộ nhớ. Chỉ công bố ảnh sau khi truy vấn SQL đã xác minh từng bước.
import assert from 'node:assert/strict';
import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { createServer } from 'node:http';
import { mkdir, readFile, writeFile, copyFile, rm, lstat } from 'node:fs/promises';
import { dirname, resolve, relative, isAbsolute, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';
import { createServer as createViteServer } from '../../frontend/node_modules/vite/dist/node/index.js';
import { connectDatabase } from '../src/db/database.mjs';
import { createApp } from '../src/app.mjs';
import { createSqlPtRepository } from '../src/modules/pt/repository.mjs';

const repoRoot = resolve(dirname(fileURLToPath(import.meta.url)), '../../..');
const originalCwd = process.cwd();
const frontendRoot = join(repoRoot, 'web/frontend');
const tempRoot = join(repoRoot, 'docs/bao-cao/images/tmp');
const runTemp = join(tempRoot, `task8-vy-${randomUUID()}`);
const output = resolve(process.env.PT_EVIDENCE_DIR ?? '');
const artifactTemp = join(runTemp, 'artifacts');
function isWithin(parent, child) {
  const path = relative(parent, child);
  return path !== '' && !path.startsWith('..') && !isAbsolute(path);
}
assert.ok(process.env.PT_EVIDENCE_DIR, 'Cần thư mục bằng chứng từ runner PowerShell.');
assert.ok(isWithin(repoRoot, output), 'Thư mục bằng chứng phải nằm trong repository.');
assert.match(process.env.MSSQL_DATABASE ?? '', /^FitLife_Task8_PT_Test_[a-f0-9]{32}$/);
const fixture = JSON.parse(process.env.PT_TEST_FIXTURE ?? 'null');
assert.ok(fixture, 'Cần fixture từ runner PowerShell.');
for (const name of ['maHV', 'maHLV', 'maDK', 'maCN', 'maCa']) {
  assert.ok(Number.isSafeInteger(fixture[name]) && fixture[name] > 0, `Fixture ${name} hợp lệ`);
}
// Ngày riêng tránh đụng lịch đã tạo trong bộ HTTP trước đó, không sửa dữ liệu để chụp ảnh.
const teachingDay = new Date(`${fixture.ngayTap}T00:00:00Z`);
teachingDay.setUTCDate(teachingDay.getUTCDate() + 1);
const day = teachingDay.toISOString().slice(0, 10);
const evidence = {
  createdAtUTC: new Date().toISOString(),
  timezone: 'Asia/Saigon',
  source: 'Final.sql và SP/trigger PT trong working tree; fixture tổng hợp trong CSDL GUID local.',
  scope: 'Giao diện đặt lịch/PT/InBody của Vỹ; ảnh cắt khỏi khung tài khoản và phân hệ còn mock. Không phải seed chung hoặc benchmark.',
  database: process.env.MSSQL_DATABASE,
  odbcDriver: process.env.MSSQL_ODBC_DRIVER || 'ODBC Driver 17 for SQL Server',
  fixture: { ...fixture, ngayTapUi: day },
  queries: [], stages: [], images: [],
};
const sourceFiles = [
  'sql/01-schema/Final.sql',
  ...['sp-dat-lich-hen-pt.sql', 'sp-huy-lich-hen-pt.sql', 'sp-hoan-thanh-buoi-pt.sql', 'sp-luu-inbody.sql',
    'sp-gui-danh-gia-pt.sql', 'task7-truy-van-pt.sql', 'task7-muc-tieu-pt.sql', 'task7-quyen-pt.sql']
    .map((name) => `sql/04-procedure-function/${name}`),
  'sql/05-trigger/task7-bao-ve-pt.sql',
  'web/backend/src/modules/pt/quyen-service-pt.sql',
  ...['app.mjs', 'server.mjs', 'middleware/auth.mjs', 'db/database.mjs', 'modules/pt/router.mjs', 'modules/pt/repository.mjs', 'modules/pt/validation.mjs', 'modules/pt/errors.mjs']
    .map((name) => `web/backend/src/${name}`),
  'web/frontend/src/features/hoi-vien/DatLichPTTab.jsx',
  'web/frontend/src/features/hoi-vien/api-pt.js',
  'web/frontend/src/features/pt/PtPage.jsx',
  'web/frontend/src/features/pt/api.js',
  'web/frontend/src/features/pt/client.js',
  'web/frontend/vite.config.js',
  'scripts/test-task8-pt.ps1',
  'web/backend/test/sql-integration.test.mjs',
  'web/backend/test/ui-sql-evidence.mjs',
];
let pool;
let sql;
let api;
let vite;
let browserContext;
let tempCreated = false;
const pageErrors = [];

async function query(label, body, params = {}) {
  const request = pool.request();
  for (const [name, value] of Object.entries(params)) request.input(name, sql.Int, value);
  const result = await request.query(body);
  const rows = result.recordset;
  evidence.queries.push({ label, queriedAtUTC: new Date().toISOString(), sql: body, parameters: params, rows });
  return rows;
}
const stateSql = `SELECT l.MaLichHen,l.MaDK,l.MaHV,l.MaHLV,l.MaCN,
  CONVERT(CHAR(10),l.NgayTap,23) AS NgayTap,l.TrangThai,d.SoBuoiTong,d.SoBuoiConLai,
  b.MaBuoiTap,b.NoiDungTap,b.GhiChuTienDo,
  (SELECT COUNT(*) FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen=l.MaLichHen) AS SoChiTiet,
  (SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=b.MaBuoiTap) AS SoHoaHong,
  (SELECT SUM(SoTienHoaHong) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=b.MaBuoiTap) AS TienHoaHong,
  (SELECT COUNT(*) FROM dbo.CHI_SO_THE_HINH WHERE MaBuoiTap=b.MaBuoiTap) AS SoLanDo
  FROM dbo.LICH_HEN_PT l JOIN dbo.DANG_KY_GOI d ON d.MaDK=l.MaDK
  LEFT JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaLichHen=l.MaLichHen
  WHERE l.MaLichHen=@lich;`;
const inBodySql = `SELECT MaInBody,MaBuoiTap,MaHV,MaHLV,CONVERT(CHAR(10),NgayDo,23) AS NgayDo,
  ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM,BMI,GhiChu
  FROM dbo.CHI_SO_THE_HINH WHERE MaBuoiTap=@buoi ORDER BY MaInBody;`;
async function state(label, schedule) {
  const rows = await query(label, stateSql, { lich: schedule });
  assert.equal(rows.length, 1);
  return rows[0];
}
async function capture(page, testId, filename, stage) {
  await page.locator(`[data-testid="${testId}"]`).screenshot({ path: join(artifactTemp, filename), animations: 'disabled' });
  const hash = createHash('sha256').update(await readFile(join(artifactTemp, filename))).digest('hex');
  evidence.images.push({ file: filename, sha256: hash, capturedAtUTC: new Date().toISOString(), verifiedStage: stage });
}
async function clickAndRead(page, button, method, suffix) {
  const responsePromise = page.waitForResponse((r) => r.request().method() === method && new URL(r.url()).pathname.endsWith(suffix));
  await button.click();
  const response = await responsePromise;
  return { status: response.status(), body: await response.json() };
}
async function createPage(token, sidebarName) {
  const page = await browserContext.newPage();
  page.on('pageerror', (error) => pageErrors.push(error.message));
  await page.addInitScript((value) => sessionStorage.setItem('fitlife.pt.token', value), token);
  await page.goto(`http://127.0.0.1:${vite.httpServer.address().port}`, { waitUntil: 'networkidle' });
  await page.getByRole('button', { name: sidebarName }).click();
  return page;
}
async function waitText(locator, text) {
  await locator.filter({ hasText: text }).waitFor({ state: 'visible' });
}

try {
  await mkdir(artifactTemp, { recursive: true });
  tempCreated = true;
  ({ pool, sql } = await connectDatabase());
  evidence.sourceFiles = await Promise.all(sourceFiles.map(async (path) => ({
    path, sha256: createHash('sha256').update(await readFile(join(repoRoot, path))).digest('hex'),
  })));
  const [metadata] = await query('Môi trường SQL', `SELECT CONVERT(NVARCHAR(128),SERVERPROPERTY('ProductVersion')) AS ProductVersion,
    CONVERT(NVARCHAR(128),SERVERPROPERTY('Edition')) AS Edition,
    (SELECT compatibility_level FROM sys.databases WHERE name=DB_NAME()) AS CompatibilityLevel;`);
  assert.match(metadata.ProductVersion, /^16\./);
  assert.equal(metadata.CompatibilityLevel, 160);
  evidence.sqlServer = metadata;
  const [baseline] = await query('Đăng ký trước khi chạy giao diện', `SELECT d.MaDK,d.MaHV,d.SoBuoiTong,d.SoBuoiConLai,
    ct.DonGia AS DonGiaLucBan,cs.TyLeHoaHong
    FROM dbo.DANG_KY_GOI d JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD=d.MaHD AND ct.MaGoi=d.MaGoi
    JOIN dbo.CHINH_SACH_HOA_HONG cs ON cs.MaCN=d.MaCN AND cs.LoaiGoi=N'GoiPT'
    WHERE d.MaDK=@dk;`, { dk: fixture.maDK });
  assert.ok(baseline.SoBuoiConLai >= 1);
  evidence.baseline = baseline;
  const tokens = { member: randomBytes(32).toString('hex'), pt: randomBytes(32).toString('hex') };
  const identities = [
    { tokenHash: createHash('sha256').update(tokens.member).digest('hex'), role: 'HoiVien', maHV: fixture.maHV },
    { tokenHash: createHash('sha256').update(tokens.pt).digest('hex'), role: 'PT', maHLV: fixture.maHLV },
  ];
  api = createServer(createApp({ repository: createSqlPtRepository(pool, sql), identities }));
  await new Promise((accept, reject) => { api.once('error', reject); api.listen(0, '127.0.0.1', accept); });
  process.env.VITE_AUTH_MODE = 'token';
  process.env.VITE_PT_USE_MOCK = 'false';
  // Tailwind/PostCSS dùng cwd để tìm cấu hình; các đường dẫn dữ liệu đều tuyệt đối.
  process.chdir(frontendRoot);
  vite = await createViteServer({
    root: frontendRoot, configFile: join(frontendRoot, 'vite.config.js'), cacheDir: join(runTemp, 'vite-cache'),
    logLevel: 'error', server: { host: '127.0.0.1', port: 0, strictPort: false,
      proxy: {
        '/api/pt': { target: `http://127.0.0.1:${api.address().port}`, changeOrigin: true },
        '/api': { target: `http://127.0.0.1:${api.address().port}`, changeOrigin: true },
      } },
  });
  await vite.listen();
  browserContext = await chromium.launchPersistentContext(join(runTemp, 'browser-profile'), {
    executablePath: process.env.PT_BROWSER_PATH || 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
    headless: true, viewport: { width: 1600, height: 1200 }, deviceScaleFactor: 1,
    locale: 'vi-VN', timezoneId: 'Asia/Ho_Chi_Minh',
  });
  browserContext.setDefaultTimeout(20_000);
  browserContext.setDefaultNavigationTimeout(30_000);

  const member = await createPage(tokens.member, /^Hội Viên \(KB2 & KB7\)/);
  await member.getByTestId('booking-date').fill(day);
  await member.getByTestId('booking-package').selectOption(String(fixture.maDK));
  await member.getByTestId(`booking-slot-${fixture.maHLV}-${fixture.maCa}`).check();
  const booking = await clickAndRead(member, member.getByTestId('booking-submit'), 'POST', '/api/pt/lich-hen');
  assert.equal(booking.status, 201, JSON.stringify(booking.body));
  const schedule = booking.body.data.MaLichHen;
  const booked = await state('Sau đặt lịch qua React', schedule);
  assert.equal(booked.TrangThai, 'DaDat');
  assert.equal(booked.MaHV, fixture.maHV);
  assert.equal(booked.MaHLV, fixture.maHLV);
  assert.equal(booked.SoBuoiConLai, baseline.SoBuoiConLai);
  assert.equal(booked.SoChiTiet, 0);
  assert.equal(booked.SoHoaHong, 0);
  await waitText(member.getByTestId(`booking-${schedule}`), 'DaDat');
  evidence.stages.push({ step: 'Đặt lịch', http: booking.status, state: booked, verifiedAtUTC: new Date().toISOString() });
  await capture(member, 'pt-booking', '01-dat-lich.png', 'Đặt lịch');
  console.log(`PASS UI/SQL: đặt lịch ${schedule}, DaDat, số buổi giữ ${booked.SoBuoiConLai}; đã chụp ảnh sau đối soát SQL.`);

  const pt = await createPage(tokens.pt, /^Lịch Dạy PT \(KB6\)/);
  await pt.getByTestId('pt-date').fill(day);
  await pt.getByTestId(`pt-lesson-${schedule}`).click();
  await pt.getByTestId('complete-content').fill('Bản nháp của lịch trước khi đổi ngày');
  await pt.getByTestId('complete-progress').fill('Không được mang tiến độ này sang lựa chọn mới');
  const emptyDate = new Date(`${day}T00:00:00Z`);
  emptyDate.setUTCDate(emptyDate.getUTCDate() + 1);
  const emptyDay = emptyDate.toISOString().slice(0, 10);
  const emptyScheduleResponse = pt.waitForResponse((response) => {
    const url = new URL(response.url());
    return response.request().method() === 'GET' && url.pathname === '/api/pt/lich-day' && url.searchParams.get('ngayTap') === emptyDay;
  });
  await pt.getByTestId('pt-date').fill(emptyDay);
  const emptySchedule = await emptyScheduleResponse;
  assert.equal(emptySchedule.status(), 200);
  assert.deepEqual((await emptySchedule.json()).data, [], 'Ngày riêng chưa có lịch dạy');
  await pt.waitForFunction(() => {
    const content = document.querySelector('[data-testid="complete-content"]');
    const progress = document.querySelector('[data-testid="complete-progress"]');
    return content?.disabled && progress?.disabled && content.value === '' && progress.value === '';
  });
  await pt.getByTestId('pt-date').fill(day);
  await pt.getByTestId(`pt-lesson-${schedule}`).click();
  assert.equal(await pt.getByTestId('complete-content').inputValue(), '', 'Chọn lại lịch không mang nội dung bản nháp cũ');
  assert.equal(await pt.getByTestId('complete-progress').inputValue(), '', 'Chọn lại lịch không mang tiến độ bản nháp cũ');
  console.log('PASS UI: đổi sang ngày trống rồi chọn lại lịch đã xóa bản nháp nội dung và tiến độ.');
  await pt.getByTestId('complete-content').fill('Tập chân và kiểm tra kỹ thuật squat');
  await pt.getByTestId('complete-progress').fill('Hoàn thành buổi tập; theo dõi số đo InBody sau buổi.');
  const completedResponse = await clickAndRead(pt, pt.getByTestId('complete-submit'), 'POST', `/lich-hen/${schedule}/hoan-thanh`);
  assert.equal(completedResponse.status, 200, JSON.stringify(completedResponse.body));
  const session = completedResponse.body.data.MaBuoiTap;
  const completed = await state('Sau PT xác nhận hoàn thành qua React', schedule);
  assert.equal(completed.TrangThai, 'HoanThanh');
  assert.equal(completed.MaBuoiTap, session);
  assert.equal(completed.SoBuoiConLai, baseline.SoBuoiConLai - 1);
  assert.equal(completed.SoChiTiet, 1);
  assert.equal(completed.SoHoaHong, 1);
  const n = baseline.SoBuoiTong - baseline.SoBuoiConLai + 1;
  const theoretical = baseline.DonGiaLucBan * baseline.TyLeHoaHong / 100;
  const commission = Math.round(theoretical * n / baseline.SoBuoiTong) - Math.round(theoretical * (n - 1) / baseline.SoBuoiTong);
  assert.equal(completed.TienHoaHong, commission);
  await waitText(pt.getByTestId(`pt-lesson-${schedule}`), 'HoanThanh');
  await waitText(pt.getByTestId(`pt-lesson-${schedule}`), `Còn ${completed.SoBuoiConLai} buổi`);
  evidence.stages.push({ step: 'PT hoàn thành', http: completedResponse.status, state: completed,
    expectedCommission: commission, verifiedAtUTC: new Date().toISOString() });
  await capture(pt, 'pt-workspace', '02-hoan-thanh.png', 'PT hoàn thành');
  console.log(`PASS UI/SQL: buổi ${session}, ${baseline.SoBuoiConLai}->${completed.SoBuoiConLai}, một chi tiết/một hoa hồng ${commission}đ.`);

  for (const [key, value] of Object.entries({ ngayDo: day, chieuCao: '170', canNang: '65', tyLeMoPBF: '18', khoiLuongCoSMM: '30', ghiChu: 'Đo sau buổi tập PT, dữ liệu thử local.' })) {
    await pt.getByTestId(`inbody-${key}`).fill(value);
  }
  const addedResponse = await clickAndRead(pt, pt.getByTestId('inbody-submit'), 'POST', `/buoi-tap/${session}/inbody`);
  assert.equal(addedResponse.status, 201, JSON.stringify(addedResponse.body));
  const inbody = addedResponse.body.data.MaInBody;
  const afterAdd = await state('Sau thêm InBody qua React', schedule);
  const [added] = await query('Số đo sau thêm InBody', inBodySql, { buoi: session });
  assert.deepEqual(afterAdd, { ...completed, SoLanDo: 1 });
  assert.equal(added.MaInBody, inbody);
  assert.equal(added.MaHV, fixture.maHV);
  assert.equal(added.MaHLV, fixture.maHLV);
  assert.equal(added.CanNang, 65);
  assert.equal(added.BMI, 22.49);
  await waitText(pt.getByTestId(`inbody-row-${inbody}`), '22.49');
  evidence.stages.push({ step: 'Thêm InBody', http: addedResponse.status, state: afterAdd, inBody: added, verifiedAtUTC: new Date().toISOString() });
  await capture(pt, 'pt-workspace', '03-inbody.png', 'Thêm InBody');
  console.log(`PASS UI/SQL: InBody ${inbody}, BMI 22.49; số buổi/chi tiết/hoa hồng không đổi.`);

  await pt.getByTestId(`inbody-edit-${inbody}`).click();
  await pt.getByTestId('inbody-canNang').fill('68');
  const updatedResponse = await clickAndRead(pt, pt.getByTestId('inbody-submit'), 'PUT', `/buoi-tap/${session}/inbody/${inbody}`);
  assert.equal(updatedResponse.status, 200, JSON.stringify(updatedResponse.body));
  const afterUpdate = await state('Sau sửa InBody qua React', schedule);
  const updatedRows = await query('Số đo sau sửa InBody', inBodySql, { buoi: session });
  assert.equal(updatedRows.length, 1);
  const [updated] = updatedRows;
  assert.deepEqual(afterUpdate, afterAdd);
  assert.equal(updated.MaInBody, inbody);
  assert.equal(updated.CanNang, 68);
  assert.equal(updated.BMI, 23.53);
  await waitText(pt.getByTestId(`inbody-row-${inbody}`), '23.53');
  evidence.stages.push({ step: 'Sửa InBody', http: updatedResponse.status, state: afterUpdate, inBody: updated, verifiedAtUTC: new Date().toISOString() });
  await capture(pt, 'pt-workspace', '04-sua-inbody.png', 'Sửa InBody');
  assert.deepEqual(pageErrors, [], 'Không có lỗi JavaScript trong các trang đã thử.');
  evidence.pageErrors = pageErrors;
  evidence.completedAtUTC = new Date().toISOString();
  await writeFile(join(artifactTemp, 'doi-soat-sql.json'), JSON.stringify(evidence, null, 2) + '\n', 'utf8');
  const runDate = new Intl.DateTimeFormat('sv-SE', { timeZone: 'Asia/Ho_Chi_Minh' }).format(new Date(evidence.createdAtUTC));
  const number = (value) => new Intl.NumberFormat('vi-VN', { maximumFractionDigits: 2 }).format(value);
  const logLink = relative(output, join(repoRoot, 'web/backend/test/ket-qua-tich-hop.txt')).replaceAll('\\', '/');
  const tableRow = (label, status, current, measure) => `| ${label} | ${status} | \`${current.TrangThai}\` | ${current.SoBuoiConLai} | ${current.SoChiTiet} | ${current.SoHoaHong} | ${current.TienHoaHong == null ? '—' : number(current.TienHoaHong)} | ${current.SoLanDo} | ${measure ? number(measure.BMI) : '—'} |`;
  const resultMarkdown = `# Task 8 — Vỹ: kết quả thử local ngày ${runDate}

Đã chạy React → API Node.js → SQL Server thật: bộ HTTP đạt **16/16 ca con** (Node tính cả ca cha là **17/17**), bộ giao diện đạt **4/4 bước**. Mỗi ảnh được chụp sau khi truy vấn SQL trực tiếp và kiểm tra kết quả tương ứng đã đạt.

## Môi trường và phạm vi

- SQL Server ${metadata.ProductVersion}, ${metadata.Edition}, compatibility ${metadata.CompatibilityLevel}; Windows Authentication, ${evidence.odbcDriver}.
- CSDL thử: \`${evidence.database}\`. Nguồn là DDL/SP/trigger trong working tree và fixture tổng hợp; không phải seed chung hoặc benchmark. Chưa kiểm thử HTTP qua SQL service login thật.
- Ngày chạy theo giờ Việt Nam: **${runDate}**; ngày tập/ngày đo của ca UI: **${day}**. SQL hiện chưa quy định giờ sớm nhất được hoàn thành; ca này minh họa giao dịch, không kiểm chứng ràng buộc mốc giờ hoàn thành.
- UI chạy sau bộ HTTP trên cùng CSDL thử; số buổi trước UI được đọc trực tiếp là **${baseline.SoBuoiConLai}**, có thể khác giữa các lượt do hai HTTP tranh ca.
- Ảnh chỉ gồm màn đặt lịch và màn PT của Vỹ. Khung tài khoản và các phân hệ còn dùng mock không nằm trong ảnh.

## Kết quả đã đối soát SQL

Mã dùng trong ca UI: \`MaHV=${fixture.maHV}\`, \`MaHLV=${fixture.maHLV}\`, \`MaDK=${fixture.maDK}\`, \`MaLichHen=${schedule}\`, \`MaBuoiTap=${session}\`, \`MaInBody=${inbody}\`.

| Bước | HTTP | Trạng thái lịch | Buổi còn lại | Chi tiết buổi | Dòng hoa hồng | Tiền hoa hồng (đ) | Lần đo | BMI |
| :--- | ---: | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
${tableRow('Đặt lịch', booking.status, booked)}
${tableRow('PT hoàn thành', completedResponse.status, completed)}
${tableRow('Thêm InBody', addedResponse.status, afterAdd, added)}
${tableRow('Sửa InBody', updatedResponse.status, afterUpdate, updated)}

Đặt lịch giữ nguyên số buổi. Hoàn thành trừ đúng một buổi, tạo một chi tiết và một khoản hoa hồng. Thêm số đo ${number(added.ChieuCao)} cm/${number(added.CanNang)} kg cho BMI ${number(added.BMI)}; sửa cùng mã lần đo thành ${number(updated.CanNang)} kg cho BMI ${number(updated.BMI)}. Hai thao tác InBody giữ nguyên số buổi, chi tiết và hoa hồng.

Giá bán trước voucher trong hóa đơn là **${number(baseline.DonGiaLucBan)}đ/${baseline.SoBuoiTong} buổi**, tỷ lệ hoa hồng **${number(baseline.TyLeHoaHong)}%**. Đây là buổi hoàn thành thứ **${n}** của đăng ký: khoản buổi = \`ROUND(${n} × ${theoretical} / ${baseline.SoBuoiTong}) − ROUND(${n - 1} × ${theoretical} / ${baseline.SoBuoiTong})\` = **${number(commission)}đ**.${n === 2 ? ' Cụ thể, 16.667 − 8.333 = 8.334đ; chênh một đồng do làm tròn lũy kế.' : ''}

Bộ HTTP còn kiểm tra trùng ca (một 201/một 409), sai quyền/chủ thể, hủy đúng hạn, gọi hoàn thành lặp và dữ liệu không đổi khi bị từ chối. Chi tiết ở [log HTTP và UI](${logLink}); truy vấn, tham số, kết quả thực, thời điểm xác minh/chụp và SHA-256 ảnh/mã nguồn ở [JSON đối soát SQL](doi-soat-sql.json).

## Ảnh dùng cho báo cáo

1. [Đặt lịch thành công, chưa trừ buổi](01-dat-lich.png).
2. [PT xác nhận hoàn thành, số buổi và mã buổi đã tải lại từ SQL](02-hoan-thanh.png).
3. [Thêm InBody, BMI ${number(added.BMI)}](03-inbody.png).
4. [Sửa cùng lần đo, BMI ${number(updated.BMI)}](04-sua-inbody.png).

Runner dọn API/Vite/trình duyệt, profile/cache/ảnh trung gian và CSDL GUID trong các khối \`finally\`. Kết quả dọn thực tế được ghi ở cuối log; ảnh và kết quả thử được giữ lại.
`;
  await writeFile(join(artifactTemp, 'ket-qua-thu.md'), resultMarkdown, 'utf8');
  await mkdir(output, { recursive: true });
  for (const filename of [...evidence.images.map((entry) => entry.file), 'doi-soat-sql.json', 'ket-qua-thu.md']) {
    await copyFile(join(artifactTemp, filename), join(output, filename));
  }
  console.log(`PASS UI/SQL: sửa cùng InBody ${inbody}, BMI 23.53; đã lưu 4 ảnh, JSON đối soát SQL và ket-qua-thu.md.`);
  console.log(`Bằng chứng: ${relative(repoRoot, output).replaceAll('\\', '/')}`);
} finally {
  try { await browserContext?.close(); }
  finally {
    try { await vite?.close(); }
    finally {
      try {
        if (api?.listening) {
          await new Promise((accept, reject) => {
            api.close((error) => error ? reject(error) : accept());
            api.closeAllConnections();
          });
        }
      } finally {
        try { await pool?.close(); }
        finally {
          process.chdir(originalCwd);
          if (tempCreated) {
            assert.ok(isWithin(tempRoot, runTemp), 'Từ chối xóa đường dẫn ngoài thư mục tạm.');
            assert.equal((await lstat(runTemp)).isSymbolicLink(), false, 'Từ chối xóa thư mục tạm là symlink.');
            await rm(runTemp, { recursive: true, force: false, maxRetries: 5, retryDelay: 200 });
            console.log('PASS: đã đóng API/Vite/trình duyệt và xóa profile/cache/ảnh trung gian của lượt thử.');
          }
        }
      }
    }
  }
}
