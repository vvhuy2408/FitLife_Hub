import assert from 'node:assert/strict';
import { test, before, after, beforeEach } from 'node:test';
import { createApp } from '../../src/app.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';

let server, base, writes, failure, tickets;
const spa = {
  getServices: async () => ({ NgayVN: '2026-11-28', DichVu: [{ MaChuyenMon: 1, TenChuyenMon: 'Massage' }] }),
  getTickets: async hv => { assert.equal(hv, 11); return tickets; },
  getAppointments: async (hv, range) => [{ MaHV: hv, ...range }],
  getSlots: async input => [input],
  book: async (...input) => { writes.push(input); if (failure) throw failure; return { MaLichSpa: 8 }; },
  cancel: async (...input) => { writes.push(input); if (failure) throw failure; return { MaLichSpa: input[1], TrangThai: 'DaHuy' }; },
};
const body = { maHD: 20, maKTV: 3, maChuyenMon: 1, ngayHen: '2026-12-01', maCa: 4 };
before(async () => {
  const identities = [
    { role: 'HoiVien', maHV: 11, tokenHash: hashToken('member'.repeat(8)) },
    { role: 'LeTan', maNV: 21, maCN: 1, tokenHash: hashToken('staff'.repeat(8)) },
    { role: 'QuanLy', maNV: 22, maCN: 1, tokenHash: hashToken('manager'.repeat(8)) },
  ];
  server = createApp({ identities, memberRepository: { spa }, sessionRepository: { getSession: async p => p } }).listen(0, '127.0.0.1');
  await new Promise(resolve => server.once('listening', resolve)); base = `http://127.0.0.1:${server.address().port}/api/spa`;
});
after(async () => { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); });
beforeEach(() => { writes = []; failure = null; tickets = [{ MaHD: 20, MaCN: 2, MaLichSpa: null, TrangThaiSuDung: 'ChuaDatLich' }]; });
async function api(path, { method = 'GET', body, actor = 'member' } = {}) {
  const r = await fetch(base + path, { method, headers: { ...(actor ? { Authorization: `Bearer ${actor.repeat(8)}` } : {}),
    ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}) }, ...(body !== undefined ? { body: JSON.stringify(body) } : {}) });
  return { status: r.status, ...(await r.json()) };
}
test('CN06 only authenticated members can access their tickets/history or book', async () => {
  for (const actor of [null, 'staff', 'manager']) for (const [path, options] of [['/ve', {}], ['/lich', { method: 'POST', body }]])
    assert.equal((await api(path, { ...options, actor })).status, actor ? 403 : 401);
  assert.deepEqual(writes, []);
  assert.equal((await api('/lich?tuNgay=2026-11-01&denNgay=2026-12-01')).data[0].MaHV, 11);
  assert.equal((await api('/ve?MaHV=12')).status, 400);
});
test('CN06 derives member and ticket branch from server; clients cannot supply identity/price/branch/time', async () => {
  const r = await api('/ca-trong?maHD=20&maChuyenMon=1&ngayHen=2026-12-01');
  assert.equal(r.status, 200); assert.equal(r.data[0].maCN, 2);
  for (const field of ['maHV','maCN','giaTien','hienTai']) assert.equal((await api('/lich', { method: 'POST', body: { ...body, [field]: 99 } })).status, 400);
  assert.equal((await api('/lich', { method: 'POST', body })).status, 201);
  assert.deepEqual(writes[0], [11, body, null]);
  assert.equal((await api('/lich/8', { method: 'PUT', body })).status, 200);
  assert.deepEqual(writes[1], [11, body, 8]);
  assert.equal((await api('/lich/8/huy', { method: 'POST', body: {} })).status, 200);
  assert.deepEqual(writes[2], [11, 8]);
});
test('CN06 slots require an owned ticket, and reserved tickets only allow their current appointment to be edited', async () => {
  const path = '/ca-trong?maHD=20&maChuyenMon=1&ngayHen=2026-12-01';
  tickets = []; assert.equal((await api(path)).status, 404);
  tickets = [{ MaHD: 20, MaCN: 2, MaLichSpa: 8, TrangThaiSuDung: 'DaDat' }];
  assert.equal((await api(path)).status, 409); assert.equal((await api(path + '&maLichSpa=9')).status, 409);
  assert.equal((await api(path + '&maLichSpa=8')).status, 200);
  tickets[0].TrangThaiSuDung = 'DaHoanThanh'; assert.equal((await api(path + '&maLichSpa=8')).status, 409);
});
test('CN06 validates real dates, IDs, services and bounded history ranges before writing', async () => {
  for (const change of [{ ngayHen: '2026-02-30' }, { ngayHen: 'bad' }, { maKTV: '3' }, { maCa: 0 }, { maHD: 2147483648 }, { maChuyenMon: 99 }])
    assert.equal((await api('/lich', { method: 'POST', body: { ...body, ...change } })).status, 400);
  for (const query of ['', '?tuNgay=2026-02-30&denNgay=2026-12-01', '?tuNgay=2020-01-01&denNgay=2026-12-01', '?tuNgay=2026-12-01&denNgay=2026-01-01'])
    assert.equal((await api('/lich' + query)).status, 400);
  assert.equal((await api('/lich/8/huy', { method: 'POST', body: { maHV: 12 } })).status, 400);
  assert.deepEqual(writes, []);
});
test('CN06 preserves SQL business codes and hides raw database details', async () => {
  for (const [number, status] of [[56201,403],[56202,409],[56203,409],[56204,409],[56205,409],[56206,409],[56207,409],[56208,409],[56210,404],[56211,409],[56212,409],[2601,409],[1205,409]]) {
    failure = { number, message: 'SECRET_SQL' };
    const r = await api('/lich', { method: 'POST', body }); assert.equal(r.status, status); assert.equal(r.error.code, String(number));
    assert.ok(!JSON.stringify(r).includes('SECRET'));
  }
});
test('CN06 transport failure is not reported as a business rejection and is never retried', async () => {
  failure = { code: 'ETIMEOUT', message: 'SECRET_SQL' };
  const r = await api('/lich', { method: 'POST', body }); assert.equal(r.status, 503); assert.equal(r.error.code, 'SQL_UNAVAILABLE');
  assert.equal(writes.length, 1);
});
