import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createApiClient } from '../../../frontend/src/features/api-client.mjs';
test('Frontend sends token and adapts data envelope to existing pages', async () => {
  let captured;
  const client = createApiClient({ getToken: () => 'token', fetchImpl: async (...args) => { captured = args; return Response.json({ data: { DuocVao: true } }); } });
  assert.deepEqual(await client('/check-in', { method: 'POST', body: { MaQR: 'QR', MaThietBi: 1 } }), { success: true, data: { DuocVao: true } });
  assert.equal(captured[1].headers.Authorization, 'Bearer token');
  assert.deepEqual(JSON.parse(captured[1].body), { MaQR: 'QR', MaThietBi: 1 });
});
test('Frontend preserves business error code/message and rejects invalid response', async () => {
  const client = createApiClient({ fetchImpl: async () => Response.json({ error: { code: '58206', message: 'Đã đánh giá' } }, { status: 409 }) });
  await assert.rejects(client('/test'), e => e.code === '58206' && e.message === 'Đã đánh giá' && e.status === 409);
  for (const response of [new Response('<html>'), Response.json({}), Response.json(null)]) {
    await assert.rejects(createApiClient({ fetchImpl: async () => response })('/test'), e => e.code === 'INVALID_RESPONSE');
  }
});
test('Lost write response never retries and explains uncertain outcome', async () => {
  let count = 0;
  const client = createApiClient({ fetchImpl: async () => { count++; throw new TypeError('fetch failed'); } });
  await assert.rejects(client('/check-in', { method: 'POST', body: {} }), e => e.uncertain && e.code === 'NETWORK_ERROR');
  assert.equal(count, 1);
});
test('Read cancellation is distinguishable and timeout does not retry a write', async () => {
  const fetchImpl = (_url, { signal }) => new Promise((_resolve, reject) => signal.addEventListener('abort', () => reject(new DOMException('aborted', 'AbortError')), { once: true }));
  const client = createApiClient({ fetchImpl, timeoutMs: 5 });
  await assert.rejects(client('/write', { method: 'POST' }), e => e.uncertain);
  const controller = new AbortController();
  const pending = client('/read', { signal: controller.signal }); controller.abort();
  await assert.rejects(pending, e => e.cancelled);
});
