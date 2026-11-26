-- Task 7 Huy: CN01, BR-MBR01..05/BR-LOY01. Entry point có quyền ở hv_api.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_DangKyHoiVien
 @HoTen NVARCHAR(100),@SDT VARCHAR(15),@CCCD VARCHAR(20),@NgaySinh DATE,
 @GioiTinh NVARCHAR(10),@MaCN INT,@MaNV INT,@Email VARCHAR(100)=NULL,@MaHV INT=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
 IF @@TRANCOUNT<>0 BEGIN RAISERROR(N'Đăng ký hội viên phải gọi ngoài transaction.',16,1);RETURN;END;
 SET XACT_ABORT ON;
 SET @MaHV=NULL;
 SELECT @HoTen=LTRIM(RTRIM(@HoTen)),@SDT=LTRIM(RTRIM(@SDT)),@CCCD=LTRIM(RTRIM(@CCCD)),@Email=NULLIF(LTRIM(RTRIM(@Email)),'');
 DECLARE @Now DATETIME2(0)=SYSUTCDATETIME(),@Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())),@Hang INT;
 IF NULLIF(@HoTen,N'') IS NULL OR NULLIF(@SDT,'') IS NULL OR NULLIF(@CCCD,'') IS NULL OR @NgaySinh IS NULL
  OR @GioiTinh IS NULL OR @GioiTinh NOT IN(N'Nam',N'Nu',N'Khac') OR @MaCN IS NULL OR @MaNV IS NULL
  THROW 59300,N'Thiếu hoặc sai thông tin hội viên.',1;
 IF @NgaySinh>DATEADD(YEAR,-16,@Ngay) THROW 59301,N'Hội viên phải đủ 16 tuổi vào ngày đăng ký.',1;
 BEGIN TRY
  BEGIN TRANSACTION;
  IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_SU ns WITH(HOLDLOCK) JOIN dbo.CHUC_VU cv WITH(HOLDLOCK) ON cv.MaChucVu=ns.MaChucVu
   JOIN dbo.LICH_SU_DIEU_CHUYEN dc WITH(HOLDLOCK) ON dc.MaNV=ns.MaNV JOIN dbo.CHI_NHANH cn WITH(HOLDLOCK) ON cn.MaCN=dc.MaCN
   WHERE ns.MaNV=@MaNV AND cv.TenCV=N'LeTan' AND dc.MaCN=@MaCN AND cn.TrangThai=N'HoatDong'
    AND dc.NgayBatDau<=@Ngay AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@Ngay))
   THROW 59302,N'Cần lễ tân công tác tại chi nhánh đăng ký đang hoạt động.',1;
  SELECT @Hang=MaHang FROM dbo.HANG_HOI_VIEN WITH(HOLDLOCK) WHERE TenHang=N'Silver' AND ChiTieuTu=0;
  IF @Hang IS NULL THROW 59303,N'Chưa có cấu hình hạng Silver với ngưỡng từ 0.',1;
  IF EXISTS(SELECT 1 FROM dbo.HOI_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE SDT=@SDT OR CCCD=@CCCD OR (@Email IS NOT NULL AND Email=@Email))
   THROW 59304,N'SĐT, CCCD hoặc email đã thuộc hội viên khác.',1;
  INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,NgaySinh,GioiTinh,Email,NgayDangKy,MaCN,MaNV)
  VALUES(@HoTen,@SDT,@CCCD,@NgaySinh,@GioiTinh,@Email,@Now,@MaCN,@MaNV);
  SET @MaHV=CONVERT(INT,SCOPE_IDENTITY());
  INSERT dbo.TAI_KHOAN_LOYALTY(MaHV,MaHang,DiemHienTai) VALUES(@MaHV,@Hang,0);
  COMMIT;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  SET @MaHV=NULL;
  THROW;
 END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_QuanLyTheHoiVien
 @MaHV INT,@ThaoTac VARCHAR(10),@MaThe INT=NULL,@MaTheMoi INT=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
 IF @@TRANCOUNT<>0 BEGIN RAISERROR(N'Quản lý thẻ phải gọi ngoài transaction.',16,1);RETURN;END;
 SET XACT_ABORT ON;
 SET @MaTheMoi=NULL;
 IF @MaHV IS NULL OR @ThaoTac IS NULL OR @ThaoTac NOT IN('CAP','KHOA','MO_KHOA')
  THROW 59310,N'Thao tác thẻ chỉ nhận CAP/KHOA/MO_KHOA.',1;
 BEGIN TRY
  BEGIN TRANSACTION;
  -- Khóa cùng hội viên để hai yêu cầu cấp/mở khóa không tạo hai thẻ hoạt động.
  IF NOT EXISTS(SELECT 1 FROM dbo.HOI_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE MaHV=@MaHV)
   THROW 59311,N'Không có hội viên.',1;
  IF @ThaoTac='KHOA'
  BEGIN
   UPDATE dbo.THE_HOI_VIEN SET TrangThai=N'Khoa' WHERE MaThe=@MaThe AND MaHV=@MaHV;
   IF @@ROWCOUNT<>1 THROW 59312,N'Thẻ không thuộc hội viên.',1;
  END
  ELSE
  BEGIN
   -- BR-MBR04: cần ít nhất một đăng ký đã mua; không đòi gói hiện tại còn hạn.
   IF NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI dk WITH(HOLDLOCK) JOIN dbo.HOA_DON hd WITH(HOLDLOCK) ON hd.MaHD=dk.MaHD AND hd.MaHV=dk.MaHV
    WHERE dk.MaHV=@MaHV AND hd.NgayLap<=CONVERT(DATETIME2(0),SYSUTCDATETIME())
    AND EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON ct WITH(HOLDLOCK) WHERE ct.MaHD=hd.MaHD AND ct.MaGoi=dk.MaGoi AND ct.SoLuong>0))
    THROW 59313,N'Chỉ cấp/mở thẻ sau khi có đăng ký gói đã thanh toán.',1;
   IF EXISTS(SELECT 1 FROM dbo.THE_HOI_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE MaHV=@MaHV AND TrangThai=N'DangHoatDong'
     AND (@ThaoTac='CAP' OR MaThe<>@MaThe)) THROW 59314,N'Hội viên đã có thẻ hoạt động.',1;
   IF @ThaoTac='CAP'
   BEGIN
    INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,NgayKichHoat,TrangThai)
    VALUES(@MaHV,CONVERT(VARCHAR(36),NEWID()),SYSUTCDATETIME(),N'DangHoatDong');
    SET @MaTheMoi=CONVERT(INT,SCOPE_IDENTITY());
   END
   ELSE
   BEGIN
    UPDATE dbo.THE_HOI_VIEN SET TrangThai=N'DangHoatDong' WHERE MaThe=@MaThe AND MaHV=@MaHV;
    IF @@ROWCOUNT<>1 THROW 59312,N'Thẻ không thuộc hội viên.',1;
    SET @MaTheMoi=@MaThe;
   END;
  END;
  COMMIT;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  SET @MaTheMoi=NULL;THROW;
 END CATCH;
END;
GO
