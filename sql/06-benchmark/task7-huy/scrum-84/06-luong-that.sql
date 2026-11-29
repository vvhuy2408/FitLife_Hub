SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;

IF DB_NAME() NOT LIKE 'FitLife[_]Ghep[_]Huy[_]%' OR OBJECT_ID('dbo.T7_HUY_BAN_GIAO','U') IS NULL
    THROW 52000, N'Chỉ dùng bản ghép thử được runner tạo.', 1;
DECLARE @Bo VARCHAR(48)='T7-HUY-TICH-HOP-V1';
DECLARE @CN INT,@NV INT,@HV_A INT,@KTV INT,@CM INT,@Ca INT,@GoiTron INT,@GoiSpa INT;
SELECT @CN=MAX(CASE WHEN Khoa='CN' THEN Ma END),
    @NV=MAX(CASE WHEN Khoa='LE_TAN' THEN Ma END),
    @HV_A=MAX(CASE WHEN Khoa='HV_A' THEN Ma END),
    @KTV=MAX(CASE WHEN Khoa='KTV' THEN Ma END),
    @CM=MAX(CASE WHEN Khoa='CM' THEN Ma END),
    @Ca=MAX(CASE WHEN Khoa='CA' THEN Ma END),
    @GoiTron=MAX(CASE WHEN Khoa='GOI_TRON' THEN Ma END),
    @GoiSpa=MAX(CASE WHEN Khoa='GOI_SPA' THEN Ma END)
FROM dbo.T7_HUY_BAN_GIAO WHERE BoSeed=@Bo;
IF @CN IS NULL OR @NV IS NULL OR @HV_A IS NULL OR @KTV IS NULL OR @CM IS NULL OR @Ca IS NULL OR @GoiTron IS NULL OR @GoiSpa IS NULL
    THROW 52001,N'Thiếu mã trong manifest seed.',1;
IF EXISTS(SELECT 1 FROM dbo.HOI_VIEN WHERE SDT='0987840084')
    THROW 52002,N'Chỉ chạy một lần trên bản ghép thử mới.',1;
DECLARE @Cong INT=(SELECT MIN(MaThietBi) FROM dbo.THIET_BI WHERE MaCN=@CN
  AND Loai=N'ThietBiCong' AND TrangThai=N'DangHoatDong');
IF @Cong IS NULL THROW 52003,N'Thiếu cổng hoạt động.',1;

-- Mua mới qua thủ tục Quyên, cấp thẻ qua thủ tục Huy rồi check-in.
DECLARE @HV INT,@HD INT,@DK INT,@SoDK INT,@The INT,@QR VARCHAR(255),@LogBefore BIGINT,@MaLog BIGINT;
DECLARE @Ngay DATE=CONVERT(date,DATEADD(hour,7,SYSUTCDATETIME())),@DS dbo.DS_GOI_BAN;
EXEC dbo.sp_DangKyHoiVien N'SCRUM-84 mua thử','0987840084','998400000084','20000101',N'Khac',@CN,@NV,NULL,@HV OUTPUT;
INSERT @DS VALUES(@GoiTron,1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',
    @DanhSachGoi=@DS,@MaCN=@CN,@MaNV=@NV,@MaHD=@HD OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
SELECT @DK=MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=@HD AND MaHV=@HV
    AND TrangThai=N'DangHoatDong' AND @Ngay BETWEEN NgayBatDau AND NgayHetHan;
IF ISNULL(@SoDK,-1)<>1 OR @DK IS NULL OR
    (SELECT COUNT(*) FROM dbo.LICH_SU_TICH_DIEM WHERE MaHD=@HD)<>1
    THROW 52004,N'Hóa đơn mua mới thiếu đăng ký hoặc dấu vết Loyalty.',1;
EXEC dbo.sp_QuanLyTheHoiVien @MaHV=@HV,@ThaoTac='CAP',@MaTheMoi=@The OUTPUT;
SELECT @QR=MaQR FROM dbo.THE_HOI_VIEN WHERE MaThe=@The AND MaHV=@HV;
IF @QR IS NULL THROW 52005,N'Không tìm được thẻ mới.',1;
SELECT @LogBefore=COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HV;
EXEC dbo.sp_KiemTraCheckIn @MaQR=@QR,@MaThietBi=@Cong;
SELECT @MaLog=MAX(MaCheckIn) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HV AND MaCN=@CN AND MaThietBi=@Cong;
IF @MaLog IS NULL OR (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HV)<>@LogBefore+1
    THROW 52006,N'Mua mới phải tạo đúng một log qua cổng đã chọn.',1;
SELECT 'BUY-CHECKIN' CaThu,@HV MaHV,@HD MaHD,@DK MaDK,@MaLog MaCheckIn,@Cong MaCong;

-- Gia hạn đăng ký đã hết hạn trên seed Task 5, so trước/sau bằng cổng thật.
DECLARE @QRCu VARCHAR(255)='T5-HUY-TRON_HET_HAN',@HVCu INT,@DKCu INT,@GoiCu INT,
    @HanCu DATE,@HDCu INT,@HDGiaHan INT,@DKGiaHan INT;
SELECT @HVCu=MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR=@QRCu AND TrangThai=N'DangHoatDong';
SELECT TOP (1) @DKCu=d.MaDK,@GoiCu=d.MaGoi,@HanCu=d.NgayHetHan,@HDCu=d.MaHD
FROM dbo.DANG_KY_GOI d JOIN dbo.GOI_DICH_VU g ON g.MaGoi=d.MaGoi
WHERE d.MaHV=@HVCu AND g.LoaiGoi=N'TronGoi' AND d.TrangThai=N'HetHan' AND d.NgayHetHan<@Ngay
ORDER BY d.NgayHetHan DESC,d.MaDK DESC;
IF @DKCu IS NULL THROW 52007,N'Thiếu đăng ký Trọn gói đã hết hạn.',1;
SELECT @LogBefore=COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HVCu;
EXEC dbo.sp_KiemTraCheckIn @MaQR=@QRCu,@MaThietBi=@Cong;
IF (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HVCu)<>@LogBefore
    THROW 52008,N'Check-in trước gia hạn không được ghi log.',1;
DELETE FROM @DS;
INSERT @DS VALUES(@GoiCu,1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HVCu,@KenhBan=N'Online',@PhuongThucTT=N'VNPay',
    @DanhSachGoi=@DS,@MaDKGiaHan=@DKCu,@MaHD=@HDGiaHan OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
SELECT @DKGiaHan=MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=@HDGiaHan AND MaHV=@HVCu
    AND NgayBatDau=@Ngay AND NgayHetHan>=@Ngay AND TrangThai=N'DangHoatDong';
IF ISNULL(@SoDK,-1)<>1 OR @DKGiaHan IS NULL OR NOT EXISTS(
    SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK=@DKCu AND MaHD=@HDCu AND NgayHetHan=@HanCu AND TrangThai=N'HetHan')
    THROW 52009,N'Gia hạn gói hết hạn phải tạo một đăng ký mới và giữ nguyên gói cũ.',1;
DECLARE @PrevMax BIGINT=(SELECT ISNULL(MAX(MaCheckIn),0) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HVCu);
EXEC dbo.sp_KiemTraCheckIn @MaQR=@QRCu,@MaThietBi=@Cong;
SELECT @MaLog=MAX(MaCheckIn) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HVCu AND MaCN=@CN AND MaThietBi=@Cong AND MaCheckIn>@PrevMax;
IF @MaLog IS NULL OR (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HVCu)<>@LogBefore+1
    THROW 52010,N'Sau gia hạn phải có đúng một log mới.',1;
SELECT 'RENEW-CHECKIN' CaThu,@HVCu MaHV,@DKCu MaDKCu,@HDGiaHan MaHD,@DKGiaHan MaDK,@MaLog MaCheckIn,@Cong MaCong;

-- Mua vé Spa không sinh đăng ký. Đặt, hủy, đặt lại cùng vé rồi hủy để kết thúc.
DECLARE @Ve INT,@Lich INT,@Lich2 INT,@NgayHen DATE=DATEADD(day,2,@Ngay);
DELETE FROM @DS;
INSERT @DS VALUES(@GoiSpa,1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV_A,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',
    @DanhSachGoi=@DS,@MaCN=@CN,@MaNV=@NV,@MaHD=@Ve OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
IF @Ve IS NULL OR ISNULL(@SoDK,-1)<>0 OR EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaHD=@Ve)
    THROW 52011,N'Vé Spa không được tạo đăng ký tập.',1;
EXEC dbo.sp_DatLichHenSpa @HV_A,@Ve,@KTV,@CM,@NgayHen,@Ca,@Lich OUTPUT;
IF NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA WHERE MaLichSpa=@Lich AND MaHD=@Ve AND MaHV=@HV_A AND TrangThai=N'DaDat')
    THROW 52012,N'Thiếu lịch Spa vừa đặt.',1;
EXEC dbo.sp_HuyLichHenSpa @HV_A,@Lich;
IF NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA WHERE MaLichSpa=@Lich AND TrangThai=N'DaHuy')
    THROW 52013,N'Lịch Spa chưa chuyển sang hủy.',1;
EXEC dbo.sp_DatLichHenSpa @HV_A,@Ve,@KTV,@CM,@NgayHen,@Ca,@Lich2 OUTPUT;
IF @Lich2 IS NULL OR (SELECT COUNT(*) FROM dbo.LICH_HEN_SPA WHERE MaHD=@Ve AND TrangThai=N'DaDat')<>1
    THROW 52014,N'Vé sau hủy cần đặt lại được chính xác một lần.',1;
EXEC dbo.sp_HuyLichHenSpa @HV_A,@Lich2;
SELECT 'SPA-BOOK-CANCEL-REUSE' CaThu,@HV_A MaHV,@Ve MaHD,@Lich LichLan1,@Lich2 LichDatLai,
    @KTV MaKTV,@NgayHen NgayHen,COUNT(*) SoLichDaHuy
FROM dbo.LICH_HEN_SPA WHERE MaHD=@Ve AND TrangThai=N'DaHuy';
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
IF @@TRANCOUNT<>0 THROW 52015,N'Còn giao dịch mở.',1;
