:ON ERROR EXIT
-- FitLife Hub: Kịch bản A/B có thay đổi thiết kế vật lý; chỉ chạy trên bản sao thử. SQL Server 2022, UTF-8.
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
GO

-- PHẦN 1: TRUY VẤN A (TRẠNG THÁI CHƯA CÓ INDEX KB4)
DECLARE @Thang_A INT = 10, @Nam_A INT = 2026;
EXEC dbo.sp_BaoCaoHoaHongThang @Thang = @Thang_A, @Nam = @Nam_A, @MaCN = NULL, @MaHLV = NULL;
GO

-- PHẦN 2: SCRIPT B (TẠO 3 INDEX KB4 VÀ CHẠY LẠI TRUY VẤN B)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_HEN_PT_NgayTap_TrangThai' AND object_id = OBJECT_ID(N'dbo.LICH_HEN_PT'))
    CREATE NONCLUSTERED INDEX IX_LICH_HEN_PT_NgayTap_TrangThai
    ON dbo.LICH_HEN_PT(NgayTap, TrangThai)
    INCLUDE (MaLichHen, MaHLV, MaDK, MaCN, MaCa)
    WHERE TrangThai = N'HoanThanh';

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian' AND object_id = OBJECT_ID(N'dbo.LICH_SU_DIEU_CHUYEN'))
    CREATE NONCLUSTERED INDEX IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian
    ON dbo.LICH_SU_DIEU_CHUYEN(MaNV, NgayBatDau, NgayKetThuc)
    INCLUDE (MaDieuChuyen, MaCN);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CHINH_SACH_HOA_HONG_HieuLuc' AND object_id = OBJECT_ID(N'dbo.CHINH_SACH_HOA_HONG'))
    CREATE NONCLUSTERED INDEX IX_CHINH_SACH_HOA_HONG_HieuLuc
    ON dbo.CHINH_SACH_HOA_HONG(MaCN, LoaiGoi, TrangThai, NgayHieuLuc, NgayHetHieuLuc)
    INCLUDE (MaChinhSach, DonGia, TyLeHoaHong)
    WHERE TrangThai = N'HieuLuc';
GO

DECLARE @Thang_B INT = 10, @Nam_B INT = 2026;
EXEC dbo.sp_BaoCaoHoaHongThang @Thang = @Thang_B, @Nam = @Nam_B, @MaCN = NULL, @MaHLV = NULL;
GO

-- PHẦN 3: SCRIPT KHÔI PHỤC (XÓA 3 INDEX KB4 ĐƯA VỀ TRẠNG THÁI A)
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_HEN_PT_NgayTap_TrangThai' AND object_id = OBJECT_ID(N'dbo.LICH_HEN_PT'))
    DROP INDEX IX_LICH_HEN_PT_NgayTap_TrangThai ON dbo.LICH_HEN_PT;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian' AND object_id = OBJECT_ID(N'dbo.LICH_SU_DIEU_CHUYEN'))
    DROP INDEX IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian ON dbo.LICH_SU_DIEU_CHUYEN;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CHINH_SACH_HOA_HONG_HieuLuc' AND object_id = OBJECT_ID(N'dbo.CHINH_SACH_HOA_HONG'))
    DROP INDEX IX_CHINH_SACH_HOA_HONG_HieuLuc ON dbo.CHINH_SACH_HOA_HONG;
GO
GO
