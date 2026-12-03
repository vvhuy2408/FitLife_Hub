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
  getNextTeachingDay: { NgayTap: '2026-12-10' },
  getMemberBookings: [], getAvailableSlots: [], getTeachingSchedule: [], getInBody: [],
  book: { MaLichHen: 88, TrangThai: 'DaDat', SoBuoiConLai: 12 },
  cancel: { MaLichHen: 88, TrangThai: 'DaHuy' },
  complete: { MaBuoiTap: 93, SoBuoiConLai: 11, SoTienHoaHong: 8333 },
  saveInBody: { MaInBody: 94, BMI: 23.88 },
  getProfiles: [{ MaHLV: 21, HoTen: 'PT A', HangHLV: 'Senior', TrangThai: 'DangLamViec', MaCN: 1 }],
  updateProgress: { MaBuoiTap: 93, MaLichHen: 88, NoiDungTap: 'Bổ sung', GhiChuTienDo: 'Tiến bộ' },
  getPerformance: { tongHop: { MaHLV: 21, DiemTrungBinhThang: null, DiemKPI90Ngay: null, TongHoaHongThang: 8333 }, theoChiNhanh: [] },
  getBranchPerformance: [{ MaHLV: 21, MaCNBaoCao: 1, DiemTrungBinhThang: null }],
  getStudents: [{ MaDK: 5, MaHV: 11, SoBuoiKhaDung: 11, NoiDungTapGanNhat: 'Bổ sung' }],
  getGoals: { mucTieu: [], inBodyGanNhat: null },
  saveGoal: { MaMucTieu: 4, MaHV: 11, LoaiMucTieu: 'Giữ dáng', TrangThai: 'DangThucHien' },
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
      if (req.headers.authorization === 'Bearer ql') req.principal = { role: 'QuanLy', maNV: 31, maCN: 1 };
      if (req.headers.authorization === 'Bearer gd') req.principal = { role: 'GiamDoc', maNV: 41 };
      if (req.headers.authorization === 'Bearer bad-pt') req.principal = { role: 'PT', maHLV: '21' };
      if (req.headers.authorization === 'Bearer bad-ql') req.principal = { role: 'QuanLy', maNV: 31 };
      if (req.headers.authorization === 'Bearer bad-gd') req.principal = { role: 'GiamDoc' };
      if (req.headers.authorization === 'Bearer bad-branch') req.principal = { role: 'QuanLy', maNV: 31, maCN: 2147483648 };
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

const goal = { loaiMucTieu: 'Giữ dáng', canNangMucTieu: 65.5, hanHoanThanh: '2026-12-31', trangThai: 'DangThucHien' };

test('Các API PT bổ sung đều yêu cầu xác thực; principal thiếu/sai kiểu bị chặn trước SQL', async () => {
  for (const [path, method, body] of [
    ['/ho-so?maCN=1&ngayTap=2026-11-30', 'GET'], ['/hieu-suat?nam=2026&thang=11', 'GET'],
    ['/hoc-vien', 'GET'], ['/hieu-suat-chi-nhanh?maCN=1&nam=2026&thang=11', 'GET'],
    ['/muc-tieu', 'GET'], ['/muc-tieu', 'POST', goal], ['/muc-tieu/4', 'PUT', goal],
    ['/buoi-tap/93/tien-do', 'PUT', { noiDungTap: 'Bổ sung', ghiChuTienDo: 'Tiến bộ' }],
  ]) assert.equal((await api(path, { actor: null, method, body })).status, 401, path);
  for (const actor of ['bad-pt', 'bad-ql', 'bad-gd', 'bad-branch'])
    assert.equal((await api('/session', { actor })).status, 401, actor);
  assert.equal(calls.length, 0);
});

test('Quản lý và giám đốc chỉ vào chức năng được cấp, không dùng API PT/hội viên', async () => {
  assert.deepEqual((await api('/session', { actor: 'ql' })).body.data, { role: 'QuanLy', maNV: 31, maCN: 1 });
  assert.deepEqual((await api('/session', { actor: 'gd' })).body.data, { role: 'GiamDoc', maNV: 41, maCN: null });
  for (const actor of ['ql', 'gd']) {
    assert.equal((await api('/hieu-suat?nam=2026&thang=11', { actor })).status, 403);
    assert.equal((await api('/hoc-vien', { actor })).status, 403);
    assert.equal((await api('/muc-tieu', { actor })).status, 403);
    assert.equal((await api('/buoi-tap/93/tien-do', { actor, method: 'PUT', body: {} })).status, 403);
  }
  for (const actor of ['hv', 'pt'])
    assert.equal((await api('/hieu-suat-chi-nhanh?maCN=1&nam=2026&thang=11', { actor })).status, 403);
  assert.equal((await api('/muc-tieu', { actor: 'pt' })).status, 403);
  assert.equal((await api('/ho-so?maCN=1&ngayTap=2026-11-30', { actor: 'pt' })).status, 403);
  assert.equal(calls.length, 0);
});

test('Hồ sơ công khai lọc chi nhánh/ngày, không nhận actor từ client', async () => {
  const result = await api('/ho-so?maCN=2&ngayTap=2028-02-29');
  assert.equal(result.status, 200); assert.deepEqual(result.body.data, fixture.getProfiles);
  assert.deepEqual(calls, [{ method: 'getProfiles', args: [{ maCN: 2, ngayTap: '2028-02-29' }] }]);
  for (const query of ['maCN=2&ngayTap=2026-02-29', 'maCN=0&ngayTap=2026-11-30', 'maCN=1&maCN=2&ngayTap=2026-11-30', 'maCN=2&ngayTap=2026-11-30&maHV=99'])
    assert.equal((await api(`/ho-so?${query}`)).status, 400);
  assert.equal(calls.length, 1);
});

test('Sửa tiến độ sau hoàn thành dùng PT từ session và giữ riêng đường hoàn thành', async () => {
  const result = await api('/buoi-tap/93/tien-do', { actor: 'pt', method: 'PUT', body: { noiDungTap: 'Bổ sung', ghiChuTienDo: 'Tiến bộ' } });
  assert.deepEqual(result.body.data, fixture.updateProgress);
  assert.deepEqual(calls, [{ method: 'updateProgress', args: [21, { maBuoiTap: 93, noiDungTap: 'Bổ sung', ghiChuTienDo: 'Tiến bộ' }] }]);
  for (const body of [{ maHLV: 99 }, { maHV: 99 }, { maBuoiTap: 99 }, { noiDungTap: 'x'.repeat(501) }, { ghiChuTienDo: 1 }])
    assert.equal((await api('/buoi-tap/93/tien-do', { actor: 'pt', method: 'PUT', body })).status, 400);
  assert.equal((await api('/buoi-tap/0/tien-do', { actor: 'pt', method: 'PUT', body: {} })).status, 400);
  assert.equal(calls.length, 1);
});

test('CN08/09 lấy mã người xem từ session và kiểm phạm vi quản lý trước SQL', async () => {
  const personal = await api('/hieu-suat?nam=2026&thang=11&ngayBaoCao=2026-11-30', { actor: 'pt' });
  assert.deepEqual(personal.body.data, fixture.getPerformance);
  assert.equal((await api('/hieu-suat-chi-nhanh?maCN=1&nam=2026&thang=11', { actor: 'ql' })).status, 200);
  assert.equal((await api('/hieu-suat-chi-nhanh?maCN=2&nam=2026&thang=11', { actor: 'ql' })).status, 403);
  assert.equal((await api('/hieu-suat-chi-nhanh?maCN=2&nam=2026&thang=11', { actor: 'gd' })).status, 200);
  assert.deepEqual(calls, [
    { method: 'getPerformance', args: [21, { nam: 2026, thang: 11, ngayBaoCao: '2026-11-30' }] },
    { method: 'getBranchPerformance', args: [31, { maCN: 1, nam: 2026, thang: 11, ngayBaoCao: null }] },
    { method: 'getBranchPerformance', args: [41, { maCN: 2, nam: 2026, thang: 11, ngayBaoCao: null }] },
  ]);
});

test('Báo cáo và học viên chặn năm/tháng/ngày giả hoặc mã PT/người xem tự gửi', async () => {
  for (const query of ['nam=2026&thang=0', 'nam=2026&thang=13', 'nam=0&thang=11', 'nam=10000&thang=11', 'nam=2026.5&thang=11', 'nam=2026&thang=11&thang=12', 'nam=2026&thang=11&ngayBaoCao=0001-03-30', 'nam=2026&thang=11&ngayBaoCao=2026-02-29', 'nam=2026&thang=11&maHLV=99'])
    assert.equal((await api(`/hieu-suat?${query}`, { actor: 'pt' })).status, 400, query);
  assert.equal((await api('/hieu-suat-chi-nhanh?maCN=1&nam=2026&thang=11&maNguoiXem=41', { actor: 'ql' })).status, 400);
  assert.equal((await api('/hoc-vien?maHLV=99', { actor: 'pt' })).status, 400);
  assert.equal((await api('/hoc-vien?ngayXem=2026-02-29', { actor: 'pt' })).status, 400);
  assert.equal(calls.length, 0);
  assert.equal((await api('/hoc-vien?ngayXem=2026-11-30', { actor: 'pt' })).status, 200);
  assert.deepEqual(calls, [{ method: 'getStudents', args: [21, '2026-11-30'] }]);
});

test('CN20 tạo/sửa/xem mục tiêu dùng chủ thể server, giữ null tùy chọn và mã OUTPUT', async () => {
  assert.deepEqual((await api('/muc-tieu')).body.data, fixture.getGoals);
  assert.equal((await api('/muc-tieu', { method: 'POST', body: { loaiMucTieu: 'Giảm mỡ' } })).status, 201);
  assert.equal((await api('/muc-tieu/4', { method: 'PUT', body: { loaiMucTieu: 'Giữ dáng', canNangMucTieu: null, hanHoanThanh: null, trangThai: 'Huy' } })).status, 200);
  assert.deepEqual(calls, [
    { method: 'getGoals', args: [11] },
    { method: 'saveGoal', args: [11, { maMucTieu: null, loaiMucTieu: 'Giảm mỡ', canNangMucTieu: null, hanHoanThanh: null, trangThai: 'DangThucHien' }] },
    { method: 'saveGoal', args: [11, { maMucTieu: 4, loaiMucTieu: 'Giữ dáng', canNangMucTieu: null, hanHoanThanh: null, trangThai: 'Huy' }] },
  ]);
});

test('CN20 không cho tạo đã đạt/hủy, giả owner, làm tròn ngầm hoặc đổi trạng thái ngoài miền', async () => {
  for (const body of [{ ...goal, trangThai: 'DatDuoc' }, { ...goal, trangThai: 'Huy' }, { ...goal, trangThai: null }, { ...goal, maHV: 99 }, { ...goal, maMucTieu: 4 }, { ...goal, loaiMucTieu: 'Khác' }, { ...goal, canNangMucTieu: '65' }, { ...goal, canNangMucTieu: 65.555 }, { ...goal, canNangMucTieu: 0 }, { ...goal, canNangMucTieu: 1000 }, { ...goal, hanHoanThanh: '2026-02-29' }])
    assert.equal((await api('/muc-tieu', { method: 'POST', body })).status, 400, JSON.stringify(body));
  assert.equal((await api('/muc-tieu?maHV=99')).status, 400);
  assert.equal((await api('/muc-tieu/4', { method: 'PUT', body: { loaiMucTieu: 'Tăng cơ' } })).status, 400);
  assert.equal((await api('/muc-tieu/2147483648', { method: 'PUT', body: goal })).status, 400);
  assert.equal(calls.length, 0);
});

test('SQL sai chủ/sai phạm vi hoặc mục tiêu không tồn tại trả lỗi an toàn, không lộ dữ liệu', async () => {
  for (const [number, status, path, actor, method, body] of [
    [58031, 404, '/buoi-tap/93/tien-do', 'pt', 'PUT', {}], [58033, 403, '/buoi-tap/93/tien-do', 'pt', 'PUT', {}],
    [58034, 409, '/buoi-tap/93/tien-do', 'pt', 'PUT', {}],
    [58304, 403, '/hieu-suat-chi-nhanh?maCN=1&nam=2026&thang=11', 'ql', 'GET'],
    [58403, 404, '/muc-tieu/4', 'hv', 'PUT', goal], [58400, 400, '/muc-tieu', 'hv', 'POST', goal],
  ]) {
    sqlFailure = { number, message: 'private SQL password=secret' };
    const result = await api(path, { actor, method, body });
    assert.equal(result.status, status); assert.equal(result.body.error.code, String(number));
    assert.doesNotMatch(JSON.stringify(result.body), /private|password|secret/);
  }
});

function sqlFixture(responses) {
  const invoked = [];
  const driver = { Int: 'Int', Date: 'Date', MAX: 'MAX', NVarChar: n => `NVARCHAR(${n})`, Decimal: (p, s) => `DECIMAL(${p},${s})` };
  const pool = { request() {
    const bindings = [];
    return {
      input(...args) { bindings.push(['input', ...args]); return this; },
      output(...args) { bindings.push(['output', ...args]); return this; },
      async execute(name) { invoked.push({ type: 'execute', name, bindings }); assert.ok(responses.length, 'Unexpected execute'); return responses.shift(); },
      async query(text) { invoked.push({ type: 'query', text, bindings }); assert.ok(responses.length, 'Unexpected query'); return responses.shift(); },
    };
  } };
  return { repository: createSqlPtRepository(pool, driver), invoked };
}

test('Repository CN09 giữ hai resultsets, NULL đánh giá và ngày báo cáo; không tự tính lại hoa hồng', async () => {
  const { repository: repo, invoked } = sqlFixture([{ recordsets: [
    [{ MaHLV: 21, DiemTrungBinhThang: null, DiemKPI90Ngay: 4.5, TongHoaHongThang: 8333, SoBuoiHoanThanhThang: 1n,
      DauThang: new Date('2026-11-01T00:00:00Z'), CuoiThang: new Date('2026-11-30T00:00:00Z'), DauKPI: new Date('2026-09-02T00:00:00Z'), NgayBaoCao: new Date('2026-11-30T00:00:00Z') }],
    [{ MaCN: 1, TongHoaHong: 8333 }],
  ] }]);
  const result = await repo.getPerformance(21, { nam: 2026, thang: 11, ngayBaoCao: '2026-11-30' });
  assert.equal(result.tongHop.DiemTrungBinhThang, null); assert.equal(result.tongHop.DiemKPI90Ngay, 4.5);
  assert.equal(result.tongHop.SoBuoiHoanThanhThang, '1'); assert.equal(result.tongHop.DauKPI, '2026-09-02');
  assert.equal(result.tongHop.CuoiThang, '2026-11-30'); assert.deepEqual(result.theoChiNhanh, [{ MaCN: 1, TongHoaHong: 8333 }]);
  assert.equal(invoked[0].name, 'dbo.sp_XemHieuSuatCaNhanPT');
  assert.ok(invoked[0].bindings.some(b => b[1] === 'MaHLV' && b[3] === 21));
  assert.ok(invoked[0].bindings.some(b => b[1] === 'NgayBaoCao' && b[3].toISOString() === '2026-11-30T00:00:00.000Z'));
});

test('Repository CN08/profile/tiến độ gọi đúng SP với actor trusted và tham số có kiểu', async () => {
  const { repository: repo, invoked } = sqlFixture([{ recordset: fixture.getBranchPerformance }, { recordset: fixture.getProfiles }, { recordset: [fixture.updateProgress] }]);
  await repo.getBranchPerformance(31, { maCN: 1, nam: 2026, thang: 11, ngayBaoCao: null });
  await repo.getProfiles({ maCN: 2, ngayTap: '2026-11-30' });
  const result = await repo.updateProgress(21, { maBuoiTap: 93, noiDungTap: 'Bổ sung', ghiChuTienDo: null });
  assert.deepEqual(invoked.map(c => c.name), ['dbo.sp_XemHieuSuatPTChiNhanh', 'dbo.sp_TraCuuHoSoPT', 'dbo.sp_CapNhatTienDoBuoiPT']);
  assert.ok(invoked[0].bindings.some(b => b[1] === 'MaNguoiXem' && b[3] === 31));
  assert.ok(invoked[0].bindings.some(b => b[1] === 'NgayBaoCao' && b[3] === null));
  assert.ok(invoked[2].bindings.some(b => b[1] === 'MaHLV' && b[3] === 21));
  assert.ok(invoked[2].bindings.some(b => b[1] === 'NoiDungTap' && b[2] === 'NVARCHAR(500)'));
  assert.deepEqual(result, fixture.updateProgress); assert.equal(invoked.length, 3);
});

test('Repository CN10 chỉ bổ sung tiến độ đúng tập đăng ký do SP trả và PT đang xem', async () => {
  const { repository: repo, invoked } = sqlFixture([
    { recordset: [{ MaDK: 5, MaHV: 11 }, { MaDK: 7, MaHV: 12 }] },
    { recordset: [{ MaDK: 5, MaBuoiTapGanNhat: 93, NgayTapGanNhat: new Date('2026-11-30T00:00:00Z'), NoiDungTapGanNhat: 'Vai', GhiChuTienDoGanNhat: 'Tốt' }, { MaDK: 99, NoiDungTapGanNhat: 'Không được gắn' }] },
  ]);
  const result = await repo.getStudents(21, null);
  assert.equal(result.length, 2); assert.equal(result[0].NgayTapGanNhat, '2026-11-30');
  assert.equal(result[0].MaBuoiTapGanNhat, 93); assert.equal(result[1].MaBuoiTapGanNhat, null);
  assert.equal(result.some(row => row.MaDK === 99), false);
  assert.equal(invoked[0].name, 'dbo.sp_XemHocVienPT');
  assert.ok(invoked[1].bindings.some(b => b[1] === 'MaHLV' && b[3] === 21));
  assert.ok(invoked[1].bindings.some(b => b[1] === 'DangKy' && b[3] === '[5,7]'));
  assert.match(invoked[1].text, /l\.MaDK=scope\.MaDK AND l\.MaHLV=@MaHLV/);
  assert.match(invoked[1].text, /TrangThai=N'HoanThanh'/);
  assert.match(invoked[1].text, /ORDER BY l\.NgayTap DESC/);
  const empty = sqlFixture([{ recordset: [] }]); assert.deepEqual(await empty.repository.getStudents(21, null), []); assert.equal(empty.invoked.length, 1);
});

test('Repository CN20 bind chủ thể/mã mục tiêu input-output, nullable optional và resultset InBody', async () => {
  const { repository: repo, invoked } = sqlFixture([
    { recordsets: [[{ MaMucTieu: 4, HanHoanThanh: new Date('2026-12-31T00:00:00Z') }], []] },
    { recordset: [{ ...fixture.saveGoal, HanHoanThanh: null }] },
    { recordsets: [[], [{ MaInBody: 94, NgayDo: new Date('2026-11-30T00:00:00Z'), BMI: 23.88 }]] },
  ]);
  const goals = await repo.getGoals(11);
  assert.equal(goals.mucTieu[0].HanHoanThanh, '2026-12-31'); assert.equal(goals.inBodyGanNhat, null);
  await repo.saveGoal(11, { maMucTieu: 4, loaiMucTieu: 'Giữ dáng', canNangMucTieu: null, hanHoanThanh: null, trangThai: 'Huy' });
  assert.equal(invoked[1].name, 'dbo.sp_LuuMucTieuTapLuyen');
  assert.ok(invoked[1].bindings.some(b => b[0] === 'output' && b[1] === 'MaMucTieu' && b[3] === 4));
  assert.ok(invoked[1].bindings.some(b => b[1] === 'MaHV' && b[3] === 11));
  assert.ok(invoked[1].bindings.some(b => b[1] === 'CanNangMucTieu' && b[2] === 'DECIMAL(5,2)' && b[3] === null));
  assert.ok(invoked[1].bindings.some(b => b[1] === 'HanHoanThanh' && b[3] === null));
  assert.equal((await repo.getGoals(11)).inBodyGanNhat.NgayDo, '2026-11-30');
});


test('Nearest teaching day uses the signed-in PT and rejects forged identities or invalid dates', async () => {
  const result = await api('/lich-day-gan-nhat?tuNgay=2026-12-03', { actor: 'pt' });
  assert.equal(result.status, 200); assert.equal(result.body.data.NgayTap, '2026-12-10');
  assert.deepEqual(calls.at(-1), { method: 'getNextTeachingDay', args: [21, '2026-12-03'] });
  const before = calls.length;
  assert.equal((await api('/lich-day-gan-nhat?tuNgay=2026-12-03&maHLV=99', { actor: 'pt' })).status, 400);
  assert.equal((await api('/lich-day-gan-nhat?tuNgay=2026-02-30', { actor: 'pt' })).status, 400);
  assert.equal((await api('/lich-day-gan-nhat?tuNgay=2026-12-03', { actor: 'hv' })).status, 403);
  assert.equal(calls.length, before);
});
