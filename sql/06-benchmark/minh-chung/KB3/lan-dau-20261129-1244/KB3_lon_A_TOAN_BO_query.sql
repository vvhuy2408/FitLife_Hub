-- KB3 / Quyên. Bản A (nền): tính chi tiêu 12 tháng bằng cách cộng lại HOA_DON.ThanhTien.
-- Đây là cách làm khi KHÔNG có bảng CHI_TIEU_THANG_HOI_VIEN: mỗi lần xét hạng quét lại hóa đơn 12 tháng.
-- Chỉ đọc. Kết quả phải trùng bản B từng dòng (kiểm bằng scripts/kb3-ab-doi-soat.ps1).
-- Dùng được trực tiếp với sql/06-benchmark/khung-do-chung.sql sau khi điền tham số.
SET NOCOUNT ON;

DECLARE @NgayChayUTC DATETIME2(0) = '2026-10-31T17:00:00';  -- mốc xét hạng, giờ UTC. Seed nhỏ: '2026-11-19T17:00:00' (00:00 VN 20/11/2026); bộ lớn: '2026-10-31T17:00:00' (00:00 VN 01/11/2026)
DECLARE @MaHV        INT          = NULL;  -- NULL: toàn bộ tài khoản (như job CN21); có mã: một hội viên (CN12)

IF @NgayChayUTC IS NULL
    THROW 59981, N'Điền @NgayChayUTC trước khi chạy (xem chú thích).', 1;

-- Cửa sổ giống sp_XetHangLoyalty: tháng chứa ngày chạy (UTC+7) và 11 tháng trước.
DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);

-- Ranh giới cửa sổ đổi sang UTC để so trực tiếp với HOA_DON.NgayLap (sargable).
DECLARE @TuUTC  DATETIME2(0) = DATEADD(HOUR, -7, CAST(@ThangDau AS DATETIME2(0)));
DECLARE @DenUTC DATETIME2(0) = DATEADD(HOUR, -7, CAST(DATEADD(MONTH, 1, @ThangCuoi) AS DATETIME2(0)));

SELECT x.MaTK, x.MaHV, x.ChiTieu12T, h.MaHang AS MaHangTinh, h.TenHang AS HangTinh
FROM (
    SELECT tk.MaTK, tk.MaHV, ISNULL(SUM(hd.ThanhTien), 0) AS ChiTieu12T
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN dbo.HOA_DON hd
           ON hd.MaHV = tk.MaHV
          AND hd.NgayLap >= @TuUTC
          AND hd.NgayLap <  @DenUTC
    WHERE @MaHV IS NULL OR tk.MaHV = @MaHV
    GROUP BY tk.MaTK, tk.MaHV
) x
JOIN dbo.HANG_HOI_VIEN h
  ON x.ChiTieu12T >= h.ChiTieuTu
 AND (h.ChiTieuDen IS NULL OR x.ChiTieu12T < h.ChiTieuDen)
ORDER BY x.MaTK
OPTION (RECOMPILE);
