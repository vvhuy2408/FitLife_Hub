-- Task 5 / Quyên. Chạy sau task5-hoi-vien-goi.sql (Huy) và task5-hoi-vien-kb3.sql, trước task5-dang-ky-the-checkin.sql.
-- Giờ trong file là giờ Việt Nam; khi ghi DATETIME2 đổi sang UTC.
SET NOCOUNT ON;
SET XACT_ABORT ON;

-- Để NULL thì tự tìm theo dữ liệu của Mỹ.
DECLARE @MaCN_Ban          INT = NULL;
DECLARE @MaCN_Khac         INT = NULL;
DECLARE @MaNV_BanHang      INT = NULL;
DECLARE @MaNV_BanHang_Khac INT = NULL;
DECLARE @MaCN_Goi          INT = NULL;
DECLARE @MaNV_LeTan        INT = NULL;

DECLARE @TuNgayBan  DATE = '2025-12-01';   -- NV bán hàng phải công tác suốt khoảng này
DECLARE @DenNgayBan DATE = '2026-11-30';
DECLARE @DemJobCuoi DATE = '2026-11-30';   -- đêm job cuối đã chạy; đêm 01/12 để dành cho KB3-JOB

DECLARE @HoaDonGoi TABLE (
    STT          INT IDENTITY(1,1) PRIMARY KEY,
    MaHV         INT          NOT NULL,
    MaGoi        INT          NOT NULL,
    NgayLapVN    DATETIME2(0) NOT NULL,
    SoLuong      INT          NOT NULL DEFAULT 1,
    KenhBan      NVARCHAR(20) NOT NULL DEFAULT N'TaiQuay',
    PhuongThucTT NVARCHAR(20) NOT NULL DEFAULT N'TienMat'
);
-- 7 hóa đơn gói theo các ca của Huy.
INSERT INTO @HoaDonGoi (MaHV, MaGoi, NgayLapVN, KenhBan, PhuongThucTT)
SELECT hv.MaHV, gd.MaGoi, v.NgayLapVN, N'TaiQuay', N'TienMat'
FROM (VALUES
    ('0990000501', N'T5-HUY Trọn gói 3 tháng', CAST('2026-08-01T09:00:00' AS DATETIME2(0))),  -- TRON_HOP_LE
    ('0990000502', N'T5-HUY Trọn gói 3 tháng', CAST('2026-08-01T09:15:00' AS DATETIME2(0))),  -- THE_KHOA
    ('0990000503', N'T5-HUY Trọn gói 3 tháng', CAST('2026-07-15T09:00:00' AS DATETIME2(0))),  -- TRON_HET_HAN
    ('0990000504', N'T5-HUY Trọn gói 3 tháng', CAST('2026-10-31T09:00:00' AS DATETIME2(0))),  -- TRON_CHUA_BAT_DAU
    ('0990000505', N'T5-HUY PT 12 buổi',       CAST('2026-10-01T09:00:00' AS DATETIME2(0))),  -- PT_A
    ('0990000506', N'T5-HUY PT 12 buổi',       CAST('2026-10-01T09:15:00' AS DATETIME2(0))),  -- PT_B
    ('0990000507', N'T5-HUY PT 12 buổi',       CAST('2026-08-01T09:30:00' AS DATETIME2(0)))   -- PT_HET_BUOI
) v (SDT, TenGoi, NgayLapVN)
JOIN dbo.HOI_VIEN hv ON hv.SDT = v.SDT
JOIN dbo.GOI_DICH_VU gd ON gd.TenGoi = v.TenGoi;

IF (SELECT COUNT(*) FROM @HoaDonGoi) <> 7
    THROW 52099, N'Chua du 7 hoi vien/goi T5-HUY. Chay data-gen/task5-hoi-vien-goi.sql cua Huy truoc.', 1;

DECLARE @HV TABLE (Nhan VARCHAR(10) PRIMARY KEY, SDT VARCHAR(15) NOT NULL, MaHV INT NULL, MaTK INT NULL);
INSERT INTO @HV (Nhan, SDT) VALUES
    ('HV_A', '0919300001'), ('HV_B', '0919300002'), ('HV_C', '0919300003'),
    ('HV_D', '0919300004'), ('HV_E', '0919300005'), ('HV_F', '0919300006'),
    ('HV_G', '0919300007');

DECLARE @Msg NVARCHAR(4000);

IF EXISTS (SELECT 1 FROM dbo.SAN_PHAM) OR EXISTS (SELECT 1 FROM dbo.HOA_DON)
   OR EXISTS (SELECT 1 FROM dbo.HANG_HOI_VIEN) OR EXISTS (SELECT 1 FROM dbo.TAI_KHOAN_LOYALTY)
    THROW 52100, N'Bang cua Quyen da co du lieu. File nay chi nap tren CSDL moi (khong nap trung).', 1;

IF @MaCN_Ban IS NULL
    SELECT @MaCN_Ban = MIN(MaCN) FROM dbo.CHI_NHANH;
IF @MaCN_Khac IS NULL
    SELECT @MaCN_Khac = MIN(MaCN) FROM dbo.CHI_NHANH WHERE MaCN <> @MaCN_Ban;
IF @MaCN_Goi IS NULL
    SET @MaCN_Goi = @MaCN_Ban;

IF @MaCN_Ban IS NULL OR @MaCN_Khac IS NULL
    THROW 52101, N'Can it nhat 2 chi nhanh. Hay chay du lieu cua My truoc.', 1;

IF @MaNV_BanHang IS NULL
    SELECT TOP (1) @MaNV_BanHang = ns.MaNV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = ns.MaNV AND ls.MaCN = @MaCN_Ban
     AND ls.NgayBatDau <= @TuNgayBan AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= @DenNgayBan)
    WHERE cv.TenCV COLLATE Latin1_General_100_CI_AI LIKE N'%ban hang%'
    ORDER BY ns.MaNV;

IF @MaNV_BanHang_Khac IS NULL
    SELECT TOP (1) @MaNV_BanHang_Khac = ns.MaNV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = ns.MaNV AND ls.MaCN = @MaCN_Khac
     AND ls.NgayBatDau <= @TuNgayBan AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= @DenNgayBan)
    WHERE cv.TenCV COLLATE Latin1_General_100_CI_AI LIKE N'%ban hang%'
    ORDER BY ns.MaNV;

IF @MaNV_LeTan IS NULL
    SELECT TOP (1) @MaNV_LeTan = ns.MaNV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = ns.MaNV AND ls.MaCN = @MaCN_Goi
     AND ls.NgayKetThuc IS NULL
    WHERE cv.TenCV COLLATE Latin1_General_100_CI_AI LIKE N'%le tan%'
    ORDER BY ls.NgayBatDau, ns.MaNV;

IF @MaNV_BanHang IS NULL OR @MaNV_BanHang_Khac IS NULL
BEGIN
    SET @Msg = CONCAT(N'Khong tim thay nhan vien ban hang cong tac lien tuc tu ', @TuNgayBan, N' den ', @DenNgayBan,
                      N' tai CN ', @MaCN_Ban, N' va CN ', @MaCN_Khac,
                      N'. Nho My bo sung LICH_SU_DIEU_CHUYEN hoac gan @MaNV_BanHang/@MaNV_BanHang_Khac thu cong.');
    THROW 52102, @Msg, 1;
END;

IF @MaNV_LeTan IS NULL AND EXISTS (SELECT 1 FROM @HoaDonGoi WHERE KenhBan = N'TaiQuay')
    THROW 52103, N'Khong tim thay le tan tai chi nhanh lap hoa don goi. Gan @MaNV_LeTan thu cong.', 1;

UPDATE h SET MaHV = hv.MaHV
FROM @HV h JOIN dbo.HOI_VIEN hv ON hv.SDT = h.SDT;

IF EXISTS (SELECT 1 FROM @HV WHERE MaHV IS NULL)
BEGIN
    SELECT @Msg = N'Chua co hoi vien: ' + STRING_AGG(CONCAT(Nhan, N' (', SDT, N')'), N', ')
    FROM @HV WHERE MaHV IS NULL;
    SET @Msg = @Msg + N'. Chay data-gen/task5-hoi-vien-kb3.sql truoc.';
    THROW 52104, @Msg, 1;
END;

IF NOT EXISTS (SELECT 1 FROM @HoaDonGoi)
    PRINT N'CANH BAO: @HoaDonGoi dang rong - chua tao 7 hoa don goi cho Huy.';

IF EXISTS (SELECT 1 FROM @HoaDonGoi g LEFT JOIN dbo.HOI_VIEN hv ON hv.MaHV = g.MaHV
           LEFT JOIN dbo.GOI_DICH_VU gd ON gd.MaGoi = g.MaGoi
           WHERE hv.MaHV IS NULL OR gd.MaGoi IS NULL)
    THROW 52105, N'@HoaDonGoi co MaHV hoac MaGoi khong ton tai.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.DANH_MUC_SP (TenDM) VALUES
        (N'Đồ uống'), (N'Thực phẩm bổ sung'), (N'Phụ kiện tập luyện');

    DECLARE @SP TABLE (Nhan VARCHAR(10) PRIMARY KEY, TenSP NVARCHAR(150) NOT NULL, MaSP INT NULL);
    INSERT INTO @SP (Nhan, TenSP) VALUES
        ('SP_A', N'Bình nước thể thao 750ml'),
        ('SP_B', N'Whey Protein 1kg'),
        ('SP_C', N'Khăn tập thể thao'),
        ('SP_D', N'Nước suối 500ml'),
        ('SP_E', N'Máy massage cầm tay');

    INSERT INTO dbo.SAN_PHAM (TenSP, MaDM, GiaBan)
    SELECT v.TenSP, dm.MaDM, v.GiaBan
    FROM (VALUES
        (N'Bình nước thể thao 750ml', N'Phụ kiện tập luyện', CAST(150000 AS DECIMAL(18,0))),
        (N'Whey Protein 1kg',         N'Thực phẩm bổ sung',  950000),
        (N'Khăn tập thể thao',        N'Phụ kiện tập luyện',  50000),
        (N'Nước suối 500ml',          N'Đồ uống',              10000),
        (N'Máy massage cầm tay',      N'Phụ kiện tập luyện', 500000)
    ) v (TenSP, TenDM, GiaBan)
    JOIN dbo.DANH_MUC_SP dm ON dm.TenDM = v.TenDM;

    UPDATE s SET MaSP = sp.MaSP FROM @SP s JOIN dbo.SAN_PHAM sp ON sp.TenSP = s.TenSP;

    DECLARE @NgayNhapVN DATETIME2(0) = '2025-12-01T08:00:00';
    DECLARE @MaPhieuBan INT, @MaPhieuKhac INT;

    INSERT INTO dbo.PHIEU_KHO (MaCN, MaNV, LoaiPhieu, NgayLap, LyDo)
    VALUES (@MaCN_Ban, @MaNV_BanHang, N'Nhap', DATEADD(HOUR, -7, @NgayNhapVN), N'Nhập hàng đầu kỳ');
    SET @MaPhieuBan = SCOPE_IDENTITY();

    INSERT INTO dbo.PHIEU_KHO (MaCN, MaNV, LoaiPhieu, NgayLap, LyDo)
    VALUES (@MaCN_Khac, @MaNV_BanHang_Khac, N'Nhap', DATEADD(HOUR, -7, @NgayNhapVN), N'Nhập hàng đầu kỳ');
    SET @MaPhieuKhac = SCOPE_IDENTITY();

    INSERT INTO dbo.CHI_TIET_PHIEU_KHO (MaPhieu, MaSP, SoLuong)
    SELECT @MaPhieuBan, s.MaSP, v.SoLuong
    FROM (VALUES ('SP_A', 10), ('SP_B', 2), ('SP_C', 200), ('SP_E', 50)) v (Nhan, SoLuong)
    JOIN @SP s ON s.Nhan = v.Nhan;

    INSERT INTO dbo.CHI_TIET_PHIEU_KHO (MaPhieu, MaSP, SoLuong)
    SELECT @MaPhieuKhac, s.MaSP, v.SoLuong
    FROM (VALUES ('SP_A', 5), ('SP_D', 100), ('SP_E', 10)) v (Nhan, SoLuong)
    JOIN @SP s ON s.Nhan = v.Nhan;

    INSERT INTO dbo.HANG_HOI_VIEN (TenHang, ChiTieuTu, ChiTieuDen) VALUES
        (N'Silver', 0, 5000000),
        (N'Gold', 5000000, 15000000),
        (N'Platinum', 15000000, NULL);

    DECLARE @Silver INT = (SELECT MaHang FROM dbo.HANG_HOI_VIEN WHERE TenHang = N'Silver');

    INSERT INTO dbo.UU_DAI_VOUCHER (TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai) VALUES
        (N'Voucher giảm 50.000đ', 200, 50000, 30, N'KhaDung'),
        (N'Voucher giảm 100.000đ', 400, 100000, 30, N'KhaDung');

    DECLARE @UD50 INT = (SELECT MaUuDai FROM dbo.UU_DAI_VOUCHER WHERE TenUuDai = N'Voucher giảm 50.000đ');

    INSERT INTO dbo.TAI_KHOAN_LOYALTY (MaHV, MaHang, DiemHienTai)
    SELECT hv.MaHV, @Silver, 0
    FROM dbo.HOI_VIEN hv
    WHERE NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN_LOYALTY tk WHERE tk.MaHV = hv.MaHV);

    UPDATE h SET MaTK = tk.MaTK FROM @HV h JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = h.MaHV;

    DECLARE @Doi TABLE (
        Nhan VARCHAR(20) PRIMARY KEY, NhanHV VARCHAR(10) NOT NULL, MaUuDai INT NOT NULL,
        NgayDoiVN DATETIME2(0) NOT NULL, HanSuDung DATE NULL, MaDoi INT NULL);

    INSERT INTO @Doi (Nhan, NhanHV, MaUuDai, NgayDoiVN) VALUES
        ('VC_HET_HAN', 'HV_A', @UD50, '2026-10-01T09:00:00'),
        ('VC_DA_DUNG', 'HV_A', @UD50, '2026-10-05T09:00:00'),
        ('VC_HOP_LE',  'HV_A', @UD50, '2026-10-20T09:00:00'),
        ('VC_SAI_CHU', 'HV_C', @UD50, '2026-10-25T09:00:00');

    UPDATE d SET HanSuDung = DATEADD(DAY, u.SoNgayHieuLuc, CAST(d.NgayDoiVN AS DATE))
    FROM @Doi d JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = d.MaUuDai;

    INSERT INTO dbo.DOI_VOUCHER (MaTK, MaUuDai, NgayDoi, HanSuDung, GiaTriGiam)
    SELECT h.MaTK, d.MaUuDai, DATEADD(HOUR, -7, d.NgayDoiVN), d.HanSuDung, u.GiaTriGiam
    FROM @Doi d JOIN @HV h ON h.Nhan = d.NhanHV
    JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = d.MaUuDai
    ORDER BY d.NgayDoiVN;

    UPDATE d SET MaDoi = dv.MaDoi
    FROM @Doi d JOIN @HV h ON h.Nhan = d.NhanHV
    JOIN dbo.DOI_VOUCHER dv ON dv.MaTK = h.MaTK AND dv.NgayDoi = DATEADD(HOUR, -7, d.NgayDoiVN);

    DECLARE @HD TABLE (
        Nhan VARCHAR(20) PRIMARY KEY, NgayLapVN DATETIME2(0) NOT NULL, NhanHV VARCHAR(10) NULL,
        MaHV INT NULL, MaCN INT NOT NULL, MaNV INT NULL, KenhBan NVARCHAR(20) NOT NULL,
        PhuongThucTT NVARCHAR(20) NOT NULL, NhanDoi VARCHAR(20) NULL, MaDoi INT NULL,
        GiamGia DECIMAL(18,0) NOT NULL DEFAULT 0, TongTien DECIMAL(18,0) NULL, MaHD INT NULL);

    DECLARE @CT TABLE (
        NhanHD VARCHAR(20) NOT NULL, NhanSP VARCHAR(10) NULL, MaSP INT NULL, MaGoi INT NULL,
        SoLuong INT NOT NULL, DonGia DECIMAL(18,0) NULL);

    INSERT INTO @HD (Nhan, NgayLapVN, NhanHV, MaCN, MaNV, KenhBan, PhuongThucTT, NhanDoi) VALUES
        ('A1', '2026-09-15T10:00:00', 'HV_A', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL),
        ('A2', '2026-10-10T15:00:00', 'HV_A', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     'VC_DA_DUNG'),
        ('C1', '2026-10-01T18:00:00', 'HV_C', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL),
        -- D3, G3 lập tối 30/11 để HV_D, HV_G chỉ lên hạng ở job 01/12 (JOB01, JOB05).
        ('D1', '2026-03-10T17:00:00', 'HV_D', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('D2', '2026-07-10T17:00:00', 'HV_D', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('D3', '2026-11-30T20:00:00', 'HV_D', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'VNPay',   NULL),
        ('E1', '2025-12-10T17:00:00', 'HV_E', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('E2', '2026-04-12T17:00:00', 'HV_E', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL),
        ('F1', '2026-05-20T10:00:00', 'HV_F', @MaCN_Khac, @MaNV_BanHang_Khac, N'TaiQuay', N'TienMat', NULL),
        ('G1', '2026-02-14T10:00:00', 'HV_G', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL),
        ('G2', '2026-06-14T10:00:00', 'HV_G', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('G3', '2026-11-30T19:00:00', 'HV_G', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('K1', '2026-11-05T09:00:00', NULL,   @MaCN_Khac, @MaNV_BanHang_Khac, N'TaiQuay', N'TienMat', NULL),
        ('K2', '2026-11-14T10:00:00', NULL,   @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL);

    INSERT INTO @HD (Nhan, NgayLapVN, NhanHV, MaCN, MaNV, KenhBan, PhuongThucTT)
    SELECT CONCAT('B', RIGHT(CONCAT('0', ROW_NUMBER() OVER (ORDER BY x.NgayLapVN)), 2)),
           x.NgayLapVN, 'HV_B', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The'
    FROM (
        SELECT DATETIME2FROMPARTS(2026, m.Thang, d.Ngay, 18, 30, 0, 0, 0) AS NgayLapVN
        FROM (VALUES (6), (7), (8), (9), (10)) m (Thang)
        CROSS JOIN (VALUES (5), (15), (25)) d (Ngay)
        UNION ALL
        SELECT DATETIME2FROMPARTS(2026, 11, n.Ngay, 19, 0, 0, 0, 0)
        FROM (VALUES (1), (2), (3), (4), (5), (6), (7), (8), (9), (10)) n (Ngay)
    ) x;

    INSERT INTO @CT (NhanHD, NhanSP, SoLuong) VALUES
        ('A1', 'SP_C', 8),
        ('A2', 'SP_C', 5),
        ('C1', 'SP_C', 4),
        ('D1', 'SP_E', 3),
        ('D2', 'SP_E', 4),
        ('D3', 'SP_E', 3), ('D3', 'SP_C', 4),
        ('E1', 'SP_E', 12),
        ('E2', 'SP_E', 2),
        ('F1', 'SP_E', 2),
        ('G1', 'SP_E', 2),
        ('G2', 'SP_E', 4),
        ('G3', 'SP_E', 4),
        ('K1', 'SP_D', 3),
        ('K2', 'SP_C', 1);

    INSERT INTO @CT (NhanHD, NhanSP, SoLuong)
    SELECT Nhan, 'SP_C', 4 FROM @HD WHERE NhanHV = 'HV_B';

    INSERT INTO @HD (Nhan, NgayLapVN, MaHV, MaCN, MaNV, KenhBan, PhuongThucTT)
    SELECT CONCAT('GOI', RIGHT(CONCAT('0', g.STT), 2)), g.NgayLapVN, g.MaHV,
           CASE WHEN g.KenhBan = N'Online' THEN hv.MaCN ELSE @MaCN_Goi END,
           CASE WHEN g.KenhBan = N'Online' THEN NULL ELSE @MaNV_LeTan END,
           g.KenhBan,
           CASE WHEN g.KenhBan = N'Online' AND g.PhuongThucTT = N'TienMat' THEN N'VNPay' ELSE g.PhuongThucTT END
    FROM @HoaDonGoi g JOIN dbo.HOI_VIEN hv ON hv.MaHV = g.MaHV;

    INSERT INTO @CT (NhanHD, MaGoi, SoLuong, DonGia)
    SELECT CONCAT('GOI', RIGHT(CONCAT('0', g.STT), 2)), g.MaGoi, g.SoLuong, gd.GiaTien
    FROM @HoaDonGoi g JOIN dbo.GOI_DICH_VU gd ON gd.MaGoi = g.MaGoi;

    UPDATE p SET MaHV = h.MaHV FROM @HD p JOIN @HV h ON h.Nhan = p.NhanHV;
    UPDATE c SET MaSP = s.MaSP FROM @CT c JOIN @SP s ON s.Nhan = c.NhanSP;
    UPDATE c SET DonGia = sp.GiaBan FROM @CT c JOIN dbo.SAN_PHAM sp ON sp.MaSP = c.MaSP WHERE c.MaSP IS NOT NULL;

    UPDATE p SET TongTien = x.Tong
    FROM @HD p JOIN (SELECT NhanHD, SUM(SoLuong * DonGia) AS Tong FROM @CT GROUP BY NhanHD) x ON x.NhanHD = p.Nhan;

    UPDATE p SET MaDoi = d.MaDoi, GiamGia = dv.GiaTriGiam
    FROM @HD p JOIN @Doi d ON d.Nhan = p.NhanDoi
    JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = d.MaDoi;

    IF EXISTS (SELECT 1 FROM @HD WHERE TongTien IS NULL)
        THROW 52110, N'Co hoa don khong co dong chi tiet.', 1;

    IF EXISTS (SELECT NgayLapVN FROM @HD GROUP BY NgayLapVN HAVING COUNT(*) > 1)
        THROW 52111, N'Hai hoa don trung NgayLap. Doi gio trong @HoaDonGoi.', 1;

    IF EXISTS (
        SELECT 1 FROM @HD p
        WHERE p.KenhBan = N'TaiQuay'
          AND NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN ls
                          WHERE ls.MaNV = p.MaNV AND ls.MaCN = p.MaCN
                            AND ls.NgayBatDau <= CAST(p.NgayLapVN AS DATE)
                            AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= CAST(p.NgayLapVN AS DATE))))
    BEGIN
        SELECT @Msg = N'Nhan vien khong cong tac tai chi nhanh vao ngay lap: '
                    + STRING_AGG(CONCAT(Nhan, N' (NV ', MaNV, N', CN ', MaCN, N', ', CAST(NgayLapVN AS DATE), N')'), N'; ')
        FROM @HD p
        WHERE p.KenhBan = N'TaiQuay'
          AND NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN ls
                          WHERE ls.MaNV = p.MaNV AND ls.MaCN = p.MaCN
                            AND ls.NgayBatDau <= CAST(p.NgayLapVN AS DATE)
                            AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= CAST(p.NgayLapVN AS DATE)));
        THROW 52112, @Msg, 1;
    END;

    IF EXISTS (SELECT 1 FROM @HD p JOIN dbo.HOI_VIEN hv ON hv.MaHV = p.MaHV
               WHERE DATEADD(HOUR, -7, p.NgayLapVN) < hv.NgayDangKy)
        THROW 52113, N'Co hoa don lap truoc ngay dang ky hoi vien.', 1;

    IF EXISTS (SELECT 1 FROM @HD p JOIN @Doi d ON d.Nhan = p.NhanDoi
               WHERE d.NhanHV <> p.NhanHV OR p.NgayLapVN < d.NgayDoiVN
                  OR CAST(p.NgayLapVN AS DATE) > d.HanSuDung OR p.GiamGia > p.TongTien)
        THROW 52114, N'Ke hoach dung voucher sai chu/sai han/giam vuot tong tien.', 1;

    INSERT INTO dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
    SELECT DATEADD(HOUR, -7, NgayLapVN), MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi
    FROM @HD
    ORDER BY NgayLapVN;

    UPDATE p SET MaHD = h.MaHD
    FROM @HD p JOIN dbo.HOA_DON h ON h.NgayLap = DATEADD(HOUR, -7, p.NgayLapVN);

    INSERT INTO dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
    SELECT p.MaHD, c.MaGoi, c.MaSP, c.SoLuong, c.DonGia
    FROM @CT c JOIN @HD p ON p.Nhan = c.NhanHD
    ORDER BY p.NgayLapVN, c.NhanSP;

    ;WITH Nhap AS (
        SELECT pk.MaCN, ct.MaSP, SUM(ct.SoLuong) AS SL
        FROM dbo.PHIEU_KHO pk JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
        GROUP BY pk.MaCN, ct.MaSP
    ), Ban AS (
        SELECT h.MaCN, ct.MaSP, SUM(ct.SoLuong) AS SL
        FROM dbo.HOA_DON h JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = h.MaHD
        WHERE ct.MaSP IS NOT NULL
        GROUP BY h.MaCN, ct.MaSP
    )
    INSERT INTO dbo.TON_KHO (MaCN, MaSP, SoLuongTon)
    SELECT n.MaCN, n.MaSP, n.SL - ISNULL(b.SL, 0)
    FROM Nhap n LEFT JOIN Ban b ON b.MaCN = n.MaCN AND b.MaSP = n.MaSP;

    INSERT INTO dbo.LICH_SU_TICH_DIEM (MaTK, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian)
    SELECT tk.MaTK, N'CongDiem', CAST(FLOOR(h.ThanhTien / 1000) AS INT), h.MaHD, NULL, h.NgayLap
    FROM dbo.HOA_DON h JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = h.MaHV
    WHERE FLOOR(h.ThanhTien / 1000) > 0
    ORDER BY h.NgayLap;

    INSERT INTO dbo.LICH_SU_TICH_DIEM (MaTK, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian)
    SELECT dv.MaTK, N'TruDiem', u.DiemCanDoi, NULL, dv.MaDoi, dv.NgayDoi
    FROM dbo.DOI_VOUCHER dv JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    ORDER BY dv.NgayDoi;

    IF EXISTS (
        SELECT 1 FROM (
            SELECT SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN SoDiem ELSE -SoDiem END)
                   OVER (PARTITION BY MaTK ORDER BY ThoiGian, MaLSTD ROWS UNBOUNDED PRECEDING) AS SoDu
            FROM dbo.LICH_SU_TICH_DIEM) x
        WHERE x.SoDu < 0)
        THROW 52120, N'Co luot doi voucher khi chua du diem.', 1;

    UPDATE tk SET DiemHienTai = ISNULL(x.Diem, 0)
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN (SELECT MaTK, SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN SoDiem ELSE -SoDiem END) AS Diem
               FROM dbo.LICH_SU_TICH_DIEM GROUP BY MaTK) x ON x.MaTK = tk.MaTK;

    INSERT INTO dbo.CHI_TIEU_THANG_HOI_VIEN (MaHV, Nam, Thang, TongChiTieu)
    SELECT MaHV, YEAR(DATEADD(HOUR, 7, NgayLap)), MONTH(DATEADD(HOUR, 7, NgayLap)), SUM(ThanhTien)
    FROM dbo.HOA_DON
    WHERE MaHV IS NOT NULL
    GROUP BY MaHV, YEAR(DATEADD(HOUR, 7, NgayLap)), MONTH(DATEADD(HOUR, 7, NgayLap));

    -- Mô phỏng job 00:00 mỗi đêm: chi tiêu tháng hiện tại + 11 tháng trước.
    DECLARE @Dem TABLE (Ngay DATE PRIMARY KEY);
    DECLARE @DemDau DATE = (SELECT DATEADD(DAY, 1, CAST(DATEADD(HOUR, 7, MIN(NgayLap)) AS DATE)) FROM dbo.HOA_DON);

    IF @DemDau IS NOT NULL AND @DemDau <= @DemJobCuoi
    BEGIN
        ;WITH Lich AS (
            SELECT @DemDau AS Ngay
            UNION ALL
            SELECT DATEADD(DAY, 1, Ngay) FROM Lich WHERE Ngay < @DemJobCuoi
        )
        INSERT INTO @Dem (Ngay) SELECT Ngay FROM Lich OPTION (MAXRECURSION 0);

        DECLARE @HangDem TABLE (MaTK INT NOT NULL, Ngay DATE NOT NULL, MaHang INT NOT NULL, PRIMARY KEY (MaTK, Ngay));

        INSERT INTO @HangDem (MaTK, Ngay, MaHang)
        SELECT ct.MaTK, ct.Ngay, hg.MaHang
        FROM (
            SELECT tk.MaTK, d.Ngay, ISNULL(SUM(h.ThanhTien), 0) AS ChiTieu
            FROM dbo.TAI_KHOAN_LOYALTY tk
            CROSS JOIN @Dem d
            LEFT JOIN dbo.HOA_DON h
              ON h.MaHV = tk.MaHV
             AND DATEADD(HOUR, 7, h.NgayLap) >= CAST(DATEADD(MONTH, -11, DATEFROMPARTS(YEAR(d.Ngay), MONTH(d.Ngay), 1)) AS DATETIME2(0))
             AND DATEADD(HOUR, 7, h.NgayLap) <  CAST(d.Ngay AS DATETIME2(0))
            GROUP BY tk.MaTK, d.Ngay
        ) ct
        JOIN dbo.HANG_HOI_VIEN hg
          ON ct.ChiTieu >= hg.ChiTieuTu AND (hg.ChiTieuDen IS NULL OR ct.ChiTieu < hg.ChiTieuDen);

        INSERT INTO dbo.LICH_SU_THAY_DOI_HANG (MaTK, MaHangCu, MaHangMoi, NgayDoiHang)
        SELECT x.MaTK, x.HangTruoc, x.MaHang, DATEADD(HOUR, -7, CAST(x.Ngay AS DATETIME2(0)))
        FROM (
            SELECT MaTK, Ngay, MaHang,
                   LAG(MaHang, 1, @Silver) OVER (PARTITION BY MaTK ORDER BY Ngay) AS HangTruoc
            FROM @HangDem
        ) x
        WHERE x.MaHang <> x.HangTruoc
        ORDER BY x.Ngay, x.MaTK;

        UPDATE tk SET MaHang = hd.MaHang
        FROM dbo.TAI_KHOAN_LOYALTY tk JOIN @HangDem hd ON hd.MaTK = tk.MaTK AND hd.Ngay = @DemJobCuoi;
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

-- Gửi Huy: hóa đơn gói.
SELECT h.MaHD, h.MaHV, ct.MaGoi, gd.LoaiGoi, ct.SoLuong, h.MaCN, h.MaNV, h.KenhBan,
       DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN, h.ThanhTien
FROM dbo.HOA_DON h
JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = h.MaHD
JOIN dbo.GOI_DICH_VU gd ON gd.MaGoi = ct.MaGoi
ORDER BY h.NgayLap;

-- Gửi Mỹ: hóa đơn và số tiền.
SELECT h.MaHD, h.MaCN, CAST(DATEADD(HOUR, 7, h.NgayLap) AS DATE) AS NgayVN, h.KenhBan,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON c WHERE c.MaHD = h.MaHD AND c.MaGoi IS NOT NULL)
            THEN N'Goi' ELSE N'SanPham' END AS LoaiHoaDon,
       h.TongTien, h.GiamGia, h.ThanhTien
FROM dbo.HOA_DON h
ORDER BY h.MaCN, h.NgayLap;

-- Mã thật của HV_A..HV_G.
SELECT N'HV' AS Loai, h.Nhan, hv.MaHV AS Ma, tk.MaTK, hg.TenHang, tk.DiemHienTai
FROM dbo.HOI_VIEN hv
JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = hv.MaHV
JOIN dbo.HANG_HOI_VIEN hg ON hg.MaHang = tk.MaHang
CROSS APPLY (SELECT CASE hv.SDT
    WHEN '0919300001' THEN 'HV_A' WHEN '0919300002' THEN 'HV_B' WHEN '0919300003' THEN 'HV_C'
    WHEN '0919300004' THEN 'HV_D' WHEN '0919300005' THEN 'HV_E' WHEN '0919300006' THEN 'HV_F'
    WHEN '0919300007' THEN 'HV_G' END AS Nhan) h
WHERE h.Nhan IS NOT NULL
ORDER BY h.Nhan;