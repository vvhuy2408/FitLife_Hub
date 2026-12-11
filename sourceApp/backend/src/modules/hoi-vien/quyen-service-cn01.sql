-- DBA chạy sau task7-hoi-vien-the.sql và quyen-service-hoi-vien.sql trong đúng CSDL.
-- Login dịch vụ tin cậy; API kiểm tra vai trò lễ tân, không cấp DML trực tiếp.
GRANT EXECUTE ON dbo.sp_DangKyHoiVien TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_QuanLyTheHoiVien TO fitlife_member_api;
GRANT SELECT ON dbo.THE_HOI_VIEN TO fitlife_member_api;
GRANT SELECT ON dbo.TAI_KHOAN_LOYALTY TO fitlife_member_api;
GRANT SELECT ON dbo.HANG_HOI_VIEN TO fitlife_member_api;
GRANT SELECT ON dbo.HOA_DON TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_TIET_HOA_DON TO fitlife_member_api;
