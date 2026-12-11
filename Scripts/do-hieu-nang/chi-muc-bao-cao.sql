:ON ERROR EXIT
-- FitLife Hub: Phương án chỉ mục A/B; chỉ chạy trên CSDL thử. SQL Server 2022, UTF-8.
USE [$(TenCsdl)];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO
IF DB_ID() <= 4 OR NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'FitLifeGoiBanGiao' AND value=N'20261208')
 THROW 61001,N'Chọn đúng CSDL đã cài bằng file 01 của bộ bàn giao.',1;
GO
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;

IF @@TRANCOUNT <> 0
BEGIN
    RAISERROR(N'Chạy script A/B ngoài transaction của bên gọi.', 16, 1);
    RETURN;
END;

SET IMPLICIT_TRANSACTIONS OFF;
SET XACT_ABORT ON;

-- THAM SỐ ĐIỀU KHIỂN (Sửa trong bản sao khi chạy đo A/B)
DECLARE @HanhDong NVARCHAR(20) = N'KIEM_TRA';   -- KIEM_TRA | AP_DUNG_B | KHOI_PHUC_A
DECLARE @GoiB NVARCHAR(30)     = N'KB8_FULL';   -- INDEX_KB4 | INDEX_KB5 | INDEX_KB8 | INDEX_ALL | PARTITION_THANG | COLUMNSTORE_KB8 | KB8_FULL | ALL
DECLARE @XacNhanCSDL SYSNAME   = NULL;          -- Điền đúng DB_NAME() khi AP_DUNG_B hoặc KHOI_PHUC_A

-- KIỂM TRA ĐẦU VÀO & BẢO VỆ MÔI TRƯỜNG
IF @HanhDong IS NULL OR @HanhDong NOT IN (N'KIEM_TRA', N'AP_DUNG_B', N'KHOI_PHUC_A')
    THROW 58800, N'@HanhDong phải là KIEM_TRA, AP_DUNG_B hoặc KHOI_PHUC_A.', 1;

IF @GoiB IS NULL OR @GoiB NOT IN (
    N'INDEX_KB4', N'INDEX_KB5', N'INDEX_KB8', N'INDEX_ALL',
    N'PARTITION_THANG', N'COLUMNSTORE_KB8', N'KB8_FULL', N'ALL'
)
    THROW 58801, N'@GoiB không hợp lệ.', 1;

IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    OR OBJECT_ID(N'dbo.HOA_DON', N'U') IS NULL
    THROW 58802, N'Chọn CSDL thử hợp lệ có dbo.HOA_DON (không chạy trên master/model/msdb/tempdb).', 1;

IF @HanhDong <> N'KIEM_TRA' AND (@XacNhanCSDL IS NULL OR @XacNhanCSDL <> DB_NAME())
    THROW 58803, N'Điền đúng DB_NAME() vào @XacNhanCSDL trước khi thay đổi index/partition/columnstore.', 1;

-- Kiểm tra các ràng buộc nền bắt buộc phải còn nguyên (không xóa UQ_HOA_DON_MaDoi)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'dbo.HOA_DON') AND name = N'UQ_HOA_DON_MaDoi' AND is_unique = 1
)
    THROW 58804, N'Thiếu unique filtered index nền UQ_HOA_DON_MaDoi trên dbo.HOA_DON.', 1;

DECLARE
    @CanKB4 BIT = CASE WHEN @GoiB IN (N'INDEX_KB4', N'INDEX_ALL', N'ALL') THEN 1 ELSE 0 END,
    @CanKB5 BIT = CASE WHEN @GoiB IN (N'INDEX_KB5', N'INDEX_ALL', N'ALL') THEN 1 ELSE 0 END,
    @CanKB8Idx BIT = CASE WHEN @GoiB IN (N'INDEX_KB8', N'INDEX_ALL', N'KB8_FULL', N'ALL') THEN 1 ELSE 0 END,
    @CanPartition BIT = CASE WHEN @GoiB IN (N'PARTITION_THANG', N'KB8_FULL', N'ALL') THEN 1 ELSE 0 END,
    @CanColumnstore BIT = CASE WHEN @GoiB IN (N'COLUMNSTORE_KB8', N'KB8_FULL', N'ALL') THEN 1 ELSE 0 END;

-- CHẾ ĐỘ KIỂM TRA METADATA
IF @HanhDong = N'KIEM_TRA'
BEGIN
    SELECT
        t.name AS TenBang,
        i.name AS TenIndex,
        i.type_desc AS LoaiIndex,
        i.is_unique AS LaUnique,
        i.has_filter AS CoBoLoc,
        i.filter_definition AS BoLoc,
        ds.name AS DataSpace,
        ds.type_desc AS LoaiDataSpace
    FROM sys.indexes i
    JOIN sys.tables t ON i.object_id = t.object_id
    JOIN sys.data_spaces ds ON i.data_space_id = ds.data_space_id
    WHERE i.name IN (
        N'IX_LICH_HEN_PT_NgayTap_TrangThai',
        N'IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian',
        N'IX_CHINH_SACH_HOA_HONG_HieuLuc',
        N'IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao',
        N'IX_LICH_SU_CHECKIN_MaCN_GioVao',
        N'IX_TONG_HOP_CHECKIN_GIO_BaoCao',
        N'IX_TONG_HOP_DOANH_THU_NGAY_BaoCao',
        N'IX_HOA_DON_NgayLap_KenhBan',
        N'IX_CHI_TIET_HOA_DON_MaGoi_BaoCao',
        N'NCCI_HOA_DON_BaoCao',
        N'PK_HOA_DON',
        N'UX_HOA_DON_MaHD',
        N'UQ_HOA_DON_MaDoi'
    )
    ORDER BY t.name, i.name;

    SELECT
        COUNT(*) AS SoPhanVung_HOA_DON,
        MIN(p.partition_number) AS TuPhanVung,
        MAX(p.partition_number) AS DenPhanVung,
        SUM(p.rows) AS TongSoDong_HOA_DON,
        MAX(ds.name) AS DataSpacePK
    FROM sys.partitions p
    JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
    JOIN sys.data_spaces ds ON i.data_space_id = ds.data_space_id
    WHERE p.object_id = OBJECT_ID(N'dbo.HOA_DON') AND i.type <= 1;

    SELECT
        fk.name AS TenFK,
        OBJECT_NAME(fk.parent_object_id) AS BangCon,
        OBJECT_NAME(fk.referenced_object_id) AS BangCha,
        fk.is_disabled AS BiTat
    FROM sys.foreign_keys fk
    WHERE fk.parent_object_id = OBJECT_ID(N'dbo.HOA_DON')
       OR fk.referenced_object_id = OBJECT_ID(N'dbo.HOA_DON')
    ORDER BY fk.name;

    RETURN;
END;

-- THỰC THI AP_DUNG_B HOẶC KHOI_PHUC_A TRONG TRANSACTION CÓ APPLOCK
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @KetQuaKhoa INT;
    EXEC @KetQuaKhoa = sys.sp_getapplock
        @Resource = N'FitLifeHub.Task9MyAB',
        @LockMode = N'Exclusive',
        @LockOwner = N'Transaction',
        @LockTimeout = 10000;

    IF @KetQuaKhoa < 0
        THROW 58805, N'Không lấy được khóa độc quyền cho thao tác A/B.', 1;

    DECLARE @DangPhanVung BIT = 0;
    DECLARE @SoMocHienTai INT = 0;

    SELECT @DangPhanVung = CASE WHEN ds.type = 'PS' THEN 1 ELSE 0 END
    FROM sys.indexes i
    JOIN sys.data_spaces ds ON i.data_space_id = ds.data_space_id
    WHERE i.object_id = OBJECT_ID(N'dbo.HOA_DON') AND i.type <= 1;

    SELECT @SoMocHienTai = COUNT(*)
    FROM sys.partition_range_values prv
    JOIN sys.partition_functions pf ON prv.function_id = pf.function_id
    WHERE pf.name = N'pf_HoaDon_NgayLap';

    -- NHÁNH 1: KHOI_PHUC_A
    IF @HanhDong = N'KHOI_PHUC_A'
    BEGIN
        -- Gỡ Columnstore trước khi động tới partition/PK
        IF (@CanColumnstore = 1 OR @CanPartition = 1)
           AND EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_DON') AND name = N'NCCI_HOA_DON_BaoCao')
        BEGIN
            DROP INDEX NCCI_HOA_DON_BaoCao ON dbo.HOA_DON;
        END;

        -- Gỡ Partition HOA_DON trả về PK_HOA_DON (MaHD) ON [PRIMARY]
        IF @CanPartition = 1 AND (@DangPhanVung = 1 OR EXISTS (SELECT 1 FROM sys.partition_schemes WHERE name = N'ps_HoaDon_NgayLap'))
        BEGIN
            -- Phải drop tất cả NCI trên partition scheme TRƯỚC khi drop scheme
            IF @CanKB8Idx = 1
            BEGIN
                IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_DON') AND name = N'IX_HOA_DON_NgayLap_KenhBan')
                    DROP INDEX IX_HOA_DON_NgayLap_KenhBan ON dbo.HOA_DON;
                IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.CHI_TIET_HOA_DON') AND name = N'IX_CHI_TIET_HOA_DON_MaGoi_BaoCao')
                    DROP INDEX IX_CHI_TIET_HOA_DON_MaGoi_BaoCao ON dbo.CHI_TIET_HOA_DON;
            END;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_DOI_VOUCHER')
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_DOI_VOUCHER;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_HOI_VIEN')
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_HOI_VIEN;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_NHAN_SU')
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_NHAN_SU;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_CHI_NHANH')
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_CHI_NHANH;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_CHI_TIET_HOA_DON_HOA_DON')
                ALTER TABLE dbo.CHI_TIET_HOA_DON DROP CONSTRAINT FK_CHI_TIET_HOA_DON_HOA_DON;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_LICH_SU_TICH_DIEM_HOA_DON')
                ALTER TABLE dbo.LICH_SU_TICH_DIEM DROP CONSTRAINT FK_LICH_SU_TICH_DIEM_HOA_DON;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_DANG_KY_GOI_HOA_DON_MaHD')
                ALTER TABLE dbo.DANG_KY_GOI DROP CONSTRAINT FK_DANG_KY_GOI_HOA_DON_MaHD;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_LICH_HEN_SPA_HOA_DON_MaHD')
                ALTER TABLE dbo.LICH_HEN_SPA DROP CONSTRAINT FK_LICH_HEN_SPA_HOA_DON_MaHD;

            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_DON') AND name = N'UX_HOA_DON_MaHD')
                DROP INDEX UX_HOA_DON_MaHD ON dbo.HOA_DON;

            IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'PK_HOA_DON' AND parent_object_id = OBJECT_ID(N'dbo.HOA_DON'))
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT PK_HOA_DON;

            -- Sau khi drop CIX trên partition scheme, bảng thành heap phân vùng.
            -- Tạo PK mới ON [PRIMARY] ngay lập tức để chuyển bảng ra khỏi scheme.
            ALTER TABLE dbo.HOA_DON
            ADD CONSTRAINT PK_HOA_DON PRIMARY KEY CLUSTERED (MaHD) ON [PRIMARY];

            -- SQL Server không cho DROP PARTITION SCHEME trong cùng transaction đã rebuild CIX trên scheme đó.
            -- Phải COMMIT trước, rồi drop scheme trong statement riêng (ngoài transaction).
            COMMIT TRANSACTION;

            IF EXISTS (SELECT 1 FROM sys.partition_schemes WHERE name = N'ps_HoaDon_NgayLap')
                DROP PARTITION SCHEME ps_HoaDon_NgayLap;
            IF EXISTS (SELECT 1 FROM sys.partition_functions WHERE name = N'pf_HoaDon_NgayLap')
                DROP PARTITION FUNCTION pf_HoaDon_NgayLap;

            BEGIN TRANSACTION;

            ALTER TABLE dbo.HOA_DON WITH CHECK
                ADD CONSTRAINT FK_HOA_DON_DOI_VOUCHER FOREIGN KEY (MaDoi) REFERENCES dbo.DOI_VOUCHER (MaDoi);
            ALTER TABLE dbo.HOA_DON WITH CHECK
                ADD CONSTRAINT FK_HOA_DON_HOI_VIEN FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);
            ALTER TABLE dbo.HOA_DON WITH CHECK
                ADD CONSTRAINT FK_HOA_DON_NHAN_SU FOREIGN KEY (MaNV) REFERENCES dbo.NHAN_SU (MaNV);
            ALTER TABLE dbo.HOA_DON WITH CHECK
                ADD CONSTRAINT FK_HOA_DON_CHI_NHANH FOREIGN KEY (MaCN) REFERENCES dbo.CHI_NHANH (MaCN);
            ALTER TABLE dbo.CHI_TIET_HOA_DON WITH CHECK
                ADD CONSTRAINT FK_CHI_TIET_HOA_DON_HOA_DON FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
            ALTER TABLE dbo.LICH_SU_TICH_DIEM WITH CHECK
                ADD CONSTRAINT FK_LICH_SU_TICH_DIEM_HOA_DON FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
            ALTER TABLE dbo.DANG_KY_GOI WITH CHECK
                ADD CONSTRAINT FK_DANG_KY_GOI_HOA_DON_MaHD FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
            ALTER TABLE dbo.LICH_HEN_SPA WITH CHECK
                ADD CONSTRAINT FK_LICH_HEN_SPA_HOA_DON_MaHD FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
        END;

        -- Gỡ B-Tree index của Mỹ theo phạm vi @GoiB
        IF @CanKB8Idx = 1
        BEGIN
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_DON') AND name = N'IX_HOA_DON_NgayLap_KenhBan')
                DROP INDEX IX_HOA_DON_NgayLap_KenhBan ON dbo.HOA_DON;
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.CHI_TIET_HOA_DON') AND name = N'IX_CHI_TIET_HOA_DON_MaGoi_BaoCao')
                DROP INDEX IX_CHI_TIET_HOA_DON_MaGoi_BaoCao ON dbo.CHI_TIET_HOA_DON;
        END;

        IF @CanKB4 = 1
        BEGIN
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LICH_HEN_PT') AND name = N'IX_LICH_HEN_PT_NgayTap_TrangThai')
                DROP INDEX IX_LICH_HEN_PT_NgayTap_TrangThai ON dbo.LICH_HEN_PT;
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LICH_SU_DIEU_CHUYEN') AND name = N'IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian')
                DROP INDEX IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian ON dbo.LICH_SU_DIEU_CHUYEN;
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.CHINH_SACH_HOA_HONG') AND name = N'IX_CHINH_SACH_HOA_HONG_HieuLuc')
                DROP INDEX IX_CHINH_SACH_HOA_HONG_HieuLuc ON dbo.CHINH_SACH_HOA_HONG;
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_HONG_BUOI_TAP') AND name = N'IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao')
                DROP INDEX IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao ON dbo.HOA_HONG_BUOI_TAP;
        END;

        IF @CanKB5 = 1
        BEGIN
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LICH_SU_CHECKIN') AND name = N'IX_LICH_SU_CHECKIN_MaCN_GioVao')
                DROP INDEX IX_LICH_SU_CHECKIN_MaCN_GioVao ON dbo.LICH_SU_CHECKIN;
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.TONG_HOP_CHECKIN_GIO') AND name = N'IX_TONG_HOP_CHECKIN_GIO_BaoCao')
                DROP INDEX IX_TONG_HOP_CHECKIN_GIO_BaoCao ON dbo.TONG_HOP_CHECKIN_GIO;
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.TONG_HOP_DOANH_THU_NGAY') AND name = N'IX_TONG_HOP_DOANH_THU_NGAY_BaoCao')
                DROP INDEX IX_TONG_HOP_DOANH_THU_NGAY_BaoCao ON dbo.TONG_HOP_DOANH_THU_NGAY;
        END;
    END;

    -- NHÁNH 2: AP_DUNG_B
    IF @HanhDong = N'AP_DUNG_B'
    BEGIN
        -- Áp dụng Partition theo tháng nếu được chọn và chưa đúng 37 mốc tháng
        IF @CanPartition = 1 AND (@DangPhanVung = 0 OR @SoMocHienTai <> 37)
        BEGIN
            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_DON') AND name = N'NCCI_HOA_DON_BaoCao')
                DROP INDEX NCCI_HOA_DON_BaoCao ON dbo.HOA_DON;

            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_DOI_VOUCHER')
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_DOI_VOUCHER;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_HOI_VIEN')
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_HOI_VIEN;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_NHAN_SU')
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_NHAN_SU;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_CHI_NHANH')
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_CHI_NHANH;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_CHI_TIET_HOA_DON_HOA_DON')
                ALTER TABLE dbo.CHI_TIET_HOA_DON DROP CONSTRAINT FK_CHI_TIET_HOA_DON_HOA_DON;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_LICH_SU_TICH_DIEM_HOA_DON')
                ALTER TABLE dbo.LICH_SU_TICH_DIEM DROP CONSTRAINT FK_LICH_SU_TICH_DIEM_HOA_DON;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_DANG_KY_GOI_HOA_DON_MaHD')
                ALTER TABLE dbo.DANG_KY_GOI DROP CONSTRAINT FK_DANG_KY_GOI_HOA_DON_MaHD;
            IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_LICH_HEN_SPA_HOA_DON_MaHD')
                ALTER TABLE dbo.LICH_HEN_SPA DROP CONSTRAINT FK_LICH_HEN_SPA_HOA_DON_MaHD;

            IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_DON') AND name = N'UX_HOA_DON_MaHD')
                DROP INDEX UX_HOA_DON_MaHD ON dbo.HOA_DON;

            IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'PK_HOA_DON' AND parent_object_id = OBJECT_ID(N'dbo.HOA_DON'))
                ALTER TABLE dbo.HOA_DON DROP CONSTRAINT PK_HOA_DON;

            IF @DangPhanVung = 1
            BEGIN
                CREATE CLUSTERED INDEX CIX_HoaDon_Temp ON dbo.HOA_DON(MaHD) ON [PRIMARY];
                DROP INDEX CIX_HoaDon_Temp ON dbo.HOA_DON;
            END;

            IF EXISTS (SELECT 1 FROM sys.partition_schemes WHERE name = N'ps_HoaDon_NgayLap')
                DROP PARTITION SCHEME ps_HoaDon_NgayLap;
            IF EXISTS (SELECT 1 FROM sys.partition_functions WHERE name = N'pf_HoaDon_NgayLap')
                DROP PARTITION FUNCTION pf_HoaDon_NgayLap;

            CREATE PARTITION FUNCTION pf_HoaDon_NgayLap (DATETIME2(0))
            AS RANGE RIGHT FOR VALUES
            (
                '2024-01-01 00:00:00', '2024-02-01 00:00:00', '2024-03-01 00:00:00',
                '2024-04-01 00:00:00', '2024-05-01 00:00:00', '2024-06-01 00:00:00',
                '2024-07-01 00:00:00', '2024-08-01 00:00:00', '2024-09-01 00:00:00',
                '2024-10-01 00:00:00', '2024-11-01 00:00:00', '2024-12-01 00:00:00',
                '2025-01-01 00:00:00', '2025-02-01 00:00:00', '2025-03-01 00:00:00',
                '2025-04-01 00:00:00', '2025-05-01 00:00:00', '2025-06-01 00:00:00',
                '2025-07-01 00:00:00', '2025-08-01 00:00:00', '2025-09-01 00:00:00',
                '2025-10-01 00:00:00', '2025-11-01 00:00:00', '2025-12-01 00:00:00',
                '2026-01-01 00:00:00', '2026-02-01 00:00:00', '2026-03-01 00:00:00',
                '2026-04-01 00:00:00', '2026-05-01 00:00:00', '2026-06-01 00:00:00',
                '2026-07-01 00:00:00', '2026-08-01 00:00:00', '2026-09-01 00:00:00',
                '2026-10-01 00:00:00', '2026-11-01 00:00:00', '2026-12-01 00:00:00',
                '2027-01-01 00:00:00'
            );

            CREATE PARTITION SCHEME ps_HoaDon_NgayLap
            AS PARTITION pf_HoaDon_NgayLap
            ALL TO ([PRIMARY]);

            ALTER TABLE dbo.HOA_DON
            ADD CONSTRAINT PK_HOA_DON PRIMARY KEY CLUSTERED (MaHD, NgayLap)
            ON ps_HoaDon_NgayLap(NgayLap);

            CREATE UNIQUE NONCLUSTERED INDEX UX_HOA_DON_MaHD
            ON dbo.HOA_DON(MaHD) ON [PRIMARY];

            ALTER TABLE dbo.HOA_DON WITH CHECK
                ADD CONSTRAINT FK_HOA_DON_DOI_VOUCHER FOREIGN KEY (MaDoi) REFERENCES dbo.DOI_VOUCHER (MaDoi);
            ALTER TABLE dbo.HOA_DON WITH CHECK
                ADD CONSTRAINT FK_HOA_DON_HOI_VIEN FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);
            ALTER TABLE dbo.HOA_DON WITH CHECK
                ADD CONSTRAINT FK_HOA_DON_NHAN_SU FOREIGN KEY (MaNV) REFERENCES dbo.NHAN_SU (MaNV);
            ALTER TABLE dbo.HOA_DON WITH CHECK
                ADD CONSTRAINT FK_HOA_DON_CHI_NHANH FOREIGN KEY (MaCN) REFERENCES dbo.CHI_NHANH (MaCN);
            ALTER TABLE dbo.CHI_TIET_HOA_DON WITH CHECK
                ADD CONSTRAINT FK_CHI_TIET_HOA_DON_HOA_DON FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
            ALTER TABLE dbo.LICH_SU_TICH_DIEM WITH CHECK
                ADD CONSTRAINT FK_LICH_SU_TICH_DIEM_HOA_DON FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
            ALTER TABLE dbo.DANG_KY_GOI WITH CHECK
                ADD CONSTRAINT FK_DANG_KY_GOI_HOA_DON_MaHD FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
            ALTER TABLE dbo.LICH_HEN_SPA WITH CHECK
                ADD CONSTRAINT FK_LICH_HEN_SPA_HOA_DON_MaHD FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);

            SET @DangPhanVung = 1;
        END;

        -- Tạo các B-Tree index của Mỹ theo phạm vi @GoiB
        IF @CanKB4 = 1
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LICH_HEN_PT') AND name = N'IX_LICH_HEN_PT_NgayTap_TrangThai')
                CREATE NONCLUSTERED INDEX IX_LICH_HEN_PT_NgayTap_TrangThai
                ON dbo.LICH_HEN_PT(NgayTap, TrangThai)
                INCLUDE (MaLichHen, MaHLV, MaDK, MaCN, MaCa)
                WHERE TrangThai = N'HoanThanh';

            IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LICH_SU_DIEU_CHUYEN') AND name = N'IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian')
                CREATE NONCLUSTERED INDEX IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian
                ON dbo.LICH_SU_DIEU_CHUYEN(MaNV, NgayBatDau, NgayKetThuc)
                INCLUDE (MaDieuChuyen, MaCN);

            IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.CHINH_SACH_HOA_HONG') AND name = N'IX_CHINH_SACH_HOA_HONG_HieuLuc')
                CREATE NONCLUSTERED INDEX IX_CHINH_SACH_HOA_HONG_HieuLuc
                ON dbo.CHINH_SACH_HOA_HONG(MaCN, LoaiGoi, TrangThai, NgayHieuLuc, NgayHetHieuLuc)
                INCLUDE (MaChinhSach, DonGia, TyLeHoaHong)
                WHERE TrangThai = N'HieuLuc';

            IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_HONG_BUOI_TAP') AND name = N'IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao')
                CREATE NONCLUSTERED INDEX IX_HOA_HONG_BUOI_TAP_ThoiGian_BaoCao
                ON dbo.HOA_HONG_BUOI_TAP(ThoiGianGhiNhan, MaHLV, MaCN)
                INCLUDE (MaBuoiTap, SoTienHoaHong);
        END;

        IF @CanKB5 = 1
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LICH_SU_CHECKIN') AND name = N'IX_LICH_SU_CHECKIN_MaCN_GioVao')
                CREATE NONCLUSTERED INDEX IX_LICH_SU_CHECKIN_MaCN_GioVao
                ON dbo.LICH_SU_CHECKIN(MaCN, GioVao)
                INCLUDE (MaCheckIn, MaHV, MaThietBi);

            IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.TONG_HOP_CHECKIN_GIO') AND name = N'IX_TONG_HOP_CHECKIN_GIO_BaoCao')
                CREATE NONCLUSTERED INDEX IX_TONG_HOP_CHECKIN_GIO_BaoCao
                ON dbo.TONG_HOP_CHECKIN_GIO(MaCN, Ngay, KhungGio)
                INCLUDE (SoLuotCheckIn);

            IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.TONG_HOP_DOANH_THU_NGAY') AND name = N'IX_TONG_HOP_DOANH_THU_NGAY_BaoCao')
                CREATE NONCLUSTERED INDEX IX_TONG_HOP_DOANH_THU_NGAY_BaoCao
                ON dbo.TONG_HOP_DOANH_THU_NGAY(MaCN, Ngay)
                INCLUDE (TongDoanhThu, SoHoaDon);
        END;

        IF @CanKB8Idx = 1
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_DON') AND name = N'IX_HOA_DON_NgayLap_KenhBan')
                CREATE NONCLUSTERED INDEX IX_HOA_DON_NgayLap_KenhBan
                ON dbo.HOA_DON(NgayLap, KenhBan)
                INCLUDE (MaHD, MaHV, MaCN, ThanhTien);

            IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.CHI_TIET_HOA_DON') AND name = N'IX_CHI_TIET_HOA_DON_MaGoi_BaoCao')
                CREATE NONCLUSTERED INDEX IX_CHI_TIET_HOA_DON_MaGoi_BaoCao
                ON dbo.CHI_TIET_HOA_DON(MaHD, MaGoi)
                INCLUDE (SoLuong, DonGia)
                WHERE MaGoi IS NOT NULL;
        END;

        -- Tạo Nonclustered Columnstore Index (NCCI) cho KB8 (thêm MaHD tránh Key Lookup khi JOIN; ThanhTien là computed PERSISTED nên dùng TongTien, GiamGia)
        IF @CanColumnstore = 1
           AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HOA_DON') AND name = N'NCCI_HOA_DON_BaoCao')
        BEGIN
            IF @DangPhanVung = 1
            BEGIN
                CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_HOA_DON_BaoCao
                ON dbo.HOA_DON (MaHD, NgayLap, MaCN, MaHV, KenhBan, TongTien, GiamGia)
                ON ps_HoaDon_NgayLap(NgayLap);
            END
            ELSE
            BEGIN
                CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_HOA_DON_BaoCao
                ON dbo.HOA_DON (MaHD, NgayLap, MaCN, MaHV, KenhBan, TongTien, GiamGia)
                ON [PRIMARY];
            END;
        END;
    END;

    IF @@TRANCOUNT > 0 COMMIT TRANSACTION;
    PRINT N'Hoàn tất ' + @HanhDong + N' cho gói ' + @GoiB + N' trên CSDL ' + DB_NAME() + N'.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
