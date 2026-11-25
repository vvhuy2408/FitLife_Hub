-- Seed bàn giao cho Quyên: không phụ thuộc tiền tố tên CSDL hay IDENTITY cố định.
-- Điền mã đã có trong CSDL THỬ dùng chung; không nạp vào CSDL vận hành.
-- Không tự tạo KTV, phân công chuyên môn, user hoặc đổi dữ liệu nền của Mỹ.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @CsdlThu SYSNAME=NULL;
DECLARE @MaCN INT=NULL;
DECLARE @MaLeTan INT=NULL;
DECLARE @MaCNKhac INT=NULL;
DECLARE @MaLeTanKhac INT=NULL;
DECLARE @MaKTV INT=NULL;
DECLARE @MaChuyenMon INT=NULL;
DECLARE @MaCa INT=NULL;
DECLARE @MaGoiTron INT=NULL;
DECLARE @MaGoiPT INT=NULL;
DECLARE @MaGoiSpa INT=NULL;
DECLARE @BoSeed VARCHAR(50)='T7-HUY-TICH-HOP-V1';
DECLARE @Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())),@NgayHen DATE;
SET @NgayHen=DATEADD(DAY,2,@Ngay);
IF @CsdlThu IS NULL OR @CsdlThu<>DB_NAME() OR DB_ID()<=4 OR @@TRANCOUNT<>0
 THROW 59510,N'Điền đúng CSDL thử, ngoài transaction.',1;
IF @MaCN IS NULL OR @MaLeTan IS NULL OR @MaCNKhac IS NULL OR @MaLeTanKhac IS NULL
 OR @MaKTV IS NULL OR @MaChuyenMon IS NULL OR @MaCa IS NULL OR @MaGoiTron IS NULL OR @MaGoiPT IS NULL OR @MaGoiSpa IS NULL OR @MaCN=@MaCNKhac
 THROW 59511,N'Điền đủ mã nền thật; hai chi nhánh phải khác nhau.',1;
DECLARE @Config TABLE(Khoa VARCHAR(40) PRIMARY KEY,Ma INT);
INSERT @Config VALUES('CN',@MaCN),('CN_KHAC',@MaCNKhac),('LE_TAN',@MaLeTan),('LE_TAN_KHAC',@MaLeTanKhac),
 ('KTV',@MaKTV),('CM',@MaChuyenMon),('CA',@MaCa),('GOI_TRON',@MaGoiTron),('GOI_PT',@MaGoiPT),('GOI_SPA',@MaGoiSpa);
BEGIN TRY
 BEGIN TRANSACTION;
 -- Serialize hai lượt nạp cùng bộ seed. Lock thuộc transaction, không cần quyền server.
 DECLARE @Lock INT;
 EXEC @Lock=sys.sp_getapplock @Resource=@BoSeed,@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=10000;
 IF @Lock<0 THROW 59512,N'Chưa lấy được khóa bộ seed.',1;
 IF OBJECT_ID(N'dbo.T7_HUY_BAN_GIAO',N'U') IS NULL
  CREATE TABLE dbo.T7_HUY_BAN_GIAO(BoSeed VARCHAR(50) NOT NULL,Khoa VARCHAR(40) NOT NULL,Ma INT NOT NULL,
   CONSTRAINT PK_T7_HUY_BAN_GIAO PRIMARY KEY(BoSeed,Khoa));
 IF EXISTS(SELECT 1 FROM dbo.T7_HUY_BAN_GIAO WHERE BoSeed=@BoSeed)
 BEGIN
  IF EXISTS(SELECT Khoa,Ma FROM @Config EXCEPT SELECT Khoa,Ma FROM dbo.T7_HUY_BAN_GIAO WHERE BoSeed=@BoSeed)
   THROW 59513,N'Bộ seed đã nạp bằng cấu hình khác; không tự sửa dữ liệu.',1;
  IF (SELECT COUNT(*) FROM dbo.T7_HUY_BAN_GIAO WHERE BoSeed=@BoSeed)<>20
   THROW 59513,N'Manifest seed không đầy đủ.',1;
  COMMIT;
  SELECT Khoa,Ma FROM dbo.T7_HUY_BAN_GIAO WHERE BoSeed=@BoSeed ORDER BY Khoa;
  SELECT @BoSeed BoSeed,N'DA_CO_KHONG_NAP_LAI' TrangThai,@NgayHen NgayHenDeXuat;
  RETURN;
 END;
 IF EXISTS(SELECT 1 FROM (VALUES(@MaCN,@MaLeTan),(@MaCNKhac,@MaLeTanKhac)) v(CN,NV)
  WHERE NOT EXISTS(SELECT 1 FROM dbo.NHAN_SU n WITH(HOLDLOCK) JOIN dbo.CHUC_VU cv WITH(HOLDLOCK) ON cv.MaChucVu=n.MaChucVu
  JOIN dbo.LICH_SU_DIEU_CHUYEN dc WITH(HOLDLOCK) ON dc.MaNV=n.MaNV JOIN dbo.CHI_NHANH cn WITH(HOLDLOCK) ON cn.MaCN=dc.MaCN
  WHERE n.MaNV=v.NV AND cv.TenCV=N'LeTan' AND dc.MaCN=v.CN AND cn.TrangThai=N'HoatDong'
    AND dc.NgayBatDau<=@Ngay AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@Ngay)))
  THROW 59514,N'Lễ tân/chi nhánh không hợp lệ, cần mã Mỹ bàn giao.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.KY_THUAT_VIEN k WITH(UPDLOCK,HOLDLOCK)
  JOIN dbo.KTV_CHUYEN_MON km WITH(HOLDLOCK) ON km.MaKTV=k.MaKTV
  WHERE k.MaKTV=@MaKTV AND k.TrangThai=N'DangLamViec' AND km.MaChuyenMon=@MaChuyenMon)
  OR 1<>(SELECT COUNT(*) FROM dbo.LICH_SU_DIEU_CHUYEN WITH(HOLDLOCK) WHERE MaNV=@MaKTV AND MaCN=@MaCN
   AND NgayBatDau<=@NgayHen AND (NgayKetThuc IS NULL OR NgayKetThuc>=@NgayHen))
  THROW 59515,N'KTV cần đúng phân công dịch vụ/công tác tại ngày demo; phối hợp Mỹ.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.CA_DAY c JOIN dbo.CHI_NHANH cn ON cn.MaCN=@MaCN
  WHERE c.MaCa=@MaCa AND c.GioBatDau>=cn.GioMoCua AND c.GioKetThuc<=cn.GioDongCua)
  THROW 59516,N'Ca demo ngoài giờ chi nhánh.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.GOI_DICH_VU WHERE MaGoi=@MaGoiTron AND LoaiGoi=N'TronGoi')
 OR NOT EXISTS(SELECT 1 FROM dbo.GOI_DICH_VU WHERE MaGoi=@MaGoiPT AND LoaiGoi=N'GoiPT')
 OR NOT EXISTS(SELECT 1 FROM dbo.GOI_DICH_VU WHERE MaGoi=@MaGoiSpa AND LoaiGoi=N'VeSpaLe')
  THROW 59517,N'Mã gói không đúng loại.',1;
 DECLARE @Silver INT=(SELECT MaHang FROM dbo.HANG_HOI_VIEN WHERE TenHang=N'Silver' AND ChiTieuTu=0);
 IF @Silver IS NULL THROW 59518,N'Cần hạng Silver của Quyên.',1;
 IF EXISTS(SELECT 1 FROM dbo.HOI_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE SDT IN('0987200001','0987200002') OR CCCD IN('999720000001','999720000002'))
  THROW 59519,N'Trùng định danh seed. Không dùng lại hồ sơ không có manifest.',1;
 DECLARE @HV_A INT,@HV_B INT,@HD INT,@SoDK INT,@The INT;
 -- Hồ sơ/thẻ là dữ liệu fixture hợp lệ, không gọi SP quản lý transaction riêng bên trong.
 INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
 VALUES(N'T7 Huy tích hợp A','0987200001','999720000001',N'Nam','20000101',SYSUTCDATETIME(),@MaCN,@MaLeTan);
 SET @HV_A=CONVERT(INT,SCOPE_IDENTITY());
 INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
 VALUES(N'T7 Huy tích hợp B','0987200002','999720000002',N'Nu','20000101',SYSUTCDATETIME(),@MaCNKhac,@MaLeTanKhac);
 SET @HV_B=CONVERT(INT,SCOPE_IDENTITY());
 INSERT dbo.TAI_KHOAN_LOYALTY(MaHV,MaHang,DiemHienTai) VALUES(@HV_A,@Silver,0),(@HV_B,@Silver,0);
 INSERT dbo.T7_HUY_BAN_GIAO SELECT @BoSeed,Khoa,Ma FROM @Config;
 INSERT dbo.T7_HUY_BAN_GIAO VALUES(@BoSeed,'HV_A',@HV_A),(@BoSeed,'HV_B',@HV_B);
 DECLARE @DS dbo.DS_GOI_BAN;
 INSERT @DS VALUES(@MaGoiTron,1);
 EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV_A,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@DS,@MaCN=@MaCN,@MaNV=@MaLeTan,@MaHD=@HD OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
 INSERT dbo.T7_HUY_BAN_GIAO SELECT @BoSeed,'DK_A',MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=@HD;
 DELETE FROM @DS; INSERT @DS VALUES(@MaGoiPT,1);
 EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV_B,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@DS,@MaCN=@MaCNKhac,@MaNV=@MaLeTanKhac,@MaHD=@HD OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
 INSERT dbo.T7_HUY_BAN_GIAO SELECT @BoSeed,'DK_B',MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=@HD;
 INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,TrangThai) VALUES(@HV_A,CONVERT(VARCHAR(36),NEWID()),N'DangHoatDong');
 INSERT dbo.T7_HUY_BAN_GIAO VALUES(@BoSeed,'THE_A',CONVERT(INT,SCOPE_IDENTITY()));
 INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,TrangThai) VALUES(@HV_B,CONVERT(VARCHAR(36),NEWID()),N'DangHoatDong');
 INSERT dbo.T7_HUY_BAN_GIAO VALUES(@BoSeed,'THE_B',CONVERT(INT,SCOPE_IDENTITY()));
 DELETE FROM @DS; INSERT @DS VALUES(@MaGoiSpa,1);
 DECLARE @i INT=1;
 WHILE @i<=4
 BEGIN
  EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV_A,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@DS,@MaCN=@MaCN,@MaNV=@MaLeTan,@MaHD=@HD OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
  INSERT dbo.T7_HUY_BAN_GIAO VALUES(@BoSeed,CONCAT('VE_',@i),@HD);
  SET @i+=1;
 END;
 COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
SELECT Khoa,Ma FROM dbo.T7_HUY_BAN_GIAO WHERE BoSeed=@BoSeed ORDER BY Khoa;
SELECT @BoSeed BoSeed,N'DA_NAP' TrangThai,@NgayHen NgayHenDeXuat;
