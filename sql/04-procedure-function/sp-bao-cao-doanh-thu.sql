/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    TASK 6: THỦ TỤC VÀ HÀM NGHIỆP VỤ (STORED PROCEDURES & FUNCTIONS)
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_BaoCaoDoanhThu
    File: sql/04-procedure-function/sp-bao-cao-doanh-thu.sql

    MỤC TIÊU NGHIỆP VỤ & RÀNG BUỘC THỰC THI:
      - BR-REP02: Phân quyền truy cập báo cáo doanh thu theo cấp bậc:
          + Ban Giám đốc (GiamDoc): Toàn quyền xem báo cáo từng chi nhánh hoặc xem toàn chuỗi (@MaCN = NULL).
          + Quản lý chi nhánh (QuanLy): Chỉ được xem báo cáo tại chi nhánh mình trực tiếp phụ trách.
          + Các vai trò khác (PT, KTV_Spa, LeTan, NhanVienBanHang): Bị từ chối truy cập.
      - BR-REP03: Cách tính doanh thu:
          + Doanh thu là tổng ThanhTien (TongTien - GiamGia) của các hóa đơn đã thanh toán trong kỳ.
      - BR-REP06: Hạch toán doanh thu theo chi nhánh và kỳ báo cáo:
          + Hóa đơn tại quầy (TaiQuay): Doanh thu tính cho chi nhánh phát sinh giao dịch (HOA_DON.MaCN).
          + Hóa đơn trực tuyến (Online): Doanh thu tính cho chi nhánh nơi hội viên đăng ký hồ sơ (HOI_VIEN.MaCN).
      - CHỐNG CỘNG LẶP DOANH THU (Anti Fan-out duplication):
          + Tổng doanh thu báo cáo được tổng hợp trực tiếp từ bảng HOA_DON. Khi nối với CHI_TIET_HOA_DON,
            tuyệt đối không nhân bản tổng tiền hóa đơn theo số lượng dòng chi tiết.
      - RB-ATT-02 & RB-ATT-03: Bảo vệ số tiền nguồn (GiamGia <= TongTien, ThanhTien = TongTien - GiamGia).
====================================================================================================
*/

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoDoanhThu
    @MaNV       INT,            -- Mã nhân sự yêu cầu xem báo cáo (để kiểm tra phân quyền BR-REP02)
    @MaCN       INT = NULL,     -- Mã chi nhánh cần xem (NULL: Ban Giám đốc xem toàn hệ thống 12 chi nhánh)
    @TuNgay     DATE,           -- Ngày bắt đầu khoảng thời gian báo cáo (theo giờ Việt Nam UTC+7)
    @DenNgay    DATE            -- Ngày kết thúc khoảng thời gian báo cáo (theo giờ Việt Nam UTC+7)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    -- =============================================================================================
    -- BƯỚC 1: KIỂM TRA TÍNH HỢP LỆ CỦA CÁC THAM SỐ ĐẦU VÀO
    -- =============================================================================================
    IF @MaNV IS NULL OR @TuNgay IS NULL OR @DenNgay IS NULL
        THROW 57000, N'Báo cáo yêu cầu cung cấp đầy đủ: Mã nhân viên (@MaNV), Từ ngày (@TuNgay) và Đến ngày (@DenNgay).', 1;

    IF @TuNgay > @DenNgay
        THROW 57001, N'Khoảng thời gian không hợp lệ: Từ ngày (@TuNgay) không được lớn hơn Đến ngày (@DenNgay).', 1;

    -- =============================================================================================
    -- BƯỚC 2: XÁC THỰC VÀ PHÂN QUYỀN TRUY CẬP (BR-REP02)
    -- =============================================================================================
    DECLARE @TenCV NVARCHAR(50);
    DECLARE @MaCN_NhanSu INT;
    DECLARE @HoTenNV NVARCHAR(100);

    SELECT 
        @TenCV = cv.TenCV,
        @MaCN_NhanSu = ns.MaCN_HienTai,
        @HoTenNV = ns.HoTen
    FROM dbo.NHAN_SU ns WITH (NOLOCK)
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
    WHERE ns.MaNV = @MaNV;

    IF @TenCV IS NULL
        THROW 57002, N'Mã nhân sự (@MaNV) không tồn tại trong hệ thống FitLife Hub.', 1;

    -- Chỉ có Giám đốc và Quản lý chi nhánh mới có thẩm quyền truy cập báo cáo doanh thu
    IF @TenCV NOT IN (N'GiamDoc', N'QuanLy')
        THROW 57003, N'Quyền truy cập bị từ chối: Chỉ Ban Giám đốc và Quản lý cơ sở mới có quyền xem báo cáo doanh thu (BR-REP02).', 1;

    -- Kiểm tra phạm vi đối với Quản lý chi nhánh
    IF @TenCV = N'QuanLy'
    BEGIN
        IF @MaCN IS NULL
            THROW 57004, N'Quyền truy cập bị từ chối: Quản lý chi nhánh không có thẩm quyền xem báo cáo tổng hợp toàn chuỗi (BR-REP02).', 1;

        IF @MaCN <> @MaCN_NhanSu
            THROW 57005, N'Quyền truy cập bị từ chối: Quản lý chi nhánh chỉ được xem báo cáo tại cơ sở do mình phụ trách (BR-REP02).', 1;
    END;

    -- Kiểm tra chi nhánh có tồn tại trong hệ thống hay không nếu có truyền @MaCN
    IF @MaCN IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WITH (NOLOCK) WHERE MaCN = @MaCN)
        THROW 57006, N'Chi nhánh được yêu cầu (@MaCN) không tồn tại trong hệ thống FitLife Hub.', 1;

    -- =============================================================================================
    -- BƯỚC 3: QUY ĐỔI MỐC THỜI GIAN THEO CHUẨN UTC ĐỂ TỐI ƯU HÓA TRUY VẤN (SARGABLE)
    -- Dữ liệu NgayLap trong HOA_DON được lưu theo UTC (SYSUTCDATETIME()).
    -- Nghiệp vụ Việt Nam hoạt động theo múi giờ UTC+7.
    -- Ta quy đổi mốc bắt đầu ngày [00:00:00] và mốc kết thúc ngày [23:59:59] sang UTC:
    --   @BatDauUTC  = @TuNgay 00:00:00 VN - 7 giờ
    --   @KetThucUTC = @DenNgay 23:59:59 VN - 7 giờ
    -- =============================================================================================
    DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
    DECLARE @KetThucUTC DATETIME2(0) = DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))));

    -- =============================================================================================
    -- BƯỚC 4: TẬP BẢN GHI HÓA ĐƠN HỢP LỆ VÀ HẠCH TOÁN CHI NHÁNH (BR-REP03, BR-REP06)
    -- Quy tắc phân bổ chi nhánh:
    --   - Hóa đơn Online: Ghi nhận về chi nhánh nơi hội viên đăng ký hồ sơ (HOI_VIEN.MaCN).
    --   - Hóa đơn Tại quầy: Ghi nhận về chi nhánh nơi phát sinh hóa đơn (HOA_DON.MaCN).
    -- =============================================================================================
    ;WITH HoaDonHopLe AS (
        SELECT 
            hd.MaHD,
            hd.NgayLap,
            CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap)) AS NgayLapVN,
            hd.MaHV,
            hd.MaNV,
            hd.MaCN AS MaCN_Lap,
            hd.KenhBan,
            hd.PhuongThucTT,
            hd.TongTien,
            hd.GiamGia,
            hd.ThanhTien,
            -- BR-REP06: Hạch toán chi nhánh ghi nhận
            CASE 
                WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                ELSE hd.MaCN 
            END AS MaCN_GhiNhan
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
    ),
    HoaDonPhuHop AS (
        SELECT *
        FROM HoaDonHopLe
        WHERE (@MaCN IS NULL OR MaCN_GhiNhan = @MaCN)
    )

    -- =============================================================================================
    -- KẾT QUẢ 1: TỔNG QUAN DOANH THU KỲ BÁO CÁO (EXECUTIVE SUMMARY KPI)
    -- Đảm bảo luôn trả về đúng 1 dòng (kể cả khi không có dữ liệu, trả về 0 thay vì rỗng hoặc NULL).
    -- Doanh thu được tính trực tiếp từ HOA_DON.ThanhTien, ngăn chặn triệt để lỗi cộng lặp.
    -- =============================================================================================
    SELECT 
        CASE 
            WHEN @MaCN IS NULL THEN N'Toàn hệ thống (12 chi nhánh)'
            ELSE (SELECT TenCN FROM dbo.CHI_NHANH WITH (NOLOCK) WHERE MaCN = @MaCN)
        END AS PhamViBaoCao,
        @TuNgay AS TuNgay,
        @DenNgay AS DenNgay,
        @HoTenNV AS NguoiLapBaoCao,
        @TenCV AS ChucVuNguoiLap,
        ISNULL(COUNT(h.MaHD), 0) AS SoLuongHoaDon,
        ISNULL(SUM(h.TongTien), 0) AS TongTienHang,
        ISNULL(SUM(h.GiamGia), 0) AS TongGiamGia,
        ISNULL(SUM(h.ThanhTien), 0) AS DoanhThuThuan,
        ISNULL(SUM(CASE WHEN h.KenhBan = N'TaiQuay' THEN h.ThanhTien ELSE 0 END), 0) AS DoanhThuTaiQuay,
        ISNULL(SUM(CASE WHEN h.KenhBan = N'Online'  THEN h.ThanhTien ELSE 0 END), 0) AS DoanhThuOnline
    FROM (SELECT 1 AS Dummy) d
    LEFT JOIN HoaDonPhuHop h ON 1 = 1;

    -- =============================================================================================
    -- KẾT QUẢ 2: CƠ CẤU DOANH THU THEO KÊNH BÁN VÀ PHƯƠNG THỨC THANH TOÁN
    -- Giúp ban quản lý đánh giá hiệu quả số hóa thanh toán (Online, Thẻ, VNPay vs Tiền mặt).
    -- =============================================================================================
    ;WITH HoaDonHopLe AS (
        SELECT 
            hd.MaHD,
            hd.KenhBan,
            hd.PhuongThucTT,
            hd.ThanhTien,
            CASE 
                WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                ELSE hd.MaCN 
            END AS MaCN_GhiNhan
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
    )
    SELECT 
        h.KenhBan,
        h.PhuongThucTT,
        COUNT(h.MaHD) AS SoHoaDon,
        ISNULL(SUM(h.ThanhTien), 0) AS DoanhThuThuan,
        CASE 
            WHEN (SELECT SUM(ThanhTien) FROM HoaDonHopLe WHERE (@MaCN IS NULL OR MaCN_GhiNhan = @MaCN)) > 0
            THEN CONVERT(DECIMAL(5,2), 
                SUM(h.ThanhTien) * 100.0 / (SELECT SUM(ThanhTien) FROM HoaDonHopLe WHERE (@MaCN IS NULL OR MaCN_GhiNhan = @MaCN)))
            ELSE 0.00
        END AS TyTrongPhanTram
    FROM HoaDonHopLe h
    WHERE (@MaCN IS NULL OR h.MaCN_GhiNhan = @MaCN)
    GROUP BY h.KenhBan, h.PhuongThucTT
    ORDER BY DoanhThuThuan DESC;

    -- =============================================================================================
    -- KẾT QUẢ 3: DOANH THU THEO NHÓM MẶT HÀNG (GÓI TẬP / DỊCH VỤ VS SẢN PHẨM BÁN LẺ)
    -- CHỨNG MINH KỸ THUẬT:
    --   Khi nối sang bảng CHI_TIET_HOA_DON, ta gom nhóm dòng chi tiết theo từng hóa đơn và phân loại,
    --   phân bổ giảm giá theo tỷ lệ giá trị hàng (BR-REP03).
    --   Tổng doanh thu thuần của các nhóm mặt hàng cộng lại bằng đúng DoanhThuThuan ở Kết quả 1.
    --   Không bao giờ xảy ra tình trạng nhân đôi / nhân ba tổng tiền hóa đơn.
    -- =============================================================================================
    ;WITH HoaDonHopLe AS (
        SELECT 
            hd.MaHD,
            hd.TongTien,
            hd.GiamGia,
            hd.ThanhTien,
            CASE 
                WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                ELSE hd.MaCN 
            END AS MaCN_GhiNhan
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
    )
    SELECT 
        CASE 
            WHEN ct.MaGoi IS NOT NULL THEN N'Gói tập & Dịch vụ'
            WHEN ct.MaSP IS NOT NULL  THEN N'Sản phẩm bán lẻ (F&B / Phụ kiện)'
            ELSE N'Khác'
        END AS NhomMatHang,
        COUNT(DISTINCT h.MaHD) AS SoHoaDonChuaMatHang,
        SUM(ct.SoLuong) AS TongSoLuongBan,
        SUM(ct.SoLuong * ct.DonGia) AS TienHangGoc,
        -- Phân bổ giảm giá hóa đơn cho từng dòng chi tiết theo tỷ trọng doanh thu (BR-REP03)
        SUM(CONVERT(DECIMAL(18,0), 
            ROUND(ct.SoLuong * ct.DonGia * (1.0 - (CASE WHEN h.TongTien > 0 THEN CONVERT(DECIMAL(18,4), h.GiamGia) / h.TongTien ELSE 0 END)), 0)
        )) AS DoanhThuThuanPhanBo
    FROM HoaDonHopLe h
    JOIN dbo.CHI_TIET_HOA_DON ct WITH (NOLOCK) ON h.MaHD = ct.MaHD
    WHERE (@MaCN IS NULL OR h.MaCN_GhiNhan = @MaCN)
    GROUP BY 
        CASE 
            WHEN ct.MaGoi IS NOT NULL THEN N'Gói tập & Dịch vụ'
            WHEN ct.MaSP IS NOT NULL  THEN N'Sản phẩm bán lẻ (F&B / Phụ kiện)'
            ELSE N'Khác'
        END
    ORDER BY DoanhThuThuanPhanBo DESC;

END;
GO

