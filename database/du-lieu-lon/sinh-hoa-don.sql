--
-- Quy ước thời gian: ngày nghiệp vụ theo giờ Việt Nam (UTC+7); DATETIME2 lưu UTC.
-- Cửa sổ dữ liệu: [@TuNgay, @DenNgay) theo ngày VN. Job xét hạng mô phỏng chạy 00:00 VN mỗi đêm
-- trong (@TuNgay, @DenNgay]; đêm cuối là 00:00 VN ngày @DenNgay.
-- Mã lỗi: 5970x. Lỗi giữa chừng: giữ CSDL để xem, sửa nguyên nhân rồi chạy lại trên CSDL mới.

-- =====================================================================
-- Lô 0. Tham số, kiểm tra đầu vào, schema hỗ trợ
-- =====================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @CsdlThu SYSNAME = NULL;
DECLARE @TuNgay DATE = NULL;          -- bộ lớn: '20241101'
DECLARE @DenNgay DATE = NULL;         -- bộ lớn: '20261101' (không lấy ngày này)
DECLARE @BanLeMoiNgay INT = NULL;     -- bộ lớn: 650 hóa đơn bán lẻ/ngày toàn chuỗi
DECLARE @SpaMoiNgay INT = NULL;       -- bộ lớn: 180 hóa đơn vé Spa/ngày toàn chuỗi
DECLARE @TyLeVangLai INT = NULL;      -- % hóa đơn bán lẻ không gắn hội viên, bộ lớn: 8
DECLARE @BuocDiemDoi INT = NULL;      -- mỗi khi điểm tích lũy gộp vượt bội số này thì đổi 1 voucher, bộ lớn: 5000
DECLARE @Seed INT = NULL;

IF @CsdlThu IS NULL OR @CsdlThu <> DB_NAME() OR DB_ID() <= 4 OR @@TRANCOUNT <> 0
    THROW 59700, N'Xác nhận đúng CSDL thử (@CsdlThu), chạy ngoài transaction.', 1;
IF @TuNgay IS NULL OR @DenNgay IS NULL OR @BanLeMoiNgay IS NULL OR @SpaMoiNgay IS NULL
   OR @TyLeVangLai IS NULL OR @BuocDiemDoi IS NULL OR @Seed IS NULL
   OR @TuNgay >= @DenNgay OR DATEDIFF(DAY, @TuNgay, @DenNgay) > 1100
   OR @BanLeMoiNgay NOT BETWEEN 1 AND 5000 OR @SpaMoiNgay NOT BETWEEN 1 AND 5000
   OR @TyLeVangLai NOT BETWEEN 0 AND 50 OR @BuocDiemDoi NOT BETWEEN 2000 AND 1000000
   OR @Seed NOT BETWEEN 0 AND 2147483646
    THROW 59701, N'Tham số thiếu hoặc ngoài phạm vi.', 1;
IF SCHEMA_ID('task9_quyen') IS NOT NULL
    THROW 59702, N'Đã có schema task9_quyen: bộ dữ liệu đã nạp. Không chạy lặp; dùng CSDL mới.', 1;
IF EXISTS (SELECT 1 FROM dbo.HOA_DON) OR EXISTS (SELECT 1 FROM dbo.LICH_SU_TICH_DIEM)
   OR EXISTS (SELECT 1 FROM dbo.DOI_VOUCHER) OR EXISTS (SELECT 1 FROM dbo.CHI_TIEU_THANG_HOI_VIEN)
   OR EXISTS (SELECT 1 FROM dbo.LICH_SU_THAY_DOI_HANG) OR EXISTS (SELECT 1 FROM dbo.PHIEU_KHO)
   OR EXISTS (SELECT 1 FROM dbo.TON_KHO)
    THROW 59703, N'Bảng hóa đơn/Loyalty/kho đã có dữ liệu. Bộ sinh chỉ nạp trên nền chưa có phân hệ của Quyên.', 1;
IF OBJECT_ID('task9_huy.YeuCauHoaDon') IS NOT NULL AND EXISTS (SELECT 1 FROM task9_huy.HoaDon)
    THROW 59704, N'task9_huy.HoaDon đã có ánh xạ. Không lập lại hóa đơn gói.', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC(N'CREATE SCHEMA task9_quyen AUTHORIZATION dbo');
    -- Băm tất định: cùng Seed, cùng khóa thì cùng giá trị trên mọi máy (0..4294967295).
    EXEC(N'CREATE FUNCTION task9_quyen.H(@K BIGINT, @Muoi INT, @Seed INT)
RETURNS TABLE WITH SCHEMABINDING AS RETURN
SELECT CONVERT(BIGINT, CONVERT(BINARY(4), HASHBYTES(''SHA2_256'',
       CONCAT(@Seed, ''|'', @Muoi, ''|'', @K)))) AS V;');

    CREATE TABLE task9_quyen.CauHinh (
        PhienBan VARCHAR(30) NOT NULL, Seed INT NOT NULL, TuNgay DATE NOT NULL, DenNgay DATE NOT NULL,
        BanLeMoiNgay INT NOT NULL, SpaMoiNgay INT NOT NULL, TyLeVangLai INT NOT NULL, BuocDiemDoi INT NOT NULL,
        BatDauUTC DATETIME2(0) NOT NULL);
    INSERT task9_quyen.CauHinh VALUES ('task9-quyen-v3', @Seed, @TuNgay, @DenNgay, @BanLeMoiNgay,
        @SpaMoiNgay, @TyLeVangLai, @BuocDiemDoi, SYSUTCDATETIME());

    CREATE TABLE task9_quyen.So (N INT NOT NULL PRIMARY KEY);
    ;WITH d AS (SELECT n FROM (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n))
    INSERT task9_quyen.So (N)
    SELECT a.n + 10*b.n + 100*c.n + 1000*e.n + 1
    FROM d a CROSS JOIN d b CROSS JOIN d c CROSS JOIN d e;   -- 1..10000

    CREATE TABLE task9_quyen.TienDo (Buoc VARCHAR(30) NOT NULL PRIMARY KEY, XongUTC DATETIME2(0) NOT NULL);
    INSERT task9_quyen.TienDo VALUES ('0-ThamSo', SYSUTCDATETIME());
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- =====================================================================
-- Lô 1. Danh mục (hạng, sản phẩm, vé Spa, ưu đãi), tài khoản Loyalty, nhân viên lập
-- =====================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @TuNgay DATE, @DenNgay DATE;
SELECT @TuNgay = TuNgay, @DenNgay = DenNgay FROM task9_quyen.CauHinh;
DECLARE @TuUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));

BEGIN TRY
    BEGIN TRANSACTION;

    -- Hạng: dùng bảng có sẵn nếu đã đủ 3 hạng; nền trống thì khai báo theo BR-LOY04.
    IF NOT EXISTS (SELECT 1 FROM dbo.HANG_HOI_VIEN)
        INSERT dbo.HANG_HOI_VIEN (TenHang, ChiTieuTu, ChiTieuDen) VALUES
            (N'Silver', 0, 5000000), (N'Gold', 5000000, 15000000), (N'Platinum', 15000000, NULL);
    IF (SELECT COUNT(*) FROM dbo.HANG_HOI_VIEN WHERE TenHang IN (N'Silver', N'Gold', N'Platinum')) <> 3
       OR NOT EXISTS (SELECT 1 FROM dbo.HANG_HOI_VIEN WHERE TenHang = N'Silver' AND ChiTieuTu = 0)
        THROW 59710, N'HANG_HOI_VIEN phải có Silver (từ 0), Gold, Platinum.', 1;

    -- Danh mục và sản phẩm dùng chung chuỗi. Tên như dữ liệu thật; mã lấy qua OUTPUT nên không cần tiền tố nhận diện.
    CREATE TABLE task9_quyen.SanPham (STT INT NOT NULL PRIMARY KEY, MaSP INT NULL, TenSP NVARCHAR(150) NOT NULL,
        TenDM NVARCHAR(100) NOT NULL, GiaBan DECIMAL(18,0) NOT NULL, TrongSo INT NOT NULL);
    INSERT task9_quyen.SanPham (STT, TenSP, TenDM, GiaBan, TrongSo) VALUES
        ( 1, N'Nước suối 500ml',          N'Đồ uống',             10000, 5),
        ( 2, N'Nước điện giải 600ml',     N'Đồ uống',             25000, 3),
        ( 3, N'Trà xanh không độ 455ml',  N'Đồ uống',             15000, 4),
        ( 4, N'Cà phê đen đá',            N'Đồ uống',             25000, 3),
        ( 5, N'Sinh tố chuối bơ',         N'Đồ uống',             45000, 2),
        ( 6, N'Nước ép cam',              N'Đồ uống',             40000, 2),
        ( 7, N'Sữa đạm 350ml',            N'Đồ uống',             55000, 2),
        ( 8, N'Thanh năng lượng',         N'Thực phẩm bổ sung',   35000, 3),
        ( 9, N'Protein bar',              N'Thực phẩm bổ sung',   50000, 3),
        (10, N'Whey gói đơn 35g',         N'Thực phẩm bổ sung',   45000, 2),
        (11, N'BCAA 400g',                N'Thực phẩm bổ sung',  650000, 1),
        (12, N'Creatine 300g',            N'Thực phẩm bổ sung',  550000, 1),
        (13, N'Whey Protein 1kg',         N'Thực phẩm bổ sung',  950000, 1),
        (14, N'Khăn tập thể thao',        N'Phụ kiện tập luyện',  50000, 2),
        (15, N'Bình nước 750ml',          N'Phụ kiện tập luyện', 150000, 2),
        (16, N'Găng tay tập',             N'Phụ kiện tập luyện', 180000, 1),
        (17, N'Dây kháng lực',            N'Phụ kiện tập luyện', 220000, 1),
        (18, N'Thảm yoga 6mm',            N'Phụ kiện tập luyện', 450000, 1),
        (19, N'Bóng tập yoga 65cm',       N'Phụ kiện tập luyện', 350000, 1),
        (20, N'Đai lưng tập tạ',          N'Phụ kiện tập luyện', 390000, 1);

    INSERT dbo.DANH_MUC_SP (TenDM)
    SELECT DISTINCT s.TenDM FROM task9_quyen.SanPham s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC_SP d WHERE d.TenDM = s.TenDM);

    -- Lấy MaSP qua OUTPUT: chỉ ghép với dòng vừa thêm, không nhầm sản phẩm trùng tên có sẵn trong CSDL.
    DECLARE @SPMoi TABLE (MaSP INT NOT NULL, TenSP NVARCHAR(150) NOT NULL);
    INSERT dbo.SAN_PHAM (TenSP, MaDM, GiaBan)
    OUTPUT inserted.MaSP, inserted.TenSP INTO @SPMoi
    SELECT s.TenSP, d.MaDM, s.GiaBan
    FROM task9_quyen.SanPham s
    CROSS APPLY (SELECT MIN(MaDM) AS MaDM FROM dbo.DANH_MUC_SP x WHERE x.TenDM = s.TenDM) d
    ORDER BY s.STT;

    UPDATE s SET MaSP = p.MaSP FROM task9_quyen.SanPham s JOIN @SPMoi p ON p.TenSP = s.TenSP;
    IF EXISTS (SELECT 1 FROM task9_quyen.SanPham WHERE MaSP IS NULL)
        THROW 59705, N'Không ghép được mã cho sản phẩm vừa thêm.', 1;

    -- Ô chọn sản phẩm có trọng số: sản phẩm rẻ được chọn nhiều hơn.
    CREATE TABLE task9_quyen.OSanPham (O INT NOT NULL PRIMARY KEY, STTSP INT NOT NULL);
    INSERT task9_quyen.OSanPham (O, STTSP)
    SELECT ROW_NUMBER() OVER (ORDER BY s.STT, n.N) - 1, s.STT
    FROM task9_quyen.SanPham s JOIN task9_quyen.So n ON n.N <= s.TrongSo;

    -- Vé Spa lẻ của bộ sinh.
    CREATE TABLE task9_quyen.Goi (VaiTro VARCHAR(10) NOT NULL PRIMARY KEY, MaGoi INT NOT NULL, GiaTien DECIMAL(18,0) NOT NULL);
    INSERT dbo.GOI_DICH_VU (TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
    OUTPUT 'SPA', inserted.MaGoi, inserted.GiaTien INTO task9_quyen.Goi (VaiTro, MaGoi, GiaTien)
    VALUES (N'Vé Spa lẻ 1 lượt', N'VeSpaLe', NULL, NULL, 399000);

    -- Ưu đãi đổi điểm.
    -- Lấy MaUuDai qua OUTPUT: chỉ dùng 3 ưu đãi vừa thêm, không lẫn ưu đãi có sẵn.
    DECLARE @UuDaiMoi TABLE (MaUuDai INT NOT NULL, DiemCanDoi INT NOT NULL, GiaTriGiam DECIMAL(18,0) NOT NULL, SoNgay INT NOT NULL);
    INSERT dbo.UU_DAI_VOUCHER (TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai)
    OUTPUT inserted.MaUuDai, inserted.DiemCanDoi, inserted.GiaTriGiam, inserted.SoNgayHieuLuc INTO @UuDaiMoi
    VALUES
        (N'Giảm 50.000đ',  200,  50000, 30, N'KhaDung'),
        (N'Giảm 100.000đ', 400, 100000, 30, N'KhaDung'),
        (N'Giảm 300.000đ', 1000, 300000, 30, N'KhaDung');
    CREATE TABLE task9_quyen.UuDai (STT INT NOT NULL PRIMARY KEY, MaUuDai INT NOT NULL, DiemCanDoi INT NOT NULL,
        GiaTriGiam DECIMAL(18,0) NOT NULL, SoNgay INT NOT NULL);
    INSERT task9_quyen.UuDai
    SELECT ROW_NUMBER() OVER (ORDER BY DiemCanDoi) - 1, MaUuDai, DiemCanDoi, GiaTriGiam, SoNgay
    FROM @UuDaiMoi;

    -- Mỗi hội viên có đúng một tài khoản Loyalty, bắt đầu Silver/0 điểm (BR-LOY01).
    DECLARE @Silver INT = (SELECT MaHang FROM dbo.HANG_HOI_VIEN WHERE TenHang = N'Silver');
    INSERT dbo.TAI_KHOAN_LOYALTY (MaHV, MaHang, DiemHienTai)
    SELECT hv.MaHV, @Silver, 0 FROM dbo.HOI_VIEN hv
    WHERE NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN_LOYALTY tk WHERE tk.MaHV = hv.MaHV)
    ORDER BY hv.MaHV;

    -- Chi nhánh và nhân viên lập: phải công tác suốt cửa sổ, đúng vai trò.
    CREATE TABLE task9_quyen.ChiNhanh (STT INT NOT NULL PRIMARY KEY, MaCN INT NOT NULL UNIQUE);
    INSERT task9_quyen.ChiNhanh SELECT ROW_NUMBER() OVER (ORDER BY MaCN), MaCN FROM dbo.CHI_NHANH WHERE TrangThai = N'HoatDong';

    CREATE TABLE task9_quyen.NhanVien (MaCN INT NOT NULL, VaiTro VARCHAR(10) NOT NULL, MaNV INT NOT NULL,
        PRIMARY KEY (MaCN, VaiTro));
    INSERT task9_quyen.NhanVien (MaCN, VaiTro, MaNV)
    SELECT c.MaCN, v.VaiTro, MIN(ns.MaNV)
    FROM task9_quyen.ChiNhanh c
    CROSS JOIN (VALUES ('LeTan', N'%letan%'), ('BanHang', N'%banhang%')) v (VaiTro, Mau)
    JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaCN = c.MaCN
         AND ls.NgayBatDau <= DATEADD(DAY, -1, @TuNgay)
         AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= @DenNgay)
    JOIN dbo.NHAN_SU ns ON ns.MaNV = ls.MaNV
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    WHERE REPLACE(cv.TenCV, N' ', N'') COLLATE Latin1_General_100_CI_AI LIKE v.Mau
    GROUP BY c.MaCN, v.VaiTro;
    IF (SELECT COUNT(*) FROM task9_quyen.NhanVien) <> 2 * (SELECT COUNT(*) FROM task9_quyen.ChiNhanh)
       OR NOT EXISTS (SELECT 1 FROM task9_quyen.ChiNhanh)
        THROW 59711, N'Mỗi chi nhánh hoạt động cần một lễ tân và một nhân viên bán hàng công tác suốt cửa sổ dữ liệu (từ ngày trước @TuNgay).', 1;
    -- (MaHV là IDENTITY, thứ tự cấp không bảo đảm giữa các lượt); không có bộ của Huy thì theo MaHV.
    CREATE TABLE task9_quyen.HoiVien (STT INT NOT NULL PRIMARY KEY, MaHV INT NOT NULL UNIQUE, MaTK INT NOT NULL,
        STTCN INT NOT NULL);
    DECLARE @SoCNHV INT = (SELECT COUNT(*) FROM task9_quyen.ChiNhanh);
    IF OBJECT_ID('task9_huy.HoiVien') IS NOT NULL
        INSERT task9_quyen.HoiVien (STT, MaHV, MaTK, STTCN)
        SELECT x.STT, x.MaHV, tk.MaTK, (x.STT - 1) % @SoCNHV + 1
        FROM (SELECT ROW_NUMBER() OVER (ORDER BY h.STT) AS STT, hv.MaHV
              FROM task9_huy.HoiVien h JOIN dbo.HOI_VIEN hv ON hv.MaHV = h.MaHV
              WHERE hv.NgayDangKy <= @TuUTC) x
        JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = x.MaHV;
    ELSE
        INSERT task9_quyen.HoiVien (STT, MaHV, MaTK, STTCN)
        SELECT x.STT, x.MaHV, tk.MaTK, (x.STT - 1) % @SoCNHV + 1
        FROM (SELECT ROW_NUMBER() OVER (ORDER BY MaHV) AS STT, MaHV FROM dbo.HOI_VIEN WHERE NgayDangKy <= @TuUTC) x
        JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = x.MaHV;
    IF (SELECT COUNT(*) FROM task9_quyen.HoiVien) < 100
        THROW 59712, N'Cần ít nhất 100 hội viên đăng ký trước @TuNgay (chạy bước 1 của Huy trước).', 1;

    INSERT task9_quyen.TienDo VALUES ('1-DanhMuc', SYSUTCDATETIME());
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- =====================================================================
-- Lô 2. Hóa đơn gói thật cho yêu cầu của Huy (một dòng, một đơn vị, đúng chủ/gói/chi nhánh/thời điểm)
-- =====================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @Seed INT = (SELECT Seed FROM task9_quyen.CauHinh);
CREATE TABLE task9_quyen.HoaDonGoi (STT INT NOT NULL PRIMARY KEY, MaHD INT NOT NULL UNIQUE);

IF OBJECT_ID('task9_huy.YeuCauHoaDon') IS NOT NULL
BEGIN
    DECLARE @TuNgay DATE, @DenNgay DATE;
    SELECT @TuNgay = TuNgay, @DenNgay = DenNgay FROM task9_quyen.CauHinh;
    IF EXISTS (SELECT 1 FROM task9_huy.YeuCauHoaDon y
               LEFT JOIN task9_quyen.NhanVien nv ON nv.MaCN = y.MaCN AND nv.VaiTro = 'LeTan'
               LEFT JOIN dbo.GOI_DICH_VU g ON g.MaGoi = y.MaGoi
               LEFT JOIN dbo.HOI_VIEN hv ON hv.MaHV = y.MaHV
               WHERE nv.MaNV IS NULL OR g.MaGoi IS NULL OR g.LoaiGoi NOT IN (N'TronGoi', N'GoiPT')
                  OR hv.MaHV IS NULL OR y.NgayLapUTC < hv.NgayDangKy
                  OR CONVERT(DATE, DATEADD(HOUR, 7, y.NgayLapUTC)) < @TuNgay
                  OR CONVERT(DATE, DATEADD(HOUR, 7, y.NgayLapUTC)) >= @DenNgay)
        THROW 59720, N'Yêu cầu hóa đơn của Huy ngoài cửa sổ, thiếu lễ tân/gói/hội viên hoặc lập trước ngày đăng ký.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        MERGE dbo.HOA_DON AS t
        USING (
            SELECT y.STT, y.MaHV, y.MaCN, y.NgayLapUTC, nv.MaNV, g.GiaTien,
                   CASE WHEN h.V % 100 < 40 THEN N'TienMat' WHEN h.V % 100 < 75 THEN N'The' ELSE N'VNPay' END AS PTTT
            FROM task9_huy.YeuCauHoaDon y
            JOIN dbo.GOI_DICH_VU g ON g.MaGoi = y.MaGoi
            JOIN task9_quyen.NhanVien nv ON nv.MaCN = y.MaCN AND nv.VaiTro = 'LeTan'
            CROSS APPLY task9_quyen.H(y.STT, 11, @Seed) h
        ) AS s ON 1 = 0
        WHEN NOT MATCHED THEN
            INSERT (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
            VALUES (s.NgayLapUTC, s.MaHV, s.MaNV, s.MaCN, N'TaiQuay', s.PTTT, s.GiaTien, 0, NULL)
        OUTPUT s.STT, inserted.MaHD INTO task9_quyen.HoaDonGoi (STT, MaHD);

        INSERT dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
        SELECT m.MaHD, y.MaGoi, NULL, 1, g.GiaTien
        FROM task9_quyen.HoaDonGoi m
        JOIN task9_huy.YeuCauHoaDon y ON y.STT = m.STT
        JOIN dbo.GOI_DICH_VU g ON g.MaGoi = y.MaGoi
        ORDER BY m.MaHD;

        -- Bàn giao cho bước 2 của Huy: khóa (phiên bản dataset, STT yêu cầu) -> MaHD thật.
        INSERT task9_huy.HoaDon (STT, MaHD) SELECT STT, MaHD FROM task9_quyen.HoaDonGoi;

        IF (SELECT COUNT(*) FROM task9_huy.HoaDon) <> (SELECT COUNT(*) FROM task9_huy.YeuCauHoaDon)
            THROW 59721, N'Số hóa đơn gói khác số yêu cầu của Huy.', 1;
        INSERT task9_quyen.TienDo VALUES ('2-HoaDonGoi', SYSUTCDATETIME());
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH;
END
ELSE
    INSERT task9_quyen.TienDo VALUES ('2-HoaDonGoi-BoQua', SYSUTCDATETIME());
GO

-- =====================================================================
-- Lô 3. Kế hoạch và ghi hóa đơn bán lẻ + vé Spa trong cửa sổ
-- =====================================================================
-- Phân bố: bán lẻ 65% trong [17:00,20:00) VN, phần còn lại [06:00,17:00) và [20:00,22:00); Spa [09:00,21:00).
-- Hội viên chọn theo 3 nhóm chi tiêu (nặng ~2%, vừa ~10%, nhẹ còn lại). Nhóm trượt 1% số hội viên mỗi 183 ngày
-- nên có người lên hạng và xuống hạng giữa các kỳ. 85% hóa đơn tại chi nhánh nhà của hội viên.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @Seed INT, @TuNgay DATE, @DenNgay DATE, @L INT, @S INT, @VangLai INT;
SELECT @Seed = Seed, @TuNgay = TuNgay, @DenNgay = DenNgay, @L = BanLeMoiNgay, @S = SpaMoiNgay, @VangLai = TyLeVangLai
FROM task9_quyen.CauHinh;
DECLARE @SoNgay INT = DATEDIFF(DAY, @TuNgay, @DenNgay);
DECLARE @N INT = (SELECT COUNT(*) FROM task9_quyen.HoiVien);
DECLARE @SoCN INT = (SELECT COUNT(*) FROM task9_quyen.ChiNhanh);
DECLARE @SoO INT = (SELECT COUNT(*) FROM task9_quyen.OSanPham);
DECLARE @NhomP INT = CASE WHEN @N * 2 / 100 < 1 THEN 1 ELSE @N * 2 / 100 END;
DECLARE @NhomG INT = CASE WHEN @N * 10 / 100 < 1 THEN 1 ELSE @N * 10 / 100 END;
DECLARE @Truot INT = CASE WHEN @N / 100 < 1 THEN 1 ELSE @N / 100 END;
DECLARE @CaoDiem INT = @L * 65 / 100;
IF @N - @NhomP - @NhomG < 1 OR @CaoDiem < 1 OR @L - @CaoDiem < 1
    THROW 59730, N'Quy mô hội viên hoặc số hóa đơn bán lẻ/ngày quá nhỏ cho phân bố.', 1;
IF @L + @S > 10000
    THROW 59731, N'Tổng hóa đơn/ngày vượt bảng số 10000.', 1;

CREATE TABLE task9_quyen.KeHoach (
    K BIGINT NOT NULL PRIMARY KEY, Loai CHAR(1) NOT NULL,      -- L: bán lẻ, S: vé Spa
    NgayVN DATE NOT NULL, NgayLap DATETIME2(0) NOT NULL, STTHV INT NULL, MaHV INT NULL,
    MaCN INT NOT NULL, MaNV INT NOT NULL, PTTT NVARCHAR(20) NOT NULL, TongTien DECIMAL(18,0) NULL, MaHD INT NULL);
CREATE TABLE task9_quyen.KeHoachCT (K BIGINT NOT NULL, MaGoi INT NULL, MaSP INT NULL, SoLuong INT NOT NULL,
    DonGia DECIMAL(18,0) NOT NULL);

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT task9_quyen.KeHoach (K, Loai, NgayVN, NgayLap, STTHV, MaCN, MaNV, PTTT)
    SELECT k.K, k.Loai, k.NgayVN,
           DATEADD(SECOND, t.GiayVN - 7 * 3600, CONVERT(DATETIME2(0), k.NgayVN)),
           hv.STTHV, cn.MaCN, nv.MaNV,
           CASE WHEN h6.V % 100 < 40 THEN N'TienMat' WHEN h6.V % 100 < 75 THEN N'The' ELSE N'VNPay' END
    FROM task9_quyen.So d
    JOIN task9_quyen.So n ON n.N <= @L + @S
    CROSS APPLY (SELECT CONVERT(BIGINT, d.N - 1) * (@L + @S) + n.N AS K,
                        CASE WHEN n.N <= @L THEN 'L' ELSE 'S' END AS Loai,
                        DATEADD(DAY, d.N - 1, @TuNgay) AS NgayVN,
                        (d.N - 1) / 183 AS Ky) k
    CROSS APPLY task9_quyen.H(k.K, 1, @Seed) h1
    CROSS APPLY task9_quyen.H(k.K, 2, @Seed) h2
    CROSS APPLY task9_quyen.H(k.K, 3, @Seed) h3
    CROSS APPLY task9_quyen.H(k.K, 4, @Seed) h4
    CROSS APPLY task9_quyen.H(k.K, 5, @Seed) h5
    CROSS APPLY task9_quyen.H(k.K, 6, @Seed) h6
    CROSS APPLY (SELECT CASE
        WHEN k.Loai = 'L' AND n.N <= @CaoDiem
            THEN 17 * 3600 + CONVERT(INT, CONVERT(BIGINT, n.N - 1) * 10800 / @CaoDiem)
        WHEN k.Loai = 'L'
            THEN 6 * 3600 + x.Slot + CASE WHEN x.Slot >= 39600 THEN 10800 ELSE 0 END
        ELSE 9 * 3600 + CONVERT(INT, CONVERT(BIGINT, n.N - @L - 1) * 43200 / @S) END AS GiayVN
        FROM (SELECT CONVERT(INT, CONVERT(BIGINT, n.N - @CaoDiem - 1) * 46800 / (@L - @CaoDiem)) AS Slot) x) t
    CROSS APPLY (SELECT CASE
        WHEN k.Loai = 'L' AND h1.V % 100 < @VangLai THEN NULL
        ELSE CONVERT(INT, (CONVERT(BIGINT, k.Ky) * @Truot + CASE
              WHEN h2.V % 100 < CASE k.Loai WHEN 'L' THEN 25 ELSE 35 END THEN h3.V % @NhomP
              WHEN h2.V % 100 < CASE k.Loai WHEN 'L' THEN 55 ELSE 70 END THEN @NhomP + h3.V % @NhomG
              ELSE @NhomP + @NhomG + h3.V % (@N - @NhomP - @NhomG) END) % @N) + 1 END AS STTHV) hv
    LEFT JOIN task9_quyen.HoiVien hvr ON hvr.STT = hv.STTHV
    CROSS APPLY (SELECT CASE WHEN hv.STTHV IS NOT NULL AND h4.V % 100 < 85 THEN hvr.STTCN
                             ELSE CONVERT(INT, h5.V % @SoCN) + 1 END AS STTCN) c
    JOIN task9_quyen.ChiNhanh cn ON cn.STT = c.STTCN
    JOIN task9_quyen.NhanVien nv ON nv.MaCN = cn.MaCN AND nv.VaiTro = CASE k.Loai WHEN 'L' THEN 'BanHang' ELSE 'LeTan' END
    WHERE d.N <= @SoNgay;

    UPDATE k SET MaHV = hv.MaHV FROM task9_quyen.KeHoach k JOIN task9_quyen.HoiVien hv ON hv.STT = k.STTHV;

    -- Dòng chi tiết. Spa: 1 vé. Bán lẻ: 1-3 lượt chọn sản phẩm (trọng số), gộp trùng sản phẩm.
    INSERT task9_quyen.KeHoachCT (K, MaGoi, MaSP, SoLuong, DonGia)
    SELECT k.K, g.MaGoi, NULL, 1, g.GiaTien
    FROM task9_quyen.KeHoach k CROSS JOIN task9_quyen.Goi g
    WHERE k.Loai = 'S' AND g.VaiTro = 'SPA';

    INSERT task9_quyen.KeHoachCT (K, MaGoi, MaSP, SoLuong, DonGia)
    SELECT x.K, NULL, sp.MaSP, SUM(x.SoLuong), sp.GiaBan
    FROM (
        SELECT k.K, o.STTSP,
               CASE WHEN s.GiaBan >= 300000 THEN 1 ELSE 1 + CONVERT(INT, hq.V % 2) END AS SoLuong
        FROM task9_quyen.KeHoach k
        CROSS APPLY task9_quyen.H(k.K, 7, @Seed) h7
        JOIN task9_quyen.So i ON i.N <= CASE WHEN h7.V % 10 < 5 THEN 1 WHEN h7.V % 10 < 8 THEN 2 ELSE 3 END
        CROSS APPLY task9_quyen.H(k.K * 4 + i.N, 8, @Seed) h8
        CROSS APPLY task9_quyen.H(k.K * 4 + i.N, 9, @Seed) hq
        JOIN task9_quyen.OSanPham o ON o.O = CONVERT(INT, h8.V % @SoO)
        JOIN task9_quyen.SanPham s ON s.STT = o.STTSP
        WHERE k.Loai = 'L'
    ) x
    JOIN task9_quyen.SanPham sp ON sp.STT = x.STTSP
    GROUP BY x.K, sp.MaSP, sp.GiaBan;

    CREATE CLUSTERED INDEX IX_KeHoachCT ON task9_quyen.KeHoachCT (K);

    UPDATE k SET TongTien = t.Tong
    FROM task9_quyen.KeHoach k
    JOIN (SELECT K, SUM(CONVERT(DECIMAL(18,0), SoLuong) * DonGia) AS Tong FROM task9_quyen.KeHoachCT GROUP BY K) t
      ON t.K = k.K;
    IF EXISTS (SELECT 1 FROM task9_quyen.KeHoach WHERE TongTien IS NULL OR TongTien <= 0)
        THROW 59732, N'Có hóa đơn kế hoạch không có dòng chi tiết.', 1;

    -- Ghi hóa đơn; voucher gắn ở lô 4 nên lúc này GiamGia = 0.
    CREATE TABLE #Map (K BIGINT NOT NULL PRIMARY KEY, MaHD INT NOT NULL);
    MERGE dbo.HOA_DON AS t
    USING (SELECT K, NgayLap, MaHV, MaNV, MaCN, PTTT, TongTien FROM task9_quyen.KeHoach) AS s ON 1 = 0
    WHEN NOT MATCHED THEN
        INSERT (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
        VALUES (s.NgayLap, s.MaHV, s.MaNV, s.MaCN, N'TaiQuay', s.PTTT, s.TongTien, 0, NULL)
    OUTPUT s.K, inserted.MaHD INTO #Map (K, MaHD);

    UPDATE k SET MaHD = m.MaHD FROM task9_quyen.KeHoach k JOIN #Map m ON m.K = k.K;
    CREATE UNIQUE INDEX UX_KeHoach_MaHD ON task9_quyen.KeHoach (MaHD);

    INSERT dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
    SELECT k.MaHD, c.MaGoi, c.MaSP, c.SoLuong, c.DonGia
    FROM task9_quyen.KeHoachCT c JOIN task9_quyen.KeHoach k ON k.K = c.K
    ORDER BY k.MaHD, c.MaSP;

    INSERT task9_quyen.TienDo VALUES ('3-BanLeSpa', SYSUTCDATETIME());
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- =====================================================================
-- Lô 4. Đổi điểm lấy voucher và dùng voucher trên hóa đơn sau
-- =====================================================================
-- Hội viên có STT chia hết cho 3 đổi một voucher mỗi khi điểm tích lũy GỘP (trước giảm giá) vượt một bội số
-- @BuocDiemDoi; đổi 1 giờ sau hóa đơn làm vượt. Vì bước >= 2000 và giảm giá tối đa 300 điểm/voucher,
-- số dư không thể âm; lô 5 vẫn kiểm tra lại theo thời gian.
-- 75% voucher được dùng ở hóa đơn bán lẻ/Spa đầu tiên của chủ sau lúc đổi và còn hạn (đến hết HanSuDung VN).
-- GiamGia = MIN(GiaTriGiam, TongTien) theo quy tắc voucher lớn hơn tiền hàng đã chốt.
-- Mọi phép băm và thứ tự hòa dùng khóa cố định của bộ sinh (K của kế hoạch bán lẻ/Spa, 1.000.000.000 + STT
-- yêu cầu gói của Huy), không dùng MaHD/MaDoi vì IDENTITY không bảo đảm thứ tự cấp giữa các lượt.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @Seed INT, @DenNgay DATE, @Buoc INT;
SELECT @Seed = Seed, @DenNgay = DenNgay, @Buoc = BuocDiemDoi FROM task9_quyen.CauHinh;
DECLARE @DenUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay));

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT hd.MaHD, hd.MaHV, hd.NgayLap, x.Khoa,
           SUM(CONVERT(BIGINT, FLOOR(hd.TongTien / 1000))) OVER (PARTITION BY hd.MaHV ORDER BY hd.NgayLap, x.Khoa
               ROWS UNBOUNDED PRECEDING) AS DiemGop
    INTO #Gop
    FROM dbo.HOA_DON hd
    JOIN task9_quyen.HoiVien hv ON hv.MaHV = hd.MaHV
    LEFT JOIN task9_quyen.KeHoach k ON k.MaHD = hd.MaHD
    LEFT JOIN task9_quyen.HoaDonGoi g ON g.MaHD = hd.MaHD
    CROSS APPLY (SELECT COALESCE(k.K, 1000000000 + CONVERT(BIGINT, g.STT)) AS Khoa) x
    WHERE hv.STT % 3 = 0;
    IF EXISTS (SELECT 1 FROM #Gop WHERE Khoa IS NULL)
        THROW 59740, N'Có hóa đơn hội viên không thuộc bộ sinh; không xác định được khóa cố định.', 1;

    SELECT g.MaHD, g.Khoa, g.MaHV, DATEADD(HOUR, 1, g.NgayLap) AS NgayDoi, u.MaUuDai, u.GiaTriGiam,
           DATEADD(DAY, u.SoNgay, CONVERT(DATE, DATEADD(HOUR, 8, g.NgayLap))) AS HanSuDung
    INTO #KeHoachDoi
    FROM (SELECT MaHD, Khoa, MaHV, NgayLap, DiemGop / @Buoc AS Moc,
                 LAG(DiemGop / @Buoc, 1, 0) OVER (PARTITION BY MaHV ORDER BY NgayLap, Khoa) AS MocTruoc
          FROM #Gop) g
    CROSS APPLY task9_quyen.H(g.Khoa, 21, @Seed) h
    JOIN task9_quyen.UuDai u ON u.STT = CONVERT(INT, h.V % 3)
    WHERE g.Moc > g.MocTruoc AND DATEADD(HOUR, 1, g.NgayLap) < @DenUTC;

    CREATE TABLE #MapDoi (MaHDNguon INT NOT NULL PRIMARY KEY, MaDoi INT NOT NULL);
    MERGE dbo.DOI_VOUCHER AS t
    USING (SELECT k.MaHD, tk.MaTK, k.MaUuDai, k.NgayDoi, k.HanSuDung, k.GiaTriGiam
           FROM #KeHoachDoi k JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = k.MaHV) AS s ON 1 = 0
    WHEN NOT MATCHED THEN
        INSERT (MaTK, MaUuDai, NgayDoi, HanSuDung, GiaTriGiam)
        VALUES (s.MaTK, s.MaUuDai, s.NgayDoi, s.HanSuDung, s.GiaTriGiam)
    OUTPUT s.MaHD, inserted.MaDoi INTO #MapDoi (MaHDNguon, MaDoi);

    CREATE TABLE task9_quyen.Doi (MaDoi INT NOT NULL PRIMARY KEY, MaHDNguon INT NOT NULL, KhoaNguon BIGINT NOT NULL,
        MaHDDung INT NULL);
    INSERT task9_quyen.Doi (MaDoi, MaHDNguon, KhoaNguon)
    SELECT m.MaDoi, m.MaHDNguon, k.Khoa FROM #MapDoi m JOIN #KeHoachDoi k ON k.MaHD = m.MaHDNguon;

    -- Chọn hóa đơn dùng: hóa đơn bán lẻ/Spa đầu tiên của chủ sau lúc đổi, còn hạn. Một hóa đơn nhận tối đa 1 voucher.
    ;WITH UngVien AS (
        SELECT d.MaDoi, d.KhoaNguon, dv.NgayDoi, k.MaHD,
               ROW_NUMBER() OVER (PARTITION BY d.MaDoi ORDER BY k.NgayLap, k.K) AS ThuTu
        FROM task9_quyen.Doi d
        JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = d.MaDoi
        JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
        CROSS APPLY task9_quyen.H(d.KhoaNguon, 22, @Seed) h
        JOIN task9_quyen.KeHoach k ON k.MaHV = tk.MaHV AND k.NgayLap > dv.NgayDoi
             AND k.NgayVN <= dv.HanSuDung
        WHERE h.V % 100 < 75
    ), DauTien AS (
        SELECT MaDoi, MaHD, ROW_NUMBER() OVER (PARTITION BY MaHD ORDER BY NgayDoi, KhoaNguon) AS ThuTuHD
        FROM UngVien WHERE ThuTu = 1
    )
    UPDATE d SET MaHDDung = x.MaHD
    FROM task9_quyen.Doi d JOIN DauTien x ON x.MaDoi = d.MaDoi AND x.ThuTuHD = 1;

    UPDATE hd SET MaDoi = d.MaDoi,
                  GiamGia = CASE WHEN dv.GiaTriGiam > hd.TongTien THEN hd.TongTien ELSE dv.GiaTriGiam END
    FROM dbo.HOA_DON hd
    JOIN task9_quyen.Doi d ON d.MaHDDung = hd.MaHD
    JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = d.MaDoi;

    INSERT task9_quyen.TienDo VALUES ('4-Voucher', SYSUTCDATETIME());
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- =====================================================================
-- Lô 5. Lịch sử điểm, điểm hiện tại, chi tiêu tháng
-- =====================================================================
-- Mỗi hóa đơn có hội viên: đúng 1 dòng CongDiem = FLOOR(ThanhTien/1000), kể cả 0 điểm (BR-LOY02, RB-ATT-15).
-- Mỗi lượt đổi: đúng 1 dòng TruDiem = DiemCanDoi tại NgayDoi. MaLSTD tăng theo thời gian.
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT dbo.LICH_SU_TICH_DIEM (MaTK, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian)
    SELECT x.MaTK, x.Loai, x.SoDiem, x.MaHD, x.MaDoi, x.ThoiGian
    FROM (
        SELECT tk.MaTK, N'CongDiem' AS Loai, CONVERT(INT, FLOOR(hd.ThanhTien / 1000)) AS SoDiem,
               hd.MaHD, CONVERT(INT, NULL) AS MaDoi, hd.NgayLap AS ThoiGian, 0 AS Thu, hd.MaHD AS Ma
        FROM dbo.HOA_DON hd JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = hd.MaHV
        UNION ALL
        SELECT dv.MaTK, N'TruDiem', u.DiemCanDoi, NULL, dv.MaDoi, dv.NgayDoi, 1, dv.MaDoi
        FROM dbo.DOI_VOUCHER dv JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    ) x
    ORDER BY x.ThoiGian, x.Thu, x.Ma;

    IF EXISTS (
        SELECT 1 FROM (
            SELECT SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN CONVERT(BIGINT, SoDiem) ELSE -CONVERT(BIGINT, SoDiem) END)
                   OVER (PARTITION BY MaTK ORDER BY ThoiGian, MaLSTD ROWS UNBOUNDED PRECEDING) AS SoDu
            FROM dbo.LICH_SU_TICH_DIEM) s
        WHERE s.SoDu < 0)
        THROW 59750, N'Có lượt đổi voucher khi chưa đủ điểm theo thời gian.', 1;

    UPDATE tk SET DiemHienTai = ISNULL(x.Diem, 0)
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN (SELECT MaTK, SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN SoDiem ELSE -SoDiem END) AS Diem
               FROM dbo.LICH_SU_TICH_DIEM GROUP BY MaTK) x ON x.MaTK = tk.MaTK;

    INSERT dbo.CHI_TIEU_THANG_HOI_VIEN (MaHV, Nam, Thang, TongChiTieu)
    SELECT MaHV, YEAR(n.NgayVN), MONTH(n.NgayVN), SUM(ThanhTien)
    FROM dbo.HOA_DON
    CROSS APPLY (SELECT CONVERT(DATE, DATEADD(HOUR, 7, NgayLap)) AS NgayVN) n
    WHERE MaHV IS NOT NULL
    GROUP BY MaHV, YEAR(n.NgayVN), MONTH(n.NgayVN);

    INSERT task9_quyen.TienDo VALUES ('5-Diem-ChiTieu', SYSUTCDATETIME());
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- =====================================================================
-- Lô 6. Mô phỏng job xét hạng 00:00 VN mỗi đêm (cùng công thức sp_XetHangLoyalty)
-- =====================================================================
-- Đêm D xét chi tiêu các tháng [tháng(D)-11, tháng(D)] của hóa đơn lập trước 00:00 VN ngày D.
-- Hạng chỉ có thể đổi ở đêm sau một ngày có hóa đơn hoặc đêm đầu tháng (tháng cũ rời cửa sổ), nên chỉ
-- tính các đêm đó; kết quả trùng với chạy job đủ mọi đêm. Ghi LICH_SU_THAY_DOI_HANG khi hạng đổi,
-- NgayDoiHang = thời điểm chạy job (UTC). Hạng cuối = hạng sau job đêm @DenNgay.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @TuNgay DATE, @DenNgay DATE;
SELECT @TuNgay = TuNgay, @DenNgay = DenNgay FROM task9_quyen.CauHinh;
DECLARE @Silver INT = (SELECT MaHang FROM dbo.HANG_HOI_VIEN WHERE TenHang = N'Silver');

SELECT MaHV, n.NgayVN AS Ngay, SUM(ThanhTien) AS Tien
INTO #NgayChi
FROM dbo.HOA_DON CROSS APPLY (SELECT CONVERT(DATE, DATEADD(HOUR, 7, NgayLap)) AS NgayVN) n
WHERE MaHV IS NOT NULL
GROUP BY MaHV, n.NgayVN;

SELECT MaHV, Ngay, SUM(Tien) OVER (PARTITION BY MaHV ORDER BY Ngay ROWS UNBOUNDED PRECEDING) AS LuyKe
INTO #LuyKe FROM #NgayChi;
CREATE UNIQUE CLUSTERED INDEX IX_LuyKe ON #LuyKe (MaHV, Ngay);

SELECT DATEADD(MONTH, n.N, DATEFROMPARTS(YEAR(@TuNgay), MONTH(@TuNgay), 1)) AS Dem
INTO #DauThang
FROM task9_quyen.So n
WHERE DATEADD(MONTH, n.N, DATEFROMPARTS(YEAR(@TuNgay), MONTH(@TuNgay), 1)) <= @DenNgay;

SELECT x.MaHV, x.Dem
INTO #Dem
FROM (
    SELECT MaHV, DATEADD(DAY, 1, Ngay) AS Dem FROM #NgayChi WHERE DATEADD(DAY, 1, Ngay) <= @DenNgay
    UNION
    SELECT m.MaHV, d.Dem
    FROM (SELECT MaHV, MIN(Ngay) AS NgayDau FROM #NgayChi GROUP BY MaHV) m
    JOIN #DauThang d ON d.Dem > m.NgayDau
) x;
CREATE UNIQUE CLUSTERED INDEX IX_Dem ON #Dem (MaHV, Dem);

SELECT d.MaHV, d.Dem, ISNULL(a.LuyKe, 0) - ISNULL(b.LuyKe, 0) AS ChiTieu12T
INTO #XetDem
FROM #Dem d
OUTER APPLY (SELECT TOP (1) c.LuyKe FROM #LuyKe c WHERE c.MaHV = d.MaHV AND c.Ngay < d.Dem ORDER BY c.Ngay DESC) a
OUTER APPLY (SELECT TOP (1) c.LuyKe FROM #LuyKe c WHERE c.MaHV = d.MaHV
             AND c.Ngay < DATEADD(MONTH, -11, DATEFROMPARTS(YEAR(d.Dem), MONTH(d.Dem), 1))
             ORDER BY c.Ngay DESC) b;

SELECT tk.MaTK, x.Dem, hg.MaHang,
       LAG(hg.MaHang, 1, @Silver) OVER (PARTITION BY tk.MaTK ORDER BY x.Dem) AS HangTruoc,
       ROW_NUMBER() OVER (PARTITION BY tk.MaTK ORDER BY x.Dem DESC) AS CuoiCung
INTO #HangDem
FROM #XetDem x
JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = x.MaHV
JOIN dbo.HANG_HOI_VIEN hg ON x.ChiTieu12T >= hg.ChiTieuTu AND (hg.ChiTieuDen IS NULL OR x.ChiTieu12T < hg.ChiTieuDen);

IF (SELECT COUNT_BIG(*) FROM #HangDem) <> (SELECT COUNT_BIG(*) FROM #XetDem)
    THROW 59760, N'Có đêm xét không xác định được đúng một hạng.', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.LICH_SU_THAY_DOI_HANG (MaTK, MaHangCu, MaHangMoi, NgayDoiHang)
    SELECT MaTK, HangTruoc, MaHang, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), Dem))
    FROM #HangDem WHERE MaHang <> HangTruoc
    ORDER BY Dem, MaTK;

    UPDATE tk SET MaHang = h.MaHang
    FROM dbo.TAI_KHOAN_LOYALTY tk JOIN #HangDem h ON h.MaTK = tk.MaTK AND h.CuoiCung = 1;

    INSERT task9_quyen.TienDo VALUES ('6-XetHang', SYSUTCDATETIME());
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- =====================================================================
-- Lô 7. Kho: tồn đầu kỳ, phiếu nhập mỗi ngày bán, phiếu điều chỉnh hằng tuần, TON_KHO
-- =====================================================================
-- Tồn đầu 50/sản phẩm/chi nhánh (05:30 VN ngày trước @TuNgay). Mỗi ngày có bán: phiếu Nhập 05:30 VN bằng
-- đúng số bán trong ngày, nên tồn không âm ở mọi thời điểm. Mỗi 7 ngày: phiếu Điều chỉnh -1 một sản phẩm
-- (22:30 VN, có lý do). Phiếu do nhân viên bán hàng của chi nhánh lập. TON_KHO = nhập + điều chỉnh - bán.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @TuNgay DATE, @DenNgay DATE;
SELECT @TuNgay = TuNgay, @DenNgay = DenNgay FROM task9_quyen.CauHinh;
DECLARE @SoSP INT = (SELECT COUNT(*) FROM task9_quyen.SanPham);

SELECT k.MaCN, k.NgayVN, c.MaSP, SUM(c.SoLuong) AS SL
INTO #Ban
FROM task9_quyen.KeHoach k JOIN task9_quyen.KeHoachCT c ON c.K = k.K
WHERE c.MaSP IS NOT NULL
GROUP BY k.MaCN, k.NgayVN, c.MaSP;

CREATE TABLE #Phieu (Khoa VARCHAR(40) NOT NULL PRIMARY KEY, MaCN INT NOT NULL, Loai NVARCHAR(20) NOT NULL,
    NgayLap DATETIME2(0) NOT NULL, LyDo NVARCHAR(255) NULL, MaPhieu INT NULL);
CREATE TABLE #DongPhieu (Khoa VARCHAR(40) NOT NULL, MaSP INT NOT NULL, SoLuong INT NOT NULL, PRIMARY KEY (Khoa, MaSP));

INSERT #Phieu (Khoa, MaCN, Loai, NgayLap, LyDo)
SELECT CONCAT('D|', c.MaCN), c.MaCN, N'Nhap',
       DATEADD(MINUTE, 330 - 420, CONVERT(DATETIME2(0), DATEADD(DAY, -1, @TuNgay))), N'Tồn đầu kỳ'
FROM task9_quyen.ChiNhanh c;
INSERT #DongPhieu SELECT CONCAT('D|', c.MaCN), s.MaSP, 50 FROM task9_quyen.ChiNhanh c CROSS JOIN task9_quyen.SanPham s;

INSERT #Phieu (Khoa, MaCN, Loai, NgayLap, LyDo)
SELECT DISTINCT CONCAT('N|', MaCN, '|', CONVERT(CHAR(8), NgayVN, 112)), MaCN, N'Nhap',
       DATEADD(MINUTE, 330 - 420, CONVERT(DATETIME2(0), NgayVN)), N'Nhập hàng theo ngày'
FROM #Ban;
INSERT #DongPhieu SELECT CONCAT('N|', MaCN, '|', CONVERT(CHAR(8), NgayVN, 112)), MaSP, SL FROM #Ban;

INSERT #Phieu (Khoa, MaCN, Loai, NgayLap, LyDo)
SELECT CONCAT('C|', c.MaCN, '|', n.N), c.MaCN, N'DieuChinh',
       DATEADD(MINUTE, 1350 - 420, CONVERT(DATETIME2(0), DATEADD(DAY, n.N * 7 - 1, @TuNgay))),
       N'Kiểm kê lệch/hàng hỏng'
FROM task9_quyen.ChiNhanh c JOIN task9_quyen.So n ON DATEADD(DAY, n.N * 7 - 1, @TuNgay) < @DenNgay;
INSERT #DongPhieu
SELECT CONCAT('C|', c.MaCN, '|', n.N), s.MaSP, -1
FROM task9_quyen.ChiNhanh c JOIN task9_quyen.So n ON DATEADD(DAY, n.N * 7 - 1, @TuNgay) < @DenNgay
JOIN task9_quyen.SanPham s ON s.STT = (n.N + c.STT) % @SoSP + 1;

BEGIN TRY
    BEGIN TRANSACTION;
    CREATE TABLE #MapPhieu (Khoa VARCHAR(40) NOT NULL PRIMARY KEY, MaPhieu INT NOT NULL);
    MERGE dbo.PHIEU_KHO AS t
    USING (SELECT p.Khoa, p.MaCN, nv.MaNV, p.Loai, p.NgayLap, p.LyDo
           FROM #Phieu p JOIN task9_quyen.NhanVien nv ON nv.MaCN = p.MaCN AND nv.VaiTro = 'BanHang') AS s ON 1 = 0
    WHEN NOT MATCHED THEN
        INSERT (MaCN, MaNV, LoaiPhieu, NgayLap, LyDo) VALUES (s.MaCN, s.MaNV, s.Loai, s.NgayLap, s.LyDo)
    OUTPUT s.Khoa, inserted.MaPhieu INTO #MapPhieu (Khoa, MaPhieu);

    INSERT dbo.CHI_TIET_PHIEU_KHO (MaPhieu, MaSP, SoLuong)
    SELECT m.MaPhieu, d.MaSP, d.SoLuong FROM #DongPhieu d JOIN #MapPhieu m ON m.Khoa = d.Khoa
    ORDER BY m.MaPhieu, d.MaSP;

    INSERT dbo.TON_KHO (MaCN, MaSP, SoLuongTon)
    SELECT x.MaCN, x.MaSP, SUM(x.SL)
    FROM (
        SELECT pk.MaCN, ct.MaSP, ct.SoLuong AS SL
        FROM dbo.PHIEU_KHO pk JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
        UNION ALL
        SELECT hd.MaCN, ct.MaSP, -ct.SoLuong
        FROM dbo.HOA_DON hd JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = hd.MaHD
        WHERE ct.MaSP IS NOT NULL
    ) x
    GROUP BY x.MaCN, x.MaSP;

    INSERT task9_quyen.TienDo VALUES ('7-Kho', SYSUTCDATETIME());
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- =====================================================================
-- Lô 8. Bàn giao: số dòng, mã mẫu cho phép đo KB3 (chỉ đọc)
-- =====================================================================
SET NOCOUNT ON;
DECLARE @DenNgay DATE = (SELECT DenNgay FROM task9_quyen.CauHinh);
DECLARE @DenUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay));

SELECT N'HOA_DON' AS Bang, COUNT_BIG(*) AS SoDong FROM dbo.HOA_DON
UNION ALL SELECT N'CHI_TIET_HOA_DON', COUNT_BIG(*) FROM dbo.CHI_TIET_HOA_DON
UNION ALL SELECT N'DOI_VOUCHER', COUNT_BIG(*) FROM dbo.DOI_VOUCHER
UNION ALL SELECT N'LICH_SU_TICH_DIEM', COUNT_BIG(*) FROM dbo.LICH_SU_TICH_DIEM
UNION ALL SELECT N'TAI_KHOAN_LOYALTY', COUNT_BIG(*) FROM dbo.TAI_KHOAN_LOYALTY
UNION ALL SELECT N'LICH_SU_THAY_DOI_HANG', COUNT_BIG(*) FROM dbo.LICH_SU_THAY_DOI_HANG
UNION ALL SELECT N'CHI_TIEU_THANG_HOI_VIEN', COUNT_BIG(*) FROM dbo.CHI_TIEU_THANG_HOI_VIEN
UNION ALL SELECT N'PHIEU_KHO', COUNT_BIG(*) FROM dbo.PHIEU_KHO
UNION ALL SELECT N'CHI_TIET_PHIEU_KHO', COUNT_BIG(*) FROM dbo.CHI_TIET_PHIEU_KHO
UNION ALL SELECT N'TON_KHO', COUNT_BIG(*) FROM dbo.TON_KHO
UNION ALL SELECT N'SAN_PHAM', COUNT_BIG(*) FROM dbo.SAN_PHAM
UNION ALL SELECT N'UU_DAI_VOUCHER', COUNT_BIG(*) FROM dbo.UU_DAI_VOUCHER;

-- Mã mẫu: mỗi loại một dòng; loại không có trong bộ dữ liệu thì không xuất.
-- 05/12/2026: lọc tháng thẳng trên Nam/Thang thay cho DATEFROMPARTS(ct.Nam, ct.Thang, 1) BETWEEN ... (đồng bộ sp_XetHangLoyalty);
-- không đổi kết quả. Bộ dữ liệu FitLife_Task9_Chung_Lon_d89725933d3c được sinh/đối soát bằng bản trước.
DECLARE @CsThangCuoi DATE = DATEFROMPARTS(YEAR(@DenNgay), MONTH(@DenNgay), 1);
DECLARE @CsThangDau  DATE = DATEADD(MONTH, -11, @CsThangCuoi);
DECLARE @NamDau  SMALLINT = YEAR(@CsThangDau),  @ThangDauSo  TINYINT = MONTH(@CsThangDau);
DECLARE @NamCuoi SMALLINT = YEAR(@CsThangCuoi), @ThangCuoiSo TINYINT = MONTH(@CsThangCuoi);

SELECT tk.MaTK, tk.MaHV, ISNULL(SUM(ct.TongChiTieu), 0) AS ChiTieu12T
INTO #ChiTieuT
FROM dbo.TAI_KHOAN_LOYALTY tk
LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct ON ct.MaHV = tk.MaHV
     AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
          OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))
GROUP BY tk.MaTK, tk.MaHV;
SELECT MaHV, COUNT_BIG(*) AS SoHoaDon INTO #SoHD FROM dbo.HOA_DON WHERE MaHV IS NOT NULL GROUP BY MaHV;

CREATE TABLE #MaMau (Loai NVARCHAR(40) NOT NULL, MaHV INT NULL, MaTK INT NULL, MaHD INT NULL, MaDoi INT NULL,
    GhiChu NVARCHAR(200) NULL);
INSERT #MaMau SELECT TOP (1) N'HV_NHIEU_HOA_DON', s.MaHV, c.MaTK, NULL, NULL,
       CONCAT(N'SoHoaDon=', s.SoHoaDon, N'; ChiTieu12T=', c.ChiTieu12T)
FROM #SoHD s JOIN #ChiTieuT c ON c.MaHV = s.MaHV ORDER BY s.SoHoaDon DESC, s.MaHV;
INSERT #MaMau SELECT TOP (1) N'HV_IT_HOA_DON', s.MaHV, c.MaTK, NULL, NULL, CONCAT(N'SoHoaDon=', s.SoHoaDon)
FROM #SoHD s JOIN #ChiTieuT c ON c.MaHV = s.MaHV ORDER BY s.SoHoaDon, s.MaHV;
INSERT #MaMau SELECT TOP (1) N'HV_KHONG_HOA_DON', c.MaHV, c.MaTK, NULL, NULL, NULL
FROM #ChiTieuT c WHERE NOT EXISTS (SELECT 1 FROM #SoHD s WHERE s.MaHV = c.MaHV) ORDER BY c.MaHV;
INSERT #MaMau SELECT TOP (1) N'SAT_DUOI_GOLD', MaHV, MaTK, NULL, NULL, CONCAT(N'ChiTieu12T=', ChiTieu12T)
FROM #ChiTieuT WHERE ChiTieu12T < 5000000 ORDER BY ChiTieu12T DESC, MaTK;
INSERT #MaMau SELECT TOP (1) N'SAT_TREN_GOLD', MaHV, MaTK, NULL, NULL, CONCAT(N'ChiTieu12T=', ChiTieu12T)
FROM #ChiTieuT WHERE ChiTieu12T >= 5000000 ORDER BY ChiTieu12T, MaTK;
INSERT #MaMau SELECT TOP (1) N'SAT_DUOI_PLATINUM', MaHV, MaTK, NULL, NULL, CONCAT(N'ChiTieu12T=', ChiTieu12T)
FROM #ChiTieuT WHERE ChiTieu12T < 15000000 ORDER BY ChiTieu12T DESC, MaTK;
INSERT #MaMau SELECT TOP (1) N'CHI_TIEU_CAO_NHAT', MaHV, MaTK, NULL, NULL, CONCAT(N'ChiTieu12T=', ChiTieu12T)
FROM #ChiTieuT ORDER BY ChiTieu12T DESC, MaTK;
INSERT #MaMau SELECT TOP (1) N'XUONG_HANG_GAN_NHAT', tk.MaHV, l.MaTK, NULL, NULL,
       CONCAT(N'MaLSH=', l.MaLSH, N'; NgayDoiHangUTC=', CONVERT(CHAR(19), l.NgayDoiHang, 126))
FROM dbo.LICH_SU_THAY_DOI_HANG l JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = l.MaTK
JOIN dbo.HANG_HOI_VIEN c ON c.MaHang = l.MaHangCu JOIN dbo.HANG_HOI_VIEN m ON m.MaHang = l.MaHangMoi
WHERE m.ChiTieuTu < c.ChiTieuTu ORDER BY l.NgayDoiHang DESC, l.MaLSH;
INSERT #MaMau SELECT TOP (1) N'LEN_HANG_GAN_NHAT', tk.MaHV, l.MaTK, NULL, NULL,
       CONCAT(N'MaLSH=', l.MaLSH, N'; NgayDoiHangUTC=', CONVERT(CHAR(19), l.NgayDoiHang, 126))
FROM dbo.LICH_SU_THAY_DOI_HANG l JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = l.MaTK
JOIN dbo.HANG_HOI_VIEN c ON c.MaHang = l.MaHangCu JOIN dbo.HANG_HOI_VIEN m ON m.MaHang = l.MaHangMoi
WHERE m.ChiTieuTu > c.ChiTieuTu ORDER BY l.NgayDoiHang DESC, l.MaLSH;
INSERT #MaMau SELECT TOP (1) N'VOUCHER_CON_HAN_CHUA_DUNG', tk.MaHV, dv.MaTK, NULL, dv.MaDoi, CONCAT(N'HanSuDung=', dv.HanSuDung)
FROM dbo.DOI_VOUCHER dv JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
JOIN task9_quyen.Doi d ON d.MaDoi = dv.MaDoi
WHERE dv.HanSuDung >= @DenNgay AND NOT EXISTS (SELECT 1 FROM dbo.HOA_DON h WHERE h.MaDoi = dv.MaDoi)
ORDER BY dv.HanSuDung DESC, d.KhoaNguon;
INSERT #MaMau SELECT TOP (1) N'VOUCHER_HET_HAN_CHUA_DUNG', tk.MaHV, dv.MaTK, NULL, dv.MaDoi, CONCAT(N'HanSuDung=', dv.HanSuDung)
FROM dbo.DOI_VOUCHER dv JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
JOIN task9_quyen.Doi d ON d.MaDoi = dv.MaDoi
WHERE dv.HanSuDung < @DenNgay AND NOT EXISTS (SELECT 1 FROM dbo.HOA_DON h WHERE h.MaDoi = dv.MaDoi)
ORDER BY dv.NgayDoi, d.KhoaNguon;
INSERT #MaMau SELECT TOP (1) N'VOUCHER_DA_DUNG', h.MaHV, dv.MaTK, h.MaHD, dv.MaDoi, CONCAT(N'GiamGia=', h.GiamGia)
FROM dbo.HOA_DON h JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi JOIN task9_quyen.KeHoach k ON k.MaHD = h.MaHD
WHERE h.GiamGia < h.TongTien ORDER BY k.K;
INSERT #MaMau SELECT TOP (1) N'VOUCHER_LON_HON_TIEN_HANG', h.MaHV, dv.MaTK, h.MaHD, dv.MaDoi,
       CONCAT(N'TongTien=', h.TongTien, N'; GiaTriGiam=', dv.GiaTriGiam, N'; ThanhTien=', h.ThanhTien)
FROM dbo.HOA_DON h JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi JOIN task9_quyen.KeHoach k ON k.MaHD = h.MaHD
WHERE dv.GiaTriGiam > h.TongTien ORDER BY k.K;
INSERT #MaMau SELECT TOP (1) N'HOA_DON_VANG_LAI', NULL, NULL, h.MaHD, NULL, CONCAT(N'MaCN=', h.MaCN)
FROM dbo.HOA_DON h JOIN task9_quyen.KeHoach k ON k.MaHD = h.MaHD WHERE h.MaHV IS NULL ORDER BY k.K DESC;
SELECT Loai, MaHV, MaTK, MaHD, MaDoi, GhiChu FROM #MaMau ORDER BY Loai;

-- Nhân viên lập và một sản phẩm còn tồn tại mỗi chi nhánh để gọi thử thủ tục thanh toán/bán lẻ.
SELECT c.MaCN, lt.MaNV AS MaNV_LeTan, bh.MaNV AS MaNV_BanHang,
       (SELECT TOP (1) t.MaSP FROM dbo.TON_KHO t WHERE t.MaCN = c.MaCN ORDER BY t.SoLuongTon DESC, t.MaSP) AS MaSP_ConTon
FROM task9_quyen.ChiNhanh c
JOIN task9_quyen.NhanVien lt ON lt.MaCN = c.MaCN AND lt.VaiTro = 'LeTan'
JOIN task9_quyen.NhanVien bh ON bh.MaCN = c.MaCN AND bh.VaiTro = 'BanHang'
ORDER BY c.MaCN;
GO
