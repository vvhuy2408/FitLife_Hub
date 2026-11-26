-- Task 9 / Huy. Bước 1: hồ sơ + yêu cầu hóa đơn để Quyên ghép.
-- Tham số NULL phải được điền; không chạy trên CSDL vận hành.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @CsdlThu SYSNAME = NULL;
DECLARE @SoHoiVien INT = NULL;
DECLARE @SoHoatDong INT = NULL;
DECLARE @SoDangKy INT = NULL;
DECLARE @LuotMoiNgay INT = NULL;
DECLARE @Seed INT = NULL;
DECLARE @TuNgay DATE = NULL;
DECLARE @DenNgay DATE = NULL;
DECLARE @MaCNHoSo INT = NULL;
DECLARE @MaNVHoSo INT = NULL;
IF @CsdlThu IS NULL OR @CsdlThu <> DB_NAME() OR DB_ID() <= 4 OR @@TRANCOUNT <> 0
    THROW 59000, N'Xác nhận đúng CSDL thử, ngoài transaction.', 1;
IF @SoHoiVien IS NULL OR @SoHoatDong IS NULL OR @SoDangKy IS NULL OR @LuotMoiNgay IS NULL
 OR @Seed IS NULL OR @TuNgay IS NULL OR @DenNgay IS NULL OR @MaCNHoSo IS NULL OR @MaNVHoSo IS NULL
 OR @SoHoiVien NOT BETWEEN 10 AND 1000000 OR @SoHoatDong NOT BETWEEN 10 AND @SoHoiVien
 OR @SoDangKy < @SoHoatDong + @SoHoatDong/10 OR @SoDangKy > 1000000
 OR @LuotMoiNgay NOT BETWEEN 10 AND 1000000 OR @Seed NOT BETWEEN 0 AND 2147483646
 OR @TuNgay < '20260801' OR @DenNgay > '20261101' OR @TuNgay >= @DenNgay
    THROW 59001, N'Tham số ngoài phạm vi dataset v1 (08–10/2026).', 1;
IF SCHEMA_ID('task9_huy') IS NOT NULL OR EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE SDT LIKE '0989%')
    THROW 59002, N'Dataset đã tồn tại hoặc trùng vùng định danh 0989. Không ghi đè.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_SU ns JOIN dbo.CHUC_VU cv ON cv.MaChucVu=ns.MaChucVu
 JOIN dbo.LICH_SU_DIEU_CHUYEN dc ON dc.MaNV=ns.MaNV
 WHERE ns.MaNV=@MaNVHoSo AND cv.TenCV=N'LeTan' AND dc.MaCN=@MaCNHoSo
 AND dc.NgayBatDau<='20241001' AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>='20241001'))
    THROW 59003, N'Cần lễ tân đúng công tác tại ngày tạo hồ sơ 01/10/2024.', 1;
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC(N'CREATE SCHEMA task9_huy AUTHORIZATION dbo');
 CREATE TABLE task9_huy.CauHinh (PhienBan VARCHAR(30), Seed INT, SoHoiVien INT,
  SoHoatDong INT, SoDangKy INT, LuotMoiNgay INT, TuNgay DATE, DenNgay DATE);
 INSERT task9_huy.CauHinh VALUES ('task9-huy-v1',@Seed,@SoHoiVien,@SoHoatDong,@SoDangKy,@LuotMoiNgay,@TuNgay,@DenNgay);
 CREATE TABLE task9_huy.So (N INT PRIMARY KEY);
 ;WITH d AS (SELECT n FROM (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n))
 INSERT task9_huy.So
 SELECT a.n+10*b.n+100*c.n+1000*d.n+10000*e.n+100000*f.n+1
 FROM d a CROSS JOIN d b CROSS JOIN d c CROSS JOIN d d CROSS JOIN d e CROSS JOIN d f
 WHERE a.n+10*b.n+100*c.n+1000*d.n+10000*e.n+100000*f.n+1 <=
 (SELECT MAX(n) FROM (VALUES(@SoHoiVien),(@SoDangKy),(@LuotMoiNgay)) v(n));
 CREATE TABLE task9_huy.HoiVien (STT INT PRIMARY KEY, MaHV INT NOT NULL UNIQUE);
 CREATE TABLE task9_huy.Goi (MaGoi INT PRIMARY KEY, VaiTro VARCHAR(20) UNIQUE);
 CREATE TABLE task9_huy.Cong (STT INT PRIMARY KEY, MaCN INT UNIQUE, MaThietBi INT UNIQUE);
 INSERT task9_huy.Cong
 SELECT ROW_NUMBER() OVER(ORDER BY tb.MaCN),tb.MaCN,MIN(tb.MaThietBi)
 FROM dbo.THIET_BI tb JOIN dbo.CHI_NHANH cn ON cn.MaCN=tb.MaCN
 WHERE tb.Loai=N'ThietBiCong' AND tb.TrangThai=N'DangHoatDong' AND cn.TrangThai=N'HoatDong'
 AND cn.GioMoCua<='06:00' AND cn.GioDongCua>='22:00' GROUP BY tb.MaCN;
 IF (SELECT COUNT(*) FROM task9_huy.Cong) <> 12
    THROW 59004, N'Cần đủ 12 chi nhánh có cổng hoạt động, mở 06:00–22:00.', 1;
 INSERT dbo.HOI_VIEN (HoTen,SDT,Email,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
 SELECT CONCAT(N'T9 Huy ',N),CONCAT('0989',RIGHT('000000'+CONVERT(VARCHAR(6),N-1),6)),
 CONCAT('t9.huy.',N,'@example.invalid'),CONCAT('999999',RIGHT('000000'+CONVERT(VARCHAR(6),N-1),6)),
 CASE N%3 WHEN 0 THEN N'Nam' WHEN 1 THEN N'Nu' ELSE N'Khac' END,
 DATEADD(DAY,-N%8000,CONVERT(DATE,'20000101')),'2024-10-01T03:00:00',@MaCNHoSo,@MaNVHoSo
 FROM task9_huy.So WHERE N<=@SoHoiVien;
 INSERT task9_huy.HoiVien SELECT n.N,h.MaHV FROM task9_huy.So n JOIN dbo.HOI_VIEN h
 ON h.SDT=CONCAT('0989',RIGHT('000000'+CONVERT(VARCHAR(6),n.N-1),6)) WHERE n.N<=@SoHoiVien;
 INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,ThoiHanThang,SoBuoiPT,GiaTien)
 OUTPUT inserted.MaGoi,CASE inserted.LoaiGoi WHEN N'GoiPT' THEN 'PT' ELSE CONVERT(VARCHAR(20),inserted.ThoiHanThang) END INTO task9_huy.Goi
 VALUES(N'T9-HUY Trọn gói 3 tháng',N'TronGoi',3,NULL,1200000),
 (N'T9-HUY Trọn gói 6 tháng',N'TronGoi',6,NULL,2100000),
 (N'T9-HUY PT 36 buổi',N'GoiPT',NULL,36,3000000);
 CREATE TABLE task9_huy.YeuCauHoaDon (STT INT PRIMARY KEY, MaHV INT, MaGoi INT, MaCN INT,
  NgayLapUTC DATETIME2(0), NgayBatDau DATE, TrangThai NVARCHAR(20));
 -- Khóa ghép là (phiên bản dataset, STT); tuyệt đối không đoán MaHD theo IDENTITY.
 DECLARE @SoPT INT=@SoHoatDong/10, @SoCu INT=@SoDangKy-@SoHoatDong-@SoHoatDong/10;
 INSERT task9_huy.YeuCauHoaDon
 SELECT n.N,h.MaHV,g.MaGoi,c.MaCN,DATEADD(HOUR,3,CONVERT(DATETIME2(0),x.NgayBD)),x.NgayBD,
 CASE WHEN n.N<=@SoCu THEN N'HetHan' ELSE N'DangHoatDong' END
 FROM task9_huy.So n
 CROSS APPLY (SELECT CASE WHEN n.N<=@SoCu THEN (n.N-1)%@SoHoiVien+1
   WHEN n.N<=@SoCu+@SoPT THEN n.N-@SoCu ELSE n.N-@SoCu-@SoPT END AS HV,
   CASE WHEN n.N<=@SoCu THEN DATEADD(MONTH,6*((n.N-1)/@SoHoiVien),CONVERT(DATE,'20241101'))
   ELSE CONVERT(DATE,'20260501') END AS NgayBD,
   CASE WHEN n.N<=@SoCu THEN '3' WHEN n.N<=@SoCu+@SoPT THEN 'PT' ELSE '6' END AS VaiTro) x
 JOIN task9_huy.HoiVien h ON h.STT=x.HV JOIN task9_huy.Goi g ON g.VaiTro=x.VaiTro
 JOIN task9_huy.Cong c ON c.STT=(x.HV-1)%12+1 WHERE n.N<=@SoDangKy;
 IF EXISTS(SELECT 1 FROM task9_huy.YeuCauHoaDon WHERE TrangThai=N'HetHan' AND NgayBatDau>='20260501')
    THROW 59005, N'Quá nhiều kỳ cũ; giảm SoDangKy hoặc tăng SoHoiVien.', 1;
 CREATE TABLE task9_huy.HoaDon (STT INT PRIMARY KEY, MaHD INT NOT NULL UNIQUE);
 CREATE TABLE task9_huy.DangKy (STT INT PRIMARY KEY, MaDK INT NOT NULL UNIQUE);
 CREATE TABLE task9_huy.Log (MaCheckIn BIGINT PRIMARY KEY);
 COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
SELECT h.STT,h.MaHV,v.SDT,v.MaCN FROM task9_huy.HoiVien h JOIN dbo.HOI_VIEN v ON v.MaHV=h.MaHV ORDER BY h.STT;
SELECT y.*,g.LoaiGoi,g.GiaTien AS DonGia,1 AS SoLuong FROM task9_huy.YeuCauHoaDon y JOIN dbo.GOI_DICH_VU g ON g.MaGoi=y.MaGoi ORDER BY y.STT;
