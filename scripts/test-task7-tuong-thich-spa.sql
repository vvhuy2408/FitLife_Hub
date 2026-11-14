/*
    Task 7 — Vỹ: thử tương thích CA_DAY với Task 6 Spa vừa được merge.
    Chỉ chạy từ test-task7-pt.ps1 trong CSDL GUID của chính lượt thử.
    Cần schema hiện tại, SP đặt/hủy Spa, trigger giữ phân công và trigger Task 7.
    Fixture Task7S là dữ liệu tổng hợp; runner xóa toàn bộ CSDL sau khi chạy.
    Không bọc transaction ngoài: các SP Spa quản lý transaction riêng.
*/
SET NOCOUNT ON;
IF DB_NAME() NOT LIKE N'FitLife[_]Task7[_]PT[_]Test[_]%'
   OR LEN(DB_NAME())<>LEN(N'FitLife_Task7_PT_Test_')+32
   OR RIGHT(DB_NAME(),32) LIKE N'%[^0-9a-f]%'
    THROW 58960,N'Bộ thử tương thích Spa chỉ chạy trong CSDL GUID Task 7 PT.',1;
IF @@TRANCOUNT<>0
BEGIN
    RAISERROR(N'Chạy bộ thử tương thích Spa ngoài transaction của bên gọi.',16,1);
    RETURN;
END;
SET IMPLICIT_TRANSACTIONS OFF;
SET XACT_ABORT ON;

DECLARE @Truoc NVARCHAR(MAX),@Sau NVARCHAR(MAX);
SELECT @Truoc=
    (SELECT * FROM dbo.LICH_HEN_PT ORDER BY MaLichHen FOR XML RAW('r'),ROOT('lh'))
  + (SELECT * FROM dbo.DANG_KY_GOI ORDER BY MaDK FOR XML RAW('r'),ROOT('dk'))
  + (SELECT * FROM dbo.CHI_TIET_BUOI_TAP ORDER BY MaBuoiTap FOR XML RAW('r'),ROOT('bt'))
  + (SELECT * FROM dbo.HOA_HONG_BUOI_TAP ORDER BY MaHoaHong FOR XML RAW('r'),ROOT('hh'))
  + (SELECT * FROM dbo.CHI_SO_THE_HINH ORDER BY MaInBody FOR XML RAW('r'),ROOT('ib'))
  + (SELECT * FROM dbo.DANH_GIA_PT ORDER BY MaDanhGia FOR XML RAW('r'),ROOT('dg'));

DECLARE @CN INT,@CVLT INT,@CVKTV INT,@LT INT,@KTV INT,@HV INT,@Goi INT,
    @HD INT,@DichVu1 INT,@DichVu2 INT,@Ca INT,@Lich INT,@LichDau INT,@Loi INT;
DECLARE @Ngay DATE=DATEADD(DAY,10,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())));

SELECT @CVLT=MaChucVu FROM dbo.CHUC_VU WHERE TenCV=N'LeTan';
IF @CVLT IS NULL
BEGIN
    INSERT dbo.CHUC_VU(TenCV) VALUES(N'LeTan');
    SET @CVLT=CONVERT(INT,SCOPE_IDENTITY());
END;
SELECT @CVKTV=MaChucVu FROM dbo.CHUC_VU WHERE TenCV=N'KTV_Spa';
IF @CVKTV IS NULL
BEGIN
    INSERT dbo.CHUC_VU(TenCV) VALUES(N'KTV_Spa');
    SET @CVKTV=CONVERT(INT,SCOPE_IDENTITY());
END;
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt,GioMoCua,GioDongCua)
VALUES(N'Task7S Spa',N'Fixture tương thích Task 7','0988900001','06:00','22:00');
SET @CN=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Task7S lễ tân','19900101',N'Nam','0988900002','889000000002',@CVLT,@CN,10000000,'20200101');
SET @LT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Task7S kỹ thuật viên','19900101',N'Nam','0988900003','889000000003',@CVKTV,@CN,10000000,'20200101');
SET @KTV=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet)
VALUES(@LT,@CN,'20200101',@LT),(@KTV,@CN,'20200101',@LT);
INSERT dbo.KY_THUAT_VIEN(MaKTV) VALUES(@KTV);
INSERT dbo.CHUYEN_MON(TenChuyenMon,LoaiChuyenMon) VALUES(N'Task7S dịch vụ 1',N'Spa');
SET @DichVu1=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHUYEN_MON(TenChuyenMon,LoaiChuyenMon) VALUES(N'Task7S dịch vụ 2',N'Spa');
SET @DichVu2=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.KTV_CHUYEN_MON(MaKTV,MaChuyenMon) VALUES(@KTV,@DichVu1),(@KTV,@DichVu2);
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'Task7S hội viên','0988900004','889000000004',N'Nam','20000101','20250101',@CN,@LT);
SET @HV=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,GiaTien) VALUES(N'Task7S vé Spa chung',N'VeSpaLe',300000);
SET @Goi=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
VALUES(DATEADD(DAY,-1,SYSUTCDATETIME()),@HV,@LT,@CN,N'TaiQuay',N'TienMat',300000,0);
SET @HD=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES(@HD,@Goi,1,300000);

-- Ca riêng này không có lịch PT để chứng minh bảo vệ từ tham chiếu Spa.
SELECT @Ca=MaCa FROM dbo.CA_DAY WHERE GioBatDau='06:00' AND GioKetThuc='07:00';
IF @Ca IS NULL
BEGIN
    INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'Task7S 06-07','06:00','07:00');
    SET @Ca=CONVERT(INT,SCOPE_IDENTITY());
END;
IF EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT WHERE MaCa=@Ca)
   OR EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA WHERE MaCa=@Ca)
    THROW 58961,N'Ca fixture Spa phải chưa được lịch PT/Spa nào tham chiếu.',1;

EXEC dbo.sp_DatLichHenSpa @MaHV=@HV,@MaHD=@HD,@MaKTV=@KTV,
    @MaChuyenMon=@DichVu1,@NgayHen=@Ngay,@MaCa=@Ca,@MaLichSpa=@Lich OUTPUT;
SET @LichDau=@Lich;
IF @Lich IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA
    WHERE MaLichSpa=@Lich AND MaHV=@HV AND MaHD=@HD AND MaCN=@CN AND MaKTV=@KTV
      AND MaChuyenMon=@DichVu1 AND MaCa=@Ca AND NgayHen=@Ngay AND TrangThai=N'DaDat')
    THROW 58962,N'Đặt Spa không ghi đúng dịch vụ/ca/chủ vé trong schema mới.',1;

SET @Loi=0;
BEGIN TRY
    UPDATE dbo.CA_DAY SET GioBatDau='07:00',GioKetThuc='08:00' WHERE MaCa=@Ca;
END TRY
BEGIN CATCH
    SET @Loi=ERROR_NUMBER();
END CATCH;
IF @Loi<>58608 OR NOT EXISTS(SELECT 1 FROM dbo.CA_DAY
    WHERE MaCa=@Ca AND GioBatDau='06:00' AND GioKetThuc='07:00')
    THROW 58963,N'Trigger Task 7 không giữ giờ ca được tham chiếu riêng bởi lịch Spa.',1;

SET @Loi=0;
BEGIN TRY
    DELETE dbo.KTV_CHUYEN_MON WHERE MaKTV=@KTV AND MaChuyenMon=@DichVu1;
END TRY
BEGIN CATCH
    SET @Loi=ERROR_NUMBER();
END CATCH;
IF @Loi<>56213 OR NOT EXISTS(SELECT 1 FROM dbo.KTV_CHUYEN_MON
    WHERE MaKTV=@KTV AND MaChuyenMon=@DichVu1)
    THROW 58964,N'Trigger Spa không giữ phân công đang có lịch sắp tới.',1;

EXEC dbo.sp_HuyLichHenSpa @MaHV=@HV,@MaLichSpa=@Lich;
IF NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA
    WHERE MaLichSpa=@Lich AND TrangThai=N'DaHuy' AND ThoiDiemHuy IS NOT NULL AND MaChuyenMon=@DichVu1)
    THROW 58965,N'Hủy Spa không giải phóng vé hoặc làm mất dịch vụ lịch sử.',1;
DELETE dbo.KTV_CHUYEN_MON WHERE MaKTV=@KTV AND MaChuyenMon=@DichVu1;
IF EXISTS(SELECT 1 FROM dbo.KTV_CHUYEN_MON WHERE MaKTV=@KTV AND MaChuyenMon=@DichVu1)
    THROW 58966,N'Không thu hồi được phân công sau khi đã hủy lịch tương lai.',1;

SET @Lich=NULL;
EXEC dbo.sp_DatLichHenSpa @MaHV=@HV,@MaHD=@HD,@MaKTV=@KTV,
    @MaChuyenMon=@DichVu2,@NgayHen=@Ngay,@MaCa=@Ca,@MaLichSpa=@Lich OUTPUT;
IF @Lich IS NULL OR @Lich=@LichDau OR NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA
    WHERE MaLichSpa=@Lich AND MaHD=@HD AND MaChuyenMon=@DichVu2 AND TrangThai=N'DaDat')
    OR NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA
    WHERE MaLichSpa=@LichDau AND MaChuyenMon=@DichVu1 AND TrangThai=N'DaHuy')
    THROW 58967,N'Vé Spa dùng chung không đặt lại được dịch vụ khác sau hủy.',1;
EXEC dbo.sp_HuyLichHenSpa @MaHV=@HV,@MaLichSpa=@Lich;

SELECT @Sau=
    (SELECT * FROM dbo.LICH_HEN_PT ORDER BY MaLichHen FOR XML RAW('r'),ROOT('lh'))
  + (SELECT * FROM dbo.DANG_KY_GOI ORDER BY MaDK FOR XML RAW('r'),ROOT('dk'))
  + (SELECT * FROM dbo.CHI_TIET_BUOI_TAP ORDER BY MaBuoiTap FOR XML RAW('r'),ROOT('bt'))
  + (SELECT * FROM dbo.HOA_HONG_BUOI_TAP ORDER BY MaHoaHong FOR XML RAW('r'),ROOT('hh'))
  + (SELECT * FROM dbo.CHI_SO_THE_HINH ORDER BY MaInBody FOR XML RAW('r'),ROOT('ib'))
  + (SELECT * FROM dbo.DANH_GIA_PT ORDER BY MaDanhGia FOR XML RAW('r'),ROOT('dg'));
IF CONVERT(VARBINARY(MAX),@Truoc)<>CONVERT(VARBINARY(MAX),@Sau)
    THROW 58968,N'Luồng Spa làm thay đổi lịch/buổi/InBody/đánh giá/hoa hồng hoặc bộ đếm PT.',1;
IF @@TRANCOUNT<>0
    THROW 58969,N'Luồng Spa để lại transaction đang mở.',1;

SELECT 9 AS SoKiemTraSpa,
    N'Đạt: schema Spa mới, đặt/hủy/đặt lại dịch vụ, CA_DAY, phân công và dữ liệu PT giữ nguyên' AS KetQua;
