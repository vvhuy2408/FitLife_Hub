-- Bước 3: sinh theo lô NGÀY, giờ VN, lưu UTC; giữ nguyên index/ràng buộc.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @CsdlThu SYSNAME=NULL;
IF @CsdlThu IS NULL OR @CsdlThu<>DB_NAME() OR DB_ID()<=4 OR @@TRANCOUNT<>0
 THROW 59030,N'Xác nhận CSDL thử, ngoài transaction.',1;
IF EXISTS(SELECT 1 FROM task9_huy.Log) THROW 59031,N'Đã có log của lần nạp. Dùng CSDL mới nếu cần chạy lại.',1;
IF (SELECT COUNT(*) FROM task9_huy.DangKy)<>(SELECT SoDangKy FROM task9_huy.CauHinh)
 THROW 59032,N'Phải hoàn tất đăng ký trước khi sinh log.',1;
DECLARE @Ngay DATE,@Den DATE,@MoiNgay INT,@SoHV INT,@Seed INT,@CaoDiem INT,@Hot INT;
SELECT @Ngay=TuNgay,@Den=DenNgay,@MoiNgay=LuotMoiNgay,@SoHV=SoHoatDong,@Seed=Seed FROM task9_huy.CauHinh;
SET @CaoDiem=@MoiNgay*65/100; SET @Hot=@SoHV/5;
-- Cache tạm quyền từ đúng đăng ký/hóa đơn đã đối soát; không thêm index vào bảng nghiệp vụ.
SELECT dk.MaHV,dk.NgayDangKy,dk.NgayBatDau,dk.NgayHetHan,th.NgayKichHoat INTO #QuyenLog
FROM task9_huy.DangKy m JOIN dbo.DANG_KY_GOI dk ON dk.MaDK=m.MaDK
JOIN task9_huy.YeuCauHoaDon y ON y.STT=m.STT JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
JOIN dbo.THE_HOI_VIEN th ON th.MaHV=dk.MaHV AND th.TrangThai=N'DangHoatDong'
WHERE g.LoaiGoi=N'TronGoi' AND g.ThoiHanThang=6 AND dk.TrangThai<>N'DaHuy';
CREATE UNIQUE CLUSTERED INDEX IX_QuyenLog ON #QuyenLog(MaHV);
WHILE @Ngay<@Den
BEGIN
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @KeHoach TABLE(MaHV INT,MaCN INT,MaThietBi INT,GioVao DATETIME2(0));
  INSERT @KeHoach
  SELECT h.MaHV,c.MaCN,c.MaThietBi,DATEADD(SECOND,t.GiayVN-7*3600,CONVERT(DATETIME2(0),@Ngay))
  FROM task9_huy.So n
  CROSS APPLY (SELECT CONVERT(BIGINT,DATEDIFF(DAY,'20260801',@Ngay))*@MoiNgay+n.N-1 AS K) k
  CROSS APPLY (SELECT CASE WHEN n.N<=@MoiNgay*60/100
     THEN CONVERT(INT,(k.K+@Seed)%@Hot)+1
     ELSE @Hot+CONVERT(INT,(k.K+@Seed)%(@SoHV-@Hot))+1 END AS HV,
   CASE WHEN n.N<=@CaoDiem THEN 17*3600+CONVERT(INT,(CONVERT(BIGINT,n.N-1)*10800)/@CaoDiem)
    ELSE CONVERT(INT,(CONVERT(BIGINT,n.N-@CaoDiem-1)*46800)/(@MoiNgay-@CaoDiem)) END AS Slot) x
  CROSS APPLY (SELECT CASE WHEN n.N<=@CaoDiem THEN x.Slot ELSE 6*3600+x.Slot+CASE WHEN x.Slot>=39600 THEN 10800 ELSE 0 END END AS GiayVN) t
  JOIN task9_huy.HoiVien h ON h.STT=x.HV JOIN task9_huy.Cong c ON c.STT=CONVERT(INT,(k.K+@Seed)%12)+1
  WHERE n.N<=@MoiNgay;
  -- Có thẻ và một gói Trọn gói hợp lệ từ nguồn hóa đơn tại từng thời điểm.
  -- Không dùng số buổi PT hiện tại để khẳng định quyền trong quá khứ.
  IF EXISTS(SELECT 1 FROM @KeHoach k WHERE NOT EXISTS(
   SELECT 1 FROM #QuyenLog dk
   WHERE dk.MaHV=k.MaHV
    AND dk.NgayDangKy<=k.GioVao AND dk.NgayBatDau<=@Ngay AND dk.NgayHetHan>=@Ngay
    AND dk.NgayKichHoat<=k.GioVao))
   THROW 59033,N'Log không có quyền lịch sử/thẻ. Dừng lô ngày.',1;
  INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi,GioVao)
  OUTPUT inserted.MaCheckIn INTO task9_huy.Log
  SELECT MaHV,MaCN,MaThietBi,GioVao FROM @KeHoach;
  COMMIT;
  DELETE FROM @KeHoach;
  SET @Ngay=DATEADD(DAY,1,@Ngay);
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END;
