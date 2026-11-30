-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Task 7 / Quyên. Truy vấn đọc cho màn bán gói của web demo Task 8
-- (lễ tân tại quầy, hội viên gia hạn Online).
-- Cài sau Final.sql. Chỉ đọc, không ghi dữ liệu. Ghi hóa đơn dùng dbo.sp_LapHoaDonGoi.
-- Ngày nghiệp vụ theo giờ Việt Nam (UTC+7); thời điểm lưu UTC.

-- ============================================================
-- 1. Tìm hội viên: SĐT hoặc CCCD đúng, hoặc một phần họ tên
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.sp_TimHoiVienBanGoi
    @TuKhoa NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET @TuKhoa = LTRIM(RTRIM(@TuKhoa));
    IF @TuKhoa IS NULL OR LEN(@TuKhoa) < 2
        THROW 59401, N'Nhập ít nhất 2 ký tự để tìm hội viên.', 1;

    SELECT TOP (20)
           hv.MaHV, hv.HoTen, hv.SDT, hv.CCCD,
           hv.MaCN, cn.TenCN AS ChiNhanhDangKy,
           CASE WHEN EXISTS (SELECT 1 FROM dbo.THE_HOI_VIEN t
                             WHERE t.MaHV = hv.MaHV AND t.TrangThai = N'DangHoatDong')
                THEN 1 ELSE 0 END AS CoTheHoatDong,
           h.TenHang, tk.DiemHienTai
    FROM dbo.HOI_VIEN hv
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = hv.MaCN
    LEFT JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = hv.MaHV
    LEFT JOIN dbo.HANG_HOI_VIEN h ON h.MaHang = tk.MaHang
    WHERE hv.SDT = @TuKhoa
       OR hv.CCCD = @TuKhoa
       OR hv.HoTen LIKE N'%' + @TuKhoa + N'%'
    ORDER BY IIF(hv.SDT = @TuKhoa OR hv.CCCD = @TuKhoa, 0, 1), hv.HoTen;
END;
GO

-- ============================================================
-- 2. Danh mục gói bán (Trọn gói, PT, vé Spa lẻ)
-- ============================================================
-- Schema chưa có cờ ngừng bán: trả mọi gói. @LoaiGoi NULL = tất cả.
CREATE OR ALTER PROCEDURE dbo.sp_DanhSachGoiBan
    @LoaiGoi NVARCHAR(50) = NULL      -- TronGoi / GoiPT / VeSpaLe
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien
    FROM dbo.GOI_DICH_VU
    WHERE @LoaiGoi IS NULL OR LoaiGoi = @LoaiGoi
    ORDER BY CASE LoaiGoi WHEN N'TronGoi' THEN 1 WHEN N'GoiPT' THEN 2 ELSE 3 END,
             ThoiHanThang, SoBuoiPT, GiaTien;
END;
GO

-- ============================================================
-- 3. Voucher hội viên còn dùng được tại thời điểm lập
-- ============================================================
-- Cùng điều kiện với sp_KiemTraVoucherHoaDon: đã đổi, còn hạn đến hết ngày HanSuDung (VN), chưa dùng.
CREATE OR ALTER PROCEDURE dbo.sp_VoucherDungDuoc
    @MaHV       INT,
    @ThoiDiemUTC DATETIME2(0) = NULL     -- NULL: giờ hệ thống
AS
BEGIN
    SET NOCOUNT ON;
    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));

    SELECT dv.MaDoi, u.TenUuDai, dv.GiaTriGiam, dv.HanSuDung,
           DATEADD(HOUR, 7, dv.NgayDoi) AS NgayDoiVN
    FROM dbo.DOI_VOUCHER dv
    JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
    JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE tk.MaHV = @MaHV
      AND dv.NgayDoi <= @ThoiDiemUTC
      AND dv.HanSuDung >= @NgayVN
      AND NOT EXISTS (SELECT 1 FROM dbo.HOA_DON h WHERE h.MaDoi = dv.MaDoi)
    ORDER BY dv.HanSuDung, dv.GiaTriGiam DESC;
END;
GO

-- ============================================================
-- 4. Đăng ký có thể chọn để gia hạn
-- ============================================================
-- Cùng điều kiện cơ bản với sp_TaoDangKyGoi (lỗi 52609): đúng hội viên, Trọn gói hoặc PT,
-- đã bắt đầu, chưa hủy. Gói mới phải cùng LoaiGoi với đăng ký chọn.
-- Task 8 (26/11/2026): trả thêm Trọn gói đã mua trước nhưng chưa bắt đầu (ChuaBatDau = 1).
-- Trọn gói mua sau luôn nối tiếp (sp_TaoDangKyGoi), nên NgayHetHan xa nhất là ngày cuối khách
-- còn được tập; web hiện dòng đó. Không dùng dòng ChuaBatDau = 1 làm MaDKGiaHan vì
-- sp_TaoDangKyGoi chỉ nhận đăng ký đã bắt đầu.
CREATE OR ALTER PROCEDURE dbo.sp_DangKyCoTheGiaHan
    @MaHV        INT,
    @ThoiDiemUTC DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));

    SELECT dk.MaDK, g.TenGoi, g.LoaiGoi, dk.NgayBatDau, dk.NgayHetHan,
           dk.SoBuoiTong, dk.SoBuoiConLai, dk.MaCN AS MaCN_PT, dk.TrangThai,
           IIF(dk.TrangThai = N'DangHoatDong'
               AND (dk.NgayHetHan >= @NgayVN OR dk.SoBuoiConLai > 0), 1, 0) AS ConHieuLuc,
           IIF(dk.NgayBatDau > @NgayVN, 1, 0) AS ChuaBatDau
    FROM dbo.DANG_KY_GOI dk
    JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
    WHERE dk.MaHV = @MaHV
      AND g.LoaiGoi IN (N'TronGoi', N'GoiPT')
      AND dk.TrangThai <> N'DaHuy'
      AND (dk.NgayBatDau <= @NgayVN
           OR (g.LoaiGoi = N'TronGoi' AND dk.TrangThai = N'DangHoatDong'))
    ORDER BY ConHieuLuc DESC, dk.NgayBatDau DESC;
END;
GO

-- ============================================================
-- 5. Xem hóa đơn sau thanh toán: 3 bảng kết quả
-- ============================================================
-- Bảng 1: đầu hóa đơn và điểm cộng. Bảng 2: các dòng. Bảng 3: đăng ký gói tạo từ hóa đơn.
CREATE OR ALTER PROCEDURE dbo.sp_XemHoaDon
    @MaHD INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.HOA_DON WHERE MaHD = @MaHD)
        THROW 59402, N'Hóa đơn không tồn tại.', 1;

    SELECT h.MaHD, DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN,
           h.MaHV, hv.HoTen AS HoiVien, h.MaCN, cn.TenCN,
           h.MaNV, ns.HoTen AS NguoiLap, h.KenhBan, h.PhuongThucTT,
           h.TongTien, h.GiamGia, h.ThanhTien, h.MaDoi,
           -- Task 8 (SCRUM-90): giá trị đã chốt trên lượt đổi; GiamGia có thể nhỏ hơn khi voucher lớn hơn tiền hàng.
           u.TenUuDai AS TenVoucher, dv.GiaTriGiam AS GiaTriVoucher,
           (SELECT SUM(SoDiem) FROM dbo.LICH_SU_TICH_DIEM l
            WHERE l.MaHD = h.MaHD AND l.LoaiBienDong = N'CongDiem') AS DiemCong
    FROM dbo.HOA_DON h
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    LEFT JOIN dbo.HOI_VIEN hv ON hv.MaHV = h.MaHV
    LEFT JOIN dbo.NHAN_SU ns ON ns.MaNV = h.MaNV
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE h.MaHD = @MaHD;

    SELECT ct.MaCTHD, ct.MaGoi, ct.MaSP, COALESCE(g.TenGoi, sp.TenSP) AS TenHang,
           ct.SoLuong, ct.DonGia, ct.SoLuong * ct.DonGia AS ThanhTienDong
    FROM dbo.CHI_TIET_HOA_DON ct
    LEFT JOIN dbo.GOI_DICH_VU g ON g.MaGoi = ct.MaGoi
    LEFT JOIN dbo.SAN_PHAM sp ON sp.MaSP = ct.MaSP
    WHERE ct.MaHD = @MaHD
    ORDER BY ct.MaCTHD;

    SELECT dk.MaDK, g.TenGoi, g.LoaiGoi, dk.NgayBatDau, dk.NgayHetHan,
           dk.SoBuoiTong, dk.MaCN AS MaCN_PT
    FROM dbo.DANG_KY_GOI dk
    JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
    WHERE dk.MaHD = @MaHD
    ORDER BY dk.MaDK;
END;
GO

-- ============================================================
-- 6. Hóa đơn gần đây của một hội viên (Task 8, SCRUM-90)
-- ============================================================
-- Màn lễ tân xem lại hóa đơn của hội viên đang chọn: đối chiếu voucher đã dùng và tra lại
-- trước khi thanh toán lần hai khi mất phản hồi. Chỉ đọc.
-- @MaCN NULL: mọi chi nhánh (hội viên xem của mình). Lễ tân: API truyền chi nhánh trong phiên,
-- cùng phạm vi với xem một hóa đơn.
-- Mã lỗi 59411 (59403–59406 đã dùng ở task7-quyen-hoi-vien.sql).
CREATE OR ALTER PROCEDURE dbo.sp_HoaDonCuaHoiVien
    @MaHV   INT,
    @MaCN   INT = NULL,
    @SoDong INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    IF @SoDong IS NULL OR @SoDong < 1 OR @SoDong > 50
        THROW 59411, N'Số hóa đơn cần xem phải từ 1 đến 50.', 1;

    SELECT TOP (@SoDong)
           h.MaHD, DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN, h.MaCN, cn.TenCN,
           h.KenhBan, h.PhuongThucTT, h.TongTien, h.GiamGia, h.ThanhTien,
           h.MaDoi, u.TenUuDai AS TenVoucher,
           (SELECT COUNT(*) FROM dbo.DANG_KY_GOI dk WHERE dk.MaHD = h.MaHD) AS SoDangKy
    FROM dbo.HOA_DON h
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE h.MaHV = @MaHV
      AND (@MaCN IS NULL OR h.MaCN = @MaCN)
    ORDER BY h.NgayLap DESC, h.MaHD DESC;
END;
GO

-- ============================================================
-- 7. Chặn mua mới Trọn gói khi hội viên còn Trọn gói hiệu lực
-- ============================================================
-- sp_TaoDangKyGoi (Huy) cho Trọn gói mua mới bắt đầu ngay hôm nay, kể cả khi hội viên
-- còn gói, nên hai gói chồng thời gian. API bán gói tại quầy gọi thủ tục này trước
-- sp_LapHoaDonGoi khi mua mới; muốn kéo dài thời hạn thì dùng Gia hạn (nối tiếp ngày hết hạn).
-- Một hóa đơn mua mới chỉ gồm tối đa một Trọn gói, số lượng một. Chỉ đọc. Mã lỗi 59412–59413.
CREATE OR ALTER PROCEDURE dbo.sp_KiemTraMuaMoiTronGoi
    @MaHV        INT,
    @DanhSachGoi dbo.DS_GOI_BAN READONLY,
    @ThoiDiemUTC DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));

    DECLARE @SoTronGoi INT = (
        SELECT ISNULL(SUM(d.SoLuong), 0)
        FROM @DanhSachGoi d
        JOIN dbo.GOI_DICH_VU g ON g.MaGoi = d.MaGoi
        WHERE g.LoaiGoi = N'TronGoi');
    IF @SoTronGoi = 0 RETURN;
    IF @SoTronGoi > 1
        THROW 59413, N'Mỗi hóa đơn mua mới chỉ gồm một Trọn gói, số lượng một.', 1;

    DECLARE @HanDen DATE = (
        SELECT MAX(dk.NgayHetHan)
        FROM dbo.DANG_KY_GOI dk
        JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
        WHERE dk.MaHV = @MaHV AND g.LoaiGoi = N'TronGoi'
          AND dk.TrangThai = N'DangHoatDong' AND dk.NgayHetHan >= @NgayVN);
    IF @HanDen IS NOT NULL
    BEGIN
        DECLARE @Loi NVARCHAR(200) = CONCAT(N'Hội viên còn Trọn gói đến ', CONVERT(CHAR(10), @HanDen, 103),
            N'. Chọn Gia hạn để gói mới nối tiếp sau ngày hết hạn.');
        THROW 59412, @Loi, 1;
    END;
END;
GO

-- ============================================================
-- 8. Hội viên tra cứu hóa đơn của mình, phân trang (30/11/2026)
-- ============================================================
-- Màn hội viên "Hóa đơn của tôi": mỗi trang @SoDong hóa đơn (mặc định 10), mới nhất trước,
-- lọc ngay trong truy vấn để số trang và tổng tiền đúng với bộ lọc. Hóa đơn ở mọi chi nhánh
-- (BR-REV01: chỉ của chính hội viên; API lấy @MaHV từ phiên). Chỉ đọc.
-- Ngày lọc theo giờ Việt Nam, đổi sang mốc UTC để so trực tiếp NgayLap (SARGable).
-- @TuKhoa là số: tìm đúng MaHD; còn lại: tìm trong tên chi nhánh hoặc tên voucher.
-- Bảng 1: TongSo, TongThanhTien, SoTrang, Trang. Bảng 2: các hóa đơn của trang.
-- Không sửa sp_HoaDonCuaHoiVien vì màn lễ tân đang dùng. Mã lỗi 59414–59417.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuHoaDonCuaToi
    @MaHV    INT,
    @Trang   INT           = 1,
    @SoDong  INT           = 10,
    @KenhBan NVARCHAR(20)  = NULL,
    @TuNgay  DATE          = NULL,
    @DenNgay DATE          = NULL,
    @TuKhoa  NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @SoDong IS NULL OR @SoDong NOT BETWEEN 1 AND 50
        THROW 59414, N'Số hóa đơn mỗi trang phải từ 1 đến 50.', 1;
    IF @Trang IS NULL OR @Trang < 1
        THROW 59415, N'Số trang phải từ 1 trở lên.', 1;
    IF @KenhBan IS NOT NULL AND @KenhBan NOT IN (N'TaiQuay', N'Online')
        THROW 59416, N'Kênh bán phải là TaiQuay hoặc Online.', 1;
    IF @TuNgay IS NOT NULL AND @DenNgay IS NOT NULL AND @TuNgay > @DenNgay
        THROW 59417, N'Từ ngày không được lớn hơn đến ngày.', 1;

    SET @TuKhoa = NULLIF(LTRIM(RTRIM(@TuKhoa)), N'');
    DECLARE @MaHDTim INT = TRY_CONVERT(INT, REPLACE(@TuKhoa, N'#', N''));
    DECLARE @Mau NVARCHAR(400) = CASE WHEN @TuKhoa IS NULL OR @MaHDTim IS NOT NULL THEN NULL
        ELSE N'%' + REPLACE(REPLACE(REPLACE(@TuKhoa, N'[', N'[[]'), N'%', N'[%]'), N'_', N'[_]') + N'%' END;
    DECLARE @TuUTC  DATETIME2(0) = DATEADD(HOUR, -7, CAST(@TuNgay AS DATETIME2(0)));
    DECLARE @DenUTC DATETIME2(0) = DATEADD(HOUR, -7, CAST(DATEADD(DAY, 1, @DenNgay) AS DATETIME2(0)));

    -- Một hội viên chỉ có vài chục hóa đơn: lọc một lần vào biến bảng rồi đếm và cắt trang.
    DECLARE @Loc TABLE (MaHD INT PRIMARY KEY, NgayLap DATETIME2(0) NOT NULL, ThanhTien DECIMAL(18,0) NOT NULL);
    INSERT @Loc (MaHD, NgayLap, ThanhTien)
    SELECT h.MaHD, h.NgayLap, h.ThanhTien
    FROM dbo.HOA_DON h
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE h.MaHV = @MaHV
      AND (@KenhBan IS NULL OR h.KenhBan = @KenhBan)
      AND (@TuUTC IS NULL OR h.NgayLap >= @TuUTC)
      AND (@DenUTC IS NULL OR h.NgayLap < @DenUTC)
      AND (@TuKhoa IS NULL
           OR (@MaHDTim IS NOT NULL AND h.MaHD = @MaHDTim)
           OR (@Mau IS NOT NULL AND (cn.TenCN LIKE @Mau OR u.TenUuDai LIKE @Mau)))
    OPTION (RECOMPILE);

    DECLARE @TongSo INT = (SELECT COUNT(*) FROM @Loc);

    -- Bảng 1: tổng theo bộ lọc
    SELECT @TongSo AS TongSo,
           ISNULL((SELECT SUM(ThanhTien) FROM @Loc), 0) AS TongThanhTien,
           CASE WHEN @TongSo = 0 THEN 1 ELSE (@TongSo + @SoDong - 1) / @SoDong END AS SoTrang,
           @Trang AS Trang, @SoDong AS SoDong;

    -- Bảng 2: hóa đơn của trang, mới nhất trước
    SELECT h.MaHD, DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN, h.MaCN, cn.TenCN,
           h.KenhBan, h.PhuongThucTT, h.TongTien, h.GiamGia, h.ThanhTien,
           h.MaDoi, u.TenUuDai AS TenVoucher
    FROM @Loc l
    JOIN dbo.HOA_DON h ON h.MaHD = l.MaHD
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    ORDER BY l.NgayLap DESC, l.MaHD DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY;
END;
GO

-- ============================================================
-- Gọi thử trên FitLife_Task5_Chung (bỏ chú thích để chạy)
-- ============================================================
-- EXEC dbo.sp_TimHoiVienBanGoi @TuKhoa = N'0919300001';
-- EXEC dbo.sp_DanhSachGoiBan;
-- EXEC dbo.sp_VoucherDungDuoc @MaHV = 8;
-- EXEC dbo.sp_DangKyCoTheGiaHan @MaHV = 8;
-- EXEC dbo.sp_XemHoaDon @MaHD = 1;
-- EXEC dbo.sp_HoaDonCuaHoiVien @MaHV = 8, @MaCN = 1, @SoDong = 10;
-- EXEC dbo.sp_TraCuuHoaDonCuaToi @MaHV = 8, @Trang = 2, @SoDong = 10, @KenhBan = N'TaiQuay';
-- DECLARE @G dbo.DS_GOI_BAN; INSERT @G VALUES (1, 1); EXEC dbo.sp_KiemTraMuaMoiTronGoi @MaHV = 8, @DanhSachGoi = @G;
