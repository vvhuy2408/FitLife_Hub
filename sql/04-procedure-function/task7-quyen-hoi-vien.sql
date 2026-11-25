-- Task 7 Huy. DBA ánh xạ database-user SID, không nhận mã người gọi từ client.
-- Không tạo login/user, không EXECUTE AS OWNER. Shared login cần xác thực ở API.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
IF SCHEMA_ID(N'hv_api') IS NULL EXEC(N'CREATE SCHEMA hv_api AUTHORIZATION dbo');
IF (SELECT principal_id FROM sys.schemas WHERE name=N'hv_api')<>DATABASE_PRINCIPAL_ID(N'dbo')
 THROW 59400,N'hv_api phải thuộc dbo.',1;
IF OBJECT_ID(N'dbo.HV_DANH_TINH_SQL',N'U') IS NULL
 CREATE TABLE dbo.HV_DANH_TINH_SQL(
  PrincipalSid VARBINARY(85) PRIMARY KEY,Loai VARCHAR(12) NOT NULL,
  MaHV INT NULL REFERENCES dbo.HOI_VIEN(MaHV),MaNV INT NULL REFERENCES dbo.NHAN_SU(MaNV),
  MaThietBi INT NULL REFERENCES dbo.THIET_BI(MaThietBi),
  CONSTRAINT CK_HV_DANH_TINH_SQL CHECK(
   (Loai='HoiVien' AND MaHV IS NOT NULL AND MaNV IS NULL AND MaThietBi IS NULL) OR
   (Loai='NhanVien' AND MaHV IS NULL AND MaNV IS NOT NULL AND MaThietBi IS NULL) OR
   (Loai='Cong' AND MaHV IS NULL AND MaNV IS NULL AND MaThietBi IS NOT NULL)));
IF DATABASE_PRINCIPAL_ID(N'flh_task7_hoi_vien') IS NULL CREATE ROLE flh_task7_hoi_vien AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_task7_le_tan') IS NULL CREATE ROLE flh_task7_le_tan AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_task7_quan_ly_hoi_vien') IS NULL CREATE ROLE flh_task7_quan_ly_hoi_vien AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_task7_cong') IS NULL CREATE ROLE flh_task7_cong AUTHORIZATION dbo;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_DanhTinh
 @Loai VARCHAR(12),@MaHV INT=NULL OUTPUT,@MaNV INT=NULL OUTPUT,@MaCN INT=NULL OUTPUT,
 @VaiTro NVARCHAR(50)=NULL OUTPUT,@MaThietBi INT=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
 SELECT @MaHV=NULL,@MaNV=NULL,@MaCN=NULL,@VaiTro=NULL,@MaThietBi=NULL;
 SELECT @MaHV=a.MaHV,@MaNV=a.MaNV,@MaThietBi=a.MaThietBi FROM dbo.HV_DANH_TINH_SQL a
 JOIN sys.database_principals p ON p.sid=a.PrincipalSid WHERE p.principal_id=USER_ID() AND a.Loai=@Loai;
 IF @MaHV IS NULL AND @MaNV IS NULL AND @MaThietBi IS NULL THROW 59401,N'User chưa được ánh xạ đúng danh tính.',1;
 IF @Loai='NhanVien'
 BEGIN
  DECLARE @Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
  SELECT @VaiTro=cv.TenCV FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU cv ON cv.MaChucVu=n.MaChucVu WHERE n.MaNV=@MaNV AND n.NgayVaoLam<=@Ngay;
  IF @VaiTro IS NULL OR @VaiTro NOT IN(N'LeTan',N'QuanLy',N'GiamDoc') THROW 59402,N'Sai chức vụ.',1;
  SELECT @MaCN=MIN(MaCN) FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=@MaNV AND NgayBatDau<=@Ngay
   AND (NgayKetThuc IS NULL OR NgayKetThuc>=@Ngay) HAVING COUNT(*)=1;
  IF @MaCN IS NULL THROW 59403,N'Cần đúng một nơi công tác hiện hành.',1;
 END;
 IF @Loai='Cong'
 BEGIN
  SELECT @MaCN=MaCN FROM dbo.THIET_BI WHERE MaThietBi=@MaThietBi AND Loai=N'ThietBiCong';
  IF @MaCN IS NULL THROW 59404,N'Danh tính thiết bị không phải cổng.',1;
 END;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_DangKyHoiVien
 @HoTen NVARCHAR(100),@SDT VARCHAR(15),@CCCD VARCHAR(20),@NgaySinh DATE,@GioiTinh NVARCHAR(10),@Email VARCHAR(100)=NULL,@MaHV INT=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @NV INT,@CN INT,@Role NVARCHAR(50); EXEC hv_api.sp_DanhTinh @Loai='NhanVien',@MaNV=@NV OUTPUT,@MaCN=@CN OUTPUT,@VaiTro=@Role OUTPUT; IF @Role<>N'LeTan' THROW 59405,N'Chỉ lễ tân đăng ký hội viên.',1;
 EXEC dbo.sp_DangKyHoiVien @HoTen=@HoTen,@SDT=@SDT,@CCCD=@CCCD,@NgaySinh=@NgaySinh,@GioiTinh=@GioiTinh,@MaCN=@CN,@MaNV=@NV,@Email=@Email,@MaHV=@MaHV OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_QuanLyTheHoiVien
 @MaHV INT,@ThaoTac VARCHAR(10),@MaThe INT=NULL,@MaTheMoi INT=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @NV INT,@CN INT,@Role NVARCHAR(50); EXEC hv_api.sp_DanhTinh @Loai='NhanVien',@MaNV=@NV OUTPUT,@MaCN=@CN OUTPUT,@VaiTro=@Role OUTPUT; IF @Role<>N'LeTan' THROW 59405,N'Chỉ lễ tân quản lý thẻ.',1;
 EXEC dbo.sp_QuanLyTheHoiVien @MaHV=@MaHV,@ThaoTac=@ThaoTac,@MaThe=@MaThe,@MaTheMoi=@MaTheMoi OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_TraCuuTinhTrangGoi
 @MaHV INT=NULL,@SDT VARCHAR(15)=NULL,@CCCD VARCHAR(20)=NULL,@MaQR VARCHAR(255)=NULL,@MaThe INT=NULL
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @NV INT,@CN INT,@Role NVARCHAR(50); EXEC hv_api.sp_DanhTinh @Loai='NhanVien',@MaNV=@NV OUTPUT,@MaCN=@CN OUTPUT,@VaiTro=@Role OUTPUT; IF @Role<>N'LeTan' THROW 59405,N'Chỉ lễ tân tra cứu định danh toàn chuỗi.',1;
 EXEC dbo.sp_TraCuuTinhTrangGoi @MaHV=@MaHV,@SDT=@SDT,@CCCD=@CCCD,@MaQR=@MaQR,@MaThe=@MaThe;
END;
GO
-- Kết quả sơ bộ của Quyên; chọn MaHV rồi gọi tra cứu chi tiết đúng một định danh.
CREATE OR ALTER PROCEDURE hv_api.sp_TimHoiVienTheoTen @TuKhoa NVARCHAR(100)
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @NV INT,@CN INT,@Role NVARCHAR(50);
 EXEC hv_api.sp_DanhTinh @Loai='NhanVien',@MaNV=@NV OUTPUT,@MaCN=@CN OUTPUT,@VaiTro=@Role OUTPUT;
 IF @Role<>N'LeTan' THROW 59405,N'Chỉ lễ tân tìm hội viên theo tên.',1;
 EXEC dbo.sp_TimHoiVienBanGoi @TuKhoa=@TuKhoa;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_DanhSachCheckInTheoGio
 @NgayVN DATE,@TuGio INT=0,@DenGio INT=24,@MaCN INT=NULL
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @NV INT,@CN INT,@Role NVARCHAR(50); EXEC hv_api.sp_DanhTinh @Loai='NhanVien',@MaNV=@NV OUTPUT,@MaCN=@CN OUTPUT,@VaiTro=@Role OUTPUT; IF @Role NOT IN(N'QuanLy',N'GiamDoc') THROW 59405,N'Chỉ quản lý xem check-in.',1; IF @Role<>N'GiamDoc' AND @MaCN IS NOT NULL AND @MaCN<>@CN THROW 59406,N'Không có quyền chi nhánh khác.',1; IF @MaCN IS NULL SET @MaCN=@CN;
 EXEC dbo.sp_DanhSachCheckInTheoGio @MaCN=@MaCN,@NgayVN=@NgayVN,@TuGio=@TuGio,@DenGio=@DenGio;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_HoiVienCanChamSoc
 @MaCN INT=NULL
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @NV INT,@CN INT,@Role NVARCHAR(50); EXEC hv_api.sp_DanhTinh @Loai='NhanVien',@MaNV=@NV OUTPUT,@MaCN=@CN OUTPUT,@VaiTro=@Role OUTPUT; IF @Role NOT IN(N'QuanLy',N'GiamDoc') THROW 59405,N'Chỉ quản lý xem chăm sóc hội viên.',1; IF @Role<>N'GiamDoc' BEGIN IF @MaCN IS NOT NULL AND @MaCN<>@CN THROW 59406,N'Không có quyền chi nhánh khác.',1; SET @MaCN=@CN; END;
 EXEC dbo.sp_HoiVienCanChamSoc @MaCN=@MaCN;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_XemGoiCuaToi

AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @HV INT; EXEC hv_api.sp_DanhTinh @Loai='HoiVien',@MaHV=@HV OUTPUT;
 EXEC dbo.sp_TraCuuTinhTrangGoi @MaHV=@HV;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_XemLichSuHoiVien
 @TuNgayVN DATE,@DenNgayVN DATE
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @HV INT; EXEC hv_api.sp_DanhTinh @Loai='HoiVien',@MaHV=@HV OUTPUT;
 EXEC dbo.sp_XemLichSuHoiVien @MaHV=@HV,@TuNgayVN=@TuNgayVN,@DenNgayVN=@DenNgayVN;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_DatLichHenSpa
 @MaHD INT,@MaKTV INT,@MaChuyenMon INT,@NgayHen DATE,@MaCa INT,@MaLichSpa INT=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @HV INT; EXEC hv_api.sp_DanhTinh @Loai='HoiVien',@MaHV=@HV OUTPUT;
 EXEC dbo.sp_DatLichHenSpa @MaHV=@HV,@MaHD=@MaHD,@MaKTV=@MaKTV,@MaChuyenMon=@MaChuyenMon,@NgayHen=@NgayHen,@MaCa=@MaCa,@MaLichSpa=@MaLichSpa OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_HuyLichHenSpa
 @MaLichSpa INT
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @HV INT; EXEC hv_api.sp_DanhTinh @Loai='HoiVien',@MaHV=@HV OUTPUT;
 EXEC dbo.sp_HuyLichHenSpa @MaHV=@HV,@MaLichSpa=@MaLichSpa;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_XemLichSpaHoiVien
 @TuNgay DATE,@DenNgay DATE
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @HV INT; EXEC hv_api.sp_DanhTinh @Loai='HoiVien',@MaHV=@HV OUTPUT;
 EXEC dbo.sp_XemLichSpaHoiVien @MaHV=@HV,@TuNgay=@TuNgay,@DenNgay=@DenNgay;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_TraCuuCaSpa
 @MaCN INT,@MaChuyenMon INT,@NgayHen DATE
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @HV INT; EXEC hv_api.sp_DanhTinh @Loai='HoiVien',@MaHV=@HV OUTPUT;
 EXEC dbo.sp_TraCuuCaSpa @MaCN=@MaCN,@MaChuyenMon=@MaChuyenMon,@NgayHen=@NgayHen;
END;
GO
CREATE OR ALTER PROCEDURE hv_api.sp_CheckIn
 @MaQR VARCHAR(255)
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @Gate INT; EXEC hv_api.sp_DanhTinh @Loai='Cong',@MaThietBi=@Gate OUTPUT;
 EXEC dbo.sp_KiemTraCheckIn @MaQR=@MaQR,@MaThietBi=@Gate;
END;
GO
GRANT EXECUTE ON OBJECT::hv_api.sp_DangKyHoiVien TO flh_task7_le_tan;
GRANT EXECUTE ON OBJECT::hv_api.sp_QuanLyTheHoiVien TO flh_task7_le_tan;
GRANT EXECUTE ON OBJECT::hv_api.sp_TraCuuTinhTrangGoi TO flh_task7_le_tan;
GRANT EXECUTE ON OBJECT::hv_api.sp_TimHoiVienTheoTen TO flh_task7_le_tan;
GRANT EXECUTE ON OBJECT::hv_api.sp_DanhSachCheckInTheoGio TO flh_task7_quan_ly_hoi_vien;
GRANT EXECUTE ON OBJECT::hv_api.sp_HoiVienCanChamSoc TO flh_task7_quan_ly_hoi_vien;
GRANT EXECUTE ON OBJECT::hv_api.sp_XemGoiCuaToi TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::hv_api.sp_XemLichSuHoiVien TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::hv_api.sp_DatLichHenSpa TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::hv_api.sp_HuyLichHenSpa TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::hv_api.sp_XemLichSpaHoiVien TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::hv_api.sp_TraCuuCaSpa TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::hv_api.sp_CheckIn TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HV_DANH_TINH_SQL TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOI_VIEN TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.THE_HOI_VIEN TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.GOI_DICH_VU TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_SU_CHECKIN TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.TAI_KHOAN_LOYALTY TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_DON TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_HOA_DON TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_SPA TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_DangKyHoiVien TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_QuanLyTheHoiVien TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuTinhTrangGoi TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_DanhSachCheckInTheoGio TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_HoiVienCanChamSoc TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichSuHoiVien TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichSpaHoiVien TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuCaSpa TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenSpa TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenSpa TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_KiemTraCheckIn TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TaoDangKyGoi TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_LapHoaDonGoi TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HV_DANH_TINH_SQL TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOI_VIEN TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.THE_HOI_VIEN TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.GOI_DICH_VU TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_SU_CHECKIN TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.TAI_KHOAN_LOYALTY TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_DON TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_HOA_DON TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_SPA TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_DangKyHoiVien TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_QuanLyTheHoiVien TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuTinhTrangGoi TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_DanhSachCheckInTheoGio TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_HoiVienCanChamSoc TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichSuHoiVien TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichSpaHoiVien TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuCaSpa TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenSpa TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenSpa TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_KiemTraCheckIn TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_TaoDangKyGoi TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_LapHoaDonGoi TO flh_task7_le_tan;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HV_DANH_TINH_SQL TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOI_VIEN TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.THE_HOI_VIEN TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.GOI_DICH_VU TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_SU_CHECKIN TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.TAI_KHOAN_LOYALTY TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_DON TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_HOA_DON TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_SPA TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_DangKyHoiVien TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_QuanLyTheHoiVien TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuTinhTrangGoi TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_DanhSachCheckInTheoGio TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_HoiVienCanChamSoc TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichSuHoiVien TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichSpaHoiVien TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuCaSpa TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenSpa TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenSpa TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_KiemTraCheckIn TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TaoDangKyGoi TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_LapHoaDonGoi TO flh_task7_quan_ly_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HV_DANH_TINH_SQL TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOI_VIEN TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.THE_HOI_VIEN TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.GOI_DICH_VU TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_SU_CHECKIN TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.TAI_KHOAN_LOYALTY TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_DON TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_HOA_DON TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_SPA TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_cong;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_DangKyHoiVien TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_QuanLyTheHoiVien TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuTinhTrangGoi TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_DanhSachCheckInTheoGio TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_HoiVienCanChamSoc TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichSuHoiVien TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichSpaHoiVien TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuCaSpa TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenSpa TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenSpa TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_KiemTraCheckIn TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_TaoDangKyGoi TO flh_task7_cong;
DENY EXECUTE ON OBJECT::dbo.sp_LapHoaDonGoi TO flh_task7_cong;
GO
DENY EXECUTE ON OBJECT::dbo.sp_TimHoiVienBanGoi TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TimHoiVienBanGoi TO flh_task7_le_tan;
DENY EXECUTE ON OBJECT::dbo.sp_TimHoiVienBanGoi TO flh_task7_quan_ly_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TimHoiVienBanGoi TO flh_task7_cong;
