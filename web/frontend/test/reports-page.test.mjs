import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

let vite, Page, Parent, AppProvider, connectHuy, disconnectHuy;
const oldFetch = globalThis.fetch, oldMode = process.env.VITE_AUTH_MODE;
const text = n => typeof n === 'string' ? n : n?.children?.map(text).join('') || '';
const button = (tree, label) => tree.root.findAllByType('button').find(n => text(n).trim() === label);
const group = rows => ({ DanhSach: rows, Trang: 1, TongTrang: 1, TongHoiVien: rows.length, TongDangKy: rows.length });
const registration = { MaHV: 5, MaDK: 8, HoTen: 'private-followup-member', SDT: '0901234567', TenGoi: 'PT thật', LoaiGoi: 'GoiPT', SoBuoiConLai: 3, MaCN_PT: 1, LanCuoiVN: null, SoNgayVang: 31 };
const attendance = { NgayVN: '2026-11-28', TuGio: 17, DenGio: 20, TongLuot: 2, TongHoiVien: 1, Trang: 1, TongTrang: 1,
  DanhSach: [{ MaCheckIn: '9', MaHV: 5, HoTen: 'private-checkin-member', MaThietBi: 1, TenThietBi: 'Cổng A', GioVaoVN: '2026-11-28 17:00:00' }],
  TongHopGio: [{ GioVN: 17, SoLuot: 2, SoHoiVien: 1 }, { GioVN: 18, SoLuot: 0, SoHoiVien: 0 }] };
before(async () => {
  process.env.VITE_AUTH_MODE = 'login';
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: Page } = await vite.ssrLoadModule('/src/features/check-in/CheckInReportsTab.jsx'));
  ({ default: Parent } = await vite.ssrLoadModule('/src/features/check-in/CheckInPage.jsx'));
  ({ AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ connectHuy, disconnectHuy } = await vite.ssrLoadModule('/src/features/huy-session.js'));
});
after(async () => {
  disconnectHuy(); globalThis.fetch = oldFetch; await vite.close();
  if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
});
function setup(read) {
  const calls = [];
  globalThis.fetch = async (url, options) => {
    const p = new URL(url, 'http://local'), actor = options.headers.Authorization || '';
    if (p.pathname.endsWith('/huy/session')) return Response.json({ data: actor.includes('staff') ? { role: 'LeTan', MaNV: 3, MaCN: 1 } : { role: 'QuanLy', MaNV: actor.includes('other') ? 2 : 1, MaCN: actor.includes('other') ? 2 : 1, TenCN: 'Chi nhánh thật' } });
    if (p.pathname.endsWith('/theo-gio') || p.pathname.endsWith('/can-cham-soc')) {
      calls.push({ path: p.pathname, query: Object.fromEntries(p.searchParams), method: options.method });
      if (actor.includes('other')) return Response.json({ data: p.pathname.endsWith('/theo-gio') ? { ...attendance, DanhSach: [], TongLuot: 0, TongHoiVien: 0 } : { NgayVN: '2026-11-28', SapHet: group([]), Vang: group([]) } });
      if (read) return read(p);
      return Response.json({ data: p.pathname.endsWith('/theo-gio') ? attendance : { NgayVN: '2026-11-28', SapHet: group([registration]), Vang: group([registration]) } });
    }
    return Response.json({ data: [] });
  };
  return calls;
}
async function mount(Component = Page, token = 'manager-token') {
  await connectHuy(token); let tree;
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Component))); }); return tree;
}
const close = async tree => { await act(async () => tree.unmount()); disconnectHuy(); };
const change = async (tree, label, value) => act(async () => tree.root.findByProps({ 'aria-label': label }).props.onChange({ target: { value } }));
test('CN04/05 is reachable for common-login manager; registration and global lookup tabs remain receptionist-only', async () => {
  setup(); const tree = await mount(Parent);
  try {
    assert.ok(button(tree, 'DS Check-in & Cảnh báo (CN04, CN05)')); assert.ok(!button(tree, 'Đăng ký HV & Thẻ QR (CN01)'));
    await act(async () => button(tree, 'DS Check-in & Cảnh báo (CN04, CN05)').props.onClick());
    assert.ok(text(tree.toJSON()).includes('private-followup-member')); assert.ok(text(tree.toJSON()).includes('private-checkin-member'));
    assert.ok(text(tree.toJSON()).includes('không phải số người đang có mặt'));
  } finally { await close(tree); }
});
test('CN04/05 rejects receptionist UI and makes no report requests', async () => {
  const calls = setup(); const tree = await mount(Page, 'staff-token');
  try { assert.equal(calls.length, 0); assert.ok(text(tree.toJSON()).includes('quản lý chi nhánh')); }
  finally { await close(tree); }
});
test('CN04 submits explicit VN day/hour filters with page reset and no client branch or identity', async () => {
  const calls = setup(); const tree = await mount();
  try {
    await change(tree, 'Ngày check-in', '2026-11-20'); await change(tree, 'Check-in từ giờ', '17'); await change(tree, 'Check-in đến giờ', '20');
    assert.equal(calls.filter(c => c.path.endsWith('/theo-gio')).length, 1);
    await act(async () => tree.root.findByProps({ 'aria-label': 'Lọc check-in theo giờ' }).props.onSubmit({ preventDefault() {} }));
    const call = calls.filter(c => c.path.endsWith('/theo-gio')).at(-1);
    assert.deepEqual(call.query, { ngay: '2026-11-20', tuGio: '17', denGio: '20', trang: '1' }); assert.equal(call.method, 'GET');
    await change(tree, 'Check-in từ giờ', '21'); assert.equal(button(tree, 'Xem check-in').props.disabled, true);
  } finally { await close(tree); }
});
test('CN04 ignores stale filtered responses even when transport ignores cancellation', async () => {
  const pending = [];
  setup(p => p.pathname.endsWith('/theo-gio') ? new Promise(resolve => pending.push(resolve)) : Response.json({ data: { NgayVN: '2026-11-28', SapHet: group([]), Vang: group([]) } }));
  const tree = await mount();
  try {
    await change(tree, 'Check-in từ giờ', '17');
    await act(async () => tree.root.findByProps({ 'aria-label': 'Lọc check-in theo giờ' }).props.onSubmit({ preventDefault() {} }));
    await act(async () => pending[1](Response.json({ data: { ...attendance, DanhSach: [{ ...attendance.DanhSach[0], HoTen: 'new-filter-result' }] } })));
    await act(async () => pending[0](Response.json({ data: { ...attendance, DanhSach: [{ ...attendance.DanhSach[0], HoTen: 'stale-result' }] } })));
    assert.ok(text(tree.toJSON()).includes('new-filter-result')); assert.ok(!text(tree.toJSON()).includes('stale-result'));
  } finally { await close(tree); }
});
test('CN04 failure does not hide CN05; failed refresh hides stale check-in rows instead of reporting empty success', async () => {
  let fail = false;
  setup(p => {
    if (p.pathname.endsWith('/theo-gio') && fail) throw new TypeError('network lost');
    return Response.json({ data: p.pathname.endsWith('/theo-gio') ? attendance : { NgayVN: '2026-11-28', SapHet: group([registration]), Vang: group([]) } });
  });
  const tree = await mount();
  try {
    fail = true; await act(async () => button(tree, 'Tải lại danh sách').props.onClick());
    assert.ok(!text(tree.toJSON()).includes('private-checkin-member')); assert.ok(text(tree.toJSON()).includes('private-followup-member'));
    assert.ok(text(tree.toJSON()).includes('CN04: Không tải được dữ liệu')); assert.ok(!text(tree.toJSON()).includes('Không có lượt check-in'));
  } finally { await close(tree); }
});
test('CN05 paginates groups separately; current page data is cleared when manager identity changes', async () => {
  const calls = setup(p => Response.json({ data: p.pathname.endsWith('/theo-gio') ? attendance : { NgayVN: '2026-11-28', SapHet: { ...group([registration]), TongTrang: 2 }, Vang: group([]) } }));
  const tree = await mount();
  try {
    await act(async () => tree.root.findByProps({ 'aria-label': 'Sắp hết gói: trang sau' }).props.onClick());
    assert.deepEqual(calls.at(-1).query, { trangSapHet: '2', trangVang: '1' });
    await act(async () => { await connectHuy('other-token'); });
    assert.ok(!text(tree.toJSON()).includes('private-followup-member')); assert.ok(!text(tree.toJSON()).includes('private-checkin-member'));
    assert.deepEqual(calls.filter(c => c.path.endsWith('/can-cham-soc')).at(-1).query, { trangSapHet: '1', trangVang: '1' });
  } finally { await close(tree); }
});
