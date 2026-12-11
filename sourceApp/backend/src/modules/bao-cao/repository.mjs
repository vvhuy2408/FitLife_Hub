import { rows } from '../../utils/sql-results.mjs';

export function createBaoCaoRepository(pool, sql) {
  const request = () => pool.request();

  return {
    // KB5: Lấp đầy và doanh thu chi nhánh
    async getLapDayVaDoanhThu({ MaCN, TuNgay, DenNgay, LoaiKy, MocThoiGian }) {
      const req = request()
        .input('MaCN', sql.Int, MaCN ?? null)
        .input('TuNgay', sql.Date, TuNgay ?? null)
        .input('DenNgay', sql.Date, DenNgay ?? null)
        .input('LoaiKy', sql.NVarChar(20), LoaiKy || 'NGAY')
        .input('MocThoiGian', sql.DateTime2(0), MocThoiGian ? new Date(/(?:Z|[+-]\d{2}:\d{2})$/.test(MocThoiGian) ? MocThoiGian : MocThoiGian.replace(' ', 'T') + 'Z') : null);

      const res = await req.execute('dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh');
      const hasMocThoiGian = Boolean(MocThoiGian);
      // Khi cả hai nguồn trống, SP trả hai dòng ThongBao thay vì ba tập kết quả.
      const noData = (res.recordsets || []).some(set => set.some(row => String(row.ThongBao || '').includes('[E5-02]')));
      const occupancy = hasMocThoiGian && !noData ? (res.recordsets[0] || [])[0] : null;
      const kpiLapDay = occupancy?.TyLeLapDayUocTinhPhanTram != null ? occupancy : null;
      const khungGio = noData ? [] : hasMocThoiGian ? (res.recordsets[1] || []) : (res.recordsets[0] || []);
      const doanhThu = (noData ? [] : hasMocThoiGian ? (res.recordsets[2] || []) : (res.recordsets[1] || []))
        .filter(row => row.TongDoanhThu != null && row.TongSoHoaDon != null);
      return {
        kpiLapDay,
        khungGio,
        doanhThu,
        kpiDoanhThu: doanhThu.length ? doanhThu.reduce((total, row) => ({
          TongSoHoaDon: total.TongSoHoaDon + Number(row.TongSoHoaDon),
          TongDoanhThu: total.TongDoanhThu + Number(row.TongDoanhThu),
        }), { TongSoHoaDon: 0, TongDoanhThu: 0 }) : null,
        noData,
      };
    },

    async getBranches(maCN) {
      return (await request().input('MaCN', sql.Int, maCN ?? null)
        .query('SELECT MaCN, TenCN FROM dbo.CHI_NHANH WHERE @MaCN IS NULL OR MaCN=@MaCN ORDER BY MaCN')).recordset || [];
    },

    // KB8: Báo cáo so sánh doanh thu 12 chi nhánh và gói bán chạy 6 tháng
    async get12ChiNhanh6Thang({ NgayChot }) {
      const req = request()
        .input('NgayChot', sql.Date, NgayChot ? new Date(NgayChot) : null);

      const res = await req.execute('dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang');
      const [chiNhanh = [], topGoi = []] = res.recordsets;
      return {
        tongQuan: chiNhanh.length ? {
          DoanhThuToanChuoi: chiNhanh.reduce((total, row) => total + Number(row.TongDoanhThu), 0),
          TongHoaDonToanChuoi: chiNhanh.reduce((total, row) => total + Number(row.SoHoaDon), 0),
        } : null,
        chiNhanh,
        topGoi,
      };
    },

    // KB4: Báo cáo hoa hồng tháng
    async getHoaHongThang({ Thang, Nam, MaCN, MaHLV }) {
      const req = request()
        .input('Thang', sql.Int, Thang)
        .input('Nam', sql.Int, Nam)
        .input('MaCN', sql.Int, MaCN ?? null)
        .input('MaHLV', sql.Int, MaHLV ?? null);

      const res = await req.execute('dbo.sp_BaoCaoHoaHongThang');
      return {
        tongHop: res.recordsets[0] || [],
        chiTietDieuChuyen: res.recordsets[1] || [],
        kpi: (res.recordsets[2] || [])[0] || null,
      };
    },

    // KB4: Điều chuyển nhân sự
    async dieuChuyenNhanSu({ MaNV, MaCN_Moi, NgayBatDau_Moi, MaNV_Duyet }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaCN_Moi', sql.Int, MaCN_Moi)
        .input('NgayBatDau_Moi', sql.Date, new Date(NgayBatDau_Moi))
        .input('MaNV_Duyet', sql.Int, MaNV_Duyet);

      const res = await req.execute('dbo.sp_DieuChuyenNhanSu');
      return (res.recordset || [])[0] || null;
    },

    // CN14: Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh
    async getBanChayCN14({ MaNV, MaCN, TuNgay, DenNgay, TopGoi = 5, TopSanPham = 10 }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaCN', sql.Int, MaCN ?? null)
        .input('TuNgay', sql.Date, new Date(TuNgay))
        .input('DenNgay', sql.Date, new Date(DenNgay))
        .input('TopGoi', sql.Int, TopGoi)
        .input('TopSanPham', sql.Int, TopSanPham);

      const res = await req.execute('dbo.sp_ThongKeGoiVaSanPhamBanChay');
      return {
        tongQuan: (res.recordsets[0] || [])[0] || null,
        topGoi: res.recordsets[1] || [],
        topSanPham: res.recordsets[2] || [],
      };
    },

    // CN16: Thống kê tỷ lệ phân bổ hạng hội viên
    async getPhanBoHangCN16({ MaNV, MaCN }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaCN', sql.Int, MaCN ?? null);

      const res = await req.execute('dbo.sp_ThongKePhanBoHangHoiVien');
      return {
        tongQuan: (res.recordsets[0] || [])[0] || null,
        phanBoHang: res.recordsets[1] || [],
      };
    },

    // CN18: Danh sách nhân sự và lịch sử điều chuyển
    async getNhanSuVaLichSuCN18({ MaNV, MaCN, MaNV_CanXem, CheDoXem = 'TatCa' }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaCN', sql.Int, MaCN ?? null)
        .input('MaNV_CanXem', sql.Int, MaNV_CanXem ?? null)
        .input('CheDoXem', sql.NVarChar(20), CheDoXem);

      const res = await req.execute('dbo.sp_DanhSachNhanSuVaLichSuDieuChuyen');
      return {
        tongQuan: (res.recordsets[0] || [])[0] || null,
        nhanSuHienTai: res.recordsets[1] || [],
        lichSuDieuChuyen: res.recordsets[2] || [],
      };
    },

    // CN19: Danh sách thiết bị và tình trạng bảo trì
    async getThietBiVaBaoTriCN19({ MaNV, MaCN, Loai, TrangThai }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaCN', sql.Int, MaCN ?? null)
        .input('Loai', sql.NVarChar(50), Loai ?? null)
        .input('TrangThai', sql.NVarChar(20), TrangThai ?? null);

      const res = await req.execute('dbo.sp_DanhSachThietBiVaBaoTri');
      return {
        tongQuan: (res.recordsets[0] || [])[0] || null,
        danhSachThietBi: res.recordsets[1] || [],
      };
    },

    // CN19: Cập nhật trạng thái thiết bị
    async capNhatTrangThaiThietBi({ MaNV, MaThietBi, TrangThaiMoi, NgayBaoTriGanNhat, HanBaoTriTiepTheo }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaThietBi', sql.Int, MaThietBi)
        .input('TrangThaiMoi', sql.NVarChar(20), TrangThaiMoi)
        .input('NgayBaoTriGanNhat', sql.Date, NgayBaoTriGanNhat ? new Date(NgayBaoTriGanNhat) : null)
        .input('HanBaoTriTiepTheo', sql.Date, HanBaoTriTiepTheo ? new Date(HanBaoTriTiepTheo) : null);

      const res = await req.execute('dbo.sp_CapNhatTrangThaiThietBi');
      return (res.recordset || [])[0] || null;
    },

    // Quản lý chính sách hoa hồng: Tra cứu
    async getChinhSachHoaHong({ MaNV, MaCN, LoaiGoi, NgayKhaoSat, TrangThai }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaCN', sql.Int, MaCN ?? null)
        .input('LoaiGoi', sql.NVarChar(50), LoaiGoi ?? null)
        .input('NgayKhaoSat', sql.Date, NgayKhaoSat ? new Date(NgayKhaoSat) : null)
        .input('TrangThai', sql.NVarChar(20), TrangThai ?? null);

      const res = await req.execute('dbo.sp_TraCuuChinhSachHoaHong');
      return res.recordset || [];
    },

    // Quản lý chính sách hoa hồng: Lập / Đề xuất
    async lapChinhSachHoaHong({ MaNV, MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, BanHanhNgay }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaCN', sql.Int, MaCN ?? null)
        .input('LoaiGoi', sql.NVarChar(50), LoaiGoi || 'GoiPT')
        .input('DonGia', sql.Decimal(18, 2), DonGia ?? null)
        .input('TyLeHoaHong', sql.Decimal(5, 2), TyLeHoaHong ?? null)
        .input('NgayHieuLuc', sql.Date, new Date(NgayHieuLuc))
        .input('NgayHetHieuLuc', sql.Date, NgayHetHieuLuc ? new Date(NgayHetHieuLuc) : null)
        .input('BanHanhNgay', sql.Bit, BanHanhNgay ? 1 : 0);

      const res = await req.execute('dbo.sp_LapChinhSachHoaHong');
      return res.recordset || [];
    },

    // Quản lý chính sách hoa hồng: Phê duyệt / Điều chỉnh
    async pheDuyetChinhSachHoaHong({ MaNV_Duyet, MaChinhSach, HanhDong }) {
      const req = request()
        .input('MaNV_Duyet', sql.Int, MaNV_Duyet)
        .input('MaChinhSach', sql.Int, MaChinhSach)
        .input('HanhDong', sql.NVarChar(20), HanhDong);

      const res = await req.execute('dbo.sp_PheDuyetChinhSachHoaHong');
      return (res.recordset || [])[0] || null;
    },

    // Job 01:00: Cập nhật bảng tổng hợp KB5
    async chayJobTongHopKB5({ TuNgay, DenNgay }) {
      const req = request()
        .input('TuNgay', sql.Date, TuNgay ? new Date(TuNgay) : null)
        .input('DenNgay', sql.Date, DenNgay ? new Date(DenNgay) : null);

      const res = await req.execute('dbo.sp_CapNhatBangTongHopKB5');
      return (res.recordset || [])[0] || null;
    },

    // CN18 (bổ sung): Tra cứu chuyên môn KTV Spa & lịch bảo vệ sắp tới
    async getChuyenMonKtvSpaCN18({ MaNV, MaKTV }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaKTV', sql.Int, MaKTV);

      const res = await req.execute('dbo.sp_TraCuuChuyenMonKtvSpa');
      return {
        ktv: (res.recordsets[0] || [])[0] || null,
        chuyenMon: res.recordsets[1] || [],
        lichBaoVe: res.recordsets[2] || [],
      };
    },

    // CN18 (bổ sung): Gán / gỡ chuyên môn KTV Spa (trigger 56213 bảo vệ lịch DaDat sắp tới)
    async capNhatChuyenMonKtvSpa({ MaNV, MaKTV, MaChuyenMon, HanhDong }) {
      const req = request()
        .input('MaNV', sql.Int, MaNV)
        .input('MaKTV', sql.Int, MaKTV)
        .input('MaChuyenMon', sql.Int, MaChuyenMon)
        .input('HanhDong', sql.NVarChar(20), HanhDong);

      const res = await req.execute('dbo.sp_CapNhatChuyenMonKtvSpa');
      return (res.recordset || [])[0] || null;
    },
  };
}
