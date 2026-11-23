-- Cài bởi DBA trong đúng CSDL demo sau Final.sql và hai SP check-in/đánh giá.
-- Không tạo login/user thật, không tự thêm thành viên role.
IF DATABASE_PRINCIPAL_ID(N'fitlife_huy_api') IS NULL CREATE ROLE fitlife_huy_api AUTHORIZATION dbo;
GRANT SELECT ON dbo.HOI_VIEN TO fitlife_huy_api;
GRANT SELECT ON dbo.CHI_NHANH TO fitlife_huy_api;
GRANT SELECT ON dbo.NHAN_SU TO fitlife_huy_api;
GRANT SELECT ON dbo.CHUC_VU TO fitlife_huy_api;
GRANT SELECT ON dbo.LICH_SU_DIEU_CHUYEN TO fitlife_huy_api;
GRANT SELECT ON dbo.THIET_BI TO fitlife_huy_api;
GRANT SELECT ON dbo.DANG_KY_GOI TO fitlife_huy_api;
GRANT SELECT ON dbo.GOI_DICH_VU TO fitlife_huy_api;
GRANT SELECT ON dbo.LICH_SU_CHECKIN TO fitlife_huy_api;
GRANT SELECT ON dbo.LICH_HEN_PT TO fitlife_huy_api;
GRANT SELECT ON dbo.CHI_TIET_BUOI_TAP TO fitlife_huy_api;
GRANT SELECT ON dbo.DANH_GIA_PT TO fitlife_huy_api;
GRANT SELECT ON dbo.CHI_SO_THE_HINH TO fitlife_huy_api;
GRANT EXECUTE ON dbo.sp_KiemTraCheckIn TO fitlife_huy_api;
GRANT EXECUTE ON dbo.sp_GuiDanhGiaPT TO fitlife_huy_api;
