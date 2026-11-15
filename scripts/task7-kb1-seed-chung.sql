-- Chỉ chạy trên CSDL thử mới nạp từ nap-task5-chung.ps1, tên bắt đầu FitLife_Task7_.
-- Cài sp_TaoDangKyGoi và sp_KiemTraCheckIn trước khi chạy.
-- Mô phỏng đầu vào thanh toán tại quầy, dùng đồng hồ thật của SQL Server.
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() NOT LIKE N'FitLife[_]Task7[_]%'
    THROW 52970, N'Chỉ được chạy trên CSDL thử FitLife_Task7_.', 1;

DECLARE @QR VARCHAR(255) = 'T5-HUY-TRON_HET_HAN';
DECLARE @MaCong INT = 1, @MaCN INT = 1, @MaNV INT = 49;
DECLARE @MaHV INT, @MaGoi INT, @Gia DECIMAL(18, 2), @MaHD INT, @SoDangKy INT;
DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
SELECT @MaHV = MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR = @QR AND TrangThai = N'DangHoatDong';
SELECT @MaGoi = MaGoi, @Gia = GiaTien FROM dbo.GOI_DICH_VU
WHERE LoaiGoi = N'TronGoi' AND ThoiHanThang = 3 AND TenGoi = N'T5-HUY Trọn gói 3 tháng';
IF @MaHV IS NULL OR @MaGoi IS NULL
    OR NOT EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaHV = @MaHV AND TrangThai = N'HetHan')
    OR EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaHV = @MaHV AND NgayBatDau <= @NgayVN
               AND (NgayHetHan IS NULL OR NgayHetHan >= @NgayVN) AND TrangThai = N'DangHoatDong')
    THROW 52971, N'Cần đúng hội viên seed chỉ có gói đã hết hạn. Nạp CSDL thử mới để chạy lại.', 1;

DECLARE @LogTruoc BIGINT = (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN);
-- Gọi trực tiếp vì thủ tục quản lý transaction riêng. Kết quả cũng được đọc lại từ log.
PRINT 'KB1: truoc khi mua goi';
EXEC dbo.sp_KiemTraCheckIn @MaQR = @QR, @MaThietBi = @MaCong;
IF (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN) <> @LogTruoc
    THROW 52972, N'Quét với gói hết hạn không được ghi log.', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.HOA_DON (MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia)
    VALUES (@MaHV, @MaNV, @MaCN, N'TaiQuay', N'TienMat', @Gia, 0);
    SET @MaHD = CONVERT(INT, SCOPE_IDENTITY());
    INSERT dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, SoLuong, DonGia)
    VALUES (@MaHD, @MaGoi, 1, @Gia);
    EXEC dbo.sp_TaoDangKyGoi @MaHD = @MaHD, @SoDangKyTao = @SoDangKy OUTPUT;
    IF @SoDangKy <> 1 OR NOT EXISTS (
        SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaHD = @MaHD AND MaHV = @MaHV
        AND NgayBatDau <= @NgayVN AND NgayHetHan >= @NgayVN AND TrangThai = N'DangHoatDong'
    )
        THROW 52973, N'Hóa đơn phải sinh đúng một đăng ký có hiệu lực cho hội viên thử.', 1;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;

PRINT 'KB1: sau khi mua goi';
EXEC dbo.sp_KiemTraCheckIn @MaQR = @QR, @MaThietBi = @MaCong;
IF (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN) <> @LogTruoc + 1
    OR NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_CHECKIN
        WHERE MaHV = @MaHV AND MaCN = @MaCN AND MaThietBi = @MaCong
          AND MaCheckIn = (SELECT MAX(MaCheckIn) FROM dbo.LICH_SU_CHECKIN))
    THROW 52974, N'Quét hợp lệ phải ghi đúng một log có mã hội viên, chi nhánh và cổng đúng.', 1;

SELECT @MaHD AS MaHD, dk.MaDK, dk.MaHV, dk.MaGoi, @Gia AS GiaThanhToan,
    dk.NgayBatDau, dk.NgayHetHan, @LogTruoc AS LogTruoc,
    (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN) AS LogSau
FROM dbo.DANG_KY_GOI dk WHERE dk.MaHD = @MaHD;
