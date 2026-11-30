// Kiểm thử API Loyalty hội viên CN12–CN13 (Quyên) với repository giả: quyền, MaHV lấy từ phiên,
// kiểm tra đầu vào và ánh xạ mã lỗi SQL. Chưa chứng minh thủ tục SQL chạy thật.
import assert from 'node:assert/strict';
import { test, before, after, beforeEach } from 'node:test';
import { createApp } from '../../src/app.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';
import { normalizeLoyaltyRow } from '../../src/modules/loyalty/repository.mjs';

let server, base, calls, failure;
const tokens = { member: 'm'.repeat(40), letan: 'l'.repeat(40) };
const identities = [
  { role: 'HoiVien', maHV: 8, tokenHash: hashToken(tokens.member) },
  { role: 'LeTan', maNV: 49, maCN: 1, tokenHash: hashToken(tokens.letan) },
];
const sqlError = (number, message = 'raw SQL message') => Object.assign(new Error(message), { number });
const repository = {
  getSession: async p => ({ role: p.role, MaHV: p.maHV, MaNV: p.maNV, MaCN: 1 }),
  traCuuLoyalty: async (maHV, soDong) => { calls.push(['traCuu', maHV, soDong]); if (failure) throw failure;
    return { TongQuan: { MaHV: maHV, DiemHienTai: 1200, TenHang: 'Silver' }, ChiTieuThang: [], LichSuDiem: [], HoaDon: [], LichSuHang: [] }; },
  danhSachUuDai: async maHV => { calls.push(['uuDai', maHV]); return [{ MaUuDai: 1, DuDiem: 1 }]; },
  voucherDaDoi: async maHV => { calls.push(['voucher', maHV]); return []; },
  traCuuHoaDon: async (maHV, loc) => { calls.push(['hoaDon', maHV, loc]); if (failure) throw failure;
    return { TongSo: 12, TongThanhTien: 1000, SoTrang: 2, Trang: loc.trang, SoDong: loc.soDong, HoaDon: [] }; },
  doiVoucher: async (maHV, maUuDai) => { calls.push(['doi', maHV, maUuDai]); if (failure) throw failure;
    return { MaDoi: 55, MaUuDai: maUuDai, DiemConLai: 200 }; },
};
before(async () => {
  const app = createApp({ loyaltyRepository: repository, sessionRepository: repository, identities });
  server = await new Promise(resolve => { const s = app.listen(0, '127.0.0.1', () => resolve(s)); });
  base = `http://127.0.0.1:${server.address().port}/api/loyalty`;
});
after(async () => { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); });
beforeEach(() => { calls = []; failure = null; });
async function api(path, { actor = 'member', method = 'GET', body } = {}) {
  const response = await fetch(base + path, { method, headers: {
    ...(tokens[actor] ? { Authorization: `Bearer ${tokens[actor]}` } : {}),
    ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}),
  }, ...(body !== undefined ? { body: JSON.stringify(body) } : {}) });
  return { status: response.status, body: await response.json() };
}

test('Chưa xác thực 401; lễ tân 403', async () => {
  assert.equal((await api('/cua-toi', { actor: null })).status, 401);
  assert.equal((await api('/cua-toi', { actor: 'letan' })).status, 403);
  assert.deepEqual(calls, []);
});

test('Tra cứu dùng MaHV trong phiên và số dòng mặc định 50', async () => {
  const r = await api('/cua-toi');
  assert.equal(r.status, 200);
  assert.equal(r.body.data.TongQuan.DiemHienTai, 1200);
  assert.deepEqual(calls, [['traCuu', 8, 50]]);
  assert.equal((await api('/cua-toi?soDong=20')).status, 200);
  assert.deepEqual(calls[1], ['traCuu', 8, 20]);
});

test('Từ chối số dòng sai và tham số lạ (không nhận maHV từ client)', async () => {
  for (const q of ['?soDong=0', '?soDong=501', '?soDong=abc', '?maHV=9'])
    assert.equal((await api('/cua-toi' + q)).status, 400, q);
  assert.deepEqual(calls, []);
});

test('Danh sách ưu đãi và voucher đã đổi theo hội viên trong phiên', async () => {
  assert.equal((await api('/uu-dai')).status, 200);
  assert.equal((await api('/voucher')).status, 200);
  assert.deepEqual(calls, [['uuDai', 8], ['voucher', 8]]);
});

test('Đổi voucher trả 201; body chỉ nhận maUuDai', async () => {
  const r = await api('/doi-voucher', { method: 'POST', body: { maUuDai: 3 } });
  assert.equal(r.status, 201);
  assert.equal(r.body.data.MaDoi, 55);
  assert.deepEqual(calls, [['doi', 8, 3]]);
  assert.equal((await api('/doi-voucher', { method: 'POST', body: { maUuDai: 3, maHV: 9 } })).status, 400);
  assert.equal((await api('/doi-voucher', { method: 'POST', body: { maUuDai: 0 } })).status, 400);
  assert.equal(calls.length, 1);
});

test('Ánh xạ lỗi SQL: thiếu điểm giữ câu SQL, ưu đãi ngừng 409, lỗi lạ 500', async () => {
  failure = sqlError(59505, 'Không đủ điểm để đổi (BR-CN13-01): cần 500, hiện có 100.');
  let r = await api('/doi-voucher', { method: 'POST', body: { maUuDai: 1 } });
  assert.equal(r.status, 409); assert.match(r.body.error.message, /cần 500/);
  failure = sqlError(59504);
  r = await api('/doi-voucher', { method: 'POST', body: { maUuDai: 1 } });
  assert.equal(r.status, 409); assert.doesNotMatch(r.body.error.message, /raw SQL/);
  failure = sqlError(59702);
  assert.equal((await api('/cua-toi')).status, 409);
  failure = sqlError(1205);
  r = await api('/cua-toi');
  assert.equal(r.status >= 500, true); assert.doesNotMatch(JSON.stringify(r.body), /raw SQL/);
});

test('Hóa đơn của tôi: mặc định trang 1, 10 dòng; truyền bộ lọc; MaHV từ phiên', async () => {
  let r = await api('/hoa-don');
  assert.equal(r.status, 200); assert.equal(r.body.data.SoTrang, 2);
  assert.deepEqual(calls[0], ['hoaDon', 8, { trang: 1, soDong: 10, kenhBan: null, tuNgay: null, denNgay: null, tuKhoa: null }]);
  r = await api('/hoa-don?trang=2&kenhBan=Online&tuNgay=2026-10-01&denNgay=2026-11-30&tuKhoa=%20B%E1%BA%BFn%20');
  assert.equal(r.status, 200);
  assert.deepEqual(calls[1], ['hoaDon', 8, { trang: 2, soDong: 10, kenhBan: 'Online', tuNgay: '2026-10-01', denNgay: '2026-11-30', tuKhoa: 'Bến' }]);
});

test('Hóa đơn của tôi: từ chối tham số sai và lỗi SQL 5941x trả 400', async () => {
  for (const q of ['?trang=0', '?trang=abc', '?soDong=51', '?kenhBan=X', '?tuNgay=2026-02-30', '?tuNgay=2026-11-30&denNgay=2026-11-01', '?maHV=9', '?tuKhoa=' + 'a'.repeat(101)])
    assert.equal((await api('/hoa-don' + q)).status, 400, q);
  assert.deepEqual(calls, []);
  failure = sqlError(59415);
  assert.equal((await api('/hoa-don')).status, 400);
  assert.equal((await api('/hoa-don', { actor: 'letan' })).status, 403);
});

test('Chuẩn hóa ngày: DATE còn YYYY-MM-DD, cột giờ VN còn YYYY-MM-DD HH:mm', () => {
  const row = normalizeLoyaltyRow({ HanSuDung: new Date('2026-12-30T00:00:00Z'), ThoiGianVN: new Date('2026-11-30T18:05:00Z'), SoDiem: 5n });
  assert.deepEqual(row, { HanSuDung: '2026-12-30', ThoiGianVN: '2026-11-30 18:05', SoDiem: '5' });
});
