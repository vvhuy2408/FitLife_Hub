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
              AND DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN @ThangDau AND @ThangCuoi
        GROUP BY tk.MaTK, tk.MaHang;

        -- ===== D. Đối chiếu ngưỡng: ChiTieuTu <= chi tiêu < ChiTieuDen =====
        UPDATE x
        SET MaHangMoi = h.MaHang
        FROM #Xet x
        JOIN dbo.HANG_HOI_VIEN h
          ON x.ChiTieu12T >= h.ChiTieuTu
         AND (h.ChiTieuDen IS NULL OR x.ChiTieu12T < h.ChiTieuDen);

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

        SELECT @SoTaiKhoanXet = COUNT(*),
               @SoLenHang     = ISNULL(SUM(IIF(hm.ChiTieuTu > hc.ChiTieuTu, 1, 0)), 0),
               @SoXuongHang   = ISNULL(SUM(IIF(hm.ChiTieuTu < hc.ChiTieuTu, 1, 0)), 0)
        FROM #Xet x
        JOIN dbo.HANG_HOI_VIEN hc ON hc.MaHang = x.MaHangCu
        JOIN dbo.HANG_HOI_VIEN hm ON hm.MaHang = x.MaHangMoi;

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
