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
