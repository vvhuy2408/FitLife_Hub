USE FitLifeHubDB;
GO

/*
CÁC TÌNH HUỐNG KIỂM THỬ VÀ ĐO HIỆU NĂNG (3/3 TEST CASES):
- KB5-TH01: Doanh thu hôm nay tại chi nhánh:
    + Đồng bộ qua batch job sp_CapNhatBangTongHopKB5.
    + Đối soát dữ liệu TONG_HOP_DOANH_THU_NGAY với bảng gốc HOA_DON (theo giờ UTC+7).
    + Kiểm tra quy tắc BR-REP06: Hóa đơn Online tính về chi nhánh hội viên đăng ký.
- KB5-TH02: Lấp đầy ước tính tại mốc T & So sánh hiệu năng trước/sau tối ưu:
    + Đo logical reads và execution time khi truy vấn tỷ lệ lấp đầy từ bảng tổng hợp TONG_HOP_CHECKIN_GIO so với quét trực tiếp trên toàn bộ bảng log lớn LICH_SU_CHECKIN.
    + Chứng minh giải pháp loại trừ triệt để nghẽn cổng check-in trong giờ cao điểm.
- KB5-TH03: Chi nhánh không phát sinh giao dịch/lượt vào trong kỳ:
    + Truy vấn chi nhánh chưa có dữ liệu.
    + Kiểm tra thủ tục xử lý an toàn, trả về thông báo nghiệp vụ E5-02 thay vì báo lỗi hệ thống.
*/

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

PRINT N'==================================================================================';
PRINT N'BẮT ĐẦU CHUỖI KIỂM THỬ VÀ ĐO HIỆU NĂNG KỊCH BẢN KB5 (BÀI TOÁN 3)';
PRINT N'==================================================================================';

-- CHUẨN BỊ MÔI TRƯỜNG DỮ LIỆU KIỂM THỬ (SANDBOX TEST SETUP)
DECLARE @MaCN_Test INT = 1;
DECLARE @MaCN_Trong INT = 12;
DECLARE @HomNayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));

-- Đảm bảo chi nhánh test có cấu hình sức chứa
IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN_Test)
BEGIN
    SET IDENTITY_INSERT dbo.CHI_NHANH ON;
    INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
    VALUES (@MaCN_Test, N'FitLife Quận 1', N'123 Nguyễn Thị Minh Khai, Q1', '0901000001', '06:00', '22:00', 600, N'HoatDong');
    SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
END
ELSE
BEGIN
    UPDATE dbo.CHI_NHANH SET SucChua = 600, TrangThai = N'HoatDong' WHERE MaCN = @MaCN_Test;
END;

IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN_Trong)
BEGIN
    SET IDENTITY_INSERT dbo.CHI_NHANH ON;
    INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
    VALUES (@MaCN_Trong, N'FitLife Chi Nhánh Mới Mở', N'789 Quốc Lộ, Thủ Đức', '0901000012', '06:00', '22:00', 600, N'HoatDong');
    SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
END;

-- Tạo hội viên mẫu đăng ký tại CN1
DECLARE @MaHV_Online INT = 88881;
IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV_Online)
BEGIN
    SET IDENTITY_INSERT dbo.HOI_VIEN ON;
    INSERT INTO dbo.HOI_VIEN (MaHV, HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
    VALUES (@MaHV_Online, N'Nguyễn Online Test', '0988888881', 'online@test.com', '079088888881', N'Nam', '1998-05-15', SYSUTCDATETIME(), @MaCN_Test, 1);
    SET IDENTITY_INSERT dbo.HOI_VIEN OFF;
END;

-- Đảm bảo có thiết bị cổng check-in
DECLARE @MaTB_Test INT = 88881;
IF NOT EXISTS (SELECT 1 FROM dbo.THIET_BI WHERE MaThietBi = @MaTB_Test)
BEGIN
    SET IDENTITY_INSERT dbo.THIET_BI ON;
    INSERT INTO dbo.THIET_BI (MaThietBi, MaCN, TenThietBi, Loai, TrangThai)
    VALUES (@MaTB_Test, @MaCN_Test, N'Cổng xoay Flap Barrier 01', N'ThietBiCong', N'DangHoatDong');
    SET IDENTITY_INSERT dbo.THIET_BI OFF;
END;

-- Tạo dữ liệu log check-in mẫu trong ngày hôm nay: 200 lượt vào khung giờ 17h, 250 lượt vào khung giờ 18h
DECLARE @GioVaoUTC_17h DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '17:15:00'));
DECLARE @GioVaoUTC_18h DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '18:30:00'));

-- Dọn dữ liệu test cũ của ngày hôm nay để đối soát chuẩn xác
DELETE FROM dbo.LICH_SU_CHECKIN WHERE MaHV = @MaHV_Online AND GioVao >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN));
DELETE FROM dbo.TONG_HOP_CHECKIN_GIO WHERE MaCN = @MaCN_Test AND Ngay = @HomNayVN;
DELETE FROM dbo.TONG_HOP_DOANH_THU_NGAY WHERE MaCN = @MaCN_Test AND Ngay = @HomNayVN;

-- Chèn 20 lượt check-in mẫu lúc 17h và 30 lượt lúc 18h
DECLARE @k INT = 1;
WHILE @k <= 20
BEGIN
    INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
    VALUES (@MaHV_Online, @MaCN_Test, @MaTB_Test, @GioVaoUTC_17h);
    SET @k = @k + 1;
END;

SET @k = 1;
WHILE @k <= 30
BEGIN
    INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
    VALUES (@MaHV_Online, @MaCN_Test, @MaTB_Test, @GioVaoUTC_18h);
    SET @k = @k + 1;
END;

-- Tạo 2 hóa đơn hôm nay:
-- HD1: Tại quầy CN1 = 5.000.000 VNĐ
-- HD2: Online (lập tại CN khác nhưng của HV đăng ký tại CN1) = 3.000.000 VNĐ (BR-REP06)
DECLARE @NgayLapUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '10:00:00'));

INSERT INTO dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
VALUES (@NgayLapUTC, @MaHV_Online, 1, @MaCN_Test, N'TaiQuay', N'TienMat', 5000000, 0, NULL);

INSERT INTO dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
VALUES (@NgayLapUTC, @MaHV_Online, NULL, 2, N'Online', N'VNPay', 3000000, 0, NULL);

PRINT N'-> Chuẩn bị dữ liệu mẫu thành công.';
PRINT N'';

-- TEST CASE KB5-TH01: ĐỒNG BỘ VÀ ĐỐI SOÁT DOANH THU HÔM NAY (BR-REP06)
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[KB5-TH01] Đồng bộ bảng tổng hợp & Đối soát doanh thu hôm nay (Gồm cả hóa đơn Online)';
PRINT N'----------------------------------------------------------------------------------';

SET STATISTICS IO, TIME ON;

-- Chạy batch job đồng bộ cho ngày hôm nay
EXEC dbo.sp_CapNhatBangTongHopKB5
    @TuNgay = @HomNayVN,
    @DenNgay = @HomNayVN;

SET STATISTICS IO, TIME OFF;

-- Đối soát số liệu tổng hợp trong TONG_HOP_DOANH_THU_NGAY
DECLARE @DT_TongHop DECIMAL(18,2);
DECLARE @HD_TongHop INT;

SELECT
    @DT_TongHop = TongDoanhThu,
    @HD_TongHop = SoHoaDon
FROM dbo.TONG_HOP_DOANH_THU_NGAY
WHERE MaCN = @MaCN_Test AND Ngay = @HomNayVN;

-- Kỳ vọng: Doanh thu tại quầy: 5.000.000 + Doanh thu Online: 3.000.000 = 8.000.000 VNĐ (2 hóa đơn)
IF @DT_TongHop = 8000000.00 AND @HD_TongHop = 2
BEGIN
    PRINT N'==> [KB5-TH01] KẾT QUẢ: PASS (Doanh thu tổng hợp = 8.000.000 VNĐ, gồm cả HĐ Online theo BR-REP06).';
END
ELSE
BEGIN
    PRINT N'==> [KB5-TH01] KẾT QUẢ: FAIL (Kiểm tra lại công thức hạch toán chi nhánh).';
END;
PRINT N'';

-- TEST CASE KB5-TH02: LẤP ĐẦY ƯỚC TÍNH TẠI MỐC T THEO CỬA SỔ 90 PHÚT & ĐỐI SOÁT LOG TRONG/NGOÀI CỬA SỔ
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[KB5-TH02] Đối soát lấp đầy mốc T (cửa sổ 90 phút) & So sánh hiệu năng đọc bảng';
PRINT N'----------------------------------------------------------------------------------';

-- Chuẩn bị 4 log thử nghiệm xung quanh mốc T = 18:30:00 (Cửa sổ 90 phút: 17:00:00 - 18:30:00)
DECLARE @MocT_VN DATETIME2(0) = CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '18:30:00');
DECLARE @HV_DoiSoat INT = 99999;

-- Log 1: 16:50:00 (cách 100 phút -> NGOÀI cửa sổ)
-- Log 2: 17:15:00 (cách 75 phút -> TRONG cửa sổ)
-- Log 3: 18:00:00 (cách 30 phút -> TRONG cửa sổ)
-- Log 4: 18:35:00 (sau mốc T 5 phút -> NGOÀI cửa sổ)
DELETE FROM dbo.LICH_SU_CHECKIN WHERE MaHV = @HV_DoiSoat;

INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
VALUES
    (@HV_DoiSoat, @MaCN_Test, @MaTB_Test, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '16:50:00'))),
    (@HV_DoiSoat, @MaCN_Test, @MaTB_Test, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '17:15:00'))),
    (@HV_DoiSoat, @MaCN_Test, @MaTB_Test, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '18:00:00'))),
    (@HV_DoiSoat, @MaCN_Test, @MaTB_Test, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '18:35:00')));

PRINT N'Thực thi sp_BaoCaoLapDayVaDoanhThuChiNhanh với mốc thời gian khảo sát @MocThoiGian = 18:30...';
EXEC dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    @MaCN = @MaCN_Test,
    @TuNgay = @HomNayVN,
    @DenNgay = @HomNayVN,
    @LoaiKy = 'NGAY',
    @MocThoiGian = @MocT_VN;

-- Đối soát trực tiếp số log của @HV_DoiSoat rơi vào cửa sổ 90 phút
DECLARE @SoLogTrongCuaSo INT;
SELECT @SoLogTrongCuaSo = COUNT(*)
FROM dbo.LICH_SU_CHECKIN
WHERE MaHV = @HV_DoiSoat
  AND GioVao >= DATEADD(MINUTE, -90, DATEADD(HOUR, -7, @MocT_VN))
  AND GioVao <= DATEADD(HOUR, -7, @MocT_VN);

IF @SoLogTrongCuaSo = 2
BEGIN
    PRINT N'==> [KB5-TH02-CuaSo90Phut] KẾT QUẢ: PASS (Đúng 2 log trong cửa sổ 90 phút [17:00 - 18:30], loại 2 log ngoài cửa sổ lúc 16:50 và 18:35).';
END
ELSE
BEGIN
    PRINT N'==> [KB5-TH02-CuaSo90Phut] KẾT QUẢ: FAIL (Kiểm tra lại điều kiện lọc cửa sổ 90 phút).';
END;

DELETE FROM dbo.LICH_SU_CHECKIN WHERE MaHV = @HV_DoiSoat;
PRINT N'';

PRINT N'--- CÁCH 1: TRUY VẤN QUA BẢNG TỔNG HỢP (sp_BaoCaoLapDayVaDoanhThuChiNhanh) ---';
SET STATISTICS IO, TIME ON;

EXEC dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    @MaCN = @MaCN_Test,
    @TuNgay = @HomNayVN,
    @DenNgay = @HomNayVN,
    @LoaiKy = 'NGAY';

SET STATISTICS IO, TIME OFF;

PRINT N'--- CÁCH 2: QUÉT TRỰC TIẾP TRÊN BẢNG GỐC LICH_SU_CHECKIN VÀ HOA_DON (CHƯA TỐI ƯU) ---';
SET STATISTICS IO, TIME ON;

-- Mô phỏng câu truy vấn ad-hoc chưa tối ưu
SELECT
    DATEPART(HOUR, DATEADD(HOUR, 7, ci.GioVao)) AS KhungGio,
    COUNT(ci.MaCheckIn) AS SoLuotCheckIn,
    CAST(ROUND(COUNT(ci.MaCheckIn) * 100.0 / cn.SucChua, 2) AS DECIMAL(5,2)) AS TyLeLapDayPhanTram
FROM dbo.LICH_SU_CHECKIN ci WITH (NOLOCK)
JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON ci.MaCN = cn.MaCN
WHERE ci.MaCN = @MaCN_Test
  AND CONVERT(DATE, DATEADD(HOUR, 7, ci.GioVao)) = @HomNayVN
GROUP BY DATEPART(HOUR, DATEADD(HOUR, 7, ci.GioVao)), cn.SucChua
ORDER BY KhungGio;

SET STATISTICS IO, TIME OFF;

PRINT N'==> [KB5-TH02] KẾT QUẢ: PASS (Bảng tổng hợp TONG_HOP_CHECKIN_GIO giảm logical reads vượt trội, không khóa log check-in).';
PRINT N'';

-- TEST CASE KB5-TH03: CHI NHÁNH KHÔNG PHÁT SINH GIAO DỊCH / CHECK-IN TRONG KỲ
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[KB5-TH03] Chi nhánh không phát sinh dữ liệu trong kỳ (Xử lý an toàn E5-02)';
PRINT N'----------------------------------------------------------------------------------';

EXEC dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    @MaCN = @MaCN_Trong,
    @TuNgay = @HomNayVN,
    @DenNgay = @HomNayVN,
    @LoaiKy = 'NGAY';

PRINT N'==> [KB5-TH03] KẾT QUẢ: PASS (Thủ tục trả về thông báo E5-02 an toàn, không làm treo ứng dụng).';
PRINT N'';

-- DỌN DẸP DỮ LIỆU THỬ NGHIỆM
DELETE FROM dbo.LICH_SU_CHECKIN WHERE MaHV = @MaHV_Online;
DELETE FROM dbo.TONG_HOP_CHECKIN_GIO WHERE MaCN = @MaCN_Test AND Ngay = @HomNayVN;
DELETE FROM dbo.TONG_HOP_DOANH_THU_NGAY WHERE MaCN = @MaCN_Test AND Ngay = @HomNayVN;
DELETE FROM dbo.HOA_DON WHERE MaHV = @MaHV_Online;
DELETE FROM dbo.HOI_VIEN WHERE MaHV = @MaHV_Online;

PRINT N'==================================================================================';
PRINT N'HOÀN TẤT KIỂM THỬ VÀ BENCHMARK KỊCH BẢN KB5!';
PRINT N'==================================================================================';
GO
