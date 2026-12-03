import assert from 'node:assert/strict';
import test from 'node:test';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';
import { createServer } from '../../../frontend/node_modules/vite/dist/node/index.js';
import { registrationFixture } from './registration-fixture.mjs';

test('CN06 Edge + seed chung: hội viên đặt, đổi, hủy và dùng lại vé Spa', { timeout: 120000 }, async () => {
  const origin = 'http://127.0.0.1:5191', oldCwd = process.cwd(), oldMode = process.env.VITE_AUTH_MODE;
  process.env.VITE_AUTH_MODE = 'login';
  let f, vite, browser;
  const output = new URL('../../.local/cn06-shared-seed/', import.meta.url);
  try {
    f = await registrationFixture({ origin, sharedSeed: true, withSpa: true });
    const d = f.spaData, services = (await f.api('/spa/dich-vu', { actor: 'member' })).data;
    const plus = n => new Date(new Date(services.NgayVN + 'T00:00:00Z').getTime() + n * 86400000).toISOString().slice(0, 10);
    const buy = async maHV => {
      const r = await f.api('/ban-goi/hoa-don', { method: 'POST', body: { maHV, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: d.MaGoi, soLuong: 1 }] } });
      assert.equal(r.status, 201, JSON.stringify(r)); return r.data.MaHD;
    };
    const ticket = await buy(d.MaHV), foreignTicket = await buy(d.OtherHV), lateTicket = await buy(d.MaHV);
    const late = (await f.query(`INSERT dbo.LICH_HEN_SPA(MaHV,MaKTV,MaCN,MaCa,MaHD,NgayHen,MaChuyenMon)
      OUTPUT inserted.MaLichSpa VALUES(${d.MaHV},${d.MaKTV},1,${d.MaCa},${lateTicket},'${plus(-1)}',${d.MaChuyenMon});`))[0].MaLichSpa;
    process.chdir(fileURLToPath(new URL('../../../frontend/', import.meta.url)));
    vite = await createServer({ root: process.cwd(), server: { host: '127.0.0.1', port: 5191, strictPort: true, proxy: { '/api': { target: f.baseUrl, changeOrigin: true } } } });
    await vite.listen();
    browser = await chromium.launch({ executablePath: process.env.CN01_BROWSER_PATH || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', headless: true });
    const page = await browser.newPage({ viewport: { width: 1440, height: 1200 } });
    const errors = []; page.on('pageerror', e => errors.push(e.message));
    await page.goto(origin);
    await page.getByLabel('Tên đăng nhập').fill(f.credentials.memberUsername);
    await page.getByLabel('Mật khẩu', { exact: true }).fill(f.credentials.memberPassword);
    await page.getByRole('button', { name: 'Đăng nhập', exact: true }).click();
    await page.getByRole('button', { name: 'Đặt & Hủy lịch Spa', exact: true }).click();
    const receipts = page.getByLabel('Vé Spa đã thanh toán', { exact: true });
    await receipts.selectOption(String(ticket));
    assert.equal(await receipts.locator(`option[value="${foreignTicket}"]`).count(), 0);
    assert.equal(await page.getByTestId(`spa-appointment-${late}`).getByRole('button', { name: 'Hủy lịch', exact: true }).count(), 0);
    const serviceSelect = page.getByLabel('Dịch vụ massage', { exact: true }), date = page.getByLabel('Ngày hẹn Spa', { exact: true });
    const slots = page.getByLabel('Ca trống và kỹ thuật viên', { exact: true });
    await serviceSelect.selectOption(String(d.MaChuyenMon)); await date.fill(plus(2));
    await slots.locator(`option[value="${d.MaKTV}-${d.MaCa}"]`).waitFor({ state: 'attached' });
    await slots.selectOption(`${d.MaKTV}-${d.MaCa}`);
    const bookingResponse = page.waitForResponse(r => r.url().endsWith('/api/spa/lich') && r.request().method() === 'POST');
    await page.getByRole('button', { name: 'Đặt lịch Spa', exact: true }).click();
    const booked = await bookingResponse; assert.equal(booked.status(), 201); const appointment = (await booked.json()).data.MaLichSpa;
    await page.getByTestId(`spa-appointment-${appointment}`).getByRole('button', { name: 'Đổi lịch', exact: true }).waitFor();
    await page.getByTestId(`spa-appointment-${appointment}`).getByRole('button', { name: 'Đổi lịch', exact: true }).click();
    assert.equal(await receipts.isDisabled(), true);
    await slots.locator(`option[value="${d.MaKTV}-${d.OtherCa}"]`).waitFor({ state: 'attached' }); await slots.selectOption(`${d.MaKTV}-${d.OtherCa}`);
    const editResponse = page.waitForResponse(r => r.url().endsWith(`/api/spa/lich/${appointment}`) && r.request().method() === 'PUT');
    await page.getByRole('button', { name: 'Lưu thay đổi lịch Spa', exact: true }).click();
    assert.equal((await editResponse).status(), 200);
    await page.getByTestId(`spa-appointment-${appointment}`).getByRole('button', { name: 'Hủy lịch', exact: true }).waitFor();
    await page.getByText('Đã đổi lịch Spa.', { exact: true }).waitFor({ state: 'hidden' });
    const current = (await f.query(`SELECT MaHD,MaCa,MaHV FROM dbo.LICH_HEN_SPA WHERE MaLichSpa=${appointment}`))[0];
    assert.deepEqual(current, { MaHD: ticket, MaCa: d.OtherCa, MaHV: d.MaHV });
    await mkdir(output, { recursive: true });
    await page.screenshot({ path: fileURLToPath(new URL('01-doi-lich-spa.png', output)), fullPage: true });
    const cancelResponse = page.waitForResponse(r => r.url().endsWith(`/api/spa/lich/${appointment}/huy`));
    await page.getByTestId(`spa-appointment-${appointment}`).getByRole('button', { name: 'Hủy lịch', exact: true }).click();
    assert.equal((await cancelResponse).status(), 200);
    await receipts.locator(`option[value="${ticket}"]`).waitFor({ state: 'attached' });
    await receipts.selectOption(String(ticket)); await date.fill(plus(3));
    const different = services.DichVu.find(s => s.MaChuyenMon !== d.MaChuyenMon).MaChuyenMon;
    await serviceSelect.selectOption(String(different));
    await slots.locator(`option[value="${d.MaKTV}-${d.MaCa}"]`).waitFor({ state: 'attached' }); await slots.selectOption(`${d.MaKTV}-${d.MaCa}`);
    const againResponse = page.waitForResponse(r => r.url().endsWith('/api/spa/lich') && r.request().method() === 'POST');
    await page.getByRole('button', { name: 'Đặt lịch Spa', exact: true }).click();
    const again = await againResponse; assert.equal(again.status(), 201); const second = (await again.json()).data.MaLichSpa;
    await page.getByTestId(`spa-appointment-${second}`).getByRole('button', { name: 'Hủy lịch', exact: true }).waitFor();
    const records = await f.query(`SELECT MaLichSpa,MaChuyenMon,TrangThai FROM dbo.LICH_HEN_SPA WHERE MaHD=${ticket} ORDER BY MaLichSpa;`);
    assert.equal(records.length, 2); assert.equal(records[0].TrangThai, 'DaHuy'); assert.equal(records[1].TrangThai, 'DaDat'); assert.equal(records[1].MaChuyenMon, different);
    await page.getByText('Đã đặt lịch Spa.', { exact: true }).waitFor({ state: 'hidden' });
    await page.screenshot({ path: fileURLToPath(new URL('02-huy-va-dat-lai.png', output)), fullPage: true });
    await page.setViewportSize({ width: 1100, height: 1000 });
    assert.equal(await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth), false);
    assert.deepEqual(errors, []);
    await writeFile(new URL('result.json', output), JSON.stringify({ at: new Date().toISOString(), version: f.version,
      seed: 'Task 5 chung trong CSDL GUID riêng, thêm hồ sơ/vé/KTV/chuyên môn fixture CN06 trước thao tác UI.',
      scope: 'Hội viên đăng nhập cookie, UI đặt/đổi/hủy/dùng lại vé và dịch vụ khác, đối chiếu SQL; mua vé qua API bán gói, chưa thao tác UI bán vé.',
      maHV: d.MaHV, ticket, appointment, second, records, result: 'PASS' }, null, 2));
    console.log(`CN06 Edge + seed chung PASS; SQL ${f.version.Version}; ảnh/JSON: ${fileURLToPath(output)}`);
  } finally {
    await browser?.close(); await vite?.close(); await f?.close(); process.chdir(oldCwd);
    if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
  }
});
