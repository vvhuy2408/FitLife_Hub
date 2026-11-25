-- CN04/CN05/CN07. Thủ tục dbo chỉ cho lớp gọi tin cậy; quyền qua hv_api.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuTinhTrangGoi
 @MaHV INT=NULL,@SDT VARCHAR(15)=NULL,@CCCD VARCHAR(20)=NULL,@MaQR VARCHAR(255)=NULL,@MaThe INT=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF (CASE WHEN @MaHV IS NULL THEN 0 ELSE 1 END+CASE WHEN @SDT IS NULL THEN 0 ELSE 1 END+
  CASE WHEN @CCCD IS NULL THEN 0 ELSE 1 END+CASE WHEN @MaQR IS NULL THEN 0 ELSE 1 END+CASE WHEN @MaThe IS NULL THEN 0 ELSE 1 END)<>1
  THROW 59320,N'Tra cứu chi tiết bằng đúng một định danh.',1;
 DECLARE @HV INT=@MaHV,@Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
 IF @SDT IS NOT NULL SELECT @HV=MaHV FROM dbo.HOI_VIEN WHERE SDT=@SDT;
 IF @CCCD IS NOT NULL SELECT @HV=MaHV FROM dbo.HOI_VIEN WHERE CCCD=@CCCD;
 IF @MaQR IS NOT NULL SELECT @HV=MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR=@MaQR;
 IF @MaThe IS NOT NULL SELECT @HV=MaHV FROM dbo.THE_HOI_VIEN WHERE MaThe=@MaThe;
 SELECT h.MaHV,h.HoTen,h.SDT,h.CCCD,h.MaCN,t.MaThe,t.MaQR,t.TrangThai TrangThaiThe
 FROM dbo.HOI_VIEN h LEFT JOIN dbo.THE_HOI_VIEN t ON t.MaHV=h.MaHV WHERE h.MaHV=@HV ORDER BY t.MaThe DESC;
 SELECT dk.*,g.TenGoi,g.LoaiGoi,
 CONVERT(BIT,CASE WHEN dk.TrangThai=N'DangHoatDong' AND dk.NgayBatDau<=@Ngay
  AND ((g.LoaiGoi=N'TronGoi' AND dk.NgayHetHan>=@Ngay) OR (g.LoaiGoi=N'GoiPT' AND dk.SoBuoiConLai>0)) THEN 1 ELSE 0 END) ConHieuLuc,
 CASE WHEN g.LoaiGoi=N'GoiPT' THEN dk.SoBuoiConLai-(SELECT COUNT(*) FROM dbo.LICH_HEN_PT lh WHERE lh.MaDK=dk.MaDK AND lh.TrangThai=N'DaDat') END SoBuoiKhaDung
 FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi WHERE dk.MaHV=@HV ORDER BY dk.NgayDangKy DESC,dk.MaDK DESC;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_DanhSachCheckInTheoGio
 @MaCN INT,@NgayVN DATE,@TuGio INT=0,@DenGio INT=24
AS
BEGIN
 SET NOCOUNT ON;
 IF @MaCN IS NULL OR @NgayVN IS NULL OR @TuGio IS NULL OR @DenGio IS NULL OR @TuGio<0 OR @DenGio>24 OR @TuGio>=@DenGio
  THROW 59321,N'Chọn chi nhánh, ngày và khoảng giờ [0,24) hợp lệ.',1;
 DECLARE @Tu DATETIME2(0)=DATEADD(HOUR,@TuGio-7,CONVERT(DATETIME2(0),@NgayVN)),
 @Den DATETIME2(0)=DATEADD(HOUR,@DenGio-7,CONVERT(DATETIME2(0),@NgayVN));
 SELECT l.MaCheckIn,l.MaHV,h.HoTen,l.MaCN,l.MaThietBi,l.GioVao GioVaoUTC,DATEADD(HOUR,7,l.GioVao) GioVaoVN
 FROM dbo.LICH_SU_CHECKIN l JOIN dbo.HOI_VIEN h ON h.MaHV=l.MaHV
 WHERE l.MaCN=@MaCN AND l.GioVao>=@Tu AND l.GioVao<@Den ORDER BY l.GioVao,l.MaCheckIn;
 SELECT DATEPART(HOUR,DATEADD(HOUR,7,l.GioVao)) GioVN,COUNT_BIG(*) SoLuot,COUNT(DISTINCT l.MaHV) SoHoiVien
 FROM dbo.LICH_SU_CHECKIN l WHERE l.MaCN=@MaCN AND l.GioVao>=@Tu AND l.GioVao<@Den
 GROUP BY DATEPART(HOUR,DATEADD(HOUR,7,l.GioVao)) ORDER BY GioVN;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_HoiVienCanChamSoc @MaCN INT=NULL,@NgayVN DATE=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF @NgayVN IS NULL SET @NgayVN=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
 ;WITH lastvisit AS (SELECT MaHV,MAX(GioVao) LanCuoi FROM dbo.LICH_SU_CHECKIN
  WHERE GioVao<DATEADD(HOUR,17,CONVERT(DATETIME2(0),@NgayVN)) GROUP BY MaHV),
 ds AS (
 SELECT h.MaHV,h.HoTen,h.SDT,dk.MaDK,g.LoaiGoi,dk.NgayHetHan,dk.SoBuoiConLai,v.LanCuoi,
 CONVERT(BIT,CASE WHEN (g.LoaiGoi=N'TronGoi' AND dk.NgayHetHan BETWEEN @NgayVN AND DATEADD(DAY,7,@NgayVN))
  OR (g.LoaiGoi=N'GoiPT' AND dk.SoBuoiConLai<=3) THEN 1 ELSE 0 END) SapHet,
 CONVERT(BIT,CASE WHEN (v.LanCuoi IS NOT NULL AND DATEDIFF(DAY,CONVERT(DATE,DATEADD(HOUR,7,v.LanCuoi)),@NgayVN)>=30)
  OR (v.LanCuoi IS NULL AND DATEDIFF(DAY,dk.NgayBatDau,@NgayVN)>30) THEN 1 ELSE 0 END) LauNgayChuaQuayLai
 FROM dbo.HOI_VIEN h JOIN dbo.DANG_KY_GOI dk ON dk.MaHV=h.MaHV JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
 LEFT JOIN lastvisit v ON v.MaHV=h.MaHV
 WHERE dk.TrangThai=N'DangHoatDong' AND dk.NgayBatDau<=@NgayVN
  AND ((g.LoaiGoi=N'TronGoi' AND dk.NgayHetHan>=@NgayVN AND (@MaCN IS NULL OR h.MaCN=@MaCN))
    OR (g.LoaiGoi=N'GoiPT' AND dk.SoBuoiConLai>0 AND (@MaCN IS NULL OR dk.MaCN=@MaCN)))
 ) SELECT * FROM ds WHERE SapHet=1 OR LauNgayChuaQuayLai=1 ORDER BY MaHV,MaDK;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemLichSuHoiVien @MaHV INT,@TuNgayVN DATE,@DenNgayVN DATE
AS
BEGIN
 SET NOCOUNT ON;
 IF @MaHV IS NULL OR @TuNgayVN IS NULL OR @DenNgayVN IS NULL OR @TuNgayVN>=@DenNgayVN THROW 59322,N'Khoảng lịch sử [từ,đến) không hợp lệ.',1;
 DECLARE @Tu DATETIME2(0)=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@TuNgayVN)),@Den DATETIME2(0)=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@DenNgayVN));
 SELECT MaCheckIn,MaHV,MaCN,MaThietBi,GioVao FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@MaHV AND GioVao>=@Tu AND GioVao<@Den ORDER BY GioVao DESC,MaCheckIn DESC;
 SELECT lh.MaLichHen,bt.MaBuoiTap,lh.MaHV,lh.NgayTap,lh.MaCa,lh.MaCN,lh.MaHLV,ns.HoTen TenHLV,bt.NoiDungTap,bt.GhiChuTienDo,
 dg.MaDanhGia,dg.SoSao,dg.NhanXet,dg.NgayDanhGia,CONVERT(BIT,CASE WHEN dg.MaDanhGia IS NULL THEN 0 ELSE 1 END) DaDanhGia
 FROM dbo.LICH_HEN_PT lh JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen JOIN dbo.NHAN_SU ns ON ns.MaNV=lh.MaHLV
 LEFT JOIN dbo.DANH_GIA_PT dg ON dg.MaBuoiTap=bt.MaBuoiTap WHERE lh.MaHV=@MaHV AND lh.TrangThai=N'HoanThanh' AND lh.NgayTap>=@TuNgayVN AND lh.NgayTap<@DenNgayVN ORDER BY lh.NgayTap DESC,lh.MaLichHen DESC;
 SELECT MaInBody,MaHV,MaHLV,MaBuoiTap,NgayDo,ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM,BMI,GhiChu FROM dbo.CHI_SO_THE_HINH WHERE MaHV=@MaHV AND NgayDo>=@TuNgayVN AND NgayDo<@DenNgayVN ORDER BY NgayDo DESC,MaInBody DESC;
 SELECT dk.MaDK,dk.MaHV,dk.MaGoi,g.TenGoi,g.LoaiGoi,dk.MaCN,dk.NgayDangKy,dk.NgayBatDau,dk.NgayHetHan,dk.SoBuoiTong,dk.SoBuoiConLai,dk.TrangThai
 FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi WHERE dk.MaHV=@MaHV ORDER BY dk.NgayDangKy DESC,dk.MaDK DESC;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemLichSpaHoiVien @MaHV INT,@TuNgay DATE,@DenNgay DATE
AS
BEGIN
 SET NOCOUNT ON;
 IF @MaHV IS NULL OR @TuNgay IS NULL OR @DenNgay IS NULL OR @TuNgay>=@DenNgay THROW 59322,N'Khoảng ngày không hợp lệ.',1;
 SELECT l.*,cm.TenChuyenMon,c.GioBatDau,c.GioKetThuc FROM dbo.LICH_HEN_SPA l
 JOIN dbo.CHUYEN_MON cm ON cm.MaChuyenMon=l.MaChuyenMon JOIN dbo.CA_DAY c ON c.MaCa=l.MaCa
 WHERE l.MaHV=@MaHV AND l.NgayHen>=@TuNgay AND l.NgayHen<@DenNgay ORDER BY l.NgayHen,l.MaCa,l.MaLichSpa;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuCaSpa @MaCN INT,@MaChuyenMon INT,@NgayHen DATE
AS
BEGIN
 SET NOCOUNT ON;
 IF @MaCN IS NULL OR @MaChuyenMon IS NULL OR @NgayHen IS NULL THROW 59323,N'Thiếu chi nhánh, dịch vụ hoặc ngày Spa.',1;
 SELECT k.MaKTV,ns.HoTen,c.MaCa,c.GioBatDau,c.GioKetThuc FROM dbo.KY_THUAT_VIEN k JOIN dbo.NHAN_SU ns ON ns.MaNV=k.MaKTV
 JOIN dbo.KTV_CHUYEN_MON km ON km.MaKTV=k.MaKTV AND km.MaChuyenMon=@MaChuyenMon
 CROSS JOIN dbo.CA_DAY c JOIN dbo.CHI_NHANH cn ON cn.MaCN=@MaCN
 WHERE k.TrangThai=N'DangLamViec' AND cn.TrangThai=N'HoatDong'
 AND c.GioBatDau>=cn.GioMoCua AND c.GioKetThuc<=cn.GioDongCua
 AND DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME,'00:00'),c.GioBatDau),CONVERT(DATETIME2,@NgayHen))>DATEADD(HOUR,7,SYSUTCDATETIME())
 AND EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=k.MaKTV AND dc.MaCN=@MaCN AND dc.NgayBatDau<=@NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@NgayHen))
 AND NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA l JOIN dbo.CA_DAY old ON old.MaCa=l.MaCa WHERE l.MaKTV=k.MaKTV AND l.NgayHen=@NgayHen AND l.TrangThai<>N'DaHuy' AND old.GioBatDau<c.GioKetThuc AND old.GioKetThuc>c.GioBatDau)
 ORDER BY k.MaKTV,c.GioBatDau;
END;
GO
