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
-- Khóa X trên dòng KTV của câu UPDATE phối hợp với UPDLOCK của sp_DatLichHenSpa.
CREATE OR ALTER TRIGGER dbo.trg_GiuTrangThaiKtvLichSpa
ON dbo.KY_THUAT_VIEN AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i JOIN deleted d ON d.MaKTV=i.MaKTV
        JOIN dbo.LICH_HEN_SPA l WITH(UPDLOCK,HOLDLOCK) ON l.MaKTV=i.MaKTV AND l.TrangThai=N'DaDat'
        JOIN dbo.CA_DAY c WITH(HOLDLOCK) ON c.MaCa=l.MaCa
        WHERE i.TrangThai<>N'DangLamViec'
          AND DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),c.GioBatDau),CONVERT(DATETIME2(7),l.NgayHen))
              >=DATEADD(HOUR,7,SYSUTCDATETIME())
    ) THROW 56214,N'Phải xử lý lịch Spa sắp tới trước khi cho KTV nghỉ việc.',1;
END;
GO
-- Bảo vệ mọi INSERT/UPDATE/DELETE công tác, không thay thủ tục điều chuyển của Mỹ.
-- Với câu lệnh nhiều nhân sự: kiểm đủ cả mã cũ lẫn mã mới.
-- RB-REL-04: giữ kỳ công tác của lịch đã hoàn thành, không phụ thuộc ngày hiện tại.
-- Đường điều chuyển nên khóa dòng KTV trước công tác như đường đặt lịch;
-- nếu sửa trực tiếp theo thứ tự ngược, SQL có thể hủy một giao dịch do deadlock.
CREATE OR ALTER TRIGGER dbo.trg_GiuCongTacKtvLichSpa
ON dbo.LICH_SU_DIEU_CHUYEN AFTER INSERT,UPDATE,DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Affected TABLE(MaNV INT PRIMARY KEY);
    INSERT @Affected SELECT MaNV FROM inserted UNION SELECT MaNV FROM deleted;
    DECLARE @Locked INT;
    SELECT @Locked=k.MaKTV FROM dbo.KY_THUAT_VIEN k WITH(UPDLOCK,HOLDLOCK)
    JOIN @Affected a ON a.MaNV=k.MaKTV ORDER BY k.MaKTV;
    IF EXISTS (
        SELECT 1 FROM dbo.LICH_HEN_SPA l WITH(UPDLOCK,HOLDLOCK)
        JOIN @Affected a ON a.MaNV=l.MaKTV JOIN dbo.CA_DAY c WITH(HOLDLOCK) ON c.MaCa=l.MaCa
        WHERE (l.TrangThai=N'DaHoanThanh' OR (l.TrangThai=N'DaDat'
          AND DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),c.GioBatDau),CONVERT(DATETIME2(7),l.NgayHen))
              >=DATEADD(HOUR,7,SYSUTCDATETIME())))
          AND (1<>(SELECT COUNT_BIG(*) FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH(UPDLOCK,HOLDLOCK)
                    WHERE dc.MaNV=l.MaKTV AND dc.NgayBatDau<=l.NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=l.NgayHen))
               OR NOT EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH(UPDLOCK,HOLDLOCK)
                    WHERE dc.MaNV=l.MaKTV AND dc.MaCN=l.MaCN AND dc.NgayBatDau<=l.NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=l.NgayHen)))
    ) THROW 56215,N'Đổi công tác làm mất kỳ hợp lệ của lịch Spa đã hoàn thành hoặc lịch sắp tới; giữ lịch sử và xử lý lịch tương lai trước.',1;
END;
GO
