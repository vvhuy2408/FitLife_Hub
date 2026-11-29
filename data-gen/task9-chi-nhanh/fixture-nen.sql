/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - MSSV: 24127453)
    Task: Task 9 - Fixture nền kiểm thử độc lập các kịch bản KB4, KB5, KB8
    File: data-gen/task9-chi-nhanh/fixture-nen.sql
    Hệ QTCSDL: Microsoft SQL Server 2022 (T-SQL, compatibility level 160)
    
    MỤC TIÊU:
      Cung cấp bộ dữ liệu mẫu khép kín phục vụ runner và bộ đối soát (doi-soat.sql)
      chạy kiểm chứng tự động 100% độc lập mà không phụ thuộc vào dữ liệu ngoài.
====================================================================================================
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

PRINT N'================================================================================';
PRINT N'  NẠP FIXTURE NỀN KIỂM THỬ KHÉP KÍN CHO KB4 / KB5 / KB8 (TASK 9 - MỸ)';
PRINT N'================================================================================';
GO

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @HomNayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
    DECLARE @NgayLapUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '10:00:00'));

    -- 1. NẠP GÓI DỊCH VỤ MẪU
    IF NOT EXISTS (SELECT 1 FROM dbo.GOI_DICH_VU WHERE MaGoi = 1001)
    BEGIN
        SET IDENTITY_INSERT dbo.GOI_DICH_VU ON;
        INSERT INTO dbo.GOI_DICH_VU (MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien, TrangThai)
        VALUES 
            (1001, N'Gói Platinum Toàn Hệ Thống 12T', N'TronGoi', 12,   NULL, 15000000, N'DangHoatDong'),
            (1002, N'Gói PT Kèm 1:1 Cao Cấp 36 Buổi',  N'GoiPT',   NULL, 36,   18000000, N'DangHoatDong'),
            (1003, N'Gói Trải Nghiệm Spa & Gym 1T',   N'TronGoi', 1,    NULL, 2000000,  N'DangHoatDong');
        SET IDENTITY_INSERT dbo.GOI_DICH_VU OFF;
    END;

    -- 2. NẠP CA DẠY MẪU
    IF NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WHERE MaCa = 1)
    BEGIN
        SET IDENTITY_INSERT dbo.CA_DAY ON;
        INSERT INTO dbo.CA_DAY (MaCa, TenCa, GioBatDau, GioKetThuc)
        VALUES 
            (1, N'Ca Sáng 08:00', '08:00:00', '09:00:00'),
            (2, N'Ca Chiều 17:00', '17:00:00', '18:00:00'),
            (3, N'Ca Tối 18:30', '18:30:00', '19:30:00');
        SET IDENTITY_INSERT dbo.CA_DAY OFF;
    END;

    -- 3. NẠP HỘI VIÊN MẪU
    IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = 9001)
    BEGIN
        SET IDENTITY_INSERT dbo.HOI_VIEN ON;
        INSERT INTO dbo.HOI_VIEN (MaHV, HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
        VALUES
            (9001, N'Nguyễn Học Viên Test KB4', '0989009001', 'hv.kb4@test.com', '079900900001', N'Nam', '1995-02-10', '2025-01-01', 1, 1),
            (9002, N'Trần Học Viên Test KB5', '0989009002', 'hv.kb5@test.com', '079900900002', N'Nữ',  '1998-06-15', @HomNayVN,    1, 1),
            (9003, N'Lê Học Viên VIP KB8',    '0989009003', 'hv.kb8@test.com', '079900900003', N'Nam', '1992-09-20', '2025-01-01', 1, 1);
        SET IDENTITY_INSERT dbo.HOI_VIEN OFF;
    END;

    -- 4. NẠP HÓA ĐƠN & ĐĂNG KÝ GÓI MẪU CHO KB4
    IF NOT EXISTS (SELECT 1 FROM dbo.HOA_DON WHERE MaHD = 9001)
    BEGIN
        SET IDENTITY_INSERT dbo.HOA_DON ON;
        INSERT INTO dbo.HOA_DON (MaHD, NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
        VALUES (9001, '2026-09-30 08:00:00', 9001, 1, 1, N'TaiQuay', N'TienMat', 18000000, 0, NULL);
        SET IDENTITY_INSERT dbo.HOA_DON OFF;

        INSERT INTO dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
        VALUES (9001, 1002, NULL, 1, 18000000);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK = 9001)
    BEGIN
        SET IDENTITY_INSERT dbo.DANG_KY_GOI ON;
        INSERT INTO dbo.DANG_KY_GOI (MaDK, MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau, NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
        VALUES (9001, 9001, 1002, 9001, 1, '2026-09-30 08:00:00', '2026-10-01', NULL, 36, 26, N'DangHoatDong');
        SET IDENTITY_INSERT dbo.DANG_KY_GOI OFF;
    END;

    -- 5. NẠP 10 BUỔI TẬP HOÀN THÀNH CHO PT 15 (5 CA TRƯỚC VÀ 5 CA SAU ĐIỀU CHUYỂN NGÀY 15/10/2026)
    -- PT 15 điều chuyển từ CN1 sang CN2 vào ngày 2026-10-15
    -- Xóa buổi tập test cũ nếu có
    DELETE FROM dbo.HOA_HONG_BUOI_TAP WHERE MaHLV = 15;
    DELETE FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen IN (SELECT MaLichHen FROM dbo.LICH_HEN_PT WHERE MaHLV = 15);
    DELETE FROM dbo.LICH_HEN_PT WHERE MaHLV = 15;

    -- 5 buổi trước ngày 15/10 (tại CN1: 06, 07, 08, 09, 10/10/2026)
    DECLARE @idx INT = 1;
    WHILE @idx <= 5
    BEGIN
        DECLARE @Ngay1 DATE = DATEADD(DAY, @idx + 5, '2026-10-01');
        INSERT INTO dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
        VALUES (9001, 15, 9001, 1, 1, @Ngay1, N'HoanThanh');
        
        DECLARE @MaLH1 INT = SCOPE_IDENTITY();
        INSERT INTO dbo.CHI_TIET_BUOI_TAP (MaLichHen, ThoiDiemHoanThanh, NoiDungTap)
        VALUES (@MaLH1, CONVERT(DATETIME2(0), @Ngay1), N'Bài tập ngực & vai cơ bản');
        
        SET @idx = @idx + 1;
    END;

    -- 5 buổi sau ngày 15/10 (tại CN2: 16, 17, 18, 19, 20/10/2026)
    SET @idx = 1;
    WHILE @idx <= 5
    BEGIN
        DECLARE @Ngay2 DATE = DATEADD(DAY, @idx + 15, '2026-10-01');
        INSERT INTO dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
        VALUES (9001, 15, 9001, 1, 2, @Ngay2, N'HoanThanh');
        
        DECLARE @MaLH2 INT = SCOPE_IDENTITY();
        INSERT INTO dbo.CHI_TIET_BUOI_TAP (MaLichHen, ThoiDiemHoanThanh, NoiDungTap)
        VALUES (@MaLH2, CONVERT(DATETIME2(0), @Ngay2), N'Bài tập lưng & cardio');
        
        SET @idx = @idx + 1;
    END;

    -- 6. NẠP DỮ LIỆU LOG CHECK-IN HÔM NAY CHO KB5
    -- Lấy cổng check-in tại CN1
    DECLARE @MaTB_Cong INT = (SELECT TOP 1 MaThietBi FROM dbo.THIET_BI WHERE MaCN = 1 AND Loai = N'ThietBiCong' AND TrangThai = N'DangHoatDong');

    -- Xóa dữ liệu cũ hôm nay của hội viên 9002
    DELETE FROM dbo.LICH_SU_CHECKIN WHERE MaHV = 9002 AND GioVao >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN));
    DELETE FROM dbo.TONG_HOP_CHECKIN_GIO WHERE MaCN = 1 AND Ngay = @HomNayVN;
    DELETE FROM dbo.TONG_HOP_DOANH_THU_NGAY WHERE MaCN = 1 AND Ngay = @HomNayVN;

    -- Tạo 20 lượt check-in lúc 17h15 và 30 lượt lúc 18h30
    DECLARE @GioVao17h DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '17:15:00'));
    DECLARE @GioVao18h DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '18:30:00'));

    DECLARE @c INT = 1;
    WHILE @c <= 20
    BEGIN
        INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao) VALUES (9002, 1, @MaTB_Cong, @GioVao17h);
        SET @c = @c + 1;
    END;

    SET @c = 1;
    WHILE @c <= 30
    BEGIN
        INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao) VALUES (9002, 1, @MaTB_Cong, @GioVao18h);
        SET @c = @c + 1;
    END;

    -- 7. NẠP HÓA ĐƠN HÔM NAY CHO KB5 (GỒM HÓA ĐƠN TẠI QUẦY VÀ ONLINE - BR-REP06)
    DELETE FROM dbo.HOA_DON WHERE MaHD IN (9005, 9006);

    SET IDENTITY_INSERT dbo.HOA_DON ON;
    INSERT INTO dbo.HOA_DON (MaHD, NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
    VALUES
        -- HD 9005: Tại quầy CN1 = 5.000.000 VNĐ
        (9005, @NgayLapUTC, 9002, 1, 1, N'TaiQuay', N'TienMat', 5000000, 0, NULL),
        -- HD 9006: Online lập tại CN2 nhưng của hội viên 9002 (đăng ký tại CN1) = 3.000.000 VNĐ -> BR-REP06 tính về CN1
        (9006, @NgayLapUTC, 9002, NULL, 2, N'Online',  N'VNPay',   3000000, 0, NULL);
    SET IDENTITY_INSERT dbo.HOA_DON OFF;

    -- 8. NẠP HÓA ĐƠN TRONG KỲ 6 THÁNG GẦN NHẤT CHO KB8
    DECLARE @NgayChotTest DATE = '2026-11-01';
    DECLARE @NgayM1 DATE = '2026-10-10'; -- Tháng 10
    DECLARE @NgayM2 DATE = '2026-08-15'; -- Tháng 08
    DECLARE @NgayM3 DATE = '2026-06-20'; -- Tháng 06
    DECLARE @NgayCu DATE = '2024-05-10'; -- Ngoài 6 tháng (2024)

    DELETE FROM dbo.CHI_TIET_HOA_DON WHERE MaHD IN (9010, 9011, 9012, 9013);
    DELETE FROM dbo.HOA_DON WHERE MaHD IN (9010, 9011, 9012, 9013);

    SET IDENTITY_INSERT dbo.HOA_DON ON;
    INSERT INTO dbo.HOA_DON (MaHD, NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
    VALUES
        (9010, CONVERT(DATETIME2(0), @NgayM1), 9003, 1, 1, N'TaiQuay', N'TienMat', 15000000, 0, NULL),
        (9011, CONVERT(DATETIME2(0), @NgayM2), 9003, 1, 2, N'TaiQuay', N'The',     18000000, 0, NULL),
        (9012, CONVERT(DATETIME2(0), @NgayM3), 9003, 1, 3, N'TaiQuay', N'VNPay',   30000000, 0, NULL),
        (9013, CONVERT(DATETIME2(0), @NgayCu), 9003, 1, 1, N'TaiQuay', N'TienMat', 10000000, 0, NULL);
    SET IDENTITY_INSERT dbo.HOA_DON OFF;

    INSERT INTO dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
    VALUES
        (9010, 1001, NULL, 1, 15000000), -- Gói VIP (15M)
        (9011, 1002, NULL, 1, 18000000), -- Gói PT (18M)
        (9012, 1001, NULL, 2, 15000000); -- Gói VIP 2 lượt (30M) -> Gói VIP tổng 45M (TOP 1)

    COMMIT TRANSACTION;
    PRINT N'[OK] Nạp thành công toàn bộ Fixture nền phục vụ đối soát Task 9!';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'[LỖI FIXTURE] ' + ERROR_MESSAGE();
    THROW;
END CATCH;
GO
