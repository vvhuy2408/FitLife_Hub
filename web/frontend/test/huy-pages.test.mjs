import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';
let vite, CheckInPage, HoiVienPage, AppProvider, useApp, disconnectHuy;
const previousFetch = globalThis.fetch, previousDocument = globalThis.document;
before(async () => {
  globalThis.document = { body: { style: {} } };
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: CheckInPage } = await vite.ssrLoadModule('/src/features/check-in/CheckInPage.jsx'));
  ({ default: HoiVienPage } = await vite.ssrLoadModule('/src/features/hoi-vien/HoiVienPage.jsx'));
  ({ AppProvider, useApp } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ disconnectHuy } = await vite.ssrLoadModule('/src/features/huy-session.js'));
});
after(async () => { await vite.close(); globalThis.fetch = previousFetch; globalThis.document = previousDocument; });
const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const button = (root, label) => root.findAllByType('button').find(n => text(n).includes(label));
async function mount(Page) {
  let context, tree;
  function Probe() { context = useApp(); return null; }
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, null, React.createElement(Probe), React.createElement(Page))); });
  return { tree, get context() { return context; } };
}
async function connect(tree, token) {
  await act(async () => tree.root.findByProps({ id: 'huy-token' }).props.onChange({ target: { value: token } }));
  await act(async () => { await tree.root.findByType('form').props.onSubmit({ preventDefault() {} }); });
}
test('Check-in page uses real gates, blocks duplicate clicks, recovers from lost response and clears old identity data', async () => {
  disconnectHuy(); let posts = 0, rejectWrite;
  globalThis.fetch = async (url, options) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/huy/session') return Response.json({ data: { role: 'LeTan', MaNV: 1, MaCN: 1, HoTen: 'Staff A', TenCN: 'CN A' } });
    if (path === '/api/check-in/thiet-bi') return Response.json({ data: [{ MaThietBi: 9, TenThietBi: 'Cổng thật' }] });
    if (path === '/api/check-in/log') return Response.json({ data: [{ MaCheckIn: 'private-log', MaHV: 1, MaThietBi: 9, MaKetQua: 'OK' }] });
    if (path === '/api/check-in') { posts++; return new Promise((_resolve, reject) => { rejectWrite = reject; }); }
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(CheckInPage), { tree } = app;
  try {
    await connect(tree, 'staff-token');
    assert.ok(text(tree.toJSON()).includes('Cổng thật'));
    const input = tree.root.findByProps({ placeholder: 'T5-HUY-TRON_HET_HAN' });
    await act(async () => input.props.onChange({ target: { value: 'QR' } }));
    await act(async () => { input.props.onKeyDown({ key: 'Enter' }); button(tree.root, 'Quét')?.props.onClick(); });
    assert.equal(posts, 1);
    await act(async () => rejectWrite(new TypeError('network failed')));
    assert.equal(button(tree.root, 'Quét').props.disabled, false);
    assert.ok(app.context.toasts.some(t => t.message.includes('Chưa nhận được kết quả')));
    await act(async () => app.context.setCurrentAccount({ id: 'other', role: 'HoiVien', MaHV: 2 }));
    assert.ok(!JSON.stringify(tree.toJSON()).includes('private-log'));
  } finally { await act(async () => tree.unmount()); disconnectHuy(); }
});
test('Member page runs independently of PT backend, maps InBody, saves rating, reloads and hides another identity', async () => {
  disconnectHuy(); let rated = false, ratingPosts = 0;
  globalThis.fetch = async (url, options) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/huy/session') return Response.json({ data: { role: 'HoiVien', MaHV: 1, MaCN: 1, HoTen: 'Member A', TenCN: 'CN A' } });
    if (path.endsWith('/dang-ky')) return Response.json({ data: [{ MaDK: 1, TenGoi: 'Gói riêng A', LoaiGoi: 'TronGoi', TrangThai: 'DangHoatDong' }] });
    if (path.endsWith('/check-in')) return Response.json({ data: [] });
    if (path.endsWith('/buoi-tap')) return Response.json({ data: [{ MaBuoiTap: 7, NoiDungTap: 'Session A', DaDanhGia: rated, SoSao: rated ? 5 : null }] });
    if (path.endsWith('/inbody')) return Response.json({ data: [{ MaInBody: 4, TyLeMo_PBF: 19.35, KhoiLuongCo_SMM: 31.25, BMI: 23.5 }] });
    if (path.endsWith('/danh-gia')) { ratingPosts++; rated = true; return Response.json({ data: { MaDanhGia: 1 } }, { status: 201 }); }
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(HoiVienPage), { tree } = app;
  try {
    // Vỹ's existing mock tab still opens with the shared demo member, without Huy API login.
    await act(async () => app.context.setCurrentAccount({ id: 'demo-member', role: 'HoiVien', MaHV: 6 }));
    assert.ok(text(tree.toJSON()).includes('Gói PT 10 Buổi'));
    await connect(tree, 'member-token');
    assert.ok(text(tree.toJSON()).includes('Gói riêng A'));
    await act(async () => button(tree.root, 'Buổi tập, Đánh giá').props.onClick());
    assert.ok(text(tree.toJSON()).includes('19.35%'));
    await act(async () => button(tree.root, 'Gửi đánh giá').props.onClick());
    await act(async () => { await tree.root.findAllByType('button').filter(n => text(n) === 'Gửi đánh giá').at(-1).props.onClick(); });
    assert.equal(ratingPosts, 1);
    assert.ok(text(tree.toJSON()).includes('5/5'));
    await act(async () => app.context.setCurrentAccount({ id: 'other', role: 'HoiVien', MaHV: 2 }));
    assert.ok(!text(tree.toJSON()).includes('Session A'));
  } finally { await act(async () => tree.unmount()); disconnectHuy(); }
});
