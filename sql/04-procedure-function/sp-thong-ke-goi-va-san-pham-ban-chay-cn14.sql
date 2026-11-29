USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_ThongKeGoiVaSanPhamBanChay
    File: sql/04-procedure-function/sp-thong-ke-goi-va-san-pham-ban-chay-cn14.sql
    Chức năng: CN14 — Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh

    QUY TẮC NGHIỆP VỤ (BUSINESS RULES):
      - BR-CN14-01 Tiêu chí bán chạy:
          + Mặt hàng bán chạy xếp theo tổng số lượng bán của các dòng chi tiết (SUM(ct.SoLuong)).
          + Khi bằng nhau về số lượng, xếp trước mặt hàng có doanh thu cao hơn (doanh thu thuần sau phân bổ voucher).
      - BR-CN14-02 Kỳ thống kê:
          + Lọc theo HOA_DON.NgayLap trong kỳ [TuNgay, DenNgay] theo giờ Việt Nam (UTC+7).
          + Quy đổi SARGable sang khoảng thời gian UTC nửa mở [BatDauUTC, KetThucUTC).
      - BR-CN14-03 Phạm vi theo chi nhánh & Phân quyền:
          + Quản lý chi nhánh chỉ được xem thống kê trên hóa đơn của chi nhánh mình phụ trách.
            Nếu xem toàn chuỗi (MaCN IS NULL) -> Lỗi 57004. Nếu xem chi nhánh khác -> Lỗi 57005.
          + Giám đốc có quyền xem chi nhánh chỉ định hoặc toàn bộ hệ thống (MaCN IS NULL).
          + Vai trò khác (PT, KTV, Lễ tân...) -> Lỗi 57003.
      - BR-REP06: Hóa đơn Online tính về chi nhánh của hội viên (HOI_VIEN.MaCN), Tại quầy tính về HOA_DON.MaCN.
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_ThongKeGoiVaSanPhamBanChay
    @MaNV           INT,                    -- Mã nhân sự yêu cầu tra cứu (bắt buộc)
    @MaCN           INT = NULL,             -- Mã chi nhánh cần thống kê (NULL: toàn chuỗi cho Giám đốc)
    @TuNgay         DATE,                   -- Ngày bắt đầu thống kê (giờ VN UTC+7)
    @DenNgay        DATE,                   -- Ngày kết thúc thống kê (giờ VN UTC+7)
    @TopGoi         INT = 5,                -- Giới hạn Top gói (mặc định Top 5)
    @TopSanPham     INT = 10                -- Giới hạn Top sản phẩm (mặc định Top 10)
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    -- =============================================================================================
    -- BƯỚC 1: KIỂM TRA THAM SỐ ĐẦU VÀO CƠ BẢN
    -- =============================================================================================
    IF @MaNV IS NULL OR @TuNgay IS NULL OR @DenNgay IS NULL
    BEGIN
        THROW 57000, N'Vui lòng cung cấp đầy đủ các tham số: @MaNV, @TuNgay, @DenNgay.', 1;
    END;

    IF @TuNgay > @DenNgay
    BEGIN
        THROW 57001, N'Khoảng thời gian không hợp lệ: Từ ngày (@TuNgay) không được lớn hơn Đến ngày (@DenNgay).', 1;
    END;

    IF @TopGoi <= 0 SET @TopGoi = 5;
    IF @TopSanPham <= 0 SET @TopSanPham = 10;

    -- =============================================================================================
    -- BƯỚC 2: XÁC THỰC VÀ PHÂN QUYỀN TRUY CẬP (BR-CN14-03, BR-REP02)
    -- =============================================================================================
    DECLARE @TenCV NVARCHAR(50);
    DECLARE @MaCN_HienTai INT;
    DECLARE @HoTenNV NVARCHAR(100);

    SELECT 
        @TenCV = cv.TenCV,
        @MaCN_HienTai = ns.MaCN_HienTai,
        @HoTenNV = ns.HoTen
    FROM dbo.NHAN_SU ns WITH (NOLOCK)
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
    WHERE ns.MaNV = @MaNV;

    IF @TenCV IS NULL
    BEGIN
        THROW 57002, N'Mã nhân sự yêu cầu (@MaNV) không tồn tại trong hệ thống.', 1;
    END;

    IF @TenCV NOT IN (N'GiamDoc', N'QuanLy')
    BEGIN
        THROW 57003, N'Nhân sự không có quyền truy cập báo cáo quản trị chi nhánh (chỉ Giám đốc hoặc Quản lý chi nhánh).', 1;
    END;

    IF @TenCV = N'QuanLy'
    BEGIN
        IF @MaCN IS NULL
        BEGIN
            THROW 57004, N'Quản lý chi nhánh không có quyền xem báo cáo bán chạy toàn chuỗi (@MaCN không được để trống).', 1;
        END;
        IF @MaCN <> @MaCN_HienTai
        BEGIN
            THROW 57005, N'Quản lý chi nhánh chỉ được xem báo cáo của chi nhánh do mình phụ trách.', 1;
        END;
    END;

    -- Kiểm tra chi nhánh hợp lệ nếu truyền @MaCN
    IF @MaCN IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
    BEGIN
        THROW 57006, N'Chi nhánh chỉ định không tồn tại trong hệ thống.', 1;
    END;

    -- =============================================================================================
    -- BƯỚC 3: QUY ĐỔI MỐC THỜI GIAN THEO CHUẨN SARGABLE UTC (Múi giờ UTC+7)
    -- Khoảng thời gian nửa mở: [BatDauUTC, KetThucUTC)
    -- =============================================================================================
    DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
    DECLARE @KetThucUTC DATETIME2(0) = DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay)));

    -- =============================================================================================
    -- BƯỚC 4: TRÍCH XUẤT TẬP DỮ LIỆU DÒNG CHI TIẾT HÓA ĐƠN TRONG KỲ
    -- Áp dụng BR-REP06 (Hóa đơn Online tính về hội viên) và phân bổ voucher theo dòng (Anti Fan-out)
    -- =============================================================================================
    IF OBJECT_ID('tempdb..#DongChiTietBanChay') IS NOT NULL DROP TABLE #DongChiTietBanChay;

    SELECT 
        hd.MaHD,
        CASE 
            WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
            ELSE hd.MaCN
        END AS MaCN_GhiNhan,
        ct.MaGoi,
        ct.MaSP,
        ct.SoLuong,
        ct.DonGia,
        CAST(ct.SoLuong * ct.DonGia AS DECIMAL(18,0)) AS TienHangGoc,
        -- Phân bổ giảm giá của hóa đơn theo tỷ trọng doanh thu hàng (BR-REP03)
        CAST(
            ROUND(
                (ct.SoLuong * ct.DonGia) * (1.0 - (CAST(hd.GiamGia AS DECIMAL(18,4)) / NULLIF(hd.TongTien, 0))), 
                0
            ) AS DECIMAL(18,0)
        ) AS DoanhThuThuan
    INTO #DongChiTietBanChay
    FROM dbo.HOA_DON hd WITH (NOLOCK)
    JOIN dbo.CHI_TIET_HOA_DON ct WITH (NOLOCK) ON hd.MaHD = ct.MaHD
    LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
    WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap < @KetThucUTC
      AND (@MaCN IS NULL OR (
          CASE 
              WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
              ELSE hd.MaCN
          END = @MaCN
      ));

    -- =============================================================================================
    -- KẾT QUẢ 1: TỔNG QUAN KỲ THỐNG KÊ
    -- =============================================================================================
    SELECT 
        @TuNgay AS TuNgay,
        @DenNgay AS DenNgay,
        @MaCN AS MaChiNhanh,
        COALESCE(cn.TenCN, N'Toàn hệ thống (12 chi nhánh)') AS PhamViThongKe,
        COUNT(DISTINCT d.MaHD) AS TongSoHoaDon,
        COALESCE(SUM(d.DoanhThuThuan), 0) AS TongDoanhThuThuan,
        COALESCE(SUM(CASE WHEN d.MaGoi IS NOT NULL THEN d.SoLuong ELSE 0 END), 0) AS TongSoGoiDaBan,
        COALESCE(SUM(CASE WHEN d.MaSP IS NOT NULL THEN d.SoLuong ELSE 0 END), 0) AS TongSoSanPhamDaBan
    FROM #DongChiTietBanChay d
    LEFT JOIN dbo.CHI_NHANH cn ON cn.MaCN = @MaCN
    GROUP BY cn.TenCN;

    -- =============================================================================================
    -- KẾT QUẢ 2: TOP GÓI DỊCH VỤ BÁN CHẠY NHẤT (BR-CN14-01: Ưu tiên Số lượng -> Doanh thu)
    -- =============================================================================================
    ;WITH XepHangGoi AS (
        SELECT 
            g.MaGoi,
            g.TenGoi,
            g.LoaiGoi,
            g.GiaTien AS GiaNiemYet,
            SUM(d.SoLuong) AS TongSoLuongBan,
            SUM(d.DoanhThuThuan) AS TongDoanhThuThuan,
            ROW_NUMBER() OVER (
                ORDER BY SUM(d.SoLuong) DESC, SUM(d.DoanhThuThuan) DESC, g.MaGoi ASC
            ) AS XepHang
        FROM #DongChiTietBanChay d
        JOIN dbo.GOI_DICH_VU g WITH (NOLOCK) ON d.MaGoi = g.MaGoi
        GROUP BY g.MaGoi, g.TenGoi, g.LoaiGoi, g.GiaTien
    )
    SELECT 
        XepHang,
        MaGoi,
        TenGoi,
        LoaiGoi,
        GiaNiemYet,
        TongSoLuongBan,
        TongDoanhThuThuan,
        CAST(ROUND(TongDoanhThuThuan * 1.0 / NULLIF(TongSoLuongBan, 0), 0) AS DECIMAL(18,0)) AS DoanhThuTrungBinhMoiLuot
    FROM XepHangGoi
    WHERE XepHang <= @TopGoi
    ORDER BY XepHang ASC;

    -- =============================================================================================
    -- KẾT QUẢ 3: TOP SẢN PHẨM BÁN CHẠY NHẤT (BR-CN14-01: Ưu tiên Số lượng -> Doanh thu)
    -- =============================================================================================
    ;WITH XepHangSP AS (
        SELECT 
            sp.MaSP,
            sp.TenSP,
            dm.TenDM AS TenDanhMuc,
            sp.GiaBan AS GiaNiemYet,
            SUM(d.SoLuong) AS TongSoLuongBan,
            SUM(d.DoanhThuThuan) AS TongDoanhThuThuan,
            ROW_NUMBER() OVER (
                ORDER BY SUM(d.SoLuong) DESC, SUM(d.DoanhThuThuan) DESC, sp.MaSP ASC
            ) AS XepHang
        FROM #DongChiTietBanChay d
        JOIN dbo.SAN_PHAM sp WITH (NOLOCK) ON d.MaSP = sp.MaSP
        JOIN dbo.DANH_MUC_SP dm WITH (NOLOCK) ON sp.MaDM = dm.MaDM
        GROUP BY sp.MaSP, sp.TenSP, dm.TenDM, sp.GiaBan
    )
    SELECT 
        XepHang,
        MaSP,
        TenSP,
        TenDanhMuc,
        GiaNiemYet,
        TongSoLuongBan,
        TongDoanhThuThuan,
        CAST(ROUND(TongDoanhThuThuan * 1.0 / NULLIF(TongSoLuongBan, 0), 0) AS DECIMAL(18,0)) AS DoanhThuTrungBinhMoiSP
    FROM XepHangSP
    WHERE XepHang <= @TopSanPham
    ORDER BY XepHang ASC;

    IF OBJECT_ID('tempdb..#DongChiTietBanChay') IS NOT NULL DROP TABLE #DongChiTietBanChay;
END;
GO
