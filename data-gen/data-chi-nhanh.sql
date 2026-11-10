/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    PHÂN HỆ: CƠ CẤU CHI NHÁNH, NHÂN SỰ, THIẾT BỊ VÀ BÁO CÁO (PHÂN HỆ 1 & 4)
    File: data-gen/data-chi-nhanh.sql
    Tác giả: Châu Phụng Mỹ - MSSV: 24127453
    Hệ QTCSDL: Microsoft SQL Server 2022 (T-SQL)
    Mục tiêu:
      - Sinh dữ liệu mẫu chuẩn hóa, hợp lệ và bảo đảm 100% tính toàn vẹn tham chiếu (PK-FK).
      - Cung cấp dữ liệu nền tảng làm tiền đề chạy thử các kịch bản nghiệp vụ toàn hệ thống:
          + KB1 (Huy): Check-in tự động cổng QR qua danh mục THIET_BI (ThietBiCong).
          + KB2 (Vỹ): Đặt lịch tập PT 1-1 qua thực thể HUAN_LUYEN_VIEN.
          + KB3 (Quyên): Lập hóa đơn và thanh toán bán lẻ qua nhân viên LeTan / Sales.
          + KB4 (Mỹ): Điều chuyển PT giữa chi nhánh và hạch toán hoa hồng theo mốc thời gian (SCD Type 2).
          + KB5 & KB8 (Mỹ): Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu 12 chi nhánh.
          + KB6 (Huy): Đặt và thực hiện lịch hẹn Spa qua KY_THUAT_VIEN.
====================================================================================================
*/

USE FitLifeHubDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

PRINT N'================================================================================';
PRINT N'  BẮT ĐẦU NẠP DỮ LIỆU PHÂN HỆ CHI NHÁNH, NHÂN SỰ & THIẾT BỊ (FITLIFE HUB)';
PRINT N'================================================================================';
GO

BEGIN TRY
    BEGIN TRANSACTION;

    -- =============================================================================================
    -- BƯỚC 1: CHÈN DANH MỤC CHỨC VỤ BIÊN CHẾ (CHUC_VU)
    -- Danh mục gồm 6 vai trò chính trong toàn chuỗi FitLife Hub.
    -- Hệ số lương (HeSoLuong) >= 1.0 phản ánh mức phụ cấp trách nhiệm theo từng vị trí.
    -- =============================================================================================
    PRINT N'--> 1. Đang nạp danh mục chức vụ (CHUC_VU)...';

    SET IDENTITY_INSERT dbo.CHUC_VU ON;

    INSERT INTO dbo.CHUC_VU (MaChucVu, TenCV, HeSoLuong)
    VALUES
        (1, N'GiamDoc',          3.00), -- Ban Giám đốc điều hành chuỗi
        (2, N'QuanLy',           2.00), -- Quản lý phụ trách cơ sở chi nhánh
        (3, N'PT',               1.50), -- Huấn luyện viên cá nhân (Personal Trainer)
        (4, N'KTV_Spa',          1.20), -- Kỹ thuật viên trị liệu Spa / Sauna
        (5, N'LeTan',            1.00), -- Lễ tân tiếp đón, soát vé và thu ngân
        (6, N'NhanVienBanHang',  1.10); -- Chuyên viên tư vấn và phát triển hội viên

    SET IDENTITY_INSERT dbo.CHUC_VU OFF;
    PRINT N'    [OK] Đã chèn thành công 6 chức vụ biên chế.';

    -- =============================================================================================
    -- BƯỚC 2: CHÈN MẠNG LƯỚI 12 CHI NHÁNH PHÒNG TẬP (CHI_NHANH)
    -- Mạng lưới gồm 12 cơ sở cao cấp tại TP.HCM (CN1-CN6) và Hà Nội (CN7-CN12).
    -- Giờ mở cửa: 06:00, Giờ đóng cửa: 22:00, Sức chứa: 600 người, Trạng thái: HoatDong.
    -- =============================================================================================
    PRINT N'--> 2. Đang nạp mạng lưới 12 chi nhánh (CHI_NHANH)...';

    SET IDENTITY_INSERT dbo.CHI_NHANH ON;

    INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
    VALUES
        (1,  N'FitLife Hub Bến Nghé - Quận 1',     N'02 Bến Nghé, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',                             '02838221001', '06:00', '22:00', 600, N'HoatDong'),
        (2,  N'FitLife Hub Thảo Điền - Thủ Đức',    N'12 Quốc Hương, Phường Thảo Điền, TP. Thủ Đức, TP. Hồ Chí Minh',                     '02838221002', '06:00', '22:00', 600, N'HoatDong'),
        (3,  N'FitLife Hub Landmark 81',           N'Tầng 3 Landmark 81, 208 Nguyễn Hữu Cảnh, Phường 22, Bình Thạnh, TP. Hồ Chí Minh',  '02838221003', '06:00', '22:00', 600, N'HoatDong'),
        (4,  N'FitLife Hub Phú Mỹ Hưng - Quận 7',   N'101 Tôn Dật Tiên, Phường Tân Phú, Quận 7, TP. Hồ Chí Minh',                        '02838221004', '06:00', '22:00', 600, N'HoatDong'),
        (5,  N'FitLife Hub Cộng Hòa - Tân Bình',    N'15 Cộng Hòa, Phường 4, Quận Tân Bình, TP. Hồ Chí Minh',                             '02838221005', '06:00', '22:00', 600, N'HoatDong'),
        (6,  N'FitLife Hub Vạn Hạnh - Quận 10',     N'11 Sư Vạn Hạnh, Phường 12, Quận 10, TP. Hồ Chí Minh',                               '02838221006', '06:00', '22:00', 600, N'HoatDong'),
        (7,  N'FitLife Hub Tràng Tiền - Hoàn Kiếm', N'45 Tràng Tiền, Phường Tràng Tiền, Quận Hoàn Kiếm, Hà Nội',                          '02438221007', '06:00', '22:00', 600, N'HoatDong'),
        (8,  N'FitLife Hub Liễu Giai - Ba Đình',    N'29 Liễu Giai, Phường Ngọc Khánh, Quận Ba Đình, Hà Nội',                             '02438221008', '06:00', '22:00', 600, N'HoatDong'),
        (9,  N'FitLife Hub Duy Tân - Cầu Giấy',     N'72 Duy Tân, Phường Dịch Vọng Hậu, Quận Cầu Giấy, Hà Nội',                           '02438221009', '06:00', '22:00', 600, N'HoatDong'),
        (10, N'FitLife Hub Xuân Diệu - Tây Hồ',     N'58 Xuân Diệu, Phường Quảng An, Quận Tây Hồ, Hà Nội',                                '02438221010', '06:00', '22:00', 600, N'HoatDong'),
        (11, N'FitLife Hub Quang Trung - Hà Đông',  N'108 Quang Trung, Phường Quang Trung, Quận Hà Đông, Hà Nội',                         '02438221011', '06:00', '22:00', 600, N'HoatDong'),
        (12, N'FitLife Hub Thái Hà - Đống Đa',      N'88 Thái Hà, Phường Trung Liệt, Quận Đống Đa, Hà Nội',                               '02438221012', '06:00', '22:00', 600, N'HoatDong');

    SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
    PRINT N'    [OK] Đã chèn thành công 12 chi nhánh chuẩn hóa.';

    -- =============================================================================================
    -- BƯỚC 3: CHÈN TIỆN ÍCH DỊCH VỤ TẠI CHI NHÁNH (DICH_VU_CHI_NHANH)
    -- Mỗi chi nhánh trang bị 4 phân khu tiện ích cốt lõi: Gym, Yoga Studio, Sauna, Bể sục.
    -- =============================================================================================
    PRINT N'--> 3. Đang nạp danh mục tiện ích chi nhánh (DICH_VU_CHI_NHANH)...';

    SET IDENTITY_INSERT dbo.DICH_VU_CHI_NHANH ON;

    INSERT INTO dbo.DICH_VU_CHI_NHANH (MaDVCN, MaCN, TenDichVu, TrangThai)
    VALUES
        (1,  1,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (2,  1,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (3,  1,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (4,  1,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (5,  2,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (6,  2,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (7,  2,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (8,  2,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (9,  3,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (10, 3,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (11, 3,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (12, 3,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (13, 4,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (14, 4,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (15, 4,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (16, 4,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (17, 5,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (18, 5,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (19, 5,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (20, 5,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (21, 6,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (22, 6,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (23, 6,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (24, 6,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (25, 7,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (26, 7,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (27, 7,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (28, 7,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (29, 8,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (30, 8,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (31, 8,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (32, 8,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (33, 9,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (34, 9,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (35, 9,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (36, 9,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (37, 10, N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (38, 10, N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (39, 10, N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (40, 10, N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (41, 11, N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (42, 11, N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (43, 11, N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (44, 11, N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (45, 12, N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (46, 12, N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (47, 12, N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (48, 12, N'Bể sục Jacuzzi Thủy lực',          N'HoatDong');

    SET IDENTITY_INSERT dbo.DICH_VU_CHI_NHANH OFF;
    PRINT N'    [OK] Đã chèn thành công 48 tiện ích dịch vụ cho 12 chi nhánh.';

    -- =============================================================================================
    -- BƯỚC 4: CHÈN HỒ SƠ NHÂN SỰ TOÀN CHUỖI (NHAN_SU)
    -- Quy mô: Đúng 60 nhân sự toàn chuỗi với đầy đủ 6 vai trò:
    --   - MaNV 01 - 02: Ban Giám đốc (GiamDoc, MaChucVu=1). Trụ sở đặt tại CN1.
    --   - MaNV 03 - 14: Quản lý chi nhánh (QuanLy, MaChucVu=2). Phụ trách 12 chi nhánh.
    --   - MaNV 15 - 36: Huấn luyện viên cá nhân (PT, MaChucVu=3). Gồm 22 PT.
    --                   (Lưu ý: MaNV 15, 16, 17 được chuẩn bị sẵn cho kịch bản điều chuyển giữa tháng).
    --   - MaNV 37 - 48: Kỹ thuật viên Spa (KTV_Spa, MaChucVu=4). Phân bổ 12 KTV cho 12 chi nhánh.
    --   - MaNV 49 - 54: Lễ tân / Thu ngân (LeTan, MaChucVu=5). Gồm 6 nhân sự.
    --   - MaNV 55 - 60: Chuyên viên tư vấn bán hàng (NhanVienBanHang, MaChucVu=6). Gồm 6 nhân sự.
    -- Bảo đảm ràng buộc: Sdt và CCCD duy nhất (UNIQUE), LuongCoBan > 0, GioiTinh hợp lệ.
    -- Cột phi chuẩn hóa MaCN_HienTai khớp 100% với chi nhánh đang công tác ở Bước 6.
    -- =============================================================================================
    PRINT N'--> 4. Đang nạp hồ sơ 60 nhân sự toàn chuỗi (NHAN_SU)...';

    SET IDENTITY_INSERT dbo.NHAN_SU ON;

    INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
    VALUES
        -- --- 1. BAN GIÁM ĐỐC (MaChucVu = 1, Gắn trụ sở chính tại CN1 - BR-STAFF01) ---
        (1,  N'Nguyễn Thế Anh',    '1980-05-12', N'Nam', '0903000001', 'theanh.nguyen@fitlifehub.vn', '079080000001', 1, 1,  50000000.00, '2024-01-01'),
        (2,  N'Trần Thị Mai Lan',  '1983-11-20', N'Nữ',  '0903000002', 'mailan.tran@fitlifehub.vn',  '079183000002', 1, 1,  45000000.00, '2024-01-01'),

        -- --- 2. QUẢN LÝ CHI NHÁNH (MaChucVu = 2, Mỗi người phụ trách đúng 1 chi nhánh CN1 - CN12) ---
        (3,  N'Lê Hoàng Nam',      '1988-03-15', N'Nam', '0903000003', 'hoangnam.le@fitlifehub.vn',   '079088000003', 2, 1,  25000000.00, '2024-02-01'),
        (4,  N'Phạm Minh Đức',     '1987-07-22', N'Nam', '0903000004', 'minhduc.pham@fitlifehub.vn',  '079087000004', 2, 2,  25000000.00, '2024-02-01'),
        (5,  N'Hoàng Thu Trang',   '1990-09-10', N'Nữ',  '0903000005', 'thutrang.hoang@fitlifehub.vn', '079190000005', 2, 3,  25000000.00, '2024-02-01'),
        (6,  N'Đặng Tuấn Kiệt',    '1989-12-05', N'Nam', '0903000006', 'tuankiet.dang@fitlifehub.vn',  '079089000006', 2, 4,  25000000.00, '2024-02-01'),
        (7,  N'Vũ Thị Bích Ngọc',  '1991-04-18', N'Nữ',  '0903000007', 'bichngoc.vu@fitlifehub.vn',   '079191000007', 2, 5,  24000000.00, '2024-02-01'),
        (8,  N'Ngô Quốc Bảo',      '1986-08-30', N'Nam', '0903000008', 'quocbao.ngo@fitlifehub.vn',   '079086000008', 2, 6,  25000000.00, '2024-02-01'),
        (9,  N'Bùi Thanh Sơn',     '1985-01-25', N'Nam', '0903000009', 'thanhson.bui@fitlifehub.vn',  '001085000009', 2, 7,  26000000.00, '2024-02-01'),
        (10, N'Đỗ Phương Thảo',    '1992-06-14', N'Nữ',  '0903000010', 'phuongthao.do@fitlifehub.vn', '001192000010', 2, 8,  25000000.00, '2024-02-01'),
        (11, N'Dương Quang Huy',   '1989-10-19', N'Nam', '0903000011', 'quanghuy.duong@fitlifehub.vn','001089000011', 2, 9,  24000000.00, '2024-02-01'),
        (12, N'Lý Hải Yến',        '1991-02-28', N'Nữ',  '0903000012', 'haiyen.ly@fitlifehub.vn',    '001191000012', 2, 10, 24000000.00, '2024-02-01'),
        (13, N'Trịnh Công Minh',   '1987-11-12', N'Nam', '0903000013', 'congminh.trinh@fitlifehub.vn','001087000013', 2, 11, 24000000.00, '2024-02-01'),
        (14, N'Mai Thảo My',       '1993-05-09', N'Nữ',  '0903000014', 'thaomy.mai@fitlifehub.vn',    '001193000014', 2, 12, 24000000.00, '2024-02-01'),

        -- --- 3. HUẤN LUYỆN VIÊN CÁ NHÂN PT (MaChucVu = 3, 22 PT) ---
        -- PT 15: Điều chuyển CN1 -> CN2 ngày 15/10/2026 => Hiện tại công tác tại CN2
        (15, N'Lê Huấn Luyện',     '1992-04-12', N'Nam', '0903000015', 'huanluyen.le@fitlifehub.vn',  '079092000015', 3, 2,  18000000.00, '2025-01-15'),
        -- PT 16: Điều chuyển CN3 -> CN4 ngày 15/10/2026 => Hiện tại công tác tại CN4
        (16, N'Trần Thể Hình',     '1993-08-25', N'Nam', '0903000016', 'thehinh.tran@fitlifehub.vn',   '079093000016', 3, 4,  16000000.00, '2025-06-01'),
        -- PT 17: Điều chuyển CN7 -> CN8 ngày 01/10/2026 => Hiện tại công tác tại CN8
        (17, N'Nguyễn Cường Tráng','1994-02-18', N'Nam', '0903000017', 'cuongtrang.nguyen@fitlifehub.vn','001094000017', 3, 8, 16000000.00, '2025-03-01'),
        -- Các PT khác phân bổ trên toàn hệ thống
        (18, N'Võ Văn Thắng',      '1990-10-05', N'Nam', '0903000018', 'vanthang.vo@fitlifehub.vn',    '079090000018', 3, 1,  18000000.00, '2024-03-01'),
        (19, N'Phan Đình Khang',   '1995-12-14', N'Nam', '0903000019', 'dinhkhang.phan@fitlifehub.vn', '079095000019', 3, 2,  15000000.00, '2024-04-01'),
        (20, N'Lâm Quốc Trọng',    '1996-03-21', N'Nam', '0903000020', 'quoctrong.lam@fitlifehub.vn',  '079096000020', 3, 3,  14000000.00, '2024-05-10'),
        (21, N'Tạ Tuấn Anh',       '1991-07-30', N'Nam', '0903000021', 'tuananh.ta@fitlifehub.vn',     '079091000021', 3, 4,  16000000.00, '2024-03-15'),
        (22, N'Trương Gia Huy',    '1997-09-08', N'Nam', '0903000022', 'giahuy.truong@fitlifehub.vn',  '079097000022', 3, 5,  13000000.00, '2024-06-01'),
        (23, N'Đoàn Nhật Minh',    '1993-11-17', N'Nam', '0903000023', 'nhatminh.doan@fitlifehub.vn',  '079093000023', 3, 5,  15000000.00, '2024-04-15'),
        (24, N'Cao Văn Hùng',      '1995-05-24', N'Nam', '0903000024', 'vanhung.cao@fitlifehub.vn',    '079095000024', 3, 6,  14000000.00, '2024-07-01'),
        (25, N'Đinh Tiến Đạt',     '1989-01-19', N'Nam', '0903000025', 'tiendat.dinh@fitlifehub.vn',   '079089000025', 3, 6,  18000000.00, '2024-02-15'),
        (26, N'Hà Trọng Nghĩa',    '1992-06-11', N'Nam', '0903000026', 'trongnghia.ha@fitlifehub.vn',  '001092000026', 3, 7,  16000000.00, '2024-03-01'),
        (27, N'Mai Bá Tùng',       '1996-08-03', N'Nam', '0903000027', 'batung.mai@fitlifehub.vn',      '001096000027', 3, 8,  13500000.00, '2024-08-01'),
        (28, N'Vũ Đình Long',      '1991-10-27', N'Nam', '0903000028', 'dinhlong.vu@fitlifehub.vn',    '001091000028', 3, 9,  16000000.00, '2024-03-10'),
        (29, N'Nguyễn Hữu Tài',    '1997-01-14', N'Nam', '0903000029', 'huutai.nguyen@fitlifehub.vn',  '001097000029', 3, 9,  13000000.00, '2024-09-01'),
        (30, N'Trần Khắc Tiệp',    '1988-04-09', N'Nam', '0903000030', 'khactiep.tran@fitlifehub.vn',  '001088000030', 3, 10, 18000000.00, '2024-02-20'),
        (31, N'Lê Tấn Đạt',        '1996-12-02', N'Nam', '0903000031', 'tandat.le@fitlifehub.vn',      '001096000031', 3, 10, 13500000.00, '2024-07-15'),
        (32, N'Chu Văn An',        '1993-03-16', N'Nam', '0903000032', 'vanan.chu@fitlifehub.vn',      '001093000032', 3, 11, 15500000.00, '2024-04-10'),
        (33, N'Phùng Thế Vinh',    '1998-07-29', N'Nam', '0903000033', 'thevinh.phung@fitlifehub.vn',  '001098000033', 3, 11, 13000000.00, '2024-10-01'),
        (34, N'Đào Đức Thịnh',     '1992-09-15', N'Nam', '0903000034', 'ducthinh.dao@fitlifehub.vn',   '001092000034', 3, 12, 16000000.00, '2024-03-01'),
        (35, N'Lương Hoài Nam',    '1995-11-23', N'Nam', '0903000035', 'hoainam.luong@fitlifehub.vn',  '001095000035', 3, 12, 14000000.00, '2024-06-20'),
        (36, N'Huỳnh Kiến Quốc',   '1994-06-07', N'Nam', '0903000036', 'kienquoc.huynh@fitlifehub.vn', '079094000036', 3, 1,  15000000.00, '2024-05-01'),

        -- --- 4. KỸ THUẬT VIÊN SPA (MaChucVu = 4, 12 KTV, mỗi chi nhánh 1 KTV từ CN1 - CN12) ---
        (37, N'Hoàng Thúy Vy',     '1996-05-18', N'Nữ',  '0903000037', 'thuyvy.hoang@fitlifehub.vn',   '079196000037', 4, 1,  12000000.00, '2024-03-01'),
        (38, N'Nguyễn Diệu Linh',  '1997-08-22', N'Nữ',  '0903000038', 'dieulinh.nguyen@fitlifehub.vn','079197000038', 4, 2,  11500000.00, '2024-03-15'),
        (39, N'Đặng Thùy Dương',   '1995-12-09', N'Nữ',  '0903000039', 'thuyduong.dang@fitlifehub.vn', '079195000039', 4, 3,  12500000.00, '2024-03-01'),
        (40, N'Vũ Cẩm Tú',         '1998-02-14', N'Nữ',  '0903000040', 'camtu.vu@fitlifehub.vn',       '079198000040', 4, 4,  11000000.00, '2024-04-01'),
        (41, N'Trần Ngọc Ánh',     '1994-10-31', N'Nữ',  '0903000041', 'ngocanh.tran@fitlifehub.vn',   '079194000041', 4, 5,  13000000.00, '2024-02-15'),
        (42, N'Bùi Hồng Hạnh',     '1996-07-04', N'Nữ',  '0903000042', 'honghanh.bui@fitlifehub.vn',   '079196000042', 4, 6,  11500000.00, '2024-05-01'),
        (43, N'Lê Thu Thảo',       '1995-09-17', N'Nữ',  '0903000043', 'thuthao.le@fitlifehub.vn',     '001195000043', 4, 7,  12500000.00, '2024-03-01'),
        (44, N'Phạm Thanh Vân',    '1997-04-26', N'Nữ',  '0903000044', 'thanhvan.pham@fitlifehub.vn',  '001197000044', 4, 8,  11500000.00, '2024-04-10'),
        (45, N'Đỗ Quỳnh Như',      '1999-01-11', N'Nữ',  '0903000045', 'quynhnhu.do@fitlifehub.vn',    '001199000045', 4, 9,  11000000.00, '2024-06-01'),
        (46, N'Mai Diễm My',       '1994-03-28', N'Nữ',  '0903000046', 'diemmy.mai@fitlifehub.vn',     '001194000046', 4, 10, 13000000.00, '2024-02-20'),
        (47, N'Trịnh Thúy Nga',    '1996-11-05', N'Nữ',  '0903000047', 'thuynga.trinh@fitlifehub.vn',  '001196000047', 4, 11, 11500000.00, '2024-05-15'),
        (48, N'Hồ Minh Châu',      '1998-06-19', N'Nữ',  '0903000048', 'minhchau.ho@fitlifehub.vn',    '001198000048', 4, 12, 11000000.00, '2024-07-01'),

        -- --- 5. LỄ TÂN / THU NGÂN (MaChucVu = 5, 6 Lễ tân) ---
        (49, N'Nguyễn Thị Ngọc Trâm','2000-08-15', N'Nữ', '0903000049', 'ngoctram.nguyen@fitlifehub.vn','079100000049', 5, 1,   9000000.00, '2024-03-01'),
        (50, N'Trần Thu Hà',       '2001-02-20', N'Nữ',  '0903000050', 'thuha.tran@fitlifehub.vn',     '079101000050', 5, 2,   9000000.00, '2024-03-10'),
        (51, N'Lê Thanh Mai',      '1999-11-12', N'Nữ',  '0903000051', 'thanhmai.le@fitlifehub.vn',    '079199000051', 5, 3,   9500000.00, '2024-02-15'),
        (52, N'Phạm Phương Linh',  '2000-04-05', N'Nữ',  '0903000052', 'phuonglinh.pham@fitlifehub.vn','001100000052', 5, 7,   9000000.00, '2024-03-01'),
        (53, N'Hoàng Khánh Ly',    '2001-09-18', N'Nữ',  '0903000053', 'khanhly.hoang@fitlifehub.vn',  '001101000053', 5, 8,   9000000.00, '2024-04-01'),
        (54, N'Vũ Thảo Nguyên',    '1998-12-30', N'Nữ',  '0903000054', 'thaonguyen.vu@fitlifehub.vn',  '001198000054', 5, 9,   9500000.00, '2024-02-20'),

        -- --- 6. CHUYÊN VIÊN TƯ VẤN BÁN HÀNG SALES (MaChucVu = 6, 6 Sales) ---
        (55, N'Nguyễn Văn Hưng',   '1996-01-25', N'Nam', '0903000055', 'vanhung.nguyen@fitlifehub.vn', '079096000055', 6, 1,  10000000.00, '2024-03-01'),
        (56, N'Trần Bảo Long',     '1997-07-14', N'Nam', '0903000056', 'baolong.tran@fitlifehub.vn',   '079097000056', 6, 2,  10000000.00, '2024-03-15'),
        (57, N'Phạm Hải Đăng',     '1995-10-08', N'Nam', '0903000057', 'haidang.pham@fitlifehub.vn',   '079095000057', 6, 3,  10500000.00, '2024-02-15'),
        (58, N'Lê Quốc Trung',     '1998-03-19', N'Nam', '0903000058', 'quoctrung.le@fitlifehub.vn',   '001098000058', 6, 7,  10000000.00, '2024-03-01'),
        (59, N'Đỗ Hoàng Bách',     '1996-06-22', N'Nam', '0903000059', 'hoangbach.do@fitlifehub.vn',   '001096000059', 6, 8,  10000000.00, '2024-04-01'),
        (60, N'Hoàng Văn Thái',    '1994-09-03', N'Nam', '0903000060', 'vanthai.hoang@fitlifehub.vn',  '001094000060', 6, 9,  10500000.00, '2024-02-20');

    SET IDENTITY_INSERT dbo.NHAN_SU OFF;
    PRINT N'    [OK] Đã chèn thành công 60 hồ sơ nhân sự chuẩn hóa.';

    -- =============================================================================================
    -- BƯỚC 5: CHÈN NHẬT KÝ CÔNG TÁC & LỊCH SỬ ĐIỀU CHUYỂN (LICH_SU_DIEU_CHUYEN - SCD Type 2)
    -- Quy tắc bất biến:
    --   - Mỗi nhân sự có ĐÚNG 1 bản ghi đang mở (NgayKetThuc IS NULL), khớp 100% với MaCN_HienTai
    --     trong bảng NHAN_SU (Thỏa mãn Filtered Unique Index IX_LICH_SU_DIEU_CHUYEN_DangMo).
    --   - MaNV_Duyet: Là MaNV của Ban Giám đốc (MaNV 1, 2) hoặc Quản lý chi nhánh (MaNV 3 - 14).
    -- Kịch bản kiểm thử điều chuyển giữa tháng (KB4):
    --   - PT 15: Công tác tại CN1 (2025-01-15 -> 2026-10-14); Từ 2026-10-15 chuyển sang CN2 (mở).
    --   - PT 16: Công tác tại CN3 (2025-06-01 -> 2026-10-14); Từ 2026-10-15 chuyển sang CN4 (mở).
    --   - PT 17: Công tác tại CN7 (2025-03-01 -> 2026-09-30); Từ 2026-10-01 chuyển sang CN8 (mở).
    --   - 57 nhân sự còn lại: Đúng 1 bản ghi công tác liên tục từ NgayVaoLam tại MaCN_HienTai.
    -- =============================================================================================
    PRINT N'--> 5. Đang nạp lịch sử công tác & điều chuyển (LICH_SU_DIEU_CHUYEN)...';

    SET IDENTITY_INSERT dbo.LICH_SU_DIEU_CHUYEN ON;

    -- 5.1. Ba bản ghi lịch sử ĐÃ ĐÓNG (NgayKetThuc IS NOT NULL) phục vụ test kịch bản điều chuyển KB4
    INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaDieuChuyen, MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
    VALUES
        (1, 15, 1, '2025-01-15', '2026-10-14', 1), -- PT Lê Huấn Luyện từng công tác tại CN1 (Bến Nghé)
        (2, 16, 3, '2025-06-01', '2026-10-14', 1), -- PT Trần Thể Hình từng công tác tại CN3 (Landmark 81)
        (3, 17, 7, '2025-03-01', '2026-09-30', 2); -- PT Nguyễn Cường Tráng từng công tác tại CN7 (Hoàn Kiếm)

    -- 5.2. Đúng 60 bản ghi ĐANG MỞ (NgayKetThuc IS NULL) đại diện cho chi nhánh công tác hiện tại của 60 nhân sự
    --      Khớp 100% với NHAN_SU.MaCN_HienTai
    INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaDieuChuyen, MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
    VALUES
        -- Ban Giám đốc (Gắn CN1)
        (4,  1,  1,  '2024-01-01', NULL, 1),
        (5,  2,  1,  '2024-01-01', NULL, 1),

        -- Quản lý 12 chi nhánh (Mỗi người gắn với đúng chi nhánh cơ sở của mình)
        (6,  3,  1,  '2024-02-01', NULL, 1),
        (7,  4,  2,  '2024-02-01', NULL, 1),
        (8,  5,  3,  '2024-02-01', NULL, 1),
        (9,  6,  4,  '2024-02-01', NULL, 1),
        (10, 7,  5,  '2024-02-01', NULL, 1),
        (11, 8,  6,  '2024-02-01', NULL, 1),
        (12, 9,  7,  '2024-02-01', NULL, 2),
        (13, 10, 8,  '2024-02-01', NULL, 2),
        (14, 11, 9,  '2024-02-01', NULL, 2),
        (15, 12, 10, '2024-02-01', NULL, 2),
        (16, 13, 11, '2024-02-01', NULL, 2),
        (17, 14, 12, '2024-02-01', NULL, 2),

        -- 3 PT có lịch sử điều chuyển (Bản ghi mới đang mở tại chi nhánh tiếp nhận)
        (18, 15, 2,  '2026-10-15', NULL, 1), -- Chuyển đến CN2 (Thảo Điền) từ ngày 15/10/2026
        (19, 16, 4,  '2026-10-15', NULL, 1), -- Chuyển đến CN4 (Phú Mỹ Hưng) từ ngày 15/10/2026
        (20, 17, 8,  '2026-10-01', NULL, 2), -- Chuyển đến CN8 (Liễu Giai) từ ngày 01/10/2026

        -- 19 PT còn lại (Công tác liên tục tại cơ sở hiện tại)
        (21, 18, 1,  '2024-03-01', NULL, 1),
        (22, 19, 2,  '2024-04-01', NULL, 1),
        (23, 20, 3,  '2024-05-10', NULL, 1),
        (24, 21, 4,  '2024-03-15', NULL, 1),
        (25, 22, 5,  '2024-06-01', NULL, 1),
        (26, 23, 5,  '2024-04-15', NULL, 1),
        (27, 24, 6,  '2024-07-01', NULL, 1),
        (28, 25, 6,  '2024-02-15', NULL, 1),
        (29, 26, 7,  '2024-03-01', NULL, 2),
        (30, 27, 8,  '2024-08-01', NULL, 2),
        (31, 28, 9,  '2024-03-10', NULL, 2),
        (32, 29, 9,  '2024-09-01', NULL, 2),
        (33, 30, 10, '2024-02-20', NULL, 2),
        (34, 31, 10, '2024-07-15', NULL, 2),
        (35, 32, 11, '2024-04-10', NULL, 2),
        (36, 33, 11, '2024-10-01', NULL, 2),
        (37, 34, 12, '2024-03-01', NULL, 2),
        (38, 35, 12, '2024-06-20', NULL, 2),
        (39, 36, 1,  '2024-05-01', NULL, 1),

        -- 12 Kỹ thuật viên Spa (Mỗi KTV gắn với 1 chi nhánh từ CN1 - CN12)
        (40, 37, 1,  '2024-03-01', NULL, 3),
        (41, 38, 2,  '2024-03-15', NULL, 4),
        (42, 39, 3,  '2024-03-01', NULL, 5),
        (43, 40, 4,  '2024-04-01', NULL, 6),
        (44, 41, 5,  '2024-02-15', NULL, 7),
        (45, 42, 6,  '2024-05-01', NULL, 8),
        (46, 43, 7,  '2024-03-01', NULL, 9),
        (47, 44, 8,  '2024-04-10', NULL, 10),
        (48, 45, 9,  '2024-06-01', NULL, 11),
        (49, 46, 10, '2024-02-20', NULL, 12),
        (50, 47, 11, '2024-05-15', NULL, 13),
        (51, 48, 12, '2024-07-01', NULL, 14),

        -- 6 Lễ tân
        (52, 49, 1,  '2024-03-01', NULL, 3),
        (53, 50, 2,  '2024-03-10', NULL, 4),
        (54, 51, 3,  '2024-02-15', NULL, 5),
        (55, 52, 7,  '2024-03-01', NULL, 9),
        (56, 53, 8,  '2024-04-01', NULL, 10),
        (57, 54, 9,  '2024-02-20', NULL, 11),

        -- 6 Chuyên viên bán hàng
        (58, 55, 1,  '2024-03-01', NULL, 3),
        (59, 56, 2,  '2024-03-15', NULL, 4),
        (60, 57, 3,  '2024-02-15', NULL, 5),
        (61, 58, 7,  '2024-03-01', NULL, 9),
        (62, 59, 8,  '2024-04-01', NULL, 10),
        (63, 60, 9,  '2024-02-20', NULL, 11);

    SET IDENTITY_INSERT dbo.LICH_SU_DIEU_CHUYEN OFF;
    PRINT N'    [OK] Đã chèn thành công 63 bản ghi lịch sử điều chuyển (3 bản ghi cũ, 60 bản ghi đang mở).';

    -- =============================================================================================
    -- BƯỚC 6: CHÈN CHÍNH SÁCH HOA HỒNG GIẢNG DẠY THEO CHI NHÁNH (CHINH_SACH_HOA_HONG)
    -- Quy chuẩn thiết kế (BR-STAFF05 & mục 4.1.4 Bảng 38):
    --   - TyLeHoaHong = 10.00 (10%), DonGia IS NULL (không dùng đơn giá tiền mặt cố định).
    --   - Do Ban Giám đốc phê duyệt (MaNV_Duyet = 1).
    --   - Thiết lập khung chính sách có hiệu lực từ 2025-01-01 cho toàn bộ 12 chi nhánh.
    -- Phục vụ chạy thử kịch bản tính hoa hồng PT theo mốc thời gian (KB4).
    -- =============================================================================================
    PRINT N'--> 6. Đang nạp khung chính sách hoa hồng 12 chi nhánh (CHINH_SACH_HOA_HONG)...';

    SET IDENTITY_INSERT dbo.CHINH_SACH_HOA_HONG ON;

    INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaChinhSach, MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
    VALUES
        (1,  1,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (2,  2,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (3,  3,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (4,  4,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (5,  5,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (6,  6,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (7,  7,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (8,  8,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (9,  9,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (10, 10, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (11, 11, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (12, 12, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc');

    SET IDENTITY_INSERT dbo.CHINH_SACH_HOA_HONG OFF;
    PRINT N'    [OK] Đã chèn thành công 12 chính sách hoa hồng cho 12 chi nhánh.';

    -- =============================================================================================
    -- BƯỚC 7: CHÈN TRANG THIẾT BỊ PHÒNG TẬP & CỔNG KIỂM SOÁT (THIET_BI)
    -- Quy mô: 120 thiết bị trên 12 chi nhánh (10 thiết bị / chi nhánh).
    -- Yêu cầu cốt lõi phục vụ các kịch bản kiểm thử:
    --   - Mỗi chi nhánh có ĐÚNG 3 thiết bị cổng check-in (Loai = N'ThietBiCong', TrangThai = N'DangHoatDong'):
    --       + Cổng QR làn vào 01 (Cửa quay chính)
    --       + Cổng QR làn vào 02 (Cửa quay phụ)
    --       + Cổng quét làn ra 01 (Cửa quay kiểm soát ra)
    --       ==> Tổng cộng 36 cổng check-in đang hoạt động toàn chuỗi để Huy chạy thử kịch bản quét QR (KB1).
    --   - 7 máy tập luyện đa dạng / chi nhánh (Loai = N'MayTap'):
    --       Máy chạy bộ Technogym, xe đạp tĩnh Skillbike, máy trượt tuyết Synchro, khung Smith, giàn cáp,...
    --       Một vài máy tại CN5 và CN11 đặt trạng thái N'BaoTri' để tạo dữ liệu kiểm thử quản lý thiết bị (CN19).
    -- =============================================================================================
    PRINT N'--> 7. Đang nạp danh mục 120 thiết bị phòng tập và cổng check-in (THIET_BI)...';

    SET IDENTITY_INSERT dbo.THIET_BI ON;

    INSERT INTO dbo.THIET_BI (MaThietBi, MaCN, TenThietBi, Loai, TrangThai, NgayBaoTriGanNhat, HanBaoTriTiepTheo)
    VALUES
        -- === CHI NHÁNH 1: FITLIFE HUB BẾN NGHÉ (QUẬN 1) ===
        (1,   1, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (2,   1, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (3,   1, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (4,   1, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (5,   1, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (6,   1, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (7,   1, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (8,   1, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-06-20', '2026-09-20'),
        (9,   1, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-06-20', '2026-09-20'),
        (10,  1, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),

        -- === CHI NHÁNH 2: FITLIFE HUB THẢO ĐIỀN (THỦ ĐỨC) ===
        (11,  2, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (12,  2, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (13,  2, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (14,  2, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (15,  2, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (16,  2, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (17,  2, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (18,  2, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (19,  2, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (20,  2, N'Máy đạp đùi góc nghiêng Leg Press 45',     N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),

        -- === CHI NHÁNH 3: FITLIFE HUB LANDMARK 81 (BÌNH THẠNH) ===
        (21,  3, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (22,  3, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (23,  3, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (24,  3, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (25,  3, N'Máy leo thang Stair Climber Matrix',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (26,  3, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (27,  3, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (28,  3, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (29,  3, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (30,  3, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),

        -- === CHI NHÁNH 4: FITLIFE HUB PHÚ MỸ HƯNG (QUẬN 7) ===
        (31,  4, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (32,  4, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (33,  4, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (34,  4, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (35,  4, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (36,  4, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (37,  4, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (38,  4, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-06-30', '2026-09-30'),
        (39,  4, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-06-30', '2026-09-30'),
        (40,  4, N'Máy đạp đùi góc nghiêng Leg Press 45',     N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),

        -- === CHI NHÁNH 5: FITLIFE HUB CỘNG HÒA (TÂN BÌNH) ===
        (41,  5, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (42,  5, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (43,  5, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (44,  5, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (45,  5, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (46,  5, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (47,  5, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (48,  5, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'BaoTri',       '2026-10-15', '2026-11-30'), -- Thiết bị đang bảo trì để test CN19
        (49,  5, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-05', '2026-10-05'),
        (50,  5, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),

        -- === CHI NHÁNH 6: FITLIFE HUB VẠN HẠNH (QUẬN 10) ===
        (51,  6, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (52,  6, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (53,  6, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (54,  6, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),
        (55,  6, N'Máy leo thang Stair Climber Matrix',       N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),
        (56,  6, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (57,  6, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (58,  6, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (59,  6, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (60,  6, N'Máy đạp đùi góc nghiêng Leg Press 45',     N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),

        -- === CHI NHÁNH 7: FITLIFE HUB TRÀNG TIỀN (HOÀN KIẾM - HÀ NỘI) ===
        (61,  7, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (62,  7, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (63,  7, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (64,  7, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (65,  7, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (66,  7, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (67,  7, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (68,  7, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-06-25', '2026-09-25'),
        (69,  7, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-06-25', '2026-09-25'),
        (70,  7, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),

        -- === CHI NHÁNH 8: FITLIFE HUB LIỄU GIAI (BA ĐÌNH - HÀ NỘI) ===
        (71,  8, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (72,  8, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (73,  8, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (74,  8, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (75,  8, N'Máy leo thang Stair Climber Matrix',       N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (76,  8, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (77,  8, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (78,  8, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (79,  8, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (80,  8, N'Máy đạp đùi góc nghiêng Leg Press 45',     N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),

        -- === CHI NHÁNH 9: FITLIFE HUB DUY TÂN (CẦU GIẤY - HÀ NỘI) ===
        (81,  9, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (82,  9, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (83,  9, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (84,  9, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (85,  9, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (86,  9, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (87,  9, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (88,  9, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (89,  9, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (90,  9, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),

        -- === CHI NHÁNH 10: FITLIFE HUB XUÂN DIỆU (TÂY HỒ - HÀ NỘI) ===
        (91,  10, N'Cổng kiểm soát QR Làn vào 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (92,  10, N'Cổng kiểm soát QR Làn vào 02',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (93,  10, N'Cổng kiểm soát quét Làn ra 01',           N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (94,  10, N'Máy chạy bộ cao cấp Technogym Run Excite',N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (95,  10, N'Máy chạy bộ địa hình Technogym Skillmill',N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (96,  10, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',    N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (97,  10, N'Máy trượt tuyết Synchro Elliptical',      N'MayTap',      N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (98,  10, N'Khung gánh tạ trợ lực Smith Machine',     N'MayTap',      N'DangHoatDong', '2026-06-30', '2026-09-30'),
        (99,  10, N'Giàn tập cáp đa năng Dual Cable Cross',   N'MayTap',      N'DangHoatDong', '2026-06-30', '2026-09-30'),
        (100, 10, N'Máy đạp đùi góc nghiêng Leg Press 45',    N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),

        -- === CHI NHÁNH 11: FITLIFE HUB QUANG TRUNG (HÀ ĐÔNG - HÀ NỘI) ===
        (101, 11, N'Cổng kiểm soát QR Làn vào 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (102, 11, N'Cổng kiểm soát QR Làn vào 02',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (103, 11, N'Cổng kiểm soát quét Làn ra 01',           N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (104, 11, N'Máy chạy bộ cao cấp Technogym Run Excite',N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (105, 11, N'Máy leo thang Stair Climber Matrix',      N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (106, 11, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',    N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (107, 11, N'Máy trượt tuyết Synchro Elliptical',      N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (108, 11, N'Khung gánh tạ trợ lực Smith Machine',     N'MayTap',      N'BaoTri',       '2026-10-20', '2026-12-05'), -- Thiết bị đang bảo trì để test CN19
        (109, 11, N'Giàn tập cáp đa năng Dual Cable Cross',   N'MayTap',      N'DangHoatDong', '2026-07-05', '2026-10-05'),
        (110, 11, N'Máy ép ngực & vai Pec Fly / Rear Delt',   N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),

        -- === CHI NHÁNH 12: FITLIFE HUB THÁI HÀ (ĐỐNG ĐA - HÀ NỘI) ===
        (111, 12, N'Cổng kiểm soát QR Làn vào 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (112, 12, N'Cổng kiểm soát QR Làn vào 02',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (113, 12, N'Cổng kiểm soát quét Làn ra 01',           N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (114, 12, N'Máy chạy bộ cao cấp Technogym Run Excite',N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),
        (115, 12, N'Máy chạy bộ địa hình Technogym Skillmill',N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),
        (116, 12, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',    N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (117, 12, N'Máy trượt tuyết Synchro Elliptical',      N'MayTap',      N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (118, 12, N'Khung gánh tạ trợ lực Smith Machine',     N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (119, 12, N'Giàn tập cáp đa năng Dual Cable Cross',   N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (120, 12, N'Máy đạp đùi góc nghiêng Leg Press 45',    N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20');

    SET IDENTITY_INSERT dbo.THIET_BI OFF;
    PRINT N'    [OK] Đã chèn thành công 120 thiết bị (gồm 36 cổng check-in hoạt động và 84 máy tập).';

    -- =============================================================================================
    -- HOÀN TẤT VÀ XÁC NHẬN TRANSACTION
    -- =============================================================================================
    COMMIT TRANSACTION;

    PRINT N'================================================================================';
    PRINT N'  ĐÃ NẠP TOÀN BỘ DỮ LIỆU PHÂN HỆ CHI NHÁNH & NHÂN SỰ THÀNH CÔNG VÀ AN TOÀN!';
    PRINT N'================================================================================';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT N'*** ĐÃ XẢY RA LỖI TRONG QUÁ TRÌNH NẠP DỮ LIỆU. TRANSACTION ĐÃ ĐƯỢC ROLLBACK! ***';
    THROW;
END CATCH;
GO

-- =================================================================================================
-- PHẦN BÀN GIAO MÃ ĐỊNH DANH (IDENTIFIER HANDOFF QUERIES)
-- Dành cho các thành viên trong nhóm:
--   - Huy (Hội viên, Thẻ, Check-in, Spa): Lấy MaCN, MaThietBi dạng cổng, MaKTV Spa.
--   - Vỹ (PT, Lịch tập, InBody): Lấy MaHLV, MaCN, mốc thời gian điều chuyển PT để đặt ca dạy.
--   - Quyên (Hóa đơn, Bán lẻ, Kho, Loyalty): Lấy MaNV thu ngân/sales, MaCN để lập hóa đơn bán hàng.
--   - Mỹ (Báo cáo doanh thu, Tỷ lệ lấp đầy): Lấy danh sách 12 chi nhánh và MaNV duyệt.
-- =================================================================================================

PRINT N'--------------------------------------------------------------------------------';
PRINT N'1. TỔNG HỢP MẠNG LƯỚI 12 CHI NHÁNH PHÒNG TẬP FITLIFE HUB';
PRINT N'--------------------------------------------------------------------------------';
SELECT 
    MaCN,
    TenCN,
    DiaChi,
    Sdt AS Hotline,
    GioMoCua,
    GioDongCua,
    SucChua,
    TrangThai
FROM dbo.CHI_NHANH
ORDER BY MaCN;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'2. THỐNG KÊ CƠ CẤU NHÂN SỰ THEO VAI TRÒ BIÊN CHẾ';
PRINT N'--------------------------------------------------------------------------------';
SELECT 
    cv.MaChucVu,
    cv.TenCV,
    cv.HeSoLuong,
    COUNT(ns.MaNV) AS SoLuongNhanSu
FROM dbo.CHUC_VU cv
LEFT JOIN dbo.NHAN_SU ns ON cv.MaChucVu = ns.MaChucVu
GROUP BY cv.MaChucVu, cv.TenCV, cv.HeSoLuong
ORDER BY cv.MaChucVu;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'3. DANH SÁCH BAN GIÁM ĐỐC & QUẢN LÝ CƠ SỞ (CÓ THẨM QUYỀN DUYỆT CHÍNH SÁCH / ĐIỀU CHUYỂN)';
PRINT N'--------------------------------------------------------------------------------';
SELECT 
    ns.MaNV,
    ns.HoTen,
    cv.TenCV AS ChucVu,
    ns.MaCN_HienTai,
    cn.TenCN AS ChiNhanhHienTai,
    ns.Sdt,
    ns.Email
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON ns.MaChucVu = cv.MaChucVu
JOIN dbo.CHI_NHANH cn ON ns.MaCN_HienTai = cn.MaCN
WHERE cv.TenCV IN (N'GiamDoc', N'QuanLy')
ORDER BY cv.MaChucVu, ns.MaCN_HienTai;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'4. BÀN GIAO HUẤN LUYỆN VIÊN (PT)';
PRINT N'--------------------------------------------------------------------------------';
SELECT 
    ns.MaNV,
    ns.HoTen,
    cv.TenCV AS ChucVu,
    ns.MaCN_HienTai,
    cn.TenCN AS ChiNhanhHienTai,
    ns.Sdt,
    ns.Email
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON ns.MaChucVu = cv.MaChucVu
JOIN dbo.CHI_NHANH cn ON ns.MaCN_HienTai = cn.MaCN
WHERE cv.TenCV = N'PT';

PRINT N'--------------------------------------------------------------------------------';
PRINT N'5. BÀN GIAO KỸ THUẬT VIÊN SPA';
PRINT N'--------------------------------------------------------------------------------';
SELECT 
    ktv.MaKTV,
    ns.HoTen,
    ktv.TrangThai AS TrangThaiKTV,
    ns.MaCN_HienTai,
    cn.TenCN AS ChiNhanhCongTac,
    ns.Sdt
FROM dbo.KY_THUAT_VIEN ktv
JOIN dbo.NHAN_SU ns ON ktv.MaKTV = ns.MaNV
JOIN dbo.CHI_NHANH cn ON ns.MaCN_HienTai = cn.MaCN
ORDER BY ns.MaCN_HienTai;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'6. BÀN GIAO NHÂN SỰ LỄ TÂN & BÁN HÀNG LẬP HÓA ĐƠN BÁN LẺ';
PRINT N'--------------------------------------------------------------------------------';
SELECT 
    ns.MaNV,
    ns.HoTen,
    cv.TenCV AS ViTri,
    ns.MaCN_HienTai,
    cn.TenCN AS ChiNhanhLamViec,
    ns.Sdt
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON ns.MaChucVu = cv.MaChucVu
JOIN dbo.CHI_NHANH cn ON ns.MaCN_HienTai = cn.MaCN
WHERE cv.TenCV IN (N'LeTan', N'NhanVienBanHang')
ORDER BY ns.MaCN_HienTai, cv.MaChucVu;
GO

PRINT N'--------------------------------------------------------------------------------';
PRINT N'7. BÀN GIAO DANH SÁCH CỔNG CHECK-IN QR HOẠT ĐỘNG TẠI 12 CHI NHÁNH (TEST KB1 - HUY)';
PRINT N'--------------------------------------------------------------------------------';
SELECT 
    tb.MaThietBi AS MaThietBiCong,
    tb.MaCN,
    cn.TenCN,
    tb.TenThietBi,
    tb.Loai,
    tb.TrangThai
FROM dbo.THIET_BI tb
JOIN dbo.CHI_NHANH cn ON tb.MaCN = cn.MaCN
WHERE tb.Loai = N'ThietBiCong' AND tb.TrangThai = N'DangHoatDong'
ORDER BY tb.MaCN, tb.MaThietBi;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'8. BÀN GIAO LỊCH SỬ ĐIỀU CHUYỂN VÀ KHOẢNG THỜI GIAN CÔNG TÁC CỦA NHÂN SỰ';
PRINT N'--------------------------------------------------------------------------------';
SELECT 
    ls.MaNV,
    ns.HoTen,
    ls.MaCN,
    cn.TenCN,
    ls.NgayBatDau,
    ls.NgayKetThuc,
    ns.MaCN_HienTai
FROM dbo.LICH_SU_DIEU_CHUYEN ls
JOIN dbo.NHAN_SU ns ON ls.MaNV = ns.MaNV
JOIN dbo.CHI_NHANH cn ON ls.MaCN = cn.MaCN
ORDER BY ls.MaNV, ls.NgayBatDau;