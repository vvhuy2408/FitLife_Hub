-- Task 8 / Vỹ. DBA chạy trong đúng CSDL demo đã cài Task 6/7 PT.
-- Chỉ tạo role/cấp quyền; không tạo login/user, không thêm ai vào role.
-- Ví dụ gán user do DBA chọn: ALTER ROLE flh_task8_service_pt ADD MEMBER [user_api];
SET NOCOUNT ON;
IF DATABASE_PRINCIPAL_ID(N'flh_task8_service_pt') IS NULL
    CREATE ROLE flh_task8_service_pt AUTHORIZATION dbo;
GO
GRANT EXECUTE ON OBJECT::dbo.sp_DatLichHenPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_HuyLichHenPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuLichTrongPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemLichDayPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_HoanThanhBuoiPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_LuuInBody TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_TraCuuHoSoPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_CapNhatTienDoBuoiPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemHieuSuatCaNhanPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemHieuSuatPTChiNhanh TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemHocVienPT TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_XemMucTieuTapLuyen TO flh_task8_service_pt;
GRANT EXECUTE ON OBJECT::dbo.sp_LuuMucTieuTapLuyen TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.DANG_KY_GOI TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.GOI_DICH_VU TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.CHI_NHANH TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.LICH_HEN_PT TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.HOI_VIEN TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.NHAN_SU TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.CA_DAY TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.CHI_TIET_BUOI_TAP TO flh_task8_service_pt;
GRANT SELECT ON OBJECT::dbo.CHI_SO_THE_HINH TO flh_task8_service_pt;
GO
