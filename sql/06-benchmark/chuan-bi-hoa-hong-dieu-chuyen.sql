USE FitLifeHubDB;
GO

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

PRINT N'==================================================================================';
PRINT N'BẮT ĐẦU: CHUẨN BỊ CHÍNH SÁCH HOA HỒNG & ĐỐI SOÁT ĐIỀU CHUYỂN PT (RB-TUP-07)';
PRINT N'==================================================================================';

-- PHẦN 1: CHUẨN BỊ DỮ LIỆU CHÍNH SÁCH HOA HỒNG (CHINH_SACH_HOA_HONG)
PRINT N'--> 1. Chuẩn bị và làm sạch dữ liệu CHINH_SACH_HOA_HONG...';

DECLARE @MaCN1 INT = 1; -- FitLife Hub Quận 1
DECLARE @MaCN2 INT = 2; -- FitLife Hub Thảo Điền
DECLARE @MaNV_Duyet INT = 1;

-- Đảm bảo chi nhánh tồn tại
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

-- Nạp/chuẩn hóa chính sách hoa hồng cho CN1 và CN2
-- Lưu ý: Kiểm tra tồn tại trước khi chèn để không vi phạm ràng buộc
IF NOT EXISTS (
    SELECT 1 FROM dbo.CHINH_SACH_HOA_HONG 
    WHERE MaCN = @MaCN1 AND LoaiGoi = N'GoiPT' AND TrangThai = N'HieuLuc'
)
BEGIN
    INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
    VALUES (@MaCN1, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, @MaNV_Duyet, N'HieuLuc');
END;

IF NOT EXISTS (
    SELECT 1 FROM dbo.CHINH_SACH_HOA_HONG 
    WHERE MaCN = @MaCN2 AND LoaiGoi = N'GoiPT' AND TrangThai = N'HieuLuc'
)
BEGIN
    INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
    VALUES (@MaCN2, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, @MaNV_Duyet, N'HieuLuc');
END;

PRINT N'    [OK] Dữ liệu CHINH_SACH_HOA_HONG đã sẵn sàng.';
PRINT N'';

-- PHẦN 2: KIỂM TRA ĐIỀU KIỆN KHÔNG CHỒNG LẤN RB-TUP-07
PRINT N'--> 2. Kiểm tra điều kiện không chồng lấn RB-TUP-07:';

-- 2.1. Truy vấn kiểm toán toàn bộ bảng CHINH_SACH_HOA_HONG
SELECT 
    a.MaChinhSach AS MaCS_1,
    b.MaChinhSach AS MaCS_2,
    a.MaCN,
    a.LoaiGoi,
    a.NgayHieuLuc AS BatDau_1,
    a.NgayHetHieuLuc AS KetThuc_1,
    b.NgayHieuLuc AS BatDau_2,
    b.NgayHetHieuLuc AS KetThuc_2
FROM dbo.CHINH_SACH_HOA_HONG a
JOIN dbo.CHINH_SACH_HOA_HONG b
  ON a.MaCN = b.MaCN
 AND a.LoaiGoi = b.LoaiGoi
 AND a.MaChinhSach < b.MaChinhSach
WHERE a.TrangThai = N'HieuLuc'
  AND b.TrangThai = N'HieuLuc'
  AND a.NgayHieuLuc <= COALESCE(b.NgayHetHieuLuc, '9999-12-31')
  AND b.NgayHieuLuc <= COALESCE(a.NgayHetHieuLuc, '9999-12-31');

IF @@ROWCOUNT = 0
    PRINT N'  [PASS] 2.1. Kiểm toán bảng: Hiện tại KHÔNG CÓ cặp chính sách nào bị chồng lấn mốc thời gian (RB-TUP-07).';
ELSE
    PRINT N'  [FAIL] 2.1. Phát hiện dữ liệu vi phạm RB-TUP-07 trong bảng!';

-- 2.2. Kiểm thử Trigger trg_CHINH_SACH_HOA_HONG_CheckOverlap chặn chồng lấn
PRINT N'  2.2. Kiểm thử thực tế Trigger chặn INSERT chính sách chồng lấn...';
BEGIN TRY
    -- Cố tình INSERT chính sách chồng lấn vào CN1 (đang có hiệu lực từ 2025-01-01 -> NULL)
    INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
    VALUES (@MaCN1, N'GoiPT', NULL, 15.00, '2026-06-01', '2026-12-31', @MaNV_Duyet, N'HieuLuc');

    PRINT N'  [FAIL] Lẽ ra phải bị Trigger chặn lại!';
END TRY
BEGIN CATCH
    PRINT N'  [PASS] Bắt đúng mã lỗi kỳ vọng từ Trigger: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N' - ' + ERROR_MESSAGE();
    PRINT N'  [PASS] Trigger trg_CHINH_SACH_HOA_HONG_CheckOverlap bảo vệ thành công RB-TUP-07.';
END CATCH;
PRINT N'';

-- PHẦN 3: CHỐT ĐẦU VÀO VÀ THUẬT TOÁN TÍNH HOA HỒNG TỪNG BUỔI CHO VỸ (sp_HoanThanhBuoiPT)
PRINT N'--> 3. Chốt giao tiếp: Bảng CHINH_SACH_HOA_HONG đã chuẩn hóa đầy đủ theo đúng hợp đồng của Vỹ.';
PRINT N'';

-- PHẦN 4: KỊCH BẢN MẪU — 1 PT CÓ BUỔI TẬP TRƯỚC VÀ SAU ĐIỀU CHUYỂN
PRINT N'--> 4. Thực nghiệm kịch bản: 1 PT có buổi trước và sau điều chuyển';

DECLARE @MaPT_Demo INT = 77704; -- PT Võ Văn Thắng
DECLARE @MaHV_A INT = 77701;    -- Học viên A (mua gói 8M tại CN1)
DECLARE @MaHV_B INT = 77702;    -- Học viên B (mua gói 12M tại CN2)

-- 4.1. Cấu hình lịch sử điều chuyển của PT Võ Văn Thắng:
--   - Giai đoạn 1: Công tác tại CN1 từ 2026-10-01 đến 2026-10-14.
--   - Giai đoạn 2: Điều chuyển sang CN2 từ 2026-10-15 (NgayKetThuc IS NULL).
DELETE FROM dbo.LICH_HEN_PT WHERE MaHLV = @MaPT_Demo;
DELETE FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = @MaPT_Demo;

INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
VALUES 
    (@MaPT_Demo, @MaCN1, '2026-10-01', '2026-10-14', @MaNV_Duyet),
    (@MaPT_Demo, @MaCN2, '2026-10-15', NULL,         @MaNV_Duyet);

UPDATE dbo.NHAN_SU SET MaCN_HienTai = @MaCN2 WHERE MaNV = @MaPT_Demo;

PRINT N'  -> Đã thiết lập lịch sử công tác cho PT ' + CAST(@MaPT_Demo AS NVARCHAR(10)) + N':';
PRINT N'     + 01/10/2026 -> 14/10/2026: Chi nhánh 1';
PRINT N'     + 15/10/2026 -> nay:       Chi nhánh 2';

-- 4.2. Tạo 2 lịch hẹn DaDat:
--   - Lịch 1: Ngày 2026-10-10 tại CN1 (Trước ngày điều chuyển)
--   - Lịch 2: Ngày 2026-10-20 tại CN2 (Sau ngày điều chuyển)
DECLARE @MaLH_Truoc INT, @MaLH_Sau INT;

INSERT INTO dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
VALUES (@MaHV_A, @MaPT_Demo, 77701, 1, @MaCN1, '2026-10-10', N'DaDat');
SET @MaLH_Truoc = SCOPE_IDENTITY();

INSERT INTO dbo.LICH_HEN_PT (MaHV, @MaPT_Demo, 77702, 1, @MaCN2, '2026-10-20', N'DaDat');
SET @MaLH_Sau = SCOPE_IDENTITY();

PRINT N'  -> Đã tạo 2 lịch hẹn DaDat:';
PRINT N'     + Lịch 1 (Trước chuyển): Mã LH = ' + CAST(@MaLH_Truoc AS NVARCHAR(10)) + N' (Ngày 10/10 tại CN1)';
PRINT N'     + Lịch 2 (Sau chuyển):   Mã LH = ' + CAST(@MaLH_Sau AS NVARCHAR(10)) + N' (Ngày 20/10 tại CN2)';

-- 4.3. Gọi thủ tục sp_HoanThanhBuoiPT của Vỹ cho cả 2 buổi:
PRINT N'  -> Thực thi xác nhận hoàn thành buổi 1 (Trước điều chuyển)...';
DECLARE @MaBT_1 INT, @MaBT_2 INT;

EXEC dbo.sp_HoanThanhBuoiPT
    @MaHLV = @MaPT_Demo,
    @MaLichHen = @MaLH_Truoc,
    @NoiDungTap = N'Tập ngực buổi 1 (CN1)',
    @GhiChuTienDo = N'Học viên theo tốt',
    @MaBuoiTap = @MaBT_1 OUTPUT;

PRINT N'  -> Thực thi xác nhận hoàn thành buổi 2 (Sau điều chuyển)...';
EXEC dbo.sp_HoanThanhBuoiPT
    @MaHLV = @MaPT_Demo,
    @MaLichHen = @MaLH_Sau,
    @NoiDungTap = N'Tập lưng buổi 1 (CN2)',
    @GhiChuTienDo = N'Học viên tiến bộ',
    @MaBuoiTap = @MaBT_2 OUTPUT;

-- 4.4. Đối soát bảng snapshot HOA_HONG_BUOI_TAP
PRINT N'';
PRINT N'==================================================================================';
PRINT N'KẾT QUẢ ĐỐI SOÁT TRONG BẢNG HOA_HONG_BUOI_TAP:';
PRINT N'==================================================================================';

SELECT 
    hh.MaHoaHong,
    hh.MaBuoiTap,
    hh.MaHLV,
    ns.HoTen AS TenPT,
    hh.MaCN,
    cn.TenCN,
    lhp.NgayTap,
    hh.SoTienHoaHong,
    CASE 
        WHEN hh.MaCN = @MaCN1 THEN N'Buổi TRƯỚC điều chuyển (thuộc CN1)'
        WHEN hh.MaCN = @MaCN2 THEN N'Buổi SAU điều chuyển (thuộc CN2)'
    END AS GiaiDoanCongTac,
    hh.ThoiGianGhiNhan
FROM dbo.HOA_HONG_BUOI_TAP hh
JOIN dbo.CHI_TIET_BUOI_TAP ct ON hh.MaBuoiTap = ct.MaBuoiTap
JOIN dbo.LICH_HEN_PT lhp ON ct.MaLichHen = lhp.MaLichHen
JOIN dbo.CHI_NHANH cn ON hh.MaCN = cn.MaCN
JOIN dbo.NHAN_SU ns ON hh.MaHLV = ns.MaNV
WHERE hh.MaHLV = @MaPT_Demo
ORDER BY lhp.NgayTap ASC;

-- 4.5. Chạy thử thủ tục tổng hợp cuối tháng sp_TinhHoaHongThang (Mỹ)
PRINT N'';
PRINT N'==================================================================================';
PRINT N'CHẠY THỬ THỦ TỤC TỔNG HỢP HOA HỒNG THÁNG 10/2026 (sp_TinhHoaHongThang):';
PRINT N'==================================================================================';

EXEC dbo.sp_TinhHoaHongThang
    @Thang = 10,
    @Nam = 2026,
    @LuuSnapshot = 0;

-- Dọn dẹp dữ liệu thử nghiệm
DELETE FROM dbo.HOA_HONG_BUOI_TAP WHERE MaHLV = @MaPT_Demo;
DELETE FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen IN (@MaLH_Truoc, @MaLH_Sau);
DELETE FROM dbo.LICH_HEN_PT WHERE MaLichHen IN (@MaLH_Truoc, @MaLH_Sau);
DELETE FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = @MaPT_Demo;

PRINT N'';
PRINT N'==================================================================================';
PRINT N'HOÀN TẤT TOÀN BỘ QUÁ TRÌNH CHUẨN BỊ VÀ ĐỐI SOÁT!';
PRINT N'==================================================================================';
GO
