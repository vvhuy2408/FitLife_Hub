-- Task 5 / Huy, phần 2. Chạy sau phần 1 và hóa đơn gói của Quyên.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @CsdlThu SYSNAME = NULL; -- Điền đúng tên CSDL thử đang chọn.
-- Cổng QR làn vào 01 theo data-chi-nhanh.sql của Mỹ (sql/my-task5-v1, 84c0dba).
DECLARE @MaCongA INT = 1; -- Bến Nghé.
DECLARE @MaCongB INT = 11; -- Thảo Điền.
DECLARE @MocThuUTC DATETIME2(0) = '2026-11-01T03:00:00';

IF @CsdlThu IS NULL OR @CsdlThu <> DB_NAME()
    OR DB_ID() <= 4 OR @@TRANCOUNT <> 0
    THROW 52510, N'Chọn và xác nhận tên CSDL thử. Chạy ngoài transaction khác.', 1;
IF @MaCongA IS NULL OR @MaCongB IS NULL
    THROW 52511, N'Điền mã thiết bị cổng của A và B từ Mỹ.', 1;

DECLARE @Ca TABLE (
    MaCaThu VARCHAR(25) PRIMARY KEY,
    SDT VARCHAR(15) NOT NULL UNIQUE,
    LoaiGoi NVARCHAR(20) NOT NULL,
    NgayMuaVN DATE NOT NULL,
    NgayBatDau DATE NOT NULL,
    TrangThaiGoi NVARCHAR(20) NOT NULL,
    TrangThaiThe NVARCHAR(20) NOT NULL
);
INSERT @Ca VALUES
    ('TRON_HOP_LE',      '0990000501', N'TronGoi', '20260801', '20260801', N'DangHoatDong', N'DangHoatDong'),
    ('THE_KHOA',         '0990000502', N'TronGoi', '20260801', '20260801', N'DangHoatDong', N'Khoa'),
    ('TRON_HET_HAN',     '0990000503', N'TronGoi', '20260715', '20260715', N'HetHan',       N'DangHoatDong'),
    ('TRON_CHUA_BAT_DAU','0990000504', N'TronGoi', '20261031', '20261102', N'DangHoatDong', N'DangHoatDong'),
    ('PT_A',             '0990000505', N'GoiPT',   '20261001', '20261001', N'DangHoatDong', N'DangHoatDong'),
    ('PT_B',             '0990000506', N'GoiPT',   '20261001', '20261001', N'DangHoatDong', N'DangHoatDong'),
    ('PT_HET_BUOI',      '0990000507', N'GoiPT',   '20260801', '20260801', N'DangHoatDong', N'DangHoatDong');

DECLARE @LienKet TABLE (
    MaCaThu VARCHAR(25) NOT NULL,
    MaHV INT NOT NULL,
    MaGoi INT NOT NULL,
    MaHD INT NOT NULL,
    NgayLapUTC DATETIME2(0) NOT NULL,
    ThoiHanThang INT NULL,
    SoBuoiPT INT NULL
);
DECLARE @DangKy TABLE (MaDK INT PRIMARY KEY, MaHV INT NOT NULL);

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @MaCNA INT, @MaCNB INT;
    SELECT @MaCNA = MaCN FROM dbo.THIET_BI
    WHERE MaThietBi = @MaCongA AND Loai = N'ThietBiCong' AND TrangThai = N'DangHoatDong';
    SELECT @MaCNB = MaCN FROM dbo.THIET_BI
    WHERE MaThietBi = @MaCongB AND Loai = N'ThietBiCong' AND TrangThai = N'DangHoatDong';

    IF @MaCNA IS NULL OR @MaCNB IS NULL OR @MaCNA = @MaCNB
        THROW 52512, N'Cần hai cổng hoạt động tại hai chi nhánh khác nhau.', 1;
    IF EXISTS (
        SELECT 1 FROM @Ca c
        LEFT JOIN dbo.HOI_VIEN h ON h.SDT = c.SDT AND h.MaCN = @MaCNA
        WHERE h.MaHV IS NULL
    )
        THROW 52513, N'Chưa đủ hội viên phần 1 hoặc mã cổng A sai chi nhánh.', 1;

    INSERT @LienKet
    SELECT c.MaCaThu, h.MaHV, g.MaGoi, hd.MaHD, hd.NgayLap, g.ThoiHanThang, g.SoBuoiPT
    FROM @Ca c
    JOIN dbo.HOI_VIEN h ON h.SDT = c.SDT
    JOIN dbo.GOI_DICH_VU g ON g.LoaiGoi = c.LoaiGoi
        AND ((c.LoaiGoi = N'TronGoi' AND g.TenGoi = N'T5-HUY Trọn gói 3 tháng' AND g.ThoiHanThang = 3)
          OR (c.LoaiGoi = N'GoiPT' AND g.TenGoi = N'T5-HUY PT 12 buổi' AND g.SoBuoiPT = 12))
    JOIN dbo.HOA_DON hd ON hd.MaHV = h.MaHV AND hd.MaCN = @MaCNA
        AND hd.NgayLap >= h.NgayDangKy
        AND hd.NgayLap >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), c.NgayMuaVN))
        AND hd.NgayLap < DATEADD(HOUR, 17, CONVERT(DATETIME2(0), c.NgayMuaVN))
    JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = hd.MaHD AND ct.MaGoi = g.MaGoi
        AND ct.SoLuong = 1 AND ct.DonGia = hd.TongTien
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.CHI_TIET_HOA_DON dongKhac
        WHERE dongKhac.MaHD = hd.MaHD AND dongKhac.MaCTHD <> ct.MaCTHD
    );

    IF EXISTS (
        SELECT 1 FROM @Ca c LEFT JOIN @LienKet k ON k.MaCaThu = c.MaCaThu
        GROUP BY c.MaCaThu HAVING COUNT(k.MaHD) <> 1
    )
        THROW 52514, N'Mỗi ca cần đúng một hóa đơn một dòng gói hợp lệ của Quyên theo manifest.', 1;

    IF EXISTS (
        SELECT 1 FROM @LienKet k
        JOIN dbo.DANG_KY_GOI dk WITH (UPDLOCK, HOLDLOCK) ON dk.MaHV = k.MaHV OR dk.MaHD = k.MaHD
    ) OR EXISTS (
        SELECT 1 FROM @LienKet k
        JOIN dbo.THE_HOI_VIEN t WITH (UPDLOCK, HOLDLOCK) ON t.MaHV = k.MaHV
            OR t.MaQR = CONCAT('T5-HUY-', k.MaCaThu)
    )
        THROW 52515, N'Hội viên T5-HUY đã có đăng ký/thẻ hoặc mã QR bị trùng.', 1;

    INSERT dbo.DANG_KY_GOI (MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau,
        NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
    OUTPUT inserted.MaDK, inserted.MaHV INTO @DangKy
    SELECT k.MaHV, k.MaGoi, k.MaHD, CASE WHEN c.LoaiGoi = N'GoiPT' THEN @MaCNA END,
        k.NgayLapUTC, c.NgayBatDau, DATEADD(MONTH, k.ThoiHanThang, c.NgayBatDau),
        k.SoBuoiPT, k.SoBuoiPT, c.TrangThaiGoi
    FROM @Ca c JOIN @LienKet k ON k.MaCaThu = c.MaCaThu;

    INSERT dbo.THE_HOI_VIEN (MaHV, MaQR, NgayKichHoat, TrangThai)
    SELECT k.MaHV, CONCAT('T5-HUY-', c.MaCaThu), k.NgayLapUTC, c.TrangThaiThe
    FROM @Ca c JOIN @LienKet k ON k.MaCaThu = c.MaCaThu;

    -- Lượt vào lúc 10:00 Việt Nam; chỉ nạp lịch sử của hai hội viên có quyền lúc quét.
    INSERT dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
    SELECT k.MaHV, v.MaCN, v.MaCong,
        DATEADD(HOUR, 3, CONVERT(DATETIME2(0), v.NgayVN))
    FROM (VALUES
        ('TRON_HOP_LE', @MaCNA, @MaCongA, '20260802'),
        ('TRON_HOP_LE', @MaCNB, @MaCongB, '20260915'),
        ('TRON_HOP_LE', @MaCNA, @MaCongA, '20261024'),
        ('TRON_HOP_LE', @MaCNB, @MaCongB, '20261025'),
        ('TRON_HOP_LE', @MaCNA, @MaCongA, '20261028'),
        ('TRON_HOP_LE', @MaCNB, @MaCongB, '20261031'),
        ('TRON_HOP_LE', @MaCNA, @MaCongA, '20261101'),
        ('PT_A',        @MaCNA, @MaCongA, '20261030')
    ) v(MaCaThu, MaCN, MaCong, NgayVN)
    JOIN @LienKet k ON k.MaCaThu = v.MaCaThu;

    COMMIT TRANSACTION;

    SELECT c.MaCaThu, k.MaHV, k.MaGoi, k.MaHD, dk.MaDK, t.MaThe, t.MaQR,
        t.TrangThai AS TrangThaiThe, dk.MaCN AS MaCNQuyenPT, dk.NgayBatDau, dk.NgayHetHan,
        dk.SoBuoiTong, dk.SoBuoiConLai, dk.TrangThai AS TrangThaiGoi, @MocThuUTC AS MocThuUTC
    FROM @Ca c
    JOIN @LienKet k ON k.MaCaThu = c.MaCaThu
    JOIN @DangKy d ON d.MaHV = k.MaHV
    JOIN dbo.DANG_KY_GOI dk ON dk.MaDK = d.MaDK
    JOIN dbo.THE_HOI_VIEN t ON t.MaQR = CONCAT('T5-HUY-', c.MaCaThu)
    ORDER BY c.SDT;
    SELECT @MaCNA AS MaCNA, @MaCongA AS MaCongA, @MaCNB AS MaCNB, @MaCongB AS MaCongB;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
