/*
    Task 7 - Vỹ: CN20 / BR-GOAL01–04, mục tiêu thuộc đúng hội viên.
    Cài sau Final.sql trong CSDL đã chọn; SQL Server 2022.
    MaHV phải đến từ điểm gọi tin cậy/ánh xạ SQL USER, không lấy trực tiếp từ UI.
    Không tự kết luận đạt mục tiêu từ InBody; hội viên cập nhật trạng thái.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_LuuMucTieuTapLuyen
    @MaHV INT,
    @LoaiMucTieu NVARCHAR(50),
    @CanNangMucTieu DECIMAL(5,2) = NULL,
    @HanHoanThanh DATE = NULL,
    @TrangThai NVARCHAR(20) = N'DangThucHien',
    @MaMucTieu INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Lưu mục tiêu cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    IF @MaHV IS NULL OR @LoaiMucTieu IS NULL
       OR @LoaiMucTieu NOT IN (N'Giảm mỡ', N'Tăng cơ', N'Giữ dáng')
       OR (@CanNangMucTieu IS NOT NULL AND @CanNangMucTieu <= 0)
       OR @TrangThai IS NULL OR @TrangThai NOT IN (N'DangThucHien', N'DatDuoc', N'Huy')
        THROW 58400, N'Hội viên, loại mục tiêu, cân nặng hoặc trạng thái không hợp lệ.', 1;
    IF @MaMucTieu IS NULL AND @TrangThai <> N'DangThucHien'
        THROW 58401, N'Mục tiêu mới phải ở trạng thái DangThucHien.', 1;
    DECLARE @MaMoi INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WITH (HOLDLOCK) WHERE MaHV = @MaHV)
            THROW 58402, N'Hội viên không tồn tại.', 1;
        IF @MaMucTieu IS NULL
        BEGIN
            INSERT dbo.MUC_TIEU_TAP_LUYEN
                (MaHV, LoaiMucTieu, CanNangMucTieu, HanHoanThanh, TrangThai)
            VALUES (@MaHV, @LoaiMucTieu, @CanNangMucTieu, @HanHoanThanh, N'DangThucHien');
            SET @MaMoi = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.MUC_TIEU_TAP_LUYEN WITH (UPDLOCK, HOLDLOCK)
                           WHERE MaMucTieu = @MaMucTieu AND MaHV = @MaHV)
                THROW 58403, N'Mục tiêu không tồn tại hoặc không thuộc hội viên này.', 1;
            UPDATE dbo.MUC_TIEU_TAP_LUYEN
            SET LoaiMucTieu = @LoaiMucTieu, CanNangMucTieu = @CanNangMucTieu,
                HanHoanThanh = @HanHoanThanh, TrangThai = @TrangThai
            WHERE MaMucTieu = @MaMucTieu AND MaHV = @MaHV;
            SET @MaMoi = @MaMucTieu;
        END;
        COMMIT TRANSACTION;
        SET @MaMucTieu = @MaMoi;
        SELECT MaMucTieu, MaHV, LoaiMucTieu, CanNangMucTieu, HanHoanThanh, TrangThai
        FROM dbo.MUC_TIEU_TAP_LUYEN WHERE MaMucTieu = @MaMoi AND MaHV = @MaHV;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_XemMucTieuTapLuyen
    @MaHV INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaHV IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
        THROW 58402, N'Hội viên không tồn tại.', 1;
    SELECT MaMucTieu, MaHV, LoaiMucTieu, CanNangMucTieu, HanHoanThanh, TrangThai
    FROM dbo.MUC_TIEU_TAP_LUYEN
    WHERE MaHV = @MaHV
    ORDER BY MaMucTieu DESC;

    -- Tập thứ hai: lần đo gần nhất hợp lệ; không suy trạng thái mục tiêu tự động.
    SELECT TOP (1) i.MaInBody, i.MaHV, i.MaHLV, i.MaBuoiTap, i.NgayDo,
           i.ChieuCao, i.CanNang, i.TyLeMo_PBF, i.KhoiLuongCo_SMM, i.BMI, i.GhiChu
    FROM dbo.CHI_SO_THE_HINH AS i
    INNER JOIN dbo.CHI_TIET_BUOI_TAP AS bt ON bt.MaBuoiTap = i.MaBuoiTap
    INNER JOIN dbo.LICH_HEN_PT AS lh ON lh.MaLichHen = bt.MaLichHen
    WHERE i.MaHV = @MaHV AND lh.MaHV = i.MaHV AND lh.MaHLV = i.MaHLV
      AND lh.TrangThai = N'HoanThanh'
    ORDER BY i.NgayDo DESC, i.MaInBody DESC;
END;
GO
