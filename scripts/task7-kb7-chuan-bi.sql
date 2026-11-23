-- Fixture bổ sung sau task7-kb1-seed-chung.sql, chỉ trong CSDL demo mới.
-- Lịch PT_B do seed chung tạo. Thêm lịch quá khứ PT_A để có hai chủ lịch đối chứng.
-- Đây là chuẩn bị dữ liệu kiểm thử; không kiểm tra luồng đặt lịch tại thời điểm quá khứ.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() NOT LIKE N'FitLife[_]Task7[_]%' OR @@TRANCOUNT <> 0
    THROW 52980, N'Chỉ chạy trên CSDL thử mới FitLife_Task7_, ngoài transaction.', 1;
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
