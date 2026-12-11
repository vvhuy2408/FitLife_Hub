// Bán hàng: màn lễ tân bán gói → HTTP → SQL Server thật, tập trung voucher và hóa đơn.
// Chạy từ web/backend: npm run test:web:sales-services (cần SQL Server local; đọc MSSQL_SERVER/MSSQL_DRIVER từ .env nếu có).
// Bộ thử tự tạo CSDL GUID riêng rồi xóa; kết quả ghi vào .local/test-results/sales-services/.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { createServer } from '../../../frontend/node_modules/vite/dist/node/index.js';
import React from '../../../frontend/node_modules/react/index.js';
import TestRenderer, { act } from '../../../frontend/node_modules/react-test-renderer/index.js';
import { createSalesWebFixture } from './web-fixture.mjs';

// Mã cố định vì fixture.sql tạo trong CSDL mới (IDENTITY bắt đầu từ 1).
const DOI = { hopLe: 1, lon: 2, hetHan: 3, cuaB: 4, manHinhCu: 5, dongThoi: 6 };
const GOI = { tronGoi: 1, veSpa: 3 };
const text = n => typeof n === 'string' ? n : n?.children?.map(text).join('') || '';
const num = rows => rows.map(r => Object.fromEntries(Object.entries(r).map(([k, v]) => [k, typeof v === 'number' || v === null ? v : (/^-?\d+$/.test(String(v)) ? Number(v) : v)])));
const veSpa = maDoi => ({ maHV: 1, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: GOI.veSpa, soLuong: 1 }], maDoi });
const vnd = n => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n);

test('Voucher và hóa đơn màn lễ tân: React → HTTP → SQL thật', { timeout: 180000 }, async () => {
  const fixture = await createSalesWebFixture();
  let vite, tree, context;
  const prior = { fetch: globalThis.fetch, document: globalThis.document, cwd: process.cwd() };
  const previousEnv = Object.fromEntries(['VITE_AUTH_MODE', 'VITE_API_USE_MOCK'].map(k => [k, process.env[k]]));
  const evidence = { ...fixture.metadata, kind: 'React TestRenderer + HTTP thật + SQL thật; không phải trình duyệt', cases: [] };
  const snap = async () => { const s = await fixture.snapshot(); return { ...s, hoaDon: num(s.hoaDon), diem: num(s.diem), chiTieu: num(s.chiTieu) }; };
  const record = (name, before, after, extra = {}) => evidence.cases.push({ name, before, after, ...extra, passed: true });
  const screen = () => text(tree.toJSON());
  const waitFor = async (check, label, ms = 8000) => {
    const deadline = Date.now() + ms;
    while (!check() && Date.now() < deadline) await act(async () => new Promise(r => setTimeout(r, 25)));
    assert.ok(check(), 'Hết thời gian chờ: ' + label);
  };
  const button = label => tree.root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n).includes(label));
  const card = label => tree.root.findByProps({ 'aria-label': `Chọn ${label}` });
  const optionValues = () => tree.root.findAllByType('option').map(o => o.props.value).filter(Boolean).map(Number).sort((a, b) => a - b);
  // Bấm Thanh toán rồi xác nhận đã thu tiền mặt (chọn "Đúng số tiền") trong cửa sổ XacNhanThanhToan.
  const thanhToan = async () => {
    await act(async () => { await button('Thanh toán').props.onClick(); });
    const dung = button('Đúng số tiền');
    if (dung) await act(async () => dung.props.onClick());
    await act(async () => { await button('Xác nhận đã thu tiền').props.onClick(); });
  };
  try {
    process.env.VITE_AUTH_MODE = 'token';
    process.env.VITE_API_USE_MOCK = 'false';
    // 0. Dữ liệu đầu đúng như fixture: 6 lượt đổi, điểm A = 1.200 − 5×100, B = 1.200 − 100.
    const vouchers = num(await fixture.query(`SELECT dv.MaDoi, tk.MaHV, dv.GiaTriGiam,
      IIF(dv.HanSuDung < CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME())), 1, 0) AS HetHan
      FROM dbo.DOI_VOUCHER dv JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK ORDER BY dv.MaDoi;`));
    assert.deepEqual(vouchers.map(v => [v.MaDoi, v.MaHV, v.GiaTriGiam, v.HetHan]),
      [[1, 1, 100000, 0], [2, 1, 2000000, 0], [3, 1, 100000, 1], [4, 2, 100000, 0], [5, 1, 100000, 0], [6, 1, 100000, 0]]);
    const start = await snap();
    assert.deepEqual(start.diem.map(d => d.DiemHienTai), [700, 1100]);
    const dsVoucher = await fixture.api('/hoi-vien/1/voucher');
    assert.equal(dsVoucher.status, 200);
    assert.deepEqual(dsVoucher.body.data.map(v => v.MaDoi).sort((a, b) => a - b), [1, 2, 5, 6], 'ẩn voucher hết hạn và voucher của hội viên khác');
    record('Dữ liệu đầu: danh sách voucher dùng được của A', null, start, { vouchers, apiVoucher: dsVoucher.body.data });

    // React: màn bán gói thật, fetch trỏ về backend thử.
    process.chdir(fileURLToPath(new URL('../../../frontend/', import.meta.url)));
    vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
    const { default: Page, } = await vite.ssrLoadModule('/src/features/ban-goi/BanGoiPage.jsx');
    const { USE_MOCK } = await vite.ssrLoadModule('/src/features/ban-goi/api.js');
    assert.equal(USE_MOCK, false, 'Tắt VITE_API_USE_MOCK trong web/frontend/.env trước khi chạy');
    const { AppProvider, useApp } = await vite.ssrLoadModule('/src/context/AppContext.jsx');
    globalThis.document = { body: { style: {} } };
    globalThis.fetch = async (url, options) => { const u = new URL(url, 'http://local'); return prior.fetch(fixture.baseUrl + u.pathname + u.search, options); };
    function Probe() { context = useApp(); return null; }
    await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, null, React.createElement(Probe), React.createElement(Page))); });
    await act(async () => tree.root.findByProps({ id: 'api-token' }).props.onChange({ target: { value: fixture.tokens.leTanCN1 } }));
    await act(async () => { await tree.root.findAllByType('form')[0].props.onSubmit({ preventDefault() {} }); });
    await waitFor(() => screen().includes('Trọn gói thử 1 tháng') && screen().includes('Lễ tân: Lễ tân CN1'), 'kết nối lễ tân và tải danh mục gói');
    await act(async () => tree.root.findByProps({ placeholder: 'Số điện thoại, CCCD hoặc họ tên' }).props.onChange({ target: { value: '0919800001' } }));
    await act(async () => { await button('Tìm').props.onClick(); });
    await act(async () => { await tree.root.findAllByType('button').find(n => n.props['aria-pressed'] !== undefined && text(n).includes('0919800001')).props.onClick(); });
    await waitFor(() => optionValues().length === 4 && screen().includes('Hóa đơn gần đây'), 'tải voucher và hóa đơn của A');
    assert.deepEqual(optionValues(), [1, 2, 5, 6]);

    // 1. Voucher hợp lệ: Trọn gói 500.000đ − 100.000đ.
    let before = await snap();
    await act(async () => card('Trọn gói thử 1 tháng').props.onClick());
    await act(async () => tree.root.findByType('select').props.onChange({ target: { value: String(DOI.hopLe) } }));
    assert.ok(screen().includes('Khách phải trả' + vnd(400000)));
    await thanhToan();
    await waitFor(() => screen().includes('Hóa đơn #'), 'thẻ hóa đơn sau thanh toán');
    let after = await snap();
    const hd1 = after.hoaDon.at(-1);
    assert.equal(after.hoaDon.length, before.hoaDon.length + 1);
    assert.deepEqual({ ...hd1, MaHD: undefined }, { MaHD: undefined, MaHV: 1, MaCN: 1, MaNV: 1, KenhBan: 'TaiQuay', PhuongThucTT: 'TienMat',
      TongTien: 500000, GiamGia: 100000, ThanhTien: 400000, MaDoi: DOI.hopLe });
    assert.equal(after.dangKy, before.dangKy + 1, 'một đăng ký Trọn gói');
    assert.equal(after.diem[0].DiemHienTai, before.diem[0].DiemHienTai + 400, 'điểm tính trên tiền sau giảm');
    assert.equal(after.lichSuDiem, before.lichSuDiem + 1);
    await waitFor(() => optionValues().length === 3 && screen().includes('#' + hd1.MaHD), 'tải lại voucher và hóa đơn gần đây');
    assert.ok(screen().includes(`Hóa đơn #${hd1.MaHD}`) && screen().includes('Giảm giá (T8 giảm 100.000đ)'));
    assert.deepEqual(optionValues(), [2, 5, 6], 'voucher vừa dùng biến khỏi danh sách');
    record('1. Voucher hợp lệ qua màn React: giảm 100.000đ, ghi MaDoi, cộng 400 điểm', before, after, { maHD: hd1.MaHD, screen: screen() });

    // 2. Màn hình còn giữ voucher đã bị quầy khác dùng: SQL từ chối 59016, không ghi gì, màn bỏ chọn và tải lại.
    await act(async () => button('Vé Spa lẻ').props.onClick());
    await act(async () => card('Vé Spa thử').props.onClick());
    await act(async () => tree.root.findByType('select').props.onChange({ target: { value: String(DOI.manHinhCu) } }));
    const quayKhac = await fixture.api('/hoa-don', { method: 'POST', body: veSpa(DOI.manHinhCu) });
    assert.equal(quayKhac.status, 201);
    before = await snap();
    await thanhToan();
    await waitFor(() => context.toasts.some(t => t.code === '59016'), 'thông báo 59016 trên màn');
    after = await snap();
    assert.deepEqual(after, before, 'bị từ chối thì không thêm hóa đơn, điểm, chi tiêu');
    await waitFor(() => !optionValues().includes(DOI.manHinhCu), 'tải lại danh sách voucher');
    assert.equal(tree.root.findByType('select').props.value, '', 'bỏ chọn voucher lỗi');
    record('2. Màn còn giữ voucher vừa bị quầy khác dùng: 409 59016, dữ liệu giữ nguyên, bỏ chọn và tải lại voucher', before, after,
      { maHDQuayKhac: quayKhac.body.data.MaHD, toast: context.toasts.find(t => t.code === '59016') });

    // 3–5. Ca từ chối qua API: sai chủ, hết hạn, dùng lại voucher của ca 1.
    for (const [name, maDoi, code] of [['3. Voucher của hội viên khác', DOI.cuaB, '59013'], ['4. Voucher hết hạn', DOI.hetHan, '59015'],
      ['5. Dùng lại voucher đã dùng ở ca 1', DOI.hopLe, '59016']]) {
      before = await snap();
      const r = await fixture.api('/hoa-don', { method: 'POST', body: veSpa(maDoi) });
      after = await snap();
      assert.equal(r.status, 409, name);
      assert.equal(r.body.error.code, code, name);
      assert.deepEqual(after, before, name + ': không ghi gì');
      record(`${name}: 409 ${code}, dữ liệu giữ nguyên`, before, after, { response: r.body });
    }

    // 6. Voucher lớn hơn tiền hàng: vé Spa 150.000đ, voucher 2.000.000đ → giảm 150.000đ, thành tiền 0, 0 điểm.
    before = await snap();
    const lon = await fixture.api('/hoa-don', { method: 'POST', body: veSpa(DOI.lon) });
    after = await snap();
    assert.equal(lon.status, 201);
    const d6 = lon.body.data;
    assert.deepEqual([d6.TongTien, d6.GiamGia, d6.ThanhTien, d6.DiemCong, d6.SoDangKyTao, d6.MaDoi, d6.TenVoucher, d6.GiaTriVoucher].map(v => typeof v === 'string' && /^\d+$/.test(v) ? Number(v) : v),
      [150000, 150000, 0, 0, 0, DOI.lon, 'T8 giảm 2.000.000đ', 2000000]);
    assert.equal(after.dangKy, before.dangKy, 'vé Spa không tạo đăng ký');
    assert.deepEqual(after.diem, before.diem, '0 điểm');
    assert.equal(after.lichSuDiem, before.lichSuDiem + 1, 'vẫn có một dòng CongDiem 0 điểm');
    assert.deepEqual(after.chiTieu, before.chiTieu, 'chi tiêu cộng 0đ');
    record('6. Voucher lớn hơn tiền hàng: giảm bằng tổng tiền, thành tiền 0, 0 điểm, voucher tính là đã dùng', before, after, { response: d6 });

    // 7. Hai yêu cầu đồng thời cùng voucher: đúng một hóa đơn, yêu cầu còn lại 409.
    before = await snap();
    const dongThoi = await Promise.all([1, 2].map(() => fixture.api('/hoa-don', { method: 'POST', body: veSpa(DOI.dongThoi) })));
    after = await snap();
    assert.deepEqual(dongThoi.map(r => r.status).sort(), [201, 409]);
    assert.ok(['59016', '2601'].includes(dongThoi.find(r => r.status === 409).body.error.code));
    assert.equal(after.hoaDon.filter(h => h.MaDoi === DOI.dongThoi).length, 1);
    assert.equal(after.hoaDon.length, before.hoaDon.length + 1);
    assert.equal(after.diem[0].DiemHienTai, before.diem[0].DiemHienTai + 50, 'cộng điểm đúng một lần (150.000 − 100.000)');
    assert.equal(after.lichSuDiem, before.lichSuDiem + 1);
    record('7. Hai yêu cầu đồng thời cùng voucher: một 201, một 409, ghi đúng một hóa đơn', before, after, { responses: dongThoi.map(r => ({ status: r.status, body: r.body })) });

    // 8. Hóa đơn gần đây và phạm vi chi nhánh.
    const dsCN1 = await fixture.api('/hoi-vien/1/hoa-don');
    const dsCN2 = await fixture.api('/hoi-vien/1/hoa-don', { token: fixture.tokens.leTanCN2 });
    const hai = await fixture.api('/hoi-vien/1/hoa-don?soDong=2');
    const xemCN2 = await fixture.api('/hoa-don/' + hd1.MaHD, { token: fixture.tokens.leTanCN2 });
    const xemCN1 = await fixture.api('/hoa-don/' + hd1.MaHD);
    assert.equal(dsCN1.status, 200);
    const maHDs = dsCN1.body.data.map(h => h.MaHD);
    assert.deepEqual(maHDs, [...maHDs].sort((a, b) => b - a), 'mới nhất trước');
    assert.ok(maHDs.includes(hd1.MaHD) && maHDs.includes(d6.MaHD));
    assert.equal(dsCN1.body.data.find(h => h.MaHD === d6.MaHD).TenVoucher, 'T8 giảm 2.000.000đ');
    assert.deepEqual(dsCN2.body.data, [], 'lễ tân CN2 không thấy hóa đơn lập ở CN1');
    assert.equal(hai.body.data.length, 2);
    assert.equal(xemCN2.status, 404);
    assert.equal(xemCN1.body.data.TenVoucher, 'T8 giảm 100.000đ');
    const trung = await fixture.query('SELECT MaDoi FROM dbo.HOA_DON WHERE MaDoi IS NOT NULL GROUP BY MaDoi HAVING COUNT(*) > 1;');
    assert.deepEqual(trung, [], 'không voucher nào gắn hai hóa đơn');
    record('8. Hóa đơn gần đây: CN1 thấy đủ, mới nhất trước, có tên voucher; CN2 không thấy và mở hóa đơn CN1 bị 404', null, await snap(),
      { cn1: dsCN1.body.data, cn2: dsCN2.body.data, xemCN2: xemCN2.body });

    // 9. Màn React mở lại một hóa đơn trong danh sách gần đây.
    await act(async () => { await button('Tải lại').props.onClick(); });
    await waitFor(() => screen().includes('#' + d6.MaHD), 'danh sách gần đây có hóa đơn ca 6');
    const row = tree.root.findAll(n => n.type === 'tr' && text(n).includes('#' + d6.MaHD))[0];
    await act(async () => { await row.findByType('button').props.onClick(); });
    await waitFor(() => screen().includes(`Hóa đơn #${d6.MaHD}`) && screen().includes('Giảm giá (T8 giảm 2.000.000đ)'), 'mở hóa đơn ca 6');
    record('9. Màn React mở hóa đơn từ danh sách gần đây, hiện voucher đã dùng', null, null, { screen: screen() });
    assert.ok(!context.toasts.some(t => t.type === 'error' && t.code !== '59016'), 'không có lỗi ngoài dự kiến trên màn');
    console.log(`PASS ${evidence.cases.length} ca voucher/hóa đơn React/HTTP/SQL; SQL ${fixture.metadata.version}; evidence .local/test-results/sales-services/ket-qua-web-sql.json`);
  } finally {
    if (tree) await act(async () => tree.unmount());
    await vite?.close();
    for (const [key, value] of Object.entries(previousEnv)) {
      if (value === undefined) delete process.env[key]; else process.env[key] = value;
    }
    globalThis.fetch = prior.fetch; globalThis.document = prior.document; process.chdir(prior.cwd);
    await fixture.close(); console.log('Dropped isolated web test database: ' + fixture.database);
    evidence.cleanup = { databaseRemoved: true, completedAtUTC: new Date().toISOString() };
    evidence.passed = evidence.cases.length === 10;
    const output = new URL('../../.local/test-results/sales-services/', import.meta.url);
    await mkdir(output, { recursive: true });
    await writeFile(new URL('ket-qua-web-sql.json', output), JSON.stringify(evidence, null, 2) + '\n');
  }
});
