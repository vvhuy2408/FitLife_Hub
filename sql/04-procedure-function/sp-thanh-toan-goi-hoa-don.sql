-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Task 6 / Quyên. Thanh toán hóa đơn gói (Trọn gói, PT) hoặc vé Spa lẻ (CN02, CN03, KB3).
-- Cài sau Final.sql, sp-thanh-toan-chung-hoa-don.sql và sp-tao-dang-ky-goi-hoi-vien.sql (Huy).

-- Phân vai: thủ tục này lo tiền, voucher, chi tiết hóa đơn và Loyalty; dbo.sp_TaoDangKyGoi
-- tạo đăng ký trong cùng transaction (Trọn gói có hạn, PT có số buổi và chi nhánh, vé Spa không tạo).
CREATE OR ALTER PROCEDURE dbo.sp_LapHoaDonGoi
    @MaHV          INT,
    @KenhBan       NVARCHAR(20),                -- TaiQuay / Online
    @PhuongThucTT  NVARCHAR(20),                -- TienMat / The / VNPay (Online: The / VNPay)
    @DanhSachGoi   dbo.DS_GOI_BAN READONLY,
    @MaCN          INT          = NULL,         -- TaiQuay: bắt buộc. Online: NULL = chi nhánh đăng ký của hội viên
    @MaNV          INT          = NULL,         -- TaiQuay: lễ tân lập. Online: phải NULL
    @MaDoi         INT          = NULL,         -- lượt đổi voucher muốn dùng
    @MaDKGiaHan    INT          = NULL,         -- đăng ký cũ khi gia hạn; NULL khi mua mới
    @NgayLapUTC    DATETIME2(0) = NULL,         -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/nạp lại
    @MaHD          INT          = NULL OUTPUT,
    @SoDangKyTao   INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaHD = NULL;
    SET @SoDangKyTao = NULL;

    IF @NgayLapUTC IS NULL
        SET @NgayLapUTC = SYSUTCDATETIME();

    -- ===== A. Kiểm tra đầu vào không cần đọc bảng =====
    IF @PhuongThucTT IS NULL OR @PhuongThucTT NOT IN (N'TienMat', N'The', N'VNPay')
        THROW 59201, N'Phương thức thanh toán phải là TienMat, The hoặc VNPay (RB-DOM-07).', 1;

    IF @KenhBan IS NULL OR @KenhBan NOT IN (N'TaiQuay', N'Online')
        THROW 59202, N'Kênh bán phải là TaiQuay hoặc Online (RB-DOM-08).', 1;

    IF @MaHV IS NULL
        THROW 59203, N'Hóa đơn gói hoặc vé Spa phải gắn hội viên (RB-REL-11).', 1;

    IF NOT EXISTS (SELECT 1 FROM @DanhSachGoi)
        THROW 59204, N'Hóa đơn phải có ít nhất một dòng gói (BR-BILL04).', 1;

    IF EXISTS (SELECT 1 FROM @DanhSachGoi WHERE MaGoi IS NULL OR SoLuong IS NULL OR SoLuong <= 0)
        THROW 59205, N'Mỗi dòng phải có mã gói và số lượng lớn hơn 0 (RB-DOM-10).', 1;

    IF @KenhBan = N'Online'
    BEGIN
        IF @MaNV IS NOT NULL
            THROW 59206, N'Hóa đơn Online không có nhân viên lập (RB-ATT-13).', 1;
        IF @PhuongThucTT = N'TienMat'
            THROW 59207, N'Hóa đơn Online chỉ thanh toán bằng thẻ hoặc VNPay (RB-ATT-13).', 1;
    END
    ELSE
    BEGIN
        IF @MaNV IS NULL
            THROW 59208, N'Hóa đơn tại quầy phải có nhân viên lập (RB-ATT-13).', 1;
        IF @MaCN IS NULL
            THROW 59209, N'Hóa đơn tại quầy phải có chi nhánh.', 1;
    END;

    -- Mỗi mã gói chỉ một dòng trong hóa đơn (BR-BILL05, RB-TUP-15): gom số lượng theo mã.
    DECLARE @Gom TABLE
    (
        MaGoi   INT           NOT NULL PRIMARY KEY,
        SoLuong INT           NOT NULL,
        LoaiGoi NVARCHAR(50)  NULL,
        DonGia  DECIMAL(18,0) NULL
    );
    INSERT @Gom (MaGoi, SoLuong)
    SELECT MaGoi, SUM(SoLuong)
    FROM @DanhSachGoi
    GROUP BY MaGoi;

    DECLARE @MaCNHV INT, @TongTien DECIMAL(18,0), @GiamGia DECIMAL(18,0), @SoDKCan INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- ===== B. Hội viên, chi nhánh, người lập =====
        SELECT @MaCNHV = MaCN FROM dbo.HOI_VIEN WHERE MaHV = @MaHV;
        IF @MaCNHV IS NULL
            THROW 59210, N'Hội viên không tồn tại.', 1;

        IF @KenhBan = N'Online'
        BEGIN
            -- Hóa đơn online thuộc chi nhánh đăng ký của hội viên (BR-BILL03).
            IF @MaCN IS NULL
                SET @MaCN = @MaCNHV;
            ELSE IF @MaCN <> @MaCNHV
                THROW 59211, N'Hóa đơn Online phải thuộc chi nhánh đăng ký của hội viên (BR-BILL03).', 1;
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
                THROW 59212, N'Chi nhánh không tồn tại.', 1;

            -- Lễ tân lập hóa đơn gói và vé Spa (BR-BILL02, RB-REL-12).
            EXEC dbo.sp_KiemTraNguoiLapHoaDon
                @MaNV = @MaNV, @MaCN = @MaCN, @NgayLapUTC = @NgayLapUTC, @TenCV = N'LeTan';
        END;

        -- ===== C. Loại gói và giá hiện tại =====
        UPDATE g
        SET LoaiGoi = gd.LoaiGoi,
            DonGia  = gd.GiaTien
        FROM @Gom g
        JOIN dbo.GOI_DICH_VU gd ON gd.MaGoi = g.MaGoi;

        IF EXISTS (SELECT 1 FROM @Gom WHERE LoaiGoi IS NULL)
            THROW 59213, N'Có mã gói không tồn tại.', 1;

        -- ===== D. Các dòng cùng loại; vé Spa riêng một dòng, số lượng 1 (BR-BILL04, RB-REL-11) =====
        IF EXISTS (SELECT 1 FROM @Gom WHERE LoaiGoi = N'VeSpaLe')
           AND EXISTS (SELECT 1 FROM @Gom WHERE LoaiGoi <> N'VeSpaLe')
            THROW 59214, N'Không gộp vé Spa lẻ với gói tập trong cùng hóa đơn (BR-BILL04).', 1;

        IF EXISTS (SELECT 1 FROM @Gom WHERE LoaiGoi = N'VeSpaLe')
           AND ((SELECT COUNT(*) FROM @Gom) <> 1 OR EXISTS (SELECT 1 FROM @Gom WHERE SoLuong <> 1))
            THROW 59215, N'Mỗi vé Spa lẻ phải lập một hóa đơn riêng, số lượng 1 (RB-REL-11).', 1;

        -- ===== E. Tính tiền và voucher =====
        SELECT @TongTien = SUM(SoLuong * DonGia) FROM @Gom;

        EXEC dbo.sp_KiemTraVoucherHoaDon
            @MaDoi = @MaDoi, @MaHV = @MaHV, @NgayLapUTC = @NgayLapUTC,
            @TongTien = @TongTien, @GiamGia = @GiamGia OUTPUT;

        -- ===== F. Ghi hóa đơn và chi tiết =====
        INSERT dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
        VALUES (@NgayLapUTC, @MaHV, @MaNV, @MaCN, @KenhBan, @PhuongThucTT, @TongTien, @GiamGia, @MaDoi);

        SET @MaHD = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
        SELECT @MaHD, MaGoi, NULL, SoLuong, DonGia
        FROM @Gom
        ORDER BY MaGoi;

        -- ===== G. Tạo đăng ký gói (phần của Huy) =====
        EXEC dbo.sp_TaoDangKyGoi
            @MaHD = @MaHD,
            @MaDKGiaHan = @MaDKGiaHan,
            @SoDangKyTao = @SoDangKyTao OUTPUT;

        -- Mỗi đơn vị Trọn gói/PT tạo đúng một đăng ký; vé Spa không tạo (BR-BILL08).
        SELECT @SoDKCan = ISNULL(SUM(SoLuong), 0)
        FROM @Gom
        WHERE LoaiGoi IN (N'TronGoi', N'GoiPT');

        IF ISNULL(@SoDangKyTao, -1) <> @SoDKCan
            THROW 59216, N'Số đăng ký tạo ra không khớp số đơn vị gói đã bán (BR-BILL08).', 1;

        -- ===== H. Điểm và chi tiêu tháng (không xét hạng) =====
        EXEC dbo.sp_GhiLoyaltyHoaDon @MaHD = @MaHD;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SET @MaHD = NULL;
        SET @SoDangKyTao = NULL;
        THROW;
    END CATCH;
END;
GO
