/* Task 3: truy van THAM CHIEU chi doc cho RB-REL-01, khong phai procedure check-in.
   Khong mo cong/ghi log, khong cap quyen thiet bi, khong bao dam transaction dong thoi.
   Dien QR, thiet bi va moc UTC co dinh tu manifest du lieu TH01..TH04.
   Khong lay so do file nay de ket luan toan giao dich/cong dat 50 ms.
*/
DECLARE @MaQR VARCHAR(255) = 'T9-HUY-18306';
DECLARE @MaThietBi INT = 1;
DECLARE @ThoiDiemUTC DATETIME2(0) = '2026-11-01T03:00:00';
IF @MaQR IS NULL OR @MaThietBi IS NULL OR @ThoiDiemUTC IS NULL
    THROW 52010, N'Dien QR, thiet bi va moc UTC that cua tinh huong truoc khi chay.', 1;
DECLARE @NgayVN DATE = CONVERT(DATE,DATEADD(HOUR,7,@ThoiDiemUTC));
SELECT CONVERT(BIT,CASE WHEN EXISTS
(
    SELECT 1 FROM dbo.THE_HOI_VIEN th
    JOIN dbo.DANG_KY_GOI dk ON dk.MaHV=th.MaHV
    JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
    JOIN dbo.THIET_BI tb ON tb.MaThietBi=@MaThietBi
    WHERE th.MaQR=@MaQR AND th.TrangThai=N'DangHoatDong'
      AND tb.Loai=N'ThietBiCong' AND tb.TrangThai=N'DangHoatDong'
      AND dk.TrangThai=N'DangHoatDong' AND dk.NgayBatDau<=@NgayVN
      AND ((g.LoaiGoi=N'TronGoi' AND dk.NgayHetHan>=@NgayVN)
        OR (g.LoaiGoi=N'GoiPT' AND dk.MaCN=tb.MaCN AND dk.SoBuoiConLai>0))
) THEN 1 ELSE 0 END) AS DuDieuKienThamChieu;

