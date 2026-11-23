import test from 'node:test';
import assert from 'node:assert/strict';
import { randomBytes } from 'node:crypto';
import { createServer } from 'node:http';
import { createApp } from '../src/app.mjs';
import { hashToken, validateIdentities } from '../src/middleware/auth.mjs';

const token = randomBytes(32).toString('base64url');
const identities = [{ tokenHash: hashToken(token), role: 'HoiVien', maHV: 42 }];

async function fixture(t) {
  const calls = [];
  const repository = { getRegistrations: async id => { calls.push(id); return [{ MaHV: id }]; } };
  const server = createServer(createApp({ repository, identities }));
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(async () => {
    server.closeAllConnections();
    await new Promise(resolve => server.close(resolve));
  });
  return { url: `http://127.0.0.1:${server.address().port}/api/pt`, calls };
}

test('Token demo chỉ ánh xạ danh tính do server cấu hình; bỏ qua header giả vai trò', async t => {
  const { url, calls } = await fixture(t);
  const response = await fetch(url + '/dang-ky', { headers: {
    authorization: `Bearer ${token}`, 'x-ma-hv': '999', 'x-role': 'PT'
  } });
  assert.equal(response.status, 200);
  assert.deepEqual(calls, [42]);
  assert.deepEqual(await response.json(), { data: [{ MaHV: 42 }] });
  assert.equal(response.headers.get('cache-control'), 'no-store');
});

test('Không credential, token sai hoặc token nằm ở URL đều không gọi SQL', async t => {
  const { url, calls } = await fixture(t);
  for (const headers of [{}, { authorization: 'Bearer ' + randomBytes(32).toString('base64url') }, { authorization: 'Bearer short' }]) {
    const response = await fetch(url + '/dang-ky', { headers });
    assert.equal(response.status, 401);
    assert.equal((await response.json()).error.code, 'UNAUTHENTICATED');
  }
  const response = await fetch(url + '/dang-ky?token=' + token);
  assert.equal(response.status, 401);
  assert.deepEqual(calls, []);
});

test('Session chỉ trả vai trò và mã chủ thể, không trả hash token', async t => {
  const { url } = await fixture(t);
  const response = await fetch(url + '/session', { headers: { authorization: `Bearer ${token}` } });
  assert.deepEqual(await response.json(), { data: { role: 'HoiVien', maHV: 42 } });
});

test('Cấu hình trùng credential hoặc mã chủ thể sai bị từ chối lúc khởi tạo', () => {
  for (const invalid of [[], [identities[0], identities[0]], [{ ...identities[0], role: 'Admin' }], [{ ...identities[0], maHV: -1 }]]) {
    assert.throws(() => validateIdentities(invalid));
  }
});

test('JSON lỗi và body quá lớn trả lỗi an toàn, không gọi repository', async t => {
  const { url, calls } = await fixture(t);
  for (const [body, status, code] of [['{"bad":', 400, 'INVALID_JSON'], [JSON.stringify({ value: 'x'.repeat(20000) }), 413, 'PAYLOAD_TOO_LARGE']]) {
    const response = await fetch(url + '/lich-hen', { method: 'POST', headers: {
      authorization: `Bearer ${token}`, 'content-type': 'application/json'
    }, body });
    assert.equal(response.status, status);
    assert.equal((await response.json()).error.code, code);
  }
  assert.deepEqual(calls, []);
});
