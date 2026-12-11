// Kiểm thử màn bán lẻ CN11 (Quyên) với fetch giả: payload gửi API, giới hạn tồn trong giỏ, khách lẻ/hội viên,
// voucher, bước xác nhận thu tiền, lỗi thiếu hàng và chặn tài khoản không phải nhân viên bán hàng.
// Chạy: npm run test:sales-services
import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';
let vite, BanLePage, AppProvider, useApp, getAllowedPages, disconnectToken;
const previousFetch = globalThis.fetch, previousDocument = globalThis.document;
before(async () => {
  globalThis.document = { body: { style: {} } };
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: BanLePage } = await vite.ssrLoadModule('/src/features/ban-le/BanLePage.jsx'));
  ({ AppProvider, useApp, getAllowedPages } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => { await vite.close(); globalThis.fetch = previousFetch; globalThis.document = previousDocument; });
const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const button = (root, label) => root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n).includes(label));
const card = (root, label) => root.findAll(n => n.type === 'button' && String(n.props['aria-label'] || '').startsWith('Thêm ') && text(n).includes(label))[0];
const vnd = n => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n);
// Bấm Thanh toán rồi xác nhận thu tiền (tiền mặt: "Đúng số tiền"; thẻ/VNPay: tick xác nhận).
async function thanhToan(tree) {
  await act(async () => { await button(tree.root, 'Thanh toán').props.onClick(); });
  const dung = button(tree.root, 'Đúng số tiền');
  if (dung) await act(async () => dung.props.onClick());
  const cb = tree.root.findAll(n => n.type === 'input' && n.props.type === 'checkbox');
  if (cb.length) await act(async () => cb[0].props.onChange({ target: { checked: true } }));
  await act(async () => { await button(tree.root, 'Xác nhận đã thu tiền').props.onClick(); });
}
async function mount() {
  let context, tree;
  function Probe() { context = useApp(); return null; }
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, null, React.createElement(Probe), React.createElement(BanLePage))); });
  return { tree, get context() { return context; } };
}
async function connect(tree, token) {
  await act(async () => tree.root.findByProps({ id: 'api-token' }).props.onChange({ target: { value: token } }));
  await act(async () => { await tree.root.findAllByType('form')[0].props.onSubmit({ preventDefault() {} }); });
}
const session = { role: 'NhanVienBanHang', MaNV: 423, MaCN: 1, HoTen: 'Trần Thị Bích', TenCN: 'CN 1' };
const SP = (ton = {}) => [
  { MaSP: 5, TenSP: 'Whey Protein 2kg', MaDM: 1, TenDM: 'Thực phẩm bổ sung', GiaBan: 1250000, SoLuongTon: ton[5] ?? 24 },
  { MaSP: 6, TenSP: 'BCAA vị chanh', MaDM: 1, TenDM: 'Thực phẩm bổ sung', GiaBan: 650000, SoLuongTon: ton[6] ?? 3 },
  { MaSP: 8, TenSP: 'Creatine 300g', MaDM: 1, TenDM: 'Thực phẩm bổ sung', GiaBan: 520000, SoLuongTon: 0 },
  { MaSP: 11, TenSP: 'Nước điện giải', MaDM: 2, TenDM: 'Đồ uống', GiaBan: 25000, SoLuongTon: ton[11] ?? 180 },
];
const HV = { MaHV: 8, HoTen: 'Nguyễn Thu An', SDT: '0919300001', ChiNhanhDangKy: 'CN 1', TenHang: 'Silver', DiemHienTai: 1898 };

test('Danh sách màn hình cho phép nhân viên bán hàng mở CN11 và CN17 riêng', () => {
  assert.deepEqual(getAllowedPages('NhanVienBanHang'), ['ban-le', 'phieu-kho']);
  assert.ok(getAllowedPages('GiamDoc').includes('bao-cao'));
  assert.ok(!getAllowedPages('LeTan').includes('ban-le'));
});

test('Hội viên + voucher: gửi đúng payload, không hiện mã kỹ thuật, hóa đơn và tồn tải lại', async () => {
  disconnectToken(); const posts = []; let spLoads = 0;
  globalThis.fetch = async (url, options = {}) => {
    const u = new URL(url, 'http://local'), path = u.pathname;
    if (path === '/api/identity/session') return Response.json({ data: session });
    if (path === '/api/ban-le/san-pham') { spLoads++; return Response.json({ data: posts.length ? SP({ 5: 22, 11: 179 }) : SP() }); }
    if (path === '/api/ban-le/hoi-vien') { assert.equal(u.searchParams.get('tuKhoa'), '0919300001'); return Response.json({ data: [HV] }); }
    if (path === '/api/ban-le/hoi-vien/8/voucher') return Response.json({ data: posts.length ? [] : [{ MaDoi: 6, TenUuDai: 'Giảm 100.000đ', GiaTriGiam: 100000, HanSuDung: '2026-12-27' }] });
    if (path === '/api/ban-le/hoa-don' && options.method === 'POST') {
      posts.push(JSON.parse(options.body));
      return Response.json({ data: { MaHD: 905, MaHV: 8, NgayLapVN: '2026-11-27 13:05', HoiVien: 'Nguyễn Thu An', TenCN: 'CN 1', NguoiLap: 'Trần Thị Bích', PhuongThucTT: 'The',
        TongTien: 2525000, GiamGia: 100000, ThanhTien: 2425000, MaDoi: 6, TenVoucher: 'Giảm 100.000đ', GiaTriVoucher: 100000, DiemCong: 2425,
        ChiTiet: [{ TenHang: 'Whey Protein 2kg', SoLuong: 2, DonGia: 1250000, ThanhTienDong: 2500000 }, { TenHang: 'Nước điện giải', SoLuong: 1, DonGia: 25000, ThanhTienDong: 25000 }], DangKyMoi: [] } }, { status: 201 });
    }
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(), { tree } = app;
  try {
    await connect(tree, 'n'.repeat(40));
    let json = text(tree.toJSON());
    assert.ok(json.includes('Whey Protein 2kg') && json.includes('Còn 24') && json.includes('Còn 3') && json.includes('Hết hàng'));
    assert.ok(json.includes('Thu ngân: Trần Thị Bích') && json.includes('Đồ uống'), 'chip danh mục lấy từ dữ liệu');
    assert.ok(!/MaSP|MaNV|MaHV|MaDoi/.test(json), 'không hiện mã kỹ thuật trên màn hình');
    const loc = tree.root.findByProps({ placeholder: 'Tìm sản phẩm...' });
    await act(async () => loc.props.onChange({ target: { value: 'nuoc d' } }));
    json = text(tree.toJSON());
    assert.ok(json.includes('Nước điện giải') && !json.includes('Whey Protein 2kg'), 'lọc ngay theo từng chữ, không dấu');
    await act(async () => loc.props.onChange({ target: { value: 'xyz' } }));
    assert.ok(text(tree.toJSON()).includes('Không tìm thấy sản phẩm'));
    await act(async () => loc.props.onChange({ target: { value: '' } }));
    assert.equal(spLoads, 1, 'lọc không gọi lại API');
    await act(async () => card(tree.root, 'Creatine').props.onClick());
    assert.ok(text(tree.toJSON()).includes('Chưa có sản phẩm'), 'sản phẩm hết hàng không vào giỏ');
    await act(async () => card(tree.root, 'Whey').props.onClick());
    await act(async () => card(tree.root, 'Whey').props.onClick());
    await act(async () => card(tree.root, 'Nước điện giải').props.onClick());
    assert.equal(tree.root.findByType('select').props.disabled, true, 'khách lẻ không chọn voucher');
    await act(async () => button(tree.root, 'Hội viên').props.onClick());
    await act(async () => tree.root.findByProps({ placeholder: 'Số điện thoại hoặc họ tên' }).props.onChange({ target: { value: '0919300001' } }));
    await act(async () => { await tree.root.findByProps({ 'aria-label': 'Tìm hội viên' }).props.onClick(); });
    await act(async () => { await tree.root.findAllByType('button').find(b => b.props['aria-pressed'] !== undefined && text(b).includes('0919300001')).props.onClick(); });
    json = text(tree.toJSON());
    assert.ok(json.includes('Nguyễn Thu An') && json.includes('1.898 điểm') && json.includes('Giảm 100.000đ · HSD 27/12/2026'));
    await act(async () => tree.root.findByType('select').props.onChange({ target: { value: '6' } }));
    await act(async () => button(tree.root, 'Thẻ / ATM').props.onClick());
    assert.ok(text(tree.toJSON()).includes('Khách phải trả' + vnd(2425000)));
    await thanhToan(tree);
    assert.deepEqual(posts[0], { maHV: 8, phuongThucTT: 'The', danhSachSP: [{ maSP: 5, soLuong: 2 }, { maSP: 11, soLuong: 1 }], maDoi: 6 });
    await act(async () => new Promise(r => setTimeout(r, 10)));
    json = text(tree.toJSON());
    assert.ok(json.includes('Hóa đơn #905') && json.includes('27/11/2026 13:05') && json.includes('Giảm giá (Giảm 100.000đ)') && json.includes('Điểm tích lũy: +2.425'));
    assert.ok(json.includes('Còn 22') && json.includes('Chưa có sản phẩm') && json.includes('Hội viên chưa có voucher'));
    assert.equal(spLoads, 2);
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

test('Giỏ không vượt tồn: nút + khóa ở mức tồn; quầy khác bán trước thì báo thiếu hàng bằng tên, giữ giỏ', async () => {
  disconnectToken(); const posts = []; let spLoads = 0;
  globalThis.fetch = async (url, options = {}) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: session });
    if (path === '/api/ban-le/san-pham') { spLoads++; return Response.json({ data: SP() }); }
    if (path === '/api/ban-le/hoa-don' && options.method === 'POST') {
      posts.push(JSON.parse(options.body));
      return Response.json({ error: { code: '59107', message: 'Không đủ tồn kho: MaSP 6 cần 3, còn 1. Hãy giảm số lượng hoặc tải lại tồn kho.' } }, { status: 409 });
    }
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(), { tree } = app;
  try {
    await connect(tree, 'n'.repeat(40));
    await act(async () => card(tree.root, 'BCAA').props.onClick());
    for (let i = 0; i < 2; i++) await act(async () => tree.root.findByProps({ 'aria-label': 'Tăng' }).props.onClick());
    assert.equal(tree.root.findByProps({ 'aria-label': 'Tăng' }).props.disabled, true, 'đủ 3 = tồn thì khóa nút +');
    await act(async () => card(tree.root, 'BCAA').props.onClick());
    assert.ok(app.context.toasts.some(t => t.title === 'Đã đủ số lượng tồn'), 'bấm thêm thẻ sản phẩm cũng không vượt tồn');
    await thanhToan(tree);
    assert.deepEqual(posts[0], { maHV: null, phuongThucTT: 'TienMat', danhSachSP: [{ maSP: 6, soLuong: 3 }], maDoi: null });
    const toast = app.context.toasts.find(t => t.code === '59107');
    assert.equal(toast.message, 'Không đủ tồn kho: BCAA vị chanh cần 3, còn 1.');
    assert.ok(!text(tree.toJSON()).includes('Chưa có sản phẩm'), 'giữ giỏ hàng');
    await act(async () => new Promise(r => setTimeout(r, 10)));
    assert.equal(spLoads, 2, 'tải lại tồn sau lỗi thiếu hàng');
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

test('Xác nhận thu tiền: Quay lại không gọi API; tiền mặt thiếu và thẻ chưa xác nhận thì không cho lập hóa đơn', async () => {
  disconnectToken(); const posts = [];
  globalThis.fetch = async (url, options = {}) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: session });
    if (path === '/api/ban-le/san-pham') return Response.json({ data: SP() });
    if (path === '/api/ban-le/hoa-don' && options.method === 'POST') { posts.push(JSON.parse(options.body));
      return Response.json({ data: { MaHD: 906, MaHV: null, TongTien: 25000, GiamGia: 0, ThanhTien: 25000, ChiTiet: [], DangKyMoi: [] } }, { status: 201 }); }
    throw new Error('Unexpected path: ' + path);
  };
  const { goiYTienKhachDua } = await vite.ssrLoadModule('/src/features/thanh-toan/XacNhanThanhToan.jsx');
  assert.deepEqual(goiYTienKhachDua(25000), [25000, 50000, 100000, 200000]);
  assert.deepEqual(goiYTienKhachDua(0), [0]);
  const { tree } = await mount();
  try {
    await connect(tree, 'n'.repeat(40));
    await act(async () => card(tree.root, 'Nước điện giải').props.onClick());
    await act(async () => { await button(tree.root, 'Thanh toán').props.onClick(); });
    assert.ok(text(tree.toJSON()).includes('Xác nhận thanh toán'));
    await act(async () => button(tree.root, 'Quay lại').props.onClick());
    assert.ok(!text(tree.toJSON()).includes('Xác nhận thanh toán'));
    assert.equal(posts.length, 0, 'đóng cửa sổ thì chưa lập hóa đơn');
    await act(async () => { await button(tree.root, 'Thanh toán').props.onClick(); });
    await act(async () => tree.root.findByProps({ placeholder: 'Nhập số tiền khách đưa' }).props.onChange({ target: { value: '20000' } }));
    assert.ok(text(tree.toJSON()).includes('Khách đưa chưa đủ'));
    assert.equal(button(tree.root, 'Xác nhận đã thu tiền').props.disabled, true);
    await act(async () => tree.root.findByProps({ placeholder: 'Nhập số tiền khách đưa' }).props.onChange({ target: { value: '50000' } }));
    assert.ok(text(tree.toJSON()).includes('Tiền thối' + vnd(25000)));
    await act(async () => { await button(tree.root, 'Xác nhận đã thu tiền').props.onClick(); });
    assert.equal(posts.length, 1);
    const json = text(tree.toJSON());
    assert.ok(json.includes('Tiền khách đưa' + vnd(50000)) && json.includes('Tiền thối' + vnd(25000)));
    assert.ok(json.includes('Khách: Khách lẻ') || !json.includes('Điểm tích lũy'), 'khách lẻ không hiện điểm');
    await act(async () => card(tree.root, 'Nước điện giải').props.onClick());
    await act(async () => button(tree.root, 'Thẻ / ATM').props.onClick());
    await act(async () => { await button(tree.root, 'Thanh toán').props.onClick(); });
    assert.equal(button(tree.root, 'Xác nhận đã thu tiền').props.disabled, true, 'thẻ phải xác nhận giao dịch thành công');
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

test('Tài khoản không phải nhân viên bán hàng không thấy form bán lẻ', async () => {
  disconnectToken();
  globalThis.fetch = async url => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: { role: 'LeTan', MaNV: 411, MaCN: 1, HoTen: 'Lễ tân', TenCN: 'CN 1' } });
    throw new Error('Unexpected path: ' + path);
  };
  const { tree } = await mount();
  try {
    await connect(tree, 'l'.repeat(40));
    const json = text(tree.toJSON());
    assert.ok(json.includes('dành cho nhân viên bán hàng') && !json.includes('Thanh toán'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
