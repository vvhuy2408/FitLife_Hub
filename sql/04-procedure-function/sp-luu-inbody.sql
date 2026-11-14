/*
    Task 7 — Vỹ: BR-INB01/02, RB-REL-09; SQL Server 2022.
    NULL MaInBody: thêm một lần đo. Có MaInBody: sửa đúng bản ghi đó.
    Không đổi liên kết lần đo; không trừ buổi/ghi hoa hồng khi nhập bổ sung.
    Điểm gọi tin cậy truyền MaHLV đã xác thực và MaHV của buổi tập.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_LuuInBody
    @MaHLV INT,
    @MaHV INT,
    @MaBuoiTap INT,
    @NgayDo DATE,
    @ChieuCao DECIMAL(5,2),
    @CanNang DECIMAL(5,2),
    @TyLeMo_PBF DECIMAL(5,2),
    @KhoiLuongCo_SMM DECIMAL(5,2),
    @GhiChu NVARCHAR(255) = NULL,
    @MaInBody INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaInBodyNhap INT = @MaInBody;
    SET @MaInBody = NULL;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Lưu InBody cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaHLV IS NULL OR @MaHLV <= 0 OR @MaHV IS NULL OR @MaHV <= 0
        OR @MaBuoiTap IS NULL OR @MaBuoiTap <= 0 OR @NgayDo IS NULL
        OR (@MaInBodyNhap IS NOT NULL AND @MaInBodyNhap <= 0)
        THROW 58100, N'Cần đúng mã PT, hội viên, buổi tập, ngày đo và mã InBody khi sửa.', 1;
    IF @ChieuCao IS NULL OR @ChieuCao <= 0 OR @CanNang IS NULL OR @CanNang <= 0
        OR @TyLeMo_PBF IS NULL OR @TyLeMo_PBF <= 0
        OR @KhoiLuongCo_SMM IS NULL OR @KhoiLuongCo_SMM <= 0
        THROW 58101, N'Các chỉ số InBody phải dương và thuộc miền DECIMAL(5,2) của lược đồ.', 1;

    DECLARE @MaLichHen INT, @MaDKBanDau INT, @MaDKSau INT, @DKKhoa INT,
        @PTLich INT, @HVLich INT, @TrangThai NVARCHAR(20), @BuoiKhoa INT,
        @InBodyKhoa INT, @PTCu INT, @HVCu INT, @BuoiCu INT, @BMI DECIMAL(5,2);
    DECLARE @TuSoBMI DECIMAL(38,0), @MauSoBMI DECIMAL(38,0),
        @DuBMI DECIMAL(38,0), @BMIx100 DECIMAL(38,0), @CaoX100 DECIMAL(38,0);
    -- BMI=kg*10000/cm^2. Tính số phần trăm BMI bằng số nguyên chính xác,
    -- rồi làm tròn half-up; tránh làm tròn sớm trong phép chia DECIMAL.
    SET @CaoX100 = CONVERT(DECIMAL(38,0), @ChieuCao * 100);
    SET @TuSoBMI = CONVERT(DECIMAL(38,0), @CanNang * 100) * 100000000;
    SET @MauSoBMI = @CaoX100 * @CaoX100;
    SET @DuBMI = @TuSoBMI % @MauSoBMI;
    SET @BMIx100 = (@TuSoBMI - @DuBMI) / @MauSoBMI
        + CASE WHEN @DuBMI * 2 >= @MauSoBMI THEN 1 ELSE 0 END;
    IF @BMIx100 <= 0 OR @BMIx100 > 99999
        THROW 58102, N'BMI sau làm tròn phải dương và lưu được trong DECIMAL(5,2).', 1;
    SET @BMI = CONVERT(DECIMAL(5,2), @BMIx100 / 100.0);

    SELECT @MaLichHen = bt.MaLichHen, @MaDKBanDau = lh.MaDK
    FROM dbo.CHI_TIET_BUOI_TAP bt WITH (READCOMMITTEDLOCK)
    JOIN dbo.LICH_HEN_PT lh WITH (READCOMMITTEDLOCK) ON lh.MaLichHen = bt.MaLichHen
    WHERE bt.MaBuoiTap = @MaBuoiTap;
    IF @MaLichHen IS NULL THROW 58103, N'Buổi tập không tồn tại.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT @DKKhoa = MaDK FROM dbo.DANG_KY_GOI WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDKBanDau;
        SELECT @MaDKSau = MaDK, @PTLich = MaHLV, @HVLich = MaHV, @TrangThai = TrangThai
        FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK) WHERE MaLichHen = @MaLichHen;
        SELECT @BuoiKhoa = MaBuoiTap FROM dbo.CHI_TIET_BUOI_TAP WITH (HOLDLOCK)
        WHERE MaBuoiTap = @MaBuoiTap AND MaLichHen = @MaLichHen;
        IF @DKKhoa IS NULL OR @MaDKSau IS NULL OR @MaDKSau <> @MaDKBanDau OR @BuoiKhoa IS NULL
            THROW 58104, N'Liên kết buổi tập đã thay đổi; tải lại dữ liệu trước khi lưu.', 1;
        IF @PTLich <> @MaHLV
            THROW 58105, N'Chỉ PT phụ trách buổi tập được thêm hoặc sửa InBody.', 1;
        IF @HVLich <> @MaHV
            THROW 58106, N'Hội viên được đo phải đúng hội viên của buổi tập.', 1;
        IF @TrangThai <> N'HoanThanh'
            THROW 58107, N'Chỉ được lưu InBody cho buổi tập đã hoàn thành.', 1;

        IF @MaInBodyNhap IS NULL
        BEGIN
            INSERT dbo.CHI_SO_THE_HINH
                (MaHV, MaHLV, MaBuoiTap, NgayDo, ChieuCao, CanNang, TyLeMo_PBF, KhoiLuongCo_SMM, BMI, GhiChu)
            VALUES (@MaHV, @MaHLV, @MaBuoiTap, @NgayDo, @ChieuCao, @CanNang,
                @TyLeMo_PBF, @KhoiLuongCo_SMM, @BMI, @GhiChu);
            SET @MaInBody = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            SELECT @InBodyKhoa = MaInBody, @PTCu = MaHLV, @HVCu = MaHV, @BuoiCu = MaBuoiTap
            FROM dbo.CHI_SO_THE_HINH WITH (UPDLOCK, HOLDLOCK) WHERE MaInBody = @MaInBodyNhap;
            IF @InBodyKhoa IS NULL
                THROW 58108, N'Bản ghi InBody cần sửa không tồn tại.', 1;
            IF @PTCu <> @MaHLV OR @HVCu <> @MaHV OR @BuoiCu <> @MaBuoiTap
                THROW 58109, N'Không được đổi PT, hội viên hoặc buổi tập của bản ghi InBody.', 1;
            UPDATE dbo.CHI_SO_THE_HINH
            SET NgayDo = @NgayDo, ChieuCao = @ChieuCao, CanNang = @CanNang,
                TyLeMo_PBF = @TyLeMo_PBF, KhoiLuongCo_SMM = @KhoiLuongCo_SMM,
                BMI = @BMI, GhiChu = @GhiChu
            WHERE MaInBody = @MaInBodyNhap;
            SET @MaInBody = @MaInBodyNhap;
        END;
        COMMIT TRANSACTION;
        SELECT @MaInBody AS MaInBody, @MaBuoiTap AS MaBuoiTap,
            @MaHV AS MaHV, @MaHLV AS MaHLV, @NgayDo AS NgayDo, @BMI AS BMI,
            CASE WHEN @MaInBodyNhap IS NULL THEN N'ThemMoi' ELSE N'CapNhat' END AS ThaoTac;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @MaInBody = NULL;
        THROW;
    END CATCH;
END;
GO
