-- SCRUM-90 (Quyên): dữ liệu nhỏ cho bộ thử voucher/hóa đơn màn lễ tân.
-- Chỉ chạy trong CSDL GUID do web-fixture.mjs vừa tạo từ Final.sql và cài thủ tục thật.
-- Điểm và voucher đều tạo bằng thủ tục nghiệp vụ (sp_LapHoaDonGoi, sp_DoiDiemLayVoucher)
-- để lịch sử điểm, số dư và chi tiêu tháng khớp nhau như dữ liệu thật.
SET NOCOUNT ON;
IF DB_NAME() NOT LIKE N'FitLife_Task8_Quyen_Web_%'
    THROW 51090, N'Fixture SCRUM-90 chỉ chạy trong CSDL thử FitLife_Task8_Quyen_Web_<GUID>.', 1;

INSERT dbo.CHI_NHANH (TenCN, DiaChi, Sdt) VALUES (N'CN thử 1', N'Test', '0900000101'), (N'CN thử 2', N'Test', '0900000102');
INSERT dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'LeTan', 1);
INSERT dbo.NHAN_SU (HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
-- NHAN_SU nhận N'Nam'/N'Nữ'/N'Khác' (có dấu), khác HOI_VIEN (N'Nu'); dùng N'Nam' để tránh lệ thuộc mã hóa.
VALUES (N'Lễ tân CN1', '19950101', N'Nam', '0900000103', '810000000001', 1, 1, 9000000, '20240101'),
       (N'Lễ tân CN2', '19950101', N'Nam', '0900000104', '810000000002', 1, 2, 9000000, '20240101');
INSERT dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, MaNV_Duyet) VALUES (1, 1, '20240101', 1), (2, 2, '20240101', 2);

INSERT dbo.HOI_VIEN (HoTen, SDT, CCCD, GioiTinh, NgaySinh, MaCN, MaNV)
VALUES (N'Hội viên voucher A', '0919800001', '910000000001', N'Nu',  '20000101', 1, 1),
       (N'Hội viên voucher B', '0919800002', '910000000002', N'Nam', '20000101', 1, 1);
INSERT dbo.THE_HOI_VIEN (MaHV, MaQR, TrangThai) VALUES (1, 'T8-QUYEN-A', N'DangHoatDong'), (2, 'T8-QUYEN-B', N'DangHoatDong');

-- MaGoi 1 Trọn gói, 2 PT, 3 vé Spa (giá vé Spa nhỏ hơn voucher lớn).
INSERT dbo.GOI_DICH_VU (TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
VALUES (N'Trọn gói thử 1 tháng', N'TronGoi', 1, NULL, 500000),
       (N'PT thử 12 buổi',       N'GoiPT',   NULL, 12, 1200000),
       (N'Vé Spa thử',           N'VeSpaLe', NULL, NULL, 150000);
INSERT dbo.HANG_HOI_VIEN (TenHang, ChiTieuTu, ChiTieuDen) VALUES (N'Silver', 0, NULL);
INSERT dbo.TAI_KHOAN_LOYALTY (MaHV, MaHang) VALUES (1, 1), (2, 1);
INSERT dbo.UU_DAI_VOUCHER (TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai)
VALUES (N'T8 giảm 100.000đ', 100, 100000, 30, N'KhaDung'),
       (N'T8 giảm 2.000.000đ', 100, 2000000, 30, N'KhaDung');

-- Tích điểm bằng luồng thật: A và B cùng mua gói PT 1.200.000đ tại CN1 (1.200 điểm mỗi người).
-- A chưa có Trọn gói, nên ca mua Trọn gói trên màn React bắt đầu từ hôm nay.
DECLARE @DG dbo.DS_GOI_BAN, @MaHD INT, @SoDK INT, @MaDoi INT;
INSERT @DG (MaGoi, SoLuong) VALUES (2, 1);
EXEC dbo.sp_LapHoaDonGoi @MaHV = 1, @KenhBan = N'TaiQuay', @PhuongThucTT = N'TienMat', @DanhSachGoi = @DG,
     @MaCN = 1, @MaNV = 1, @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
EXEC dbo.sp_LapHoaDonGoi @MaHV = 2, @KenhBan = N'TaiQuay', @PhuongThucTT = N'TienMat', @DanhSachGoi = @DG,
     @MaCN = 1, @MaNV = 1, @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;

-- Voucher (MaDoi theo thứ tự tạo trong CSDL mới):
--   1 A hợp lệ 100.000đ · 2 A 2.000.000đ (lớn hơn tiền hàng) · 3 A hết hạn (đổi 40 ngày trước)
--   4 B hợp lệ (thử sai chủ) · 5 A hợp lệ (thử màn hình còn giữ voucher vừa bị quầy khác dùng)
--   6 A hợp lệ (thử hai yêu cầu đồng thời cùng một voucher)
DECLARE @Cu DATETIME2(0) = DATEADD(DAY, -40, SYSUTCDATETIME());
EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 1, @MaUuDai = 1, @MaDoi = @MaDoi OUTPUT;                       -- 1
EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 1, @MaUuDai = 2, @MaDoi = @MaDoi OUTPUT;                       -- 2
EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 1, @MaUuDai = 1, @NgayDoiUTC = @Cu, @MaDoi = @MaDoi OUTPUT;    -- 3
EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 2, @MaUuDai = 1, @MaDoi = @MaDoi OUTPUT;                       -- 4
EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 1, @MaUuDai = 1, @MaDoi = @MaDoi OUTPUT;                       -- 5
EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 1, @MaUuDai = 1, @MaDoi = @MaDoi OUTPUT;                       -- 6
