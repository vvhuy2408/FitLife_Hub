// Kiểm thử màn bán gói (Quyên, Task 8) với fetch giả: dữ liệu gửi lên API, kết quả hóa đơn,
// lỗi voucher và chặn tài khoản không phải lễ tân. Chạy: npm run test:sales-services
import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';
let vite, BanGoiPage, AppProvider, useApp, disconnectToken;
const previousFetch = globalThis.fetch, previousDocument = globalThis.document;
before(async () => {
  globalThis.document = { body: { style: {} } };
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: BanGoiPage } = await vite.ssrLoadModule('/src/features/ban-goi/BanGoiPage.jsx'));
  ({ AppProvider, useApp } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => { await vite.close(); globalThis.fetch = previousFetch; globalThis.document = previousDocument; });
const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const button = (root, label) => root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n).includes(label));
// Kết quả tìm không tự chọn: bấm dòng hội viên để chọn.
const chonKetQua = async (root, label) => act(async () => { await root.findAllByType('button').find(n => n.props['aria-pressed'] !== undefined && text(n).includes(label)).props.onClick(); });
// Bấm Thanh toán rồi xác nhận thu tiền trong cửa sổ XacNhanThanhToan (tiền mặt: chọn "Đúng số tiền"; thẻ/VNPay: tick xác nhận).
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
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, null, React.createElement(Probe), React.createElement(BanGoiPage))); });
  return { tree, get context() { return context; } };
}
async function connect(tree, token) {
  await act(async () => tree.root.findByProps({ id: 'api-token' }).props.onChange({ target: { value: token } }));
  await act(async () => { await tree.root.findAllByType('form')[0].props.onSubmit({ preventDefault() {} }); });
}
const GOI = [
  { MaGoi: 1, TenGoi: 'Trọn gói 1 tháng', LoaiGoi: 'TronGoi', ThoiHanThang: 1, SoBuoiPT: null, GiaTien: 500000 },
  { MaGoi: 4, TenGoi: 'PT 12 buổi', LoaiGoi: 'GoiPT', ThoiHanThang: null, SoBuoiPT: 12, GiaTien: 1000000 },
  { MaGoi: 7, TenGoi: 'Vé Spa', LoaiGoi: 'VeSpaLe', ThoiHanThang: null, SoBuoiPT: null, GiaTien: 150000 },
];
const HV = { MaHV: 8, HoTen: 'HV A', SDT: '0919300001', MaCN: 1, ChiNhanhDangKy: 'CN 1', CoTheHoatDong: 1, TenHang: 'Silver', DiemHienTai: 10 };

test('Lễ tân bán gói PT: gửi đúng payload, không gửi chi nhánh/người lập, hiện MaDK để check-in', async () => {
  disconnectToken(); const posts = []; let voucherLoads = 0;
  globalThis.fetch = async (url, options = {}) => {
    const u = new URL(url, 'http://local'), path = u.pathname;
    if (path === '/api/identity/session') return Response.json({ data: { role: 'LeTan', MaNV: 49, MaCN: 1, HoTen: 'Lễ tân A', TenCN: 'CN 1' } });
    if (path === '/api/ban-goi/goi') return Response.json({ data: GOI });
    if (path === '/api/ban-goi/hoi-vien') { assert.equal(u.searchParams.get('tuKhoa'), '0919300001'); return Response.json({ data: [HV] }); }
    if (path === '/api/ban-goi/hoi-vien/8/voucher') { voucherLoads++; return Response.json({ data: [{ MaDoi: 3, TenUuDai: 'Giảm 100k', GiaTriGiam: 100000, HanSuDung: '2026-12-31' }] }); }
    if (path === '/api/ban-goi/hoi-vien/8/gia-han') return Response.json({ data: [] });
    if (path === '/api/ban-goi/hoi-vien/8/hoa-don') return Response.json({ data: [] });
    if (path === '/api/ban-goi/hoa-don' && options.method === 'POST') {
      posts.push(JSON.parse(options.body));
      if (posts.length === 1) return Response.json({ error: { code: '59016', message: 'Voucher đã được dùng cho hóa đơn khác.' } }, { status: 409 });
      return Response.json({ data: { MaHD: 900, NgayLapVN: '2026-11-26 10:00', TongTien: 1000000, GiamGia: 0, ThanhTien: 1000000, DiemCong: 1000, SoDangKyTao: 1,
        ChiTiet: [{ TenHang: 'PT 12 buổi', SoLuong: 1, ThanhTienDong: 1000000 }],
        DangKyMoi: [{ MaDK: 501, TenGoi: 'PT 12 buổi', NgayBatDau: '2026-11-26', SoBuoiTong: 12 }] } }, { status: 201 });
    }
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(), { tree } = app;
  try {
    await connect(tree, 'l'.repeat(40));
    assert.ok(text(tree.toJSON()).includes('PT 12 buổi'));
    assert.ok(text(tree.toJSON()).includes('Lễ tân: Lễ tân A'));
    const search = tree.root.findByProps({ placeholder: 'Số điện thoại, CCCD hoặc họ tên' });
    await act(async () => search.props.onChange({ target: { value: '0919300001' } }));
    await act(async () => { await button(tree.root, 'Tìm').props.onClick(); });
    await chonKetQua(tree.root, 'HV A');
    assert.ok(text(tree.toJSON()).includes('HV A'));
    const card = tree.root.findAll(n => n.type === 'button' && String(n.props['aria-label'] || '').startsWith('Chọn ') && text(n).includes('PT 12 buổi'))[0];
    await act(async () => card.props.onClick());
    await act(async () => tree.root.findByType('select').props.onChange({ target: { value: '3' } }));
    await thanhToan(tree);
    assert.deepEqual(posts[0], { maHV: 8, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: 4, soLuong: 1 }], maDoi: 3, maDKGiaHan: null });
    assert.ok(app.context.toasts.some(t => t.code === '59016'));
    assert.equal(voucherLoads, 2, 'lỗi voucher phải tải lại danh sách voucher');
    assert.equal(tree.root.findByType('select').props.value, '', 'lỗi voucher phải bỏ chọn voucher');
    await thanhToan(tree);
    assert.equal(posts[1].maDoi, null);
    const json = text(tree.toJSON());
    assert.ok(json.includes('Hóa đơn #900') && json.includes('Gói đã kích hoạt') && json.includes('PT 12 buổi: 26/11/2026 · 12 buổi'));
    assert.ok(!/MaDK|MaHV|MaNV|MaGoi|MaDoi/.test(json), 'không hiện mã kỹ thuật');
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

test('Gia hạn và vé Spa chỉ cho chọn một gói; tài khoản không phải lễ tân không thấy form bán', async () => {
  disconnectToken(); let role = 'LeTan';
  globalThis.fetch = async url => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: { role, MaNV: 2, MaHV: 8, MaCN: 1, HoTen: 'Ai đó', TenCN: 'CN 1' } });
    if (path === '/api/ban-goi/goi') return Response.json({ data: GOI });
    throw new Error('Unexpected path: ' + path);
  };
  let app = await mount();
  try {
    await connect(app.tree, 'l'.repeat(40));
    await act(async () => button(app.tree.root, 'Vé Spa lẻ').props.onClick());
    const spa = app.tree.root.findAll(n => n.type === 'button' && String(n.props['aria-label'] || '').startsWith('Chọn ') && text(n).includes('Vé Spa'))[0];
    await act(async () => spa.props.onClick());
    assert.equal(app.tree.root.findAll(n => text(n) === '+').length, 0, 'vé Spa không có nút tăng số lượng');
  } finally { await act(async () => app.tree.unmount()); disconnectToken(); }
  role = 'QuanLy';
  app = await mount();
  try {
    await connect(app.tree, 'q'.repeat(40));
    const json = text(app.tree.toJSON());
    assert.ok(json.includes('dành cho lễ tân'));
    assert.ok(!json.includes('Thanh toán'));
  } finally { await act(async () => app.tree.unmount()); disconnectToken(); }
});

test('Gia hạn gộp chuỗi Trọn gói còn hiệu lực, hiện ngày cuối chuỗi và ngày bắt đầu dự kiến', async () => {
  disconnectToken(); const posts = [];
  const GIA_HAN = [
    { MaDK: 12, TenGoi: 'Trọn gói 3 tháng', LoaiGoi: 'TronGoi', NgayBatDau: '2026-11-26', NgayHetHan: '2027-02-26', ConHieuLuc: 1, ChuaBatDau: 0 },
    { MaDK: 17, TenGoi: 'Trọn gói 3 tháng', LoaiGoi: 'TronGoi', NgayBatDau: '2027-02-27', NgayHetHan: '2027-05-27', ConHieuLuc: 1, ChuaBatDau: 1 },
    { MaDK: 1, TenGoi: 'Trọn gói 3 tháng', LoaiGoi: 'TronGoi', NgayBatDau: '2026-07-15', NgayHetHan: '2026-10-15', ConHieuLuc: 0 },
    { MaDK: 30, TenGoi: 'PT 12 buổi', LoaiGoi: 'GoiPT', NgayBatDau: '2026-11-01', NgayHetHan: null, SoBuoiTong: 12, SoBuoiConLai: 5, ConHieuLuc: 1, MaCN_PT: 1 },
    { MaDK: 31, TenGoi: 'PT 12 buổi', LoaiGoi: 'GoiPT', NgayBatDau: '2026-08-01', NgayHetHan: null, SoBuoiTong: 12, SoBuoiConLai: 0, ConHieuLuc: 0, MaCN_PT: 1 },
    { MaDK: 32, TenGoi: 'PT 12 buổi', LoaiGoi: 'GoiPT', NgayBatDau: '2026-08-01', NgayHetHan: null, SoBuoiTong: 12, SoBuoiConLai: 0, ConHieuLuc: 0, MaCN_PT: 2 },
  ];
  globalThis.fetch = async (url, options = {}) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: { role: 'LeTan', MaNV: 49, MaCN: 1, HoTen: 'Lễ tân A', TenCN: 'CN 1' } });
    if (path === '/api/ban-goi/goi') return Response.json({ data: GOI });
    if (path === '/api/ban-goi/hoi-vien') return Response.json({ data: [HV] });
    if (path === '/api/ban-goi/hoi-vien/8/voucher') return Response.json({ data: [] });
    if (path === '/api/ban-goi/hoi-vien/8/gia-han') return Response.json({ data: GIA_HAN });
    if (path === '/api/ban-goi/hoi-vien/8/hoa-don') return Response.json({ data: [] });
    if (path === '/api/ban-goi/hoa-don' && options.method === 'POST') { posts.push(JSON.parse(options.body)); return Response.json({ data: { MaHD: 1, ChiTiet: [], DangKyMoi: [] } }, { status: 201 }); }
    throw new Error('Unexpected path: ' + path);
  };
  const { tree } = await mount();
  try {
    await connect(tree, 'l'.repeat(40));
    await act(async () => tree.root.findByProps({ placeholder: 'Số điện thoại, CCCD hoặc họ tên' }).props.onChange({ target: { value: '0919' } }));
    await act(async () => { await button(tree.root, 'Tìm').props.onClick(); });
    await chonKetQua(tree.root, 'HV A');
    // Mua mới Trọn gói khi còn gói hiệu lực: thẻ gói bị khóa, bấm không thêm vào đơn, nút Thanh toán vẫn khóa.
    const tronCard = () => tree.root.findAll(n => n.type === 'button' && String(n.props['aria-label'] || '').startsWith('Chọn ') && text(n).includes('Trọn gói 1 tháng'))[0];
    assert.equal(tronCard().props.disabled, true);
    await act(async () => tronCard().props.onClick());
    assert.equal(tree.root.findAll(n => n.props?.['aria-label'] === 'Bỏ Trọn gói 1 tháng khỏi đơn').length, 0, 'Trọn gói không được thêm vào đơn');
    assert.equal(button(tree.root, 'Thanh toán').props.disabled, true);
    assert.equal(posts.length, 0);
    await act(async () => button(tree.root, 'Gia hạn').props.onClick());
    const radios = tree.root.findAll(n => n.type === 'input' && n.props.type === 'radio');
    assert.equal(radios.length, 3, 'chuỗi 12→17 gộp một dòng; ẩn Trọn gói 1 và PT 31 đã có gói thay; PT 30, PT 32 (chi nhánh khác) riêng');
    const json = text(tree.toJSON());
    assert.ok(json.includes('Còn hạn đến 27/05/2027') && !json.includes('chưa bắt đầu') && !json.includes('MaDK'));
    assert.ok(!json.includes('15/10/2026') && json.includes('Còn 5/12 buổi'));
    assert.deepEqual(radios.map(r => r.props.value), [12, 30, 32], 'gửi MaDK đã bắt đầu của chuỗi Trọn gói; PT 31 ẩn, PT 32 khác chi nhánh giữ');
    await act(async () => radios[0].props.onChange());
    await act(async () => tronCard().props.onClick());
    assert.ok(text(tree.toJSON()).includes('Gói mới bắt đầu từ 28/05/2027'));
    await thanhToan(tree);
    assert.equal(posts[0].maDKGiaHan, 12, 'hiện MaDK 17 nhưng gửi MaDK đã bắt đầu; SQL tự nối tiếp');
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

const vnd = n => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n);
const session = { role: 'LeTan', MaNV: 49, MaCN: 1, HoTen: 'Lễ tân A', TenCN: 'CN 1' };

test('SCRUM-90: voucher lớn hơn tiền hàng được cảnh báo, hóa đơn hiện voucher, danh sách hóa đơn gần đây mở được hóa đơn', async () => {
  disconnectToken(); const posts = []; let listLoads = 0;
  const VOUCHER = [{ MaDoi: 9, TenUuDai: 'Giảm 2 triệu', GiaTriGiam: 2000000, HanSuDung: '2026-12-31' }];
  const HD880 = { MaHD: 880, NgayLapVN: '2026-11-20 09:00', MaCN: 1, ThanhTien: 500000, MaDoi: null, TenVoucher: null, SoDangKy: 1 };
  const HD901 = { MaHD: 901, NgayLapVN: '2026-11-26 10:00', MaCN: 1, ThanhTien: 0, MaDoi: 9, TenVoucher: 'Giảm 2 triệu', SoDangKy: 0 };
  globalThis.fetch = async (url, options = {}) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: session });
    if (path === '/api/ban-goi/goi') return Response.json({ data: GOI });
    if (path === '/api/ban-goi/hoi-vien') return Response.json({ data: [HV] });
    if (path === '/api/ban-goi/hoi-vien/8/voucher') return Response.json({ data: posts.length ? [] : VOUCHER });
    if (path === '/api/ban-goi/hoi-vien/8/gia-han') return Response.json({ data: [] });
    if (path === '/api/ban-goi/hoi-vien/8/hoa-don') { listLoads++; return Response.json({ data: posts.length ? [HD901, HD880] : [HD880] }); }
    if (path === '/api/ban-goi/hoa-don/880') return Response.json({ data: { ...HD880, TongTien: 500000, GiamGia: 0, DiemCong: 500,
      ChiTiet: [{ TenHang: 'Trọn gói 1 tháng', SoLuong: 1, ThanhTienDong: 500000 }], DangKyMoi: [{ MaDK: 70, TenGoi: 'Trọn gói 1 tháng', NgayBatDau: '2026-11-20' }] } });
    if (path === '/api/ban-goi/hoa-don' && options.method === 'POST') {
      posts.push(JSON.parse(options.body));
      return Response.json({ data: { MaHD: 901, NgayLapVN: '2026-11-26 10:00', TongTien: 150000, GiamGia: 150000, ThanhTien: 0, DiemCong: 0,
        MaDoi: 9, TenVoucher: 'Giảm 2 triệu', GiaTriVoucher: 2000000, SoDangKyTao: 0,
        ChiTiet: [{ TenHang: 'Vé Spa', SoLuong: 1, ThanhTienDong: 150000 }], DangKyMoi: [] } }, { status: 201 });
    }
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(), { tree } = app;
  try {
    await connect(tree, 'l'.repeat(40));
    await act(async () => tree.root.findByProps({ placeholder: 'Số điện thoại, CCCD hoặc họ tên' }).props.onChange({ target: { value: '0919300001' } }));
    await act(async () => { await button(tree.root, 'Tìm').props.onClick(); });
    await chonKetQua(tree.root, 'HV A');
    let json = text(tree.toJSON());
    assert.ok(json.includes('Giảm 2 triệu · HSD 31/12/2026') && json.includes('Hóa đơn gần đây') && json.includes('#880'));
    await act(async () => button(tree.root, 'Vé Spa lẻ').props.onClick());
    const spa = tree.root.findAll(n => n.type === 'button' && String(n.props['aria-label'] || '').startsWith('Chọn ') && text(n).includes('Vé Spa'))[0];
    await act(async () => spa.props.onClick());
    await act(async () => tree.root.findByType('select').props.onChange({ target: { value: '9' } }));
    json = text(tree.toJSON());
    assert.ok(json.includes('lớn hơn đơn hàng') && json.includes('chỉ giảm ' + vnd(150000)), 'cảnh báo voucher lớn hơn tiền hàng');
    assert.ok(json.includes('Khách phải trả' + vnd(0)), 'tạm tính 0đ, không âm');
    await thanhToan(tree);
    assert.deepEqual(posts[0], { maHV: 8, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: 7, soLuong: 1 }], maDoi: 9, maDKGiaHan: null });
    json = text(tree.toJSON());
    assert.ok(json.includes('Hóa đơn #901') && json.includes('Giảm giá (Giảm 2 triệu)'));
    assert.ok(json.includes('Hội viên chưa có voucher'), 'voucher đã dùng biến khỏi danh sách');
    assert.equal(listLoads, 2, 'thanh toán xong tải lại hóa đơn gần đây');
    assert.ok(json.includes('#901'));
    const mo880 = tree.root.findAll(n => n.type === 'tr' && text(n).includes('#880'))[0].findByType('button');
    await act(async () => { await mo880.props.onClick(); });
    json = text(tree.toJSON());
    assert.ok(json.includes('Hóa đơn #880') && json.includes('Trọn gói 1 tháng: 20/11/2026') && !json.includes('Hóa đơn #901'));
    assert.ok(!app.context.toasts.some(t => t.type === 'error'), 'không có lỗi ngoài dự kiến');
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

test('SCRUM-90: đổi hội viên nhanh không lấy voucher của hội viên trước; lỗi tải hóa đơn không chặn voucher', async () => {
  disconnectToken(); let releaseA;
  const HV2 = { ...HV, MaHV: 9, HoTen: 'HV B', SDT: '0919300002' };
  globalThis.fetch = async url => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: session });
    if (path === '/api/ban-goi/goi') return Response.json({ data: GOI });
    if (path === '/api/ban-goi/hoi-vien') return Response.json({ data: [HV, HV2] });
    if (path === '/api/ban-goi/hoi-vien/8/voucher') return new Promise(resolve => { releaseA = () => resolve(Response.json({ data: [{ MaDoi: 3, TenUuDai: 'Voucher của A', GiaTriGiam: 100000, HanSuDung: '2026-12-31' }] })); });
    if (path === '/api/ban-goi/hoi-vien/9/voucher') return Response.json({ data: [{ MaDoi: 4, TenUuDai: 'Voucher của B', GiaTriGiam: 50000, HanSuDung: '2026-12-31' }] });
    if (/^\/api\/ban-goi\/hoi-vien\/\d+\/gia-han$/.test(path)) return Response.json({ data: [] });
    if (path === '/api/ban-goi/hoi-vien/8/hoa-don') return Response.json({ data: [] });
    if (path === '/api/ban-goi/hoi-vien/9/hoa-don') return Response.json({ error: { code: 'INTERNAL_ERROR', message: 'Lỗi thử' } }, { status: 500 });
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(), { tree } = app;
  try {
    await connect(tree, 'l'.repeat(40));
    await act(async () => tree.root.findByProps({ placeholder: 'Số điện thoại, CCCD hoặc họ tên' }).props.onChange({ target: { value: 'HV' } }));
    await act(async () => { await button(tree.root, 'Tìm').props.onClick(); });
    const pick = name => tree.root.findAllByType('button').find(n => text(n).startsWith(name));
    let pendingA;
    await act(async () => { pendingA = pick('HV A').props.onClick(); });
    await act(async () => { await pick('HV B').props.onClick(); });
    await act(async () => { releaseA(); await pendingA; });
    const options = tree.root.findAllByType('option').map(text);
    assert.ok(options.some(o => o.includes('Voucher của B')), 'hiện voucher của hội viên đang chọn');
    assert.ok(!options.some(o => o.includes('Voucher của A')), 'không hiện voucher trả về muộn của hội viên trước');
    assert.ok(app.context.toasts.some(t => t.type === 'error' && t.title === 'Không tải được hóa đơn của hội viên'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

test('Không còn Trọn gói hiệu lực: chỉ hiện gói hết hạn gần nhất', async () => {
  const { gopDangKyGiaHan } = await vite.ssrLoadModule('/src/features/ban-goi/BanGoiPage.jsx');
  const ds = [
    { MaDK: 1, LoaiGoi: 'TronGoi', NgayBatDau: '2026-01-01', NgayHetHan: '2026-04-01', ConHieuLuc: 0 },
    { MaDK: 2, LoaiGoi: 'TronGoi', NgayBatDau: '2026-07-15', NgayHetHan: '2026-10-15', ConHieuLuc: 0 },
  ];
  assert.deepEqual(gopDangKyGiaHan(ds).map(d => [d.MaDK, d.MaDKHienThi]), [[2, 2]]);
  assert.deepEqual(gopDangKyGiaHan([...ds, { MaDK: 3, LoaiGoi: 'TronGoi', NgayBatDau: '2026-11-26', NgayHetHan: '2027-02-26', ConHieuLuc: 1, ChuaBatDau: 0 },
    { MaDK: 4, LoaiGoi: 'TronGoi', NgayBatDau: '2027-02-27', NgayHetHan: '2027-05-27', ConHieuLuc: 1, ChuaBatDau: 1 }])
    .map(d => [d.MaDK, d.MaDKHienThi]), [[3, 4]]);
});
