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
