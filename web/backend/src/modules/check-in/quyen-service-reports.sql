-- Cài sau task7-tra-cuu-hoi-vien.sql và quyen-service-huy.sql.
-- Một login dịch vụ dùng chung; API phải lấy vai trò/chi nhánh từ phiên xác thực.
IF DATABASE_PRINCIPAL_ID(N'fitlife_huy_api') IS NULL CREATE ROLE fitlife_huy_api AUTHORIZATION dbo;
GRANT EXECUTE ON dbo.sp_DanhSachCheckInTheoGio TO fitlife_huy_api;
GRANT EXECUTE ON dbo.sp_HoiVienCanChamSoc TO fitlife_huy_api;
