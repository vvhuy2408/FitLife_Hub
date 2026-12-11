import assert from 'node:assert/strict';
import { test, before, after, beforeEach } from 'node:test';
import { createApp } from '../../src/app.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';

const valid = { HoTen: 'Nguyễn Văn An', SDT: '0901234567', CCCD: '079123456789', NgaySinh: '2000-01-01', GioiTinh: 'Nam', Email: '' };
let server, base, calls, failure, found = true;
const repo = {
  getSession: async p => ({ role: p.role, MaNV: p.maNV, MaCN: p.maCN }),
  registerMember: async data => { calls.push(data); if (failure) throw failure; return { MaHV: 50 }; },
  findMemberForCards: async lookup => { calls.push(lookup); return found ? { MaHV: 50, The: [] } : null; },
  manageCard: async data => { calls.push(data); if (failure) throw failure; return { ...data, MaThe: 9 }; },
};
before(async () => {
  const identities = [
    { role: 'LeTan', maNV: 7, maCN: 2, tokenHash: hashToken('staff'.repeat(8)) },
    { role: 'HoiVien', maHV: 50, tokenHash: hashToken('member'.repeat(8)) },
    { role: 'QuanLy', maNV: 8, maCN: 2, tokenHash: hashToken('manager'.repeat(8)) },
  ];
  server = createApp({ memberRepository: repo, sessionRepository: repo, identities }).listen(0, '127.0.0.1');
  await new Promise(resolve => server.once('listening', resolve));
  base = `http://127.0.0.1:${server.address().port}/api`;
});
after(async () => { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); });
beforeEach(() => { calls = []; failure = null; found = true; });
async function api(path, { method = 'GET', body, actor = 'staff' } = {}) {
  const r = await fetch(base + path, { method, headers: { ...(actor ? { Authorization: `Bearer ${actor.repeat(8)}` } : {}),
    ...(body ? { 'Content-Type': 'application/json' } : {}) }, ...(body ? { body: JSON.stringify(body) } : {}) });
  return { status: r.status, ...(await r.json()) };
}
test('CN01 checks receptionist role before reads and writes', async () => {
  for (const actor of [null, 'member', 'manager']) {
    for (const [path, options] of [['/hoi-vien?maHV=50', {}], ['/hoi-vien', { method: 'POST', body: valid }], ['/hoi-vien/50/the', { method: 'POST', body: { thaoTac: 'CAP' } }]])
      assert.equal((await api(path, { ...options, actor })).status, actor ? 403 : 401);
  }
  assert.deepEqual(calls, []);
});
test('CN01 binds receptionist and branch from authenticated session and normalizes optional email', async () => {
  assert.equal((await api('/hoi-vien', { method: 'POST', body: valid })).status, 201);
  assert.deepEqual(calls, [{ ...valid, Email: null, MaNV: 7, MaCN: 2 }]);
  for (const field of ['MaNV', 'MaCN', 'MaHV', 'role'])
    assert.equal((await api('/hoi-vien', { method: 'POST', body: { ...valid, [field]: 99 } })).status, 400);
  assert.equal(calls.length, 1);
});
test('CN01 rejects invalid dates, truncation, non-ASCII identifiers/email and missing fields before SQL', async () => {
  for (const change of [{ HoTen: '' }, { HoTen: 'x'.repeat(101) }, { SDT: '1'.repeat(16) }, { SDT: '０９０' }, { CCCD: 'abc' },
    { NgaySinh: '2026-02-30' }, { NgaySinh: '0001-01-01' }, { GioiTinh: 'Other' }, { Email: 'bad' }, { Email: 'é@example.com' }])
    assert.equal((await api('/hoi-vien', { method: 'POST', body: { ...valid, ...change } })).status, 400);
  assert.deepEqual(calls, []);
});
test('CN01 exact lookup uses one identifier and reports missing member', async () => {
  for (const query of ['', '?maHV=0', '?maHV=50&SDT=0901234567', '?HoTen=An', '?SDT=a', '?CCCD=1&CCCD=2'])
    assert.equal((await api('/hoi-vien' + query)).status, 400);
  assert.equal((await api('/hoi-vien?maHV=50')).status, 200);
  assert.deepEqual(calls, [{ MaHV: 50 }]);
  found = false;
  assert.equal((await api('/hoi-vien?SDT=0901234567')).status, 404);
});
test('CN01 card operations validate action and ownership identifiers', async () => {
  for (const body of [{ thaoTac: 'CAP', maThe: 9 }, { thaoTac: 'REPLACE' }, { thaoTac: 'KHOA' }, { thaoTac: 'MO_KHOA', maThe: '9' }, { thaoTac: 'CAP', MaCN: 99 }])
    assert.equal((await api('/hoi-vien/50/the', { method: 'POST', body })).status, 400);
  for (const [thaoTac, maThe, status] of [['CAP', undefined, 201], ['KHOA', 9, 200], ['MO_KHOA', 9, 200]])
    assert.equal((await api('/hoi-vien/50/the', { method: 'POST', body: { thaoTac, ...(maThe ? { maThe } : {}) } })).status, status);
  assert.deepEqual(calls.map(c => [c.MaHV, c.ThaoTac, c.MaThe]), [[50, 'CAP', null], [50, 'KHOA', 9], [50, 'MO_KHOA', 9]]);
});
test('CN01 preserves business errors and hides SQL details, including unique-key races', async () => {
  for (const [number, status] of [[59301,400], [59302,403], [59304,409], [59311,404], [59312,404], [59313,409], [59314,409], [2601,409], [2627,409]]) {
    failure = { number, message: 'PRIVATE_SQL' };
    const r = await api('/hoi-vien/50/the', { method: 'POST', body: { thaoTac: 'CAP' } });
    assert.equal(r.status, status); assert.equal(r.error.code, String(number)); assert.ok(!JSON.stringify(r).includes('PRIVATE_SQL'));
  }
});
