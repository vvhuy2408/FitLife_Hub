SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- PHẦN 1: TRUY VẤN A (TRẠNG THÁI CHƯA TỐI ƯU — TÍNH ĐỘNG TỪ CÁC BẢNG GỐC)
DECLARE @Thang_A INT = 10, @Nam_A INT = 2026;
EXEC dbo.sp_BaoCaoHoaHongThang @Thang = @Thang_A, @Nam = @Nam_A, @MaCN = NULL, @MaHLV = NULL;
GO

-- PHẦN 2: TRUY VẤN B (ĐÃ TỐI ƯU — ĐỌC BẢNG SNAPSHOT HOA_HONG_BUOI_TAP + COVERING INDEX, TRẢ ĐỦ 3 TẬP KẾT QUẢ)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao' AND object_id = OBJECT_ID(N'dbo.HOA_HONG_BUOI_TAP'))
    CREATE NONCLUSTERED INDEX IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao
    ON dbo.HOA_HONG_BUOI_TAP(ThoiGianGhiNhan, MaHLV, MaCN)
    INCLUDE (MaBuoiTap, SoTienHoaHong);
GO

DECLARE @Thang_B INT = 10, @Nam_B INT = 2026;
DECLARE @TuNgay_B DATETIME2(0) = DATETIME2FROMPARTS(@Nam_B, @Thang_B, 1, 0, 0, 0, 0, 0);
DECLARE @DenNgay_B DATETIME2(0) = DATEADD(MONTH, 1, @TuNgay_B);

-- Tập 1: Chi tiết hoa hồng từng buổi tập
SELECT
    hh.MaHoaHong,
    hh.MaBuoiTap,
    hh.ThoiGianGhiNhan AS NgayTap,
    hh.MaHLV,
    ns.HoTen AS HoTenPT,
    hh.MaCN,
    cn.TenCN AS TenChiNhanh,
    hh.SoTienHoaHong AS TienHoaHong
FROM dbo.HOA_HONG_BUOI_TAP hh
JOIN dbo.NHAN_SU ns ON ns.MaNV = hh.MaHLV
JOIN dbo.CHI_NHANH cn ON cn.MaCN = hh.MaCN
WHERE hh.ThoiGianGhiNhan >= @TuNgay_B
  AND hh.ThoiGianGhiNhan < @DenNgay_B
ORDER BY hh.ThoiGianGhiNhan, hh.MaHLV;

-- Tập 2: Tổng hợp hoa hồng theo từng HLV và chi nhánh
SELECT
    hh.MaHLV,
    ns.HoTen AS HoTenPT,
    hh.MaCN,
    cn.TenCN AS TenChiNhanh,
    COUNT(hh.MaBuoiTap) AS SoBuoiHoanThanh,
    SUM(hh.SoTienHoaHong) AS TongHoaHong,
    CAST(ROUND(AVG(hh.SoTienHoaHong), 0) AS DECIMAL(18, 0)) AS HoaHongTrungBinhBuoi
FROM dbo.HOA_HONG_BUOI_TAP hh
JOIN dbo.NHAN_SU ns ON ns.MaNV = hh.MaHLV
JOIN dbo.CHI_NHANH cn ON cn.MaCN = hh.MaCN
WHERE hh.ThoiGianGhiNhan >= @TuNgay_B
  AND hh.ThoiGianGhiNhan < @DenNgay_B
GROUP BY hh.MaHLV, ns.HoTen, hh.MaCN, cn.TenCN
ORDER BY TongHoaHong DESC, hh.MaHLV;

-- Tập 3: Tổng hợp toàn hệ thống trong kỳ
SELECT
    @Thang_B AS Thang,
    @Nam_B AS Nam,
    COUNT(hh.MaBuoiTap) AS TongBuoiTapToanHeThong,
    ISNULL(SUM(hh.SoTienHoaHong), 0) AS TongHoaHongChiTra,
    COUNT(DISTINCT hh.MaHLV) AS SoHLVDuocChiTra
FROM dbo.HOA_HONG_BUOI_TAP hh
WHERE hh.ThoiGianGhiNhan >= @TuNgay_B
  AND hh.ThoiGianGhiNhan < @DenNgay_B;
GO

-- PHẦN 3: SCRIPT KHÔI PHỤC (XÓA CÁC INDEX KB4 ĐƯA VỀ TRẠNG THÁI A)
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_HEN_PT_NgayTap_TrangThai' AND object_id = OBJECT_ID(N'dbo.LICH_HEN_PT'))
    DROP INDEX IX_LICH_HEN_PT_NgayTap_TrangThai ON dbo.LICH_HEN_PT;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian' AND object_id = OBJECT_ID(N'dbo.LICH_SU_DIEU_CHUYEN'))
    DROP INDEX IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian ON dbo.LICH_SU_DIEU_CHUYEN;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CHINH_SACH_HOA_HONG_HieuLuc' AND object_id = OBJECT_ID(N'dbo.CHINH_SACH_HOA_HONG'))
    DROP INDEX IX_CHINH_SACH_HOA_HONG_HieuLuc ON dbo.CHINH_SACH_HOA_HONG;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao' AND object_id = OBJECT_ID(N'dbo.HOA_HONG_BUOI_TAP'))
    DROP INDEX IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao ON dbo.HOA_HONG_BUOI_TAP;
GO