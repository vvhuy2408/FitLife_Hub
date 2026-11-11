-- Task 5 / Huy, phần 1. Chạy sau dữ liệu nền của Mỹ, trước hóa đơn của Quyên.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @CsdlThu SYSNAME = NULL; -- Điền đúng tên CSDL thử đang chọn.
-- Mã mặc định từ data-chi-nhanh.sql của Mỹ (sql/my-task5-v1, 84c0dba).
DECLARE @MaCNA INT = 1; -- Bến Nghé.
DECLARE @MaNVLeTanA INT = 49; -- Lễ tân Bến Nghé.
DECLARE @NgayTaoHoSoUTC DATETIME2(0) = '2026-07-01T03:00:00';

IF @CsdlThu IS NULL OR @CsdlThu <> DB_NAME()
    OR DB_ID() <= 4 OR @@TRANCOUNT <> 0
    THROW 52500, N'Chọn và xác nhận tên CSDL thử. Chạy ngoài transaction khác.', 1;
IF @MaCNA IS NULL OR @MaNVLeTanA IS NULL
    THROW 52501, N'Điền mã chi nhánh A và mã lễ tân A từ Mỹ.', 1;

DECLARE @HoiVien TABLE (
    MaCaThu VARCHAR(25) PRIMARY KEY,
    SDT VARCHAR(15) NOT NULL UNIQUE,
    CCCD VARCHAR(20) NOT NULL UNIQUE,
    HoTen NVARCHAR(100) NOT NULL
);
INSERT @HoiVien VALUES
    ('TRON_HOP_LE',      '0990000501', '990000000501', N'T5 Huy - Trọn gói hợp lệ'),
    ('THE_KHOA',         '0990000502', '990000000502', N'T5 Huy - Thẻ khóa'),
    ('TRON_HET_HAN',     '0990000503', '990000000503', N'T5 Huy - Trọn gói hết hạn'),
    ('TRON_CHUA_BAT_DAU','0990000504', '990000000504', N'T5 Huy - Gói chưa bắt đầu'),
    ('PT_A',             '0990000505', '990000000505', N'T5 Huy - PT A ít lịch sử'),
    ('PT_B',             '0990000506', '990000000506', N'T5 Huy - PT B đặt lịch'),
    ('PT_HET_BUOI',      '0990000507', '990000000507', N'T5 Huy - PT thử hết buổi');

BEGIN TRY
    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCNA)
        OR NOT EXISTS (
            SELECT 1
            FROM dbo.LICH_SU_DIEU_CHUYEN
            WHERE MaNV = @MaNVLeTanA AND NgayBatDau <= '20260701'
                AND (NgayKetThuc IS NULL OR NgayKetThuc >= '20260701')
            HAVING COUNT(*) = 1 AND MIN(MaCN) = @MaCNA
        )
        THROW 52502, N'Lễ tân phải có đúng một giai đoạn công tác tại A ngày 01/07/2026.', 1;

    IF EXISTS (
        SELECT 1 FROM dbo.HOI_VIEN h WITH (UPDLOCK, HOLDLOCK)
        WHERE EXISTS (SELECT 1 FROM @HoiVien f WHERE h.SDT = f.SDT OR h.CCCD = f.CCCD)
    ) OR EXISTS (
        SELECT 1 FROM dbo.GOI_DICH_VU WITH (UPDLOCK, HOLDLOCK)
        WHERE TenGoi IN (N'T5-HUY Trọn gói 3 tháng', N'T5-HUY PT 12 buổi')
    )
        THROW 52503, N'Trùng định danh dữ liệu T5-HUY. Dùng CSDL thử sạch hoặc kiểm tra manifest cũ.', 1;

    INSERT dbo.HOI_VIEN (HoTen, SDT, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
    SELECT HoTen, SDT, CCCD, N'Khac', '20000101', @NgayTaoHoSoUTC, @MaCNA, @MaNVLeTanA
    FROM @HoiVien;

    INSERT dbo.GOI_DICH_VU (TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
    VALUES (N'T5-HUY Trọn gói 3 tháng', N'TronGoi', 3, NULL, 1200000),
           (N'T5-HUY PT 12 buổi', N'GoiPT', NULL, 12, 1000000);

    SELECT f.MaCaThu, h.MaHV, h.SDT, h.MaCN
    FROM @HoiVien f JOIN dbo.HOI_VIEN h ON h.SDT = f.SDT
    ORDER BY h.SDT;
    SELECT MaGoi, TenGoi, LoaiGoi, GiaTien, ThoiHanThang, SoBuoiPT
    FROM dbo.GOI_DICH_VU
    WHERE TenGoi IN (N'T5-HUY Trọn gói 3 tháng', N'T5-HUY PT 12 buổi')
    ORDER BY LoaiGoi;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
