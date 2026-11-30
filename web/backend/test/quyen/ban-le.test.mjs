// Kiểm thử API bán lẻ CN11 (Quyên) với repository giả: vai trò, đầu vào, tham số xuống thủ tục,
// mã lỗi SQL và phạm vi xem hóa đơn.
import assert from 'node:assert/strict';
import { test, before, after, beforeEach } from 'node:test';
import { createApp } from '../../src/app.mjs';
import { hashToken, validateIdentities } from '../../src/middleware/auth.mjs';

let server, base, calls, failure, viewFailure;
const tokens = { nv: 'n'.repeat(40), letan: 'l'.repeat(40), member: 'm'.repeat(40) };
const identities = [
  { role: 'NhanVienBanHang', maNV: 423, maCN: 1, tokenHash: hashToken(tokens.nv) },
  { role: 'LeTan', maNV: 411, maCN: 1, tokenHash: hashToken(tokens.letan) },
  { role: 'HoiVien', maHV: 8, tokenHash: hashToken(tokens.member) },
];
const sqlError = (number, message = 'raw SQL message') => Object.assign(new Error(message), { number });
const repository = {
  getSession: async p => ({ role: p.role, MaNV: p.maNV, MaHV: p.maHV, MaCN: p.maCN ?? 1, HoTen: 'Demo', TenCN: 'CN1' }),
  traCuuTonKho: async (...args) => { calls.push(['ton', ...args]); if (failure) throw failure; return [{ MaSP: 5, TenSP: 'Whey', SoLuongTon: 24 }]; },
  timHoiVien: async q => { calls.push(['tim', q]); return [{ MaHV: 8 }]; },
  voucherDungDuoc: async maHV => { calls.push(['voucher', maHV]); return []; },
  lapHoaDonBanLe: async input => { calls.push(['lap', input]); if (failure) throw failure; return { MaHD: 905 }; },
  traCuuPhieuKho: async input => { calls.push(['traPhieu', input]); if (failure) throw failure; return [{ MaPhieu: 31, LoaiPhieu: 'Nhap', ChiTiet: [] }]; },
  lapPhieuKho: async input => { calls.push(['phieu', input]); if (failure) throw failure;
    return { MaPhieu: 31, LoaiPhieu: input.loaiPhieu, LyDo: input.lyDo, ChiTiet: input.danhSach.map(d => ({ MaPhieu: 31, MaSP: d.maSP, SoLuong: d.soLuong, TonTruoc: 10, TonSau: 10 + d.soLuong })) }; },
  xemHoaDon: async maHD => {
    calls.push(['xem', maHD]);
    if (viewFailure) throw viewFailure;
    if (maHD === 404) throw sqlError(59402);
    return { MaHD: maHD, MaCN: maHD === 777 ? 2 : 1, MaHV: null, ThanhTien: 50000, ChiTiet: [], DangKyMoi: [] };
  },
};
before(async () => {
  const app = createApp({ banLeRepository: repository, sessionRepository: repository, identities });
  server = await new Promise(resolve => { const s = app.listen(0, '127.0.0.1', () => resolve(s)); });
  base = `http://127.0.0.1:${server.address().port}/api/ban-le`;
});
after(async () => { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); });
beforeEach(() => { calls = []; failure = null; viewFailure = null; });
async function api(path, { actor = 'nv', method = 'GET', body } = {}) {
  const response = await fetch(base + path, { method, headers: {
    ...(tokens[actor] ? { Authorization: `Bearer ${tokens[actor]}` } : {}),
    ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}),
  }, ...(body !== undefined ? { body: JSON.stringify(body) } : {}) });
  return { status: response.status, body: await response.json() };
}
const banLe = { phuongThucTT: 'TienMat', danhSachSP: [{ maSP: 5, soLuong: 1 }, { maSP: 11, soLuong: 2 }] };

test('Danh tính NhanVienBanHang cần maNV và maCN', () => {
  assert.throws(() => validateIdentities([{ role: 'NhanVienBanHang', maNV: 423, tokenHash: hashToken('x'.repeat(40)) }]));
  assert.equal(validateIdentities([identities[0]])[0].maCN, 1);
});

test('Chỉ nhân viên bán hàng dùng được bán lẻ; lễ tân, hội viên bị 403; chưa xác thực 401', async () => {
  assert.equal((await api('/san-pham', { actor: null })).status, 401);
  assert.equal((await api('/san-pham', { actor: 'letan' })).status, 403);
  assert.equal((await api('/hoa-don', { actor: 'member', method: 'POST', body: banLe })).status, 403);
  assert.deepEqual(calls, []);
});

test('Tra tồn: MaNV/MaCN lấy từ token, lọc danh mục và từ khóa; không nhận chi nhánh từ query', async () => {
  assert.equal((await api('/san-pham')).status, 200);
  assert.equal((await api('/san-pham?tuKhoa=%20whey%20&maDM=2')).status, 200);
  assert.equal((await api('/san-pham?maCN=2')).status, 400);
  assert.equal((await api('/san-pham?maDM=abc')).status, 400);
  assert.equal((await api('/san-pham?tuKhoa=' + 'a'.repeat(101))).status, 400);
  assert.deepEqual(calls, [['ton', 423, 1, null, null], ['ton', 423, 1, 2, 'whey']]);
  failure = sqlError(59602);
  const r = await api('/san-pham');
  assert.equal(r.status, 403);
  assert.equal(r.body.error.code, '59602');
});

test('Lập hóa đơn khách vãng lai: 201, tham số xuống thủ tục đúng, không nhận chi nhánh/người lập/giá', async () => {
  const r = await api('/hoa-don', { method: 'POST', body: banLe });
  assert.equal(r.status, 201);
  assert.equal(r.body.data.MaHD, 905);
  assert.deepEqual(calls[0], ['lap', { maCN: 1, maNV: 423, phuongThucTT: 'TienMat',
    danhSachSP: [{ maSP: 5, soLuong: 1 }, { maSP: 11, soLuong: 2 }], maHV: null, maDoi: null }]);
  for (const extra of [{ maCN: 2 }, { maNV: 1 }, { kenhBan: 'Online' }, { tongTien: 0 }])
    assert.equal((await api('/hoa-don', { method: 'POST', body: { ...banLe, ...extra } })).status, 400, JSON.stringify(extra));
});

test('Kiểm tra đầu vào: phương thức, dòng sản phẩm, số lượng, trùng sản phẩm, voucher cho khách vãng lai', async () => {
  const bad = [
    { ...banLe, phuongThucTT: 'Momo' },
    { ...banLe, danhSachSP: [] },
    { ...banLe, danhSachSP: [{ maSP: 5, soLuong: 0 }] },
    { ...banLe, danhSachSP: [{ maSP: 5, soLuong: 1001 }] },
    { ...banLe, danhSachSP: [{ maSP: 5, soLuong: 1, gia: 1 }] },
    { ...banLe, danhSachSP: [{ maSP: 5, soLuong: 1 }, { maSP: 5, soLuong: 2 }] },
    { ...banLe, maDoi: 6 },
  ];
  for (const body of bad) assert.equal((await api('/hoa-don', { method: 'POST', body })).status, 400, JSON.stringify(body));
  assert.deepEqual(calls, []);
  assert.equal((await api('/hoa-don', { method: 'POST', body: { ...banLe, maHV: 8, maDoi: 6 } })).status, 201);
  assert.equal(calls[0][1].maHV, 8);
  assert.equal(calls[0][1].maDoi, 6);
});

test('Lỗi SQL: thiếu tồn giữ chi tiết MaSP, voucher và người lập đổi sang HTTP, không lộ câu SQL', async () => {
  failure = sqlError(59107, 'Không đủ tồn kho (RB-REL-06): MaSP 6 cần 5, còn 3');
  let r = await api('/hoa-don', { method: 'POST', body: banLe });
  assert.equal(r.status, 409);
  assert.equal(r.body.error.code, '59107');
  assert.match(r.body.error.message, /^Không đủ tồn kho: MaSP 6 cần 5, còn 3\. /);
  failure = sqlError(59107, 'bất thường <script>');
  r = await api('/hoa-don', { method: 'POST', body: banLe });
  assert.match(r.body.error.message, /^Không đủ tồn kho\. /);
  for (const [number, status] of [[59003, 403], [59004, 403], [59016, 409], [59013, 409], [59015, 409], [59106, 409], [2601, 409]]) {
    failure = sqlError(number);
    r = await api('/hoa-don', { method: 'POST', body: { ...banLe, maHV: 8, maDoi: 6 } });
    assert.equal(r.status, status, String(number));
    assert.equal(r.body.error.code, String(number));
    assert.notEqual(r.body.error.message, 'raw SQL message');
  }
  failure = sqlError(8134);
  r = await api('/hoa-don', { method: 'POST', body: banLe });
  assert.equal(r.status, 500);
});

test('Đã ghi hóa đơn nhưng đọc lại lỗi vẫn trả MaHD; xem hóa đơn chỉ trong chi nhánh của nhân viên', async () => {
  viewFailure = new Error('timeout');
  const r = await api('/hoa-don', { method: 'POST', body: banLe });
  assert.equal(r.status, 201);
  assert.match(r.body.data.CanhBao, /không thanh toán lại/);
  viewFailure = null;
  assert.equal((await api('/hoa-don/905')).status, 200);
  const other = await api('/hoa-don/777'), missing = await api('/hoa-don/404');
  assert.equal(other.status, 404);
  assert.deepEqual(other.body, missing.body);
});

test('Tìm hội viên và voucher cho bán lẻ', async () => {
  assert.equal((await api('/hoi-vien?tuKhoa=a')).status, 400);
  assert.equal((await api('/hoi-vien?tuKhoa=0919300001')).status, 200);
  assert.equal((await api('/hoi-vien/8/voucher')).status, 200);
  assert.deepEqual(calls, [['tim', '0919300001'], ['voucher', 8]]);
});

const phieuNhap = { loaiPhieu: 'Nhap', lyDo: ' Nhập lô mới ', danhSach: [{ maSP: 5, soLuong: 12 }, { maSP: 11, soLuong: 3 }] };

test('CN17: chỉ nhân viên bán hàng lập phiếu kho; chi nhánh và người lập lấy từ token', async () => {
  assert.equal((await api('/phieu-kho', { actor: null, method: 'POST', body: phieuNhap })).status, 401);
  assert.equal((await api('/phieu-kho', { actor: 'letan', method: 'POST', body: phieuNhap })).status, 403);
  assert.deepEqual(calls, []);
  const r = await api('/phieu-kho', { method: 'POST', body: phieuNhap });
  assert.equal(r.status, 201);
  assert.equal(r.body.data.MaPhieu, 31);
  assert.deepEqual(calls, [['phieu', { maCN: 1, maNV: 423, loaiPhieu: 'Nhap', lyDo: 'Nhập lô mới',
    danhSach: [{ maSP: 5, soLuong: 12 }, { maSP: 11, soLuong: 3 }] }]]);
  assert.equal((await api('/phieu-kho', { method: 'POST', body: { ...phieuNhap, maCN: 2 } })).status, 400, 'không nhận chi nhánh từ form');
});

test('CN17: kiểm tra đầu vào trả đúng mã lỗi trước khi gọi SQL', async () => {
  const cases = [
    [{ ...phieuNhap, loaiPhieu: 'Xuat' }, '59611'],
    [{ loaiPhieu: 'DieuChinh', lyDo: '   ', danhSach: [{ maSP: 5, soLuong: -1 }] }, '59612'],
    [{ ...phieuNhap, danhSach: [] }, '59613'],
    [{ ...phieuNhap, danhSach: [{ maSP: 5, soLuong: 0 }] }, '59615'],
    [{ loaiPhieu: 'DieuChinh', lyDo: 'Kiểm kê', danhSach: [{ maSP: 5, soLuong: 0 }] }, '59616'],
    [{ ...phieuNhap, danhSach: [{ maSP: 5, soLuong: 1 }, { maSP: 5, soLuong: 2 }] }, '59617'],
    [{ ...phieuNhap, danhSach: [{ maSP: 5, soLuong: 1.5 }] }, 'VALIDATION'],
  ];
  for (const [body, code] of cases) {
    const r = await api('/phieu-kho', { method: 'POST', body });
    assert.equal(r.status, 400, code);
    assert.equal(r.body.error.code, code);
  }
  assert.deepEqual(calls, []);
  const ok = await api('/phieu-kho', { method: 'POST', body: { loaiPhieu: 'DieuChinh', lyDo: 'Kiểm kê', danhSach: [{ maSP: 5, soLuong: -2 }] } });
  assert.equal(ok.status, 201, 'điều chỉnh giảm hợp lệ');
});

test('CN17: lỗi SQL của phiếu kho đổi sang mã và thông báo tiếng Việt', async () => {
  failure = sqlError(59622, 'Điều chỉnh làm tồn kho âm (RB-DOM-09): MaSP 5 còn 2, giảm 4');
  let r = await api('/phieu-kho', { method: 'POST', body: { loaiPhieu: 'DieuChinh', lyDo: 'Hỏng', danhSach: [{ maSP: 5, soLuong: -4 }] } });
  assert.equal(r.status, 409);
  assert.equal(r.body.error.code, '59622');
  assert.equal(r.body.error.message, 'Điều chỉnh làm tồn kho âm: MaSP 5 còn 2, giảm 4. Phiếu không được ghi.');
  for (const [number, status] of [[59619, 409], [59620, 403], [59621, 403], [59623, 409]]) {
    failure = sqlError(number);
    r = await api('/phieu-kho', { method: 'POST', body: phieuNhap });
    assert.equal(r.status, status, String(number));
    assert.equal(r.body.error.code, String(number));
    assert.notEqual(r.body.error.message, 'raw SQL message');
  }
});

test('CN17: tra cứu phiếu kho lấy chi nhánh từ token, kiểm tra ngày/loại/mã phiếu', async () => {
  assert.equal((await api('/phieu-kho', { actor: 'letan' })).status, 403);
  let r = await api('/phieu-kho');
  assert.equal(r.status, 200);
  assert.equal(r.body.data[0].MaPhieu, 31);
  r = await api('/phieu-kho?tuNgay=2026-11-01&denNgay=2026-11-30&loaiPhieu=DieuChinh&maPhieu=31');
  assert.equal(r.status, 200);
  assert.deepEqual(calls, [
    ['traPhieu', { maNV: 423, maCN: 1, tuNgay: null, denNgay: null, loaiPhieu: null, maPhieu: null }],
    ['traPhieu', { maNV: 423, maCN: 1, tuNgay: '2026-11-01', denNgay: '2026-11-30', loaiPhieu: 'DieuChinh', maPhieu: 31 }],
  ]);
  calls = [];
  assert.equal((await api('/phieu-kho?maCN=2')).status, 400, 'không nhận chi nhánh từ query');
  assert.equal((await api('/phieu-kho?tuNgay=2026-11-31')).body.error.code, 'VALIDATION');
  assert.equal((await api('/phieu-kho?tuNgay=2026-11-30&denNgay=2026-11-01')).body.error.code, '59631');
  assert.equal((await api('/phieu-kho?loaiPhieu=Xuat')).body.error.code, '59632');
  assert.equal((await api('/phieu-kho?maPhieu=abc')).status, 400);
  assert.deepEqual(calls, []);
  failure = sqlError(59633);
  r = await api('/phieu-kho');
  assert.equal(r.status, 403);
  assert.equal(r.body.error.code, '59633');
});
