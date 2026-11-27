import assert from 'node:assert/strict';
import test from 'node:test';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';
import { createServer } from '../../../frontend/node_modules/vite/dist/node/index.js';
import { registrationFixture } from './registration-fixture.mjs';

test('CN01 trình duyệt thật: đăng nhập chung, tạo hồ sơ, cấp/khóa/mở/cấp lại và check-in', { timeout: 120000 }, async () => {
  const origin = 'http://127.0.0.1:5189';
  const oldMode = process.env.VITE_AUTH_MODE;
  const oldCwd = process.cwd();
  process.env.VITE_AUTH_MODE = 'login';
  let f, vite, browser;
  const sharedSeed = process.env.CN01_SHARED_SEED === 'true';
  const evidence = new URL(sharedSeed ? '../../.local/cn01-shared-seed/' : '../../.local/cn01/', import.meta.url);
  try {
    f = await registrationFixture({ origin, sharedSeed });
    process.chdir(fileURLToPath(new URL('../../../frontend/', import.meta.url)));
    vite = await createServer({ root: fileURLToPath(new URL('../../../frontend/', import.meta.url)),
      server: { host: '127.0.0.1', port: 5189, strictPort: true, proxy: { '/api': { target: f.baseUrl, changeOrigin: true } } } });
    await vite.listen();
    browser = await chromium.launch({ executablePath: process.env.CN01_BROWSER_PATH || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', headless: true });
    const page = await browser.newPage({ viewport: { width: 1440, height: 1080 } });
    const errors = []; page.on('pageerror', e => errors.push(e.message));
    await page.goto(origin);
    await page.getByLabel('Tên đăng nhập').fill(f.credentials.username);
    await page.getByLabel('Mật khẩu', { exact: true }).fill(f.credentials.password);
    await page.getByRole('button', { name: 'Đăng nhập', exact: true }).click();
    await page.getByRole('button', { name: 'Kiểm Soát Cổng (KB1)' }).click();
    await page.getByRole('button', { name: 'Đăng ký HV & Thẻ QR (CN01)', exact: true }).click();
    await page.locator('[name="HoTen"]').fill('Nguyễn Minh An');
    await page.locator('[name="SDT"]').fill('0912345678');
    await page.locator('[name="CCCD"]').fill('911234567890');
    await page.locator('[name="NgaySinh"]').fill('2000-05-15');
    await page.getByRole('button', { name: 'Tạo hồ sơ hội viên', exact: true }).click();
    const member = page.getByText('Nguyễn Minh An', { exact: true }); await member.waitFor();
    assert.equal(await page.getByRole('button', { name: 'Cấp thẻ', exact: true }).isDisabled(), true);
    const p = await f.api('/hoi-vien?SDT=0912345678'); assert.equal(p.status, 200); const maHV = p.data.MaHV;
    const paid = await page.request.post(origin + '/api/ban-goi/hoa-don', { headers: { Origin: origin },
      data: { maHV, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: f.packageId, soLuong: 1 }] } });
    assert.equal(paid.status(), 201, await paid.text());
    await page.getByRole('button', { name: 'Tải lại hồ sơ', exact: true }).click();
    await page.getByRole('button', { name: 'Cấp thẻ', exact: true }).click();
    await page.getByRole('img', { name: /^Mã QR thẻ/ }).waitFor();
    const first = (await f.api(`/hoi-vien?maHV=${maHV}`)).data.The[0];
    await mkdir(evidence, { recursive: true });
    await page.getByText('Đã cấp thẻ mới.', { exact: true }).waitFor({ state: 'hidden' });
    await page.screenshot({ path: fileURLToPath(new URL('01-cap-the.png', evidence)), fullPage: true });
    await page.getByRole('button', { name: `Khóa thẻ #${first.MaThe}`, exact: true }).click();
    await page.getByRole('button', { name: `Mở khóa thẻ #${first.MaThe}`, exact: true }).waitFor();
    assert.equal((await f.api('/check-in', { method: 'POST', body: { MaQR: first.MaQR, MaThietBi: f.gateId } })).data.DuocVao, false);
    await page.getByRole('button', { name: `Mở khóa thẻ #${first.MaThe}`, exact: true }).click();
    await page.getByRole('button', { name: `Khóa thẻ #${first.MaThe}`, exact: true }).waitFor();
    await page.getByRole('button', { name: `Khóa thẻ #${first.MaThe}`, exact: true }).click();
    await page.getByRole('button', { name: `Mở khóa thẻ #${first.MaThe}`, exact: true }).waitFor();
    await page.getByRole('button', { name: 'Cấp thẻ mới', exact: true }).click();
    await page.getByRole('img', { name: /^Mã QR thẻ/ }).waitFor();
    const cards = (await f.api(`/hoi-vien?maHV=${maHV}`)).data.The;
    assert.equal(cards.length, 2); assert.equal(cards.filter(c => c.TrangThai === 'DangHoatDong').length, 1);
    const active = cards.find(c => c.TrangThai === 'DangHoatDong');
    await page.getByRole('button', { name: 'Quét QR vào cổng (KB1)', exact: true }).click();
    await page.getByPlaceholder('T5-HUY-TRON_HET_HAN').fill(active.MaQR);
    await page.getByRole('button', { name: 'Quét mã QR', exact: true }).click();
    await page.getByText('ĐƯỢC PHÉP VÀO (OK)', { exact: true }).waitFor();
    assert.equal((await f.query(`SELECT COUNT(*) N FROM dbo.LICH_SU_CHECKIN WHERE MaHV=${maHV}`))[0].N, 1);
    await page.screenshot({ path: fileURLToPath(new URL('02-check-in.png', evidence)), fullPage: true });
    await page.getByRole('button', { name: 'Đăng ký HV & Thẻ QR (CN01)', exact: true }).click();
    await page.setViewportSize({ width: 1100, height: 900 });
    assert.equal(await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth), false);
    assert.deepEqual(errors, []);
    await writeFile(new URL('result.json', evidence), JSON.stringify({ at: new Date().toISOString(), version: f.version,
      scope: `Trình duyệt Edge headless + API + SQL riêng; thanh toán qua API, không thao tác UI bán gói; seed ${sharedSeed ? 'chung Task 5 của nhóm qua nap-task5-chung.ps1' : 'nhỏ riêng'}.`,
      maHV, cards: cards.map(c => ({ MaThe: c.MaThe, TrangThai: c.TrangThai })), result: 'PASS' }, null, 2));
    console.log(`CN01 browser PASS; SQL ${f.version.Version}; screenshots: ${fileURLToPath(evidence)}`);
  } finally {
    await browser?.close(); await vite?.close(); await f?.close();
    process.chdir(oldCwd);
    if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
  }
});
