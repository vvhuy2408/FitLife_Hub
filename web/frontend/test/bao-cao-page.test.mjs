import assert from 'node:assert/strict';
import { test } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const hasButton = (root, name) => root.findAllByType('button').some(button => text(button).includes(name));

test('Màn báo cáo kết nối token, hiện đúng chức năng và bỏ phiên khi đổi tài khoản', async () => {
  const originalFetch = globalThis.fetch;
  const originalDocument = globalThis.document;
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  let tree, disconnectHuy;
  try {
    globalThis.document = { body: { style: {} } };
    const { default: BaoCaoPage } = await vite.ssrLoadModule('/src/features/bao-cao/BaoCaoPage.jsx');
    const { AppProvider, useApp, DEMO_ACCOUNTS } = await vite.ssrLoadModule('/src/context/AppContext.jsx');
    ({ disconnectHuy } = await vite.ssrLoadModule('/src/features/huy-session.js'));
    const { baoCao12ChiNhanh6Thang } = await vite.ssrLoadModule('/src/features/bao-cao/api.js');
    let context;
    function Probe() { context = useApp(); return null; }
    const calls = [];
    const directorToken = 'd'.repeat(40);
    const managerToken = 'm'.repeat(40);
    globalThis.fetch = async (url, { headers } = {}) => {
      const path = new URL(url, 'http://local').pathname;
      calls.push({ path, authorization: headers?.Authorization });
      if (path === '/api/bao-cao/session') {
        const director = headers.Authorization === 'Bearer ' + directorToken;
        return Response.json({ data: {
          role: director ? 'GiamDoc' : 'QuanLy', MaNV: director ? 1 : 5, MaCN: 2, HoTen: 'Nhân sự demo', TenCN: 'CN02'
        } });
      }
      if (path === '/api/bao-cao/12-chi-nhanh-6-thang') {
        return Response.json({ success: true, chiNhanh: [] });
      }
      throw new Error('Unexpected path: ' + path);
    };
    await act(async () => {
      tree = TestRenderer.create(React.createElement(AppProvider, null, React.createElement(Probe), React.createElement(BaoCaoPage)));
    });
    async function connect(token) {
      await act(async () => tree.root.findByProps({ id: 'huy-token' }).props.onChange({ target: { value: token } }));
      await act(async () => tree.root.findByType('form').props.onSubmit({ preventDefault() {} }));
    }

    assert.equal(hasButton(tree.root, 'So sánh 12 Chi nhánh'), false);
    assert.deepEqual(calls, []);
    await connect(directorToken);
    assert.equal(hasButton(tree.root, 'So sánh 12 Chi nhánh'), true);
    assert.equal(hasButton(tree.root, 'Job 01:00'), true);
    assert.deepEqual(await baoCao12ChiNhanh6Thang({ NgayChot: '2026-11-27' }), { success: true, chiNhanh: [] });
    assert.deepEqual(calls, [
      { path: '/api/bao-cao/session', authorization: 'Bearer ' + directorToken },
      { path: '/api/bao-cao/12-chi-nhanh-6-thang', authorization: 'Bearer ' + directorToken },
    ]);
    await act(async () => context.setCurrentAccount(DEMO_ACCOUNTS.find(account => account.role === 'QuanLy')));
    assert.equal(hasButton(tree.root, 'Lấp đầy & Doanh thu'), false);
    await connect(managerToken);
    assert.equal(hasButton(tree.root, 'Lấp đầy & Doanh thu'), true);
    assert.equal(hasButton(tree.root, 'So sánh 12 Chi nhánh'), false);
    assert.equal(hasButton(tree.root, 'Job 01:00'), false);
    await act(async () => tree.root.findAllByType('button').find(button => text(button).includes('Điều chuyển & Hoa hồng')).props.onClick());
    assert.equal(hasButton(tree.root, 'Thực hiện điều chuyển'), false);
  } finally {
    if (tree) await act(async () => tree.unmount());
    disconnectHuy?.();
    await vite.close();
    globalThis.fetch = originalFetch;
    globalThis.document = originalDocument;
  }
});
