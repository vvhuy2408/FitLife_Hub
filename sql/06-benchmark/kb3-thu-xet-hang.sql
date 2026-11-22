-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- KB3 / Quyên. Thử sp_XetHangLoyalty (CN21) trên CSDL Task 5.
-- Cài trước: Final.sql, dữ liệu Task 5, sp-xet-hang-loyalty.sql.
-- Mốc chạy: 00:00 giờ Việt Nam ngày 20/11/2026, cửa sổ xét 12/2025–11/2026.
-- Dùng 6 tài khoản Loyalty đầu tiên làm fixture: đặt lại chi tiêu tháng và hạng ban đầu trong
-- transaction, chạy thủ tục, so kết quả rồi rollback. Script không để lại dữ liệu.

SET NOCOUNT ON;
SET XACT_ABORT OFF;   -- để TRY/CATCH của script ghi nhận lỗi rồi chạy ca tiếp theo
GO

IF @@TRANCOUNT <> 0
    THROW 59390, N'Kết thúc transaction đang mở trước khi chạy script thử.', 1;
IF OBJECT_ID(N'dbo.sp_XetHangLoyalty') IS NULL
    THROW 59391, N'Chưa cài sp_XetHangLoyalty.', 1;

DECLARE @Moc DATETIME2(0) = '2026-11-19T17:00:00';   -- 00:00 VN 20/11/2026
DECLARE @Silver INT = (SELECT MaHang FROM dbo.HANG_HOI_VIEN WHERE TenHang = N'Silver');
DECLARE @Gold   INT = (SELECT MaHang FROM dbo.HANG_HOI_VIEN WHERE TenHang = N'Gold');
DECLARE @Plat   INT = (SELECT MaHang FROM dbo.HANG_HOI_VIEN WHERE TenHang = N'Platinum');
IF @Silver IS NULL OR @Gold IS NULL OR @Plat IS NULL
    THROW 59392, N'Thiếu hạng Silver/Gold/Platinum trong dữ liệu Task 5.', 1;

-- Kết quả lưu trong biến bảng để không bị rollback cùng dữ liệu thử.
DECLARE @KQ TABLE (STT INT IDENTITY(1,1), TH NVARCHAR(10), MoTa NVARCHAR(200),
                   KyVong NVARCHAR(200), ThucTe NVARCHAR(400));

DECLARE @F TABLE (STT INT PRIMARY KEY, MaTK INT, MaHV INT, TH NVARCHAR(10),
                  MoTa NVARCHAR(200), HangDau INT, KyVong NVARCHAR(200));
INSERT @F (STT, MaTK, MaHV)
SELECT TOP (6) ROW_NUMBER() OVER (ORDER BY MaTK), MaTK, MaHV
FROM dbo.TAI_KHOAN_LOYALTY
ORDER BY MaTK;
IF (SELECT COUNT(*) FROM @F) < 6
    THROW 59393, N'Cần ít nhất 6 tài khoản Loyalty trong dữ liệu Task 5.', 1;

UPDATE f
SET TH = v.TH, MoTa = v.MoTa, HangDau = v.HangDau, KyVong = v.KyVong
FROM @F f
JOIN (VALUES
    (1, N'TH01', N'Silver, chi 6.000.000 tháng 11/2026: lên Gold',                         @Silver, N'Hang=Gold;LS=1'),
    (2, N'TH02', N'Platinum, 20.000.000 ở 11/2025 đã rời cửa sổ, còn 1.000.000: xuống Silver', @Plat,   N'Hang=Silver;LS=1'),
    (3, N'TH03', N'Gold, đúng 5.000.000 gồm tháng 12/2025 đầu cửa sổ: giữ Gold',             @Gold,   N'Hang=Gold;LS=0'),
    (4, N'TH04', N'Silver, 4.999.999 sát dưới ngưỡng Gold: giữ Silver',                     @Silver, N'Hang=Silver;LS=0'),
    (5, N'TH05', N'Gold, đúng 15.000.000: lên Platinum',                                    @Gold,   N'Hang=Platinum;LS=1'),
    (6, N'TH06', N'Gold, không có chi tiêu trong cửa sổ: xuống Silver',                     @Gold,   N'Hang=Silver;LS=1')
) v (STT, TH, MoTa, HangDau, KyVong) ON v.STT = f.STT;

DECLARE @ChiTieu TABLE (STT INT, Nam SMALLINT, Thang TINYINT, Tien DECIMAL(18,0));
INSERT @ChiTieu (STT, Nam, Thang, Tien) VALUES
    (1, 2026, 11,  6000000),
    (2, 2025, 11, 20000000), (2, 2026, 1, 1000000),
    (3, 2025, 12,  3000000), (3, 2026, 11, 2000000),
    (4, 2026, 10,  4999999),
    (5, 2026,  6, 15000000);

DECLARE @MaxLSH INT, @MaxLSH2 INT, @Len INT, @Xuong INT, @Xet INT, @Len2 INT, @Xuong2 INT;

-- ============================================================
-- TH01–TH08: xét hạng và chạy lại cùng đêm
-- ============================================================
BEGIN TRANSACTION;
BEGIN TRY
    DELETE c
    FROM dbo.CHI_TIEU_THANG_HOI_VIEN c
    JOIN @F f ON f.MaHV = c.MaHV;

    INSERT dbo.CHI_TIEU_THANG_HOI_VIEN (MaHV, Nam, Thang, TongChiTieu)
    SELECT f.MaHV, c.Nam, c.Thang, c.Tien
    FROM @ChiTieu c
    JOIN @F f ON f.STT = c.STT;

    UPDATE tk SET MaHang = f.HangDau
    FROM dbo.TAI_KHOAN_LOYALTY tk
    JOIN @F f ON f.MaTK = tk.MaTK;

    SET @MaxLSH = (SELECT ISNULL(MAX(MaLSH), 0) FROM dbo.LICH_SU_THAY_DOI_HANG);

    EXEC dbo.sp_XetHangLoyalty @NgayChayUTC = @Moc,
         @SoTaiKhoanXet = @Xet OUTPUT, @SoLenHang = @Len OUTPUT, @SoXuongHang = @Xuong OUTPUT;

    INSERT @KQ (TH, MoTa, KyVong, ThucTe)
    SELECT f.TH, f.MoTa, f.KyVong,
           CONCAT(N'Hang=', h.TenHang, N';LS=',
                  (SELECT COUNT(*) FROM dbo.LICH_SU_THAY_DOI_HANG l
                   WHERE l.MaTK = f.MaTK AND l.MaLSH > @MaxLSH))
    FROM @F f
    JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = f.MaTK
    JOIN dbo.HANG_HOI_VIEN h ON h.MaHang = tk.MaHang
    ORDER BY f.STT;

    INSERT @KQ (TH, MoTa, KyVong, ThucTe)
    SELECT N'TH07', N'Lịch sử ghi đúng hạng cũ, hạng mới và thời điểm chạy',
           N'DongDung=4;DongSai=0',
           CONCAT(N'DongDung=', ISNULL(SUM(IIF(l.MaHangCu = f.HangDau AND l.MaHangMoi = tk.MaHang
                                               AND l.NgayDoiHang = @Moc, 1, 0)), 0),
                  N';DongSai=', ISNULL(SUM(IIF(l.MaHangCu = f.HangDau AND l.MaHangMoi = tk.MaHang
                                               AND l.NgayDoiHang = @Moc, 0, 1)), 0))
    FROM dbo.LICH_SU_THAY_DOI_HANG l
    JOIN @F f ON f.MaTK = l.MaTK
    JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = l.MaTK
    WHERE l.MaLSH > @MaxLSH;

    SET @MaxLSH2 = (SELECT ISNULL(MAX(MaLSH), 0) FROM dbo.LICH_SU_THAY_DOI_HANG);

    EXEC dbo.sp_XetHangLoyalty @NgayChayUTC = @Moc,
         @SoLenHang = @Len2 OUTPUT, @SoXuongHang = @Xuong2 OUTPUT;

    INSERT @KQ (TH, MoTa, KyVong, ThucTe)
    VALUES (N'TH08', N'Chạy lại cùng đêm: không đổi hạng, không thêm lịch sử',
            N'Len=0;Xuong=0;DongMoi=0',
            CONCAT(N'Len=', @Len2, N';Xuong=', @Xuong2, N';DongMoi=',
                   (SELECT COUNT(*) FROM dbo.LICH_SU_THAY_DOI_HANG WHERE MaLSH > @MaxLSH2)));
END TRY
BEGIN CATCH
    INSERT @KQ (TH, MoTa, KyVong, ThucTe)
    VALUES (N'LOI', N'Lỗi khi chạy TH01–TH08', N'Không lỗi',
            CONCAT(N'Lỗi ', ERROR_NUMBER(), N': ', ERROR_MESSAGE()));
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

-- ============================================================
-- TH09: bảng ngưỡng bị hở thì từ chối, không đổi dữ liệu
-- ============================================================
DECLARE @DV0 NVARCHAR(400), @DV1 NVARCHAR(400), @Loi NVARCHAR(400);

SELECT @DV0 = CONCAT(N'LS=', (SELECT COUNT(*) FROM dbo.LICH_SU_THAY_DOI_HANG),
                     N';Hang=', (SELECT CHECKSUM_AGG(CHECKSUM(MaTK, MaHang)) FROM dbo.TAI_KHOAN_LOYALTY),
                     N';Nguong=', (SELECT CHECKSUM_AGG(CHECKSUM(MaHang, ChiTieuTu, ChiTieuDen)) FROM dbo.HANG_HOI_VIEN));

BEGIN TRANSACTION;
BEGIN TRY
    UPDATE dbo.HANG_HOI_VIEN SET ChiTieuTu = 6000000 WHERE MaHang = @Gold;   -- hở 5.000.000–6.000.000
    EXEC dbo.sp_XetHangLoyalty @NgayChayUTC = @Moc;
    SET @Loi = N'Không lỗi';
END TRY
BEGIN CATCH
    SET @Loi = CONCAT(N'Lỗi ', ERROR_NUMBER());
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

SELECT @DV1 = CONCAT(N'LS=', (SELECT COUNT(*) FROM dbo.LICH_SU_THAY_DOI_HANG),
                     N';Hang=', (SELECT CHECKSUM_AGG(CHECKSUM(MaTK, MaHang)) FROM dbo.TAI_KHOAN_LOYALTY),
                     N';Nguong=', (SELECT CHECKSUM_AGG(CHECKSUM(MaHang, ChiTieuTu, ChiTieuDen)) FROM dbo.HANG_HOI_VIEN));

INSERT @KQ (TH, MoTa, KyVong, ThucTe)
VALUES (N'TH09', N'Bảng ngưỡng bị hở: từ chối, dữ liệu không đổi',
        N'Lỗi 59301; dữ liệu không đổi',
        CONCAT(@Loi, IIF(@DV0 = @DV1, N'; dữ liệu không đổi', N'; DỮ LIỆU BỊ ĐỔI')));

-- ============================================================
-- Kết quả
-- ============================================================
SELECT TH, MoTa, IIF(KyVong = ThucTe, N'Đạt', N'KHÔNG ĐẠT') AS KetQua, KyVong, ThucTe
FROM @KQ ORDER BY STT;

SELECT COUNT(*) AS TongSoCa,
       SUM(IIF(KyVong = ThucTe, 1, 0)) AS SoCaDat,
       SUM(IIF(KyVong = ThucTe, 0, 1)) AS SoCaKhongDat
FROM @KQ;
GO
