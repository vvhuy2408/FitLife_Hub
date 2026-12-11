-- Cài sau task7-tra-cuu-hoi-vien.sql và quyen-service-hoi-vien.sql.
-- Một login dịch vụ dùng chung; API phải lấy vai trò/chi nhánh từ phiên xác thực.
IF DATABASE_PRINCIPAL_ID(N'fitlife_member_api') IS NULL CREATE ROLE fitlife_member_api AUTHORIZATION dbo;
GRANT EXECUTE ON dbo.sp_DanhSachCheckInTheoGio TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_HoiVienCanChamSoc TO fitlife_member_api;
