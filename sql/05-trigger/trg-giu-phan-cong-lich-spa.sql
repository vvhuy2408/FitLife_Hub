/* BR-SPA07. Cho thu hồi phân công sau khi đã xử lý lịch tương lai bị ảnh hưởng. */
CREATE OR ALTER TRIGGER dbo.trg_GiuPhanCongLichSpa
ON dbo.KTV_CHUYEN_MON
AFTER DELETE, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @HienTaiVN DATETIME2(7) = DATEADD(HOUR, 7, SYSUTCDATETIME());

    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN dbo.LICH_HEN_SPA l WITH (UPDLOCK, HOLDLOCK)
          ON l.MaKTV = d.MaKTV AND l.MaChuyenMon = d.MaChuyenMon AND l.TrangThai = N'DaDat'
        JOIN dbo.CA_DAY c WITH (HOLDLOCK) ON c.MaCa = l.MaCa
        WHERE l.NgayHen >= CONVERT(DATE, @HienTaiVN)
          AND DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), c.GioBatDau),
                       CONVERT(DATETIME2(7), l.NgayHen)) >= @HienTaiVN
          AND NOT EXISTS (
              SELECT 1 FROM inserted i
              WHERE i.MaKTV = d.MaKTV AND i.MaChuyenMon = d.MaChuyenMon
          )
    )
        THROW 56213, N'Phải xử lý lịch Spa sắp tới trước khi thu hồi phân công.', 1;
END;
GO
