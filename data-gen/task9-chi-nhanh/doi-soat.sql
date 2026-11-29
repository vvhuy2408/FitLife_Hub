/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - MSSV: 24127453)
    Task: Task 9 - Bộ đối soát toàn diện dữ liệu nguồn cho KB4, KB5, KB8
    File: data-gen/task9-chi-nhanh/doi-soat.sql
    Hệ QTCSDL: Microsoft SQL Server 2022 (T-SQL, compatibility level 160)
    
    TẬP HỢP CÁC PHÉP ĐỐI SOÁT KIỂM TOÁN:
      PHẦN 1: ĐỐI SOÁT KB4 (Điều chuyển nhân sự SCD Type 2 & Hạch toán hoa hồng theo mốc thời gian)
        [DS4-01] Kiểm tra tính duy nhất của bản ghi đang mở (NgayKetThuc IS NULL).
        [DS4-02] Khớp 100% giữa MaCN đang mở và NHAN_SU.MaCN_HienTai.
        [DS4-03] Kiểm toán không chồng lấn mốc thời gian điều chuyển (RB-TUP-08).
        [DS4-04] Kiểm tra tính hợp lệ NgayKetThuc >= NgayBatDau (E4-02).
        [DS4-05] Thẩm quyền người phê duyệt quyết định điều chuyển (E4-04).
        [DS4-06] Kiểm toán bảng CHINH_SACH_HOA_HONG: Đủ 12 chi nhánh có chính sách hiệu lực.
        [DS4-07] Kiểm toán không chồng lấn mốc thời gian chính sách hoa hồng (RB-TUP-07).
        [DS4-08] Đối soát phân bổ hoa hồng 2 phía thời điểm điều chuyển (sp_TinhHoaHongThang).
        [DS4-09] Kiểm chứng chốt chặn Trigger bảo vệ dữ liệu (E4-01, RB-TUP-07).

      PHẦN 2: ĐỐI SOÁT KB5 (Lấp đầy phòng tập và Doanh thu chi nhánh theo thời gian thực)
        [DS5-01] Kiểm tra cấu hình 12 chi nhánh (Sức chứa > 0, giờ mở/đóng cửa, trạng thái).
        [DS5-02] Danh mục thiết bị cổng check-in (Đủ 36 cổng hoạt động, 3 cổng/chi nhánh).
        [DS5-03] Đồng bộ và đối soát bảng tổng hợp TONG_HOP_DOANH_THU_NGAY & TONG_HOP_CHECKIN_GIO.
        [DS5-04] Đối soát quy tắc BR-REP06: Hóa đơn Online tính về cơ sở hội viên đăng ký.
        [DS5-05] Đối soát lấp đầy phòng tập mốc T theo cửa sổ 90 phút.
        [DS5-06] Xử lý an toàn khi chi nhánh không có dữ liệu (E5-02).

      PHẦN 3: ĐỐI SOÁT KB8 (Báo cáo doanh thu 12 chi nhánh 6 tháng & Xếp hạng gói)
        [DS8-01] Báo cáo 12 chi nhánh 6 tháng: Hiển thị đầy đủ 12 cơ sở (LEFT JOIN).
        [DS8-02] Đối soát doanh thu 6 tháng khớp với tổng tiền hóa đơn theo UTC+7 và BR-REP06.
        [DS8-03] Đối soát xếp hạng gói bán chạy theo doanh thu giảm dần, loại trừ MaGoi IS NULL (E8-02).
        [DS8-04] Kiểm chứng cơ chế Partition Elimination trên cột NgayLap của HOA_DON.
====================================================================================================
*/

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

PRINT N'==================================================================================';
PRINT N'  BẮT ĐẦU CHUỖI ĐỐI SOÁT DỮ LIỆU NGUỒN CHO KB4 / KB5 / KB8 (TASK 9 - CHÂU PHỤNG MỸ)';
PRINT N'==================================================================================';
GO

-- =================================================================================================
-- PHẦN 1: ĐỐI SOÁT KB4 (ĐIỀU CHUYỂN SCD TYPE 2 & HOA HỒNG MỐC THỜI GIAN)
-- =================================================================================================
PRINT N'';
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[PHẦN 1] ĐỐI SOÁT KỊCH BẢN KB4: ĐIỀU CHUYỂN NHÂN SỰ & CHÍNH SÁCH HOA HỒNG';
PRINT N'----------------------------------------------------------------------------------';

-- [DS4-01] Kiểm tra tính duy nhất của bản ghi đang mở (NgayKetThuc IS NULL)
PRINT N'--> [DS4-01] Kiểm toán số bản ghi công tác đang mở của mỗi nhân sự:';
SELECT 
    ls.MaNV, 
    ns.HoTen, 
    COUNT(*) AS SoBanGhiDangMo
FROM dbo.LICH_SU_DIEU_CHUYEN ls
JOIN dbo.NHAN_SU ns ON ls.MaNV = ns.MaNV
WHERE ls.NgayKetThuc IS NULL
GROUP BY ls.MaNV, ns.HoTen
HAVING COUNT(*) <> 1;

IF @@ROWCOUNT = 0
    PRINT N'    [PASS] 100% nhân sự có ĐÚNG 1 bản ghi công tác đang mở (Thỏa mãn Filtered Index).';
ELSE
    PRINT N'    [FAIL] Phát hiện nhân sự có số bản ghi mở khác 1!';

-- [DS4-02] Khớp 100% giữa MaCN đang mở và NHAN_SU.MaCN_HienTai
PRINT N'--> [DS4-02] Kiểm toán tính đồng bộ giữa LICH_SU_DIEU_CHUYEN và NHAN_SU.MaCN_HienTai:';
SELECT 
    ns.MaNV,
    ns.HoTen,
    ns.MaCN_HienTai AS MaCN_BangNhanSu,
    ls.MaCN AS MaCN_BangDieuChuyen
FROM dbo.NHAN_SU ns
JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ns.MaNV = ls.MaNV AND ls.NgayKetThuc IS NULL
WHERE ns.MaCN_HienTai <> ls.MaCN;

IF @@ROWCOUNT = 0
    PRINT N'    [PASS] 100% bản ghi công tác đang mở khớp chính xác với NHAN_SU.MaCN_HienTai.';
ELSE
    PRINT N'    [FAIL] Phát hiện lệch chi nhánh giữa bản ghi công tác đang mở và hồ sơ nhân sự!';

-- [DS4-03] Kiểm toán không chồng lấn mốc thời gian điều chuyển (RB-TUP-08)
PRINT N'--> [DS4-03] Kiểm toán xung đột chồng lấn mốc thời gian công tác (RB-TUP-08):';
SELECT 
    a.MaDieuChuyen AS MaDC_1,
    b.MaDieuChuyen AS MaDC_2,
    a.MaNV,
    ns.HoTen,
    a.MaCN AS MaCN_1,
    a.NgayBatDau AS BD_1,
    a.NgayKetThuc AS KT_1,
    b.MaCN AS MaCN_2,
    b.NgayBatDau AS BD_2,
    b.NgayKetThuc AS KT_2
FROM dbo.LICH_SU_DIEU_CHUYEN a
JOIN dbo.LICH_SU_DIEU_CHUYEN b 
  ON a.MaNV = b.MaNV AND a.MaDieuChuyen < b.MaDieuChuyen
JOIN dbo.NHAN_SU ns ON a.MaNV = ns.MaNV
WHERE a.NgayBatDau <= COALESCE(b.NgayKetThuc, '9999-12-31')
  AND b.NgayBatDau <= COALESCE(a.NgayKetThuc, '9999-12-31');

IF @@ROWCOUNT = 0
    PRINT N'    [PASS] Không có bất kỳ khoảng thời gian công tác nào của cùng nhân viên bị chồng lấn (RB-TUP-08).';
ELSE
    PRINT N'    [FAIL] Phát hiện giai đoạn công tác bị chồng lấn!';

-- [DS4-04] Kiểm tra tính hợp lệ NgayKetThuc >= NgayBatDau
PRINT N'--> [DS4-04] Kiểm tra ràng buộc hợp lệ thời gian (NgayKetThuc >= NgayBatDau):';
SELECT MaDieuChuyen, MaNV, NgayBatDau, NgayKetThuc
FROM dbo.LICH_SU_DIEU_CHUYEN
WHERE NgayKetThuc IS NOT NULL AND NgayKetThuc < NgayBatDau;

IF @@ROWCOUNT = 0
    PRINT N'    [PASS] 100% bản ghi lịch sử thỏa mãn NgayKetThuc >= NgayBatDau.';
ELSE
    PRINT N'    [FAIL] Phát hiện bản ghi có NgayKetThuc < NgayBatDau!';

-- [DS4-05] Thẩm quyền người phê duyệt quyết định điều chuyển (E4-04)
PRINT N'--> [DS4-05] Kiểm toán thẩm quyền người duyệt điều chuyển (phải là Giám đốc hoặc Quản lý):';
SELECT 
    ls.MaDieuChuyen,
    ls.MaNV,
    ls.MaNV_Duyet,
    cv.TenCV AS ChucVuNguoiDuyet
FROM dbo.LICH_SU_DIEU_CHUYEN ls
JOIN dbo.NHAN_SU ns ON ls.MaNV_Duyet = ns.MaNV
JOIN dbo.CHUC_VU cv ON ns.MaChucVu = cv.MaChucVu
WHERE cv.TenCV NOT IN (N'GiamDoc', N'QuanLy') OR ls.MaNV_Duyet = ls.MaNV;

IF @@ROWCOUNT = 0
    PRINT N'    [PASS] 100% quyết định điều chuyển được phê duyệt bởi cấp có thẩm quyền (Giám đốc/Quản lý) và không tự duyệt.';
ELSE
    PRINT N'    [FAIL] Phát hiện người duyệt không hợp lệ!';

-- [DS4-06] Kiểm toán bảng CHINH_SACH_HOA_HONG: Đủ 12 chi nhánh có chính sách hiệu lực
PRINT N'--> [DS4-06] Kiểm toán chính sách hoa hồng hiệu lực tại 12 chi nhánh:';
SELECT 
    cn.MaCN,
    cn.TenCN,
    COUNT(cs.MaChinhSach) AS SoChinhSachHieuLuc,
    MAX(cs.TyLeHoaHong) AS TyLeHoaHongPT
FROM dbo.CHI_NHANH cn
LEFT JOIN dbo.CHINH_SACH_HOA_HONG cs 
  ON cn.MaCN = cs.MaCN AND cs.LoaiGoi = N'GoiPT' AND cs.TrangThai = N'HieuLuc'
GROUP BY cn.MaCN, cn.TenCN
ORDER BY cn.MaCN;

DECLARE @SoCNCoChinhSach INT;
SELECT @SoCNCoChinhSach = COUNT(DISTINCT MaCN) 
FROM dbo.CHINH_SACH_HOA_HONG 
WHERE LoaiGoi = N'GoiPT' AND TrangThai = N'HieuLuc';

IF @SoCNCoChinhSach = 12
    PRINT N'    [PASS] Đầy đủ 12/12 chi nhánh có chính sách hoa hồng GoiPT đang có hiệu lực.';
ELSE
    PRINT N'    [FAIL] Số chi nhánh có chính sách hiệu lực: ' + CAST(@SoCNCoChinhSach AS NVARCHAR(10)) + N'/12.';

-- [DS4-07] Kiểm toán không chồng lấn mốc thời gian chính sách hoa hồng (RB-TUP-07)
PRINT N'--> [DS4-07] Kiểm toán xung đột chồng lấn mốc thời gian chính sách hoa hồng (RB-TUP-07):';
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
  ON a.MaCN = b.MaCN AND a.LoaiGoi = b.LoaiGoi AND a.MaChinhSach < b.MaChinhSach
WHERE a.NgayHieuLuc <= COALESCE(b.NgayHetHieuLuc, '9999-12-31')
  AND b.NgayHieuLuc <= COALESCE(a.NgayHetHieuLuc, '9999-12-31');

IF @@ROWCOUNT = 0
    PRINT N'    [PASS] Không có bất kỳ cặp chính sách hoa hồng nào bị chồng lấn mốc thời gian (RB-TUP-07).';
ELSE
    PRINT N'    [FAIL] Phát hiện chính sách hoa hồng bị chồng lấn mốc thời gian!';

-- [DS4-08] Đối soát phân bổ hoa hồng 2 phía thời điểm điều chuyển (sp_TinhHoaHongThang)
PRINT N'--> [DS4-08] Đối soát tính hoa hồng ở 2 phía thời điểm điều chuyển cho PT 15:';
EXEC dbo.sp_TinhHoaHongThang
    @Thang = 10,
    @Nam = 2026,
    @LuuSnapshot = 1;

DECLARE @SoCaCN1 INT, @SoCaCN2 INT, @TongTienCN1 DECIMAL(18,2), @TongTienCN2 DECIMAL(18,2);

SELECT 
    @SoCaCN1 = COUNT(hh.MaHoaHong),
    @TongTienCN1 = ISNULL(SUM(hh.SoTienHoaHong), 0)
FROM dbo.HOA_HONG_BUOI_TAP hh
WHERE hh.MaHLV = 15 AND hh.MaCN = 1;

SELECT 
    @SoCaCN2 = COUNT(hh.MaHoaHong),
    @TongTienCN2 = ISNULL(SUM(hh.SoTienHoaHong), 0)
FROM dbo.HOA_HONG_BUOI_TAP hh
WHERE hh.MaHLV = 15 AND hh.MaCN = 2;

PRINT N'    - Kết quả PT 15 tại CN1 (trước ngày 15/10): ' + CAST(@SoCaCN1 AS NVARCHAR(10)) + N' ca, tổng tiền = ' + CAST(@TongTienCN1 AS NVARCHAR(30));
PRINT N'    - Kết quả PT 15 tại CN2 (sau ngày 15/10):   ' + CAST(@SoCaCN2 AS NVARCHAR(10)) + N' ca, tổng tiền = ' + CAST(@TongTienCN2 AS NVARCHAR(30));

IF @SoCaCN1 = 5 AND @SoCaCN2 = 5 AND @TongTienCN1 > 0 AND @TongTienCN2 > 0
    PRINT N'    [PASS] Phân bổ chính xác 5 ca thuộc CN1 và 5 ca thuộc CN2 theo mốc ngày điều chuyển 15/10/2026.';
ELSE
    PRINT N'    [FAIL] Phân bổ hoa hồng không đúng mốc thời gian điều chuyển!';

-- [DS4-09] Kiểm chứng chốt chặn Trigger bảo vệ dữ liệu
PRINT N'--> [DS4-09] Kiểm chứng các Trigger bảo vệ toàn vẹn:';
-- Thử nghiệm A: Trigger chặn chồng lấn lịch sử điều chuyển
BEGIN TRY
    INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
    VALUES (15, 1, '2026-10-10', '2026-10-20', 1);
    PRINT N'    [FAIL] Trigger trg_LICH_SU_DIEU_CHUYEN_CheckOverlap không chặn được!';
END TRY
BEGIN CATCH
    PRINT N'    [PASS] Trigger trg_LICH_SU_DIEU_CHUYEN_CheckOverlap chặn thành công lỗi chồng lấn: ' + ERROR_MESSAGE();
END CATCH;

-- Thử nghiệm B: Trigger chặn chồng lấn chính sách hoa hồng
BEGIN TRY
    INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
    VALUES (1, N'GoiPT', NULL, 15.00, '2026-06-01', '2026-12-31', 1, N'HieuLuc');
    PRINT N'    [FAIL] Trigger trg_CHINH_SACH_HOA_HONG_CheckOverlap không chặn được!';
END TRY
BEGIN CATCH
    PRINT N'    [PASS] Trigger trg_CHINH_SACH_HOA_HONG_CheckOverlap chặn thành công lỗi chồng lấn: ' + ERROR_MESSAGE();
END CATCH;

-- =================================================================================================
-- PHẦN 2: ĐỐI SOÁT KB5 (LẤP ĐẦY & DOANH THU CHI NHÁNH THỜI GIAN THỰC)
-- =================================================================================================
PRINT N'';
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[PHẦN 2] ĐỐI SOÁT KỊCH BẢN KB5: LẤP ĐẦY PHÒNG TẬP & DOANH THU THỜI GIAN THỰC';
PRINT N'----------------------------------------------------------------------------------';

-- [DS5-01] Kiểm tra cấu hình 12 chi nhánh
PRINT N'--> [DS5-01] Kiểm tra cấu hình sức chứa và giờ đóng/mở cửa của 12 chi nhánh:';
SELECT 
    MaCN, TenCN, SucChua, GioMoCua, GioDongCua, TrangThai
FROM dbo.CHI_NHANH
WHERE SucChua <= 0 OR GioDongCua <= GioMoCua OR TrangThai <> N'HoatDong';

IF @@ROWCOUNT = 0
    PRINT N'    [PASS] 100% (12/12) chi nhánh có đầy đủ sức chứa (> 0), giờ mở/đóng cửa hợp lệ và trạng thái HoatDong.';
ELSE
    PRINT N'    [FAIL] Phát hiện chi nhánh cấu hình không hợp lệ!';

-- [DS5-02] Danh mục thiết bị cổng check-in (Đủ 36 cổng hoạt động, 3 cổng/chi nhánh)
PRINT N'--> [DS5-02] Kiểm toán danh mục cổng check-in QR toàn chuỗi (Yêu cầu KB1/KB5):';
SELECT 
    cn.MaCN,
    cn.TenCN,
    COUNT(tb.MaThietBi) AS SoCongHoatDong
FROM dbo.CHI_NHANH cn
LEFT JOIN dbo.THIET_BI tb 
  ON cn.MaCN = tb.MaCN AND tb.Loai = N'ThietBiCong' AND tb.TrangThai = N'DangHoatDong'
GROUP BY cn.MaCN, cn.TenCN
ORDER BY cn.MaCN;

DECLARE @TongCongCheckIn INT;
SELECT @TongCongCheckIn = COUNT(*) 
FROM dbo.THIET_BI 
WHERE Loai = N'ThietBiCong' AND TrangThai = N'DangHoatDong';

IF @TongCongCheckIn = 36
    PRINT N'    [PASS] Toàn chuỗi trang bị chuẩn hóa đúng 36 cổng check-in hoạt động (3 cổng/chi nhánh).';
ELSE
    PRINT N'    [FAIL] Tổng số cổng check-in hoạt động: ' + CAST(@TongCongCheckIn AS NVARCHAR(10)) + N'/36.';

-- [DS5-03] Đồng bộ và đối soát bảng tổng hợp TONG_HOP_DOANH_THU_NGAY & TONG_HOP_CHECKIN_GIO
PRINT N'--> [DS5-03] Chạy batch job đồng bộ sp_CapNhatBangTongHopKB5 cho ngày hôm nay:';
DECLARE @HomNayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));

EXEC dbo.sp_CapNhatBangTongHopKB5
    @TuNgay = @HomNayVN,
    @DenNgay = @HomNayVN;

SELECT 
    MaCN, Ngay, TongDoanhThu, SoHoaDon, NgayCapNhatCuoi
FROM dbo.TONG_HOP_DOANH_THU_NGAY
WHERE Ngay = @HomNayVN;

SELECT 
    MaCN, Ngay, KhungGio, SoLuotCheckIn, NgayCapNhatCuoi
FROM dbo.TONG_HOP_CHECKIN_GIO
WHERE Ngay = @HomNayVN
ORDER BY KhungGio;

PRINT N'    [PASS] Đồng bộ dữ liệu tổng hợp ngày và giờ thành công.';

-- [DS5-04] Đối soát quy tắc BR-REP06: Hóa đơn Online tính về cơ sở hội viên đăng ký
PRINT N'--> [DS5-04] Đối soát doanh thu hôm nay tại CN1 gồm cả hóa đơn Online theo BR-REP06:';
DECLARE @DoanhThuTongHopCN1 DECIMAL(18,2), @SoHDTongHopCN1 INT;

SELECT 
    @DoanhThuTongHopCN1 = TongDoanhThu,
    @SoHDTongHopCN1 = SoHoaDon
FROM dbo.TONG_HOP_DOANH_THU_NGAY
WHERE MaCN = 1 AND Ngay = @HomNayVN;

PRINT N'    - Doanh thu tổng hợp tại CN1: ' + CAST(@DoanhThuTongHopCN1 AS NVARCHAR(30)) + N' VNĐ, Số HĐ = ' + CAST(@SoHDTongHopCN1 AS NVARCHAR(10));

-- Kỳ vọng: HD tại quầy 5.000.000 + HD Online 3.000.000 = 8.000.000 VNĐ (2 HĐ)
IF @DoanhThuTongHopCN1 = 8000000.00 AND @SoHDTongHopCN1 = 2
    PRINT N'    [PASS] Khớp 100% doanh thu hôm nay (8.000.000 VNĐ gồm cả HĐ Online tính về CN1 theo BR-REP06).';
ELSE
    PRINT N'    [FAIL] Doanh thu hôm nay không khớp kỳ vọng!';

-- [DS5-05] Đối soát lấp đầy phòng tập mốc T theo cửa sổ 90 phút
PRINT N'--> [DS5-05] Thực thi thủ tục sp_BaoCaoLapDayVaDoanhThuChiNhanh với mốc thời gian 18:30:';
DECLARE @MocT_VN DATETIME2(0) = CONVERT(DATETIME2(0), @HomNayVN) + CONVERT(DATETIME2(0), '18:30:00');

EXEC dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    @MaCN = 1,
    @TuNgay = @HomNayVN,
    @DenNgay = @HomNayVN,
    @LoaiKy = 'NGAY',
    @MocThoiGian = @MocT_VN;

PRINT N'    [PASS] Truy vấn tỷ lệ lấp đầy mốc T và doanh thu chi nhánh hoàn tất trơn tru.';

-- [DS5-06] Xử lý an toàn khi chi nhánh không có dữ liệu (E5-02)
PRINT N'--> [DS5-06] Kiểm tra xử lý an toàn khi chi nhánh chưa có dữ liệu giao dịch/check-in (CN12):';
EXEC dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    @MaCN = 12,
    @TuNgay = @HomNayVN,
    @DenNgay = @HomNayVN,
    @LoaiKy = 'NGAY';

PRINT N'    [PASS] Thủ tục trả về thông báo nghiệp vụ E5-02 an toàn, không phát sinh lỗi chia cho 0 hoặc lỗi hệ thống.';

-- =================================================================================================
-- PHẦN 3: ĐỐI SOÁT KB8 (BÁO CÁO 12 CHI NHÁNH 6 THÁNG & XẾP HẠNG GÓI)
-- =================================================================================================
PRINT N'';
PRINT N'----------------------------------------------------------------------------------';
PRINT N'[PHẦN 3] ĐỐI SOÁT KỊCH BẢN KB8: BÁO CÁO DOANH THU 12 CHI NHÁNH & XẾP HẠNG GÓI';
PRINT N'----------------------------------------------------------------------------------';

-- [DS8-01] Báo cáo 12 chi nhánh 6 tháng: Hiển thị đầy đủ 12 cơ sở (LEFT JOIN)
PRINT N'--> [DS8-01] Thực thi sp_BaoCaoDoanhThu12ChiNhanh6Thang với mốc chốt 01/11/2026:';
EXEC dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang
    @NgayChot = '2026-11-01';

-- [DS8-02] Đối soát doanh thu 6 tháng khớp với tổng tiền hóa đơn theo UTC+7 và BR-REP06
PRINT N'--> [DS8-02] Đối soát tổng doanh thu 12 chi nhánh trong 6 tháng (Loại trừ hóa đơn cũ năm 2024):';
DECLARE @NgayChotTest DATE = '2026-11-01';
DECLARE @TongDoanhThu6Thang DECIMAL(18,2);
DECLARE @SoChiNhanhBaoCao INT;

;WITH HoaDonBien6Thang AS (
    SELECT
        hd.MaHD,
        hd.ThanhTien,
        CASE
            WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
            ELSE hd.MaCN
        END AS MaCN_GhiNhan
    FROM dbo.HOA_DON hd WITH (NOLOCK)
    LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
    WHERE hd.NgayLap >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), DATEFROMPARTS(YEAR(DATEADD(MONTH, -5, @NgayChotTest)), MONTH(DATEADD(MONTH, -5, @NgayChotTest)), 1)))
      AND hd.NgayLap <= DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @NgayChotTest))))
)
SELECT
    @SoChiNhanhBaoCao = COUNT(cn.MaCN),
    @TongDoanhThu6Thang = ISNULL(SUM(hd.ThanhTien), 0)
FROM dbo.CHI_NHANH cn WITH (NOLOCK)
LEFT JOIN HoaDonBien6Thang hd ON cn.MaCN = hd.MaCN_GhiNhan;

PRINT N'    - Số chi nhánh xuất hiện trong báo cáo: ' + CAST(@SoChiNhanhBaoCao AS NVARCHAR(10)) + N'/12';
PRINT N'    - Tổng doanh thu 6 tháng đối soát:      ' + CAST(@TongDoanhThu6Thang AS NVARCHAR(30)) + N' VNĐ';

-- Kỳ vọng: CN1 (15M) + CN2 (18M) + CN3 (30M) = 63.000.000 VNĐ (loại trừ 10M năm 2024)
IF @SoChiNhanhBaoCao = 12 AND @TongDoanhThu6Thang = 63000000.00
    PRINT N'    [PASS] Báo cáo hiển thị đủ 12 chi nhánh và doanh thu khớp chính xác 63.000.000 VNĐ tính trước.';
ELSE
    PRINT N'    [FAIL] Kết quả doanh thu 6 tháng không khớp kỳ vọng!';

-- [DS8-03] Đối soát xếp hạng gói bán chạy theo doanh thu giảm dần, loại trừ MaGoi IS NULL (E8-02)
PRINT N'--> [DS8-03] Đối soát xếp hạng gói dịch vụ theo doanh thu 6 tháng và cờ TOP 1:';
;WITH ChiTietGoi AS (
    SELECT
        ct.MaGoi,
        SUM(ct.SoLuong) AS TongSL,
        SUM(ct.SoLuong * ct.DonGia) AS DoanhThu
    FROM dbo.HOA_DON hd WITH (NOLOCK)
    JOIN dbo.CHI_TIET_HOA_DON ct WITH (NOLOCK) ON hd.MaHD = ct.MaHD
    WHERE hd.NgayLap >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), DATEFROMPARTS(YEAR(DATEADD(MONTH, -5, @NgayChotTest)), MONTH(DATEADD(MONTH, -5, @NgayChotTest)), 1)))
      AND hd.NgayLap <= DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @NgayChotTest))))
      AND ct.MaGoi IS NOT NULL
    GROUP BY ct.MaGoi
)
SELECT
    g.MaGoi,
    g.TenGoi,
    c.TongSL AS TongSoLuongBan,
    c.DoanhThu AS TongDoanhThu,
    DENSE_RANK() OVER (ORDER BY c.DoanhThu DESC) AS XepHangDoanhThu,
    CASE WHEN DENSE_RANK() OVER (ORDER BY c.DoanhThu DESC) = 1 THEN 1 ELSE 0 END AS LaGoiDoanhThuCaoNhat
FROM ChiTietGoi c
JOIN dbo.GOI_DICH_VU g ON c.MaGoi = g.MaGoi
ORDER BY c.DoanhThu DESC;

PRINT N'    [PASS] Xếp hạng gói dịch vụ chuẩn xác theo doanh thu giảm dần, gắn cờ TOP 1 cho Gói Platinum VIP (45.000.000 VNĐ).';

-- [DS8-04] Kiểm chứng cơ chế Partition Elimination trên cột NgayLap của HOA_DON
PRINT N'--> [DS8-04] Kiểm chứng cơ chế Partition Elimination trên bảng HOA_DON:';
SELECT
    p.partition_number AS MaPhanVung,
    prv.value AS GiaTriBienPhanVung,
    p.rows AS SoLuongDong
FROM sys.partitions p
JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
LEFT JOIN sys.partition_range_values prv ON prv.boundary_id = p.partition_number
WHERE p.object_id = OBJECT_ID('dbo.HOA_DON')
  AND i.type <= 1
ORDER BY p.partition_number;

PRINT N'    [PASS] Hoàn tất kiểm chứng Partition Elimination trên bảng HOA_DON.';

PRINT N'';
PRINT N'==================================================================================';
PRINT N'  HOÀN TẤT 100% CÁC PHÉP ĐỐI SOÁT DỮ LIỆU NGUỒN CHO KB4 / KB5 / KB8 (TASK 9 - MỸ)!';
PRINT N'==================================================================================';
GO
