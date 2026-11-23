import assert from 'node:assert/strict';
import { after, before, beforeEach, test } from 'node:test';
import express from 'express';
import { createPtRouter } from '../src/modules/pt/router.mjs';
import { createSqlPtRepository } from '../src/modules/pt/repository.mjs';
import { toApiError } from '../src/modules/pt/errors.mjs';

let server, baseUrl;
let calls = [], sqlFailure = null;
const fixture = {
  getRegistrations: [{ MaDK: 5, MaHV: 11, SoBuoiConLai: 12, SoBuoiDaDat: 1, SoBuoiKhaDung: 11 }],
  getMemberBookings: [], getAvailableSlots: [], getTeachingSchedule: [], getInBody: [],
  book: { MaLichHen: 88, TrangThai: 'DaDat', SoBuoiConLai: 12 },
  cancel: { MaLichHen: 88, TrangThai: 'DaHuy' },
  complete: { MaBuoiTap: 93, SoBuoiConLai: 11, SoTienHoaHong: 8333 },
  saveInBody: { MaInBody: 94, BMI: 23.88 },
};
const repository = Object.fromEntries(Object.entries(fixture).map(([method, result]) => [method, async (...args) => {
  calls.push({ method, args });
  if (sqlFailure) throw sqlFailure;
  return result;
}]));

before(async () => {
  const app = express();
  app.use(express.json({ limit: '16kb' }));
  app.use('/api/pt', createPtRouter({
    repository,
    authenticate(req, _res, next) {
      if (req.headers.authorization === 'Bearer hv') req.principal = { role: 'HoiVien', maHV: 11 };
      if (req.headers.authorization === 'Bearer pt') req.principal = { role: 'PT', maHLV: 21 };
      next();
    },
  }));
  server = await new Promise((resolve) => {
    const listener = app.listen(0, '127.0.0.1', () => resolve(listener));
  });
  baseUrl = `http://127.0.0.1:${server.address().port}/api/pt`;
});
after(async () => { server.closeAllConnections(); await new Promise((resolve) => server.close(resolve)); });
beforeEach(() => { calls = []; sqlFailure = null; });

async function api(path, { actor = 'hv', method = 'GET', body } = {}) {
  const response = await fetch(`${baseUrl}${path}`, {
    method, headers: { ...(actor ? { authorization: `Bearer ${actor}` } : {}), ...(body !== undefined ? { 'content-type': 'application/json' } : {}) },
    ...(body !== undefined ? { body: JSON.stringify(body) } : {}),
  });
  return { status: response.status, body: await response.json() };
}
const booking = { maDK: 5, maHLV: 21, maCN: 1, ngayTap: '2026-11-25', maCa: 3 };
const measure = { maHV: 11, ngayDo: '2026-11-25', chieuCao: '170.00', canNang: '69', tyLeMoPBF: '20.25', khoiLuongCoSMM: '30.01' };

test('Không xác thực: từ chối mọi nhóm thao tác trước khi gọi SQL', async () => {
  for (const [path, method, body] of [
    ['/session', 'GET'], ['/dang-ky', 'GET'], ['/lich-day?ngayTap=2026-11-25', 'GET'],
    ['/lich-hen', 'POST', booking], ['/lich-hen/88/huy', 'POST', {}],
    ['/lich-hen/88/hoan-thanh', 'POST', {}], ['/buoi-tap/93/inbody', 'POST', measure],
  ]) assert.equal((await api(path, { actor: null, method, body })).status, 401);
  assert.equal(calls.length, 0);
});

test('Vai trò sai không được truy cập API hoặc gọi SQL', async () => {
  assert.equal((await api('/dang-ky', { actor: 'pt' })).status, 403);
  assert.equal((await api('/lich-hen', { actor: 'pt', method: 'POST', body: booking })).status, 403);
  assert.equal((await api('/lich-hen/88/huy', { actor: 'pt', method: 'POST', body: {} })).status, 403);
  assert.equal((await api('/lich-day?ngayTap=2026-11-25')).status, 403);
  assert.equal((await api('/lich-hen/88/hoan-thanh', { method: 'POST', body: {} })).status, 403);
  assert.equal((await api('/buoi-tap/93/inbody', { method: 'POST', body: measure })).status, 403);
  assert.equal(calls.length, 0);
});

test('Session chỉ trả danh tính đã xác thực từ server', async () => {
  assert.deepEqual(await api('/session'), { status: 200, body: { data: { role: 'HoiVien', maHV: 11 } } });
  assert.deepEqual(await api('/session', { actor: 'pt' }), { status: 200, body: { data: { role: 'PT', maHLV: 21 } } });
  assert.equal((await api('/session?role=PT')).status, 400);
});

test('Đặt lịch lấy MaHV từ session; không trừ buổi tại API', async () => {
  const response = await api('/lich-hen', { method: 'POST', body: booking });
  assert.equal(response.status, 201);
  assert.equal(response.body.data.SoBuoiConLai, 12);
  assert.deepEqual(calls, [{ method: 'book', args: [11, booking] }]);
});

test('Từ chối giả mạo mã chủ thể bằng body hoặc query', async () => {
  assert.equal((await api('/lich-hen', { method: 'POST', body: { ...booking, maHV: 12 } })).status, 400);
  assert.equal((await api('/dang-ky?maHV=12')).status, 400);
  assert.equal((await api('/lich-day?ngayTap=2026-11-25&maHLV=99', { actor: 'pt' })).status, 400);
  assert.equal((await api('/lich-hen/88/hoan-thanh', { actor: 'pt', method: 'POST', body: { maHLV: 99 } })).status, 400);
  assert.equal(calls.length, 0);
});

test('ID phải nguyên dương trong INT; chặn coercion và chuỗi SQL', async () => {
  for (const id of ['5', 0, -1, 1.5, 2147483648, null, true, '1;DROP TABLE HOI_VIEN']) {
    assert.equal((await api('/lich-hen', { method: 'POST', body: { ...booking, maDK: id } })).status, 400);
  }
  for (const id of ['0', '-1', '1.5', '1e2', '2147483648', 'x']) {
    assert.equal((await api(`/lich-hen/${id}/huy`, { method: 'POST', body: {} })).status, 400);
  }
  assert.equal(calls.length, 0);
});

test('Ngày không hợp lệ và khoảng truy vấn quá dài bị chặn trước SQL', async () => {
  for (const date of ['2026-02-29', '2026-11-31', '2026-1-05', '2026-11-25T00:00:00Z', '0000-01-01', 20261125]) {
    assert.equal((await api('/lich-hen', { method: 'POST', body: { ...booking, ngayTap: date } })).status, 400);
  }
  assert.equal((await api('/lich-hen?tuNgay=2026-11-25&denNgay=2026-11-24')).status, 400);
  assert.equal((await api('/lich-hen?tuNgay=2026-01-01&denNgay=2026-12-31')).status, 400);
  assert.equal((await api('/lich-hen?tuNgay=2026-11-25&denNgay=2026-11-25&denNgay=2026-11-26')).status, 400);
  assert.equal(calls.length, 0);
});

test('Ngày nhuận hợp lệ và các truy vấn scoped giữ đúng mã chủ thể', async () => {
  assert.equal((await api('/lich-hen?tuNgay=2028-02-29&denNgay=2028-02-29')).status, 200);
  assert.equal((await api('/ca-trong?maDK=5&ngayTap=2026-11-25')).status, 200);
  assert.equal((await api('/lich-day?ngayTap=2026-11-25', { actor: 'pt' })).status, 200);
  assert.deepEqual(calls, [
    { method: 'getMemberBookings', args: [11, { tuNgay: '2028-02-29', denNgay: '2028-02-29' }] },
    { method: 'getAvailableSlots', args: [11, { maDK: 5, ngayTap: '2026-11-25' }] },
    { method: 'getTeachingSchedule', args: [21, '2026-11-25'] },
  ]);
});

test('Ca đã được đặt trả 409 và mã SQL để UI tải lại ca trống', async () => {
  sqlFailure = { number: 56011, message: 'sensitive SQL details' };
  const response = await api('/lich-hen', { method: 'POST', body: booking });
  assert.equal(response.status, 409);
  assert.equal(response.body.error.code, '56011');
  assert.match(response.body.error.message, /PT đã có người đặt/);
  assert.equal(calls.length, 1);
});

test('Hủy/hoàn thành sai chủ trả403; trạng thái đã hoàn thành trả409', async () => {
  sqlFailure = { number: 56102 };
  assert.equal((await api('/lich-hen/88/huy', { method: 'POST', body: {} })).status, 403);
  sqlFailure = { number: 58003 };
  assert.equal((await api('/lich-hen/88/hoan-thanh', { actor: 'pt', method: 'POST', body: {} })).status, 403);
  sqlFailure = { number: 58004 };
  assert.equal((await api('/lich-hen/88/hoan-thanh', { actor: 'pt', method: 'POST', body: {} })).status, 409);
});

test('Hoàn thành chỉ gọi SP một lần, trả số buổi và hoa hồng SQL', async () => {
  const response = await api('/lich-hen/88/hoan-thanh', { actor: 'pt', method: 'POST', body: { noiDungTap: 'Tập vai', ghiChuTienDo: 'Đúng kỹ thuật' } });
  assert.deepEqual(response.body.data, fixture.complete);
  assert.deepEqual(calls, [{ method: 'complete', args: [21, { maLichHen: 88, noiDungTap: 'Tập vai', ghiChuTienDo: 'Đúng kỹ thuật' }] }]);
});

test('Không cắt chuỗi trước khi vào SQL', async () => {
  assert.equal((await api('/lich-hen/88/hoan-thanh', { actor: 'pt', method: 'POST', body: { noiDungTap: 'x'.repeat(501) } })).status, 400);
  assert.equal((await api('/buoi-tap/93/inbody', { actor: 'pt', method: 'POST', body: { ...measure, ghiChu: 'x'.repeat(256) } })).status, 400);
  assert.equal(calls.length, 0);
});

test('InBody chặn dữ liệu vượt miền hoặc phải làm tròn trước DECIMAL(5,2)', async () => {
  for (const value of [0, -1, 1000, 170.001, '170.001', '1e2', ' 170 ', '170,5', true, null, 'NaN']) {
    assert.equal((await api('/buoi-tap/93/inbody', { actor: 'pt', method: 'POST', body: { ...measure, chieuCao: value } })).status, 400, String(value));
  }
  assert.equal((await api('/buoi-tap/93/inbody', { actor: 'pt', method: 'POST', body: { ...measure, BMI: 24 } })).status, 400);
  assert.equal((await api('/buoi-tap/93/inbody', { actor: 'pt', method: 'POST', body: { ...measure, maInBody: 94 } })).status, 400);
  assert.equal(calls.length, 0);
});

test('InBody thêm và sửa giữ mã lần đo rõ ràng; BMI dùng kết quả SQL', async () => {
  const created = await api('/buoi-tap/93/inbody', { actor: 'pt', method: 'POST', body: measure });
  const updated = await api('/buoi-tap/93/inbody/94', { actor: 'pt', method: 'PUT', body: { ...measure, canNang: 68.5 } });
  assert.equal(created.status, 201); assert.equal(updated.status, 200);
  assert.equal(created.body.data.BMI, 23.88);
  assert.equal(calls[0].args[0], 21);
  assert.equal(calls[0].args[1].maInBody, null);
  assert.equal(calls[1].args[1].maInBody, 94);
  assert.equal(calls[1].args[1].maBuoiTap, 93);
  assert.equal(calls[1].args[1].canNang, 68.5);
  assert.equal(calls.some((call) => call.method === 'complete'), false);
});

test('Lỗi InBody sai PT/HV/liên kết ánh xạ403', async () => {
  for (const number of [58105, 58106, 58109]) {
    sqlFailure = { number };
    assert.equal((await api('/buoi-tap/93/inbody', { actor: 'pt', method: 'POST', body: measure })).status, 403);
  }
});

test('Lỗi SQL bất ngờ không lộ server/câu lệnh; timeout không tự gửi lại', async () => {
  sqlFailure = new Error('SELECT * FROM secret; password=abc');
  const internal = await api('/lich-hen', { method: 'POST', body: booking });
  assert.equal(internal.status, 500);
  assert.equal(internal.body.error.code, 'INTERNAL_ERROR');
  assert.doesNotMatch(JSON.stringify(internal.body), /secret|password|abc/);
  sqlFailure = { code: 'ETIMEOUT' };
  const timeout = await api('/lich-hen', { method: 'POST', body: booking });
  assert.equal(timeout.status, 503);
  assert.match(timeout.body.error.message, /tải lại dữ liệu/);
  assert.equal(calls.length, 2);
});

test('Đọc số lỗi driver lồng nhưng không chuyển thông báo raw ra client', () => {
  const mapped = toApiError({ originalError: { info: { number: 56013, message: 'raw private' } } });
  assert.equal(mapped.status, 409);
  assert.equal(mapped.code, '56013');
  assert.doesNotMatch(mapped.message, /private/);
});

test('Repository bind MaInBody input/output và dùng đúng DECIMAL trước gọi SP', async () => {
  const bound = [], invoked = [];
  const request = {
    input(...args) { bound.push(['input', ...args]); return this; },
    output(...args) { bound.push(['output', ...args]); return this; },
    async execute(name) { invoked.push(name); return { recordset: [{ MaInBody: 94, NgayDo: new Date('2026-11-25T00:00:00Z'), BMI: 23.88 }] }; },
  };
  const driver = { Int: 'Int', Date: 'Date', NVarChar: (size) => `NVARCHAR(${size})`, Decimal: (precision, scale) => `DECIMAL(${precision},${scale})` };
  const repo = createSqlPtRepository({ request: () => request }, driver);
  const response = await repo.saveInBody(21, { maHV: 11, maBuoiTap: 93, maInBody: 94, ngayDo: '2026-11-25', chieuCao: 170, canNang: 69, tyLeMoPBF: 20, khoiLuongCoSMM: 30, ghiChu: null });
  assert.deepEqual(invoked, ['dbo.sp_LuuInBody']);
  assert.ok(bound.some((p) => p[0] === 'output' && p[1] === 'MaInBody' && p[3] === 94));
  assert.ok(bound.some((p) => p[1] === 'ChieuCao' && p[2] === 'DECIMAL(5,2)'));
  assert.ok(bound.some((p) => p[1] === 'MaHLV' && p[3] === 21));
  assert.equal(response.NgayDo, '2026-11-25');
});
