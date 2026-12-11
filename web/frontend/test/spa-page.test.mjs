import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

let vite, Page, AppProvider, connectToken, disconnectToken;
const oldFetch = globalThis.fetch, oldMode = process.env.VITE_AUTH_MODE;
const text = n => typeof n === 'string' ? n : n?.children?.map(text).join('') || '';
const button = (tree, label) => tree.root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n).trim() === label);
const ticket = { MaHD: 20, TenCN: 'private-spa-branch', MaCN: 1, TrangThaiSuDung: 'ChuaDatLich', MaLichSpa: null };
const slot = { MaKTV: 3, MaCa: 4, TenKTV: 'KTV thật', GioBatDau: '09:00', GioKetThuc: '10:00' };
const appointment = { MaLichSpa: 8, MaHD: 20, MaKTV: 3, MaCa: 4, MaChuyenMon: 1, NgayHen: '2030-01-01',
  TenKTV: 'KTV thật', TenCN: 'private-spa-branch', TenChuyenMon: 'Massage thật', GioBatDau: '09:00', GioKetThuc: '10:00', TrangThai: 'DaDat', CoTheDoiHuy: true };
before(async () => {
  process.env.VITE_AUTH_MODE = 'login';
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: Page } = await vite.ssrLoadModule('/src/features/hoi-vien/DatLichSpaTab.jsx'));
  ({ AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ connectToken, disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => {
  disconnectToken(); globalThis.fetch = oldFetch; await vite.close();
  if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
});
function setup(write = async () => Response.json({ data: { MaLichSpa: 8 } }), readSlots, readAppointments) {
  const state = { tickets: [{ ...ticket }], appointments: [], writes: [] };
  globalThis.fetch = async (url, options) => {
    const path = new URL(url, 'http://local');
    if (path.pathname.endsWith('/identity/session')) return Response.json({ data: { role: 'HoiVien', MaHV: options.headers.Authorization.includes('other') ? 2 : 1, HoTen: 'Member' } });
    if (options.method !== 'GET') { state.writes.push({ path: path.pathname, method: options.method, body: JSON.parse(options.body) }); return write(state, path, options); }
    if (path.pathname.endsWith('/dich-vu')) return Response.json({ data: { NgayVN: '2026-11-28', DichVu: [{ MaChuyenMon: 1, TenChuyenMon: 'Massage thật' }] } });
    if (path.pathname.endsWith('/ve')) return Response.json({ data: options.headers.Authorization.includes('other') ? [] : state.tickets });
    if (path.pathname.endsWith('/lich')) return Response.json({ data: options.headers.Authorization.includes('other') ? [] : readAppointments ? readAppointments(state, path) : state.appointments });
    if (path.pathname.endsWith('/ca-trong')) return readSlots ? readSlots(path) : Response.json({ data: [slot] });
    throw new Error('Unexpected path: ' + path.pathname);
  };
  return state;
}
async function mount() {
  await connectToken('member-token'); let tree;
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Page))); });
  return tree;
}
async function selectSlot(tree) {
  await act(async () => tree.root.findByProps({ 'aria-label': 'Ca trống và kỹ thuật viên' }).props.onChange({ target: { value: '3-4' } }));
}
const submit = tree => tree.root.findByProps({ 'aria-label': 'Đặt lịch Spa' }).props.onSubmit({ preventDefault() {} });
test('CN06 books once, reloads real appointment/ticket state, and valid cancellation releases ticket', async () => {
  let resolve;
  const state = setup(async (s, path) => {
    if (path.pathname.endsWith('/huy')) { s.appointments = [{ ...appointment, TrangThai: 'DaHuy', CoTheDoiHuy: false }]; s.tickets = [{ ...ticket }]; return Response.json({ data: { TrangThai: 'DaHuy' } }); }
    return new Promise(done => { resolve = () => { s.appointments = [appointment]; s.tickets = [{ ...ticket, MaLichSpa: 8, TrangThaiSuDung: 'DaDat' }]; done(Response.json({ data: { MaLichSpa: 8 } })); }; });
  });
  const tree = await mount();
  try {
    await selectSlot(tree); let pending;
    await act(async () => { pending = submit(tree); submit(tree); }); assert.equal(state.writes.length, 1);
    await act(async () => { resolve(); await pending; });
    assert.ok(tree.root.findAllByProps({ 'data-testid': 'spa-appointment-8' }).length > 0); assert.equal(button(tree, 'Đặt lịch Spa').props.disabled, true);
    await act(async () => { await button(tree, 'Hủy lịch').props.onClick(); });
    assert.ok(text(tree.toJSON()).includes('Đã hủy')); assert.equal(state.writes.length, 2);
    assert.ok(tree.root.findByProps({ 'aria-label': 'Vé Spa đã thanh toán' }).findAllByType('option').some(o => text(o).includes('HĐ #20')));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN06 lost write response blocks retry until manual reload reveals committed appointment', async () => {
  const state = setup(async s => { s.appointments = [appointment]; s.tickets = [{ ...ticket, MaLichSpa: 8, TrangThaiSuDung: 'DaDat' }]; throw new TypeError('network lost'); });
  const tree = await mount();
  try {
    await selectSlot(tree); await act(async () => { await submit(tree); });
    assert.ok(text(tree.toJSON()).includes('Tải lại vé và lịch')); assert.equal(button(tree, 'Đặt lịch Spa').props.disabled, true);
    await act(async () => { await submit(tree); }); assert.equal(state.writes.length, 1);
    await act(async () => button(tree, 'Tải lại vé và lịch').props.onClick());
    assert.ok(tree.root.findAllByProps({ 'data-testid': 'spa-appointment-8' }).length > 0); assert.equal(state.writes.length, 1);
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN06 lost response outside the history window reloads the attempted date without retrying the write', async () => {
  const outside = new Date(Date.now() + 400 * 86400000 + 7 * 3600000).toISOString().slice(0, 10);
  const state = setup(async s => {
    s.appointments = [{ ...appointment, NgayHen: outside }];
    s.tickets = [{ ...ticket, MaLichSpa: 8, TrangThaiSuDung: 'DaDat' }];
    throw new TypeError('committed but response lost');
  }, undefined, (s, url) => s.appointments.filter(a => a.NgayHen >= url.searchParams.get('tuNgay') && a.NgayHen <= url.searchParams.get('denNgay')));
  const tree = await mount();
  try {
    await act(async () => tree.root.findByProps({ 'aria-label': 'Ngày hẹn Spa' }).props.onChange({ target: { value: outside } }));
    await selectSlot(tree); await act(async () => { await submit(tree); });
    assert.equal(button(tree, 'Đặt lịch Spa').props.disabled, true);
    assert.equal(state.writes.length, 1);
    await act(async () => button(tree, 'Tải lại vé và lịch').props.onClick());
    assert.equal(tree.root.findByProps({ 'aria-label': 'Spa từ ngày' }).props.value, outside);
    assert.ok(tree.root.findAllByProps({ 'data-testid': 'spa-appointment-8' }).length > 0);
    assert.equal(state.writes.length, 1);
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN06 stale slot response cannot replace the slots for a new date', async () => {
  const responses = [];
  setup(undefined, () => new Promise(resolve => responses.push(resolve)));
  const tree = await mount();
  try {
    assert.equal(responses.length, 1);
    await act(async () => tree.root.findByProps({ 'aria-label': 'Ngày hẹn Spa' }).props.onChange({ target: { value: '2030-01-02' } }));
    assert.equal(responses.length, 2);
    await act(async () => responses[1](Response.json({ data: [{ ...slot, TenKTV: 'new-slot' }] })));
    await act(async () => responses[0](Response.json({ data: [{ ...slot, TenKTV: 'old-slot' }] })));
    assert.ok(text(tree.toJSON()).includes('new-slot')); assert.ok(!text(tree.toJSON()).includes('old-slot'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN06 editing keeps ticket and sends PUT; stopping edit clears an unavailable ticket', async () => {
  const state = setup(async s => { s.appointments = [{ ...appointment, NgayHen: '2030-01-02' }]; return Response.json({ data: { MaLichSpa: 8 } }); });
  state.appointments = [appointment]; state.tickets = [{ ...ticket, MaLichSpa: 8, TrangThaiSuDung: 'DaDat' }];
  const tree = await mount();
  try {
    await act(async () => button(tree, 'Đổi lịch').props.onClick());
    assert.equal(tree.root.findByProps({ 'aria-label': 'Vé Spa đã thanh toán' }).props.disabled, true);
    await selectSlot(tree); await act(async () => { await submit(tree); });
    assert.equal(state.writes[0].method, 'PUT'); assert.equal(state.writes[0].path, '/api/spa/lich/8'); assert.equal(state.writes[0].body.maHD, 20);
    assert.equal(tree.root.findByProps({ 'aria-label': 'Spa từ ngày' }).props.value, appointment.NgayHen);
    await act(async () => button(tree, 'Đổi lịch').props.onClick());
    await act(async () => button(tree, 'Dừng đổi lịch').props.onClick());
    assert.equal(tree.root.findByProps({ 'aria-label': 'Vé Spa đã thanh toán' }).props.value, '');
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('CN06 session change during write hides old data and releases the busy state after old response', async () => {
  let resolve;
  setup(async () => new Promise(done => { resolve = () => done(Response.json({ data: { MaLichSpa: 8 } })); }));
  const tree = await mount();
  try {
    await selectSlot(tree); let pending;
    await act(async () => { pending = submit(tree); });
    await act(async () => { await connectToken('other-token'); });
    assert.ok(!text(tree.toJSON()).includes('private-spa-branch'));
    await act(async () => { resolve(); await pending; });
    assert.equal(button(tree, 'Tải lại vé và lịch').props.disabled, false);
    assert.equal(tree.root.findAllByProps({ 'data-testid': 'spa-appointment-8' }).length, 0);
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
