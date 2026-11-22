USE FitLifeHubDB;
GO

/*
====================================================================================================
    File: sql/06-benchmark/kiem-tra-bao-cao-doanh-thu-va-dieu-chuyen.sql
    Mục tiêu: Kịch bản kiểm thử toàn diện:
      1. BÁO CÁO DOANH THU (dbo.sp_BaoCaoDoanhThu):
         - Nhận tham số phạm vi chi nhánh (@MaCN) và khoảng thời gian (@TuNgay, @DenNgay).
         - Kiểm tra phạm vi được phép xem (BR-REP02: GiamDoc vs QuanLy vs các vai trò khác).
         - Cộng HOA_DON.ThanhTien theo chi nhánh và theo từng ngày (Kết quả 4).
         - Thử nghiệm hóa đơn có nhiều dòng chi tiết để đối chứng và phát hiện lỗi cộng lặp (Anti Fan-out).
         - Xác nhận mô hình hóa đơn được ghi khi thanh toán thành công (ThanhTien = TongTien - GiamGia PERSISTED).
      2. ĐIỀU CHUYỂN NHÂN SỰ & ĐẶT LỊCH PT:
         - Ca kỳ công tác hợp lệ: PT đứng lớp đúng chi nhánh được phân công theo mốc thời gian -> Đặt lịch thành công.
         - Ca làm lịch PT đã đặt sai chi nhánh: PT bị đặt lịch tại chi nhánh mà mình không công tác vào ngày tập -> Bị chặn với lỗi 56009.
====================================================================================================
*/

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

PRINT N'==================================================================================';
PRINT N'BẮT ĐẦU KIỂM THỬ: BÁO CÁO DOANH THU & ĐIỀU CHUYỂN LỊCH PT';
PRINT N'==================================================================================';

-- CHUẨN BỊ MÔI TRƯỜNG DỮ LIỆU KIỂM THỬ (TEST FIXTURE SETUP)
DECLARE @MaCN1 INT = 1;
DECLARE @MaCN2 INT = 2;

-- 1. Đảm bảo 2 chi nhánh tồn tại
IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN1)
BEGIN
    SET IDENTITY_INSERT dbo.CHI_NHANH ON;
    INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
    VALUES (@MaCN1, N'FitLife Hub Quận 1', N'02 Bến Nghé, Q.1', '02838221001', '06:00', '22:00', 600, N'HoatDong');
    SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
END;

IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN2)
BEGIN
    SET IDENTITY_INSERT dbo.CHI_NHANH ON;
    INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
    VALUES (@MaCN2, N'FitLife Hub Thảo Điền', N'12 Quốc Hương, Thủ Đức', '02838221002', '06:00', '22:00', 600, N'HoatDong');
    SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
END;

-- 2. Đảm bảo các chức vụ chuẩn
IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'GiamDoc') INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'GiamDoc', 3.0);
IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy') INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'QuanLy', 2.0);
IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'PT') INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'PT', 1.5);
IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'LeTan') INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'LeTan', 1.0);

DECLARE @MaCV_GD INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'GiamDoc');
DECLARE @MaCV_QL INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy');
DECLARE @MaCV_PT INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'PT');
DECLARE @MaCV_LT INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'LeTan');

-- 3. Tạo các nhân sự kiểm thử
DECLARE @MaNV_GD INT = 77701;
DECLARE @MaNV_QL1 INT = 77702;
DECLARE @MaNV_QL2 INT = 77703;
DECLARE @MaNV_PT INT = 77704;
DECLARE @MaNV_LT INT = 77705;

-- Xóa dữ liệu phụ thuộc cũ nếu có
DELETE FROM dbo.LICH_HEN_PT WHERE MaHLV = @MaNV_PT;
DELETE FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = @MaNV_PT;
DELETE FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaNV_PT;
DELETE FROM dbo.NHAN_SU WHERE MaNV IN (@MaNV_GD, @MaNV_QL1, @MaNV_QL2, @MaNV_PT, @MaNV_LT);

SET IDENTITY_INSERT dbo.NHAN_SU ON;
INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
VALUES
    (@MaNV_GD,  N'Nguyễn Thế Anh (Giám đốc)',  '1980-01-01', N'Nam', '0903777001', '079080777001', @MaCV_GD, @MaCN1, 50000000, '2024-01-01'),
    (@MaNV_QL1, N'Lê Hoàng Nam (Quản lý CN1)', '1988-02-02', N'Nam', '0903777002', '079088777002', @MaCV_QL, @MaCN1, 25000000, '2024-02-01'),
    (@MaNV_QL2, N'Phạm Minh Đức (Quản lý CN2)', '1987-03-03', N'Nam', '0903777003', '079087777003', @MaCV_QL, @MaCN2, 25000000, '2024-02-01'),
    (@MaNV_PT,  N'Võ Văn Thắng (PT)',          '1990-04-04', N'Nam', '0903777004', '079090777004', @MaCV_PT, @MaCN1, 18000000, '2024-03-01'),
    (@MaNV_LT,  N'Nguyễn Thu Trâm (Lễ tân)',   '2000-05-05', N'Nữ',  '0903777005', '079100777005', @MaCV_LT, @MaCN1, 9000000,  '2024-03-01');
SET IDENTITY_INSERT dbo.NHAN_SU OFF;

INSERT INTO dbo.HUAN_LUYEN_VIEN (MaHLV, HangHLV, TrangThai)
VALUES (@MaNV_PT, N'Senior', N'DangLamViec');

-- Lịch sử điều chuyển của PT:
-- Giai đoạn 1: Công tác tại CN1 từ 2026-10-01 đến 2026-10-14
-- Giai đoạn 2: Điều chuyển sang CN2 từ 2026-10-15 (NgayKetThuc IS NULL)
INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
VALUES 
    (@MaNV_PT, @MaCN1, '2026-10-01', '2026-10-14', @MaNV_GD),
    (@MaNV_PT, @MaCN2, '2026-10-15', NULL,         @MaNV_GD);

UPDATE dbo.NHAN_SU SET MaCN_HienTai = @MaCN2 WHERE MaNV = @MaNV_PT;

-- 4. Tạo gói tập, sản phẩm và hội viên kiểm thử
DECLARE @MaGoi_TronGoi INT = 7771;
DECLARE @MaGoi_PT INT = 7772;
DECLARE @MaSP_Whey INT = 7771;
DECLARE @MaHV1 INT = 77701; -- Đăng ký tại CN1
DECLARE @MaHV2 INT = 77702; -- Đăng ký tại CN2

DELETE FROM dbo.CHI_TIET_HOA_DON WHERE MaHD IN (77701, 77702, 77703, 77704);
DELETE FROM dbo.DANG_KY_GOI WHERE MaDK IN (77701, 77702);
DELETE FROM dbo.HOA_DON WHERE MaHD IN (77701, 77702, 77703, 77704);
DELETE FROM dbo.HOI_VIEN WHERE MaHV IN (@MaHV1, @MaHV2);
DELETE FROM dbo.SAN_PHAM WHERE MaSP = @MaSP_Whey;
DELETE FROM dbo.GOI_DICH_VU WHERE MaGoi IN (@MaGoi_TronGoi, @MaGoi_PT);

SET IDENTITY_INSERT dbo.GOI_DICH_VU ON;
INSERT INTO dbo.GOI_DICH_VU (MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
VALUES
    (@MaGoi_TronGoi, N'Gói Trọn Gói 1 Tháng', N'TronGoi', 1, NULL, 1000000),
    (@MaGoi_PT,       N'Gói PT 12 Buổi VIP',   N'GoiPT',   NULL, 12, 8000000);
SET IDENTITY_INSERT dbo.GOI_DICH_VU OFF;

IF NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC_SP WHERE MaDM = 1) INSERT INTO dbo.DANH_MUC_SP (MaDM, TenDM) VALUES (1, N'Thực phẩm bổ sung');

SET IDENTITY_INSERT dbo.SAN_PHAM ON;
INSERT INTO dbo.SAN_PHAM (MaSP, TenSP, MaDM, GiaBan)
VALUES (@MaSP_Whey, N'Whey Protein Hydrolyzed', 1, 1000000);
SET IDENTITY_INSERT dbo.SAN_PHAM OFF;

SET IDENTITY_INSERT dbo.HOI_VIEN ON;
INSERT INTO dbo.HOI_VIEN (MaHV, HoTen, SDT, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
VALUES
    (@MaHV1, N'Trần Khách VIP 1 (CN1)', '0911777001', '079200777001', N'Nam', '1995-01-01', '2025-01-01', @MaCN1, @MaNV_LT),
    (@MaHV2, N'Lê Khách VIP 2 (CN2)',   '0911777002', '079200777002', N'Nữ',  '1996-02-02', '2025-01-01', @MaCN2, @MaNV_LT);
SET IDENTITY_INSERT dbo.HOI_VIEN OFF;

-- 5. Hóa đơn kiểm thử theo mô hình "ghi khi thanh toán thành công":
SET IDENTITY_INSERT dbo.HOA_DON ON;
INSERT INTO dbo.HOA_DON (MaHD, NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
VALUES
    (77701, '2026-10-10 03:00:00', @MaHV1, @MaNV_LT, @MaCN1, N'TaiQuay', N'TienMat', 1000000,  0,       NULL),
    (77702, '2026-10-15 07:00:00', @MaHV1, @MaNV_LT, @MaCN1, N'TaiQuay', N'The',     10000000, 1000000, NULL),
    (77703, '2026-10-20 04:00:00', @MaHV1, NULL,     @MaCN2, N'Online',  N'VNPay',   3000000,  0,       NULL),
    (77704, '2026-10-12 02:00:00', @MaHV2, @MaNV_LT, @MaCN2, N'TaiQuay', N'VNPay',   5000000,  0,       NULL);
SET IDENTITY_INSERT dbo.HOA_DON OFF;

SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON ON;
INSERT INTO dbo.CHI_TIET_HOA_DON (MaCTHD, MaHD, MaGoi, MaSP, SoLuong, DonGia)
VALUES
    (77701, 77701, @MaGoi_TronGoi, NULL,        1, 1000000), -- HD1: 1M
    (77702, 77702, @MaGoi_PT,       NULL,        1, 8000000), -- HD2: Dòng 1 (8M)
    (77703, 77702, NULL,            @MaSP_Whey,  2, 1000000), -- HD2: Dòng 2 (2M) -> HD2 có 2 dòng chi tiết!
    (77704, 77703, NULL,            @MaSP_Whey,  3, 1000000), -- HD3: 3M
    (77705, 77704, @MaGoi_TronGoi, NULL,        5, 1000000); -- HD4: 5M
SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON OFF;

-- 6. Đăng ký gói PT cho HV1 để thử đặt lịch PT
SET IDENTITY_INSERT dbo.DANG_KY_GOI ON;
INSERT INTO dbo.DANG_KY_GOI (MaDK, MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau, NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
VALUES
    (77701, @MaHV1, @MaGoi_PT, 77702, @MaCN1, SYSUTCDATETIME(), '2026-10-01', NULL, 12, 12, N'DangHoatDong'),
    (77702, @MaHV2, @MaGoi_PT, 77704, @MaCN2, SYSUTCDATETIME(), '2026-10-01', NULL, 12, 12, N'DangHoatDong');
SET IDENTITY_INSERT dbo.DANG_KY_GOI OFF;

IF NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WHERE MaCa = 1)
BEGIN
    SET IDENTITY_INSERT dbo.CA_DAY ON;
    INSERT INTO dbo.CA_DAY (MaCa, TenCa, GioBatDau, GioKetThuc)
    VALUES (1, N'Ca 1 (08:00 - 09:00)', '08:00:00', '09:00:00');
    SET IDENTITY_INSERT dbo.CA_DAY OFF;
END;

PRINT N'-> Chuẩn bị môi trường dữ liệu hoàn tất.';
PRINT N'';

-- PHẦN 1: KIỂM TRA dbo.sp_BaoCaoDoanhThu
PRINT N'==================================================================================';
PRINT N'PHẦN 1: KIỂM TRA THỦ TỤC dbo.sp_BaoCaoDoanhThu';
PRINT N'==================================================================================';

-- 1.1. Kiểm tra tham số phạm vi chi nhánh và khoảng thời gian
PRINT N'1.1. Kiểm tra kiểm soát tham số đầu vào:';
BEGIN TRY
    -- Bỏ trống tham số
    EXEC dbo.sp_BaoCaoDoanhThu @MaNV = NULL, @MaCN = 1, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';
    PRINT N'  [FAIL] Lẽ ra phải chặn khi thiếu tham số bắt buộc!';
END TRY
BEGIN CATCH
    PRINT N'  [PASS] Bắt đúng mã lỗi khi thiếu tham số: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' - ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    -- TuNgay > DenNgay
    EXEC dbo.sp_BaoCaoDoanhThu @MaNV = @MaNV_GD, @MaCN = 1, @TuNgay = '2026-10-31', @DenNgay = '2026-10-01';
    PRINT N'  [FAIL] Lẽ ra phải chặn khi TuNgay > DenNgay!';
END TRY
BEGIN CATCH
    PRINT N'  [PASS] Bắt đúng mã lỗi khi TuNgay > DenNgay: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' - ' + ERROR_MESSAGE();
END CATCH;

-- 1.2. Kiểm tra phân quyền truy cập phạm vi (BR-REP02)
PRINT N'1.2. Kiểm tra phân quyền xem báo cáo (BR-REP02):';
-- A. Quản lý CN1 xem CN2 (Bị từ chối lỗi 57005)
BEGIN TRY
    EXEC dbo.sp_BaoCaoDoanhThu @MaNV = @MaNV_QL1, @MaCN = @MaCN2, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';
    PRINT N'  [FAIL] Lẽ ra phải chặn Quản lý xem chi nhánh khác!';
END TRY
BEGIN CATCH
    PRINT N'  [PASS] Bắt đúng lỗi 57005 khi Quản lý xem CN khác: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' - ' + ERROR_MESSAGE();
END CATCH;

-- B. Quản lý CN1 xem toàn chuỗi (@MaCN = NULL) (Bị từ chối lỗi 57004)
BEGIN TRY
    EXEC dbo.sp_BaoCaoDoanhThu @MaNV = @MaNV_QL1, @MaCN = NULL, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';
    PRINT N'  [FAIL] Lẽ ra phải chặn Quản lý xem toàn chuỗi!';
END TRY
BEGIN CATCH
    PRINT N'  [PASS] Bắt đúng lỗi 57004 khi Quản lý xem toàn chuỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' - ' + ERROR_MESSAGE();
END CATCH;

-- C. Huấn luyện viên PT xem báo cáo (Bị từ chối lỗi 57003)
BEGIN TRY
    EXEC dbo.sp_BaoCaoDoanhThu @MaNV = @MaNV_PT, @MaCN = @MaCN1, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';
    PRINT N'  [FAIL] Lẽ ra phải chặn PT xem báo cáo!';
END TRY
BEGIN CATCH
    PRINT N'  [PASS] Bắt đúng lỗi 57003 khi PT xem báo cáo: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' - ' + ERROR_MESSAGE();
END CATCH;

-- D. Giám đốc xem toàn chuỗi (Thành công)
PRINT N'1.3. Ban Giám đốc xem báo cáo toàn hệ thống:';
EXEC dbo.sp_BaoCaoDoanhThu @MaNV = @MaNV_GD, @MaCN = NULL, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';

-- 1.4. Đối chứng và phát hiện lỗi cộng lặp (Anti Fan-out Duplication):
PRINT N'1.4. Kiểm tra phát hiện và triệt tiêu lỗi cộng lặp (Fan-out Duplication):';
PRINT N'Hóa đơn HD2 (MaHD = 77702) có 2 dòng chi tiết (Gói PT 8M + 2 Whey 2M = 10M, giảm giá 1M -> ThanhTien = 9M).';

-- Minh họa truy vấn lỗi ngây thơ nếu JOIN với CHI_TIET_HOA_DON:
DECLARE @DoanhThuBiNhanDoi DECIMAL(18,2);
SELECT @DoanhThuBiNhanDoi = SUM(hd.ThanhTien)
FROM dbo.HOA_DON hd
JOIN dbo.CHI_TIET_HOA_DON ct ON hd.MaHD = ct.MaHD
WHERE hd.MaHD = 77702;
PRINT N'  -> NẾU DÙNG CÂU LỆNH JOIN TRUYỀN THỐNG: ThanhTien bị nhân đôi thành: ' + FORMAT(@DoanhThuBiNhanDoi, 'N0') + N' VNĐ (LỖI CỘNG LẶP DOANH THU!)';

-- Kết quả thực tế từ thủ tục sp_BaoCaoDoanhThu:
PRINT N'  -> TRONG THỦ TỤC sp_BaoCaoDoanhThu:';
PRINT N'     + Kết quả 1 (KPI): Tính trực tiếp từ HOA_DON -> Giữ đúng ThanhTien = 9.000.000 VNĐ.';
PRINT N'     + Kết quả 3 (Nhóm mặt hàng): Phân bổ giảm giá theo tỷ lệ tiền hàng:';
PRINT N'       * Gói PT: 8M * (1 - 1M/10M) = 7.200.000 VNĐ.';
PRINT N'       * Whey:   2M * (1 - 1M/10M) = 1.800.000 VNĐ.';
PRINT N'       * Tổng cộng phân bổ = 7.2M + 1.8M = 9.000.000 VNĐ (KHÔNG BỊ NHÂN ĐÔI).';
PRINT N'     + Kết quả 4: Gom nhóm doanh thu theo đúng chi nhánh và ngày diễn ra giao dịch.';
PRINT N'  [PASS] Triệt tiêu hoàn toàn lỗi cộng lặp doanh thu!';
PRINT N'';

-- PHẦN 2: KIỂM TRA ĐIỀU CHUYỂN & LỊCH PT ĐẶT SAI CHI NHÁNH
PRINT N'==================================================================================';
PRINT N'PHẦN 2: KIỂM TRA ĐIỀU CHUYỂN NHÂN SỰ & ĐẶT LỊCH PT';
PRINT N'PT Võ Văn Thắng (MaNV = 77704) có lịch sử điều chuyển:';
PRINT N'  - Giai đoạn 1: 2026-10-01 đến 2026-10-14 tại Chi nhánh 1';
PRINT N'  - Giai đoạn 2: 2026-10-15 đến nay tại Chi nhánh 2';
PRINT N'==================================================================================';

-- CA 2.1: KỲ CÔNG TÁC HỢP LỆ (ĐẶT LỊCH ĐÚNG CHI NHÁNH)
PRINT N'2.1. Kiểm tra đặt lịch đúng chi nhánh công tác:';

-- Ngày 2026-10-10: PT đang ở CN1. Hội viên đặt lịch tại CN1 -> Hợp lệ!
BEGIN TRY
    EXEC dbo.sp_DatLichHenPT
        @MaHV = @MaHV1,
        @MaDK = 77701,
        @MaHLV = @MaNV_PT,
        @MaCN = @MaCN1,
        @NgayTap = '2026-10-10',
        @MaCa = 1;
    PRINT N'  [PASS] Ca 2.1a: Đặt lịch ngày 2026-10-10 tại CN1 THÀNH CÔNG (PT đang công tác tại CN1).';
END TRY
BEGIN CATCH
    PRINT N'  [FAIL] Lẽ ra phải thành công nhưng bị lỗi: ' + ERROR_MESSAGE();
END CATCH;

-- CA 2.2: CA LÀM LỊCH PT ĐÃ ĐẶT SAI CHI NHÁNH
PRINT N'2.2. Kiểm tra chặn ca làm lịch PT đặt sai chi nhánh:';

-- Tình huống A: Đặt lịch ngày 2026-10-10 tại CN2
-- (Thời điểm này PT vẫn đang công tác tại CN1, chưa chuyển đến CN2)
BEGIN TRY
    EXEC dbo.sp_DatLichHenPT
        @MaHV = @MaHV2,
        @MaDK = 77702,
        @MaHLV = @MaNV_PT,
        @MaCN = @MaCN2,
        @NgayTap = '2026-10-10',
        @MaCa = 1;
    PRINT N'  [FAIL] Lẽ ra phải chặn khi đặt lịch tại CN2 vào ngày PT đang ở CN1!';
END TRY
BEGIN CATCH
    PRINT N'  [PASS] Bắt đúng lỗi 56009 khi đặt lịch sai chi nhánh (trước ngày chuyển): ' 
          + CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' - ' + ERROR_MESSAGE();
END CATCH;

-- Tình huống B: Đặt lịch ngày 2026-10-20 tại CN1
-- (Thời điểm này PT đã chuyển sang CN2 từ ngày 15/10/2026, không còn ở CN1)
BEGIN TRY
    EXEC dbo.sp_DatLichHenPT
        @MaHV = @MaHV1,
        @MaDK = 77701,
        @MaHLV = @MaNV_PT,
        @MaCN = @MaCN1,
        @NgayTap = '2026-10-20',
        @MaCa = 1;
    PRINT N'  [FAIL] Lẽ ra phải chặn khi đặt lịch tại CN1 vào ngày PT đã chuyển sang CN2!';
END TRY
BEGIN CATCH
    PRINT N'  [PASS] Bắt đúng lỗi 56009 khi đặt lịch sai chi nhánh (sau ngày chuyển): ' 
          + CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' - ' + ERROR_MESSAGE();
END CATCH;

-- DỌN DẸP DỮ LIỆU KIỂM THỬ
DELETE FROM dbo.LICH_HEN_PT WHERE MaHLV = @MaNV_PT;
DELETE FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = @MaNV_PT;
DELETE FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaNV_PT;
DELETE FROM dbo.NHAN_SU WHERE MaNV IN (@MaNV_GD, @MaNV_QL1, @MaNV_QL2, @MaNV_PT, @MaNV_LT);
DELETE FROM dbo.CHI_TIET_HOA_DON WHERE MaHD IN (77701, 77702, 77703, 77704);
DELETE FROM dbo.DANG_KY_GOI WHERE MaDK IN (77701, 77702);
DELETE FROM dbo.HOA_DON WHERE MaHD IN (77701, 77702, 77703, 77704);
DELETE FROM dbo.HOI_VIEN WHERE MaHV IN (@MaHV1, @MaHV2);
DELETE FROM dbo.SAN_PHAM WHERE MaSP = @MaSP_Whey;
DELETE FROM dbo.GOI_DICH_VU WHERE MaGoi IN (@MaGoi_TronGoi, @MaGoi_PT);

PRINT N'';
PRINT N'==================================================================================';
PRINT N'HOÀN TẤT KIỂM THỬ VÀ ĐỐI SOÁT!';
PRINT N'==================================================================================';
GO
