-- Task 9 / Quyên (tích hợp). Chuẩn bị nguồn cho bộ sinh PT của Vỹ ở chế độ Ghep.
-- Chạy SAU bước 2 của Huy (đã có DANG_KY_GOI gói PT từ hóa đơn thật). Không ghi lịch/buổi PT.
-- 1. Bảo đảm danh mục CA_DAY có 15 ca 60 phút trong 06:00–21:00 (cùng khung với fixture của Vỹ).
-- 2. Trả tập ánh xạ ThuTuHV,ThuTuDK,MaDK,MaHLV,MaCa: mỗi hội viên một đăng ký PT 36 buổi, một cặp PT/ca riêng;
--    PT đúng chức vụ, đang làm việc, có đúng một kỳ công tác phủ [@TuNgayPT, @DenNgayPT] tại chi nhánh của đăng ký.
-- Runner lưu kết quả thành CSV UTF-8 rồi gọi scripts/tao-task9-pt.ps1 -CheDo Ghep.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @CsdlThu SYSNAME = NULL;
DECLARE @TuNgayPT DATE = NULL;     -- ngày tập đầu tiên, bộ lớn: '20260502'
DECLARE @DenNgayPT DATE = NULL;    -- ngày muộn nhất có thể có lịch (gồm lịch chờ), bộ lớn: '20261130'
IF @CsdlThu IS NULL OR @CsdlThu <> DB_NAME() OR DB_ID() <= 4 OR @@TRANCOUNT <> 0
    THROW 59795, N'Xác nhận đúng CSDL thử, chạy ngoài transaction.', 1;
IF @TuNgayPT IS NULL OR @DenNgayPT IS NULL OR @TuNgayPT > @DenNgayPT
    THROW 59796, N'Thiếu khoảng ngày PT.', 1;
IF OBJECT_ID('task9_huy.DangKy') IS NULL OR NOT EXISTS (SELECT 1 FROM task9_huy.DangKy)
    THROW 59797, N'Chưa có đăng ký từ bước 2 của Huy.', 1;
IF EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT)
    THROW 59798, N'Đã có lịch PT. Ánh xạ chỉ chuẩn bị cho lượt ghép đầu tiên.', 1;

IF (SELECT COUNT(*) FROM dbo.CA_DAY) = 0
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT dbo.CA_DAY (TenCa, GioBatDau, GioKetThuc)
        SELECT CONCAT(N'Ca ', RIGHT(CONCAT('0', h.Gio), 2), N':00'),
               CONVERT(TIME(0), DATEADD(HOUR, h.Gio, CONVERT(DATETIME2(0), '20000101'))),
               CONVERT(TIME(0), DATEADD(HOUR, h.Gio + 1, CONVERT(DATETIME2(0), '20000101')))
        FROM (SELECT TOP (15) N + 5 AS Gio FROM task9_quyen.So ORDER BY N) h   -- 06:00..20:00
        ORDER BY h.Gio;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH;
END;

-- Ưu tiên ca cao điểm 17:00–20:00 cho các cặp đầu tiên, sau đó các ca còn lại theo giờ.
SELECT ROW_NUMBER() OVER (ORDER BY CASE WHEN GioBatDau >= '17:00' THEN 0 ELSE 1 END, GioBatDau, MaCa) AS STTCa, MaCa
INTO #Ca FROM dbo.CA_DAY;

-- PT hợp lệ suốt khoảng, theo chi nhánh.
SELECT ls.MaCN, h.MaHLV, ROW_NUMBER() OVER (PARTITION BY ls.MaCN ORDER BY h.MaHLV) - 1 AS ThuTuPT
INTO #PT
FROM dbo.HUAN_LUYEN_VIEN h
JOIN dbo.NHAN_SU ns ON ns.MaNV = h.MaHLV
JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = h.MaHLV AND ls.NgayBatDau <= @TuNgayPT
     AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= @DenNgayPT)
WHERE h.TrangThai = N'DangLamViec' AND cv.TenCV = N'PT'
  AND NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN k WHERE k.MaNV = h.MaHLV AND k.MaDieuChuyen <> ls.MaDieuChuyen
                  AND k.NgayBatDau <= @DenNgayPT AND (k.NgayKetThuc IS NULL OR k.NgayKetThuc >= @TuNgayPT));
SELECT MaCN, COUNT(*) AS SoPT INTO #SoPT FROM #PT GROUP BY MaCN;

-- Đăng ký PT nguồn: nguyên số buổi, đang hoạt động, bắt đầu trước ngày tập đầu tiên.
SELECT ROW_NUMBER() OVER (ORDER BY y.STT) AS ThuTuHV, d.MaDK, d.MaCN,
       ROW_NUMBER() OVER (PARTITION BY d.MaCN ORDER BY y.STT) - 1 AS ThuTuTrongCN
INTO #Nguon
FROM task9_huy.DangKy m
JOIN task9_huy.YeuCauHoaDon y ON y.STT = m.STT
JOIN dbo.DANG_KY_GOI d ON d.MaDK = m.MaDK
JOIN dbo.GOI_DICH_VU g ON g.MaGoi = d.MaGoi
WHERE g.LoaiGoi = N'GoiPT' AND d.TrangThai = N'DangHoatDong' AND d.SoBuoiConLai = d.SoBuoiTong
  AND d.NgayBatDau < @TuNgayPT;

IF NOT EXISTS (SELECT 1 FROM #Nguon)
    THROW 59799, N'Không có đăng ký PT nguồn hợp lệ.', 1;
IF EXISTS (SELECT 1 FROM #Nguon n LEFT JOIN #SoPT p ON p.MaCN = n.MaCN
           WHERE p.SoPT IS NULL OR n.ThuTuTrongCN / p.SoPT >= (SELECT COUNT(*) FROM #Ca))
    THROW 59800, N'Không đủ cặp PT/ca riêng cho số hội viên PT tại một chi nhánh.', 1;

SELECT n.ThuTuHV, 1 AS ThuTuDK, n.MaDK, pt.MaHLV, c.MaCa
FROM #Nguon n
JOIN #SoPT sp ON sp.MaCN = n.MaCN
JOIN #PT pt ON pt.MaCN = n.MaCN AND pt.ThuTuPT = n.ThuTuTrongCN % sp.SoPT
JOIN #Ca c ON c.STTCa = n.ThuTuTrongCN / sp.SoPT + 1
ORDER BY n.ThuTuHV;
