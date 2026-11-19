import test from 'node:test';
import assert from 'node:assert/strict';
import { ApiError, createPtApi } from './api.js';

test('client gửi credential ở header và giữ đúng dữ liệu trả về', async () => {
  const calls = [];
  const api = createPtApi({ baseUrl: '/api/pt/', token: 'credential-local-test', fetchImpl: async (...args) => {
    calls.push(args);
    return Response.json({ data: { MaLichHen: 42, TrangThai: 'DaDat' } }, { status: 201 });
  } });
  const body = { maDK: 9, maHLV: 3, maCN: 1, ngayTap: '2026-11-20', maCa: 2 };
  assert.deepEqual(await api.post('/lich-hen', body), { MaLichHen: 42, TrangThai: 'DaDat' });
  assert.equal(calls[0][0], '/api/pt/lich-hen');
  assert.equal(calls[0][1].headers.Authorization, 'Bearer credential-local-test');
  assert.deepEqual(JSON.parse(calls[0][1].body), body);
  assert.equal(calls[0][1].method, 'POST');
});

test('client giữ nguyên lỗi ca trùng và không tự gửi lại lệnh ghi', async () => {
  let calls = 0;
  const api = createPtApi({ fetchImpl: async () => {
    calls++;
    return Response.json({ error: { code: '56011', message: 'Ca tập đã có người đặt.' } }, { status: 409 });
  } });
  await assert.rejects(api.post('/lich-hen', {}), error => error instanceof ApiError && error.status === 409 && error.code === '56011' && error.message === 'Ca tập đã có người đặt.');
  assert.equal(calls, 1);
});

test('mất mạng khi ghi yêu cầu kiểm tra trạng thái trước khi gửi lại', async () => {
  let calls = 0;
  const api = createPtApi({ fetchImpl: async () => { calls++; throw new TypeError('network unavailable'); } });
  await assert.rejects(api.post('/buoi-tap/1/inbody', {}), error => error.code === 'NETWORK' && /kiểm tra kết quả trước khi gửi lại/.test(error.message));
  assert.equal(calls, 1);
});

test('client dùng PUT khi sửa lần đo, không làm rơi mã trên đường dẫn', async () => {
  let call;
  const api = createPtApi({ fetchImpl: async (url, options) => {
    call = { url, options };
    return Response.json({ data: { MaInBody: 15, BMI: 24.22, ThaoTac: 'CapNhat' } });
  } });
  await api.put('/buoi-tap/11/inbody/15', { maHV: 2, canNang: '70.00' });
  assert.equal(call.url, '/api/pt/buoi-tap/11/inbody/15');
  assert.equal(call.options.method, 'PUT');
});

test('hủy truy vấn cũ giữ AbortError để giao diện không báo lỗi giả', async () => {
  const cancelled = new DOMException('The operation was aborted', 'AbortError');
  const api = createPtApi({ fetchImpl: async () => { throw cancelled; } });
  await assert.rejects(api.get('/lich-day?ngayTap=2026-11-20'), error => error === cancelled);
});

test('phản hồi không phải JSON không làm lộ nội dung máy chủ', async () => {
  const api = createPtApi({ fetchImpl: async () => new Response('<html>private driver detail</html>', { status: 500 }) });
  await assert.rejects(api.get('/dang-ky'), error => error.code === 'INVALID_RESPONSE' && !error.message.includes('private driver detail'));
});
