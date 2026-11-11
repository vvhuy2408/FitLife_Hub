-- Task 6 / BR-PKG07. Cài sau Final.sql. Giá bán mới có thể thay đổi.
CREATE OR ALTER TRIGGER dbo.trg_GiuQuyenLoiGoiDaDangKy
ON dbo.GOI_DICH_VU
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted d ON d.MaGoi = i.MaGoi
        WHERE (i.LoaiGoi IS DISTINCT FROM d.LoaiGoi
            OR i.ThoiHanThang IS DISTINCT FROM d.ThoiHanThang
            OR i.SoBuoiPT IS DISTINCT FROM d.SoBuoiPT)
          AND EXISTS (
              SELECT 1 FROM dbo.DANG_KY_GOI dk WITH (READCOMMITTEDLOCK)
              WHERE dk.MaGoi = i.MaGoi
          )
    )
        THROW 52620, N'Mã gói đã phát sinh đăng ký. Tạo mã mới để đổi loại hoặc định mức.', 1;
END;
GO
