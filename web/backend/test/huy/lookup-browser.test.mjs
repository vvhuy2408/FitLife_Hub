import assert from 'node:assert/strict';
import test from 'node:test';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';
import { createServer } from '../../../frontend/node_modules/vite/dist/node/index.js';
import { registrationFixture } from './registration-fixture.mjs';

test('CN07 Edge + seed chung: tên trùng, toàn chuỗi, thẻ cũ bị khóa, đủ 5 định danh và chỉ đọc', { timeout: 120000 }, async () => {
  const origin = 'http://127.0.0.1:5190', oldCwd = process.cwd(), oldMode = process.env.VITE_AUTH_MODE;
  process.env.VITE_AUTH_MODE = 'login';
  let f, vite, browser;
  const output = new URL('../../.local/cn07-shared-seed/', import.meta.url);
  try {
    f = await registrationFixture({ origin, sharedSeed: true });
    const name = 'CN07 Nguyễn Minh An';
    const make = async (phone, cccd) => {
      const r = await f.api('/hoi-vien', { method: 'POST', body: { HoTen: name, SDT: phone, CCCD: cccd, NgaySinh: '2000-05-15', GioiTinh: 'Nam' } });
      assert.equal(r.status, 201, JSON.stringify(r)); return r.data.MaHV;
    };
    const maHV = await make('0913333301', '913333333301'), emptyHV = await make('0913333302', '913333333302');
    const payment = await f.api('/ban-goi/hoa-don', { method: 'POST', body: { maHV, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: f.packageId, soLuong: 1 }] } });
    assert.equal(payment.status, 201, JSON.stringify(payment));
    const change = async body => f.api(`/hoi-vien/${maHV}/the`, { method: 'POST', body });
    const first = await change({ thaoTac: 'CAP' }); assert.equal(first.status, 201);
    await change({ thaoTac: 'KHOA', maThe: first.data.MaThe });
    assert.equal((await change({ thaoTac: 'CAP' })).status, 201);
    // Dữ liệu thử riêng để kiểm tra lễ tân CN1 xem hội viên cơ sở gốc CN2.
    await f.query(`UPDATE dbo.HOI_VIEN SET MaCN=2 WHERE MaHV=${maHV};`);
    const cards = (await f.api(`/hoi-vien?maHV=${maHV}`)).data.The;
    const oldCard = cards.find(c => c.MaThe === first.data.MaThe);
    const snapshot = async () => {
      const data = {};
      for (const table of ['HOI_VIEN','THE_HOI_VIEN','DANG_KY_GOI','LICH_SU_CHECKIN','TAI_KHOAN_LOYALTY','HOA_DON'])
        data[table] = (await f.query(`SELECT COUNT(*) N,CHECKSUM_AGG(BINARY_CHECKSUM(*)) H FROM dbo.${table}`))[0];
      return data;
    };
    const before = await snapshot();
    process.chdir(fileURLToPath(new URL('../../../frontend/', import.meta.url)));
    vite = await createServer({ root: process.cwd(), server: { host: '127.0.0.1', port: 5190, strictPort: true, proxy: { '/api': { target: f.baseUrl, changeOrigin: true } } } });
    await vite.listen();
    browser = await chromium.launch({ executablePath: process.env.CN01_BROWSER_PATH || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', headless: true });
    const page = await browser.newPage({ viewport: { width: 1440, height: 1000 } });
    const errors = [], methods = []; page.on('pageerror', e => errors.push(e.message));
    page.on('request', req => { if (/\/hoi-vien\/(?:tim-ten|tra-cuu)/.test(req.url())) methods.push(req.method()); });
    await page.goto(origin);
    await page.getByLabel('Tên đăng nhập').fill(f.credentials.username);
    await page.getByLabel('Mật khẩu', { exact: true }).fill(f.credentials.password);
    await page.getByRole('button', { name: 'Đăng nhập', exact: true }).click();
    await page.getByRole('button', { name: 'Kiểm Soát Cổng (KB1)' }).click();
    await page.getByRole('button', { name: 'Tra cứu nhanh gói (CN07)', exact: true }).click();
    const search = async (kind, value) => {
      await page.getByLabel('Tìm theo', { exact: true }).selectOption(kind);
      await page.getByLabel('Giá trị tra cứu', { exact: true }).fill(value);
      await page.getByRole('button', { name: 'Tra cứu nhanh (CN07)', exact: true }).click();
    };
    await search('hoTen', name);
    const candidate = page.getByRole('button', { name: new RegExp(`Mã HV: ${maHV} ·`) }); await candidate.waitFor();
    assert.equal(await page.getByRole('table').count(), 0);
    await candidate.click(); await page.getByRole('table').waitFor();
    await page.getByText('Toàn chuỗi', { exact: true }).waitFor();
    for (const [kind, value] of [['SDT','0913333301'], ['CCCD','913333333301'], ['maHV',String(maHV)], ['maThe',String(oldCard.MaThe)], ['MaQR',oldCard.MaQR]]) {
      await search(kind, value); await page.getByRole('table').waitFor();
      if (kind === 'maThe' || kind === 'MaQR') {
        const highlight = page.getByText(`Thẻ #${oldCard.MaThe} · Thẻ đang tra cứu`, { exact: true }).locator('..');
        assert.ok((await highlight.textContent()).includes('Đã khóa'));
      }
    }
    await mkdir(output, { recursive: true });
    await page.screenshot({ path: fileURLToPath(new URL('01-tra-cuu-the-cu.png', output)), fullPage: true });
    await page.getByRole('button', { name: 'Tải lại thông tin', exact: true }).click(); await page.getByRole('table').waitFor();
    await search('maHV', String(emptyHV)); await page.getByText('Hội viên chưa đăng ký gói dịch vụ.', { exact: true }).waitFor();
    await page.getByText('Hội viên chưa được cấp thẻ.', { exact: true }).waitFor();
    await search('SDT', '099999999999999'); await page.getByRole('alert').waitFor(); assert.equal(await page.getByRole('table').count(), 0);
    await search('maHV', String(maHV)); await page.getByRole('table').waitFor();
    await page.setViewportSize({ width: 1100, height: 900 });
    assert.equal(await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth), false);
    assert.deepEqual(errors, []); assert.ok(methods.length >= 10); assert.ok(methods.every(m => m === 'GET'));
    assert.deepEqual(await snapshot(), before);
    await writeFile(new URL('result.json', output), JSON.stringify({ at: new Date().toISOString(), version: f.version,
      seed: 'nap-task5-chung.ps1 trong CSDL GUID riêng; thêm hai hội viên/thẻ/gói fixture CN07 trước thao tác UI',
      scope: 'CN07: đăng nhập cookie, tên trùng chỉ sơ bộ, 5 định danh, thẻ cũ bị khóa, tra toàn chuỗi, không ghi dữ liệu; không thử camera.',
      maHV, emptyHV, requests: methods.length, unchanged: true, result: 'PASS' }, null, 2));
    console.log(`CN07 Edge + seed chung PASS; SQL ${f.version.Version}; ảnh/JSON: ${fileURLToPath(output)}`);
  } finally {
    await browser?.close(); await vite?.close(); await f?.close(); process.chdir(oldCwd);
    if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
  }
});
