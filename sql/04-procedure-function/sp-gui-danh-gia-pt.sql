/*
    Task 7 — Vỹ: BR-REV02–04, RB-DOM-06, RB-TUP-06, RB-REL-09.
    Điểm gọi tin cậy lấy MaHV từ danh tính đã xác thực. SQL Server 2022.
    Không sửa chi tiết buổi tập để đánh dấu: tồn tại DANH_GIA_PT là đã đánh giá.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_GuiDanhGiaPT
    @MaHV INT,
    @MaBuoiTap INT,
    @SoSao INT,
    @NhanXet NVARCHAR(500) = NULL,
    @MaDanhGia INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @MaDanhGia = NULL;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Gửi đánh giá PT cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    DECLARE @MaLichHen INT, @MaDKBanDau INT, @MaDKSau INT, @DKKhoa INT,
        @HVLich INT, @TrangThai NVARCHAR(20), @BuoiKhoa INT, @NgayDanhGiaUTC DATETIME2(0);
    IF @MaHV IS NULL OR @MaHV <= 0 OR @MaBuoiTap IS NULL OR @MaBuoiTap <= 0
        THROW 57200, N'Cần mã hội viên và mã buổi tập hợp lệ để gửi đánh giá.', 1;
    IF @SoSao IS NULL OR @SoSao NOT BETWEEN 1 AND 5
        THROW 57201, N'Điểm đánh giá phải là số nguyên từ 1 đến 5.', 1;
    SELECT @MaLichHen = bt.MaLichHen, @MaDKBanDau = lh.MaDK
    FROM dbo.CHI_TIET_BUOI_TAP bt WITH (READCOMMITTEDLOCK)
    JOIN dbo.LICH_HEN_PT lh WITH (READCOMMITTEDLOCK) ON lh.MaLichHen = bt.MaLichHen
    WHERE bt.MaBuoiTap = @MaBuoiTap;
    IF @MaLichHen IS NULL THROW 57202, N'Buổi tập không tồn tại.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT @DKKhoa = MaDK FROM dbo.DANG_KY_GOI WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDKBanDau;
        SELECT @MaDKSau = MaDK, @HVLich = MaHV, @TrangThai = TrangThai
        FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK) WHERE MaLichHen = @MaLichHen;
        SELECT @BuoiKhoa = MaBuoiTap FROM dbo.CHI_TIET_BUOI_TAP WITH (HOLDLOCK)
        WHERE MaBuoiTap = @MaBuoiTap AND MaLichHen = @MaLichHen;
        IF @DKKhoa IS NULL OR @MaDKSau IS NULL OR @MaDKSau <> @MaDKBanDau OR @BuoiKhoa IS NULL
            THROW 57203, N'Liên kết buổi tập đã thay đổi; tải lại dữ liệu trước khi đánh giá.', 1;
        IF @HVLich <> @MaHV
            THROW 57204, N'Hội viên chỉ được đánh giá buổi tập của chính mình.', 1;
        IF @TrangThai <> N'HoanThanh'
            THROW 57205, N'Chỉ được đánh giá buổi tập đã hoàn thành.', 1;
        IF EXISTS (SELECT 1 FROM dbo.DANH_GIA_PT WITH (UPDLOCK, HOLDLOCK) WHERE MaBuoiTap = @MaBuoiTap)
            THROW 57206, N'Buổi tập đã được đánh giá; mỗi buổi chỉ được gửi một lần.', 1;
        SET @NgayDanhGiaUTC = DATETRUNC(SECOND, SYSUTCDATETIME());
        INSERT dbo.DANH_GIA_PT (MaBuoiTap, SoSao, NhanXet, NgayDanhGia)
        VALUES (@MaBuoiTap, @SoSao, @NhanXet, @NgayDanhGiaUTC);
        SET @MaDanhGia = CONVERT(INT, SCOPE_IDENTITY());
        COMMIT TRANSACTION;
        SELECT @MaDanhGia AS MaDanhGia, @MaBuoiTap AS MaBuoiTap,
            @SoSao AS SoSao, @NhanXet AS NhanXet, @NgayDanhGiaUTC AS NgayDanhGiaUTC;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @MaDanhGia = NULL;
        IF ERROR_NUMBER() IN (2601, 2627)
            THROW 57206, N'Buổi tập đã được đánh giá; mỗi buổi chỉ được gửi một lần.', 1;
        THROW;
    END CATCH;
END;
GO
