-- KB3 / Quyên. Bản B (tối ưu): đọc chi tiêu 12 tháng từ CHI_TIEU_THANG_HOI_VIEN (tối đa 12 dòng/hội viên).
-- Phương án B là thiết kế lại mô hình dữ liệu (mục 5.3.1c): bảng chi tiêu tháng được cộng dồn
-- trong transaction thanh toán (sp_GhiLoyaltyHoaDon), job 00:00 chỉ đọc bảng này.
-- B không thêm index/DDL riêng nên không có script áp dụng/gỡ; A và B chạy trên cùng CSDL.
-- Chỉ đọc. Logic cửa sổ và đối chiếu ngưỡng giống mục C–D của sp_XetHangLoyalty.
SET NOCOUNT ON;

DECLARE @NgayChayUTC DATETIME2(0) = '2026-10-31T17:00:00';  -- mốc xét hạng, giờ UTC. Seed nhỏ: '2026-11-19T17:00:00' (00:00 VN 20/11/2026); bộ lớn: '2026-10-31T17:00:00' (00:00 VN 01/11/2026)
DECLARE @MaHV        INT          = 2720;  -- NULL: toàn bộ tài khoản (như job CN21); có mã: một hội viên (CN12)

IF @NgayChayUTC IS NULL
    THROW 59981, N'Điền @NgayChayUTC trước khi chạy (xem chú thích).', 1;

-- Cửa sổ giống sp_XetHangLoyalty: tháng chứa ngày chạy (UTC+7) và 11 tháng trước.
DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);

SELECT x.MaTK, x.MaHV, x.ChiTieu12T, h.MaHang AS MaHangTinh, h.TenHang AS HangTinh
FROM (
    SELECT tk.MaTK, tk.MaHV, ISNULL(SUM(ct.TongChiTieu), 0) AS ChiTieu12T
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct
           ON ct.MaHV = tk.MaHV
          AND DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN @ThangDau AND @ThangCuoi
    WHERE @MaHV IS NULL OR tk.MaHV = @MaHV
    GROUP BY tk.MaTK, tk.MaHV
) x
JOIN dbo.HANG_HOI_VIEN h
  ON x.ChiTieu12T >= h.ChiTieuTu
 AND (h.ChiTieuDen IS NULL OR x.ChiTieu12T < h.ChiTieuDen)
ORDER BY x.MaTK
OPTION (RECOMPILE);
