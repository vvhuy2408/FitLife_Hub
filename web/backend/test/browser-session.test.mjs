import assert from 'node:assert/strict';
import { randomBytes } from 'node:crypto';
import { createServer } from 'node:http';
import { mkdtemp, rm, rmdir, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { createApp } from '../src/app.mjs';
import { hashToken } from '../src/middleware/auth.mjs';
import { hashPassword, readAccounts, replacePassword, verifyPassword } from '../src/modules/auth/accounts.mjs';

const origin = 'http://127.0.0.1:5173';
const credentials = { username: 'member-a', password: 'fixture-password' };
const member = { role: 'HoiVien', MaHV: 1, MaCN: 3, HoTen: 'Member A', TenCN: 'CN3' };
const passwordHash = await hashPassword(credentials.password);

async function fixture(t, { passwordFlows = false, demoMail = passwordFlows } = {}) {
  const mutations = [];
  const legacyToken = randomBytes(32).toString('base64url');
  let identity = member;
  const memberEmail = 'member-a@example.invalid';
  const accounts = [{ username: credentials.username, kind: 'HoiVien', id: 1, passwordHash }];
  let persistPassword, accountsFile;
  if (passwordFlows) {
    accounts.push({ username: 'staff-a', kind: 'NhanSu', id: 11, passwordHash },
      { username: 'director', kind: 'NhanSu', id: 12, passwordHash });
    const directory = await mkdtemp(join(tmpdir(), 'fitlife-auth-test-'));
    accountsFile = join(directory, 'accounts.json');
    t.after(async () => { await rm(accountsFile, { force: true }); await rmdir(directory); });
    await writeFile(accountsFile, JSON.stringify(accounts), { flag: 'wx' });
    persistPassword = (previous, updated) => replacePassword(accountsFile, previous, updated);
  }
  const app = createApp({
    browserAuth: { origin, ttlMinutes: 1, accounts, demoMail, persistPassword },
    identities: [{ role: 'HoiVien', maHV: 2, tokenHash: hashToken(legacyToken) }],
    sessionRepository: {
      async getLoginIdentity(kind, id) {
        if (passwordFlows && kind === 'NhanSu') {
          return { role: id === 11 ? 'LeTan' : 'GiamDoc', MaNV: id, HoTen: 'Demo Staff', MaCN: 3, TenCN: 'CN3' };
        }
        assert.deepEqual([kind, id], ['HoiVien', 1]);
        return identity;
      },
      async getMemberEmail(id) { return id === 1 ? memberEmail : null; },
    },
    ptRepository: {
      async cancel(...input) { mutations.push(input); return { cancelled: true }; },
    },
  });
  const server = createServer(app);
  await new Promise((resolve, reject) => server.listen(0, '127.0.0.1', resolve).once('error', reject));
  t.after(() => new Promise(resolve => {
    server.closeAllConnections();
    server.close(resolve);
  }));
  const base = `http://127.0.0.1:${server.address().port}/api`;
  const call = (path, { method = 'GET', source, cookie, token, body } = {}) => fetch(base + path, {
    method,
    headers: {
      ...(source && { Origin: source }),
      ...(cookie && { Cookie: cookie }),
      ...(token && { Authorization: 'Bearer ' + token }),
      ...(body && { 'Content-Type': 'application/json' }),
    },
    body: body && JSON.stringify(body),
  });
  const login = options => call('/auth/login', { method: 'POST', source: origin, body: credentials, ...options });
  return { call, login, legacyToken, mutations, memberEmail, accountsFile, changeIdentity: value => { identity = value; } };
}

test('Login issues a new HttpOnly cookie, me uses the server identity, and logout revokes it', async t => {
  const { call, login } = await fixture(t);
  assert.equal((await call('/auth/me')).status, 401);
  const failed = await login({ body: { ...credentials, password: 'wrong' } });
  assert.equal(failed.status, 401);
  assert.equal((await failed.json()).error.code, 'INVALID_LOGIN');
  assert.equal(failed.headers.get('set-cookie'), null);

  const first = await login();
  const firstCookie = first.headers.get('set-cookie');
  assert.match(firstCookie, /Path=\/api;.*HttpOnly.*SameSite=Strict/);
  assert.match(firstCookie, /Max-Age=60/);
  const old = firstCookie.split(';')[0];
  const second = await login({ cookie: old, body: { ...credentials, MaHV: 99, role: 'GiamDoc' } });
  const current = second.headers.get('set-cookie').split(';')[0];
  assert.notEqual(old, current);
  assert.equal((await call('/auth/me', { cookie: old })).status, 401);
  assert.deepEqual(await (await call('/auth/me', { cookie: current })).json(), { data: member });

  assert.equal((await call('/auth/logout', { method: 'POST', cookie: current })).status, 403);
  const logout = await call('/auth/logout', { method: 'POST', source: origin, cookie: current });
  assert.equal(logout.status, 200);
  assert.match(logout.headers.get('set-cookie'), /^fitlife_session=;.*Path=\/api/);
  assert.equal((await call('/auth/me', { cookie: current })).status, 401);
});

test('Unsafe cookie requests require the configured origin and legacy bearer stays scoped', async t => {
  const { call, login, legacyToken, mutations } = await fixture(t);
  const invalidOrigin = 'http://localhost:5173';
  assert.equal((await login({ source: invalidOrigin })).status, 403);
  const cookie = (await login()).headers.get('set-cookie').split(';')[0];
  const path = '/pt/lich-hen/17/huy';
  for (const source of [undefined, invalidOrigin]) {
    const denied = await call(path, { method: 'POST', source, cookie });
    assert.equal(denied.status, 403);
    assert.equal((await denied.json()).error.code, 'ORIGIN_FORBIDDEN');
  }
  assert.deepEqual(mutations, []);
  assert.equal((await call(path, { method: 'POST', source: origin, cookie })).status, 200);
  assert.equal((await call(path, { method: 'POST', token: legacyToken, cookie })).status, 200);
  assert.deepEqual(mutations, [[1, 17], [2, 17]]);
  assert.equal((await call('/auth/me', { token: legacyToken })).status, 401);
});

test('An expired or invalidated SQL identity loses access to both me and PT', async t => {
  const { call, login, changeIdentity } = await fixture(t);
  const cookie = (await login()).headers.get('set-cookie').split(';')[0];
  changeIdentity(null);
  assert.equal((await call('/auth/me', { cookie })).status, 401);
  changeIdentity(member);
  assert.equal((await call('/pt/session', { cookie })).status, 401);
  const expires = (await login()).headers.get('set-cookie').split(';')[0];
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() + 61_000 });
  assert.equal((await call('/auth/me', { cookie: expires })).status, 401);
});

test('Demo email requires the member email, then allows a single password reset and revokes old sessions', async t => {
  const { call, login, memberEmail, accountsFile } = await fixture(t, { passwordFlows: true });
  const old = (await login()).headers.get('set-cookie').split(';')[0];
  const post = (path, body, source = origin) => call(path, { method: 'POST', source, body });
  const lookup = { username: credentials.username, email: memberEmail };
  assert.equal((await post('/auth/forgot-password', lookup, 'http://localhost:5173')).status, 403);
  assert.equal((await post('/auth/forgot-password', { ...lookup, email: 'wrong@example.invalid' })).status, 400);
  assert.equal((await post('/auth/forgot-password', { ...lookup, username: 'staff-a' })).status, 400);
  const requested = await post('/auth/forgot-password', lookup);
  const { token } = (await requested.json()).data;
  assert.equal(requested.status, 200);
  const updated = { username: credentials.username, token, password: 'new-fixture-password' };
  assert.equal((await post('/auth/reset-password', updated)).status, 200);
  assert.equal((await post('/auth/reset-password', updated)).status, 400);
  assert.equal((await call('/auth/me', { cookie: old })).status, 401);
  assert.equal((await login()).status, 401);
  assert.equal((await login({ body: { ...credentials, password: updated.password } })).status, 200);
  const stored = (await readAccounts(accountsFile)).find(account => account.username === credentials.username);
  assert.ok(await verifyPassword(updated.password, stored.passwordHash));
});

test('Only a director session reissues staff passwords, including when demo mail is disabled', async t => {
  const { call, login } = await fixture(t, { passwordFlows: true, demoMail: false });
  const session = async username =>
    (await login({ body: { ...credentials, username } })).headers.get('set-cookie').split(';')[0];
  const director = await session('director');
  const staff = await session('staff-a');
  const list = '/auth/staff-accounts';
  const path = list + '/staff-a/reset-password';
  const reset = (path, cookie) => call(path, { method: 'POST', source: origin, cookie });
  assert.equal((await reset('/auth/forgot-password')).status, 404);
  assert.equal((await reset(path)).status, 401);
  assert.equal((await reset(path, staff)).status, 403);
  assert.equal((await call(list, { cookie: staff })).status, 403);
  assert.deepEqual((await (await call(list, { cookie: director })).json()).data.map(row => row.username), ['staff-a']);
  assert.equal((await reset(list + '/member-a/reset-password', director)).status, 404);
  assert.equal((await reset(list + '/director/reset-password', director)).status, 404);
  const issued = await reset(path, director);
  assert.equal(issued.status, 200);
  const { password } = (await issued.json()).data;
  assert.equal((await call('/auth/me', { cookie: staff })).status, 401);
  assert.equal((await login({ body: { ...credentials, username: 'staff-a' } })).status, 401);
  assert.equal((await login({ body: { username: 'staff-a', password } })).status, 200);
});
