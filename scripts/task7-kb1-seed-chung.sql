-- Chỉ chạy trên CSDL thử mới nạp từ nap-task5-chung.ps1, tên bắt đầu FitLife_Task7_.
-- Cài sp_TaoDangKyGoi và sp_KiemTraCheckIn trước khi chạy.
-- Mô phỏng đầu vào thanh toán tại quầy, dùng đồng hồ thật của SQL Server.
-- Chạy toàn bộ KB1/KB7 bằng test-task7-demo.ps1 (nạp seed mới, ghép thủ tục PT).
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

-- KB1-PT: chỉ gói PT cấp quyền; chụp đúng đăng ký trước/sau quét.
DECLARE @QRPT VARCHAR(255) = 'T5-HUY-PT_A', @HVPT INT, @DKPT INT, @CNPT INT;
DECLARE @BuoiTruoc INT, @LogPTTruoc BIGINT, @LogPTMax BIGINT;
SELECT @HVPT = MaHV FROM dbo.THE_HOI_VIEN
WHERE MaQR = @QRPT AND TrangThai = N'DangHoatDong';
IF (SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaHV = @HVPT) <> 1
    THROW 52975, N'Ca PT cần đúng một đăng ký, không có gói khác cấp quyền.', 1;
SELECT @DKPT = dk.MaDK, @CNPT = dk.MaCN, @BuoiTruoc = dk.SoBuoiConLai
FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
WHERE dk.MaHV = @HVPT AND g.LoaiGoi = N'GoiPT' AND dk.TrangThai = N'DangHoatDong'
    AND dk.NgayBatDau <= @NgayVN AND dk.SoBuoiConLai > 0 AND dk.NgayHetHan IS NULL;
IF @DKPT IS NULL OR @CNPT <> @MaCN
    THROW 52976, N'Cần gói PT còn buổi, đã bắt đầu và đúng chi nhánh cổng.', 1;
SELECT @LogPTTruoc = COUNT_BIG(*), @LogPTMax = COALESCE(MAX(MaCheckIn), 0)
FROM dbo.LICH_SU_CHECKIN;
-- Không INSERT EXEC: SQL Server tạo transaction bao, thủ tục sẽ từ chối.
-- Runner đọc result set trực tiếp và đối chiếu mã log với dòng mới này.
EXEC dbo.sp_KiemTraCheckIn @MaQR = @QRPT, @MaThietBi = @MaCong;
IF NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_CHECKIN ci
        WHERE ci.MaCheckIn > @LogPTMax AND ci.MaHV = @HVPT AND ci.MaCN = @CNPT AND ci.MaThietBi = @MaCong)
    OR (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN) <> @LogPTTruoc + 1
    THROW 52977, N'Check-in bằng PT phải trả OK và tạo đúng một log khớp phản hồi.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI
    WHERE MaDK = @DKPT AND SoBuoiConLai = @BuoiTruoc)
    THROW 52978, N'Check-in không được trừ buổi PT.', 1;
SELECT N'KB1_PT_KHONG_TRU_BUOI' AS CaThu, @HVPT AS MaHV, @DKPT AS MaDK,
    @BuoiTruoc AS SoBuoiTruoc, dk.SoBuoiConLai AS SoBuoiSau,
    @LogPTTruoc AS LogTruoc, (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN) AS LogSau,
    ci.MaCheckIn, ci.MaCN, ci.MaThietBi, ci.GioVao AS GioVaoUTC
FROM dbo.DANG_KY_GOI dk
JOIN dbo.LICH_SU_CHECKIN ci ON ci.MaHV = dk.MaHV AND ci.MaCheckIn > @LogPTMax
WHERE dk.MaDK = @DKPT;
