USE FitLifeHubDB; -- Thay tên Database của bạn vào đây
GO

-- ============================================================================
-- BƯỚC A: ÉP BẢNG HOA_DON RỜI KHỎI PARTITION SCHEME VỀ LẠI PRIMARY
-- ============================================================================

-- 1. Drop toàn bộ FK liên quan
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_DOI_VOUCHER') ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_DOI_VOUCHER;
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_HOI_VIEN') ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_HOI_VIEN;
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_NHAN_SU') ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_NHAN_SU;
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE name = N'FK_HOA_DON_CHI_NHANH') ALTER TABLE dbo.HOA_DON DROP CONSTRAINT FK_HOA_DON_CHI_NHANH;
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE name = N'FK_CHI_TIET_HOA_DON_HOA_DON') ALTER TABLE dbo.CHI_TIET_HOA_DON DROP CONSTRAINT FK_CHI_TIET_HOA_DON_HOA_DON;
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE name = N'FK_LICH_SU_TICH_DIEM_HOA_DON') ALTER TABLE dbo.LICH_SU_TICH_DIEM DROP CONSTRAINT FK_LICH_SU_TICH_DIEM_HOA_DON;
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE name = N'FK_DANG_KY_GOI_HOA_DON_MaHD') ALTER TABLE dbo.DANG_KY_GOI DROP CONSTRAINT FK_DANG_KY_GOI_HOA_DON_MaHD;
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE name = N'FK_LICH_HEN_SPA_HOA_DON_MaHD') ALTER TABLE dbo.LICH_HEN_SPA DROP CONSTRAINT FK_LICH_HEN_SPA_HOA_DON_MaHD;
GO

-- 2. Drop PK cũ (nếu có)
IF EXISTS (SELECT * FROM sys.key_constraints WHERE name = N'PK_HOA_DON' AND type = 'PK')
BEGIN
    ALTER TABLE dbo.HOA_DON DROP CONSTRAINT PK_HOA_DON;
END
GO

-- 3. BÍ QUYẾT: Tạo Clustered Index tạm thời trỏ thẳng vào [PRIMARY] để giải phóng Scheme
CREATE CLUSTERED INDEX CIX_HoaDon_Temp ON dbo.HOA_DON(MaHD) ON [PRIMARY];
GO
-- Xóa Index tạm này đi
DROP INDEX CIX_HoaDon_Temp ON dbo.HOA_DON;
GO

-- ============================================================================
-- BƯỚC B: TẠO MỚI PARTITION VÀ GẮN LẠI TỪ ĐẦU
-- ============================================================================

-- 4. Bây giờ XÓA SCHEME & FUNCTION cũ sẽ THÀNH CÔNG 100%
IF EXISTS (SELECT * FROM sys.partition_schemes WHERE name = N'ps_HoaDon_NgayLap')
    DROP PARTITION SCHEME ps_HoaDon_NgayLap;
GO

IF EXISTS (SELECT * FROM sys.partition_functions WHERE name = N'pf_HoaDon_NgayLap')
    DROP PARTITION FUNCTION pf_HoaDon_NgayLap;
GO

-- 5. Tạo lại Partition Function & Scheme (DATETIME2(0))
CREATE PARTITION FUNCTION pf_HoaDon_NgayLap (DATETIME2(0))
AS RANGE RIGHT FOR VALUES 
(
    '2024-01-01 00:00:00',
    '2024-07-01 00:00:00',
    '2025-01-01 00:00:00',
    '2025-07-01 00:00:00',
    '2026-01-01 00:00:00',
    '2026-07-01 00:00:00'
);
GO

CREATE PARTITION SCHEME ps_HoaDon_NgayLap
AS PARTITION pf_HoaDon_NgayLap
ALL TO ([PRIMARY]);
GO

-- 6. Tạo lại PK Clustered phân vùng
ALTER TABLE dbo.HOA_DON 
ADD CONSTRAINT PK_HOA_DON PRIMARY KEY CLUSTERED (MaHD, NgayLap)
ON ps_HoaDon_NgayLap(NgayLap);
GO

-- 7. Tạo Unique Index hỗ trợ khóa ngoại
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = N'UX_HOA_DON_MaHD')
BEGIN
    CREATE UNIQUE NONCLUSTERED INDEX UX_HOA_DON_MaHD ON dbo.HOA_DON(MaHD);
END
GO

-- 8. Gắn lại toàn bộ Khóa ngoại
ALTER TABLE dbo.HOA_DON ADD CONSTRAINT FK_HOA_DON_DOI_VOUCHER FOREIGN KEY (MaDoi) REFERENCES dbo.DOI_VOUCHER (MaDoi);
ALTER TABLE dbo.HOA_DON ADD CONSTRAINT FK_HOA_DON_HOI_VIEN FOREIGN KEY (MaHV) REFERENCES dbo.HOI_VIEN (MaHV);
ALTER TABLE dbo.HOA_DON ADD CONSTRAINT FK_HOA_DON_NHAN_SU FOREIGN KEY (MaNV) REFERENCES dbo.NHAN_SU (MaNV);
ALTER TABLE dbo.HOA_DON ADD CONSTRAINT FK_HOA_DON_CHI_NHANH FOREIGN KEY (MaCN) REFERENCES dbo.CHI_NHANH (MaCN);

ALTER TABLE dbo.CHI_TIET_HOA_DON ADD CONSTRAINT FK_CHI_TIET_HOA_DON_HOA_DON FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
ALTER TABLE dbo.LICH_SU_TICH_DIEM ADD CONSTRAINT FK_LICH_SU_TICH_DIEM_HOA_DON FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
ALTER TABLE dbo.DANG_KY_GOI ADD CONSTRAINT FK_DANG_KY_GOI_HOA_DON_MaHD FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
ALTER TABLE dbo.LICH_HEN_SPA ADD CONSTRAINT FK_LICH_HEN_SPA_HOA_DON_MaHD FOREIGN KEY (MaHD) REFERENCES dbo.HOA_DON (MaHD);
GO

-- 9. Kiểm tra kết quả phân vùng thành công
SELECT 
    p.partition_number AS PartitionNo,
    prv.value AS BoundaryValue,
    p.rows AS RowCounts
FROM sys.partitions p
JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
LEFT JOIN sys.partition_range_values prv ON prv.boundary_id = p.partition_number
WHERE p.object_id = OBJECT_ID('dbo.HOA_DON') AND i.type <= 1;
GO