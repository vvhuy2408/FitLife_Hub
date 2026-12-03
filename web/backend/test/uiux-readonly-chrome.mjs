// Chrome headless với profile tạm; chỉ đăng nhập/đăng xuất và đọc dữ liệu web đang chạy.
// Không chạy cùng các runner seed/SQL ghi. Không chứa hoặc xuất mật khẩu/cookie.
import assert from 'node:assert/strict';
import { readFile, mkdir, writeFile } from 'node:fs/promises';
import { resolve, join } from 'node:path';
import { chromium } from 'playwright-core';

const base = 'http://127.0.0.1:5173';
const output = resolve(process.env.UIUX_OUTPUT_DIR || '.local/uiux-chrome-headless');
const passwordText = await readFile('.local/tai-khoan-demo.txt', 'utf8');
const privatePasswords = [...passwordText.matchAll(/Mật khẩu:\s*(\S+)/g)].map(match => match[1]);
const safeMessage = message => privatePasswords.reduce((text, password) => text.replaceAll(password, '[đã ẩn]'), String(message));
const accounts = [
  ['hoi-vien-a', 'HoiVien'], ['hoi-vien-b', 'HoiVien'], ['pt-demo', 'PT'],
  ['le-tan', 'LeTan'], ['ban-hang', 'NhanVienBanHang'], ['quan-ly', 'QuanLy'], ['giam-doc', 'GiamDoc'],
];
const sizes = [{ width: 924, height: 678 }, { width: 1484, height: 678 }];
const results = [];
await mkdir(output, { recursive: true });
const browser = await chromium.launch({ executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe', headless: true });

async function settle(page) {
  await page.waitForLoadState('networkidle', { timeout: 20000 });
  // SPA không điều hướng khi đổi tab: loadState cũ có thể đã là networkidle.
  // Chờ thêm phản hồi tải của chính màn hiện tại, thay vì chụp ảnh lúc effect vừa chạy.
  await page.waitForFunction(() => !/Đang\s+(?:tải|đọc|kiểm tra|tra cứu|tìm|đăng nhập|kết nối)/i.test(document.querySelector('main')?.innerText || ''), null, { timeout: 20000 });
}
async function click(page, name) { await page.getByRole('button', { name, exact: true }).click(); await settle(page); }
async function screenshot(page, record, label) {
  const file = `${record.account}-${record.width}-${label}.png`;
  await page.screenshot({ path: join(output, file), animations: 'disabled' });
  record.screenshots.push(file);
  const geometry = await page.evaluate(() => ({
    page: document.documentElement.scrollWidth, viewport: innerWidth,
    main: document.querySelector('main')?.clientWidth, mainScroll: document.querySelector('main')?.scrollWidth,
  }));
  assert.ok(geometry.page <= geometry.viewport + 2, `${label}: trang tràn ngang ${JSON.stringify(geometry)}`);
  assert.ok(geometry.mainScroll <= geometry.main + 2, `${label}: nội dung main tràn ngang ${JSON.stringify(geometry)}`);
  record.checks.push(label);
}
async function verifyModal(page, record, name) {
  const dialog = page.getByRole('dialog', { name });
  await dialog.waitFor();
  const close = dialog.getByRole('button', { name: 'Đóng hộp thoại', exact: true });
  await close.focus(); await page.keyboard.press('Shift+Tab');
  assert.ok(await page.evaluate(() => !!document.activeElement.closest('[role="dialog"]')), 'Shift+Tab ra ngoài hộp thoại');
  await page.keyboard.press('Tab');
  assert.ok(await page.evaluate(() => !!document.activeElement.closest('[role="dialog"]')), 'Tab ra ngoài hộp thoại');
  await screenshot(page, record, 'dialog-' + record.screenshots.length);
  await page.keyboard.press('Escape');
  await dialog.waitFor({ state: 'detached' });
  assert.equal(await page.getByRole('dialog').count(), 0);
}

async function topNavigation(page, record) {
  const expected = {
    HoiVien: ['Hội Viên'], PT: ['Lịch Dạy PT'],
    LeTan: ['Kiểm Soát Cổng', 'Bán Gói Dịch Vụ'],
    NhanVienBanHang: ['Bán Lẻ Sản Phẩm', 'Phiếu Kho'],
    QuanLy: ['Kiểm Soát Cổng', 'Báo Cáo & Phân Tích'],
    GiamDoc: ['Báo Cáo & Phân Tích', 'Tài khoản nhân viên'],
  }[record.role];
  const bar = page.getByTestId('top-navigation');
  const nav = page.getByRole('navigation', { name: 'Chức năng chính', exact: true });
  assert.deepEqual(await nav.getByRole('button').allTextContents(), expected);
  assert.equal(await page.locator('aside').count(), 0, 'Vẫn còn thanh dọc');
  assert.equal(await nav.locator('[aria-current="page"]').count(), 1);
  const original = await nav.locator('[aria-current="page"]').innerText();
  for (const name of expected) {
    const button = nav.getByRole('button', { name, exact: true });
    await button.focus(); await page.keyboard.press('Enter'); await settle(page);
    assert.equal(await button.getAttribute('aria-current'), 'page');
    assert.equal(await page.getByRole('heading', { level: 1 }).count(), 1);
    const box = await button.boundingBox();
    assert.ok(box.y < 90 && box.x >= 0 && box.x + box.width <= record.width + 1, `Menu không nằm gọn phía trên: ${name}`);
  }
  await nav.getByRole('button', { name: original, exact: true }).click(); await settle(page);
  const box = await bar.boundingBox();
  assert.ok(box.y === 0 && box.width === record.width && box.height < 90);
  assert.equal(await page.locator('main').evaluate(el => el.clientWidth), record.width);
  const skip = page.getByRole('link', { name: 'Đến nội dung chính', exact: true });
  await skip.focus(); await page.keyboard.press('Enter');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'main-content');
  await screenshot(page, record, 'top-navigation');
}

async function member(page, record) {
  const nav = page.getByRole('navigation', { name: 'Dịch vụ hội viên' });
  assert.ok((await nav.boundingBox()).y < 200, 'Điều hướng dịch vụ chưa lên đầu');
  const group = page.getByRole('tablist', { name: 'Nhóm gói dịch vụ' });
  const active = group.getByRole('tab').first();
  await active.press('ArrowRight');
  assert.equal(await group.getByRole('tab').nth(1).getAttribute('aria-selected'), 'true');
  await group.getByRole('tab').nth(1).press('Home');
  assert.equal(await active.getAttribute('aria-selected'), 'true');
  await screenshot(page, record, 'member-home');
  await click(page, 'Buổi tập, Đánh giá & InBody');
  const from = page.getByRole('textbox', { name: 'Lịch sử từ ngày', exact: true });
  assert.match(await from.inputValue(), /^\d{2}\/\d{2}\/\d{4}$/);
  const saved = await from.inputValue();
  await from.fill('31/02/2026'); assert.equal(await from.getAttribute('aria-invalid'), 'true');
  await from.fill(saved); assert.equal(await from.getAttribute('aria-invalid'), null);
  await screenshot(page, record, 'member-history');
  for (const [tab, label] of [['Đặt & Hủy lịch Spa', 'spa'], ['Gia hạn gói', 'renewal'], ['Điểm Loyalty', 'loyalty'], ['Voucher', 'voucher'], ['Mục tiêu tập luyện', 'goals']]) {
    await click(page, tab); await screenshot(page, record, 'member-' + label);
  }
  await click(page, 'Hóa đơn của tôi');
  const invoices = page.getByTestId('member-invoices-table');
  if (await invoices.count()) {
    const firstRow = await invoices.locator('tbody tr').first().boundingBox();
    assert.ok(firstRow.height < 80, `Dòng hóa đơn quá cao: ${firstRow.height}`);
    const branch = await invoices.locator('tbody tr').first().locator('td').nth(2).boundingBox();
    assert.ok(branch.width >= 180, `Cột chi nhánh bị ép: ${branch.width}`);
  }
  await screenshot(page, record, 'member-invoices');
  const view = page.getByRole('button', { name: 'Xem', exact: true }).first();
  if (await view.count()) {
    await view.click(); await settle(page);
    await verifyModal(page, record, /^Hóa đơn #/);
    assert.ok(await view.evaluate(element => element === document.activeElement), 'Focus chưa trả về nút mở hóa đơn');
  }
}

async function trainer(page, record) {
  const date = page.getByTestId('pt-date');
  assert.match(await date.inputValue(), /^\d{2}\/\d{2}\/\d{4}$/);
  const response = page.waitForResponse(r => r.url().includes('/api/pt/lich-day-gan-nhat?') && r.request().method() === 'GET');
  await click(page, 'Lịch sắp tới');
  const next = await (await response).json(); assert.ok(next.data?.NgayTap, 'Chưa có ngày sắp tới để kiểm tra');
  const expected = next.data.NgayTap.split('-').reverse().join('/');
  assert.equal(await date.inputValue(), expected);
  await page.locator('[data-testid^="pt-lesson-"]').first().click();
  await settle(page); await screenshot(page, record, 'pt-schedule');
  await page.getByTestId('pt-subtab-1').click(); await settle(page);
  await page.getByTestId('performance-month').selectOption('10'); await settle(page);
  await screenshot(page, record, 'pt-performance');
  await page.getByTestId('pt-subtab-2').click(); await settle(page);
  const detail = page.locator('[data-testid^="student-expand-"]').first();
  if (await detail.count()) { await detail.click(); await screenshot(page, record, 'pt-student-detail'); }
  else await screenshot(page, record, 'pt-students-empty');
  await page.getByTestId('pt-subtab-0').click();
  assert.equal(await date.inputValue(), expected);
  await page.getByTestId('pt-subtab-1').click();
  assert.equal(await page.getByTestId('performance-month').inputValue(), '10');
  record.checks.push('pt-retained-filters');
}

async function reception(page, record) {
  const card = page.getByRole('button', { name: /^Chọn Huấn luyện cá nhân/ }).first();
  await card.press('Enter');
  assert.equal(await card.getAttribute('aria-pressed'), 'true');
  await screenshot(page, record, 'reception-cart');
  await page.getByRole('button', { name: /^Bỏ .* khỏi đơn$/ }).first().click();
  await click(page, 'Kiểm Soát Cổng');
  await click(page, 'Đăng ký HV & Thẻ QR');
  const birth = page.getByRole('textbox', { name: 'Ngày sinh', exact: true });
  await birth.fill('01/01/2000');
  assert.equal(await birth.inputValue(), '01/01/2000');
  await screenshot(page, record, 'reception-registration');
  await click(page, 'Tra cứu nhanh gói');
  await page.getByRole('textbox', { name: 'Giá trị tra cứu', exact: true }).fill('0989000000');
  await click(page, 'Tra cứu nhanh');
  await screenshot(page, record, 'reception-lookup');
}

async function sales(page, record) {
  const product = page.getByRole('button', { name: /^Thêm .+ vào đơn$/ }).first();
  await product.press('Enter');
  assert.equal(await product.getAttribute('aria-pressed'), 'true');
  const grid = await page.locator('.product-grid').evaluate(el => ({ width: el.clientWidth, scroll: el.scrollWidth, columns: getComputedStyle(el).gridTemplateColumns }));
  assert.ok(grid.scroll <= grid.width + 2, 'Lưới sản phẩm tràn ngang'); record.productGrid = grid;
  await screenshot(page, record, 'sales-cart');
  await page.getByRole('button', { name: 'Bỏ khỏi giỏ', exact: true }).click();
  await click(page, 'Phiếu Kho');
  await page.getByRole('textbox', { name: 'Từ ngày', exact: true }).fill('01/10/2026');
  await page.getByRole('textbox', { name: 'Đến ngày', exact: true }).fill('31/10/2026');
  await click(page, 'Tra cứu');
  await screenshot(page, record, 'stock-receipts');
}

async function reports(page, record, director) {
  await click(page, 'Xem báo cáo');
  await page.getByText('Không có dữ liệu trong khoảng đã chọn. Hãy chọn khoảng thời gian khác.', { exact: true }).waitFor();
  await screenshot(page, record, 'report-empty');
  await page.getByRole('textbox', { name: 'Từ ngày', exact: true }).fill('01/10/2026');
  await page.getByRole('textbox', { name: 'Đến ngày', exact: true }).fill('31/10/2026');
  const response = page.waitForResponse(r => r.url().includes('/api/bao-cao/lap-day-doanh-thu?') && r.request().method() === 'GET');
  await click(page, 'Xem báo cáo');
  const report = await (await response).json();
  const total = report.doanhThu.reduce((sum, row) => sum + Number(row.TongDoanhThu), 0);
  assert.equal(report.kpiDoanhThu.TongDoanhThu, total);
  assert.ok((await page.locator('main').innerText()).includes(new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND', maximumFractionDigits: 0 }).format(total)));
  await screenshot(page, record, 'report-total');
  await click(page, director ? 'Điều chuyển & Hoa hồng' : 'Hoa hồng tháng');
  if (!director) assert.equal(await page.getByRole('button', { name: 'Thực hiện điều chuyển', exact: true }).count(), 0);
  await click(page, 'Xem hoa hồng tháng');
  const more = page.getByRole('button', { name: 'Tìm hoa hồng: Xem thêm', exact: true });
  if (await more.count()) { await more.click(); assert.ok(await page.locator('tbody tr').count() <= 25); await click(page, 'Tìm hoa hồng: Thu gọn'); }
  await screenshot(page, record, 'commission');
  if (director) {
    await page.getByRole('searchbox', { name: 'Tìm nhân sự', exact: true }).fill('tran anh lam');
    await page.getByRole('button', { name: /^Trần Anh Lâm ·/ }).click();
    await page.getByRole('combobox', { name: 'Chi nhánh tiếp nhận mới', exact: true }).selectOption('2');
    await page.getByRole('textbox', { name: 'Ngày bắt đầu', exact: true }).fill('04/12/2026');
    await click(page, 'Thực hiện điều chuyển'); await verifyModal(page, record, 'Xác nhận điều chuyển');
  }
  await click(page, 'Chính sách Hoa hồng'); await click(page, 'Tải danh sách chính sách');
  for (const name of ['Ngày hiệu lực', 'Ngày hết hiệu lực']) {
    const box = await page.getByRole('textbox', { name, exact: true }).boundingBox();
    assert.ok(box.width >= 140, `${name} quá hẹp: ${box.width}`);
  }
  await page.getByRole('searchbox', { name: 'Tìm chính sách hoa hồng', exact: true }).fill('huan luyen ca nhan');
  assert.ok(await page.locator('tbody tr').count() > 0, 'Không tìm thấy nhãn Huấn luyện cá nhân');
  await screenshot(page, record, 'policies');
  if (director) {
    await page.getByRole('button', { name: 'Duyệt', exact: true }).first().click();
    await verifyModal(page, record, 'Xác nhận duyệt chính sách');
    await click(page, 'Tài khoản nhân viên'); await screenshot(page, record, 'staff-accounts');
  } else {
    await click(page, 'Kiểm Soát Cổng'); await click(page, 'DS Check-in & Cảnh báo');
    await screenshot(page, record, 'attendance');
  }
}

try {
  for (const [account, role] of accounts) for (const viewport of sizes) {
    const record = { account, role, width: viewport.width, height: viewport.height, pass: false, checks: [], screenshots: [], blockedWrites: [], pageErrors: [], apiErrors: [] };
    const context = await browser.newContext({ viewport, locale: 'vi-VN', timezoneId: 'Asia/Ho_Chi_Minh', reducedMotion: 'reduce' });
    await context.route('**/api/**', async route => {
      const req = route.request(), path = new URL(req.url()).pathname;
      if (!['GET', 'HEAD'].includes(req.method()) && !['/api/auth/login', '/api/auth/logout'].includes(path)) {
        record.blockedWrites.push({ method: req.method(), path }); await route.abort('blockedbyclient'); return;
      }
      await route.continue();
    });
    const page = await context.newPage();
    page.setDefaultTimeout(12000);
    page.on('pageerror', error => record.pageErrors.push(safeMessage(error.message)));
    page.on('response', r => { const path = new URL(r.url()).pathname; if (path.startsWith('/api/') && r.status() >= 400 && !(path === '/api/auth/me' && r.status() === 401)) record.apiErrors.push({ path, status: r.status() }); });
    try {
      const section = passwordText.split(/\r?\n\r?\n/).find(block => block.startsWith(account + ' '));
      const password = section?.match(/Mật khẩu:\s*(\S+)/)?.[1]; assert.ok(password, 'Thiếu tài khoản cục bộ');
      await page.goto(base); await settle(page);
      await page.getByRole('textbox', { name: 'Tên đăng nhập', exact: true }).fill(account);
      await page.getByLabel('Mật khẩu', { exact: true }).fill(password);
      await click(page, 'Đăng nhập');
      await page.getByRole('button', { name: 'Đăng xuất', exact: true }).waitFor(); await settle(page);
      const me = await (await context.request.get(base + '/api/auth/me')).json(); assert.equal(me.data.role, role);
      record.checks.push('login-and-role');
      await topNavigation(page, record);
      if (role === 'HoiVien') await member(page, record);
      else if (role === 'PT') await trainer(page, record);
      else if (role === 'LeTan') await reception(page, record);
      else if (role === 'NhanVienBanHang') await sales(page, record);
      else await reports(page, record, role === 'GiamDoc');
      assert.deepEqual(record.blockedWrites, [], 'Có yêu cầu ghi nghiệp vụ bị chặn');
      assert.deepEqual(record.pageErrors, [], 'Có lỗi JavaScript'); assert.deepEqual(record.apiErrors, [], 'Có lỗi API ngoài dự kiến');
      record.pass = true;
    } catch (error) {
      record.error = safeMessage(error.message).slice(0, 1600);
      await page.screenshot({ path: join(output, `${account}-${viewport.width}-failure.png`) }).catch(() => {});
    } finally {
      await context.request.post(base + '/api/auth/logout', { headers: { origin: base } }).catch(() => {});
      await context.close();
    }
    results.push(record);
    console.log(`${record.pass ? 'PASS' : 'FAIL'} ${account} ${viewport.width}x${viewport.height} (${record.checks.length} checks)${record.error ? ': ' + record.error.slice(0, 220) : ''}`);
    await writeFile(join(output, 'results.json'), JSON.stringify({ browser: await browser.version(), headless: true, businessWritesAllowed: false, results }, null, 2));
  }
} finally { await browser.close(); }
console.log(JSON.stringify({ passed: results.filter(r => r.pass).length, total: results.length, screenshots: results.reduce((n, r) => n + r.screenshots.length, 0), output }));
if (results.some(r => !r.pass)) process.exitCode = 1;
