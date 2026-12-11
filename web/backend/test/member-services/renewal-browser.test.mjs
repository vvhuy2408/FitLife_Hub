import assert from 'node:assert/strict';
import test from 'node:test';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';
import { createServer } from '../../../frontend/node_modules/vite/dist/node/index.js';
import { registrationFixture } from './registration-fixture.mjs';

test('CN03 Edge + seed chung: gia hạn Trọn gói/PT và đối chiếu sau mất phản hồi, không gửi lại', { timeout: 120000 }, async () => {
  const origin = 'http://127.0.0.1:5192', oldCwd = process.cwd(), oldMode = process.env.VITE_AUTH_MODE;
  process.env.VITE_AUTH_MODE = 'login';
  let f, vite, browser;
  const output = new URL('../../.local/cn03-shared-seed/', import.meta.url);
  try {
    f = await registrationFixture({ origin, sharedSeed: true, withRenewal: true });
    const d = f.renewalData;
    const buy = await f.api('/ban-goi/hoa-don', { method: 'POST', body: { maHV: d.MaHV, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: d.TronGoi, soLuong: 1 }, { maGoi: d.GoiPT, soLuong: 1 }] } });
    assert.equal(buy.status, 201, JSON.stringify(buy));
    const tron = buy.data.DangKyMoi.find(r => r.LoaiGoi === 'TronGoi'), pt = buy.data.DangKyMoi.find(r => r.LoaiGoi === 'GoiPT');
    const original = await f.query(`SELECT * FROM dbo.DANG_KY_GOI WHERE MaDK IN (${tron.MaDK},${pt.MaDK}) ORDER BY MaDK`);
    assert.equal((await f.api(`/hoi-vien/${d.MaHV}/the`, { method: 'POST', body: { thaoTac: 'CAP' } })).status, 201);
    const foreign = await f.api('/ban-goi/hoa-don', { method: 'POST', body: { maHV: d.OtherHV, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: d.TronGoi, soLuong: 1 }] } });
    assert.equal(foreign.status, 201);
    process.chdir(fileURLToPath(new URL('../../../frontend/', import.meta.url)));
    vite = await createServer({ root: process.cwd(), server: { host: '127.0.0.1', port: 5192, strictPort: true, proxy: { '/api': { target: f.baseUrl, changeOrigin: true } } } });
    await vite.listen();
    browser = await chromium.launch({ executablePath: process.env.CN01_BROWSER_PATH || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', headless: true });
    const page = await browser.newPage({ viewport: { width: 1440, height: 1200 } });
    const errors = []; page.on('pageerror', e => errors.push(e.message));
    await page.goto(origin);
    await page.getByLabel('Tên đăng nhập').fill(f.credentials.memberUsername);
    await page.getByLabel('Mật khẩu', { exact: true }).fill(f.credentials.memberPassword);
    await page.getByRole('button', { name: 'Đăng nhập', exact: true }).click();
    const tab = () => page.getByRole('button', { name: 'Gia hạn gói', exact: true });
    await tab().click();
    const choose = async (id, packageId) => {
      await page.getByLabel('Đăng ký muốn gia hạn', { exact: true }).selectOption(String(id));
      await page.getByLabel('Gói gia hạn', { exact: true }).selectOption(String(packageId));
      await page.getByRole('button', { name: 'Tiếp tục gia hạn', exact: true }).click();
      await page.getByRole('checkbox').check();
    };
    assert.equal(await page.getByTestId(`renewal-invoice-${foreign.data.MaHD}`).getByRole('button', { name: 'Xem hóa đơn', exact: true }).count(), 0);
    await choose(tron.MaDK, d.TronGoi);
    const paidResponse = page.waitForResponse(r => r.url().endsWith('/api/ban-goi/hoa-don') && r.request().method() === 'POST');
    await page.getByRole('button', { name: 'Xác nhận gia hạn demo', exact: true }).click();
    const response = await paidResponse; assert.equal(response.status(), 201); const paid = (await response.json()).data;
    await page.getByRole('heading', { name: `Hóa đơn #${paid.MaHD}`, exact: true }).waitFor();
    await page.getByRole('button', { name: 'Gia hạn gói khác', exact: true }).waitFor();
    const continuity = (await f.query(`SELECT IIF(n.NgayBatDau=DATEADD(DAY,1,o.NgayHetHan),1,0) OK FROM dbo.DANG_KY_GOI n CROSS JOIN dbo.DANG_KY_GOI o WHERE n.MaDK=${paid.DangKyMoi[0].MaDK} AND o.MaDK=${tron.MaDK}`))[0].OK;
    assert.equal(continuity, 1);
    await mkdir(output, { recursive: true });
    await page.screenshot({ path: fileURLToPath(new URL('01-gia-han-tron-goi.png', output)), fullPage: true });
    await page.getByRole('button', { name: 'Gia hạn gói khác', exact: true }).click();
    await page.getByLabel('Phương thức gia hạn', { exact: true }).selectOption('The');
    let lostInvoice, posts = 0;
    await page.route('**/api/ban-goi/hoa-don', async route => {
      if (route.request().method() !== 'POST') return route.continue();
      posts++;
      const upstream = await route.fetch({ maxRetries: 0 }); assert.equal(upstream.status(), 201);
      lostInvoice = (await upstream.json()).data; await route.abort('failed');
    });
    await choose(pt.MaDK, d.GoiPT);
    await page.getByRole('button', { name: 'Xác nhận gia hạn demo', exact: true }).click();
    await page.getByRole('alert').filter({ hasText: 'Chưa xác định kết quả' }).waitFor();
    assert.equal(await page.getByRole('button', { name: 'Tiếp tục gia hạn', exact: true }).isDisabled(), true);
    await page.reload(); await tab().click();
    await page.getByRole('alert').filter({ hasText: 'Chưa xác định kết quả' }).waitFor();
    assert.equal(await page.getByRole('button', { name: 'Tiếp tục gia hạn', exact: true }).isDisabled(), true);
    await page.getByTestId(`renewal-invoice-${lostInvoice.MaHD}`).getByRole('button', { name: 'Xem hóa đơn', exact: true }).click();
    await page.getByRole('button', { name: 'Đã đối chiếu, kết thúc lượt này', exact: true }).click();
    await page.getByRole('button', { name: 'Gia hạn gói khác', exact: true }).waitFor();
    const restored = (await f.query(`SELECT d.MaDK,d.SoBuoiTong,d.SoBuoiConLai,d.NgayHetHan,d.MaCN,h.KenhBan,h.MaNV,h.PhuongThucTT
      FROM dbo.DANG_KY_GOI d JOIN dbo.HOA_DON h ON h.MaHD=d.MaHD WHERE h.MaHD=${lostInvoice.MaHD}`))[0];
    assert.equal(restored.SoBuoiConLai, pt.SoBuoiTong); assert.equal(restored.NgayHetHan, null);
    assert.equal(restored.MaCN, 1); assert.equal(restored.MaNV, null); assert.equal(restored.KenhBan, 'Online'); assert.equal(restored.PhuongThucTT, 'The');
    assert.deepEqual(await f.query(`SELECT * FROM dbo.DANG_KY_GOI WHERE MaDK IN (${tron.MaDK},${pt.MaDK}) ORDER BY MaDK`), original);
    assert.equal((await f.query(`SELECT COUNT(*) N FROM dbo.HOA_DON WHERE MaHV=${d.MaHV} AND KenhBan=N'Online'`))[0].N, 2);
    assert.equal(posts, 1); assert.deepEqual(errors, []);
    await page.screenshot({ path: fileURLToPath(new URL('02-khoi-phuc-hoa-don-pt.png', output)), fullPage: true });
    await page.setViewportSize({ width: 1100, height: 1000 });
    assert.equal(await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth), false);
    await writeFile(new URL('result.json', output), JSON.stringify({ at: new Date().toISOString(), version: f.version,
      seed: 'Task 5 chung trong CSDL GUID riêng; thêm 2 hồ sơ CN03, mua gói và cấp thẻ qua API thật trước thao tác UI.',
      scope: 'Đăng nhập cookie; UI gia hạn Trọn gói, PT; chặn gửi lại sau mất phản hồi và reload trang; đối chiếu hóa đơn qua GET; kiểm SQL đăng ký và số hóa đơn.',
      payment: 'Mô phỏng, không tích hợp gateway thật.', maHV: d.MaHV, invoice: paid.MaHD, lostInvoice: lostInvoice.MaHD, restored, result: 'PASS' }, null, 2));
    console.log(`CN03 Edge + seed chung PASS; SQL ${f.version.Version}; ảnh/JSON: ${fileURLToPath(output)}`);
  } finally {
    await browser?.close(); await vite?.close(); await f?.close(); process.chdir(oldCwd);
    if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
  }
});
