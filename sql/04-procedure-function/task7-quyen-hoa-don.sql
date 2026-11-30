/*
 Task 7 / Quyên. Quyền SQL cho phân hệ Hóa đơn, Kho và Loyalty (SCRUM-82).
 Cài sau: Final.sql, sp-tao-dang-ky-goi-hoi-vien.sql (Huy), sp-thanh-toan-*.sql,
          task7-tra-cuu-ban-goi.sql, task7-kho-loyalty.sql.

 Hai cách gọi được hỗ trợ:
 1. Mỗi người dùng một database user (mô hình như phần PT của Vỹ).
    - DBA ánh xạ SID database user vào dbo.DANH_TINH_SQL và thêm user vào đúng role.
    - User chỉ gọi các thủ tục bọc trong schema hd_api. Thủ tục bọc tự lấy MaHV/MaNV/MaCN
      từ USER_ID(), không nhận mã người gọi từ tham số.
 2. API Node.js dùng một login dịch vụ (web demo Task 8).
    - Login dịch vụ thuộc role flh_api, được EXECUTE đúng các thủ tục nghiệp vụ dbo.
    - API phải lấy MaNV/MaCN/MaHV từ phiên đăng nhập đã xác thực, không lấy từ form.

 Không role nào được đọc/ghi trực tiếp bảng. Thủ tục bọc gọi thủ tục dbo qua ownership chain
 (schema hd_api và mọi đối tượng đều thuộc dbo), không dùng EXECUTE AS hay SQL động.
 Không tạo login/user thật. Role và bảng ánh xạ cài lại được nhiều lần.
 Mã lỗi: 5992x.

 Ghép với phần Vỹ (task7-quyen-pt.sql) ở đợt 27–29/11: hai bảng ánh xạ PT_DANH_TINH_SQL và
 DANH_TINH_SQL có thể gộp thành một; role hội viên/quản lý hai bên cần thống nhất tên.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF SCHEMA_ID(N'hd_api') IS NULL EXEC(N'CREATE SCHEMA hd_api AUTHORIZATION dbo;');
IF (SELECT principal_id FROM sys.schemas WHERE name = N'hd_api') <> DATABASE_PRINCIPAL_ID(N'dbo')
    THROW 59929, N'Schema hd_api phải thuộc dbo để giữ ownership chain.', 1;

IF OBJECT_ID(N'dbo.DANH_TINH_SQL', N'U') IS NULL
    CREATE TABLE dbo.DANH_TINH_SQL
    (
        PrincipalSid VARBINARY(85) NOT NULL CONSTRAINT PK_DANH_TINH_SQL PRIMARY KEY,
        MaHV         INT           NULL,
        MaNV         INT           NULL,
        CONSTRAINT FK_DANH_TINH_SQL_HOI_VIEN FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV),
        CONSTRAINT FK_DANH_TINH_SQL_NHAN_SU  FOREIGN KEY (MaNV) REFERENCES dbo.NHAN_SU (MaNV),
        CONSTRAINT CK_DANH_TINH_SQL_MotDanhTinh
            CHECK ((MaHV IS NOT NULL AND MaNV IS NULL) OR (MaHV IS NULL AND MaNV IS NOT NULL))
    );

IF DATABASE_PRINCIPAL_ID(N'flh_le_tan')      IS NULL CREATE ROLE flh_le_tan      AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_nv_ban_hang') IS NULL CREATE ROLE flh_nv_ban_hang AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_quan_ly')     IS NULL CREATE ROLE flh_quan_ly     AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_giam_doc')    IS NULL CREATE ROLE flh_giam_doc    AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_hoi_vien')    IS NULL CREATE ROLE flh_hoi_vien    AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_api')         IS NULL CREATE ROLE flh_api         AUTHORIZATION dbo;
GO

-- ============================================================
-- 1. Danh tính người gọi
-- ============================================================
-- Hội viên: @MaHV. Nhân sự: @MaNV, @TenCV và @MaCN là chi nhánh đang công tác hôm nay (UTC+7);
-- @MaCN NULL nếu không có kỳ công tác phủ hôm nay. Thủ tục bọc tự kiểm tra vai trò cần.
CREATE OR ALTER PROCEDURE hd_api.sp_DanhTinh
    @MaHV  INT          OUTPUT,
    @MaNV  INT          OUTPUT,
    @TenCV NVARCHAR(50) OUTPUT,
    @MaCN  INT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @MaHV = NULL, @MaNV = NULL, @TenCV = NULL, @MaCN = NULL;
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));

    SELECT @MaHV = a.MaHV, @MaNV = a.MaNV
    FROM dbo.DANH_TINH_SQL a
    JOIN sys.database_principals p ON p.sid = a.PrincipalSid
    WHERE p.principal_id = USER_ID();

    IF @MaHV IS NULL AND @MaNV IS NULL
        THROW 59921, N'Database user chưa được ánh xạ tới hội viên hoặc nhân sự.', 1;

    IF @MaNV IS NOT NULL
    BEGIN
        SELECT @TenCV = cv.TenCV
        FROM dbo.NHAN_SU ns
        JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
        WHERE ns.MaNV = @MaNV;

        SELECT @MaCN = MaCN FROM dbo.fn_CongTacNhanSu(@MaNV, @NgayVN);
    END;
END;
GO

-- Kiểm tra người gọi là nhân sự thuộc một trong các chức vụ cho phép.
-- @CanCongTac = 1: phải đang công tác tại một chi nhánh hôm nay.
CREATE OR ALTER PROCEDURE hd_api.sp_YeuCauNhanSu
    @DanhSachCV NVARCHAR(200),          -- ví dụ N'LeTan,NhanVienBanHang'
    @CanCongTac BIT,
    @MaNV       INT          OUTPUT,
    @TenCV      NVARCHAR(50) OUTPUT,
    @MaCN       INT          OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_DanhTinh @MaHV = @MaHV OUTPUT, @MaNV = @MaNV OUTPUT, @TenCV = @TenCV OUTPUT, @MaCN = @MaCN OUTPUT;

    IF @MaNV IS NULL
       OR NOT EXISTS (SELECT 1 FROM STRING_SPLIT(@DanhSachCV, N',') WHERE LTRIM(RTRIM(value)) = @TenCV)
        THROW 59922, N'Người gọi không có chức vụ được phép dùng chức năng này.', 1;

    IF @CanCongTac = 1 AND @MaCN IS NULL
        THROW 59923, N'Người gọi không đang công tác tại chi nhánh nào hôm nay.', 1;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_YeuCauHoiVien
    @MaHV INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_DanhTinh @MaHV = @MaHV OUTPUT, @MaNV = @MaNV OUTPUT, @TenCV = @TenCV OUTPUT, @MaCN = @MaCN OUTPUT;
    IF @MaHV IS NULL
        THROW 59924, N'Chức năng này chỉ dành cho hội viên.', 1;
END;
GO

-- ============================================================
-- 2. Lễ tân: bán gói, vé Spa, gia hạn tại quầy (CN02)
-- ============================================================
CREATE OR ALTER PROCEDURE hd_api.sp_TimHoiVienBanGoi
    @TuKhoa NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'LeTan', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_TimHoiVienBanGoi @TuKhoa = @TuKhoa;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_DanhSachGoiBan
    @LoaiGoi NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Danh mục gói công khai cho lễ tân và hội viên; quyền gọi do GRANT quyết định.
    EXEC dbo.sp_DanhSachGoiBan @LoaiGoi = @LoaiGoi;
END;
GO

-- Voucher của hội viên đang thanh toán: lễ tân (gói) hoặc nhân viên bán hàng (bán lẻ).
CREATE OR ALTER PROCEDURE hd_api.sp_VoucherDungDuocHoiVien
    @MaHV INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'LeTan,NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_VoucherDungDuoc @MaHV = @MaHV;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_DangKyCoTheGiaHanHoiVien
    @MaHV INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'LeTan', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_DangKyCoTheGiaHan @MaHV = @MaHV;
END;
GO

-- Chi nhánh và người lập lấy từ danh tính; thủ tục dbo kiểm tra lại chức vụ/công tác (59003, 59004).
CREATE OR ALTER PROCEDURE hd_api.sp_LapHoaDonGoiTaiQuay
    @MaHV         INT,
    @PhuongThucTT NVARCHAR(20),
    @DanhSachGoi  dbo.DS_GOI_BAN READONLY,
    @MaDoi        INT = NULL,
    @MaDKGiaHan   INT = NULL,
    @MaHD         INT = NULL OUTPUT,
    @SoDangKyTao  INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'LeTan', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_LapHoaDonGoi
        @MaHV = @MaHV, @KenhBan = N'TaiQuay', @PhuongThucTT = @PhuongThucTT,
        @DanhSachGoi = @DanhSachGoi, @MaCN = @MaCN, @MaNV = @MaNV,
        @MaDoi = @MaDoi, @MaDKGiaHan = @MaDKGiaHan,
        @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDangKyTao OUTPUT;
END;
GO

-- ============================================================
-- 3. Hội viên: gia hạn online (CN03), Loyalty (CN12), đổi voucher (CN13)
-- ============================================================
CREATE OR ALTER PROCEDURE hd_api.sp_DangKyGiaHanCuaToi
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_DangKyCoTheGiaHan @MaHV = @MaHV;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_VoucherCuaToi
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_VoucherDungDuoc @MaHV = @MaHV;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_GiaHanGoiOnline
    @PhuongThucTT NVARCHAR(20),
    @DanhSachGoi  dbo.DS_GOI_BAN READONLY,
    @MaDKGiaHan   INT,
    @MaDoi        INT = NULL,
    @MaHD         INT = NULL OUTPUT,
    @SoDangKyTao  INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_LapHoaDonGoi
        @MaHV = @MaHV, @KenhBan = N'Online', @PhuongThucTT = @PhuongThucTT,
        @DanhSachGoi = @DanhSachGoi, @MaCN = NULL, @MaNV = NULL,
        @MaDoi = @MaDoi, @MaDKGiaHan = @MaDKGiaHan,
        @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDangKyTao OUTPUT;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_TraCuuLoyaltyCuaToi
    @SoDongToiDa INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = @MaHV, @SoDongToiDa = @SoDongToiDa;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_DanhSachUuDaiDoiDuoc
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_DanhSachUuDaiDoiDuoc @MaHV = @MaHV;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_DoiDiemLayVoucher
    @MaUuDai INT,
    @MaDoi   INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT;
    EXEC hd_api.sp_YeuCauHoiVien @MaHV OUTPUT;
    EXEC dbo.sp_DoiDiemLayVoucher @MaHV = @MaHV, @MaUuDai = @MaUuDai, @MaDoi = @MaDoi OUTPUT;
END;
GO

-- ============================================================
-- 4. Nhân viên bán hàng: bán lẻ, tra cứu tồn (CN11), phiếu kho (CN17)
-- ============================================================
CREATE OR ALTER PROCEDURE hd_api.sp_TraCuuTonKho
    @MaDM   INT           = NULL,
    @TuKhoa NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_TraCuuTonKho @MaNV = @MaNV, @MaCN = @MaCN, @MaDM = @MaDM, @TuKhoa = @TuKhoa;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_LapHoaDonBanLe
    @PhuongThucTT NVARCHAR(20),
    @DanhSachSP   dbo.DS_SAN_PHAM_BAN READONLY,
    @MaHV         INT = NULL,
    @MaDoi        INT = NULL,
    @MaHD         INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_LapHoaDonBanLe
        @MaCN = @MaCN, @MaNV = @MaNV, @PhuongThucTT = @PhuongThucTT,
        @DanhSachSP = @DanhSachSP, @MaHV = @MaHV, @MaDoi = @MaDoi,
        @MaHD = @MaHD OUTPUT;
END;
GO

CREATE OR ALTER PROCEDURE hd_api.sp_LapPhieuKho
    @LoaiPhieu NVARCHAR(20),
    @DanhSach  dbo.DS_DONG_PHIEU_KHO READONLY,
    @LyDo      NVARCHAR(255) = NULL,
    @MaPhieu   INT           = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_LapPhieuKho
        @MaCN = @MaCN, @MaNV = @MaNV, @LoaiPhieu = @LoaiPhieu,
        @DanhSach = @DanhSach, @LyDo = @LyDo, @MaPhieu = @MaPhieu OUTPUT;
END;
GO

-- Nhân viên bán hàng tra cứu phiếu kho chi nhánh mình đang công tác.
CREATE OR ALTER PROCEDURE hd_api.sp_TraCuuPhieuKho
    @TuNgay    DATE         = NULL,
    @DenNgay   DATE         = NULL,
    @LoaiPhieu NVARCHAR(20) = NULL,
    @MaPhieu   INT          = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_YeuCauNhanSu N'NhanVienBanHang', 1, @MaNV OUTPUT, @TenCV OUTPUT, @MaCN OUTPUT;
    EXEC dbo.sp_TraCuuPhieuKho
        @MaNV = @MaNV, @MaCN = @MaCN, @TuNgay = @TuNgay, @DenNgay = @DenNgay,
        @LoaiPhieu = @LoaiPhieu, @MaPhieu = @MaPhieu;
END;
GO

-- ============================================================
-- 5. Quản lý / giám đốc: báo cáo tồn kho (CN15)
-- ============================================================
-- Thủ tục dbo tự kiểm tra phạm vi: quản lý chỉ chi nhánh mình, giám đốc mọi chi nhánh.
CREATE OR ALTER PROCEDURE hd_api.sp_BaoCaoTonKho
    @MaCN         INT,
    @MaDM         INT = NULL,
    @NguongSapHet INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @TenCV NVARCHAR(50), @MaCNCongTac INT;
    EXEC hd_api.sp_YeuCauNhanSu N'QuanLy,GiamDoc', 0, @MaNV OUTPUT, @TenCV OUTPUT, @MaCNCongTac OUTPUT;
    EXEC dbo.sp_BaoCaoTonKho @MaNV = @MaNV, @MaCN = @MaCN, @MaDM = @MaDM, @NguongSapHet = @NguongSapHet;
END;
GO

-- ============================================================
-- 6. Xem hóa đơn theo phạm vi (BR-STAFF01, BR-REP02, BR-CN12-04)
-- ============================================================
-- Hội viên: hóa đơn của mình. Lễ tân, NV bán hàng, quản lý: hóa đơn chi nhánh đang công tác.
-- Giám đốc: mọi hóa đơn. Trả lỗi giống nhau cho "không tồn tại" và "ngoài phạm vi"
-- để không lộ mã hóa đơn của người khác.
CREATE OR ALTER PROCEDURE hd_api.sp_XemHoaDon
    @MaHD INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHV INT, @MaNV INT, @TenCV NVARCHAR(50), @MaCN INT;
    EXEC hd_api.sp_DanhTinh @MaHV = @MaHV OUTPUT, @MaNV = @MaNV OUTPUT, @TenCV = @TenCV OUTPUT, @MaCN = @MaCN OUTPUT;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.HOA_DON h
        WHERE h.MaHD = @MaHD
          AND (   (@MaHV IS NOT NULL AND h.MaHV = @MaHV)
               OR (@TenCV = N'GiamDoc')
               OR (@TenCV IN (N'LeTan', N'NhanVienBanHang', N'QuanLy') AND h.MaCN = @MaCN)))
        THROW 59925, N'Hóa đơn không tồn tại hoặc ngoài phạm vi được xem.', 1;

    EXEC dbo.sp_XemHoaDon @MaHD = @MaHD;
END;
GO

-- ============================================================
-- 7. Cấp quyền
-- ============================================================
-- Kiểu bảng: người gọi cần quyền trên type để khai báo biến truyền vào thủ tục.
GRANT EXECUTE, REFERENCES ON TYPE::dbo.DS_GOI_BAN        TO flh_le_tan, flh_hoi_vien, flh_api;
GRANT EXECUTE, REFERENCES ON TYPE::dbo.DS_SAN_PHAM_BAN   TO flh_nv_ban_hang, flh_api;
GRANT EXECUTE, REFERENCES ON TYPE::dbo.DS_DONG_PHIEU_KHO TO flh_nv_ban_hang, flh_api;

-- Lễ tân
GRANT EXECUTE ON OBJECT::hd_api.sp_TimHoiVienBanGoi         TO flh_le_tan;
GRANT EXECUTE ON OBJECT::hd_api.sp_DanhSachGoiBan           TO flh_le_tan, flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_VoucherDungDuocHoiVien   TO flh_le_tan, flh_nv_ban_hang;
GRANT EXECUTE ON OBJECT::hd_api.sp_DangKyCoTheGiaHanHoiVien TO flh_le_tan;
GRANT EXECUTE ON OBJECT::hd_api.sp_LapHoaDonGoiTaiQuay      TO flh_le_tan;

-- Hội viên
GRANT EXECUTE ON OBJECT::hd_api.sp_DangKyGiaHanCuaToi       TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_VoucherCuaToi            TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_GiaHanGoiOnline          TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_TraCuuLoyaltyCuaToi      TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_DanhSachUuDaiDoiDuoc     TO flh_hoi_vien;
GRANT EXECUTE ON OBJECT::hd_api.sp_DoiDiemLayVoucher        TO flh_hoi_vien;

-- Nhân viên bán hàng
GRANT EXECUTE ON OBJECT::hd_api.sp_TraCuuTonKho             TO flh_nv_ban_hang;
GRANT EXECUTE ON OBJECT::hd_api.sp_LapHoaDonBanLe           TO flh_nv_ban_hang;
GRANT EXECUTE ON OBJECT::hd_api.sp_LapPhieuKho              TO flh_nv_ban_hang;
GRANT EXECUTE ON OBJECT::hd_api.sp_TraCuuPhieuKho            TO flh_nv_ban_hang;

-- Quản lý, giám đốc
GRANT EXECUTE ON OBJECT::hd_api.sp_BaoCaoTonKho             TO flh_quan_ly, flh_giam_doc;

-- Xem hóa đơn: mọi vai trò, phạm vi lọc trong thủ tục
GRANT EXECUTE ON OBJECT::hd_api.sp_XemHoaDon
    TO flh_le_tan, flh_nv_ban_hang, flh_quan_ly, flh_giam_doc, flh_hoi_vien;

-- Login dịch vụ của API: chỉ các thủ tục nghiệp vụ công khai. Không cấp thủ tục nội bộ
-- (sp_KiemTraNguoiLapHoaDon, sp_KiemTraVoucherHoaDon, sp_GhiLoyaltyHoaDon) và sp_XetHangLoyalty (chỉ job).
GRANT EXECUTE ON OBJECT::dbo.sp_LapHoaDonGoi          TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_LapHoaDonBanLe        TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_TimHoiVienBanGoi      TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_DanhSachGoiBan        TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_VoucherDungDuoc       TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_DangKyCoTheGiaHan     TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_XemHoaDon             TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuTonKho          TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_LapPhieuKho           TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuPhieuKho        TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_BaoCaoTonKho          TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuLoyaltyHoiVien  TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_DanhSachUuDaiDoiDuoc  TO flh_api;
GRANT EXECUTE ON OBJECT::dbo.sp_DoiDiemLayVoucher     TO flh_api;
-- Task 8 (SCRUM-90): danh sách hóa đơn của hội viên cho màn lễ tân; cài sau task7-tra-cuu-ban-goi.sql.
IF OBJECT_ID(N'dbo.sp_HoaDonCuaHoiVien', N'P') IS NOT NULL
    GRANT EXECUTE ON OBJECT::dbo.sp_HoaDonCuaHoiVien TO flh_api;
IF OBJECT_ID(N'dbo.sp_KiemTraMuaMoiTronGoi', N'P') IS NOT NULL
    GRANT EXECUTE ON OBJECT::dbo.sp_KiemTraMuaMoiTronGoi TO flh_api;
-- Hội viên tra cứu hóa đơn của mình, phân trang (30/11/2026).
IF OBJECT_ID(N'dbo.sp_TraCuuHoaDonCuaToi', N'P') IS NOT NULL
    GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuHoaDonCuaToi TO flh_api;

-- Chặn đọc/ghi bảng trực tiếp cho mọi role (DENY thắng GRANT nếu ai đó lỡ cấp sau).
-- Không DENY EXECUTE trên schema dbo vì sẽ chặn luôn quyền dùng các kiểu bảng ở trên.
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo
    TO flh_le_tan, flh_nv_ban_hang, flh_quan_ly, flh_giam_doc, flh_hoi_vien, flh_api;
GO

/*
 ============================================================
 Cách gán người dùng (DBA làm thủ công, ví dụ với user không login để thử)
 ============================================================
 CREATE USER u_letan_49 WITHOUT LOGIN;
 ALTER ROLE flh_le_tan ADD MEMBER u_letan_49;
 INSERT dbo.DANH_TINH_SQL (PrincipalSid, MaNV)
 SELECT sid, 49 FROM sys.database_principals WHERE name = N'u_letan_49';

 EXECUTE AS USER = N'u_letan_49';
     EXEC hd_api.sp_TimHoiVienBanGoi @TuKhoa = N'0919300001';   -- được phép
     SELECT TOP (1) * FROM dbo.HOA_DON;                         -- bị từ chối (229)
 REVERT;

 Login dịch vụ cho API Node.js:
 CREATE LOGIN fitlife_api WITH PASSWORD = N'<mật khẩu mạnh>';
 CREATE USER fitlife_api FOR LOGIN fitlife_api;
 ALTER ROLE flh_api ADD MEMBER fitlife_api;
*/
