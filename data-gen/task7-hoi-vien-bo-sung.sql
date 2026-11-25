-- Seed bổ sung sau nap-task5-chung, CHỈ CSDL thử của runner Task 7 Huy.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() NOT LIKE 'FitLife_Task7_Huy[_]%' OR @@TRANCOUNT<>0
 THROW 59500,N'Seed minh chứng chỉ dùng trong CSDL runner cô lập.',1;
IF OBJECT_ID('dbo.T7_HUY_MAU','U') IS NOT NULL THROW 59501,N'Seed đã tồn tại.',1;
CREATE TABLE dbo.T7_HUY_MAU (Ten VARCHAR(40) PRIMARY KEY,Ma INT NOT NULL);
IF NOT EXISTS(SELECT 1 FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'VeSpaLe')
 INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,ThoiHanThang,SoBuoiPT,GiaTien) VALUES(N'T7-HUY Vé Spa',N'VeSpaLe',NULL,NULL,200000);
INSERT dbo.KY_THUAT_VIEN(MaKTV)
SELECT n.MaNV FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU cv ON cv.MaChucVu=n.MaChucVu
WHERE cv.TenCV=N'KTV_Spa' AND NOT EXISTS(SELECT 1 FROM dbo.KY_THUAT_VIEN k WHERE k.MaKTV=n.MaNV);
DECLARE @HV INT,@HV2 INT,@HD INT,@N INT,@PT INT,@Ca INT,@KTV INT,@CM INT;
EXEC dbo.sp_DangKyHoiVien N'T7 Huy A','0987000001','999700000001','20000101',N'Nam',1,49,NULL,@HV OUTPUT;
EXEC dbo.sp_DangKyHoiVien N'T7 Huy B','0987000002','999700000002','20000101',N'Nu',1,49,NULL,@HV2 OUTPUT;
INSERT dbo.T7_HUY_MAU VALUES('HV_A',@HV),('HV_B',@HV2);
DECLARE @Goi INT=(SELECT TOP(1) MaGoi FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'TronGoi' ORDER BY MaGoi);
DECLARE @DS dbo.DS_GOI_BAN;
INSERT @DS VALUES(@Goi,1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@DS,@MaCN=1,@MaNV=49,@MaHD=@HD OUTPUT,@SoDangKyTao=@N OUTPUT;
INSERT dbo.T7_HUY_MAU SELECT 'DK_A',MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=@HD;
EXEC dbo.sp_QuanLyTheHoiVien @HV,'CAP',NULL,@N OUTPUT;
INSERT dbo.T7_HUY_MAU VALUES('THE_A',@N);
-- B đã thanh toán gói PT và được cấp thẻ, chưa hoàn thành buổi.
DELETE FROM @DS;
INSERT @DS SELECT TOP(1) MaGoi,1 FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'GoiPT' ORDER BY MaGoi;
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV2,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@DS,@MaCN=1,@MaNV=49,@MaHD=@HD OUTPUT,@SoDangKyTao=@N OUTPUT;
INSERT dbo.T7_HUY_MAU SELECT 'DK_B',MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=@HD;
EXEC dbo.sp_QuanLyTheHoiVien @HV2,'CAP',NULL,@N OUTPUT;
INSERT dbo.T7_HUY_MAU VALUES('THE_B',@N);
-- Vé Spa qua thủ tục thanh toán thật của Quyên, không mô phỏng trực tiếp hóa đơn.
DELETE FROM @DS;
INSERT @DS SELECT TOP(1) MaGoi,1 FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'VeSpaLe' ORDER BY MaGoi;
DECLARE @i INT=1;
WHILE @i<=4
BEGIN
 EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@DS,@MaCN=1,@MaNV=49,@MaHD=@HD OUTPUT,@SoDangKyTao=@N OUTPUT;
 INSERT dbo.T7_HUY_MAU VALUES(CONCAT('VE_',@i),@HD);
 SET @i+=1;
END;
SELECT TOP(1) @KTV=k.MaKTV FROM dbo.KY_THUAT_VIEN k JOIN dbo.LICH_SU_DIEU_CHUYEN dc ON dc.MaNV=k.MaKTV
WHERE dc.MaCN=1 AND dc.NgayKetThuc IS NULL ORDER BY k.MaKTV;
SELECT TOP(1) @CM=MaChuyenMon FROM dbo.CHUYEN_MON ORDER BY MaChuyenMon;
INSERT dbo.KTV_CHUYEN_MON(MaKTV,MaChuyenMon) SELECT @KTV,MaChuyenMon FROM dbo.CHUYEN_MON cm
WHERE NOT EXISTS(SELECT 1 FROM dbo.KTV_CHUYEN_MON k WHERE k.MaKTV=@KTV AND k.MaChuyenMon=cm.MaChuyenMon);
SELECT TOP(1) @Ca=MaCa FROM dbo.CA_DAY ORDER BY GioBatDau;
INSERT dbo.T7_HUY_MAU VALUES('KTV',@KTV),('CM',@CM),('CA',@Ca);
SELECT m.Ten,m.Ma FROM dbo.T7_HUY_MAU m ORDER BY Ten;
