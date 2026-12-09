
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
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

    -- BƯỚC 2: TRÍCH XUẤT TẬP HẸP BUỔI HOA HỒNG THEO NGÀY TẬP VÀ CHI NHÁNH BUỔI
    -- Lọc lhp.TrangThai = N'HoanThanh' để khớp filtered index IX_LICH_HEN_PT_NgayTap_TrangThai;
    -- chỉ lưu các khóa tối thiểu vào #HoaHongThang và chỉ nối bảng tra cứu sau khi gom nhóm / lọc điều chuyển.
    IF OBJECT_ID('tempdb..#HoaHongThang') IS NOT NULL DROP TABLE #HoaHongThang;
    IF OBJECT_ID('tempdb..#TongHopHLV') IS NOT NULL DROP TABLE #TongHopHLV;
    IF OBJECT_ID('tempdb..#HLVDieuChuyen') IS NOT NULL DROP TABLE #HLVDieuChuyen;

    SELECT
        hh.MaBuoiTap,
        hh.MaHLV,
        hh.MaCN,
        hh.SoTienHoaHong,
        hh.ThoiGianGhiNhan,
        lhp.MaLichHen,
        lhp.NgayTap,
        lhp.MaDK
    INTO #HoaHongThang
    FROM dbo.LICH_HEN_PT lhp WITH (NOLOCK)
    JOIN dbo.CHI_TIET_BUOI_TAP ct WITH (NOLOCK)
      ON ct.MaLichHen = lhp.MaLichHen
    JOIN dbo.HOA_HONG_BUOI_TAP hh WITH (NOLOCK)
      ON hh.MaBuoiTap = ct.MaBuoiTap
    WHERE lhp.NgayTap >= @NgayDauThang
      AND lhp.NgayTap <= @NgayCuoiThang
      AND lhp.TrangThai = N'HoanThanh'
      AND (@MaCN IS NULL OR hh.MaCN = @MaCN)
      AND (@MaHLV IS NULL OR hh.MaHLV = @MaHLV);

    SELECT
        h.MaHLV,
        h.MaCN,
        COUNT(h.MaBuoiTap) AS SoBuoiHoanThanh,
        SUM(h.SoTienHoaHong) AS TongHoaHong,
        CAST(ROUND(AVG(h.SoTienHoaHong), 0) AS DECIMAL(18,0)) AS HoaHongTrungBinhBuoi
    INTO #TongHopHLV
    FROM #HoaHongThang h
    GROUP BY
        h.MaHLV,
        h.MaCN;

    -- KẾT QUẢ 1: BẢNG TỔNG HỢP HOA HỒNG THEO TỪNG HLV VÀ TỪNG CHI NHÁNH TRONG THÁNG
    SELECT
        t.MaHLV,
        ns.HoTen AS HoTenPT,
        t.MaCN,
        cn.TenCN AS TenChiNhanh,
        t.SoBuoiHoanThanh,
        t.TongHoaHong,
        t.HoaHongTrungBinhBuoi,
        @Thang AS Thang,
        @Nam AS Nam
    FROM #TongHopHLV t
    JOIN dbo.NHAN_SU ns WITH (NOLOCK)
      ON t.MaHLV = ns.MaNV
    JOIN dbo.CHI_NHANH cn WITH (NOLOCK)
      ON t.MaCN = cn.MaCN
    ORDER BY
        t.MaHLV ASC,
        t.MaCN ASC;

    -- KẾT QUẢ 2: CHI TIẾT HOA HỒNG TỪNG BUỔI CỦA CÁC HLV CÓ ĐIỀU CHUYỂN TRONG THÁNG
    IF @MaHLV IS NOT NULL
    BEGIN
        SELECT
            h.MaHLV,
            ns.HoTen AS HoTenPT,
            h.MaBuoiTap,
            h.MaLichHen,
            h.NgayTap,
            g.TenGoi,
            g.LoaiGoi,
            h.MaCN,
            cn.TenCN AS TenChiNhanh,
            h.SoTienHoaHong,
            h.ThoiGianGhiNhan
        FROM #HoaHongThang h
        JOIN dbo.NHAN_SU ns WITH (NOLOCK)
          ON h.MaHLV = ns.MaNV
        JOIN dbo.CHI_NHANH cn WITH (NOLOCK)
          ON h.MaCN = cn.MaCN
        JOIN dbo.DANG_KY_GOI dk WITH (NOLOCK)
          ON h.MaDK = dk.MaDK
        JOIN dbo.GOI_DICH_VU g WITH (NOLOCK)
          ON dk.MaGoi = g.MaGoi
        ORDER BY
            h.MaHLV ASC,
            h.NgayTap ASC,
            h.MaBuoiTap ASC;
    END
    ELSE
    BEGIN
        SELECT MaHLV
        INTO #HLVDieuChuyen
        FROM #TongHopHLV
        GROUP BY MaHLV
        HAVING COUNT(DISTINCT MaCN) > 1;

        SELECT
            h.MaHLV,
            ns.HoTen AS HoTenPT,
            h.MaBuoiTap,
            h.MaLichHen,
            h.NgayTap,
            g.TenGoi,
            g.LoaiGoi,
            h.MaCN,
            cn.TenCN AS TenChiNhanh,
            h.SoTienHoaHong,
            h.ThoiGianGhiNhan
        FROM #HoaHongThang h
        JOIN #HLVDieuChuyen dc
          ON h.MaHLV = dc.MaHLV
        JOIN dbo.NHAN_SU ns WITH (NOLOCK)
          ON h.MaHLV = ns.MaNV
        JOIN dbo.CHI_NHANH cn WITH (NOLOCK)
          ON h.MaCN = cn.MaCN
        JOIN dbo.DANG_KY_GOI dk WITH (NOLOCK)
          ON h.MaDK = dk.MaDK
        JOIN dbo.GOI_DICH_VU g WITH (NOLOCK)
          ON dk.MaGoi = g.MaGoi
        ORDER BY
            h.MaHLV ASC,
            h.NgayTap ASC,
            h.MaBuoiTap ASC;
    END;

    -- KẾT QUẢ 3: KPI TỔNG QUAN HOA HỒNG TOÀN CHUỖI / CHI NHÁNH TRONG THÁNG
    SELECT
        ISNULL(SUM(t.SoBuoiHoanThanh), 0) AS TongBuoiTapToanHeThong,
        ISNULL(SUM(t.TongHoaHong), 0) AS TongHoaHongChiTra,
        COUNT(DISTINCT t.MaHLV) AS SoHLVDuocChiTra,
        @Thang AS Thang,
        @Nam AS Nam,
        @MaCN AS MaCN_Loc
    FROM #TongHopHLV t;

    IF OBJECT_ID('tempdb..#HLVDieuChuyen') IS NOT NULL DROP TABLE #HLVDieuChuyen;
    IF OBJECT_ID('tempdb..#TongHopHLV') IS NOT NULL DROP TABLE #TongHopHLV;
    IF OBJECT_ID('tempdb..#HoaHongThang') IS NOT NULL DROP TABLE #HoaHongThang;
END;
GO
