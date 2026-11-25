/*
  CN06. MaHV phải đến từ phiên hội viên đã xác thực.
  Đặt/sửa/hủy khóa cùng hóa đơn trước lịch. Đổi lịch giữ nguyên chủ vé và chi nhánh.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DatLichHenSpa
    @MaHV INT,
    @MaHD INT,
    @MaKTV INT,
    @MaChuyenMon INT,
    @NgayHen DATE,
    @MaCa INT,
    @MaLichSpa INT = NULL OUTPUT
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

    IF @MaHV IS NULL OR @MaHD IS NULL OR @MaKTV IS NULL OR @MaChuyenMon IS NULL
       OR @NgayHen IS NULL OR @MaCa IS NULL
        THROW 56200, N'Thiếu thông tin đặt lịch Spa.', 1;

    DECLARE @MaCN INT, @NgayLap DATETIME2(0), @GioBatDau TIME(0), @GioKetThuc TIME(0);
    DECLARE @BatDauVN DATETIME2(7), @BatDauCuVN DATETIME2(7);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaCN = MaCN, @NgayLap = NgayLap
        FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHD = @MaHD AND MaHV = @MaHV AND KenhBan = N'TaiQuay';

        IF @MaCN IS NULL OR 1 <> (SELECT COUNT_BIG(*) FROM dbo.CHI_TIET_HOA_DON WITH (HOLDLOCK) WHERE MaHD = @MaHD)
           OR NOT EXISTS (
               SELECT 1 FROM dbo.CHI_TIET_HOA_DON ct WITH (HOLDLOCK)
               JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = ct.MaGoi
               WHERE ct.MaHD = @MaHD AND ct.SoLuong = 1 AND ct.MaSP IS NULL AND g.LoaiGoi = N'VeSpaLe'
           )
            THROW 56201, N'Cần hóa đơn vé Spa lẻ tại quầy thuộc đúng hội viên.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM dbo.KY_THUAT_VIEN WITH (UPDLOCK, HOLDLOCK)
            WHERE MaKTV = @MaKTV AND TrangThai = N'DangLamViec'
        ) OR NOT EXISTS (
            SELECT 1 FROM dbo.KTV_CHUYEN_MON WITH (HOLDLOCK)
            WHERE MaKTV = @MaKTV AND MaChuyenMon = @MaChuyenMon
        )
            THROW 56202, N'Kỹ thuật viên đang nghỉ hoặc không được phân công dịch vụ này.', 1;

        IF 1 <> (
            SELECT COUNT_BIG(*) FROM dbo.LICH_SU_DIEU_CHUYEN WITH (HOLDLOCK)
            WHERE MaNV = @MaKTV AND NgayBatDau <= @NgayHen
              AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayHen)
        ) OR NOT EXISTS (
            SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN WITH (HOLDLOCK)
            WHERE MaNV = @MaKTV AND MaCN = @MaCN AND NgayBatDau <= @NgayHen
              AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayHen)
        )
            THROW 56203, N'Kỹ thuật viên không công tác tại chi nhánh bán vé vào ngày hẹn.', 1;

        SELECT @GioBatDau = GioBatDau, @GioKetThuc = GioKetThuc
        FROM dbo.CA_DAY WITH (HOLDLOCK) WHERE MaCa = @MaCa;

        IF @GioBatDau IS NULL OR NOT EXISTS (
            SELECT 1 FROM dbo.CHI_NHANH WITH (HOLDLOCK)
            WHERE MaCN = @MaCN AND TrangThai = N'HoatDong'
              AND GioMoCua <= @GioBatDau AND GioDongCua >= @GioKetThuc
        )
            THROW 56204, N'Ca Spa hoặc giờ hoạt động chi nhánh không hợp lệ.', 1;

        SET @BatDauVN = DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), @GioBatDau),
                                      CONVERT(DATETIME2(7), @NgayHen));

        IF @MaLichSpa IS NOT NULL
        BEGIN
            SELECT @BatDauCuVN = DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), c.GioBatDau),
                                                               CONVERT(DATETIME2(7), l.NgayHen))
            FROM dbo.LICH_HEN_SPA l WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.CA_DAY c WITH (HOLDLOCK) ON c.MaCa = l.MaCa
            WHERE l.MaLichSpa = @MaLichSpa AND l.MaHV = @MaHV AND l.MaHD = @MaHD
              AND l.MaCN = @MaCN AND l.TrangThai = N'DaDat';
            IF @BatDauCuVN IS NULL
                THROW 56205, N'Chỉ được đổi lịch Đã đặt thuộc đúng hội viên và vé.', 1;
        END;

        IF EXISTS (
            SELECT 1 FROM dbo.LICH_HEN_SPA WITH (UPDLOCK, HOLDLOCK)
            WHERE MaHD = @MaHD AND TrangThai <> N'DaHuy'
              AND (@MaLichSpa IS NULL OR MaLichSpa <> @MaLichSpa)
        )
            THROW 56206, N'Vé đã được giữ chỗ hoặc đã sử dụng.', 1;

        -- Mã ca khác nhau vẫn có thể chồng giờ trong danh mục dùng chung.
        IF EXISTS (
            SELECT 1 FROM dbo.LICH_HEN_SPA l WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.CA_DAY c WITH (HOLDLOCK) ON c.MaCa = l.MaCa
            WHERE l.MaKTV = @MaKTV AND l.NgayHen = @NgayHen AND l.TrangThai <> N'DaHuy'
              AND (@MaLichSpa IS NULL OR l.MaLichSpa <> @MaLichSpa)
              AND c.GioBatDau < @GioKetThuc AND c.GioKetThuc > @GioBatDau
        )
            THROW 56207, N'Kỹ thuật viên đã có lịch trùng giờ.', 1;

        DECLARE @HienTaiUTC DATETIME2(7) = SYSUTCDATETIME();
        DECLARE @HienTaiVN DATETIME2(7) = DATEADD(HOUR, 7, @HienTaiUTC);
        -- NgayLap có độ chính xác giây. So cùng kiểu để khớp cách SQL Server làm tròn khi lưu.
        IF @NgayLap > CONVERT(DATETIME2(0), @HienTaiUTC) OR @BatDauVN <= @HienTaiVN
           OR (@BatDauCuVN IS NOT NULL AND @HienTaiVN > DATEADD(HOUR, -2, @BatDauCuVN))
            THROW 56208, N'Hóa đơn có ngày lập trong tương lai, ca đã bắt đầu hoặc đã quá hạn đổi lịch.', 1;

        IF @MaLichSpa IS NULL
        BEGIN
            INSERT dbo.LICH_HEN_SPA (MaHV, MaHD, MaCN, MaKTV, MaChuyenMon, NgayHen, MaCa)
            VALUES (@MaHV, @MaHD, @MaCN, @MaKTV, @MaChuyenMon, @NgayHen, @MaCa);
            SET @MaLichSpa = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
            UPDATE dbo.LICH_HEN_SPA
            SET MaKTV = @MaKTV, MaChuyenMon = @MaChuyenMon, NgayHen = @NgayHen, MaCa = @MaCa
            WHERE MaLichSpa = @MaLichSpa;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
