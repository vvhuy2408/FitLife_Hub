-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Task 6 / Quyên. Thanh toán hóa đơn bán lẻ sản phẩm tại quầy (CN11, KB3).
-- Cài sau Final.sql và sp-thanh-toan-chung-hoa-don.sql.

CREATE OR ALTER PROCEDURE dbo.sp_LapHoaDonBanLe
    @MaCN          INT,
    @MaNV          INT,                         -- nhân viên bán hàng lập hóa đơn
    @PhuongThucTT  NVARCHAR(20),                -- TienMat / The / VNPay
    @DanhSachSP    dbo.DS_SAN_PHAM_BAN READONLY,
    @MaHV          INT          = NULL,         -- NULL: khách vãng lai, không tích điểm
    @MaDoi         INT          = NULL,         -- lượt đổi voucher muốn dùng
    @NgayLapUTC    DATETIME2(0) = NULL,         -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/nạp lại
    @MaHD          INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaHD = NULL;

    IF @NgayLapUTC IS NULL
        SET @NgayLapUTC = SYSUTCDATETIME();

    -- ===== A. Kiểm tra đầu vào không cần đọc bảng =====
    IF @PhuongThucTT IS NULL OR @PhuongThucTT NOT IN (N'TienMat', N'The', N'VNPay')
        THROW 59101, N'Phương thức thanh toán phải là TienMat, The hoặc VNPay (RB-DOM-07).', 1;

    IF NOT EXISTS (SELECT 1 FROM @DanhSachSP)
        THROW 59102, N'Hóa đơn phải có ít nhất một sản phẩm (BR-BILL04).', 1;

    IF EXISTS (SELECT 1 FROM @DanhSachSP WHERE MaSP IS NULL OR SoLuong IS NULL OR SoLuong <= 0)
        THROW 59103, N'Mỗi dòng phải có mã sản phẩm và số lượng lớn hơn 0 (RB-DOM-10).', 1;

    -- Gom các dòng cùng sản phẩm trước khi kiểm tra tồn (RB-REL-06).
    DECLARE @Gom TABLE
    (
        MaSP     INT           NOT NULL PRIMARY KEY,
        SoLuong  INT           NOT NULL,
        DonGia   DECIMAL(18,0) NULL,
        TonTruoc INT           NULL
    );
    INSERT @Gom (MaSP, SoLuong)
    SELECT MaSP, SUM(SoLuong)
    FROM @DanhSachSP
    GROUP BY MaSP;

    DECLARE @Msg NVARCHAR(2048), @TongTien DECIMAL(18,0), @GiamGia DECIMAL(18,0), @SoDong INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- ===== B. Chi nhánh, hội viên, người lập =====
        IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
            THROW 59104, N'Chi nhánh không tồn tại.', 1;

        IF @MaHV IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
            THROW 59105, N'Hội viên không tồn tại.', 1;

        EXEC dbo.sp_KiemTraNguoiLapHoaDon
            @MaNV = @MaNV, @MaCN = @MaCN, @NgayLapUTC = @NgayLapUTC, @TenCV = N'NhanVienBanHang';

        -- ===== C. Giá bán hiện tại =====
        UPDATE g
        SET DonGia = sp.GiaBan
        FROM @Gom g
        JOIN dbo.SAN_PHAM sp ON sp.MaSP = g.MaSP;

        IF EXISTS (SELECT 1 FROM @Gom WHERE DonGia IS NULL)
            THROW 59106, N'Có sản phẩm không tồn tại.', 1;

        -- ===== D. Khóa và kiểm tra tồn của chi nhánh (RB-REL-06) =====
        -- UPDLOCK + HOLDLOCK giữ dòng tồn đến hết transaction để giao dịch khác không bán chồng.
        UPDATE g
        SET TonTruoc = tk.SoLuongTon
        FROM @Gom g
        JOIN dbo.TON_KHO tk WITH (UPDLOCK, HOLDLOCK)
          ON tk.MaCN = @MaCN AND tk.MaSP = g.MaSP;

        IF EXISTS (SELECT 1 FROM @Gom WHERE TonTruoc IS NULL OR TonTruoc < SoLuong)
        BEGIN
            SELECT @Msg = N'Không đủ tồn kho (RB-REL-06): '
                + STRING_AGG(CONCAT(N'MaSP ', MaSP, N' cần ', SoLuong, N', còn ', ISNULL(TonTruoc, 0)), N'; ')
            FROM @Gom
            WHERE TonTruoc IS NULL OR TonTruoc < SoLuong;
            THROW 59107, @Msg, 1;
        END;

        -- ===== E. Tính tiền và voucher =====
        SELECT @TongTien = SUM(SoLuong * DonGia) FROM @Gom;

        EXEC dbo.sp_KiemTraVoucherHoaDon
            @MaDoi = @MaDoi, @MaHV = @MaHV, @NgayLapUTC = @NgayLapUTC,
            @TongTien = @TongTien, @GiamGia = @GiamGia OUTPUT;

        -- ===== F. Ghi hóa đơn, chi tiết (ThanhTien là cột tính sẵn) =====
        INSERT dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
        VALUES (@NgayLapUTC, @MaHV, @MaNV, @MaCN, N'TaiQuay', @PhuongThucTT, @TongTien, @GiamGia, @MaDoi);

        SET @MaHD = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
        SELECT @MaHD, NULL, MaSP, SoLuong, DonGia
        FROM @Gom
        ORDER BY MaSP;

        -- ===== G. Trừ tồn đúng một lần (BR-INV02, RB-DOM-09) =====
        UPDATE tk
        SET SoLuongTon = tk.SoLuongTon - g.SoLuong
        FROM dbo.TON_KHO tk
        JOIN @Gom g ON g.MaSP = tk.MaSP
        WHERE tk.MaCN = @MaCN;

        SET @SoDong = @@ROWCOUNT;
        IF @SoDong <> (SELECT COUNT(*) FROM @Gom)
            THROW 59108, N'Số dòng tồn kho được trừ không khớp số sản phẩm bán.', 1;

        -- ===== H. Điểm và chi tiêu tháng (không xét hạng) =====
        EXEC dbo.sp_GhiLoyaltyHoaDon @MaHD = @MaHD;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SET @MaHD = NULL;
        THROW;
    END CATCH;
END;
GO
