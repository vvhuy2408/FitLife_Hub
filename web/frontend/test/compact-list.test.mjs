import assert from 'node:assert/strict';
import { test } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

test('Long lists preview five records, search the whole source without accents, expand and reset on a new source', async () => {
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  let tree;
  try {
    const { default: CompactList } = await vite.ssrLoadModule('/src/components/CompactList.jsx');
    const items = Array.from({ length: 8 }, (_, i) => ({ id: i, name: i === 7 ? 'Đặng Thị Hồng' : `Người ${i}`, date: i === 7 ? '2026-12-03' : '2025-01-01' }));
    const render = data => React.createElement(CompactList, { items: data, label: 'Tìm danh sách' }, rows => React.createElement('ul', null, rows.map(row => React.createElement('li', { key: row.id }, row.name))));
    await act(async () => { tree = TestRenderer.create(render(items)); });
    const input = () => tree.root.findByType('input');
    const rows = () => tree.root.findAllByType('li');
    const type = async value => act(async () => input().props.onChange({ target: { value } }));
    assert.equal(rows().length, 5);
    await type('dang hong');
    assert.equal(rows().length, 1); assert.deepEqual(rows()[0].children, ['Đặng Thị Hồng']);
    await type('03/12/2026'); assert.equal(rows().length, 1);
    await type('không tồn tại'); assert.equal(rows().length, 0);
    await type('');
    await act(async () => tree.root.findByProps({ 'aria-label': 'Tìm danh sách: Xem thêm' }).props.onClick());
    assert.equal(rows().length, 8);
    await act(async () => tree.root.findByProps({ 'aria-label': 'Tìm danh sách: Thu gọn' }).props.onClick());
    assert.equal(rows().length, 5);
    await type('dang hong');
    await act(async () => tree.update(render([{ id: 99, name: 'Nguồn mới' }])));
    assert.equal(tree.root.findAllByType('input').length, 0);
    assert.deepEqual(rows()[0].children, ['Nguồn mới']);
  } finally {
    if (tree) await act(async () => tree.unmount());
    await vite.close();
  }
});


test('Large sources grow in batches while translated labels remain searchable outside the preview', async () => {
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  let tree;
  try {
    const { default: List } = await vite.ssrLoadModule('/src/components/CompactList.jsx');
    const items = Array.from({ length: 60 }, (_, id) => ({ id, LoaiGoi: id === 59 ? 'GoiPT' : 'TronGoi' }));
    await act(async () => { tree = TestRenderer.create(React.createElement(List, { items, label: 'Danh sách' }, rows => React.createElement('ul', null, rows.map(row => React.createElement('li', { key: row.id }, row.id))))); });
    const rows = () => tree.root.findAllByType('li');
    const more = () => tree.root.findByProps({ 'aria-label': 'Danh sách: Xem thêm' });
    await act(async () => more().props.onClick()); assert.equal(rows().length, 25);
    await act(async () => more().props.onClick()); assert.equal(rows().length, 45);
    await act(async () => tree.root.findByType('input').props.onChange({ target: { value: 'huan luyen ca nhan' } }));
    assert.equal(rows().length, 1); assert.deepEqual(rows()[0].children, ['59']);
  } finally { if (tree) await act(async () => tree.unmount()); await vite.close(); }
});
