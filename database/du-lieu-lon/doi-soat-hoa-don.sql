-- Kết quả 1: mỗi dòng một tiêu chí, ĐẠT khi SoLoi = 0. Kết quả 2–5: phân bố để ghi vào README/báo cáo.
-- Bảng tạm nằm trong tempdb; không thêm/xóa index trên bảng nghiệp vụ.
SET NOCOUNT ON;
DECLARE @CsdlThu SYSNAME = NULL;
IF @CsdlThu IS NULL OR @CsdlThu <> DB_NAME() OR DB_ID() <= 4 OR @@TRANCOUNT <> 0
    THROW 59790, N'Xác nhận đúng CSDL thử, chạy ngoài transaction.', 1;
IF OBJECT_ID('task9_quyen.CauHinh') IS NULL
    THROW 59791, N'Chưa nạp bộ sinh task9_quyen.', 1;

DECLARE @TuNgay DATE, @DenNgay DATE, @L INT, @S INT;
SELECT @TuNgay = TuNgay, @DenNgay = DenNgay, @L = BanLeMoiNgay, @S = SpaMoiNgay FROM task9_quyen.CauHinh;
DECLARE @SoNgay INT = DATEDIFF(DAY, @TuNgay, @DenNgay);
DECLARE @Silver INT = (SELECT MaHang FROM dbo.HANG_HOI_VIEN WHERE TenHang = N'Silver');

-- ---------- Bảng tạm gom một lần ----------
SELECT ct.MaHD,
       SUM(CONVERT(DECIMAL(38,0), ct.SoLuong) * ct.DonGia) AS Tong,
       SUM(CASE WHEN ct.MaGoi IS NOT NULL THEN 1 ELSE 0 END) AS SoDongGoi,
       SUM(CASE WHEN ct.MaSP IS NOT NULL THEN 1 ELSE 0 END) AS SoDongSP,
       SUM(CASE WHEN g.LoaiGoi = N'VeSpaLe' THEN 1 ELSE 0 END) AS SoDongSpa,
       SUM(CASE WHEN g.LoaiGoi IN (N'TronGoi', N'GoiPT') THEN 1 ELSE 0 END) AS SoDongGoiTap,
       SUM(CASE WHEN g.LoaiGoi IN (N'TronGoi', N'GoiPT') THEN ct.SoLuong ELSE 0 END) AS CanDangKy
INTO #CT
FROM dbo.CHI_TIET_HOA_DON ct LEFT JOIN dbo.GOI_DICH_VU g ON g.MaGoi = ct.MaGoi
GROUP BY ct.MaHD;
CREATE UNIQUE CLUSTERED INDEX IX_CT ON #CT (MaHD);

SELECT hd.MaHD, hd.MaHV, hd.MaNV, hd.MaCN, hd.KenhBan, hd.NgayLap, hd.TongTien, hd.GiamGia, hd.ThanhTien, hd.MaDoi,
       CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap)) AS NgayVN,
       CASE WHEN c.SoDongSpa > 0 THEN 'SPA' WHEN c.SoDongGoiTap > 0 THEN 'GOI' WHEN c.SoDongSP > 0 THEN 'SP' ELSE '?' END AS Loai
INTO #HD
FROM dbo.HOA_DON hd LEFT JOIN #CT c ON c.MaHD = hd.MaHD;
CREATE UNIQUE CLUSTERED INDEX IX_HD ON #HD (MaHD);

SELECT MaTK, MaLSTD, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian,
       SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN CONVERT(BIGINT, SoDiem) ELSE -CONVERT(BIGINT, SoDiem) END)
           OVER (PARTITION BY MaTK ORDER BY ThoiGian, MaLSTD ROWS UNBOUNDED PRECEDING) AS SoDu
INTO #LS FROM dbo.LICH_SU_TICH_DIEM;

SELECT ls.MaNV, ls.MaCN, ls.NgayBatDau, ls.NgayKetThuc,
       CASE WHEN REPLACE(cv.TenCV, N' ', N'') COLLATE Latin1_General_100_CI_AI LIKE N'%letan%' THEN 'LeTan'
            WHEN REPLACE(cv.TenCV, N' ', N'') COLLATE Latin1_General_100_CI_AI LIKE N'%banhang%' THEN 'BanHang'
            ELSE 'Khac' END AS VaiTro
INTO #CongTac
FROM dbo.LICH_SU_DIEU_CHUYEN ls JOIN dbo.NHAN_SU ns ON ns.MaNV = ls.MaNV JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu;
CREATE CLUSTERED INDEX IX_CongTac ON #CongTac (MaNV, MaCN, NgayBatDau);

-- 05/12/2026: lọc tháng thẳng trên Nam/Thang thay cho DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN ... (đồng bộ sp_XetHangLoyalty);
-- không đổi kết quả. Bộ dữ liệu FitLife_Task9_Chung_Lon_d89725933d3c được sinh/đối soát bằng bản trước.
DECLARE @CsThangCuoi DATE = DATEFROMPARTS(YEAR(@DenNgay), MONTH(@DenNgay), 1);
DECLARE @CsThangDau  DATE = DATEADD(MONTH, -11, @CsThangCuoi);
DECLARE @NamDau  SMALLINT = YEAR(@CsThangDau),  @ThangDauSo  TINYINT = MONTH(@CsThangDau);
DECLARE @NamCuoi SMALLINT = YEAR(@CsThangCuoi), @ThangCuoiSo TINYINT = MONTH(@CsThangCuoi);

-- Hạng tính lại tại đêm @DenNgay theo cùng công thức sp_XetHangLoyalty.
SELECT tk.MaTK, tk.MaHang, hg.MaHang AS HangTinh
INTO #HangTinh
FROM dbo.TAI_KHOAN_LOYALTY tk
CROSS APPLY (SELECT ISNULL(SUM(ct.TongChiTieu), 0) AS ChiTieu FROM dbo.CHI_TIEU_THANG_HOI_VIEN ct
             WHERE ct.MaHV = tk.MaHV
               AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
                    OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))) x
JOIN dbo.HANG_HOI_VIEN hg ON x.ChiTieu >= hg.ChiTieuTu AND (hg.ChiTieuDen IS NULL OR x.ChiTieu < hg.ChiTieuDen);

DECLARE @KiemTra TABLE (STT INT IDENTITY(1,1), TieuChi NVARCHAR(120) NOT NULL, SoLoi BIGINT NOT NULL);

-- ---------- 1. Quy mô và liên kết ----------
INSERT @KiemTra SELECT N'Q01 Số hóa đơn bán lẻ/Spa đúng kế hoạch (ngày × số/ngày)',
    ABS(CONVERT(BIGINT, @SoNgay) * (@L + @S) - (SELECT COUNT_BIG(*) FROM task9_quyen.KeHoach k JOIN dbo.HOA_DON h ON h.MaHD = k.MaHD));
INSERT @KiemTra SELECT N'Q02 Hóa đơn gói đủ theo yêu cầu Huy (đúng chủ/gói/CN/thời điểm, 1 dòng, SL 1)',
    CASE WHEN OBJECT_ID('task9_huy.YeuCauHoaDon') IS NULL THEN 0 ELSE (
        SELECT COUNT_BIG(*) FROM task9_huy.YeuCauHoaDon y
        LEFT JOIN task9_huy.HoaDon m ON m.STT = y.STT
        LEFT JOIN #HD h ON h.MaHD = m.MaHD
        LEFT JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = h.MaHD
        WHERE h.MaHD IS NULL OR h.MaHV <> y.MaHV OR h.MaCN <> y.MaCN OR h.NgayLap <> y.NgayLapUTC
           OR ct.MaGoi IS NULL OR ct.MaGoi <> y.MaGoi OR ct.SoLuong <> 1
           OR (SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON c2 WHERE c2.MaHD = h.MaHD) <> 1) END;
INSERT @KiemTra SELECT N'Q03 Hóa đơn nằm trong cửa sổ và sau ngày đăng ký hội viên', COUNT_BIG(*)
FROM #HD h LEFT JOIN dbo.HOI_VIEN hv ON hv.MaHV = h.MaHV
WHERE h.NgayVN < @TuNgay OR h.NgayVN >= @DenNgay OR (h.MaHV IS NOT NULL AND h.NgayLap < hv.NgayDangKy);

-- ---------- 2. Hóa đơn và chi tiết (BR-BILL, RB-REL) ----------
INSERT @KiemTra SELECT N'B01 TongTien = tổng SoLuong × DonGia', COUNT_BIG(*)
FROM #HD h JOIN #CT c ON c.MaHD = h.MaHD WHERE h.TongTien <> c.Tong;
INSERT @KiemTra SELECT N'B02 Hóa đơn không có dòng chi tiết', COUNT_BIG(*) FROM #HD WHERE Loai = '?';
INSERT @KiemTra SELECT N'B03 Hóa đơn trộn gói/vé với sản phẩm', COUNT_BIG(*) FROM #CT WHERE SoDongGoi > 0 AND SoDongSP > 0;
INSERT @KiemTra SELECT N'B04 Hóa đơn trộn vé Spa với gói tập', COUNT_BIG(*) FROM #CT WHERE SoDongSpa > 0 AND SoDongGoiTap > 0;
INSERT @KiemTra SELECT N'B05 Hóa đơn gói/vé Spa thiếu hội viên', COUNT_BIG(*) FROM #HD WHERE Loai IN ('GOI', 'SPA') AND MaHV IS NULL;
INSERT @KiemTra SELECT N'B06 Đơn giá khác giá gói/sản phẩm hiện hành của bộ sinh', COUNT_BIG(*)
FROM dbo.CHI_TIET_HOA_DON ct
LEFT JOIN dbo.GOI_DICH_VU g ON g.MaGoi = ct.MaGoi LEFT JOIN dbo.SAN_PHAM sp ON sp.MaSP = ct.MaSP
WHERE ct.DonGia <> COALESCE(g.GiaTien, sp.GiaBan);
INSERT @KiemTra SELECT N'B07 Người lập sai vai trò hoặc không công tác tại CN ngày lập', COUNT_BIG(*)
FROM #HD h
WHERE h.KenhBan = N'TaiQuay' AND NOT EXISTS (
    SELECT 1 FROM #CongTac c WHERE c.MaNV = h.MaNV AND c.MaCN = h.MaCN
      AND c.NgayBatDau <= h.NgayVN AND (c.NgayKetThuc IS NULL OR c.NgayKetThuc >= h.NgayVN)
      AND c.VaiTro = CASE WHEN h.Loai = 'SP' THEN 'BanHang' ELSE 'LeTan' END);
INSERT @KiemTra SELECT N'B08 Hóa đơn Online không thuộc CN đăng ký của hội viên', COUNT_BIG(*)
FROM #HD h JOIN dbo.HOI_VIEN hv ON hv.MaHV = h.MaHV WHERE h.KenhBan = N'Online' AND h.MaCN <> hv.MaCN;
INSERT @KiemTra SELECT N'B09 Số đăng ký gói khác số lượng gói bán (sau bước 2 Huy)', COUNT_BIG(*)
FROM #CT c LEFT JOIN (SELECT MaHD, COUNT_BIG(*) AS SoDK FROM dbo.DANG_KY_GOI GROUP BY MaHD) d ON d.MaHD = c.MaHD
WHERE c.CanDangKy > 0 AND ISNULL(d.SoDK, 0) <> c.CanDangKy;
INSERT @KiemTra SELECT N'B10 Hóa đơn bán lẻ/vé Spa có tạo đăng ký gói', COUNT_BIG(*)
FROM dbo.DANG_KY_GOI d JOIN #HD h ON h.MaHD = d.MaHD WHERE h.Loai <> 'GOI';

-- ---------- 3. Voucher (BR-LOY08/09, BR-BILL07) ----------
INSERT @KiemTra SELECT N'V01 GiamGia khác MIN(giá trị voucher, TongTien) hoặc ≠ 0 khi không voucher', COUNT_BIG(*)
FROM #HD h LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
WHERE (h.MaDoi IS NULL AND h.GiamGia <> 0)
   OR (h.MaDoi IS NOT NULL AND h.GiamGia <> CASE WHEN dv.GiaTriGiam > h.TongTien THEN h.TongTien ELSE dv.GiaTriGiam END);
INSERT @KiemTra SELECT N'V02 Voucher sai chủ, dùng trước lúc đổi hoặc quá hạn', COUNT_BIG(*)
FROM #HD h JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
WHERE ISNULL(h.MaHV, -1) <> tk.MaHV OR h.NgayLap < dv.NgayDoi OR h.NgayVN > dv.HanSuDung;
INSERT @KiemTra SELECT N'V03 Voucher dùng cho hơn một hóa đơn', COUNT_BIG(*)
FROM (SELECT MaDoi FROM #HD WHERE MaDoi IS NOT NULL GROUP BY MaDoi HAVING COUNT(*) > 1) x;
INSERT @KiemTra SELECT N'V04 HanSuDung ≠ ngày đổi (VN) + số ngày hiệu lực; giá trị ≠ ưu đãi', COUNT_BIG(*)
FROM dbo.DOI_VOUCHER dv JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
WHERE dv.HanSuDung <> DATEADD(DAY, u.SoNgayHieuLuc, CONVERT(DATE, DATEADD(HOUR, 7, dv.NgayDoi)))
   OR dv.GiaTriGiam <> u.GiaTriGiam;

-- ---------- 4. Điểm Loyalty (BR-LOY01/02, RB-ATT-15) ----------
INSERT @KiemTra SELECT N'L01 Hội viên không có đúng một tài khoản Loyalty', COUNT_BIG(*)
FROM dbo.HOI_VIEN hv WHERE (SELECT COUNT(*) FROM dbo.TAI_KHOAN_LOYALTY tk WHERE tk.MaHV = hv.MaHV) <> 1;
INSERT @KiemTra SELECT N'L02 Hóa đơn có hội viên thiếu/sai dòng CongDiem (FLOOR(ThanhTien/1000), đúng TK, đúng giờ)', COUNT_BIG(*)
FROM #HD h
JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = h.MaHV
LEFT JOIN #LS ls ON ls.MaHD = h.MaHD
WHERE ls.MaLSTD IS NULL OR ls.LoaiBienDong <> N'CongDiem' OR ls.MaTK <> tk.MaTK
   OR ls.SoDiem <> FLOOR(h.ThanhTien / 1000) OR ls.ThoiGian <> h.NgayLap;
INSERT @KiemTra SELECT N'L03 Hóa đơn vãng lai có dòng tích điểm', COUNT_BIG(*)
FROM #HD h JOIN #LS ls ON ls.MaHD = h.MaHD WHERE h.MaHV IS NULL;
INSERT @KiemTra SELECT N'L04 Lượt đổi thiếu/sai dòng TruDiem', COUNT_BIG(*)
FROM dbo.DOI_VOUCHER dv JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
LEFT JOIN #LS ls ON ls.MaDoi = dv.MaDoi
WHERE ls.MaLSTD IS NULL OR ls.SoDiem <> u.DiemCanDoi OR ls.MaTK <> dv.MaTK OR ls.ThoiGian <> dv.NgayDoi;
INSERT @KiemTra SELECT N'L05 Số dư điểm âm tại một thời điểm', COUNT_BIG(*) FROM #LS WHERE SoDu < 0;
INSERT @KiemTra SELECT N'L06 DiemHienTai khác tổng lịch sử', COUNT_BIG(*)
FROM dbo.TAI_KHOAN_LOYALTY tk
LEFT JOIN (SELECT MaTK, SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN CONVERT(BIGINT, SoDiem) ELSE -CONVERT(BIGINT, SoDiem) END) AS Diem
           FROM #LS GROUP BY MaTK) d ON d.MaTK = tk.MaTK
WHERE tk.DiemHienTai <> ISNULL(d.Diem, 0);

-- ---------- 5. Chi tiêu tháng và hạng (BR-LOY04/05, KB3) ----------
INSERT @KiemTra SELECT N'H01 CHI_TIEU_THANG_HOI_VIEN khác tổng ThanhTien theo tháng VN', COUNT_BIG(*)
FROM dbo.CHI_TIEU_THANG_HOI_VIEN c
FULL JOIN (SELECT MaHV, YEAR(NgayVN) AS Nam, MONTH(NgayVN) AS Thang, SUM(ThanhTien) AS Tong
           FROM #HD WHERE MaHV IS NOT NULL GROUP BY MaHV, YEAR(NgayVN), MONTH(NgayVN)) t
  ON t.MaHV = c.MaHV AND t.Nam = c.Nam AND t.Thang = c.Thang
WHERE ISNULL(c.TongChiTieu, -1) <> ISNULL(t.Tong, -1);
INSERT @KiemTra SELECT N'H02 Hạng hiện tại khác hạng tính tại đêm DenNgay', COUNT_BIG(*)
FROM #HangTinh WHERE MaHang <> HangTinh;
INSERT @KiemTra SELECT N'H03 Lịch sử hạng không liền mạch hoặc không khớp hạng hiện tại', COUNT_BIG(*)
FROM (
    SELECT l.MaTK, l.MaHangCu, l.MaHangMoi,
           LAG(l.MaHangMoi, 1, @Silver) OVER (PARTITION BY l.MaTK ORDER BY l.NgayDoiHang, l.MaLSH) AS MoiTruoc,
           ROW_NUMBER() OVER (PARTITION BY l.MaTK ORDER BY l.NgayDoiHang DESC, l.MaLSH DESC) AS CuoiCung
    FROM dbo.LICH_SU_THAY_DOI_HANG l) x
JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = x.MaTK
WHERE x.MaHangCu <> x.MoiTruoc OR (x.CuoiCung = 1 AND x.MaHangMoi <> tk.MaHang);
INSERT @KiemTra SELECT N'H04 Tài khoản không còn Silver nhưng không có lịch sử đổi hạng', COUNT_BIG(*)
FROM dbo.TAI_KHOAN_LOYALTY tk
WHERE tk.MaHang <> @Silver AND NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_THAY_DOI_HANG l WHERE l.MaTK = tk.MaTK);
INSERT @KiemTra SELECT N'H05 Đổi hạng không vào 00:00 VN hoặc ngoài cửa sổ job', COUNT_BIG(*)
FROM dbo.LICH_SU_THAY_DOI_HANG
WHERE CONVERT(TIME(0), DATEADD(HOUR, 7, NgayDoiHang)) <> '00:00:00'
   OR CONVERT(DATE, DATEADD(HOUR, 7, NgayDoiHang)) <= @TuNgay
   OR CONVERT(DATE, DATEADD(HOUR, 7, NgayDoiHang)) > @DenNgay;

-- ---------- 6. Kho (BR-INV) ----------
INSERT @KiemTra SELECT N'K01 TON_KHO khác nhập + điều chỉnh − bán', COUNT_BIG(*)
FROM dbo.TON_KHO tk
FULL JOIN (SELECT MaCN, MaSP, SUM(SL) AS Ton FROM (
               SELECT pk.MaCN, ct.MaSP, ct.SoLuong AS SL FROM dbo.PHIEU_KHO pk JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
               UNION ALL
               SELECT h.MaCN, ct.MaSP, -ct.SoLuong FROM #HD h JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = h.MaHD WHERE ct.MaSP IS NOT NULL) x
           GROUP BY MaCN, MaSP) t ON t.MaCN = tk.MaCN AND t.MaSP = tk.MaSP
WHERE ISNULL(tk.SoLuongTon, 0) <> ISNULL(t.Ton, 0);
INSERT @KiemTra SELECT N'K02 Phiếu Nhập có số lượng ≤ 0 hoặc Điều chỉnh thiếu lý do', COUNT_BIG(*)
FROM dbo.PHIEU_KHO pk JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
WHERE (pk.LoaiPhieu = N'Nhap' AND ct.SoLuong <= 0) OR (pk.LoaiPhieu = N'DieuChinh' AND pk.LyDo IS NULL);
INSERT @KiemTra SELECT N'K03 Phiếu kho do người không phải NV bán hàng của CN tại ngày lập', COUNT_BIG(*)
FROM dbo.PHIEU_KHO pk
WHERE NOT EXISTS (SELECT 1 FROM #CongTac c WHERE c.MaNV = pk.MaNV AND c.MaCN = pk.MaCN AND c.VaiTro = 'BanHang'
                  AND c.NgayBatDau <= CONVERT(DATE, DATEADD(HOUR, 7, pk.NgayLap))
                  AND (c.NgayKetThuc IS NULL OR c.NgayKetThuc >= CONVERT(DATE, DATEADD(HOUR, 7, pk.NgayLap))));
-- Tồn cuối mỗi ngày (sau mọi phiếu và hóa đơn trong ngày VN) không âm. Vì phiếu nhập trong ngày lập
-- trước giờ mở bán và đúng bằng lượng bán, tồn tại mọi thời điểm trong ngày cũng không âm.
INSERT @KiemTra SELECT N'K04 Tồn cuối ngày âm tại một chi nhánh/sản phẩm', COUNT_BIG(*)
FROM (
    SELECT SUM(SUM(x.SL)) OVER (PARTITION BY x.MaCN, x.MaSP ORDER BY x.NgayVN ROWS UNBOUNDED PRECEDING) AS Ton
    FROM (
        SELECT pk.MaCN, ct.MaSP, CONVERT(DATE, DATEADD(HOUR, 7, pk.NgayLap)) AS NgayVN, ct.SoLuong AS SL
        FROM dbo.PHIEU_KHO pk JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
        UNION ALL
        SELECT h.MaCN, ct.MaSP, h.NgayVN, -ct.SoLuong FROM #HD h JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = h.MaHD
        WHERE ct.MaSP IS NOT NULL) x
    GROUP BY x.MaCN, x.MaSP, x.NgayVN) y
WHERE y.Ton < 0;

SELECT TieuChi, SoLoi FROM @KiemTra ORDER BY STT;

-- ---------- Kết quả 2: số dòng ----------
SELECT N'HOA_DON' AS Bang, COUNT_BIG(*) AS SoDong FROM dbo.HOA_DON
UNION ALL SELECT N'CHI_TIET_HOA_DON', COUNT_BIG(*) FROM dbo.CHI_TIET_HOA_DON
UNION ALL SELECT N'DOI_VOUCHER', COUNT_BIG(*) FROM dbo.DOI_VOUCHER
UNION ALL SELECT N'LICH_SU_TICH_DIEM', COUNT_BIG(*) FROM dbo.LICH_SU_TICH_DIEM
UNION ALL SELECT N'TAI_KHOAN_LOYALTY', COUNT_BIG(*) FROM dbo.TAI_KHOAN_LOYALTY
UNION ALL SELECT N'LICH_SU_THAY_DOI_HANG', COUNT_BIG(*) FROM dbo.LICH_SU_THAY_DOI_HANG
UNION ALL SELECT N'CHI_TIEU_THANG_HOI_VIEN', COUNT_BIG(*) FROM dbo.CHI_TIEU_THANG_HOI_VIEN
UNION ALL SELECT N'PHIEU_KHO', COUNT_BIG(*) FROM dbo.PHIEU_KHO
UNION ALL SELECT N'CHI_TIET_PHIEU_KHO', COUNT_BIG(*) FROM dbo.CHI_TIET_PHIEU_KHO
UNION ALL SELECT N'TON_KHO', COUNT_BIG(*) FROM dbo.TON_KHO;

-- ---------- Kết quả 3: hóa đơn theo tháng VN × loại ----------
SELECT YEAR(NgayVN) AS Nam, MONTH(NgayVN) AS Thang, Loai, COUNT_BIG(*) AS SoHoaDon,
       SUM(TongTien) AS TongTien, SUM(GiamGia) AS GiamGia, SUM(ThanhTien) AS ThanhTien,
       SUM(CASE WHEN MaHV IS NULL THEN 1 ELSE 0 END) AS SoVangLai, SUM(CASE WHEN MaDoi IS NOT NULL THEN 1 ELSE 0 END) AS SoDungVoucher
FROM #HD GROUP BY YEAR(NgayVN), MONTH(NgayVN), Loai ORDER BY Nam, Thang, Loai;

-- ---------- Kết quả 4: hóa đơn theo chi nhánh × loại ----------
SELECT MaCN, Loai, COUNT_BIG(*) AS SoHoaDon, SUM(ThanhTien) AS ThanhTien
FROM #HD GROUP BY MaCN, Loai ORDER BY MaCN, Loai;

-- ---------- Kết quả 5: phân bố hạng hiện tại, lượt đổi hạng, voucher ----------
SELECT hg.TenHang, COUNT_BIG(tk.MaTK) AS SoTaiKhoan
FROM dbo.HANG_HOI_VIEN hg LEFT JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHang = hg.MaHang
GROUP BY hg.TenHang, hg.ChiTieuTu ORDER BY hg.ChiTieuTu;
SELECT c.TenHang AS HangCu, m.TenHang AS HangMoi, COUNT_BIG(*) AS SoLan
FROM dbo.LICH_SU_THAY_DOI_HANG l JOIN dbo.HANG_HOI_VIEN c ON c.MaHang = l.MaHangCu JOIN dbo.HANG_HOI_VIEN m ON m.MaHang = l.MaHangMoi
GROUP BY c.TenHang, m.TenHang, c.ChiTieuTu, m.ChiTieuTu ORDER BY c.ChiTieuTu, m.ChiTieuTu;
SELECT u.TenUuDai, COUNT_BIG(dv.MaDoi) AS SoLuotDoi,
       SUM(CASE WHEN h.MaHD IS NOT NULL THEN 1 ELSE 0 END) AS DaDung,
       SUM(CASE WHEN h.MaHD IS NULL AND dv.HanSuDung < @DenNgay THEN 1 ELSE 0 END) AS HetHanChuaDung,
       SUM(CASE WHEN h.MaHD IS NULL AND dv.HanSuDung >= @DenNgay THEN 1 ELSE 0 END) AS ConHanChuaDung,
       SUM(CASE WHEN h.GiamGia = h.TongTien THEN 1 ELSE 0 END) AS GiamHetTienHang
FROM dbo.UU_DAI_VOUCHER u LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaUuDai = u.MaUuDai
LEFT JOIN #HD h ON h.MaDoi = dv.MaDoi
GROUP BY u.TenUuDai, u.DiemCanDoi ORDER BY u.DiemCanDoi;
