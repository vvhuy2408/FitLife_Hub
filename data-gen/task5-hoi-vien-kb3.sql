-- Task 5 / Quyên. 7 hội viên thử KB3 (HV_A..HV_G). Chạy sau dữ liệu của Mỹ, trước task5-hoa-don-kho-loyalty.sql.
SET NOCOUNT ON;
SET XACT_ABORT ON;

-- Để NULL thì tự tìm: chi nhánh A và lễ tân A.
DECLARE @MaCN_Ban   INT = NULL;
DECLARE @MaNV_LeTan INT = NULL;

DECLARE @NgayDangKyVN DATETIME2(0) = '2025-11-15T09:00:00';

IF @MaCN_Ban IS NULL
    SELECT @MaCN_Ban = MIN(MaCN) FROM dbo.CHI_NHANH;

IF @MaCN_Ban IS NULL
    THROW 52001, N'Chua co CHI_NHANH. Hay chay du lieu cua My truoc.', 1;

IF @MaNV_LeTan IS NULL
    SELECT TOP (1) @MaNV_LeTan = ns.MaNV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ls
      ON ls.MaNV = ns.MaNV AND ls.MaCN = @MaCN_Ban
     AND ls.NgayBatDau <= CAST(@NgayDangKyVN AS DATE)
     AND (ls.NgayKetThuc IS NULL OR ls.NgayKetThuc >= CAST(@NgayDangKyVN AS DATE))
    WHERE cv.TenCV COLLATE Latin1_General_100_CI_AI LIKE N'%le tan%'
    ORDER BY ns.MaNV;

IF @MaNV_LeTan IS NULL
    THROW 52002, N'Khong tim thay le tan dang cong tac tai chi nhanh ban ngay 15/11/2025. Gan @MaNV_LeTan thu cong.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.HOI_VIEN (HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
    SELECT v.HoTen, v.SDT, NULL, v.CCCD, v.GioiTinh, v.NgaySinh,
           DATEADD(HOUR, -7, @NgayDangKyVN), @MaCN_Ban, @MaNV_LeTan
    FROM (VALUES
        (N'KB3 HV_A Nguyen Thu An',   '0919300001', '079300000001', N'Nu',  CAST('1998-03-12' AS DATE)),
        (N'KB3 HV_B Tran Minh Bao',   '0919300002', '079300000002', N'Nam', CAST('1990-07-25' AS DATE)),
        (N'KB3 HV_C Le Hoai Chau',    '0919300003', '079300000003', N'Nu',  CAST('2000-11-02' AS DATE)),
        (N'KB3 HV_D Pham Quoc Dung',  '0919300004', '079300000004', N'Nam', CAST('1995-01-30' AS DATE)),
        (N'KB3 HV_E Vo Ngoc Em',      '0919300005', '079300000005', N'Nu',  CAST('1993-05-18' AS DATE)),
        (N'KB3 HV_F Dang Thanh Phong','0919300006', '079300000006', N'Nam', CAST('2001-09-09' AS DATE)),
        (N'KB3 HV_G Bui Gia Han',     '0919300007', '079300000007', N'Nu',  CAST('1997-12-21' AS DATE))
    ) v (HoTen, SDT, CCCD, GioiTinh, NgaySinh)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN h WHERE h.SDT = v.SDT);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT MaHV, HoTen, SDT, MaCN, MaNV,
       DATEADD(HOUR, 7, NgayDangKy) AS NgayDangKyVN
FROM dbo.HOI_VIEN
WHERE SDT LIKE '09193000%'
ORDER BY SDT;
