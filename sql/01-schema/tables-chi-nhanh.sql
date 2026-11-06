USE FitLifeHubDB;
GO

CREATE TABLE CHUC_VU (
    MaChucVu        INT IDENTITY(1,1)   NOT NULL,
    TenCV           NVARCHAR(50)        NOT NULL,
    HeSoLuong       DECIMAL(5,2)        NOT NULL,

    CONSTRAINT PK_CHUC_VU PRIMARY KEY (MaChucVu),
    CONSTRAINT UQ_CHUC_VU_TenCV UNIQUE (TenCV),
    CONSTRAINT DF_CHUC_VU_HeSoLuong DEFAULT 1.0 FOR HeSoLuong,
    CONSTRAINT CK_CHUC_VU_HeSoLuong CHECK (HeSoLuong > 0)
);
GO

CREATE TABLE CHI_NHANH (
    MaCN            INT IDENTITY(1,1)   NOT NULL,
    TenCN           NVARCHAR(100)       NOT NULL,
    DiaChi          NVARCHAR(255)       NOT NULL,
    Sdt             VARCHAR(15)         NOT NULL,
    GioMoCua        TIME(0)             NOT NULL,
    GioDongCua      TIME(0)             NOT NULL,
    SucChua         INT                 NOT NULL,
    TrangThai       NVARCHAR(20)        NOT NULL,

    CONSTRAINT PK_CHI_NHANH PRIMARY KEY (MaCN),
    CONSTRAINT DF_CHI_NHANH_GioMoCua DEFAULT '06:00' FOR GioMoCua,
    CONSTRAINT DF_CHI_NHANH_GioDongCua DEFAULT '22:00' FOR GioDongCua,
    CONSTRAINT DF_CHI_NHANH_SucChua DEFAULT 600 FOR SucChua,
    CONSTRAINT DF_CHI_NHANH_TrangThai DEFAULT N'HoatDong' FOR TrangThai,
    CONSTRAINT CK_CHI_NHANH_SucChua CHECK (SucChua > 0),
    CONSTRAINT CK_CHI_NHANH_GioVung CHECK (GioDongCua > GioMoCua)
);
GO

CREATE TABLE DICH_VU_CHI_NHANH (
    MaDVCN          INT IDENTITY(1,1)   NOT NULL,
    MaCN            INT                 NOT NULL,
    TenDichVu       NVARCHAR(100)       NOT NULL,
    TrangThai       NVARCHAR(20)        NOT NULL,

    CONSTRAINT PK_DICH_VU_CHI_NHANH PRIMARY KEY (MaDVCN),
    CONSTRAINT DF_DICH_VU_CHI_NHANH_TrangThai DEFAULT N'HoatDong' FOR TrangThai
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
    TrangThai       NVARCHAR(20)        NOT NULL,

    CONSTRAINT PK_CHINH_SACH_HOA_HONG PRIMARY KEY (MaChinhSach),
    CONSTRAINT DF_CHINH_SACH_HOA_HONG_TrangThai DEFAULT N'HieuLuc' FOR TrangThai,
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
    ThoiGianGhiNhan DATETIME2(0)        NOT NULL,

    CONSTRAINT PK_HOA_HONG_BUOI_TAP PRIMARY KEY (MaHoaHong),
    CONSTRAINT UQ_HOA_HONG_BUOI_TAP_MaBuoiTap UNIQUE (MaBuoiTap),
    CONSTRAINT DF_HOA_HONG_BUOI_TAP_ThoiGianGhiNhan DEFAULT GETDATE() FOR ThoiGianGhiNhan,
    CONSTRAINT CK_HOA_HONG_BUOI_TAP_SoTien CHECK (SoTienHoaHong >= 0)
);
GO

CREATE TABLE TONG_HOP_DOANH_THU_NGAY (
    MaTongHopDT     INT IDENTITY(1,1)   NOT NULL,
    MaCN            INT                 NOT NULL,
    Ngay            DATE                NOT NULL,
    TongDoanhThu    DECIMAL(18,2)       NOT NULL,
    SoHoaDon        INT                 NOT NULL,
    NgayCapNhatCuoi DATETIME2(0)        NOT NULL,

    CONSTRAINT PK_TONG_HOP_DOANH_THU_NGAY PRIMARY KEY (MaTongHopDT),
    CONSTRAINT UQ_TONG_HOP_DOANH_THU_NGAY_CN_Ngay UNIQUE (MaCN, Ngay),
    CONSTRAINT DF_TONG_HOP_DOANH_THU_NGAY_TongDoanhThu DEFAULT 0 FOR TongDoanhThu,
    CONSTRAINT DF_TONG_HOP_DOANH_THU_NGAY_SoHoaDon DEFAULT 0 FOR SoHoaDon,
    CONSTRAINT DF_TONG_HOP_DOANH_THU_NGAY_NgayCapNhat DEFAULT GETDATE() FOR NgayCapNhatCuoi,
    CONSTRAINT CK_TONG_HOP_DOANH_THU_NGAY_TongDoanhThu CHECK (TongDoanhThu >= 0),
    CONSTRAINT CK_TONG_HOP_DOANH_THU_NGAY_SoHoaDon CHECK (SoHoaDon >= 0)
);
GO

CREATE TABLE TONG_HOP_CHECKIN_GIO (
    MaTongHopCI     INT IDENTITY(1,1)   NOT NULL,
    MaCN            INT                 NOT NULL,
    Ngay            DATE                NOT NULL,
    KhungGio        INT                 NOT NULL, -- Từ 0 đến 23 đại diện cho giờ trong ngày
    SoLuotCheckIn   INT                 NOT NULL,
    NgayCapNhatCuoi DATETIME2(0)        NOT NULL,

    CONSTRAINT PK_TONG_HOP_CHECKIN_GIO PRIMARY KEY (MaTongHopCI),
    CONSTRAINT UQ_TONG_HOP_CHECKIN_GIO_CN_Ngay_Gio UNIQUE (MaCN, Ngay, KhungGio),
    CONSTRAINT DF_TONG_HOP_CHECKIN_GIO_SoLuot DEFAULT 0 FOR SoLuotCheckIn,
    CONSTRAINT DF_TONG_HOP_CHECKIN_GIO_NgayCapNhat DEFAULT GETDATE() FOR NgayCapNhatCuoi,
    CONSTRAINT CK_TONG_HOP_CHECKIN_GIO_KhungGio CHECK (KhungGio BETWEEN 0 AND 23),
    CONSTRAINT CK_TONG_HOP_CHECKIN_GIO_SoLuot CHECK (SoLuotCheckIn >= 0)
);
GO