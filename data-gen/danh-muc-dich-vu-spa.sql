/* Nạp danh mục dịch vụ Spa sau schema. Có thể chạy lại. */
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.CHUYEN_MON (TenChuyenMon, LoaiChuyenMon)
    SELECT d.TenChuyenMon, N'Spa'
    FROM (VALUES (N'Massage thư giãn toàn thân'),
                 (N'Massage cơ sau tập'),
                 (N'Massage đá nóng')) d(TenChuyenMon)
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.CHUYEN_MON c WITH (UPDLOCK, HOLDLOCK)
        WHERE c.TenChuyenMon = d.TenChuyenMon AND c.LoaiChuyenMon = N'Spa'
    );
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
