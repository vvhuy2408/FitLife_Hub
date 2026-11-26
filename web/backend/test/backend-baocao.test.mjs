import assert from 'node:assert/strict';
import { after, before, beforeEach, test } from 'node:test';
import express from 'express';
import { createBaoCaoRouter } from '../src/modules/bao-cao/router.mjs';

let server, baseUrl;
let calls = [], sqlFailure = null;

const fakeRepo = {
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
  const app = express();
  app.use(express.json({ limit: '32kb' }));
  app.use('/api/bao-cao', createBaoCaoRouter({
    repository: fakeRepo,
    authenticate(req, _res, next) {
      if (req.headers.authorization === 'Bearer gd') req.principal = { role: 'GiamDoc', maNV: 1 };
      if (req.headers.authorization === 'Bearer ql') req.principal = { role: 'QuanLy', maNV: 5, maCN: 2 };
      next();
    }
  }));

  server = await new Promise((resolve) => {
    const listener = app.listen(0, '127.0.0.1', () => resolve(listener));
  });
  baseUrl = `http://127.0.0.1:${server.address().port}/api/bao-cao`;
});

after(async () => {
  server.closeAllConnections();
  await new Promise((resolve) => server.close(resolve));
});

beforeEach(() => {
  calls = [];
  sqlFailure = null;
});

async function api(path, { actor = 'gd', method = 'GET', body } = {}) {
  const response = await fetch(`${baseUrl}${path}`, {
    method,
    headers: {
      ...(actor ? { authorization: `Bearer ${actor}` } : {}),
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
