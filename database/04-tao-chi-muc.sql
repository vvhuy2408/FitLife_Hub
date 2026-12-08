:ON ERROR EXIT
-- FitLife Hub: Chỉ mục của bản bàn giao; giữ PK và UNIQUE nghiệp vụ. SQL Server 2022, UTF-8.
USE [$(TenCsdl)];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO
IF DB_ID() <= 4 OR NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'FitLifeGoiBanGiao' AND value=N'20261208')
 THROW 61001,N'Chọn đúng CSDL đã cài bằng file 01 của bộ bàn giao.',1;
GO
/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    File: sql/02-index/index-chi-nhanh-bao-cao.sql
    Mục tiêu: Tạo bộ chỉ mục chuyên biệt (Covering & Filtered Indexes) tăng tốc các kịch bản KB4, KB5, KB8.

    DANH SÁCH CHỈ MỤC:
      1. KB4 (Điều chuyển & Hoa hồng):
         - IX_LICH_HEN_PT_NgayTap_TrangThai: Lọc nhanh các buổi tập hoàn thành trong tháng.
         - IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian: Hỗ trợ phép nối thời gian SCD Type 2 với NgayTap.
         - IX_CHINH_SACH_HOA_HONG_HieuLuc: Tra cứu tức thời đơn giá hoa hồng theo chi nhánh và loại gói.
      2. KB5 (Lấp đầy & Doanh thu chi nhánh):
         - IX_LICH_SU_CHECKIN_MaCN_GioVao: Tăng tốc quét batch log check-in theo chi nhánh và khung giờ.
         - IX_TONG_HOP_CHECKIN_GIO_BaoCao: Covering Index cho báo cáo tỷ lệ lấp đầy theo 24 khung giờ.
         - IX_TONG_HOP_DOANH_THU_NGAY_BaoCao: Tăng tốc gom nhóm doanh thu theo ngày/tháng/quý/năm.
      3. KB8 (Báo cáo 6 tháng toàn chuỗi):
         - IX_HOA_DON_NgayLap_KenhBan: Tăng tốc lọc SARGable 6 tháng trên bảng hóa đơn lớn.
         - IX_CHI_TIET_HOA_DON_MaGoi_ThanhTien: Lọc nhanh các dòng mua gói dịch vụ để xếp hạng doanh thu.
====================================================================================================
*/

-- 1. KỊCH BẢN KB4: ĐIỀU CHUYỂN & TÍNH HOA HỒNG THEO MỐC THỜI GIAN
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_HEN_PT_NgayTap_TrangThai' AND object_id = OBJECT_ID('dbo.LICH_HEN_PT'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_LICH_HEN_PT_NgayTap_TrangThai
    ON dbo.LICH_HEN_PT(NgayTap, TrangThai)
    INCLUDE (MaLichHen, MaHLV, MaDK, MaCN, MaCa)
    WHERE TrangThai = N'HoanThanh';
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian' AND object_id = OBJECT_ID('dbo.LICH_SU_DIEU_CHUYEN'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_LICH_SU_DIEU_CHUYEN_MaNV_ThoiGian
    ON dbo.LICH_SU_DIEU_CHUYEN(MaNV, NgayBatDau, NgayKetThuc)
    INCLUDE (MaDieuChuyen, MaCN);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CHINH_SACH_HOA_HONG_HieuLuc' AND object_id = OBJECT_ID('dbo.CHINH_SACH_HOA_HONG'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_CHINH_SACH_HOA_HONG_HieuLuc
    ON dbo.CHINH_SACH_HOA_HONG(MaCN, LoaiGoi, TrangThai, NgayHieuLuc, NgayHetHieuLuc)
    INCLUDE (MaChinhSach, DonGia, TyLeHoaHong)
    WHERE TrangThai = N'HieuLuc';
END;
GO

-- 2. KỊCH BẢN KB5: BẢNG TỔNG HỢP CHECK-IN VÀ DOANH THU
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LICH_SU_CHECKIN_MaCN_GioVao' AND object_id = OBJECT_ID('dbo.LICH_SU_CHECKIN'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_LICH_SU_CHECKIN_MaCN_GioVao
    ON dbo.LICH_SU_CHECKIN(MaCN, GioVao)
    INCLUDE (MaCheckIn, MaHV, MaThietBi);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_TONG_HOP_CHECKIN_GIO_BaoCao' AND object_id = OBJECT_ID('dbo.TONG_HOP_CHECKIN_GIO'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_TONG_HOP_CHECKIN_GIO_BaoCao
    ON dbo.TONG_HOP_CHECKIN_GIO(MaCN, Ngay, KhungGio)
    INCLUDE (SoLuotCheckIn);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_TONG_HOP_DOANH_THU_NGAY_BaoCao' AND object_id = OBJECT_ID('dbo.TONG_HOP_DOANH_THU_NGAY'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_TONG_HOP_DOANH_THU_NGAY_BaoCao
    ON dbo.TONG_HOP_DOANH_THU_NGAY(MaCN, Ngay)
    INCLUDE (TongDoanhThu, SoHoaDon);
END;
GO

-- 3. KỊCH BẢN KB8: BÁO CÁO DOANH THU 12 CHI NHÁNH VÀ XẾP HẠNG GÓI 6 THÁNG
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_HOA_DON_NgayLap_KenhBan' AND object_id = OBJECT_ID('dbo.HOA_DON'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_HOA_DON_NgayLap_KenhBan
    ON dbo.HOA_DON(NgayLap, KenhBan)
    INCLUDE (MaHD, MaHV, MaCN, ThanhTien);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CHI_TIET_HOA_DON_MaGoi_BaoCao' AND object_id = OBJECT_ID('dbo.CHI_TIET_HOA_DON'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_CHI_TIET_HOA_DON_MaGoi_BaoCao
    ON dbo.CHI_TIET_HOA_DON(MaHD, MaGoi)
    INCLUDE (SoLuong, DonGia)
    WHERE MaGoi IS NOT NULL;
END;
GO
GO
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.DANG_KY_GOI') AND name=N'IX_KB17_DK_Quyen')
CREATE NONCLUSTERED INDEX IX_KB17_DK_Quyen
ON dbo.DANG_KY_GOI(MaHV,TrangThai)
INCLUDE(MaGoi,NgayBatDau,NgayHetHan,MaCN,SoBuoiConLai);

GO
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.DANG_KY_GOI') AND name=N'IX_KB17_DK_LichSu')
CREATE NONCLUSTERED INDEX IX_KB17_DK_LichSu
ON dbo.DANG_KY_GOI(MaHV,NgayDangKy DESC,MaDK DESC)
INCLUDE(MaGoi,MaCN,NgayBatDau,NgayHetHan,SoBuoiTong,SoBuoiConLai,TrangThai);

GO
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.LICH_SU_CHECKIN') AND name=N'IX_KB17_CheckIn')
CREATE NONCLUSTERED INDEX IX_KB17_CheckIn
ON dbo.LICH_SU_CHECKIN(MaHV,GioVao DESC,MaCheckIn DESC)
INCLUDE(MaCN,MaThietBi);

GO
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.CHI_SO_THE_HINH') AND name=N'IX_KB17_InBody')
CREATE NONCLUSTERED INDEX IX_KB17_InBody
ON dbo.CHI_SO_THE_HINH(MaHV,NgayDo DESC,MaInBody DESC)
INCLUDE(MaHLV,MaBuoiTap,ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM,BMI,GhiChu);

GO
