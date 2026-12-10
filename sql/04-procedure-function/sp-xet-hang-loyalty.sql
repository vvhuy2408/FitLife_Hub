-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Task 7 / Quyên. Xét hạng Loyalty theo chi tiêu 12 tháng (CN21, BR-LOY04, BR-LOY05).
-- Cài sau Final.sql. Job SQL Server Agent gọi thủ tục này lúc 00:00 giờ Việt Nam;
-- cũng gọi trực tiếp được để kiểm thử hoặc chạy bù.
-- Mã lỗi: 593xx.

-- Cửa sổ xét: tháng chứa ngày chạy (UTC+7) và 11 tháng trước, đọc từ CHI_TIEU_THANG_HOI_VIEN.
-- Tài khoản không có dòng chi tiêu trong cửa sổ có chi tiêu 0 (Silver).
-- Chỉ ghi LICH_SU_THAY_DOI_HANG khi hạng đổi. Chạy lại cùng đêm không đổi gì thêm.
CREATE OR ALTER PROCEDURE dbo.sp_XetHangLoyalty
    @NgayChayUTC   DATETIME2(0) = NULL,     -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/chạy bù
    @SoTaiKhoanXet INT          = NULL OUTPUT,
    @SoLenHang     INT          = NULL OUTPUT,
    @SoXuongHang   INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT @SoTaiKhoanXet = 0, @SoLenHang = 0, @SoXuongHang = 0;

    IF @NgayChayUTC IS NULL
        SET @NgayChayUTC = SYSUTCDATETIME();

    DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
    DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
    DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
    -- Tách năm/tháng hai đầu cửa sổ, cùng kiểu cột Nam/Thang, để lọc thẳng trên cột (không bọc hàm).
    DECLARE @NamDau  SMALLINT = YEAR(@ThangDau),  @ThangDauSo  TINYINT = MONTH(@ThangDau);
    DECLARE @NamCuoi SMALLINT = YEAR(@ThangCuoi), @ThangCuoiSo TINYINT = MONTH(@ThangCuoi);

    CREATE TABLE #Xet
    (
        MaTK       INT           NOT NULL PRIMARY KEY,
        MaHangCu   INT           NOT NULL,
        ChiTieu12T DECIMAL(18,0) NOT NULL,
        MaHangMoi  INT           NULL
    );

    BEGIN TRY
        BEGIN TRANSACTION;

        -- ===== A. Chỉ một lượt xét hạng chạy tại một thời điểm =====
        DECLARE @KhoaJob INT;
        EXEC @KhoaJob = sys.sp_getapplock
            @Resource = N'FitLife_XetHangLoyalty', @LockMode = N'Exclusive',
            @LockOwner = N'Transaction', @LockTimeout = 0;
        IF @KhoaJob < 0
            THROW 59302, N'Đang có lượt xét hạng khác chạy. Thử lại sau.', 1;

        -- ===== B. Bảng ngưỡng phải phủ liền từ 0, không hở, không chồng (BR-LOY04) =====
        -- HOLDLOCK giữ ngưỡng không đổi cho đến khi xét xong.
        IF NOT EXISTS (SELECT 1 FROM dbo.HANG_HOI_VIEN WITH (HOLDLOCK) WHERE ChiTieuTu = 0)
           OR (SELECT COUNT(*) FROM dbo.HANG_HOI_VIEN WITH (HOLDLOCK) WHERE ChiTieuDen IS NULL) <> 1
           OR EXISTS (
                SELECT 1 FROM dbo.HANG_HOI_VIEN h WITH (HOLDLOCK)
                WHERE h.ChiTieuDen IS NOT NULL
                  AND NOT EXISTS (SELECT 1 FROM dbo.HANG_HOI_VIEN n WITH (HOLDLOCK) WHERE n.ChiTieuTu = h.ChiTieuDen))
           OR EXISTS (
                SELECT 1
                FROM dbo.HANG_HOI_VIEN a WITH (HOLDLOCK)
                JOIN dbo.HANG_HOI_VIEN b WITH (HOLDLOCK) ON b.MaHang <> a.MaHang
                WHERE a.ChiTieuTu < ISNULL(b.ChiTieuDen, 999999999999999999)
                  AND b.ChiTieuTu < ISNULL(a.ChiTieuDen, 999999999999999999))
            THROW 59301, N'Bảng ngưỡng hạng phải bắt đầu từ 0, liền nhau, không chồng lấn và có đúng một hạng không giới hạn trên (BR-LOY04).', 1;

        -- ===== C. Chi tiêu 12 tháng của từng tài khoản =====
        INSERT #Xet (MaTK, MaHangCu, ChiTieu12T)
        SELECT tk.MaTK, tk.MaHang, ISNULL(SUM(ct.TongChiTieu), 0)
        FROM dbo.TAI_KHOAN_LOYALTY tk
        LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct
               ON ct.MaHV = tk.MaHV
              -- Cửa sổ đúng 12 tháng liên tiếp nên nằm trong tối đa 2 năm.
              -- Khi @NamDau = @NamCuoi thì @ThangDauSo = 1, @ThangCuoiSo = 12 nên vẫn lấy đủ cả năm.
              AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
                   OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))
        GROUP BY tk.MaTK, tk.MaHang;

        -- ===== D. Đối chiếu ngưỡng: ChiTieuTu <= chi tiêu < ChiTieuDen =====
        -- Đọc bảng ngưỡng MỘT lần ra biến (thứ tự theo ChiTieuTu), rồi xếp hạng bằng CASE.
        -- Trước đây nối khoảng với HANG_HOI_VIEN làm SQL Server seek bảng ngưỡng một lần cho
        -- mỗi tài khoản (80.000 tài khoản ~ 336.000 logical reads, đo Task 9 ngày 29/11/2026).
        -- Ngưỡng vẫn lấy từ bảng, không gõ cứng số tiền; mục B đã bảo đảm ngưỡng liền từ 0.
        DECLARE @Hang1 INT, @Hang2 INT, @Hang3 INT,
                @Nguong2 DECIMAL(18,0), @Nguong3 DECIMAL(18,0);
        WITH h AS (
            SELECT MaHang, ChiTieuTu, ROW_NUMBER() OVER (ORDER BY ChiTieuTu) AS Bac
            FROM dbo.HANG_HOI_VIEN
        )
        SELECT @Hang1   = MAX(IIF(Bac = 1, MaHang, NULL)),
               @Hang2   = MAX(IIF(Bac = 2, MaHang, NULL)),
               @Nguong2 = MAX(IIF(Bac = 2, ChiTieuTu, NULL)),
               @Hang3   = MAX(IIF(Bac = 3, MaHang, NULL)),
               @Nguong3 = MAX(IIF(Bac = 3, ChiTieuTu, NULL))
        FROM h;

        UPDATE #Xet
        SET MaHangMoi = CASE WHEN ChiTieu12T >= @Nguong3 THEN @Hang3
                             WHEN ChiTieu12T >= @Nguong2 THEN @Hang2
                             ELSE @Hang1 END;

        IF EXISTS (SELECT 1 FROM #Xet WHERE MaHangMoi IS NULL)
            THROW 59303, N'Có tài khoản không xác định được hạng mới.', 1;

        -- ===== E. Ghi lịch sử và cập nhật hạng, chỉ khi hạng đổi (BR-LOY05) =====
        INSERT dbo.LICH_SU_THAY_DOI_HANG (MaTK, MaHangCu, MaHangMoi, NgayDoiHang)
        SELECT tk.MaTK, tk.MaHang, x.MaHangMoi, @NgayChayUTC
        FROM #Xet x
        JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = x.MaTK
        WHERE tk.MaHang <> x.MaHangMoi;

        UPDATE tk
        SET MaHang = x.MaHangMoi
        FROM dbo.TAI_KHOAN_LOYALTY tk
        JOIN #Xet x ON x.MaTK = tk.MaTK
        WHERE tk.MaHang <> x.MaHangMoi;

        -- Đếm lên/xuống theo bậc hạng (1 < 2 < 3), không nối lại HANG_HOI_VIEN cho từng tài khoản.
        SELECT @SoTaiKhoanXet = COUNT(*),
               @SoLenHang     = ISNULL(SUM(IIF(b.Moi > b.Cu, 1, 0)), 0),
               @SoXuongHang   = ISNULL(SUM(IIF(b.Moi < b.Cu, 1, 0)), 0)
        FROM #Xet x
        CROSS APPLY (SELECT CASE x.MaHangCu  WHEN @Hang1 THEN 1 WHEN @Hang2 THEN 2 WHEN @Hang3 THEN 3 END AS Cu,
                            CASE x.MaHangMoi WHEN @Hang1 THEN 1 WHEN @Hang2 THEN 2 WHEN @Hang3 THEN 3 END AS Moi) b;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SELECT @SoTaiKhoanXet = 0, @SoLenHang = 0, @SoXuongHang = 0;
        THROW;
    END CATCH;
END;
GO
