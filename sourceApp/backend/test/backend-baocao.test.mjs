import assert from 'node:assert/strict';
import { after, before, beforeEach, test } from 'node:test';
import { randomBytes } from 'node:crypto';
import { createApp } from '../src/app.mjs';
import { hashToken } from '../src/middleware/auth.mjs';
import { createBaoCaoRepository } from '../src/modules/bao-cao/repository.mjs';

let server, baseUrl;
let calls = [], sqlFailure = null;
const tokens = Object.fromEntries(['gd', 'ql', 'banHang', 'hetCongTac'].map(actor => [actor, randomBytes(32).toString('base64url')]));

const fakeRepo = {
  getBranches: async (maCN) => { calls.push({ method: 'getBranches', args: maCN }); return [{ MaCN: maCN || 1, TenCN: 'Cơ sở mẫu' }]; },
  getLapDayVaDoanhThu: async (args) => {
    calls.push({ method: 'getLapDayVaDoanhThu', args });
    if (sqlFailure) throw sqlFailure;
    return {
      kpiLapDay: { SucChuaToiDa: 600, SoKhachDangTapUocTinh: 15, TyLeLapDayUocTinhPhanTram: 2.5, TrangThaiCongSuat: 'Thấp' },
      khungGio: [{ KhungGio: 0, TongLuotCheckIn: 5 }],
      doanhThu: [{ KyBaoCao: '2026-10-01 - 2026-10-31', TongDoanhThu: 150000000 }],
      kpiDoanhThu: { TongDoanhThu: 150000000 }
    };
  },
  get12ChiNhanh6Thang: async (args) => {
    calls.push({ method: 'get12ChiNhanh6Thang', args });
    if (sqlFailure) throw sqlFailure;
    return { tongQuan: { DoanhThuToanChuoi: 500000000 }, chiNhanh: [{ MaCN: 1, TenCN: 'CN1' }], topGoi: [{ MaGoi: 1, TenGoi: 'Goi1' }] };
  },
  getHoaHongThang: async (args) => {
    calls.push({ method: 'getHoaHongThang', args });
    if (sqlFailure) throw sqlFailure;
    return { tongHop: [{ MaHLV: 1, HoTenPT: 'PT A', TongHoaHong: 2000000 }], chiTietDieuChuyen: [] };
  },
  dieuChuyenNhanSu: async (args) => {
    calls.push({ method: 'dieuChuyenNhanSu', args });
    if (sqlFailure) throw sqlFailure;
    return { MaDieuChuyenMoi: 10, HoTenNhanVien: 'Nguyen Van A', TenCN_Moi: 'CN2', ThongBao: 'Thành công' };
  },
  getBanChayCN14: async (args) => {
    calls.push({ method: 'getBanChayCN14', args });
    if (sqlFailure) throw sqlFailure;
    return { tongQuan: { TongDoanhThuThuan: 100000000 }, topGoi: [{ MaGoi: 1 }], topSanPham: [{ MaSP: 1 }] };
  },
  getPhanBoHangCN16: async (args) => {
    calls.push({ method: 'getPhanBoHangCN16', args });
    if (sqlFailure) throw sqlFailure;
    return { tongQuan: { TongSoHoiVien: 100 }, phanBoHang: [{ MaHang: 1, TenHang: 'Silver', TyLePhanTram: 50 }] };
  },
  getNhanSuVaLichSuCN18: async (args) => {
    calls.push({ method: 'getNhanSuVaLichSuCN18', args });
    if (sqlFailure) throw sqlFailure;
    return { tongQuan: { TongNhanSu: 15 }, nhanSuHienTai: [{ MaNV: 1, HoTen: 'NV A' }], lichSuDieuChuyen: [] };
  },
  getChuyenMonKtvSpaCN18: async (args) => {
    calls.push({ method: 'getChuyenMonKtvSpaCN18', args });
    if (sqlFailure) throw sqlFailure;
    return {
      ktv: { MaKTV: args.MaKTV, HoTen: 'KTV Spa A', TenChiNhanhHienTai: 'CN02', TrangThaiLamViec: 'DangLamViec' },
      chuyenMon: [
        { MaChuyenMon: 1, TenChuyenMon: 'Massage thư giãn toàn thân', LoaiChuyenMon: 'Spa', DaGanChoKTV: true, SoLichSapToi: 1 },
        { MaChuyenMon: 2, TenChuyenMon: 'Massage đá nóng', LoaiChuyenMon: 'Spa', DaGanChoKTV: false, SoLichSapToi: 0 },
      ],
      lichBaoVe: [{ MaLichSpa: 99, MaChuyenMon: 1, TenChuyenMon: 'Massage thư giãn toàn thân', NgayHen: '2026-12-15', TenCa: 'Ca 17:00', GioBatDau: '17:00', GioKetThuc: '18:00', TrangThai: 'DaDat' }],
    };
  },
  capNhatChuyenMonKtvSpa: async (args) => {
    calls.push({ method: 'capNhatChuyenMonKtvSpa', args });
    if (sqlFailure) throw sqlFailure;
    return { MaKTV: args.MaKTV, MaChuyenMon: args.MaChuyenMon, HanhDong: args.HanhDong, ThongBao: 'Cập nhật thành công' };
  },
  getThietBiVaBaoTriCN19: async (args) => {
    calls.push({ method: 'getThietBiVaBaoTriCN19', args });
    if (sqlFailure) throw sqlFailure;
    return { tongQuan: { TongThietBi: 20 }, danhSachThietBi: [{ MaThietBi: 1, TenThietBi: 'Máy chạy bộ' }] };
  },
  capNhatTrangThaiThietBi: async (args) => {
    calls.push({ method: 'capNhatTrangThaiThietBi', args });
    if (sqlFailure) throw sqlFailure;
    return { MaThietBi: 1, TrangThai: 'BaoTri', ThongBao: 'Cập nhật thành công' };
  },
  getChinhSachHoaHong: async (args) => {
    calls.push({ method: 'getChinhSachHoaHong', args });
    if (sqlFailure) throw sqlFailure;
    return [{ MaChinhSach: 1, TyLeHoaHong: 10, TrangThai: 'HieuLuc' }];
  },
  lapChinhSachHoaHong: async (args) => {
    calls.push({ method: 'lapChinhSachHoaHong', args });
    if (sqlFailure) throw sqlFailure;
    return [{ MaChinhSach: 2, TrangThai: 'ChoDuyet' }];
  },
  pheDuyetChinhSachHoaHong: async (args) => {
    calls.push({ method: 'pheDuyetChinhSachHoaHong', args });
    if (sqlFailure) throw sqlFailure;
    return { MaChinhSach: 2, TrangThai: 'HieuLuc', ThongBao: 'Duyệt thành công' };
  },
  chayJobTongHopKB5: async (args) => {
    calls.push({ method: 'chayJobTongHopKB5', args });
    if (sqlFailure) throw sqlFailure;
    return { TuNgay: '2026-10-14', DenNgay: '2026-10-14', SoBanGhiDoanhThuDongBo: 12, SoBanGhiCheckInDongBo: 288 };
  }
};

before(async () => {
  const app = createApp({
    baoCaoRepository: fakeRepo,
    identities: [
      { tokenHash: hashToken(tokens.gd), role: 'GiamDoc', maNV: 1 },
      { tokenHash: hashToken(tokens.ql), role: 'QuanLy', maNV: 5, maCN: 2 },
      { tokenHash: hashToken(tokens.banHang), role: 'NhanVienBanHang', maNV: 9, maCN: 2 },
      { tokenHash: hashToken(tokens.hetCongTac), role: 'QuanLy', maNV: 15, maCN: 2 },
    ],
    sessionRepository: { getSession: async p => p.maNV === 15 ? null : { role: p.role, MaNV: p.maNV, MaCN: p.maCN ?? 1 } },
  });

  server = await new Promise((resolve) => {
    const listener = app.listen(0, '127.0.0.1', () => resolve(listener));
  });
  baseUrl = `http://127.0.0.1:${server.address().port}/api`;
});

after(async () => {
  server.closeAllConnections();
  await new Promise((resolve) => server.close(resolve));
});

beforeEach(() => {
  calls = [];
  sqlFailure = null;
});

async function api(path, { actor = 'gd', method = 'GET', body, legacy = false } = {}) {
  const response = await fetch(`${baseUrl}${legacy ? '' : '/bao-cao'}${path}`, {
    method,
    headers: {
      ...(actor ? { authorization: `Bearer ${tokens[actor] || 'wrong-token'}` } : {}),
      ...(body !== undefined ? { 'content-type': 'application/json' } : {})
    },
    ...(body !== undefined ? { body: JSON.stringify(body) } : {})
  });
  return { status: response.status, body: await response.json() };
}

test('1. KB5: GET /lap-day-doanh-thu trả đúng cấu trúc KPI và mốc thời gian', async () => {
  const res = await api('/lap-day-doanh-thu?MaCN=1&TuNgay=2026-10-01&DenNgay=2026-10-31');
  assert.equal(res.status, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.kpiLapDay.TrangThaiCongSuat, 'Thấp');
  assert.equal(calls[0].method, 'getLapDayVaDoanhThu');
  assert.equal(calls[0].args.MaCN, 1);
});

test('2. KB8: GET /12-chi-nhanh-6-thang trả đúng tổng quan và 12 chi nhánh', async () => {
  const res = await api('/12-chi-nhanh-6-thang?NgayChot=2026-10-31');
  assert.equal(res.status, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.tongQuan.DoanhThuToanChuoi, 500000000);
  assert.equal(calls[0].method, 'get12ChiNhanh6Thang');
});

test('KB8: repository đọc bảng chi nhánh và xếp hạng gói theo thứ tự SQL trả về', async () => {
  const chiNhanh = [{ MaCN: 1, SoHoaDon: 2, TongDoanhThu: 180000 }, { MaCN: 2, SoHoaDon: 1, TongDoanhThu: 20000 }];
  const topGoi = [{ MaGoi: 1, TongSoLuongBan: 3 }];
  const request = {
    input() { return this; },
    async execute(procedure) {
      assert.equal(procedure, 'dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang');
      return { recordsets: [chiNhanh, topGoi] };
    },
  };
  const repository = createBaoCaoRepository({ request: () => request }, { Date: Symbol('Date') });
  assert.deepEqual(await repository.get12ChiNhanh6Thang({ NgayChot: '2026-11-27' }), {
    tongQuan: { DoanhThuToanChuoi: 200000, TongHoaDonToanChuoi: 3 }, chiNhanh, topGoi,
  });
});

test('3. KB4: GET /hoa-hong-thang trả danh sách tổng hợp HLV', async () => {
  const res = await api('/hoa-hong-thang?Thang=10&Nam=2026&MaCN=1');
  assert.equal(res.status, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.tongHop.length, 1);
  assert.equal(calls[0].args.Thang, 10);
});

test('4. KB4: POST /nhan-su/dieu-chuyen chuyển chi nhánh thành công', async () => {
  const payload = { MaNV: 10, MaCN_Moi: 2, NgayBatDau_Moi: '2026-11-01', MaNV_Duyet: 1 };
  const res = await api('/nhan-su/dieu-chuyen', { method: 'POST', body: payload });
  assert.equal(res.status, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.data.TenCN_Moi, 'CN2');
});

test('KB8 từ chối thiếu token, token sai, vai trò bán hàng và quản lý chi nhánh', async () => {
  for (const [actor, status] of [[null, 401], ['invalid', 401], ['banHang', 403], ['ql', 403]]) {
    assert.equal((await api('/12-chi-nhanh-6-thang', { actor })).status, status);
  }
  assert.deepEqual(calls, []);
});

test('Báo cáo dùng mã nhân sự và chi nhánh của phiên quản lý đã xác thực', async () => {
  assert.equal((await api('/lap-day-doanh-thu?MaCN=1', { actor: 'ql' })).status, 403);
  assert.equal((await api('/hoa-hong-thang?MaCN=1', { actor: 'ql' })).status, 403);
  assert.equal((await api('/ban-chay', { actor: 'hetCongTac' })).status, 403);
  assert.deepEqual(calls, []);
  const session = await api('/session', { actor: 'ql' });
  assert.deepEqual(session.body.data, { role: 'QuanLy', MaNV: 5, MaCN: 2 });
  assert.equal((await api('/ban-chay?MaNV=1', { actor: 'ql' })).status, 200);
  assert.equal(calls[0].args.MaNV, 5);
  assert.equal(calls[0].args.MaCN, 2);
});

test('Đường dẫn cũ và mới đều kiểm tra quyền điều chuyển và lấy người duyệt từ token', async () => {
  const body = { MaNV: 10, MaCN_Moi: 3, NgayBatDau_Moi: '2026-11-01', MaNV_Duyet: 999 };
  for (const legacy of [false, true]) {
    assert.equal((await api('/nhan-su', { actor: null, legacy })).status, 401);
    assert.equal((await api('/nhan-su?MaCN=3', { actor: 'ql', legacy })).status, 403);
    for (const [actor, status] of [[null, 401], ['banHang', 403], ['ql', 403]]) {
      assert.equal((await api('/nhan-su/dieu-chuyen', { method: 'POST', body, legacy, actor })).status, status);
    }
    assert.equal((await api('/nhan-su/dieu-chuyen', { method: 'POST', body, legacy })).status, 200);
    assert.deepEqual(calls.at(-1).args, { ...body, MaNV_Duyet: 1 });
  }
  assert.equal(calls.length, 2);
});

test('Quản lý chi nhánh không thể duyệt chính sách hoặc chạy job toàn chuỗi', async () => {
  for (const path of ['/chinh-sach-hoa-hong/duyet', '/tong-hop-kb5']) {
    assert.equal((await api(path, { method: 'POST', body: {}, actor: 'ql' })).status, 403);
  }
  assert.deepEqual(calls, []);
});

test('5. CN14: GET /ban-chay xếp hạng top gói và sản phẩm', async () => {
  const res = await api('/ban-chay?MaCN=1&TuNgay=2026-10-01&DenNgay=2026-10-31');
  assert.equal(res.status, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.topGoi.length, 1);
  assert.equal(calls[0].args.MaNV, 1); // lấy từ principal giám đốc
});

test('6. CN16: GET /phan-bo-hang trả tỷ lệ hội viên 3 hạng', async () => {
  const res = await api('/phan-bo-hang?MaCN=1');
  assert.equal(res.status, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.phanBoHang.length, 1);
});

test('7. CN18: GET /nhan-su-dieu-chuyen xem nhân sự và lịch sử luân chuyển', async () => {
  const res = await api('/nhan-su-dieu-chuyen?MaCN=1&CheDoXem=TatCa');
  assert.equal(res.status, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.nhanSuHienTai.length, 1);
});

test('8. CN19: GET /thiet-bi và POST /thiet-bi/cap-nhat', async () => {
  const list = await api('/thiet-bi?MaCN=1');
  assert.equal(list.status, 200);
  assert.equal(list.body.success, true);
  assert.equal(list.body.danhSachThietBi.length, 1);

  const update = await api('/thiet-bi/cap-nhat', {
    method: 'POST',
    body: { MaThietBi: 1, TrangThaiMoi: 'BaoTri', NgayBaoTriGanNhat: '2026-11-20', HanBaoTriTiepTheo: '2026-12-20' }
  });
  assert.equal(update.status, 200);
  assert.equal(update.body.success, true);
});

test('9. Chính sách hoa hồng: tra cứu, lập và duyệt', async () => {
  const list = await api('/chinh-sach-hoa-hong?MaCN=1');
  assert.equal(list.status, 200);
  assert.equal(list.body.data.length, 1);

  const create = await api('/chinh-sach-hoa-hong/lap', {
    method: 'POST',
    body: { MaCN: 1, LoaiGoi: 'GoiPT', TyLeHoaHong: 12.5, NgayHieuLuc: '2026-12-01', BanHanhNgay: false }
  });
  assert.equal(create.status, 200);

  const approve = await api('/chinh-sach-hoa-hong/duyet', {
    method: 'POST',
    body: { MaChinhSach: 2, HanhDong: 'Duyet' }
  });
  assert.equal(approve.status, 200);
  assert.equal(approve.body.data.TrangThai, 'HieuLuc');
});

test('10. Job tổng hợp: POST /tong-hop-kb5', async () => {
  const res = await api('/tong-hop-kb5', { method: 'POST', body: { TuNgay: '2026-10-14', DenNgay: '2026-10-14' } });
  assert.equal(res.status, 200);
  assert.equal(res.body.success, true);
  assert.equal(res.body.data.SoBanGhiDoanhThuDongBo, 12);
});

test('11. Xử lý lỗi SQL: bảo toàn mã lỗi nghiệp vụ và thông báo tiếng Việt', async () => {
  sqlFailure = { number: 54014, message: 'Quản lý chi nhánh chỉ được quyền xem thống kê của chi nhánh mình đang công tác.' };
  const res = await api('/ban-chay?MaCN=2', { actor: 'ql' });
  assert.equal(res.status, 400);
  assert.equal(res.body.success, false);
  assert.equal(res.body.code, '54014');
  assert.equal(res.body.message, 'Quản lý chi nhánh chỉ được quyền xem thống kê của chi nhánh mình đang công tác.');
  assert.equal(res.body.error.code, '54014');
});


test('KB5 sums every revenue period and distinguishes the no-data result shape from real zero values', async () => {
  let recordsets;
  const request = { input() { return this; }, async execute() { return { recordsets }; } };
  const sql = { Int: 1, Date: 2, NVarChar: () => 3, DateTime2: () => 4 };
  const repo = createBaoCaoRepository({ request: () => request }, sql);
  recordsets = [[{ TyLeLapDayUocTinhPhanTram: 0 }], [], [
    { TongSoHoaDon: 2, TongDoanhThu: 100000 }, { TongSoHoaDon: 3, TongDoanhThu: 250000 },
  ]];
  let result = await repo.getLapDayVaDoanhThu({ MocThoiGian: '2026-12-03 14:00:00' });
  assert.deepEqual(result.kpiDoanhThu, { TongSoHoaDon: 5, TongDoanhThu: 350000 });
  assert.equal(result.kpiLapDay.TyLeLapDayUocTinhPhanTram, 0);
  recordsets = [[{ ThongBao: '[E5-02] Không có dữ liệu' }], [{ ThongBao: '[E5-02] Không có dữ liệu' }]];
  result = await repo.getLapDayVaDoanhThu({ MocThoiGian: '2026-12-03 14:00:00' });
  assert.equal(result.noData, true); assert.equal(result.kpiLapDay, null); assert.equal(result.kpiDoanhThu, null);
  assert.deepEqual(result.doanhThu, []); assert.deepEqual(result.khungGio, []);
  recordsets = [[], [{ TongSoHoaDon: 0, TongDoanhThu: 0 }]];
  result = await repo.getLapDayVaDoanhThu({});
  assert.equal(result.noData, false); assert.deepEqual(result.kpiDoanhThu, { TongSoHoaDon: 0, TongDoanhThu: 0 });
});

test('Branch catalogue is scoped by the authenticated role, ignoring a forged manager branch', async () => {
  assert.equal((await api('/chi-nhanh', { actor: 'gd' })).status, 200);
  assert.equal(calls.at(-1).args, null);
  assert.equal((await api('/chi-nhanh?MaCN=12', { actor: 'ql' })).status, 200);
  assert.equal(calls.at(-1).args, 2);
  assert.equal((await api('/chi-nhanh', { actor: 'banHang' })).status, 403);
});

test('CN18 bổ sung: tra cứu và cập nhật chuyên môn KTV Spa, bảo toàn lỗi 56213 bảo vệ lịch đã đặt', async () => {
  const view = await api('/nhan-su/7/chuyen-mon-spa', { actor: 'ql' });
  assert.equal(view.status, 200);
  assert.equal(view.body.success, true);
  assert.equal(view.body.chuyenMon.length, 2);
  assert.equal(view.body.lichBaoVe.length, 1);
  assert.deepEqual(calls.at(-1).args, { MaNV: 5, MaKTV: 7 });

  const invalid = await api('/nhan-su/7/chuyen-mon-spa', {
    method: 'POST', actor: 'ql', body: { MaChuyenMon: 1, HanhDong: 'XoaHet' }
  });
  assert.equal(invalid.status, 400);

  const add = await api('/nhan-su/7/chuyen-mon-spa', {
    method: 'POST', actor: 'ql', body: { MaChuyenMon: 2, HanhDong: 'Them' }
  });
  assert.equal(add.status, 200);
  assert.deepEqual(calls.at(-1).args, { MaNV: 5, MaKTV: 7, MaChuyenMon: 2, HanhDong: 'Them' });

  sqlFailure = { number: 56213, message: 'Phải xử lý lịch Spa sắp tới trước khi thu hồi phân công.' };
  const blocked = await api('/nhan-su/7/chuyen-mon-spa', {
    method: 'POST', actor: 'ql', body: { MaChuyenMon: 1, HanhDong: 'Go' }
  });
  assert.equal(blocked.status, 400);
  assert.equal(blocked.body.code, '56213');
  assert.equal(blocked.body.message, 'Phải xử lý lịch Spa sắp tới trước khi thu hồi phân công.');
});
