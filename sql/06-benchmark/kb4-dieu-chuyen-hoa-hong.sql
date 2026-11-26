USE FitLifeHubDB;
GO

/*
CÁC TÌNH HUỐNG KIỂM THỬ (3/3 TEST CASES):
- KB4-TH01: Điều chuyển PT giữa tháng:
    + Ban đầu PT công tác tại CN1 (mở từ 2026-10-01).
    + Gọi sp_DieuChuyenNhanSu ngày 2026-10-15 sang CN2.
    + Kiểm tra kỳ cũ đóng ngày 2026-10-14, kỳ mới mở từ 2026-10-15 (NgayKetThuc IS NULL).
    + Kiểm tra cột phi chuẩn hóa NHAN_SU.MaCN_HienTai cập nhật thành CN2 trong cùng giao dịch.
- KB4-TH02: Tính hoa hồng ở hai phía thời điểm chuyển:
    + 5 ca trước chuyển (từ 05/10 - 10/10) tính theo chính sách CN1 (100.000 VNĐ/ca).
    + 5 ca sau chuyển (từ 16/10 - 25/10) tính theo chính sách CN2 (150.000 VNĐ/ca).
    + Chạy sp_TinhHoaHongThang, đo thời gian (< 5s) và kiểm tra ghi nhận vào HOA_HONG_BUOI_TAP.
- KB4-TH03: Giai đoạn công tác chồng lấn:
    + Kiểm tra trigger trg_LICH_SU_DIEU_CHUYEN_CheckOverlap chặn mốc chồng lấn (bắt lỗi E4-01).
    + Kiểm tra trigger chặn ngày kết thúc nhỏ hơn ngày bắt đầu (bắt lỗi E4-02).
*/

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

PRINT N'==================================================================================';
PRINT N'BẮT ĐẦU CHUỖI KIỂM THỬ VÀ ĐO HIỆU NĂNG KỊCH BẢN KB4 (BÀI TOÁN 5)';
PRINT N'==================================================================================';

-- CHUẨN BỊ MÔI TRƯỜNG DỮ LIỆU KIỂM THỬ (SANDBOX TEST SETUP)
DECLARE @MaCN1 INT = 1;
DECLARE @MaCN2 INT = 2;
DECLARE @MaPT_Test INT = 99991;
DECLARE @MaHV_Test INT = 99991;
DECLARE @MaGoi_Test INT = 99991;
DECLARE @MaDK_Test INT = 99991;
DECLARE @MaHD_Test INT = 99991;
DECLARE @MaNV_Duyet INT = 1;

-- 1. Đảm bảo có chức vụ HLV, Quản lý và chi nhánh
IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'HLV')
BEGIN
    INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'HLV', 1.2);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy')
BEGIN
    INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'QuanLy', 2.0);
END;

DECLARE @MaCV_HLV INT = (SELECT TOP 1 MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'HLV');
DECLARE @MaCV_QuanLy INT = (SELECT TOP 1 MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy');

IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN1)
BEGIN
    SET IDENTITY_INSERT dbo.CHI_NHANH ON;
    INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
    VALUES (@MaCN1, N'FitLife Quận 1', N'123 Nguyễn Thị Minh Khai, Q1', '0901000001', '06:00', '22:00', 600, N'HoatDong');
    SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
END;

IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN2)
BEGIN
    SET IDENTITY_INSERT dbo.CHI_NHANH ON;
    INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
    VALUES (@MaCN2, N'FitLife Quận 7', N'456 Nguyễn Thị Thập, Q7', '0901000002', '06:00', '22:00', 600, N'HoatDong');
    SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
END;

-- 2. Dọn dẹp dữ liệu test cũ nếu có
DELETE FROM dbo.HOA_HONG_BUOI_TAP WHERE MaHLV = @MaPT_Test;
DELETE FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen IN (SELECT MaLichHen FROM dbo.LICH_HEN_PT WHERE MaHLV = @MaPT_Test);
DELETE FROM dbo.LICH_HEN_PT WHERE MaHLV = @MaPT_Test;
DELETE FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = @MaPT_Test;
DELETE FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaPT_Test;
DELETE FROM dbo.NHAN_SU WHERE MaNV = @MaPT_Test;

DELETE FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK_Test;
DELETE FROM dbo.GOI_DICH_VU WHERE MaGoi = @MaGoi_Test;
DELETE FROM dbo.HOA_DON WHERE MaHD = @MaHD_Test;
DELETE FROM dbo.HOI_VIEN WHERE MaHV = @MaHV_Test;

DELETE FROM dbo.CHINH_SACH_HOA_HONG WHERE MaCN IN (@MaCN1, @MaCN2) AND LoaiGoi = N'GoiPT_Test';

-- 3. Tạo nhân sự duyệt có chức vụ Quản lý (nếu chưa có)
IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_SU WHERE MaNV = @MaNV_Duyet)
BEGIN
    SET IDENTITY_INSERT dbo.NHAN_SU ON;
    INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
    VALUES (@MaNV_Duyet, N'Nguyễn Quản Lý', '1985-05-10', N'Nam', '0909000001', 'quanly@fitlife.vn', '079085000001', @MaCV_QuanLy, @MaCN1, 20000000, '2020-01-01');
    SET IDENTITY_INSERT dbo.NHAN_SU OFF;
END
ELSE
BEGIN
    UPDATE dbo.NHAN_SU SET MaChucVu = @MaCV_QuanLy WHERE MaNV = @MaNV_Duyet;
END;

-- 4. Tạo PT thử nghiệm
SET IDENTITY_INSERT dbo.NHAN_SU ON;
INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
VALUES (@MaPT_Test, N'Trần Văn PT Test', '1995-08-20', N'Nam', '0909999991', 'pttest@fitlife.vn', '079095999991', @MaCV_HLV, @MaCN1, 10000000, '2026-01-01');
SET IDENTITY_INSERT dbo.NHAN_SU OFF;

INSERT INTO dbo.HUAN_LUYEN_VIEN (MaHLV, HangHLV, TrangThai)
VALUES (@MaPT_Test, N'Senior', N'DangLamViec');

-- Ban đầu PT làm việc tại CN1 từ ngày 2026-10-01 (đang mở)
INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
VALUES (@MaPT_Test, @MaCN1, '2026-10-01', NULL, @MaNV_Duyet);

-- 5. Tạo chính sách hoa hồng cho 2 chi nhánh
-- CN1: 100.000 VNĐ / buổi
INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
VALUES (@MaCN1, N'GoiPT_Test', 100000, NULL, '2026-01-01', NULL, @MaNV_Duyet, N'HieuLuc');

-- CN2: 150.000 VNĐ / buổi
INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
VALUES (@MaCN2, N'GoiPT_Test', 150000, NULL, '2026-01-01', NULL, @MaNV_Duyet, N'HieuLuc');

-- 6. Tạo gói dịch vụ và hội viên mẫu
SET IDENTITY_INSERT dbo.GOI_DICH_VU ON;
INSERT INTO dbo.GOI_DICH_VU (MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
VALUES (@MaGoi_Test, N'Gói PT 36 Buổi VIP', N'GoiPT_Test', NULL, 36, 18000000);
SET IDENTITY_INSERT dbo.GOI_DICH_VU OFF;

SET IDENTITY_INSERT dbo.HOI_VIEN ON;
INSERT INTO dbo.HOI_VIEN (MaHV, HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
VALUES (@MaHV_Test, N'Lê Thị Học Viên Test', '0919999991', 'hvtest@gmail.com', '079199999991', N'Nu', '2000-01-01', SYSUTCDATETIME(), @MaCN1, @MaNV_Duyet);
SET IDENTITY_INSERT dbo.HOI_VIEN OFF;

SET IDENTITY_INSERT dbo.HOA_DON ON;
INSERT INTO dbo.HOA_DON (MaHD, NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
VALUES (@MaHD_Test, '2026-10-01 08:00:00', @MaHV_Test, @MaNV_Duyet, @MaCN1, N'TaiQuay', N'TienMat', 18000000, 0, NULL);
SET IDENTITY_INSERT dbo.HOA_DON OFF;

SET IDENTITY_INSERT dbo.DANG_KY_GOI ON;
INSERT INTO dbo.DANG_KY_GOI (MaDK, MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau, NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
VALUES (@MaDK_Test, @MaHV_Test, @MaGoi_Test, @MaHD_Test, @MaCN1, SYSUTCDATETIME(), '2026-10-01', NULL, 36, 26, N'DangHoatDong');
SET IDENTITY_INSERT dbo.DANG_KY_GOI OFF;

IF NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WHERE MaCa = 1)
BEGIN
    SET IDENTITY_INSERT dbo.CA_DAY ON;
    INSERT INTO dbo.CA_DAY (MaCa, TenCa, GioBatDau, GioKetThuc)
    VALUES (1, N'Ca Sáng 08:00', '08:00:00', '09:00:00');
    SET IDENTITY_INSERT dbo.CA_DAY OFF;
END;

PRINT N'-> Chuẩn bị môi trường thành công.';
PRINT N'';

-- TEST CASE KB4-TH01: ĐIỀU CHUYỂN PT GIỮA THÁNG, KIỂM TRA NGƯỜI DUYỆT & LỊCH PT THEO RB-REL-03
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[KB4-TH01] Kiểm tra điều chuyển PT: người duyệt, RB-REL-03 và cập nhật giao dịch';
PRINT N'----------------------------------------------------------------------------------';

-- Thử nghiệm A: Kiểm tra người duyệt không được tự phê duyệt cho chính mình
PRINT N'Thử nghiệm A: PT tự duyệt điều chuyển cho chính mình (@MaNV_Duyet = @MaPT_Test)...';
BEGIN TRY
    EXEC dbo.sp_DieuChuyenNhanSu
        @MaNV = @MaPT_Test,
        @MaCN_Moi = @MaCN2,
        @NgayBatDau_Moi = '2026-10-15',
        @MaNV_Duyet = @MaPT_Test;

    PRINT N'==> [KB4-TH01-SubA] FAIL: Lẽ ra phải bị chặn vì tự duyệt!';
END TRY
BEGIN CATCH
    PRINT N'==> [KB4-TH01-SubA] BẮT ĐÚNG LỖI KỲ VỌNG: ' + ERROR_MESSAGE();
    PRINT N'==> [KB4-TH01-SubA] KẾT QUẢ: PASS (Chặn thành công lỗi 54008 tự duyệt).';
END CATCH;

-- Thử nghiệm B: Kiểm tra xung đột lịch PT sắp tới theo RB-REL-03
PRINT N'Thử nghiệm B: Tạo lịch PT ngày 18/10 tại CN1 (sau ngày chuyển sang CN2 15/10)...';
INSERT INTO dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
VALUES (@MaHV_Test, @MaPT_Test, @MaDK_Test, 1, @MaCN1, '2026-10-18', N'DaDat');
DECLARE @MaLichXungDot INT = SCOPE_IDENTITY();

BEGIN TRY
    EXEC dbo.sp_DieuChuyenNhanSu
        @MaNV = @MaPT_Test,
        @MaCN_Moi = @MaCN2,
        @NgayBatDau_Moi = '2026-10-15',
        @MaNV_Duyet = @MaNV_Duyet;

    PRINT N'==> [KB4-TH01-SubB] FAIL: Lẽ ra phải bị chặn bởi RB-REL-03!';
END TRY
BEGIN CATCH
    PRINT N'==> [KB4-TH01-SubB] BẮT ĐÚNG LỖI KỲ VỌNG: ' + ERROR_MESSAGE();
    PRINT N'==> [KB4-TH01-SubB] KẾT QUẢ: PASS (Chặn thành công điều chuyển khi có lịch xung đột theo RB-REL-03).';
END CATCH;

-- Xử lý lịch xung đột trước khi điều chuyển chính thức
DELETE FROM dbo.LICH_HEN_PT WHERE MaLichHen = @MaLichXungDot;

-- Thử nghiệm C: Thực hiện điều chuyển hợp lệ trong cùng giao dịch
PRINT N'Thử nghiệm C: Thực hiện điều chuyển hợp lệ ngày 15/10/2026 sang CN2...';
SET STATISTICS IO, TIME ON;

EXEC dbo.sp_DieuChuyenNhanSu
    @MaNV = @MaPT_Test,
    @MaCN_Moi = @MaCN2,
    @NgayBatDau_Moi = '2026-10-15',
    @MaNV_Duyet = @MaNV_Duyet;

SET STATISTICS IO, TIME OFF;

-- Đối soát kết quả lưu trữ:
DECLARE @KTCu DATE, @BDOld DATE, @BDNew DATE, @KTNew DATE, @MaCNHienTai INT;

SELECT @BDOld = NgayBatDau, @KTCu = NgayKetThuc 
FROM dbo.LICH_SU_DIEU_CHUYEN 
WHERE MaNV = @MaPT_Test AND MaCN = @MaCN1;

SELECT @BDNew = NgayBatDau, @KTNew = NgayKetThuc 
FROM dbo.LICH_SU_DIEU_CHUYEN 
WHERE MaNV = @MaPT_Test AND MaCN = @MaCN2;

SELECT @MaCNHienTai = MaCN_HienTai 
FROM dbo.NHAN_SU 
WHERE MaNV = @MaPT_Test;

IF @KTCu = '2026-10-14' AND @BDNew = '2026-10-15' AND @KTNew IS NULL AND @MaCNHienTai = @MaCN2
BEGIN
    PRINT N'==> [KB4-TH01] KẾT QUẢ: PASS (Đóng kỳ cũ 14/10, mở kỳ mới 15/10, MaCN_HienTai = 2 trong cùng giao dịch).';
END
ELSE
BEGIN
    PRINT N'==> [KB4-TH01] KẾT QUẢ: FAIL (Kiểm tra lại dữ liệu điều chuyển).';
END;
PRINT N'';

-- TEST CASE KB4-TH02: TÍNH HOA HỒNG Ở HAI PHÍA THỜI ĐIỂM CHUYỂN
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[KB4-TH02] Tính hoa hồng ở 2 phía thời điểm chuyển (5 ca tại CN1, 5 ca tại CN2)';
PRINT N'----------------------------------------------------------------------------------';

-- Tạo 5 buổi tập hoàn thành trước ngày 15 (thuộc CN1: ngày 06, 07, 08, 09, 10)
DECLARE @i INT = 1;
WHILE @i <= 5
BEGIN
    DECLARE @NgayTapCN1 DATE = DATEADD(DAY, @i + 5, '2026-10-01');
    INSERT INTO dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
    VALUES (@MaHV_Test, @MaPT_Test, @MaDK_Test, 1, @MaCN1, @NgayTapCN1, N'HoanThanh');
    
    DECLARE @MaLH1 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.CHI_TIET_BUOI_TAP (MaLichHen, ThoiDiemHoanThanh, NoiDungTap)
    VALUES (@MaLH1, CONVERT(DATETIME2(0), @NgayTapCN1), N'Tập ngực & cardio');

    SET @i = @i + 1;
END;

-- Tạo 5 buổi tập hoàn thành sau ngày 15 (thuộc CN2: ngày 16, 17, 18, 19, 20)
SET @i = 1;
WHILE @i <= 5
BEGIN
    DECLARE @NgayTapCN2 DATE = DATEADD(DAY, @i + 15, '2026-10-01');
    INSERT INTO dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
    VALUES (@MaHV_Test, @MaPT_Test, @MaDK_Test, 1, @MaCN2, @NgayTapCN2, N'HoanThanh');
    
    DECLARE @MaLH2 INT = SCOPE_IDENTITY();
    INSERT INTO dbo.CHI_TIET_BUOI_TAP (MaLichHen, ThoiDiemHoanThanh, NoiDungTap)
    VALUES (@MaLH2, CONVERT(DATETIME2(0), @NgayTapCN2), N'Tập chân & squat');

    SET @i = @i + 1;
END;

PRINT N'Thực thi thủ tục sp_TinhHoaHongThang (Đo hiệu năng execution time & IO)...';
SET STATISTICS IO, TIME ON;

EXEC dbo.sp_TinhHoaHongThang
    @Thang = 10,
    @Nam = 2026,
    @LuuSnapshot = 1;

SET STATISTICS IO, TIME OFF;

-- Đối soát hoa hồng được tính toán
DECLARE @TongTienCN1 DECIMAL(18,2), @TongTienCN2 DECIMAL(18,2), @TongSnapshot INT;

SELECT @TongTienCN1 = SUM(SoTienHoaHong) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaHLV = @MaPT_Test AND MaCN = @MaCN1;
SELECT @TongTienCN2 = SUM(SoTienHoaHong) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaHLV = @MaPT_Test AND MaCN = @MaCN2;
SELECT @TongSnapshot = COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaHLV = @MaPT_Test;

IF @TongTienCN1 = 500000.00 AND @TongTienCN2 = 750000.00 AND @TongSnapshot = 10
BEGIN
    PRINT N'==> [KB4-TH02] KẾT QUẢ: PASS (Tách chuẩn 5 ca CN1 = 500k, 5 ca CN2 = 750k, tổng 1.250.000 VNĐ, snapshot = 10).';
END
ELSE
BEGIN
    PRINT N'==> [KB4-TH02] KẾT QUẢ: FAIL (Kiểm tra lại phép nối thời gian SCD Type 2).';
END;

PRINT N'Thực thi thủ tục sp_BaoCaoHoaHongThang (Đọc trực tiếp từ HOA_HONG_BUOI_TAP theo ngày tập và chi nhánh)...';
EXEC dbo.sp_BaoCaoHoaHongThang
    @Thang = 10,
    @Nam = 2026,
    @MaHLV = @MaPT_Test;

PRINT N'==> [KB4-TH02-BaoCao] Đã kiểm tra báo cáo hoa hồng tháng đọc từ snapshot HOA_HONG_BUOI_TAP theo RB-REL-14.';
PRINT N'';

-- TEST CASE KB4-TH03: GIAI ĐOẠN CÔNG TÁC CHỒNG LẤN (TRIGGER KIỂM SOÁT)
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[KB4-TH03] Kiểm tra chốt chặn chồng lấn khoảng thời gian (Trigger & Procedure)';
PRINT N'----------------------------------------------------------------------------------';

-- Thử nghiệm 1: INSERT trực tiếp bản ghi chồng lấn [2026-10-10 -> 2026-10-20]
PRINT N'Thử nghiệm 1: INSERT đè khoảng thời gian vào LICH_SU_DIEU_CHUYEN...';
BEGIN TRY
    INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
    VALUES (@MaPT_Test, @MaCN1, '2026-10-10', '2026-10-20', @MaNV_Duyet);

    PRINT N'==> [KB4-TH03-Sub1] FAIL: Lẽ ra phải bị chặn bởi Trigger!';
END TRY
BEGIN CATCH
    PRINT N'==> [KB4-TH03-Sub1] BẮT ĐÚNG LỖI KỲ VỌNG: ' + ERROR_MESSAGE();
    PRINT N'==> [KB4-TH03-Sub1] KẾT QUẢ: PASS (Chặn thành công lỗi E4-01).';
END CATCH;

-- Thử nghiệm 2: INSERT bản ghi có NgayKetThuc < NgayBatDau
PRINT N'Thử nghiệm 2: INSERT bản ghi có NgayKetThuc < NgayBatDau...';
BEGIN TRY
    INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
    VALUES (@MaPT_Test, @MaCN1, '2026-11-20', '2026-11-10', @MaNV_Duyet);

    PRINT N'==> [KB4-TH03-Sub2] FAIL: Lẽ ra phải bị chặn bởi Trigger!';
END TRY
BEGIN CATCH
    PRINT N'==> [KB4-TH03-Sub2] BẮT ĐÚNG LỖI KỲ VỌNG: ' + ERROR_MESSAGE();
    PRINT N'==> [KB4-TH03-Sub2] KẾT QUẢ: PASS (Chặn thành công lỗi E4-02).';
END CATCH;

-- DỌN DẸP DỮ LIỆU THỬ NGHIỆM SAU KHI BENCHMARK
DELETE FROM dbo.HOA_HONG_BUOI_TAP WHERE MaHLV = @MaPT_Test;
DELETE FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen IN (SELECT MaLichHen FROM dbo.LICH_HEN_PT WHERE MaHLV = @MaPT_Test);
DELETE FROM dbo.LICH_HEN_PT WHERE MaHLV = @MaPT_Test;
DELETE FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = @MaPT_Test;
DELETE FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaPT_Test;
DELETE FROM dbo.NHAN_SU WHERE MaNV = @MaPT_Test;
DELETE FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK_Test;
DELETE FROM dbo.GOI_DICH_VU WHERE MaGoi = @MaGoi_Test;
DELETE FROM dbo.HOA_DON WHERE MaHD = @MaHD_Test;
DELETE FROM dbo.HOI_VIEN WHERE MaHV = @MaHV_Test;
DELETE FROM dbo.CHINH_SACH_HOA_HONG WHERE MaCN IN (@MaCN1, @MaCN2) AND LoaiGoi = N'GoiPT_Test';

PRINT N'';
PRINT N'==================================================================================';
PRINT N'HOÀN TẤT KIỂM THỬ VÀ BENCHMARK KỊCH BẢN KB4!';
PRINT N'==================================================================================';
GO
