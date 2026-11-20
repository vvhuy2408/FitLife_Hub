-- CHỈ cho runner cô lập; không phải dữ liệu bàn giao hóa đơn/Loyalty của Quyên.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() NOT LIKE 'FitLife_Task9_Huy[_]%' OR @@TRANCOUNT<>0
 THROW 59010,N'Fixture hóa đơn chỉ dùng trong CSDL runner mới.',1;
BEGIN TRY
 BEGIN TRANSACTION;
 IF EXISTS(SELECT 1 FROM task9_huy.HoaDon) THROW 59011,N'Đã có ánh xạ hóa đơn.',1;
 MERGE dbo.HOA_DON AS target
 USING (SELECT y.*,g.GiaTien FROM task9_huy.YeuCauHoaDon y JOIN dbo.GOI_DICH_VU g ON g.MaGoi=y.MaGoi) src
 ON 1=0
 WHEN NOT MATCHED THEN INSERT (NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
 VALUES(src.NgayLapUTC,src.MaHV,NULL,src.MaCN,N'Online',N'VNPay',src.GiaTien,0)
 OUTPUT src.STT,inserted.MaHD INTO task9_huy.HoaDon;
 INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,MaSP,SoLuong,DonGia)
 SELECT hd.MaHD,y.MaGoi,NULL,1,g.GiaTien FROM task9_huy.HoaDon hd
 JOIN task9_huy.YeuCauHoaDon y ON y.STT=hd.STT JOIN dbo.GOI_DICH_VU g ON g.MaGoi=y.MaGoi;
 COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
