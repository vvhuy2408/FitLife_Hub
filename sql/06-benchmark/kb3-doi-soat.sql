-- KB3 / Quyên. Đối soát dữ liệu, chỉ đọc. Phần 1: trạng thái đầu KB3. Phần 2: mỗi dòng là một lỗi, đạt khi 0 dòng.
SET NOCOUNT ON;

DECLARE @MaCN_Ban INT = NULL;   -- NULL: chi nhánh nhập SP_A
DECLARE @SoNgay   DATE = '2026-11-15';   -- ngày thanh toán KB3

DECLARE @HV TABLE (Nhan VARCHAR(10) PRIMARY KEY, SDT VARCHAR(15), MaHV INT, MaTK INT);
INSERT INTO @HV (Nhan, SDT) VALUES
    ('HV_A', '0919300001'), ('HV_B', '0919300002'), ('HV_C', '0919300003'),
    ('HV_D', '0919300004'), ('HV_E', '0919300005'), ('HV_F', '0919300006'),
    ('HV_G', '0919300007');
UPDATE h SET MaHV = hv.MaHV, MaTK = tk.MaTK
FROM @HV h JOIN dbo.HOI_VIEN hv ON hv.SDT = h.SDT
LEFT JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = hv.MaHV;

DECLARE @SP_A INT = (SELECT MaSP FROM dbo.SAN_PHAM WHERE TenSP = N'Bình nước thể thao 750ml');
DECLARE @SP_B INT = (SELECT MaSP FROM dbo.SAN_PHAM WHERE TenSP = N'Whey Protein 1kg');

IF @MaCN_Ban IS NULL
    SELECT TOP (1) @MaCN_Ban = pk.MaCN
    FROM dbo.PHIEU_KHO pk JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
    WHERE ct.MaSP = @SP_A ORDER BY pk.NgayLap, pk.MaCN;

DECLARE @VC TABLE (Nhan VARCHAR(20) PRIMARY KEY, NhanHV VARCHAR(10), NgayDoiVN DATETIME2(0), MaDoi INT);
INSERT INTO @VC (Nhan, NhanHV, NgayDoiVN) VALUES
    ('VC_HET_HAN', 'HV_A', '2026-10-01T09:00:00'),
    ('VC_DA_DUNG', 'HV_A', '2026-10-05T09:00:00'),
    ('VC_HOP_LE',  'HV_A', '2026-10-20T09:00:00'),
    ('VC_SAI_CHU', 'HV_C', '2026-10-25T09:00:00');
UPDATE v SET MaDoi = dv.MaDoi
FROM @VC v JOIN @HV h ON h.Nhan = v.NhanHV
JOIN dbo.DOI_VOUCHER dv ON dv.MaTK = h.MaTK AND dv.NgayDoi = DATEADD(HOUR, -7, v.NgayDoiVN);

-- Phần 1

SELECT N'TonKho' AS Muc, @MaCN_Ban AS MaCN,
       CASE tk.MaSP WHEN @SP_A THEN 'SP_A' WHEN @SP_B THEN 'SP_B' END AS Nhan,
       tk.MaSP, tk.SoLuongTon
FROM dbo.TON_KHO tk
WHERE tk.MaCN = @MaCN_Ban AND tk.MaSP IN (@SP_A, @SP_B)
ORDER BY Nhan;

SELECT h.Nhan, h.MaHV, h.MaTK, tk.DiemHienTai,
       (SELECT COUNT(*) FROM dbo.LICH_SU_TICH_DIEM ls WHERE ls.MaTK = h.MaTK) AS SoDongLichSuDiem,
       (SELECT COUNT(*) FROM dbo.HOA_DON hd WHERE hd.MaHV = h.MaHV) AS SoHoaDon,
       (SELECT ct.TongChiTieu FROM dbo.CHI_TIEU_THANG_HOI_VIEN ct
         WHERE ct.MaHV = h.MaHV AND ct.Nam = YEAR(@SoNgay) AND ct.Thang = MONTH(@SoNgay)) AS ChiTieuThangThamChieu,
       hg.TenHang,
       (SELECT COUNT(*) FROM dbo.LICH_SU_THAY_DOI_HANG lh WHERE lh.MaTK = h.MaTK) AS SoLanDoiHang
FROM @HV h
LEFT JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = h.MaTK
LEFT JOIN dbo.HANG_HOI_VIEN hg ON hg.MaHang = tk.MaHang
ORDER BY h.Nhan;

SELECT h.Nhan, ct.Nam, ct.Thang, ct.TongChiTieu
FROM @HV h JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct ON ct.MaHV = h.MaHV
WHERE h.Nhan IN ('HV_D', 'HV_E', 'HV_F', 'HV_G')
ORDER BY h.Nhan, ct.Nam, ct.Thang;

SELECT v.Nhan, v.MaDoi, v.NhanHV AS ChuVoucher, dv.HanSuDung, u.GiaTriGiam,
       (SELECT COUNT(*) FROM dbo.HOA_DON hd WHERE hd.MaDoi = v.MaDoi) AS SoHoaDonDangGan,
       (SELECT MIN(hd.MaHD) FROM dbo.HOA_DON hd WHERE hd.MaDoi = v.MaDoi) AS MaHDDangGan
FROM @VC v
LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = v.MaDoi
LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
ORDER BY v.Nhan;

SELECT (SELECT COUNT(*) FROM dbo.HOA_DON) AS SoHoaDon,
       (SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON) AS SoChiTiet,
       (SELECT COUNT(*) FROM dbo.LICH_SU_TICH_DIEM) AS SoLichSuDiem,
       (SELECT COUNT(*) FROM dbo.CHI_TIEU_THANG_HOI_VIEN) AS SoDongChiTieuThang,
       (SELECT COUNT(*) FROM dbo.DOI_VOUCHER) AS SoLuotDoi,
       (SELECT COUNT(*) FROM dbo.LICH_SU_THAY_DOI_HANG) AS SoLanDoiHang,
       (SELECT SUM(SoLuongTon) FROM dbo.TON_KHO) AS TongTon;

-- Phần 2
;WITH
TongCT AS (
    SELECT MaHD, SUM(SoLuong * DonGia) AS Tong,
           SUM(CASE WHEN MaGoi IS NOT NULL THEN 1 ELSE 0 END) AS SoDongGoi,
           SUM(CASE WHEN MaSP  IS NOT NULL THEN 1 ELSE 0 END) AS SoDongSP
    FROM dbo.CHI_TIET_HOA_DON GROUP BY MaHD
),
LoaiGoiHD AS (
    SELECT ct.MaHD,
           SUM(CASE WHEN g.LoaiGoi = N'VeSpaLe' THEN 1 ELSE 0 END) AS SoDongSpa,
           SUM(CASE WHEN g.LoaiGoi <> N'VeSpaLe' THEN 1 ELSE 0 END) AS SoDongGoiTap
    FROM dbo.CHI_TIET_HOA_DON ct JOIN dbo.GOI_DICH_VU g ON g.MaGoi = ct.MaGoi
    GROUP BY ct.MaHD
),
DiemLS AS (
    SELECT MaTK, SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN SoDiem ELSE -SoDiem END) AS Diem
    FROM dbo.LICH_SU_TICH_DIEM GROUP BY MaTK
),
SoDu AS (
    SELECT MaTK, MaLSTD,
           SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN SoDiem ELSE -SoDiem END)
               OVER (PARTITION BY MaTK ORDER BY ThoiGian, MaLSTD ROWS UNBOUNDED PRECEDING) AS SoDu
    FROM dbo.LICH_SU_TICH_DIEM
),
Nhap AS (
    SELECT pk.MaCN, ct.MaSP, SUM(ct.SoLuong) AS SL
    FROM dbo.PHIEU_KHO pk JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
    GROUP BY pk.MaCN, ct.MaSP
),
Ban AS (
    SELECT h.MaCN, ct.MaSP, SUM(ct.SoLuong) AS SL
    FROM dbo.HOA_DON h JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = h.MaHD
    WHERE ct.MaSP IS NOT NULL GROUP BY h.MaCN, ct.MaSP
),
TonTinh AS (
    SELECT COALESCE(n.MaCN, b.MaCN) AS MaCN, COALESCE(n.MaSP, b.MaSP) AS MaSP,
           ISNULL(n.SL, 0) - ISNULL(b.SL, 0) AS Ton
    FROM Nhap n FULL JOIN Ban b ON b.MaCN = n.MaCN AND b.MaSP = n.MaSP
),
ChiTieuTinh AS (
    SELECT MaHV, YEAR(DATEADD(HOUR, 7, NgayLap)) AS Nam, MONTH(DATEADD(HOUR, 7, NgayLap)) AS Thang,
           SUM(ThanhTien) AS Tong
    FROM dbo.HOA_DON WHERE MaHV IS NOT NULL
    GROUP BY MaHV, YEAR(DATEADD(HOUR, 7, NgayLap)), MONTH(DATEADD(HOUR, 7, NgayLap))
),
SoDKGoi AS (
    SELECT MaHD, COUNT(*) AS SoDK FROM dbo.DANG_KY_GOI GROUP BY MaHD
),
CanDKGoi AS (
    SELECT ct.MaHD, SUM(ct.SoLuong) AS CanDK
    FROM dbo.CHI_TIET_HOA_DON ct JOIN dbo.GOI_DICH_VU g ON g.MaGoi = ct.MaGoi
    WHERE g.LoaiGoi IN (N'TronGoi', N'GoiPT')
    GROUP BY ct.MaHD
)
SELECT KiemTra, DoiTuong, ChiTiet FROM (
    SELECT N'01 TongTien khac tong chi tiet' AS KiemTra, CONCAT('MaHD=', h.MaHD) AS DoiTuong,
           CONCAT(h.TongTien, N' <> ', t.Tong) AS ChiTiet
    FROM dbo.HOA_DON h JOIN TongCT t ON t.MaHD = h.MaHD WHERE h.TongTien <> t.Tong
    UNION ALL
    SELECT N'02 Hoa don khong co chi tiet', CONCAT('MaHD=', h.MaHD), NULL
    FROM dbo.HOA_DON h WHERE NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON c WHERE c.MaHD = h.MaHD)
    UNION ALL
    SELECT N'03 Hoa don tron goi va san pham', CONCAT('MaHD=', MaHD), NULL
    FROM TongCT WHERE SoDongGoi > 0 AND SoDongSP > 0
    UNION ALL
    SELECT N'04 Hoa don tron ve Spa voi goi tap', CONCAT('MaHD=', MaHD), NULL
    FROM LoaiGoiHD WHERE SoDongSpa > 0 AND SoDongGoiTap > 0
    UNION ALL
    SELECT N'05 Hoa don goi/Spa thieu hoi vien', CONCAT('MaHD=', h.MaHD), NULL
    FROM dbo.HOA_DON h JOIN TongCT t ON t.MaHD = h.MaHD WHERE t.SoDongGoi > 0 AND h.MaHV IS NULL
    UNION ALL
    SELECT N'06 Giam gia khong khop voucher', CONCAT('MaHD=', h.MaHD),
           CONCAT(N'GiamGia=', h.GiamGia, N', MaDoi=', h.MaDoi)
    FROM dbo.HOA_DON h
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE (h.MaDoi IS NULL AND h.GiamGia <> 0)
       OR (h.MaDoi IS NOT NULL AND h.GiamGia <> CASE WHEN u.GiaTriGiam > h.TongTien THEN h.TongTien ELSE u.GiaTriGiam END)
    UNION ALL
    SELECT N'07 Voucher sai chu/truoc luc doi/qua han', CONCAT('MaHD=', h.MaHD), CONCAT(N'MaDoi=', h.MaDoi)
    FROM dbo.HOA_DON h
    JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
    WHERE ISNULL(h.MaHV, -1) <> tk.MaHV OR h.NgayLap < dv.NgayDoi
       OR CAST(DATEADD(HOUR, 7, h.NgayLap) AS DATE) > dv.HanSuDung
    UNION ALL
    SELECT N'08 NV khong cong tac tai CN ngay lap', CONCAT('MaHD=', h.MaHD), CONCAT(N'MaNV=', h.MaNV, N', MaCN=', h.MaCN)
    FROM dbo.HOA_DON h
    WHERE h.KenhBan = N'TaiQuay'
      AND NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN ls
                      WHERE ls.MaNV = h.MaNV AND ls.MaCN = h.MaCN
                        AND ls.NgayBatDau <= CAST(DATEADD(HOUR, 7, h.NgayLap) AS DATE)
                        AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= CAST(DATEADD(HOUR, 7, h.NgayLap) AS DATE)))
    UNION ALL
    SELECT N'09 Hoa don online khong thuoc CN dang ky', CONCAT('MaHD=', h.MaHD), NULL
    FROM dbo.HOA_DON h JOIN dbo.HOI_VIEN hv ON hv.MaHV = h.MaHV
    WHERE h.KenhBan = N'Online' AND h.MaCN <> hv.MaCN
    UNION ALL
    SELECT N'10 So dang ky khac so luong goi ban', CONCAT('MaHD=', c.MaHD),
           CONCAT(N'can ', c.CanDK, N', co ', ISNULL(s.SoDK, 0))
    FROM CanDKGoi c LEFT JOIN SoDKGoi s ON s.MaHD = c.MaHD
    WHERE ISNULL(s.SoDK, 0) <> c.CanDK
    UNION ALL
    SELECT N'11 Hoi vien chua co tai khoan Loyalty', CONCAT('MaHV=', hv.MaHV), NULL
    FROM dbo.HOI_VIEN hv WHERE NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN_LOYALTY tk WHERE tk.MaHV = hv.MaHV)
    UNION ALL
    SELECT N'12 DiemHienTai khac lich su', CONCAT('MaTK=', tk.MaTK), CONCAT(tk.DiemHienTai, N' <> ', ISNULL(d.Diem, 0))
    FROM dbo.TAI_KHOAN_LOYALTY tk LEFT JOIN DiemLS d ON d.MaTK = tk.MaTK
    WHERE tk.DiemHienTai <> ISNULL(d.Diem, 0)
    UNION ALL
    SELECT N'13 Hoa don thieu/sai dong cong diem', CONCAT('MaHD=', h.MaHD),
           CONCAT(N'can ', FLOOR(h.ThanhTien / 1000), N', co ', ls.SoDiem)
    FROM dbo.HOA_DON h
    LEFT JOIN dbo.LICH_SU_TICH_DIEM ls ON ls.MaHD = h.MaHD
    WHERE h.MaHV IS NOT NULL AND FLOOR(h.ThanhTien / 1000) > 0
      AND (ls.MaLSTD IS NULL OR ls.SoDiem <> FLOOR(h.ThanhTien / 1000))
    UNION ALL
    SELECT N'14 Luot doi thieu/sai dong tru diem', CONCAT('MaDoi=', dv.MaDoi),
           CONCAT(N'can ', u.DiemCanDoi, N', co ', ls.SoDiem)
    FROM dbo.DOI_VOUCHER dv JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    LEFT JOIN dbo.LICH_SU_TICH_DIEM ls ON ls.MaDoi = dv.MaDoi
    WHERE ls.MaLSTD IS NULL OR ls.SoDiem <> u.DiemCanDoi
    UNION ALL
    SELECT N'15 So du diem am theo thoi gian', CONCAT('MaTK=', MaTK), CONCAT(N'MaLSTD=', MaLSTD, N', SoDu=', SoDu)
    FROM SoDu WHERE SoDu < 0
    UNION ALL
    SELECT N'16 Chi tieu thang khac tong ThanhTien',
           CONCAT('MaHV=', COALESCE(c.MaHV, t.MaHV), ' ', COALESCE(c.Nam, t.Nam), '-', COALESCE(c.Thang, t.Thang)),
           CONCAT(ISNULL(c.TongChiTieu, 0), N' <> ', ISNULL(t.Tong, 0))
    FROM dbo.CHI_TIEU_THANG_HOI_VIEN c
    FULL JOIN ChiTieuTinh t ON t.MaHV = c.MaHV AND t.Nam = c.Nam AND t.Thang = c.Thang
    WHERE ISNULL(c.TongChiTieu, -1) <> ISNULL(t.Tong, -1)
    UNION ALL
    SELECT N'17 Ton kho khac nhap - ban', CONCAT('MaCN=', COALESCE(tk.MaCN, t.MaCN), ' MaSP=', COALESCE(tk.MaSP, t.MaSP)),
           CONCAT(ISNULL(tk.SoLuongTon, 0), N' <> ', ISNULL(t.Ton, 0))
    FROM dbo.TON_KHO tk FULL JOIN TonTinh t ON t.MaCN = tk.MaCN AND t.MaSP = tk.MaSP
    WHERE ISNULL(tk.SoLuongTon, 0) <> ISNULL(t.Ton, 0)
    UNION ALL
    SELECT N'18 Phieu Nhap co so luong <= 0', CONCAT('MaPhieu=', pk.MaPhieu), CONCAT('MaSP=', ct.MaSP)
    FROM dbo.PHIEU_KHO pk JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
    WHERE pk.LoaiPhieu = N'Nhap' AND ct.SoLuong <= 0
) loi
ORDER BY KiemTra, DoiTuong;
