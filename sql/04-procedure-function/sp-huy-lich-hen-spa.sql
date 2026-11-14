/* CN06. Giải phóng vé bằng trạng thái DaHuy, giữ nguyên dịch vụ đã ghi. */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_HuyLichHenSpa
    @MaHV INT,
    @MaLichSpa INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Gọi thủ tục Spa ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    DECLARE @MaHD INT, @HoaDonKhoa INT, @BatDauVN DATETIME2(7);
    SELECT @MaHD = MaHD FROM dbo.LICH_HEN_SPA WHERE MaLichSpa = @MaLichSpa AND MaHV = @MaHV;
    IF @MaHD IS NULL
        THROW 56210, N'Không tìm thấy lịch Spa thuộc hội viên.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @HoaDonKhoa = MaHD FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK) WHERE MaHD = @MaHD;
        SELECT @BatDauVN = DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), c.GioBatDau),
                                                           CONVERT(DATETIME2(7), l.NgayHen))
        FROM dbo.LICH_HEN_SPA l WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.CA_DAY c WITH (HOLDLOCK) ON c.MaCa = l.MaCa
        WHERE l.MaLichSpa = @MaLichSpa AND l.MaHV = @MaHV AND l.MaHD = @HoaDonKhoa AND l.TrangThai = N'DaDat';

        IF @BatDauVN IS NULL
            THROW 56211, N'Chỉ được hủy lịch Spa đang ở trạng thái Đã đặt.', 1;
        DECLARE @HienTaiUTC DATETIME2(7) = SYSUTCDATETIME();
        IF DATEADD(HOUR, 7, @HienTaiUTC) > DATEADD(HOUR, -2, @BatDauVN)
            THROW 56212, N'Chỉ được hủy lịch Spa trước giờ bắt đầu ca ít nhất hai giờ.', 1;

        UPDATE dbo.LICH_HEN_SPA
        SET TrangThai = N'DaHuy', ThoiDiemHuy = DATETRUNC(SECOND, @HienTaiUTC)
        WHERE MaLichSpa = @MaLichSpa;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
