// Kiểm thử màn bán gói (Quyên, Task 8) với fetch giả: dữ liệu gửi lên API, kết quả hóa đơn,
// lỗi voucher và chặn tài khoản không phải lễ tân. Chạy: npm run test:quyen
import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';
let vite, BanGoiPage, AppProvider, useApp, disconnectHuy;
const previousFetch = globalThis.fetch, previousDocument = globalThis.document;
before(async () => {
  globalThis.document = { body: { style: {} } };
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: BanGoiPage } = await vite.ssrLoadModule('/src/features/ban-goi/BanGoiPage.jsx'));
  ({ AppProvider, useApp } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ disconnectHuy } = await vite.ssrLoadModule('/src/features/huy-session.js'));
});
after(async () => { await vite.close(); globalThis.fetch = previousFetch; globalThis.document = previousDocument; });
const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const button = (root, label) => root.findAllByType('button').find(n => text(n).includes(label));
async function mount() {
  let context, tree;
  function Probe() { context = useApp(); return null; }
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, null, React.createElement(Probe), React.createElement(BanGoiPage))); });
  return { tree, get context() { return context; } };
}
async function connect(tree, token) {
  await act(async () => tree.root.findByProps({ id: 'huy-token' }).props.onChange({ target: { value: token } }));
  await act(async () => { await tree.root.findAllByType('form')[0].props.onSubmit({ preventDefault() {} }); });
}
const GOI = [
  { MaGoi: 1, TenGoi: 'Trọn gói 1 tháng', LoaiGoi: 'TronGoi', ThoiHanThang: 1, SoBuoiPT: null, GiaTien: 500000 },
  { MaGoi: 4, TenGoi: 'PT 12 buổi', LoaiGoi: 'GoiPT', ThoiHanThang: null, SoBuoiPT: 12, GiaTien: 1000000 },
  { MaGoi: 7, TenGoi: 'Vé Spa', LoaiGoi: 'VeSpaLe', ThoiHanThang: null, SoBuoiPT: null, GiaTien: 150000 },
];
const HV = { MaHV: 8, HoTen: 'HV A', SDT: '0919300001', MaCN: 1, ChiNhanhDangKy: 'CN 1', CoTheHoatDong: 1, TenHang: 'Silver', DiemHienTai: 10 };

test('Lễ tân bán gói PT: gửi đúng payload, không gửi chi nhánh/người lập, hiện MaDK để check-in', async () => {
  disconnectHuy(); const posts = []; let voucherLoads = 0;
  globalThis.fetch = async (url, options = {}) => {
    const u = new URL(url, 'http://local'), path = u.pathname;
    if (path === '/api/huy/session') return Response.json({ data: { role: 'LeTan', MaNV: 49, MaCN: 1, HoTen: 'Lễ tân A', TenCN: 'CN 1' } });
    if (path === '/api/ban-goi/goi') return Response.json({ data: GOI });
    if (path === '/api/ban-goi/hoi-vien') { assert.equal(u.searchParams.get('tuKhoa'), '0919300001'); return Response.json({ data: [HV] }); }
    if (path === '/api/ban-goi/hoi-vien/8/voucher') { voucherLoads++; return Response.json({ data: [{ MaDoi: 3, TenUuDai: 'Giảm 100k', GiaTriGiam: 100000, HanSuDung: '2026-12-31' }] }); }
    if (path === '/api/ban-goi/hoi-vien/8/gia-han') return Response.json({ data: [] });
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
    assert.ok(text(tree.toJSON()).includes('MaNV 49'));
    const search = tree.root.findByProps({ placeholder: 'Nhập SĐT, CCCD hoặc họ tên hội viên...' });
    await act(async () => search.props.onChange({ target: { value: '0919300001' } }));
    await act(async () => { await button(tree.root, 'Tìm').props.onClick(); });
    assert.ok(text(tree.toJSON()).includes('HV A'));
    const card = tree.root.findAll(n => n.type === 'div' && typeof n.props.onClick === 'function' && text(n).includes('PT 12 buổi'))[0];
    await act(async () => card.props.onClick());
    await act(async () => tree.root.findByType('select').props.onChange({ target: { value: '3' } }));
    await act(async () => { await button(tree.root, 'Thanh toán').props.onClick(); });
    assert.deepEqual(posts[0], { maHV: 8, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: 4, soLuong: 1 }], maDoi: 3, maDKGiaHan: null });
    assert.ok(app.context.toasts.some(t => t.code === '59016'));
    assert.equal(voucherLoads, 2, 'lỗi voucher phải tải lại danh sách voucher');
    assert.equal(tree.root.findByType('select').props.value, '', 'lỗi voucher phải bỏ chọn voucher');
    await act(async () => { await button(tree.root, 'Thanh toán').props.onClick(); });
    assert.equal(posts[1].maDoi, null);
    const json = text(tree.toJSON());
    assert.ok(json.includes('Hóa đơn #900') && json.includes('MaDK 501'));
  } finally { await act(async () => tree.unmount()); disconnectHuy(); }
});

test('Gia hạn và vé Spa chỉ cho chọn một gói; tài khoản không phải lễ tân không thấy form bán', async () => {
  disconnectHuy(); let role = 'LeTan';
  globalThis.fetch = async url => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/huy/session') return Response.json({ data: { role, MaNV: 2, MaHV: 8, MaCN: 1, HoTen: 'Ai đó', TenCN: 'CN 1' } });
    if (path === '/api/ban-goi/goi') return Response.json({ data: GOI });
    throw new Error('Unexpected path: ' + path);
  };
  let app = await mount();
  try {
    await connect(app.tree, 'l'.repeat(40));
    await act(async () => button(app.tree.root, 'Vé Spa lẻ').props.onClick());
    const spa = app.tree.root.findAll(n => n.type === 'div' && typeof n.props.onClick === 'function' && text(n).includes('Vé Spa'))[0];
    await act(async () => spa.props.onClick());
    assert.equal(app.tree.root.findAll(n => text(n) === '+').length, 0, 'vé Spa không có nút tăng số lượng');
  } finally { await act(async () => app.tree.unmount()); disconnectHuy(); }
  role = 'QuanLy';
  app = await mount();
  try {
    await connect(app.tree, 'q'.repeat(40));
    const json = text(app.tree.toJSON());
    assert.ok(json.includes('chỉ dành cho lễ tân'));
    assert.ok(!json.includes('Thanh toán'));
  } finally { await act(async () => app.tree.unmount()); disconnectHuy(); }
});

test('Gia hạn gộp chuỗi Trọn gói còn hiệu lực, hiện ngày cuối chuỗi và ngày bắt đầu dự kiến', async () => {
  disconnectHuy(); const posts = [];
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
    if (path === '/api/huy/session') return Response.json({ data: { role: 'LeTan', MaNV: 49, MaCN: 1, HoTen: 'Lễ tân A', TenCN: 'CN 1' } });
    if (path === '/api/ban-goi/goi') return Response.json({ data: GOI });
    if (path === '/api/ban-goi/hoi-vien') return Response.json({ data: [HV] });
    if (path === '/api/ban-goi/hoi-vien/8/voucher') return Response.json({ data: [] });
    if (path === '/api/ban-goi/hoi-vien/8/gia-han') return Response.json({ data: GIA_HAN });
    if (path === '/api/ban-goi/hoa-don' && options.method === 'POST') { posts.push(JSON.parse(options.body)); return Response.json({ data: { MaHD: 1, ChiTiet: [], DangKyMoi: [] } }, { status: 201 }); }
    throw new Error('Unexpected path: ' + path);
  };
  const { tree } = await mount();
  try {
    await connect(tree, 'l'.repeat(40));
    await act(async () => tree.root.findByProps({ placeholder: 'Nhập SĐT, CCCD hoặc họ tên hội viên...' }).props.onChange({ target: { value: '0919' } }));
    await act(async () => { await button(tree.root, 'Tìm').props.onClick(); });
    // Mua mới Trọn gói khi còn gói hiệu lực: cảnh báo dùng Gia hạn (bản gốc sp_TaoDangKyGoi không nối tiếp mua mới).
    const tronCard = () => tree.root.findAll(n => n.type === 'div' && typeof n.props.onClick === 'function' && text(n).includes('Trọn gói 1 tháng'))[0];
    await act(async () => tronCard().props.onClick());
    assert.ok(text(tree.toJSON()).includes('Hội viên còn Trọn gói đến 2027-05-27') && text(tree.toJSON()).includes('hãy dùng tab Gia hạn'));
    assert.ok(!text(tree.toJSON()).includes('dự kiến bắt đầu'));
    await act(async () => button(tree.root, 'Gia hạn').props.onClick());
    const radios = tree.root.findAll(n => n.type === 'input' && n.props.type === 'radio');
    assert.equal(radios.length, 3, 'chuỗi 12→17 gộp một dòng; ẩn Trọn gói 1 và PT 31 đã có gói thay; PT 30, PT 32 (chi nhánh khác) riêng');
    const json = text(tree.toJSON());
    assert.ok(json.includes('Từ 2027-02-27 (chưa bắt đầu)') && json.includes('Hết hạn 2027-05-27') && json.includes('MaDK: 17'));
    assert.ok(!json.includes('2026-10-15') && json.includes('Còn 5/12 buổi') && json.includes('MaDK: 32') && !json.includes('MaDK: 31'));
    await act(async () => radios[0].props.onChange());
    await act(async () => tronCard().props.onClick());
    assert.ok(text(tree.toJSON()).includes('dự kiến bắt đầu từ 2027-05-28'));
    await act(async () => { await button(tree.root, 'Thanh toán').props.onClick(); });
    assert.equal(posts[0].maDKGiaHan, 12, 'hiện MaDK 17 nhưng gửi MaDK đã bắt đầu; SQL tự nối tiếp');
  } finally { await act(async () => tree.unmount()); disconnectHuy(); }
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
