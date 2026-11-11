-- Task 6 / KB1. Cài sau Final.sql. Bên gọi đã xác thực thiết bị và truyền mã cổng tương ứng.
-- Một lần gọi độc lập. Chỉ trả DuocVao = 1 sau khi commit đúng một log.
CREATE OR ALTER PROCEDURE dbo.sp_KiemTraCheckIn
    @MaQR VARCHAR(8000),
    @MaThietBi INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Check-in cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;

    DECLARE @MaKetQua VARCHAR(32) = 'DAU_VAO_KHONG_HOP_LE';
    DECLARE @MaHV INT, @MaCN INT, @MaCheckIn BIGINT;
    DECLARE @GioVao DATETIME2(0), @NgayVN DATE;

    IF NULLIF(LTRIM(RTRIM(@MaQR)), '') IS NOT NULL
        AND DATALENGTH(@MaQR) <= 255 AND @MaThietBi IS NOT NULL
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Giữ khóa đọc đến khi ghi log xong, cho phép các lượt quét khác cùng đọc.
        SELECT @MaCN = MaCN
        FROM dbo.THIET_BI WITH (HOLDLOCK)
        WHERE MaThietBi = @MaThietBi AND Loai = N'ThietBiCong' AND TrangThai = N'DangHoatDong';

        IF @MaCN IS NULL
            SET @MaKetQua = 'CONG_KHONG_HOP_LE';
        ELSE
        BEGIN
            SELECT @MaHV = MaHV
            FROM dbo.THE_HOI_VIEN WITH (HOLDLOCK)
            WHERE MaQR = CONVERT(VARCHAR(255), @MaQR)
                AND CONVERT(VARBINARY(255), MaQR) = CONVERT(VARBINARY(255), @MaQR)
                AND TrangThai = N'DangHoatDong';

            IF @MaHV IS NULL
                SET @MaKetQua = 'THE_KHONG_HOP_LE';
            ELSE
            BEGIN
                DECLARE @GoiUngVien TABLE (
                    LoaiGoi NVARCHAR(50) NOT NULL,
                    NgayBatDau DATE NOT NULL,
                    NgayHetHan DATE NULL
                );
                -- Đọc và giữ khóa trên các gói có thể cấp quyền trước khi lấy ngày xét.
                INSERT @GoiUngVien (LoaiGoi, NgayBatDau, NgayHetHan)
                SELECT g.LoaiGoi, dk.NgayBatDau, dk.NgayHetHan
                FROM dbo.DANG_KY_GOI dk WITH (HOLDLOCK)
                JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = dk.MaGoi
                WHERE dk.MaHV = @MaHV AND dk.TrangThai = N'DangHoatDong'
                    AND (g.LoaiGoi = N'TronGoi'
                      OR (g.LoaiGoi = N'GoiPT' AND dk.MaCN = @MaCN AND dk.SoBuoiConLai > 0));

                -- Dùng giờ sau khi chờ khóa và cắt phần lẻ để giữ đúng ngày.
                SET @GioVao = DATETRUNC(SECOND, SYSUTCDATETIME());
                SET @NgayVN = CONVERT(DATE, DATEADD(HOUR, 7, @GioVao));

                IF NOT EXISTS (
                    SELECT 1 FROM @GoiUngVien
                    WHERE NgayBatDau <= @NgayVN AND (LoaiGoi = N'GoiPT' OR NgayHetHan >= @NgayVN)
                )
                    SET @MaKetQua = 'GOI_KHONG_DU_DIEU_KIEN';
                ELSE
                BEGIN
                    INSERT dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
                    VALUES (@MaHV, @MaCN, @MaThietBi, @GioVao);

                    SET @MaCheckIn = CONVERT(BIGINT, SCOPE_IDENTITY());
                    SET @MaKetQua = 'OK';
                END;
            END;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT CONVERT(BIT, CASE WHEN @MaCheckIn IS NULL THEN 0 ELSE 1 END) AS DuocVao,
        @MaKetQua AS MaKetQua, @MaCheckIn AS MaCheckIn,
        CASE WHEN @MaCheckIn IS NOT NULL THEN @MaHV END AS MaHV,
        CASE WHEN @MaCheckIn IS NOT NULL THEN @MaCN END AS MaCN,
        CASE WHEN @MaCheckIn IS NOT NULL THEN @MaThietBi END AS MaThietBi,
        CASE WHEN @MaCheckIn IS NOT NULL THEN @GioVao END AS GioVaoUTC;
END;
GO
