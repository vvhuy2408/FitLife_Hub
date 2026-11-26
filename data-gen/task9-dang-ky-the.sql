-- Bước 2. Quyên điền task9_huy.HoaDon(STT,MaHD) từ hóa đơn thực của lần nạp.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @CsdlThu SYSNAME=NULL;
IF @CsdlThu IS NULL OR @CsdlThu<>DB_NAME() OR DB_ID()<=4 OR @@TRANCOUNT<>0
 THROW 59020,N'Xác nhận CSDL thử, ngoài transaction.',1;
IF EXISTS(SELECT 1 FROM task9_huy.DangKy) OR EXISTS(SELECT 1 FROM dbo.THE_HOI_VIEN WHERE MaQR LIKE 'T9-HUY-%')
 THROW 59021,N'Đã nạp đăng ký/thẻ. Không chạy lặp.',1;
-- Kiểm tra toàn bộ hóa đơn, chi tiết và chủ; không chỉ kiểm FK.
-- Gom chi tiết một lần, tránh quét toàn bảng cho từng hóa đơn ở bộ lớn.
SELECT ct.MaHD,COUNT_BIG(*) SoDong,MIN(ct.MaGoi) MaGoi,MIN(ct.SoLuong) SoLuong,
 SUM(CONVERT(DECIMAL(38,0),ct.SoLuong)*ct.DonGia) TongTien INTO #ChiTiet
FROM dbo.CHI_TIET_HOA_DON ct JOIN task9_huy.HoaDon m ON m.MaHD=ct.MaHD GROUP BY ct.MaHD;
CREATE UNIQUE CLUSTERED INDEX IX_ChiTiet ON #ChiTiet(MaHD);
IF (SELECT COUNT(*) FROM task9_huy.HoaDon)<>(SELECT COUNT(*) FROM task9_huy.YeuCauHoaDon)
 OR EXISTS(SELECT 1 FROM task9_huy.YeuCauHoaDon y
 LEFT JOIN task9_huy.HoaDon m ON m.STT=y.STT LEFT JOIN dbo.HOA_DON hd ON hd.MaHD=m.MaHD
 LEFT JOIN dbo.HOI_VIEN hv ON hv.MaHV=y.MaHV LEFT JOIN #ChiTiet ct ON ct.MaHD=hd.MaHD
 WHERE hd.MaHD IS NULL OR hd.MaHV<>y.MaHV OR hd.MaHV IS NULL OR hd.MaCN<>y.MaCN
 OR hd.NgayLap<>y.NgayLapUTC OR hd.NgayLap<hv.NgayDangKy
 OR ct.MaHD IS NULL OR ct.SoDong<>1 OR ct.MaGoi IS NULL OR ct.MaGoi<>y.MaGoi OR ct.SoLuong<>1 OR hd.TongTien<>ct.TongTien)
 THROW 59022,N'Thiếu hoặc sai hóa đơn gói bàn giao. Không tạo đăng ký giả.',1;
BEGIN TRY
 BEGIN TRANSACTION;
 MERGE dbo.DANG_KY_GOI AS target
 USING (SELECT y.*,hd.MaHD,g.LoaiGoi,g.ThoiHanThang,g.SoBuoiPT FROM task9_huy.YeuCauHoaDon y
 JOIN task9_huy.HoaDon hd ON hd.STT=y.STT JOIN dbo.GOI_DICH_VU g ON g.MaGoi=y.MaGoi) src ON 1=0
 WHEN NOT MATCHED THEN INSERT(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,NgayHetHan,SoBuoiTong,SoBuoiConLai,TrangThai)
 VALUES(src.MaHV,src.MaGoi,src.MaHD,CASE WHEN src.LoaiGoi=N'GoiPT' THEN src.MaCN END,src.NgayLapUTC,src.NgayBatDau,
 CASE WHEN src.LoaiGoi=N'TronGoi' THEN DATEADD(MONTH,src.ThoiHanThang,src.NgayBatDau) END,
 src.SoBuoiPT,src.SoBuoiPT,src.TrangThai)
 OUTPUT src.STT,inserted.MaDK INTO task9_huy.DangKy;
 INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,NgayKichHoat,TrangThai)
 SELECT h.MaHV,CONCAT('T9-HUY-',h.STT),MIN(y.NgayLapUTC),N'DangHoatDong'
 FROM task9_huy.HoiVien h JOIN task9_huy.YeuCauHoaDon y ON y.MaHV=h.MaHV GROUP BY h.STT,h.MaHV;
 COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
SELECT y.STT,m.MaDK,y.MaHV,y.MaGoi,y.MaCN,y.NgayBatDau,dk.SoBuoiTong,dk.SoBuoiConLai
FROM task9_huy.DangKy m JOIN task9_huy.YeuCauHoaDon y ON y.STT=m.STT
JOIN dbo.DANG_KY_GOI dk ON dk.MaDK=m.MaDK JOIN dbo.GOI_DICH_VU g ON g.MaGoi=y.MaGoi
WHERE g.LoaiGoi=N'GoiPT' ORDER BY y.STT;
