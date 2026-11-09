-- Task 03 / KB6: chỉ đọc dữ liệu chuẩn bị và điều kiện tham khảo, ngoài phần đo.
-- Không xác nhận hoàn thành, không nhập InBody, không thay thủ tục/phân quyền thật.
-- Mỗi điều kiện DAP_UNG/KHONG_DAP_UNG mô tả dữ liệu, chưa phải kết quả kiểm thử.
-- Chọn CSDL thử theo Final.sql; điền mã thật trong bản sao file rồi chạy toàn file.
-- @MaHLV là PT khai báo sẽ gọi chức năng, chưa được xác thực bởi script này.
SET NOCOUNT ON;

DECLARE @MaHLV INT = NULL;
DECLARE @MaLichHen INT = NULL;
DECLARE @MaHVNhap INT = NULL;  -- NULL: dùng HV của lịch; điền HV khác để thử sai chủ.
DECLARE @MaHLVNhap INT = NULL; -- NULL: dùng @MaHLV; tách người gọi và mã gửi lên.
-- Các số đo dưới đây là ví dụ đề xuất, không phải dữ liệu đã có trong CSDL.
DECLARE @ChieuCao DECIMAL(5,2) = 170.00;
DECLARE @CanNang DECIMAL(5,2) = 65.00;
DECLARE @TyLeMo_PBF DECIMAL(5,2) = 18.00;
DECLARE @KhoiLuongCo_SMM DECIMAL(5,2) = 30.00;

IF @MaHLV IS NULL OR @MaLichHen IS NULL
    THROW 52061, N'Điền @MaHLV và @MaLichHen bằng mã thật trước khi chạy.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaHLV)
    THROW 52062, N'Không tìm thấy HLV khai báo sẽ gọi chức năng.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT WHERE MaLichHen = @MaLichHen)
    THROW 52063, N'Không tìm thấy lịch cần kiểm tra.', 1;
IF @MaHVNhap IS NOT NULL AND NOT EXISTS
    (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHVNhap)
    THROW 52064, N'Mã hội viên gửi lên không tồn tại; điền mã thật nếu thử sai chủ.', 1;
IF @MaHLVNhap IS NOT NULL AND NOT EXISTS
    (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaHLVNhap)
    THROW 52065, N'Mã HLV gửi lên không tồn tại; điền mã thật nếu thử sai PT.', 1;

DECLARE @MaDK INT, @MaHVLich INT, @MaHLVLich INT, @MaCN INT, @NgayTap DATE;
DECLARE @TrangThaiLich NVARCHAR(20), @MaGoi INT, @MaHD INT, @LoaiGoi NVARCHAR(50);
DECLARE @MaHVDangKy INT, @MaCNDangKy INT, @TrangThaiDangKy NVARCHAR(20);
DECLARE @NgayBatDau DATE, @NgayHetHan DATE, @SoBuoiTong INT, @SoBuoiConLai INT;
SELECT @MaDK = MaDK, @MaHVLich = MaHV, @MaHLVLich = MaHLV, @MaCN = MaCN,
       @NgayTap = NgayTap, @TrangThaiLich = TrangThai
FROM dbo.LICH_HEN_PT WHERE MaLichHen = @MaLichHen;
SELECT @MaGoi = dk.MaGoi, @MaHD = dk.MaHD, @MaHVDangKy = dk.MaHV,
       @MaCNDangKy = dk.MaCN, @TrangThaiDangKy = dk.TrangThai,
       @NgayBatDau = dk.NgayBatDau, @NgayHetHan = dk.NgayHetHan,
       @SoBuoiTong = dk.SoBuoiTong, @SoBuoiConLai = dk.SoBuoiConLai,
       @LoaiGoi = g.LoaiGoi
FROM dbo.DANG_KY_GOI AS dk
INNER JOIN dbo.GOI_DICH_VU AS g ON g.MaGoi = dk.MaGoi
WHERE dk.MaDK = @MaDK;
SET @MaHVNhap = COALESCE(@MaHVNhap, @MaHVLich);
SET @MaHLVNhap = COALESCE(@MaHLVNhap, @MaHLV);

DECLARE @SoDaDat BIGINT, @SoHoanThanh BIGINT, @SoChiTiet BIGINT;
-- Giữ đủ 18 chữ số nguyên của giá nguồn hiện tại và không làm mất phần xu nếu có.
DECLARE @SoDongGia BIGINT, @GiaLucBan DECIMAL(20,2);
DECLARE @SoChinhSach BIGINT, @SoChinhSach10 BIGINT;
DECLARE @SoCongTac BIGINT, @SoCongTacDungCN BIGINT;
SELECT @SoDaDat = COUNT_BIG(*) FROM dbo.LICH_HEN_PT
WHERE MaDK = @MaDK AND TrangThai = N'DaDat';
SELECT @SoHoanThanh = COUNT_BIG(*) FROM dbo.LICH_HEN_PT
WHERE MaDK = @MaDK AND TrangThai = N'HoanThanh';
SELECT @SoChiTiet = COUNT_BIG(*) FROM dbo.CHI_TIET_BUOI_TAP
WHERE MaLichHen = @MaLichHen;
SELECT @SoDongGia = COUNT_BIG(*), @GiaLucBan = MIN(DonGia)
FROM dbo.CHI_TIET_HOA_DON WHERE MaHD = @MaHD AND MaGoi = @MaGoi;
-- Không chọn MIN/TOP giá để che nguồn bị trùng; chỉ tính khi đúng một dòng.
IF @SoDongGia <> 1 SET @GiaLucBan = NULL;
-- Dùng khoảng hiệu lực tại ngày tập; không áp TrangThai hiện tại lên lịch sử.
SELECT @SoChinhSach = COUNT_BIG(*),
       @SoChinhSach10 = COALESCE(SUM(CONVERT(BIGINT,
           CASE WHEN TyLeHoaHong = 10 AND DonGia IS NULL THEN 1 ELSE 0 END)), 0)
FROM dbo.CHINH_SACH_HOA_HONG
WHERE MaCN = @MaCN AND LoaiGoi = N'GoiPT' AND NgayHieuLuc <= @NgayTap
  AND (NgayHetHieuLuc IS NULL OR NgayHetHieuLuc >= @NgayTap);
SELECT @SoCongTac = COUNT_BIG(*),
       @SoCongTacDungCN = COALESCE(SUM(CONVERT(BIGINT,
           CASE WHEN MaCN = @MaCN THEN 1 ELSE 0 END)), 0)
FROM dbo.LICH_SU_DIEU_CHUYEN
WHERE MaNV = @MaHLVLich AND NgayBatDau <= @NgayTap
  AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayTap);

-- BMI dùng DECIMAL, cm đổi sang m; NULLIF chặn chia 0.
-- TRY_CONVERT chặn giá trị không biểu diễn được trong BMI DECIMAL(5,2).
DECLARE @ChieuCaoMet DECIMAL(10,6) = @ChieuCao / CAST(100 AS DECIMAL(10,4));
DECLARE @BMI DECIMAL(5,2) = NULL;
IF @ChieuCao > 0 AND @CanNang > 0
    SET @BMI = TRY_CONVERT(DECIMAL(5,2), ROUND(
        @CanNang / NULLIF(@ChieuCaoMet * @ChieuCaoMet, 0), 2));
-- k lấy từ bộ đếm TRƯỚC khi hoàn thành lần đầu, không lấy theo timestamp/ngày tập.
-- Nếu lịch đã HoanThanh, không tính thêm một khoản cho buổi đó.
DECLARE @K BIGINT = NULL, @HoaHongDuKien DECIMAL(18,0) = NULL;
IF @TrangThaiLich = N'DaDat' AND @SoBuoiTong > 0
   AND @SoBuoiConLai > 0 AND @SoBuoiConLai <= @SoBuoiTong
    SET @K = CONVERT(BIGINT, @SoBuoiTong) - @SoBuoiConLai + 1;
IF @K IS NOT NULL AND @SoDongGia = 1 AND @GiaLucBan >= 0
    -- k <= SoBuoiTong (INT), nên DECIMAL(10,0) đủ; tránh nhân BIGINT làm phình precision.
    -- Giữ phần lẻ nguồn; chỉ làm tròn hai tổng lũy kế về VNĐ trước khi lấy hiệu.
    SET @HoaHongDuKien = CONVERT(DECIMAL(18,0),
        ROUND(0.10 * @GiaLucBan * CAST(@K AS DECIMAL(10,0)) / NULLIF(@SoBuoiTong, 0), 0)
        - ROUND(0.10 * @GiaLucBan * CAST(@K - 1 AS DECIMAL(10,0)) / NULLIF(@SoBuoiTong, 0), 0));

-- 1. Lịch, đăng ký và kiểm tra bộ đếm; các SELECT không chụp nhất quán khi có ghi khác.
SELECT DB_NAME() AS CSDL, @MaHLV AS MaHLVKhaiBaoNguoiGoi,
       @MaHVNhap AS MaHVGuiLen, @MaHLVNhap AS MaHLVGuiLen,
       N'CHUA_XAC_THUC_NGUOI_GOI; CHUA_CHAY_NGHIEP_VU' AS GioiHan;
SELECT lh.* FROM dbo.LICH_HEN_PT AS lh WHERE lh.MaLichHen = @MaLichHen;
SELECT dk.*, @LoaiGoi AS LoaiGoi, @SoDaDat AS SoLichDaDat,
       @SoHoanThanh AS SoLichHoanThanh,
       CONVERT(BIGINT, @SoBuoiConLai) - @SoDaDat AS SoBuoiKhaDungDeDatThem,
       @SoChiTiet AS SoChiTietCuaLich
FROM dbo.DANG_KY_GOI AS dk WHERE dk.MaDK = @MaDK;

-- 2. Chi tiết, hoa hồng và InBody của đúng lịch; không nối chéo hai bảng 1-N.
SELECT bt.* FROM dbo.CHI_TIET_BUOI_TAP AS bt
WHERE bt.MaLichHen = @MaLichHen ORDER BY bt.MaBuoiTap;
SELECT hh.* FROM dbo.HOA_HONG_BUOI_TAP AS hh
INNER JOIN dbo.CHI_TIET_BUOI_TAP AS bt ON bt.MaBuoiTap = hh.MaBuoiTap
WHERE bt.MaLichHen = @MaLichHen ORDER BY hh.MaHoaHong;
SELECT ib.* FROM dbo.CHI_SO_THE_HINH AS ib
INNER JOIN dbo.CHI_TIET_BUOI_TAP AS bt ON bt.MaBuoiTap = ib.MaBuoiTap
WHERE bt.MaLichHen = @MaLichHen ORDER BY ib.MaInBody;

-- 3. Hiện toàn bộ nguồn giá/chính sách, kể cả thiếu hoặc chồng lấn.
SELECT ct.* FROM dbo.CHI_TIET_HOA_DON AS ct
WHERE ct.MaHD = @MaHD AND ct.MaGoi = @MaGoi ORDER BY ct.MaCTHD;
SELECT cs.* FROM dbo.CHINH_SACH_HOA_HONG AS cs
WHERE cs.MaCN = @MaCN AND cs.LoaiGoi = N'GoiPT' AND cs.NgayHieuLuc <= @NgayTap
  AND (cs.NgayHetHieuLuc IS NULL OR cs.NgayHetHieuLuc >= @NgayTap)
ORDER BY cs.NgayHieuLuc, cs.MaChinhSach;
SELECT @SoDongGia AS SoDongNguonGia, @GiaLucBan AS DonGiaLucBan,
       @SoChinhSach AS SoChinhSachTaiNgayTap, @SoChinhSach10 AS SoChinhSach10PhanTram,
       @SoCongTac AS SoGiaiDoanCongTacTaiNgay, @SoCongTacDungCN AS SoGiaiDoanDungCN,
       @K AS ThuTuNeuHoanThanhLanDau, @HoaHongDuKien AS HoaHongDuKienLanDau_VND,
       @ChieuCao AS ChieuCao_cm, @CanNang AS CanNang_kg, @BMI AS BMIMongDoi;

-- 4. Từng điều kiện theo báo cáo; dữ liệu KHONG_DAP_UNG có thể là chủ đích của TH sai.
SELECT c.Nhom, c.DieuKien,
       CASE WHEN c.DapUng = 1 THEN N'DAP_UNG' ELSE N'KHONG_DAP_UNG' END AS DuLieuHienTai
FROM (VALUES
    (N'HOAN_THANH', N'Lịch đang DaDat',
        CASE WHEN @TrangThaiLich = N'DaDat' THEN 1 ELSE 0 END),
    (N'HOAN_THANH', N'PT khai báo là PT phụ trách (chưa chứng minh xác thực)',
        CASE WHEN @MaHLV = @MaHLVLich THEN 1 ELSE 0 END),
    (N'HOAN_THANH', N'Gói PT đúng hội viên/chi nhánh, đã bắt đầu, không hạn tháng',
        CASE WHEN @LoaiGoi = N'GoiPT' AND @MaHVDangKy = @MaHVLich
            AND @MaCNDangKy = @MaCN AND @NgayBatDau <= @NgayTap
            AND @NgayHetHan IS NULL THEN 1 ELSE 0 END),
    (N'HOAN_THANH', N'Đăng ký DangHoatDong, còn buổi và bộ đếm trong miền',
        CASE WHEN @TrangThaiDangKy = N'DangHoatDong' AND @SoBuoiConLai > 0
            AND @SoBuoiConLai <= @SoBuoiTong THEN 1 ELSE 0 END),
    (N'DU_LIEU_CHUNG', N'Số buổi còn lại = tổng buổi - số lịch đã hoàn thành',
        CASE WHEN CONVERT(BIGINT, @SoBuoiTong) - @SoHoanThanh = @SoBuoiConLai
            THEN 1 ELSE 0 END),
    (N'HOAN_THANH', N'Chưa có chi tiết buổi của lịch trước lần hoàn thành đầu',
        CASE WHEN @SoChiTiet = 0 THEN 1 ELSE 0 END),
    (N'HOAN_THANH', N'Đúng một dòng nguồn giá hợp lệ theo MaHD/MaGoi',
        CASE WHEN @SoDongGia = 1 AND @GiaLucBan >= 0 THEN 1 ELSE 0 END),
    (N'HOAN_THANH', N'Đúng một chính sách tại ngày tập, tỷ lệ 10%, không tiền cố định',
        CASE WHEN @SoChinhSach = 1 AND @SoChinhSach10 = 1 THEN 1 ELSE 0 END),
    (N'HOAN_THANH', N'Công tác tại ngày tập duy nhất và đúng chi nhánh',
        CASE WHEN @SoCongTac = 1 AND @SoCongTacDungCN = 1 THEN 1 ELSE 0 END),
    (N'INBODY', N'Lịch HoanThanh và có đúng một chi tiết buổi',
        CASE WHEN @TrangThaiLich = N'HoanThanh' AND @SoChiTiet = 1 THEN 1 ELSE 0 END),
    (N'INBODY', N'PT khai báo sẽ nhập là PT phụ trách (chưa chứng minh xác thực)',
        CASE WHEN @MaHLV = @MaHLVLich THEN 1 ELSE 0 END),
    (N'INBODY', N'MaHLV gửi lên khớp PT của buổi',
        CASE WHEN @MaHLVNhap = @MaHLVLich THEN 1 ELSE 0 END),
    (N'INBODY', N'MaHV gửi lên khớp hội viên của buổi',
        CASE WHEN @MaHVNhap = @MaHVLich THEN 1 ELSE 0 END),
    (N'INBODY', N'Số đo dương và BMI làm tròn hợp lệ trong DECIMAL(5,2)',
        CASE WHEN @ChieuCao > 0 AND @CanNang > 0 AND @TyLeMo_PBF > 0
            AND @KhoiLuongCo_SMM > 0 AND @BMI > 0 THEN 1 ELSE 0 END)
) AS c(Nhom, DieuKien, DapUng)
ORDER BY c.Nhom, c.DieuKien;

-- Chưa kiểm tra ngày/giờ đủ điều kiện hoàn thành hoặc quyền của tài khoản đăng nhập.
-- File chỉ đọc nhiều lần; chạy khi bộ dữ liệu đứng yên, ngoài phần đo giao dịch thật.
-- Final.sql lưu hoa hồng DECIMAL(18,2), default GETDATE(); không mặc định cột này là UTC.
-- Kỳ vọng 10%/làm tròn VNĐ ở trên theo báo cáo, không khẳng định DDL đã ép các quy tắc đó.
