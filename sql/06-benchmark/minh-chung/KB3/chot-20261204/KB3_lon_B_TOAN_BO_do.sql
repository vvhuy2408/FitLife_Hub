-- KB3 lượt chốt 04/12/2026 / Quyên. Chạy nguyên file trong SSMS (F5), cùng một kết nối.
-- Trước khi chạy: TẮT Include Actual Execution Plan; bật Query Options > Results > Grid > "Discard results after execution".
-- 1 warmup (không tính) + 5 lượt đo. Sau khi chạy: copy toàn bộ tab Messages vào KB3_lon_B_TOAN_BO_messages.txt cùng thư mục.
-- Truy vấn mỗi lượt = nguyên văn kb3-ab-chi-tieu-B.sql với @NgayChayUTC (@MaHV = NULL: toàn bộ tài khoản) đã điền.
USE FitLife_Task9_Chung_Lon_d89725933d3c;
GO
SET NOCOUNT ON; SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON;
SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;
SET STATISTICS XML OFF; SET STATISTICS IO OFF; SET STATISTICS TIME OFF;
IF @@TRANCOUNT <> 0 THROW 52001, N'Kết thúc transaction cũ trước khi đo.', 1;
GO
PRINT N'BEGIN_MEASURE KB3_lon_B_TOAN_BO_warmup';
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
-- KB3 / Quyên. Bản B (tối ưu): đọc chi tiêu 12 tháng từ CHI_TIEU_THANG_HOI_VIEN (tối đa 12 dòng/hội viên).
-- Phương án B là thiết kế lại mô hình dữ liệu (mục 5.3.1c): bảng chi tiêu tháng được cộng dồn
-- trong transaction thanh toán (sp_GhiLoyaltyHoaDon), job 00:00 chỉ đọc bảng này.
-- B không thêm index/DDL riêng nên không có script áp dụng/gỡ; A và B chạy trên cùng CSDL.
-- Chỉ đọc. Logic cửa sổ và đối chiếu ngưỡng giống mục C–D của sp_XetHangLoyalty.
-- 05/12/2026: điều kiện tháng viết thẳng trên Nam/Thang (trước đây DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN ...)
-- để lọc ngay lúc quét; lượt đo 29/11 dùng điều kiện cũ (xem minh-chung/KB3/lan-dau-*).
SET NOCOUNT ON;

DECLARE @NgayChayUTC DATETIME2(0) = '2026-10-31T17:00:00';  -- mốc xét hạng, giờ UTC. Seed nhỏ: '2026-11-19T17:00:00' (00:00 VN 20/11/2026); bộ lớn: '2026-10-31T17:00:00' (00:00 VN 01/11/2026)
DECLARE @MaHV        INT          = NULL;  -- NULL: toàn bộ tài khoản (như job CN21); có mã: một hội viên (CN12)

IF @NgayChayUTC IS NULL
    THROW 59981, N'Điền @NgayChayUTC trước khi chạy (xem chú thích).', 1;

-- Cửa sổ giống sp_XetHangLoyalty: tháng chứa ngày chạy (UTC+7) và 11 tháng trước.
DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
-- Tách năm/tháng hai đầu cửa sổ, cùng kiểu cột Nam/Thang, để lọc thẳng trên cột (không bọc hàm).
DECLARE @NamDau  SMALLINT = YEAR(@ThangDau),  @ThangDauSo  TINYINT = MONTH(@ThangDau);
DECLARE @NamCuoi SMALLINT = YEAR(@ThangCuoi), @ThangCuoiSo TINYINT = MONTH(@ThangCuoi);

-- Ngưỡng đọc MỘT lần từ HANG_HOI_VIEN (giống mục D của sp_XetHangLoyalty), không nối khoảng cho từng tài khoản.
DECLARE @Hang1 INT, @Hang2 INT, @Hang3 INT, @Nguong2 DECIMAL(18,0), @Nguong3 DECIMAL(18,0),
        @Ten1 NVARCHAR(50), @Ten2 NVARCHAR(50), @Ten3 NVARCHAR(50);
WITH h AS (SELECT MaHang, TenHang, ChiTieuTu, ROW_NUMBER() OVER (ORDER BY ChiTieuTu) AS Bac FROM dbo.HANG_HOI_VIEN)
SELECT @Hang1 = MAX(IIF(Bac = 1, MaHang, NULL)), @Ten1 = MAX(IIF(Bac = 1, TenHang, NULL)),
       @Hang2 = MAX(IIF(Bac = 2, MaHang, NULL)), @Ten2 = MAX(IIF(Bac = 2, TenHang, NULL)), @Nguong2 = MAX(IIF(Bac = 2, ChiTieuTu, NULL)),
       @Hang3 = MAX(IIF(Bac = 3, MaHang, NULL)), @Ten3 = MAX(IIF(Bac = 3, TenHang, NULL)), @Nguong3 = MAX(IIF(Bac = 3, ChiTieuTu, NULL))
FROM h;

SELECT x.MaTK, x.MaHV, x.ChiTieu12T,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Hang3 WHEN x.ChiTieu12T >= @Nguong2 THEN @Hang2 ELSE @Hang1 END AS MaHangTinh,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Ten3  WHEN x.ChiTieu12T >= @Nguong2 THEN @Ten2  ELSE @Ten1  END AS HangTinh
FROM (
    SELECT tk.MaTK, tk.MaHV, ISNULL(SUM(ct.TongChiTieu), 0) AS ChiTieu12T
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct
           ON ct.MaHV = tk.MaHV
          AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
               OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))
    WHERE @MaHV IS NULL OR tk.MaHV = @MaHV
    GROUP BY tk.MaTK, tk.MaHV
) x
ORDER BY x.MaTK
OPTION (RECOMPILE);
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
PRINT N'END_MEASURE KB3_lon_B_TOAN_BO_warmup';
GO
PRINT N'BEGIN_MEASURE KB3_lon_B_TOAN_BO_run01';
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
-- KB3 / Quyên. Bản B (tối ưu): đọc chi tiêu 12 tháng từ CHI_TIEU_THANG_HOI_VIEN (tối đa 12 dòng/hội viên).
-- Phương án B là thiết kế lại mô hình dữ liệu (mục 5.3.1c): bảng chi tiêu tháng được cộng dồn
-- trong transaction thanh toán (sp_GhiLoyaltyHoaDon), job 00:00 chỉ đọc bảng này.
-- B không thêm index/DDL riêng nên không có script áp dụng/gỡ; A và B chạy trên cùng CSDL.
-- Chỉ đọc. Logic cửa sổ và đối chiếu ngưỡng giống mục C–D của sp_XetHangLoyalty.
-- 05/12/2026: điều kiện tháng viết thẳng trên Nam/Thang (trước đây DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN ...)
-- để lọc ngay lúc quét; lượt đo 29/11 dùng điều kiện cũ (xem minh-chung/KB3/lan-dau-*).
SET NOCOUNT ON;

DECLARE @NgayChayUTC DATETIME2(0) = '2026-10-31T17:00:00';  -- mốc xét hạng, giờ UTC. Seed nhỏ: '2026-11-19T17:00:00' (00:00 VN 20/11/2026); bộ lớn: '2026-10-31T17:00:00' (00:00 VN 01/11/2026)
DECLARE @MaHV        INT          = NULL;  -- NULL: toàn bộ tài khoản (như job CN21); có mã: một hội viên (CN12)

IF @NgayChayUTC IS NULL
    THROW 59981, N'Điền @NgayChayUTC trước khi chạy (xem chú thích).', 1;

-- Cửa sổ giống sp_XetHangLoyalty: tháng chứa ngày chạy (UTC+7) và 11 tháng trước.
DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
-- Tách năm/tháng hai đầu cửa sổ, cùng kiểu cột Nam/Thang, để lọc thẳng trên cột (không bọc hàm).
DECLARE @NamDau  SMALLINT = YEAR(@ThangDau),  @ThangDauSo  TINYINT = MONTH(@ThangDau);
DECLARE @NamCuoi SMALLINT = YEAR(@ThangCuoi), @ThangCuoiSo TINYINT = MONTH(@ThangCuoi);

-- Ngưỡng đọc MỘT lần từ HANG_HOI_VIEN (giống mục D của sp_XetHangLoyalty), không nối khoảng cho từng tài khoản.
DECLARE @Hang1 INT, @Hang2 INT, @Hang3 INT, @Nguong2 DECIMAL(18,0), @Nguong3 DECIMAL(18,0),
        @Ten1 NVARCHAR(50), @Ten2 NVARCHAR(50), @Ten3 NVARCHAR(50);
WITH h AS (SELECT MaHang, TenHang, ChiTieuTu, ROW_NUMBER() OVER (ORDER BY ChiTieuTu) AS Bac FROM dbo.HANG_HOI_VIEN)
SELECT @Hang1 = MAX(IIF(Bac = 1, MaHang, NULL)), @Ten1 = MAX(IIF(Bac = 1, TenHang, NULL)),
       @Hang2 = MAX(IIF(Bac = 2, MaHang, NULL)), @Ten2 = MAX(IIF(Bac = 2, TenHang, NULL)), @Nguong2 = MAX(IIF(Bac = 2, ChiTieuTu, NULL)),
       @Hang3 = MAX(IIF(Bac = 3, MaHang, NULL)), @Ten3 = MAX(IIF(Bac = 3, TenHang, NULL)), @Nguong3 = MAX(IIF(Bac = 3, ChiTieuTu, NULL))
FROM h;

SELECT x.MaTK, x.MaHV, x.ChiTieu12T,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Hang3 WHEN x.ChiTieu12T >= @Nguong2 THEN @Hang2 ELSE @Hang1 END AS MaHangTinh,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Ten3  WHEN x.ChiTieu12T >= @Nguong2 THEN @Ten2  ELSE @Ten1  END AS HangTinh
FROM (
    SELECT tk.MaTK, tk.MaHV, ISNULL(SUM(ct.TongChiTieu), 0) AS ChiTieu12T
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct
           ON ct.MaHV = tk.MaHV
          AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
               OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))
    WHERE @MaHV IS NULL OR tk.MaHV = @MaHV
    GROUP BY tk.MaTK, tk.MaHV
) x
ORDER BY x.MaTK
OPTION (RECOMPILE);
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
PRINT N'END_MEASURE KB3_lon_B_TOAN_BO_run01';
GO
PRINT N'BEGIN_MEASURE KB3_lon_B_TOAN_BO_run02';
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
-- KB3 / Quyên. Bản B (tối ưu): đọc chi tiêu 12 tháng từ CHI_TIEU_THANG_HOI_VIEN (tối đa 12 dòng/hội viên).
-- Phương án B là thiết kế lại mô hình dữ liệu (mục 5.3.1c): bảng chi tiêu tháng được cộng dồn
-- trong transaction thanh toán (sp_GhiLoyaltyHoaDon), job 00:00 chỉ đọc bảng này.
-- B không thêm index/DDL riêng nên không có script áp dụng/gỡ; A và B chạy trên cùng CSDL.
-- Chỉ đọc. Logic cửa sổ và đối chiếu ngưỡng giống mục C–D của sp_XetHangLoyalty.
-- 05/12/2026: điều kiện tháng viết thẳng trên Nam/Thang (trước đây DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN ...)
-- để lọc ngay lúc quét; lượt đo 29/11 dùng điều kiện cũ (xem minh-chung/KB3/lan-dau-*).
SET NOCOUNT ON;

DECLARE @NgayChayUTC DATETIME2(0) = '2026-10-31T17:00:00';  -- mốc xét hạng, giờ UTC. Seed nhỏ: '2026-11-19T17:00:00' (00:00 VN 20/11/2026); bộ lớn: '2026-10-31T17:00:00' (00:00 VN 01/11/2026)
DECLARE @MaHV        INT          = NULL;  -- NULL: toàn bộ tài khoản (như job CN21); có mã: một hội viên (CN12)

IF @NgayChayUTC IS NULL
    THROW 59981, N'Điền @NgayChayUTC trước khi chạy (xem chú thích).', 1;

-- Cửa sổ giống sp_XetHangLoyalty: tháng chứa ngày chạy (UTC+7) và 11 tháng trước.
DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
-- Tách năm/tháng hai đầu cửa sổ, cùng kiểu cột Nam/Thang, để lọc thẳng trên cột (không bọc hàm).
DECLARE @NamDau  SMALLINT = YEAR(@ThangDau),  @ThangDauSo  TINYINT = MONTH(@ThangDau);
DECLARE @NamCuoi SMALLINT = YEAR(@ThangCuoi), @ThangCuoiSo TINYINT = MONTH(@ThangCuoi);

-- Ngưỡng đọc MỘT lần từ HANG_HOI_VIEN (giống mục D của sp_XetHangLoyalty), không nối khoảng cho từng tài khoản.
DECLARE @Hang1 INT, @Hang2 INT, @Hang3 INT, @Nguong2 DECIMAL(18,0), @Nguong3 DECIMAL(18,0),
        @Ten1 NVARCHAR(50), @Ten2 NVARCHAR(50), @Ten3 NVARCHAR(50);
WITH h AS (SELECT MaHang, TenHang, ChiTieuTu, ROW_NUMBER() OVER (ORDER BY ChiTieuTu) AS Bac FROM dbo.HANG_HOI_VIEN)
SELECT @Hang1 = MAX(IIF(Bac = 1, MaHang, NULL)), @Ten1 = MAX(IIF(Bac = 1, TenHang, NULL)),
       @Hang2 = MAX(IIF(Bac = 2, MaHang, NULL)), @Ten2 = MAX(IIF(Bac = 2, TenHang, NULL)), @Nguong2 = MAX(IIF(Bac = 2, ChiTieuTu, NULL)),
       @Hang3 = MAX(IIF(Bac = 3, MaHang, NULL)), @Ten3 = MAX(IIF(Bac = 3, TenHang, NULL)), @Nguong3 = MAX(IIF(Bac = 3, ChiTieuTu, NULL))
FROM h;

SELECT x.MaTK, x.MaHV, x.ChiTieu12T,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Hang3 WHEN x.ChiTieu12T >= @Nguong2 THEN @Hang2 ELSE @Hang1 END AS MaHangTinh,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Ten3  WHEN x.ChiTieu12T >= @Nguong2 THEN @Ten2  ELSE @Ten1  END AS HangTinh
FROM (
    SELECT tk.MaTK, tk.MaHV, ISNULL(SUM(ct.TongChiTieu), 0) AS ChiTieu12T
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct
           ON ct.MaHV = tk.MaHV
          AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
               OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))
    WHERE @MaHV IS NULL OR tk.MaHV = @MaHV
    GROUP BY tk.MaTK, tk.MaHV
) x
ORDER BY x.MaTK
OPTION (RECOMPILE);
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
PRINT N'END_MEASURE KB3_lon_B_TOAN_BO_run02';
GO
PRINT N'BEGIN_MEASURE KB3_lon_B_TOAN_BO_run03';
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
-- KB3 / Quyên. Bản B (tối ưu): đọc chi tiêu 12 tháng từ CHI_TIEU_THANG_HOI_VIEN (tối đa 12 dòng/hội viên).
-- Phương án B là thiết kế lại mô hình dữ liệu (mục 5.3.1c): bảng chi tiêu tháng được cộng dồn
-- trong transaction thanh toán (sp_GhiLoyaltyHoaDon), job 00:00 chỉ đọc bảng này.
-- B không thêm index/DDL riêng nên không có script áp dụng/gỡ; A và B chạy trên cùng CSDL.
-- Chỉ đọc. Logic cửa sổ và đối chiếu ngưỡng giống mục C–D của sp_XetHangLoyalty.
-- 05/12/2026: điều kiện tháng viết thẳng trên Nam/Thang (trước đây DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN ...)
-- để lọc ngay lúc quét; lượt đo 29/11 dùng điều kiện cũ (xem minh-chung/KB3/lan-dau-*).
SET NOCOUNT ON;

DECLARE @NgayChayUTC DATETIME2(0) = '2026-10-31T17:00:00';  -- mốc xét hạng, giờ UTC. Seed nhỏ: '2026-11-19T17:00:00' (00:00 VN 20/11/2026); bộ lớn: '2026-10-31T17:00:00' (00:00 VN 01/11/2026)
DECLARE @MaHV        INT          = NULL;  -- NULL: toàn bộ tài khoản (như job CN21); có mã: một hội viên (CN12)

IF @NgayChayUTC IS NULL
    THROW 59981, N'Điền @NgayChayUTC trước khi chạy (xem chú thích).', 1;

-- Cửa sổ giống sp_XetHangLoyalty: tháng chứa ngày chạy (UTC+7) và 11 tháng trước.
DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
-- Tách năm/tháng hai đầu cửa sổ, cùng kiểu cột Nam/Thang, để lọc thẳng trên cột (không bọc hàm).
DECLARE @NamDau  SMALLINT = YEAR(@ThangDau),  @ThangDauSo  TINYINT = MONTH(@ThangDau);
DECLARE @NamCuoi SMALLINT = YEAR(@ThangCuoi), @ThangCuoiSo TINYINT = MONTH(@ThangCuoi);

-- Ngưỡng đọc MỘT lần từ HANG_HOI_VIEN (giống mục D của sp_XetHangLoyalty), không nối khoảng cho từng tài khoản.
DECLARE @Hang1 INT, @Hang2 INT, @Hang3 INT, @Nguong2 DECIMAL(18,0), @Nguong3 DECIMAL(18,0),
        @Ten1 NVARCHAR(50), @Ten2 NVARCHAR(50), @Ten3 NVARCHAR(50);
WITH h AS (SELECT MaHang, TenHang, ChiTieuTu, ROW_NUMBER() OVER (ORDER BY ChiTieuTu) AS Bac FROM dbo.HANG_HOI_VIEN)
SELECT @Hang1 = MAX(IIF(Bac = 1, MaHang, NULL)), @Ten1 = MAX(IIF(Bac = 1, TenHang, NULL)),
       @Hang2 = MAX(IIF(Bac = 2, MaHang, NULL)), @Ten2 = MAX(IIF(Bac = 2, TenHang, NULL)), @Nguong2 = MAX(IIF(Bac = 2, ChiTieuTu, NULL)),
       @Hang3 = MAX(IIF(Bac = 3, MaHang, NULL)), @Ten3 = MAX(IIF(Bac = 3, TenHang, NULL)), @Nguong3 = MAX(IIF(Bac = 3, ChiTieuTu, NULL))
FROM h;

SELECT x.MaTK, x.MaHV, x.ChiTieu12T,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Hang3 WHEN x.ChiTieu12T >= @Nguong2 THEN @Hang2 ELSE @Hang1 END AS MaHangTinh,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Ten3  WHEN x.ChiTieu12T >= @Nguong2 THEN @Ten2  ELSE @Ten1  END AS HangTinh
FROM (
    SELECT tk.MaTK, tk.MaHV, ISNULL(SUM(ct.TongChiTieu), 0) AS ChiTieu12T
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct
           ON ct.MaHV = tk.MaHV
          AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
               OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))
    WHERE @MaHV IS NULL OR tk.MaHV = @MaHV
    GROUP BY tk.MaTK, tk.MaHV
) x
ORDER BY x.MaTK
OPTION (RECOMPILE);
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
PRINT N'END_MEASURE KB3_lon_B_TOAN_BO_run03';
GO
PRINT N'BEGIN_MEASURE KB3_lon_B_TOAN_BO_run04';
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
-- KB3 / Quyên. Bản B (tối ưu): đọc chi tiêu 12 tháng từ CHI_TIEU_THANG_HOI_VIEN (tối đa 12 dòng/hội viên).
-- Phương án B là thiết kế lại mô hình dữ liệu (mục 5.3.1c): bảng chi tiêu tháng được cộng dồn
-- trong transaction thanh toán (sp_GhiLoyaltyHoaDon), job 00:00 chỉ đọc bảng này.
-- B không thêm index/DDL riêng nên không có script áp dụng/gỡ; A và B chạy trên cùng CSDL.
-- Chỉ đọc. Logic cửa sổ và đối chiếu ngưỡng giống mục C–D của sp_XetHangLoyalty.
-- 05/12/2026: điều kiện tháng viết thẳng trên Nam/Thang (trước đây DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN ...)
-- để lọc ngay lúc quét; lượt đo 29/11 dùng điều kiện cũ (xem minh-chung/KB3/lan-dau-*).
SET NOCOUNT ON;

DECLARE @NgayChayUTC DATETIME2(0) = '2026-10-31T17:00:00';  -- mốc xét hạng, giờ UTC. Seed nhỏ: '2026-11-19T17:00:00' (00:00 VN 20/11/2026); bộ lớn: '2026-10-31T17:00:00' (00:00 VN 01/11/2026)
DECLARE @MaHV        INT          = NULL;  -- NULL: toàn bộ tài khoản (như job CN21); có mã: một hội viên (CN12)

IF @NgayChayUTC IS NULL
    THROW 59981, N'Điền @NgayChayUTC trước khi chạy (xem chú thích).', 1;

-- Cửa sổ giống sp_XetHangLoyalty: tháng chứa ngày chạy (UTC+7) và 11 tháng trước.
DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
-- Tách năm/tháng hai đầu cửa sổ, cùng kiểu cột Nam/Thang, để lọc thẳng trên cột (không bọc hàm).
DECLARE @NamDau  SMALLINT = YEAR(@ThangDau),  @ThangDauSo  TINYINT = MONTH(@ThangDau);
DECLARE @NamCuoi SMALLINT = YEAR(@ThangCuoi), @ThangCuoiSo TINYINT = MONTH(@ThangCuoi);

-- Ngưỡng đọc MỘT lần từ HANG_HOI_VIEN (giống mục D của sp_XetHangLoyalty), không nối khoảng cho từng tài khoản.
DECLARE @Hang1 INT, @Hang2 INT, @Hang3 INT, @Nguong2 DECIMAL(18,0), @Nguong3 DECIMAL(18,0),
        @Ten1 NVARCHAR(50), @Ten2 NVARCHAR(50), @Ten3 NVARCHAR(50);
WITH h AS (SELECT MaHang, TenHang, ChiTieuTu, ROW_NUMBER() OVER (ORDER BY ChiTieuTu) AS Bac FROM dbo.HANG_HOI_VIEN)
SELECT @Hang1 = MAX(IIF(Bac = 1, MaHang, NULL)), @Ten1 = MAX(IIF(Bac = 1, TenHang, NULL)),
       @Hang2 = MAX(IIF(Bac = 2, MaHang, NULL)), @Ten2 = MAX(IIF(Bac = 2, TenHang, NULL)), @Nguong2 = MAX(IIF(Bac = 2, ChiTieuTu, NULL)),
       @Hang3 = MAX(IIF(Bac = 3, MaHang, NULL)), @Ten3 = MAX(IIF(Bac = 3, TenHang, NULL)), @Nguong3 = MAX(IIF(Bac = 3, ChiTieuTu, NULL))
FROM h;

SELECT x.MaTK, x.MaHV, x.ChiTieu12T,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Hang3 WHEN x.ChiTieu12T >= @Nguong2 THEN @Hang2 ELSE @Hang1 END AS MaHangTinh,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Ten3  WHEN x.ChiTieu12T >= @Nguong2 THEN @Ten2  ELSE @Ten1  END AS HangTinh
FROM (
    SELECT tk.MaTK, tk.MaHV, ISNULL(SUM(ct.TongChiTieu), 0) AS ChiTieu12T
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct
           ON ct.MaHV = tk.MaHV
          AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
               OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))
    WHERE @MaHV IS NULL OR tk.MaHV = @MaHV
    GROUP BY tk.MaTK, tk.MaHV
) x
ORDER BY x.MaTK
OPTION (RECOMPILE);
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
PRINT N'END_MEASURE KB3_lon_B_TOAN_BO_run04';
GO
PRINT N'BEGIN_MEASURE KB3_lon_B_TOAN_BO_run05';
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
-- KB3 / Quyên. Bản B (tối ưu): đọc chi tiêu 12 tháng từ CHI_TIEU_THANG_HOI_VIEN (tối đa 12 dòng/hội viên).
-- Phương án B là thiết kế lại mô hình dữ liệu (mục 5.3.1c): bảng chi tiêu tháng được cộng dồn
-- trong transaction thanh toán (sp_GhiLoyaltyHoaDon), job 00:00 chỉ đọc bảng này.
-- B không thêm index/DDL riêng nên không có script áp dụng/gỡ; A và B chạy trên cùng CSDL.
-- Chỉ đọc. Logic cửa sổ và đối chiếu ngưỡng giống mục C–D của sp_XetHangLoyalty.
-- 05/12/2026: điều kiện tháng viết thẳng trên Nam/Thang (trước đây DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN ...)
-- để lọc ngay lúc quét; lượt đo 29/11 dùng điều kiện cũ (xem minh-chung/KB3/lan-dau-*).
SET NOCOUNT ON;

DECLARE @NgayChayUTC DATETIME2(0) = '2026-10-31T17:00:00';  -- mốc xét hạng, giờ UTC. Seed nhỏ: '2026-11-19T17:00:00' (00:00 VN 20/11/2026); bộ lớn: '2026-10-31T17:00:00' (00:00 VN 01/11/2026)
DECLARE @MaHV        INT          = NULL;  -- NULL: toàn bộ tài khoản (như job CN21); có mã: một hội viên (CN12)

IF @NgayChayUTC IS NULL
    THROW 59981, N'Điền @NgayChayUTC trước khi chạy (xem chú thích).', 1;

-- Cửa sổ giống sp_XetHangLoyalty: tháng chứa ngày chạy (UTC+7) và 11 tháng trước.
DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
-- Tách năm/tháng hai đầu cửa sổ, cùng kiểu cột Nam/Thang, để lọc thẳng trên cột (không bọc hàm).
DECLARE @NamDau  SMALLINT = YEAR(@ThangDau),  @ThangDauSo  TINYINT = MONTH(@ThangDau);
DECLARE @NamCuoi SMALLINT = YEAR(@ThangCuoi), @ThangCuoiSo TINYINT = MONTH(@ThangCuoi);

-- Ngưỡng đọc MỘT lần từ HANG_HOI_VIEN (giống mục D của sp_XetHangLoyalty), không nối khoảng cho từng tài khoản.
DECLARE @Hang1 INT, @Hang2 INT, @Hang3 INT, @Nguong2 DECIMAL(18,0), @Nguong3 DECIMAL(18,0),
        @Ten1 NVARCHAR(50), @Ten2 NVARCHAR(50), @Ten3 NVARCHAR(50);
WITH h AS (SELECT MaHang, TenHang, ChiTieuTu, ROW_NUMBER() OVER (ORDER BY ChiTieuTu) AS Bac FROM dbo.HANG_HOI_VIEN)
SELECT @Hang1 = MAX(IIF(Bac = 1, MaHang, NULL)), @Ten1 = MAX(IIF(Bac = 1, TenHang, NULL)),
       @Hang2 = MAX(IIF(Bac = 2, MaHang, NULL)), @Ten2 = MAX(IIF(Bac = 2, TenHang, NULL)), @Nguong2 = MAX(IIF(Bac = 2, ChiTieuTu, NULL)),
       @Hang3 = MAX(IIF(Bac = 3, MaHang, NULL)), @Ten3 = MAX(IIF(Bac = 3, TenHang, NULL)), @Nguong3 = MAX(IIF(Bac = 3, ChiTieuTu, NULL))
FROM h;

SELECT x.MaTK, x.MaHV, x.ChiTieu12T,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Hang3 WHEN x.ChiTieu12T >= @Nguong2 THEN @Hang2 ELSE @Hang1 END AS MaHangTinh,
       CASE WHEN x.ChiTieu12T >= @Nguong3 THEN @Ten3  WHEN x.ChiTieu12T >= @Nguong2 THEN @Ten2  ELSE @Ten1  END AS HangTinh
FROM (
    SELECT tk.MaTK, tk.MaHV, ISNULL(SUM(ct.TongChiTieu), 0) AS ChiTieu12T
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct
           ON ct.MaHV = tk.MaHV
          AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
               OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))
    WHERE @MaHV IS NULL OR tk.MaHV = @MaHV
    GROUP BY tk.MaTK, tk.MaHV
) x
ORDER BY x.MaTK
OPTION (RECOMPILE);
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
PRINT N'END_MEASURE KB3_lon_B_TOAN_BO_run05';
GO
