-- DBA chạy sau quyen-service-hoi-vien.sql và SP Spa trong đúng CSDL triển khai.
GRANT SELECT ON dbo.HOA_DON TO fitlife_member_api;
GRANT SELECT ON dbo.CHI_TIET_HOA_DON TO fitlife_member_api;
GRANT SELECT ON dbo.CHUYEN_MON TO fitlife_member_api;
GRANT SELECT ON dbo.KY_THUAT_VIEN TO fitlife_member_api;
GRANT SELECT ON dbo.KTV_CHUYEN_MON TO fitlife_member_api;
GRANT SELECT ON dbo.CA_DAY TO fitlife_member_api;
GRANT SELECT ON dbo.LICH_HEN_SPA TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_DatLichHenSpa TO fitlife_member_api;
GRANT EXECUTE ON dbo.sp_HuyLichHenSpa TO fitlife_member_api;
