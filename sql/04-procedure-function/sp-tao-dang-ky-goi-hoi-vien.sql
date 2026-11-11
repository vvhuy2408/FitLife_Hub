-- Task 6. Cài sau Final.sql. Gọi từ transaction thanh toán, sau đầu và chi tiết hóa đơn.
-- Bên gọi chịu trách nhiệm xác thực hội viên/nhân sự, xác nhận thanh toán và COMMIT/ROLLBACK.
CREATE OR ALTER PROCEDURE dbo.sp_TaoDangKyGoi
    @MaHD INT,
    @MaDKGiaHan INT = NULL,
    @SoDangKyTao INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @SoDangKyTao = 0;

    IF XACT_STATE() <> 1
        THROW 52600, N'Cần transaction thanh toán còn hiệu lực.', 1;

    DECLARE @MaHV INT, @MaCNHoaDon INT, @KenhBan NVARCHAR(20), @NgayLapUTC DATETIME2(0);
    SELECT @MaHV = MaHV, @MaCNHoaDon = MaCN, @KenhBan = KenhBan, @NgayLapUTC = NgayLap
    FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK)
    WHERE MaHD = @MaHD;

    IF @NgayLapUTC IS NULL
        THROW 52601, N'Không tìm thấy hóa đơn thanh toán.', 1;

    DECLARE @Dong TABLE (
        MaGoi INT NULL,
        LoaiGoi NVARCHAR(50) NULL,
        SoLuong INT NOT NULL,
        ThoiHanThang INT NULL,
        SoBuoiPT INT NULL
    );
    INSERT @Dong (MaGoi, LoaiGoi, SoLuong, ThoiHanThang, SoBuoiPT)
    SELECT ct.MaGoi, CASE WHEN ct.MaSP IS NOT NULL THEN N'BanLe' ELSE g.LoaiGoi END,
        ct.SoLuong, g.ThoiHanThang, g.SoBuoiPT
    FROM dbo.CHI_TIET_HOA_DON ct WITH (HOLDLOCK)
    LEFT JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = ct.MaGoi
    WHERE ct.MaHD = @MaHD;

    IF NOT EXISTS (SELECT 1 FROM @Dong)
        OR EXISTS (SELECT 1 FROM @Dong WHERE LoaiGoi IS NULL)
        OR EXISTS (SELECT 1 FROM @Dong WHERE MaGoi IS NOT NULL GROUP BY MaGoi HAVING COUNT(*) > 1)
        THROW 52602, N'Hóa đơn phải có chi tiết hợp lệ và mỗi mã gói chỉ xuất hiện một lần.', 1;

    IF EXISTS (SELECT 1 FROM @Dong WHERE LoaiGoi IN (N'BanLe', N'VeSpaLe'))
    BEGIN
        IF @KenhBan <> N'TaiQuay' OR @MaDKGiaHan IS NOT NULL
            OR EXISTS (SELECT 1 FROM @Dong WHERE LoaiGoi IN (N'TronGoi', N'GoiPT'))
            OR (EXISTS (SELECT 1 FROM @Dong WHERE LoaiGoi = N'VeSpaLe')
                AND (@MaHV IS NULL OR (SELECT COUNT(*) FROM @Dong) <> 1
                    OR EXISTS (SELECT 1 FROM @Dong WHERE SoLuong <> 1)))
            THROW 52603, N'Hóa đơn bán lẻ hoặc vé Spa sai loại, số lượng hoặc kênh bán.', 1;
        RETURN;
    END;

    -- Khóa theo hội viên để hai hóa đơn gia hạn không cùng tính từ một mốc.
    DECLARE @MaCNDangKyHV INT;
    SELECT @MaCNDangKyHV = MaCN
    FROM dbo.HOI_VIEN WITH (UPDLOCK, HOLDLOCK)
    WHERE MaHV = @MaHV;
    IF @MaCNDangKyHV IS NULL
        THROW 52604, N'Hóa đơn gói phải thuộc một hội viên.', 1;

    IF EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI WITH (READCOMMITTEDLOCK) WHERE MaHD = @MaHD)
        THROW 52605, N'Hóa đơn đã có đăng ký. Không tạo trùng khi gọi lại.', 1;

    IF @KenhBan = N'Online'
    BEGIN
        IF @MaDKGiaHan IS NULL OR @MaCNDangKyHV <> @MaCNHoaDon
            THROW 52606, N'Gia hạn online cần đăng ký cũ và hóa đơn thuộc chi nhánh của hội viên.', 1;
        IF NOT EXISTS (
            SELECT 1 FROM dbo.THE_HOI_VIEN WITH (HOLDLOCK)
            WHERE MaHV = @MaHV AND TrangThai = N'DangHoatDong'
        )
            THROW 52607, N'Gia hạn online cần thẻ đang hoạt động.', 1;
    END;

    DECLARE @NgayMuaVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayLapUTC));
    DECLARE @NgayBatDauTron DATE = @NgayMuaVN, @MaCNPT INT = @MaCNHoaDon;

    IF @MaDKGiaHan IS NOT NULL
    BEGIN
        IF (SELECT COUNT(*) FROM @Dong) <> 1 OR EXISTS (SELECT 1 FROM @Dong WHERE SoLuong <> 1)
            THROW 52608, N'Mỗi hóa đơn gia hạn chỉ gồm một gói, số lượng một.', 1;

        DECLARE @LoaiMoi NVARCHAR(50) = (SELECT LoaiGoi FROM @Dong);
        DECLARE @LoaiCu NVARCHAR(50), @TrangThaiCu NVARCHAR(20), @NgayHetHanCu DATE, @MaCNCu INT;
        SELECT @LoaiCu = g.LoaiGoi, @TrangThaiCu = dk.TrangThai,
            @NgayHetHanCu = dk.NgayHetHan, @MaCNCu = dk.MaCN
        FROM dbo.DANG_KY_GOI dk WITH (HOLDLOCK)
        JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = dk.MaGoi
        WHERE dk.MaDK = @MaDKGiaHan AND dk.MaHV = @MaHV
            AND dk.NgayBatDau <= @NgayMuaVN AND dk.TrangThai <> N'DaHuy';
        IF @LoaiCu IS NULL OR @LoaiCu <> @LoaiMoi
            THROW 52609, N'Đăng ký gia hạn phải đúng hội viên, cùng loại, đã bắt đầu và chưa hủy.', 1;

        IF @LoaiMoi = N'GoiPT'
            SET @MaCNPT = @MaCNCu;
        ELSE IF @TrangThaiCu = N'DangHoatDong' AND @NgayHetHanCu >= @NgayMuaVN
        BEGIN
            DECLARE @HanNoiTiep DATE = @NgayHetHanCu;
            WHILE @HanNoiTiep IS NOT NULL
            BEGIN
                SET @NgayBatDauTron = DATEADD(DAY, 1, @HanNoiTiep);
                SELECT @HanNoiTiep = MAX(dk.NgayHetHan)
                FROM dbo.DANG_KY_GOI dk WITH (READCOMMITTEDLOCK)
                JOIN dbo.GOI_DICH_VU g WITH (READCOMMITTEDLOCK) ON g.MaGoi = dk.MaGoi
                WHERE dk.MaHV = @MaHV AND g.LoaiGoi = N'TronGoi' AND dk.TrangThai = N'DangHoatDong'
                    AND dk.NgayBatDau <= @NgayBatDauTron AND dk.NgayHetHan >= @NgayBatDauTron;
            END;
        END
        ELSE IF EXISTS (
            SELECT 1
            FROM dbo.DANG_KY_GOI dk WITH (READCOMMITTEDLOCK)
            JOIN dbo.GOI_DICH_VU g WITH (READCOMMITTEDLOCK) ON g.MaGoi = dk.MaGoi
            WHERE dk.MaHV = @MaHV AND g.LoaiGoi = N'TronGoi' AND dk.TrangThai = N'DangHoatDong'
                AND @NgayMuaVN BETWEEN dk.NgayBatDau AND dk.NgayHetHan
        )
            THROW 52610, N'Hội viên còn Trọn gói hiệu lực. Chọn đăng ký còn hiệu lực để gia hạn.', 1;
    END;

    INSERT dbo.DANG_KY_GOI (MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau,
        NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
    SELECT @MaHV, d.MaGoi, @MaHD, CASE WHEN d.LoaiGoi = N'GoiPT' THEN @MaCNPT END, @NgayLapUTC,
        CASE WHEN d.LoaiGoi = N'TronGoi' THEN @NgayBatDauTron ELSE @NgayMuaVN END,
        DATEADD(MONTH, d.ThoiHanThang, @NgayBatDauTron), d.SoBuoiPT, d.SoBuoiPT, N'DangHoatDong'
    FROM @Dong d
    CROSS APPLY GENERATE_SERIES(1, d.SoLuong);

    SET @SoDangKyTao = @@ROWCOUNT;
END;
GO
