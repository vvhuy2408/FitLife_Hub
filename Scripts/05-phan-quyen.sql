:ON ERROR EXIT
-- FitLife Hub: Quyền theo vai trò và quyền dịch vụ backend. SQL Server 2022, UTF-8.
USE [$(TenCsdl)];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO
IF DB_ID() <= 4 OR NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'FitLifeGoiBanGiao' AND value=N'20261208')
 THROW 61001,N'Chọn đúng CSDL đã cài bằng file 01 của bộ bàn giao.',1;
GO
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
GO
/*
 Task 7 / Quyên. Quyền SQL cho phân hệ Hóa đơn, Kho và Loyalty (SCRUM-82).
 Cài sau: Final.sql, sp-tao-dang-ky-goi-hoi-vien.sql (Huy), sp-thanh-toan-*.sql,
          task7-tra-cuu-ban-goi.sql, task7-kho-loyalty.sql.

 Hai cách gọi được hỗ trợ:
 1. Mỗi người dùng một database user (mô hình như phần PT của Vỹ).
    - DBA ánh xạ SID database user vào dbo.DANH_TINH_SQL và thêm user vào đúng role.
    - User chỉ gọi các thủ tục bọc trong schema hd_api. Thủ tục bọc tự lấy MaHV/MaNV/MaCN
      từ USER_ID(), không nhận mã người gọi từ tham số.
 2. API Node.js dùng một login dịch vụ (web demo Task 8).
    - Login dịch vụ thuộc role flh_api, được EXECUTE đúng các thủ tục nghiệp vụ dbo.
    - API phải lấy MaNV/MaCN/MaHV từ phiên đăng nhập đã xác thực, không lấy từ form.

 Không role nào được đọc/ghi trực tiếp bảng. Thủ tục bọc gọi thủ tục dbo qua ownership chain
 (schema hd_api và mọi đối tượng đều thuộc dbo), không dùng EXECUTE AS hay SQL động.
 Không tạo login/user thật. Role và bảng ánh xạ cài lại được nhiều lần.
 Mã lỗi: 5992x.

 Ghép với phần Vỹ (task7-quyen-pt.sql) ở đợt 27–29/11: hai bảng ánh xạ PT_DANH_TINH_SQL và
 DANH_TINH_SQL có thể gộp thành một; role hội viên/quản lý hai bên cần thống nhất tên.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF SCHEMA_ID(N'hd_api') IS NULL EXEC(N'CREATE SCHEMA hd_api AUTHORIZATION dbo;');
IF (SELECT principal_id FROM sys.schemas WHERE name = N'hd_api') <> DATABASE_PRINCIPAL_ID(N'dbo')
    THROW 59929, N'Schema hd_api phải thuộc dbo để giữ ownership chain.', 1;

IF OBJECT_ID(N'dbo.DANH_TINH_SQL', N'U') IS NULL
    CREATE TABLE dbo.DANH_TINH_SQL
    (
        PrincipalSid VARBINARY(85) NOT NULL CONSTRAINT PK_DANH_TINH_SQL PRIMARY KEY,
        MaHV         INT           NULL,
        MaNV         INT           NULL,
        CONSTRAINT FK_DANH_TINH_SQL_HOI_VIEN FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV),
        CONSTRAINT FK_DANH_TINH_SQL_NHAN_SU  FOREIGN KEY (MaNV) REFERENCES dbo.NHAN_SU (MaNV),
        CONSTRAINT CK_DANH_TINH_SQL_MotDanhTinh
            CHECK ((MaHV IS NOT NULL AND MaNV IS NULL) OR (MaHV IS NULL AND MaNV IS NOT NULL))
    );

IF DATABASE_PRINCIPAL_ID(N'flh_le_tan')      IS NULL CREATE ROLE flh_le_tan      AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_nv_ban_hang') IS NULL CREATE ROLE flh_nv_ban_hang AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_quan_ly')     IS NULL CREATE ROLE flh_quan_ly     AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_giam_doc')    IS NULL CREATE ROLE flh_giam_doc    AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_hoi_vien')    IS NULL CREATE ROLE flh_hoi_vien    AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_api')         IS NULL CREATE ROLE flh_api         AUTHORIZATION dbo;
GO

-- ============================================================
-- 1. Danh tính người gọi
-- ============================================================
-- Hội viên: @MaHV. Nhân sự: @MaNV, @TenCV và @MaCN là chi nhánh đang công tác hôm nay (UTC+7);
-- @MaCN NULL nếu không có kỳ công tác phủ hôm nay. Thủ tục bọc tự kiểm tra vai trò cần.
CREATE OR ALTER PROCEDURE hd_api.sp_DanhTinh
    @MaHV  INT          OUTPUT,
    @MaNV  INT          OUTPUT,
    @TenCV NVARCHAR(50) OUTPUT,
    @MaCN  INT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @MaHV = NULL, @MaNV = NULL, @TenCV = NULL, @MaCN = NULL;
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));

    SELECT @MaHV = a.MaHV, @MaNV = a.MaNV
    FROM dbo.DANH_TINH_SQL a
    JOIN sys.database_principals p ON p.sid = a.PrincipalSid
    WHERE p.principal_id = USER_ID();

    IF @MaHV IS NULL AND @MaNV IS NULL
        THROW 59921, N'Database user chưa được ánh xạ tới hội viên hoặc nhân sự.', 1;

    IF @MaNV IS NOT NULL
    BEGIN
        SELECT @TenCV = cv.TenCV
        FROM dbo.NHAN_SU ns
        JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
        WHERE ns.MaNV = @MaNV;

        SELECT @MaCN = MaCN FROM dbo.fn_CongTacNhanSu(@MaNV, @NgayVN);
    END;
END;
GO

-- Kiểm tra người gọi là nhân sự thuộc một trong các chức vụ cho phép.
-- @CanCongTac = 1: phải đang công tác tại một chi nhánh hôm nay.
CREATE OR ALTER PROCEDURE hd_api.sp_YeuCauNhanSu
    @DanhSachCV NVARCHAR(200),          -- ví dụ N'LeTan,NhanVienBanHang'
    @CanCongTac BIT,
    @MaNV       INT          OUTPUT,
    @TenCV      NVARCHAR(50) OUTPUT,
    @MaCN       INT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_DanhTinh @MaHV = @MaHV OUTPUT, @MaNV = @MaNV OUTPUT, @TenCV = @TenCV OUTPUT, @MaCN = @MaCN OUTPUT;

    IF @MaNV IS NULL
       OR NOT EXISTS (SELECT 1 FROM STRING_SPLIT(@DanhSachCV, N',') WHERE LTRIM(RTRIM(value)) = @TenCV)
        THROW 59922, N'Người gọi không có chức vụ được phép dùng chức năng này.', 1;

    IF @CanCongTac = 1 AND @MaCN IS NULL
        THROW 59923, N'Người gọi không đang công tác tại chi nhánh nào hôm nay.', 1;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_YeuCauHoiVien
    @MaHV INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_DanhTinh @MaHV = @MaHV OUTPUT, @MaNV = @MaNV OUTPUT, @TenCV = @TenCV OUTPUT, @MaCN = @MaCN OUTPUT;
    IF @MaHV IS NULL
        THROW 59924, N'Chức năng này chỉ dành cho hội viên.', 1;
END;
GO

-- ============================================================
-- 2. Lễ tân: bán gói, vé Spa, gia hạn tại quầy (CN02)
-- ============================================================
CREATE OR ALTER PROCEDURE hd_api.sp_TimHoiVienBanGoi
    @TuKhoa NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'LeTan', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_TimHoiVienBanGoi @TuKhoa = @TuKhoa;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_DanhSachGoiBan
    @LoaiGoi NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Danh mục gói công khai cho lễ tân và hội viên; quyền gọi do GRANT quyết định.
    EXEC dbo.sp_DanhSachGoiBan @LoaiGoi = @LoaiGoi;
END;
GO

-- Voucher của hội viên đang thanh toán: lễ tân (gói) hoặc nhân viên bán hàng (bán lẻ).
CREATE OR ALTER PROCEDURE hd_api.sp_VoucherDungDuocHoiVien
    @MaHV INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'LeTan,NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_VoucherDungDuoc @MaHV = @MaHV;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_DangKyCoTheGiaHanHoiVien
    @MaHV INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'LeTan', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_DangKyCoTheGiaHan @MaHV = @MaHV;
END;
GO

-- Chi nhánh và người lập lấy từ danh tính; thủ tục dbo kiểm tra lại chức vụ/công tác (59003, 59004).
CREATE OR ALTER PROCEDURE hd_api.sp_LapHoaDonGoiTaiQuay
    @MaHV         INT,
    @PhuongThucTT NVARCHAR(20),
    @DanhSachGoi  dbo.DS_GOI_BAN READONLY,
    @MaDoi        INT = NULL,
    @MaDKGiaHan   INT = NULL,
    @MaHD         INT = NULL OUTPUT,
    @SoDangKyTao  INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'LeTan', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_LapHoaDonGoi
        @MaHV = @MaHV, @KenhBan = N'TaiQuay', @PhuongThucTT = @PhuongThucTT,
        @DanhSachGoi = @DanhSachGoi, @MaCN = @MaCN, @MaNV = @MaNV,
        @MaDoi = @MaDoi, @MaDKGiaHan = @MaDKGiaHan,
        @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDangKyTao OUTPUT;
END;
GO

-- ============================================================
-- 3. Hội viên: gia hạn online (CN03), Loyalty (CN12), đổi voucher (CN13)
-- ============================================================
CREATE OR ALTER PROCEDURE hd_api.sp_DangKyGiaHanCuaToi
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_DangKyCoTheGiaHan @MaHV = @MaHV;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_VoucherCuaToi
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_VoucherDungDuoc @MaHV = @MaHV;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_GiaHanGoiOnline
    @PhuongThucTT NVARCHAR(20),
    @DanhSachGoi  dbo.DS_GOI_BAN READONLY,
    @MaDKGiaHan   INT,
    @MaDoi        INT = NULL,
    @MaHD         INT = NULL OUTPUT,
    @SoDangKyTao  INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_LapHoaDonGoi
        @MaHV = @MaHV, @KenhBan = N'Online', @PhuongThucTT = @PhuongThucTT,
        @DanhSachGoi = @DanhSachGoi, @MaCN = NULL, @MaNV = NULL,
        @MaDoi = @MaDoi, @MaDKGiaHan = @MaDKGiaHan,
        @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDangKyTao OUTPUT;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_TraCuuLoyaltyCuaToi
    @SoDongToiDa INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = @MaHV, @SoDongToiDa = @SoDongToiDa;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_DanhSachUuDaiDoiDuoc
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_DanhSachUuDaiDoiDuoc @MaHV = @MaHV;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_DoiDiemLayVoucher
    @MaUuDai INT,
    @MaDoi   INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_DoiDiemLayVoucher @MaHV = @MaHV, @MaUuDai = @MaUuDai, @MaDoi = @MaDoi OUTPUT;
END;
GO

-- ============================================================
-- 4. Nhân viên bán hàng: bán lẻ, tra cứu tồn (CN11), phiếu kho (CN17)
-- ============================================================
CREATE OR ALTER PROCEDURE hd_api.sp_TraCuuTonKho
    @MaDM   INT           = NULL,
    @TuKhoa NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_TraCuuTonKho @MaNV = @MaNV, @MaCN = @MaCN, @MaDM = @MaDM, @TuKhoa = @TuKhoa;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_LapHoaDonBanLe
    @PhuongThucTT NVARCHAR(20),
    @DanhSachSP   dbo.DS_SAN_PHAM_BAN READONLY,
    @MaHV         INT = NULL,
    @MaDoi        INT = NULL,
    @MaHD         INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_LapHoaDonBanLe
        @MaCN = @MaCN, @MaNV = @MaNV, @PhuongThucTT = @PhuongThucTT,
        @DanhSachSP = @DanhSachSP, @MaHV = @MaHV, @MaDoi = @MaDoi,
        @MaHD = @MaHD OUTPUT;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_LapPhieuKho
    @LoaiPhieu NVARCHAR(20),
    @DanhSach  dbo.DS_DONG_PHIEU_KHO READONLY,
    @LyDo      NVARCHAR(255) = NULL,
    @MaPhieu   INT           = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_LapPhieuKho
        @MaCN = @MaCN, @MaNV = @MaNV, @LoaiPhieu = @LoaiPhieu,
        @DanhSach = @DanhSach, @LyDo = @LyDo, @MaPhieu = @MaPhieu OUTPUT;
END;
GO

-- Nhân viên bán hàng tra cứu phiếu kho chi nhánh mình đang công tác.
CREATE OR ALTER PROCEDURE hd_api.sp_TraCuuPhieuKho
    @TuNgay    DATE         = NULL,
    @DenNgay   DATE         = NULL,
    @LoaiPhieu NVARCHAR(20) = NULL,
    @MaPhieu   INT          = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_TraCuuPhieuKho
        @MaNV = @MaNV, @MaCN = @MaCN, @TuNgay = @TuNgay, @DenNgay = @DenNgay,
        @LoaiPhieu = @LoaiPhieu, @MaPhieu = @MaPhieu;
END;
GO

-- ============================================================
-- 5. Quản lý / giám đốc: báo cáo tồn kho (CN15)
-- ============================================================
-- Thủ tục dbo tự kiểm tra phạm vi: quản lý chỉ chi nhánh mình, giám đốc mọi chi nhánh.
CREATE OR ALTER PROCEDURE hd_api.sp_BaoCaoTonKho
    @MaCN         INT,
    @MaDM         INT = NULL,
    @NguongSapHet INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCNCongTac INT;
    EXEC hd_api.sp_YeuCauNhanSu N'QuanLy,GiamDoc', 0, @MaNV OUTPUT, @TenCV OUTPUT, @MaCNCongTac OUTPUT;
    EXEC dbo.sp_BaoCaoTonKho @MaNV = @MaNV, @MaCN = @MaCN, @MaDM = @MaDM, @NguongSapHet = @NguongSapHet;
END;
GO

-- ============================================================
-- 6. Xem hóa đơn theo phạm vi (BR-STAFF01, BR-REP02, BR-CN12-04)
-- ============================================================
-- Hội viên: hóa đơn của mình. Lễ tân, NV bán hàng, quản lý: hóa đơn chi nhánh đang công tác.
-- Giám đốc: mọi hóa đơn. Trả lỗi giống nhau cho "không tồn tại" và "ngoài phạm vi"
-- để không lộ mã hóa đơn của người khác.
CREATE OR ALTER PROCEDURE hd_api.sp_XemHoaDon
    @MaHD INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT, @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_DanhTinh @MaHV = @MaHV OUTPUT, @MaNV = @MaNV OUTPUT, @TenCV = @TenCV OUTPUT, @MaCN = @MaCN OUTPUT;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.HOA_DON h
        WHERE h.MaHD = @MaHD
          AND (   (@MaHV IS NOT NULL AND h.MaHV = @MaHV)
               OR (@TenCV = N'GiamDoc')
               OR (@TenCV IN (N'LeTan', N'NhanVienBanHang', N'QuanLy') AND h.MaCN = @MaCN)))
        THROW 59925, N'Hóa đơn không tồn tại hoặc ngoài phạm vi được xem.', 1;

    EXEC dbo.sp_XemHoaDon @MaHD = @MaHD;
END;
GO

-- ============================================================
-- 7. Cấp quyền
-- ============================================================
-- Kiểu bảng: người gọi cần quyền trên type để khai báo biến truyền vào thủ tục.
GRANT EXECUTE, REFERENCES ON TYPE::dbo.DS_GOI_BAN        TO flh_le_tan, flh_hoi_vien, flh_api;
GRANT EXECUTE, REFERENCES ON TYPE::dbo.DS_SAN_PHAM_BAN   TO flh_nv_ban_hang, flh_api;
GRANT EXECUTE, REFERENCES ON TYPE::dbo.DS_DONG_PHIEU_KHO TO flh_nv_ban_hang, flh_api;

-- Lễ tân
GRANT EXECUTE ON OBJECT::hd_api.sp_TimHoiVienBanGoi         TO flh_le_tan;
GRANT EXECUTE ON OBJECT::hd_api.sp_DanhSachGoiBan           TO flh_le_tan, flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_VoucherDungDuocHoiVien   TO flh_le_tan, flh_nv_ban_hang;
GRANT EXECUTE ON OBJECT::hd_api.sp_DangKyCoTheGiaHanHoiVien TO flh_le_tan;
GRANT EXECUTE ON OBJECT::hd_api.sp_LapHoaDonGoiTaiQuay      TO flh_le_tan;

-- Hội viên
GRANT EXECUTE ON OBJECT::hd_api.sp_DangKyGiaHanCuaToi       TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_VoucherCuaToi            TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_GiaHanGoiOnline          TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_TraCuuLoyaltyCuaToi      TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_DanhSachUuDaiDoiDuoc     TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_DoiDiemLayVoucher        TO flh_hoi_vien;

-- Nhân viên bán hàng
GRANT EXECUTE ON OBJECT::hd_api.sp_TraCuuTonKho             TO flh_nv_ban_hang;
GRANT EXECUTE ON OBJECT::hd_api.sp_LapHoaDonBanLe           TO flh_nv_ban_hang;
GRANT EXECUTE ON OBJECT::hd_api.sp_LapPhieuKho              TO flh_nv_ban_hang;
GRANT EXECUTE ON OBJECT::hd_api.sp_TraCuuPhieuKho            TO flh_nv_ban_hang;

-- Quản lý, giám đốc
GRANT EXECUTE ON OBJECT::hd_api.sp_BaoCaoTonKho             TO flh_quan_ly, flh_giam_doc;

-- Xem hóa đơn: mọi vai trò, phạm vi lọc trong thủ tục
GRANT EXECUTE ON OBJECT::hd_api.sp_XemHoaDon
    TO flh_le_tan, flh_nv_ban_hang, flh_quan_ly, flh_giam_doc, flh_hoi_vien;

-- Login dịch vụ của API: chỉ các thủ tục nghiệp vụ công khai. Không cấp thủ tục nội bộ
-- (sp_KiemTraNguoiLapHoaDon, sp_KiemTraVoucherHoaDon, sp_GhiLoyaltyHoaDon) và sp_XetHangLoyalty (chỉ job).
GRANT EXECUTE ON OBJECT::dbo.sp_LapHoaDonGoi          TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_LapHoaDonBanLe        TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_TimHoiVienBanGoi      TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_DanhSachGoiBan        TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_VoucherDungDuoc       TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_DangKyCoTheGiaHan     TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_XemHoaDon             TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuTonKho          TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_LapPhieuKho           TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuPhieuKho        TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_BaoCaoTonKho          TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuLoyaltyHoiVien  TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_DanhSachUuDaiDoiDuoc  TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_DoiDiemLayVoucher     TO flh_api;
IF OBJECT_ID(N'dbo.sp_HoaDonCuaHoiVien', N'P') IS NOT NULL
    GRANT EXECUTE ON OBJECT::dbo.sp_HoaDonCuaHoiVien TO flh_api;
IF OBJECT_ID(N'dbo.sp_KiemTraMuaMoiTronGoi', N'P') IS NOT NULL
    GRANT EXECUTE ON OBJECT::dbo.sp_KiemTraMuaMoiTronGoi TO flh_api;
-- Hội viên tra cứu hóa đơn của mình, phân trang (30/11/2026).
IF OBJECT_ID(N'dbo.sp_TraCuuHoaDonCuaToi', N'P') IS NOT NULL
    GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuHoaDonCuaToi TO flh_api;

-- Chặn đọc/ghi bảng trực tiếp cho mọi role (DENY thắng GRANT nếu ai đó lỡ cấp sau).
-- Không DENY EXECUTE trên schema dbo vì sẽ chặn luôn quyền dùng các kiểu bảng ở trên.
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo
    TO flh_le_tan, flh_nv_ban_hang, flh_quan_ly, flh_giam_doc, flh_hoi_vien, flh_api;
GO

/*
 ============================================================
 Cách gán người dùng (DBA làm thủ công, ví dụ với user không login để thử)
 ============================================================
 CREATE USER u_letan_49 WITHOUT LOGIN;
 ALTER ROLE flh_le_tan ADD MEMBER u_letan_49;
 INSERT dbo.DANH_TINH_SQL (PrincipalSid, MaNV)
 SELECT sid, 49 FROM sys.database_principals WHERE name = N'u_letan_49';

 EXECUTE AS USER = N'u_letan_49';
     EXEC hd_api.sp_TimHoiVienBanGoi @TuKhoa = N'0919300001';   -- được phép
     SELECT TOP (1) * FROM dbo.HOA_DON;                         -- bị từ chối (229)
 REVERT;

 Login dịch vụ cho API Node.js:
 CREATE LOGIN fitlife_api WITH PASSWORD = N'<mật khẩu mạnh>';
 CREATE USER fitlife_api FOR LOGIN fitlife_api;
 ALTER ROLE flh_api ADD MEMBER fitlife_api;
*/
GO
/*
 Task 7 — Vỹ: quyền SQL theo database user, SQL Server 2022.
 Cài sau các SP Task6/7. Không tạo login/user hoặc gán mã thật tự động.
 DBA ánh xạ SID của database user vào bảng dưới và thêm đúng role.
 Các entry point pt_api lấy danh tính từ USER_ID(), không nhận mã người gọi.
 Không dùng EXECUTE AS OWNER; ownership chain dbo cho phép gọi SP nội bộ.
 Không dùng tài khoản db_owner/sysadmin hoặc shared login để chứng minh phân quyền.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
IF SCHEMA_ID(N'pt_api') IS NULL EXEC(N'CREATE SCHEMA pt_api AUTHORIZATION dbo;');
IF (SELECT principal_id FROM sys.schemas WHERE name=N'pt_api') <> DATABASE_PRINCIPAL_ID(N'dbo')
    THROW 58509, N'Schema pt_api phải thuộc dbo để chuỗi quyền có cùng chủ sở hữu.', 1;
IF OBJECT_ID(N'dbo.PT_DANH_TINH_SQL',N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PT_DANH_TINH_SQL
    (
        PrincipalSid VARBINARY(85) NOT NULL CONSTRAINT PK_PT_DANH_TINH_SQL PRIMARY KEY,
        Loai NVARCHAR(10) NOT NULL,
        MaHV INT NULL,
        MaNV INT NULL,
        CONSTRAINT FK_PT_DANH_TINH_SQL_HOI_VIEN FOREIGN KEY(MaHV) REFERENCES dbo.HOI_VIEN(MaHV),
        CONSTRAINT FK_PT_DANH_TINH_SQL_NHAN_SU FOREIGN KEY(MaNV) REFERENCES dbo.NHAN_SU(MaNV),
        CONSTRAINT CK_PT_DANH_TINH_SQL_Loai CHECK(
            (Loai=N'HoiVien' AND MaHV IS NOT NULL AND MaNV IS NULL)
            OR (Loai IN(N'PT',N'QuanLy') AND MaNV IS NOT NULL AND MaHV IS NULL))
    );
END;
IF DATABASE_PRINCIPAL_ID(N'flh_task7_hoi_vien') IS NULL CREATE ROLE flh_task7_hoi_vien AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_task7_pt') IS NULL CREATE ROLE flh_task7_pt AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_task7_quan_ly_pt') IS NULL CREATE ROLE flh_task7_quan_ly_pt AUTHORIZATION dbo;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_DanhTinh
    @Loai NVARCHAR(10), @Actor INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Actor=NULL;
    SELECT @Actor=CASE WHEN a.Loai=N'HoiVien' THEN a.MaHV ELSE a.MaNV END
    FROM dbo.PT_DANH_TINH_SQL a
    JOIN sys.database_principals p ON p.sid=a.PrincipalSid
    WHERE p.principal_id=USER_ID() AND a.Loai=@Loai;
    IF @Actor IS NULL THROW 58500,N'Database user chưa được ánh xạ đúng loại người gọi.',1;
    IF @Loai=N'PT' AND NOT EXISTS(
        SELECT 1 FROM dbo.HUAN_LUYEN_VIEN h
        JOIN dbo.NHAN_SU n ON n.MaNV=h.MaHLV
        JOIN dbo.CHUC_VU c ON c.MaChucVu=n.MaChucVu
        WHERE h.MaHLV=@Actor AND h.TrangThai=N'DangLamViec' AND c.TenCV=N'PT')
        THROW 58501,N'Người gọi phải là PT đang làm việc.',1;
    IF @Loai=N'QuanLy' AND NOT EXISTS(
        SELECT 1 FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU c ON c.MaChucVu=n.MaChucVu
        WHERE n.MaNV=@Actor AND c.TenCV IN(N'QuanLy',N'GiamDoc'))
        THROW 58502,N'Người gọi phải là quản lý hoặc giám đốc.',1;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_DatLichHenPT
    @MaDK INT, @MaHLV INT, @MaCN INT, @NgayTap DATE, @MaCa INT, @MaLichHen INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_DatLichHenPT @MaHV=@Actor,@MaDK=@MaDK,@MaHLV=@MaHLV,@MaCN=@MaCN,@NgayTap=@NgayTap,@MaCa=@MaCa,@MaLichHen=@MaLichHen OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_HuyLichHenPT
    @MaLichHen INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_HuyLichHenPT @MaHV=@Actor,@MaLichHen=@MaLichHen;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_HoanThanhBuoiPT
    @MaLichHen INT, @NoiDungTap NVARCHAR(500)=NULL, @GhiChuTienDo NVARCHAR(500)=NULL, @MaBuoiTap INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_HoanThanhBuoiPT @MaHLV=@Actor,@MaLichHen=@MaLichHen,@NoiDungTap=@NoiDungTap,@GhiChuTienDo=@GhiChuTienDo,@MaBuoiTap=@MaBuoiTap OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_CapNhatTienDoBuoiPT
    @MaBuoiTap INT, @NoiDungTap NVARCHAR(500)=NULL, @GhiChuTienDo NVARCHAR(500)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_CapNhatTienDoBuoiPT @MaHLV=@Actor,@MaBuoiTap=@MaBuoiTap,@NoiDungTap=@NoiDungTap,@GhiChuTienDo=@GhiChuTienDo;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_LuuInBody
    @MaHV INT, @MaBuoiTap INT, @NgayDo DATE, @ChieuCao DECIMAL(5,2), @CanNang DECIMAL(5,2), @TyLeMo_PBF DECIMAL(5,2), @KhoiLuongCo_SMM DECIMAL(5,2), @GhiChu NVARCHAR(255)=NULL, @MaInBody INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_LuuInBody @MaHLV=@Actor,@MaHV=@MaHV,@MaBuoiTap=@MaBuoiTap,@NgayDo=@NgayDo,@ChieuCao=@ChieuCao,@CanNang=@CanNang,@TyLeMo_PBF=@TyLeMo_PBF,@KhoiLuongCo_SMM=@KhoiLuongCo_SMM,@GhiChu=@GhiChu,@MaInBody=@MaInBody OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_GuiDanhGiaPT
    @MaBuoiTap INT, @SoSao INT, @NhanXet NVARCHAR(500)=NULL, @MaDanhGia INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_GuiDanhGiaPT @MaHV=@Actor,@MaBuoiTap=@MaBuoiTap,@SoSao=@SoSao,@NhanXet=@NhanXet,@MaDanhGia=@MaDanhGia OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemLichDayPT
    @NgayTap DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemLichDayPT @MaHLV=@Actor,@NgayTap=@NgayTap;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemHieuSuatCaNhanPT
    @Nam INT, @Thang INT, @NgayBaoCao DATE=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemHieuSuatCaNhanPT @MaHLV=@Actor,@Nam=@Nam,@Thang=@Thang,@NgayBaoCao=@NgayBaoCao;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemHieuSuatPTChiNhanh
    @MaCN INT, @Nam INT, @Thang INT, @NgayBaoCao DATE=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'QuanLy',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemHieuSuatPTChiNhanh @MaNguoiXem=@Actor,@MaCN=@MaCN,@Nam=@Nam,@Thang=@Thang,@NgayBaoCao=@NgayBaoCao;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemHocVienPT
    @NgayXem DATE=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemHocVienPT @MaHLV=@Actor,@NgayXem=@NgayXem;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_TraCuuHoSoPT
    @MaCN INT, @NgayTap DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_TraCuuHoSoPT @MaCN=@MaCN,@NgayTap=@NgayTap;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_TraCuuLichTrongPT
    @MaCN INT, @NgayTap DATE, @MaHLV INT=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_TraCuuLichTrongPT @MaHV=@Actor,@MaCN=@MaCN,@NgayTap=@NgayTap,@MaHLV=@MaHLV;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_LuuMucTieuTapLuyen
    @LoaiMucTieu NVARCHAR(50), @CanNangMucTieu DECIMAL(5,2)=NULL, @HanHoanThanh DATE=NULL, @TrangThai NVARCHAR(20)=N'DangThucHien', @MaMucTieu INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_LuuMucTieuTapLuyen @MaHV=@Actor,@LoaiMucTieu=@LoaiMucTieu,@CanNangMucTieu=@CanNangMucTieu,@HanHoanThanh=@HanHoanThanh,@TrangThai=@TrangThai,@MaMucTieu=@MaMucTieu OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemMucTieuTapLuyen
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemMucTieuTapLuyen @MaHV=@Actor;
END;
GO
GRANT EXECUTE ON OBJECT::pt_api.sp_DatLichHenPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_HuyLichHenPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_HoanThanhBuoiPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_CapNhatTienDoBuoiPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_LuuInBody TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_GuiDanhGiaPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemLichDayPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemHieuSuatCaNhanPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemHieuSuatPTChiNhanh TO flh_task7_quan_ly_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemHocVienPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_TraCuuHoSoPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_TraCuuLichTrongPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_LuuMucTieuTapLuyen TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemMucTieuTapLuyen TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.PT_DANH_TINH_SQL TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.MUC_TIEU_TAP_LUYEN TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_HONG_BUOI_TAP TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_HoanThanhBuoiPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_CapNhatTienDoBuoiPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_LuuInBody TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_GuiDanhGiaPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichDayPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatCaNhanPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatPTChiNhanh TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemHocVienPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuHoSoPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuLichTrongPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_LuuMucTieuTapLuyen TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemMucTieuTapLuyen TO flh_task7_hoi_vien;
DENY SELECT ON OBJECT::dbo.fn_Task7HieuSuatPT TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.PT_DANH_TINH_SQL TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.MUC_TIEU_TAP_LUYEN TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_HONG_BUOI_TAP TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_HoanThanhBuoiPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_CapNhatTienDoBuoiPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_LuuInBody TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_GuiDanhGiaPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichDayPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatCaNhanPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatPTChiNhanh TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHocVienPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuHoSoPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuLichTrongPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_LuuMucTieuTapLuyen TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemMucTieuTapLuyen TO flh_task7_pt;
DENY SELECT ON OBJECT::dbo.fn_Task7HieuSuatPT TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.PT_DANH_TINH_SQL TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.MUC_TIEU_TAP_LUYEN TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_HONG_BUOI_TAP TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_HoanThanhBuoiPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_CapNhatTienDoBuoiPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_LuuInBody TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_GuiDanhGiaPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichDayPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatCaNhanPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatPTChiNhanh TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHocVienPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuHoSoPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuLichTrongPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_LuuMucTieuTapLuyen TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemMucTieuTapLuyen TO flh_task7_quan_ly_pt;
DENY SELECT ON OBJECT::dbo.fn_Task7HieuSuatPT TO flh_task7_quan_ly_pt;
GO
-- Ví dụ DBA, thay tên user/mã thật trong bản sao (không chạy tự động):
-- CREATE USER vy_pt FOR LOGIN [login_da_tao];
-- INSERT dbo.PT_DANH_TINH_SQL(PrincipalSid,Loai,MaNV)
-- SELECT sid,N'PT',123 FROM sys.database_principals WHERE name=N'vy_pt';
GO
-- Không tạo login/user thật; chỉ nối role cũ để giữ quyền tương thích.
IF DATABASE_PRINCIPAL_ID(N'fitlife_member_api') IS NULL CREATE ROLE fitlife_member_api AUTHORIZATION dbo;

-- Giữ quyền cho user đã thuộc role dịch vụ của bản demo cũ.
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name=N'fitlife_huy_api' AND type='R')
 AND NOT EXISTS (SELECT 1 FROM sys.database_role_members
   WHERE role_principal_id=DATABASE_PRINCIPAL_ID(N'fitlife_member_api')
     AND member_principal_id=DATABASE_PRINCIPAL_ID(N'fitlife_huy_api'))
 ALTER ROLE fitlife_member_api ADD MEMBER fitlife_huy_api;

GRANT SELECT ON dbo.HOI_VIEN TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_NHANH TO fitlife_member_api;
GRANT SELECT ON dbo.NHAN_SU TO fitlife_member_api;
GRANT SELECT ON dbo.CHUC_VU TO fitlife_member_api;
GRANT SELECT ON dbo.LICH_SU_DIEU_CHUYEN TO fitlife_member_api;
GRANT SELECT ON dbo.THIET_BI TO fitlife_member_api;
GRANT SELECT ON dbo.DANG_KY_GOI TO fitlife_member_api;
GRANT SELECT ON dbo.GOI_DICH_VU TO fitlife_member_api;
GRANT SELECT ON dbo.LICH_SU_CHECKIN TO fitlife_member_api;
GRANT SELECT ON dbo.LICH_HEN_PT TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_TIET_BUOI_TAP TO fitlife_member_api;
GRANT SELECT ON dbo.DANH_GIA_PT TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_SO_THE_HINH TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_KiemTraCheckIn TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_GuiDanhGiaPT TO fitlife_member_api;
GO
-- Login dịch vụ tin cậy; API kiểm tra vai trò lễ tân, không cấp DML trực tiếp.
GRANT EXECUTE ON dbo.sp_DangKyHoiVien TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_QuanLyTheHoiVien TO fitlife_member_api;
GRANT SELECT ON dbo.THE_HOI_VIEN TO fitlife_member_api;
GRANT SELECT ON dbo.TAI_KHOAN_LOYALTY TO fitlife_member_api;
GRANT SELECT ON dbo.HANG_HOI_VIEN TO fitlife_member_api;
GRANT SELECT ON dbo.HOA_DON TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_TIET_HOA_DON TO fitlife_member_api;
GO
-- Một login dịch vụ dùng chung; API phải lấy vai trò/chi nhánh từ phiên xác thực.
IF DATABASE_PRINCIPAL_ID(N'fitlife_member_api') IS NULL CREATE ROLE fitlife_member_api AUTHORIZATION dbo;
GRANT EXECUTE ON dbo.sp_DanhSachCheckInTheoGio TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_HoiVienCanChamSoc TO fitlife_member_api;
GO
GRANT SELECT ON dbo.HOA_DON TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_TIET_HOA_DON TO fitlife_member_api;
GRANT SELECT ON dbo.CHUYEN_MON TO fitlife_member_api;
GRANT SELECT ON dbo.KY_THUAT_VIEN TO fitlife_member_api;
GRANT SELECT ON dbo.KTV_CHUYEN_MON TO fitlife_member_api;
GRANT SELECT ON dbo.CA_DAY TO fitlife_member_api;
GRANT SELECT ON dbo.LICH_HEN_SPA TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_DatLichHenSpa TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_HuyLichHenSpa TO fitlife_member_api;
GO
-- Chỉ tạo role/cấp quyền; không tạo login/user, không thêm ai vào role.
SET NOCOUNT ON;
IF DATABASE_PRINCIPAL_ID(N'flh_task8_service_pt') IS NULL
    CREATE ROLE flh_task8_service_pt AUTHORIZATION dbo;
GO
GRANT EXECUTE ON OBJECT::dbo.sp_DatLichHenPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_HuyLichHenPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuLichTrongPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemLichDayPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_HoanThanhBuoiPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_LuuInBody TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuHoSoPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_CapNhatTienDoBuoiPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemHieuSuatCaNhanPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemHieuSuatPTChiNhanh TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemHocVienPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemMucTieuTapLuyen TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_LuuMucTieuTapLuyen TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.DANG_KY_GOI TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.GOI_DICH_VU TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.CHI_NHANH TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.LICH_HEN_PT TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.HOI_VIEN TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.NHAN_SU TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.CA_DAY TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task8_service_pt;
GO
GO
