import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

let vite, Page, Parent, AppProvider, connectToken, disconnectToken;
const oldFetch = globalThis.fetch, oldDocument = globalThis.document, oldMode = process.env.VITE_AUTH_MODE;
const text = n => typeof n === 'string' ? n : n?.children?.map(text).join('') || '';
const button = (tree, label) => tree.root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n).trim() === label);
const packages = [{ MaGoi: 1, TenGoi: 'Trọn gói thật', LoaiGoi: 'TronGoi', GiaTien: 1200000, ThoiHanThang: 3 },
  { MaGoi: 2, TenGoi: 'PT thật', LoaiGoi: 'GoiPT', GiaTien: 900000, SoBuoiPT: 12 }, { MaGoi: 3, TenGoi: 'Spa', LoaiGoi: 'VeSpaLe', GiaTien: 100000 }];
const registrations = [{ MaDK: 10, TenGoi: 'private-member-package', LoaiGoi: 'TronGoi', ConHieuLuc: 1, TrangThai: 'DangHoatDong' },
  { MaDK: 11, TenGoi: 'PT cũ', LoaiGoi: 'GoiPT', ConHieuLuc: 0, TrangThai: 'HetHan' },
  { MaDK: 12, TenGoi: 'Chưa bắt đầu', LoaiGoi: 'TronGoi', ChuaBatDau: 1 },
  { MaDK: 13, TenGoi: 'Đã hủy', LoaiGoi: 'TronGoi', TrangThai: 'DaHuy' }];
const invoice = { MaHD: 70, KenhBan: 'Online', ThanhTien: 1100000, DiemCong: 1100, DangKyMoi: [{ MaDK: 30, TenGoi: 'Trọn gói thật', NgayBatDau: '2030-01-02', NgayHetHan: '2030-04-02' }] };
before(async () => {
  process.env.VITE_AUTH_MODE = 'login'; globalThis.document = { body: { style: {} } };
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: Page } = await vite.ssrLoadModule('/src/features/hoi-vien/GiaHanGoiTab.jsx'));
  ({ default: Parent } = await vite.ssrLoadModule('/src/features/hoi-vien/HoiVienPage.jsx'));
  ({ AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ connectToken, disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => {
  disconnectToken(); globalThis.fetch = oldFetch; globalThis.document = oldDocument; await vite.close();
  if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
});
function setup(write = async () => Response.json({ data: invoice }), readInvoice) {
  const s = { invoices: [], writes: [], failRead: false };
  globalThis.fetch = async (url, options) => {
    const path = new URL(url, 'http://local').pathname;
    const other = options.headers.Authorization?.includes('other');
    if (path.endsWith('/identity/session')) return Response.json({ data: { role: 'HoiVien', MaHV: other ? 2 : 1, HoTen: 'Member' } });
    if (options.method === 'POST') { s.writes.push(JSON.parse(options.body)); return write(s, options); }
    if (path.match(/\/ban-goi\/hoa-don\/\d+$/)) return readInvoice ? readInvoice(s, path) : Response.json({ data: invoice });
    if (s.failRead) throw new TypeError('read failed');
    if (path.endsWith('/ban-goi/goi')) return Response.json({ data: packages });
    if (path.endsWith('/gia-han')) return Response.json({ data: other ? [] : registrations });
    if (path.endsWith('/voucher')) return Response.json({ data: [{ MaDoi: 4, TenUuDai: 'Voucher thật', GiaTriGiam: 100000, HanSuDung: '2030-01-01' }] });
    if (path.endsWith('/hoa-don')) return Response.json({ data: other ? [] : s.invoices });
    return Response.json({ data: [] }); // Các tab PT/lịch sử vẫn mount trong trang hội viên.
  };
  return s;
}
async function mount(Component = Page) {
  await connectToken('member-token'); let tree;
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Component))); });
  return tree;
}
async function choose(tree, label, value) { await act(async () => tree.root.findByProps({ 'aria-label': label }).props.onChange({ target: { value } })); }
async function confirm(tree) {
  await choose(tree, 'Đăng ký muốn gia hạn', '10'); await choose(tree, 'Gói gia hạn', '1'); await choose(tree, 'Voucher gia hạn', '4');
  await act(async () => tree.root.findByProps({ 'aria-label': 'Gia hạn gói' }).props.onSubmit({ preventDefault() {} }));
  await act(async () => tree.root.findByProps({ type: 'checkbox' }).props.onChange({ target: { checked: true } }));
}
const close = async tree => { await act(async () => tree.unmount()); disconnectToken(); };
test('CN03 exposes the tab in common login and preserves it when switching tabs', async () => {
  setup(); const tree = await mount(Parent);
  try {
    await act(async () => button(tree, 'Gia hạn gói').props.onClick());
    await choose(tree, 'Đăng ký muốn gia hạn', '10');
    await act(async () => button(tree, 'Buổi tập, Đánh giá & InBody').props.onClick());
    await act(async () => button(tree, 'Gia hạn gói').props.onClick());
    assert.equal(tree.root.findByProps({ 'aria-label': 'Đăng ký muốn gia hạn' }).props.value, '10');
  } finally { await close(tree); }
});
test('CN03 filters future/cancelled registrations and enforces matching type, no Spa/cash', async () => {
  setup(); const tree = await mount();
  try {
    const choices = tree.root.findByProps({ 'aria-label': 'Đăng ký muốn gia hạn' }).findAllByType('option');
    assert.deepEqual(choices.map(n => String(n.props.value)), ['', '10', '11']);
    await choose(tree, 'Đăng ký muốn gia hạn', '11');
    assert.deepEqual(tree.root.findByProps({ 'aria-label': 'Gói gia hạn' }).findAllByType('option').map(n => String(n.props.value)), ['', '2']);
    assert.deepEqual(tree.root.findByProps({ 'aria-label': 'Phương thức gia hạn' }).findAllByType('option').map(n => n.props.value), ['VNPay', 'The']);
  } finally { await close(tree); }
});
test('CN03 submits once with IDs only, shows committed invoice and keeps result if reload fails', async () => {
  let resolve;
  const s = setup(async state => new Promise(done => { resolve = () => { state.failRead = true; done(Response.json({ data: invoice })); }; }));
  const tree = await mount();
  try {
    await confirm(tree); let first;
    await act(async () => { first = button(tree, 'Xác nhận gia hạn demo').props.onClick(); button(tree, 'Xác nhận gia hạn demo').props.onClick(); });
    assert.equal(s.writes.length, 1);
    assert.deepEqual(s.writes[0], { phuongThucTT: 'VNPay', maDKGiaHan: 10, danhSachGoi: [{ maGoi: 1, soLuong: 1 }], maDoi: 4 });
    await act(async () => { resolve(); await first; });
    assert.ok(text(tree.toJSON()).includes('Gói vừa gia hạn: Trọn gói thật')); assert.ok(text(tree.toJSON()).includes('Chi tiết hóa đơn'));
    assert.equal(button(tree, 'Gia hạn gói khác').props.disabled, true);
  } finally { await close(tree); }
});
test('CN03 known commit with missing detail reads invoice without another POST', async () => {
  const s = setup(async () => Response.json({ data: { MaHD: 70, DangKyMoi: null, CanhBao: 'Đã tạo hóa đơn, không thanh toán lại.' } }));
  const tree = await mount();
  try {
    await confirm(tree); await act(async () => { await button(tree, 'Xác nhận gia hạn demo').props.onClick(); });
    await act(async () => { await button(tree, 'Tải lại hóa đơn').props.onClick(); });
    assert.ok(text(tree.toJSON()).includes('Gói vừa gia hạn: Trọn gói thật')); assert.equal(s.writes.length, 1);
  } finally { await close(tree); }
});
test('CN03 lost response persists its lock across remount and reconciles via GET only', async () => {
  const s = setup(async state => { state.invoices = [{ MaHD: 70, ThanhTien: 1100000, KenhBan: 'Online' }]; throw new TypeError('response lost'); });
  let tree = await mount();
  try {
    await confirm(tree); await act(async () => { await button(tree, 'Xác nhận gia hạn demo').props.onClick(); });
    assert.equal(button(tree, 'Tiếp tục gia hạn').props.disabled, true);
    await close(tree); tree = await mount();
    await act(async () => button(tree, 'Tải lại gói và hóa đơn').props.onClick());
    assert.equal(button(tree, 'Tiếp tục gia hạn').props.disabled, true);
    await act(async () => { await button(tree, 'Xem hóa đơn').props.onClick(); });
    await act(async () => button(tree, 'Đã đối chiếu, kết thúc lượt này').props.onClick());
    assert.equal(s.writes.length, 1); assert.ok(button(tree, 'Gia hạn gói khác'));
  } finally { await close(tree); }
});
test('CN03 locked-card rejection requires refresh and never presents a successful invoice', async () => {
  const s = setup(async () => Response.json({ error: { code: '52607', message: 'Thẻ chưa hoạt động' } }, { status: 409 }));
  const tree = await mount();
  try {
    await confirm(tree); await act(async () => { await button(tree, 'Xác nhận gia hạn demo').props.onClick(); });
    assert.equal(button(tree, 'Tiếp tục gia hạn').props.disabled, true); assert.ok(text(tree.toJSON()).includes('Thẻ chưa hoạt động'));
    assert.ok(!button(tree, 'Tải lại hóa đơn')); assert.equal(s.writes.length, 1);
    await act(async () => button(tree, 'Tải lại gói và hóa đơn').props.onClick());
    await choose(tree, 'Đăng ký muốn gia hạn', '10'); await choose(tree, 'Gói gia hạn', '1');
    assert.equal(button(tree, 'Tiếp tục gia hạn').props.disabled, false);
  } finally { await close(tree); }
});
test('CN03 malformed success cannot unlock payment; only online registration invoices can be reconciled', async () => {
  const s = setup(async state => { state.invoices = [{ MaHD: 70 }]; return Response.json({ data: null }); },
    async () => Response.json({ data: { ...invoice, KenhBan: 'TaiQuay' } }));
  const tree = await mount();
  try {
    await confirm(tree); await act(async () => { await button(tree, 'Xác nhận gia hạn demo').props.onClick(); });
    await act(async () => button(tree, 'Tải lại gói và hóa đơn').props.onClick());
    assert.equal(button(tree, 'Tiếp tục gia hạn').props.disabled, true);
    await act(async () => { await button(tree, 'Xem hóa đơn').props.onClick(); });
    assert.equal(button(tree, 'Đã đối chiếu, kết thúc lượt này').props.disabled, true);
    setup(); await act(async () => { await button(tree, 'Tải lại hóa đơn').props.onClick(); });
    await act(async () => button(tree, 'Đã đối chiếu, kết thúc lượt này').props.onClick());
    assert.equal(s.writes.length, 1);
  } finally { await close(tree); }
});
test('CN03 changing session during payment cannot expose the previous invoice', async () => {
  let resolve; setup(async () => new Promise(done => { resolve = () => done(Response.json({ data: invoice })); }));
  const tree = await mount();
  try {
    await confirm(tree); let first;
    await act(async () => { first = button(tree, 'Xác nhận gia hạn demo').props.onClick(); });
    await act(async () => { await connectToken('other-token'); });
    assert.ok(!text(tree.toJSON()).includes('private-member-package'));
    await act(async () => { resolve(); await first; });
    assert.ok(!text(tree.toJSON()).includes('Chi tiết hóa đơn')); assert.equal(button(tree, 'Tải lại gói và hóa đơn').props.disabled, false);
  } finally { await close(tree); }
});
