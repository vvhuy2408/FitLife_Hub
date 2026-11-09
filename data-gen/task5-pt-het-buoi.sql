-- Task 5 / Huy, phần 3. Chạy sau khi Vỹ/Mỹ nạp lịch sử thật của ca PT_HET_BUOI.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @CsdlThu SYSNAME = NULL;
IF @CsdlThu IS NULL OR @CsdlThu <> DB_NAME()
    OR DB_ID() <= 4 OR @@TRANCOUNT <> 0
    THROW 52520, N'Chọn và xác nhận tên CSDL thử. Chạy ngoài transaction khác.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @MaDK INT, @SoDangKy INT, @SoBuoiTong INT, @MaHV INT, @MaCN INT,
        @NgayBatDau DATE, @GiaLucBan DECIMAL(18,0), @SoDongGia INT;
    SELECT @MaDK = MIN(dk.MaDK), @SoDangKy = COUNT(*)
    FROM dbo.THE_HOI_VIEN t
    JOIN dbo.DANG_KY_GOI dk WITH (UPDLOCK, HOLDLOCK) ON dk.MaHV = t.MaHV
    JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
    WHERE t.MaQR = 'T5-HUY-PT_HET_BUOI' AND g.TenGoi = N'T5-HUY PT 12 buổi' AND g.LoaiGoi = N'GoiPT';

    IF @SoDangKy <> 1
        THROW 52521, N'Chưa có đúng một đăng ký PT_HET_BUOI từ phần 2.', 1;

    SELECT @SoBuoiTong = SoBuoiTong, @MaHV = MaHV, @MaCN = MaCN, @NgayBatDau = NgayBatDau
    FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK;
    SELECT @GiaLucBan = MIN(ct.DonGia), @SoDongGia = COUNT(*)
    FROM dbo.DANG_KY_GOI dk
    JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = dk.MaHD AND ct.MaGoi = dk.MaGoi
    WHERE dk.MaDK = @MaDK;

    IF @SoBuoiTong IS NULL OR @SoBuoiTong <> 12 OR @SoDongGia <> 1
        THROW 52522, N'Đăng ký phải giữ định mức 12 buổi và nguồn giá lúc bán.', 1;

    IF EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT WHERE MaDK = @MaDK AND TrangThai = N'DaDat')
        OR NOT EXISTS (
            SELECT 1
            FROM dbo.LICH_HEN_PT lh
            LEFT JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen = lh.MaLichHen
            LEFT JOIN dbo.HOA_HONG_BUOI_TAP hh ON hh.MaBuoiTap = bt.MaBuoiTap
                AND hh.MaHLV = lh.MaHLV AND hh.MaCN = lh.MaCN
            WHERE lh.MaDK = @MaDK AND lh.TrangThai = N'HoanThanh'
            HAVING COUNT(*) = @SoBuoiTong AND COUNT(hh.MaHoaHong) = @SoBuoiTong
                AND MIN(lh.NgayTap) >= @NgayBatDau AND MAX(lh.NgayTap) < '20261101'
                AND MIN(lh.MaHV) = @MaHV AND MAX(lh.MaHV) = @MaHV
                AND MIN(lh.MaCN) = @MaCN AND MAX(lh.MaCN) = @MaCN
                AND SUM(hh.SoTienHoaHong) = ROUND(0.10 * @GiaLucBan, 0)
        )
        THROW 52523, N'Cần đủ 12 buổi hoàn thành trước 01/11, đúng chủ/chi nhánh, đủ chi tiết/hoa hồng và không còn lịch giữ chỗ.', 1;

    UPDATE dbo.DANG_KY_GOI
    SET SoBuoiConLai = 0, TrangThai = N'HetHan'
    WHERE MaDK = @MaDK
        AND ((SoBuoiConLai = 12 AND TrangThai = N'DangHoatDong')
          OR (SoBuoiConLai = 0 AND TrangThai = N'HetHan'));

    IF @@ROWCOUNT <> 1
        THROW 52524, N'Bộ đếm/trạng thái đang ở mức trung gian. Đối soát với Vỹ trước khi tiếp tục.', 1;

    COMMIT TRANSACTION;

    SELECT MaDK, MaHV, SoBuoiTong, SoBuoiConLai, TrangThai
    FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
