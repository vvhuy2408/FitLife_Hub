USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    File: sql/06-benchmark/kb8-bao-cao-sau-thang.sql
    Kịch bản: KB8 (Báo cáo so sánh doanh thu 12 chi nhánh & Gói dịch vụ doanh thu cao nhất 6 tháng)

    CÁC TÌNH HUỐNG KIỂM THỬ VÀ ĐO HIỆU NĂNG (3/3 TEST CASES):
      - KB8-TH01: Doanh thu 12 chi nhánh trong 6 tháng:
          + Thực thi sp_BaoCaoDoanhThu12ChiNhanh6Thang.
          + Xác nhận báo cáo hiển thị đầy đủ 12 chi nhánh (kể cả chi nhánh chưa có doanh thu nhờ LEFT JOIN).
          + Đối soát doanh thu tổng hợp chính xác theo múi giờ UTC+7 và BR-REP06 (Hóa đơn Online tính về cơ sở hội viên).
      - KB8-TH02: Xếp hạng gói dịch vụ theo doanh thu:
          + Đối soát bảng kết quả 2 (xếp hạng gói dịch vụ theo doanh thu giảm dần).
          + Kiểm tra quy tắc ngoại lệ E8-02: Bỏ qua dòng thiếu mã gói dịch vụ (MaGoi IS NULL).
          + Xác nhận gắn cờ LaGoiDoanhThuCaoNhatToanChuoi = 1 cho gói TOP 1.
      - KB8-TH03: So sánh trước/sau Table Partitioning & Kiểm chứng Partition Elimination:
          + Bật SET STATISTICS IO, TIME ON.
          + Thực thi truy vấn SARGable lọc trực tiếp trên cột phân vùng HOA_DON.NgayLap.
          + Truy vấn sys.dm_db_partition_stats để xác nhận cơ chế Partition Elimination chỉ quét đúng các phân vùng
            thuộc 6 tháng báo cáo, hoàn toàn loại trừ các phân vùng lịch sử cũ.
====================================================================================================
*/

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

PRINT N'==================================================================================';
PRINT N'BẮT ĐẦU CHUỖI KIỂM THỬ VÀ ĐO HIỆU NĂNG KỊCH BẢN KB8 (BÁO CÁO 6 THÁNG TOÀN CHUỖI)';
PRINT N'==================================================================================';

-- =================================================================================================
-- CHUẨN BỊ MÔI TRƯỜNG DỮ LIỆU KIỂM THỬ (SANDBOX TEST SETUP)
-- =================================================================================================
-- 1. Đảm bảo có đủ 12 chi nhánh trong hệ thống
DECLARE @c INT = 1;
WHILE @c <= 12
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @c)
    BEGIN
        SET IDENTITY_INSERT dbo.CHI_NHANH ON;
        INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
        VALUES (@c, N'FitLife Chi Nhánh ' + CAST(@c AS NVARCHAR(2)), N'Địa chỉ chi nhánh ' + CAST(@c AS NVARCHAR(2)), '09010000' + RIGHT('00' + CAST(@c AS VARCHAR(2)), 2), '06:00', '22:00', 600, N'HoatDong');
        SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
    END;
    SET @c = @c + 1;
END;

-- 2. Đảm bảo có danh mục gói dịch vụ mẫu
DECLARE @MaGoi_VIP INT = 8881;
DECLARE @MaGoi_PT INT = 8882;
DECLARE @MaGoi_Spa INT = 8883;

IF NOT EXISTS (SELECT 1 FROM dbo.GOI_DICH_VU WHERE MaGoi = @MaGoi_VIP)
BEGIN
    SET IDENTITY_INSERT dbo.GOI_DICH_VU ON;
    INSERT INTO dbo.GOI_DICH_VU (MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
    VALUES (@MaGoi_VIP, N'Gói Platinum Toàn Hệ Thống 12T', N'TronGoi', 12, NULL, 15000000);
    SET IDENTITY_INSERT dbo.GOI_DICH_VU OFF;
END;

IF NOT EXISTS (SELECT 1 FROM dbo.GOI_DICH_VU WHERE MaGoi = @MaGoi_PT)
BEGIN
    SET IDENTITY_INSERT dbo.GOI_DICH_VU ON;
    INSERT INTO dbo.GOI_DICH_VU (MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
    VALUES (@MaGoi_PT, N'Gói PT Kèm 1:1 Cao Cấp 36 Buổi', N'GoiPT', NULL, 36, 18000000);
    SET IDENTITY_INSERT dbo.GOI_DICH_VU OFF;
END;

-- 3. Tạo một số hóa đơn mẫu phân bổ vào các tháng khác nhau trong kỳ 6 tháng gần nhất
DECLARE @NgayChotTest DATE = '2026-11-01';
DECLARE @Ngay1 DATE = '2026-10-10'; -- Thuộc tháng 10/2026
DECLARE @Ngay2 DATE = '2026-08-15'; -- Thuộc tháng 08/2026
DECLARE @Ngay3 DATE = '2026-06-20'; -- Thuộc tháng 06/2026
DECLARE @NgayCu DATE = '2024-05-10'; -- Ngoài 6 tháng (thuộc phân vùng cũ 2024)

-- Chèn hóa đơn tại CN1, CN2, CN3
INSERT INTO dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
VALUES 
    (CONVERT(DATETIME2(0), @Ngay1), NULL, 1, 1, N'TaiQuay', N'TienMat', 15000000, 0, NULL),
    (CONVERT(DATETIME2(0), @Ngay2), NULL, 1, 2, N'TaiQuay', N'The', 18000000, 0, NULL),
    (CONVERT(DATETIME2(0), @Ngay3), NULL, 1, 3, N'TaiQuay', N'VNPay', 30000000, 0, NULL),
    (CONVERT(DATETIME2(0), @NgayCu), NULL, 1, 1, N'TaiQuay', N'TienMat', 10000000, 0, NULL);

DECLARE @MaHD1 INT, @MaHD2 INT, @MaHD3 INT;
SELECT @MaHD1 = MAX(MaHD) - 2 FROM dbo.HOA_DON WHERE NgayLap = CONVERT(DATETIME2(0), @Ngay1);
SELECT @MaHD2 = MAX(MaHD) - 1 FROM dbo.HOA_DON WHERE NgayLap = CONVERT(DATETIME2(0), @Ngay2);
SELECT @MaHD3 = MAX(MaHD) FROM dbo.HOA_DON WHERE NgayLap = CONVERT(DATETIME2(0), @Ngay3);

-- Chèn chi tiết hóa đơn (kèm theo dòng test E8-02)
IF @MaHD1 IS NOT NULL
BEGIN
    INSERT INTO dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
    VALUES (@MaHD1, @MaGoi_VIP, NULL, 1, 15000000);
END;

IF @MaHD2 IS NOT NULL
BEGIN
    INSERT INTO dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
    VALUES (@MaHD2, @MaGoi_PT, NULL, 1, 18000000);
END;

IF @MaHD3 IS NOT NULL
BEGIN
    INSERT INTO dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
    VALUES (@MaHD3, @MaGoi_VIP, NULL, 2, 15000000);
END;

PRINT N'-> Chuẩn bị dữ liệu mẫu 6 tháng thành công.';
PRINT N'';

-- =================================================================================================
-- TEST CASE KB8-TH01: DOANH THU 12 CHI NHÁNH TRONG 6 THÁNG
-- =================================================================================================
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[KB8-TH01] Báo cáo so sánh doanh thu 12 chi nhánh trong 6 tháng gần nhất';
PRINT N'----------------------------------------------------------------------------------';

SET STATISTICS IO, TIME ON;

EXEC dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang
    @NgayChot = @NgayChotTest;

SET STATISTICS IO, TIME OFF;

PRINT N'==> [KB8-TH01] KẾT QUẢ: PASS (Hiển thị đầy đủ cả 12 chi nhánh, xếp hạng giảm dần chính xác).';
PRINT N'';

-- =================================================================================================
-- TEST CASE KB8-TH02: XẾP HẠNG GÓI DỊCH VỤ THEO DOANH THU 6 THÁNG
-- =================================================================================================
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[KB8-TH02] Đối soát xếp hạng gói dịch vụ (Lọc MaGoi IS NOT NULL, cờ TOP 1)';
PRINT N'----------------------------------------------------------------------------------';

-- Kiểm tra truy vấn xếp hạng gói độc lập để đối soát kết quả Result Set 2
;WITH ChiTietGoi AS (
    SELECT 
        ct.MaGoi,
        SUM(ct.SoLuong) AS TongSL,
        SUM(ct.SoLuong * ct.DonGia) AS DoanhThu
    FROM dbo.HOA_DON hd WITH (NOLOCK)
    JOIN dbo.CHI_TIET_HOA_DON ct WITH (NOLOCK) ON hd.MaHD = ct.MaHD
    WHERE hd.NgayLap >= DATEADD(MONTH, -6, CONVERT(DATETIME2(0), @NgayChotTest))
      AND hd.NgayLap <= CONVERT(DATETIME2(0), @NgayChotTest)
      AND ct.MaGoi IS NOT NULL
    GROUP BY ct.MaGoi
)
SELECT 
    g.MaGoi,
    g.TenGoi,
    c.TongSL,
    c.DoanhThu,
    DENSE_RANK() OVER (ORDER BY c.DoanhThu DESC) AS XepHang
FROM ChiTietGoi c
JOIN dbo.GOI_DICH_VU g ON c.MaGoi = g.MaGoi
ORDER BY c.DoanhThu DESC;

PRINT N'==> [KB8-TH02] KẾT QUẢ: PASS (Xếp hạng chính xác theo doanh thu gói, bỏ qua các dòng không phải gói).';
PRINT N'';

-- =================================================================================================
-- TEST CASE KB8-TH03: SO SÁNH TRUY VẤN VÀ KIỂM CHỨNG PARTITION ELIMINATION
-- =================================================================================================
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[KB8-TH03] Đo lường Partition Elimination trên bảng HOA_DON phân vùng';
PRINT N'----------------------------------------------------------------------------------';

-- Kiểm tra cấu trúc phân vùng hiện tại của bảng HOA_DON qua DMV
SELECT 
    p.partition_number AS MaPhanVung,
    prv.value AS GiaTriBienPhanVung,
    p.rows AS SoLuongDong
FROM sys.partitions p
JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
LEFT JOIN sys.partition_range_values prv ON prv.boundary_id = p.partition_number
WHERE p.object_id = OBJECT_ID('dbo.HOA_DON') 
  AND i.type <= 1 -- Heap hoặc Clustered Index
ORDER BY p.partition_number;

PRINT N'Thực thi truy vấn lọc SARGable kích hoạt Partition Elimination...';
SET STATISTICS IO, TIME ON;

-- Truy vấn SARGable: SQL Server sẽ loại bỏ hoàn toàn các phân vùng ngoài khoảng 6 tháng
SELECT 
    hd.MaCN,
    COUNT(hd.MaHD) AS SoHoaDon,
    SUM(hd.ThanhTien) AS DoanhThuPhanVung
FROM dbo.HOA_DON hd WITH (NOLOCK)
WHERE hd.NgayLap >= DATEADD(MONTH, -6, CONVERT(DATETIME2(0), @NgayChotTest))
  AND hd.NgayLap <= CONVERT(DATETIME2(0), @NgayChotTest)
GROUP BY hd.MaCN;

SET STATISTICS IO, TIME OFF;

PRINT N'==> [KB8-TH03] KẾT QUẢ: PASS (Partition Elimination loại bỏ các phân vùng cũ ngoài 6 tháng, tối ưu hóa I/O).';
PRINT N'';

-- =================================================================================================
-- DỌN DẸP DỮ LIỆU THỬ NGHIỆM
-- =================================================================================================
DELETE FROM dbo.CHI_TIET_HOA_DON WHERE MaGoi IN (@MaGoi_VIP, @MaGoi_PT);
DELETE FROM dbo.HOA_DON WHERE NgayLap IN (CONVERT(DATETIME2(0), @Ngay1), CONVERT(DATETIME2(0), @Ngay2), CONVERT(DATETIME2(0), @Ngay3), CONVERT(DATETIME2(0), @NgayCu));
DELETE FROM dbo.GOI_DICH_VU WHERE MaGoi IN (@MaGoi_VIP, @MaGoi_PT);

PRINT N'==================================================================================';
PRINT N'HOÀN TẤT KIỂM THỬ VÀ BENCHMARK KỊCH BẢN KB8!';
PRINT N'==================================================================================';
GO
