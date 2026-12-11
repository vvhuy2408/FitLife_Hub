import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

let vite, Page, AppProvider, connectToken, disconnectToken;
const previousFetch = globalThis.fetch, previousMode = process.env.VITE_AUTH_MODE;
const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const button = (tree, label) => tree.root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n).includes(label));
const profile = id => ({ MaHV: id, HoTen: `private-member-${id}`, SDT: `090000000${id}`, TenCN: 'Chi nhánh khác',
  TenHang: 'Silver', MaTheTraCuu: 9, The: [{ MaThe: 9, MaQR: 'old-QR', TrangThai: 'Khoa' }, { MaThe: 10, MaQR: 'new-QR', TrangThai: 'DangHoatDong' }],
  DangKy: [{ MaDK: id, MaHV: id, TenGoi: 'Gói PT riêng', LoaiGoi: 'GoiPT', TenCN: 'Chi nhánh PT', NgayBatDau: '2026-01-01',
    SoBuoiConLai: 10, SoBuoiDaDat: 2, SoBuoiKhaDung: 8, TinhTrangSuDung: 'ConHieuLuc', TrangThai: 'DangHoatDong' }] });
before(async () => {
  process.env.VITE_AUTH_MODE = 'login';
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: Page } = await vite.ssrLoadModule('/src/features/hoi-vien/TraCuuNhanhGoiTab.jsx'));
  ({ AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ connectToken, disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => {
  disconnectToken(); globalThis.fetch = previousFetch; await vite.close();
  if (previousMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = previousMode;
});
function mock(handle) {
  globalThis.fetch = async (url, options) => {
    if (String(url).endsWith('/identity/session')) return Response.json({ data: { role: options.headers.Authorization.includes('manager') ? 'QuanLy' : 'LeTan',
      MaNV: options.headers.Authorization.includes('other') ? 2 : 1, MaCN: 1, HoTen: 'Lễ tân', TenCN: 'CN1' } });
    return handle(new URL(url, 'http://local'), options);
  };
}
async function mount(actor = 'staff-token') {
  await connectToken(actor); let tree;
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Page))); });
  return tree;
}
async function input(tree, kind, value) {
  await act(async () => tree.root.findByProps({ 'aria-label': 'Tìm theo' }).props.onChange({ target: { value: kind } }));
  await act(async () => tree.root.findByProps({ 'aria-label': 'Giá trị tra cứu' }).props.onChange({ target: { value } }));
}
const submit = tree => tree.root.findByProps({ 'aria-label': 'Tra cứu hội viên' }).props.onSubmit({ preventDefault() {} });
test('CN07 exact QR lookup shows matching locked card, real packages and remaining/reserved/available sessions', async () => {
  let query;
  mock(async (url, options) => { assert.equal(options.method, 'GET'); query = url.searchParams; return Response.json({ data: profile(1) }); });
  const tree = await mount();
  try {
    await input(tree, 'MaQR', ' aA+QR '); await act(async () => { await submit(tree); });
    assert.equal(query.get('MaQR'), ' aA+QR '); assert.equal([...query.keys()].length, 1);
    const result = text(tree.toJSON());
    for (const s of ['Thẻ #9 · Thẻ đang tra cứu', 'Đã khóa', 'Đang hoạt động', 'Gói PT riêng', 'Còn: 10', 'Đã đặt: 2', 'Khả dụng: 8', 'Chi nhánh khác']) assert.ok(result.includes(s), s);
    assert.equal(button(tree, 'Cấp thẻ'), undefined);
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN07 name results remain preliminary until explicit selection; limit notice is shown', async () => {
  const calls = [];
  mock(async url => {
    calls.push(url.pathname);
    return Response.json({ data: url.pathname.endsWith('tim-ten')
      ? { KetQua: [{ MaHV: 1, HoTen: 'Tên giống nhau', SDTAn: '0900***001', TenCN: 'CN1' }, { MaHV: 2, HoTen: 'Tên giống nhau', SDTAn: '0900***002', TenCN: 'CN2' }], ConKetQua: true }
      : profile(2) });
  });
  const tree = await mount();
  try {
    await input(tree, 'hoTen', 'Tên giống nhau'); await act(async () => { await submit(tree); });
    assert.equal(calls.length, 1); assert.ok(!text(tree.toJSON()).includes('Gói PT riêng'));
    assert.ok(text(tree.toJSON()).includes('50 kết quả đầu'));
    await act(async () => { await button(tree, '0900***002').props.onClick(); });
    assert.equal(calls.length, 2); assert.ok(text(tree.toJSON()).includes('private-member-2'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN07 stale lookup cannot overwrite a newer search even when transport ignores abort', async () => {
  const responses = [];
  mock(async () => new Promise(resolve => responses.push(resolve)));
  const tree = await mount();
  try {
    await input(tree, 'maHV', '1'); let first, second;
    await act(async () => { first = submit(tree); });
    await input(tree, 'maHV', '2');
    await act(async () => { second = submit(tree); });
    await act(async () => { responses[1](Response.json({ data: profile(2) })); await second; });
    await act(async () => { responses[0](Response.json({ data: profile(1) })); await first; });
    assert.ok(text(tree.toJSON()).includes('private-member-2')); assert.ok(!text(tree.toJSON()).includes('private-member-1'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN07 failed search hides old details and distinguishes network errors from empty results', async () => {
  let failure = false;
  mock(async () => { if (failure) throw new TypeError('network unavailable'); return Response.json({ data: profile(1) }); });
  const tree = await mount();
  try {
    await input(tree, 'maHV', '1'); await act(async () => { await submit(tree); });
    failure = true; await input(tree, 'maHV', '2'); await act(async () => { await submit(tree); });
    assert.ok(!text(tree.toJSON()).includes('private-member-1'));
    assert.ok(tree.root.findByProps({ role: 'alert' }));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN07 clears details when session changes and refuses manager access', async () => {
  mock(async () => Response.json({ data: profile(1) }));
  const tree = await mount();
  try {
    await input(tree, 'maHV', '1'); await act(async () => { await submit(tree); });
    await act(async () => { await connectToken('other-token'); });
    assert.ok(!text(tree.toJSON()).includes('private-member-1'));
    await act(async () => { await connectToken('manager-token'); });
    assert.equal(tree.root.findAllByType('form').length, 0);
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
