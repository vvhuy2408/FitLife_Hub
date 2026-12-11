import assert from 'node:assert/strict';
import { test } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

test('Vietnamese dates validate real calendar days, emit ISO and synchronize text with the calendar and external resets', async () => {
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  let tree;
  try {
    const { default: DateInput, parseDateText } = await vite.ssrLoadModule('/src/components/DateInput.jsx');
    assert.equal(parseDateText('29/02/2024'), '2024-02-29');
    for (const date of ['29/02/2026', '31/04/2026', '01/01/0000', '13/20/2026']) assert.equal(parseDateText(date), '');
    const changes = [];
    const render = value => React.createElement(DateInput, { value, min: '2024-01-01', onChange: e => changes.push(e.target.value) });
    await act(async () => { tree = TestRenderer.create(render('2026-12-03')); });
    const text = () => tree.root.findAllByType('input').find(n => n.props.type === 'text');
    const calendar = () => tree.root.findAllByType('input').find(n => n.props.type === 'date');
    assert.equal(text().props.value, '03/12/2026');
    await act(async () => text().props.onChange({ target: { value: '29/02/2026' } }));
    assert.equal(changes.at(-1), ''); assert.equal(text().props['aria-invalid'], true);
    await act(async () => text().props.onChange({ target: { value: '10/12/2026' } }));
    assert.equal(changes.at(-1), '2026-12-10');
    await act(async () => calendar().props.onChange({ target: { value: '2026-12-20' } }));
    assert.equal(text().props.value, '20/12/2026'); assert.equal(changes.at(-1), '2026-12-20');
    await act(async () => tree.update(render('2027-01-02')));
    assert.equal(text().props.value, '02/01/2027');
    await act(async () => text().props.onChange({ target: { value: '' } }));
    assert.equal(changes.at(-1), '');
  } finally { if (tree) await act(async () => tree.unmount()); await vite.close(); }
});
