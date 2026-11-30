-- Task 7 / Quyên. Chức năng bổ sung phân hệ Hóa đơn, Kho và Loyalty (SCRUM-82).
--   CN11  dbo.sp_TraCuuTonKho              Nhân viên bán hàng tra cứu tồn kho chi nhánh mình
--   CN12  dbo.sp_TraCuuLoyaltyHoiVien      Hội viên xem điểm, hạng, chi tiêu, lịch sử
--   CN13  dbo.sp_DanhSachUuDaiDoiDuoc      Danh sách ưu đãi đang mở đổi
--         dbo.sp_DoiDiemLayVoucher         Đổi điểm lấy voucher
--   CN15  dbo.sp_BaoCaoTonKho              Quản lý xem tồn kho chi nhánh mình
--   CN17  dbo.sp_LapPhieuKho               Nhập kho / điều chỉnh tồn kho
--         dbo.sp_TraCuuPhieuKho            Tra cứu phiếu kho đã lập
-- CN02, CN03 (bán/gia hạn gói, vé Spa) đã có ở sp-thanh-toan-goi-hoa-don.sql;
-- bán lẻ CN11 đã có ở sp-thanh-toan-ban-le-hoa-don.sql; xét hạng CN21 ở sp-xet-hang-loyalty.sql.
--
-- Cài sau Final.sql. Không phụ thuộc thủ tục của thành viên khác.
-- Thời điểm lưu theo UTC; ngày nghiệp vụ theo giờ Việt Nam (UTC+7).
-- Mã lỗi: 595xx đổi voucher, 596xx kho, 597xx tra cứu Loyalty, 598xx báo cáo tồn.
-- Danh tính người gọi (@MaNV, @MaHV) do điểm gọi tin cậy truyền vào: API lấy từ phiên đăng nhập,
-- hoặc các thủ tục bọc hd_api trong task7-quyen-hoa-don.sql lấy từ database user.

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================
-- 0. Dùng chung
-- ============================================================

-- Kiểu bảng dòng phiếu kho. Khác DS_SAN_PHAM_BAN vì phiếu điều chỉnh cho phép số âm.
-- Không đặt khóa chính để thủ tục tự phát hiện sản phẩm lặp và báo lỗi rõ.
IF TYPE_ID(N'dbo.DS_DONG_PHIEU_KHO') IS NULL
    CREATE TYPE dbo.DS_DONG_PHIEU_KHO AS TABLE
    (
        MaSP    INT NULL,
        SoLuong INT NULL
    );
GO

-- Nhân sự và chi nhánh công tác vào một ngày (UTC+7).
-- Trả 0 dòng nếu chưa vào làm hoặc không có kỳ công tác phủ ngày đó.
-- Trigger chống chồng kỳ của Mỹ bảo đảm tối đa một kỳ công tác phủ một ngày.
CREATE OR ALTER FUNCTION dbo.fn_CongTacNhanSu
(
    @MaNV   INT,
    @NgayVN DATE
)
RETURNS TABLE
AS
RETURN
    SELECT ns.MaNV, cv.TenCV, ct.MaCN
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ct
      ON ct.MaNV = ns.MaNV
     AND ct.NgayBatDau <= @NgayVN
     AND (ct.NgayKetThuc IS NULL OR ct.NgayKetThuc >= @NgayVN)
    WHERE ns.MaNV = @MaNV
      AND ns.NgayVaoLam <= @NgayVN;
GO

-- ============================================================
-- 1. CN11 — Tra cứu tồn kho (BR-CN11-04, BR-CN11-05, BR-INV01, BR-INV02)
-- ============================================================
-- Nhân viên bán hàng chỉ tra cứu tồn kho chi nhánh mình đang công tác.
-- Trả mọi sản phẩm (lọc theo danh mục/từ khóa); sản phẩm chưa có dòng TON_KHO hiện tồn 0.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuTonKho
    @MaNV        INT,
    @MaCN        INT,
    @MaDM        INT           = NULL,     -- NULL: mọi danh mục
    @TuKhoa      NVARCHAR(100) = NULL,     -- một phần tên sản phẩm
    @ThoiDiemUTC DATETIME2(0)  = NULL      -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử
AS
BEGIN
    SET NOCOUNT ON;

    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));
    SET @TuKhoa = NULLIF(LTRIM(RTRIM(@TuKhoa)), N'');

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
        THROW 59601, N'Chi nhánh không tồn tại.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.fn_CongTacNhanSu(@MaNV, @NgayVN)
                   WHERE TenCV = N'NhanVienBanHang' AND MaCN = @MaCN)
        THROW 59602, N'Chỉ nhân viên bán hàng đang công tác tại chi nhánh mới tra cứu được tồn kho của chi nhánh đó (BR-CN11-04).', 1;

    IF @MaDM IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC_SP WHERE MaDM = @MaDM)
        THROW 59603, N'Danh mục sản phẩm không tồn tại.', 1;

    SELECT sp.MaSP, sp.TenSP, dm.MaDM, dm.TenDM, sp.GiaBan,
           ISNULL(tk.SoLuongTon, 0) AS SoLuongTon
    FROM dbo.SAN_PHAM sp
    JOIN dbo.DANH_MUC_SP dm ON dm.MaDM = sp.MaDM
    LEFT JOIN dbo.TON_KHO tk ON tk.MaCN = @MaCN AND tk.MaSP = sp.MaSP
    WHERE (@MaDM IS NULL OR sp.MaDM = @MaDM)
      -- So khớp không phân biệt hoa/thường và dấu, không phụ thuộc collation của máy chủ.
      AND (@TuKhoa IS NULL
           OR sp.TenSP COLLATE Latin1_General_100_CI_AI LIKE (N'%' + @TuKhoa + N'%') COLLATE Latin1_General_100_CI_AI)
    ORDER BY dm.TenDM, sp.TenSP, sp.MaSP
    OPTION (RECOMPILE);
END;
GO

-- ============================================================
-- 2. CN17 — Lập phiếu nhập kho / điều chỉnh tồn kho
--    (BR-INV02–05, BR-CN17-01, BR-CN17-02, RB-DOM-09–11, RB-ATT-09, RB-TUP-08, RB-REL-13)
-- ============================================================
-- Nhap: mọi số lượng > 0, cộng vào tồn; tạo dòng TON_KHO nếu chi nhánh chưa có sản phẩm.
-- DieuChinh: số lượng khác 0 (dương tăng, âm giảm), bắt buộc lý do; tồn sau không âm.
-- Phiếu, dòng phiếu và cập nhật tồn trong một transaction. Trả bảng dòng phiếu với tồn trước/sau.
CREATE OR ALTER PROCEDURE dbo.sp_LapPhieuKho
    @MaCN       INT,
    @MaNV       INT,                         -- nhân viên bán hàng lập phiếu
    @LoaiPhieu  NVARCHAR(20),                -- Nhap / DieuChinh
    @DanhSach   dbo.DS_DONG_PHIEU_KHO READONLY,
    @LyDo       NVARCHAR(255) = NULL,        -- bắt buộc với DieuChinh
    @NgayLapUTC DATETIME2(0)  = NULL,        -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/nạp lại
    @MaPhieu    INT           = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaPhieu = NULL;

    IF @NgayLapUTC IS NULL SET @NgayLapUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayLapUTC));
    SET @LyDo = NULLIF(LTRIM(RTRIM(@LyDo)), N'');

    -- ===== A. Kiểm tra đầu vào không cần đọc bảng =====
    IF @LoaiPhieu IS NULL OR @LoaiPhieu NOT IN (N'Nhap', N'DieuChinh')
        THROW 59611, N'Loại phiếu phải là Nhap hoặc DieuChinh (RB-DOM-11).', 1;

    IF @LoaiPhieu = N'DieuChinh' AND @LyDo IS NULL
        THROW 59612, N'Phiếu điều chỉnh bắt buộc ghi lý do (RB-ATT-09).', 1;

    IF NOT EXISTS (SELECT 1 FROM @DanhSach)
        THROW 59613, N'Phiếu kho phải có ít nhất một dòng sản phẩm (BR-INV05).', 1;

    IF EXISTS (SELECT 1 FROM @DanhSach WHERE MaSP IS NULL OR SoLuong IS NULL)
        THROW 59614, N'Mỗi dòng phiếu phải có mã sản phẩm và số lượng.', 1;

    IF @LoaiPhieu = N'Nhap' AND EXISTS (SELECT 1 FROM @DanhSach WHERE SoLuong <= 0)
        THROW 59615, N'Số lượng nhập kho phải lớn hơn 0 (RB-DOM-10).', 1;

    IF @LoaiPhieu = N'DieuChinh' AND EXISTS (SELECT 1 FROM @DanhSach WHERE SoLuong = 0)
        THROW 59616, N'Số lượng điều chỉnh phải khác 0 (RB-DOM-10).', 1;

    -- Không gom dòng lặp: gom +5 và -5 thành 0 sẽ che lỗi nhập liệu.
    IF EXISTS (SELECT MaSP FROM @DanhSach GROUP BY MaSP HAVING COUNT(*) > 1)
        THROW 59617, N'Mỗi sản phẩm chỉ xuất hiện một dòng trong một phiếu (BR-INV05, RB-TUP-08).', 1;

    DECLARE @Dong TABLE
    (
        MaSP     INT NOT NULL PRIMARY KEY,
        SoLuong  INT NOT NULL,
        TonTruoc INT NULL,       -- NULL: chi nhánh chưa có dòng tồn của sản phẩm
        TonSau   INT NULL
    );
    INSERT @Dong (MaSP, SoLuong)
    SELECT MaSP, SoLuong FROM @DanhSach;

    DECLARE @Msg NVARCHAR(2048), @SoDong INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- ===== B. Chi nhánh, sản phẩm, người lập =====
        IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
            THROW 59618, N'Chi nhánh không tồn tại.', 1;

        IF EXISTS (SELECT 1 FROM @Dong d WHERE NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM sp WHERE sp.MaSP = d.MaSP))
            THROW 59619, N'Có sản phẩm không tồn tại.', 1;

        IF @MaNV IS NULL OR NOT EXISTS (
            SELECT 1
            FROM dbo.NHAN_SU ns
            JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
            WHERE ns.MaNV = @MaNV AND cv.TenCV = N'NhanVienBanHang' AND ns.NgayVaoLam <= @NgayVN)
            THROW 59620, N'Người lập phiếu phải là nhân viên bán hàng đã vào làm (BR-INV04).', 1;

        -- HOLDLOCK giữ kỳ công tác không bị sửa cho tới khi phiếu ghi xong.
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.LICH_SU_DIEU_CHUYEN WITH (HOLDLOCK)
            WHERE MaNV = @MaNV
              AND MaCN = @MaCN
              AND NgayBatDau <= @NgayVN
              AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayVN))
            THROW 59621, N'Nhân viên không công tác tại chi nhánh của phiếu vào ngày lập (RB-REL-13).', 1;

        -- ===== C. Khóa tồn kho các sản phẩm của phiếu =====
        -- UPDLOCK + HOLDLOCK khóa cả dòng đang có lẫn khoảng khóa của dòng chưa có,
        -- để giao dịch bán lẻ hay phiếu khác không đổi tồn hoặc chèn trùng giữa chừng.
        UPDATE d
        SET TonTruoc = tk.SoLuongTon
        FROM @Dong d
        LEFT JOIN dbo.TON_KHO tk WITH (UPDLOCK, HOLDLOCK)
               ON tk.MaCN = @MaCN AND tk.MaSP = d.MaSP;

        UPDATE @Dong SET TonSau = ISNULL(TonTruoc, 0) + SoLuong;

        IF EXISTS (SELECT 1 FROM @Dong WHERE TonSau < 0)
        BEGIN
            SELECT @Msg = N'Điều chỉnh làm tồn kho âm (RB-DOM-09): '
                + STRING_AGG(CONCAT(N'MaSP ', MaSP, N' còn ', ISNULL(TonTruoc, 0), N', giảm ', -SoLuong), N'; ')
            FROM @Dong
            WHERE TonSau < 0;
            THROW 59622, @Msg, 1;
        END;

        -- ===== D. Ghi phiếu và dòng phiếu =====
        INSERT dbo.PHIEU_KHO (MaCN, MaNV, LoaiPhieu, NgayLap, LyDo)
        VALUES (@MaCN, @MaNV, @LoaiPhieu, @NgayLapUTC, @LyDo);

        SET @MaPhieu = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.CHI_TIET_PHIEU_KHO (MaPhieu, MaSP, SoLuong)
        SELECT @MaPhieu, MaSP, SoLuong
        FROM @Dong
        ORDER BY MaSP;

        -- ===== E. Cập nhật tồn đúng một lần mỗi sản phẩm (BR-INV03) =====
        UPDATE tk
        SET SoLuongTon = d.TonSau
        FROM dbo.TON_KHO tk
        JOIN @Dong d ON d.MaSP = tk.MaSP
        WHERE tk.MaCN = @MaCN AND d.TonTruoc IS NOT NULL;

        SET @SoDong = @@ROWCOUNT;

        INSERT dbo.TON_KHO (MaCN, MaSP, SoLuongTon)
        SELECT @MaCN, MaSP, TonSau
        FROM @Dong
        WHERE TonTruoc IS NULL;

        SET @SoDong += @@ROWCOUNT;

        IF @SoDong <> (SELECT COUNT(*) FROM @Dong)
            THROW 59623, N'Số dòng tồn kho được cập nhật không khớp số dòng phiếu.', 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SET @MaPhieu = NULL;
        THROW;
    END CATCH;

    SELECT @MaPhieu AS MaPhieu, d.MaSP, sp.TenSP, d.SoLuong,
           ISNULL(d.TonTruoc, 0) AS TonTruoc, d.TonSau
    FROM @Dong d
    JOIN dbo.SAN_PHAM sp ON sp.MaSP = d.MaSP
    ORDER BY d.MaSP;
END;
GO

-- ============================================================
-- 2b. CN17 — Tra cứu phiếu kho đã lập
-- ============================================================
-- Chỉ nhân viên bán hàng đang công tác tại chi nhánh xem phiếu kho của chi nhánh đó (cùng người lập phiếu ở CN17).
-- Quản lý/giám đốc theo dõi kho qua báo cáo tồn CN15.
-- Lọc theo khoảng ngày lập (giờ Việt Nam, mặc định 30 ngày gần nhất, tối đa 366 ngày), loại phiếu, mã phiếu.
-- Bảng 1: đầu phiếu (tối đa 200 phiếu mới nhất). Bảng 2: dòng phiếu của các phiếu ở bảng 1.
-- Tồn trước/sau không lưu trong CHI_TIET_PHIEU_KHO nên chỉ có ở kết quả sp_LapPhieuKho lúc ghi.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuPhieuKho
    @MaNV        INT,
    @MaCN        INT,
    @TuNgay      DATE         = NULL,   -- ngày lập theo giờ Việt Nam
    @DenNgay     DATE         = NULL,
    @LoaiPhieu   NVARCHAR(20) = NULL,   -- NULL: cả Nhap và DieuChinh
    @MaPhieu     INT          = NULL,
    @ThoiDiemUTC DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));
    IF @DenNgay IS NULL SET @DenNgay = @NgayVN;
    IF @TuNgay  IS NULL SET @TuNgay  = DATEADD(DAY, -29, @DenNgay);

    IF @TuNgay > @DenNgay OR DATEDIFF(DAY, @TuNgay, @DenNgay) > 365
        THROW 59631, N'Khoảng ngày tra cứu phiếu kho không hợp lệ (từ ngày không sau đến ngày, tối đa 366 ngày).', 1;

    IF @LoaiPhieu IS NOT NULL AND @LoaiPhieu NOT IN (N'Nhap', N'DieuChinh')
        THROW 59632, N'Loại phiếu phải là Nhap hoặc DieuChinh.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
        THROW 59634, N'Chi nhánh không tồn tại.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.fn_CongTacNhanSu(@MaNV, @NgayVN)
                   WHERE TenCV = N'NhanVienBanHang' AND MaCN = @MaCN)
        THROW 59633, N'Chỉ nhân viên bán hàng đang công tác tại chi nhánh mới xem được phiếu kho của chi nhánh đó.', 1;

    -- NgayLap lưu UTC; đổi biên ngày Việt Nam sang UTC để so sánh thẳng trên cột NgayLap, không bọc hàm.
    DECLARE @TuUTC  DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay)),
            @DenUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), DATEADD(DAY, 1, @DenNgay)));

    CREATE TABLE #Phieu (MaPhieu INT NOT NULL PRIMARY KEY);
    INSERT #Phieu (MaPhieu)
    SELECT TOP (200) pk.MaPhieu
    FROM dbo.PHIEU_KHO pk
    WHERE pk.MaCN = @MaCN
      AND pk.NgayLap >= @TuUTC AND pk.NgayLap < @DenUTC
      AND (@LoaiPhieu IS NULL OR pk.LoaiPhieu = @LoaiPhieu)
      AND (@MaPhieu IS NULL OR pk.MaPhieu = @MaPhieu)
    ORDER BY pk.MaPhieu DESC
    OPTION (RECOMPILE);

    SELECT pk.MaPhieu, pk.LoaiPhieu, pk.NgayLap AS NgayLapUTC,
           DATEADD(HOUR, 7, pk.NgayLap) AS NgayLapVN,
           pk.MaNV, ns.HoTen AS NguoiLap, pk.LyDo,
           COUNT(ct.MaSP) AS SoDong,
           ISNULL(SUM(CASE WHEN ct.SoLuong > 0 THEN ct.SoLuong END), 0)  AS TongTang,
           ISNULL(SUM(CASE WHEN ct.SoLuong < 0 THEN -ct.SoLuong END), 0) AS TongGiam
    FROM #Phieu p
    JOIN dbo.PHIEU_KHO pk ON pk.MaPhieu = p.MaPhieu
    JOIN dbo.NHAN_SU ns ON ns.MaNV = pk.MaNV
    LEFT JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
    GROUP BY pk.MaPhieu, pk.LoaiPhieu, pk.NgayLap, pk.MaNV, ns.HoTen, pk.LyDo
    ORDER BY pk.MaPhieu DESC;

    SELECT ct.MaPhieu, ct.MaSP, sp.TenSP, ct.SoLuong
    FROM #Phieu p
    JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = p.MaPhieu
    JOIN dbo.SAN_PHAM sp ON sp.MaSP = ct.MaSP
    ORDER BY ct.MaPhieu DESC, sp.TenSP;
END;
GO

-- ============================================================
-- 3. CN15 — Báo cáo tồn kho chi nhánh (BR-CN15-01, BR-CN15-02)
-- ============================================================
-- Quản lý chỉ xem chi nhánh mình đang công tác. Giám đốc xem chi nhánh bất kỳ
-- (giả định theo BR-REP02, cần nhóm xác nhận vì đặc tả CN15 chỉ nêu quản lý).
-- Bảng 1: từng sản phẩm. Bảng 2: tổng theo danh mục.
-- @NguongSapHet: đánh dấu sản phẩm có tồn <= ngưỡng để lên kế hoạch nhập; NULL = không đánh dấu.
CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoTonKho
    @MaNV         INT,
    @MaCN         INT,
    @MaDM         INT          = NULL,
    @NguongSapHet INT          = NULL,
    @ThoiDiemUTC  DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));

    IF @NguongSapHet IS NOT NULL AND @NguongSapHet < 0
        THROW 59801, N'Ngưỡng sắp hết phải không âm.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
        THROW 59802, N'Chi nhánh không tồn tại.', 1;

    DECLARE @TenCV NVARCHAR(50);
    SELECT @TenCV = cv.TenCV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    WHERE ns.MaNV = @MaNV AND ns.NgayVaoLam <= @NgayVN;

    IF @TenCV IS NULL OR @TenCV NOT IN (N'QuanLy', N'GiamDoc')
        THROW 59803, N'Chỉ quản lý chi nhánh hoặc giám đốc được xem báo cáo tồn kho.', 1;

    IF @TenCV = N'QuanLy' AND NOT EXISTS (
        SELECT 1 FROM dbo.fn_CongTacNhanSu(@MaNV, @NgayVN) WHERE MaCN = @MaCN)
        THROW 59804, N'Quản lý chỉ xem tồn kho của chi nhánh mình đang công tác (BR-CN15-01).', 1;

    IF @MaDM IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC_SP WHERE MaDM = @MaDM)
        THROW 59805, N'Danh mục sản phẩm không tồn tại.', 1;

    SELECT cn.MaCN, cn.TenCN, dm.MaDM, dm.TenDM, sp.MaSP, sp.TenSP, sp.GiaBan,
           ISNULL(tk.SoLuongTon, 0) AS SoLuongTon,
           ISNULL(tk.SoLuongTon, 0) * sp.GiaBan AS GiaTriTonTheoGiaBan,
           CASE WHEN @NguongSapHet IS NOT NULL AND ISNULL(tk.SoLuongTon, 0) <= @NguongSapHet
                THEN 1 ELSE 0 END AS SapHet
    FROM dbo.SAN_PHAM sp
    JOIN dbo.DANH_MUC_SP dm ON dm.MaDM = sp.MaDM
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = @MaCN
    LEFT JOIN dbo.TON_KHO tk ON tk.MaCN = @MaCN AND tk.MaSP = sp.MaSP
    WHERE @MaDM IS NULL OR sp.MaDM = @MaDM
    ORDER BY dm.TenDM, sp.TenSP, sp.MaSP
    OPTION (RECOMPILE);

    SELECT dm.MaDM, dm.TenDM,
           COUNT(sp.MaSP)                                    AS SoSanPham,
           ISNULL(SUM(ISNULL(tk.SoLuongTon, 0)), 0)          AS TongSoLuongTon,
           ISNULL(SUM(ISNULL(tk.SoLuongTon, 0) * sp.GiaBan), 0) AS TongGiaTriTheoGiaBan,
           SUM(CASE WHEN sp.MaSP IS NOT NULL AND ISNULL(tk.SoLuongTon, 0) = 0 THEN 1 ELSE 0 END) AS SoSanPhamHetHang
    FROM dbo.DANH_MUC_SP dm
    LEFT JOIN dbo.SAN_PHAM sp ON sp.MaDM = dm.MaDM
    LEFT JOIN dbo.TON_KHO tk ON tk.MaCN = @MaCN AND tk.MaSP = sp.MaSP
    WHERE @MaDM IS NULL OR dm.MaDM = @MaDM
    GROUP BY dm.MaDM, dm.TenDM
    ORDER BY dm.TenDM
    OPTION (RECOMPILE);
END;
GO

-- ============================================================
-- 4. CN12 — Hội viên tra cứu điểm, hạng, chi tiêu và lịch sử
--    (BR-CN12-01–05, BR-LOY04)
-- ============================================================
-- Chỉ đọc. Hạng là hạng đã chốt ở lần xét gần nhất (job 00:00);
-- chi tiêu 12 tháng tính trực tiếp từ CHI_TIEU_THANG_HOI_VIEN theo cùng cửa sổ của job
-- (tháng hiện tại theo UTC+7 và 11 tháng trước), nên có thể đã gồm hóa đơn sau lần xét.
-- Bảng 1: tổng quan. Bảng 2: chi tiêu từng tháng trong cửa sổ. Bảng 3: lịch sử điểm.
-- Bảng 4: hóa đơn. Bảng 5: lịch sử đổi hạng. Bảng 3–5 lấy @SoDongToiDa dòng mới nhất.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuLoyaltyHoiVien
    @MaHV        INT,
    @SoDongToiDa INT          = 50,
    @ThoiDiemUTC DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    IF @SoDongToiDa IS NULL OR @SoDongToiDa NOT BETWEEN 1 AND 500
        THROW 59703, N'Số dòng lịch sử phải từ 1 đến 500.', 1;

    DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));
    DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
    DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
    -- Đổi (Nam, Thang) thành số tháng liên tục để so khoảng mà không gọi hàm trên cột.
    DECLARE @KyDau  INT = YEAR(@ThangDau) * 12 + MONTH(@ThangDau);
    DECLARE @KyCuoi INT = YEAR(@ThangCuoi) * 12 + MONTH(@ThangCuoi);

    IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
        THROW 59701, N'Hội viên không tồn tại.', 1;

    DECLARE @MaTK INT, @MaHang INT, @Diem INT;
    SELECT @MaTK = MaTK, @MaHang = MaHang, @Diem = DiemHienTai
    FROM dbo.TAI_KHOAN_LOYALTY
    WHERE MaHV = @MaHV;

    IF @MaTK IS NULL
        THROW 59702, N'Hội viên chưa có tài khoản Loyalty (BR-LOY01).', 1;

    DECLARE @ChiTieu12T DECIMAL(18,0) =
        ISNULL((SELECT SUM(TongChiTieu)
                FROM dbo.CHI_TIEU_THANG_HOI_VIEN
                WHERE MaHV = @MaHV
                  AND Nam * 12 + Thang BETWEEN @KyDau AND @KyCuoi), 0);

    -- Bảng 1: tổng quan
    SELECT hv.MaHV, hv.HoTen, @MaTK AS MaTK, @Diem AS DiemHienTai,
           h.MaHang, h.TenHang, h.ChiTieuTu AS NguongHangHienTai,
           @ChiTieu12T AS ChiTieu12Thang, @ThangDau AS TuThang, @ThangCuoi AS DenThang,
           hk.TenHang AS HangKeTiep, hk.ChiTieuTu AS NguongHangKeTiep,
           CASE WHEN hk.MaHang IS NULL THEN NULL
                WHEN hk.ChiTieuTu > @ChiTieu12T THEN hk.ChiTieuTu - @ChiTieu12T
                ELSE 0 END AS ChiTieuConThieu
    FROM dbo.HOI_VIEN hv
    JOIN dbo.HANG_HOI_VIEN h ON h.MaHang = @MaHang
    OUTER APPLY (SELECT TOP (1) x.MaHang, x.TenHang, x.ChiTieuTu
                 FROM dbo.HANG_HOI_VIEN x
                 WHERE x.ChiTieuTu > h.ChiTieuTu
                 ORDER BY x.ChiTieuTu) hk
    WHERE hv.MaHV = @MaHV;

    -- Bảng 2: chi tiêu từng tháng trong cửa sổ (chỉ tháng có phát sinh, BR-LOY10)
    SELECT Nam, Thang, TongChiTieu
    FROM dbo.CHI_TIEU_THANG_HOI_VIEN
    WHERE MaHV = @MaHV
      AND Nam * 12 + Thang BETWEEN @KyDau AND @KyCuoi
    ORDER BY Nam DESC, Thang DESC;

    -- Bảng 3: lịch sử điểm; DiemBienDong âm với dòng trừ điểm
    SELECT TOP (@SoDongToiDa)
           l.MaLSTD, DATEADD(HOUR, 7, l.ThoiGian) AS ThoiGianVN, l.LoaiBienDong,
           IIF(l.LoaiBienDong = N'TruDiem', -l.SoDiem, l.SoDiem) AS DiemBienDong,
           l.MaHD, l.MaDoi, u.TenUuDai
    FROM dbo.LICH_SU_TICH_DIEM l
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = l.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE l.MaTK = @MaTK
    ORDER BY l.ThoiGian DESC, l.MaLSTD DESC;

    -- Bảng 4: hóa đơn của chính hội viên (BR-CN12-04)
    SELECT TOP (@SoDongToiDa)
           h.MaHD, DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN, cn.TenCN, h.KenhBan,
           h.TongTien, h.GiamGia, h.ThanhTien
    FROM dbo.HOA_DON h
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    WHERE h.MaHV = @MaHV
    ORDER BY h.NgayLap DESC, h.MaHD DESC;

    -- Bảng 5: lịch sử đổi hạng (BR-CN12-05)
    SELECT TOP (@SoDongToiDa)
           ls.MaLSH, DATEADD(HOUR, 7, ls.NgayDoiHang) AS NgayDoiHangVN,
           hc.TenHang AS HangCu, hm.TenHang AS HangMoi,
           IIF(hm.ChiTieuTu > hc.ChiTieuTu, N'LenHang', N'XuongHang') AS ChieuThayDoi
    FROM dbo.LICH_SU_THAY_DOI_HANG ls
    JOIN dbo.HANG_HOI_VIEN hc ON hc.MaHang = ls.MaHangCu
    JOIN dbo.HANG_HOI_VIEN hm ON hm.MaHang = ls.MaHangMoi
    WHERE ls.MaTK = @MaTK
    ORDER BY ls.NgayDoiHang DESC, ls.MaLSH DESC;
END;
GO

-- ============================================================
-- 5. CN13 — Danh sách ưu đãi đang mở đổi
-- ============================================================
-- Chỉ ưu đãi TrangThai = KhaDung. DuDiem = 1 khi điểm hiện tại đủ đổi.
CREATE OR ALTER PROCEDURE dbo.sp_DanhSachUuDaiDoiDuoc
    @MaHV INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
        THROW 59501, N'Hội viên không tồn tại.', 1;

    DECLARE @Diem INT;
    SELECT @Diem = DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @MaHV;
    IF @Diem IS NULL
        THROW 59502, N'Hội viên chưa có tài khoản Loyalty (BR-LOY01).', 1;

    SELECT u.MaUuDai, u.TenUuDai, u.DiemCanDoi, u.GiaTriGiam, u.SoNgayHieuLuc,
           @Diem AS DiemHienTai,
           IIF(@Diem >= u.DiemCanDoi, 1, 0) AS DuDiem
    FROM dbo.UU_DAI_VOUCHER u
    WHERE u.TrangThai = N'KhaDung'
    ORDER BY IIF(@Diem >= u.DiemCanDoi, 0, 1), u.DiemCanDoi, u.MaUuDai;
END;
GO

-- ============================================================
-- 6. CN13 — Đổi điểm lấy voucher (BR-LOY06–08, BR-CN13-01–03, RB-REL-07, RB-ATT-15, RB-TUP-12)
-- ============================================================
-- Trong một transaction: khóa tài khoản, kiểm tra ưu đãi và điểm, tạo lượt đổi với
-- giá trị giảm và hạn dùng chốt tại lúc đổi, ghi một dòng TruDiem, trừ điểm.
-- HanSuDung = ngày đổi (UTC+7) + SoNgayHieuLuc; dùng được đến hết ngày đó (BR-LOY09).
-- Trả một dòng thông tin voucher vừa đổi.
CREATE OR ALTER PROCEDURE dbo.sp_DoiDiemLayVoucher
    @MaHV       INT,
    @MaUuDai    INT,
    @NgayDoiUTC DATETIME2(0) = NULL,     -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/nạp lại
    @MaDoi      INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaDoi = NULL;

    IF @NgayDoiUTC IS NULL SET @NgayDoiUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayDoiUTC));

    IF @MaHV IS NULL OR @MaUuDai IS NULL
        THROW 59506, N'Phải có hội viên và ưu đãi cần đổi.', 1;

    DECLARE @MaTK INT, @Diem INT,
            @TenUuDai NVARCHAR(150), @DiemCanDoi INT, @GiaTriGiam DECIMAL(18,0),
            @SoNgay INT, @TrangThai NVARCHAR(20), @HanSuDung DATE, @Msg NVARCHAR(2048);

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
            THROW 59501, N'Hội viên không tồn tại.', 1;

        -- Khóa tài khoản trước để hai lượt đổi đồng thời không cùng tiêu một số điểm.
        -- Cùng thứ tự khóa với thanh toán: không giữ khóa DOI_VOUCHER khi chờ tài khoản.
        SELECT @MaTK = MaTK, @Diem = DiemHienTai
        FROM dbo.TAI_KHOAN_LOYALTY WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHV = @MaHV;

        IF @MaTK IS NULL
            THROW 59502, N'Hội viên chưa có tài khoản Loyalty (BR-LOY01).', 1;

        -- HOLDLOCK giữ điểm cần đổi, giá trị và số ngày hiệu lực không đổi tới khi chốt.
        SELECT @TenUuDai = TenUuDai, @DiemCanDoi = DiemCanDoi, @GiaTriGiam = GiaTriGiam,
               @SoNgay = SoNgayHieuLuc, @TrangThai = TrangThai
        FROM dbo.UU_DAI_VOUCHER WITH (HOLDLOCK)
        WHERE MaUuDai = @MaUuDai;

        IF @TenUuDai IS NULL
            THROW 59503, N'Ưu đãi không tồn tại.', 1;

        IF @TrangThai <> N'KhaDung'
            THROW 59504, N'Ưu đãi không còn mở đổi.', 1;

        IF @Diem < @DiemCanDoi
        BEGIN
            SET @Msg = CONCAT(N'Không đủ điểm để đổi (BR-CN13-01): cần ', @DiemCanDoi, N', hiện có ', @Diem, N'.');
            THROW 59505, @Msg, 1;
        END;

        SET @HanSuDung = DATEADD(DAY, @SoNgay, @NgayVN);

        INSERT dbo.DOI_VOUCHER (MaTK, MaUuDai, NgayDoi, HanSuDung, GiaTriGiam)
        VALUES (@MaTK, @MaUuDai, @NgayDoiUTC, @HanSuDung, @GiaTriGiam);

        SET @MaDoi = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.LICH_SU_TICH_DIEM (MaTK, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian)
        VALUES (@MaTK, N'TruDiem', @DiemCanDoi, NULL, @MaDoi, @NgayDoiUTC);

        UPDATE dbo.TAI_KHOAN_LOYALTY
        SET DiemHienTai = DiemHienTai - @DiemCanDoi
        WHERE MaTK = @MaTK;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SET @MaDoi = NULL;
        THROW;
    END CATCH;

    SELECT @MaDoi AS MaDoi, @MaUuDai AS MaUuDai, @TenUuDai AS TenUuDai,
           @GiaTriGiam AS GiaTriGiam, @HanSuDung AS HanSuDung,
           @DiemCanDoi AS DiemDaTru, @Diem - @DiemCanDoi AS DiemConLai;
END;
GO

-- ============================================================
-- Gọi thử (bỏ chú thích để chạy)
-- ============================================================
-- EXEC dbo.sp_TraCuuTonKho @MaNV = 55, @MaCN = 1, @MaDM = NULL, @TuKhoa = N'whey';
-- DECLARE @P dbo.DS_DONG_PHIEU_KHO, @MaPhieu INT;
-- INSERT @P VALUES (3, 20), (5, 10);
-- EXEC dbo.sp_LapPhieuKho @MaCN = 1, @MaNV = 55, @LoaiPhieu = N'Nhap', @DanhSach = @P, @MaPhieu = @MaPhieu OUTPUT;
-- EXEC dbo.sp_TraCuuPhieuKho @MaNV = 55, @MaCN = 1, @LoaiPhieu = NULL;
-- EXEC dbo.sp_BaoCaoTonKho @MaNV = 2, @MaCN = 1, @NguongSapHet = 5;
-- EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = 8;
-- EXEC dbo.sp_DanhSachUuDaiDoiDuoc @MaHV = 8;
-- DECLARE @MaDoi INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 8, @MaUuDai = 1, @MaDoi = @MaDoi OUTPUT;
