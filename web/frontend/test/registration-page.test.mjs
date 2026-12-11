import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

let vite, Page, CheckInPage, AppProvider, connectToken, disconnectToken;
const oldFetch = globalThis.fetch, oldMode = process.env.VITE_AUTH_MODE;
const person = { MaHV: 50, HoTen: 'Hội viên thật', SDT: '0911111101', TenCN: 'Chi nhánh A', TenHang: 'Silver', DiemHienTai: 0, DaMuaGoi: false, The: [] };
const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const button = (tree, label) => tree.root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n) === label);
before(async () => {
  process.env.VITE_AUTH_MODE = 'login';
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: Page } = await vite.ssrLoadModule('/src/features/hoi-vien/DangKyHoiVienTab.jsx'));
  ({ default: CheckInPage } = await vite.ssrLoadModule('/src/features/check-in/CheckInPage.jsx'));
  ({ AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ connectToken, disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => {
  disconnectToken(); globalThis.fetch = oldFetch; await vite.close();
  if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
});
function mock(handle) {
  globalThis.fetch = async (url, options) => {
    if (String(url).endsWith('/identity/session')) return Response.json({ data: { role: 'LeTan', MaNV: options.headers.Authorization.includes('other') ? 2 : 1, MaCN: 1, TenCN: 'Chi nhánh A', HoTen: 'Lễ tân A' } });
    return handle(new URL(url, 'http://local'), options);
  };
}
async function mount(Component = Page) {
  await connectToken('staff-token'); let tree;
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Component))); });
  return tree;
}
async function fill(tree) {
  for (const [name, value] of Object.entries({ HoTen: person.HoTen, SDT: person.SDT, CCCD: '911111111101', NgaySinh: '2000-01-01' }))
    await act(async () => tree.root.findByProps({ name }).props.onChange({ target: { name, value } }));
}
const submit = tree => tree.root.findByProps({ 'aria-label': 'Đăng ký hội viên' }).props.onSubmit({ preventDefault() {} });
test('CN01 is reachable in common login; CN01 and CN07 tabs are exposed', async () => {
  mock(async url => Response.json({ data: [] }));
  const tree = await mount(CheckInPage);
  try {
    assert.ok(button(tree, 'Đăng ký HV & Thẻ QR'));
    assert.ok(button(tree, 'Tra cứu nhanh gói'));
    assert.equal(button(tree, 'DS Check-in & Cảnh báo'), undefined);
    await act(async () => button(tree, 'Đăng ký HV & Thẻ QR').props.onClick());
    assert.ok(tree.root.findByProps({ 'aria-label': 'Đăng ký hội viên' }));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN01 blocks duplicate submissions, shows committed member, and disables issuing before purchase', async () => {
  let posts = 0, resolve;
  mock(async (_url, options) => {
    if (options.method === 'POST') { posts++; return new Promise(done => { resolve = () => done(Response.json({ data: { MaHV: 50 } })); }); }
    return Response.json({ data: person });
  });
  const tree = await mount();
  try {
    await fill(tree);
    let pending;
    await act(async () => { pending = submit(tree); submit(tree); });
    assert.equal(posts, 1);
    await act(async () => { resolve(); await pending; });
    assert.ok(text(tree.toJSON()).includes(person.HoTen));
    assert.equal(button(tree, 'Cấp thẻ').props.disabled, true);
    assert.ok(button(tree, 'Đến màn bán gói'));
    assert.equal(tree.root.findAllByType('select').some(n => n.props.name === 'MaCN'), false);
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN01 lost write response requires lookup; changing account hides private results', async () => {
  let posts = 0;
  mock(async (_url, options) => {
    if (options.method === 'POST') { posts++; throw new TypeError('connection lost'); }
    return Response.json({ data: { ...person, HoTen: 'private-member-result' } });
  });
  const tree = await mount();
  try {
    await fill(tree); await act(async () => { await submit(tree); });
    assert.ok(button(tree, 'Kiểm tra hồ sơ vừa gửi'));
    await act(async () => { await submit(tree); }); assert.equal(posts, 1);
    await act(async () => { await button(tree, 'Kiểm tra hồ sơ vừa gửi').props.onClick(); });
    assert.ok(text(tree.toJSON()).includes('private-member-result'));
    assert.equal(button(tree, 'Kiểm tra hồ sơ vừa gửi'), undefined);
    await act(async () => { await connectToken('other-token'); });
    assert.ok(!text(tree.toJSON()).includes('private-member-result'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN01 stale registration response cannot publish another account data', async () => {
  let resolve;
  mock(async (_url, options) => options.method === 'POST'
    ? new Promise(done => { resolve = () => done(Response.json({ data: { MaHV: 50 } })); })
    : Response.json({ data: person }));
  const tree = await mount();
  try {
    await fill(tree); let pending;
    await act(async () => { pending = submit(tree); });
    await act(async () => { await connectToken('other-token'); });
    await act(async () => { resolve(); await pending; });
    assert.ok(!text(tree.toJSON()).includes(person.HoTen));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
