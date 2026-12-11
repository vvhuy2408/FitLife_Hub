:ON ERROR EXIT
-- FitLife Hub: Chạy mẫu KB1–KB8 trên bộ seed mới; có ghi dữ liệu. SQL Server 2022, UTF-8.
USE [$(TenCsdl)];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO
IF DB_ID() <= 4 OR NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'FitLifeGoiBanGiao' AND value=N'20261208')
 THROW 61001,N'Chọn đúng CSDL đã cài bằng file 01 của bộ bàn giao.',1;
GO

-- Chạy một lần trên bản seed mới. Không bọc giao dịch ngoài.
-- Lịch PT_B do seed chung tạo. Thêm lịch quá khứ PT_A để có hai chủ lịch đối chứng.
-- Đây là chuẩn bị dữ liệu kiểm thử; không kiểm tra luồng đặt lịch tại thời điểm quá khứ.
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF EXISTS (SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP)
    OR EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE SDT = '0990000700')
    THROW 52981, N'Fixture đã dùng. Nạp CSDL demo mới để chạy lại.', 1;

DECLARE @HVA INT, @HVB INT, @DKA INT, @DKB INT, @PT INT, @CN INT,
    @LichA INT, @LichB INT, @Ca17 INT, @NgayTap DATE, @HVTrong INT;
SELECT @HVA = MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR = 'T5-HUY-PT_A';
SELECT @HVB = MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR = 'T5-HUY-PT_B';
SELECT @DKA = MaDK FROM dbo.DANG_KY_GOI WHERE MaHV = @HVA;
SELECT @DKB = MaDK FROM dbo.DANG_KY_GOI WHERE MaHV = @HVB;
IF (SELECT COUNT(*) FROM dbo.LICH_HEN_PT WHERE MaHV = @HVB AND MaDK = @DKB AND TrangThai = N'DaDat') <> 1
    THROW 52982, N'Cần đúng lịch DaDat của PT_B từ seed chung.', 1;
SELECT @LichB = MaLichHen, @PT = MaHLV, @CN = MaCN, @NgayTap = NgayTap
FROM dbo.LICH_HEN_PT WHERE MaHV = @HVB AND MaDK = @DKB AND TrangThai = N'DaDat';
SELECT @Ca17 = MaCa FROM dbo.CA_DAY WHERE GioBatDau = '17:00:00' AND GioKetThuc = '18:00:00';
IF @HVA IS NULL OR @DKA IS NULL OR @Ca17 IS NULL
    OR @NgayTap >= CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()))
    THROW 52983, N'Cần PT_A và lịch seed có ngày tập trước hôm nay tại Việt Nam.', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
    VALUES (@HVA, @PT, @DKA, @Ca17, @CN, @NgayTap, N'DaDat');
    SET @LichA = CONVERT(INT, SCOPE_IDENTITY());
    INSERT dbo.HOI_VIEN (HoTen, SDT, CCCD, GioiTinh, NgaySinh, MaCN, MaNV)
    VALUES (N'T7-DEMO Hội viên chưa có lịch sử', '0990000700', '099000000700', N'Khac', '20000101', @CN, 49);
    SET @HVTrong = CONVERT(INT, SCOPE_IDENTITY());
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;

DECLARE @BuoiA INT, @BuoiB INT, @InBodyA INT, @InBodyB1 INT, @InBodyB2 INT;
EXEC dbo.sp_HoanThanhBuoiPT @MaHLV = @PT, @MaLichHen = @LichA,
    @NoiDungTap = N'T7-DEMO Buổi đối chứng A', @MaBuoiTap = @BuoiA OUTPUT;
EXEC dbo.sp_HoanThanhBuoiPT @MaHLV = @PT, @MaLichHen = @LichB,
    @NoiDungTap = N'T7-DEMO Buổi kiểm tra B', @MaBuoiTap = @BuoiB OUTPUT;
EXEC dbo.sp_LuuInBody @MaHLV = @PT, @MaHV = @HVA, @MaBuoiTap = @BuoiA,
    @NgayDo = @NgayTap, @ChieuCao = 170, @CanNang = 65, @TyLeMo_PBF = 18,
    @KhoiLuongCo_SMM = 29, @GhiChu = N'T7-DEMO A', @MaInBody = @InBodyA OUTPUT;
EXEC dbo.sp_LuuInBody @MaHLV = @PT, @MaHV = @HVB, @MaBuoiTap = @BuoiB,
    @NgayDo = @NgayTap, @ChieuCao = 175, @CanNang = 70, @TyLeMo_PBF = 20,
    @KhoiLuongCo_SMM = 30, @GhiChu = N'T7-DEMO B lần 1', @MaInBody = @InBodyB1 OUTPUT;
EXEC dbo.sp_LuuInBody @MaHLV = @PT, @MaHV = @HVB, @MaBuoiTap = @BuoiB,
    @NgayDo = @NgayTap, @ChieuCao = 175, @CanNang = 71, @TyLeMo_PBF = 21,
    @KhoiLuongCo_SMM = 31, @GhiChu = N'T7-DEMO B lần 2', @MaInBody = @InBodyB2 OUTPUT;
IF @BuoiA IS NULL OR @BuoiB IS NULL OR @InBodyA IS NULL OR @InBodyB1 IS NULL OR @InBodyB2 IS NULL
    THROW 52984, N'Thủ tục PT/InBody phải trả đủ mã dữ liệu đã tạo.', 1;

-- Result set cuối là manifest cho runner; không giả định mã IDENTITY.
SELECT @HVA AS HVA, @HVB AS HVB, @HVTrong AS HVTrong, @DKA AS DKA, @DKB AS DKB,
    @BuoiA AS BuoiA, @BuoiB AS BuoiB, @InBodyA AS InBodyA,
    @InBodyB1 AS InBodyB1, @InBodyB2 AS InBodyB2, @NgayTap AS NgayTap;
GO
-- Only the NEW integrated web database. Retain original expired/locked-card cases.
-- Run once after the common seed and the PT history fixture, outside an outer transaction.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;

IF EXISTS(SELECT 1 FROM dbo.GOI_DICH_VU WHERE TenGoi=N'WEB-DEMO Vé Spa')
    THROW 59991, N'Fixture web đã có; không nạp lại.', 1;

DECLARE @Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())),
    @HV INT,@HVPT INT,@CN INT,@LeTan INT,@Goi INT,@HD INT,@SoDK INT;
SELECT @HV=t.MaHV FROM dbo.THE_HOI_VIEN t WHERE t.MaQR='T5-HUY-TRON_HOP_LE';
SELECT @HVPT=t.MaHV FROM dbo.THE_HOI_VIEN t WHERE t.MaQR='T5-HUY-PT_A';
SELECT @CN=MaCN FROM dbo.HOI_VIEN WHERE MaHV=@HV;
SELECT TOP(1) @LeTan=n.MaNV FROM dbo.NHAN_SU n
JOIN dbo.CHUC_VU c ON n.MaChucVu=c.MaChucVu
JOIN dbo.LICH_SU_DIEU_CHUYEN d ON n.MaNV=d.MaNV AND d.MaCN=@CN
WHERE c.TenCV=N'LeTan' AND d.NgayBatDau<=@Ngay AND (d.NgayKetThuc IS NULL OR d.NgayKetThuc>=@Ngay)
ORDER BY n.MaNV;
SELECT @Goi=MaGoi FROM dbo.GOI_DICH_VU WHERE TenGoi=N'T5-HUY Trọn gói 3 tháng';
IF @HV IS NULL OR @HVPT IS NULL OR @CN IS NULL OR @LeTan IS NULL OR @Goi IS NULL
    THROW 59992,N'Thiếu mã đích từ seed chung.',1;
DECLARE @G dbo.DS_GOI_BAN;
INSERT @G VALUES(@Goi,1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',
    @DanhSachGoi=@G,@MaCN=@CN,@MaNV=@LeTan,@MaHD=@HD OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
IF @SoDK<>1 THROW 59993,N'Mua gói hiện tại phải tạo một đăng ký.',1;

-- Review one completed session; retain the other session without a review.
DECLARE @Buoi INT,@DanhGia INT,@MucTieu INT;
SELECT @Buoi=MIN(b.MaBuoiTap) FROM dbo.CHI_TIET_BUOI_TAP b
JOIN dbo.LICH_HEN_PT l ON l.MaLichHen=b.MaLichHen WHERE l.MaHV=@HVPT;
EXEC dbo.sp_GuiDanhGiaPT @MaHV=@HVPT,@MaBuoiTap=@Buoi,@SoSao=5,
    @NhanXet=N'WEB-DEMO Buổi tập hướng dẫn rõ ràng',@MaDanhGia=@DanhGia OUTPUT;
DECLARE @Han DATE=DATEADD(DAY,60,@Ngay);
EXEC dbo.sp_LuuMucTieuTapLuyen @MaHV=@HVPT,@LoaiMucTieu=N'Tăng cơ',
    @CanNangMucTieu=68,@HanHoanThanh=@Han,@MaMucTieu=@MucTieu OUTPUT;

-- Real staff IDs and current assignment; no constraints disabled.
DECLARE @KTV INT,@CM INT,@Ca INT,@GoiSpa INT,@Ve1 INT,@Ve2 INT,@LichSpa INT;
SELECT TOP(1) @KTV=n.MaNV FROM dbo.NHAN_SU n
JOIN dbo.CHUC_VU c ON c.MaChucVu=n.MaChucVu
JOIN dbo.LICH_SU_DIEU_CHUYEN d ON d.MaNV=n.MaNV AND d.MaCN=@CN
WHERE c.TenCV=N'KTV_Spa' AND d.NgayBatDau<=@Ngay AND (d.NgayKetThuc IS NULL OR d.NgayKetThuc>=DATEADD(DAY,2,@Ngay))
ORDER BY n.MaNV;
SELECT @CM=MIN(MaChuyenMon) FROM dbo.CHUYEN_MON;
SELECT @Ca=MIN(MaCa) FROM dbo.CA_DAY;
IF @KTV IS NULL OR @CM IS NULL OR @Ca IS NULL THROW 59994,N'Thiếu danh mục Spa hợp lệ.',1;
INSERT dbo.KY_THUAT_VIEN(MaKTV) VALUES(@KTV);
INSERT dbo.KTV_CHUYEN_MON(MaKTV,MaChuyenMon) VALUES(@KTV,@CM);
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,GiaTien) VALUES(N'WEB-DEMO Vé Spa',N'VeSpaLe',200000);
SET @GoiSpa=CONVERT(INT,SCOPE_IDENTITY());
DELETE @G; INSERT @G VALUES(@GoiSpa,1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HVPT,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',
    @DanhSachGoi=@G,@MaCN=@CN,@MaNV=@LeTan,@MaHD=@Ve1 OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HVPT,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',
    @DanhSachGoi=@G,@MaCN=@CN,@MaNV=@LeTan,@MaHD=@Ve2 OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
DECLARE @Hen DATE=DATEADD(DAY,2,@Ngay);
EXEC dbo.sp_DatLichHenSpa @MaHV=@HVPT,@MaHD=@Ve1,@MaKTV=@KTV,
    @MaChuyenMon=@CM,@NgayHen=@Hen,@MaCa=@Ca,@MaLichSpa=@LichSpa OUTPUT;
SELECT @Ngay NgayVN,@HV HVCheckInHopLe,@HVPT HVPTSpa,@CN MaCN,@LeTan MaLeTan,
    @HD HoaDonGoiHienTai,@Buoi BuoiDaDanhGia,@DanhGia MaDanhGia,@MucTieu MaMucTieu,
    @KTV MaKTV,@CM MaChuyenMon,@Ca MaCa,@Ve1 VeDaDatSpa,@Ve2 VeChuaDatSpa,@LichSpa MaLichSpa;
GO

-- KB1: check-in bằng gói mới vừa mua; phải ghi đúng một lượt.
DECLARE @HV INT=(SELECT MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR='T5-HUY-TRON_HOP_LE'),@Cong INT,@Truoc BIGINT;
SELECT @Cong=MIN(t.MaThietBi) FROM dbo.THIET_BI t JOIN dbo.HOI_VIEN h ON h.MaCN=t.MaCN
WHERE h.MaHV=@HV AND t.Loai=N'ThietBiCong' AND t.TrangThai=N'DangHoatDong';
SELECT @Truoc=COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HV;
EXEC dbo.sp_KiemTraCheckIn @MaQR='T5-HUY-TRON_HOP_LE',@MaThietBi=@Cong;
IF (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HV)<>@Truoc+1
 THROW 61011,N'KB1 phải ghi đúng một log check-in.',1;
PRINT N'PASS KB1 - Check-in';
GO
-- KB2 và KB3: mua gói PT hiện tại, đặt lịch tương lai rồi hủy chính lịch vừa tạo.
DECLARE @HV INT=(SELECT MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR='T5-HUY-PT_A'),@CN INT,@NV INT,@Goi INT,
 @HD INT,@SoDK INT,@DK INT,@PT INT,@Ca INT,@Lich INT,@Ngay DATE=DATEADD(DAY,3,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())));
SELECT @CN=MaCN FROM dbo.HOI_VIEN WHERE MaHV=@HV;
SELECT TOP(1) @NV=n.MaNV FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU c ON c.MaChucVu=n.MaChucVu
JOIN dbo.LICH_SU_DIEU_CHUYEN d ON d.MaNV=n.MaNV WHERE c.TenCV=N'LeTan' AND d.MaCN=@CN AND d.NgayKetThuc IS NULL ORDER BY n.MaNV;
SELECT @Goi=MIN(MaGoi) FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'GoiPT';
DECLARE @G dbo.DS_GOI_BAN; INSERT @G VALUES(@Goi,1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@G,
 @MaCN=@CN,@MaNV=@NV,@MaHD=@HD OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
SELECT @DK=MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=@HD;
IF @SoDK<>1 OR @DK IS NULL THROW 61012,N'KB3 chưa tạo đúng hóa đơn và đăng ký PT.',1;
SELECT @PT=MIN(h.MaHLV) FROM dbo.HUAN_LUYEN_VIEN h JOIN dbo.LICH_SU_DIEU_CHUYEN d ON d.MaNV=h.MaHLV
WHERE d.MaCN=@CN AND d.NgayBatDau<=@Ngay AND (d.NgayKetThuc IS NULL OR d.NgayKetThuc>=@Ngay);
SELECT @Ca=MIN(MaCa) FROM dbo.CA_DAY;
EXEC dbo.sp_DatLichHenPT @MaHV=@HV,@MaHLV=@PT,@MaDK=@DK,@MaCa=@Ca,@MaCN=@CN,@NgayTap=@Ngay,@MaLichHen=@Lich OUTPUT;
IF @Lich IS NULL THROW 61013,N'KB2 chưa tạo lịch.',1;
EXEC dbo.sp_HuyLichHenPT @MaHV=@HV,@MaLichHen=@Lich;
IF NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT WHERE MaLichHen=@Lich AND TrangThai=N'DaHuy')
 THROW 61014,N'KB2 chưa hủy đúng lịch vừa tạo.',1;
PRINT N'PASS KB2 - Đặt và hủy lịch PT'; PRINT N'PASS KB3 - Bán gói và hóa đơn';
GO
-- KB4: báo cáo hoa hồng của hai buổi PT đã hoàn thành trong bước chuẩn bị.
EXEC dbo.sp_BaoCaoHoaHongThang @Thang=11,@Nam=2026,@MaCN=1,@MaHLV=NULL;
PRINT N'PASS KB4 - Báo cáo hoa hồng';
GO
-- KB5: tổng hợp và xem báo cáo chi nhánh tại ngày chạy.
EXEC dbo.sp_CapNhatBangTongHopKB5;
DECLARE @Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
EXEC dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh @MaCN=1,@TuNgay=@Ngay,@DenNgay=@Ngay;
PRINT N'PASS KB5 - Lấp đầy và doanh thu';
GO
-- KB6: lịch dạy và kết quả hoàn thành buổi/InBody đã được tạo ở bước chuẩn bị.
DECLARE @PT INT=(SELECT MIN(MaHLV) FROM dbo.LICH_HEN_PT),@Ngay DATE='20261112';
EXEC dbo.sp_XemLichDayPT @MaHLV=@PT,@NgayTap=@Ngay;
IF (SELECT COUNT(*) FROM dbo.CHI_TIET_BUOI_TAP)<>2 OR (SELECT COUNT(*) FROM dbo.CHI_SO_THE_HINH)<>3
 THROW 61016,N'KB6 thiếu buổi tập hoặc số đo mẫu.',1;
PRINT N'PASS KB6 - Lịch PT và InBody';
GO
-- KB7: đối soát đánh giá và lịch sử theo đúng chủ.
SELECT h.MaHV,h.HoTen,b.MaBuoiTap,d.SoSao,d.NhanXet FROM dbo.CHI_TIET_BUOI_TAP b
JOIN dbo.LICH_HEN_PT l ON l.MaLichHen=b.MaLichHen JOIN dbo.HOI_VIEN h ON h.MaHV=l.MaHV
LEFT JOIN dbo.DANH_GIA_PT d ON d.MaBuoiTap=b.MaBuoiTap ORDER BY h.MaHV,b.MaBuoiTap;
IF (SELECT COUNT(*) FROM dbo.DANH_GIA_PT)<>1 THROW 61017,N'KB7 cần một buổi đã đánh giá và một buổi chưa đánh giá.',1;
PRINT N'PASS KB7 - Lịch sử và đánh giá';
GO
-- KB8: doanh thu sáu tháng; ngày chốt theo ngày Việt Nam khi chạy.
DECLARE @Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
EXEC dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang @NgayChot=@Ngay;
PRINT N'PASS KB8 - Báo cáo sáu tháng';
GO
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
IF EXISTS(SELECT 1 FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1)
 OR EXISTS(SELECT 1 FROM sys.check_constraints WHERE is_disabled=1 OR is_not_trusted=1)
 OR EXISTS(SELECT 1 FROM sys.triggers WHERE parent_class=1 AND is_disabled=1)
 THROW 61018,N'Ràng buộc hoặc trigger không ở trạng thái hợp lệ.',1;
GO
