/*
 Task 7 — Vỹ: quyền SQL theo database user, SQL Server 2022.
 Cài sau các SP Task6/7. Không tạo login/user hoặc gán mã thật tự động.
 DBA ánh xạ SID của database user vào bảng dưới và thêm đúng role.
 Các entry point pt_api lấy danh tính từ USER_ID(), không nhận mã người gọi.
 Không dùng EXECUTE AS OWNER; ownership chain dbo cho phép gọi SP nội bộ.
 Không dùng tài khoản db_owner/sysadmin hoặc shared login để chứng minh phân quyền.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
IF SCHEMA_ID(N'pt_api') IS NULL EXEC(N'CREATE SCHEMA pt_api AUTHORIZATION dbo;');
IF (SELECT principal_id FROM sys.schemas WHERE name=N'pt_api') <> DATABASE_PRINCIPAL_ID(N'dbo')
    THROW 57509, N'Schema pt_api phải thuộc dbo để chuỗi quyền có cùng chủ sở hữu.', 1;
IF OBJECT_ID(N'dbo.PT_DANH_TINH_SQL',N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PT_DANH_TINH_SQL
    (
        PrincipalSid VARBINARY(85) NOT NULL CONSTRAINT PK_PT_DANH_TINH_SQL PRIMARY KEY,
        Loai NVARCHAR(10) NOT NULL,
        MaHV INT NULL,
        MaNV INT NULL,
        CONSTRAINT FK_PT_DANH_TINH_SQL_HOI_VIEN FOREIGN KEY(MaHV) REFERENCES dbo.HOI_VIEN(MaHV),
        CONSTRAINT FK_PT_DANH_TINH_SQL_NHAN_SU FOREIGN KEY(MaNV) REFERENCES dbo.NHAN_SU(MaNV),
        CONSTRAINT CK_PT_DANH_TINH_SQL_Loai CHECK(
            (Loai=N'HoiVien' AND MaHV IS NOT NULL AND MaNV IS NULL)
            OR (Loai IN(N'PT',N'QuanLy') AND MaNV IS NOT NULL AND MaHV IS NULL))
    );
END;
IF DATABASE_PRINCIPAL_ID(N'flh_task7_hoi_vien') IS NULL CREATE ROLE flh_task7_hoi_vien AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_task7_pt') IS NULL CREATE ROLE flh_task7_pt AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID(N'flh_task7_quan_ly_pt') IS NULL CREATE ROLE flh_task7_quan_ly_pt AUTHORIZATION dbo;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_DanhTinh
    @Loai NVARCHAR(10), @Actor INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Actor=NULL;
    SELECT @Actor=CASE WHEN a.Loai=N'HoiVien' THEN a.MaHV ELSE a.MaNV END
    FROM dbo.PT_DANH_TINH_SQL a
    JOIN sys.database_principals p ON p.sid=a.PrincipalSid
    WHERE p.principal_id=USER_ID() AND a.Loai=@Loai;
    IF @Actor IS NULL THROW 57500,N'Database user chưa được ánh xạ đúng loại người gọi.',1;
    IF @Loai=N'PT' AND NOT EXISTS(
        SELECT 1 FROM dbo.HUAN_LUYEN_VIEN h
        JOIN dbo.NHAN_SU n ON n.MaNV=h.MaHLV
        JOIN dbo.CHUC_VU c ON c.MaChucVu=n.MaChucVu
        WHERE h.MaHLV=@Actor AND h.TrangThai=N'DangLamViec' AND c.TenCV=N'PT')
        THROW 57501,N'Người gọi phải là PT đang làm việc.',1;
    IF @Loai=N'QuanLy' AND NOT EXISTS(
        SELECT 1 FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU c ON c.MaChucVu=n.MaChucVu
        WHERE n.MaNV=@Actor AND c.TenCV IN(N'QuanLy',N'GiamDoc'))
        THROW 57502,N'Người gọi phải là quản lý hoặc giám đốc.',1;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_DatLichHenPT
    @MaDK INT, @MaHLV INT, @MaCN INT, @NgayTap DATE, @MaCa INT, @MaLichHen INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_DatLichHenPT @MaHV=@Actor,@MaDK=@MaDK,@MaHLV=@MaHLV,@MaCN=@MaCN,@NgayTap=@NgayTap,@MaCa=@MaCa,@MaLichHen=@MaLichHen OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_HuyLichHenPT
    @MaLichHen INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_HuyLichHenPT @MaHV=@Actor,@MaLichHen=@MaLichHen;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_HoanThanhBuoiPT
    @MaLichHen INT, @NoiDungTap NVARCHAR(500)=NULL, @GhiChuTienDo NVARCHAR(500)=NULL, @MaBuoiTap INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_HoanThanhBuoiPT @MaHLV=@Actor,@MaLichHen=@MaLichHen,@NoiDungTap=@NoiDungTap,@GhiChuTienDo=@GhiChuTienDo,@MaBuoiTap=@MaBuoiTap OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_CapNhatTienDoBuoiPT
    @MaBuoiTap INT, @NoiDungTap NVARCHAR(500)=NULL, @GhiChuTienDo NVARCHAR(500)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_CapNhatTienDoBuoiPT @MaHLV=@Actor,@MaBuoiTap=@MaBuoiTap,@NoiDungTap=@NoiDungTap,@GhiChuTienDo=@GhiChuTienDo;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_LuuInBody
    @MaHV INT, @MaBuoiTap INT, @NgayDo DATE, @ChieuCao DECIMAL(5,2), @CanNang DECIMAL(5,2), @TyLeMo_PBF DECIMAL(5,2), @KhoiLuongCo_SMM DECIMAL(5,2), @GhiChu NVARCHAR(255)=NULL, @MaInBody INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_LuuInBody @MaHLV=@Actor,@MaHV=@MaHV,@MaBuoiTap=@MaBuoiTap,@NgayDo=@NgayDo,@ChieuCao=@ChieuCao,@CanNang=@CanNang,@TyLeMo_PBF=@TyLeMo_PBF,@KhoiLuongCo_SMM=@KhoiLuongCo_SMM,@GhiChu=@GhiChu,@MaInBody=@MaInBody OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_GuiDanhGiaPT
    @MaBuoiTap INT, @SoSao INT, @NhanXet NVARCHAR(500)=NULL, @MaDanhGia INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_GuiDanhGiaPT @MaHV=@Actor,@MaBuoiTap=@MaBuoiTap,@SoSao=@SoSao,@NhanXet=@NhanXet,@MaDanhGia=@MaDanhGia OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemLichDayPT
    @NgayTap DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemLichDayPT @MaHLV=@Actor,@NgayTap=@NgayTap;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemHieuSuatCaNhanPT
    @Nam INT, @Thang INT, @NgayBaoCao DATE=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemHieuSuatCaNhanPT @MaHLV=@Actor,@Nam=@Nam,@Thang=@Thang,@NgayBaoCao=@NgayBaoCao;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemHieuSuatPTChiNhanh
    @MaCN INT, @Nam INT, @Thang INT, @NgayBaoCao DATE=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'QuanLy',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemHieuSuatPTChiNhanh @MaNguoiXem=@Actor,@MaCN=@MaCN,@Nam=@Nam,@Thang=@Thang,@NgayBaoCao=@NgayBaoCao;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemHocVienPT
    @NgayXem DATE=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'PT',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemHocVienPT @MaHLV=@Actor,@NgayXem=@NgayXem;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_TraCuuHoSoPT
    @MaCN INT, @NgayTap DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_TraCuuHoSoPT @MaCN=@MaCN,@NgayTap=@NgayTap;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_TraCuuLichTrongPT
    @MaCN INT, @NgayTap DATE, @MaHLV INT=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_TraCuuLichTrongPT @MaHV=@Actor,@MaCN=@MaCN,@NgayTap=@NgayTap,@MaHLV=@MaHLV;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_LuuMucTieuTapLuyen
    @LoaiMucTieu NVARCHAR(50), @CanNangMucTieu DECIMAL(5,2)=NULL, @HanHoanThanh DATE=NULL, @TrangThai NVARCHAR(20)=N'DangThucHien', @MaMucTieu INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_LuuMucTieuTapLuyen @MaHV=@Actor,@LoaiMucTieu=@LoaiMucTieu,@CanNangMucTieu=@CanNangMucTieu,@HanHoanThanh=@HanHoanThanh,@TrangThai=@TrangThai,@MaMucTieu=@MaMucTieu OUTPUT;
END;
GO
CREATE OR ALTER PROCEDURE pt_api.sp_XemMucTieuTapLuyen
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Actor INT;
    EXEC pt_api.sp_DanhTinh @Loai=N'HoiVien',@Actor=@Actor OUTPUT;
    EXEC dbo.sp_XemMucTieuTapLuyen @MaHV=@Actor;
END;
GO
GRANT EXECUTE ON OBJECT::pt_api.sp_DatLichHenPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_HuyLichHenPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_HoanThanhBuoiPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_CapNhatTienDoBuoiPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_LuuInBody TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_GuiDanhGiaPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemLichDayPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemHieuSuatCaNhanPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemHieuSuatPTChiNhanh TO flh_task7_quan_ly_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemHocVienPT TO flh_task7_pt;
GRANT EXECUTE ON OBJECT::pt_api.sp_TraCuuHoSoPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_TraCuuLichTrongPT TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_LuuMucTieuTapLuyen TO flh_task7_hoi_vien;
GRANT EXECUTE ON OBJECT::pt_api.sp_XemMucTieuTapLuyen TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.PT_DANH_TINH_SQL TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.MUC_TIEU_TAP_LUYEN TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_HONG_BUOI_TAP TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_HoanThanhBuoiPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_CapNhatTienDoBuoiPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_LuuInBody TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_GuiDanhGiaPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichDayPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatCaNhanPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatPTChiNhanh TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemHocVienPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuHoSoPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuLichTrongPT TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_LuuMucTieuTapLuyen TO flh_task7_hoi_vien;
DENY EXECUTE ON OBJECT::dbo.sp_XemMucTieuTapLuyen TO flh_task7_hoi_vien;
DENY SELECT ON OBJECT::dbo.fn_Task7HieuSuatPT TO flh_task7_hoi_vien;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.PT_DANH_TINH_SQL TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.MUC_TIEU_TAP_LUYEN TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_HONG_BUOI_TAP TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_HoanThanhBuoiPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_CapNhatTienDoBuoiPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_LuuInBody TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_GuiDanhGiaPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichDayPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatCaNhanPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatPTChiNhanh TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHocVienPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuHoSoPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuLichTrongPT TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_LuuMucTieuTapLuyen TO flh_task7_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemMucTieuTapLuyen TO flh_task7_pt;
DENY SELECT ON OBJECT::dbo.fn_Task7HieuSuatPT TO flh_task7_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.PT_DANH_TINH_SQL TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.LICH_HEN_PT TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANH_GIA_PT TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.MUC_TIEU_TAP_LUYEN TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.HOA_HONG_BUOI_TAP TO flh_task7_quan_ly_pt;
DENY SELECT,INSERT,UPDATE,DELETE ON OBJECT::dbo.DANG_KY_GOI TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_DatLichHenPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_HuyLichHenPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_HoanThanhBuoiPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_CapNhatTienDoBuoiPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_LuuInBody TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_GuiDanhGiaPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemLichDayPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatCaNhanPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHieuSuatPTChiNhanh TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemHocVienPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuHoSoPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_TraCuuLichTrongPT TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_LuuMucTieuTapLuyen TO flh_task7_quan_ly_pt;
DENY EXECUTE ON OBJECT::dbo.sp_XemMucTieuTapLuyen TO flh_task7_quan_ly_pt;
DENY SELECT ON OBJECT::dbo.fn_Task7HieuSuatPT TO flh_task7_quan_ly_pt;
GO
-- Ví dụ DBA, thay tên user/mã thật trong bản sao (không chạy tự động):
-- CREATE USER vy_pt FOR LOGIN [login_da_tao];
-- INSERT dbo.PT_DANH_TINH_SQL(PrincipalSid,Loai,MaNV)
-- SELECT sid,N'PT',123 FROM sys.database_principals WHERE name=N'vy_pt';
-- ALTER ROLE flh_task7_pt ADD MEMBER vy_pt;

