USE FitLifeHubDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

PRINT N'================================================================================';
PRINT N'  BẮT ĐẦU: SINH DỮ LIỆU CHI NHÁNH, ĐIỀU CHUYỂN & CHÍNH SÁCH HOA HỒNG (TASK 9)';
PRINT N'================================================================================';
GO

-- 0. XÁC ĐỊNH CẤU HÌNH QUY MÔ DỮ LIỆU
DECLARE @CheDo NVARCHAR(20) = N'BoLon'; -- Mặc định: 'ThuNho' hoặc 'BoLon'
IF OBJECT_ID('tempdb..#Task9ChiNhanhConfig') IS NOT NULL
BEGIN
    SELECT TOP 1 @CheDo = CheDo FROM #Task9ChiNhanhConfig;
END;

PRINT N'--> Chế độ sinh dữ liệu: ' + @CheDo;

BEGIN TRY
    BEGIN TRANSACTION;

    -- BƯỚC 1: NẠP DANH MỤC CHỨC VỤ BIÊN CHẾ (CHUC_VU)
    PRINT N'--> 1. Nạp danh mục chức vụ biên chế (CHUC_VU)...';

    IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'GiamDoc')
        INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'GiamDoc', 3.00);
    IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy')
        INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'QuanLy', 2.00);
    IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'PT')
        INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'PT', 1.50);
    IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'KTV_Spa')
        INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'KTV_Spa', 1.20);
    IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'LeTan')
        INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'LeTan', 1.00);
    IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'NhanVienBanHang')
        INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'NhanVienBanHang', 1.10);

    DECLARE @MaCV_GD   INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'GiamDoc');
    DECLARE @MaCV_QL   INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy');
    DECLARE @MaCV_PT   INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'PT');
    DECLARE @MaCV_KTV  INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'KTV_Spa');
    DECLARE @MaCV_LT   INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'LeTan');
    DECLARE @MaCV_NVBH INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'NhanVienBanHang');

    -- BƯỚC 2: NẠP MẠNG LƯỚI 12 CHI NHÁNH CHUẨN HÓA (CHI_NHANH)
    PRINT N'--> 2. Nạp mạng lưới 12 chi nhánh chuẩn hóa (CHI_NHANH)...';

    DROP TABLE IF EXISTS #DanhSachChiNhanh;
    CREATE TABLE #DanhSachChiNhanh (
        MaCN INT, TenCN NVARCHAR(100), DiaChi NVARCHAR(255), Sdt VARCHAR(15),
        GioMoCua TIME(0), GioDongCua TIME(0), SucChua INT, TrangThai NVARCHAR(20)
    );

    INSERT INTO #DanhSachChiNhanh VALUES
        (1,  N'FitLife Hub Bến Nghé - Quận 1',     N'02 Bến Nghé, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',                            '02838221001', '06:00', '22:00', 600, N'HoatDong'),
        (2,  N'FitLife Hub Thảo Điền - Thủ Đức',    N'12 Quốc Hương, Phường Thảo Điền, TP. Thủ Đức, TP. Hồ Chí Minh',                    '02838221002', '06:00', '22:00', 600, N'HoatDong'),
        (3,  N'FitLife Hub Landmark 81',           N'Tầng 3 Landmark 81, 208 Nguyễn Hữu Cảnh, Phường 22, Bình Thạnh, TP. Hồ Chí Minh', '02838221003', '06:00', '22:00', 600, N'HoatDong'),
        (4,  N'FitLife Hub Phú Mỹ Hưng - Quận 7',   N'101 Tôn Dật Tiên, Phường Tân Phú, Quận 7, TP. Hồ Chí Minh',                       '02838221004', '06:00', '22:00', 600, N'HoatDong'),
        (5,  N'FitLife Hub Cộng Hòa - Tân Bình',    N'15 Cộng Hòa, Phường 4, Quận Tân Bình, TP. Hồ Chí Minh',                            '02838221005', '06:00', '22:00', 600, N'HoatDong'),
        (6,  N'FitLife Hub Vạn Hạnh - Quận 10',     N'11 Sư Vạn Hạnh, Phường 12, Quận 10, TP. Hồ Chí Minh',                              '02838221006', '06:00', '22:00', 600, N'HoatDong'),
        (7,  N'FitLife Hub Tràng Tiền - Hoàn Kiếm', N'45 Tràng Tiền, Phường Tràng Tiền, Quận Hoàn Kiếm, Hà Nội',                         '02438221007', '06:00', '22:00', 600, N'HoatDong'),
        (8,  N'FitLife Hub Liễu Giai - Ba Đình',    N'29 Liễu Giai, Phường Ngọc Khánh, Quận Ba Đình, Hà Nội',                            '02438221008', '06:00', '22:00', 600, N'HoatDong'),
        (9,  N'FitLife Hub Duy Tân - Cầu Giấy',     N'72 Duy Tân, Phường Dịch Vọng Hậu, Quận Cầu Giấy, Hà Nội',                          '02438221009', '06:00', '22:00', 600, N'HoatDong'),
        (10, N'FitLife Hub Xuân Diệu - Tây Hồ',     N'58 Xuân Diệu, Phường Quảng An, Quận Tây Hồ, Hà Nội',                               '02438221010', '06:00', '22:00', 600, N'HoatDong'),
        (11, N'FitLife Hub Quang Trung - Hà Đông',  N'108 Quang Trung, Phường Quang Trung, Quận Hà Đông, Hà Nội',                        '02438221011', '06:00', '22:00', 600, N'HoatDong'),
        (12, N'FitLife Hub Thái Hà - Đống Đa',      N'88 Thái Hà, Phường Trung Liệt, Quận Đống Đa, Hà Nội',                              '02438221012', '06:00', '22:00', 600, N'HoatDong');

    -- Ánh xạ hoặc chèn mới giữ đúng MaCN 1..12
    IF (SELECT COUNT(*) FROM dbo.CHI_NHANH) < 12
    BEGIN
        SET IDENTITY_INSERT dbo.CHI_NHANH ON;
        INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
        SELECT s.MaCN, s.TenCN, s.DiaChi, s.Sdt, s.GioMoCua, s.GioDongCua, s.SucChua, s.TrangThai
        FROM #DanhSachChiNhanh s
        WHERE NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH cn WHERE cn.MaCN = s.MaCN);
        SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
    END;
    DROP TABLE IF EXISTS #DanhSachChiNhanh;

    -- BƯỚC 3: NẠP TIỆN ÍCH DỊCH VỤ TẠI CHI NHÁNH (DICH_VU_CHI_NHANH)
    PRINT N'--> 3. Nạp tiện ích dịch vụ tại chi nhánh (DICH_VU_CHI_NHANH)...';

    DECLARE @cn_idx INT = 1;
    WHILE @cn_idx <= 12
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.DICH_VU_CHI_NHANH WHERE MaCN = @cn_idx AND TenDichVu = N'Khu Gym & Thể hình đa năng')
            INSERT INTO dbo.DICH_VU_CHI_NHANH (MaCN, TenDichVu, TrangThai) VALUES (@cn_idx, N'Khu Gym & Thể hình đa năng', N'HoatDong');
        IF NOT EXISTS (SELECT 1 FROM dbo.DICH_VU_CHI_NHANH WHERE MaCN = @cn_idx AND TenDichVu = N'Phòng tập Yoga & Pilates Studio')
            INSERT INTO dbo.DICH_VU_CHI_NHANH (MaCN, TenDichVu, TrangThai) VALUES (@cn_idx, N'Phòng tập Yoga & Pilates Studio', N'HoatDong');
        IF NOT EXISTS (SELECT 1 FROM dbo.DICH_VU_CHI_NHANH WHERE MaCN = @cn_idx AND TenDichVu = N'Phòng Xông hơi Sauna & Thảo dược')
            INSERT INTO dbo.DICH_VU_CHI_NHANH (MaCN, TenDichVu, TrangThai) VALUES (@cn_idx, N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong');
        IF NOT EXISTS (SELECT 1 FROM dbo.DICH_VU_CHI_NHANH WHERE MaCN = @cn_idx AND TenDichVu = N'Bể sục Jacuzzi Thủy lực')
            INSERT INTO dbo.DICH_VU_CHI_NHANH (MaCN, TenDichVu, TrangThai) VALUES (@cn_idx, N'Bể sục Jacuzzi Thủy lực', N'HoatDong');
        SET @cn_idx = @cn_idx + 1;
    END;

    -- BƯỚC 4: NẠP TRANG THIẾT BỊ PHÒNG TẬP & CỔNG CHECK-IN QR (THIET_BI)
    -- Đúng 3 cổng check-in (Loai = 'ThietBiCong', TrangThai = 'DangHoatDong') tại mỗi chi nhánh = 36 cổng toàn chuỗi.
    PRINT N'--> 4. Nạp trang thiết bị & 36 cổng check-in QR (THIET_BI)...';

    SET @cn_idx = 1;
    WHILE @cn_idx <= 12
    BEGIN
        -- Cổng 1: Làn vào 01
        IF NOT EXISTS (SELECT 1 FROM dbo.THIET_BI WHERE MaCN = @cn_idx AND TenThietBi = N'Cổng kiểm soát QR Làn vào 01')
            INSERT INTO dbo.THIET_BI (MaCN, TenThietBi, Loai, TrangThai, NgayBaoTriGanNhat, HanBaoTriTiepTheo)
            VALUES (@cn_idx, N'Cổng kiểm soát QR Làn vào 01', N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15');

        -- Cổng 2: Làn vào 02
        IF NOT EXISTS (SELECT 1 FROM dbo.THIET_BI WHERE MaCN = @cn_idx AND TenThietBi = N'Cổng kiểm soát QR Làn vào 02')
            INSERT INTO dbo.THIET_BI (MaCN, TenThietBi, Loai, TrangThai, NgayBaoTriGanNhat, HanBaoTriTiepTheo)
            VALUES (@cn_idx, N'Cổng kiểm soát QR Làn vào 02', N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15');

        -- Cổng 3: Quét Làn ra 01
        IF NOT EXISTS (SELECT 1 FROM dbo.THIET_BI WHERE MaCN = @cn_idx AND TenThietBi = N'Cổng kiểm soát quét Làn ra 01')
            INSERT INTO dbo.THIET_BI (MaCN, TenThietBi, Loai, TrangThai, NgayBaoTriGanNhat, HanBaoTriTiepTheo)
            VALUES (@cn_idx, N'Cổng kiểm soát quét Làn ra 01', N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15');

        -- Máy tập luyện mẫu
        IF NOT EXISTS (SELECT 1 FROM dbo.THIET_BI WHERE MaCN = @cn_idx AND TenThietBi = N'Máy chạy bộ cao cấp Technogym Run Excite')
            INSERT INTO dbo.THIET_BI (MaCN, TenThietBi, Loai, TrangThai, NgayBaoTriGanNhat, HanBaoTriTiepTheo)
            VALUES (@cn_idx, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap', N'DangHoatDong', '2026-07-15', '2026-10-15');

        SET @cn_idx = @cn_idx + 1;
    END;

    -- BƯỚC 5: NẠP HỒ SƠ BIÊN CHẾ NHÂN SỰ (NHAN_SU & HUAN_LUYEN_VIEN)
    PRINT N'--> 5. Nạp hồ sơ biên chế nhân sự (NHAN_SU)...';

    -- 5.1. Ban Giám đốc (2 người gắn CN1)
    IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_SU WHERE MaNV = 1)
    BEGIN
        SET IDENTITY_INSERT dbo.NHAN_SU ON;
        INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
        VALUES 
            (1, N'Nguyễn Thế Anh',  '1980-01-01', N'Nam', '0903000001', 'theanh.nguyen@fitlifehub.vn', '079080000001', @MaCV_GD, 1, 50000000, '2024-01-01'),
            (2, N'Trần Thị Mai Lan', '1982-05-15', N'Nữ',  '0903000002', 'mailan.tran@fitlifehub.vn',   '079082000002', @MaCV_GD, 1, 45000000, '2024-01-01');
        SET IDENTITY_INSERT dbo.NHAN_SU OFF;
    END;

    -- 5.2. Quản lý 12 chi nhánh (MaNV 3..14)
    IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_SU WHERE MaNV = 3)
    BEGIN
        SET IDENTITY_INSERT dbo.NHAN_SU ON;
        INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
        VALUES
            (3,  N'Lê Hoàng Nam',    '1988-02-02', N'Nam', '0903000003', 'hoangnam.le@fitlifehub.vn',   '079088000003', @MaCV_QL, 1,  25000000, '2024-02-01'),
            (4,  N'Phạm Minh Đức',   '1987-03-03', N'Nam', '0903000004', 'minhduc.pham@fitlifehub.vn',  '079087000004', @MaCV_QL, 2,  25000000, '2024-02-01'),
            (5,  N'Hoàng Thu Trang', '1990-04-04', N'Nữ',  '0903000005', 'thutrang.hoang@fitlifehub.vn', '079090000005', @MaCV_QL, 3,  25000000, '2024-02-01'),
            (6,  N'Đặng Tuấn Kiệt',  '1986-05-05', N'Nam', '0903000006', 'tuankiet.dang@fitlifehub.vn',  '079086000006', @MaCV_QL, 4,  25000000, '2024-02-01'),
            (7,  N'Vũ Thị Bích Ngọc','1989-06-06', N'Nữ',  '0903000007', 'bichngoc.vu@fitlifehub.vn',   '079089000007', @MaCV_QL, 5,  25000000, '2024-02-01'),
            (8,  N'Ngô Quốc Bảo',    '1985-07-07', N'Nam', '0903000008', 'quocbao.ngo@fitlifehub.vn',    '079085000008', @MaCV_QL, 6,  25000000, '2024-02-01'),
            (9,  N'Bùi Thanh Sơn',   '1987-08-08', N'Nam', '0903000009', 'thanhson.bui@fitlifehub.vn',   '079087000009', @MaCV_QL, 7,  25000000, '2024-02-01'),
            (10, N'Đỗ Phương Thảo',  '1991-09-09', N'Nữ',  '0903000010', 'phuongthao.do@fitlifehub.vn',  '079091000010', @MaCV_QL, 8,  25000000, '2024-02-01'),
            (11, N'Dương Quang Huy', '1988-10-10', N'Nam', '0903000011', 'quanghuy.duong@fitlifehub.vn', '079088000011', @MaCV_QL, 9,  25000000, '2024-02-01'),
            (12, N'Lý Hải Yến',      '1992-11-11', N'Nữ',  '0903000012', 'haiyen.ly@fitlifehub.vn',     '079092000012', @MaCV_QL, 10, 25000000, '2024-02-01'),
            (13, N'Trịnh Công Minh', '1986-12-12', N'Nam', '0903000013', 'congminh.trinh@fitlifehub.vn', '079086000013', @MaCV_QL, 11, 25000000, '2024-02-01'),
            (14, N'Mai Thảo My',     '1990-01-13', N'Nữ',  '0903000014', 'thaomy.mai@fitlifehub.vn',     '079090000014', @MaCV_QL, 12, 25000000, '2024-02-01');
        SET IDENTITY_INSERT dbo.NHAN_SU OFF;
    END;

    -- 5.3. Huấn luyện viên cá nhân (PT)
    -- Ở chế độ BoLon: sinh đủ 384 PT (32 PT/chi nhánh)
    -- Ở chế độ ThuNho: sinh 22 PT chuẩn (MaNV 15..36)
    DECLARE @SoLuongPT INT = CASE WHEN @CheDo = N'BoLon' THEN 384 ELSE 22 END;
    DECLARE @p INT = 1;

    WHILE @p <= @SoLuongPT
    BEGIN
        DECLARE @MaPT INT = 14 + @p;
        DECLARE @MaCN_PT INT = ((@p - 1) % 12) + 1;
        -- Ba PT đầu tiên (15, 16, 17) có lịch sử điều chuyển đặc biệt phục vụ KB4
        IF @p = 1 SET @MaCN_PT = 2; -- PT 15: Ban đầu CN1, chuyển sang CN2
        IF @p = 2 SET @MaCN_PT = 4; -- PT 16: Ban đầu CN3, chuyển sang CN4
        IF @p = 3 SET @MaCN_PT = 8; -- PT 17: Ban đầu CN7, chuyển sang CN8

        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_SU WHERE MaNV = @MaPT)
        BEGIN
            SET IDENTITY_INSERT dbo.NHAN_SU ON;
            INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
            VALUES (
                @MaPT,
                CONCAT(N'HLV Personal Trainer ', @p),
                DATEADD(DAY, -(@p * 30), '1995-01-01'),
                CASE WHEN @p % 3 = 0 THEN N'Nữ' ELSE N'Nam' END,
                CONCAT('0903', RIGHT('000000' + CAST(@MaPT AS VARCHAR(6)), 6)),
                CONCAT('pt.', @p, '@fitlifehub.vn'),
                CONCAT('0790', RIGHT('00000000' + CAST(@MaPT AS VARCHAR(8)), 8)),
                @MaCV_PT,
                @MaCN_PT,
                15000000.00,
                '2024-03-01'
            );
            SET IDENTITY_INSERT dbo.NHAN_SU OFF;
        END;

        IF NOT EXISTS (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaPT)
        BEGIN
            INSERT INTO dbo.HUAN_LUYEN_VIEN (MaHLV, HangHLV, TrangThai)
            VALUES (@MaPT, CASE WHEN @p % 4 = 0 THEN N'Master' WHEN @p % 2 = 0 THEN N'Senior' ELSE N'Junior' END, N'DangLamViec');
        END;

        SET @p = @p + 1;
    END;

    -- 5.4. Kỹ thuật viên Spa (12 KTV gắn 12 chi nhánh)
    DECLARE @k INT = 1;
    WHILE @k <= 12
    BEGIN
        DECLARE @MaKTV INT = 14 + @SoLuongPT + @k;
        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_SU WHERE MaNV = @MaKTV)
        BEGIN
            SET IDENTITY_INSERT dbo.NHAN_SU ON;
            INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
            VALUES (
                @MaKTV,
                CONCAT(N'KTV Spa Cơ sở ', @k),
                '1997-03-15', N'Nữ',
                CONCAT('0904', RIGHT('000000' + CAST(@MaKTV AS VARCHAR(6)), 6)),
                CONCAT('ktv.', @k, '@fitlifehub.vn'),
                CONCAT('0791', RIGHT('00000000' + CAST(@MaKTV AS VARCHAR(8)), 8)),
                @MaCV_KTV, @k, 12000000, '2024-03-01'
            );
            SET IDENTITY_INSERT dbo.NHAN_SU OFF;
        END;

        IF NOT EXISTS (SELECT 1 FROM dbo.KY_THUAT_VIEN WHERE MaKTV = @MaKTV)
        BEGIN
            INSERT INTO dbo.KY_THUAT_VIEN (MaKTV, TrangThai)
            VALUES (@MaKTV, N'DangLamViec');
        END;

        SET @k = @k + 1;
    END;

    -- 5.5. Lễ tân (12 người gắn 12 chi nhánh)
    DECLARE @lt INT = 1;
    WHILE @lt <= 12
    BEGIN
        DECLARE @MaLT INT = 14 + @SoLuongPT + 12 + @lt;
        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_SU WHERE MaNV = @MaLT)
        BEGIN
            SET IDENTITY_INSERT dbo.NHAN_SU ON;
            INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
            VALUES (
                @MaLT,
                CONCAT(N'Lễ tân Chi nhánh ', @lt),
                '1999-05-20', N'Nữ',
                CONCAT('0905', RIGHT('000000' + CAST(@MaLT AS VARCHAR(6)), 6)),
                CONCAT('letan.', @lt, '@fitlifehub.vn'),
                CONCAT('0792', RIGHT('00000000' + CAST(@MaLT AS VARCHAR(8)), 8)),
                @MaCV_LT, @lt, 9000000, '2024-03-01'
            );
            SET IDENTITY_INSERT dbo.NHAN_SU OFF;
        END;
        SET @lt = @lt + 1;
    END;

    -- 5.6. Nhân viên bán hàng (12 người gắn 12 chi nhánh)
    DECLARE @bh INT = 1;
    WHILE @bh <= 12
    BEGIN
        DECLARE @MaBH INT = 14 + @SoLuongPT + 24 + @bh;
        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_SU WHERE MaNV = @MaBH)
        BEGIN
            SET IDENTITY_INSERT dbo.NHAN_SU ON;
            INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
            VALUES (
                @MaBH,
                CONCAT(N'Chuyên viên Bán hàng ', @bh),
                '1996-08-10', N'Nam',
                CONCAT('0906', RIGHT('000000' + CAST(@MaBH AS VARCHAR(6)), 6)),
                CONCAT('sales.', @bh, '@fitlifehub.vn'),
                CONCAT('0793', RIGHT('00000000' + CAST(@MaBH AS VARCHAR(8)), 8)),
                @MaCV_NVBH, @bh, 10000000, '2024-03-01'
            );
            SET IDENTITY_INSERT dbo.NHAN_SU OFF;
        END;
        SET @bh = @bh + 1;
    END;

    -- =============================================================================================
    -- BƯỚC 6: NẠP LỊCH SỬ CÔNG TÁC & ĐIỀU CHUYỂN (LICH_SU_DIEU_CHUYEN - SCD TYPE 2)
    -- Quy tắc:
    --   - Đúng 1 bản ghi đang mở (NgayKetThuc IS NULL) khớp 100% với NHAN_SU.MaCN_HienTai.
    --   - Các ca điều chuyển lịch sử đã đóng (NgayKetThuc IS NOT NULL) không chồng lấn.
    --   - MaNV_Duyet: Là Giám đốc (1, 2) hoặc Quản lý chi nhánh (3..14).
    -- =============================================================================================
    PRINT N'--> 6. Nạp lịch sử công tác & điều chuyển SCD Type 2 (LICH_SU_DIEU_CHUYEN)...';

    -- 6.1. Ba ca điều chuyển mẫu giữa tháng cho PT 15, 16, 17 phục vụ kịch bản KB4:
    -- PT 15: Ban đầu CN1 (2025-01-15 -> 2026-10-14), chuyển sang CN2 từ 2026-10-15 (mở)
    IF NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = 15 AND MaCN = 1 AND NgayKetThuc = '2026-10-14')
    BEGIN
        INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
        VALUES (15, 1, '2025-01-15', '2026-10-14', 1);
    END;

    -- PT 16: Ban đầu CN3 (2025-06-01 -> 2026-10-14), chuyển sang CN4 từ 2026-10-15 (mở)
    IF NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = 16 AND MaCN = 3 AND NgayKetThuc = '2026-10-14')
    BEGIN
        INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
        VALUES (16, 3, '2025-06-01', '2026-10-14', 1);
    END;

    -- PT 17: Ban đầu CN7 (2025-03-01 -> 2026-09-30), chuyển sang CN8 từ 2026-10-01 (mở)
    IF NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = 17 AND MaCN = 7 AND NgayKetThuc = '2026-09-30')
    BEGIN
        INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
        VALUES (17, 7, '2025-03-01', '2026-09-30', 2);
    END;

    -- 6.2. Nạp bản ghi ĐANG MỞ (NgayKetThuc IS NULL) cho toàn bộ nhân sự chưa có bản ghi mở
    INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
    SELECT 
        ns.MaNV,
        ns.MaCN_HienTai,
        CASE 
            WHEN ns.MaNV = 15 THEN '2026-10-15'
            WHEN ns.MaNV = 16 THEN '2026-10-15'
            WHEN ns.MaNV = 17 THEN '2026-10-01'
            ELSE ns.NgayVaoLam
        END AS NgayBatDau,
        NULL AS NgayKetThuc,
        CASE WHEN ns.MaCN_HienTai <= 6 THEN 1 ELSE 2 END AS MaNV_Duyet
    FROM dbo.NHAN_SU ns
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN ls 
        WHERE ls.MaNV = ns.MaNV AND ls.NgayKetThuc IS NULL
    );

    -- =============================================================================================
    -- BƯỚC 7: NẠP CHÍNH SÁCH HOA HỒNG GIẢNG DẠY (CHINH_SACH_HOA_HONG)
    -- Quy chuẩn: LoaiGoi = 'GoiPT', TyLeHoaHong = 10.00%, DonGia = NULL, NgayHieuLuc = '2025-01-01'
    -- Đảm bảo toàn bộ 12 chi nhánh có chính sách hiệu lực và KHÔNG CHỒNG LẤN mốc thời gian (RB-TUP-07).
    -- =============================================================================================
    PRINT N'--> 7. Nạp chính sách hoa hồng 12 chi nhánh (CHINH_SACH_HOA_HONG)...';

    SET @cn_idx = 1;
    WHILE @cn_idx <= 12
    BEGIN
        -- 7.1. Chính sách lịch sử năm 2024 (Đã hết hiệu lực ngày 2024-12-31)
        IF NOT EXISTS (
            SELECT 1 FROM dbo.CHINH_SACH_HOA_HONG 
            WHERE MaCN = @cn_idx AND LoaiGoi = N'GoiPT' AND NgayHieuLuc = '2024-01-01'
        )
        BEGIN
            INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
            VALUES (@cn_idx, N'GoiPT', NULL, 8.00, '2024-01-01', '2024-12-31', 1, N'HetHieuLuc');
        END;

        -- 7.2. Chính sách hiện hành từ 2025-01-01 (Đang có hiệu lực: NgayHetHieuLuc IS NULL)
        IF NOT EXISTS (
            SELECT 1 FROM dbo.CHINH_SACH_HOA_HONG 
            WHERE MaCN = @cn_idx AND LoaiGoi = N'GoiPT' AND TrangThai = N'HieuLuc'
        )
        BEGIN
            INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
            VALUES (@cn_idx, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc');
        END;

        SET @cn_idx = @cn_idx + 1;
    END;

    COMMIT TRANSACTION;
    PRINT N'================================================================================';
    PRINT N'  HOÀN TẤT SINH DỮ LIỆU PHÂN HỆ CHI NHÁNH, ĐIỀU CHUYỂN & HOA HỒNG (TASK 9)!';
    PRINT N'================================================================================';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    DECLARE @Err NVARCHAR(4000) = ERROR_MESSAGE();
    PRINT N'[LỖI SINH DỮ LIỆU] ' + @Err;
    THROW;
END CATCH;
GO
