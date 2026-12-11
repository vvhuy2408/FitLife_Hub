// Kiểm thử màn Phiếu kho CN17 và tab Báo cáo tồn kho CN15 (Quyên) với fetch giả:
// payload gửi API, tải lại tồn sau khi ghi phiếu, hiện lỗi SQL 59612/59622, phạm vi chi nhánh của báo cáo.
// Chạy: npm run test:sales-services
import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';
let vite, NhapDieuChinhKhoTab, BaoCaoTonKhoTab, TokenConnection, AppProvider, useApp, disconnectToken;
const previousFetch = globalThis.fetch, previousDocument = globalThis.document;
before(async () => {
  globalThis.document = { body: { style: {} } };
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ NhapDieuChinhKhoTab, BaoCaoTonKhoTab } = await vite.ssrLoadModule('/src/features/ban-goi/RetailInventoryTabs.jsx'));
  ({ default: TokenConnection } = await vite.ssrLoadModule('/src/features/TokenConnection.jsx'));
  ({ AppProvider, useApp } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => { await vite.close(); globalThis.fetch = previousFetch; globalThis.document = previousDocument; });
const text = node => typeof node === 'string' ? node : Array.isArray(node) ? node.map(text).join('') : node?.children?.map(text).join('') || '';
const button = (root, label) => root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n).includes(label));
const wait = () => act(async () => new Promise(r => setTimeout(r, 10)));
async function mount(...children) {
  let context, tree;
  function Probe() { context = useApp(); return null; }
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, null, React.createElement(Probe), ...children)); });
  return { tree, get context() { return context; } };
}
async function connect(tree, token) {
  await act(async () => tree.root.findByProps({ id: 'api-token' }).props.onChange({ target: { value: token } }));
  await act(async () => { await tree.root.findAllByType('form')[0].props.onSubmit({ preventDefault() {} }); });
  await wait();
}
const nv = { role: 'NhanVienBanHang', MaNV: 423, MaCN: 1, HoTen: 'Trần Thị Bích', TenCN: 'CN 1' };
const SP = (whey = 24) => [
  { MaSP: 5, TenSP: 'Whey Protein 2kg', MaDM: 1, TenDM: 'Thực phẩm bổ sung', GiaBan: 1250000, SoLuongTon: whey },
  { MaSP: 6, TenSP: 'BCAA vị chanh', MaDM: 1, TenDM: 'Thực phẩm bổ sung', GiaBan: 650000, SoLuongTon: 3 },
];
const soLuong = (root, i) => root.findByProps({ 'aria-label': `Số lượng dòng ${i}` });
// Form lập phiếu là form có nút "Xác nhận ghi phiếu kho" (form cuối là ô tra cứu phiếu).
const submit = root => act(async () => { await root.findAllByType('form').find(f => text(f).includes('Xác nhận ghi phiếu kho')).props.onSubmit({ preventDefault() {} }); });

const PHIEU31 = { MaPhieu: 31, LoaiPhieu: 'Nhap', NgayLapVN: '2026-11-30 17:42', NguoiLap: 'Trần Thị Bích', LyDo: 'Nhập lô mới',
  SoDong: 1, TongTang: 12, TongGiam: 0, ChiTiet: [{ MaPhieu: 31, MaSP: 5, TenSP: 'Whey Protein 2kg', SoLuong: 12 }] };

test('CN17: nhập kho gửi đúng payload (không gửi chi nhánh), hiện tồn trước/sau, tải lại tồn, chưa tự tra cứu phiếu', async () => {
  disconnectToken(); const posts = []; let spLoads = 0, listLoads = 0;
  globalThis.fetch = async (url, options = {}) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: nv });
    if (path === '/api/ban-le/san-pham') { spLoads++; return Response.json({ data: SP(posts.length ? 36 : 24) }); }
    if (path === '/api/ban-le/phieu-kho' && options.method !== 'POST') { listLoads++; return Response.json({ data: posts.length ? [PHIEU31] : [] }); }
    if (path === '/api/ban-le/phieu-kho' && options.method === 'POST') {
      posts.push(JSON.parse(options.body));
      return Response.json({ data: { MaPhieu: 31, LoaiPhieu: 'Nhap', LyDo: 'Nhập lô mới',
        ChiTiet: [{ MaPhieu: 31, MaSP: 5, TenSP: 'Whey Protein 2kg', SoLuong: 12, TonTruoc: 24, TonSau: 36 }] } }, { status: 201 });
    }
    throw new Error('Unexpected path: ' + path);
  };
  const { tree } = await mount(React.createElement(NhapDieuChinhKhoTab));
  try {
    await connect(tree, 'n'.repeat(40));
    let json = text(tree.toJSON());
    assert.ok(json.includes('Whey Protein 2kg (Tồn: 24)') && json.includes('Người lập: Trần Thị Bích'));
    assert.ok(!json.includes('Dữ liệu mẫu'), 'không còn dữ liệu mock');
    await act(async () => tree.root.findByProps({ placeholder: 'Nhập lô mới / Kiểm kê...' }).props.onChange({ target: { value: ' Nhập lô mới ' } }));
    await act(async () => soLuong(tree.root, 1).props.onChange({ target: { value: '12' } }));
    assert.ok(text(tree.toJSON()).includes('→ 36'), 'xem trước tồn sau');
    await submit(tree.root);
    assert.deepEqual(posts, [{ loaiPhieu: 'Nhap', lyDo: 'Nhập lô mới', danhSach: [{ maSP: 5, soLuong: 12 }] }]);
    await wait();
    json = text(tree.toJSON());
    assert.ok(json.includes('Phiếu vừa ghi #31') && json.includes('Whey Protein 2kg (Tồn: 36)'), 'hiện phiếu vừa ghi, tồn tải lại');
    assert.equal(spLoads, 2);
    assert.equal(listLoads, 0, 'chưa bấm Tra cứu thì không tải danh sách phiếu');
    assert.ok(json.includes('Chọn khoảng ngày rồi bấm Tra cứu'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

test('CN17: lỗi SQL 59612 và 59622 hiện trên màn hình, 59622 đổi mã sang tên sản phẩm', async () => {
  disconnectToken(); const posts = []; let spLoads = 0;
  globalThis.fetch = async (url, options = {}) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: nv });
    if (path === '/api/ban-le/san-pham') { spLoads++; return Response.json({ data: SP() }); }
    if (path === '/api/ban-le/phieu-kho' && options.method !== 'POST') return Response.json({ data: [] });
    if (path === '/api/ban-le/phieu-kho' && options.method === 'POST') {
      const body = JSON.parse(options.body); posts.push(body);
      if (!body.lyDo) return Response.json({ error: { code: '59612', message: 'Phiếu điều chỉnh bắt buộc ghi lý do.' } }, { status: 400 });
      return Response.json({ error: { code: '59622', message: 'Điều chỉnh làm tồn kho âm: MaSP 6 còn 3, giảm 5. Phiếu không được ghi.' } }, { status: 409 });
    }
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(React.createElement(NhapDieuChinhKhoTab)), { tree } = app;
  try {
    await connect(tree, 'n'.repeat(40));
    await act(async () => tree.root.findAllByType('select')[0].props.onChange({ target: { value: 'DieuChinh' } }));
    await act(async () => tree.root.findByProps({ 'aria-label': 'Sản phẩm dòng 1' }).props.onChange({ target: { value: '6' } }));
    await act(async () => soLuong(tree.root, 1).props.onChange({ target: { value: '-5' } }));
    assert.ok(text(tree.toJSON()).includes('→ -2'));
    await submit(tree.root);
    assert.ok(text(tree.root.findByProps({ role: 'alert' })).includes('[59612] Phiếu điều chỉnh bắt buộc ghi lý do.'));
    await act(async () => tree.root.findByProps({ placeholder: 'Nhập lô mới / Kiểm kê...' }).props.onChange({ target: { value: 'Hỏng bao bì' } }));
    await submit(tree.root);
    const alert = text(tree.root.findByProps({ role: 'alert' }));
    assert.ok(alert.includes('[59622] Điều chỉnh làm tồn kho âm: BCAA vị chanh còn 3, giảm 5.'), alert);
    assert.ok(app.context.toasts.some(t => t.code === '59622'));
    assert.deepEqual(posts.at(-1), { loaiPhieu: 'DieuChinh', lyDo: 'Hỏng bao bì', danhSach: [{ maSP: 6, soLuong: -5 }] });
    await wait();
    assert.equal(spLoads, 2, 'tải lại tồn sau lỗi tồn âm');
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

const DS12 = Array.from({ length: 12 }, (_, i) => ({ ...PHIEU31, MaPhieu: 40 - i, ChiTiet: [{ ...PHIEU31.ChiTiet[0], MaPhieu: 40 - i }] }));

test('CN17: tra cứu chỉ chạy khi bấm nút, 5 phiếu mỗi trang, mở chi tiết, lỗi khoảng ngày hiện thông báo', async () => {
  disconnectToken(); const queries = [];
  globalThis.fetch = async (url, options = {}) => {
    const u = new URL(url, 'http://local');
    if (u.pathname === '/api/identity/session') return Response.json({ data: nv });
    if (u.pathname === '/api/ban-le/san-pham') return Response.json({ data: SP() });
    if (u.pathname === '/api/ban-le/phieu-kho' && options.method !== 'POST') {
      const q = Object.fromEntries(u.searchParams); queries.push(q);
      if (q.tuNgay > q.denNgay) return Response.json({ error: { code: '59631', message: 'Khoảng ngày không hợp lệ.' } }, { status: 400 });
      return Response.json({ data: DS12 });
    }
    throw new Error('Unexpected path: ' + u.pathname);
  };
  const app = await mount(React.createElement(NhapDieuChinhKhoTab)), { tree } = app;
  try {
    await connect(tree, 'n'.repeat(40));
    assert.equal(queries.length, 0, 'mở màn không tự tra cứu');
    assert.ok(text(tree.toJSON()).includes('Chọn khoảng ngày rồi bấm Tra cứu'));
    const set = (label, value) => act(async () => tree.root.findByProps({ 'aria-label': label }).props.onChange({ target: { value } }));
    const traCuu = () => act(async () => { await tree.root.findAllByType('form').at(-1).props.onSubmit({ preventDefault() {} }); });
    const phieuHien = () => tree.root.findAll(n => n.type === 'button' && n.props['aria-expanded'] !== undefined).map(b => text(b).match(/#(\d+)/)[1]);
    await set('Từ ngày', '2026-11-01'); await set('Đến ngày', '2026-11-30'); await set('Lọc loại phiếu', 'Nhap'); await set('Mã phiếu', '31');
    await traCuu();
    assert.deepEqual(queries.at(-1), { tuNgay: '2026-11-01', denNgay: '2026-11-30', loaiPhieu: 'Nhap', maPhieu: '31' });
    assert.ok(text(tree.toJSON()).includes('12 phiếu') && text(tree.toJSON()).includes('Trang 1/3'));
    assert.deepEqual(phieuHien(), ['40', '39', '38', '37', '36'], 'trang 1 hiện 5 phiếu');
    assert.equal(button(tree.root, 'Trước').props.disabled, true);
    await act(async () => button(tree.root, 'Sau').props.onClick());
    assert.deepEqual(phieuHien(), ['35', '34', '33', '32', '31']);
    await act(async () => button(tree.root, 'Sau').props.onClick());
    assert.deepEqual(phieuHien(), ['30', '29']);
    assert.equal(button(tree.root, 'Sau').props.disabled, true);
    await act(async () => tree.root.findAll(n => n.type === 'button' && n.props['aria-expanded'] !== undefined)[0].props.onClick());
    assert.ok(text(tree.toJSON()).includes('+12'), 'mở chi tiết phiếu');
    await traCuu();
    assert.ok(text(tree.toJSON()).includes('Trang 1/3'), 'tra cứu lại về trang 1');
    await set('Từ ngày', '2026-12-01');
    await act(async () => { await tree.root.findAllByType('form').at(-1).props.onSubmit({ preventDefault() {} }); });
    assert.ok(app.context.toasts.some(t => t.code === '59631'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

test('CN15: giám đốc chọn chi nhánh, lọc danh mục và ngưỡng; quản lý không gửi chi nhánh', async () => {
  disconnectToken(); const calls = []; let role = 'GiamDoc';
  globalThis.fetch = async url => {
    const u = new URL(url, 'http://local');
    if (u.pathname === '/api/identity/session') return Response.json({ data: { role, MaNV: role === 'GiamDoc' ? 1 : 3, MaCN: 1, HoTen: 'Demo', TenCN: 'CN 1' } });
    if (u.pathname === '/api/ton-kho/bao-cao') {
      calls.push(Object.fromEntries(u.searchParams));
      if (u.searchParams.get('maCN') === '13') return Response.json({ error: { code: '59802', message: 'Chi nhánh không tồn tại.' } }, { status: 404 });
      const cn = Number(u.searchParams.get('maCN') || 1);
      return Response.json({ data: {
        SanPham: [{ MaCN: cn, TenCN: `CN ${cn}`, MaDM: 1, TenDM: 'Thực phẩm bổ sung', MaSP: 6, TenSP: 'BCAA vị chanh', GiaBan: 650000, SoLuongTon: 3, GiaTriTonTheoGiaBan: 1950000, SapHet: 1 }],
        DanhMuc: [{ MaDM: 1, TenDM: 'Thực phẩm bổ sung', SoSanPham: 1, TongSoLuongTon: 3, TongGiaTriTheoGiaBan: 1950000, SoSanPhamHetHang: 0 }] } });
    }
    throw new Error('Unexpected path: ' + u.pathname);
  };
  let { tree } = await mount(React.createElement(TokenConnection), React.createElement(BaoCaoTonKhoTab));
  try {
    await connect(tree, 'g'.repeat(40));
    let json = text(tree.toJSON());
    assert.ok(json.includes('BCAA vị chanh') && json.includes('Sắp hết') && json.includes('Có 1 mặt hàng sắp hết'));
    assert.deepEqual(calls.at(-1), { maCN: '1', nguongSapHet: '5' }, 'ngưỡng sắp hết mặc định 5');
    await act(async () => tree.root.findByProps({ 'aria-label': 'Chi nhánh' }).props.onChange({ target: { value: '7' } }));
    await wait();
    assert.ok(text(tree.toJSON()).includes('CN 7'));
    await act(async () => tree.root.findByProps({ 'aria-label': 'Danh mục' }).props.onChange({ target: { value: '1' } }));
    await act(async () => tree.root.findByProps({ 'aria-label': 'Ngưỡng sắp hết' }).props.onChange({ target: { value: '10' } }));
    await wait();
    assert.deepEqual(calls.at(-1), { maCN: '7', maDM: '1', nguongSapHet: '10' });
  } finally { await act(async () => tree.unmount()); disconnectToken(); }

  role = 'QuanLy'; calls.length = 0;
  ({ tree } = await mount(React.createElement(TokenConnection), React.createElement(BaoCaoTonKhoTab)));
  try {
    await connect(tree, 'q'.repeat(40));
    assert.deepEqual(calls.at(-1), { nguongSapHet: '5' }, 'quản lý: không gửi chi nhánh, backend lấy từ phiên');
    assert.equal(tree.root.findAllByProps({ 'aria-label': 'Chi nhánh' }).length, 0);
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
