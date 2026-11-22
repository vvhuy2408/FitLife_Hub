USE FitLifeHubDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoHoaHongThang
    @Thang          INT,            -- Tháng báo cáo (1 - 12)
    @Nam            INT,            -- Năm báo cáo (>= 2020)
    @MaCN           INT = NULL,     -- Mã chi nhánh cần lọc (NULL: toàn bộ hệ thống)
    @MaHLV          INT = NULL      -- Mã huấn luyện viên cần lọc (NULL: toàn bộ HLV)
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    -- BƯỚC 1: KIỂM TRA ĐẦU VÀO VÀ THIẾT LẬP KHOẢNG THỜI GIAN SARGABLE
    IF @Thang IS NULL OR @Nam IS NULL OR @Thang NOT BETWEEN 1 AND 12 OR @Nam < 2020
    BEGIN
        THROW 54010, N'Thông tin tháng hoặc năm không hợp lệ (@Thang từ 1-12, @Nam >= 2020).', 1;
    END;

    DECLARE @NgayDauThang DATE = DATEFROMPARTS(@Nam, @Thang, 1);
    DECLARE @NgayCuoiThang DATE = EOMONTH(@NgayDauThang);

    -- BƯỚC 2: TRÍCH XUẤT TẬP DỮ LIỆU HOA HỒNG TỪ HOA_HONG_BUOI_TAP THEO NGÀY TẬP VÀ CHI NHÁNH BUỔI
    IF OBJECT_ID('tempdb..#HoaHongThang') IS NOT NULL DROP TABLE #HoaHongThang;

    SELECT 
        hh.MaHoaHong,
        hh.MaBuoiTap,
        hh.MaHLV,
        ns.HoTen AS HoTenPT,
        hh.MaCN,
        cn.TenCN AS TenChiNhanh,
        hh.SoTienHoaHong,
        hh.ThoiGianGhiNhan,
        lhp.MaLichHen,
        lhp.NgayTap,
        lhp.MaCa,
        g.MaGoi,
        g.TenGoi,
        g.LoaiGoi
    INTO #HoaHongThang
    FROM dbo.HOA_HONG_BUOI_TAP hh WITH (NOLOCK)
    JOIN dbo.CHI_TIET_BUOI_TAP ct WITH (NOLOCK) 
      ON hh.MaBuoiTap = ct.MaBuoiTap
    JOIN dbo.LICH_HEN_PT lhp WITH (NOLOCK) 
      ON ct.MaLichHen = lhp.MaLichHen
    JOIN dbo.NHAN_SU ns WITH (NOLOCK) 
      ON hh.MaHLV = ns.MaNV
    JOIN dbo.CHI_NHANH cn WITH (NOLOCK) 
      ON hh.MaCN = cn.MaCN
    JOIN dbo.DANG_KY_GOI dk WITH (NOLOCK) 
      ON lhp.MaDK = dk.MaDK
    JOIN dbo.GOI_DICH_VU g WITH (NOLOCK) 
      ON dk.MaGoi = g.MaGoi
    WHERE lhp.NgayTap >= @NgayDauThang 
      AND lhp.NgayTap <= @NgayCuoiThang
      AND (@MaCN IS NULL OR hh.MaCN = @MaCN)
      AND (@MaHLV IS NULL OR hh.MaHLV = @MaHLV);

    -- KẾT QUẢ 1: BẢNG TỔNG HỢP HOA HỒNG THEO TỪNG HLV VÀ TỪNG CHI NHÁNH TRONG THÁNG
    SELECT 
        h.MaHLV,
        h.HoTenPT,
        h.MaCN,
        h.TenChiNhanh,
        COUNT(h.MaBuoiTap) AS SoBuoiHoanThanh,
        SUM(h.SoTienHoaHong) AS TongHoaHong,
        CAST(ROUND(AVG(h.SoTienHoaHong), 0) AS DECIMAL(18,0)) AS HoaHongTrungBinhBuoi,
        @Thang AS Thang,
        @Nam AS Nam
    FROM #HoaHongThang h
    GROUP BY 
        h.MaHLV,
        h.HoTenPT,
        h.MaCN,
        h.TenChiNhanh
    ORDER BY 
        h.MaHLV ASC,
        h.MaCN ASC;

    -- KẾT QUẢ 2: CHI TIẾT HOA HỒNG TỪNG BUỔI CỦA CÁC HLV CÓ ĐIỀU CHUYỂN TRONG THÁNG
    ;WITH HLVDieuChuyen AS (
        SELECT MaHLV
        FROM #HoaHongThang
        GROUP BY MaHLV
        HAVING COUNT(DISTINCT MaCN) > 1
    )
    SELECT 
        h.MaHLV,
        h.HoTenPT,
        h.MaBuoiTap,
        h.MaLichHen,
        h.NgayTap,
        h.TenGoi,
        h.LoaiGoi,
        h.MaCN,
        h.TenChiNhanh,
        h.SoTienHoaHong,
        h.ThoiGianGhiNhan
    FROM #HoaHongThang h
    WHERE (@MaHLV IS NOT NULL OR h.MaHLV IN (SELECT MaHLV FROM HLVDieuChuyen))
    ORDER BY 
        h.MaHLV ASC,
        h.NgayTap ASC,
        h.MaBuoiTap ASC;

    -- KẾT QUẢ 3: KPI TỔNG QUAN HOA HỒNG TOÀN CHUỖI / CHI NHÁNH TRONG THÁNG
    SELECT 
        COUNT(h.MaBuoiTap) AS TongBuoiTapToanHeThong,
        ISNULL(SUM(h.SoTienHoaHong), 0) AS TongHoaHongChiTra,
        COUNT(DISTINCT h.MaHLV) AS SoHLVDuocChiTra,
        @Thang AS Thang,
        @Nam AS Nam,
        @MaCN AS MaCN_Loc
    FROM #HoaHongThang h;

    IF OBJECT_ID('tempdb..#HoaHongThang') IS NOT NULL DROP TABLE #HoaHongThang;
END;
GO
