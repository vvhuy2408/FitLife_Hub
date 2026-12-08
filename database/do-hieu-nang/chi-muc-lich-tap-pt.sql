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
/* Task 7 — Vỹ: phương án index B cho KB2/KB6; SQL Server 2022.
   Mặc định chỉ đọc metadata. Chạy trên CSDL thử dành riêng cho phép đo.
   AP_DUNG_B thêm hai index dưới đây; KHOI_PHUC_A chỉ bỏ chính hai index đó.
   Không xóa/disable unique filtered index chống trùng PT và hội viên.
   Sửa @HanhDong và @XacNhanCSDL trong bản sao; lưu bản sao/hash khi đo.
   Không chạy song song với thay đổi DDL khác hoặc giao dịch nghiệp vụ.
*/
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
-- RAISERROR không làm hỏng transaction đang do bên gọi sở hữu.
IF @@TRANCOUNT <> 0
BEGIN
    RAISERROR(N'Chạy script A/B ngoài transaction của bên gọi.',16,1);
    RETURN;
END;
SET IMPLICIT_TRANSACTIONS OFF;
SET XACT_ABORT ON;

DECLARE @HanhDong NVARCHAR(20) = N'KIEM_TRA';
DECLARE @XacNhanCSDL SYSNAME = NULL;
DECLARE @TableID INT = OBJECT_ID(N'dbo.LICH_HEN_PT', N'U');
DECLARE @DauSoHuu SYSNAME = N'FitLifeHub.Task7PTAB';
DECLARE @PhienBan NVARCHAR(30) = N'task7-pt-ab-v1';

IF @HanhDong IS NULL OR @HanhDong NOT IN (N'KIEM_TRA', N'AP_DUNG_B', N'KHOI_PHUC_A')
    THROW 58700, N'HanhDong phải là KIEM_TRA, AP_DUNG_B hoặc KHOI_PHUC_A.', 1;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb') OR @TableID IS NULL
    THROW 58701, N'Chọn CSDL thử có dbo.LICH_HEN_PT.', 1;
IF @HanhDong <> N'KIEM_TRA' AND (@XacNhanCSDL IS NULL OR @XacNhanCSDL <> DB_NAME())
    THROW 58703, N'Điền đúng DB_NAME() vào XacNhanCSDL trước khi thêm/bỏ index thử.', 1;

DECLARE @BaoVe TABLE (Ten SYSNAME PRIMARY KEY, CotDau SYSNAME);
INSERT @BaoVe (Ten, CotDau) VALUES
    (N'UQ_LICH_HEN_PT_HLV_NgayTap_MaCa', N'MaHLV'),
    (N'UQ_LICH_HEN_PT_HV_NgayTap_MaCa', N'MaHV');
IF @HanhDong <> N'KIEM_TRA' AND EXISTS
(
    SELECT 1 FROM @BaoVe b
    WHERE NOT EXISTS
    (
        SELECT 1 FROM sys.indexes i
        WHERE i.object_id = @TableID AND i.name = b.Ten AND i.type = 2
          AND i.is_unique = 1 AND i.is_disabled = 0 AND i.is_hypothetical = 0
          AND i.has_filter = 1
          AND REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
              i.filter_definition, N'[', N''), N']', N''), N'(', N''),
              N')', N''), N' ', N''), NCHAR(9), N'') = N'TrangThai<>N''DaHuy'''
          AND (SELECT COUNT(*) FROM sys.index_columns ic
               WHERE ic.object_id = @TableID AND ic.index_id = i.index_id) = 3
          AND NOT EXISTS
          (
              SELECT 1 FROM sys.index_columns ic
              JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
              WHERE ic.object_id = @TableID AND ic.index_id = i.index_id
                AND (ic.is_included_column <> 0 OR ic.is_descending_key <> 0
                     OR c.name <> CASE ic.key_ordinal
                         WHEN 1 THEN b.CotDau WHEN 2 THEN N'NgayTap' WHEN 3 THEN N'MaCa' ELSE N'' END)
          )
    )
)
    THROW 58706, N'Cần giữ đủ hai unique filtered index chống trùng lịch đúng cấu trúc trước khi thử A/B.', 1;

-- Chỉ chấp nhận index đúng tên, cấu trúc và dấu sở hữu do file này tạo.
DECLARE @MauIndex TABLE (Ten SYSNAME PRIMARY KEY, BoLoc NVARCHAR(100) NULL);
INSERT @MauIndex (Ten, BoLoc) VALUES
    (N'IX_TASK7_PT_DaDat_MaDK', N'TrangThai=N''DaDat'''),
    (N'IX_TASK7_PT_HLV_NgayTap', NULL);
DECLARE @MauCot TABLE
(
    Ten SYSNAME, Cot SYSNAME, ThuTu INT, CotKem BIT,
    PRIMARY KEY (Ten, Cot)
);
INSERT @MauCot (Ten, Cot, ThuTu, CotKem) VALUES
    (N'IX_TASK7_PT_DaDat_MaDK', N'MaDK', 1, 0),
    (N'IX_TASK7_PT_HLV_NgayTap', N'MaHLV', 1, 0),
    (N'IX_TASK7_PT_HLV_NgayTap', N'NgayTap', 2, 0),
    (N'IX_TASK7_PT_HLV_NgayTap', N'MaCa', 3, 0),
    (N'IX_TASK7_PT_HLV_NgayTap', N'MaLichHen', 4, 0),
    (N'IX_TASK7_PT_HLV_NgayTap', N'MaHV', 0, 1),
    (N'IX_TASK7_PT_HLV_NgayTap', N'MaDK', 0, 1),
    (N'IX_TASK7_PT_HLV_NgayTap', N'MaCN', 0, 1),
    (N'IX_TASK7_PT_HLV_NgayTap', N'TrangThai', 0, 1);

BEGIN TRY
    IF @HanhDong <> N'KIEM_TRA' BEGIN TRANSACTION;

    IF @HanhDong <> N'KIEM_TRA'
    BEGIN
        DECLARE @KetQuaKhoa INT;
        EXEC @KetQuaKhoa = sys.sp_getapplock
            @Resource = N'FitLifeHub.Task7PTAB', @LockMode = N'Exclusive',
            @LockOwner = N'Transaction', @LockTimeout = 10000;
        IF @KetQuaKhoa < 0
            THROW 58704, N'Không lấy được khóa cho thao tác index A/B.', 1;
    END;

    DECLARE @IndexDaCo TABLE (Ten SYSNAME PRIMARY KEY, IndexID INT, DungMau BIT);
    INSERT @IndexDaCo (Ten, IndexID, DungMau)
    SELECT m.Ten, i.index_id,
        CONVERT(BIT, CASE WHEN i.type = 2 AND i.is_unique = 0
            AND i.is_primary_key = 0 AND i.is_unique_constraint = 0
            AND i.is_disabled = 0 AND i.is_hypothetical = 0
            AND ((m.BoLoc IS NULL AND i.has_filter = 0)
                OR (m.BoLoc IS NOT NULL AND i.has_filter = 1
                    AND REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
                        i.filter_definition, N'[', N''), N']', N''), N'(', N''),
                        N')', N''), N' ', N''), NCHAR(9), N'') = m.BoLoc))
            AND EXISTS (SELECT 1 FROM sys.extended_properties ep
                WHERE ep.class = 7 AND ep.major_id = @TableID
                  AND ep.minor_id = i.index_id AND ep.name = @DauSoHuu
                  AND CONVERT(NVARCHAR(30), ep.value) = @PhienBan)
            AND NOT EXISTS
            (
                SELECT c.name, ic.key_ordinal, ic.is_included_column, ic.is_descending_key
                FROM sys.index_columns ic
                JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
                WHERE ic.object_id = @TableID AND ic.index_id = i.index_id
                EXCEPT
                SELECT mc.Cot, mc.ThuTu, mc.CotKem, CONVERT(BIT, 0)
                FROM @MauCot mc WHERE mc.Ten = m.Ten
            )
            AND NOT EXISTS
            (
                SELECT mc.Cot, mc.ThuTu, mc.CotKem, CONVERT(BIT, 0)
                FROM @MauCot mc WHERE mc.Ten = m.Ten
                EXCEPT
                SELECT c.name, ic.key_ordinal, ic.is_included_column, ic.is_descending_key
                FROM sys.index_columns ic
                JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
                WHERE ic.object_id = @TableID AND ic.index_id = i.index_id
            ) THEN 1 ELSE 0 END)
    FROM @MauIndex m
    JOIN sys.indexes i ON i.object_id = @TableID AND i.name = m.Ten;

    IF @HanhDong <> N'KIEM_TRA' AND EXISTS (SELECT 1 FROM @IndexDaCo WHERE DungMau = 0)
        THROW 58705, N'Index trùng tên nhưng khác cấu trúc/dấu sở hữu; giữ nguyên để người tích hợp rà.', 1;

    IF @HanhDong = N'AP_DUNG_B'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM @IndexDaCo WHERE Ten = N'IX_TASK7_PT_DaDat_MaDK')
        BEGIN
            CREATE NONCLUSTERED INDEX IX_TASK7_PT_DaDat_MaDK
                ON dbo.LICH_HEN_PT (MaDK) WHERE TrangThai = N'DaDat';
            EXEC sys.sp_addextendedproperty @name = @DauSoHuu, @value = @PhienBan,
                @level0type = N'SCHEMA', @level0name = N'dbo',
                @level1type = N'TABLE', @level1name = N'LICH_HEN_PT',
                @level2type = N'INDEX', @level2name = N'IX_TASK7_PT_DaDat_MaDK';
        END;
        IF NOT EXISTS (SELECT 1 FROM @IndexDaCo WHERE Ten = N'IX_TASK7_PT_HLV_NgayTap')
        BEGIN
            CREATE NONCLUSTERED INDEX IX_TASK7_PT_HLV_NgayTap
                ON dbo.LICH_HEN_PT (MaHLV, NgayTap, MaCa, MaLichHen)
                INCLUDE (MaHV, MaDK, MaCN, TrangThai);
            EXEC sys.sp_addextendedproperty @name = @DauSoHuu, @value = @PhienBan,
                @level0type = N'SCHEMA', @level0name = N'dbo',
                @level1type = N'TABLE', @level1name = N'LICH_HEN_PT',
                @level2type = N'INDEX', @level2name = N'IX_TASK7_PT_HLV_NgayTap';
        END;
    END;
    IF @HanhDong = N'KHOI_PHUC_A'
    BEGIN
        IF EXISTS (SELECT 1 FROM @IndexDaCo WHERE Ten = N'IX_TASK7_PT_DaDat_MaDK')
            DROP INDEX IX_TASK7_PT_DaDat_MaDK ON dbo.LICH_HEN_PT;
        IF EXISTS (SELECT 1 FROM @IndexDaCo WHERE Ten = N'IX_TASK7_PT_HLV_NgayTap')
            DROP INDEX IX_TASK7_PT_HLV_NgayTap ON dbo.LICH_HEN_PT;
    END;

    IF @HanhDong <> N'KIEM_TRA' COMMIT TRANSACTION;

    SELECT DB_NAME() AS CSDL, @HanhDong AS HanhDong, @PhienBan AS PhienBan,
           m.Ten AS TenIndex, i.index_id AS IndexID, i.type_desc, i.is_unique,
           i.is_disabled, i.filter_definition,
           CONVERT(NVARCHAR(30), ep.value) AS DauSoHuu,
           d.DungMau AS DungMauTruocThaoTac
    FROM @MauIndex m
    LEFT JOIN sys.indexes i ON i.object_id = @TableID AND i.name = m.Ten
    LEFT JOIN sys.extended_properties ep ON ep.class = 7 AND ep.major_id = @TableID
        AND ep.minor_id = i.index_id AND ep.name = @DauSoHuu
    LEFT JOIN @IndexDaCo d ON d.Ten = m.Ten
    ORDER BY m.Ten;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
