import assert from 'node:assert/strict';
import { test, before, after, beforeEach } from 'node:test';
import { createApp } from '../../src/app.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';
import { createCheckInReportsRepository } from '../../src/modules/check-in/reports-repository.mjs';

let server, base, calls, failure, valid;
const repository = {
  getAttendance: async (maCN, filters) => {
    calls.push({ maCN, filters }); if (failure) throw failure;
    return { logs: Array.from({ length: 52 }, (_, i) => ({ MaCheckIn: String(i + 1), MaHV: i % 2 + 1 })), hours: [{ GioVN: 17, SoLuot: 52, SoHoiVien: 2 }] };
  },
  getFollowUp: async maCN => {
    calls.push(maCN); if (failure) throw failure;
    return { ngay: '2026-11-28', registrations: Array.from({ length: 52 }, (_, i) => ({ MaHV: i % 2 + 1, MaDK: i + 1, SapHet: true, LauNgayChuaQuayLai: i < 2 })) };
  },
};
before(async () => {
  server = createApp({ checkInRepository: repository, sessionRepository: { getSession: async p => valid ? { role: p.role, MaCN: p.maCN } : null }, identities: [
    { role: 'QuanLy', maNV: 1, maCN: 1, tokenHash: hashToken('manager'.repeat(8)) },
    { role: 'QuanLy', maNV: 2, maCN: 2, tokenHash: hashToken('manager2'.repeat(8)) },
    { role: 'LeTan', maNV: 3, maCN: 1, tokenHash: hashToken('staff'.repeat(8)) },
    { role: 'HoiVien', maHV: 1, tokenHash: hashToken('member'.repeat(8)) },
    { role: 'ThietBi', maThietBi: 1, tokenHash: hashToken('gate'.repeat(8)) },
    { role: 'GiamDoc', maNV: 4, tokenHash: hashToken('director'.repeat(8)) },
  ] }).listen(0, '127.0.0.1');
  await new Promise(resolve => server.once('listening', resolve)); base = `http://127.0.0.1:${server.address().port}/api/check-in`;
});
after(async () => { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); });
beforeEach(() => { calls = []; failure = null; valid = true; });
const api = async (path, actor = 'manager', method = 'GET') => {
  const r = await fetch(base + path, { method, headers: actor ? { Authorization: `Bearer ${actor.repeat(8)}` } : {} });
  return { status: r.status, ...(await r.json()) };
};
test('CN04/05 allow only a currently valid branch manager; reject client branch/identity', async () => {
  for (const path of ['/theo-gio?ngay=2026-11-28', '/can-cham-soc']) {
    for (const actor of [null, 'staff', 'member', 'gate', 'director']) assert.equal((await api(path, actor)).status, actor ? 403 : 401);
    for (const extra of ['maCN=2', 'MaCN=2', 'maNV=2', 'role=QuanLy']) assert.equal((await api(path + (path.includes('?') ? '&' : '?') + extra)).status, 400);
  }
  assert.deepEqual(calls, []); valid = false;
  assert.equal((await api('/can-cham-soc')).status, 403); assert.deepEqual(calls, []);
});
test('CN04 validates real dates, integer non-overnight hours and pagination before SQL', async () => {
  for (const query of ['', 'ngay=2026-02-30', 'ngay=bad', 'ngay=0001-01-01', 'ngay=2026-11-28&ngay=2026-11-29',
    'ngay=2026-11-28&tuGio=17.5', 'ngay=2026-11-28&tuGio=17:00', 'ngay=2026-11-28&tuGio=-1',
    'ngay=2026-11-28&denGio=25', 'ngay=2026-11-28&tuGio=20&denGio=17', 'ngay=2026-11-28&tuGio=24',
    'ngay=2026-11-28&trang=0', 'ngay=2026-11-28&trang=1&trang=2']) assert.equal((await api('/theo-gio?' + query)).status, 400, query);
  for (const query of ['trangVang=-1', 'trangSapHet=1.5', 'ngay=2026-11-28', 'trangVang=1&trangVang=2']) assert.equal((await api('/can-cham-soc?' + query)).status, 400);
  assert.deepEqual(calls, []);
});
test('CN04 gets branch from session, returns full totals/hour histogram and a 50-row page', async () => {
  const r = await api('/theo-gio?ngay=2026-11-28&tuGio=17&denGio=20&trang=2', 'manager2');
  assert.equal(r.status, 200); assert.deepEqual(calls, [{ maCN: 2, filters: { ngay: '2026-11-28', tuGio: 17, denGio: 20 } }]);
  assert.equal(r.data.DanhSach.length, 2); assert.equal(r.data.TongLuot, 52); assert.equal(r.data.TongHoiVien, 2);
  assert.equal(r.data.TongTrang, 2); assert.equal(r.data.Trang, 2); assert.deepEqual(r.data.TongHopGio.map(h => h.SoLuot), [52, 0, 0]);
});
test('CN05 pages warning groups independently and distinguishes registrations from distinct members', async () => {
  const r = await api('/can-cham-soc?trangSapHet=2');
  assert.deepEqual(calls, [1]); assert.equal(r.data.NgayVN, '2026-11-28');
  assert.equal(r.data.SapHet.DanhSach.length, 2); assert.equal(r.data.SapHet.TongDangKy, 52); assert.equal(r.data.SapHet.TongHoiVien, 2);
  assert.equal(r.data.Vang.DanhSach.length, 2); assert.equal(r.data.Vang.Trang, 1);
});
test('CN04/05 are read only and errors do not become empty reports or expose SQL', async () => {
  for (const path of ['/theo-gio?ngay=2026-11-28', '/can-cham-soc']) for (const method of ['POST', 'PUT', 'DELETE']) assert.equal((await api(path, 'manager', method)).status, 404);
  assert.deepEqual(calls, []);
  failure = new Error('private SQL text'); const r = await api('/can-cham-soc'); assert.equal(r.status, 500); assert.equal(r.error.code, 'INTERNAL_ERROR'); assert.ok(!r.error.message.includes('private'));
});
test('CN04 repository binds UTC-independent DATE/hour inputs and normalizes BIGINT IDs and VN wall time', async () => {
  const params = [], executed = [];
  const repo = createCheckInReportsRepository({ request: () => ({ input(name, type, value) { params.push([name, type, value]); return this; },
    execute: async name => { executed.push(name); return { recordsets: [[{ MaCheckIn: 9007199254740993n, MaThietBi: 4, GioVaoVN: new Date('2026-11-28T17:00:00Z') }], [{ GioVN: 17, SoLuot: 1n }]] }; },
    query: async () => ({ recordset: [{ MaThietBi: 4, TenThietBi: 'Cổng A' }] }),
  }) }, { Int: 'INT', Date: 'DATE' });
  const r = await repo.getAttendance(2, { ngay: '2026-11-28', tuGio: 17, denGio: 20 });
  assert.deepEqual(executed, ['dbo.sp_DanhSachCheckInTheoGio']); assert.equal(params[0][2], 2); assert.equal(params[1][2].toISOString(), '2026-11-28T00:00:00.000Z');
  assert.equal(r.logs[0].MaCheckIn, '9007199254740993'); assert.equal(r.logs[0].GioVaoVN, '2026-11-28 17:00:00'); assert.equal(r.logs[0].TenThietBi, 'Cổng A');
});
