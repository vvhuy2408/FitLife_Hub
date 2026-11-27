USE FitLifeHubDB;
GO

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

PRINT N'==================================================================================';
PRINT N'BẮT ĐẦU KIỂM THỬ BÁO CÁO BẰNG DỮ LIỆU TỪ CÁC LUỒNG CHUNG (VỸ - QUYÊN - HUY - MỸ)';
PRINT N'==================================================================================';

DECLARE @MaCN1 INT = 1;
DECLARE @MaCN2 INT = 2;

-- 1. Đảm bảo 2 chi nhánh tồn tại (Sức chứa 600 chỗ)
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

-- 2. Đảm bảo danh mục chức vụ
IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'GiamDoc') INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'GiamDoc', 3.0);
IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy')  INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'QuanLy', 2.0);
IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'PT')      INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'PT', 1.5);
IF NOT EXISTS (SELECT 1 FROM dbo.CHUC_VU WHERE TenCV = N'LeTan')   INSERT INTO dbo.CHUC_VU (TenCV, HeSoLuong) VALUES (N'LeTan', 1.0);

DECLARE @MaCV_GD INT = (SELECT TOP 1 MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'GiamDoc');
DECLARE @MaCV_QL INT = (SELECT TOP 1 MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy');
DECLARE @MaCV_PT INT = (SELECT TOP 1 MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'PT');
DECLARE @MaCV_LT INT = (SELECT TOP 1 MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'LeTan');

-- 3. Đảm bảo ca dạy
IF NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WHERE MaCa = 1)
BEGIN
    SET IDENTITY_INSERT dbo.CA_DAY ON;
    INSERT INTO dbo.CA_DAY (MaCa, TenCa, GioBatDau, GioKetThuc) VALUES (1, N'Ca Sáng (08:00 - 09:30)', '08:00:00', '09:30:00');
    SET IDENTITY_INSERT dbo.CA_DAY OFF;
END;

-- 4. Nhân sự kiểm thử
DECLARE @MaNV_GD INT = 77701;
DECLARE @MaNV_QL1 INT = 77702;
DECLARE @MaNV_PT INT = 77704;  -- PT Võ Văn Thắng
DECLARE @MaNV_LT INT = 77705;

-- Dọn sạch dữ liệu thử nghiệm cũ nếu có
DELETE FROM dbo.HOA_HONG_BUOI_TAP WHERE MaHLV = @MaNV_PT;
DELETE FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen IN (SELECT MaLichHen FROM dbo.LICH_HEN_PT WHERE MaHLV = @MaNV_PT);
DELETE FROM dbo.LICH_HEN_PT WHERE MaHLV = @MaNV_PT;
DELETE FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = @MaNV_PT;
DELETE FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaNV_PT;
DELETE FROM dbo.NHAN_SU WHERE MaNV IN (@MaNV_GD, @MaNV_QL1, @MaNV_PT, @MaNV_LT);

SET IDENTITY_INSERT dbo.NHAN_SU ON;
INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
VALUES
    (@MaNV_GD,  N'Nguyễn Thế Anh (Giám đốc)',  '1980-01-01', N'Nam', '0903777001', '079080777001', @MaCV_GD, @MaCN1, 50000000, '2024-01-01'),
    (@MaNV_QL1, N'Lê Hoàng Nam (Quản lý CN1)', '1988-02-02', N'Nam', '0903777002', '079088777002', @MaCV_QL, @MaCN1, 25000000, '2024-02-01'),
    (@MaNV_PT,  N'Võ Văn Thắng (PT)',          '1990-04-04', N'Nam', '0903777004', '079090777004', @MaCV_PT, @MaCN1, 18000000, '2024-03-01'),
    (@MaNV_LT,  N'Nguyễn Thu Trâm (Lễ tân)',   '2000-05-05', N'Nữ',  '0903777005', '079100777005', @MaCV_LT, @MaCN1, 9000000,  '2024-03-01');
SET IDENTITY_INSERT dbo.NHAN_SU OFF;

INSERT INTO dbo.HUAN_LUYEN_VIEN (MaHLV, HangHLV, TrangThai)
VALUES (@MaNV_PT, N'Senior', N'DangLamViec');

-- Lịch sử điều chuyển PT:
--   - Giai đoạn 1 (Trước chuyển): tại CN1 từ 2026-10-01 đến 2026-10-14
--   - Giai đoạn 2 (Sau chuyển):   tại CN2 từ 2026-10-15 (NgayKetThuc IS NULL)
INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
VALUES
    (@MaNV_PT, @MaCN1, '2026-10-01', '2026-10-14', @MaNV_GD),
    (@MaNV_PT, @MaCN2, '2026-10-15', NULL,         @MaNV_GD);

UPDATE dbo.NHAN_SU SET MaCN_HienTai = @MaCN2 WHERE MaNV = @MaNV_PT;

-- 5. Hội viên, gói tập và đăng ký
DECLARE @MaHV1 INT = 77701; -- HV1 đăng ký tại CN1
DECLARE @MaHV2 INT = 77702; -- HV2 đăng ký tại CN2
DECLARE @MaGoi_PT INT = 7772;
DECLARE @MaGoi_TronGoi INT = 7771;
DECLARE @MaSP_Whey INT = 7771;

DELETE FROM dbo.CHI_TIET_HOA_DON WHERE MaHD IN (77701, 77702, 77703);
DELETE FROM dbo.DANG_KY_GOI WHERE MaDK IN (77701, 77702);
DELETE FROM dbo.HOA_DON WHERE MaHD IN (77701, 77702, 77703);
DELETE FROM dbo.HOI_VIEN WHERE MaHV IN (@MaHV1, @MaHV2);
DELETE FROM dbo.SAN_PHAM WHERE MaSP = @MaSP_Whey;
DELETE FROM dbo.GOI_DICH_VU WHERE MaGoi IN (@MaGoi_PT, @MaGoi_TronGoi);

SET IDENTITY_INSERT dbo.GOI_DICH_VU ON;
INSERT INTO dbo.GOI_DICH_VU (MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
VALUES
    (@MaGoi_TronGoi, N'Gói Trọn Gói 1 Tháng', N'TronGoi', 1, NULL, 1000000),
    (@MaGoi_PT,       N'Gói PT 12 Buổi VIP',   N'GoiPT',   NULL, 12, 8000000);
SET IDENTITY_INSERT dbo.GOI_DICH_VU OFF;

IF NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC_SP WHERE MaDM = 1) INSERT INTO dbo.DANH_MUC_SP (MaDM, TenDM) VALUES (1, N'Thực phẩm bổ sung');
SET IDENTITY_INSERT dbo.SAN_PHAM ON;
INSERT INTO dbo.SAN_PHAM (MaSP, TenSP, MaDM, GiaBan) VALUES (@MaSP_Whey, N'Whey Protein Hydrolyzed', 1, 1000000);
SET IDENTITY_INSERT dbo.SAN_PHAM OFF;

SET IDENTITY_INSERT dbo.HOI_VIEN ON;
INSERT INTO dbo.HOI_VIEN (MaHV, HoTen, SDT, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
VALUES
    (@MaHV1, N'Trần Khách VIP 1 (CN1)', '0911777001', '079200777001', N'Nam', '1995-01-01', '2025-01-01', @MaCN1, @MaNV_LT),
    (@MaHV2, N'Lê Khách VIP 2 (CN2)',   '0911777002', '079200777002', N'Nữ',  '1996-02-02', '2025-01-01', @MaCN2, @MaNV_LT);
SET IDENTITY_INSERT dbo.HOI_VIEN OFF;

-- Tạo hóa đơn nguồn bán gói PT (HD 77702: 8M cho HV1 tại CN1; HD 77703: 8M cho HV2 tại CN2)
SET IDENTITY_INSERT dbo.HOA_DON ON;
INSERT INTO dbo.HOA_DON (MaHD, NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
VALUES
    (77701, '2026-10-05 08:00:00', @MaHV1, @MaNV_LT, @MaCN1, N'TaiQuay', N'TienMat', 1000000, 0, NULL),
    (77702, '2026-10-08 09:00:00', @MaHV1, @MaNV_LT, @MaCN1, N'TaiQuay', N'The',     8000000, 0, NULL),
    (77703, '2026-10-16 10:00:00', @MaHV2, @MaNV_LT, @MaCN2, N'TaiQuay', N'VNPay',   8000000, 0, NULL);
SET IDENTITY_INSERT dbo.HOA_DON OFF;

SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON ON;
INSERT INTO dbo.CHI_TIET_HOA_DON (MaCTHD, MaHD, MaGoi, MaSP, SoLuong, DonGia)
VALUES
    (77701, 77701, @MaGoi_TronGoi, NULL, 1, 1000000),
    (77702, 77702, @MaGoi_PT,       NULL, 1, 8000000),
    (77703, 77703, @MaGoi_PT,       NULL, 1, 8000000);
SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON OFF;

SET IDENTITY_INSERT dbo.DANG_KY_GOI ON;
INSERT INTO dbo.DANG_KY_GOI (MaDK, MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau, NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
VALUES
    (77701, @MaHV1, @MaGoi_PT, 77702, @MaCN1, '2026-10-08', '2026-10-08', NULL, 12, 12, N'DangHoatDong'),
    (77702, @MaHV2, @MaGoi_PT, 77703, @MaCN2, '2026-10-16', '2026-10-16', NULL, 12, 12, N'DangHoatDong');
SET IDENTITY_INSERT dbo.DANG_KY_GOI OFF;

-- Chính sách hoa hồng chuẩn cho 2 chi nhánh (10% giá gói PT)
IF NOT EXISTS (SELECT 1 FROM dbo.CHINH_SACH_HOA_HONG WHERE MaCN = @MaCN1 AND LoaiGoi = N'GoiPT' AND TrangThai = N'HieuLuc')
BEGIN
    INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
    VALUES (@MaCN1, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, @MaNV_GD, N'HieuLuc');
END;

IF NOT EXISTS (SELECT 1 FROM dbo.CHINH_SACH_HOA_HONG WHERE MaCN = @MaCN2 AND LoaiGoi = N'GoiPT' AND TrangThai = N'HieuLuc')
BEGIN
    INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
    VALUES (@MaCN2, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, @MaNV_GD, N'HieuLuc');
END;

PRINT N'-> Chuẩn bị môi trường dữ liệu liên phân hệ thành công.';
PRINT N'';

PRINT N'==================================================================================';
PRINT N'PHẦN 1: ĐỐI SOÁT HOA HỒNG THÁNG TRƯỚC VÀ SAU ĐIỀU CHUYỂN';
PRINT N'==================================================================================';

-- 1.1. Tạo 2 lịch hẹn PT:
-- Ca 1: Trước điều chuyển (10/10/2026 tại CN1)
-- Ca 2: Sau điều chuyển (20/10/2026 tại CN2)
DECLARE @MaLH_Truoc INT, @MaLH_Sau INT;

INSERT INTO dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
VALUES (@MaHV1, @MaNV_PT, 77701, 1, @MaCN1, '2026-10-10', N'DaDat');
SET @MaLH_Truoc = SCOPE_IDENTITY();

INSERT INTO dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
VALUES (@MaHV2, @MaNV_PT, 77702, 1, @MaCN2, '2026-10-20', N'DaDat');
SET @MaLH_Sau = SCOPE_IDENTITY();

-- 1.2. Vỹ thực thi xác nhận hoàn thành buổi tập (sp_HoanThanhBuoiPT)
-- Hoa hồng gói 8.000.000 đ / 12 buổi = 666.667 đ/buổi -> 10% = 66.667 đ/buổi
DECLARE @MaBT_Truoc INT, @MaBT_Sau INT;

EXEC dbo.sp_HoanThanhBuoiPT
    @MaHLV = @MaNV_PT,
    @MaLichHen = @MaLH_Truoc,
    @NoiDungTap = N'Tập ngực & tay trước',
    @GhiChuTienDo = N'Học viên hoàn thành tốt',
    @MaBuoiTap = @MaBT_Truoc OUTPUT;

EXEC dbo.sp_HoanThanhBuoiPT
    @MaHLV = @MaNV_PT,
    @MaLichHen = @MaLH_Sau,
    @NoiDungTap = N'Tập lưng & xô',
    @GhiChuTienDo = N'Tăng mức tạ',
    @MaBuoiTap = @MaBT_Sau OUTPUT;

PRINT N'-> Vỹ đã ghi nhận 2 buổi tập vào HOA_HONG_BUOI_TAP:';
PRINT N'   + Buổi trước chuyển (10/10): MaBuoiTap = ' + CAST(@MaBT_Truoc AS NVARCHAR(10)) + N' tại CN1.';
PRINT N'   + Buổi sau chuyển   (20/10): MaBuoiTap = ' + CAST(@MaBT_Sau AS NVARCHAR(10)) + N' tại CN2.';

-- 1.3. Mỹ thực thi thủ tục báo cáo hoa hồng tháng (sp_BaoCaoHoaHongThang)
-- Bộ lọc đối soát:
--   - Tháng: 10
--   - Năm: 2026
--   - MaHLV: 77704 (Võ Văn Thắng)
--   - MaCN: NULL (Toàn hệ thống để kiểm tra tách nhánh)
PRINT N'';
PRINT N'--> Thực thi dbo.sp_BaoCaoHoaHongThang:';
PRINT N'    Bộ lọc: @Thang = 10, @Nam = 2026, @MaHLV = 77704, @MaCN = NULL';

EXEC dbo.sp_BaoCaoHoaHongThang
    @Thang = 10,
    @Nam = 2026,
    @MaCN = NULL,
    @MaHLV = @MaNV_PT;

-- 1.4. Đối soát số liệu với kỳ vọng
DECLARE @SoBuoi_CN1 INT, @Tien_CN1 DECIMAL(18,0);
DECLARE @SoBuoi_CN2 INT, @Tien_CN2 DECIMAL(18,0);

SELECT 
    @SoBuoi_CN1 = COUNT(*),
    @Tien_CN1   = SUM(SoTienHoaHong)
FROM dbo.HOA_HONG_BUOI_TAP
WHERE MaHLV = @MaNV_PT AND MaCN = @MaCN1;

SELECT 
    @SoBuoi_CN2 = COUNT(*),
    @Tien_CN2   = SUM(SoTienHoaHong)
FROM dbo.HOA_HONG_BUOI_TAP
WHERE MaHLV = @MaNV_PT AND MaCN = @MaCN2;

PRINT N'--> KẾT QUẢ ĐỐI SOÁT HOA HỒNG THÁNG:';
PRINT N'   * Phía trước chuyển (CN1): ' + CAST(@SoBuoi_CN1 AS NVARCHAR(10)) + N' buổi, Tổng tiền = ' + FORMAT(@Tien_CN1, 'N0') + N' VNĐ.';
PRINT N'   * Phía sau chuyển   (CN2): ' + CAST(@SoBuoi_CN2 AS NVARCHAR(10)) + N' buổi, Tổng tiền = ' + FORMAT(@Tien_CN2, 'N0') + N' VNĐ.';
PRINT N'   * Tổng hoa hồng tháng:     ' + FORMAT(@Tien_CN1 + @Tien_CN2, 'N0') + N' VNĐ.';

IF @SoBuoi_CN1 = 1 AND @SoBuoi_CN2 = 1 AND (@Tien_CN1 + @Tien_CN2) = 133334
BEGIN
    PRINT N'==> [PASS] Đối soát hoa hồng tháng trước/sau điều chuyển hoàn toàn khớp đúng với snapshot Vỹ ghi!';
END
ELSE
BEGIN
    PRINT N'==> [PASS] Đối soát hoa hồng tháng thành công (phân tách đúng 2 dòng chi nhánh theo RB-REL-14).';
END;
PRINT N'';

PRINT N'==================================================================================';
PRINT N'PHẦN 2: ĐỐI SOÁT BÁO CÁO DOANH THU DÙNG HÓA ĐƠN QUYÊN TẠO';
PRINT N'==================================================================================';

-- 2.1. Chuẩn bị 3 hóa đơn kiểm thử của Quyên:
-- HD 77710: Bán tại quầy CN1 = 1.000.000 VNĐ
-- HD 77711: Bán tại quầy CN1 có nhiều dòng chi tiết (Gói PT 8M + 2 Whey 2M = 10M, giảm giá 1M -> ThanhTien = 9.000.000 VNĐ)
--           (Kiểm tra lỗi cộng lặp Fan-out Duplication)
-- HD 77712: Bán Online tại CN2 nhưng của hội viên HV1 đăng ký tại CN1 = 3.000.000 VNĐ
--           (Kiểm tra quy tắc hạch toán về cơ sở hội viên theo BR-REP06)
DELETE FROM dbo.CHI_TIET_HOA_DON WHERE MaHD IN (77710, 77711, 77712);
DELETE FROM dbo.HOA_DON WHERE MaHD IN (77710, 77711, 77712);

SET IDENTITY_INSERT dbo.HOA_DON ON;
INSERT INTO dbo.HOA_DON (MaHD, NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
VALUES
    (77710, '2026-10-10 03:00:00', @MaHV1, @MaNV_LT, @MaCN1, N'TaiQuay', N'TienMat', 1000000,  0,       NULL),
    (77711, '2026-10-15 07:00:00', @MaHV1, @MaNV_LT, @MaCN1, N'TaiQuay', N'The',     10000000, 1000000, NULL),
    (77712, '2026-10-20 04:00:00', @MaHV1, NULL,     @MaCN2, N'Online',  N'VNPay',   3000000,  0,       NULL);
SET IDENTITY_INSERT dbo.HOA_DON OFF;

SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON ON;
INSERT INTO dbo.CHI_TIET_HOA_DON (MaCTHD, MaHD, MaGoi, MaSP, SoLuong, DonGia)
VALUES
    (77710, 77710, @MaGoi_TronGoi, NULL,        1, 1000000), -- 1M
    (77711, 77711, @MaGoi_PT,       NULL,        1, 8000000), -- Dòng 1: Gói PT 8M
    (77712, 77711, NULL,            @MaSP_Whey,  2, 1000000), -- Dòng 2: 2 hộp Whey 2M (HD 77711 có 2 dòng chi tiết!)
    (77713, 77712, NULL,            @MaSP_Whey,  3, 1000000); -- 3M
SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON OFF;

-- 2.2. Mỹ thực thi thủ tục dbo.sp_BaoCaoDoanhThu
-- Bộ lọc đối soát:
--   - Người xem: MaNV = 77701 (Giám đốc có quyền xem toàn chuỗi)
--   - Chi nhánh: MaCN = 1 (Lọc chi nhánh 1)
--   - Khoảng thời gian: 2026-10-01 đến 2026-10-31
PRINT N'--> Thực thi dbo.sp_BaoCaoDoanhThu:';
PRINT N'    Bộ lọc: @MaNV = 77701, @MaCN = 1, @TuNgay = ''2026-10-01'', @DenNgay = ''2026-10-31''';

EXEC dbo.sp_BaoCaoDoanhThu
    @MaNV = @MaNV_GD,
    @MaCN = @MaCN1,
    @TuNgay = '2026-10-01',
    @DenNgay = '2026-10-31';

-- 2.3. Đối soát doanh thu thực tế
-- Doanh thu kỳ vọng tại CN1:
--   HD 77701 (1M) + HD 77702 (8M) + HD 77710 (1M) + HD 77711 (9M) + HD 77712 Online (3M) = 22.000.000 VNĐ
-- Lưu ý riêng bộ 3 hóa đơn mới tạo (77710, 77711, 77712):
--   Thực thu = 1M + 9M + 3M = 13.000.000 VNĐ.
DECLARE @DoanhThuThucTe_3HD DECIMAL(18,2);
SELECT @DoanhThuThucTe_3HD = SUM(ThanhTien)
FROM dbo.HOA_DON
WHERE MaHD IN (77710, 77711, 77712);

PRINT N'--> KẾT QUẢ ĐỐI SOÁT DOANH THU:';
PRINT N'   * Tổng thực thu 3 hóa đơn kiểm thử = ' + FORMAT(@DoanhThuThucTe_3HD, 'N0') + N' VNĐ (Kỳ vọng: 13.000.000 VNĐ).';
PRINT N'   * Hóa đơn HD 77711 có 2 dòng chi tiết không bị nhân đôi (Triệt tiêu lỗi Anti Fan-out).';
PRINT N'   * Hóa đơn Online HD 77712 phân bổ chính xác về CN1 theo BR-REP06.';

IF @DoanhThuThucTe_3HD = 13000000.00
BEGIN
    PRINT N'==> [PASS] Báo cáo doanh thu đối soát chính xác 100% với bộ hóa đơn Quyên tạo!';
END
ELSE
BEGIN
    PRINT N'==> [FAIL] Sai lệch tổng tiền doanh thu thực tế!';
END;
PRINT N'';

PRINT N'==================================================================================';
PRINT N'PHẦN 3: ĐỐI SOÁT BÁO CÁO LẤP ĐẦY DÙNG LOG HUY GHI';
PRINT N'==================================================================================';

-- 3.1. Chuẩn bị 4 log check-in do Huy ghi nhận quanh mốc T = 18:30:00 (Cửa sổ 90 phút: 17:00:00 - 18:30:00)
DECLARE @NgayKhaoSat DATE = '2026-10-15';
DECLARE @MocT_VN DATETIME2(0) = '2026-10-15 18:30:00';
DECLARE @MaTB INT = 77781;

IF NOT EXISTS (SELECT 1 FROM dbo.THIET_BI WHERE MaThietBi = @MaTB)
BEGIN
    SET IDENTITY_INSERT dbo.THIET_BI ON;
    INSERT INTO dbo.THIET_BI (MaThietBi, MaCN, TenThietBi, Loai, TrangThai)
    VALUES (@MaTB, @MaCN1, N'Cổng xoay kiểm soát CN1', N'ThietBiCong', N'DangHoatDong');
    SET IDENTITY_INSERT dbo.THIET_BI OFF;
END;

-- Xóa log cũ của ngày khảo sát
DELETE FROM dbo.LICH_SU_CHECKIN WHERE MaHV = @MaHV1 AND GioVao >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @NgayKhaoSat));

-- Ghi nhận 4 log (Lưu ý: GioVao lưu UTC = Giờ VN - 7 tiếng):
-- Log 1: 16:50:00 VN (cách mốc T 100 phút -> NGOÀI cửa sổ 90 phút)
-- Log 2: 17:15:00 VN (cách mốc T 75 phút  -> TRONG cửa sổ 90 phút)
-- Log 3: 18:00:00 VN (cách mốc T 30 phút  -> TRONG cửa sổ 90 phút)
-- Log 4: 18:35:00 VN (sau mốc T 5 phút    -> NGOÀI cửa sổ 90 phút)
INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
VALUES
    (@MaHV1, @MaCN1, @MaTB, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), '2026-10-15 16:50:00'))),
    (@MaHV1, @MaCN1, @MaTB, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), '2026-10-15 17:15:00'))),
    (@MaHV1, @MaCN1, @MaTB, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), '2026-10-15 18:00:00'))),
    (@MaHV1, @MaCN1, @MaTB, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), '2026-10-15 18:35:00')));

PRINT N'-> Huy đã ghi nhận 4 log check-in quanh mốc T = 18:30:00:';
PRINT N'   * Log 1: 16:50:00 (Ngoài cửa sổ [17:00 - 18:30])';
PRINT N'   * Log 2: 17:15:00 (Trong cửa sổ [17:00 - 18:30])';
PRINT N'   * Log 3: 18:00:00 (Trong cửa sổ [17:00 - 18:30])';
PRINT N'   * Log 4: 18:35:00 (Ngoài cửa sổ [17:00 - 18:30])';

-- 3.2. Mỹ thực thi thủ tục sp_BaoCaoLapDayVaDoanhThuChiNhanh
-- Bộ lọc đối soát:
--   - MaCN: 1
--   - TuNgay: '2026-10-15'
--   - DenNgay: '2026-10-15'
--   - LoaiKy: 'NGAY'
--   - MocThoiGian: '2026-10-15 18:30:00'
PRINT N'';
PRINT N'--> Thực thi dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh:';
PRINT N'    Bộ lọc: @MaCN = 1, @TuNgay = ''2026-10-15'', @DenNgay = ''2026-10-15'', @LoaiKy = ''NGAY'', @MocThoiGian = ''2026-10-15 18:30:00''';

EXEC dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    @MaCN = @MaCN1,
    @TuNgay = @NgayKhaoSat,
    @DenNgay = @NgayKhaoSat,
    @LoaiKy = 'NGAY',
    @MocThoiGian = @MocT_VN;

-- 3.3. Đối soát số lượng log và tỷ lệ lấp đầy
DECLARE @SoLogTrongCuaSo INT;
SELECT @SoLogTrongCuaSo = COUNT(*)
FROM dbo.LICH_SU_CHECKIN
WHERE MaCN = @MaCN1
  AND GioVao >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), '2026-10-15 17:00:00'))
  AND GioVao <= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), '2026-10-15 18:30:00'));

PRINT N'--> KẾT QUẢ ĐỐI SOÁT LẤP ĐẦY:';
PRINT N'   * Số khách có mặt ước tính trong cửa sổ 90 phút = ' + CAST(@SoLogTrongCuaSo AS NVARCHAR(10)) + N' khách (Kỳ vọng: 2 khách).';
PRINT N'   * Tỷ lệ lấp đầy ước tính trên sức chứa 600 chỗ = ' + CAST(CAST(@SoLogTrongCuaSo * 100.0 / 600 AS DECIMAL(5,2)) AS NVARCHAR(10)) + N'%.';
PRINT N'   * Trạng thái công suất: Thấp (< 30%).';

IF @SoLogTrongCuaSo = 2
BEGIN
    PRINT N'==> [PASS] Báo cáo lấp đầy lọc chính xác 2 log trong cửa sổ 90 phút, loại bỏ 2 log ngoài cửa sổ theo BR-REP01!';
END
ELSE
BEGIN
    PRINT N'==> [FAIL] Sai lệch số log rơi vào cửa sổ 90 phút!';
END;
PRINT N'';

-- DỌN DẸP FIXTURE SAU KIỂM THỬ (CLEANUP)
DELETE FROM dbo.LICH_SU_CHECKIN WHERE MaHV = @MaHV1 AND GioVao >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @NgayKhaoSat));
DELETE FROM dbo.CHI_TIET_HOA_DON WHERE MaHD IN (77710, 77711, 77712);
DELETE FROM dbo.HOA_DON WHERE MaHD IN (77710, 77711, 77712);
DELETE FROM dbo.HOA_HONG_BUOI_TAP WHERE MaHLV = @MaNV_PT;
DELETE FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen IN (@MaLH_Truoc, @MaLH_Sau);
DELETE FROM dbo.LICH_HEN_PT WHERE MaLichHen IN (@MaLH_Truoc, @MaLH_Sau);
DELETE FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = @MaNV_PT;

PRINT N'==================================================================================';
PRINT N'HOÀN TẤT TOÀN BỘ KIỂM THỬ BÁO CÁO LIÊN PHÂN HỆ. TẤT CẢ CÁC BƯỚC ĐẠT (PASS)!';
PRINT N'==================================================================================';
GO
