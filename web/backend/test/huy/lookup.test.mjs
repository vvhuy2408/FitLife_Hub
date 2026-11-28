import assert from 'node:assert/strict';
import { test, before, after, beforeEach } from 'node:test';
import { createApp } from '../../src/app.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';
import { createMemberRepository } from '../../src/modules/hoi-vien/repository.mjs';

let server, base, calls, found;
const repository = {
  getSession: async p => ({ role: p.role, MaNV: p.maNV, MaCN: p.maCN }),
  lookupMember: async input => { calls.push(input); return found ? { MaHV: 5, The: [], DangKy: [] } : null; },
  searchMemberNames: async input => { calls.push(input); return { KetQua: [{ MaHV: 5, HoTen: input, SDTAn: '0900***123' }], ConKetQua: false }; },
};
before(async () => {
  const identities = [
    { role: 'LeTan', maNV: 1, maCN: 1, tokenHash: hashToken('staff'.repeat(8)) },
    { role: 'HoiVien', maHV: 2, tokenHash: hashToken('member'.repeat(8)) },
    { role: 'QuanLy', maNV: 3, maCN: 1, tokenHash: hashToken('manager'.repeat(8)) },
    { role: 'ThietBi', maThietBi: 1, tokenHash: hashToken('gate'.repeat(8)) },
  ];
  server = createApp({ memberRepository: repository, sessionRepository: repository, identities }).listen(0, '127.0.0.1');
  await new Promise(resolve => server.once('listening', resolve));
  base = `http://127.0.0.1:${server.address().port}/api/hoi-vien`;
});
after(async () => { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); });
beforeEach(() => { calls = []; found = true; });
async function api(path, actor = 'staff', method = 'GET') {
  const r = await fetch(base + path, { method, headers: actor ? { Authorization: `Bearer ${actor.repeat(8)}` } : {} });
  return { status: r.status, ...(await r.json()) };
}
test('CN07 permits only receptionist, rejects missing authentication and client-declared role/branch', async () => {
  for (const actor of [null, 'member', 'manager', 'gate']) for (const path of ['/tim-ten?hoTen=An', '/tra-cuu?maHV=5'])
    assert.equal((await api(path, actor)).status, actor ? 403 : 401);
  for (const query of ['maHV=5&MaCN=2', 'maHV=5&role=LeTan', 'maHV=5&MaNV=8'])
    assert.equal((await api('/tra-cuu?' + query)).status, 400);
  assert.deepEqual(calls, []);
});
test('CN07 exact lookup accepts exactly one typed identifier and preserves QR bytes', async () => {
  for (const [query, expected] of [['maHV=5', { MaHV: 5 }], ['maThe=9', { MaThe: 9 }], ['SDT=0901234567', { SDT: '0901234567' }],
    ['CCCD=079123456789', { CCCD: '079123456789' }], ['MaQR=%20aA%2BQR%20', { MaQR: ' aA+QR ' }]]) {
    assert.equal((await api('/tra-cuu?' + query)).status, 200); assert.deepEqual(calls.at(-1), expected);
  }
});
test('CN07 rejects ambiguous, oversized and malformed identifiers before querying SQL', async () => {
  for (const query of ['', 'maHV=5&SDT=0901234567', 'maHV=0', 'maThe=2147483648', 'maHV=5&maHV=6',
    'SDT=abc', 'SDT=' + '1'.repeat(16), 'CCCD=' + '1'.repeat(21), 'MaQR=', 'MaQR=%C3%A1', 'MaQR=' + 'x'.repeat(256), 'hoTen=An'])
    assert.equal((await api('/tra-cuu?' + query)).status, 400);
  assert.deepEqual(calls, []);
  found = false; const result = await api('/tra-cuu?maHV=5');
  assert.equal(result.status, 404); assert.equal(result.error.code, 'MEMBER_NOT_FOUND');
});
test('CN07 name search is a bounded preliminary list, never a detail lookup', async () => {
  for (const query of ['', 'hoTen=A', 'hoTen=' + 'A'.repeat(101), 'hoTen=An&maHV=5', 'hoTen=An&hoTen=Binh'])
    assert.equal((await api('/tim-ten?' + query)).status, 400);
  const r = await api('/tim-ten?hoTen=%20An%20'); assert.equal(r.status, 200);
  assert.deepEqual(calls, ['An']); assert.equal(r.data.KetQua[0].DangKy, undefined);
});
test('CN07 exposes only read operations', async () => {
  for (const method of ['POST', 'PUT', 'DELETE']) assert.equal((await api('/tra-cuu?maHV=5', 'staff', method)).status, 404);
  assert.deepEqual(calls, []);
});
test('CN07 repository binds literal name patterns, limits 50 rows and exposes no full identity in candidate query', async () => {
  let parameters, query;
  const req = { input(name, type, value) { parameters = [name, type, value]; return this; },
    async query(text) { query = text; return { recordset: Array.from({ length: 51 }, (_, i) => ({ MaHV: i + 1, HoTen: 'An', SDTAn: '0900***123' })) }; } };
  const repo = createMemberRepository({ request: () => req }, { NVarChar: n => `NVARCHAR(${n})` });
  const r = await repo.searchMemberNames('An%_[x]~');
  assert.deepEqual(parameters, ['Pattern', 'NVARCHAR(202)', '%An~%~_~[x~]~~%']);
  assert.equal(r.KetQua.length, 50); assert.equal(r.ConKetQua, true);
  assert.ok(!query.includes('An%')); assert.ok(!query.includes('CCCD')); assert.ok(!query.includes('MaQR'));
});
