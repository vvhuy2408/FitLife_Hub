// ================================================================
// FILE: src/mock/index.js
// Dữ liệu mock chung cho toàn bộ ứng dụng demo FitLife Hub
// Khớp 100% với cấu trúc JSON trả về từ Stored Procedure T-SQL
// ================================================================

export const MOCK_HOI_VIEN = {
  MaHV: 6,
  HoTen: 'Trần Minh Hùng',
  SDT: '0901234567',
  CCCD: '001234567890',
  MaCN: 1,
  TenCN: 'FitLife Quận 1',
  Hang: 'Gold',
  Diem: 1240,
  TrangThaiThe: 'DangHoatDong',
}

export const MOCK_GOI_DICH_VU = [
  { MaGoi: 1, TenGoi: 'Trọn Gói 3 Tháng', LoaiGoi: 'TronGoi', ThoiHanThang: 3, SoBuoiPT: null, GiaTien: 1200000 },
  { MaGoi: 2, TenGoi: 'Trọn Gói 6 Tháng', LoaiGoi: 'TronGoi', ThoiHanThang: 6, SoBuoiPT: null, GiaTien: 2100000 },
  { MaGoi: 3, TenGoi: 'Trọn Gói 12 Tháng', LoaiGoi: 'TronGoi', ThoiHanThang: 12, SoBuoiPT: null, GiaTien: 3600000 },
  { MaGoi: 4, TenGoi: 'Gói PT 10 Buổi', LoaiGoi: 'PT', ThoiHanThang: 3, SoBuoiPT: 10, GiaTien: 2500000 },
  { MaGoi: 5, TenGoi: 'Gói PT 20 Buổi', LoaiGoi: 'PT', ThoiHanThang: 6, SoBuoiPT: 20, GiaTien: 4500000 },
  { MaGoi: 6, TenGoi: 'Gói Spa VIP', LoaiGoi: 'Spa', ThoiHanThang: 3, SoBuoiPT: null, GiaTien: 1800000 },
  { MaGoi: 7, TenGoi: 'Vé Spa Lẻ', LoaiGoi: 'VeSpaLe', ThoiHanThang: null, SoBuoiPT: null, GiaTien: 150000 },
]

export const MOCK_DANG_KY = [
  {
    MaDK: 8, MaGoi: 1, TenGoi: 'Trọn Gói 3 Tháng', MaCN: 1, TenCN: 'FitLife Quận 1',
    NgayBatDau: '2026-11-14', NgayHetHan: '2027-02-14',
    SoBuoiConLai: null, SoBuoiDaDat: 0, SoBuoiKhaDung: 0, TrangThai: 'DangHoatDong',
  },
  {
    MaDK: 6, MaGoi: 4, TenGoi: 'Gói PT 10 Buổi', MaCN: 1, TenCN: 'FitLife Quận 1',
    NgayBatDau: '2026-10-01', NgayHetHan: '2027-01-01',
    SoBuoiConLai: 7, SoBuoiDaDat: 2, SoBuoiKhaDung: 7, TrangThai: 'DangHoatDong',
  },
]

export const MOCK_VOUCHER = [
  { MaDoi: 1, TenUuDai: 'Giảm 10% tháng sinh nhật', GiaTriGiam: 120000, HanSuDung: '2026-12-31', LoaiGiam: 'PhanTram', GiaTri: 10 },
  { MaDoi: 2, TenUuDai: 'Voucher 200k tân hội viên', GiaTriGiam: 200000, HanSuDung: '2026-11-30', LoaiGiam: 'CoDinh', GiaTri: 200000 },
]

export const MOCK_CHECK_IN_LOG = [
  { MaCheckIn: '9', MaHV: 6, TenHoiVien: 'Trần Minh Hùng', MaThietBi: 1, GioVaoUTC: '2026-11-21T10:51:15Z', MaKetQua: 'OK' },
  { MaCheckIn: '8', MaHV: 3, TenHoiVien: 'Lê Thị Bảo', MaThietBi: 1, GioVaoUTC: '2026-11-21T09:30:00Z', MaKetQua: 'OK' },
  { MaCheckIn: '7', MaHV: 5, TenHoiVien: 'Nguyễn Văn Dũng', MaThietBi: 2, GioVaoUTC: '2026-11-21T09:12:00Z', MaKetQua: 'OK' },
]

export const MOCK_LICH_HEN_PT = [
  {
    MaLichHen: 1, MaDK: 6, MaHLV: 77704, TenHLV: 'Võ Văn Thắng',
    NgayTap: '2026-11-22', MaCa: 2, TenCa: 'Buổi chiều', GioBatDau: '14:00', GioKetThuc: '15:30',
    TrangThai: 'DaDat', SoBuoiConLai: 7,
  },
  {
    MaLichHen: 2, MaDK: 6, MaHLV: 77704, TenHLV: 'Võ Văn Thắng',
    NgayTap: '2026-11-15', MaCa: 1, TenCa: 'Buổi sáng', GioBatDau: '08:00', GioKetThuc: '09:30',
    TrangThai: 'HoanThanh', SoBuoiConLai: 8,
  },
]

export const MOCK_BUOI_TAP = [
  {
    MaBuoiTap: 101, MaLichHen: 2, NgayTap: '2026-11-15',
    TenHLV: 'Võ Văn Thắng', TenHoiVien: 'Trần Minh Hùng',
    NoiDungTap: 'Tập tay và vai', GhiChuTienDo: 'Tốt, tăng tạ 2kg',
    TrangThai: 'DaHoanThanh', DaDanhGia: 0,
  },
]

export const MOCK_INBODY = [
  {
    MaInBody: 11, MaBuoiTap: 101, NgayDo: '2026-11-15',
    ChieuCao: 172, CanNang: 71.5, TyLeMoPBF: 18.3,
    KhoiLuongCoSMM: 33.2, BMI: 24.2, GhiChu: 'Tốt',
  },
]

export const MOCK_12_CHI_NHANH = [
  { MaCN: 1,  TenCN: 'FitLife Quận 1',    SoHoaDon: 142, TongDoanhThu: 285000000, TyTrong: 18.5, XepHangDoanhThu: 1  },
  { MaCN: 2,  TenCN: 'FitLife Quận 7',    SoHoaDon: 128, TongDoanhThu: 251000000, TyTrong: 16.3, XepHangDoanhThu: 2  },
  { MaCN: 3,  TenCN: 'FitLife Bình Thạnh',SoHoaDon: 115, TongDoanhThu: 221000000, TyTrong: 14.4, XepHangDoanhThu: 3  },
  { MaCN: 4,  TenCN: 'FitLife Gò Vấp',   SoHoaDon: 103, TongDoanhThu: 198000000, TyTrong: 12.9, XepHangDoanhThu: 4  },
  { MaCN: 5,  TenCN: 'FitLife Tân Bình',  SoHoaDon: 97,  TongDoanhThu: 185000000, TyTrong: 12.0, XepHangDoanhThu: 5  },
  { MaCN: 6,  TenCN: 'FitLife Phú Nhuận', SoHoaDon: 89,  TongDoanhThu: 169000000, TyTrong: 11.0, XepHangDoanhThu: 6  },
  { MaCN: 7,  TenCN: 'FitLife Thủ Đức',  SoHoaDon: 76,  TongDoanhThu: 142000000, TyTrong: 9.2,  XepHangDoanhThu: 7  },
  { MaCN: 8,  TenCN: 'FitLife Quận 10',  SoHoaDon: 61,  TongDoanhThu: 112000000, TyTrong: 7.3,  XepHangDoanhThu: 8  },
  { MaCN: 9,  TenCN: 'FitLife Quận 3',   SoHoaDon: 54,  TongDoanhThu: 98000000,  TyTrong: 6.4,  XepHangDoanhThu: 9  },
  { MaCN: 10, TenCN: 'FitLife Hóc Môn',  SoHoaDon: 43,  TongDoanhThu: 76000000,  TyTrong: 4.9,  XepHangDoanhThu: 10 },
  { MaCN: 11, TenCN: 'FitLife Bình Dương',SoHoaDon: 31, TongDoanhThu: 55000000,  TyTrong: 3.6,  XepHangDoanhThu: 11 },
  { MaCN: 12, TenCN: 'FitLife Long An',  SoHoaDon: 18,  TongDoanhThu: 45000000,  TyTrong: 2.9,  XepHangDoanhThu: 12 },
]

export const MOCK_TOP_GOI = [
  { MaGoi: 3, TenGoi: 'Trọn Gói 12 Tháng', TongSoLuongBan: 203, TongDoanhThuGoi: 730800000, XepHangSoLuong: 1, XepHangDoanhThu: 1, TopSoLuong: true, TopDoanhThu: true },
  { MaGoi: 2, TenGoi: 'Trọn Gói 6 Tháng',  TongSoLuongBan: 187, TongDoanhThuGoi: 392700000, XepHangSoLuong: 2, XepHangDoanhThu: 3, TopSoLuong: false, TopDoanhThu: false },
  { MaGoi: 5, TenGoi: 'Gói PT 20 Buổi',    TongSoLuongBan: 134, TongDoanhThuGoi: 603000000, XepHangSoLuong: 3, XepHangDoanhThu: 2, TopSoLuong: false, TopDoanhThu: false },
  { MaGoi: 1, TenGoi: 'Trọn Gói 3 Tháng',  TongSoLuongBan: 112, TongDoanhThuGoi: 134400000, XepHangSoLuong: 4, XepHangDoanhThu: 5, TopSoLuong: false, TopDoanhThu: false },
  { MaGoi: 4, TenGoi: 'Gói PT 10 Buổi',    TongSoLuongBan: 98,  TongDoanhThuGoi: 245000000, XepHangSoLuong: 5, XepHangDoanhThu: 4, TopSoLuong: false, TopDoanhThu: false },
]

export const MOCK_CHECKIN_KHUNG_GIO = Array.from({ length: 24 }, (_, h) => ({
  KhungGio: h,
  KhungGioHienThi: `${String(h).padStart(2,'0')}:00`,
  TrungBinhLuotMoiNgay: [0,0,1,0,0,2,8,22,38,45,41,36,28,24,30,38,52,61,74,68,52,35,18,6][h],
  SoKhachCoMatDongThoiUocTinh: Math.round([0,0,1,0,0,2,8,22,38,45,41,36,28,24,30,38,52,61,74,68,52,35,18,6][h] * 1.5),
  TyLeLapDayUocTinhPhanTram: parseFloat(([0,0,1,0,0,2,8,22,38,45,41,36,28,24,30,38,52,61,74,68,52,35,18,6][h] * 1.5 / 600 * 100).toFixed(2)),
}))

export const MOCK_HOA_HONG = [
  { MaHLV: 77704, HoTenPT: 'Võ Văn Thắng', MaCN: 1, TenChiNhanh: 'FitLife Quận 1', SoBuoiHoanThanh: 5, TongHoaHong: 500000, HoaHongTrungBinhBuoi: 100000 },
  { MaHLV: 77704, HoTenPT: 'Võ Văn Thắng', MaCN: 2, TenChiNhanh: 'FitLife Quận 7', SoBuoiHoanThanh: 5, TongHoaHong: 750000, HoaHongTrungBinhBuoi: 150000 },
]

export const MOCK_NHAN_SU = [
  { MaNV: 77704, HoTen: 'Võ Văn Thắng', ChucVu: 'HLV', MaCN_HienTai: 1, TenCN_HienTai: 'FitLife Quận 1', NgayBatDauKyHienTai: '2026-01-15' },
  { MaNV: 77705, HoTen: 'Lê Minh Trí',  ChucVu: 'HLV', MaCN_HienTai: 2, TenCN_HienTai: 'FitLife Quận 7', NgayBatDauKyHienTai: '2026-03-01' },
]

export const MOCK_CA_TRONG = [
  { MaHLV: 77704, HoTen: 'Võ Văn Thắng', MaCa: 1, TenCa: 'Buổi sáng', GioBatDau: '08:00', GioKetThuc: '09:30', ConTrong: true },
  { MaHLV: 77704, HoTen: 'Võ Văn Thắng', MaCa: 3, TenCa: 'Buổi tối', GioBatDau: '18:00', GioKetThuc: '19:30', ConTrong: true },
  { MaHLV: 77705, HoTen: 'Lê Minh Trí',  MaCa: 2, TenCa: 'Buổi chiều', GioBatDau: '14:00', GioKetThuc: '15:30', ConTrong: true },
]

export const MOCK_BAN_CHAY_CN14 = {
  tongQuan: { TongSoHoaDon: 142, TongDoanhThuThuan: 285000000, TongSoGoiDaBan: 85, TongSoSanPhamDaBan: 198 },
  topGoi: [
    { XepHang: 1, MaGoi: 3, TenGoi: 'Trọn Gói 12 Tháng', LoaiGoi: 'TronGoi', GiaNiemYet: 3600000, TongSoLuongBan: 35, TongDoanhThuThuan: 126000000, DoanhThuTrungBinhMoiLuot: 3600000 },
    { XepHang: 2, MaGoi: 5, TenGoi: 'Gói PT 20 Buổi', LoaiGoi: 'PT', GiaNiemYet: 4500000, TongSoLuongBan: 28, TongDoanhThuThuan: 126000000, DoanhThuTrungBinhMoiLuot: 4500000 },
    { XepHang: 3, MaGoi: 2, TenGoi: 'Trọn Gói 6 Tháng', LoaiGoi: 'TronGoi', GiaNiemYet: 2100000, TongSoLuongBan: 22, TongDoanhThuThuan: 46200000, DoanhThuTrungBinhMoiLuot: 2100000 },
  ],
  topSanPham: [
    { XepHang: 1, MaSP: 101, TenSP: 'Whey Protein Isolate 2kg', TenDanhMuc: 'Thực phẩm bổ sung', GiaNiemYet: 1450000, TongSoLuongBan: 64, TongDoanhThuThuan: 92800000, DoanhThuTrungBinhMoiSP: 1450000 },
    { XepHang: 2, MaSP: 102, TenSP: 'BCAA Phục Hồi 300g', TenDanhMuc: 'Thực phẩm bổ sung', GiaNiemYet: 650000, TongSoLuongBan: 45, TongDoanhThuThuan: 29250000, DoanhThuTrungBinhMoiSP: 650000 },
    { XepHang: 3, MaSP: 105, TenSP: 'Bình lắc giữ nhiệt FitLife 700ml', TenDanhMuc: 'Phụ kiện', GiaNiemYet: 180000, TongSoLuongBan: 38, TongDoanhThuThuan: 6840000, DoanhThuTrungBinhMoiSP: 180000 },
  ],
};

export const MOCK_PHAN_BO_HANG_CN16 = {
  tongQuan: { PhamViThongKe: 'Toàn hệ thống (12 chi nhánh)', TongSoHoiVienLoyalty: 36000, TongDiemTichLuy: 18540000, DiemTrungBinhMoiHoiVien: 515.0 },
  phanBoHang: [
    { MaHang: 1, TenHang: 'Silver', ChiTieuTu: 0, ChiTieuDen: 5000000, HeSoTichDiem: 1.0, UuDaiGiamGia: 0, SoLuongHoiVien: 21600, TyLePhanTram: 60.00, TongDiemTichLuyHang: 4320000, DiemTrungBinhHang: 200.0 },
    { MaHang: 2, TenHang: 'Gold', ChiTieuTu: 5000001, ChiTieuDen: 20000000, HeSoTichDiem: 1.5, UuDaiGiamGia: 5, SoLuongHoiVien: 10800, TyLePhanTram: 30.00, TongDiemTichLuyHang: 8640000, DiemTrungBinhHang: 800.0 },
    { MaHang: 3, TenHang: 'Platinum', ChiTieuTu: 20000001, ChiTieuDen: 999999999, HeSoTichDiem: 2.0, UuDaiGiamGia: 10, SoLuongHoiVien: 3600, TyLePhanTram: 10.00, TongDiemTichLuyHang: 5580000, DiemTrungBinhHang: 1550.0 },
  ],
};

export const MOCK_NHAN_SU_LICH_SU_CN18 = {
  tongQuan: { PhamViTraCuu: 'FitLife Quận 1', TongNhanSuHienTai: 28, SoLuongPT: 12, SoLuongKTVSpa: 6, SoLuongLeTan: 8, SoLuongQuanLy: 2, SoLuongKhac: 0 },
  nhanSuHienTai: [
    { MaNV: 77704, HoTen: 'Võ Văn Thắng', GioiTinh: 'Nam', NgaySinh: '1996-08-14', Sdt: '0909123456', Email: 'thang.vo@fitlife.vn', ChucVu: 'PT', TenChiNhanhHienTai: 'FitLife Quận 1', NgayVaoLam: '2025-01-15', LuongCoBan: 12000000, NgayBatDauTaiCNHienTai: '2026-10-15', SoNgayCongTacTaiCN: 41, NguoiDuyetDieuChuyenGannhat: 'Ban Giám đốc' },
    { MaNV: 2, HoTen: 'Lê Văn Quản Lý', GioiTinh: 'Nam', NgaySinh: '1990-03-20', Sdt: '0909888111', Email: 'quanly.q1@fitlife.vn', ChucVu: 'QuanLy', TenChiNhanhHienTai: 'FitLife Quận 1', NgayVaoLam: '2024-06-01', LuongCoBan: 25000000, NgayBatDauTaiCNHienTai: '2024-06-01', SoNgayCongTacTaiCN: 908, NguoiDuyetDieuChuyenGannhat: 'Ban Giám đốc' },
  ],
  lichSuDieuChuyen: [
    { MaDieuChuyen: 101, MaNV: 77704, HoTenNV: 'Võ Văn Thắng', ChucVu: 'PT', MaChiNhanh: 1, TenChiNhanh: 'FitLife Quận 1', NgayBatDau: '2026-10-15', NgayKetThuc: null, LaBanGhiDangMo: 1, SoNgayCongTacTrongKy: 41, HoTenNguoiDuyet: 'Trần Ban Giám Đốc', TrangThaiGiaiDoan: 'Đang công tác tại đây', PhanLoaiLichSu: 'HienTai' },
    { MaDieuChuyen: 92, MaNV: 77704, HoTenNV: 'Võ Văn Thắng', ChucVu: 'PT', MaChiNhanh: 2, TenChiNhanh: 'FitLife Quận 7', NgayBatDau: '2026-01-15', NgayKetThuc: '2026-10-14', LaBanGhiDangMo: 0, SoNgayCongTacTrongKy: 272, HoTenNguoiDuyet: 'Trần Ban Giám Đốc', TrangThaiGiaiDoan: 'Giai đoạn công tác trước', PhanLoaiLichSu: 'ChiNhanhKhac' },
  ],
};

export const MOCK_THIET_BI_CN19 = {
  tongQuan: { PhamViThongKe: 'FitLife Quận 1', TongSoThietBi: 45, SoThietBiDangHoatDong: 42, SoThietBiDangBaoTri: 2, SoThietBiBiHong: 1, SoLuongMayTap: 36, SoLuongThietBiCong: 6, SoLuongKhac: 3, SoThietBiQuaHanBaoTri: 1, SoThietBiSapDenHanBaoTri: 3 },
  danhSachThietBi: [
    { MaThietBi: 1, TenThietBi: 'Cổng kiểm soát thẻ từ QR #1', TenChiNhanh: 'FitLife Quận 1', LoaiThietBi: 'ThietBiCong', TrangThaiHoatDong: 'DangHoatDong', NgayBaoTriGanNhat: '2026-09-01', HanBaoTriTiepTheo: '2026-12-01', CanhBaoBaoTri: 'Bình thường', MucDoUuTienBaoTri: 0 },
    { MaThietBi: 2, TenThietBi: 'Máy chạy bộ Matrix T70', TenChiNhanh: 'FitLife Quận 1', LoaiThietBi: 'MayTap', TrangThaiHoatDong: 'BaoTri', NgayBaoTriGanNhat: '2026-10-01', HanBaoTriTiepTheo: '2026-11-20', CanhBaoBaoTri: 'Đang trong quy trình bảo trì', MucDoUuTienBaoTri: 2 },
    { MaThietBi: 5, TenThietBi: 'Máy ép ngực đa năng LifeFitness', TenChiNhanh: 'FitLife Quận 1', LoaiThietBi: 'MayTap', TrangThaiHoatDong: 'Hong', NgayBaoTriGanNhat: '2026-08-15', HanBaoTriTiepTheo: '2026-11-10', CanhBaoBaoTri: 'Hư hỏng nghiêm trọng - Cần thay thế/sửa gấp', MucDoUuTienBaoTri: 3 },
    { MaThietBi: 8, TenThietBi: 'Máy đạp xe có tựa lưng Technogym', TenChiNhanh: 'FitLife Quận 1', LoaiThietBi: 'MayTap', TrangThaiHoatDong: 'DangHoatDong', NgayBaoTriGanNhat: '2026-08-25', HanBaoTriTiepTheo: '2026-11-28', CanhBaoBaoTri: 'Sắp đến hạn bảo trì (trong 7 ngày)', MucDoUuTienBaoTri: 1 },
  ],
};

export const MOCK_CHINH_SACH_HOA_HONG = [
  { MaChinhSach: 1, MaChiNhanh: 1, TenChiNhanh: 'FitLife Quận 1', LoaiGoi: 'GoiPT', DonGiaHoaHong: null, TyLeHoaHongPhanTram: 10.0, NgayHieuLuc: '2026-01-01', NgayHetHieuLuc: null, TrangThai: 'HieuLuc', HoTenNguoiDuyet: 'Ban Giám đốc', TinhTrangHieuLucKhaoSat: 'Đang có hiệu lực áp dụng', HinhThucHoaHong: 'Theo tỷ lệ gói (10%)' },
  { MaChinhSach: 2, MaChiNhanh: 2, TenChiNhanh: 'FitLife Quận 7', LoaiGoi: 'GoiPT', DonGiaHoaHong: null, TyLeHoaHongPhanTram: 10.0, NgayHieuLuc: '2026-01-01', NgayHetHieuLuc: null, TrangThai: 'HieuLuc', HoTenNguoiDuyet: 'Ban Giám đốc', TinhTrangHieuLucKhaoSat: 'Đang có hiệu lực áp dụng', HinhThucHoaHong: 'Theo tỷ lệ gói (10%)' },
  { MaChinhSach: 15, MaChiNhanh: 1, TenChiNhanh: 'FitLife Quận 1', LoaiGoi: 'GoiPT_VIP', DonGiaHoaHong: 200000, TyLeHoaHongPhanTram: null, NgayHieuLuc: '2026-12-01', NgayHetHieuLuc: '2027-06-30', TrangThai: 'ChoDuyet', HoTenNguoiDuyet: null, TinhTrangHieuLucKhaoSat: 'Đang chờ Giám đốc duyệt', HinhThucHoaHong: 'Đơn giá cố định' },
];
