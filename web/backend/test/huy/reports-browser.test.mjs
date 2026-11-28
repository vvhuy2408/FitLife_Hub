import assert from 'node:assert/strict';
import test from 'node:test';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';
import { createServer } from '../../../frontend/node_modules/vite/dist/node/index.js';
import { registrationFixture } from './registration-fixture.mjs';

test('CN04/05 Edge + seed chung: quản lý lọc giờ, phân trang và xem danh sách chăm sóc đúng chi nhánh', { timeout: 120000 }, async () => {
  const origin = 'http://127.0.0.1:5193', oldCwd = process.cwd(), oldMode = process.env.VITE_AUTH_MODE;
  process.env.VITE_AUTH_MODE = 'login';
  let f, vite, browser;
  const output = new URL('../../.local/cn04-cn05-shared-seed/', import.meta.url);
  try {
    f = await registrationFixture({ origin, sharedSeed: true, withReports: true });
    const d = f.reportsData;
    await f.query(`INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi,GioVao) SELECT ${d.CheckInA},1,${d.Gate1},DATEADD(SECOND,value,DATEADD(HOUR,11,CONVERT(DATETIME2(0),'${d.NgayVN}'))) FROM GENERATE_SERIES(1,53)`);
    const expected = (await f.query(`SELECT COUNT(*) N,COUNT(DISTINCT MaHV) H FROM dbo.LICH_SU_CHECKIN WHERE MaCN=1 AND GioVao>=DATEADD(HOUR,10,CONVERT(DATETIME2(0),'${d.NgayVN}')) AND GioVao<DATEADD(HOUR,13,CONVERT(DATETIME2(0),'${d.NgayVN}'))`))[0];
    const snapshot = async () => (await f.query('SELECT COUNT(*) N,CHECKSUM_AGG(BINARY_CHECKSUM(*)) H FROM dbo.LICH_SU_CHECKIN'))[0];
    const before = await snapshot();
    process.chdir(fileURLToPath(new URL('../../../frontend/', import.meta.url)));
    vite = await createServer({ root: process.cwd(), server: { host: '127.0.0.1', port: 5193, strictPort: true, proxy: { '/api': { target: f.baseUrl, changeOrigin: true } } } });
    await vite.listen();
    browser = await chromium.launch({ executablePath: process.env.CN01_BROWSER_PATH || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', headless: true });
    const page = await browser.newPage({ viewport: { width: 1440, height: 1080 } });
    const errors = []; page.on('pageerror', e => errors.push(e.message));
    await page.goto(origin);
    await page.getByLabel('Tên đăng nhập').fill(f.credentials.managerUsername);
    await page.getByLabel('Mật khẩu', { exact: true }).fill(f.credentials.managerPassword);
    await page.getByRole('button', { name: 'Đăng nhập', exact: true }).click();
    await page.getByRole('button', { name: 'Kiểm Soát Cổng (KB1)' }).click();
    await page.getByRole('button', { name: 'DS Check-in & Cảnh báo (CN04, CN05)', exact: true }).click();
    const attendance = page.getByRole('region', { name: 'CN04 danh sách check-in' }), care = page.getByRole('region', { name: 'CN05 hội viên cần chăm sóc' });
    await care.getByText('C405 PT 3 buổi CN1 hồ sơ CN2', { exact: false }).waitFor();
    assert.equal(await care.getByText('C405 PT CN2 hồ sơ CN1', { exact: false }).count(), 0);
    assert.equal(await care.getByText('C405 Trọn gói hồ sơ CN2', { exact: false }).count(), 0);
    assert.equal(await care.getByText('C405 Chưa từng đến đúng 30', { exact: false }).count(), 0);
    await care.getByText('C405 Chưa từng đến 31', { exact: false }).waitFor();
    await page.getByLabel('Ngày check-in', { exact: true }).fill(d.NgayVN);
    await page.getByLabel('Check-in từ giờ', { exact: true }).selectOption('17');
    await page.getByLabel('Check-in đến giờ', { exact: true }).selectOption('20');
    const response = page.waitForResponse(r => r.url().includes('/api/check-in/theo-gio?') && r.url().includes('tuGio=17') && r.url().includes('trang=1'));
    await page.getByRole('button', { name: 'Xem check-in', exact: true }).click();
    const result = await response; assert.equal(result.status(), 200); const data = (await result.json()).data;
    assert.equal(data.TongLuot, expected.N); assert.equal(data.TongHoiVien, expected.H);
    await attendance.getByText(`${expected.N} lượt vào`, { exact: true }).waitFor();
    await attendance.getByRole('img', { name: 'Phân bố lượt check-in theo giờ' }).waitFor();
    assert.equal(await attendance.locator('tbody tr').count(), 50);
    const next = page.waitForResponse(r => r.url().includes('/api/check-in/theo-gio?') && r.url().includes('trang=2'));
    await attendance.getByRole('button', { name: 'Check-in: trang sau', exact: true }).click();
    assert.equal((await next).status(), 200);
    await attendance.getByText('Trang 2/2 · tối đa 50 dòng/trang', { exact: true }).waitFor();
    assert.equal(await attendance.locator('tbody tr').count(), expected.N - 50);
    await mkdir(output, { recursive: true });
    await page.screenshot({ path: fileURLToPath(new URL('01-check-in-va-cham-soc.png', output)), fullPage: true });
    // Biên [20,24): lượt đúng 20:00 thuộc khung kế tiếp; 24:00 là hết ngày.
    await page.getByLabel('Check-in từ giờ', { exact: true }).selectOption('20'); await page.getByLabel('Check-in đến giờ', { exact: true }).selectOption('24');
    const eveningResponse = page.waitForResponse(r => r.url().includes('/api/check-in/theo-gio?') && r.url().includes('tuGio=20'));
    await page.getByRole('button', { name: 'Xem check-in', exact: true }).click();
    assert.equal((await eveningResponse).status(), 200);
    await attendance.getByText(`${d.NgayVN} 20:00:00`, { exact: true }).waitFor();
    await attendance.getByText(`${d.NgayVN} 23:59:59`, { exact: true }).waitFor();
    await page.screenshot({ path: fileURLToPath(new URL('02-khung-gio-cuoi-ngay.png', output)), fullPage: true });
    await page.setViewportSize({ width: 1100, height: 1000 });
    assert.equal(await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth), false);
    assert.deepEqual(await snapshot(), before); assert.deepEqual(errors, []);
    await writeFile(new URL('result.json', output), JSON.stringify({ at: new Date().toISOString(), version: f.version,
      seed: 'Task 5 chung trong CSDL GUID riêng + quản lý/hội viên/gói/check-in fixture CN04/05; thêm 53 log để thử phân trang.',
      scope: 'Đăng nhập quản lý cookie; UI CN04 lọc giờ VN, biểu đồ, phân trang 50 dòng; CN05 đúng chi nhánh Trọn gói/PT, biên chưa từng đến 30/31 ngày; SQL đối chiếu số lượt và dữ liệu không đổi.',
      expected, pages: data.TongTrang, result: 'PASS' }, null, 2));
    console.log(`CN04/05 Edge + seed chung PASS; SQL ${f.version.Version}; ảnh/JSON: ${fileURLToPath(output)}`);
  } finally {
    await browser?.close(); await vite?.close(); await f?.close(); process.chdir(oldCwd);
    if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
  }
});
