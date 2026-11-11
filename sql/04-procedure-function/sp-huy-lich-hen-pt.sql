/*
    Task 6 - Vỹ: hủy lịch PT (BR-PT05–06, RB-REL-15).
    Cài sau schema/FK trong CSDL đã chọn; SQL Server 2022.
    Điểm gọi tin cậy đã xác thực hội viên và truyền đúng MaHV.
    Tham số MaHV chỉ dùng kiểm tra chủ lịch, không tự chứng minh danh tính.
    NgayTap/GioBatDau là giờ Việt Nam; ThoiDiemHuy do thủ tục này ghi là UTC.
    Gọi độc lập ngoài transaction; đặt/hủy/hoàn thành cùng khóa MaDK trước lịch.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_HuyLichHenPT
    @MaHV INT,
    @MaLichHen INT
AS
BEGIN
    SET NOCOUNT ON;
    -- RAISERROR không hủy transaction do bên gọi đang quản lý.
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Hủy lịch PT cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;

    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET ANSI_NULLS ON;
    SET QUOTED_IDENTIFIER ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaHV IS NULL OR @MaLichHen IS NULL
        THROW 56100, N'Hủy lịch PT cần MaHV và MaLichHen.', 1;

    DECLARE @MaDKBanDau INT, @MaDKKhoa INT, @MaHV_DK INT;
    DECLARE @MaDKSau INT, @MaHV_Lich INT, @MaCa INT;
    DECLARE @NgayTap DATE, @TrangThai NVARCHAR(20), @ThoiDiemHuyCu DATETIME2(0);
    DECLARE @GioBatDau TIME(0), @GioKetThuc TIME(0);
    DECLARE @BatDauUTC DATETIME2(7), @HienTaiUTC DATETIME2(7), @ThoiDiemHuyUTC DATETIME2(0);

    -- Chỉ dò MaDK; không giữ khóa lịch rồi mới xin khóa đăng ký.
    -- MaDK và các điều kiện sẽ được đọc lại sau khi đã có khóa.
    SELECT @MaDKBanDau = MaDK
    FROM dbo.LICH_HEN_PT WITH (READCOMMITTEDLOCK)
    WHERE MaLichHen = @MaLichHen;
    IF @MaDKBanDau IS NULL
        THROW 56101, N'Lịch PT không tồn tại.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaDKKhoa = MaDK, @MaHV_DK = MaHV
        FROM dbo.DANG_KY_GOI WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDKBanDau;
        IF @MaDKKhoa IS NULL
            THROW 56105, N'Lịch PT không có đăng ký nguồn hợp lệ.', 1;

        SELECT @MaDKSau = MaDK, @MaHV_Lich = MaHV, @MaCa = MaCa,
               @NgayTap = NgayTap, @TrangThai = TrangThai, @ThoiDiemHuyCu = ThoiDiemHuy
        FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE MaLichHen = @MaLichHen;
        IF @MaDKSau IS NULL
            THROW 56101, N'Lịch PT không còn tồn tại.', 1;
        IF @MaDKSau <> @MaDKBanDau
            THROW 56106, N'Đăng ký của lịch đã thay đổi; đọc lại lịch trước khi gửi yêu cầu mới.', 1;
        IF @MaHV_Lich <> @MaHV
            THROW 56102, N'Hội viên chỉ được hủy lịch PT của mình.', 1;
        IF @TrangThai <> N'DaDat'
            THROW 56103, N'Chỉ được hủy lịch PT đang ở trạng thái DaDat.', 1;
        IF @MaHV_DK <> @MaHV_Lich OR @ThoiDiemHuyCu IS NOT NULL
            THROW 56105, N'Liên kết hoặc trạng thái dữ liệu lịch PT không hợp lệ.', 1;

        -- Không xét hiệu lực/số buổi đăng ký: hủy không cần còn buổi để giữ chỗ.
        -- Từ chối bộ dữ liệu lỗi đã có chi tiết buổi tập nhưng lịch vẫn DaDat.
        IF EXISTS (SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP WITH (HOLDLOCK) WHERE MaLichHen = @MaLichHen)
            THROW 56105, N'Lịch DaDat đã có chi tiết buổi tập; cần kiểm tra dữ liệu trước khi hủy.', 1;

        SELECT @GioBatDau = GioBatDau, @GioKetThuc = GioKetThuc
        FROM dbo.CA_DAY WITH (HOLDLOCK)
        WHERE MaCa = @MaCa;
        IF @GioBatDau IS NULL OR @GioKetThuc IS NULL OR @NgayTap IS NULL
            OR @NgayTap < CONVERT(DATE, '00010102', 112)
            OR DATEDIFF(SECOND, @GioBatDau, @GioKetThuc) <> 3600
            OR @GioBatDau < CONVERT(TIME(0), '06:00:00')
            OR @GioKetThuc > CONVERT(TIME(0), '21:00:00')
            THROW 56105, N'Ngày tập hoặc ca của lịch PT không hợp lệ.', 1;

        SET @BatDauUTC = DATEADD(HOUR, -7,
            DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00:00'), @GioBatDau),
                    CONVERT(DATETIME2(7), @NgayTap)));

        -- Lấy giờ SAU chờ khóa; so sánh đủ phần lẻ trước khi cắt giây để lưu.
        -- Đúng mốc hai giờ được phép, muộn hơn mốc dù chỉ phần lẻ giây bị từ chối.
        SET @HienTaiUTC = SYSUTCDATETIME();
        IF @HienTaiUTC > DATEADD(HOUR, -2, @BatDauUTC)
            THROW 56104, N'Chỉ được hủy lịch PT trước giờ bắt đầu ca ít nhất hai giờ.', 1;
        SET @ThoiDiemHuyUTC = DATETRUNC(SECOND, @HienTaiUTC);

        UPDATE dbo.LICH_HEN_PT
        SET TrangThai = N'DaHuy', ThoiDiemHuy = @ThoiDiemHuyUTC
        WHERE MaLichHen = @MaLichHen;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT @MaLichHen AS MaLichHen, N'DaHuy' AS TrangThai,
           @ThoiDiemHuyUTC AS ThoiDiemHuyUTC;
END;
GO
