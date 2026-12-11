import assert from 'node:assert/strict';
import { test } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

const text = node => Array.isArray(node) ? node.map(text).join('') : typeof node === 'string' ? node : node?.children?.map(text).join('') || '';

async function setup(t, commonAuth) {
  const prior = { auth: process.env.VITE_AUTH_MODE, fetch: globalThis.fetch, document: globalThis.document, storage: globalThis.sessionStorage };
  process.env.VITE_AUTH_MODE = commonAuth ? 'cookie' : 'token';
  globalThis.document = { addEventListener() {}, removeEventListener() {} };
  globalThis.sessionStorage = { getItem: () => null };
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  const context = await vite.ssrLoadModule('/src/context/AppContext.jsx');
  const session = await vite.ssrLoadModule('/src/features/auth-session.js');
  const { default: TopNavigation } = await vite.ssrLoadModule('/src/components/TopNavigation.jsx');
  const { default: Header } = await vite.ssrLoadModule('/src/components/Header.jsx');
  function Shell() {
    const { currentAccount } = context.useApp();
    return currentAccount ? React.createElement(React.Fragment, null, React.createElement(TopNavigation), React.createElement(Header)) : React.createElement('p', null, 'Đã đăng xuất');
  }
  let tree;
  t.after(async () => {
    if (tree) await act(async () => tree.unmount());
    await vite.close();
    globalThis.fetch = prior.fetch; globalThis.document = prior.document; globalThis.sessionStorage = prior.storage;
    if (prior.auth === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = prior.auth;
  });
  return { context, session, async mount() {
    await act(async () => { tree = TestRenderer.create(React.createElement(context.AppProvider, { commonAuth }, React.createElement(Shell))); });
    return tree;
  } };
}

test('Top menu preserves authenticated role access, page selection and logout failure/retry', async t => {
  const w = await setup(t, true);
  let actor, failLogout = false, pendingLogout;
  globalThis.fetch = async (url, options = {}) => {
    assert.equal(options.credentials, 'same-origin');
    if (url === '/api/auth/login') return Response.json({ data: actor });
    assert.equal(url, '/api/auth/logout');
    if (pendingLogout) await pendingLogout;
    if (failLogout) throw new TypeError('offline');
    return Response.json({ data: null });
  };
  const roles = {
    HoiVien: ['Hội Viên'], PT: ['Lịch Dạy PT'], LeTan: ['Kiểm Soát Cổng', 'Bán Gói Dịch Vụ'],
    NhanVienBanHang: ['Bán Lẻ Sản Phẩm', 'Phiếu Kho'], QuanLy: ['Kiểm Soát Cổng', 'Báo Cáo & Phân Tích'],
    GiamDoc: ['Báo Cáo & Phân Tích', 'Tài khoản nhân viên'],
  };
  let tree;
  for (const [role, expected] of Object.entries(roles)) {
    actor = { role, MaNV: 1, MaHV: 1, HoTen: 'Tên đăng nhập thật', TenCN: 'Chi nhánh thật' };
    await act(async () => w.session.login('local-test', 'unused-test-password'));
    if (!tree) tree = await w.mount();
    const nav = tree.root.findByType('nav');
    const buttons = nav.findAllByType('button');
    assert.deepEqual(buttons.map(text), expected);
    for (const button of buttons) {
      await act(async () => button.props.onClick());
      assert.equal(button.props['aria-current'], 'page');
      assert.equal(nav.findAllByType('button').filter(b => b.props['aria-current'] === 'page').length, 1);
    }
    assert.ok(text(tree.toJSON()).includes('Tên đăng nhập thật'));
    assert.ok(text(tree.toJSON()).includes('Chi nhánh thật'));
    assert.equal(tree.root.findAllByType('h1').length, 1);
    assert.equal(tree.root.findAllByType('aside').length, 0);
  }
  const signOut = () => tree.root.findAllByType('button').find(b => /Đăng xuất|Đang đăng xuất/.test(text(b)));
  failLogout = true;
  let release;
  pendingLogout = new Promise(resolve => { release = resolve; });
  let request;
  await act(async () => { request = signOut().props.onClick(); });
  assert.equal(signOut().props.disabled, true);
  await act(async () => { release(); await request; });
  assert.match(text(tree.root.findByProps({ role: 'alert' })), /Chưa xác nhận được đăng xuất/);
  assert.equal(tree.root.findAllByType('nav').length, 1);
  failLogout = false; pendingLogout = null;
  await act(async () => signOut().props.onClick());
  assert.equal(text(tree.toJSON()), 'Đã đăng xuất');
});

test('Demo account switch remains available and resets to an allowed page for every demo role', async t => {
  const w = await setup(t, false);
  const tree = await w.mount();
  for (const account of w.context.DEMO_ACCOUNTS) {
    const toggle = tree.root.findAllByType('button').find(b => b.props['aria-controls'] === 'demo-account-options');
    await act(async () => toggle.props.onClick());
    const options = tree.root.findByProps({ id: 'demo-account-options' }).findAllByType('button');
    const selected = options.find(b => text(b).includes(account.name));
    await act(async () => selected.props.onClick());
    assert.equal(toggle.props['aria-expanded'], false);
    const nav = tree.root.findByType('nav');
    assert.equal(nav.findAllByType('button').length, w.context.getAllowedPages(account.role, false).length);
    assert.equal(nav.findAllByType('button').filter(b => b.props['aria-current'] === 'page').length, 1);
    assert.ok(text(tree.toJSON()).includes(account.name));
    assert.match(text(tree.toJSON()), /Phản hồi API/);
  }
});
