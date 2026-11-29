// Chỉ chạy trong CSDL GUID riêng do registrationFixture tạo.
export async function prepareReportsFixture({ pool, sql, staffId }) {
  const r = await pool.request().input('Staff', sql.Int, staffId).query(`
    DECLARE @CV INT,@Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
    IF NOT EXISTS(SELECT 1 FROM dbo.CHUC_VU WHERE TenCV=N'QuanLy') INSERT dbo.CHUC_VU(TenCV,HeSoLuong) VALUES(N'QuanLy',1);
    SELECT @CV=MaChucVu FROM dbo.CHUC_VU WHERE TenCV=N'QuanLy';
    DECLARE @M TABLE(MaNV INT,MaCN INT);
    INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
      OUTPUT inserted.MaNV,inserted.MaCN_HienTai INTO @M
      VALUES(N'Quản lý CN04/05 CN1','19900101',N'Nam','0984444401','984444444401',@CV,1,10000000,'20200101'),
      (N'Quản lý CN04/05 CN2','19900101',N'Nữ','0984444402','984444444402',@CV,2,10000000,'20200101');
    INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet) SELECT MaNV,MaCN,'20200101',@Staff FROM @M;
    DECLARE @P TABLE(N INT,Name NVARCHAR(100),HomeCN INT,Kind NVARCHAR(50),StartOffset INT,EndOffset INT,Remaining INT,Status NVARCHAR(20),LastDays INT);
    INSERT @P VALUES
      (1,N'C405 Sắp hết 7 ngày, vắng 30',1,N'TronGoi',-60,7,NULL,N'DangHoatDong',30),
      (2,N'C405 Chưa sắp hết 8 ngày',1,N'TronGoi',-60,8,NULL,N'DangHoatDong',29),
      (3,N'C405 Chưa từng đến đúng 30',1,N'TronGoi',-30,60,NULL,N'DangHoatDong',NULL),
      (4,N'C405 Chưa từng đến 31',1,N'TronGoi',-31,60,NULL,N'DangHoatDong',NULL),
      (5,N'C405 Chưa bắt đầu',1,N'TronGoi',1,60,NULL,N'DangHoatDong',NULL),
      (6,N'C405 Hết hạn',1,N'TronGoi',-90,-1,NULL,N'HetHan',40),
      (7,N'C405 Đã hủy',1,N'TronGoi',-60,3,NULL,N'DaHuy',40),
      (8,N'C405 PT 3 buổi CN1 hồ sơ CN2',2,N'GoiPT',-31,NULL,3,N'DangHoatDong',1),
      (9,N'C405 PT 4 buổi',1,N'GoiPT',-31,NULL,4,N'DangHoatDong',1),
      (10,N'C405 PT hết buổi',1,N'GoiPT',-31,NULL,0,N'HetHan',40),
      (11,N'C405 PT CN2 hồ sơ CN1',1,N'GoiPT',-31,NULL,2,N'DangHoatDong',1),
      (12,N'C405 Trọn gói hồ sơ CN2',2,N'TronGoi',-60,3,NULL,N'DangHoatDong',1),
      (13,N'C405 Vừa tập tại CN2',1,N'TronGoi',-60,60,NULL,N'DangHoatDong',0),
      (14,N'C405 PT 1 buổi',1,N'GoiPT',-31,NULL,1,N'DangHoatDong',1),
      (15,N'C405 PT chưa bắt đầu',1,N'GoiPT',1,NULL,3,N'DangHoatDong',NULL),
      (16,N'C405 Check-in A',1,NULL,0,NULL,NULL,N'DangHoatDong',NULL),
      (17,N'C405 Check-in B',1,NULL,0,NULL,NULL,N'DangHoatDong',NULL),
      (18,N'C405 Hết hạn hôm nay',1,N'TronGoi',-60,0,NULL,N'DangHoatDong',1);
    DECLARE @H TABLE(MaHV INT,HoTen NVARCHAR(100));
    INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,MaCN,MaNV)
      OUTPUT inserted.MaHV,inserted.HoTen INTO @H
      SELECT Name,'0974444'+RIGHT('000'+CONVERT(VARCHAR(3),N),3),'974444444'+RIGHT('000'+CONVERT(VARCHAR(3),N),3),N'Nam','20000101',HomeCN,@Staff FROM @P;
    DECLARE @Bills TABLE(MaHV INT,MaHD INT);
    INSERT dbo.HOA_DON(MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
      OUTPUT inserted.MaHV,inserted.MaHD INTO @Bills SELECT h.MaHV,@Staff,1,N'TaiQuay',N'TienMat',100000,0 FROM @H h JOIN @P p ON p.Name=h.HoTen WHERE p.Kind IS NOT NULL;
    DECLARE @Tron INT=(SELECT MIN(MaGoi) FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'TronGoi'),@PT INT=(SELECT MIN(MaGoi) FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'GoiPT');
    INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) SELECT b.MaHD,IIF(p.Kind=N'TronGoi',@Tron,@PT),1,100000 FROM @Bills b JOIN @H h ON h.MaHV=b.MaHV JOIN @P p ON p.Name=h.HoTen;
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayBatDau,NgayHetHan,SoBuoiTong,SoBuoiConLai,TrangThai)
      SELECT b.MaHV,IIF(p.Kind=N'TronGoi',@Tron,@PT),b.MaHD,CASE WHEN p.Kind=N'GoiPT' THEN IIF(p.N=11,2,1) END,
        DATEADD(DAY,p.StartOffset,@Ngay),DATEADD(DAY,p.EndOffset,@Ngay),CASE WHEN p.Kind=N'GoiPT' THEN 12 END,p.Remaining,p.Status
      FROM @Bills b JOIN @H h ON h.MaHV=b.MaHV JOIN @P p ON p.Name=h.HoTen;
    DECLARE @Gate1 INT=(SELECT MIN(MaThietBi) FROM dbo.THIET_BI WHERE MaCN=1 AND Loai=N'ThietBiCong'),@Gate2 INT=(SELECT MIN(MaThietBi) FROM dbo.THIET_BI WHERE MaCN=2 AND Loai=N'ThietBiCong');
    INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi,GioVao)
      SELECT h.MaHV,2,@Gate2,DATEADD(HOUR,3,CONVERT(DATETIME2(0),DATEADD(DAY,-p.LastDays,@Ngay))) FROM @H h JOIN @P p ON p.Name=h.HoTen WHERE p.LastDays IS NOT NULL;
    DECLARE @A INT=(SELECT MaHV FROM @H WHERE HoTen=N'C405 Check-in A'),@B INT=(SELECT MaHV FROM @H WHERE HoTen=N'C405 Check-in B');
    INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi,GioVao)
      SELECT IIF(s=71999,@B,@A),1,@Gate1,DATEADD(SECOND,s,DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@Ngay))) FROM (VALUES(-1),(0),(61199),(61200),(71999),(72000),(86399),(86400)) v(s);
    SELECT (SELECT MaNV FROM @M WHERE MaCN=1) AS Manager1,(SELECT MaNV FROM @M WHERE MaCN=2) AS Manager2,
      @Ngay AS NgayVN,@Gate1 AS Gate1,@Gate2 AS Gate2,@A AS CheckInA,@B AS CheckInB;
    SELECT p.N,h.MaHV FROM @H h JOIN @P p ON p.Name=h.HoTen ORDER BY p.N;
  `);
  return { ...r.recordsets[0][0], NgayVN: r.recordsets[0][0].NgayVN.toISOString().slice(0, 10), members: Object.fromEntries(r.recordsets[1].map(p => [p.N, p.MaHV])) };
}
