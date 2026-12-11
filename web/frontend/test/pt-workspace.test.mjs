import assert from 'node:assert/strict';
import { test } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

const flatten = tree => JSON.stringify(tree.toJSON());
const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const byId = (tree, id) => tree.root.find(node => typeof node.type === 'string' && node.props['data-testid'] === id);
const summary = (name, overrides = {}) => ({ MaHLV: 18, HoTen: name, SoBuoiHoanThanhThang: 2,
  SoDanhGiaThang: 0, DiemTrungBinhThang: null, SoDanhGia90Ngay: 3, DiemKPI90Ngay: 4.5,
  TongHoaHongThang: 16667, SoBuoiThieuHoaHongThang: 0, NgayBaoCao: '2026-12-02', DauKPI: '2026-09-04', ...overrides });
const deferred = () => { let resolve; const promise = new Promise(accept => { resolve = accept; }); return { promise, resolve }; };

async function workspace(t, handler) {
  const prior = { fetch: globalThis.fetch, document: globalThis.document, storage: globalThis.sessionStorage,
    auth: process.env.VITE_AUTH_MODE, mock: process.env.VITE_PT_USE_MOCK };
  process.env.VITE_AUTH_MODE = 'cookie'; process.env.VITE_PT_USE_MOCK = 'false';
  globalThis.document = { body: { style: {} } }; globalThis.sessionStorage = { getItem: () => null };
  const requests = [];
  let actor = { role: 'PT', MaNV: 18, MaHLV: 18, MaCN: 1, HoTen: 'PT thật' };
  globalThis.fetch = async (url, options = {}) => {
    const parsed = new URL(url, 'http://local');
    assert.equal(options.credentials, 'same-origin');
    assert.equal(options.headers.Authorization, undefined, 'Cookie mode must not inject a Bearer token');
    requests.push({ path: parsed.pathname, search: parsed.searchParams, method: options.method, body: options.body && JSON.parse(options.body) });
    if (parsed.pathname === '/api/auth/login') return Response.json({ data: actor });
    return handler(parsed, options, actor);
  };
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  const context = await vite.ssrLoadModule('/src/context/AppContext.jsx');
  const session = await vite.ssrLoadModule('/src/features/auth-session.js');
  let tree;
  t.after(async () => {
    if (tree) await act(async () => tree.unmount());
    await vite.close();
    globalThis.fetch = prior.fetch; globalThis.document = prior.document; globalThis.sessionStorage = prior.storage;
    for (const [name, value] of [['VITE_AUTH_MODE', prior.auth], ['VITE_PT_USE_MOCK', prior.mock]]) {
      if (value === undefined) delete process.env[name]; else process.env[name] = value;
    }
  });
  return {
    requests,
    async login(next = actor) { actor = next; await act(async () => session.login('test-actor', 'unused-test-password')); },
    async mount(Component, props = {}) {
      await act(async () => { tree = TestRenderer.create(React.createElement(context.AppProvider, { commonAuth: true }, React.createElement(Component, props))); });
      return tree;
    },
    async module(path) { return vite.ssrLoadModule(path); },
  };
}

test('CN09 loads real cookie data, separates monthly/90-day scores, drops stale filters and prior identities', async t => {
  const slow = deferred(); let calls = 0;
  const w = await workspace(t, async (url, _options, actor) => {
    assert.equal(url.pathname, '/api/pt/hieu-suat');
    assert.ok(url.searchParams.has('nam') && url.searchParams.has('thang') && url.searchParams.has('ngayBaoCao'));
    calls++;
    if (calls === 2) return slow.promise;
    return Response.json({ data: { tongHop: summary(actor.HoTen), theoChiNhanh: [{ MaCN: 1, TenCN: 'Chi nhánh thật', SoBuoiHoanThanh: 2, TongHoaHong: 16667, SoBuoiThieuHoaHong: 0 }] } });
  });
  await w.login();
  const { PtHieuSuatHoaHongTab } = await w.module('/src/features/pt/PtExtensionTabs.jsx');
  const tree = await w.mount(PtHieuSuatHoaHongTab, { maHLV: 18 });
  assert.match(flatten(tree), /Chưa có đánh giá/);
  assert.match(flatten(tree), /4,5 \/ 5/);
  assert.match(flatten(tree), /Chi nhánh thật/);
  assert.match(text(tree.toJSON()), /04\/09\/2026 – 02\/12\/2026/);
  assert.ok(!text(tree.toJSON()).includes('2026-12-02'));
  assert.ok(!text(tree.toJSON()).includes('đây chưa phải bảng chốt lương'));
  assert.doesNotMatch(flatten(tree), /Dữ liệu minh họa/);
  await act(async () => byId(tree, 'performance-month').props.onChange({ target: { value: '1' } }));
  assert.doesNotMatch(flatten(tree), /PT thật/);
  assert.match(flatten(tree), /Đang tải dữ liệu/);
  await act(async () => byId(tree, 'performance-month').props.onChange({ target: { value: '2' } }));
  assert.match(flatten(tree), /PT thật/);
  await act(async () => slow.resolve(Response.json({ data: { tongHop: summary('Kết quả đến muộn'), theoChiNhanh: [] } })));
  assert.doesNotMatch(flatten(tree), /Kết quả đến muộn/);
  await w.login({ role: 'PT', MaNV: 36, MaHLV: 36, MaCN: 1, HoTen: 'PT tài khoản mới' });
  assert.match(flatten(tree), /PT tài khoản mới/);
  assert.doesNotMatch(flatten(tree), /PT thật/);
});

test('CN10 renders actual remaining/available sessions and latest progress; errors and empty results do not show stale rows', async t => {
  let phase = 'rows';
  const w = await workspace(t, async url => {
    assert.equal(url.pathname, '/api/pt/hoc-vien'); assert.ok(url.searchParams.get('ngayXem'));
    if (phase === 'error') return Response.json({ error: { code: 'DATABASE_UNAVAILABLE', message: 'Chưa kết nối được dữ liệu học viên' } }, { status: 503 });
    return Response.json({ data: phase === 'empty' ? [] : [{ MaHV: 1, MaDK: 5, HoTenHoiVien: 'Học viên từ SQL', TenGoi: 'PT 12 buổi',
      SoBuoiTong: 12, SoBuoiConLai: 11, SoLichDaDat: 2, SoBuoiKhaDung: 9,
      NgayTapGanNhat: '2026-12-02', NoiDungTapGanNhat: 'Nội dung buổi gần nhất', GhiChuTienDoGanNhat: 'Tiến độ đã lưu' }] });
  });
  await w.login(); const { PtHocVienPhuTrachTab } = await w.module('/src/features/pt/PtExtensionTabs.jsx');
  const tree = await w.mount(PtHocVienPhuTrachTab, { maHLV: 18 });
  assert.ok(byId(tree, 'student-5')); assert.match(flatten(tree), /Học viên từ SQL/);
  assert.match(text(byId(tree, 'student-5')), /02\/12\/2026/);
  assert.match(text(byId(tree, 'student-5')), /Đã đặt2/);
  assert.match(text(byId(tree, 'student-5')), /Còn lại11/);
  assert.doesNotMatch(text(byId(tree, 'student-5')), /Còn \/ tổng|Có thể đặt/);
  assert.doesNotMatch(text(tree.toJSON()), /Tiến độ đã lưu|Hội viên #|Đăng ký #/);
  await act(async () => byId(tree, 'student-expand-5').props.onClick());
  assert.equal(byId(tree, 'student-expand-5').props['aria-expanded'], true);
  assert.match(text(byId(tree, 'student-details-5')), /Nội dung buổi gần nhất/);
  assert.match(text(byId(tree, 'student-details-5')), /Tiến độ đã lưu/);
  await act(async () => byId(tree, 'student-expand-5').props.onClick());
  assert.doesNotMatch(text(tree.toJSON()), /Tiến độ đã lưu/);
  const nextDate = new Date(byId(tree, 'students-date').props.value.split('/').reverse().join('-') + 'T00:00:00Z');
  nextDate.setUTCDate(nextDate.getUTCDate() + 1);
  phase = 'empty'; await act(async () => byId(tree, 'students-date').props.onChange({ target: { value: nextDate.toISOString().slice(0, 10) } }));
  assert.match(flatten(tree), /Chưa có học viên/); assert.doesNotMatch(flatten(tree), /Học viên từ SQL/);
  phase = 'error'; await act(async () => byId(tree, 'students-apply').props.onClick());
  assert.match(flatten(tree), /Chưa kết nối được dữ liệu học viên/); assert.doesNotMatch(flatten(tree), /Học viên từ SQL/);
});

test('CN08 fixes a manager to their branch and lets a director select another branch through the real API', async t => {
  const w = await workspace(t, async url => {
    assert.equal(url.pathname, '/api/pt/hieu-suat-chi-nhanh');
    return Response.json({ data: [summary('PT chi nhánh ' + url.searchParams.get('maCN'))] });
  });
  await w.login({ role: 'QuanLy', MaNV: 3, MaCN: 2, HoTen: 'Quản lý' });
  const { QuanLyHieuSuatHlvTab } = await w.module('/src/features/pt/PtExtensionTabs.jsx');
  const tree = await w.mount(QuanLyHieuSuatHlvTab);
  assert.equal(byId(tree, 'manager-performance-branch').props.disabled, true);
  assert.equal(w.requests.at(-1).search.get('maCN'), '2'); assert.match(flatten(tree), /PT chi nhánh 2/);
  assert.doesNotMatch(text(byId(tree, 'manager-performance-table')), /PT #|lượt đến|Buổi thiếu hoa hồng/);
  assert.match(text(byId(tree, 'manager-performance-table')), /3 lượt đánh giá/);
  assert.match(text(byId(tree, 'manager-performance-table')), /Tính đến 02\/12\/2026/);
  assert.match(text(byId(tree, 'manager-performance-table')), /Buổi chưa ghi nhận hoa hồng/);
  assert.match(flatten(tree), /buổi đã hoàn thành nhưng chưa có khoản hoa hồng tương ứng/);
  await w.login({ role: 'GiamDoc', MaNV: 1, MaCN: null, HoTen: 'Giám đốc' });
  assert.equal(byId(tree, 'manager-performance-branch').props.disabled, false);
  await act(async () => byId(tree, 'manager-performance-branch').props.onChange({ target: { value: '3' } }));
  assert.equal(w.requests.at(-1).search.get('maCN'), '3'); assert.match(flatten(tree), /PT chi nhánh 3/);
  assert.match(flatten(tree), /Chưa có đánh giá/);
});

test('Completed lesson progress uses a separate PUT, reloads its saved content and exposes CN09/CN10 under cookie login', async t => {
  let lesson = { MaLichHen: 7, MaBuoiTap: 9, MaHLV: 18, MaHV: 1, HoTenHoiVien: 'Nguyễn Thu Hà', MaDK: 5, TenCa: 'Ca 17:00', GioBatDau: '17:00:00', GioKetThuc: '18:00:00',
    TrangThai: 'HoanThanh', SoBuoiConLai: 11, NoiDungTap: 'Nội dung cũ', GhiChuTienDo: 'Tiến độ cũ' };
  const w = await workspace(t, async (url, options) => {
    if (url.pathname === '/api/pt/session') return Response.json({ data: { role: 'PT', maHLV: 18 } });
    if (url.pathname === '/api/pt/lich-day') return Response.json({ data: [lesson] });
    if (url.pathname === '/api/pt/buoi-tap/9/inbody') return Response.json({ data: [] });
    if (url.pathname === '/api/pt/buoi-tap/9/tien-do') {
      assert.equal(options.method, 'PUT'); const body = JSON.parse(options.body);
      lesson = { ...lesson, NoiDungTap: body.noiDungTap, GhiChuTienDo: body.ghiChuTienDo };
      return Response.json({ data: { MaBuoiTap: 9, MaLichHen: 7, NoiDungTap: lesson.NoiDungTap, GhiChuTienDo: lesson.GhiChuTienDo } });
    }
    throw new Error('Unexpected API ' + url.pathname);
  });
  await w.login(); const { default: PtPage } = await w.module('/src/features/pt/PtPage.jsx'); const tree = await w.mount(PtPage);
  assert.equal(text(byId(tree, 'pt-trainer-name')), 'PT thật');
  assert.ok(!text(tree.toJSON()).includes('PT #18'));
  assert.ok(byId(tree, 'pt-subtab-1')); assert.ok(byId(tree, 'pt-subtab-2'));
  const lessonText = text(byId(tree, 'pt-lesson-7'));
  assert.match(lessonText, /Nguyễn Thu Hà/);
  assert.match(lessonText, /Ca: 17:00–18:00/);
  assert.match(lessonText, /Hoàn thành/);
  assert.doesNotMatch(lessonText, /MaLichHen|MaDK|MaBuoiTap|HV:|Ca: Ca|17:00:00|18:00:00/);
  await act(async () => byId(tree, 'pt-lesson-7').props.onClick());
  await act(async () => byId(tree, 'progress-edit').props.onClick());
  await act(async () => { byId(tree, 'progress-content').props.onChange({ target: { value: 'Nội dung đã chỉnh' } }); byId(tree, 'progress-note').props.onChange({ target: { value: 'Tiến độ đã chỉnh' } }); });
  await act(async () => byId(tree, 'progress-save').props.onClick());
  assert.match(flatten(tree), /Nội dung đã chỉnh/); assert.match(flatten(tree), /Tiến độ đã chỉnh/);
  assert.equal(w.requests.filter(r => r.method === 'PUT').length, 1);
  assert.equal(w.requests.filter(r => r.path.endsWith('/hoan-thanh')).length, 0);
  assert.equal(lesson.SoBuoiConLai, 11);
});


test('PT finds the next teaching day through a read, keeps dates and performance filters across tabs, and clears them for a new owner', async t => {
  const w = await workspace(t, async (url, _options, actor) => {
    if (url.pathname.endsWith('/session')) return Response.json({ data: { role: 'PT', maHLV: actor.MaHLV } });
    if (url.pathname.endsWith('/lich-day-gan-nhat')) return Response.json({ data: { NgayTap: '2026-12-10' } });
    if (url.pathname.endsWith('/lich-day')) return Response.json({ data: [] });
    if (url.pathname.endsWith('/hieu-suat')) return Response.json({ data: { tongHop: summary(actor.HoTen), theoChiNhanh: [] } });
    if (url.pathname.endsWith('/hoc-vien')) return Response.json({ data: [] });
    throw new Error('Unexpected ' + url.pathname);
  });
  await w.login(); const { default: Page } = await w.module('/src/features/pt/PtPage.jsx'); const tree = await w.mount(Page);
  const click = name => act(async () => tree.root.findAllByType('button').find(n => text(n) === name).props.onClick());
  await click('Lịch sắp tới');
  assert.equal(byId(tree, 'pt-date').props.value, '10/12/2026');
  assert.ok(w.requests.some(r => r.path.endsWith('/lich-day') && r.search.get('ngayTap') === '2026-12-10'));
  await act(async () => byId(tree, 'pt-subtab-1').props.onClick());
  await act(async () => byId(tree, 'performance-month').props.onChange({ target: { value: '10' } }));
  await act(async () => byId(tree, 'pt-subtab-0').props.onClick());
  assert.equal(byId(tree, 'pt-date').props.value, '10/12/2026');
  await act(async () => byId(tree, 'pt-subtab-1').props.onClick());
  assert.equal(byId(tree, 'performance-month').props.value, '10');
  assert.equal(w.requests.filter(r => r.method && r.method !== 'GET' && !r.path.endsWith('/login')).length, 0);
  await w.login({ role: 'PT', MaNV: 36, MaHLV: 36, MaCN: 2, HoTen: 'PT khác' });
  assert.equal(tree.root.findAll(n => typeof n.type === 'string' && n.props['data-testid'] === 'performance-month').length, 0);
});
