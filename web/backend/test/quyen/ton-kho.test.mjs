// Kiểm thử API báo cáo tồn kho CN15 (Quyên) với repository giả: vai trò, phạm vi chi nhánh, tham số xuống thủ tục, mã lỗi.
import assert from 'node:assert/strict';
import { test, before, after, beforeEach } from 'node:test';
import { createApp } from '../../src/app.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';

let server, base, calls, failure;
const tokens = { ql: 'q'.repeat(40), gd: 'g'.repeat(40), nv: 'n'.repeat(40), member: 'm'.repeat(40) };
const identities = [
  { role: 'QuanLy', maNV: 3, maCN: 1, tokenHash: hashToken(tokens.ql) },
  { role: 'GiamDoc', maNV: 1, maCN: 1, tokenHash: hashToken(tokens.gd) },
  { role: 'NhanVienBanHang', maNV: 423, maCN: 1, tokenHash: hashToken(tokens.nv) },
  { role: 'HoiVien', maHV: 8, tokenHash: hashToken(tokens.member) },
];
const sqlError = (number, message = 'raw SQL message') => Object.assign(new Error(message), { number });
const repository = {
  getSession: async p => ({ role: p.role, MaNV: p.maNV, MaCN: p.maCN ?? 1, HoTen: 'Demo', TenCN: 'CN1' }),
  baoCaoTonKho: async input => {
    calls.push(input); if (failure) throw failure;
    return { SanPham: [{ MaSP: 5, TenSP: 'Whey', SoLuongTon: 2, SapHet: 1 }], DanhMuc: [{ MaDM: 1, TenDM: 'Thực phẩm bổ sung', SoSanPham: 1 }] };
  },
};
before(async () => {
  const app = createApp({ banLeRepository: repository, sessionRepository: repository, identities });
  server = await new Promise(resolve => { const s = app.listen(0, '127.0.0.1', () => resolve(s)); });
  base = `http://127.0.0.1:${server.address().port}/api/ton-kho`;
});
after(async () => { server.closeAllConnections(); await new Promise(resolve => server.close(resolve)); });
beforeEach(() => { calls = []; failure = null; });
async function api(path, actor = 'ql') {
  const response = await fetch(base + path, { headers: tokens[actor] ? { Authorization: `Bearer ${tokens[actor]}` } : {} });
  return { status: response.status, body: await response.json() };
}

test('CN15: chỉ quản lý và giám đốc xem báo cáo tồn kho', async () => {
  assert.equal((await api('/bao-cao', null)).status, 401);
  assert.equal((await api('/bao-cao', 'nv')).status, 403);
  assert.equal((await api('/bao-cao', 'member')).status, 403);
  assert.deepEqual(calls, []);
});

test('CN15: quản lý chỉ xem chi nhánh mình; giám đốc chọn chi nhánh bất kỳ', async () => {
  let r = await api('/bao-cao?nguongSapHet=5&maDM=1');
  assert.equal(r.status, 200);
  assert.equal(r.body.data.SanPham[0].SapHet, 1);
  assert.deepEqual(calls[0], { maNV: 3, maCN: 1, maDM: 1, nguongSapHet: 5 });
  r = await api('/bao-cao?maCN=2');
  assert.equal(r.status, 403);
  assert.equal(r.body.error.code, '59804');
  assert.equal((await api('/bao-cao?maCN=7', 'gd')).status, 200);
  assert.deepEqual(calls.at(-1), { maNV: 1, maCN: 7, maDM: null, nguongSapHet: null });
  assert.equal((await api('/bao-cao', 'gd')).status, 400, 'giám đốc phải chọn chi nhánh');
  assert.equal((await api('/bao-cao?nguongSapHet=-1')).body.error.code, '59801');
  assert.equal((await api('/bao-cao?maCN=1&x=2')).status, 400);
});

test('CN15: lỗi SQL đổi sang mã và thông báo tiếng Việt', async () => {
  for (const [number, status] of [[59802, 404], [59803, 403], [59804, 403], [59805, 404]]) {
    failure = sqlError(number);
    const r = await api('/bao-cao?maCN=2', 'gd');
    assert.equal(r.status, status, String(number));
    assert.equal(r.body.error.code, String(number));
    assert.notEqual(r.body.error.message, 'raw SQL message');
  }
});
