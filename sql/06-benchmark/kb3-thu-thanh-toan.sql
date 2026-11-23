-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- KB3 / Quyên. Thử nghiệp vụ Task 6: thanh toán bán lẻ, gói, vé Spa, voucher và Loyalty.
-- Chạy trên CSDL thử đã nạp Task 5 (kb3-doi-soat.sql phần 2 trả 0 dòng) và đã cài:
--   Final.sql, sp-tao-dang-ky-goi-hoi-vien.sql, trg-giu-quyen-loi-goi-hoi-vien.sql,
--   sp-thanh-toan-chung-hoa-don.sql, sp-thanh-toan-ban-le-hoa-don.sql, sp-thanh-toan-goi-hoa-don.sql.
-- Mốc thanh toán: 10:00 giờ Việt Nam ngày 15/11/2026 (03:00 UTC).

SET NOCOUNT ON;
GO

IF OBJECT_ID(N'tempdb..#DauVet') IS NOT NULL
    DROP PROCEDURE #DauVet;
GO

-- Dấu vết dữ liệu dùng để so trước/sau ca bị từ chối. Thủ tục tạm, tự mất khi đóng kết nối.
CREATE PROCEDURE #DauVet
    @DV NVARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @DV = CONCAT(
        N'HD=',   (SELECT COUNT(*) FROM dbo.HOA_DON),
        N';CT=',  (SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON),
        N';DK=',  (SELECT COUNT(*) FROM dbo.DANG_KY_GOI),
        N';LS=',  (SELECT COUNT(*) FROM dbo.LICH_SU_TICH_DIEM),
        N';Ton=', (SELECT SUM(SoLuongTon) FROM dbo.TON_KHO),
        N';Diem=',(SELECT SUM(DiemHienTai) FROM dbo.TAI_KHOAN_LOYALTY),
        N';CTT=', (SELECT COUNT(*) FROM dbo.CHI_TIEU_THANG_HOI_VIEN),
        N';Tien=',(SELECT SUM(TongChiTieu) FROM dbo.CHI_TIEU_THANG_HOI_VIEN));
END;
GO

SET XACT_ABORT OFF;   -- để TRY/CATCH của script ghi nhận lỗi rồi chạy ca tiếp theo

IF @@TRANCOUNT <> 0
    THROW 59900, N'Kết thúc transaction đang mở trước khi chạy script thử.', 1;

IF OBJECT_ID(N'dbo.sp_LapHoaDonBanLe') IS NULL OR OBJECT_ID(N'dbo.sp_LapHoaDonGoi') IS NULL
   OR OBJECT_ID(N'dbo.sp_TaoDangKyGoi') IS NULL
    THROW 59901, N'Chưa cài đủ thủ tục thanh toán và sp_TaoDangKyGoi.', 1;

-- ============================================================
-- 0. Chuẩn bị mã thật từ dữ liệu Task 5
-- ============================================================
DECLARE @Moc DATETIME2(0) = '2026-11-15T03:00:00';            -- 10:00 VN 15/11/2026
DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @Moc));

DECLARE @HV_A INT = (SELECT MaHV FROM dbo.HOI_VIEN WHERE SDT = '0919300001');
DECLARE @HV_B INT = (SELECT MaHV FROM dbo.HOI_VIEN WHERE SDT = '0919300002');
DECLARE @HV_C INT = (SELECT MaHV FROM dbo.HOI_VIEN WHERE SDT = '0919300003');
DECLARE @CN INT = (SELECT MaCN FROM dbo.HOI_VIEN WHERE MaHV = @HV_A);

DECLARE @SP_A INT = (SELECT MaSP FROM dbo.SAN_PHAM WHERE TenSP = N'Bình nước thể thao 750ml');
DECLARE @SP_B INT = (SELECT MaSP FROM dbo.SAN_PHAM WHERE TenSP = N'Whey Protein 1kg');
DECLARE @GiaSP_A DECIMAL(18,0) = (SELECT GiaBan FROM dbo.SAN_PHAM WHERE MaSP = @SP_A);

DECLARE @GoiTron INT = (SELECT MaGoi FROM dbo.GOI_DICH_VU WHERE TenGoi = N'T5-HUY Trọn gói 3 tháng');
DECLARE @GoiPT   INT = (SELECT MaGoi FROM dbo.GOI_DICH_VU WHERE TenGoi = N'T5-HUY PT 12 buổi');
DECLARE @GiaTron DECIMAL(18,0) = (SELECT GiaTien FROM dbo.GOI_DICH_VU WHERE MaGoi = @GoiTron);
DECLARE @GiaPT   DECIMAL(18,0) = (SELECT GiaTien FROM dbo.GOI_DICH_VU WHERE MaGoi = @GoiPT);

DECLARE @NVBan INT, @NVBanKhac INT, @NVLeTan INT;

SELECT TOP (1) @NVBan = ns.MaNV
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = ns.MaNV
WHERE cv.TenCV = N'NhanVienBanHang' AND ls.MaCN = @CN
  AND ls.NgayBatDau <= @NgayVN AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= @NgayVN)
ORDER BY ns.MaNV;

SELECT TOP (1) @NVBanKhac = ns.MaNV
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = ns.MaNV
WHERE cv.TenCV = N'NhanVienBanHang' AND ls.MaCN <> @CN
  AND ls.NgayBatDau <= @NgayVN AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= @NgayVN)
  AND NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN x
                  WHERE x.MaNV = ns.MaNV AND x.MaCN = @CN
                    AND x.NgayBatDau <= @NgayVN AND (x.NgayKetThuc IS NULL OR x.NgayKetThuc >= @NgayVN))
ORDER BY ns.MaNV;

SELECT TOP (1) @NVLeTan = ns.MaNV
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = ns.MaNV
WHERE cv.TenCV = N'LeTan' AND ls.MaCN = @CN
  AND ls.NgayBatDau <= @NgayVN AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= @NgayVN)
ORDER BY ns.MaNV;

-- Voucher của bộ KB3, tìm theo chủ và thời điểm đổi (giờ VN → UTC)
DECLARE @VC_HET_HAN INT, @VC_DA_DUNG INT, @VC_HOP_LE INT, @VC_SAI_CHU INT;
SELECT @VC_HET_HAN = dv.MaDoi FROM dbo.DOI_VOUCHER dv JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
WHERE tk.MaHV = @HV_A AND dv.NgayDoi = '2026-10-01T02:00:00';
SELECT @VC_DA_DUNG = dv.MaDoi FROM dbo.DOI_VOUCHER dv JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
WHERE tk.MaHV = @HV_A AND dv.NgayDoi = '2026-10-05T02:00:00';
SELECT @VC_HOP_LE = dv.MaDoi FROM dbo.DOI_VOUCHER dv JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
WHERE tk.MaHV = @HV_A AND dv.NgayDoi = '2026-10-20T02:00:00';
SELECT @VC_SAI_CHU = dv.MaDoi FROM dbo.DOI_VOUCHER dv JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
WHERE tk.MaHV = @HV_C AND dv.NgayDoi = '2026-10-25T02:00:00';

DECLARE @GiamHopLe DECIMAL(18,0) = (
    SELECT dv.GiaTriGiam FROM dbo.DOI_VOUCHER dv
    WHERE dv.MaDoi = @VC_HOP_LE);

IF @HV_A IS NULL OR @HV_B IS NULL OR @HV_C IS NULL OR @CN IS NULL
   OR @SP_A IS NULL OR @SP_B IS NULL OR @GoiTron IS NULL OR @GoiPT IS NULL
   OR @NVBan IS NULL OR @NVBanKhac IS NULL OR @NVLeTan IS NULL
   OR @VC_HET_HAN IS NULL OR @VC_DA_DUNG IS NULL OR @VC_HOP_LE IS NULL OR @VC_SAI_CHU IS NULL
    THROW 59902, N'Thiếu dữ liệu Task 5 (hội viên KB3, sản phẩm, gói T5-HUY, nhân sự hoặc voucher). Nạp lại theo task5-chung.md.', 1;

-- Gói vé Spa tạm cho các ca vé Spa
IF NOT EXISTS (SELECT 1 FROM dbo.GOI_DICH_VU WHERE TenGoi = N'KB3-THU Vé Spa lẻ')
    INSERT dbo.GOI_DICH_VU (TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
    VALUES (N'KB3-THU Vé Spa lẻ', N'VeSpaLe', NULL, NULL, 500000);
DECLARE @GoiSpa INT = (SELECT MaGoi FROM dbo.GOI_DICH_VU WHERE TenGoi = N'KB3-THU Vé Spa lẻ');
DECLARE @GiaSpa DECIMAL(18,0) = (SELECT GiaTien FROM dbo.GOI_DICH_VU WHERE MaGoi = @GoiSpa);

-- Trạng thái trước của các đối tượng được kiểm tra
DECLARE @TonA0 INT = (SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = @CN AND MaSP = @SP_A);
DECLARE @TonB0 INT = (SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = @CN AND MaSP = @SP_B);
DECLARE @DiemA0 INT = (SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @HV_A);
DECLARE @DiemB0 INT = (SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @HV_B);
DECLARE @CTA0 DECIMAL(18,0) = ISNULL((SELECT TongChiTieu FROM dbo.CHI_TIEU_THANG_HOI_VIEN
    WHERE MaHV = @HV_A AND Nam = YEAR(@NgayVN) AND Thang = MONTH(@NgayVN)), 0);
DECLARE @CTB0 DECIMAL(18,0) = ISNULL((SELECT TongChiTieu FROM dbo.CHI_TIEU_THANG_HOI_VIEN
    WHERE MaHV = @HV_B AND Nam = YEAR(@NgayVN) AND Thang = MONTH(@NgayVN)), 0);

IF @TonB0 IS NULL OR @TonB0 < 1 OR @TonA0 IS NULL OR @TonA0 < 3
    THROW 59903, N'Tồn SP_A cần ≥ 3 và SP_B cần ≥ 1 tại chi nhánh thử.', 1;

SELECT @CN AS MaCN, @NVBan AS NVBanHang, @NVBanKhac AS NVBanHangCNKhac, @NVLeTan AS LeTan,
       @HV_A AS HV_A, @HV_B AS HV_B, @SP_A AS SP_A, @SP_B AS SP_B,
       @GoiTron AS GoiTron, @GoiPT AS GoiPT, @GoiSpa AS GoiSpaTam,
       @VC_HOP_LE AS VC_HOP_LE, @VC_HET_HAN AS VC_HET_HAN, @VC_DA_DUNG AS VC_DA_DUNG, @VC_SAI_CHU AS VC_SAI_CHU,
       @TonA0 AS TonA_Truoc, @TonB0 AS TonB_Truoc, @DiemA0 AS DiemA_Truoc, @DiemB0 AS DiemB_Truoc;

-- ============================================================
-- Khung ghi kết quả
-- ============================================================
CREATE TABLE #KQ
(
    STT    INT IDENTITY(1,1) PRIMARY KEY,
    TH     NVARCHAR(10),
    MoTa   NVARCHAR(200),
    KyVong NVARCHAR(500),
    ThucTe NVARCHAR(2000),
    KetQua NVARCHAR(12)
);

DECLARE @DSP dbo.DS_SAN_PHAM_BAN, @DSG dbo.DS_GOI_BAN;
DECLARE @MaHD INT, @SoDK INT, @Loi INT, @ThucTe NVARCHAR(2000), @KyVong NVARCHAR(500),
        @Truoc NVARCHAR(400), @Sau NVARCHAR(400);

-- ============================================================
-- A. BÁN LẺ
-- ============================================================

-- TH01. Bán lẻ thành công cho hội viên: tiền, tồn, điểm, chi tiêu tháng
DELETE @DSP; INSERT @DSP VALUES (@SP_A, 2);
SET @KyVong = CONCAT(N'Tong=', 2 * @GiaSP_A, N';Giam=0;TT=', 2 * @GiaSP_A, N';Dong=1;Ton=', @TonA0 - 2,
                     N';Diem=', @DiemA0 + CONVERT(INT, 2 * @GiaSP_A / 1000),
                     N';ChiTieuThang=', @CTA0 + 2 * @GiaSP_A);
SET @ThucTe = NULL;
BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
    SELECT @ThucTe = CONCAT(N'Tong=', h.TongTien, N';Giam=', h.GiamGia, N';TT=', h.ThanhTien,
        N';Dong=', (SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON WHERE MaHD = @MaHD),
        N';Ton=', (SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = @CN AND MaSP = @SP_A),
        N';Diem=', (SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @HV_A),
        N';ChiTieuThang=', (SELECT TongChiTieu FROM dbo.CHI_TIEU_THANG_HOI_VIEN
                            WHERE MaHV = @HV_A AND Nam = YEAR(@NgayVN) AND Thang = MONTH(@NgayVN)))
    FROM dbo.HOA_DON h WHERE h.MaHD = @MaHD;
END TRY
BEGIN CATCH
    SET @ThucTe = CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
INSERT #KQ VALUES (N'TH01', N'Bán lẻ thành công cho hội viên (HV_A, 2 SP_A)', @KyVong, @ThucTe,
                   IIF(@ThucTe = @KyVong, N'Đạt', N'KHÔNG ĐẠT'));

-- TH02. Gom hai dòng cùng sản phẩm thành một dòng chi tiết
DELETE @DSP; INSERT @DSP VALUES (@SP_A, 1), (@SP_A, 2);
SET @KyVong = CONCAT(N'Dong=1;SoLuong=3;Ton=', @TonA0 - 3);
SET @ThucTe = NULL;
BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'The',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
    SELECT @ThucTe = CONCAT(N'Dong=', COUNT(*), N';SoLuong=', SUM(SoLuong),
        N';Ton=', (SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = @CN AND MaSP = @SP_A))
    FROM dbo.CHI_TIET_HOA_DON WHERE MaHD = @MaHD;
END TRY
BEGIN CATCH
    SET @ThucTe = CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
INSERT #KQ VALUES (N'TH02', N'Gom dòng trùng sản phẩm (SP_A 1 + 2)', @KyVong, @ThucTe,
                   IIF(@ThucTe = @KyVong, N'Đạt', N'KHÔNG ĐẠT'));

-- TH03. Khách vãng lai: có hóa đơn, không tích điểm, không chi tiêu tháng
DELETE @DSP; INSERT @DSP VALUES (@SP_A, 1);
SET @KyVong = CONCAT(N'Khach=VangLai;Tong=', @GiaSP_A, N';DongDiem=0;Ton=', @TonA0 - 1);
SET @ThucTe = NULL;
BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
    SELECT @ThucTe = CONCAT(N'Khach=', IIF(h.MaHV IS NULL, N'VangLai', N'HoiVien'), N';Tong=', h.TongTien,
        N';DongDiem=', (SELECT COUNT(*) FROM dbo.LICH_SU_TICH_DIEM WHERE MaHD = @MaHD),
        N';Ton=', (SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = @CN AND MaSP = @SP_A))
    FROM dbo.HOA_DON h WHERE h.MaHD = @MaHD;
END TRY
BEGIN CATCH
    SET @ThucTe = CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
INSERT #KQ VALUES (N'TH03', N'Khách vãng lai mua 1 SP_A', @KyVong, @ThucTe,
                   IIF(@ThucTe = @KyVong, N'Đạt', N'KHÔNG ĐẠT'));

-- TH04. Voucher hợp lệ: giảm giá, gắn MaDoi, điểm theo số tiền thực trả
DELETE @DSP; INSERT @DSP VALUES (@SP_A, 1);
SET @KyVong = CONCAT(N'Tong=', @GiaSP_A, N';Giam=', @GiamHopLe, N';TT=', @GiaSP_A - @GiamHopLe,
                     N';MaDoi=', @VC_HOP_LE, N';Diem=', @DiemA0 + CONVERT(INT, (@GiaSP_A - @GiamHopLe) / 1000));
SET @ThucTe = NULL;
BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'The',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @MaDoi = @VC_HOP_LE, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
    SELECT @ThucTe = CONCAT(N'Tong=', h.TongTien, N';Giam=', h.GiamGia, N';TT=', h.ThanhTien,
        N';MaDoi=', h.MaDoi, N';Diem=', (SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @HV_A))
    FROM dbo.HOA_DON h WHERE h.MaHD = @MaHD;
END TRY
BEGIN CATCH
    SET @ThucTe = CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
INSERT #KQ VALUES (N'TH04', N'Dùng voucher hợp lệ VC_HOP_LE', @KyVong, @ThucTe,
                   IIF(@ThucTe = @KyVong, N'Đạt', N'KHÔNG ĐẠT'));

-- Các ca bị từ chối của bán lẻ: chạy ngoài transaction, so dấu vết trước/sau.
-- TH05. Thiếu tồn
DELETE @DSP; INSERT @DSP VALUES (@SP_B, @TonB0 + 1);
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH05', N'Thiếu tồn: mua SP_B vượt tồn 1 cái', N'Lỗi 59107; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59107 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH06. Thiếu tồn khi gom dòng: từng dòng không vượt tồn, tổng thì vượt
DELETE @DSP; INSERT @DSP VALUES (@SP_B, 1), (@SP_B, @TonB0);
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH06', N'Thiếu tồn sau khi gom 2 dòng SP_B', N'Lỗi 59107; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59107 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH07. Voucher sai chủ
DELETE @DSP; INSERT @DSP VALUES (@SP_A, 1);
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @MaDoi = @VC_SAI_CHU, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH07', N'HV_A dùng voucher của HV_C', N'Lỗi 59013; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59013 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH08. Voucher hết hạn
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @MaDoi = @VC_HET_HAN, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH08', N'Voucher hết hạn (VC_HET_HAN)', N'Lỗi 59015; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59015 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH09. Voucher đã dùng
-- VC_DA_DUNG hết hạn ngày 04/11/2026, nên ca này dùng mốc 20/10/2026 (còn hạn)
-- để chỉ còn một lý do từ chối: đã dùng cho hóa đơn ngày 10/10.
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @MaDoi = @VC_DA_DUNG,
         @NgayLapUTC = '2026-10-20T03:00:00', @MaHD = @MaHD OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH09', N'Voucher đã dùng (VC_DA_DUNG)', N'Lỗi 59016; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59016 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH10. Khách vãng lai dùng voucher
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaDoi = @VC_HOP_LE, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH10', N'Khách vãng lai dùng voucher', N'Lỗi 59011; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59011 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH11. Nhân viên bán hàng của chi nhánh khác
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBanKhac, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH11', N'NV bán hàng chi nhánh khác lập hóa đơn', N'Lỗi 59004; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59004 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH12. Lễ tân lập hóa đơn bán lẻ (sai vai trò)
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVLeTan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH12', N'Lễ tân lập hóa đơn bán lẻ', N'Lỗi 59003; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59003 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH13. Phương thức thanh toán không hợp lệ
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'ViDienTu',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH13', N'Phương thức thanh toán ViDienTu', N'Lỗi 59101; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59101 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- ============================================================
-- B. GÓI VÀ VÉ SPA
-- ============================================================

-- TH14. Mua Trọn gói tại quầy: tạo 1 đăng ký, cộng điểm
DELETE @DSG; INSERT @DSG VALUES (@GoiTron, 1);
SET @KyVong = CONCAT(N'Tong=', @GiaTron, N';SoDK=1;DKtrongDB=1;BatDau=', CONVERT(CHAR(10), @NgayVN, 23),
                     N';Diem=', @DiemA0 + CONVERT(INT, @GiaTron / 1000));
SET @ThucTe = NULL;
BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonGoi @MaHV = @HV_A, @KenhBan = N'TaiQuay', @PhuongThucTT = N'The',
         @DanhSachGoi = @DSG, @MaCN = @CN, @MaNV = @NVLeTan, @NgayLapUTC = @Moc,
         @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
    SELECT @ThucTe = CONCAT(N'Tong=', h.TongTien, N';SoDK=', @SoDK,
        N';DKtrongDB=', (SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaHD = @MaHD),
        N';BatDau=', (SELECT CONVERT(CHAR(10), MIN(NgayBatDau), 23) FROM dbo.DANG_KY_GOI WHERE MaHD = @MaHD),
        N';Diem=', (SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @HV_A))
    FROM dbo.HOA_DON h WHERE h.MaHD = @MaHD;
END TRY
BEGIN CATCH
    SET @ThucTe = CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
INSERT #KQ VALUES (N'TH14', N'Mua Trọn gói 3 tháng tại quầy (HV_A)', @KyVong, @ThucTe,
                   IIF(@ThucTe = @KyVong, N'Đạt', N'KHÔNG ĐẠT'));

-- TH15. Hội viên nhiều lịch sử mua 2 gói PT: tạo 2 đăng ký đúng chi nhánh, 12 buổi
DELETE @DSG; INSERT @DSG VALUES (@GoiPT, 2);
SET @KyVong = CONCAT(N'Tong=', 2 * @GiaPT, N';SoDK=2;DKdungCN12Buoi=2;Diem=', @DiemB0 + CONVERT(INT, 2 * @GiaPT / 1000),
                     N';ChiTieuThang=', @CTB0 + 2 * @GiaPT);
SET @ThucTe = NULL;
BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonGoi @MaHV = @HV_B, @KenhBan = N'TaiQuay', @PhuongThucTT = N'TienMat',
         @DanhSachGoi = @DSG, @MaCN = @CN, @MaNV = @NVLeTan, @NgayLapUTC = @Moc,
         @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
    SELECT @ThucTe = CONCAT(N'Tong=', h.TongTien, N';SoDK=', @SoDK,
        N';DKdungCN12Buoi=', (SELECT COUNT(*) FROM dbo.DANG_KY_GOI
                              WHERE MaHD = @MaHD AND MaCN = @CN AND SoBuoiTong = 12 AND SoBuoiConLai = 12),
        N';Diem=', (SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @HV_B),
        N';ChiTieuThang=', (SELECT TongChiTieu FROM dbo.CHI_TIEU_THANG_HOI_VIEN
                            WHERE MaHV = @HV_B AND Nam = YEAR(@NgayVN) AND Thang = MONTH(@NgayVN)))
    FROM dbo.HOA_DON h WHERE h.MaHD = @MaHD;
END TRY
BEGIN CATCH
    SET @ThucTe = CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
INSERT #KQ VALUES (N'TH15', N'HV_B (nhiều lịch sử) mua 2 gói PT 12 buổi', @KyVong, @ThucTe,
                   IIF(@ThucTe = @KyVong, N'Đạt', N'KHÔNG ĐẠT'));

-- TH16. Mua Trọn gói có voucher
DELETE @DSG; INSERT @DSG VALUES (@GoiTron, 1);
SET @KyVong = CONCAT(N'Tong=', @GiaTron, N';Giam=', @GiamHopLe, N';TT=', @GiaTron - @GiamHopLe,
                     N';SoDK=1;Diem=', @DiemA0 + CONVERT(INT, (@GiaTron - @GiamHopLe) / 1000));
SET @ThucTe = NULL;
BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonGoi @MaHV = @HV_A, @KenhBan = N'TaiQuay', @PhuongThucTT = N'The',
         @DanhSachGoi = @DSG, @MaCN = @CN, @MaNV = @NVLeTan, @MaDoi = @VC_HOP_LE, @NgayLapUTC = @Moc,
         @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
    SELECT @ThucTe = CONCAT(N'Tong=', h.TongTien, N';Giam=', h.GiamGia, N';TT=', h.ThanhTien,
        N';SoDK=', @SoDK, N';Diem=', (SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @HV_A))
    FROM dbo.HOA_DON h WHERE h.MaHD = @MaHD;
END TRY
BEGIN CATCH
    SET @ThucTe = CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
INSERT #KQ VALUES (N'TH16', N'Mua Trọn gói dùng voucher VC_HOP_LE', @KyVong, @ThucTe,
                   IIF(@ThucTe = @KyVong, N'Đạt', N'KHÔNG ĐẠT'));

-- TH17. Mua vé Spa lẻ: có hóa đơn, không tạo đăng ký
DELETE @DSG; INSERT @DSG VALUES (@GoiSpa, 1);
SET @KyVong = CONCAT(N'Tong=', @GiaSpa, N';SoDK=0;DKtrongDB=0');
SET @ThucTe = NULL;
BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonGoi @MaHV = @HV_A, @KenhBan = N'TaiQuay', @PhuongThucTT = N'TienMat',
         @DanhSachGoi = @DSG, @MaCN = @CN, @MaNV = @NVLeTan, @NgayLapUTC = @Moc,
         @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
    SELECT @ThucTe = CONCAT(N'Tong=', h.TongTien, N';SoDK=', @SoDK,
        N';DKtrongDB=', (SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaHD = @MaHD))
    FROM dbo.HOA_DON h WHERE h.MaHD = @MaHD;
END TRY
BEGIN CATCH
    SET @ThucTe = CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
INSERT #KQ VALUES (N'TH17', N'Mua 1 vé Spa lẻ', @KyVong, @ThucTe,
                   IIF(@ThucTe = @KyVong, N'Đạt', N'KHÔNG ĐẠT'));

-- TH18. Hóa đơn trộn loại: Trọn gói + vé Spa
DELETE @DSG; INSERT @DSG VALUES (@GoiTron, 1), (@GoiSpa, 1);
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonGoi @MaHV = @HV_A, @KenhBan = N'TaiQuay', @PhuongThucTT = N'TienMat',
         @DanhSachGoi = @DSG, @MaCN = @CN, @MaNV = @NVLeTan, @NgayLapUTC = @Moc,
         @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH18', N'Hóa đơn trộn Trọn gói và vé Spa', N'Lỗi 59214; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59214 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH19. Vé Spa số lượng 2 trong một hóa đơn
DELETE @DSG; INSERT @DSG VALUES (@GoiSpa, 2);
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonGoi @MaHV = @HV_A, @KenhBan = N'TaiQuay', @PhuongThucTT = N'TienMat',
         @DanhSachGoi = @DSG, @MaCN = @CN, @MaNV = @NVLeTan, @NgayLapUTC = @Moc,
         @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH19', N'Hai vé Spa trong một hóa đơn', N'Lỗi 59215; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59215 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH20. Hóa đơn gói không có hội viên
DELETE @DSG; INSERT @DSG VALUES (@GoiTron, 1);
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonGoi @MaHV = NULL, @KenhBan = N'TaiQuay', @PhuongThucTT = N'TienMat',
         @DanhSachGoi = @DSG, @MaCN = @CN, @MaNV = @NVLeTan, @NgayLapUTC = @Moc,
         @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH20', N'Hóa đơn gói không gắn hội viên', N'Lỗi 59203; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59203 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH21. Nhân viên bán hàng lập hóa đơn gói (sai vai trò)
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonGoi @MaHV = @HV_A, @KenhBan = N'TaiQuay', @PhuongThucTT = N'TienMat',
         @DanhSachGoi = @DSG, @MaCN = @CN, @MaNV = @NVBan, @NgayLapUTC = @Moc,
         @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH21', N'NV bán hàng lập hóa đơn gói', N'Lỗi 59003; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 59003 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH22. Lỗi ở bước cuối hủy toàn bộ: mua mới Online.
-- Hóa đơn và chi tiết đã được ghi, rồi sp_TaoDangKyGoi từ chối (chỉ cho Online khi gia hạn).
-- Kỳ vọng: lỗi 52606 của Huy và không còn hóa đơn/chi tiết nào được giữ lại.
EXEC #DauVet @DV = @Truoc OUTPUT; SET @Loi = 0;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonGoi @MaHV = @HV_A, @KenhBan = N'Online', @PhuongThucTT = N'VNPay',
         @DanhSachGoi = @DSG, @NgayLapUTC = @Moc,
         @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
END TRY
BEGIN CATCH SET @Loi = ERROR_NUMBER(); END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
EXEC #DauVet @DV = @Sau OUTPUT;
INSERT #KQ VALUES (N'TH22', N'Online mua mới: lỗi khi tạo đăng ký, hủy cả hóa đơn', N'Lỗi 52606; dữ liệu không đổi',
    CONCAT(N'Lỗi ', @Loi, IIF(@Truoc = @Sau, N'; dữ liệu không đổi', N'; DỮ LIỆU ĐÃ ĐỔI')),
    IIF(@Loi = 52606 AND @Truoc = @Sau, N'Đạt', N'KHÔNG ĐẠT'));

-- TH23. Hóa đơn 0 điểm: voucher giảm hết tiền vẫn ghi một dòng CongDiem 0 điểm (RB-ATT-15)
DECLARE @SP_C INT = (SELECT MaSP FROM dbo.SAN_PHAM WHERE TenSP = N'Khăn tập thể thao');
DECLARE @GiaSP_C DECIMAL(18,0) = (SELECT GiaBan FROM dbo.SAN_PHAM WHERE MaSP = @SP_C);
DELETE @DSP; INSERT @DSP VALUES (@SP_C, 1);
SET @KyVong = CONCAT(N'TT=', IIF(@GiaSP_C > @GiamHopLe, @GiaSP_C - @GiamHopLe, 0),
                     N';DongDiem=1;SoDiem=', CONVERT(INT, IIF(@GiaSP_C > @GiamHopLe, @GiaSP_C - @GiamHopLe, 0) / 1000),
                     N';Diem=', @DiemA0 + CONVERT(INT, IIF(@GiaSP_C > @GiamHopLe, @GiaSP_C - @GiamHopLe, 0) / 1000));
SET @ThucTe = NULL;
BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_LapHoaDonBanLe @MaCN = @CN, @MaNV = @NVBan, @PhuongThucTT = N'TienMat',
         @DanhSachSP = @DSP, @MaHV = @HV_A, @MaDoi = @VC_HOP_LE, @NgayLapUTC = @Moc, @MaHD = @MaHD OUTPUT;
    SELECT @ThucTe = CONCAT(N'TT=', h.ThanhTien,
        N';DongDiem=', (SELECT COUNT(*) FROM dbo.LICH_SU_TICH_DIEM WHERE MaHD = @MaHD),
        N';SoDiem=', (SELECT SoDiem FROM dbo.LICH_SU_TICH_DIEM WHERE MaHD = @MaHD),
        N';Diem=', (SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @HV_A))
    FROM dbo.HOA_DON h WHERE h.MaHD = @MaHD;
END TRY
BEGIN CATCH
    SET @ThucTe = CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
INSERT #KQ VALUES (N'TH23', N'SP_C 50.000 dùng voucher 50.000: 0 điểm vẫn có dòng lịch sử', @KyVong, @ThucTe,
                   IIF(@ThucTe = @KyVong, N'Đạt', N'KHÔNG ĐẠT'));

-- ============================================================
-- Kết quả
-- ============================================================
SELECT TH, MoTa, KetQua, KyVong, ThucTe FROM #KQ ORDER BY STT;

SELECT COUNT(*) AS TongSoCa,
       SUM(IIF(KetQua = N'Đạt', 1, 0)) AS SoCaDat,
       SUM(IIF(KetQua <> N'Đạt', 1, 0)) AS SoCaKhongDat
FROM #KQ;

-- Dọn dữ liệu tạm
DROP TABLE #KQ;
DELETE g FROM dbo.GOI_DICH_VU g
WHERE g.TenGoi = N'KB3-THU Vé Spa lẻ'
  AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON ct WHERE ct.MaGoi = g.MaGoi);
GO

IF OBJECT_ID(N'tempdb..#DauVet') IS NOT NULL
    DROP PROCEDURE #DauVet;
GO
