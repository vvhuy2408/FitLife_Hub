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
-- BEGIN TEN_HOI_VIEN_V2_DANH_MUC
 -- Tên Việt giả lập, tái lập theo seed/STT. Không phải thông tin người thật.
 -- Họ phổ biến có trọng số; tên có thể trùng như dữ liệu thực tế.
 DECLARE @HoMau TABLE (STT INT PRIMARY KEY,Chu NVARCHAR(40));
 DECLARE @DemMau TABLE (Loai CHAR(1),STT INT,Chu NVARCHAR(40),PRIMARY KEY(Loai,STT));
 DECLARE @TenMau TABLE (Loai CHAR(1),STT INT,Chu NVARCHAR(40),PRIMARY KEY(Loai,STT));
 INSERT @HoMau VALUES
 (1,N'Nguyễn'),(2,N'Nguyễn'),(3,N'Nguyễn'),(4,N'Nguyễn'),
 (5,N'Nguyễn'),(6,N'Nguyễn'),(7,N'Nguyễn'),(8,N'Nguyễn'),
 (9,N'Nguyễn'),(10,N'Nguyễn'),(11,N'Nguyễn'),(12,N'Nguyễn'),
 (13,N'Trần'),(14,N'Trần'),(15,N'Trần'),(16,N'Trần'),
 (17,N'Trần'),(18,N'Lê'),(19,N'Lê'),(20,N'Lê'),
 (21,N'Lê'),(22,N'Phạm'),(23,N'Phạm'),(24,N'Phạm'),
 (25,N'Hoàng'),(26,N'Huỳnh'),(27,N'Phan'),(28,N'Vũ'),
 (29,N'Võ'),(30,N'Đặng'),(31,N'Bùi'),(32,N'Đỗ'),
 (33,N'Hồ'),(34,N'Ngô'),(35,N'Dương'),(36,N'Lý'),
 (37,N'Đinh'),(38,N'Trịnh'),(39,N'Lương'),(40,N'Cao');
 INSERT @DemMau VALUES
 ('M',1,N'Văn'),('M',2,N'Đức'),('M',3,N'Quốc'),('M',4,N'Minh'),
 ('M',5,N'Hoàng'),('M',6,N'Hữu'),('M',7,N'Duy'),('M',8,N'Tuấn'),
 ('M',9,N'Gia'),('M',10,N'Thành'),('M',11,N'Trọng'),('M',12,N'Nhật'),
 ('M',13,N'Xuân'),('M',14,N'Đình'),('M',15,N'Bảo'),('M',16,N'Anh'),
 ('M',17,N'Ngọc'),('M',18,N'Chí'),('M',19,N'Khánh'),('M',20,N'Trung'),
 ('M',21,N'Hoàng Minh'),('M',22,N'Đức Anh'),('M',23,N'Gia Bảo'),('M',24,N'Nhật Minh'),
 ('M',25,N'Hữu Đức'),('M',26,N'Đình Quốc'),('M',27,N'Trọng Đức'),('M',28,N'Xuân Minh'),
 ('F',1,N'Thị'),('F',2,N'Ngọc'),('F',3,N'Thùy'),('F',4,N'Thanh'),
 ('F',5,N'Thu'),('F',6,N'Minh'),('F',7,N'Khánh'),('F',8,N'Hoài'),
 ('F',9,N'Quỳnh'),('F',10,N'Diệu'),('F',11,N'Bảo'),('F',12,N'Lan'),
 ('F',13,N'Phương'),('F',14,N'Hồng'),('F',15,N'Trúc'),('F',16,N'Gia'),
 ('F',17,N'Kim'),('F',18,N'Xuân'),('F',19,N'Mai'),('F',20,N'Nhật'),
 ('F',21,N'Thị Ngọc'),('F',22,N'Thị Thu'),('F',23,N'Thị Thanh'),('F',24,N'Hoàng Ngọc'),
 ('F',25,N'Ngọc Bảo'),('F',26,N'Thị Hoài'),('F',27,N'Thị Minh'),('F',28,N'Thị Thùy'),
 ('U',1,N'Thanh'),('U',2,N'Ngọc'),('U',3,N'Minh'),('U',4,N'Khánh'),
 ('U',5,N'Gia'),('U',6,N'Bảo'),('U',7,N'Anh'),('U',8,N'Hoài'),
 ('U',9,N'Nhật'),('U',10,N'Xuân'),('U',11,N'Hải'),('U',12,N'Duy'),
 ('U',13,N'Thiên'),('U',14,N'Trường'),('U',15,N'An'),('U',16,N'Tường'),
 ('U',17,N'Hồng'),('U',18,N'Kiều'),('U',19,N'Vĩnh'),('U',20,N'Quốc'),
 ('U',21,N'Hoàng Minh'),('U',22,N'Gia Bảo'),('U',23,N'Nhật Minh'),('U',24,N'Thanh Ngọc'),
 ('U',25,N'Hoài An'),('U',26,N'Bảo Minh'),('U',27,N'Thiên Minh'),('U',28,N'Khánh Ngọc');
 INSERT @TenMau VALUES
 ('M',1,N'An'),('M',2,N'Anh'),('M',3,N'Bảo'),('M',4,N'Bình'),
 ('M',5,N'Cường'),('M',6,N'Dũng'),('M',7,N'Đạt'),('M',8,N'Đức'),
 ('M',9,N'Duy'),('M',10,N'Đăng'),('M',11,N'Dương'),('M',12,N'Hải'),
 ('M',13,N'Hiếu'),('M',14,N'Hoàng'),('M',15,N'Hùng'),('M',16,N'Huy'),
 ('M',17,N'Khang'),('M',18,N'Khánh'),('M',19,N'Kiên'),('M',20,N'Khôi'),
 ('M',21,N'Long'),('M',22,N'Lâm'),('M',23,N'Minh'),('M',24,N'Nam'),
 ('M',25,N'Nghĩa'),('M',26,N'Nhân'),('M',27,N'Phong'),('M',28,N'Phúc'),
 ('M',29,N'Quân'),('M',30,N'Quang'),('M',31,N'Sơn'),('M',32,N'Tài'),
 ('M',33,N'Thắng'),('M',34,N'Thành'),('M',35,N'Thiện'),('M',36,N'Thịnh'),
 ('M',37,N'Trí'),('M',38,N'Trung'),('M',39,N'Tuấn'),('M',40,N'Việt'),
 ('F',1,N'An'),('F',2,N'Anh'),('F',3,N'Ánh'),('F',4,N'Bích'),
 ('F',5,N'Châu'),('F',6,N'Chi'),('F',7,N'Diệp'),('F',8,N'Dung'),
 ('F',9,N'Duyên'),('F',10,N'Giang'),('F',11,N'Hà'),('F',12,N'Hân'),
 ('F',13,N'Hạnh'),('F',14,N'Hiền'),('F',15,N'Hoa'),('F',16,N'Hương'),
 ('F',17,N'Huyền'),('F',18,N'Khánh'),('F',19,N'Lan'),('F',20,N'Linh'),
 ('F',21,N'Loan'),('F',22,N'Ly'),('F',23,N'Mai'),('F',24,N'My'),
 ('F',25,N'Ngân'),('F',26,N'Ngọc'),('F',27,N'Nhi'),('F',28,N'Nhung'),
 ('F',29,N'Phương'),('F',30,N'Quỳnh'),('F',31,N'Thảo'),('F',32,N'Thi'),
 ('F',33,N'Trang'),('F',34,N'Trâm'),('F',35,N'Trinh'),('F',36,N'Tú'),
 ('F',37,N'Uyên'),('F',38,N'Vân'),('F',39,N'Vy'),('F',40,N'Yến'),
 ('U',1,N'An'),('U',2,N'Anh'),('U',3,N'Bảo'),('U',4,N'Bình'),
 ('U',5,N'Châu'),('U',6,N'Dương'),('U',7,N'Giang'),('U',8,N'Hà'),
 ('U',9,N'Hải'),('U',10,N'Hân'),('U',11,N'Khánh'),('U',12,N'Khuê'),
 ('U',13,N'Lâm'),('U',14,N'Linh'),('U',15,N'Minh'),('U',16,N'Ngọc'),
 ('U',17,N'Nhật'),('U',18,N'Phong'),('U',19,N'Phúc'),('U',20,N'Phương'),
 ('U',21,N'Quỳnh'),('U',22,N'Sơn'),('U',23,N'Thanh'),('U',24,N'Thiên'),
 ('U',25,N'Trúc'),('U',26,N'Tú'),('U',27,N'Vân'),('U',28,N'Việt'),
 ('U',29,N'Vy'),('U',30,N'Xuân'),('U',31,N'Bách'),('U',32,N'Đan'),
 ('U',33,N'Hạ'),('U',34,N'Hiền'),('U',35,N'Khang'),('U',36,N'Lam'),
 ('U',37,N'Nguyên'),('U',38,N'Nhiên'),('U',39,N'Quân'),('U',40,N'Tường');
 -- END TEN_HOI_VIEN_V2_DANH_MUC
 INSERT dbo.HOI_VIEN (HoTen,SDT,Email,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
 SELECT tenViet.HoTen,CONCAT('0989',RIGHT('000000'+CONVERT(VARCHAR(6),N-1),6)),
 CONCAT('t9.huy.',N,'@example.invalid'),CONCAT('999999',RIGHT('000000'+CONVERT(VARCHAR(6),N-1),6)),
 n.GioiTinh,
 DATEADD(DAY,-N%8000,CONVERT(DATE,'20000101')),'2024-10-01T03:00:00',@MaCNHoSo,@MaNVHoSo
 FROM (SELECT N,CASE N%3 WHEN 0 THEN N'Nam' WHEN 1 THEN N'Nu' ELSE N'Khac' END GioiTinh
  FROM task9_huy.So WHERE N<=@SoHoiVien) n
 -- BEGIN TEN_HOI_VIEN_V2_GHEP
 CROSS APPLY(SELECT HASHBYTES('SHA2_256',CONCAT(CONVERT(NVARCHAR(20),@Seed),N':',n.N)) B,
  CASE n.GioiTinh WHEN N'Nam' THEN 'M' WHEN N'Nu' THEN 'F' ELSE 'U' END Loai) b
 CROSS APPLY(SELECT
  ABS(CONVERT(BIGINT,CONVERT(INT,SUBSTRING(b.B,1,4)))) Ho,
  ABS(CONVERT(BIGINT,CONVERT(INT,SUBSTRING(b.B,5,4)))) Dem,
  ABS(CONVERT(BIGINT,CONVERT(INT,SUBSTRING(b.B,9,4)))) Ten) k
 JOIN @HoMau ho ON ho.STT=1+k.Ho%40
 JOIN @DemMau dem ON dem.Loai=b.Loai AND dem.STT=1+k.Dem%28
 JOIN @TenMau ten ON ten.Loai=b.Loai AND ten.STT=1+k.Ten%40
 JOIN @TenMau ke ON ke.Loai=b.Loai AND ke.STT=1+ten.STT%40
 CROSS APPLY(SELECT CONCAT(ho.Chu,N' ',dem.Chu,N' ',
  CASE WHEN RIGHT(dem.Chu,LEN(ten.Chu))=ten.Chu THEN ke.Chu ELSE ten.Chu END) HoTen) tenViet
 -- END TEN_HOI_VIEN_V2_GHEP
;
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
