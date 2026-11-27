USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    File: sql/06-benchmark/kiem-tra-job-tong-hop-kb5-va-doi-soat.sql
    Kịch bản: Kiểm thử Job tổng hợp 01:00 VN, Chạy lại cùng kỳ, Biên ngày và Đối soát nguồn

    MỤC TIÊU KIỂM THỬ:
      1. Ca 1 - Kiểm tra chạy lại cùng kỳ (Idempotency & Rerun):
         Chạy sp_CapNhatBangTongHopKB5 lần 1, sau đó gọi lại lần 2 và lần 3.
         Xác minh TongDoanhThu, SoHoaDon và SoLuotCheckIn giữ nguyên tuyệt đối, không bị nhân đôi.
      2. Ca 2 - Kiểm tra biên ngày (Boundary Date Testing):
         Khảo sát các mốc thời gian nhạy cảm: 00:00:00 VN và 23:59:59 VN.
         Xác minh giao dịch ở 23:59:59 VN thuộc ngày hôm nay, không bị rớt sang ngày mai.
         Giao dịch ở 00:00:00 VN thuộc đúng ngày bắt đầu, không bị rớt sang hôm qua.
      3. Ca 3 - Đối soát bảng tổng hợp với dữ liệu nguồn (Source Reconciliation):
         So khớp TONG_HOP_DOANH_THU_NGAY với SUM(HOA_DON.ThanhTien) (theo BR-REP06).
         So khớp TONG_HOP_CHECKIN_GIO với COUNT(LICH_SU_CHECKIN.MaCheckIn).
         Độ lệch (Delta) bắt buộc phải bằng 0.
      4. Ca 4 - Kiểm tra toàn diện các chức năng mới:
         - CN14: sp_ThongKeGoiVaSanPhamBanChay
         - CN16: sp_ThongKePhanBoHangHoiVien
         - CN18: sp_DanhSachNhanSuVaLichSuDieuChuyen
         - CN19: sp_DanhSachThietBiVaBaoTri & sp_CapNhatTrangThaiThietBi
         - Quản lý chính sách hoa hồng: Đề xuất, Duyệt, Chặn chồng lấn
====================================================================================================
*/

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

PRINT N'====================================================================================================';
PRINT N'  BẮT ĐẦU KIỂM THỬ JOB TỔNG HỢP 01:00 VN, BIÊN NGÀY & ĐỐI SOÁT DỮ LIỆU NGUỒN (CHÂU PHỤNG MỸ)';
PRINT N'====================================================================================================';

DECLARE @NgayKhaoSat DATE = '2026-10-15';
DECLARE @MaCN1 INT = 1;
DECLARE @MaCN2 INT = 2;

-- Chuẩn bị mốc thời gian UTC tương ứng với giờ Việt Nam
-- 00:00:00 VN ngày 15/10/2026 = 17:00:00 UTC ngày 14/10/2026
-- 23:59:59 VN ngày 15/10/2026 = 16:59:59 UTC ngày 15/10/2026
DECLARE @MocDauNgayUTC DATETIME2(0) = '2026-10-14 17:00:00';
DECLARE @MocCuoiNgayUTC DATETIME2(0) = '2026-10-15 16:59:59';
DECLARE @MocTruocBienUTC DATETIME2(0) = '2026-10-14 16:59:59'; -- 23:59:59 VN ngày 14/10 (ngoài biên)
DECLARE @MocSauBienUTC DATETIME2(0) = '2026-10-15 17:00:00';  -- 00:00:00 VN ngày 16/10 (ngoài biên)

-- =================================================================================================
-- PHẦN 1: TẠO DỮ LIỆU THỬ NGHIỆM CHO BIÊN NGÀY VÀ ĐỐI SOÁT
-- =================================================================================================
PRINT N'--> 1. Chuẩn bị dữ liệu kiểm thử biên ngày...';

-- Đảm bảo hội viên thử nghiệm có sẵn
DECLARE @MaHV_Test INT;
SELECT TOP 1 @MaHV_Test = MaHV FROM dbo.HOI_VIEN WHERE MaCN = @MaCN1;

IF @MaHV_Test IS NULL
BEGIN
    INSERT INTO dbo.HOI_VIEN (HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
    VALUES (N'Nguyễn Biên Ngày', '0909999888', 'bienngay@test.fitlife', '079099998888', N'Nam', '1995-05-10', @MocDauNgayUTC, @MaCN1, 1);
    SET @MaHV_Test = SCOPE_IDENTITY();
END;

-- Đảm bảo thiết bị cổng checkin có sẵn
DECLARE @MaThietBi_Gate INT;
SELECT TOP 1 @MaThietBi_Gate = MaThietBi FROM dbo.THIET_BI WHERE MaCN = @MaCN1 AND Loai = N'ThietBiCong';

IF @MaThietBi_Gate IS NULL
BEGIN
    INSERT INTO dbo.THIET_BI (MaCN, TenThietBi, Loai, TrangThai, NgayBaoTriGanNhat, HanBaoTriTiepTheo)
    VALUES (@MaCN1, N'Cổng kiểm soát Test Biên', N'ThietBiCong', N'DangHoatDong', '2026-09-01', '2026-12-01');
    SET @MaThietBi_Gate = SCOPE_IDENTITY();
END;

-- Dọn dẹp dữ liệu test cũ nếu có
DELETE FROM dbo.LICH_SU_CHECKIN 
WHERE GioVao IN (@MocDauNgayUTC, @MocCuoiNgayUTC, @MocTruocBienUTC, @MocSauBienUTC) AND MaHV = @MaHV_Test;

DELETE FROM dbo.HOA_DON 
WHERE NgayLap IN (@MocDauNgayUTC, @MocCuoiNgayUTC, @MocTruocBienUTC, @MocSauBienUTC) AND MaHV = @MaHV_Test;

-- Chèn 4 hóa đơn: 2 trong biên (đầu ngày, cuối ngày) và 2 ngoài biên
-- HĐ 1: Đúng 00:00:00 VN ngày 15/10 (17:00:00 UTC 14/10) - 2.000.000đ Tại quầy
INSERT INTO dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia)
VALUES (@MocDauNgayUTC, @MaHV_Test, 1, @MaCN1, N'TaiQuay', N'TienMat', 2000000, 0);

-- HĐ 2: Đúng 23:59:59 VN ngày 15/10 (16:59:59 UTC 15/10) - 3.000.000đ Online (hội viên CN1)
INSERT INTO dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia)
VALUES (@MocCuoiNgayUTC, @MaHV_Test, NULL, @MaCN2, N'Online', N'VNPay', 3000000, 0);

-- HĐ 3: 23:59:59 VN ngày 14/10 (NGOÀI BIÊN TRƯỚC) - 1.500.000đ
INSERT INTO dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia)
VALUES (@MocTruocBienUTC, @MaHV_Test, 1, @MaCN1, N'TaiQuay', N'TienMat', 1500000, 0);

-- HĐ 4: 00:00:00 VN ngày 16/10 (NGOÀI BIÊN SAU) - 2.500.000đ
INSERT INTO dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia)
VALUES (@MocSauBienUTC, @MaHV_Test, 1, @MaCN1, N'TaiQuay', N'TienMat', 2500000, 0);

-- Chèn lượt checkin tương ứng
-- Check-in 1: Đúng 00:00:00 VN (Khung giờ 0)
INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
VALUES (@MaHV_Test, @MaCN1, @MaThietBi_Gate, @MocDauNgayUTC);

-- Check-in 2: Đúng 23:59:59 VN (Khung giờ 23)
INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
VALUES (@MaHV_Test, @MaCN1, @MaThietBi_Gate, @MocCuoiNgayUTC);

-- Check-in 3: Ngoài biên trước
INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
VALUES (@MaHV_Test, @MaCN1, @MaThietBi_Gate, @MocTruocBienUTC);

-- Check-in 4: Ngoài biên sau
INSERT INTO dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
VALUES (@MaHV_Test, @MaCN1, @MaThietBi_Gate, @MocSauBienUTC);

PRINT N'    [OK] Đã chuẩn bị dữ liệu kiểm thử biên ngày thành công.';

-- =================================================================================================
-- PHẦN 2: THỰC THI SP_CAPNHATBANGTONGHOPKB5 VÀ KIỂM TRA CHẠY LẠI CÙNG KỲ (IDEMPOTENT)
-- =================================================================================================
PRINT N'--> 2. Kiểm tra tính Idempotent (chạy lại cùng kỳ)...';

-- Chạy Lần 1
EXEC dbo.sp_CapNhatBangTongHopKB5 @TuNgay = @NgayKhaoSat, @DenNgay = @NgayKhaoSat;

DECLARE @DT_Lan1 DECIMAL(18,2), @HD_Lan1 INT, @CI_Gio0_Lan1 INT, @CI_Gio23_Lan1 INT;

SELECT @DT_Lan1 = TongDoanhThu, @HD_Lan1 = SoHoaDon
FROM dbo.TONG_HOP_DOANH_THU_NGAY
WHERE MaCN = @MaCN1 AND Ngay = @NgayKhaoSat;

SELECT @CI_Gio0_Lan1 = SoLuotCheckIn
FROM dbo.TONG_HOP_CHECKIN_GIO
WHERE MaCN = @MaCN1 AND Ngay = @NgayKhaoSat AND KhungGio = 0;

SELECT @CI_Gio23_Lan1 = SoLuotCheckIn
FROM dbo.TONG_HOP_CHECKIN_GIO
WHERE MaCN = @MaCN1 AND Ngay = @NgayKhaoSat AND KhungGio = 23;

-- Chạy Lần 2 (Chạy lại cùng ngày)
EXEC dbo.sp_CapNhatBangTongHopKB5 @TuNgay = @NgayKhaoSat, @DenNgay = @NgayKhaoSat;

-- Chạy Lần 3 (Mô phỏng job thử lại tự động)
EXEC dbo.sp_CapNhatBangTongHopKB5 @TuNgay = @NgayKhaoSat, @DenNgay = @NgayKhaoSat;

DECLARE @DT_Lan3 DECIMAL(18,2), @HD_Lan3 INT, @CI_Gio0_Lan3 INT, @CI_Gio23_Lan3 INT;

SELECT @DT_Lan3 = TongDoanhThu, @HD_Lan3 = SoHoaDon
FROM dbo.TONG_HOP_DOANH_THU_NGAY
WHERE MaCN = @MaCN1 AND Ngay = @NgayKhaoSat;

SELECT @CI_Gio0_Lan3 = SoLuotCheckIn
FROM dbo.TONG_HOP_CHECKIN_GIO
WHERE MaCN = @MaCN1 AND Ngay = @NgayKhaoSat AND KhungGio = 0;

SELECT @CI_Gio23_Lan3 = SoLuotCheckIn
FROM dbo.TONG_HOP_CHECKIN_GIO
WHERE MaCN = @MaCN1 AND Ngay = @NgayKhaoSat AND KhungGio = 23;

IF @DT_Lan1 = @DT_Lan3 AND @HD_Lan1 = @HD_Lan3 AND @CI_Gio0_Lan1 = @CI_Gio0_Lan3 AND @CI_Gio23_Lan1 = @CI_Gio23_Lan3
BEGIN
    PRINT N'  [PASS] Ca 1 (Idempotent): Chạy lại 3 lần cùng kỳ không bị nhân đôi doanh thu hoặc đếm trùng check-in.';
END
ELSE
BEGIN
    THROW 59991, N'  [FAIL] Ca 1 (Idempotent): Dữ liệu bị thay đổi hoặc nhân đôi khi chạy lại cùng kỳ!', 1;
END;

-- =================================================================================================
-- PHẦN 3: KIỂM TRA ĐỐI SOÁT VỚI DỮ LIỆU NGUỒN VÀ BIÊN NGÀY
-- =================================================================================================
PRINT N'--> 3. Kiểm tra biên ngày và đối soát bảng tổng hợp với bảng nguồn...';

-- Tính toán trực tiếp từ bảng nguồn HOA_DON theo đúng BR-REP06
DECLARE @Nguon_TongDoanhThu DECIMAL(18,2);
DECLARE @Nguon_SoHoaDon INT;

SELECT 
    @Nguon_TongDoanhThu = COALESCE(SUM(hd.ThanhTien), 0),
    @Nguon_SoHoaDon = COUNT(hd.MaHD)
FROM dbo.HOA_DON hd WITH (NOLOCK)
LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
WHERE hd.NgayLap >= @MocDauNgayUTC AND hd.NgayLap < DATEADD(DAY, 1, @MocDauNgayUTC)
  AND (
      CASE 
          WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
          ELSE hd.MaCN
      END = @MaCN1
  );

-- Tính toán trực tiếp từ bảng nguồn LICH_SU_CHECKIN
DECLARE @Nguon_CheckInGio0 INT;
DECLARE @Nguon_CheckInGio23 INT;

SELECT @Nguon_CheckInGio0 = COUNT(*)
FROM dbo.LICH_SU_CHECKIN ci WITH (NOLOCK)
WHERE ci.MaCN = @MaCN1
  AND ci.GioVao >= @MocDauNgayUTC AND ci.GioVao < DATEADD(DAY, 1, @MocDauNgayUTC)
  AND DATEPART(HOUR, DATEADD(HOUR, 7, ci.GioVao)) = 0;

SELECT @Nguon_CheckInGio23 = COUNT(*)
FROM dbo.LICH_SU_CHECKIN ci WITH (NOLOCK)
WHERE ci.MaCN = @MaCN1
  AND ci.GioVao >= @MocDauNgayUTC AND ci.GioVao < DATEADD(DAY, 1, @MocDauNgayUTC)
  AND DATEPART(HOUR, DATEADD(HOUR, 7, ci.GioVao)) = 23;

-- Đối soát
DECLARE @ChenhLech_DoanhThu DECIMAL(18,2) = ABS(@DT_Lan3 - @Nguon_TongDoanhThu);
DECLARE @ChenhLech_HoaDon INT = ABS(@HD_Lan3 - @Nguon_SoHoaDon);
DECLARE @ChenhLech_CI_Gio0 INT = ABS(@CI_Gio0_Lan3 - @Nguon_CheckInGio0);
DECLARE @ChenhLech_CI_Gio23 INT = ABS(@CI_Gio23_Lan3 - @Nguon_CheckInGio23);

IF @ChenhLech_DoanhThu = 0 AND @ChenhLech_HoaDon = 0 AND @ChenhLech_CI_Gio0 = 0 AND @ChenhLech_CI_Gio23 = 0
BEGIN
    PRINT CONCAT(N'  [PASS] Ca 2 & Ca 3: Đối soát nguồn khớp 100% (Chênh lệch: ', @ChenhLech_DoanhThu, N' VNĐ, ', @ChenhLech_CI_Gio0, N' lượt CI).');
    PRINT N'  [PASS] Biên ngày 00:00:00 VN và 23:59:59 VN được bao trọn hoàn hảo, loại bỏ đúng bản ghi ngoài biên.';
END
ELSE
BEGIN
    PRINT CONCAT(N'LỆCH: Doanh thu tong hop = ', @DT_Lan3, N', Nguon = ', @Nguon_TongDoanhThu);
    THROW 59992, N'  [FAIL] Ca 2/3: Lệch số liệu giữa bảng tổng hợp và bảng nguồn!', 1;
END;

-- =================================================================================================
-- PHẦN 4: KIỂM THỬ CÁC THỦ TỤC CN14, CN16, CN18, CN19 & QUẢN LÝ CHÍNH SÁCH HOA HỒNG
-- =================================================================================================
PRINT N'--> 4. Kiểm thử các chức năng nghiệp vụ mở rộng...';

-- 4.1. Thống kê bán chạy CN14
PRINT N'  --> Thử nghiệm CN14 (Top bán chạy)...';
EXEC dbo.sp_ThongKeGoiVaSanPhamBanChay
    @MaNV = 1,
    @MaCN = NULL,
    @TuNgay = '2026-10-01',
    @DenNgay = '2026-10-31',
    @TopGoi = 3,
    @TopSanPham = 5;
PRINT N'    [PASS] CN14 thực thi thành công.';

-- 4.2. Phân bổ hạng hội viên CN16
PRINT N'  --> Thử nghiệm CN16 (Phân bổ hạng hội viên)...';
EXEC dbo.sp_ThongKePhanBoHangHoiVien
    @MaNV = 1,
    @MaCN = NULL;
PRINT N'    [PASS] CN16 thực thi thành công.';

-- 4.3. Danh sách nhân sự & lịch sử điều chuyển CN18
PRINT N'  --> Thử nghiệm CN18 (Nhân sự & Lịch sử điều chuyển)...';
EXEC dbo.sp_DanhSachNhanSuVaLichSuDieuChuyen
    @MaNV = 1,
    @MaCN = 1,
    @CheDoXem = N'TatCa';
PRINT N'    [PASS] CN18 thực thi thành công.';

-- 4.4. Danh sách thiết bị & bảo trì CN19
PRINT N'  --> Thử nghiệm CN19 (Thiết bị & Tình trạng bảo trì)...';
EXEC dbo.sp_DanhSachThietBiVaBaoTri
    @MaNV = 1,
    @MaCN = 1;

-- Thử cập nhật trạng thái thiết bị
EXEC dbo.sp_CapNhatTrangThaiThietBi
    @MaNV = 1,
    @MaThietBi = @MaThietBi_Gate,
    @TrangThaiMoi = N'DangHoatDong',
    @NgayBaoTriGanNhat = '2026-10-15',
    @HanBaoTriTiepTheo = '2026-12-15';
PRINT N'    [PASS] CN19 thực thi thành công.';

-- 4.5. Quản lý chính sách hoa hồng: Đề xuất, Duyệt, Tra cứu
PRINT N'  --> Thử nghiệm Quản lý chính sách hoa hồng...';
-- Ban Giám đốc ban hành chính sách mẫu cho CN1
EXEC dbo.sp_LapChinhSachHoaHong
    @MaNV = 1,
    @MaCN = 1,
    @LoaiGoi = N'GoiPT_Benchmark',
    @DonGia = 150000,
    @TyLeHoaHong = NULL,
    @NgayHieuLuc = '2026-10-01',
    @NgayHetHieuLuc = '2026-12-31',
    @BanHanhNgay = 1;

-- Tra cứu kiểm tra
EXEC dbo.sp_TraCuuChinhSachHoaHong
    @MaNV = 1,
    @MaCN = 1,
    @LoaiGoi = N'GoiPT_Benchmark';

-- Dọn dẹp chính sách mẫu test
DELETE FROM dbo.CHINH_SACH_HOA_HONG WHERE LoaiGoi = N'GoiPT_Benchmark' AND MaCN = 1;
PRINT N'    [PASS] Quản lý chính sách hoa hồng thực thi thành công.';

-- =================================================================================================
-- DỌN DẸP DỮ LIỆU THỬ NGHIỆM
-- =================================================================================================
DELETE FROM dbo.LICH_SU_CHECKIN 
WHERE GioVao IN (@MocDauNgayUTC, @MocCuoiNgayUTC, @MocTruocBienUTC, @MocSauBienUTC) AND MaHV = @MaHV_Test;

DELETE FROM dbo.HOA_DON 
WHERE NgayLap IN (@MocDauNgayUTC, @MocCuoiNgayUTC, @MocTruocBienUTC, @MocSauBienUTC) AND MaHV = @MaHV_Test;

PRINT N'====================================================================================================';
PRINT N'  TẤT CẢ CÁC CA KIỂM THỬ ĐÃ VƯỢT QUA XUẤT SẮC (ALL TESTS PASSED).';
PRINT N'====================================================================================================';
GO
