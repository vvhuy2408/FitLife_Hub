import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

let vite, Goals, Booking, Parent, AppProvider, login, disconnectToken;
const oldFetch = globalThis.fetch, oldMode = process.env.VITE_AUTH_MODE, oldDocument = globalThis.document;
const text = n => typeof n === 'string' ? n : n?.children?.map(text).join('') || '';
const find = (tree, id) => tree.root.find(node => typeof node.type === 'string' && node.props['data-testid'] === id);
const change = (tree, id, value) => act(async () => find(tree, id).props.onChange({ target: { value } }));
const submit = tree => tree.root.findByProps({ 'aria-label': 'Mục tiêu tập luyện' }).props.onSubmit({ preventDefault() {} });
const goal = { MaMucTieu: 7, MaHV: 1, LoaiMucTieu: 'Giảm mỡ', CanNangMucTieu: 60, HanHoanThanh: null, TrangThai: 'DangThucHien' };
const inBody = { MaInBody: 9, NgayDo: '2026-11-30', CanNang: 60, ChieuCao: 170, TyLeMo_PBF: 18, KhoiLuongCo_SMM: 28, BMI: 20.76 };
const packages = [1, 2].map(n => ({ MaDK: n, MaCN: n, TenCN: `CN${n}`, TenGoi: `PT ${n}`, SoBuoiConLai: 12 }));

before(async () => {
  process.env.VITE_AUTH_MODE = 'login';
  globalThis.document = { body: { style: {} } };
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: Goals } = await vite.ssrLoadModule('/src/features/pt/MucTieuTapLuyenTab.jsx'));
  ({ default: Booking } = await vite.ssrLoadModule('/src/features/hoi-vien/DatLichPTTab.jsx'));
  ({ default: Parent } = await vite.ssrLoadModule('/src/features/hoi-vien/HoiVienPage.jsx'));
  ({ AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ login, disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => {
  disconnectToken(); globalThis.fetch = oldFetch; globalThis.document = oldDocument; await vite.close();
  if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
});

function setup(overrides = {}) {
  const state = { actor: 'member-one', goals: [], latest: inBody, writes: [], reads: [], profiles: [], slots: [], packages };
  globalThis.fetch = async (url, options) => {
    const p = new URL(url, 'http://local');
    assert.equal(options.credentials, 'same-origin');
    assert.equal(options.headers.Authorization, undefined, 'common login uses cookie rather than bearer');
    if (p.pathname === '/api/auth/login') {
      state.actor = JSON.parse(options.body).username;
      const maHV = state.actor === 'member-two' ? 2 : 1;
      return Response.json({ data: { role: state.actor === 'trainer' ? 'PT' : 'HoiVien', MaHV: maHV, HoTen: state.actor } });
    }
    if (p.pathname === '/api/pt/session') return Response.json({ data: { role: state.actor === 'trainer' ? 'PT' : 'HoiVien', maHV: state.actor === 'member-two' ? 2 : 1 } });
    if (options.method !== 'GET') {
      const body = JSON.parse(options.body);
      state.writes.push({ path: p.pathname, method: options.method, body });
      if (overrides.write) return overrides.write(state, p, options);
      const id = options.method === 'POST' ? 7 : Number(p.pathname.split('/').at(-1));
      const saved = { MaMucTieu: id, MaHV: state.actor === 'member-two' ? 2 : 1,
        LoaiMucTieu: body.loaiMucTieu, CanNangMucTieu: body.canNangMucTieu,
        HanHoanThanh: body.hanHoanThanh, TrangThai: body.trangThai };
      state.goals = [saved]; return Response.json({ data: saved });
    }
    state.reads.push({ path: p.pathname, query: Object.fromEntries(p.searchParams) });
    if (p.pathname === '/api/pt/muc-tieu') return overrides.goals ? overrides.goals(state) : Response.json({ data: { mucTieu: state.goals, inBodyGanNhat: state.latest } });
    if (p.pathname === '/api/pt/dang-ky') return Response.json({ data: state.packages });
    if (p.pathname === '/api/pt/lich-hen') return Response.json({ data: [] });
    if (p.pathname === '/api/pt/ho-so') return overrides.profiles ? overrides.profiles(state, p) : Response.json({ data: state.profiles });
    if (p.pathname === '/api/pt/ca-trong') return Response.json({ data: state.slots });
    // Other member-page sections remain independent of the PT tab.
    return Response.json({ data: [] });
  };
  return state;
}
async function mount(Component = Goals, actor = 'member-one') {
  await login(actor, 'not-a-real-password'); let tree;
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Component))); });
  return tree;
}
async function close(tree) { await act(async () => tree.unmount()); disconnectToken(); }

test('CN20 is reachable in common-login member page and loads goals only after the tab is selected', async () => {
  const state = setup(); const tree = await mount(Parent);
  try {
    assert.equal(state.reads.some(r => r.path.endsWith('/muc-tieu')), false);
    const tab = tree.root.findAllByType('button').find(b => text(b) === 'Mục tiêu tập luyện');
    assert.ok(tab); await act(async () => tab.props.onClick());
    assert.ok(state.reads.some(r => r.path === '/api/pt/muc-tieu'));
    assert.ok(text(find(tree, 'goals-inbody')).includes('60 kg'));
  } finally { await close(tree); }
});

test('CN20 highlights the InBody metric for the active goal and ignores cancelled goals', async () => {
  for (const [type, status, label] of [['Tăng cơ', 'DangThucHien', 'Khối lượng cơ'], ['Giảm mỡ', 'DangThucHien', 'Mỡ cơ thể'], ['Tăng cơ', 'Huy', 'Mỡ cơ thể']]) {
    const state = setup(); state.goals = [{ ...goal, LoaiMucTieu: type, TrangThai: status }];
    const tree = await mount();
    try {
      assert.ok(text(find(tree, 'inbody-primary')).startsWith(label));
      assert.equal(find(tree, 'goals-reload').props['aria-label'], 'Tải lại mục tiêu');
      assert.equal(text(find(tree, 'goals-reload')), '');
    } finally { await close(tree); }
  }
});

test('PT shows only sessions available for new bookings and the refresh icon reloads their count', async () => {
  const state = setup(); state.packages = [{ ...packages[0], SoBuoiConLai: 12, SoLichDaDat: 5, SoBuoiKhaDung: 7 }];
  const tree = await mount(Booking);
  try {
    assert.equal(text(find(tree, 'booking-package').findAllByType('option')[1]), 'PT 1 (Có thể đặt: 7 buổi)');
    assert.equal(find(tree, 'booking-reload').props['aria-label'], 'Tải lại gói và lịch PT');
    assert.equal(text(find(tree, 'booking-reload')), '');
    state.packages = [{ ...state.packages[0], SoLichDaDat: 3, SoBuoiKhaDung: 9 }];
    await act(async () => find(tree, 'booking-reload').props.onClick());
    assert.equal(text(find(tree, 'booking-package').findAllByType('option')[1]), 'PT 1 (Có thể đặt: 9 buổi)');
  } finally { await close(tree); }
});

test('CN20 creates in-progress goal, compares latest InBody without auto-achievement, and manually updates achieved/cancelled', async () => {
  const state = setup(); const tree = await mount();
  try {
    assert.equal(find(tree, 'goal-status').props.disabled, true);
    await change(tree, 'goal-weight', '60'); await act(async () => { await submit(tree); });
    assert.deepEqual(state.writes[0], { path: '/api/pt/muc-tieu', method: 'POST', body: {
      loaiMucTieu: 'Giảm mỡ', canNangMucTieu: 60, hanHoanThanh: null, trangThai: 'DangThucHien' } });
    assert.ok(text(find(tree, 'goal-7')).includes('Đang thực hiện'));
    assert.ok(text(find(tree, 'goal-7')).includes('Cân nặng hiện tại đã bằng cân nặng mục tiêu.'));
    await act(async () => find(tree, 'goal-edit-7').props.onClick());
    await change(tree, 'goal-type', 'Tăng cơ'); await change(tree, 'goal-weight', '');
    await change(tree, 'goal-deadline', '2026-12-20'); await change(tree, 'goal-status', 'DatDuoc');
    await act(async () => { await submit(tree); });
    assert.deepEqual(state.writes[1], { path: '/api/pt/muc-tieu/7', method: 'PUT', body: {
      loaiMucTieu: 'Tăng cơ', canNangMucTieu: null, hanHoanThanh: '2026-12-20', trangThai: 'DatDuoc' } });
    assert.ok(text(find(tree, 'goal-7')).includes('Đạt được'));
    await act(async () => find(tree, 'goal-edit-7').props.onClick());
    await change(tree, 'goal-deadline', ''); await change(tree, 'goal-status', 'Huy');
    await act(async () => { await submit(tree); });
    assert.equal(state.writes[2].body.hanHoanThanh, null); assert.ok(text(find(tree, 'goal-7')).includes('Đã hủy'));
    assert.equal(find(tree, 'goal-status').props.value, 'DangThucHien');
    assert.ok(state.writes.every(w => !Object.hasOwn(w.body, 'maHV')));
  } finally { await close(tree); }
});

test('CN20 handles empty InBody and optional values, rejects invalid weight, and blocks double submit', async () => {
  let resolve;
  const state = setup({ write: () => new Promise(done => { resolve = done; }) }); state.latest = null;
  const tree = await mount();
  try {
    assert.ok(text(tree.toJSON()).includes('Chưa có chỉ số InBody'));
    assert.ok(!text(tree.toJSON()).toLowerCase().includes('tùy chọn'));
    await change(tree, 'goal-type', ''); await act(async () => { await submit(tree); });
    assert.equal(state.writes.length, 0); assert.ok(text(tree.toJSON()).includes('Vui lòng chọn loại mục tiêu.'));
    await change(tree, 'goal-type', 'Giảm mỡ');
    await change(tree, 'goal-weight', '0'); await act(async () => { await submit(tree); }); assert.equal(state.writes.length, 0);
    await change(tree, 'goal-weight', ''); let pending;
    await act(async () => { pending = submit(tree); submit(tree); });
    assert.equal(state.writes.length, 1); assert.equal(state.writes[0].body.canNangMucTieu, null);
    assert.equal(find(tree, 'goal-submit').props.disabled, true);
    await act(async () => { state.goals = [{ ...goal, CanNangMucTieu: null }]; resolve(Response.json({ data: state.goals[0] })); await pending; });
    assert.ok(text(find(tree, 'goal-7')).includes('Chưa đặt'));
  } finally { await close(tree); }
});

test('CN20 formats dates and describes weight changes toward the target without signed differences', async () => {
  for (const [target, expected] of [[63.23, 'Cần tăng 3,23 kg'], [56.77, 'Cần giảm 3,23 kg'], [60, 'Cân nặng hiện tại đã bằng cân nặng mục tiêu.']]) {
    const state = setup(); state.goals = [{ ...goal, CanNangMucTieu: target, HanHoanThanh: '2026-12-20' }];
    const tree = await mount();
    try {
      assert.ok(text(find(tree, 'goal-7')).includes(expected));
      assert.ok(text(find(tree, 'goal-7')).includes('20/12/2026'));
      assert.ok(text(find(tree, 'goals-inbody')).includes('30/11/2026'));
      assert.ok(!text(find(tree, 'goal-7')).includes('Trạng thái do bạn cập nhật'));
      await act(async () => find(tree, 'goal-edit-7').props.onClick());
      assert.equal(find(tree, 'goal-deadline').props.value, '20/12/2026', 'Ô nhập hiển thị dd/mm/yyyy; payload ISO được kiểm tra ở ca lưu');
    } finally { await close(tree); }
  }
});

test('CN20 lost write response requires reload and shows committed goal without sending a duplicate', async () => {
  const state = setup({ write: async s => { s.goals = [goal]; throw new TypeError('lost reply'); } });
  const tree = await mount();
  try {
    await act(async () => { await submit(tree); });
    assert.equal(find(tree, 'goal-submit').props.disabled, true);
    await act(async () => { await submit(tree); }); assert.equal(state.writes.length, 1);
    await act(async () => find(tree, 'goals-reload').props.onClick());
    assert.ok(text(find(tree, 'goal-7')).includes('Giảm mỡ')); assert.equal(state.writes.length, 1);
  } finally { await close(tree); }
});

test('CN20 ignores a stale member response and resets the form when login changes', async () => {
  const pending = [];
  setup({ goals: s => s.actor === 'member-one' ? new Promise(resolve => pending.push(resolve)) : Response.json({ data: { mucTieu: [], inBodyGanNhat: null } }) });
  const tree = await mount();
  try {
    assert.equal(pending.length, 1);
    await act(async () => { await login('member-two', 'not-a-real-password'); });
    await act(async () => pending[0](Response.json({ data: { mucTieu: [{ ...goal, LoaiMucTieu: 'private-old-goal' }], inBodyGanNhat: inBody } })));
    assert.ok(!text(tree.toJSON()).includes('private-old-goal'));
    assert.equal(find(tree, 'goal-weight').props.value, '');
    assert.ok(text(tree.toJSON()).includes('Chưa có mục tiêu'));
  } finally { await close(tree); }
});

test('CN20 refuses non-member role without fetching private goals', async () => {
  const state = setup(); const tree = await mount(Goals, 'trainer');
  try {
    assert.equal(state.reads.some(r => r.path.endsWith('/muc-tieu')), false);
    assert.equal(find(tree, 'goal-submit').props.disabled, true);
    assert.ok(text(tree.toJSON()).includes('Đăng nhập bằng tài khoản hội viên'));
  } finally { await close(tree); }
});

test('CN20 shows read failure, retries explicitly and keeps an unsaved form separate from list data', async () => {
  let reads = 0;
  setup({ goals: () => ++reads === 1 ? Response.json({ error: { code: 'DB_ERROR', message: 'Không đọc được mục tiêu.' } }, { status: 503 })
    : Response.json({ data: { mucTieu: [goal], inBodyGanNhat: null } }) });
  const tree = await mount();
  try {
    assert.ok(text(tree.toJSON()).includes('Không đọc được mục tiêu.'));
    assert.equal(find(tree, 'goal-submit').props.disabled, true);
    await act(async () => find(tree, 'goals-reload').props.onClick());
    assert.ok(text(find(tree, 'goal-7')).includes('Giảm mỡ'));
    assert.equal(find(tree, 'goal-submit').props.disabled, false);
    await act(async () => find(tree, 'goal-edit-7').props.onClick());
    await change(tree, 'goal-weight', '62');
    await act(async () => find(tree, 'goal-new').props.onClick());
    assert.equal(find(tree, 'goal-weight').props.value, '');
    assert.ok(text(find(tree, 'goal-7')).includes('60 kg'));
  } finally { await close(tree); }
});

test('profile roster is compact, searches Vietnamese names without accents, and resets on date change', async () => {
  const names = ['Trần Anh Lâm', 'Lê Nhật Minh Hải', 'Phạm Gia Bình', 'Dương Nhật Sơn', 'Đặng Ngọc Đức', 'Nguyễn Minh Quân'];
  setup({ profiles: (_, url) => Response.json({ data: names.map((HoTen, index) => ({ MaHLV: index + 1, HoTen, HangHLV: 'Junior', TrangThai: 'DangLamViec', MaCN: 1, NgayTap: url.searchParams.get('ngayTap') })) }) });
  const tree = await mount(Booking);
  const profiles = () => tree.root.findAll(node => node.type === 'article' && node.props['data-testid']?.startsWith('profile-'));
  try {
    await change(tree, 'booking-package', '1');
    assert.equal(profiles().length, 4);
    await change(tree, 'profile-search', 'dang ngoc duc');
    assert.equal(profiles().length, 1); assert.ok(text(profiles()[0]).includes('Đặng Ngọc Đức'));
    await change(tree, 'profile-search', 'khong-co-ten-nay');
    assert.equal(profiles().length, 0); assert.ok(text(tree.toJSON()).includes('Không tìm thấy huấn luyện viên'));
    await change(tree, 'profile-search', '');
    await act(async () => find(tree, 'profiles-expand').props.onClick()); assert.equal(profiles().length, 6);
    await change(tree, 'profile-search', 'Trần');
    await change(tree, 'booking-date', '2030-01-03');
    assert.equal(find(tree, 'profile-search').props.value, ''); assert.equal(profiles().length, 4);
  } finally { await close(tree); }
});

test('profile roster is independent of free slots and queries the selected registration branch/day', async () => {
  const state = setup({ profiles: (_, p) => Response.json({ data: [{ MaHLV: 3, HoTen: 'PT không còn ca trống', HangHLV: 'Senior', TrangThai: 'DangLamViec', MaCN: 1, TenCN: 'CN1', NgayTap: p.searchParams.get('ngayTap') }] }) });
  const tree = await mount(Booking);
  try {
    await change(tree, 'booking-date', '2030-01-02'); await change(tree, 'booking-package', '1');
    assert.ok(text(find(tree, 'profile-3')).includes('PT không còn ca trống'));
    assert.ok(text(tree.toJSON()).includes('Không có ca trống'));
    assert.deepEqual(state.reads.filter(r => r.path.endsWith('/ho-so')).at(-1).query, { maCN: '1', ngayTap: '2030-01-02' });
    assert.equal(find(tree, 'booking-submit').props.disabled, true);
  } finally { await close(tree); }
});

test('profile roster ignores stale date replies and clears old branch/slot selection', async () => {
  const pending = [];
  const state = setup({ profiles: (_, p) => new Promise(resolve => pending.push({ resolve, query: Object.fromEntries(p.searchParams) })) });
  state.slots = [{ MaHLV: 3, MaCa: 4, MaCN: 1, HoTen: 'PT có lịch', TenCa: 'Ca 4', GioBatDau: '09:00', GioKetThuc: '10:00' }];
  const tree = await mount(Booking);
  try {
    await change(tree, 'booking-date', '2030-01-02'); await change(tree, 'booking-package', '1');
    await act(async () => find(tree, 'booking-slot-3-4').props.onChange());
    assert.equal(find(tree, 'booking-submit').props.disabled, false);
    await change(tree, 'booking-date', '2030-01-03');
    assert.equal(find(tree, 'booking-submit').props.disabled, true);
    await act(async () => pending[1].resolve(Response.json({ data: [{ MaHLV: 5, HoTen: 'new-profile', MaCN: 1, NgayTap: '2030-01-03' }] })));
    await act(async () => pending[0].resolve(Response.json({ data: [{ MaHLV: 3, HoTen: 'old-profile', MaCN: 1, NgayTap: '2030-01-02' }] })));
    assert.ok(text(tree.toJSON()).includes('new-profile')); assert.ok(!text(tree.toJSON()).includes('old-profile'));
    await change(tree, 'booking-package', '2');
    assert.ok(!text(tree.toJSON()).includes('new-profile'));
    assert.equal(pending.at(-1).query.maCN, '2');
    await act(async () => pending.at(-1).resolve(Response.json({ data: [{ MaHLV: 6, HoTen: 'wrong-branch-profile', MaCN: 1, NgayTap: '2030-01-03' }] })));
    assert.ok(!text(tree.toJSON()).includes('wrong-branch-profile'));
  } finally { await close(tree); }
});

test('profile read error leaves slots usable and explicit reload retries the roster', async () => {
  let reads = 0;
  const state = setup({ profiles: (_, p) => ++reads === 1 ? Response.json({ error: { message: 'Hồ sơ tạm lỗi', code: 'DB_ERROR' } }, { status: 503 })
    : Response.json({ data: [{ MaHLV: 3, HoTen: 'Hồ sơ đã tải lại', MaCN: 1, NgayTap: p.searchParams.get('ngayTap') }] }) });
  state.slots = [{ MaHLV: 3, MaCa: 4, HoTen: 'PT còn ca', GioBatDau: '09:00', GioKetThuc: '10:00' }];
  const tree = await mount(Booking);
  try {
    await change(tree, 'booking-date', '2030-01-02'); await change(tree, 'booking-package', '1');
    assert.ok(text(tree.toJSON()).includes('Hồ sơ tạm lỗi'));
    assert.ok(find(tree, 'booking-slot-3-4'));
    await act(async () => find(tree, 'booking-reload').props.onClick());
    assert.ok(text(find(tree, 'profile-3')).includes('Hồ sơ đã tải lại'));
    assert.ok(!text(tree.toJSON()).includes('Hồ sơ tạm lỗi'));
  } finally { await close(tree); }
});
