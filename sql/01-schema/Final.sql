use master 
go

CREATE DATABASE FitLifeHubDB
GO

USE FitLifeHubDB;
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

    CONSTRAINT PK_DOI_VOUCHER PRIMARY KEY (MaDoi)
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
    Task 1 - Huy: Hoi vien, Goi dich vu, Check-in va Spa (8 bang).
    Dich: SQL Server 2022; schema dbo.

    Chon CSDL thu/nghiep vu truoc khi chay. File nay khong tao CSDL.
    Chay mot lan tren CSDL chua co 8 bang nay; khong tu xoa/ghi de bang cu.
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
    -- Partition theo thang se lam rieng o sql/03-partition/ khi do truoc/sau.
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

    CREATE TABLE dbo.CHUYEN_MON
    (
        MaChuyenMon INT IDENTITY(1,1) NOT NULL,
        TenChuyenMon NVARCHAR(100) NOT NULL,
        LoaiChuyenMon NVARCHAR(50) NOT NULL,

        CONSTRAINT PK_CHUYEN_MON PRIMARY KEY (MaChuyenMon)
    );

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

    CREATE TABLE dbo.HLV_CHUYEN_MON
    (
        MaHLV INT NOT NULL,
        MaChuyenMon INT NOT NULL,
        -- Giữ NULL theo từ điển 4.1.2; BR-PT07 còn yêu cầu bắt buộc.
        ChungChi NVARCHAR(150) NULL,
        NgayCap DATE NULL,

        CONSTRAINT PK_HLV_CHUYEN_MON PRIMARY KEY (MaHLV, MaChuyenMon)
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

    ALTER TABLE dbo.HLV_CHUYEN_MON WITH CHECK
        ADD CONSTRAINT FK_HLV_CHUYEN_MON_HUAN_LUYEN_VIEN
        FOREIGN KEY (MaHLV) REFERENCES dbo.HUAN_LUYEN_VIEN (MaHLV);

    ALTER TABLE dbo.HLV_CHUYEN_MON WITH CHECK
        ADD CONSTRAINT FK_HLV_CHUYEN_MON_CHUYEN_MON
        FOREIGN KEY (MaChuyenMon) REFERENCES dbo.CHUYEN_MON (MaChuyenMon);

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