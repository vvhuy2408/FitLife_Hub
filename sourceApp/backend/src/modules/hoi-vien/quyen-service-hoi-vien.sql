-- Cài bởi DBA trong đúng CSDL demo sau Final.sql và hai SP check-in/đánh giá.
-- Không tạo login/user thật; chỉ nối role cũ để giữ quyền tương thích.
IF DATABASE_PRINCIPAL_ID(N'fitlife_member_api') IS NULL CREATE ROLE fitlife_member_api AUTHORIZATION dbo;

-- Giữ quyền cho user đã thuộc role dịch vụ của bản demo cũ.
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name=N'fitlife_huy_api' AND type='R')
 AND NOT EXISTS (SELECT 1 FROM sys.database_role_members
   WHERE role_principal_id=DATABASE_PRINCIPAL_ID(N'fitlife_member_api')
     AND member_principal_id=DATABASE_PRINCIPAL_ID(N'fitlife_huy_api'))
 ALTER ROLE fitlife_member_api ADD MEMBER fitlife_huy_api;

GRANT SELECT ON dbo.HOI_VIEN TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_NHANH TO fitlife_member_api;
GRANT SELECT ON dbo.NHAN_SU TO fitlife_member_api;
GRANT SELECT ON dbo.CHUC_VU TO fitlife_member_api;
GRANT SELECT ON dbo.LICH_SU_DIEU_CHUYEN TO fitlife_member_api;
GRANT SELECT ON dbo.THIET_BI TO fitlife_member_api;
GRANT SELECT ON dbo.DANG_KY_GOI TO fitlife_member_api;
GRANT SELECT ON dbo.GOI_DICH_VU TO fitlife_member_api;
GRANT SELECT ON dbo.LICH_SU_CHECKIN TO fitlife_member_api;
GRANT SELECT ON dbo.LICH_HEN_PT TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_TIET_BUOI_TAP TO fitlife_member_api;
GRANT SELECT ON dbo.DANH_GIA_PT TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_SO_THE_HINH TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_KiemTraCheckIn TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_GuiDanhGiaPT TO fitlife_member_api;
