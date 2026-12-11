import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';
let vite, CheckInPage, HoiVienPage, AppProvider, useApp, disconnectToken;
const previousFetch = globalThis.fetch, previousDocument = globalThis.document;
const previousAuthMode = process.env.VITE_AUTH_MODE;
before(async () => {
  process.env.VITE_AUTH_MODE = 'token';
  globalThis.document = { body: { style: {} } };
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: CheckInPage } = await vite.ssrLoadModule('/src/features/check-in/CheckInPage.jsx'));
  ({ default: HoiVienPage } = await vite.ssrLoadModule('/src/features/hoi-vien/HoiVienPage.jsx'));
  ({ AppProvider, useApp } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => {
  await vite.close(); globalThis.fetch = previousFetch; globalThis.document = previousDocument;
  if (previousAuthMode === undefined) delete process.env.VITE_AUTH_MODE;
  else process.env.VITE_AUTH_MODE = previousAuthMode;
});
const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const button = (root, label) => root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n).includes(label));
const scanButton = root => root.findByProps({ 'aria-label': 'Quét mã QR' });
async function mount(Page) {
  let context, tree;
  function Probe() { context = useApp(); return null; }
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, null, React.createElement(Probe), React.createElement(Page))); });
  return { tree, get context() { return context; } };
}
async function connect(tree, token) {
  await act(async () => tree.root.findByProps({ id: 'api-token' }).props.onChange({ target: { value: token } }));
  await act(async () => { await tree.root.findByType('form').props.onSubmit({ preventDefault() {} }); });
}
test('Check-in page uses real gates, blocks duplicate clicks, recovers from lost response and clears old identity data', async () => {
  disconnectToken(); let posts = 0, rejectWrite;
  globalThis.fetch = async (url, options) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: { role: 'LeTan', MaNV: 1, MaCN: 1, HoTen: 'Staff A', TenCN: 'CN A' } });
    if (path === '/api/check-in/thiet-bi') return Response.json({ data: [{ MaThietBi: 9, TenThietBi: 'Cổng thật' }] });
    if (path === '/api/check-in/log') return Response.json({ data: [{ MaCheckIn: 'private-log', MaHV: 1, MaThietBi: 9, MaKetQua: 'OK' }] });
    if (path === '/api/check-in') { posts++; return new Promise((_resolve, reject) => { rejectWrite = reject; }); }
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(CheckInPage), { tree } = app;
  try {
    await connect(tree, 'staff-token');
    assert.ok(text(tree.toJSON()).includes('Cổng thật'));
    const input = tree.root.findByProps({ placeholder: 'Nhập hoặc quét mã QR' });
    await act(async () => input.props.onChange({ target: { value: 'QR' } }));
    await act(async () => { input.props.onKeyDown({ key: 'Enter' }); scanButton(tree.root).props.onClick(); });
    assert.equal(posts, 1);
    await act(async () => rejectWrite(new TypeError('network failed')));
    assert.equal(scanButton(tree.root).props.disabled, false);
    assert.ok(app.context.toasts.some(t => t.message.includes('Chưa nhận được kết quả')));
    await act(async () => app.context.setCurrentAccount({ id: 'other', role: 'HoiVien', MaHV: 2 }));
    assert.ok(!JSON.stringify(tree.toJSON()).includes('private-log'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});
test('Member page runs independently of PT backend, maps InBody, saves rating, reloads and hides another identity', async () => {
  disconnectToken(); let rated = false, ratingPosts = 0, review = null;
  globalThis.fetch = async (url, options) => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: { role: 'HoiVien', MaHV: 1, MaCN: 1, HoTen: 'Member A', TenCN: 'CN A' } });
    if (path.endsWith('/dang-ky')) return Response.json({ data: [
      { MaDK: 1, TenGoi: 'Gói riêng A', LoaiGoi: 'TronGoi', TrangThai: 'DangHoatDong', TinhTrangSuDung: 'HetHan' },
      { MaDK: 2, TenGoi: 'Gói PT đã giữ chỗ', LoaiGoi: 'GoiPT', TrangThai: 'DangHoatDong', TinhTrangSuDung: 'ConHieuLuc',
        SoBuoiConLai: 1, SoBuoiDaDat: 1, SoBuoiKhaDung: 0 },
      { MaDK: 3, TenGoi: 'Gói sắp bắt đầu', LoaiGoi: 'TronGoi', TrangThai: 'DangHoatDong', TinhTrangSuDung: 'ChuaBatDau' },
    ] });
    if (path.endsWith('/check-in')) return Response.json({ data: [] });
    if (path.endsWith('/buoi-tap')) return Response.json({ data: [
      { MaBuoiTap: 7, NgayTap: '2026-10-23', NoiDungTap: 'Session A', DaDanhGia: rated, SoSao: rated ? 5 : null, NhanXet: review?.nhanXet, NgayDanhGia: rated ? '2026-10-24' : null },
      { MaBuoiTap: 8, NgayTap: '2026-10-22', NoiDungTap: 'Session B', DaDanhGia: true, SoSao: 4, NhanXet: null, NgayDanhGia: '2026-10-23' },
    ] });
    if (path.endsWith('/inbody')) return Response.json({ data: [{ MaInBody: 4, TyLeMo_PBF: 19.35, KhoiLuongCo_SMM: 31.25, BMI: 23.5 }] });
    if (path.endsWith('/danh-gia')) { ratingPosts++; rated = true; review = JSON.parse(options.body); return Response.json({ data: { MaDanhGia: 1 } }, { status: 201 }); }
    throw new Error('Unexpected path: ' + path);
  };
  const app = await mount(HoiVienPage), { tree } = app;
  try {
    // Vỹ's existing mock tab still opens with the shared demo member, without Huy API login.
    await act(async () => app.context.setCurrentAccount({ id: 'demo-member', role: 'HoiVien', MaHV: 6 }));
    assert.ok(text(tree.toJSON()).includes('Gói PT 10 Buổi'));
    await connect(tree, 'member-token');
    const badges = tree.root.findAll(node => node.type === 'span' && node.props.className?.startsWith('badge text-xs'));
    assert.ok(!badges.some(node => text(node) === 'Hết hạn'));
    assert.ok(badges.some(node => text(node) === 'Còn hiệu lực' && node.props.className.includes('emerald')));
    assert.ok(text(tree.toJSON()).includes('Trạng thái hợp đồng: Đang hoạt động'));
    assert.ok(text(tree.toJSON()).includes('Không còn buổi để đặt'));
    await act(async () => tree.root.findByProps({ id: 'package-tab-upcoming' }).props.onClick());
    assert.ok(text(tree.root.findByProps({ role: 'tabpanel' })).includes('Gói sắp bắt đầu'));
    assert.ok(!text(tree.root.findByProps({ role: 'tabpanel' })).includes('Gói PT đã giữ chỗ'));
    await act(async () => tree.root.findByProps({ id: 'package-tab-expired' }).props.onClick());
    const expired = tree.root.findByProps({ role: 'tabpanel' });
    assert.ok(text(expired).includes('Gói riêng A'));
    assert.ok(!text(expired).includes('Gói PT đã giữ chỗ'));
    assert.ok(expired.findAllByType('span').some(node => text(node) === 'Hết hạn'));
    await act(async () => button(tree.root, 'Buổi tập, Đánh giá').props.onClick());
    assert.ok(text(tree.toJSON()).includes('19.35%'));
    await act(async () => button(tree.root, 'Gửi đánh giá').props.onClick());
    await act(async () => tree.root.findByType('textarea').props.onChange({ target: { value: 'Bài tập vừa sức.' } }));
    await act(async () => { await tree.root.findAllByType('button').filter(n => text(n) === 'Gửi đánh giá').at(-1).props.onClick(); });
    assert.equal(ratingPosts, 1);
    assert.ok(text(tree.toJSON()).includes('5/5'));
    assert.ok(text(tree.toJSON()).includes('Nhận xét của bạnBài tập vừa sức.'));
    assert.ok(text(tree.toJSON()).includes('23/10/2026') && text(tree.toJSON()).includes('24/10/2026'));
    assert.ok(!text(tree.toJSON()).includes('Gửi ngày'));
    assert.equal(text(tree.root.findByProps({ 'aria-label': 'Không có nhận xét' })), '—');
    assert.ok(!text(tree.toJSON()).includes('Bạn chưa viết nhận xét'));
    assert.ok(!text(tree.toJSON()).includes('Đã đánh giá'));
    await act(async () => app.context.setCurrentAccount({ id: 'other', role: 'HoiVien', MaHV: 2 }));
    assert.ok(!text(tree.toJSON()).includes('Session A'));
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

for (const trigger of ['initial', 'manual-reload']) test(`Successful scan survives a stale ${trigger} log response; explicit reload still works`, async () => {
  disconnectToken(); let logCalls = 0, resolveOldLog;
  globalThis.fetch = async url => {
    const path = new URL(url, 'http://local').pathname;
    if (path === '/api/identity/session') return Response.json({ data: { role:'LeTan',MaNV:1,MaCN:1,HoTen:'Staff',TenCN:'A' } });
    if (path === '/api/check-in/thiet-bi') return Response.json({ data:[{MaThietBi:9,TenThietBi:'Gate'}] });
    if (path === '/api/check-in/log') {
      logCalls++;
      if (logCalls === (trigger === 'initial' ? 1 : 2)) return new Promise(resolve => { resolveOldLog = resolve; });
      return Response.json({ data: logCalls > (trigger === 'initial' ? 1 : 2) ? [{MaCheckIn:'SCAN-123',MaHV:1,MaThietBi:9,MaKetQua:'OK'}] : [] });
    }
    if (path === '/api/check-in') return Response.json({ data:{DuocVao:true,MaKetQua:'OK',MaCheckIn:'SCAN-123',MaHV:1,MaCN:1,MaThietBi:9} });
    throw new Error(path);
  };
  const {tree} = await mount(CheckInPage);
  const rows = () => tree.root.findByType('tbody').findAllByType('tr').map(text);
  try {
    await connect(tree, 'staff-token');
    if (trigger === 'manual-reload') await act(async () => button(tree.root,'Tải lại nhật ký').props.onClick());
    assert.ok(resolveOldLog, 'Old GET is still pending before scan');
    await act(async () => tree.root.findByProps({placeholder:'Nhập hoặc quét mã QR'}).props.onChange({target:{value:'QR'}}));
    await act(async () => scanButton(tree.root).props.onClick());
    assert.ok(rows().some(row => row.includes('SCAN-123')));
    await act(async () => resolveOldLog(Response.json({data:[]})));
    assert.ok(rows().some(row => row.includes('SCAN-123')), 'Late GET must not overwrite successful scan');
    await act(async () => button(tree.root,'Tải lại nhật ký').props.onClick());
    assert.equal(logCalls, trigger === 'initial' ? 2 : 3);
    assert.equal(rows().filter(row => row.includes('SCAN-123')).length,1,'Fresh reload is accepted without duplicate rows');
  } finally { await act(async () => tree.unmount()); disconnectToken(); }
});

test('Denied scan shows the package message and does not append a log row', async () => {
  disconnectToken();
  globalThis.fetch = async url => {
    const path = new URL(url,'http://local').pathname;
    if(path === '/api/identity/session') return Response.json({data:{role:'LeTan',MaNV:1,MaCN:1,HoTen:'Staff',TenCN:'A'}});
    if(path === '/api/check-in/thiet-bi') return Response.json({data:[{MaThietBi:9,TenThietBi:'Gate'}]});
    if(path === '/api/check-in/log') return Response.json({data:[]});
    if(path === '/api/check-in') return Response.json({data:{DuocVao:false,MaKetQua:'GOI_KHONG_DU_DIEU_KIEN',MaCheckIn:null}});
    throw new Error(path);
  };
  const {tree}=await mount(CheckInPage);
  try {
    await connect(tree,'staff-token');
    await act(async()=>tree.root.findByProps({placeholder:'Nhập hoặc quét mã QR'}).props.onChange({target:{value:'EXPIRED'}}));
    await act(async()=>scanButton(tree.root).props.onClick());
    assert.ok(text(tree.toJSON()).includes('TỪ CHỐI VÀO CỔNG'));
    assert.ok(text(tree.toJSON()).includes('Hội viên chưa có gói đủ điều kiện'));
    assert.equal(tree.root.findByType('tbody').findAllByType('tr').length,0);
  } finally {await act(async()=>tree.unmount());disconnectToken();}
});
