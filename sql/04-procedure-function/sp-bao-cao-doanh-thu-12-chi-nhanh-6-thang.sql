USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang
    File: sql/04-procedure-function/sp-bao-cao-doanh-thu-12-chi-nhanh-6-thang.sql
    Kịch bản: KB8 (Báo cáo so sánh doanh thu 12 chi nhánh & Gói dịch vụ doanh thu cao nhất 6 tháng)

    MỤC TIÊU NGHIỆP VỤ & TỐI ƯU HÓA VẬT LÝ:
      - BR8-01: Báo cáo tổng hợp so sánh hiệu quả kinh doanh của toàn bộ 12 chi nhánh trong 6 tháng gần nhất.
      - BR8-02: Xếp hạng các gói dịch vụ theo doanh thu trên toàn chuỗi trong kỳ 6 tháng và tìm ra gói TOP 1.
      - BR-REP06: Hóa đơn trực tuyến (Online) được phân bổ ghi nhận về cơ sở đăng ký của hội viên (HOI_VIEN.MaCN).
      - CHỐNG CỘNG LẶP DOANH THU:
          + Doanh thu chi nhánh (Kết quả 1) được tổng hợp trực tiếp từ bảng HOA_DON.
          + Doanh thu gói (Kết quả 2) được tính từ CHI_TIET_HOA_DON lọc MaGoi IS NOT NULL (loại bỏ E8-02).
      - TỐI ƯU HÓA PARTITION ELIMINATION:
          + Cột HOA_DON.NgayLap được phân vùng (Table Partitioning theo tháng qua Scheme ps_HoaDon_NgayLap).
          + Quy đổi mốc thời gian sang chuẩn UTC và viết biểu thức WHERE dạng SARGable trực tiếp trên cột NgayLap:
                hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
            giúp SQL Server loại bỏ các phân vùng nằm ngoài 6 tháng báo cáo (chỉ đọc đúng 6 phân vùng).
      - NGOẠI LỆ:
          + E8-01: Không có bất kỳ hóa đơn nào trong 6 tháng gần nhất.
          + E8-02: Bỏ qua các dòng chi tiết rỗng cả MaGoi lẫn MaSP.
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang
    @NgayChot       DATE = NULL     -- Mốc ngày chốt báo cáo (NULL: lấy ngày hiện tại CAST(GETDATE() AS DATE))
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
    -- BƯỚC 1: XÁC ĐỊNH KỲ BÁO CÁO 6 THÁNG GẦN NHẤT
    -- =============================================================================================
    IF @NgayChot IS NULL
    BEGIN
        SET @NgayChot = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
    END;

    DECLARE @TuNgay DATE = DATEADD(MONTH, -6, @NgayChot);
    DECLARE @DenNgay DATE = @NgayChot;

    -- =============================================================================================
    -- BƯỚC 2: QUY ĐỔI MỐC THỜI GIAN THEO CHUẨN UTC ĐỂ KÍCH HOẠT PARTITION ELIMINATION
    -- Cột HOA_DON.NgayLap lưu thời điểm UTC (SYSUTCDATETIME()).
    -- Biểu thức lọc SARGable trực tiếp trên NgayLap để kích hoạt loại trừ phân vùng vật lý.
    -- =============================================================================================
    DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
    DECLARE @KetThucUTC DATETIME2(0) = DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))));

    -- =============================================================================================
    -- BƯỚC 3: KIỂM TRA NGOẠI LỆ HÓA ĐƠN TRỐNG (Mã lỗi E8-01)
    -- =============================================================================================
    IF NOT EXISTS (
        SELECT 1 
        FROM dbo.HOA_DON WITH (NOLOCK)
        WHERE NgayLap >= @BatDauUTC AND NgayLap <= @KetThucUTC
    )
    BEGIN
        THROW 58001, N'[E8-01] Không có dữ liệu hóa đơn trong 6 tháng gần nhất để thống kê.', 1;
    END;

    -- =============================================================================================
    -- KẾT QUẢ 1: BẢNG SO SÁNH DOANH THU 12 CHI NHÁNH TRONG 6 THÁNG GẦN NHẤT (BR8-01)
    -- Sử dụng LEFT JOIN từ bảng CHI_NHANH sang tập hóa đơn để đảm bảo luôn hiển thị đầy đủ 12 chi nhánh
    -- (kể cả chi nhánh mới mở chưa phát sinh doanh thu sẽ hiển thị 0 VNĐ).
    -- =============================================================================================
    ;WITH HoaDonHopLe AS (
        SELECT 
            hd.MaHD,
            hd.ThanhTien,
            -- BR-REP06: Doanh thu Online tính về chi nhánh hội viên đăng ký hồ sơ
            CASE 
                WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                ELSE hd.MaCN
            END AS MaCN_GhiNhan
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
    ),
    ChiNhanhDoanhThu AS (
        SELECT 
            cn.MaCN,
            cn.TenCN,
            cn.DiaChi,
            cn.SucChua,
            COUNT(hd.MaHD) AS SoHoaDon,
            ISNULL(SUM(hd.ThanhTien), 0) AS TongDoanhThu
        FROM dbo.CHI_NHANH cn WITH (NOLOCK)
        LEFT JOIN HoaDonHopLe hd ON cn.MaCN = hd.MaCN_GhiNhan
        GROUP BY 
            cn.MaCN, 
            cn.TenCN, 
            cn.DiaChi, 
            cn.SucChua
    ),
    TongToanHeThong AS (
        SELECT 
            ISNULL(SUM(TongDoanhThu), 0) AS DoanhThuToanChuoi,
            ISNULL(SUM(SoHoaDon), 0) AS TongHoaDonToanChuoi
        FROM ChiNhanhDoanhThu
    )
    SELECT 
        c.MaCN,
        c.TenCN,
        c.DiaChi,
        c.SucChua,
        c.SoHoaDon,
        c.TongDoanhThu,
        CAST(
            ROUND(
                CASE 
                    WHEN t.DoanhThuToanChuoi > 0 THEN c.TongDoanhThu * 100.0 / t.DoanhThuToanChuoi 
                    ELSE 0 
                END, 
                2
            ) AS DECIMAL(5,2)
        ) AS TyTrongDoanhThuPhanTram,
        DENSE_RANK() OVER (ORDER BY c.TongDoanhThu DESC) AS XepHangDoanhThu,
        @TuNgay AS TuNgay,
        @DenNgay AS DenNgay
    FROM ChiNhanhDoanhThu c
    CROSS JOIN TongToanHeThong t
    ORDER BY 
        c.TongDoanhThu DESC,
        c.MaCN ASC;

    -- =============================================================================================
    -- KẾT QUẢ 2: XẾP HẠNG GÓI DỊCH VỤ CÓ DOANH THU CAO NHẤT 6 THÁNG TOÀN CHUỖI (BR8-02)
    -- Nối HOA_DON -> CHI_TIET_HOA_DON -> GOI_DICH_VU.
    -- Chỉ lấy các dòng có MaGoi IS NOT NULL; loại bỏ dòng mua sản phẩm lẻ (MaSP IS NOT NULL)
    -- và bỏ qua dòng bất thường thiếu cả 2 mã (Quy tắc ngoại lệ E8-02).
    -- Đánh dấu cờ TOP 1 cho gói có doanh thu cao nhất.
    -- =============================================================================================
    ;WITH ChiTietGoiHopLe AS (
        SELECT 
            ct.MaGoi,
            ct.SoLuong,
            ct.DonGia,
            CAST(ct.SoLuong * ct.DonGia AS DECIMAL(18,0)) AS ThanhTienDong
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        JOIN dbo.CHI_TIET_HOA_DON ct WITH (NOLOCK) ON hd.MaHD = ct.MaHD
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
          AND ct.MaGoi IS NOT NULL -- E8-02: Bỏ qua dòng không có mã gói dịch vụ
    ),
    ThongKeGoiDichVu AS (
        SELECT 
            g.MaGoi,
            g.TenGoi,
            g.LoaiGoi,
            g.GiaTien AS GiaNiemYet,
            g.ThoiHanThang,
            g.SoBuoiPT,
            ISNULL(SUM(ct.SoLuong), 0) AS TongSoLuongBan,
            ISNULL(SUM(ct.ThanhTienDong), 0) AS TongDoanhThuGoi
        FROM dbo.GOI_DICH_VU g WITH (NOLOCK)
        JOIN ChiTietGoiHopLe ct ON g.MaGoi = ct.MaGoi
        GROUP BY 
            g.MaGoi,
            g.TenGoi,
            g.LoaiGoi,
            g.GiaTien,
            g.ThoiHanThang,
            g.SoBuoiPT
    ),
    XepHangGoi AS (
        SELECT 
            t.MaGoi,
            t.TenGoi,
            t.LoaiGoi,
            t.GiaNiemYet,
            t.ThoiHanThang,
            t.SoBuoiPT,
            t.TongSoLuongBan,
            t.TongDoanhThuGoi,
            DENSE_RANK() OVER (ORDER BY t.TongDoanhThuGoi DESC) AS XepHangDoanhThu,
            ROW_NUMBER() OVER (ORDER BY t.TongDoanhThuGoi DESC, t.TongSoLuongBan DESC) AS HangUuTien
        FROM ThongKeGoiDichVu t
    )
    SELECT 
        x.MaGoi,
        x.TenGoi,
        x.LoaiGoi,
        x.GiaNiemYet,
        x.ThoiHanThang,
        x.SoBuoiPT,
        x.TongSoLuongBan,
        x.TongDoanhThuGoi,
        x.XepHangDoanhThu,
        CASE WHEN x.HangUuTien = 1 THEN 1 ELSE 0 END AS LaGoiDoanhThuCaoNhatToanChuoi,
        @TuNgay AS TuNgay,
        @DenNgay AS DenNgay
    FROM XepHangGoi x
    ORDER BY 
        x.TongDoanhThuGoi DESC,
        x.TongSoLuongBan DESC,
        x.MaGoi ASC;
END;
GO
