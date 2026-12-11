:ON ERROR EXIT
-- FitLife Hub: Kịch bản A/B có thay đổi thiết kế vật lý; chỉ chạy trên bản sao thử. SQL Server 2022, UTF-8.
USE [$(TenCsdl)];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO
IF DB_ID() <= 4 OR NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'FitLifeGoiBanGiao' AND value=N'20261208')
 THROW 61001,N'Chọn đúng CSDL đã cài bằng file 01 của bộ bàn giao.',1;
GO
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- CHUẨN BỊ THỦ TỤC NỀN PHA A (PHIÊN BẢN GỐC CHƯA TỐI ƯU — ĐỐI CHỨNG CÙNG PHẠM VI NGHIỆP VỤ)
CREATE OR ALTER PROCEDURE #sp_BaoCaoHoaHongThang_A
    @Thang          INT,
    @Nam            INT,
    @MaCN           INT = NULL,
    @MaHLV          INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @Thang IS NULL OR @Nam IS NULL OR @Thang NOT BETWEEN 1 AND 12 OR @Nam < 2020
        THROW 54010, N'Thông tin tháng hoặc năm không hợp lệ (@Thang từ 1-12, @Nam >= 2020).', 1;

    DECLARE @NgayDauThang DATE = DATEFROMPARTS(@Nam, @Thang, 1);
    DECLARE @NgayCuoiThang DATE = EOMONTH(@NgayDauThang);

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

-- PHẦN 1: TRUY VẤN A (TRẠNG THÁI CHƯA TỐI ƯU — CHƯA INDEX KB4, JOIN 7 BẢNG & IN/WORKTABLE)
DECLARE @Thang_A INT = 10, @Nam_A INT = 2026;
EXEC #sp_BaoCaoHoaHongThang_A @Thang = @Thang_A, @Nam = @Nam_A, @MaCN = NULL, @MaHLV = NULL;
GO

-- PHẦN 2: TRUY VẤN B (ĐÃ TỐI ƯU — CÙNG PHẠM VI NGHIỆP VỤ & 3 TẬP KẾT QUẢ, INDEX KB4 + SP TỐI ƯU)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_HEN_PT_NgayTap_TrangThai' AND object_id = OBJECT_ID(N'dbo.LICH_HEN_PT'))
    CREATE NONCLUSTERED INDEX IX_LICH_HEN_PT_NgayTap_TrangThai
    ON dbo.LICH_HEN_PT(NgayTap, TrangThai)
    INCLUDE (MaLichHen, MaHLV, MaDK, MaCN, MaCa)
    WHERE TrangThai = N'HoanThanh';

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian' AND object_id = OBJECT_ID(N'dbo.LICH_SU_DIEU_CHUYEN'))
    CREATE NONCLUSTERED INDEX IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian
    ON dbo.LICH_SU_DIEU_CHUYEN(MaNV, NgayBatDau, NgayKetThuc)
    INCLUDE (MaDieuChuyen, MaCN);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CHINH_SACH_HOA_HONG_HieuLuc' AND object_id = OBJECT_ID(N'dbo.CHINH_SACH_HOA_HONG'))
    CREATE NONCLUSTERED INDEX IX_CHINH_SACH_HOA_HONG_HieuLuc
    ON dbo.CHINH_SACH_HOA_HONG(MaCN, LoaiGoi, TrangThai, NgayHieuLuc, NgayHetHieuLuc)
    INCLUDE (MaChinhSach, DonGia, TyLeHoaHong)
    WHERE TrangThai = N'HieuLuc';
GO

DECLARE @Thang_B INT = 10, @Nam_B INT = 2026;
EXEC dbo.sp_BaoCaoHoaHongThang @Thang = @Thang_B, @Nam = @Nam_B, @MaCN = NULL, @MaHLV = NULL;
GO

-- PHẦN 3: SCRIPT KHÔI PHỤC (XÓA THỦ TỤC TẠM & CÁC INDEX KB4 ĐƯA VỀ TRẠNG THÁI A)
IF OBJECT_ID('tempdb..#sp_BaoCaoHoaHongThang_A') IS NOT NULL
    DROP PROCEDURE #sp_BaoCaoHoaHongThang_A;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_HEN_PT_NgayTap_TrangThai' AND object_id = OBJECT_ID(N'dbo.LICH_HEN_PT'))
    DROP INDEX IX_LICH_HEN_PT_NgayTap_TrangThai ON dbo.LICH_HEN_PT;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian' AND object_id = OBJECT_ID(N'dbo.LICH_SU_DIEU_CHUYEN'))
    DROP INDEX IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian ON dbo.LICH_SU_DIEU_CHUYEN;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CHINH_SACH_HOA_HONG_HieuLuc' AND object_id = OBJECT_ID(N'dbo.CHINH_SACH_HOA_HONG'))
    DROP INDEX IX_CHINH_SACH_HOA_HONG_HieuLuc ON dbo.CHINH_SACH_HOA_HONG;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao' AND object_id = OBJECT_ID(N'dbo.HOA_HONG_BUOI_TAP'))
    DROP INDEX IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao ON dbo.HOA_HONG_BUOI_TAP;
GO
