USE FitLifeHubDB;
GO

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

    -- BƯỚC 1: XÁC ĐỊNH KỲ BÁO CÁO 6 THÁNG GẦN NHẤT THEO BIÊN THÁNG DƯƠNG LỊCH
    -- Căn chuẩn biên đầu tháng thứ 6 tính lùi để khớp với ranh giới phân vùng vật lý tháng của HOA_DON.
    IF @NgayChot IS NULL
    BEGIN
        SET @NgayChot = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
    END;

    -- Xác định biên 6 tháng trọn vẹn: từ ngày 1 của tháng thứ 6 tính lùi đến ngày chốt
    DECLARE @TuNgay DATE = DATEFROMPARTS(YEAR(DATEADD(MONTH, -5, @NgayChot)), MONTH(DATEADD(MONTH, -5, @NgayChot)), 1);
    DECLARE @DenNgay DATE = @NgayChot;

    -- BƯỚC 2: QUY ĐỔI MỐC THỜI GIAN THEO CHUẨN UTC ĐỂ KÍCH HOẠT PARTITION ELIMINATION
    DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
    DECLARE @KetThucUTC DATETIME2(0) = DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))));

    -- BƯỚC 3: KIỂM TRA NGOẠI LỆ HÓA ĐƠN TRỐNG (Mã lỗi E8-01)
    IF NOT EXISTS (
        SELECT 1 
        FROM dbo.HOA_DON WITH (NOLOCK)
        WHERE NgayLap >= @BatDauUTC AND NgayLap <= @KetThucUTC
    )
    BEGIN
        THROW 58001, N'[E8-01] Không có dữ liệu hóa đơn trong 6 tháng gần nhất để thống kê.', 1;
    END;

    -- KẾT QUẢ 1: BẢNG SO SÁNH DOANH THU 12 CHI NHÁNH TRONG 6 THÁNG GẦN NHẤT (BR8-01)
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

    -- KẾT QUẢ 2: XẾP HẠNG GÓI DỊCH VỤ BÁN CHẠY THEO SỐ LƯỢNG VÀ DOANH THU 6 THÁNG (BR8-02)
    -- Xếp hạng theo số lượng bán (TongSoLuongBan) và theo doanh thu (TongDoanhThuGoi).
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
            DENSE_RANK() OVER (ORDER BY t.TongSoLuongBan DESC) AS XepHangSoLuongBan,
            DENSE_RANK() OVER (ORDER BY t.TongDoanhThuGoi DESC) AS XepHangDoanhThu,
            ROW_NUMBER() OVER (ORDER BY t.TongSoLuongBan DESC, t.TongDoanhThuGoi DESC) AS HangUuTienSoLuong,
            ROW_NUMBER() OVER (ORDER BY t.TongDoanhThuGoi DESC, t.TongSoLuongBan DESC) AS HangUuTienDoanhThu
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
        x.XepHangSoLuongBan,
        x.XepHangDoanhThu,
        CASE WHEN x.HangUuTienSoLuong = 1 THEN 1 ELSE 0 END AS LaGoiBanChayNhatToanChuoi,
        CASE WHEN x.HangUuTienDoanhThu = 1 THEN 1 ELSE 0 END AS LaGoiDoanhThuCaoNhatToanChuoi,
        @TuNgay AS TuNgay,
        @DenNgay AS DenNgay
    FROM XepHangGoi x
    ORDER BY 
        x.TongSoLuongBan DESC,
        x.TongDoanhThuGoi DESC,
        x.MaGoi ASC;
END;
GO
