// Kiểm thử API bán gói (Quyên, Task 8) với repository giả: quyền, kiểm tra đầu vào,
// tham số truyền xuống thủ tục và ánh xạ mã lỗi SQL. Phần SQL thật xem docs/quyen.md.
import assert from 'node:assert/strict';
import { test, before, after, beforeEach } from 'node:test';
import { createApp } from '../../src/app.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';
import { normalizeBanGoiRow } from '../../src/modules/ban-goi/repository.mjs';

let server, base, calls, failure, viewFailure;
const tokens = { letan: 'l'.repeat(40), member: 'm'.repeat(40), manager: 'q'.repeat(40), pt: 'p'.repeat(40) };
const identities = [
  { role: 'LeTan', maNV: 49, maCN: 1, tokenHash: hashToken(tokens.letan) },
  { role: 'HoiVien', maHV: 8, tokenHash: hashToken(tokens.member) },
  { role: 'QuanLy', maNV: 2, maCN: 1, tokenHash: hashToken(tokens.manager) },
  { role: 'PT', maHLV: 77, tokenHash: hashToken(tokens.pt) },
];
const sqlError = number => Object.assign(new Error('raw SQL message'), { number });
const hoaDon = (maHD, maCN = 1, maHV = 8) => ({ MaHD: maHD, MaCN: maCN, MaHV: maHV, ThanhTien: 1000000, DiemCong: 1000,
  ChiTiet: [{ TenHang: 'PT 12 buổi', SoLuong: 1, DonGia: 1000000, ThanhTienDong: 1000000 }],
  DangKyMoi: [{ MaDK: 501, TenGoi: 'PT 12 buổi', NgayBatDau: '2026-11-26' }] });
const repository = {
  getSession: async p => ({ role: p.role, MaNV: p.maNV, MaHV: p.maHV, MaCN: p.maCN ?? 1, HoTen: 'Demo', TenCN: 'CN1' }),
  timHoiVien: async q => { calls.push(['tim', q]); return [{ MaHV: 8, HoTen: 'HV A' }]; },
  danhSachGoi: async loai => { calls.push(['goi', loai]); return [{ MaGoi: 1 }]; },
  voucherDungDuoc: async maHV => { calls.push(['voucher', maHV]); return []; },
  dangKyGiaHan: async maHV => { calls.push(['giaHan', maHV]); return []; },
  hoaDonCuaHoiVien: async (maHV, maCN, soDong) => { calls.push(['dsHoaDon', maHV, maCN, soDong]); return [{ MaHD: 900, MaDoi: 5, TenVoucher: 'Giảm 100k' }]; },
  lapHoaDonGoi: async input => { calls.push(['lap', input]); if (failure) throw failure; return { MaHD: 900, SoDangKyTao: 1 }; },
  xemHoaDon: async maHD => {
    calls.push(['xem', maHD]);
    if (viewFailure) throw viewFailure;
    if (maHD === 404) throw sqlError(59402);
    return maHD === 777 ? hoaDon(777, 2, 9) : hoaDon(maHD);
  },
};
before(async () => {
  const app = createApp({ banGoiRepository: repository, sessionRepository: repository, identities });
  server = await new Promise(resolve => { const s = app.listen(0, '127.0.0.1', () => resolve(s)); });
  base = `http://127.0.0.1:${server.address().port}/api/ban-goi`;
});
after(async () => { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); });
beforeEach(() => { calls = []; failure = null; viewFailure = null; });
async function api(path, { actor = 'letan', method = 'GET', body } = {}) {
  const response = await fetch(base + path, { method, headers: {
    ...(tokens[actor] ? { Authorization: `Bearer ${tokens[actor]}` } : {}),
    ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}),
  }, ...(body !== undefined ? { body: JSON.stringify(body) } : {}) });
  return { status: response.status, body: await response.json() };
}
const banGoi = { maHV: 8, phuongThucTT: 'The', danhSachGoi: [{ maGoi: 1, soLuong: 1 }] };

test('Chưa xác thực bị 401; vai trò ngoài lễ tân/hội viên bị 403', async () => {
  assert.equal((await api('/goi', { actor: null })).status, 401);
  assert.equal((await api('/goi', { actor: 'manager' })).status, 403);
  assert.equal((await api('/goi', { actor: 'pt' })).status, 403);
  assert.deepEqual(calls, []);
});

test('Tìm hội viên chỉ dành cho lễ tân và kiểm tra độ dài từ khóa', async () => {
  assert.equal((await api('/hoi-vien?tuKhoa=0919300001', { actor: 'member' })).status, 403);
  assert.equal((await api('/hoi-vien?tuKhoa=a')).status, 400);
  assert.equal((await api('/hoi-vien?tuKhoa=' + 'a'.repeat(101))).status, 400);
  assert.equal((await api('/hoi-vien?tuKhoa=0919&maCN=2')).status, 400);
  const ok = await api('/hoi-vien?tuKhoa=%200919300001%20');
  assert.equal(ok.status, 200);
  assert.deepEqual(calls, [['tim', '0919300001']]);
});

test('Danh mục gói lọc đúng loại SQL', async () => {
  assert.equal((await api('/goi?loaiGoi=PT')).status, 400);
  assert.equal((await api('/goi?loaiGoi=GoiPT')).status, 200);
  assert.equal((await api('/goi', { actor: 'member' })).status, 200);
  assert.deepEqual(calls, [['goi', 'GoiPT'], ['goi', null]]);
});

test('Voucher và gia hạn: lễ tân xem mọi hội viên, hội viên chỉ xem của mình', async () => {
  assert.equal((await api('/hoi-vien/12/voucher')).status, 200);
  assert.equal((await api('/hoi-vien/12/gia-han')).status, 200);
  assert.equal((await api('/hoi-vien/12/voucher', { actor: 'member' })).status, 403);
  assert.equal((await api('/hoi-vien/8/gia-han', { actor: 'member' })).status, 200);
  assert.equal((await api('/hoi-vien/abc/voucher')).status, 400);
  assert.deepEqual(calls, [['voucher', 12], ['giaHan', 12], ['giaHan', 8]]);
});

test('Lễ tân lập hóa đơn: MaCN/MaNV lấy từ token, trả 201 kèm đăng ký mới', async () => {
  const r = await api('/hoa-don', { method: 'POST', body: { ...banGoi, maDoi: 5 } });
  assert.equal(r.status, 201);
  assert.equal(r.body.data.MaHD, 900);
  assert.equal(r.body.data.SoDangKyTao, 1);
  assert.equal(r.body.data.DangKyMoi[0].MaDK, 501);
  assert.deepEqual(calls[0], ['lap', { maHV: 8, kenhBan: 'TaiQuay', maCN: 1, maNV: 49, phuongThucTT: 'The',
    danhSachGoi: [{ maGoi: 1, soLuong: 1 }], maDoi: 5, maDKGiaHan: null }]);
});

test('Không nhận chi nhánh, người lập, kênh hay giá từ form', async () => {
  for (const extra of [{ maCN: 2 }, { maNV: 1 }, { kenhBan: 'Online' }, { thanhTien: 0 }]) {
    assert.equal((await api('/hoa-don', { method: 'POST', body: { ...banGoi, ...extra } })).status, 400);
  }
  assert.equal((await api('/hoa-don', { method: 'POST', body: { ...banGoi, danhSachGoi: [{ maGoi: 1, soLuong: 1, donGia: 1 }] } })).status, 400);
  assert.deepEqual(calls, []);
});

test('Kiểm tra phương thức, danh sách gói, số lượng và mã', async () => {
  for (const body of [
    { ...banGoi, phuongThucTT: 'ViDienTu' },
    { ...banGoi, danhSachGoi: [] },
    { ...banGoi, danhSachGoi: 'x' },
    { ...banGoi, danhSachGoi: [{ maGoi: 1, soLuong: 0 }] },
    { ...banGoi, danhSachGoi: [{ maGoi: 1, soLuong: 1.5 }] },
    { ...banGoi, danhSachGoi: [{ maGoi: '1', soLuong: 1 }] },
    { ...banGoi, maHV: undefined },
    { ...banGoi, maDoi: 0 },
  ]) assert.equal((await api('/hoa-don', { method: 'POST', body })).status, 400);
  assert.deepEqual(calls, []);
});

test('Hội viên chỉ tự gia hạn Online cho chính mình', async () => {
  const online = { phuongThucTT: 'VNPay', danhSachGoi: [{ maGoi: 2, soLuong: 1 }], maDKGiaHan: 31 };
  assert.equal((await api('/hoa-don', { actor: 'member', method: 'POST', body: { ...online, maHV: 9 } })).status, 400);
  assert.equal((await api('/hoa-don', { actor: 'member', method: 'POST', body: { ...online, maDKGiaHan: null } })).status, 400);
  assert.equal((await api('/hoa-don', { actor: 'member', method: 'POST', body: { ...online, phuongThucTT: 'TienMat' } })).status, 400);
  assert.equal((await api('/hoa-don', { actor: 'member', method: 'POST', body: online })).status, 201);
  assert.deepEqual(calls[0], ['lap', { maHV: 8, kenhBan: 'Online', maCN: null, maNV: null, phuongThucTT: 'VNPay',
    danhSachGoi: [{ maGoi: 2, soLuong: 1 }], maDoi: null, maDKGiaHan: 31 }]);
});

test('Mã lỗi nghiệp vụ SQL được đổi sang HTTP và thông báo tiếng Việt, không lộ câu SQL', async () => {
  for (const [number, status] of [[59016, 409], [59013, 409], [52610, 409], [59004, 403], [59213, 404], [59214, 400], [2601, 409]]) {
    failure = sqlError(number);
    const r = await api('/hoa-don', { method: 'POST', body: banGoi });
    assert.equal(r.status, status, String(number));
    assert.equal(r.body.error.code, String(number));
    assert.notEqual(r.body.error.message, 'raw SQL message');
  }
  failure = sqlError(8134);
  const unknown = await api('/hoa-don', { method: 'POST', body: banGoi });
  assert.equal(unknown.status, 500);
  assert.equal(unknown.body.error.code, 'INTERNAL_ERROR');
});

test('Đã ghi hóa đơn nhưng đọc lại lỗi vẫn trả MaHD để không thanh toán lại', async () => {
  viewFailure = new Error('timeout');
  const r = await api('/hoa-don', { method: 'POST', body: banGoi });
  assert.equal(r.status, 201);
  assert.equal(r.body.data.MaHD, 900);
  assert.match(r.body.data.CanhBao, /không thanh toán lại/);
});

test('Xem hóa đơn theo phạm vi chi nhánh lễ tân / hội viên sở hữu', async () => {
  assert.equal((await api('/hoa-don/900')).status, 200);
  assert.equal((await api('/hoa-don/900', { actor: 'member' })).status, 200);
  const otherBranch = await api('/hoa-don/777');
  const missing = await api('/hoa-don/404');
  assert.equal(otherBranch.status, 404);
  assert.equal(missing.status, 404);
  assert.deepEqual(otherBranch.body, missing.body);
  assert.equal((await api('/hoa-don/777', { actor: 'member' })).status, 404);
});

test('SCRUM-90 hóa đơn gần đây: lễ tân chỉ chi nhánh trong token, hội viên chỉ của mình, kiểm tra soDong', async () => {
  const r = await api('/hoi-vien/12/hoa-don');
  assert.equal(r.status, 200);
  assert.equal(r.body.data[0].TenVoucher, 'Giảm 100k');
  assert.equal((await api('/hoi-vien/12/hoa-don?soDong=50')).status, 200);
  assert.equal((await api('/hoi-vien/8/hoa-don', { actor: 'member' })).status, 200);
  assert.equal((await api('/hoi-vien/12/hoa-don', { actor: 'member' })).status, 403);
  for (const bad of ['0', '51', '1.5', 'abc', '07'])
    assert.equal((await api('/hoi-vien/12/hoa-don?soDong=' + bad)).status, 400, bad);
  assert.equal((await api('/hoi-vien/12/hoa-don?maCN=2')).status, 400, 'không nhận chi nhánh từ query');
  assert.equal((await api('/hoi-vien/12/hoa-don', { actor: 'manager' })).status, 403);
  assert.deepEqual(calls, [['dsHoaDon', 12, 1, 10], ['dsHoaDon', 12, 1, 50], ['dsHoaDon', 8, null, 10]]);
});

test('SCRUM-90 mọi lỗi voucher trả 4xx có mã để màn lễ tân bỏ chọn và tải lại voucher', async () => {
  for (const [number, status] of [[59011, 400], [59012, 409], [59013, 409], [59014, 409], [59015, 409], [59016, 409], [2601, 409], [59411, 400]]) {
    failure = sqlError(number);
    const r = await api('/hoa-don', { method: 'POST', body: { ...banGoi, maDoi: 5 } });
    assert.equal(r.status, status, String(number));
    assert.equal(r.body.error.code, String(number));
    assert.match(r.body.error.message, number === 59411 ? /từ 1 đến 50/ : /[Vv]oucher/);
  }
  assert.ok(calls.every(c => c[0] === 'lap' && c[1].maDoi === 5), 'maDoi được chuyển nguyên xuống thủ tục');
  for (const maDoi of [0, -1, 'abc', 1.5])
    assert.equal((await api('/hoa-don', { method: 'POST', body: { ...banGoi, maDoi } })).status, 400, String(maDoi));
});

test('Chuẩn hóa ngày: DATE thành YYYY-MM-DD, giờ VN thành YYYY-MM-DD HH:mm', () => {
  const row = normalizeBanGoiRow({ NgayBatDau: new Date('2026-11-26T00:00:00Z'), NgayLapVN: new Date('2026-11-26T10:05:09Z'), TongTien: 5 });
  assert.deepEqual(row, { NgayBatDau: '2026-11-26', NgayLapVN: '2026-11-26 10:05', TongTien: 5 });
});

test('Route bán gói không chặn router hội viên của Huy', async () => {
  const r = await fetch(base.replace('/ban-goi', '') + '/khong-co', { headers: { Authorization: `Bearer ${tokens.letan}` } });
  assert.equal(r.status, 404);
});

test('Mua mới Trọn gói khi còn gói hiệu lực: 409 giữ câu báo có ngày hết hạn của SQL; hai Trọn gói một hóa đơn: 400', async () => {
  failure = Object.assign(new Error('Hội viên còn Trọn gói đến 29/11/2027. Chọn Gia hạn để gói mới nối tiếp sau ngày hết hạn.'), { number: 59412 });
  const r = await api('/hoa-don', { method: 'POST', body: banGoi });
  assert.equal(r.status, 409);
  assert.equal(r.body.error.code, '59412');
  assert.match(r.body.error.message, /29\/11\/2027/);
  failure = sqlError(59413);
  const r2 = await api('/hoa-don', { method: 'POST', body: banGoi });
  assert.equal(r2.status, 400);
  assert.ok(!r2.body.error.message.includes('raw SQL'));
});
