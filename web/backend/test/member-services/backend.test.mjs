import assert from 'node:assert/strict';
import { test, before, after, beforeEach } from 'node:test';
import express from 'express';
import { createApp as createSharedApp } from '../../src/app.mjs';
import { createMemberRouter } from '../../src/modules/hoi-vien/router.mjs';
import { hashToken, validateIdentities } from '../../src/middleware/auth.mjs';
import { normalizeRow } from '../../src/utils/sql-results.mjs';
import { createCheckInRepository } from '../../src/modules/check-in/repository.mjs';
let server, base, failure, writes, reads;
const tokens = { member: 'm'.repeat(40), staff: 's'.repeat(40), device: 'd'.repeat(40) };
const identities = [
  { role: 'HoiVien', maHV: 11, tokenHash: hashToken(tokens.member) },
  { role: 'LeTan', maNV: 21, maCN: 1, tokenHash: hashToken(tokens.staff) },
  { role: 'ThietBi', maThietBi: 3, tokenHash: hashToken(tokens.device) },
];
const repository = {
  getSession: async p => ({ role: p.role, MaHV: p.maHV, MaNV: p.maNV }),
  getGates: async p => p.role === 'ThietBi' ? [{ MaThietBi: 3 }] : [{ MaThietBi: 1 }, { MaThietBi: 2 }],
  checkIn: async data => { writes.push(data); if (failure) throw failure; return { DuocVao: true, MaCheckIn: '123', MaKetQua: 'OK' }; },
  getGateLog: async gate => { reads.push(gate); return []; },
  getRegistrations: async hv => { reads.push(hv); return []; },
  getCheckInHistory: async (hv, range) => { reads.push([hv, range]); return []; },
  getSessions: async hv => { reads.push(hv); return []; },
  getInBody: async hv => { reads.push(hv); return []; },
  rate: async (hv, data) => { writes.push([hv, data]); if (failure) throw failure; return { MaDanhGia: 99 }; },
};
before(async () => {
  const app = createSharedApp({ checkInRepository: repository, memberRepository: repository, sessionRepository: repository, identities });
  server = await new Promise(resolve => { const listener = app.listen(0, '127.0.0.1', () => resolve(listener)); });
  base = `http://127.0.0.1:${server.address().port}/api`;
});
after(async () => { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); });
beforeEach(() => { writes = []; reads = []; failure = null; });
async function api(path, { actor = 'member', method = 'GET', body, raw } = {}) {
  const response = await fetch(base + path, { method, headers: {
    ...(tokens[actor] ? { Authorization: `Bearer ${tokens[actor]}` } : {}),
    ...(body !== undefined || raw !== undefined ? { 'Content-Type': 'application/json' } : {}),
  }, ...(raw !== undefined ? { body: raw } : body !== undefined ? { body: JSON.stringify(body) } : {}) });
  return { status: response.status, body: await response.json() };
}
test('Unauthenticated and client-declared identities cannot access data', async () => {
  assert.equal((await api('/identity/session', { actor: null })).status, 401);
  assert.equal((await api('/hoi-vien/11/dang-ky?maHV=12')).status, 400);
  assert.equal((await api('/hoi-vien/12/dang-ky')).status, 403);
  assert.deepEqual(reads, []);
});

test('Canonical identity endpoint and legacy alias preserve authentication and identity', async () => {
  for (const actor of ['member', 'staff', 'device']) {
    const canonical = await api('/identity/session', { actor });
    assert.equal(canonical.status, 200);
    assert.deepEqual(await api('/huy/session', { actor }), canonical);
  }
  assert.equal((await api('/huy/session', { actor: null })).status, 401);
});
test('History belongs to authenticated member; staff has no member-history access', async () => {
  for (const path of ['dang-ky', 'check-in?tuNgay=2026-11-01&denNgay=2026-11-23', 'buoi-tap?tuNgay=2026-11-01&denNgay=2026-11-23', 'inbody?tuNgay=2026-11-01&denNgay=2026-11-23']) {
    assert.equal((await api('/hoi-vien/12/' + path)).status, 403);
    assert.equal((await api('/hoi-vien/11/' + path, { actor: 'staff' })).status, 403);
    assert.equal((await api('/hoi-vien/11/' + path)).status, 200);
  }
});
test('History validates real dates, range, unknown fields and INT IDs', async () => {
  for (const query of ['', '?tuNgay=2026-02-30&denNgay=2026-03-01', '?tuNgay=2026-12-01&denNgay=2026-11-01', '?tuNgay=2024-01-01&denNgay=2026-11-01', '?tuNgay=2026-11-01&denNgay=2026-11-23&role=PT'])
    assert.equal((await api('/hoi-vien/11/check-in' + query)).status, 400);
  assert.equal((await api('/hoi-vien/2147483648/dang-ky')).status, 400);
  assert.equal((await api('/hoi-vien/11/check-in?tuNgay=2026-11-23&denNgay=2026-11-23')).status, 200);
});
test('Gate authorization limits staff branch and binds device token to one gate', async () => {
  for (const [actor, gate, status] of [['member', 1, 403], ['staff', 3, 403], ['device', 1, 403], ['device', 3, 200], ['staff', 1, 200]])
    assert.equal((await api('/check-in', { actor, method: 'POST', body: { MaQR: 'QR', MaThietBi: gate } })).status, status);
  assert.equal((await api('/check-in/log?MaThietBi=3', { actor: 'staff' })).status, 403);
  assert.equal(writes.length, 2);
});
test('QR input preserves case/whitespace and rejects overflow, Unicode and spoofed scope', async () => {
  for (const body of [{ MaQR: 'a'.repeat(256), MaThietBi: 1 }, { MaQR: 'á', MaThietBi: 1 }, { MaQR: ' ', MaThietBi: 1 }, { MaQR: 'QR', MaThietBi: '1' }, { MaQR: 'QR', MaThietBi: 1, MaCN: 2 }])
    assert.equal((await api('/check-in', { actor: 'staff', method: 'POST', body })).status, 400);
  assert.equal((await api('/check-in', { actor: 'staff', method: 'POST', body: { MaQR: ' aA ', MaThietBi: 1 } })).status, 200);
  assert.equal(writes[0].MaQR, ' aA ');
});
test('Rating uses authenticated member and validates stars/text/body', async () => {
  const good = { method: 'POST', body: { soSao: 5, nhanXet: 'Tốt' } };
  assert.equal((await api('/buoi-tap/8/danh-gia', good)).status, 201);
  assert.deepEqual(writes[0], [11, { maBuoiTap: 8, soSao: 5, nhanXet: 'Tốt' }]);
  assert.equal((await api('/buoi-tap/8/danh-gia', { ...good, actor: 'staff' })).status, 403);
  for (const body of [{ soSao: '5' }, { soSao: 0 }, { soSao: 6 }, { soSao: 4.5 }, { soSao: 5, maHV: 12 }, { soSao: 5, nhanXet: 'a'.repeat(501) }])
    assert.equal((await api('/buoi-tap/8/danh-gia', { method: 'POST', body })).status, 400);
});
test('SQL business errors preserve known codes without exposing SQL', async () => {
  for (const [number, status] of [[58202, 404], [58204, 403], [58205, 409], [58206, 409]]) {
    failure = { number, message: 'SECRET SQL' };
    const result = await api('/buoi-tap/8/danh-gia', { method: 'POST', body: { soSao: 5 } });
    assert.equal(result.status, status); assert.equal(result.body.error.code, String(number));
    assert.ok(!JSON.stringify(result).includes('SECRET'));
  }
});
test('Transport/server errors are distinct from business gate denial; invalid JSON is bounded', async () => {
  failure = { code: 'ETIMEOUT', message: 'SECRET connection' };
  const result = await api('/check-in', { actor: 'staff', method: 'POST', body: { MaQR: 'QR', MaThietBi: 1 } });
  assert.equal(result.status, 503); assert.equal(result.body.error.code, 'SQL_UNAVAILABLE');
  assert.equal((await api('/check-in', { actor: 'staff', method: 'POST', raw: '{' })).status, 400);
  assert.equal((await api('/check-in', { actor: 'staff', method: 'POST', body: { MaQR: 'a'.repeat(10000), MaThietBi: 1 } })).status, 413);
});
test('Normalization keeps dates and BIGINT log IDs; repository binds inputs, never interpolates QR', async () => {
  assert.deepEqual(normalizeRow({ MaCheckIn: 9007199254740993n, NgayDo: new Date('2026-11-23Z') }), { MaCheckIn: '9007199254740993', NgayDo: '2026-11-23' });
  const params = [];
  const sql = { Int: 'INT', VarChar: n => `VARCHAR(${n})` };
  const req = { input(name, type, value) { params.push([name, type, value]); return this }, async execute(name) { assert.equal(name, 'dbo.sp_KiemTraCheckIn'); return { recordset: [{ DuocVao: false }] } } };
  const repo = createCheckInRepository({ request: () => req }, sql);
  await repo.checkIn({ MaQR: "'; DROP TABLE X;--", MaThietBi: 1 });
  assert.deepEqual(params, [['MaQR', 'VARCHAR(8000)', "'; DROP TABLE X;--"], ['MaThietBi', 'INT', 1]]);
});
test('Member router leaves PT, sales and reports for their owners when mounted together', async () => {
  const app = express();
  app.use('/api', createMemberRouter({ repository, sessionRepository: repository, authenticate() { throw new Error('Must not authenticate other modules'); } }));
  for (const path of ['/pt/demo', '/hoa-don/goi', '/bao-cao/demo']) app.get('/api' + path, (_req,res) => res.json({ owner: 'other' }));
  const listener = await new Promise(resolve => { const value = app.listen(0,'127.0.0.1',()=>resolve(value)); });
  try {
    for (const path of ['/pt/demo', '/hoa-don/goi', '/bao-cao/demo']) assert.equal((await fetch(`http://127.0.0.1:${listener.address().port}/api${path}`)).status,200);
  } finally { listener.closeAllConnections(); await new Promise(resolve=>listener.close(resolve)); }
});
test('Shared identity store validates all supported roles and rejects missing branch or duplicate hash', () => {
  const staff = { role:'LeTan',maNV:21,maCN:1,tokenHash:hashToken('staff') };
  const pt = { role:'PT',maHLV:31,tokenHash:hashToken('pt') };
  assert.equal(validateIdentities([...identities,pt]).length,4);
  assert.deepEqual(validateIdentities([{...staff,role:'QuanLy'}])[0],{...staff,role:'QuanLy'});
  for(const input of [[{...staff,maCN:0}],[{...staff,maCN:undefined}],[{...pt,maHLV:'31'}],[staff,{...staff,tokenHash:staff.tokenHash.toUpperCase()}]])
    assert.throws(()=>validateIdentities(input));
});
test('One app accepts the same member credential in PT and member services while preserving role boundaries', async () => {
  const ptToken='p'.repeat(40);
  const app=createSharedApp({ ptRepository:{getRegistrations:async maHV=>[{MaHV:maHV}]},checkInRepository:repository,
    memberRepository:repository,sessionRepository:repository,
    identities:[...identities,{role:'PT',maHLV:31,tokenHash:hashToken(ptToken)}] });
  const listener=await new Promise(resolve=>{const value=app.listen(0,'127.0.0.1',()=>resolve(value));});
  const base=`http://127.0.0.1:${listener.address().port}/api`;
  try {
    for(const path of ['/pt/dang-ky','/hoi-vien/11/dang-ky']) assert.equal((await fetch(base+path,{headers:{Authorization:`Bearer ${tokens.member}`}})).status,200);
    assert.equal((await fetch(base+'/pt/session',{headers:{Authorization:`Bearer ${tokens.staff}`}})).status,401);
    assert.equal((await fetch(base+'/hoi-vien/11/dang-ky',{headers:{Authorization:`Bearer ${ptToken}`}})).status,403);
  } finally {listener.closeAllConnections();await new Promise(resolve=>listener.close(resolve));}
});
