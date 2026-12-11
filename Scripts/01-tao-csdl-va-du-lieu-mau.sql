:ON ERROR EXIT
-- Tạo CSDL mới và nạp dữ liệu nhỏ tổng hợp của bốn phân hệ.
-- Không xóa hoặc ghi đè CSDL đã có. Truyền TenCsdl bằng sqlcmd -v.
USE master;
GO
DECLARE @Ten SYSNAME=N'$(TenCsdl)';
IF @Ten IS NULL OR LEN(@Ten)>120 OR @Ten COLLATE Latin1_General_100_BIN2 LIKE '%[^A-Za-z0-9_]%' OR @Ten NOT LIKE 'FitLife[_]%'
 THROW 61000,N'Tên CSDL phải bắt đầu FitLife_, chỉ gồm chữ không dấu, số và dấu gạch dưới.',1;
IF DB_ID(@Ten) IS NOT NULL THROW 61002,N'CSDL đã tồn tại. Chọn tên mới; bộ cài không xóa CSDL cũ.',1;
GO
CREATE DATABASE [$(TenCsdl)];
GO
ALTER DATABASE [$(TenCsdl)] SET COMPATIBILITY_LEVEL=160;
GO
USE [$(TenCsdl)];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
GO
-- ============================================================
-- [BANG] PHAN HE 1 - CHI NHANH, NHAN SU, THIET BI, TONG HOP (My)
-- ============================================================
CREATE TABLE CHUC_VU (
    MaChucVu        INT IDENTITY(1,1)   NOT NULL,
    TenCV           NVARCHAR(50)        NOT NULL,
    HeSoLuong       DECIMAL(5,2)        NOT NULL    CONSTRAINT DF_CHUC_VU_HeSoLuong DEFAULT 1.0,

    CONSTRAINT PK_CHUC_VU PRIMARY KEY (MaChucVu),
    CONSTRAINT UQ_CHUC_VU_TenCV UNIQUE (TenCV),
    CONSTRAINT CK_CHUC_VU_HeSoLuong CHECK (HeSoLuong > 0)
);
GO

CREATE TABLE CHI_NHANH (
    MaCN            INT IDENTITY(1,1)   NOT NULL,
    TenCN           NVARCHAR(100)       NOT NULL,
    DiaChi          NVARCHAR(255)       NOT NULL,
    Sdt             VARCHAR(15)         NOT NULL,
    GioMoCua        TIME(0)             NOT NULL    CONSTRAINT DF_CHI_NHANH_GioMoCua DEFAULT '06:00',
    GioDongCua      TIME(0)             NOT NULL    CONSTRAINT DF_CHI_NHANH_GioDongCua DEFAULT '22:00',
    SucChua         INT                 NOT NULL    CONSTRAINT DF_CHI_NHANH_SucChua DEFAULT 600,
    TrangThai       NVARCHAR(20)        NOT NULL    CONSTRAINT DF_CHI_NHANH_TrangThai DEFAULT N'HoatDong',

    CONSTRAINT PK_CHI_NHANH PRIMARY KEY (MaCN),
    CONSTRAINT CK_CHI_NHANH_SucChua CHECK (SucChua > 0),
    CONSTRAINT CK_CHI_NHANH_GioVung CHECK (GioDongCua > GioMoCua)
);
GO

CREATE TABLE DICH_VU_CHI_NHANH (
    MaDVCN          INT IDENTITY(1,1)   NOT NULL,
    MaCN            INT                 NOT NULL,
    TenDichVu       NVARCHAR(100)       NOT NULL,
    TrangThai       NVARCHAR(20)        NOT NULL    CONSTRAINT DF_DICH_VU_CHI_NHANH_TrangThai DEFAULT N'HoatDong',

    CONSTRAINT PK_DICH_VU_CHI_NHANH PRIMARY KEY (MaDVCN),
);
GO

CREATE TABLE THIET_BI (
    MaThietBi       INT IDENTITY(1,1)   NOT NULL,
    MaCN            INT                 NOT NULL,
    TenThietBi      NVARCHAR(100)       NOT NULL,
    Loai            NVARCHAR(50)        NOT NULL,
    TrangThai       NVARCHAR(20)        NOT NULL,
    NgayBaoTriGanNhat DATE               NULL,
    HanBaoTriTiepTheo DATE               NULL,

    CONSTRAINT PK_THIET_BI PRIMARY KEY (MaThietBi),
    CONSTRAINT CK_THIET_BI_Loai CHECK (Loai IN (N'MayTap', N'ThietBiCong', N'Khac')),
    CONSTRAINT CK_THIET_BI_TrangThai CHECK (TrangThai IN (N'DangHoatDong', N'BaoTri', N'Hong')),
    CONSTRAINT CK_THIET_BI_HanBaoTri CHECK (HanBaoTriTiepTheo IS NULL OR NgayBaoTriGanNhat IS NULL OR HanBaoTriTiepTheo >= NgayBaoTriGanNhat)
);
GO

CREATE TABLE NHAN_SU (
    MaNV            INT IDENTITY(1,1)   NOT NULL,
    HoTen           NVARCHAR(100)       NOT NULL,
    NgaySinh        DATE                NOT NULL,
    GioiTinh        NVARCHAR(10)        NOT NULL,
    Sdt             VARCHAR(15)         NOT NULL,
    Email           VARCHAR(100)        NULL,
    CCCD            VARCHAR(20)         NOT NULL,
    MaChucVu        INT                 NOT NULL,
    MaCN_HienTai    INT                 NOT NULL,
    LuongCoBan      DECIMAL(18,2)       NOT NULL,
    NgayVaoLam      DATE                NOT NULL,

    CONSTRAINT PK_NHAN_SU PRIMARY KEY (MaNV),
    CONSTRAINT UQ_NHAN_SU_Sdt UNIQUE (Sdt),
    CONSTRAINT UQ_NHAN_SU_CCCD UNIQUE (CCCD),
    CONSTRAINT CK_NHAN_SU_LuongCoBan CHECK (LuongCoBan > 0),
    CONSTRAINT CK_NHAN_SU_GioiTinh CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác'))
);
GO

CREATE TABLE LICH_SU_DIEU_CHUYEN (
    MaDieuChuyen    INT IDENTITY(1,1)   NOT NULL,
    MaNV            INT                 NOT NULL,
    MaCN            INT                 NOT NULL,
    NgayBatDau      DATE                NOT NULL,
    NgayKetThuc     DATE                NULL,
    MaNV_Duyet      INT                 NOT NULL,

    CONSTRAINT PK_LICH_SU_DIEU_CHUYEN PRIMARY KEY (MaDieuChuyen),
    CONSTRAINT CK_LICH_SU_DIEU_CHUYEN_Ngay CHECK (NgayKetThuc IS NULL OR NgayKetThuc >= NgayBatDau)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX IX_LICH_SU_DIEU_CHUYEN_DangMo
ON LICH_SU_DIEU_CHUYEN(MaNV)
WHERE NgayKetThuc IS NULL;
GO

CREATE TABLE CHINH_SACH_HOA_HONG (
    MaChinhSach     INT IDENTITY(1,1)   NOT NULL,
    MaCN            INT                 NOT NULL,
    LoaiGoi         NVARCHAR(50)        NOT NULL,
    DonGia          DECIMAL(18,2)       NULL,
    TyLeHoaHong     DECIMAL(5,2)        NULL,
    NgayHieuLuc     DATE                NOT NULL,
    NgayHetHieuLuc  DATE                NULL,
    MaNV_Duyet      INT                 NOT NULL,
    TrangThai       NVARCHAR(20)        NOT NULL    CONSTRAINT DF_CHINH_SACH_HOA_HONG_TrangThai DEFAULT N'HieuLuc',

    CONSTRAINT PK_CHINH_SACH_HOA_HONG PRIMARY KEY (MaChinhSach),
    CONSTRAINT CK_CHINH_SACH_HOA_HONG_GiaTri CHECK (DonGia IS NOT NULL OR TyLeHoaHong IS NOT NULL),
    CONSTRAINT CK_CHINH_SACH_HOA_HONG_Ngay CHECK (NgayHetHieuLuc IS NULL OR NgayHetHieuLuc >= NgayHieuLuc)
);
GO

CREATE TABLE HOA_HONG_BUOI_TAP (
    MaHoaHong       INT IDENTITY(1,1)   NOT NULL,
    MaBuoiTap       INT                 NOT NULL,
    MaHLV           INT                 NOT NULL,
    MaCN            INT                 NOT NULL,
    SoTienHoaHong   DECIMAL(18,2)       NOT NULL,
    ThoiGianGhiNhan DATETIME2(0)        NOT NULL    CONSTRAINT DF_HOA_HONG_BUOI_TAP_ThoiGianGhiNhan DEFAULT GETDATE(),

    CONSTRAINT PK_HOA_HONG_BUOI_TAP PRIMARY KEY (MaHoaHong),
    CONSTRAINT UQ_HOA_HONG_BUOI_TAP_MaBuoiTap UNIQUE (MaBuoiTap),
    CONSTRAINT CK_HOA_HONG_BUOI_TAP_SoTien CHECK (SoTienHoaHong >= 0)
);
GO

CREATE TABLE TONG_HOP_DOANH_THU_NGAY (
    MaTongHopDT     INT IDENTITY(1,1)   NOT NULL,
    MaCN            INT                 NOT NULL,
    Ngay            DATE                NOT NULL,
    TongDoanhThu    DECIMAL(18,2)       NOT NULL    CONSTRAINT DF_TONG_HOP_DOANH_THU_NGAY_TongDoanhThu DEFAULT 0,
    SoHoaDon        INT                 NOT NULL    CONSTRAINT DF_TONG_HOP_DOANH_THU_NGAY_SoHoaDon DEFAULT 0,
    NgayCapNhatCuoi DATETIME2(0)        NOT NULL    CONSTRAINT DF_TONG_HOP_DOANH_THU_NGAY_NgayCapNhat DEFAULT GETDATE(),

    CONSTRAINT PK_TONG_HOP_DOANH_THU_NGAY PRIMARY KEY (MaTongHopDT),
    CONSTRAINT UQ_TONG_HOP_DOANH_THU_NGAY_CN_Ngay UNIQUE (MaCN, Ngay),
    CONSTRAINT CK_TONG_HOP_DOANH_THU_NGAY_TongDoanhThu CHECK (TongDoanhThu >= 0),
    CONSTRAINT CK_TONG_HOP_DOANH_THU_NGAY_SoHoaDon CHECK (SoHoaDon >= 0)
);
GO

CREATE TABLE TONG_HOP_CHECKIN_GIO (
    MaTongHopCI     INT IDENTITY(1,1)   NOT NULL,
    MaCN            INT                 NOT NULL,
    Ngay            DATE                NOT NULL,
    KhungGio        INT                 NOT NULL, -- Từ 0 đến 23 đại diện cho giờ trong ngày
    SoLuotCheckIn   INT                 NOT NULL    CONSTRAINT DF_TONG_HOP_CHECKIN_GIO_SoLuot DEFAULT 0,
    NgayCapNhatCuoi DATETIME2(0)        NOT NULL    CONSTRAINT DF_TONG_HOP_CHECKIN_GIO_NgayCapNhat DEFAULT GETDATE(),

    CONSTRAINT PK_TONG_HOP_CHECKIN_GIO PRIMARY KEY (MaTongHopCI),
    CONSTRAINT UQ_TONG_HOP_CHECKIN_GIO_CN_Ngay_Gio UNIQUE (MaCN, Ngay, KhungGio),
    CONSTRAINT CK_TONG_HOP_CHECKIN_GIO_KhungGio CHECK (KhungGio BETWEEN 0 AND 23),
    CONSTRAINT CK_TONG_HOP_CHECKIN_GIO_SoLuot CHECK (SoLuotCheckIn >= 0)
);
GO

-- ============================================================
-- [BANG] PHAN HE 2 - BAN HANG, KHO, LOYALTY (Quyen)
-- ============================================================
CREATE TABLE DANH_MUC_SP (
    MaDM    INT IDENTITY(1,1) NOT NULL,
    TenDM   NVARCHAR(100)     NOT NULL,

    CONSTRAINT PK_DANH_MUC_SP PRIMARY KEY (MaDM)
);
GO

CREATE TABLE SAN_PHAM (
    MaSP    INT IDENTITY(1,1) NOT NULL,
    TenSP   NVARCHAR(150)     NOT NULL,
    MaDM    INT               NOT NULL,
    GiaBan  DECIMAL(18,0)     NOT NULL,

    CONSTRAINT PK_SAN_PHAM PRIMARY KEY (MaSP),
    CONSTRAINT CK_SAN_PHAM_GiaBan CHECK (GiaBan > 0)
);
GO

CREATE TABLE TON_KHO (
    MaCN        INT NOT NULL,
    MaSP        INT NOT NULL,
    SoLuongTon  INT NOT NULL CONSTRAINT DF_TON_KHO_SoLuongTon DEFAULT 0,

    CONSTRAINT PK_TON_KHO PRIMARY KEY (MaCN, MaSP),
    CONSTRAINT CK_TON_KHO_SoLuongTon CHECK (SoLuongTon >= 0)
);
GO

CREATE TABLE PHIEU_KHO (
    MaPhieu    INT IDENTITY(1,1) NOT NULL,
    MaCN       INT               NOT NULL,
    MaNV       INT               NOT NULL,
    LoaiPhieu  NVARCHAR(20)      NOT NULL,
    NgayLap    DATETIME2(0)      NOT NULL CONSTRAINT DF_PHIEU_KHO_NgayLap DEFAULT SYSUTCDATETIME(),
    LyDo       NVARCHAR(255)     NULL,

    CONSTRAINT PK_PHIEU_KHO PRIMARY KEY (MaPhieu),
    CONSTRAINT CK_PHIEU_KHO_LoaiPhieu
        CHECK (LoaiPhieu IN (N'Nhap', N'DieuChinh')),
    CONSTRAINT CK_PHIEU_KHO_LyDo
        CHECK (LoaiPhieu <> N'DieuChinh' OR LyDo IS NOT NULL)
);
GO

CREATE TABLE CHI_TIET_PHIEU_KHO (
    MaPhieu  INT NOT NULL,
    MaSP     INT NOT NULL,
    SoLuong  INT NOT NULL,

    CONSTRAINT PK_CHI_TIET_PHIEU_KHO PRIMARY KEY (MaPhieu, MaSP),
    CONSTRAINT CK_CHI_TIET_PHIEU_KHO_SoLuong CHECK (SoLuong <> 0)
);
GO

CREATE TABLE HANG_HOI_VIEN (
    MaHang      INT IDENTITY(1,1) NOT NULL,
    TenHang     NVARCHAR(50)      NOT NULL,
    ChiTieuTu   DECIMAL(18,0)     NOT NULL,
    ChiTieuDen  DECIMAL(18,0)     NULL,

    CONSTRAINT PK_HANG_HOI_VIEN PRIMARY KEY (MaHang),
    CONSTRAINT UQ_HANG_HOI_VIEN_TenHang UNIQUE (TenHang),
    CONSTRAINT UQ_HANG_HOI_VIEN_ChiTieuTu UNIQUE (ChiTieuTu),
    CONSTRAINT CK_HANG_HOI_VIEN_ChiTieuTu CHECK (ChiTieuTu >= 0),
    CONSTRAINT CK_HANG_HOI_VIEN_ChiTieuDen
        CHECK (ChiTieuDen IS NULL OR ChiTieuDen > ChiTieuTu)
);
GO

CREATE TABLE TAI_KHOAN_LOYALTY (
    MaTK         INT IDENTITY(1,1) NOT NULL,
    MaHV         INT               NOT NULL,
    MaHang       INT               NOT NULL,
    DiemHienTai  INT               NOT NULL CONSTRAINT DF_TAI_KHOAN_LOYALTY_DiemHienTai DEFAULT 0,

    CONSTRAINT PK_TAI_KHOAN_LOYALTY PRIMARY KEY (MaTK),
    CONSTRAINT UQ_TAI_KHOAN_LOYALTY_MaHV UNIQUE (MaHV),
    CONSTRAINT CK_TAI_KHOAN_LOYALTY_DiemHienTai CHECK (DiemHienTai >= 0)
);
GO

CREATE TABLE UU_DAI_VOUCHER (
    MaUuDai        INT IDENTITY(1,1) NOT NULL,
    TenUuDai       NVARCHAR(150)     NOT NULL,
    DiemCanDoi     INT               NOT NULL,
    GiaTriGiam     DECIMAL(18,0)     NOT NULL,
    SoNgayHieuLuc  INT               NOT NULL CONSTRAINT DF_UU_DAI_VOUCHER_SoNgayHieuLuc DEFAULT 30,
    TrangThai      NVARCHAR(20)      NOT NULL CONSTRAINT DF_UU_DAI_VOUCHER_TrangThai DEFAULT N'KhaDung',

    CONSTRAINT PK_UU_DAI_VOUCHER PRIMARY KEY (MaUuDai),
    CONSTRAINT CK_UU_DAI_VOUCHER_DiemCanDoi CHECK (DiemCanDoi > 0),
    CONSTRAINT CK_UU_DAI_VOUCHER_GiaTriGiam CHECK (GiaTriGiam > 0),
    CONSTRAINT CK_UU_DAI_VOUCHER_SoNgayHieuLuc CHECK (SoNgayHieuLuc > 0)
);
GO

CREATE TABLE DOI_VOUCHER (
    MaDoi      INT IDENTITY(1,1) NOT NULL,
    MaTK       INT               NOT NULL,
    MaUuDai    INT               NOT NULL,
    NgayDoi    DATETIME2(0)      NOT NULL CONSTRAINT DF_DOI_VOUCHER_NgayDoi DEFAULT SYSUTCDATETIME(),
    HanSuDung  DATE              NOT NULL,
    GiaTriGiam DECIMAL(18,0)     NOT NULL,   -- BR-LOY08: chốt từ UU_DAI_VOUCHER.GiaTriGiam lúc đổi

    CONSTRAINT PK_DOI_VOUCHER PRIMARY KEY (MaDoi),
    CONSTRAINT CK_DOI_VOUCHER_GiaTriGiam CHECK (GiaTriGiam > 0)
);
GO

CREATE TABLE HOA_DON (
    MaHD          INT IDENTITY(1,1) NOT NULL,
    NgayLap       DATETIME2(0)      NOT NULL CONSTRAINT DF_HOA_DON_NgayLap DEFAULT SYSUTCDATETIME(),
    MaHV          INT               NULL,
    MaNV          INT               NULL,
    MaCN          INT               NOT NULL,
    KenhBan       NVARCHAR(20)      NOT NULL,
    PhuongThucTT  NVARCHAR(20)      NOT NULL,
    TongTien      DECIMAL(18,0)     NOT NULL CONSTRAINT DF_HOA_DON_TongTien DEFAULT 0,
    GiamGia       DECIMAL(18,0)     NOT NULL,
    ThanhTien     AS (TongTien - GiamGia) PERSISTED NOT NULL,
    MaDoi         INT               NULL,

    CONSTRAINT PK_HOA_DON PRIMARY KEY (MaHD),
    CONSTRAINT CK_HOA_DON_KenhBan
        CHECK (KenhBan IN (N'TaiQuay', N'Online')),
    CONSTRAINT CK_HOA_DON_PhuongThucTT
        CHECK (PhuongThucTT IN (N'TienMat', N'The', N'VNPay')),
    CONSTRAINT CK_HOA_DON_KenhBan_MaNV
        CHECK ((KenhBan = N'Online'  AND MaNV IS NULL)
            OR (KenhBan = N'TaiQuay' AND MaNV IS NOT NULL)),
    CONSTRAINT CK_HOA_DON_KenhBan_PhuongThucTT
        CHECK (KenhBan = N'TaiQuay' OR PhuongThucTT IN (N'The', N'VNPay')),
    CONSTRAINT CK_HOA_DON_GiamGia
        CHECK (GiamGia >= 0 AND GiamGia <= TongTien)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_HOA_DON_MaDoi
    ON HOA_DON (MaDoi)
    WHERE MaDoi IS NOT NULL;
GO

CREATE TABLE CHI_TIET_HOA_DON (
    MaCTHD   INT IDENTITY(1,1) NOT NULL,
    MaHD     INT               NOT NULL,
    MaGoi    INT               NULL,
    MaSP     INT               NULL,
    SoLuong  INT               NOT NULL,
    DonGia   DECIMAL(18,0)     NOT NULL,

    CONSTRAINT PK_CHI_TIET_HOA_DON PRIMARY KEY (MaCTHD),
    CONSTRAINT CK_CHI_TIET_HOA_DON_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CHI_TIET_HOA_DON_DonGia  CHECK (DonGia >= 0),
    CONSTRAINT CK_CHI_TIET_HOA_DON_LoaiDong
        CHECK ((MaGoi IS NOT NULL AND MaSP IS NULL)
            OR (MaGoi IS NULL     AND MaSP IS NOT NULL))
);
GO

CREATE TABLE LICH_SU_TICH_DIEM (
    MaLSTD        INT IDENTITY(1,1) NOT NULL,
    MaTK          INT               NOT NULL,
    LoaiBienDong  NVARCHAR(20)      NOT NULL,
    SoDiem        INT               NOT NULL,
    MaHD          INT               NULL,
    MaDoi         INT               NULL,
    ThoiGian      DATETIME2(0)      NOT NULL CONSTRAINT DF_LICH_SU_TICH_DIEM_ThoiGian DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_LICH_SU_TICH_DIEM PRIMARY KEY (MaLSTD),
    CONSTRAINT CK_LICH_SU_TICH_DIEM_LoaiBienDong
        CHECK (LoaiBienDong IN (N'CongDiem', N'TruDiem')),
    -- RB-ATT-15: dong cong diem duoc phep 0 diem; dong tru diem phai duong.
    CONSTRAINT CK_LICH_SU_TICH_DIEM_SoDiem
        CHECK ((LoaiBienDong = N'CongDiem' AND SoDiem >= 0)
            OR (LoaiBienDong = N'TruDiem'  AND SoDiem > 0)),
    CONSTRAINT CK_LICH_SU_TICH_DIEM_Nguon
        CHECK ((LoaiBienDong = N'CongDiem' AND MaHD IS NOT NULL AND MaDoi IS NULL)
            OR (LoaiBienDong = N'TruDiem'  AND MaDoi IS NOT NULL AND MaHD IS NULL))
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_LICH_SU_TICH_DIEM_MaHD
    ON LICH_SU_TICH_DIEM (MaHD)
    WHERE MaHD IS NOT NULL;
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_LICH_SU_TICH_DIEM_MaDoi
    ON LICH_SU_TICH_DIEM (MaDoi)
    WHERE MaDoi IS NOT NULL;
GO

CREATE TABLE LICH_SU_THAY_DOI_HANG (
    MaLSH        INT IDENTITY(1,1) NOT NULL,
    MaTK         INT               NOT NULL,
    MaHangCu     INT               NOT NULL,
    MaHangMoi    INT               NOT NULL,
    NgayDoiHang  DATETIME2(0)      NOT NULL CONSTRAINT DF_LICH_SU_THAY_DOI_HANG_NgayDoiHang DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_LICH_SU_THAY_DOI_HANG PRIMARY KEY (MaLSH),
    CONSTRAINT CK_LICH_SU_THAY_DOI_HANG_HangKhacNhau
        CHECK (MaHangMoi <> MaHangCu)
);
GO

CREATE TABLE CHI_TIEU_THANG_HOI_VIEN (
    MaHV         INT           NOT NULL,
    Nam          SMALLINT      NOT NULL,
    Thang        TINYINT       NOT NULL,
    TongChiTieu  DECIMAL(18,0) NOT NULL CONSTRAINT DF_CHI_TIEU_THANG_HOI_VIEN_TongChiTieu DEFAULT 0,

    CONSTRAINT PK_CHI_TIEU_THANG_HOI_VIEN PRIMARY KEY (MaHV, Nam, Thang),
    CONSTRAINT CK_CHI_TIEU_THANG_HOI_VIEN_Thang CHECK (Thang BETWEEN 1 AND 12),
    CONSTRAINT CK_CHI_TIEU_THANG_HOI_VIEN_TongChiTieu CHECK (TongChiTieu >= 0)
);
GO

-- ============================================================
-- [BANG] PHAN HE 3 - HOI VIEN, GOI DICH VU, CHECK-IN, SPA (Huy)
-- ============================================================
/*
    Task 1 - Huy: Hoi vien, Goi dich vu, Check-in va Spa (9 bang).
    Dich: SQL Server 2022; schema dbo.

    Chon CSDL thu/nghiep vu truoc khi chay. File nay khong tao CSDL.
    Chay mot lan tren CSDL chua co 9 bang nay; khong tu xoa/ghi de bang cu.
    Chay tat ca tables-*.sql truoc, sau do moi chay foreign-keys-*.sql.
    Unique filtered index ben duoi bao dam nghiep vu, thuoc schema co so.
    Chua trien khai index tang toc, partition, procedure, trigger hay du lieu.
    Thoi diem DATETIME2 luu UTC; ngay nghiep vu/NgaySinh dung lich UTC+7.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;

IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    THROW 51000, N'Hay chon CSDL FitLife Hub hoac CSDL thu rieng truoc khi chay.', 1;

IF @@TRANCOUNT <> 0
    THROW 51001, N'Hay ket thuc transaction hien tai truoc khi chay file schema.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.HOI_VIEN
    (
        MaHV        INT IDENTITY(1,1) NOT NULL,
        HoTen       NVARCHAR(100) NOT NULL,
        SDT         VARCHAR(15) NOT NULL,
        Email       VARCHAR(100) NULL,
        CCCD        VARCHAR(20) NOT NULL,
        GioiTinh    NVARCHAR(10) NOT NULL,
        NgaySinh    DATE NOT NULL,
        NgayDangKy  DATETIME2(0) NOT NULL
            CONSTRAINT DF_HOI_VIEN_NgayDangKy DEFAULT SYSUTCDATETIME(),
        MaCN        INT NOT NULL,
        MaNV        INT NOT NULL,
        CONSTRAINT PK_HOI_VIEN PRIMARY KEY (MaHV),
        CONSTRAINT UQ_HOI_VIEN_SDT UNIQUE (SDT),
        CONSTRAINT UQ_HOI_VIEN_CCCD UNIQUE (CCCD),
        CONSTRAINT CK_HOI_VIEN_GioiTinh
            CHECK (GioiTinh IN (N'Nam', N'Nu', N'Khac')),
        -- RB-DOM-01: du 16 tuoi tai NGAY DANG KY theo UTC+7, khong dung GETDATE().
        CONSTRAINT CK_HOI_VIEN_Du16Tuoi
            CHECK (NgaySinh <= DATEADD(YEAR, -16,
                CONVERT(DATE, DATEADD(MINUTE, 420, NgayDangKy))))
    );

    -- BR-MBR01: nhieu Email NULL duoc phep; Email co gia tri phai duy nhat.
    CREATE UNIQUE NONCLUSTERED INDEX UQ_HOI_VIEN_Email
        ON dbo.HOI_VIEN (Email)
        WHERE Email IS NOT NULL;

    CREATE TABLE dbo.THE_HOI_VIEN
    (
        MaThe           INT IDENTITY(1,1) NOT NULL,
        MaHV            INT NOT NULL,
        MaQR            VARCHAR(255) NOT NULL,
        NgayKichHoat    DATETIME2(0) NOT NULL
            CONSTRAINT DF_THE_HOI_VIEN_NgayKichHoat DEFAULT SYSUTCDATETIME(),
        TrangThai       NVARCHAR(20) NOT NULL
            CONSTRAINT DF_THE_HOI_VIEN_TrangThai DEFAULT N'DangHoatDong',
        CONSTRAINT PK_THE_HOI_VIEN PRIMARY KEY (MaThe),
        CONSTRAINT UQ_THE_HOI_VIEN_MaQR UNIQUE (MaQR),
        CONSTRAINT CK_THE_HOI_VIEN_TrangThai
            CHECK (TrangThai IN (N'DangHoatDong', N'Khoa'))
    );

    -- RB-TUP-05: giu lich su nhieu the, chi toi da mot the dang hoat dong.
    CREATE UNIQUE NONCLUSTERED INDEX UQ_THE_HOI_VIEN_MaHV_DangHoatDong
        ON dbo.THE_HOI_VIEN (MaHV)
        WHERE TrangThai = N'DangHoatDong';

    CREATE TABLE dbo.GOI_DICH_VU
    (
        MaGoi           INT IDENTITY(1,1) NOT NULL,
        TenGoi          NVARCHAR(100) NOT NULL,
        LoaiGoi         NVARCHAR(50) NOT NULL,
        ThoiHanThang    INT NULL,
        SoBuoiPT        INT NULL,
        GiaTien         DECIMAL(18,0) NOT NULL,
        CONSTRAINT PK_GOI_DICH_VU PRIMARY KEY (MaGoi),
        CONSTRAINT CK_GOI_DICH_VU_LoaiGoi
            CHECK (LoaiGoi IN (N'TronGoi', N'GoiPT', N'VeSpaLe')),
        CONSTRAINT CK_GOI_DICH_VU_GiaTien CHECK (GiaTien > 0),
        -- RB-ATT-16: IS NOT NULL ngan CHECK chap nhan ket qua UNKNOWN.
        CONSTRAINT CK_GOI_DICH_VU_ThoiHan_SoBuoi
            CHECK
            (
                (LoaiGoi = N'TronGoi' AND ThoiHanThang IS NOT NULL
                    AND ThoiHanThang IN (1, 3, 6, 12) AND SoBuoiPT IS NULL)
                OR
                (LoaiGoi = N'GoiPT' AND ThoiHanThang IS NULL
                    AND SoBuoiPT IS NOT NULL AND SoBuoiPT IN (12, 24, 36))
                OR
                (LoaiGoi = N'VeSpaLe' AND ThoiHanThang IS NULL AND SoBuoiPT IS NULL)
            )
    );

    CREATE TABLE dbo.DANG_KY_GOI
    (
        MaDK            INT IDENTITY(1,1) NOT NULL,
        MaHV            INT NOT NULL,
        MaGoi           INT NOT NULL,
        MaHD            INT NOT NULL,
        MaCN            INT NULL,
        NgayDangKy      DATETIME2(0) NOT NULL
            CONSTRAINT DF_DANG_KY_GOI_NgayDangKy DEFAULT SYSUTCDATETIME(),
        NgayBatDau      DATE NOT NULL,
        NgayHetHan      DATE NULL,
        SoBuoiTong      INT NULL,
        SoBuoiConLai    INT NULL,
        TrangThai       NVARCHAR(20) NOT NULL
            CONSTRAINT DF_DANG_KY_GOI_TrangThai DEFAULT N'DangHoatDong',
        CONSTRAINT PK_DANG_KY_GOI PRIMARY KEY (MaDK),
        CONSTRAINT CK_DANG_KY_GOI_TrangThai
            CHECK (TrangThai IN (N'DangHoatDong', N'HetHan', N'DaHuy')),
        CONSTRAINT CK_DANG_KY_GOI_NgayHetHan
            CHECK (NgayHetHan IS NULL OR NgayHetHan >= NgayBatDau),
        -- RB-ATT-01, RB-DOM-05: chi kiem tra mau trong dong.
        -- RB-REL-17: procedure/trigger phai doi chieu LoaiGoi tu GOI_DICH_VU.
        CONSTRAINT CK_DANG_KY_GOI_MauQuyenLoi
            CHECK
            (
                (NgayHetHan IS NOT NULL AND MaCN IS NULL
                    AND SoBuoiTong IS NULL AND SoBuoiConLai IS NULL)
                OR
                (NgayHetHan IS NULL AND MaCN IS NOT NULL
                    AND SoBuoiTong IS NOT NULL AND SoBuoiTong > 0
                    AND SoBuoiConLai IS NOT NULL
                    AND SoBuoiConLai BETWEEN 0 AND SoBuoiTong)
            )
    );

    CREATE TABLE dbo.LICH_SU_CHECKIN
    (
        MaCheckIn   BIGINT IDENTITY(1,1) NOT NULL,
        MaHV        INT NOT NULL,
        MaCN        INT NOT NULL,
        MaThietBi   INT NOT NULL,
        GioVao      DATETIME2(0) NOT NULL
            CONSTRAINT DF_LICH_SU_CHECKIN_GioVao DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_LICH_SU_CHECKIN PRIMARY KEY (MaCheckIn)
    );
    -- Giu PK MaCheckIn theo bao cao; chua tu doi thanh khoa ghep voi GioVao.

    CREATE TABLE dbo.KY_THUAT_VIEN
    (
        MaKTV       INT NOT NULL,
        TrangThai   NVARCHAR(20) NOT NULL
            CONSTRAINT DF_KY_THUAT_VIEN_TrangThai DEFAULT N'DangLamViec',
        CONSTRAINT PK_KY_THUAT_VIEN PRIMARY KEY (MaKTV),
        CONSTRAINT CK_KY_THUAT_VIEN_TrangThai
            CHECK (TrangThai IN (N'DangLamViec', N'DaNghiViec'))
    );
    -- MaKTV ke thua NHAN_SU.MaNV, khong IDENTITY.
    -- RB-DOM-22: dung chung mien trang thai voi HUAN_LUYEN_VIEN.
    -- Dieu kien nhan lich/kiem tra lich cho truoc khi nghi do procedure xu ly.

    CREATE TABLE dbo.CHUYEN_MON
    (
        MaChuyenMon INT IDENTITY(1,1) NOT NULL,
        TenChuyenMon NVARCHAR(100) NOT NULL,
        LoaiChuyenMon NVARCHAR(50) NOT NULL,

        CONSTRAINT PK_CHUYEN_MON PRIMARY KEY (MaChuyenMon)
    );

    CREATE TABLE dbo.KTV_CHUYEN_MON
    (
        MaKTV           INT NOT NULL,
        MaChuyenMon     INT NOT NULL,
        CONSTRAINT PK_KTV_CHUYEN_MON PRIMARY KEY (MaKTV, MaChuyenMon)
    );

    CREATE TABLE dbo.LICH_HEN_SPA
    (
        MaLichSpa   INT IDENTITY(1,1) NOT NULL,
        MaHV        INT NOT NULL,
        MaKTV       INT NOT NULL,
        MaCN        INT NOT NULL,
        MaCa        INT NOT NULL,
        MaHD        INT NOT NULL,
        NgayHen     DATE NOT NULL,
        TrangThai   NVARCHAR(20) NOT NULL
            CONSTRAINT DF_LICH_HEN_SPA_TrangThai DEFAULT N'DaDat',
        ThoiDiemHuy DATETIME2(0) NULL,
        MaChuyenMon INT NOT NULL,
        CONSTRAINT PK_LICH_HEN_SPA PRIMARY KEY (MaLichSpa),
        CONSTRAINT CK_LICH_HEN_SPA_TrangThai
            CHECK (TrangThai IN (N'DaDat', N'DaHoanThanh', N'DaHuy')),
        -- Chi mau NULL cua thoi diem huy; KHONG kiem tra moc truoc ca 2 gio.
        CONSTRAINT CK_LICH_HEN_SPA_ThoiDiemHuy
            CHECK
            (
                (TrangThai = N'DaHuy' AND ThoiDiemHuy IS NOT NULL)
                OR (TrangThai <> N'DaHuy' AND ThoiDiemHuy IS NULL)
            )
    );

    -- RB-TUP-02: lich hoan thanh van chiem ca; lich DaHuy giai phong ca.
    CREATE UNIQUE NONCLUSTERED INDEX UQ_LICH_HEN_SPA_MaKTV_NgayHen_MaCa
        ON dbo.LICH_HEN_SPA (MaKTV, NgayHen, MaCa)
        WHERE TrangThai <> N'DaHuy';

    -- RB-REL-05(b): lich hoan thanh van chiem ve; chi huy moi duoc dat lai.
    CREATE UNIQUE NONCLUSTERED INDEX UQ_LICH_HEN_SPA_MaHD
        ON dbo.LICH_HEN_SPA (MaHD)
        WHERE TrangThai <> N'DaHuy';

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- ============================================================
-- [BANG] PHAN HE 4 - PT, LICH TAP, INBODY (Vy)
-- ============================================================


SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.HUAN_LUYEN_VIEN
    (
        -- PK đồng thời là FK đến NHAN_SU; không khai báo IDENTITY.
        MaHLV INT NOT NULL,
        HangHLV NVARCHAR(20) NOT NULL
            CONSTRAINT DF_HUAN_LUYEN_VIEN_HangHLV DEFAULT N'Junior',
        TrangThai NVARCHAR(20) NOT NULL
            CONSTRAINT DF_HUAN_LUYEN_VIEN_TrangThai DEFAULT N'DangLamViec',

        CONSTRAINT PK_HUAN_LUYEN_VIEN PRIMARY KEY (MaHLV),
        CONSTRAINT CK_HUAN_LUYEN_VIEN_HangHLV
            CHECK (HangHLV IN (N'Junior', N'Senior', N'Master'))
    );

    CREATE TABLE dbo.CA_DAY
    (
        MaCa INT IDENTITY(1,1) NOT NULL,
        TenCa NVARCHAR(50) NOT NULL,
        GioBatDau TIME(0) NOT NULL,
        GioKetThuc TIME(0) NOT NULL,

        CONSTRAINT PK_CA_DAY PRIMARY KEY (MaCa),
        CONSTRAINT CK_CA_DAY_ThuTuGio CHECK (GioBatDau < GioKetThuc),
        -- BR-PT02: đúng 60 phút; dùng giây để không bỏ qua phần giây.
        CONSTRAINT CK_CA_DAY_ThoiLuong
            CHECK (DATEDIFF(SECOND, GioBatDau, GioKetThuc) = 3600),
        CONSTRAINT CK_CA_DAY_KhungGio
            CHECK (GioBatDau >= CONVERT(TIME(0), '06:00:00')
               AND GioKetThuc <= CONVERT(TIME(0), '21:00:00'))
    );

    CREATE TABLE dbo.LICH_HEN_PT
    (
        MaLichHen INT IDENTITY(1,1) NOT NULL,
        MaHV INT NOT NULL,
        MaHLV INT NOT NULL,
        MaDK INT NOT NULL,
        MaCa INT NOT NULL,
        MaCN INT NOT NULL,
        NgayTap DATE NOT NULL,
        TrangThai NVARCHAR(20) NOT NULL
            CONSTRAINT DF_LICH_HEN_PT_TrangThai DEFAULT N'DaDat',
        ThoiDiemHuy DATETIME2(0) NULL,

        CONSTRAINT PK_LICH_HEN_PT PRIMARY KEY (MaLichHen),
        CONSTRAINT CK_LICH_HEN_PT_TrangThai
            CHECK (TrangThai IN (N'DaDat', N'HoanThanh', N'DaHuy')),
        -- Chỉ kiểm tra sự hiện diện của mốc hủy trên cùng một dòng.
        -- Hạn hủy trước 2 giờ phải đọc CA_DAY trong thủ tục, chưa cài ở đây.
        CONSTRAINT CK_LICH_HEN_PT_ThoiDiemHuy
            CHECK ((TrangThai = N'DaHuy' AND ThoiDiemHuy IS NOT NULL)
                OR (TrangThai <> N'DaHuy' AND ThoiDiemHuy IS NULL))
    );

    -- RB-TUP-01: lịch hoàn thành vẫn chiếm ca; chỉ lịch hủy giải phóng ca.
    CREATE UNIQUE NONCLUSTERED INDEX UQ_LICH_HEN_PT_HLV_NgayTap_MaCa
        ON dbo.LICH_HEN_PT (MaHLV, NgayTap, MaCa)
        WHERE TrangThai <> N'DaHuy';

    -- RB-TUP-10: một hội viên cũng không được đặt hai PT cùng ngày, ca.
    CREATE UNIQUE NONCLUSTERED INDEX UQ_LICH_HEN_PT_HV_NgayTap_MaCa
        ON dbo.LICH_HEN_PT (MaHV, NgayTap, MaCa)
        WHERE TrangThai <> N'DaHuy';

    CREATE TABLE dbo.CHI_TIET_BUOI_TAP
    (
        MaBuoiTap INT IDENTITY(1,1) NOT NULL,
        MaLichHen INT NOT NULL,
        ThoiDiemHoanThanh DATETIME2(0) NOT NULL
            CONSTRAINT DF_CHI_TIET_BUOI_TAP_ThoiDiemHoanThanh
            DEFAULT SYSUTCDATETIME(),
        NoiDungTap NVARCHAR(500) NULL,
        GhiChuTienDo NVARCHAR(500) NULL,

        CONSTRAINT PK_CHI_TIET_BUOI_TAP PRIMARY KEY (MaBuoiTap),
        CONSTRAINT UQ_CHI_TIET_BUOI_TAP_MaLichHen UNIQUE (MaLichHen)
    );

    CREATE TABLE dbo.CHI_SO_THE_HINH
    (
        MaInBody INT IDENTITY(1,1) NOT NULL,
        MaHV INT NOT NULL,
        MaHLV INT NOT NULL,
        -- Không UNIQUE: báo cáo chưa giới hạn số lần đo mỗi buổi.
        MaBuoiTap INT NOT NULL,
        NgayDo DATE NOT NULL,
        ChieuCao DECIMAL(5,2) NOT NULL,
        CanNang DECIMAL(5,2) NOT NULL,
        TyLeMo_PBF DECIMAL(5,2) NOT NULL,
        KhoiLuongCo_SMM DECIMAL(5,2) NOT NULL,
        BMI DECIMAL(5,2) NOT NULL,
        GhiChu NVARCHAR(255) NULL,

        CONSTRAINT PK_CHI_SO_THE_HINH PRIMARY KEY (MaInBody),
        CONSTRAINT CK_CHI_SO_THE_HINH_ChieuCao CHECK (ChieuCao > 0),
        CONSTRAINT CK_CHI_SO_THE_HINH_CanNang CHECK (CanNang > 0),
        CONSTRAINT CK_CHI_SO_THE_HINH_TyLeMo_PBF CHECK (TyLeMo_PBF > 0),
        CONSTRAINT CK_CHI_SO_THE_HINH_KhoiLuongCo_SMM
            CHECK (KhoiLuongCo_SMM > 0),
        CONSTRAINT CK_CHI_SO_THE_HINH_BMI CHECK (BMI > 0)
    );

    CREATE TABLE dbo.DANH_GIA_PT
    (
        MaDanhGia INT IDENTITY(1,1) NOT NULL,
        MaBuoiTap INT NOT NULL,
        SoSao INT NOT NULL,
        NhanXet NVARCHAR(500) NULL,
        NgayDanhGia DATETIME2(0) NOT NULL
            CONSTRAINT DF_DANH_GIA_PT_NgayDanhGia DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_DANH_GIA_PT PRIMARY KEY (MaDanhGia),
        CONSTRAINT UQ_DANH_GIA_PT_MaBuoiTap UNIQUE (MaBuoiTap),
        CONSTRAINT CK_DANH_GIA_PT_SoSao CHECK (SoSao BETWEEN 1 AND 5)
    );

    CREATE TABLE dbo.MUC_TIEU_TAP_LUYEN
    (
        MaMucTieu INT IDENTITY(1,1) NOT NULL,
        MaHV INT NOT NULL,
        LoaiMucTieu NVARCHAR(50) NOT NULL,
        CanNangMucTieu DECIMAL(5,2) NULL,
        HanHoanThanh DATE NULL,
        TrangThai NVARCHAR(20) NOT NULL
            CONSTRAINT DF_MUC_TIEU_TAP_LUYEN_TrangThai DEFAULT N'DangThucHien',

        CONSTRAINT PK_MUC_TIEU_TAP_LUYEN PRIMARY KEY (MaMucTieu),
        CONSTRAINT CK_MUC_TIEU_TAP_LUYEN_LoaiMucTieu
            CHECK (LoaiMucTieu IN (N'Giảm mỡ', N'Tăng cơ', N'Giữ dáng')),
        CONSTRAINT CK_MUC_TIEU_TAP_LUYEN_CanNangMucTieu
            CHECK (CanNangMucTieu IS NULL OR CanNangMucTieu > 0),
        CONSTRAINT CK_MUC_TIEU_TAP_LUYEN_TrangThai
            CHECK (TrangThai IN (N'DangThucHien', N'DatDuoc', N'Huy'))
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

------------FOREIGN KEY------------

-- ---------- FK phan he 1 (My) ----------
-- DICH_VU_CHI_NHANH -> CHI_NHANH
ALTER TABLE DICH_VU_CHI_NHANH
    ADD CONSTRAINT FK_DICH_VU_CHI_NHANH_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH(MaCN);
GO

-- THIET_BI -> CHI_NHANH
ALTER TABLE THIET_BI
    ADD CONSTRAINT FK_THIET_BI_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH(MaCN);
GO

-- NHAN_SU -> CHUC_VU & CHI_NHANH
ALTER TABLE NHAN_SU
    ADD CONSTRAINT FK_NHAN_SU_CHUC_VU
    FOREIGN KEY (MaChucVu) REFERENCES CHUC_VU(MaChucVu);

ALTER TABLE NHAN_SU
    ADD CONSTRAINT FK_NHAN_SU_CHI_NHANH
    FOREIGN KEY (MaCN_HienTai) REFERENCES CHI_NHANH(MaCN);
GO

-- LICH_SU_DIEU_CHUYEN -> NHAN_SU & CHI_NHANH
ALTER TABLE LICH_SU_DIEU_CHUYEN
    ADD CONSTRAINT FK_LICH_SU_DIEU_CHUYEN_NHAN_SU
    FOREIGN KEY (MaNV) REFERENCES NHAN_SU(MaNV);

ALTER TABLE LICH_SU_DIEU_CHUYEN
    ADD CONSTRAINT FK_LICH_SU_DIEU_CHUYEN_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH(MaCN);

ALTER TABLE LICH_SU_DIEU_CHUYEN
    ADD CONSTRAINT FK_LICH_SU_DIEU_CHUYEN_NHAN_SU_DUYET
    FOREIGN KEY (MaNV_Duyet) REFERENCES NHAN_SU(MaNV);
GO

-- CHINH_SACH_HOA_HONG -> CHI_NHANH & NHAN_SU
ALTER TABLE CHINH_SACH_HOA_HONG
    ADD CONSTRAINT FK_CHINH_SACH_HOA_HONG_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH(MaCN);

ALTER TABLE CHINH_SACH_HOA_HONG
    ADD CONSTRAINT FK_CHINH_SACH_HOA_HONG_NHAN_SU_DUYET
    FOREIGN KEY (MaNV_Duyet) REFERENCES NHAN_SU(MaNV);
GO

-- HOA_HONG_BUOI_TAP -> CHI_TIET_BUOI_TAP & HUAN_LUYEN_VIEN & CHI_NHANH
ALTER TABLE HOA_HONG_BUOI_TAP
    ADD CONSTRAINT FK_HOA_HONG_BUOI_TAP_CHI_TIET_BUOI_TAP
    FOREIGN KEY (MaBuoiTap) REFERENCES CHI_TIET_BUOI_TAP(MaBuoiTap);
GO

ALTER TABLE HOA_HONG_BUOI_TAP
    ADD CONSTRAINT FK_HOA_HONG_BUOI_TAP_HUAN_LUYEN_VIEN
    FOREIGN KEY (MaHLV) REFERENCES HUAN_LUYEN_VIEN(MaHLV);
GO

ALTER TABLE HOA_HONG_BUOI_TAP
    ADD CONSTRAINT FK_HOA_HONG_BUOI_TAP_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH(MaCN);
GO

-- TONG_HOP_DOANH_THU_NGAY -> CHI_NHANH
ALTER TABLE TONG_HOP_DOANH_THU_NGAY
    ADD CONSTRAINT FK_TONG_HOP_DOANH_THU_NGAY_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH(MaCN);
GO

-- TONG_HOP_CHECKIN_GIO -> CHI_NHANH
ALTER TABLE TONG_HOP_CHECKIN_GIO
    ADD CONSTRAINT FK_TONG_HOP_CHECKIN_GIO_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH(MaCN);
GO

-- ============================================================
-- [FK] PHAN HE 2 (Quyen)
-- ============================================================
ALTER TABLE SAN_PHAM
    ADD CONSTRAINT FK_SAN_PHAM_DANH_MUC_SP
    FOREIGN KEY (MaDM) REFERENCES DANH_MUC_SP (MaDM);
GO

ALTER TABLE TON_KHO
    ADD CONSTRAINT FK_TON_KHO_SAN_PHAM
    FOREIGN KEY (MaSP) REFERENCES SAN_PHAM (MaSP);
GO

ALTER TABLE CHI_TIET_PHIEU_KHO
    ADD CONSTRAINT FK_CHI_TIET_PHIEU_KHO_PHIEU_KHO
    FOREIGN KEY (MaPhieu) REFERENCES PHIEU_KHO (MaPhieu);
GO

ALTER TABLE CHI_TIET_PHIEU_KHO
    ADD CONSTRAINT FK_CHI_TIET_PHIEU_KHO_SAN_PHAM
    FOREIGN KEY (MaSP) REFERENCES SAN_PHAM (MaSP);
GO

ALTER TABLE TAI_KHOAN_LOYALTY
    ADD CONSTRAINT FK_TAI_KHOAN_LOYALTY_HANG_HOI_VIEN
    FOREIGN KEY (MaHang) REFERENCES HANG_HOI_VIEN (MaHang);
GO

ALTER TABLE DOI_VOUCHER
    ADD CONSTRAINT FK_DOI_VOUCHER_TAI_KHOAN_LOYALTY
    FOREIGN KEY (MaTK) REFERENCES TAI_KHOAN_LOYALTY (MaTK);
GO

ALTER TABLE DOI_VOUCHER
    ADD CONSTRAINT FK_DOI_VOUCHER_UU_DAI_VOUCHER
    FOREIGN KEY (MaUuDai) REFERENCES UU_DAI_VOUCHER (MaUuDai);
GO

ALTER TABLE HOA_DON
    ADD CONSTRAINT FK_HOA_DON_DOI_VOUCHER
    FOREIGN KEY (MaDoi) REFERENCES DOI_VOUCHER (MaDoi);
GO

ALTER TABLE CHI_TIET_HOA_DON
    ADD CONSTRAINT FK_CHI_TIET_HOA_DON_HOA_DON
    FOREIGN KEY (MaHD) REFERENCES HOA_DON (MaHD);
GO

ALTER TABLE CHI_TIET_HOA_DON
    ADD CONSTRAINT FK_CHI_TIET_HOA_DON_SAN_PHAM
    FOREIGN KEY (MaSP) REFERENCES SAN_PHAM (MaSP);
GO

ALTER TABLE LICH_SU_TICH_DIEM
    ADD CONSTRAINT FK_LICH_SU_TICH_DIEM_TAI_KHOAN_LOYALTY
    FOREIGN KEY (MaTK) REFERENCES TAI_KHOAN_LOYALTY (MaTK);
GO

ALTER TABLE LICH_SU_TICH_DIEM
    ADD CONSTRAINT FK_LICH_SU_TICH_DIEM_HOA_DON
    FOREIGN KEY (MaHD) REFERENCES HOA_DON (MaHD);
GO

ALTER TABLE LICH_SU_TICH_DIEM
    ADD CONSTRAINT FK_LICH_SU_TICH_DIEM_DOI_VOUCHER
    FOREIGN KEY (MaDoi) REFERENCES DOI_VOUCHER (MaDoi);
GO

ALTER TABLE LICH_SU_THAY_DOI_HANG
    ADD CONSTRAINT FK_LICH_SU_THAY_DOI_HANG_TAI_KHOAN_LOYALTY
    FOREIGN KEY (MaTK) REFERENCES TAI_KHOAN_LOYALTY (MaTK);
GO

ALTER TABLE LICH_SU_THAY_DOI_HANG
    ADD CONSTRAINT FK_LICH_SU_THAY_DOI_HANG_HANG_HOI_VIEN_HangCu
    FOREIGN KEY (MaHangCu) REFERENCES HANG_HOI_VIEN (MaHang);
GO

ALTER TABLE LICH_SU_THAY_DOI_HANG
    ADD CONSTRAINT FK_LICH_SU_THAY_DOI_HANG_HANG_HOI_VIEN_HangMoi
    FOREIGN KEY (MaHangMoi) REFERENCES HANG_HOI_VIEN (MaHang);
GO

ALTER TABLE TON_KHO
    ADD CONSTRAINT FK_TON_KHO_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH (MaCN);
GO

ALTER TABLE PHIEU_KHO
    ADD CONSTRAINT FK_PHIEU_KHO_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH (MaCN);
GO

ALTER TABLE PHIEU_KHO
    ADD CONSTRAINT FK_PHIEU_KHO_NHAN_SU
    FOREIGN KEY (MaNV) REFERENCES NHAN_SU (MaNV);
GO

ALTER TABLE TAI_KHOAN_LOYALTY
    ADD CONSTRAINT FK_TAI_KHOAN_LOYALTY_HOI_VIEN
    FOREIGN KEY (MaHV) REFERENCES HOI_VIEN (MaHV);
GO

ALTER TABLE HOA_DON
    ADD CONSTRAINT FK_HOA_DON_HOI_VIEN
    FOREIGN KEY (MaHV) REFERENCES HOI_VIEN (MaHV);
GO

ALTER TABLE HOA_DON
    ADD CONSTRAINT FK_HOA_DON_NHAN_SU
    FOREIGN KEY (MaNV) REFERENCES NHAN_SU (MaNV);
GO

ALTER TABLE HOA_DON
    ADD CONSTRAINT FK_HOA_DON_CHI_NHANH
    FOREIGN KEY (MaCN) REFERENCES CHI_NHANH (MaCN);
GO

ALTER TABLE CHI_TIET_HOA_DON
    ADD CONSTRAINT FK_CHI_TIET_HOA_DON_GOI_DICH_VU
    FOREIGN KEY (MaGoi) REFERENCES GOI_DICH_VU (MaGoi);
GO

ALTER TABLE CHI_TIEU_THANG_HOI_VIEN
    ADD CONSTRAINT FK_CHI_TIEU_THANG_HOI_VIEN_HOI_VIEN
    FOREIGN KEY (MaHV) REFERENCES HOI_VIEN (MaHV);
GO

-- ============================================================
-- [FK] PHAN HE 3 (Huy)
-- ============================================================


SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    THROW 51000, N'Hay chon CSDL FitLife Hub hoac CSDL thu rieng truoc khi chay.', 1;

IF @@TRANCOUNT <> 0
    THROW 51001, N'Hay ket thuc transaction hien tai truoc khi chay file schema.', 1;

IF EXISTS
(
    SELECT 1
    FROM (VALUES
        (N'HOI_VIEN'), (N'THE_HOI_VIEN'), (N'GOI_DICH_VU'), (N'DANG_KY_GOI'),
        (N'LICH_SU_CHECKIN'), (N'KY_THUAT_VIEN'), (N'KTV_CHUYEN_MON'), (N'LICH_HEN_SPA'),
        (N'CHI_NHANH'), (N'NHAN_SU'), (N'THIET_BI'), (N'HOA_DON'),
        (N'CHUYEN_MON'), (N'CA_DAY')
    ) AS RequiredTables(TableName)
    WHERE OBJECT_ID(N'dbo.' + RequiredTables.TableName, N'U') IS NULL
)
    THROW 51002, N'Thieu bang phu thuoc. Chay du tables-*.sql cua ca nhom truoc khi them FK.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    ALTER TABLE dbo.HOI_VIEN WITH CHECK
        ADD CONSTRAINT FK_HOI_VIEN_CHI_NHANH_MaCN
        FOREIGN KEY (MaCN) REFERENCES dbo.CHI_NHANH (MaCN);
    ALTER TABLE dbo.HOI_VIEN WITH CHECK
        ADD CONSTRAINT FK_HOI_VIEN_NHAN_SU_MaNV
        FOREIGN KEY (MaNV) REFERENCES dbo.NHAN_SU (MaNV);

    ALTER TABLE dbo.THE_HOI_VIEN WITH CHECK
        ADD CONSTRAINT FK_THE_HOI_VIEN_HOI_VIEN_MaHV
        FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);

    ALTER TABLE dbo.DANG_KY_GOI WITH CHECK
        ADD CONSTRAINT FK_DANG_KY_GOI_HOI_VIEN_MaHV
        FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);
    ALTER TABLE dbo.DANG_KY_GOI WITH CHECK
        ADD CONSTRAINT FK_DANG_KY_GOI_GOI_DICH_VU_MaGoi
        FOREIGN KEY (MaGoi) REFERENCES dbo.GOI_DICH_VU (MaGoi);
    ALTER TABLE dbo.DANG_KY_GOI WITH CHECK
        ADD CONSTRAINT FK_DANG_KY_GOI_HOA_DON_MaHD
        FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
    ALTER TABLE dbo.DANG_KY_GOI WITH CHECK
        ADD CONSTRAINT FK_DANG_KY_GOI_CHI_NHANH_MaCN
        FOREIGN KEY (MaCN) REFERENCES dbo.CHI_NHANH (MaCN);

    ALTER TABLE dbo.LICH_SU_CHECKIN WITH CHECK
        ADD CONSTRAINT FK_LICH_SU_CHECKIN_HOI_VIEN_MaHV
        FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);
    ALTER TABLE dbo.LICH_SU_CHECKIN WITH CHECK
        ADD CONSTRAINT FK_LICH_SU_CHECKIN_CHI_NHANH_MaCN
        FOREIGN KEY (MaCN) REFERENCES dbo.CHI_NHANH (MaCN);
    ALTER TABLE dbo.LICH_SU_CHECKIN WITH CHECK
        ADD CONSTRAINT FK_LICH_SU_CHECKIN_THIET_BI_MaThietBi
        FOREIGN KEY (MaThietBi) REFERENCES dbo.THIET_BI (MaThietBi);

    ALTER TABLE dbo.KY_THUAT_VIEN WITH CHECK
        ADD CONSTRAINT FK_KY_THUAT_VIEN_NHAN_SU_MaKTV
        FOREIGN KEY (MaKTV) REFERENCES dbo.NHAN_SU (MaNV);

    ALTER TABLE dbo.KTV_CHUYEN_MON WITH CHECK
        ADD CONSTRAINT FK_KTV_CHUYEN_MON_KY_THUAT_VIEN_MaKTV
        FOREIGN KEY (MaKTV) REFERENCES dbo.KY_THUAT_VIEN (MaKTV);
    ALTER TABLE dbo.KTV_CHUYEN_MON WITH CHECK
        ADD CONSTRAINT FK_KTV_CHUYEN_MON_CHUYEN_MON_MaChuyenMon
        FOREIGN KEY (MaChuyenMon) REFERENCES dbo.CHUYEN_MON (MaChuyenMon);

    ALTER TABLE dbo.LICH_HEN_SPA WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_SPA_HOI_VIEN_MaHV
        FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);
    ALTER TABLE dbo.LICH_HEN_SPA WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_SPA_KY_THUAT_VIEN_MaKTV
        FOREIGN KEY (MaKTV) REFERENCES dbo.KY_THUAT_VIEN (MaKTV);
    ALTER TABLE dbo.LICH_HEN_SPA WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_SPA_CHI_NHANH_MaCN
        FOREIGN KEY (MaCN) REFERENCES dbo.CHI_NHANH (MaCN);
    ALTER TABLE dbo.LICH_HEN_SPA WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_SPA_CA_DAY_MaCa
        FOREIGN KEY (MaCa) REFERENCES dbo.CA_DAY (MaCa);
    ALTER TABLE dbo.LICH_HEN_SPA WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_SPA_HOA_DON_MaHD
        FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
    ALTER TABLE dbo.LICH_HEN_SPA WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_SPA_CHUYEN_MON_MaChuyenMon
        FOREIGN KEY (MaChuyenMon) REFERENCES dbo.CHUYEN_MON (MaChuyenMon);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO



-- ============================================================
-- [FK] PHAN HE 4 (Vy)
-- ============================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    ALTER TABLE dbo.HUAN_LUYEN_VIEN WITH CHECK
        ADD CONSTRAINT FK_HUAN_LUYEN_VIEN_NHAN_SU
        FOREIGN KEY (MaHLV) REFERENCES dbo.NHAN_SU (MaNV);

    ALTER TABLE dbo.LICH_HEN_PT WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_PT_HOI_VIEN
        FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);

    ALTER TABLE dbo.LICH_HEN_PT WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_PT_HUAN_LUYEN_VIEN
        FOREIGN KEY (MaHLV) REFERENCES dbo.HUAN_LUYEN_VIEN (MaHLV);

    ALTER TABLE dbo.LICH_HEN_PT WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_PT_DANG_KY_GOI
        FOREIGN KEY (MaDK) REFERENCES dbo.DANG_KY_GOI (MaDK);

    ALTER TABLE dbo.LICH_HEN_PT WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_PT_CA_DAY
        FOREIGN KEY (MaCa) REFERENCES dbo.CA_DAY (MaCa);

    ALTER TABLE dbo.LICH_HEN_PT WITH CHECK
        ADD CONSTRAINT FK_LICH_HEN_PT_CHI_NHANH
        FOREIGN KEY (MaCN) REFERENCES dbo.CHI_NHANH (MaCN);

    ALTER TABLE dbo.CHI_TIET_BUOI_TAP WITH CHECK
        ADD CONSTRAINT FK_CHI_TIET_BUOI_TAP_LICH_HEN_PT
        FOREIGN KEY (MaLichHen) REFERENCES dbo.LICH_HEN_PT (MaLichHen);

    ALTER TABLE dbo.CHI_SO_THE_HINH WITH CHECK
        ADD CONSTRAINT FK_CHI_SO_THE_HINH_HOI_VIEN
        FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);

    ALTER TABLE dbo.CHI_SO_THE_HINH WITH CHECK
        ADD CONSTRAINT FK_CHI_SO_THE_HINH_HUAN_LUYEN_VIEN
        FOREIGN KEY (MaHLV) REFERENCES dbo.HUAN_LUYEN_VIEN (MaHLV);

    ALTER TABLE dbo.CHI_SO_THE_HINH WITH CHECK
        ADD CONSTRAINT FK_CHI_SO_THE_HINH_CHI_TIET_BUOI_TAP
        FOREIGN KEY (MaBuoiTap) REFERENCES dbo.CHI_TIET_BUOI_TAP (MaBuoiTap);

    ALTER TABLE dbo.DANH_GIA_PT WITH CHECK
        ADD CONSTRAINT FK_DANH_GIA_PT_CHI_TIET_BUOI_TAP
        FOREIGN KEY (MaBuoiTap) REFERENCES dbo.CHI_TIET_BUOI_TAP (MaBuoiTap);

    ALTER TABLE dbo.MUC_TIEU_TAP_LUYEN WITH CHECK
        ADD CONSTRAINT FK_MUC_TIEU_TAP_LUYEN_HOI_VIEN
        FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
GO

GO
/* Nạp danh mục dịch vụ Spa sau schema. Có thể chạy lại. */
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.CHUYEN_MON (TenChuyenMon, LoaiChuyenMon)
    SELECT d.TenChuyenMon, N'Spa'
    FROM (VALUES (N'Massage thư giãn toàn thân'),
                 (N'Massage cơ sau tập'),
                 (N'Massage đá nóng')) d(TenChuyenMon)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.CHUYEN_MON c WITH (UPDLOCK, HOLDLOCK)
        WHERE c.TenChuyenMon = d.TenChuyenMon AND c.LoaiChuyenMon = N'Spa'
    );
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

GO

GO
/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    PHÂN HỆ: CƠ CẤU CHI NHÁNH, NHÂN SỰ, THIẾT BỊ VÀ BÁO CÁO (PHÂN HỆ 1 & 4)
    File: data-gen/data-chi-nhanh.sql
    Tác giả: Châu Phụng Mỹ - MSSV: 24127453
    Hệ QTCSDL: Microsoft SQL Server 2022 (T-SQL)
    Mục tiêu:
      - Sinh dữ liệu mẫu chuẩn hóa, hợp lệ và bảo đảm 100% tính toàn vẹn tham chiếu (PK-FK).
      - Cung cấp dữ liệu nền tảng làm tiền đề chạy thử các kịch bản nghiệp vụ toàn hệ thống:
          + KB1 (Huy): Check-in tự động cổng QR qua danh mục THIET_BI (ThietBiCong).
          + KB2 (Vỹ): Đặt lịch tập PT 1-1 qua thực thể HUAN_LUYEN_VIEN.
          + KB3 (Quyên): Lập hóa đơn và thanh toán bán lẻ qua nhân viên LeTan / Sales.
          + KB4 (Mỹ): Điều chuyển PT giữa chi nhánh và hạch toán hoa hồng theo mốc thời gian (SCD Type 2).
          + KB5 & KB8 (Mỹ): Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu 12 chi nhánh.
          + KB6 (Huy): Đặt và thực hiện lịch hẹn Spa qua KY_THUAT_VIEN.
====================================================================================================
*/


GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

PRINT N'================================================================================';
PRINT N'  BẮT ĐẦU NẠP DỮ LIỆU PHÂN HỆ CHI NHÁNH, NHÂN SỰ & THIẾT BỊ (FITLIFE HUB)';
PRINT N'================================================================================';
GO

BEGIN TRY
    BEGIN TRANSACTION;

    -- =============================================================================================
    -- BƯỚC 1: CHÈN DANH MỤC CHỨC VỤ BIÊN CHẾ (CHUC_VU)
    -- Danh mục gồm 6 vai trò chính trong toàn chuỗi FitLife Hub.
    -- Hệ số lương (HeSoLuong) >= 1.0 phản ánh mức phụ cấp trách nhiệm theo từng vị trí.
    -- =============================================================================================
    PRINT N'--> 1. Đang nạp danh mục chức vụ (CHUC_VU)...';

    SET IDENTITY_INSERT dbo.CHUC_VU ON;

    INSERT INTO dbo.CHUC_VU (MaChucVu, TenCV, HeSoLuong)
    VALUES
        (1, N'GiamDoc',          3.00), -- Ban Giám đốc điều hành chuỗi
        (2, N'QuanLy',           2.00), -- Quản lý phụ trách cơ sở chi nhánh
        (3, N'PT',               1.50), -- Huấn luyện viên cá nhân (Personal Trainer)
        (4, N'KTV_Spa',          1.20), -- Kỹ thuật viên massage Spa
        (5, N'LeTan',            1.00), -- Lễ tân tiếp đón, soát vé và thu ngân
        (6, N'NhanVienBanHang',  1.10); -- Chuyên viên tư vấn và phát triển hội viên

    SET IDENTITY_INSERT dbo.CHUC_VU OFF;
    PRINT N'    [OK] Đã chèn thành công 6 chức vụ biên chế.';

    -- =============================================================================================
    -- BƯỚC 2: CHÈN MẠNG LƯỚI 12 CHI NHÁNH PHÒNG TẬP (CHI_NHANH)
    -- Mạng lưới gồm 12 cơ sở cao cấp tại TP.HCM (CN1-CN6) và Hà Nội (CN7-CN12).
    -- Giờ mở cửa: 06:00, Giờ đóng cửa: 22:00, Sức chứa: 600 người, Trạng thái: HoatDong.
    -- =============================================================================================
    PRINT N'--> 2. Đang nạp mạng lưới 12 chi nhánh (CHI_NHANH)...';

    SET IDENTITY_INSERT dbo.CHI_NHANH ON;

    INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
    VALUES
        (1,  N'FitLife Hub Bến Nghé - Quận 1',     N'02 Bến Nghé, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',                             '02838221001', '06:00', '22:00', 600, N'HoatDong'),
        (2,  N'FitLife Hub Thảo Điền - Thủ Đức',    N'12 Quốc Hương, Phường Thảo Điền, TP. Thủ Đức, TP. Hồ Chí Minh',                     '02838221002', '06:00', '22:00', 600, N'HoatDong'),
        (3,  N'FitLife Hub Landmark 81',           N'Tầng 3 Landmark 81, 208 Nguyễn Hữu Cảnh, Phường 22, Bình Thạnh, TP. Hồ Chí Minh',  '02838221003', '06:00', '22:00', 600, N'HoatDong'),
        (4,  N'FitLife Hub Phú Mỹ Hưng - Quận 7',   N'101 Tôn Dật Tiên, Phường Tân Phú, Quận 7, TP. Hồ Chí Minh',                        '02838221004', '06:00', '22:00', 600, N'HoatDong'),
        (5,  N'FitLife Hub Cộng Hòa - Tân Bình',    N'15 Cộng Hòa, Phường 4, Quận Tân Bình, TP. Hồ Chí Minh',                             '02838221005', '06:00', '22:00', 600, N'HoatDong'),
        (6,  N'FitLife Hub Vạn Hạnh - Quận 10',     N'11 Sư Vạn Hạnh, Phường 12, Quận 10, TP. Hồ Chí Minh',                               '02838221006', '06:00', '22:00', 600, N'HoatDong'),
        (7,  N'FitLife Hub Tràng Tiền - Hoàn Kiếm', N'45 Tràng Tiền, Phường Tràng Tiền, Quận Hoàn Kiếm, Hà Nội',                          '02438221007', '06:00', '22:00', 600, N'HoatDong'),
        (8,  N'FitLife Hub Liễu Giai - Ba Đình',    N'29 Liễu Giai, Phường Ngọc Khánh, Quận Ba Đình, Hà Nội',                             '02438221008', '06:00', '22:00', 600, N'HoatDong'),
        (9,  N'FitLife Hub Duy Tân - Cầu Giấy',     N'72 Duy Tân, Phường Dịch Vọng Hậu, Quận Cầu Giấy, Hà Nội',                           '02438221009', '06:00', '22:00', 600, N'HoatDong'),
        (10, N'FitLife Hub Xuân Diệu - Tây Hồ',     N'58 Xuân Diệu, Phường Quảng An, Quận Tây Hồ, Hà Nội',                                '02438221010', '06:00', '22:00', 600, N'HoatDong'),
        (11, N'FitLife Hub Quang Trung - Hà Đông',  N'108 Quang Trung, Phường Quang Trung, Quận Hà Đông, Hà Nội',                         '02438221011', '06:00', '22:00', 600, N'HoatDong'),
        (12, N'FitLife Hub Thái Hà - Đống Đa',      N'88 Thái Hà, Phường Trung Liệt, Quận Đống Đa, Hà Nội',                               '02438221012', '06:00', '22:00', 600, N'HoatDong');

    SET IDENTITY_INSERT dbo.CHI_NHANH OFF;
    PRINT N'    [OK] Đã chèn thành công 12 chi nhánh chuẩn hóa.';

    -- =============================================================================================
    -- BƯỚC 3: CHÈN TIỆN ÍCH DỊCH VỤ TẠI CHI NHÁNH (DICH_VU_CHI_NHANH)
    -- Mỗi chi nhánh trang bị 4 phân khu tiện ích cốt lõi: Gym, Yoga Studio, Sauna, Bể sục.
    -- =============================================================================================
    PRINT N'--> 3. Đang nạp danh mục tiện ích chi nhánh (DICH_VU_CHI_NHANH)...';

    SET IDENTITY_INSERT dbo.DICH_VU_CHI_NHANH ON;

    INSERT INTO dbo.DICH_VU_CHI_NHANH (MaDVCN, MaCN, TenDichVu, TrangThai)
    VALUES
        (1,  1,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (2,  1,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (3,  1,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (4,  1,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (5,  2,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (6,  2,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (7,  2,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (8,  2,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (9,  3,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (10, 3,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (11, 3,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (12, 3,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (13, 4,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (14, 4,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (15, 4,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (16, 4,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (17, 5,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (18, 5,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (19, 5,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (20, 5,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (21, 6,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (22, 6,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (23, 6,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (24, 6,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (25, 7,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (26, 7,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (27, 7,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (28, 7,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (29, 8,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (30, 8,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (31, 8,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (32, 8,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (33, 9,  N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (34, 9,  N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (35, 9,  N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (36, 9,  N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (37, 10, N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (38, 10, N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (39, 10, N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (40, 10, N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (41, 11, N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (42, 11, N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (43, 11, N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (44, 11, N'Bể sục Jacuzzi Thủy lực',          N'HoatDong'),
        (45, 12, N'Khu Gym & Thể hình đa năng',       N'HoatDong'),
        (46, 12, N'Phòng tập Yoga & Pilates Studio',  N'HoatDong'),
        (47, 12, N'Phòng Xông hơi Sauna & Thảo dược', N'HoatDong'),
        (48, 12, N'Bể sục Jacuzzi Thủy lực',          N'HoatDong');

    SET IDENTITY_INSERT dbo.DICH_VU_CHI_NHANH OFF;
    PRINT N'    [OK] Đã chèn thành công 48 tiện ích dịch vụ cho 12 chi nhánh.';

    -- =============================================================================================
    -- BƯỚC 4: CHÈN HỒ SƠ NHÂN SỰ TOÀN CHUỖI (NHAN_SU)
    -- Quy mô: Đúng 60 nhân sự toàn chuỗi với đầy đủ 6 vai trò:
    --   - MaNV 01 - 02: Ban Giám đốc (GiamDoc, MaChucVu=1). Trụ sở đặt tại CN1.
    --   - MaNV 03 - 14: Quản lý chi nhánh (QuanLy, MaChucVu=2). Phụ trách 12 chi nhánh.
    --   - MaNV 15 - 36: Huấn luyện viên cá nhân (PT, MaChucVu=3). Gồm 22 PT.
    --                   (Lưu ý: MaNV 15, 16, 17 được chuẩn bị sẵn cho kịch bản điều chuyển giữa tháng).
    --   - MaNV 37 - 48: Kỹ thuật viên Spa (KTV_Spa, MaChucVu=4). Phân bổ 12 KTV cho 12 chi nhánh.
    --   - MaNV 49 - 54: Lễ tân / Thu ngân (LeTan, MaChucVu=5). Gồm 6 nhân sự.
    --   - MaNV 55 - 60: Chuyên viên tư vấn bán hàng (NhanVienBanHang, MaChucVu=6). Gồm 6 nhân sự.
    -- Bảo đảm ràng buộc: Sdt và CCCD duy nhất (UNIQUE), LuongCoBan > 0, GioiTinh hợp lệ.
    -- Cột phi chuẩn hóa MaCN_HienTai khớp 100% với chi nhánh đang công tác ở Bước 6.
    -- =============================================================================================
    PRINT N'--> 4. Đang nạp hồ sơ 60 nhân sự toàn chuỗi (NHAN_SU)...';

    SET IDENTITY_INSERT dbo.NHAN_SU ON;

    INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, Email, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
    VALUES
        -- --- 1. BAN GIÁM ĐỐC (MaChucVu = 1, Gắn trụ sở chính tại CN1 - BR-STAFF01) ---
        (1,  N'Nguyễn Thế Anh',    '1980-05-12', N'Nam', '0903000001', 'theanh.nguyen@fitlifehub.vn', '079080000001', 1, 1,  50000000.00, '2024-01-01'),
        (2,  N'Trần Thị Mai Lan',  '1983-11-20', N'Nữ',  '0903000002', 'mailan.tran@fitlifehub.vn',  '079183000002', 1, 1,  45000000.00, '2024-01-01'),

        -- --- 2. QUẢN LÝ CHI NHÁNH (MaChucVu = 2, Mỗi người phụ trách đúng 1 chi nhánh CN1 - CN12) ---
        (3,  N'Lê Hoàng Nam',      '1988-03-15', N'Nam', '0903000003', 'hoangnam.le@fitlifehub.vn',   '079088000003', 2, 1,  25000000.00, '2024-02-01'),
        (4,  N'Phạm Minh Đức',     '1987-07-22', N'Nam', '0903000004', 'minhduc.pham@fitlifehub.vn',  '079087000004', 2, 2,  25000000.00, '2024-02-01'),
        (5,  N'Hoàng Thu Trang',   '1990-09-10', N'Nữ',  '0903000005', 'thutrang.hoang@fitlifehub.vn', '079190000005', 2, 3,  25000000.00, '2024-02-01'),
        (6,  N'Đặng Tuấn Kiệt',    '1989-12-05', N'Nam', '0903000006', 'tuankiet.dang@fitlifehub.vn',  '079089000006', 2, 4,  25000000.00, '2024-02-01'),
        (7,  N'Vũ Thị Bích Ngọc',  '1991-04-18', N'Nữ',  '0903000007', 'bichngoc.vu@fitlifehub.vn',   '079191000007', 2, 5,  24000000.00, '2024-02-01'),
        (8,  N'Ngô Quốc Bảo',      '1986-08-30', N'Nam', '0903000008', 'quocbao.ngo@fitlifehub.vn',   '079086000008', 2, 6,  25000000.00, '2024-02-01'),
        (9,  N'Bùi Thanh Sơn',     '1985-01-25', N'Nam', '0903000009', 'thanhson.bui@fitlifehub.vn',  '001085000009', 2, 7,  26000000.00, '2024-02-01'),
        (10, N'Đỗ Phương Thảo',    '1992-06-14', N'Nữ',  '0903000010', 'phuongthao.do@fitlifehub.vn', '001192000010', 2, 8,  25000000.00, '2024-02-01'),
        (11, N'Dương Quang Huy',   '1989-10-19', N'Nam', '0903000011', 'quanghuy.duong@fitlifehub.vn','001089000011', 2, 9,  24000000.00, '2024-02-01'),
        (12, N'Lý Hải Yến',        '1991-02-28', N'Nữ',  '0903000012', 'haiyen.ly@fitlifehub.vn',    '001191000012', 2, 10, 24000000.00, '2024-02-01'),
        (13, N'Trịnh Công Minh',   '1987-11-12', N'Nam', '0903000013', 'congminh.trinh@fitlifehub.vn','001087000013', 2, 11, 24000000.00, '2024-02-01'),
        (14, N'Mai Thảo My',       '1993-05-09', N'Nữ',  '0903000014', 'thaomy.mai@fitlifehub.vn',    '001193000014', 2, 12, 24000000.00, '2024-02-01'),

        -- --- 3. HUẤN LUYỆN VIÊN CÁ NHÂN PT (MaChucVu = 3, 22 PT) ---
        -- PT 15: Điều chuyển CN1 -> CN2 ngày 15/10/2026 => Hiện tại công tác tại CN2
        (15, N'Lê Huấn Luyện',     '1992-04-12', N'Nam', '0903000015', 'huanluyen.le@fitlifehub.vn',  '079092000015', 3, 2,  18000000.00, '2025-01-15'),
        -- PT 16: Điều chuyển CN3 -> CN4 ngày 15/10/2026 => Hiện tại công tác tại CN4
        (16, N'Trần Thể Hình',     '1993-08-25', N'Nam', '0903000016', 'thehinh.tran@fitlifehub.vn',   '079093000016', 3, 4,  16000000.00, '2025-06-01'),
        -- PT 17: Điều chuyển CN7 -> CN8 ngày 01/10/2026 => Hiện tại công tác tại CN8
        (17, N'Nguyễn Cường Tráng','1994-02-18', N'Nam', '0903000017', 'cuongtrang.nguyen@fitlifehub.vn','001094000017', 3, 8, 16000000.00, '2025-03-01'),
        -- Các PT khác phân bổ trên toàn hệ thống
        (18, N'Võ Văn Thắng',      '1990-10-05', N'Nam', '0903000018', 'vanthang.vo@fitlifehub.vn',    '079090000018', 3, 1,  18000000.00, '2024-03-01'),
        (19, N'Phan Đình Khang',   '1995-12-14', N'Nam', '0903000019', 'dinhkhang.phan@fitlifehub.vn', '079095000019', 3, 2,  15000000.00, '2024-04-01'),
        (20, N'Lâm Quốc Trọng',    '1996-03-21', N'Nam', '0903000020', 'quoctrong.lam@fitlifehub.vn',  '079096000020', 3, 3,  14000000.00, '2024-05-10'),
        (21, N'Tạ Tuấn Anh',       '1991-07-30', N'Nam', '0903000021', 'tuananh.ta@fitlifehub.vn',     '079091000021', 3, 4,  16000000.00, '2024-03-15'),
        (22, N'Trương Gia Huy',    '1997-09-08', N'Nam', '0903000022', 'giahuy.truong@fitlifehub.vn',  '079097000022', 3, 5,  13000000.00, '2024-06-01'),
        (23, N'Đoàn Nhật Minh',    '1993-11-17', N'Nam', '0903000023', 'nhatminh.doan@fitlifehub.vn',  '079093000023', 3, 5,  15000000.00, '2024-04-15'),
        (24, N'Cao Văn Hùng',      '1995-05-24', N'Nam', '0903000024', 'vanhung.cao@fitlifehub.vn',    '079095000024', 3, 6,  14000000.00, '2024-07-01'),
        (25, N'Đinh Tiến Đạt',     '1989-01-19', N'Nam', '0903000025', 'tiendat.dinh@fitlifehub.vn',   '079089000025', 3, 6,  18000000.00, '2024-02-15'),
        (26, N'Hà Trọng Nghĩa',    '1992-06-11', N'Nam', '0903000026', 'trongnghia.ha@fitlifehub.vn',  '001092000026', 3, 7,  16000000.00, '2024-03-01'),
        (27, N'Mai Bá Tùng',       '1996-08-03', N'Nam', '0903000027', 'batung.mai@fitlifehub.vn',      '001096000027', 3, 8,  13500000.00, '2024-08-01'),
        (28, N'Vũ Đình Long',      '1991-10-27', N'Nam', '0903000028', 'dinhlong.vu@fitlifehub.vn',    '001091000028', 3, 9,  16000000.00, '2024-03-10'),
        (29, N'Nguyễn Hữu Tài',    '1997-01-14', N'Nam', '0903000029', 'huutai.nguyen@fitlifehub.vn',  '001097000029', 3, 9,  13000000.00, '2024-09-01'),
        (30, N'Trần Khắc Tiệp',    '1988-04-09', N'Nam', '0903000030', 'khactiep.tran@fitlifehub.vn',  '001088000030', 3, 10, 18000000.00, '2024-02-20'),
        (31, N'Lê Tấn Đạt',        '1996-12-02', N'Nam', '0903000031', 'tandat.le@fitlifehub.vn',      '001096000031', 3, 10, 13500000.00, '2024-07-15'),
        (32, N'Chu Văn An',        '1993-03-16', N'Nam', '0903000032', 'vanan.chu@fitlifehub.vn',      '001093000032', 3, 11, 15500000.00, '2024-04-10'),
        (33, N'Phùng Thế Vinh',    '1998-07-29', N'Nam', '0903000033', 'thevinh.phung@fitlifehub.vn',  '001098000033', 3, 11, 13000000.00, '2024-10-01'),
        (34, N'Đào Đức Thịnh',     '1992-09-15', N'Nam', '0903000034', 'ducthinh.dao@fitlifehub.vn',   '001092000034', 3, 12, 16000000.00, '2024-03-01'),
        (35, N'Lương Hoài Nam',    '1995-11-23', N'Nam', '0903000035', 'hoainam.luong@fitlifehub.vn',  '001095000035', 3, 12, 14000000.00, '2024-06-20'),
        (36, N'Huỳnh Kiến Quốc',   '1994-06-07', N'Nam', '0903000036', 'kienquoc.huynh@fitlifehub.vn', '079094000036', 3, 1,  15000000.00, '2024-05-01'),

        -- --- 4. KỸ THUẬT VIÊN SPA (MaChucVu = 4, 12 KTV, mỗi chi nhánh 1 KTV từ CN1 - CN12) ---
        (37, N'Hoàng Thúy Vy',     '1996-05-18', N'Nữ',  '0903000037', 'thuyvy.hoang@fitlifehub.vn',   '079196000037', 4, 1,  12000000.00, '2024-03-01'),
        (38, N'Nguyễn Diệu Linh',  '1997-08-22', N'Nữ',  '0903000038', 'dieulinh.nguyen@fitlifehub.vn','079197000038', 4, 2,  11500000.00, '2024-03-15'),
        (39, N'Đặng Thùy Dương',   '1995-12-09', N'Nữ',  '0903000039', 'thuyduong.dang@fitlifehub.vn', '079195000039', 4, 3,  12500000.00, '2024-03-01'),
        (40, N'Vũ Cẩm Tú',         '1998-02-14', N'Nữ',  '0903000040', 'camtu.vu@fitlifehub.vn',       '079198000040', 4, 4,  11000000.00, '2024-04-01'),
        (41, N'Trần Ngọc Ánh',     '1994-10-31', N'Nữ',  '0903000041', 'ngocanh.tran@fitlifehub.vn',   '079194000041', 4, 5,  13000000.00, '2024-02-15'),
        (42, N'Bùi Hồng Hạnh',     '1996-07-04', N'Nữ',  '0903000042', 'honghanh.bui@fitlifehub.vn',   '079196000042', 4, 6,  11500000.00, '2024-05-01'),
        (43, N'Lê Thu Thảo',       '1995-09-17', N'Nữ',  '0903000043', 'thuthao.le@fitlifehub.vn',     '001195000043', 4, 7,  12500000.00, '2024-03-01'),
        (44, N'Phạm Thanh Vân',    '1997-04-26', N'Nữ',  '0903000044', 'thanhvan.pham@fitlifehub.vn',  '001197000044', 4, 8,  11500000.00, '2024-04-10'),
        (45, N'Đỗ Quỳnh Như',      '1999-01-11', N'Nữ',  '0903000045', 'quynhnhu.do@fitlifehub.vn',    '001199000045', 4, 9,  11000000.00, '2024-06-01'),
        (46, N'Mai Diễm My',       '1994-03-28', N'Nữ',  '0903000046', 'diemmy.mai@fitlifehub.vn',     '001194000046', 4, 10, 13000000.00, '2024-02-20'),
        (47, N'Trịnh Thúy Nga',    '1996-11-05', N'Nữ',  '0903000047', 'thuynga.trinh@fitlifehub.vn',  '001196000047', 4, 11, 11500000.00, '2024-05-15'),
        (48, N'Hồ Minh Châu',      '1998-06-19', N'Nữ',  '0903000048', 'minhchau.ho@fitlifehub.vn',    '001198000048', 4, 12, 11000000.00, '2024-07-01'),

        -- --- 5. LỄ TÂN / THU NGÂN (MaChucVu = 5, 6 Lễ tân) ---
        (49, N'Nguyễn Thị Ngọc Trâm','2000-08-15', N'Nữ', '0903000049', 'ngoctram.nguyen@fitlifehub.vn','079100000049', 5, 1,   9000000.00, '2024-03-01'),
        (50, N'Trần Thu Hà',       '2001-02-20', N'Nữ',  '0903000050', 'thuha.tran@fitlifehub.vn',     '079101000050', 5, 2,   9000000.00, '2024-03-10'),
        (51, N'Lê Thanh Mai',      '1999-11-12', N'Nữ',  '0903000051', 'thanhmai.le@fitlifehub.vn',    '079199000051', 5, 3,   9500000.00, '2024-02-15'),
        (52, N'Phạm Phương Linh',  '2000-04-05', N'Nữ',  '0903000052', 'phuonglinh.pham@fitlifehub.vn','001100000052', 5, 7,   9000000.00, '2024-03-01'),
        (53, N'Hoàng Khánh Ly',    '2001-09-18', N'Nữ',  '0903000053', 'khanhly.hoang@fitlifehub.vn',  '001101000053', 5, 8,   9000000.00, '2024-04-01'),
        (54, N'Vũ Thảo Nguyên',    '1998-12-30', N'Nữ',  '0903000054', 'thaonguyen.vu@fitlifehub.vn',  '001198000054', 5, 9,   9500000.00, '2024-02-20'),

        -- --- 6. CHUYÊN VIÊN TƯ VẤN BÁN HÀNG SALES (MaChucVu = 6, 6 Sales) ---
        (55, N'Nguyễn Văn Hưng',   '1996-01-25', N'Nam', '0903000055', 'vanhung.nguyen@fitlifehub.vn', '079096000055', 6, 1,  10000000.00, '2024-03-01'),
        (56, N'Trần Bảo Long',     '1997-07-14', N'Nam', '0903000056', 'baolong.tran@fitlifehub.vn',   '079097000056', 6, 2,  10000000.00, '2024-03-15'),
        (57, N'Phạm Hải Đăng',     '1995-10-08', N'Nam', '0903000057', 'haidang.pham@fitlifehub.vn',   '079095000057', 6, 3,  10500000.00, '2024-02-15'),
        (58, N'Lê Quốc Trung',     '1998-03-19', N'Nam', '0903000058', 'quoctrung.le@fitlifehub.vn',   '001098000058', 6, 7,  10000000.00, '2024-03-01'),
        (59, N'Đỗ Hoàng Bách',     '1996-06-22', N'Nam', '0903000059', 'hoangbach.do@fitlifehub.vn',   '001096000059', 6, 8,  10000000.00, '2024-04-01'),
        (60, N'Hoàng Văn Thái',    '1994-09-03', N'Nam', '0903000060', 'vanthai.hoang@fitlifehub.vn',  '001094000060', 6, 9,  10500000.00, '2024-02-20');

    SET IDENTITY_INSERT dbo.NHAN_SU OFF;
    PRINT N'    [OK] Đã chèn thành công 60 hồ sơ nhân sự chuẩn hóa.';

    -- =============================================================================================
    -- BƯỚC 5: CHÈN NHẬT KÝ CÔNG TÁC & LỊCH SỬ ĐIỀU CHUYỂN (LICH_SU_DIEU_CHUYEN - SCD Type 2)
    -- Quy tắc bất biến:
    --   - Mỗi nhân sự có ĐÚNG 1 bản ghi đang mở (NgayKetThuc IS NULL), khớp 100% với MaCN_HienTai
    --     trong bảng NHAN_SU (Thỏa mãn Filtered Unique Index IX_LICH_SU_DIEU_CHUYEN_DangMo).
    --   - MaNV_Duyet: Là MaNV của Ban Giám đốc (MaNV 1, 2) hoặc Quản lý chi nhánh (MaNV 3 - 14).
    -- Kịch bản kiểm thử điều chuyển giữa tháng (KB4):
    --   - PT 15: Công tác tại CN1 (2025-01-15 -> 2026-10-14); Từ 2026-10-15 chuyển sang CN2 (mở).
    --   - PT 16: Công tác tại CN3 (2025-06-01 -> 2026-10-14); Từ 2026-10-15 chuyển sang CN4 (mở).
    --   - PT 17: Công tác tại CN7 (2025-03-01 -> 2026-09-30); Từ 2026-10-01 chuyển sang CN8 (mở).
    --   - 57 nhân sự còn lại: Đúng 1 bản ghi công tác liên tục từ NgayVaoLam tại MaCN_HienTai.
    -- =============================================================================================
    PRINT N'--> 5. Đang nạp lịch sử công tác & điều chuyển (LICH_SU_DIEU_CHUYEN)...';

    SET IDENTITY_INSERT dbo.LICH_SU_DIEU_CHUYEN ON;

    -- 5.1. Ba bản ghi lịch sử ĐÃ ĐÓNG (NgayKetThuc IS NOT NULL) phục vụ test kịch bản điều chuyển KB4
    INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaDieuChuyen, MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
    VALUES
        (1, 15, 1, '2025-01-15', '2026-10-14', 1), -- PT Lê Huấn Luyện từng công tác tại CN1 (Bến Nghé)
        (2, 16, 3, '2025-06-01', '2026-10-14', 1), -- PT Trần Thể Hình từng công tác tại CN3 (Landmark 81)
        (3, 17, 7, '2025-03-01', '2026-09-30', 2); -- PT Nguyễn Cường Tráng từng công tác tại CN7 (Hoàn Kiếm)

    -- 5.2. Đúng 60 bản ghi ĐANG MỞ (NgayKetThuc IS NULL) đại diện cho chi nhánh công tác hiện tại của 60 nhân sự
    --      Khớp 100% với NHAN_SU.MaCN_HienTai
    INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaDieuChuyen, MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
    VALUES
        -- Ban Giám đốc (Gắn CN1)
        (4,  1,  1,  '2024-01-01', NULL, 1),
        (5,  2,  1,  '2024-01-01', NULL, 1),

        -- Quản lý 12 chi nhánh (Mỗi người gắn với đúng chi nhánh cơ sở của mình)
        (6,  3,  1,  '2024-02-01', NULL, 1),
        (7,  4,  2,  '2024-02-01', NULL, 1),
        (8,  5,  3,  '2024-02-01', NULL, 1),
        (9,  6,  4,  '2024-02-01', NULL, 1),
        (10, 7,  5,  '2024-02-01', NULL, 1),
        (11, 8,  6,  '2024-02-01', NULL, 1),
        (12, 9,  7,  '2024-02-01', NULL, 2),
        (13, 10, 8,  '2024-02-01', NULL, 2),
        (14, 11, 9,  '2024-02-01', NULL, 2),
        (15, 12, 10, '2024-02-01', NULL, 2),
        (16, 13, 11, '2024-02-01', NULL, 2),
        (17, 14, 12, '2024-02-01', NULL, 2),

        -- 3 PT có lịch sử điều chuyển (Bản ghi mới đang mở tại chi nhánh tiếp nhận)
        (18, 15, 2,  '2026-10-15', NULL, 1), -- Chuyển đến CN2 (Thảo Điền) từ ngày 15/10/2026
        (19, 16, 4,  '2026-10-15', NULL, 1), -- Chuyển đến CN4 (Phú Mỹ Hưng) từ ngày 15/10/2026
        (20, 17, 8,  '2026-10-01', NULL, 2), -- Chuyển đến CN8 (Liễu Giai) từ ngày 01/10/2026

        -- 19 PT còn lại (Công tác liên tục tại cơ sở hiện tại)
        (21, 18, 1,  '2024-03-01', NULL, 1),
        (22, 19, 2,  '2024-04-01', NULL, 1),
        (23, 20, 3,  '2024-05-10', NULL, 1),
        (24, 21, 4,  '2024-03-15', NULL, 1),
        (25, 22, 5,  '2024-06-01', NULL, 1),
        (26, 23, 5,  '2024-04-15', NULL, 1),
        (27, 24, 6,  '2024-07-01', NULL, 1),
        (28, 25, 6,  '2024-02-15', NULL, 1),
        (29, 26, 7,  '2024-03-01', NULL, 2),
        (30, 27, 8,  '2024-08-01', NULL, 2),
        (31, 28, 9,  '2024-03-10', NULL, 2),
        (32, 29, 9,  '2024-09-01', NULL, 2),
        (33, 30, 10, '2024-02-20', NULL, 2),
        (34, 31, 10, '2024-07-15', NULL, 2),
        (35, 32, 11, '2024-04-10', NULL, 2),
        (36, 33, 11, '2024-10-01', NULL, 2),
        (37, 34, 12, '2024-03-01', NULL, 2),
        (38, 35, 12, '2024-06-20', NULL, 2),
        (39, 36, 1,  '2024-05-01', NULL, 1),

        -- 12 Kỹ thuật viên Spa (Mỗi KTV gắn với 1 chi nhánh từ CN1 - CN12)
        (40, 37, 1,  '2024-03-01', NULL, 3),
        (41, 38, 2,  '2024-03-15', NULL, 4),
        (42, 39, 3,  '2024-03-01', NULL, 5),
        (43, 40, 4,  '2024-04-01', NULL, 6),
        (44, 41, 5,  '2024-02-15', NULL, 7),
        (45, 42, 6,  '2024-05-01', NULL, 8),
        (46, 43, 7,  '2024-03-01', NULL, 9),
        (47, 44, 8,  '2024-04-10', NULL, 10),
        (48, 45, 9,  '2024-06-01', NULL, 11),
        (49, 46, 10, '2024-02-20', NULL, 12),
        (50, 47, 11, '2024-05-15', NULL, 13),
        (51, 48, 12, '2024-07-01', NULL, 14),

        -- 6 Lễ tân
        (52, 49, 1,  '2024-03-01', NULL, 3),
        (53, 50, 2,  '2024-03-10', NULL, 4),
        (54, 51, 3,  '2024-02-15', NULL, 5),
        (55, 52, 7,  '2024-03-01', NULL, 9),
        (56, 53, 8,  '2024-04-01', NULL, 10),
        (57, 54, 9,  '2024-02-20', NULL, 11),

        -- 6 Chuyên viên bán hàng
        (58, 55, 1,  '2024-03-01', NULL, 3),
        (59, 56, 2,  '2024-03-15', NULL, 4),
        (60, 57, 3,  '2024-02-15', NULL, 5),
        (61, 58, 7,  '2024-03-01', NULL, 9),
        (62, 59, 8,  '2024-04-01', NULL, 10),
        (63, 60, 9,  '2024-02-20', NULL, 11);

    SET IDENTITY_INSERT dbo.LICH_SU_DIEU_CHUYEN OFF;
    PRINT N'    [OK] Đã chèn thành công 63 bản ghi lịch sử điều chuyển (3 bản ghi cũ, 60 bản ghi đang mở).';

    -- =============================================================================================
    -- BƯỚC 6: CHÈN CHÍNH SÁCH HOA HỒNG GIẢNG DẠY THEO CHI NHÁNH (CHINH_SACH_HOA_HONG)
    -- Quy chuẩn thiết kế (BR-STAFF05 & mục 4.1.4 Bảng 38):
    --   - TyLeHoaHong = 10.00 (10%), DonGia IS NULL (không dùng đơn giá tiền mặt cố định).
    --   - Do Ban Giám đốc phê duyệt (MaNV_Duyet = 1).
    --   - Thiết lập khung chính sách có hiệu lực từ 2025-01-01 cho toàn bộ 12 chi nhánh.
    -- Phục vụ chạy thử kịch bản tính hoa hồng PT theo mốc thời gian (KB4).
    -- =============================================================================================
    PRINT N'--> 6. Đang nạp khung chính sách hoa hồng 12 chi nhánh (CHINH_SACH_HOA_HONG)...';

    SET IDENTITY_INSERT dbo.CHINH_SACH_HOA_HONG ON;

    INSERT INTO dbo.CHINH_SACH_HOA_HONG (MaChinhSach, MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai)
    VALUES
        (1,  1,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (2,  2,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (3,  3,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (4,  4,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (5,  5,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (6,  6,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (7,  7,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (8,  8,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (9,  9,  N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (10, 10, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (11, 11, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc'),
        (12, 12, N'GoiPT', NULL, 10.00, '2025-01-01', NULL, 1, N'HieuLuc');

    SET IDENTITY_INSERT dbo.CHINH_SACH_HOA_HONG OFF;
    PRINT N'    [OK] Đã chèn thành công 12 chính sách hoa hồng cho 12 chi nhánh.';

    -- =============================================================================================
    -- BƯỚC 7: CHÈN TRANG THIẾT BỊ PHÒNG TẬP & CỔNG KIỂM SOÁT (THIET_BI)
    -- Quy mô: 120 thiết bị trên 12 chi nhánh (10 thiết bị / chi nhánh).
    -- Yêu cầu cốt lõi phục vụ các kịch bản kiểm thử:
    --   - Mỗi chi nhánh có ĐÚNG 3 thiết bị cổng check-in (Loai = N'ThietBiCong', TrangThai = N'DangHoatDong'):
    --       + Cổng QR làn vào 01 (Cửa quay chính)
    --       + Cổng QR làn vào 02 (Cửa quay phụ)
    --       + Cổng quét làn ra 01 (Cửa quay kiểm soát ra)
    --       ==> Tổng cộng 36 cổng check-in đang hoạt động toàn chuỗi để Huy chạy thử kịch bản quét QR (KB1).
    --   - 7 máy tập luyện đa dạng / chi nhánh (Loai = N'MayTap'):
    --       Máy chạy bộ Technogym, xe đạp tĩnh Skillbike, máy trượt tuyết Synchro, khung Smith, giàn cáp,...
    --       Một vài máy tại CN5 và CN11 đặt trạng thái N'BaoTri' để tạo dữ liệu kiểm thử quản lý thiết bị (CN19).
    -- =============================================================================================
    PRINT N'--> 7. Đang nạp danh mục 120 thiết bị phòng tập và cổng check-in (THIET_BI)...';

    SET IDENTITY_INSERT dbo.THIET_BI ON;

    INSERT INTO dbo.THIET_BI (MaThietBi, MaCN, TenThietBi, Loai, TrangThai, NgayBaoTriGanNhat, HanBaoTriTiepTheo)
    VALUES
        -- === CHI NHÁNH 1: FITLIFE HUB BẾN NGHÉ (QUẬN 1) ===
        (1,   1, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (2,   1, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (3,   1, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (4,   1, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (5,   1, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (6,   1, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (7,   1, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (8,   1, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-06-20', '2026-09-20'),
        (9,   1, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-06-20', '2026-09-20'),
        (10,  1, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),

        -- === CHI NHÁNH 2: FITLIFE HUB THẢO ĐIỀN (THỦ ĐỨC) ===
        (11,  2, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (12,  2, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (13,  2, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (14,  2, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (15,  2, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (16,  2, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (17,  2, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (18,  2, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (19,  2, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (20,  2, N'Máy đạp đùi góc nghiêng Leg Press 45',     N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),

        -- === CHI NHÁNH 3: FITLIFE HUB LANDMARK 81 (BÌNH THẠNH) ===
        (21,  3, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (22,  3, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (23,  3, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (24,  3, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (25,  3, N'Máy leo thang Stair Climber Matrix',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (26,  3, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (27,  3, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (28,  3, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (29,  3, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (30,  3, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),

        -- === CHI NHÁNH 4: FITLIFE HUB PHÚ MỸ HƯNG (QUẬN 7) ===
        (31,  4, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (32,  4, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (33,  4, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (34,  4, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (35,  4, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (36,  4, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (37,  4, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (38,  4, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-06-30', '2026-09-30'),
        (39,  4, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-06-30', '2026-09-30'),
        (40,  4, N'Máy đạp đùi góc nghiêng Leg Press 45',     N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),

        -- === CHI NHÁNH 5: FITLIFE HUB CỘNG HÒA (TÂN BÌNH) ===
        (41,  5, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (42,  5, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (43,  5, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (44,  5, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (45,  5, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (46,  5, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (47,  5, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (48,  5, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'BaoTri',       '2026-10-15', '2026-11-30'), -- Thiết bị đang bảo trì để test CN19
        (49,  5, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-05', '2026-10-05'),
        (50,  5, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),

        -- === CHI NHÁNH 6: FITLIFE HUB VẠN HẠNH (QUẬN 10) ===
        (51,  6, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (52,  6, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (53,  6, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (54,  6, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),
        (55,  6, N'Máy leo thang Stair Climber Matrix',       N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),
        (56,  6, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (57,  6, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (58,  6, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (59,  6, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (60,  6, N'Máy đạp đùi góc nghiêng Leg Press 45',     N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),

        -- === CHI NHÁNH 7: FITLIFE HUB TRÀNG TIỀN (HOÀN KIẾM - HÀ NỘI) ===
        (61,  7, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (62,  7, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (63,  7, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (64,  7, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (65,  7, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (66,  7, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (67,  7, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (68,  7, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-06-25', '2026-09-25'),
        (69,  7, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-06-25', '2026-09-25'),
        (70,  7, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),

        -- === CHI NHÁNH 8: FITLIFE HUB LIỄU GIAI (BA ĐÌNH - HÀ NỘI) ===
        (71,  8, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (72,  8, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (73,  8, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (74,  8, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (75,  8, N'Máy leo thang Stair Climber Matrix',       N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (76,  8, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (77,  8, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (78,  8, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (79,  8, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (80,  8, N'Máy đạp đùi góc nghiêng Leg Press 45',     N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),

        -- === CHI NHÁNH 9: FITLIFE HUB DUY TÂN (CẦU GIẤY - HÀ NỘI) ===
        (81,  9, N'Cổng kiểm soát QR Làn vào 01',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (82,  9, N'Cổng kiểm soát QR Làn vào 02',             N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (83,  9, N'Cổng kiểm soát quét Làn ra 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (84,  9, N'Máy chạy bộ cao cấp Technogym Run Excite', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (85,  9, N'Máy chạy bộ địa hình Technogym Skillmill', N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),
        (86,  9, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',     N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (87,  9, N'Máy trượt tuyết Synchro Elliptical',       N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (88,  9, N'Khung gánh tạ trợ lực Smith Machine',      N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (89,  9, N'Giàn tập cáp đa năng Dual Cable Cross',    N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (90,  9, N'Máy ép ngực & vai Pec Fly / Rear Delt',    N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),

        -- === CHI NHÁNH 10: FITLIFE HUB XUÂN DIỆU (TÂY HỒ - HÀ NỘI) ===
        (91,  10, N'Cổng kiểm soát QR Làn vào 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (92,  10, N'Cổng kiểm soát QR Làn vào 02',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (93,  10, N'Cổng kiểm soát quét Làn ra 01',           N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (94,  10, N'Máy chạy bộ cao cấp Technogym Run Excite',N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (95,  10, N'Máy chạy bộ địa hình Technogym Skillmill',N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),
        (96,  10, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',    N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (97,  10, N'Máy trượt tuyết Synchro Elliptical',      N'MayTap',      N'DangHoatDong', '2026-08-05', '2026-11-05'),
        (98,  10, N'Khung gánh tạ trợ lực Smith Machine',     N'MayTap',      N'DangHoatDong', '2026-06-30', '2026-09-30'),
        (99,  10, N'Giàn tập cáp đa năng Dual Cable Cross',   N'MayTap',      N'DangHoatDong', '2026-06-30', '2026-09-30'),
        (100, 10, N'Máy đạp đùi góc nghiêng Leg Press 45',    N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20'),

        -- === CHI NHÁNH 11: FITLIFE HUB QUANG TRUNG (HÀ ĐÔNG - HÀ NỘI) ===
        (101, 11, N'Cổng kiểm soát QR Làn vào 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (102, 11, N'Cổng kiểm soát QR Làn vào 02',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (103, 11, N'Cổng kiểm soát quét Làn ra 01',           N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (104, 11, N'Máy chạy bộ cao cấp Technogym Run Excite',N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (105, 11, N'Máy leo thang Stair Climber Matrix',      N'MayTap',      N'DangHoatDong', '2026-07-10', '2026-10-10'),
        (106, 11, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',    N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (107, 11, N'Máy trượt tuyết Synchro Elliptical',      N'MayTap',      N'DangHoatDong', '2026-08-01', '2026-11-01'),
        (108, 11, N'Khung gánh tạ trợ lực Smith Machine',     N'MayTap',      N'BaoTri',       '2026-10-20', '2026-12-05'), -- Thiết bị đang bảo trì để test CN19
        (109, 11, N'Giàn tập cáp đa năng Dual Cable Cross',   N'MayTap',      N'DangHoatDong', '2026-07-05', '2026-10-05'),
        (110, 11, N'Máy ép ngực & vai Pec Fly / Rear Delt',   N'MayTap',      N'DangHoatDong', '2026-07-15', '2026-10-15'),

        -- === CHI NHÁNH 12: FITLIFE HUB THÁI HÀ (ĐỐNG ĐA - HÀ NỘI) ===
        (111, 12, N'Cổng kiểm soát QR Làn vào 01',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (112, 12, N'Cổng kiểm soát QR Làn vào 02',            N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (113, 12, N'Cổng kiểm soát quét Làn ra 01',           N'ThietBiCong', N'DangHoatDong', '2026-08-01', '2026-11-15'),
        (114, 12, N'Máy chạy bộ cao cấp Technogym Run Excite',N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),
        (115, 12, N'Máy chạy bộ địa hình Technogym Skillmill',N'MayTap',      N'DangHoatDong', '2026-07-25', '2026-10-25'),
        (116, 12, N'Xe đạp tập chuyên dụng Technogym Skillbike',N'MayTap',    N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (117, 12, N'Máy trượt tuyết Synchro Elliptical',      N'MayTap',      N'DangHoatDong', '2026-08-10', '2026-11-10'),
        (118, 12, N'Khung gánh tạ trợ lực Smith Machine',     N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (119, 12, N'Giàn tập cáp đa năng Dual Cable Cross',   N'MayTap',      N'DangHoatDong', '2026-07-01', '2026-10-01'),
        (120, 12, N'Máy đạp đùi góc nghiêng Leg Press 45',    N'MayTap',      N'DangHoatDong', '2026-07-20', '2026-10-20');

    SET IDENTITY_INSERT dbo.THIET_BI OFF;
    PRINT N'    [OK] Đã chèn thành công 120 thiết bị (gồm 36 cổng check-in hoạt động và 84 máy tập).';

    -- =============================================================================================
    -- HOÀN TẤT VÀ XÁC NHẬN TRANSACTION
    -- =============================================================================================
    COMMIT TRANSACTION;

    PRINT N'================================================================================';
    PRINT N'  ĐÃ NẠP TOÀN BỘ DỮ LIỆU PHÂN HỆ CHI NHÁNH & NHÂN SỰ THÀNH CÔNG VÀ AN TOÀN!';
    PRINT N'================================================================================';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT N'*** ĐÃ XẢY RA LỖI TRONG QUÁ TRÌNH NẠP DỮ LIỆU. TRANSACTION ĐÃ ĐƯỢC ROLLBACK! ***';
    THROW;
END CATCH;
GO

-- =================================================================================================
-- PHẦN BÀN GIAO MÃ ĐỊNH DANH (IDENTIFIER HANDOFF QUERIES)
-- Dành cho các thành viên trong nhóm:
--   - Huy (Hội viên, Thẻ, Check-in, Spa): Lấy MaCN, MaThietBi dạng cổng, MaKTV Spa.
--   - Vỹ (PT, Lịch tập, InBody): Lấy MaHLV, MaCN, mốc thời gian điều chuyển PT để đặt ca dạy.
--   - Quyên (Hóa đơn, Bán lẻ, Kho, Loyalty): Lấy MaNV thu ngân/sales, MaCN để lập hóa đơn bán hàng.
--   - Mỹ (Báo cáo doanh thu, Tỷ lệ lấp đầy): Lấy danh sách 12 chi nhánh và MaNV duyệt.
-- =================================================================================================

PRINT N'--------------------------------------------------------------------------------';
PRINT N'1. TỔNG HỢP MẠNG LƯỚI 12 CHI NHÁNH PHÒNG TẬP FITLIFE HUB';
PRINT N'--------------------------------------------------------------------------------';
SELECT
    MaCN,
    TenCN,
    DiaChi,
    Sdt AS Hotline,
    GioMoCua,
    GioDongCua,
    SucChua,
    TrangThai
FROM dbo.CHI_NHANH
ORDER BY MaCN;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'2. THỐNG KÊ CƠ CẤU NHÂN SỰ THEO VAI TRÒ BIÊN CHẾ';
PRINT N'--------------------------------------------------------------------------------';
SELECT
    cv.MaChucVu,
    cv.TenCV,
    cv.HeSoLuong,
    COUNT(ns.MaNV) AS SoLuongNhanSu
FROM dbo.CHUC_VU cv
LEFT JOIN dbo.NHAN_SU ns ON cv.MaChucVu = ns.MaChucVu
GROUP BY cv.MaChucVu, cv.TenCV, cv.HeSoLuong
ORDER BY cv.MaChucVu;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'3. DANH SÁCH BAN GIÁM ĐỐC & QUẢN LÝ CƠ SỞ (CÓ THẨM QUYỀN DUYỆT CHÍNH SÁCH / ĐIỀU CHUYỂN)';
PRINT N'--------------------------------------------------------------------------------';
SELECT
    ns.MaNV,
    ns.HoTen,
    cv.TenCV AS ChucVu,
    ns.MaCN_HienTai,
    cn.TenCN AS ChiNhanhHienTai,
    ns.Sdt,
    ns.Email
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON ns.MaChucVu = cv.MaChucVu
JOIN dbo.CHI_NHANH cn ON ns.MaCN_HienTai = cn.MaCN
WHERE cv.TenCV IN (N'GiamDoc', N'QuanLy')
ORDER BY cv.MaChucVu, ns.MaCN_HienTai;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'4. BÀN GIAO HUẤN LUYỆN VIÊN (PT)';
PRINT N'--------------------------------------------------------------------------------';
SELECT
    ns.MaNV,
    ns.HoTen,
    cv.TenCV AS ChucVu,
    ns.MaCN_HienTai,
    cn.TenCN AS ChiNhanhHienTai,
    ns.Sdt,
    ns.Email
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON ns.MaChucVu = cv.MaChucVu
JOIN dbo.CHI_NHANH cn ON ns.MaCN_HienTai = cn.MaCN
WHERE cv.TenCV = N'PT';

PRINT N'--------------------------------------------------------------------------------';
PRINT N'5. BÀN GIAO KỸ THUẬT VIÊN SPA';
PRINT N'--------------------------------------------------------------------------------';
SELECT
    ktv.MaKTV,
    ns.HoTen,
    ktv.TrangThai AS TrangThaiKTV,
    ns.MaCN_HienTai,
    cn.TenCN AS ChiNhanhCongTac,
    ns.Sdt
FROM dbo.KY_THUAT_VIEN ktv
JOIN dbo.NHAN_SU ns ON ktv.MaKTV = ns.MaNV
JOIN dbo.CHI_NHANH cn ON ns.MaCN_HienTai = cn.MaCN
ORDER BY ns.MaCN_HienTai;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'6. BÀN GIAO NHÂN SỰ LỄ TÂN & BÁN HÀNG LẬP HÓA ĐƠN BÁN LẺ';
PRINT N'--------------------------------------------------------------------------------';
SELECT
    ns.MaNV,
    ns.HoTen,
    cv.TenCV AS ViTri,
    ns.MaCN_HienTai,
    cn.TenCN AS ChiNhanhLamViec,
    ns.Sdt
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON ns.MaChucVu = cv.MaChucVu
JOIN dbo.CHI_NHANH cn ON ns.MaCN_HienTai = cn.MaCN
WHERE cv.TenCV IN (N'LeTan', N'NhanVienBanHang')
ORDER BY ns.MaCN_HienTai, cv.MaChucVu;
GO

PRINT N'--------------------------------------------------------------------------------';
PRINT N'7. BÀN GIAO DANH SÁCH CỔNG CHECK-IN QR HOẠT ĐỘNG TẠI 12 CHI NHÁNH (TEST KB1 - HUY)';
PRINT N'--------------------------------------------------------------------------------';
SELECT
    tb.MaThietBi AS MaThietBiCong,
    tb.MaCN,
    cn.TenCN,
    tb.TenThietBi,
    tb.Loai,
    tb.TrangThai
FROM dbo.THIET_BI tb
JOIN dbo.CHI_NHANH cn ON tb.MaCN = cn.MaCN
WHERE tb.Loai = N'ThietBiCong' AND tb.TrangThai = N'DangHoatDong'
ORDER BY tb.MaCN, tb.MaThietBi;

PRINT N'--------------------------------------------------------------------------------';
PRINT N'8. BÀN GIAO LỊCH SỬ ĐIỀU CHUYỂN VÀ KHOẢNG THỜI GIAN CÔNG TÁC CỦA NHÂN SỰ';
PRINT N'--------------------------------------------------------------------------------';
SELECT
    ls.MaNV,
    ns.HoTen,
    ls.MaCN,
    cn.TenCN,
    ls.NgayBatDau,
    ls.NgayKetThuc,
    ns.MaCN_HienTai
FROM dbo.LICH_SU_DIEU_CHUYEN ls
JOIN dbo.NHAN_SU ns ON ls.MaNV = ns.MaNV
JOIN dbo.CHI_NHANH cn ON ls.MaCN = cn.MaCN
ORDER BY ls.MaNV, ls.NgayBatDau;
GO

GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @CsdlThu SYSNAME = N'$(TenCsdl)'; -- Điền đúng tên CSDL thử đang chọn.
DECLARE @MaCNA INT = 1; -- Bến Nghé.
DECLARE @MaNVLeTanA INT = 49; -- Lễ tân Bến Nghé.
DECLARE @NgayTaoHoSoUTC DATETIME2(0) = '2026-07-01T03:00:00';

IF @CsdlThu IS NULL OR @CsdlThu <> DB_NAME()
    OR DB_ID() <= 4 OR @@TRANCOUNT <> 0
    THROW 52500, N'Chọn và xác nhận tên CSDL thử. Chạy ngoài transaction khác.', 1;
IF @MaCNA IS NULL OR @MaNVLeTanA IS NULL
    THROW 52501, N'Điền mã chi nhánh A và mã lễ tân A từ Mỹ.', 1;

DECLARE @HoiVien TABLE (
    MaCaThu VARCHAR(25) PRIMARY KEY,
    SDT VARCHAR(15) NOT NULL UNIQUE,
    CCCD VARCHAR(20) NOT NULL UNIQUE,
    HoTen NVARCHAR(100) NOT NULL
);
INSERT @HoiVien VALUES
    ('TRON_HOP_LE',      '0990000501', '990000000501', N'T5 Huy - Trọn gói hợp lệ'),
    ('THE_KHOA',         '0990000502', '990000000502', N'T5 Huy - Thẻ khóa'),
    ('TRON_HET_HAN',     '0990000503', '990000000503', N'T5 Huy - Trọn gói hết hạn'),
    ('TRON_CHUA_BAT_DAU','0990000504', '990000000504', N'T5 Huy - Gói chưa bắt đầu'),
    ('PT_A',             '0990000505', '990000000505', N'T5 Huy - PT A ít lịch sử'),
    ('PT_B',             '0990000506', '990000000506', N'T5 Huy - PT B đặt lịch'),
    ('PT_HET_BUOI',      '0990000507', '990000000507', N'T5 Huy - PT thử hết buổi');

BEGIN TRY
    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCNA)
        OR NOT EXISTS (
            SELECT 1
            FROM dbo.LICH_SU_DIEU_CHUYEN
            WHERE MaNV = @MaNVLeTanA AND NgayBatDau <= '20260701'
                AND (NgayKetThuc IS NULL OR NgayKetThuc >= '20260701')
            HAVING COUNT(*) = 1 AND MIN(MaCN) = @MaCNA
        )
        THROW 52502, N'Lễ tân phải có đúng một giai đoạn công tác tại A ngày 01/07/2026.', 1;

    IF EXISTS (
        SELECT 1 FROM dbo.HOI_VIEN h WITH (UPDLOCK, HOLDLOCK)
        WHERE EXISTS (SELECT 1 FROM @HoiVien f WHERE h.SDT = f.SDT OR h.CCCD = f.CCCD)
    ) OR EXISTS (
        SELECT 1 FROM dbo.GOI_DICH_VU WITH (UPDLOCK, HOLDLOCK)
        WHERE TenGoi IN (N'T5-HUY Trọn gói 3 tháng', N'T5-HUY PT 12 buổi')
    )
        THROW 52503, N'Trùng định danh dữ liệu T5-HUY. Dùng CSDL thử sạch hoặc kiểm tra manifest cũ.', 1;

    INSERT dbo.HOI_VIEN (HoTen, SDT, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
    SELECT HoTen, SDT, CCCD, N'Khac', '20000101', @NgayTaoHoSoUTC, @MaCNA, @MaNVLeTanA
    FROM @HoiVien;

    INSERT dbo.GOI_DICH_VU (TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien)
    VALUES (N'T5-HUY Trọn gói 3 tháng', N'TronGoi', 3, NULL, 1200000),
           (N'T5-HUY PT 12 buổi', N'GoiPT', NULL, 12, 1000000);

    SELECT f.MaCaThu, h.MaHV, h.SDT, h.MaCN
    FROM @HoiVien f JOIN dbo.HOI_VIEN h ON h.SDT = f.SDT
    ORDER BY h.SDT;
    SELECT MaGoi, TenGoi, LoaiGoi, GiaTien, ThoiHanThang, SoBuoiPT
    FROM dbo.GOI_DICH_VU
    WHERE TenGoi IN (N'T5-HUY Trọn gói 3 tháng', N'T5-HUY PT 12 buổi')
    ORDER BY LoaiGoi;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

GO

GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

-- Để NULL thì tự tìm: chi nhánh A và lễ tân A.
DECLARE @MaCN_Ban   INT = 1;
DECLARE @MaNV_LeTan INT = 49;

DECLARE @NgayDangKyVN DATETIME2(0) = '2025-11-15T09:00:00';

IF @MaCN_Ban IS NULL
    SELECT @MaCN_Ban = MIN(MaCN) FROM dbo.CHI_NHANH;

IF @MaCN_Ban IS NULL
    THROW 52001, N'Chua co CHI_NHANH. Hay chay du lieu cua My truoc.', 1;

IF @MaNV_LeTan IS NULL
    SELECT TOP (1) @MaNV_LeTan = ns.MaNV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ls
      ON ls.MaNV = ns.MaNV AND ls.MaCN = @MaCN_Ban
     AND ls.NgayBatDau <= CAST(@NgayDangKyVN AS DATE)
     AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= CAST(@NgayDangKyVN AS DATE))
    WHERE cv.TenCV COLLATE Latin1_General_100_CI_AI LIKE N'%le tan%'
    ORDER BY ns.MaNV;

IF @MaNV_LeTan IS NULL
    THROW 52002, N'Khong tim thay le tan dang cong tac tai chi nhanh ban ngay 15/11/2025. Gan @MaNV_LeTan thu cong.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.HOI_VIEN (HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
    SELECT v.HoTen, v.SDT, NULL, v.CCCD, v.GioiTinh, v.NgaySinh,
           DATEADD(HOUR, -7, @NgayDangKyVN), @MaCN_Ban, @MaNV_LeTan
    FROM (VALUES
        (N'KB3 HV_A Nguyen Thu An',   '0919300001', '079300000001', N'Nu',  CAST('1998-03-12' AS DATE)),
        (N'KB3 HV_B Tran Minh Bao',   '0919300002', '079300000002', N'Nam', CAST('1990-07-25' AS DATE)),
        (N'KB3 HV_C Le Hoai Chau',    '0919300003', '079300000003', N'Nu',  CAST('2000-11-02' AS DATE)),
        (N'KB3 HV_D Pham Quoc Dung',  '0919300004', '079300000004', N'Nam', CAST('1995-01-30' AS DATE)),
        (N'KB3 HV_E Vo Ngoc Em',      '0919300005', '079300000005', N'Nu',  CAST('1993-05-18' AS DATE)),
        (N'KB3 HV_F Dang Thanh Phong','0919300006', '079300000006', N'Nam', CAST('2001-09-09' AS DATE)),
        (N'KB3 HV_G Bui Gia Han',     '0919300007', '079300000007', N'Nu',  CAST('1997-12-21' AS DATE))
    ) v (HoTen, SDT, CCCD, GioiTinh, NgaySinh)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN h WHERE h.SDT = v.SDT);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT MaHV, HoTen, SDT, MaCN, MaNV,
       DATEADD(HOUR, 7, NgayDangKy) AS NgayDangKyVN
FROM dbo.HOI_VIEN
WHERE SDT LIKE '09193000%'
ORDER BY SDT;
GO

GO
-- Giờ trong file là giờ Việt Nam; khi ghi DATETIME2 đổi sang UTC.
SET NOCOUNT ON;
SET XACT_ABORT ON;

-- Để NULL thì tự tìm theo dữ liệu của Mỹ.
DECLARE @MaCN_Ban          INT = 1;
DECLARE @MaCN_Khac         INT = 2;
DECLARE @MaNV_BanHang      INT = 55;
DECLARE @MaNV_BanHang_Khac INT = 56;
DECLARE @MaCN_Goi          INT = 1;
DECLARE @MaNV_LeTan        INT = 49;

DECLARE @TuNgayBan  DATE = '2025-12-01';   -- NV bán hàng phải công tác suốt khoảng này
DECLARE @DenNgayBan DATE = '2026-11-30';
DECLARE @DemJobCuoi DATE = '2026-11-30';   -- đêm job cuối đã chạy; đêm 01/12 để dành cho KB3-JOB

DECLARE @HoaDonGoi TABLE (
    STT          INT IDENTITY(1,1) PRIMARY KEY,
    MaHV         INT          NOT NULL,
    MaGoi        INT          NOT NULL,
    NgayLapVN    DATETIME2(0) NOT NULL,
    SoLuong      INT          NOT NULL DEFAULT 1,
    KenhBan      NVARCHAR(20) NOT NULL DEFAULT N'TaiQuay',
    PhuongThucTT NVARCHAR(20) NOT NULL DEFAULT N'TienMat'
);
-- 7 hóa đơn gói theo các ca của Huy.
INSERT INTO @HoaDonGoi (MaHV, MaGoi, NgayLapVN, KenhBan, PhuongThucTT)
SELECT hv.MaHV, gd.MaGoi, v.NgayLapVN, N'TaiQuay', N'TienMat'
FROM (VALUES
    ('0990000501', N'T5-HUY Trọn gói 3 tháng', CAST('2026-08-01T09:00:00' AS DATETIME2(0))),  -- TRON_HOP_LE
    ('0990000502', N'T5-HUY Trọn gói 3 tháng', CAST('2026-08-01T09:15:00' AS DATETIME2(0))),  -- THE_KHOA
    ('0990000503', N'T5-HUY Trọn gói 3 tháng', CAST('2026-07-15T09:00:00' AS DATETIME2(0))),  -- TRON_HET_HAN
    ('0990000504', N'T5-HUY Trọn gói 3 tháng', CAST('2026-10-31T09:00:00' AS DATETIME2(0))),  -- TRON_CHUA_BAT_DAU
    ('0990000505', N'T5-HUY PT 12 buổi',       CAST('2026-10-01T09:00:00' AS DATETIME2(0))),  -- PT_A
    ('0990000506', N'T5-HUY PT 12 buổi',       CAST('2026-10-01T09:15:00' AS DATETIME2(0))),  -- PT_B
    ('0990000507', N'T5-HUY PT 12 buổi',       CAST('2026-08-01T09:30:00' AS DATETIME2(0)))   -- PT_HET_BUOI
) v (SDT, TenGoi, NgayLapVN)
JOIN dbo.HOI_VIEN hv ON hv.SDT = v.SDT
JOIN dbo.GOI_DICH_VU gd ON gd.TenGoi = v.TenGoi;

IF (SELECT COUNT(*) FROM @HoaDonGoi) <> 7
    THROW 52099, N'Chua du 7 hoi vien/goi T5-HUY. Chay data-gen/task5-hoi-vien-goi.sql cua Huy truoc.', 1;

DECLARE @HV TABLE (Nhan VARCHAR(10) PRIMARY KEY, SDT VARCHAR(15) NOT NULL, MaHV INT NULL, MaTK INT NULL);
INSERT INTO @HV (Nhan, SDT) VALUES
    ('HV_A', '0919300001'), ('HV_B', '0919300002'), ('HV_C', '0919300003'),
    ('HV_D', '0919300004'), ('HV_E', '0919300005'), ('HV_F', '0919300006'),
    ('HV_G', '0919300007');

DECLARE @Msg NVARCHAR(4000);

IF EXISTS (SELECT 1 FROM dbo.SAN_PHAM) OR EXISTS (SELECT 1 FROM dbo.HOA_DON)
   OR EXISTS (SELECT 1 FROM dbo.HANG_HOI_VIEN) OR EXISTS (SELECT 1 FROM dbo.TAI_KHOAN_LOYALTY)
    THROW 52100, N'Bang cua Quyen da co du lieu. File nay chi nap tren CSDL moi (khong nap trung).', 1;

IF @MaCN_Ban IS NULL
    SELECT @MaCN_Ban = MIN(MaCN) FROM dbo.CHI_NHANH;
IF @MaCN_Khac IS NULL
    SELECT @MaCN_Khac = MIN(MaCN) FROM dbo.CHI_NHANH WHERE MaCN <> @MaCN_Ban;
IF @MaCN_Goi IS NULL
    SET @MaCN_Goi = @MaCN_Ban;

IF @MaCN_Ban IS NULL OR @MaCN_Khac IS NULL
    THROW 52101, N'Can it nhat 2 chi nhanh. Hay chay du lieu cua My truoc.', 1;

IF @MaNV_BanHang IS NULL
    SELECT TOP (1) @MaNV_BanHang = ns.MaNV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = ns.MaNV AND ls.MaCN = @MaCN_Ban
     AND ls.NgayBatDau <= @TuNgayBan AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= @DenNgayBan)
    WHERE cv.TenCV COLLATE Latin1_General_100_CI_AI LIKE N'%ban hang%'
    ORDER BY ns.MaNV;

IF @MaNV_BanHang_Khac IS NULL
    SELECT TOP (1) @MaNV_BanHang_Khac = ns.MaNV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = ns.MaNV AND ls.MaCN = @MaCN_Khac
     AND ls.NgayBatDau <= @TuNgayBan AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= @DenNgayBan)
    WHERE cv.TenCV COLLATE Latin1_General_100_CI_AI LIKE N'%ban hang%'
    ORDER BY ns.MaNV;

IF @MaNV_LeTan IS NULL
    SELECT TOP (1) @MaNV_LeTan = ns.MaNV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ls ON ls.MaNV = ns.MaNV AND ls.MaCN = @MaCN_Goi
     AND ls.NgayKetThuc IS NULL
    WHERE cv.TenCV COLLATE Latin1_General_100_CI_AI LIKE N'%le tan%'
    ORDER BY ls.NgayBatDau, ns.MaNV;

IF @MaNV_BanHang IS NULL OR @MaNV_BanHang_Khac IS NULL
BEGIN
    SET @Msg = CONCAT(N'Khong tim thay nhan vien ban hang cong tac lien tuc tu ', @TuNgayBan, N' den ', @DenNgayBan,
                      N' tai CN ', @MaCN_Ban, N' va CN ', @MaCN_Khac,
                      N'. Nho My bo sung LICH_SU_DIEU_CHUYEN hoac gan @MaNV_BanHang/@MaNV_BanHang_Khac thu cong.');
    THROW 52102, @Msg, 1;
END;

IF @MaNV_LeTan IS NULL AND EXISTS (SELECT 1 FROM @HoaDonGoi WHERE KenhBan = N'TaiQuay')
    THROW 52103, N'Khong tim thay le tan tai chi nhanh lap hoa don goi. Gan @MaNV_LeTan thu cong.', 1;

UPDATE h SET MaHV = hv.MaHV
FROM @HV h JOIN dbo.HOI_VIEN hv ON hv.SDT = h.SDT;

IF EXISTS (SELECT 1 FROM @HV WHERE MaHV IS NULL)
BEGIN
    SELECT @Msg = N'Chua co hoi vien: ' + STRING_AGG(CONCAT(Nhan, N' (', SDT, N')'), N', ')
    FROM @HV WHERE MaHV IS NULL;
    SET @Msg = @Msg + N'. Chay data-gen/task5-hoi-vien-kb3.sql truoc.';
    THROW 52104, @Msg, 1;
END;

IF NOT EXISTS (SELECT 1 FROM @HoaDonGoi)
    PRINT N'CANH BAO: @HoaDonGoi dang rong - chua tao 7 hoa don goi cho Huy.';

IF EXISTS (SELECT 1 FROM @HoaDonGoi g LEFT JOIN dbo.HOI_VIEN hv ON hv.MaHV = g.MaHV
           LEFT JOIN dbo.GOI_DICH_VU gd ON gd.MaGoi = g.MaGoi
           WHERE hv.MaHV IS NULL OR gd.MaGoi IS NULL)
    THROW 52105, N'@HoaDonGoi co MaHV hoac MaGoi khong ton tai.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.DANH_MUC_SP (TenDM) VALUES
        (N'Đồ uống'), (N'Thực phẩm bổ sung'), (N'Phụ kiện tập luyện');

    DECLARE @SP TABLE (Nhan VARCHAR(10) PRIMARY KEY, TenSP NVARCHAR(150) NOT NULL, MaSP INT NULL);
    INSERT INTO @SP (Nhan, TenSP) VALUES
        ('SP_A', N'Bình nước thể thao 750ml'),
        ('SP_B', N'Whey Protein 1kg'),
        ('SP_C', N'Khăn tập thể thao'),
        ('SP_D', N'Nước suối 500ml'),
        ('SP_E', N'Máy massage cầm tay');

    INSERT INTO dbo.SAN_PHAM (TenSP, MaDM, GiaBan)
    SELECT v.TenSP, dm.MaDM, v.GiaBan
    FROM (VALUES
        (N'Bình nước thể thao 750ml', N'Phụ kiện tập luyện', CAST(150000 AS DECIMAL(18,0))),
        (N'Whey Protein 1kg',         N'Thực phẩm bổ sung',  950000),
        (N'Khăn tập thể thao',        N'Phụ kiện tập luyện',  50000),
        (N'Nước suối 500ml',          N'Đồ uống',              10000),
        (N'Máy massage cầm tay',      N'Phụ kiện tập luyện', 500000)
    ) v (TenSP, TenDM, GiaBan)
    JOIN dbo.DANH_MUC_SP dm ON dm.TenDM = v.TenDM;

    UPDATE s SET MaSP = sp.MaSP FROM @SP s JOIN dbo.SAN_PHAM sp ON sp.TenSP = s.TenSP;

    DECLARE @NgayNhapVN DATETIME2(0) = '2025-12-01T08:00:00';
    DECLARE @MaPhieuBan INT, @MaPhieuKhac INT;

    INSERT INTO dbo.PHIEU_KHO (MaCN, MaNV, LoaiPhieu, NgayLap, LyDo)
    VALUES (@MaCN_Ban, @MaNV_BanHang, N'Nhap', DATEADD(HOUR, -7, @NgayNhapVN), N'Nhập hàng đầu kỳ');
    SET @MaPhieuBan = SCOPE_IDENTITY();

    INSERT INTO dbo.PHIEU_KHO (MaCN, MaNV, LoaiPhieu, NgayLap, LyDo)
    VALUES (@MaCN_Khac, @MaNV_BanHang_Khac, N'Nhap', DATEADD(HOUR, -7, @NgayNhapVN), N'Nhập hàng đầu kỳ');
    SET @MaPhieuKhac = SCOPE_IDENTITY();

    INSERT INTO dbo.CHI_TIET_PHIEU_KHO (MaPhieu, MaSP, SoLuong)
    SELECT @MaPhieuBan, s.MaSP, v.SoLuong
    FROM (VALUES ('SP_A', 10), ('SP_B', 2), ('SP_C', 200), ('SP_E', 50)) v (Nhan, SoLuong)
    JOIN @SP s ON s.Nhan = v.Nhan;

    INSERT INTO dbo.CHI_TIET_PHIEU_KHO (MaPhieu, MaSP, SoLuong)
    SELECT @MaPhieuKhac, s.MaSP, v.SoLuong
    FROM (VALUES ('SP_A', 5), ('SP_D', 100), ('SP_E', 10)) v (Nhan, SoLuong)
    JOIN @SP s ON s.Nhan = v.Nhan;

    INSERT INTO dbo.HANG_HOI_VIEN (TenHang, ChiTieuTu, ChiTieuDen) VALUES
        (N'Silver', 0, 5000000),
        (N'Gold', 5000000, 15000000),
        (N'Platinum', 15000000, NULL);

    DECLARE @Silver INT = (SELECT MaHang FROM dbo.HANG_HOI_VIEN WHERE TenHang = N'Silver');

    INSERT INTO dbo.UU_DAI_VOUCHER (TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai) VALUES
        (N'Voucher giảm 50.000đ', 200, 50000, 30, N'KhaDung'),
        (N'Voucher giảm 100.000đ', 400, 100000, 30, N'KhaDung');

    DECLARE @UD50 INT = (SELECT MaUuDai FROM dbo.UU_DAI_VOUCHER WHERE TenUuDai = N'Voucher giảm 50.000đ');

    INSERT INTO dbo.TAI_KHOAN_LOYALTY (MaHV, MaHang, DiemHienTai)
    SELECT hv.MaHV, @Silver, 0
    FROM dbo.HOI_VIEN hv
    WHERE NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN_LOYALTY tk WHERE tk.MaHV = hv.MaHV);

    UPDATE h SET MaTK = tk.MaTK FROM @HV h JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = h.MaHV;

    DECLARE @Doi TABLE (
        Nhan VARCHAR(20) PRIMARY KEY, NhanHV VARCHAR(10) NOT NULL, MaUuDai INT NOT NULL,
        NgayDoiVN DATETIME2(0) NOT NULL, HanSuDung DATE NULL, MaDoi INT NULL);

    INSERT INTO @Doi (Nhan, NhanHV, MaUuDai, NgayDoiVN) VALUES
        ('VC_HET_HAN', 'HV_A', @UD50, '2026-10-01T09:00:00'),
        ('VC_DA_DUNG', 'HV_A', @UD50, '2026-10-05T09:00:00'),
        ('VC_HOP_LE',  'HV_A', @UD50, '2026-10-20T09:00:00'),
        ('VC_SAI_CHU', 'HV_C', @UD50, '2026-10-25T09:00:00');

    UPDATE d SET HanSuDung = DATEADD(DAY, u.SoNgayHieuLuc, CAST(d.NgayDoiVN AS DATE))
    FROM @Doi d JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = d.MaUuDai;

    INSERT INTO dbo.DOI_VOUCHER (MaTK, MaUuDai, NgayDoi, HanSuDung, GiaTriGiam)
    SELECT h.MaTK, d.MaUuDai, DATEADD(HOUR, -7, d.NgayDoiVN), d.HanSuDung, u.GiaTriGiam
    FROM @Doi d JOIN @HV h ON h.Nhan = d.NhanHV
    JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = d.MaUuDai
    ORDER BY d.NgayDoiVN;

    UPDATE d SET MaDoi = dv.MaDoi
    FROM @Doi d JOIN @HV h ON h.Nhan = d.NhanHV
    JOIN dbo.DOI_VOUCHER dv ON dv.MaTK = h.MaTK AND dv.NgayDoi = DATEADD(HOUR, -7, d.NgayDoiVN);

    DECLARE @HD TABLE (
        Nhan VARCHAR(20) PRIMARY KEY, NgayLapVN DATETIME2(0) NOT NULL, NhanHV VARCHAR(10) NULL,
        MaHV INT NULL, MaCN INT NOT NULL, MaNV INT NULL, KenhBan NVARCHAR(20) NOT NULL,
        PhuongThucTT NVARCHAR(20) NOT NULL, NhanDoi VARCHAR(20) NULL, MaDoi INT NULL,
        GiamGia DECIMAL(18,0) NOT NULL DEFAULT 0, TongTien DECIMAL(18,0) NULL, MaHD INT NULL);

    DECLARE @CT TABLE (
        NhanHD VARCHAR(20) NOT NULL, NhanSP VARCHAR(10) NULL, MaSP INT NULL, MaGoi INT NULL,
        SoLuong INT NOT NULL, DonGia DECIMAL(18,0) NULL);

    INSERT INTO @HD (Nhan, NgayLapVN, NhanHV, MaCN, MaNV, KenhBan, PhuongThucTT, NhanDoi) VALUES
        ('A1', '2026-09-15T10:00:00', 'HV_A', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL),
        ('A2', '2026-10-10T15:00:00', 'HV_A', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     'VC_DA_DUNG'),
        ('C1', '2026-10-01T18:00:00', 'HV_C', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL),
        -- D3, G3 lập tối 30/11 để HV_D, HV_G chỉ lên hạng ở job 01/12 (JOB01, JOB05).
        ('D1', '2026-03-10T17:00:00', 'HV_D', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('D2', '2026-07-10T17:00:00', 'HV_D', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('D3', '2026-11-30T20:00:00', 'HV_D', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'VNPay',   NULL),
        ('E1', '2025-12-10T17:00:00', 'HV_E', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('E2', '2026-04-12T17:00:00', 'HV_E', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL),
        ('F1', '2026-05-20T10:00:00', 'HV_F', @MaCN_Khac, @MaNV_BanHang_Khac, N'TaiQuay', N'TienMat', NULL),
        ('G1', '2026-02-14T10:00:00', 'HV_G', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL),
        ('G2', '2026-06-14T10:00:00', 'HV_G', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('G3', '2026-11-30T19:00:00', 'HV_G', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The',     NULL),
        ('K1', '2026-11-05T09:00:00', NULL,   @MaCN_Khac, @MaNV_BanHang_Khac, N'TaiQuay', N'TienMat', NULL),
        ('K2', '2026-11-14T10:00:00', NULL,   @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'TienMat', NULL);

    INSERT INTO @HD (Nhan, NgayLapVN, NhanHV, MaCN, MaNV, KenhBan, PhuongThucTT)
    SELECT CONCAT('B', RIGHT(CONCAT('0', ROW_NUMBER() OVER (ORDER BY x.NgayLapVN)), 2)),
           x.NgayLapVN, 'HV_B', @MaCN_Ban, @MaNV_BanHang, N'TaiQuay', N'The'
    FROM (
        SELECT DATETIME2FROMPARTS(2026, m.Thang, d.Ngay, 18, 30, 0, 0, 0) AS NgayLapVN
        FROM (VALUES (6), (7), (8), (9), (10)) m (Thang)
        CROSS JOIN (VALUES (5), (15), (25)) d (Ngay)
        UNION ALL
        SELECT DATETIME2FROMPARTS(2026, 11, n.Ngay, 19, 0, 0, 0, 0)
        FROM (VALUES (1), (2), (3), (4), (5), (6), (7), (8), (9), (10)) n (Ngay)
    ) x;

    INSERT INTO @CT (NhanHD, NhanSP, SoLuong) VALUES
        ('A1', 'SP_C', 8),
        ('A2', 'SP_C', 5),
        ('C1', 'SP_C', 4),
        ('D1', 'SP_E', 3),
        ('D2', 'SP_E', 4),
        ('D3', 'SP_E', 3), ('D3', 'SP_C', 4),
        ('E1', 'SP_E', 12),
        ('E2', 'SP_E', 2),
        ('F1', 'SP_E', 2),
        ('G1', 'SP_E', 2),
        ('G2', 'SP_E', 4),
        ('G3', 'SP_E', 4),
        ('K1', 'SP_D', 3),
        ('K2', 'SP_C', 1);

    INSERT INTO @CT (NhanHD, NhanSP, SoLuong)
    SELECT Nhan, 'SP_C', 4 FROM @HD WHERE NhanHV = 'HV_B';

    INSERT INTO @HD (Nhan, NgayLapVN, MaHV, MaCN, MaNV, KenhBan, PhuongThucTT)
    SELECT CONCAT('GOI', RIGHT(CONCAT('0', g.STT), 2)), g.NgayLapVN, g.MaHV,
           CASE WHEN g.KenhBan = N'Online' THEN hv.MaCN ELSE @MaCN_Goi END,
           CASE WHEN g.KenhBan = N'Online' THEN NULL ELSE @MaNV_LeTan END,
           g.KenhBan,
           CASE WHEN g.KenhBan = N'Online' AND g.PhuongThucTT = N'TienMat' THEN N'VNPay' ELSE g.PhuongThucTT END
    FROM @HoaDonGoi g JOIN dbo.HOI_VIEN hv ON hv.MaHV = g.MaHV;

    INSERT INTO @CT (NhanHD, MaGoi, SoLuong, DonGia)
    SELECT CONCAT('GOI', RIGHT(CONCAT('0', g.STT), 2)), g.MaGoi, g.SoLuong, gd.GiaTien
    FROM @HoaDonGoi g JOIN dbo.GOI_DICH_VU gd ON gd.MaGoi = g.MaGoi;

    UPDATE p SET MaHV = h.MaHV FROM @HD p JOIN @HV h ON h.Nhan = p.NhanHV;
    UPDATE c SET MaSP = s.MaSP FROM @CT c JOIN @SP s ON s.Nhan = c.NhanSP;
    UPDATE c SET DonGia = sp.GiaBan FROM @CT c JOIN dbo.SAN_PHAM sp ON sp.MaSP = c.MaSP WHERE c.MaSP IS NOT NULL;

    UPDATE p SET TongTien = x.Tong
    FROM @HD p JOIN (SELECT NhanHD, SUM(SoLuong * DonGia) AS Tong FROM @CT GROUP BY NhanHD) x ON x.NhanHD = p.Nhan;

    UPDATE p SET MaDoi = d.MaDoi, GiamGia = dv.GiaTriGiam
    FROM @HD p JOIN @Doi d ON d.Nhan = p.NhanDoi
    JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = d.MaDoi;

    IF EXISTS (SELECT 1 FROM @HD WHERE TongTien IS NULL)
        THROW 52110, N'Co hoa don khong co dong chi tiet.', 1;

    IF EXISTS (SELECT NgayLapVN FROM @HD GROUP BY NgayLapVN HAVING COUNT(*) > 1)
        THROW 52111, N'Hai hoa don trung NgayLap. Doi gio trong @HoaDonGoi.', 1;

    IF EXISTS (
        SELECT 1 FROM @HD p
        WHERE p.KenhBan = N'TaiQuay'
          AND NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN ls
                          WHERE ls.MaNV = p.MaNV AND ls.MaCN = p.MaCN
                            AND ls.NgayBatDau <= CAST(p.NgayLapVN AS DATE)
                            AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= CAST(p.NgayLapVN AS DATE))))
    BEGIN
        SELECT @Msg = N'Nhan vien khong cong tac tai chi nhanh vao ngay lap: '
                    + STRING_AGG(CONCAT(Nhan, N' (NV ', MaNV, N', CN ', MaCN, N', ', CAST(NgayLapVN AS DATE), N')'), N'; ')
        FROM @HD p
        WHERE p.KenhBan = N'TaiQuay'
          AND NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN ls
                          WHERE ls.MaNV = p.MaNV AND ls.MaCN = p.MaCN
                            AND ls.NgayBatDau <= CAST(p.NgayLapVN AS DATE)
                            AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= CAST(p.NgayLapVN AS DATE)));
        THROW 52112, @Msg, 1;
    END;

    IF EXISTS (SELECT 1 FROM @HD p JOIN dbo.HOI_VIEN hv ON hv.MaHV = p.MaHV
               WHERE DATEADD(HOUR, -7, p.NgayLapVN) < hv.NgayDangKy)
        THROW 52113, N'Co hoa don lap truoc ngay dang ky hoi vien.', 1;

    IF EXISTS (SELECT 1 FROM @HD p JOIN @Doi d ON d.Nhan = p.NhanDoi
               WHERE d.NhanHV <> p.NhanHV OR p.NgayLapVN < d.NgayDoiVN
                  OR CAST(p.NgayLapVN AS DATE) > d.HanSuDung OR p.GiamGia > p.TongTien)
        THROW 52114, N'Ke hoach dung voucher sai chu/sai han/giam vuot tong tien.', 1;

    INSERT INTO dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
    SELECT DATEADD(HOUR, -7, NgayLapVN), MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi
    FROM @HD
    ORDER BY NgayLapVN;

    UPDATE p SET MaHD = h.MaHD
    FROM @HD p JOIN dbo.HOA_DON h ON h.NgayLap = DATEADD(HOUR, -7, p.NgayLapVN);

    INSERT INTO dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
    SELECT p.MaHD, c.MaGoi, c.MaSP, c.SoLuong, c.DonGia
    FROM @CT c JOIN @HD p ON p.Nhan = c.NhanHD
    ORDER BY p.NgayLapVN, c.NhanSP;

    ;WITH Nhap AS (
        SELECT pk.MaCN, ct.MaSP, SUM(ct.SoLuong) AS SL
        FROM dbo.PHIEU_KHO pk JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
        GROUP BY pk.MaCN, ct.MaSP
    ), Ban AS (
        SELECT h.MaCN, ct.MaSP, SUM(ct.SoLuong) AS SL
        FROM dbo.HOA_DON h JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = h.MaHD
        WHERE ct.MaSP IS NOT NULL
        GROUP BY h.MaCN, ct.MaSP
    )
    INSERT INTO dbo.TON_KHO (MaCN, MaSP, SoLuongTon)
    SELECT n.MaCN, n.MaSP, n.SL - ISNULL(b.SL, 0)
    FROM Nhap n LEFT JOIN Ban b ON b.MaCN = n.MaCN AND b.MaSP = n.MaSP;

    INSERT INTO dbo.LICH_SU_TICH_DIEM (MaTK, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian)
    SELECT tk.MaTK, N'CongDiem', CAST(FLOOR(h.ThanhTien / 1000) AS INT), h.MaHD, NULL, h.NgayLap
    FROM dbo.HOA_DON h JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = h.MaHV
    WHERE FLOOR(h.ThanhTien / 1000) > 0
    ORDER BY h.NgayLap;

    INSERT INTO dbo.LICH_SU_TICH_DIEM (MaTK, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian)
    SELECT dv.MaTK, N'TruDiem', u.DiemCanDoi, NULL, dv.MaDoi, dv.NgayDoi
    FROM dbo.DOI_VOUCHER dv JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    ORDER BY dv.NgayDoi;

    IF EXISTS (
        SELECT 1 FROM (
            SELECT SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN SoDiem ELSE -SoDiem END)
                   OVER (PARTITION BY MaTK ORDER BY ThoiGian, MaLSTD ROWS UNBOUNDED PRECEDING) AS SoDu
            FROM dbo.LICH_SU_TICH_DIEM) x
        WHERE x.SoDu < 0)
        THROW 52120, N'Co luot doi voucher khi chua du diem.', 1;

    UPDATE tk SET DiemHienTai = ISNULL(x.Diem, 0)
    FROM dbo.TAI_KHOAN_LOYALTY tk
    LEFT JOIN (SELECT MaTK, SUM(CASE WHEN LoaiBienDong = N'CongDiem' THEN SoDiem ELSE -SoDiem END) AS Diem
               FROM dbo.LICH_SU_TICH_DIEM GROUP BY MaTK) x ON x.MaTK = tk.MaTK;

    INSERT INTO dbo.CHI_TIEU_THANG_HOI_VIEN (MaHV, Nam, Thang, TongChiTieu)
    SELECT MaHV, YEAR(DATEADD(HOUR, 7, NgayLap)), MONTH(DATEADD(HOUR, 7, NgayLap)), SUM(ThanhTien)
    FROM dbo.HOA_DON
    WHERE MaHV IS NOT NULL
    GROUP BY MaHV, YEAR(DATEADD(HOUR, 7, NgayLap)), MONTH(DATEADD(HOUR, 7, NgayLap));

    -- Mô phỏng job 00:00 mỗi đêm: chi tiêu tháng hiện tại + 11 tháng trước.
    DECLARE @Dem TABLE (Ngay DATE PRIMARY KEY);
    DECLARE @DemDau DATE = (SELECT DATEADD(DAY, 1, CAST(DATEADD(HOUR, 7, MIN(NgayLap)) AS DATE)) FROM dbo.HOA_DON);

    IF @DemDau IS NOT NULL AND @DemDau <= @DemJobCuoi
    BEGIN
        ;WITH Lich AS (
            SELECT @DemDau AS Ngay
            UNION ALL
            SELECT DATEADD(DAY, 1, Ngay) FROM Lich WHERE Ngay < @DemJobCuoi
        )
        INSERT INTO @Dem (Ngay) SELECT Ngay FROM Lich OPTION (MAXRECURSION 0);

        DECLARE @HangDem TABLE (MaTK INT NOT NULL, Ngay DATE NOT NULL, MaHang INT NOT NULL, PRIMARY KEY (MaTK, Ngay));

        INSERT INTO @HangDem (MaTK, Ngay, MaHang)
        SELECT ct.MaTK, ct.Ngay, hg.MaHang
        FROM (
            SELECT tk.MaTK, d.Ngay, ISNULL(SUM(h.ThanhTien), 0) AS ChiTieu
            FROM dbo.TAI_KHOAN_LOYALTY tk
            CROSS JOIN @Dem d
            LEFT JOIN dbo.HOA_DON h
              ON h.MaHV = tk.MaHV
             AND DATEADD(HOUR, 7, h.NgayLap) >= CAST(DATEADD(MONTH, -11, DATEFROMPARTS(YEAR(d.Ngay), MONTH(d.Ngay), 1)) AS DATETIME2(0))
             AND DATEADD(HOUR, 7, h.NgayLap) <  CAST(d.Ngay AS DATETIME2(0))
            GROUP BY tk.MaTK, d.Ngay
        ) ct
        JOIN dbo.HANG_HOI_VIEN hg
          ON ct.ChiTieu >= hg.ChiTieuTu AND (hg.ChiTieuDen IS NULL OR ct.ChiTieu < hg.ChiTieuDen);

        INSERT INTO dbo.LICH_SU_THAY_DOI_HANG (MaTK, MaHangCu, MaHangMoi, NgayDoiHang)
        SELECT x.MaTK, x.HangTruoc, x.MaHang, DATEADD(HOUR, -7, CAST(x.Ngay AS DATETIME2(0)))
        FROM (
            SELECT MaTK, Ngay, MaHang,
                   LAG(MaHang, 1, @Silver) OVER (PARTITION BY MaTK ORDER BY Ngay) AS HangTruoc
            FROM @HangDem
        ) x
        WHERE x.MaHang <> x.HangTruoc
        ORDER BY x.Ngay, x.MaTK;

        UPDATE tk SET MaHang = hd.MaHang
        FROM dbo.TAI_KHOAN_LOYALTY tk JOIN @HangDem hd ON hd.MaTK = tk.MaTK AND hd.Ngay = @DemJobCuoi;
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

-- Gửi Huy: hóa đơn gói.
SELECT h.MaHD, h.MaHV, ct.MaGoi, gd.LoaiGoi, ct.SoLuong, h.MaCN, h.MaNV, h.KenhBan,
       DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN, h.ThanhTien
FROM dbo.HOA_DON h
JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = h.MaHD
JOIN dbo.GOI_DICH_VU gd ON gd.MaGoi = ct.MaGoi
ORDER BY h.NgayLap;

-- Gửi Mỹ: hóa đơn và số tiền.
SELECT h.MaHD, h.MaCN, CAST(DATEADD(HOUR, 7, h.NgayLap) AS DATE) AS NgayVN, h.KenhBan,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON c WHERE c.MaHD = h.MaHD AND c.MaGoi IS NOT NULL)
            THEN N'Goi' ELSE N'SanPham' END AS LoaiHoaDon,
       h.TongTien, h.GiamGia, h.ThanhTien
FROM dbo.HOA_DON h
ORDER BY h.MaCN, h.NgayLap;

-- Mã thật của HV_A..HV_G.
SELECT N'HV' AS Loai, h.Nhan, hv.MaHV AS Ma, tk.MaTK, hg.TenHang, tk.DiemHienTai
FROM dbo.HOI_VIEN hv
JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = hv.MaHV
JOIN dbo.HANG_HOI_VIEN hg ON hg.MaHang = tk.MaHang
CROSS APPLY (SELECT CASE hv.SDT
    WHEN '0919300001' THEN 'HV_A' WHEN '0919300002' THEN 'HV_B' WHEN '0919300003' THEN 'HV_C'
    WHEN '0919300004' THEN 'HV_D' WHEN '0919300005' THEN 'HV_E' WHEN '0919300006' THEN 'HV_F'
    WHEN '0919300007' THEN 'HV_G' END AS Nhan) h
WHERE h.Nhan IS NOT NULL
ORDER BY h.Nhan;
GO

GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @CsdlThu SYSNAME = N'$(TenCsdl)'; -- Điền đúng tên CSDL thử đang chọn.
DECLARE @MaCongA INT = 1; -- Bến Nghé.
DECLARE @MaCongB INT = 11; -- Thảo Điền.
DECLARE @MocThuUTC DATETIME2(0) = '2026-11-01T03:00:00';

IF @CsdlThu IS NULL OR @CsdlThu <> DB_NAME()
    OR DB_ID() <= 4 OR @@TRANCOUNT <> 0
    THROW 52510, N'Chọn và xác nhận tên CSDL thử. Chạy ngoài transaction khác.', 1;
IF @MaCongA IS NULL OR @MaCongB IS NULL
    THROW 52511, N'Điền mã thiết bị cổng của A và B từ Mỹ.', 1;

DECLARE @Ca TABLE (
    MaCaThu VARCHAR(25) PRIMARY KEY,
    SDT VARCHAR(15) NOT NULL UNIQUE,
    LoaiGoi NVARCHAR(20) NOT NULL,
    NgayMuaVN DATE NOT NULL,
    NgayBatDau DATE NOT NULL,
    TrangThaiGoi NVARCHAR(20) NOT NULL,
    TrangThaiThe NVARCHAR(20) NOT NULL
);
INSERT @Ca VALUES
    ('TRON_HOP_LE',      '0990000501', N'TronGoi', '20260801', '20260801', N'DangHoatDong', N'DangHoatDong'),
    ('THE_KHOA',         '0990000502', N'TronGoi', '20260801', '20260801', N'DangHoatDong', N'Khoa'),
    ('TRON_HET_HAN',     '0990000503', N'TronGoi', '20260715', '20260715', N'HetHan',       N'DangHoatDong'),
    ('TRON_CHUA_BAT_DAU','0990000504', N'TronGoi', '20261031', '20261102', N'DangHoatDong', N'DangHoatDong'),
    ('PT_A',             '0990000505', N'GoiPT',   '20261001', '20261001', N'DangHoatDong', N'DangHoatDong'),
    ('PT_B',             '0990000506', N'GoiPT',   '20261001', '20261001', N'DangHoatDong', N'DangHoatDong'),
    ('PT_HET_BUOI',      '0990000507', N'GoiPT',   '20260801', '20260801', N'DangHoatDong', N'DangHoatDong');

DECLARE @LienKet TABLE (
    MaCaThu VARCHAR(25) NOT NULL,
    MaHV INT NOT NULL,
    MaGoi INT NOT NULL,
    MaHD INT NOT NULL,
    NgayLapUTC DATETIME2(0) NOT NULL,
    ThoiHanThang INT NULL,
    SoBuoiPT INT NULL
);
DECLARE @DangKy TABLE (MaDK INT PRIMARY KEY, MaHV INT NOT NULL);

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @MaCNA INT, @MaCNB INT;
    SELECT @MaCNA = MaCN FROM dbo.THIET_BI
    WHERE MaThietBi = @MaCongA AND Loai = N'ThietBiCong' AND TrangThai = N'DangHoatDong';
    SELECT @MaCNB = MaCN FROM dbo.THIET_BI
    WHERE MaThietBi = @MaCongB AND Loai = N'ThietBiCong' AND TrangThai = N'DangHoatDong';

    IF @MaCNA IS NULL OR @MaCNB IS NULL OR @MaCNA = @MaCNB
        THROW 52512, N'Cần hai cổng hoạt động tại hai chi nhánh khác nhau.', 1;
    IF EXISTS (
        SELECT 1 FROM @Ca c
        LEFT JOIN dbo.HOI_VIEN h ON h.SDT = c.SDT AND h.MaCN = @MaCNA
        WHERE h.MaHV IS NULL
    )
        THROW 52513, N'Chưa đủ hội viên phần 1 hoặc mã cổng A sai chi nhánh.', 1;

    INSERT @LienKet
    SELECT c.MaCaThu, h.MaHV, g.MaGoi, hd.MaHD, hd.NgayLap, g.ThoiHanThang, g.SoBuoiPT
    FROM @Ca c
    JOIN dbo.HOI_VIEN h ON h.SDT = c.SDT
    JOIN dbo.GOI_DICH_VU g ON g.LoaiGoi = c.LoaiGoi
        AND ((c.LoaiGoi = N'TronGoi' AND g.TenGoi = N'T5-HUY Trọn gói 3 tháng' AND g.ThoiHanThang = 3)
          OR (c.LoaiGoi = N'GoiPT' AND g.TenGoi = N'T5-HUY PT 12 buổi' AND g.SoBuoiPT = 12))
    JOIN dbo.HOA_DON hd ON hd.MaHV = h.MaHV AND hd.MaCN = @MaCNA
        AND hd.NgayLap >= h.NgayDangKy
        AND hd.NgayLap >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), c.NgayMuaVN))
        AND hd.NgayLap < DATEADD(HOUR, 17, CONVERT(DATETIME2(0), c.NgayMuaVN))
    JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD = hd.MaHD AND ct.MaGoi = g.MaGoi
        AND ct.SoLuong = 1 AND ct.DonGia = hd.TongTien
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.CHI_TIET_HOA_DON dongKhac
        WHERE dongKhac.MaHD = hd.MaHD AND dongKhac.MaCTHD <> ct.MaCTHD
    );

    IF EXISTS (
        SELECT 1 FROM @Ca c LEFT JOIN @LienKet k ON k.MaCaThu = c.MaCaThu
        GROUP BY c.MaCaThu HAVING COUNT(k.MaHD) <> 1
    )
        THROW 52514, N'Mỗi ca cần đúng một hóa đơn một dòng gói hợp lệ của Quyên theo manifest.', 1;

    IF EXISTS (
        SELECT 1 FROM @LienKet k
        JOIN dbo.DANG_KY_GOI dk WITH (UPDLOCK, HOLDLOCK) ON dk.MaHV = k.MaHV OR dk.MaHD = k.MaHD
    ) OR EXISTS (
        SELECT 1 FROM @LienKet k
        JOIN dbo.THE_HOI_VIEN t WITH (UPDLOCK, HOLDLOCK) ON t.MaHV = k.MaHV
            OR t.MaQR = CONCAT('T5-HUY-', k.MaCaThu)
    )
        THROW 52515, N'Hội viên T5-HUY đã có đăng ký/thẻ hoặc mã QR bị trùng.', 1;

    INSERT dbo.DANG_KY_GOI (MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau,
        NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
    OUTPUT inserted.MaDK, inserted.MaHV INTO @DangKy
    SELECT k.MaHV, k.MaGoi, k.MaHD, CASE WHEN c.LoaiGoi = N'GoiPT' THEN @MaCNA END,
        k.NgayLapUTC, c.NgayBatDau, DATEADD(MONTH, k.ThoiHanThang, c.NgayBatDau),
        k.SoBuoiPT, k.SoBuoiPT, c.TrangThaiGoi
    FROM @Ca c JOIN @LienKet k ON k.MaCaThu = c.MaCaThu;

    INSERT dbo.THE_HOI_VIEN (MaHV, MaQR, NgayKichHoat, TrangThai)
    SELECT k.MaHV, CONCAT('T5-HUY-', c.MaCaThu), k.NgayLapUTC, c.TrangThaiThe
    FROM @Ca c JOIN @LienKet k ON k.MaCaThu = c.MaCaThu;

    -- Lượt vào lúc 10:00 Việt Nam; chỉ nạp lịch sử của hai hội viên có quyền lúc quét.
    INSERT dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
    SELECT k.MaHV, v.MaCN, v.MaCong,
        DATEADD(HOUR, 3, CONVERT(DATETIME2(0), v.NgayVN))
    FROM (VALUES
        ('TRON_HOP_LE', @MaCNA, @MaCongA, '20260802'),
        ('TRON_HOP_LE', @MaCNB, @MaCongB, '20260915'),
        ('TRON_HOP_LE', @MaCNA, @MaCongA, '20261024'),
        ('TRON_HOP_LE', @MaCNB, @MaCongB, '20261025'),
        ('TRON_HOP_LE', @MaCNA, @MaCongA, '20261028'),
        ('TRON_HOP_LE', @MaCNB, @MaCongB, '20261031'),
        ('TRON_HOP_LE', @MaCNA, @MaCongA, '20261101'),
        ('PT_A',        @MaCNA, @MaCongA, '20261030')
    ) v(MaCaThu, MaCN, MaCong, NgayVN)
    JOIN @LienKet k ON k.MaCaThu = v.MaCaThu;

    COMMIT TRANSACTION;

    SELECT c.MaCaThu, k.MaHV, k.MaGoi, k.MaHD, dk.MaDK, t.MaThe, t.MaQR,
        t.TrangThai AS TrangThaiThe, dk.MaCN AS MaCNQuyenPT, dk.NgayBatDau, dk.NgayHetHan,
        dk.SoBuoiTong, dk.SoBuoiConLai, dk.TrangThai AS TrangThaiGoi, @MocThuUTC AS MocThuUTC
    FROM @Ca c
    JOIN @LienKet k ON k.MaCaThu = c.MaCaThu
    JOIN @DangKy d ON d.MaHV = k.MaHV
    JOIN dbo.DANG_KY_GOI dk ON dk.MaDK = d.MaDK
    JOIN dbo.THE_HOI_VIEN t ON t.MaQR = CONCAT('T5-HUY-', c.MaCaThu)
    ORDER BY c.SDT;
    SELECT @MaCNA AS MaCNA, @MaCongA AS MaCongA, @MaCNB AS MaCNB, @MaCongB AS MaCongB;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

GO

GO
/* Task 5 — Vỹ: dữ liệu nhỏ phần danh mục PT (SQL Server 2022).
   Nhận nhân sự/chi nhánh/công tác đã có từ Mỹ; điền 4 tham số thật bên dưới.
   Chạy trên CSDL thử theo Final.sql, ngoài transaction cũ. Không tạo nhân sự,
   chi nhánh, đăng ký gói; không sửa/xóa bản ghi đã có.
   Chạy lại: dùng lại đúng bản ghi hợp lệ; dữ liệu mơ hồ/sai thì dừng để kiểm tra.
   Các bước đọc để tạo dùng UPDLOCK/HOLDLOCK trong cùng transaction.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @MaNVPT_A INT = 18;
DECLARE @MaNVPT_B INT = 36;
DECLARE @MaCN INT = 1;
DECLARE @NgayTap DATE = '20261112'; -- Ngày nghiệp vụ đã thống nhất với bộ dữ liệu nhóm.

IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb') OR @@TRANCOUNT <> 0
    THROW 53200, N'Chọn CSDL thử và kết thúc transaction cũ trước khi nạp danh mục PT.', 1;
IF @MaNVPT_A IS NULL OR @MaNVPT_B IS NULL OR @MaCN IS NULL OR @NgayTap IS NULL
    THROW 53201, N'Điền hai mã nhân sự PT, chi nhánh và ngày tập thật từ bộ dữ liệu nhóm.', 1;
IF @MaNVPT_A = @MaNVPT_B
    THROW 53202, N'Hai nhân sự PT_A và PT_B phải khác nhau.', 1;

DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
DECLARE @PT TABLE (Nhan NCHAR(1) NOT NULL, MaNV INT PRIMARY KEY);
INSERT INTO @PT (Nhan, MaNV) VALUES (N'A', @MaNVPT_A), (N'B', @MaNVPT_B);
DECLARE @HLVMoi TABLE (MaHLV INT PRIMARY KEY);
DECLARE @MaCa17 INT, @MaCa18 INT,
        @Ca17Moi BIT = 0, @Ca18Moi BIT = 0,
        @GioMoCua TIME(0), @GioDongCua TIME(0);

BEGIN TRY
    BEGIN TRANSACTION;
    IF (SELECT COUNT_BIG(*) FROM dbo.NHAN_SU WITH (UPDLOCK, HOLDLOCK)
        WHERE MaNV IN (@MaNVPT_A, @MaNVPT_B)) <> 2
        THROW 53204, N'Chưa có đủ hai nhân sự được chọn; nhận mã từ phần Mỹ trước.', 1;
    -- Mã nhân sự/công tác hợp lệ chưa đủ: chỉ chức vụ PT mới được có hồ sơ HLV.
    -- Tra tên danh mục theo MaChucVu, không cố định mã chức vụ là 3.
    IF EXISTS
    (
        SELECT 1 FROM @PT p
        JOIN dbo.NHAN_SU ns WITH (UPDLOCK, HOLDLOCK) ON ns.MaNV = p.MaNV
        LEFT JOIN dbo.CHUC_VU cv WITH (HOLDLOCK) ON cv.MaChucVu = ns.MaChucVu
        WHERE cv.MaChucVu IS NULL OR cv.TenCV <> N'PT'
    )
        THROW 53215, N'Nhân sự được chọn phải có chức vụ PT trong CHUC_VU; không tạo/tái dùng HLV cho chức vụ khác.', 1;
    IF EXISTS (SELECT 1 FROM dbo.NHAN_SU WITH (UPDLOCK, HOLDLOCK)
               WHERE MaNV IN (@MaNVPT_A, @MaNVPT_B) AND NgayVaoLam > @NgayTap)
        THROW 53205, N'Ngày tập không được trước ngày vào làm của nhân sự PT.', 1;
    SELECT @GioMoCua = GioMoCua, @GioDongCua = GioDongCua
    FROM dbo.CHI_NHANH WITH (UPDLOCK, HOLDLOCK) WHERE MaCN = @MaCN;
    IF @GioMoCua IS NULL
        THROW 53206, N'Chi nhánh chưa tồn tại; nhận mã từ phần Mỹ trước.', 1;
    -- Hai ca cố định 17–18 và 18–19: mỗi ca 3.600 giây, nằm trong 06–21.
    IF @GioMoCua > CONVERT(TIME(0), '17:00:00') OR @GioDongCua < CONVERT(TIME(0), '19:00:00')
        THROW 53207, N'Giờ mở cửa chi nhánh không bao phủ hai ca 17–18 và 18–19.', 1;
    IF EXISTS
    (
        SELECT p.MaNV FROM @PT p
        LEFT JOIN dbo.LICH_SU_DIEU_CHUYEN dc WITH (UPDLOCK, HOLDLOCK)
          ON dc.MaNV = p.MaNV AND dc.NgayBatDau <= @NgayTap
         AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap)
        GROUP BY p.MaNV
        HAVING COUNT_BIG(dc.MaDieuChuyen) <> 1 OR MIN(dc.MaCN) <> @MaCN
    )
        THROW 53208, N'Mỗi PT cần đúng một công tác bao phủ ngày tập và thuộc chi nhánh được chọn.', 1;
    -- Kiểm tra lịch sử tại ngày tập, không lấy MaCN_HienTai thay cho lịch sử.
    IF EXISTS (SELECT 1 FROM dbo.KY_THUAT_VIEN WITH (UPDLOCK, HOLDLOCK)
               WHERE MaKTV IN (@MaNVPT_A, @MaNVPT_B))
        THROW 53209, N'Nhân sự được chọn đang có hồ sơ KTV; PT và KTV phải tách biệt.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHLV IN (@MaNVPT_A, @MaNVPT_B)
          AND (TrangThai <> N'DangLamViec' OR TrangThai IS NULL
               OR HangHLV NOT IN (N'Junior', N'Senior', N'Master') OR HangHLV IS NULL)
    )
        THROW 53210, N'Hồ sơ HLV đã có nhưng không hoạt động/hạng không hợp lệ; script không sửa đè.', 1;
    INSERT INTO dbo.HUAN_LUYEN_VIEN (MaHLV, HangHLV, TrangThai)
    OUTPUT inserted.MaHLV INTO @HLVMoi (MaHLV)
    SELECT p.MaNV, N'Junior', N'DangLamViec' FROM @PT p
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN h WITH (UPDLOCK, HOLDLOCK)
                      WHERE h.MaHLV = p.MaNV);

    IF EXISTS
    (
        SELECT GioBatDau, GioKetThuc FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
        WHERE (GioBatDau = CONVERT(TIME(0), '17:00:00') AND GioKetThuc = CONVERT(TIME(0), '18:00:00'))
           OR (GioBatDau = CONVERT(TIME(0), '18:00:00') AND GioKetThuc = CONVERT(TIME(0), '19:00:00'))
        GROUP BY GioBatDau, GioKetThuc HAVING COUNT_BIG(*) > 1
    )
        THROW 53213, N'Có nhiều mã cho cùng ca 17–18 hoặc 18–19; script không tự chọn một mã.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
        WHERE GioBatDau < CONVERT(TIME(0), '19:00:00') AND GioKetThuc > CONVERT(TIME(0), '17:00:00')
          AND NOT ((GioBatDau = CONVERT(TIME(0), '17:00:00') AND GioKetThuc = CONVERT(TIME(0), '18:00:00'))
                OR (GioBatDau = CONVERT(TIME(0), '18:00:00') AND GioKetThuc = CONVERT(TIME(0), '19:00:00')))
    )
        THROW 53214, N'Có ca khác chồng giờ với hai ca dự kiến; không tự sửa danh mục ca dùng chung.', 1;
    SELECT @MaCa17 = MaCa FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
    WHERE GioBatDau = CONVERT(TIME(0), '17:00:00') AND GioKetThuc = CONVERT(TIME(0), '18:00:00');
    SELECT @MaCa18 = MaCa FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
    WHERE GioBatDau = CONVERT(TIME(0), '18:00:00') AND GioKetThuc = CONVERT(TIME(0), '19:00:00');
    IF @MaCa17 IS NULL
    BEGIN
        INSERT INTO dbo.CA_DAY (TenCa, GioBatDau, GioKetThuc)
        VALUES (N'Task 5 - 17:00-18:00', '17:00:00', '18:00:00');
        SET @MaCa17 = CONVERT(INT, SCOPE_IDENTITY());
        SET @Ca17Moi = 1;
    END;
    IF @MaCa18 IS NULL
    BEGIN
        INSERT INTO dbo.CA_DAY (TenCa, GioBatDau, GioKetThuc)
        VALUES (N'Task 5 - 18:00-19:00', '18:00:00', '19:00:00');
        SET @MaCa18 = CONVERT(INT, SCOPE_IDENTITY());
        SET @Ca18Moi = 1;
    END;
    COMMIT TRANSACTION;

    -- Lưu Results làm đầu vào thật cho bước lịch PT; không suy mã bằng MAX/1/2.
    SELECT @MaCN AS MaCN, @NgayTap AS NgayTap, @MaNVPT_A AS MaHLV_A, @MaNVPT_B AS MaHLV_B,
           @MaCa17 AS MaCa_17, @MaCa18 AS MaCa_18,
           @NgayVN AS NgayNhapVN;
    SELECT N'HUAN_LUYEN_VIEN' AS Bang, COUNT(*) AS SoDongThem, 2 - COUNT(*) AS SoDongTaiDung FROM @HLVMoi
    UNION ALL SELECT N'CA_DAY', CONVERT(INT, @Ca17Moi) + CONVERT(INT, @Ca18Moi),
                     2 - CONVERT(INT, @Ca17Moi) - CONVERT(INT, @Ca18Moi);
    SELECT p.Nhan, h.MaHLV, ns.HoTen, ns.MaChucVu, cv.TenCV, h.HangHLV, h.TrangThai,
           ns.MaCN_HienTai, dc.MaCN AS MaCNCongTacTaiNgayTap, dc.NgayBatDau, dc.NgayKetThuc
    FROM @PT p JOIN dbo.HUAN_LUYEN_VIEN h ON h.MaHLV = p.MaNV
    JOIN dbo.NHAN_SU ns ON ns.MaNV = p.MaNV
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN dc ON dc.MaNV = p.MaNV AND dc.NgayBatDau <= @NgayTap
      AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap)
    ORDER BY p.Nhan;
    SELECT MaCa, TenCa, GioBatDau, GioKetThuc FROM dbo.CA_DAY
    WHERE MaCa IN (@MaCa17, @MaCa18) ORDER BY GioBatDau;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

GO

GO
/* Task 5 — Vỹ: tạo bộ lịch PT tối thiểu sau khi có đăng ký của Huy.
   Chạy task5-pt-danh-muc.sql trước, nhận mã ca/PT từ Results của file đó.
   Nhận MaHV/MaDK thật từ Huy; không mặc định các mã bằng 1 hoặc 2.
   Bộ đầu: CA17 trống; CA18 có 1 DaDat của HV_B/DK_B với PT_A.
   Không tạo buổi hoàn thành/InBody/đánh giá/hoa hồng, không đổi số buổi.
   Chạy lại chỉ tái dùng đúng lịch DaDat phù hợp; không tự reset lịch đã dùng.
*/
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;

DECLARE @MaCN INT = 1;
DECLARE @MaHLV_A INT = 18;
DECLARE @MaHLV_B INT = 36;
DECLARE @MaHV_A INT = 1;
DECLARE @MaHV_B INT = 2;
DECLARE @MaDK_A INT = 5;
DECLARE @MaDK_B INT = 6;
DECLARE @NgayTap DATE = '20261112';
DECLARE @MaCa17 INT = 1;
DECLARE @MaCa18 INT = 2;

IF @MaCN IS NULL OR @MaHLV_A IS NULL OR @MaHLV_B IS NULL
    OR @MaHV_A IS NULL OR @MaHV_B IS NULL OR @MaDK_A IS NULL OR @MaDK_B IS NULL
    OR @NgayTap IS NULL OR @MaCa17 IS NULL OR @MaCa18 IS NULL
    THROW 54100, N'Điền đủ mã Mỹ/Huy và mã ca từ bước danh mục trước khi nạp lịch.', 1;
IF @MaHLV_A = @MaHLV_B OR @MaHV_A = @MaHV_B OR @MaDK_A = @MaDK_B OR @MaCa17 = @MaCa18
    THROW 54101, N'Bộ thử cần hai PT, hai hội viên, hai đăng ký và hai ca khác nhau.', 1;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb') OR @@TRANCOUNT <> 0
    THROW 54102, N'Chọn CSDL thử đã ghép schema; không chạy trong transaction đang mở.', 1;

DECLARE @MaLichSeed INT = NULL, @SoLichKhop BIGINT, @SoDongThem INT = 0;
DECLARE @ConLaiA INT, @ConLaiB INT, @DaDatA BIGINT, @DaDatB BIGINT;
BEGIN TRY
    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WITH (HOLDLOCK) WHERE MaCN = @MaCN)
        THROW 54103, N'Chi nhánh không tồn tại.', 1;
    IF EXISTS
    (
        SELECT 1 FROM (VALUES (@MaHLV_A), (@MaHLV_B)) p(MaHLV)
        LEFT JOIN dbo.HUAN_LUYEN_VIEN h WITH (UPDLOCK, HOLDLOCK) ON h.MaHLV = p.MaHLV
        LEFT JOIN dbo.NHAN_SU n WITH (HOLDLOCK) ON n.MaNV = p.MaHLV
        LEFT JOIN dbo.CHUC_VU cv WITH (HOLDLOCK) ON cv.MaChucVu = n.MaChucVu
        WHERE h.MaHLV IS NULL OR n.MaNV IS NULL OR h.TrangThai <> N'DangLamViec'
            OR n.NgayVaoLam > @NgayTap OR cv.MaChucVu IS NULL OR cv.TenCV <> N'PT'
    )
        THROW 54104, N'Hai PT phải có nhân sự chức vụ PT, hồ sơ HLV DangLamViec và đã vào làm.', 1;
    IF EXISTS
    (
        SELECT 1 FROM (VALUES (@MaHLV_A), (@MaHLV_B)) p(MaHLV)
        CROSS APPLY
        (
            SELECT COUNT_BIG(*) AS Tong,
                   COUNT_BIG(CASE WHEN dc.MaCN = @MaCN THEN 1 END) AS DungCN
            FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH (HOLDLOCK)
            WHERE dc.MaNV = p.MaHLV AND dc.NgayBatDau <= @NgayTap
              AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap)
        ) c
        WHERE c.Tong <> 1 OR c.DungCN <> 1
    )
        THROW 54105, N'Công tác tại ngày tập phải duy nhất và đúng chi nhánh cho cả hai PT.', 1;

    -- Lấy ca theo mã được bàn giao; không chọn TOP hoặc suy mã từ tên.
    IF NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
        WHERE MaCa = @MaCa17 AND GioBatDau = CONVERT(TIME(0), '17:00')
            AND GioKetThuc = CONVERT(TIME(0), '18:00'))
        OR NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
        WHERE MaCa = @MaCa18 AND GioBatDau = CONVERT(TIME(0), '18:00')
            AND GioKetThuc = CONVERT(TIME(0), '19:00'))
        THROW 54106, N'Mã ca phải đúng 17–18 và 18–19 giờ từ bước danh mục.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.CA_DAY c WITH (HOLDLOCK)
        JOIN dbo.CA_DAY chon ON chon.MaCa IN (@MaCa17, @MaCa18)
        WHERE c.MaCa <> chon.MaCa AND c.GioBatDau < chon.GioKetThuc
            AND c.GioKetThuc > chon.GioBatDau
    )
        THROW 54107, N'Danh mục ca đang có ca trùng/chồng giờ với ca được chọn.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN
        AND GioMoCua <= CONVERT(TIME(0), '17:00') AND GioDongCua >= CONVERT(TIME(0), '19:00'))
        THROW 54108, N'Chi nhánh phải mở cửa trong cả hai ca 17–19 giờ.', 1;

    IF EXISTS
    (
        SELECT 1 FROM (VALUES (@MaHV_A, @MaDK_A), (@MaHV_B, @MaDK_B)) i(MaHV, MaDK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (HOLDLOCK) ON hv.MaHV = i.MaHV
        LEFT JOIN dbo.DANG_KY_GOI dk WITH (UPDLOCK, HOLDLOCK) ON dk.MaDK = i.MaDK
        LEFT JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = dk.MaGoi
        LEFT JOIN dbo.HOA_DON hd WITH (HOLDLOCK) ON hd.MaHD = dk.MaHD
        WHERE hv.MaHV IS NULL OR dk.MaDK IS NULL OR g.MaGoi IS NULL OR hd.MaHD IS NULL
           OR dk.MaHV <> i.MaHV OR dk.MaCN IS NULL OR dk.MaCN <> @MaCN
           OR g.LoaiGoi <> N'GoiPT' OR dk.TrangThai <> N'DangHoatDong'
           OR dk.NgayBatDau > @NgayTap OR dk.NgayHetHan IS NOT NULL
           OR dk.SoBuoiTong IS NULL OR dk.SoBuoiTong <= 0 OR dk.SoBuoiConLai IS NULL
           OR dk.SoBuoiConLai < 0 OR dk.SoBuoiConLai > dk.SoBuoiTong
           OR g.SoBuoiPT IS NULL OR dk.SoBuoiTong <> g.SoBuoiPT
           OR hd.MaHV IS NULL OR hd.MaHV <> i.MaHV OR hd.MaCN <> @MaCN
    )
        THROW 54109, N'Đăng ký/hóa đơn PT phải đúng chủ, chi nhánh, loại, ngày, trạng thái và quyền lợi.', 1;
    -- KB6 lấy đúng giá bán qua (MaHD, MaGoi). EXISTS không chặn nguồn bị trùng.
    -- Kiểm cả hai đăng ký và giữ khóa nguồn đến khi kết thúc transaction nạp lịch.
    IF EXISTS
    (
        SELECT 1 FROM dbo.DANG_KY_GOI dk
        CROSS APPLY
        (
            SELECT COUNT_BIG(*) AS SoDongGia
            FROM dbo.CHI_TIET_HOA_DON ct WITH (UPDLOCK, HOLDLOCK)
            WHERE ct.MaHD = dk.MaHD AND ct.MaGoi = dk.MaGoi
        ) gia
        WHERE dk.MaDK IN (@MaDK_A, @MaDK_B) AND gia.SoDongGia <> 1
    )
        THROW 54118, N'Mỗi đăng ký PT cần đúng một dòng CHI_TIET_HOA_DON theo (MaHD, MaGoi); nguồn đang thiếu hoặc trùng, cần đối soát với Huy/Quyên.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.DANG_KY_GOI dk
        CROSS APPLY (SELECT COUNT_BIG(*) AS SoDaXong FROM dbo.LICH_HEN_PT lh WITH (HOLDLOCK)
            WHERE lh.MaDK = dk.MaDK AND lh.TrangThai = N'HoanThanh') c
        WHERE dk.MaDK IN (@MaDK_A, @MaDK_B)
          AND CONVERT(BIGINT, dk.SoBuoiConLai) <> CONVERT(BIGINT, dk.SoBuoiTong) - c.SoDaXong
    )
        THROW 54110, N'Số buổi nguồn chưa khớp lịch hoàn thành; phối hợp Huy đối soát, không tự sửa bộ đếm.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.LICH_HEN_PT lh WITH (HOLDLOCK)
        WHERE lh.MaDK IN (@MaDK_A, @MaDK_B)
          AND ((lh.TrangThai = N'HoanThanh' AND NOT EXISTS
                (SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP bt WHERE bt.MaLichHen = lh.MaLichHen))
            OR (lh.TrangThai <> N'HoanThanh' AND EXISTS
                (SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP bt WHERE bt.MaLichHen = lh.MaLichHen)))
    )
        THROW 54111, N'Lịch/chi tiết nguồn không khớp trạng thái; không nạp bộ lỗi cô lập vào dữ liệu chung.', 1;

    SELECT @ConLaiA = SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK_A;
    SELECT @ConLaiB = SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK_B;
    SELECT @DaDatA = COUNT_BIG(*) FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDK_A AND TrangThai = N'DaDat';
    SELECT @DaDatB = COUNT_BIG(*) FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDK_B AND TrangThai = N'DaDat';

    -- Khóa tự nhiên đủ các mã của bộ thử; lịch đã hủy/xong không được reset về DaDat.
    SELECT @SoLichKhop = COUNT_BIG(*), @MaLichSeed = MIN(MaLichHen)
    FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
    WHERE MaHV = @MaHV_B AND MaHLV = @MaHLV_A AND MaDK = @MaDK_B
        AND MaCN = @MaCN AND NgayTap = @NgayTap AND MaCa = @MaCa18;
    IF @SoLichKhop > 1
        THROW 54112, N'Có nhiều lịch cùng bộ mã thử; chọn bộ dữ liệu/ngày khác đã thống nhất.', 1;
    IF @SoLichKhop = 1 AND NOT EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT
        WHERE MaLichHen = @MaLichSeed AND TrangThai = N'DaDat' AND ThoiDiemHuy IS NULL)
        THROW 54113, N'Lịch bộ thử đã hủy/hoàn thành; không tự xóa hoặc đổi trạng thái để chạy lại.', 1;
    IF EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE NgayTap = @NgayTap AND MaCa = @MaCa17 AND TrangThai <> N'DaHuy'
          AND (MaHLV IN (@MaHLV_A, @MaHLV_B) OR MaHV IN (@MaHV_A, @MaHV_B)))
        THROW 54114, N'Ca 17 phải trống cho hai PT/hội viên của bộ thử; không ghi đè lịch hiện có.', 1;
    IF EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE NgayTap = @NgayTap AND MaCa = @MaCa18 AND TrangThai <> N'DaHuy'
          AND (MaHLV IN (@MaHLV_A, @MaHLV_B) OR MaHV IN (@MaHV_A, @MaHV_B))
          AND (@MaLichSeed IS NULL OR MaLichHen <> @MaLichSeed))
        THROW 54115, N'Ca 18 đã có lịch khác của PT/hội viên bộ thử; không tự thay lịch của nhóm.', 1;
    IF CONVERT(BIGINT, @ConLaiA) - @DaDatA < 1
        OR CONVERT(BIGINT, @ConLaiB) - @DaDatB - CASE WHEN @MaLichSeed IS NULL THEN 1 ELSE 0 END < 1
        THROW 54116, N'Cần A còn buổi để đặt và B còn buổi khả dụng SAU lịch seed để thử trùng hội viên riêng.', 1;

    IF @MaLichSeed IS NULL
    BEGIN
        INSERT dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
        VALUES (@MaHV_B, @MaHLV_A, @MaDK_B, @MaCa18, @MaCN, @NgayTap, N'DaDat');
        SET @MaLichSeed = CONVERT(INT, SCOPE_IDENTITY());
        SET @SoDongThem = 1;
    END;
    IF EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI
        WHERE (MaDK = @MaDK_A AND SoBuoiConLai <> @ConLaiA)
           OR (MaDK = @MaDK_B AND SoBuoiConLai <> @ConLaiB))
        THROW 54117, N'Phát hiện bộ đếm bị đổi khi nạp lịch; rollback để kiểm tra cơ chế cập nhật.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

-- Bàn giao mã thật; các kết quả sau COMMIT chỉ là trạng thái đọc hiện tại.
SELECT DB_NAME() AS CSDL, @NgayTap AS NgayTap, @MaCN AS MaCN,
       @MaHLV_A AS MaHLV_A, @MaHLV_B AS MaHLV_B,
       @MaHV_A AS MaHV_A, @MaDK_A AS MaDK_A, @MaHV_B AS MaHV_B, @MaDK_B AS MaDK_B,
       @MaCa17 AS MaCa17, @MaCa18 AS MaCa18, @MaLichSeed AS MaLichHenBan,
       @SoDongThem AS SoLichThemMoi, 1 - @SoDongThem AS SoLichTaiDung;
SELECT dk.MaDK, dk.MaHV, dk.SoBuoiTong, dk.SoBuoiConLai,
       CASE WHEN dk.MaDK = @MaDK_A THEN @ConLaiA ELSE @ConLaiB END AS SoBuoiTruocNap,
       dat.SoDaDat, CONVERT(BIGINT, dk.SoBuoiConLai) - dat.SoDaDat AS SoBuoiKhaDung
FROM dbo.DANG_KY_GOI dk
CROSS APPLY (SELECT COUNT_BIG(*) AS SoDaDat FROM dbo.LICH_HEN_PT lh
    WHERE lh.MaDK = dk.MaDK AND lh.TrangThai = N'DaDat') dat
WHERE dk.MaDK IN (@MaDK_A, @MaDK_B) ORDER BY dk.MaDK;
SELECT N'DAT_THANH_CONG' AS TinhHuong, @MaHV_A AS MaHV, @MaDK_A AS MaDK,
       @MaHLV_A AS MaHLV, @MaCN AS MaCN, @NgayTap AS NgayTap, @MaCa17 AS MaCa
UNION ALL
SELECT N'TRUNG_PT', @MaHV_A, @MaDK_A, @MaHLV_A, @MaCN, @NgayTap, @MaCa18
UNION ALL
SELECT N'TRUNG_HOI_VIEN', @MaHV_B, @MaDK_B, @MaHLV_B, @MaCN, @NgayTap, @MaCa18;

GO
GO
EXEC sys.sp_addextendedproperty @name=N'FitLifeGoiBanGiao',@value=N'20261208';
GO
