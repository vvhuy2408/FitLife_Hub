import test from 'node:test';
import assert from 'node:assert/strict';
import { createHash, randomBytes } from 'node:crypto';
import { createServer } from 'node:http';

// Runner PowerShell cung cấp duy nhất fixture của CSDL GUID do lượt đó tạo.
// npm test thông thường bỏ qua bộ này; chạy scripts/test-task8-pt.ps1 để thử SQL thật.
test('Task8 Vỹ: HTTP nối thủ tục PT thật; phiên bản SQL được runner ghi trong log', {
  skip: !process.env.PT_TEST_FIXTURE,
  timeout: 120_000,
}, async (t) => {
  const f = JSON.parse(process.env.PT_TEST_FIXTURE);
  assert.match(process.env.MSSQL_DATABASE ?? '', /^FitLife_Task8_PT_Test_[a-f0-9]{32}$/);
  for (const key of ['maHV', 'maHV2', 'maHLV', 'maHLV2', 'maDK', 'maDK2', 'maCN', 'maCa', 'maCa2']) {
    assert.ok(Number.isSafeInteger(f[key]) && f[key] > 0, `Fixture ${key} hợp lệ`);
  }
  const { connectDatabase } = await import('../src/db/database.mjs');
  const { createSqlPtRepository } = await import('../src/modules/pt/repository.mjs');
  const { createApp } = await import('../src/app.mjs');
  const { pool, sql } = await connectDatabase();
  let server;
  t.after(async () => {
    try {
      if (server?.listening) {
        const closed = new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        server.closeAllConnections();
        await closed;
      }
    } finally { await pool.close(); }
  });
  const tokens = Object.fromEntries(['memberA', 'memberB', 'ptA', 'ptB'].map((name) => [name, randomBytes(32).toString('hex')]));
  const identity = (name, role, attributes) => ({
    tokenHash: createHash('sha256').update(tokens[name]).digest('hex'), role, ...attributes,
  });
  const identities = [
    identity('memberA', 'HoiVien', { maHV: f.maHV }),
    identity('memberB', 'HoiVien', { maHV: f.maHV2 }),
    identity('ptA', 'PT', { maHLV: f.maHLV }),
    identity('ptB', 'PT', { maHLV: f.maHLV2 }),
  ];
  const app = await createApp({ repository: createSqlPtRepository(pool, sql), identities });
  server = createServer(app);
  await new Promise((resolve, reject) => {
    server.once('error', reject);
    server.listen(0, '127.0.0.1', resolve);
  });
  const base = `http://127.0.0.1:${server.address().port}/api/pt`;
  async function request(actor, path, method = 'GET', body) {
    const response = await fetch(`${base}${path}`, {
      method,
      headers: {
        ...(actor ? { authorization: `Bearer ${tokens[actor]}` } : {}),
        ...(body !== undefined ? { 'content-type': 'application/json' } : {}),
      },
      ...(body !== undefined ? { body: JSON.stringify(body) } : {}),
      signal: AbortSignal.timeout(20_000),
    });
    const json = await response.json();
    return { status: response.status, ...json };
  }
  async function rows(text, params = {}) {
    const command = pool.request();
    for (const [name, value] of Object.entries(params)) command.input(name, sql.Int, value);
    return (await command.query(text)).recordset;
  }
  async function snapshot() {
    const [state] = await rows(`SELECT
      (SELECT * FROM dbo.LICH_HEN_PT ORDER BY MaLichHen FOR JSON PATH) AS Lich,
      (SELECT * FROM dbo.DANG_KY_GOI ORDER BY MaDK FOR JSON PATH) AS DangKy,
      (SELECT * FROM dbo.CHI_TIET_BUOI_TAP ORDER BY MaBuoiTap FOR JSON PATH) AS Buoi,
      (SELECT * FROM dbo.CHI_SO_THE_HINH ORDER BY MaInBody FOR JSON PATH) AS InBody,
      (SELECT * FROM dbo.HOA_HONG_BUOI_TAP ORDER BY MaHoaHong FOR JSON PATH) AS HoaHong;`);
    return state;
  }
  async function rejectWithoutChange(actor, path, method, body, expected) {
    const before = await snapshot();
    const result = await request(actor, path, method, body);
    assert.equal(result.status, expected, `HTTP ${expected}; mã nhận ${result.error?.code}`);
    assert.deepEqual(await snapshot(), before, 'Từ chối không thay đổi lịch, buổi, gói, InBody hoặc hoa hồng');
    return result;
  }
  const booking = (maDK) => ({ maDK, maHLV: f.maHLV, maCN: f.maCN, ngayTap: f.ngayTap, maCa: f.maCa });
  let cancelledId;
  let winner;
  let scheduleId;
  let sessionId;
  let inBodyId;

  await t.test('Bảo vệ API: thiếu token 401, hội viên không vào lịch dạy PT', async () => {
    assert.equal((await request(null, '/session')).status, 401);
    assert.equal((await request('memberA', `/lich-day?ngayTap=${f.ngayTap}`)).status, 403);
    assert.equal((await request('ptA', '/session')).status, 200);
  });
  await t.test('Hội viên chỉ nhận đăng ký PT của mình', async () => {
    const result = await request('memberA', '/dang-ky');
    assert.equal(result.status, 200);
    assert.ok(result.data.some((item) => item.MaDK === f.maDK));
    assert.ok(result.data.every((item) => item.MaHV === f.maHV));
  });
  await t.test('Tra ca trống lấy đúng chi nhánh của đăng ký và từ chối đăng ký người khác', async () => {
    const result = await request('memberA', `/ca-trong?maDK=${f.maDK}&ngayTap=${f.ngayTap}`);
    assert.equal(result.status, 200);
    assert.ok(result.data.some(item => item.MaHLV === f.maHLV && item.MaCa === f.maCa));
    assert.ok(result.data.every(item => item.MaCN === f.maCN && item.NgayTap === f.ngayTap));
    assert.match(result.data[0].GioBatDau, /^\d{2}:\d{2}:\d{2}$/);
    await rejectWithoutChange('memberB', `/ca-trong?maDK=${f.maDK}&ngayTap=${f.ngayTap}`, 'GET', undefined, 404);
  });
  await t.test('Đặt lịch HTTP thành công, giữ chỗ và chưa trừ buổi', async () => {
    const result = await request('memberA', '/lich-hen', 'POST', booking(f.maDK));
    assert.equal(result.status, 201);
    cancelledId = result.data.MaLichHen;
    assert.ok(Number.isInteger(cancelledId));
    const [state] = await rows(`SELECT l.TrangThai,d.SoBuoiConLai FROM dbo.LICH_HEN_PT l
      JOIN dbo.DANG_KY_GOI d ON d.MaDK=l.MaDK WHERE l.MaLichHen=@id;`, { id: cancelledId });
    assert.deepEqual(state, { TrangThai: 'DaDat', SoBuoiConLai: 12 });
  });
  await t.test('Màn lịch hẹn trả đúng hội viên, ngày/giờ và không lộ lịch cho tài khoản khác', async () => {
    const path = `/lich-hen?tuNgay=${f.ngayTap}&denNgay=${f.ngayTap}`;
    const own = await request('memberA', path);
    const other = await request('memberB', path);
    assert.equal(own.status, 200);
    assert.equal(own.data.length, 1);
    assert.equal(own.data[0].MaLichHen, cancelledId);
    assert.equal(own.data[0].NgayTap, f.ngayTap);
    assert.match(own.data[0].GioBatDau, /^\d{2}:\d{2}:\d{2}$/);
    assert.equal(other.status, 200);
    assert.deepEqual(other.data, []);
  });
  await t.test('Không cho truyền danh tính người gọi trong JSON hoặc dùng gói người khác', async () => {
    await rejectWithoutChange('memberA', '/lich-hen', 'POST', { ...booking(f.maDK), maHV: f.maHV2 }, 400);
    await rejectWithoutChange('memberB', '/lich-hen', 'POST', booking(f.maDK), 403);
  });
  await t.test('Hội viên khác không được hủy lịch', async () => {
    await rejectWithoutChange('memberB', `/lich-hen/${cancelledId}/huy`, 'POST', {}, 403);
  });
  await t.test('Chủ lịch hủy đúng hạn, lịch lưu DaHuy và số buổi giữ 12', async () => {
    const result = await request('memberA', `/lich-hen/${cancelledId}/huy`, 'POST', {});
    assert.equal(result.status, 200);
    const [state] = await rows(`SELECT l.TrangThai,l.ThoiDiemHuy,d.SoBuoiConLai FROM dbo.LICH_HEN_PT l
      JOIN dbo.DANG_KY_GOI d ON d.MaDK=l.MaDK WHERE l.MaLichHen=@id;`, { id: cancelledId });
    assert.equal(state.TrangThai, 'DaHuy');
    assert.ok(state.ThoiDiemHuy);
    assert.equal(state.SoBuoiConLai, 12);
  });
  await t.test('Hai HTTP đồng thời tranh cùng PT/ngày/ca: đúng một 201, một 409', async () => {
    const calls = [
      { actor: 'memberA', maHV: f.maHV, maDK: f.maDK },
      { actor: 'memberB', maHV: f.maHV2, maDK: f.maDK2 },
    ];
    const results = await Promise.all(calls.map((caller) => request(caller.actor, '/lich-hen', 'POST', booking(caller.maDK))));
    assert.deepEqual(results.map((item) => item.status).sort(), [201, 409]);
    const index = results.findIndex((item) => item.status === 201);
    winner = calls[index];
    scheduleId = results[index].data.MaLichHen;
    const [state] = await rows(`SELECT COUNT(*) AS SoLich FROM dbo.LICH_HEN_PT WHERE TrangThai=N'DaDat';`);
    assert.equal(state.SoLich, 1);
    assert.ok((await rows('SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI;')).every((item) => item.SoBuoiConLai === 12));
  });
  await t.test('Lịch dạy lấy PT từ token; PT B không thấy lịch của PT A', async () => {
    const own = await request('ptA', `/lich-day?ngayTap=${f.ngayTap}`);
    const other = await request('ptB', `/lich-day?ngayTap=${f.ngayTap}`);
    assert.equal(own.status, 200);
    assert.ok(own.data.some((item) => item.MaLichHen === scheduleId));
    assert.ok(own.data.every((item) => item.MaHLV === f.maHLV));
    assert.equal(other.status, 200);
    assert.deepEqual(other.data, []);
  });
  await t.test('Chỉ PT phụ trách được hoàn thành; từ chối sai PT và vai trò hội viên', async () => {
    await rejectWithoutChange('ptB', `/lich-hen/${scheduleId}/hoan-thanh`, 'POST', {}, 403);
    await rejectWithoutChange(winner.actor, `/lich-hen/${scheduleId}/hoan-thanh`, 'POST', {}, 403);
  });
  await t.test('Hoàn thành HTTP trừ đúng một buổi, tạo một chi tiết và hoa hồng 8.333đ theo giá bán', async () => {
    const result = await request('ptA', `/lich-hen/${scheduleId}/hoan-thanh`, 'POST', {
      noiDungTap: 'Tập chân', ghiChuTienDo: 'Tiến độ thử tích hợp',
    });
    assert.equal(result.status, 200);
    sessionId = result.data.MaBuoiTap;
    assert.ok(Number.isInteger(sessionId));
    const [state] = await rows(`SELECT l.TrangThai,d.SoBuoiConLai,
      (SELECT COUNT(*) FROM dbo.CHI_TIET_BUOI_TAP b WHERE b.MaLichHen=l.MaLichHen) AS SoChiTiet,
      (SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP h WHERE h.MaBuoiTap=@session) AS SoHoaHong,
      (SELECT SUM(SoTienHoaHong) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=@session) AS TienHoaHong
      FROM dbo.LICH_HEN_PT l JOIN dbo.DANG_KY_GOI d ON d.MaDK=l.MaDK WHERE l.MaLichHen=@id;`,
    { id: scheduleId, session: sessionId });
    assert.deepEqual(state, { TrangThai: 'HoanThanh', SoBuoiConLai: 11, SoChiTiet: 1, SoHoaHong: 1, TienHoaHong: 8333 });
  });
  await t.test('Gửi hoàn thành lần hai trả 409 và toàn bộ dữ liệu giữ nguyên', async () => {
    await rejectWithoutChange('ptA', `/lich-hen/${scheduleId}/hoan-thanh`, 'POST', {}, 409);
  });
  const measure = () => ({ maHV: winner.maHV, ngayDo: f.ngayDo, chieuCao: 170, canNang: 65, tyLeMoPBF: 18, khoiLuongCoSMM: 30 });
  await t.test('InBody từ chối sai PT, sai hội viên và số đo không hợp lệ', async () => {
    await rejectWithoutChange('ptB', `/buoi-tap/${sessionId}/inbody`, 'POST', measure(), 403);
    const wrongMember = winner.maHV === f.maHV ? f.maHV2 : f.maHV;
    await rejectWithoutChange('ptA', `/buoi-tap/${sessionId}/inbody`, 'POST', { ...measure(), maHV: wrongMember }, 403);
    await rejectWithoutChange('ptA', `/buoi-tap/${sessionId}/inbody`, 'POST', { ...measure(), chieuCao: '170,5' }, 400);
  });
  await t.test('Thêm InBody HTTP tính BMI 22,49; không trừ buổi hoặc ghi thêm hoa hồng', async () => {
    const result = await request('ptA', `/buoi-tap/${sessionId}/inbody`, 'POST', measure());
    assert.equal(result.status, 201);
    inBodyId = result.data.MaInBody;
    assert.equal(result.data.BMI, 22.49);
    const [state] = await rows(`SELECT d.SoBuoiConLai,
      (SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=@session) AS SoHoaHong,
      (SELECT COUNT(*) FROM dbo.CHI_SO_THE_HINH WHERE MaBuoiTap=@session) AS SoLanDo
      FROM dbo.DANG_KY_GOI d WHERE d.MaDK=@dk;`, { session: sessionId, dk: winner.maDK });
    assert.deepEqual(state, { SoBuoiConLai: 11, SoHoaHong: 1, SoLanDo: 1 });
  });
  await t.test('Sửa đúng lần đo InBody tính lại BMI 23,53; không tạo bản đo/hoa hồng mới', async () => {
    const result = await request('ptA', `/buoi-tap/${sessionId}/inbody/${inBodyId}`, 'PUT', { ...measure(), canNang: '68.00' });
    assert.equal(result.status, 200);
    assert.equal(result.data.MaInBody, inBodyId);
    assert.equal(result.data.BMI, 23.53);
    const [state] = await rows(`SELECT d.SoBuoiConLai,
      (SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=@session) AS SoHoaHong,
      (SELECT COUNT(*) FROM dbo.CHI_SO_THE_HINH WHERE MaBuoiTap=@session) AS SoLanDo,
      (SELECT CanNang FROM dbo.CHI_SO_THE_HINH WHERE MaInBody=@inbody) AS CanNang
      FROM dbo.DANG_KY_GOI d WHERE d.MaDK=@dk;`, { session: sessionId, inbody: inBodyId, dk: winner.maDK });
    assert.deepEqual(state, { SoBuoiConLai: 11, SoHoaHong: 1, SoLanDo: 1, CanNang: 68 });
    const list = await request('ptA', `/buoi-tap/${sessionId}/inbody`);
    assert.equal(list.status, 200);
    assert.equal(list.data.length, 1);
    assert.equal(list.data[0].MaInBody, inBodyId);
    assert.equal((await request('ptB', `/buoi-tap/${sessionId}/inbody`)).status, 403);
  });
});
