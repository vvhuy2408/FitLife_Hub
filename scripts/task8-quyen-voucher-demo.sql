-- SCRUM-90 (Quyên): voucher còn hạn để demo màn lễ tân trên CSDL dùng chung (mặc định FitLife_Task5_Chung).
-- Voucher trong seed Task 5 đều đã hết hạn (đổi tháng 10, hạn 30 ngày), nên màn lễ tân không có voucher để áp.
-- Script đổi voucher bằng thủ tục thật dbo.sp_DoiDiemLayVoucher (trừ điểm, ghi lịch sử TruDiem như CN13):
--   HV_A (0919300001): 1 voucher 100.000đ + 1 voucher 2.000.000đ (ca voucher lớn hơn tiền hàng)
--   HV_B (0919300002): 1 voucher 100.000đ (ca sai chủ, thử qua API)
-- Nếu CSDL chưa có gói VeSpaLe, thêm "T8 demo Vé Spa lẻ" 200.000đ để tab Vé Spa lẻ có gói bán.
-- Hai ưu đãi demo cần 1 điểm/lượt và được chuyển NgungApDung sau khi đổi, để hội viên không tự đổi thêm ở CN13.
-- Chạy lại được: hội viên đã có voucher demo còn hạn, chưa dùng thì không đổi thêm; hội viên chưa đủ điểm thì bỏ qua và in hướng dẫn.
-- Cần: Final.sql, seed Task 5, sp-thanh-toan-chung-hoa-don.sql, task7-tra-cuu-ban-goi.sql, task7-kho-loyalty.sql.
-- sqlcmd: sqlcmd -S .\MSSQL2022 -E -C -I -f 65001 -d FitLife_Task5_Chung -b -i scripts/task8-quyen-voucher-demo.sql
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @SDT_A VARCHAR(20) = '0919300001', @SDT_B VARCHAR(20) = '0919300002';

IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    THROW 51091, N'Chọn CSDL FitLife (ví dụ FitLife_Task5_Chung) trước khi chạy.', 1;
IF OBJECT_ID(N'dbo.sp_DoiDiemLayVoucher', N'P') IS NULL OR OBJECT_ID(N'dbo.sp_VoucherDungDuoc', N'P') IS NULL
    THROW 51092, N'Cài task7-kho-loyalty.sql và task7-tra-cuu-ban-goi.sql trước.', 1;

DECLARE @MaHV_A INT = (SELECT MaHV FROM dbo.HOI_VIEN WHERE SDT = @SDT_A),
        @MaHV_B INT = (SELECT MaHV FROM dbo.HOI_VIEN WHERE SDT = @SDT_B);
IF @MaHV_A IS NULL OR @MaHV_B IS NULL
    THROW 51093, N'Không thấy HV_A/HV_B của seed Task 5 (SĐT 0919300001, 0919300002).', 1;

DECLARE @Ten100 NVARCHAR(150) = N'T8 demo giảm 100.000đ', @Ten2tr NVARCHAR(150) = N'T8 demo giảm 2.000.000đ';
DECLARE @BoQua TABLE (MaHV INT NOT NULL, TenUuDai NVARCHAR(150) NOT NULL);
DECLARE @Can TABLE (STT INT IDENTITY PRIMARY KEY, MaHV INT NOT NULL, TenUuDai NVARCHAR(150) NOT NULL, MucDich NVARCHAR(100) NOT NULL);
INSERT @Can (MaHV, TenUuDai, MucDich) VALUES
    (@MaHV_A, @Ten100, N'Voucher hợp lệ'),
    (@MaHV_A, @Ten2tr, N'Voucher lớn hơn tiền hàng'),
    (@MaHV_B, @Ten100, N'Voucher của hội viên khác (thử sai chủ qua API)');

BEGIN TRY
    BEGIN TRANSACTION;

    -- Seed Task 5 chưa có gói VeSpaLe nên tab "Vé Spa lẻ" trên màn lễ tân trống.
    -- Chỉ thêm khi CSDL chưa có vé Spa nào (cùng điều kiện với seed Task 7 của Huy).
    IF NOT EXISTS (SELECT 1 FROM dbo.GOI_DICH_VU WHERE LoaiGoi = N'VeSpaLe')
        INSERT dbo.GOI_DICH_VU (TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
        VALUES (N'T8 demo Vé Spa lẻ', N'VeSpaLe', NULL, NULL, 200000);

    IF NOT EXISTS (SELECT 1 FROM dbo.UU_DAI_VOUCHER WHERE TenUuDai = @Ten100)
        INSERT dbo.UU_DAI_VOUCHER (TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai)
        VALUES (@Ten100, 1, 100000, 30, N'NgungApDung');
    IF NOT EXISTS (SELECT 1 FROM dbo.UU_DAI_VOUCHER WHERE TenUuDai = @Ten2tr)
        INSERT dbo.UU_DAI_VOUCHER (TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai)
        VALUES (@Ten2tr, 1, 2000000, 30, N'NgungApDung');

    -- Mở đổi trong lúc chạy script, đóng lại ở cuối cùng transaction.
    UPDATE dbo.UU_DAI_VOUCHER SET TrangThai = N'KhaDung' WHERE TenUuDai IN (@Ten100, @Ten2tr);

    DECLARE @i INT = 1, @n INT = (SELECT COUNT(*) FROM @Can), @MaHV INT, @Ten NVARCHAR(150), @MaUuDai INT, @MaDoi INT;
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
    WHILE @i <= @n
    BEGIN
        SELECT @MaHV = MaHV, @Ten = TenUuDai FROM @Can WHERE STT = @i;
        SELECT @MaUuDai = MaUuDai FROM dbo.UU_DAI_VOUCHER WHERE TenUuDai = @Ten;
        IF NOT EXISTS (
            SELECT 1 FROM dbo.DOI_VOUCHER dv
            JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
            WHERE tk.MaHV = @MaHV AND dv.MaUuDai = @MaUuDai AND dv.HanSuDung >= @NgayVN
              AND NOT EXISTS (SELECT 1 FROM dbo.HOA_DON h WHERE h.MaDoi = dv.MaDoi))
        BEGIN
            -- Chưa đủ điểm thì bỏ qua, không làm hỏng cả lượt chạy; cuối script in hướng dẫn.
            IF (SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @MaHV)
               >= (SELECT DiemCanDoi FROM dbo.UU_DAI_VOUCHER WHERE MaUuDai = @MaUuDai)
                EXEC dbo.sp_DoiDiemLayVoucher @MaHV = @MaHV, @MaUuDai = @MaUuDai, @MaDoi = @MaDoi OUTPUT;
            ELSE
                INSERT @BoQua (MaHV, TenUuDai) VALUES (@MaHV, @Ten);
        END;
        SET @i += 1;
    END;

    UPDATE dbo.UU_DAI_VOUCHER SET TrangThai = N'NgungApDung' WHERE TenUuDai IN (@Ten100, @Ten2tr);
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

IF EXISTS (SELECT 1 FROM @BoQua)
BEGIN
    DECLARE @DsBoQua NVARCHAR(MAX) = (SELECT STRING_AGG(CONCAT(hv.SDT, N' (', b.TenUuDai, N')'), N', ')
                                     FROM @BoQua b JOIN dbo.HOI_VIEN hv ON hv.MaHV = b.MaHV);
    PRINT N'Chưa đủ điểm đổi voucher, bỏ qua: ' + @DsBoQua;
    PRINT N'Cách xử lý: bán một gói cho hội viên đó trên màn lễ tân (không dùng voucher), rồi chạy lại file này.';
END;

-- Voucher demo còn dùng được: ghi lại MaDoi để thử trên màn lễ tân và API.
SELECT hv.MaHV, hv.SDT, hv.HoTen, dv.MaDoi, u.TenUuDai, dv.GiaTriGiam, dv.HanSuDung, c.MucDich,
       tk.DiemHienTai AS DiemConLai
FROM @Can c
JOIN dbo.HOI_VIEN hv ON hv.MaHV = c.MaHV
JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = hv.MaHV
JOIN dbo.UU_DAI_VOUCHER u ON u.TenUuDai = c.TenUuDai
JOIN dbo.DOI_VOUCHER dv ON dv.MaTK = tk.MaTK AND dv.MaUuDai = u.MaUuDai
WHERE dv.HanSuDung >= CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()))
  AND NOT EXISTS (SELECT 1 FROM dbo.HOA_DON h WHERE h.MaDoi = dv.MaDoi)
ORDER BY c.STT, dv.MaDoi;
