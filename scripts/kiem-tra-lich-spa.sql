/* Chỉ nạp vào CSDL GUID của test-task6-hoi-vien.ps1 sau các ca hội viên. */
DECLARE @Ngay DATE = DATEADD(DAY, 2, CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME())));
DECLARE @HD1 INT, @HD2 INT, @Lich INT, @LichMoi INT, @Ca INT, @CaChong INT;
DECLARE @CM1 INT, @CM2 INT;

SELECT @CM1 = MaChuyenMon FROM dbo.CHUYEN_MON WHERE TenChuyenMon = N'Massage thư giãn toàn thân';
SELECT @CM2 = MaChuyenMon FROM dbo.CHUYEN_MON WHERE TenChuyenMon = N'Massage đá nóng';
IF (SELECT COUNT(*) FROM dbo.CHUYEN_MON) <> 3 OR @CM1 IS NULL OR @CM2 IS NULL
    THROW 51901, N'Danh mục Spa phải có đúng ba dịch vụ sau hai lần nạp.', 1;
IF OBJECT_ID(N'dbo.HLV_CHUYEN_MON', N'U') IS NOT NULL
    THROW 51902, N'Không còn bảng chuyên môn HLV trong schema mới.', 1;

INSERT dbo.KY_THUAT_VIEN (MaKTV) VALUES (1), (2);
INSERT dbo.KTV_CHUYEN_MON VALUES (1, @CM1), (2, @CM1);
INSERT dbo.CA_DAY (TenCa, GioBatDau, GioKetThuc) VALUES (N'Ca Spa', '17:00', '18:00');
SET @Ca = CONVERT(INT, SCOPE_IDENTITY());
INSERT dbo.CA_DAY (TenCa, GioBatDau, GioKetThuc) VALUES (N'Ca Spa chồng', '17:30', '18:30');
SET @CaChong = CONVERT(INT, SCOPE_IDENTITY());

INSERT dbo.HOA_DON (MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia)
VALUES (1, 1, 1, N'TaiQuay', N'TienMat', 100000, 0);
SET @HD1 = CONVERT(INT, SCOPE_IDENTITY());
INSERT dbo.HOA_DON (MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia)
VALUES (1, 1, 1, N'TaiQuay', N'TienMat', 100000, 0);
SET @HD2 = CONVERT(INT, SCOPE_IDENTITY());
INSERT dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, SoLuong, DonGia)
VALUES (@HD1, 3, 1, 100000), (@HD2, 3, 1, 100000);

BEGIN TRY
    EXEC dbo.sp_DatLichHenSpa 2, @HD1, 1, @CM1, @Ngay, @Ca;
    THROW 51903, N'Đặt được bằng vé của hội viên khác.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 56201 THROW;
END CATCH;
BEGIN TRY
    EXEC dbo.sp_DatLichHenSpa 1, @HD1, 1, @CM2, @Ngay, @Ca;
    THROW 51904, N'Đặt được sai chuyên môn KTV.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 56202 THROW;
END CATCH;
BEGIN TRY
    EXEC dbo.sp_DatLichHenSpa 1, @HD1, 2, @CM1, @Ngay, @Ca;
    THROW 51905, N'Đặt được KTV khác chi nhánh bán vé.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 56203 THROW;
END CATCH;

EXEC dbo.sp_DatLichHenSpa 1, @HD1, 1, @CM1, @Ngay, @Ca, @Lich OUTPUT;
BEGIN TRY
    EXEC dbo.sp_DatLichHenSpa 1, @HD1, 1, @CM1, @Ngay, @CaChong;
    THROW 51906, N'Dùng được vé lần hai khi còn lịch.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 56206 THROW;
END CATCH;
BEGIN TRY
    EXEC dbo.sp_DatLichHenSpa 1, @HD2, 1, @CM1, @Ngay, @CaChong;
    THROW 51907, N'Đặt được KTV trùng giờ qua mã ca khác.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 56207 THROW;
END CATCH;
BEGIN TRY
    DELETE dbo.KTV_CHUYEN_MON WHERE MaKTV = 1 AND MaChuyenMon = @CM1;
    THROW 51908, N'Thu hồi được chuyên môn khi còn lịch sắp tới.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 56213 THROW;
END CATCH;
SET XACT_ABORT OFF;
EXEC dbo.sp_HuyLichHenSpa 1, @Lich;
DELETE dbo.KTV_CHUYEN_MON WHERE MaKTV = 1 AND MaChuyenMon = @CM1;
INSERT dbo.KTV_CHUYEN_MON VALUES (1, @CM1), (1, @CM2);
EXEC dbo.sp_DatLichHenSpa 1, @HD1, 1, @CM2, @Ngay, @Ca, @LichMoi OUTPUT;
IF NOT EXISTS (
    SELECT 1 FROM dbo.LICH_HEN_SPA WHERE MaLichSpa = @Lich AND MaHD = @HD1
      AND TrangThai = N'DaHuy' AND MaChuyenMon = @CM1 AND ThoiDiemHuy IS NOT NULL
) OR NOT EXISTS (
    SELECT 1 FROM dbo.LICH_HEN_SPA WHERE MaLichSpa = @LichMoi AND MaHD = @HD1
      AND TrangThai = N'DaDat' AND MaChuyenMon = @CM2
)
    THROW 51909, N'Đặt lại bằng vé dùng chung hoặc lịch sử dịch vụ sai.', 1;

EXEC dbo.sp_DatLichHenSpa 1, @HD1, 1, @CM1, @Ngay, @Ca, @LichMoi OUTPUT;
IF NOT EXISTS (
    SELECT 1 FROM dbo.LICH_HEN_SPA WHERE MaLichSpa = @LichMoi AND MaHD = @HD1
      AND TrangThai = N'DaDat' AND MaChuyenMon = @CM1 AND MaCa = @Ca
) OR (SELECT COUNT(*) FROM dbo.LICH_HEN_SPA WHERE MaHD = @HD1 AND TrangThai <> N'DaHuy') <> 1
    THROW 51910, N'Đổi dịch vụ phải cập nhật lịch hiện tại và giữ đúng một lượt vé.', 1;

UPDATE dbo.LICH_HEN_SPA SET TrangThai = N'DaHoanThanh' WHERE MaLichSpa = @LichMoi;
BEGIN TRY
    EXEC dbo.sp_HuyLichHenSpa 1, @LichMoi;
    THROW 51911, N'Đã hủy được lịch hoàn thành.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 56211 THROW;
END CATCH;
BEGIN TRY
    EXEC dbo.sp_DatLichHenSpa 1, @HD1, 1, @CM1, @Ngay, @CaChong;
    THROW 51912, N'Đã dùng lại được vé của lịch hoàn thành.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 56206 THROW;
END CATCH;
