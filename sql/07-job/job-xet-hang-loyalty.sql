-- Task 7 / Quyên. CN21 — Job SQL Server Agent xét hạng Loyalty lúc 00:00 giờ Việt Nam.
-- Chạy file này trong CSDL đích (đã cài dbo.sp_XetHangLoyalty). Script tự lấy tên CSDL hiện tại
-- cho bước job, nên mỗi CSDL có một job riêng. Chạy lại để cài lại: job cũ cùng tên bị xóa trước.
--
-- Yêu cầu: SQL Server Developer/Standard/Enterprise có SQL Server Agent đang chạy.
-- SQL Server Express không có Agent: script chỉ in hướng dẫn và dừng, không báo lỗi.
-- Khi đó gọi tay: EXEC dbo.sp_XetHangLoyalty; (thủ tục chạy lại cùng đêm không đổi thêm gì).
--
-- Lịch Agent chạy theo giờ máy chủ. Script đổi 00:00 giờ Việt Nam (17:00 UTC) sang giờ máy chủ
-- theo độ lệch hiện tại, nên máy đặt múi giờ UTC+7 sẽ có lịch 00:00:00.
-- Mã lỗi: 5997x.

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Db SYSNAME = DB_NAME();

IF @Db IN (N'master', N'msdb', N'model', N'tempdb')
    THROW 59971, N'Hãy chạy script trong CSDL FitLife đích, không chạy trong CSDL hệ thống.', 1;

IF OBJECT_ID(N'dbo.sp_XetHangLoyalty', N'P') IS NULL
    THROW 59972, N'Chưa cài dbo.sp_XetHangLoyalty trong CSDL này (sp-xet-hang-loyalty.sql).', 1;

IF CONVERT(INT, SERVERPROPERTY('EngineEdition')) = 4
BEGIN
    PRINT N'SQL Server Express không có SQL Server Agent nên không tạo được job.';
    PRINT N'Để kiểm thử CN21, gọi tay: EXEC dbo.sp_XetHangLoyalty;';
    PRINT N'Muốn chạy job thật, dùng bản Developer (miễn phí) và bật SQL Server Agent.';
    RETURN;
END;

-- Độ lệch giờ máy chủ so với UTC, làm tròn 15 phút để bỏ sai số giữa hai lần đọc đồng hồ.
DECLARE @LechPhut INT = DATEDIFF(MINUTE, SYSUTCDATETIME(), SYSDATETIME());
SET @LechPhut = CONVERT(INT, ROUND(@LechPhut / 15.0, 0)) * 15;

-- 00:00 giờ Việt Nam = 17:00 UTC; quy sang phút trong ngày theo giờ máy chủ.
DECLARE @PhutTrongNgay INT = ((17 * 60 + @LechPhut) % 1440 + 1440) % 1440;
DECLARE @GioBatDau INT = (@PhutTrongNgay / 60) * 10000 + (@PhutTrongNgay % 60) * 100;   -- dạng HHMMSS

DECLARE @TenJob SYSNAME = LEFT(N'FitLife - CN21 xét hạng Loyalty 00:00 VN - ' + @Db, 128);
DECLARE @TenLich SYSNAME = LEFT(N'FitLife - 00:00 VN hằng ngày - ' + @Db, 128);
DECLARE @MoTa NVARCHAR(512) =
    N'CN21: gọi dbo.sp_XetHangLoyalty hằng đêm lúc 00:00 giờ Việt Nam. Thủ tục chỉ ghi LICH_SU_THAY_DOI_HANG khi hạng đổi; chạy lại cùng đêm không đổi thêm.';

IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = @TenJob)
    EXEC msdb.dbo.sp_delete_job @job_name = @TenJob, @delete_unused_schedule = 1;

EXEC msdb.dbo.sp_add_job
    @job_name    = @TenJob,
    @enabled     = 1,
    @description = @MoTa;

-- Thử lại 2 lần, cách 5 phút: an toàn vì thủ tục không cộng dồn khi chạy lại
-- và khóa ứng dụng chặn hai lượt chạy cùng lúc (lỗi 59302).
EXEC msdb.dbo.sp_add_jobstep
    @job_name          = @TenJob,
    @step_name         = N'Gọi dbo.sp_XetHangLoyalty',
    @subsystem         = N'TSQL',
    @database_name     = @Db,
    @command           = N'DECLARE @SoTK INT, @SoLen INT, @SoXuong INT;
EXEC dbo.sp_XetHangLoyalty
    @SoTaiKhoanXet = @SoTK OUTPUT,
    @SoLenHang     = @SoLen OUTPUT,
    @SoXuongHang   = @SoXuong OUTPUT;
PRINT CONCAT(N''CN21: đã xét '', @SoTK, N'' tài khoản; lên hạng '', @SoLen, N''; xuống hạng '', @SoXuong, N''.'');',
    @retry_attempts    = 2,
    @retry_interval    = 5,
    @on_success_action = 1,     -- kết thúc, báo thành công
    @on_fail_action    = 2;     -- kết thúc, báo thất bại

EXEC msdb.dbo.sp_add_jobschedule
    @job_name          = @TenJob,
    @name              = @TenLich,
    @enabled           = 1,
    @freq_type         = 4,     -- hằng ngày
    @freq_interval     = 1,
    @active_start_time = @GioBatDau;

EXEC msdb.dbo.sp_add_jobserver @job_name = @TenJob, @server_name = N'(local)';

SELECT j.name AS TenJob, s.name AS TenLich,
       STUFF(STUFF(RIGHT(CONCAT('000000', s.active_start_time), 6), 5, 0, ':'), 3, 0, ':') AS GioChayTheoGioMayChu,
       @LechPhut / 60.0 AS LechGioMayChuSoVoiUTC,
       js.database_name AS CSDL
FROM msdb.dbo.sysjobs j
JOIN msdb.dbo.sysjobschedules jsch ON jsch.job_id = j.job_id
JOIN msdb.dbo.sysschedules s ON s.schedule_id = jsch.schedule_id
JOIN msdb.dbo.sysjobsteps js ON js.job_id = j.job_id AND js.step_id = 1
WHERE j.name = @TenJob;

-- Cảnh báo nếu Agent chưa chạy (cần VIEW SERVER STATE; bỏ qua nếu không có quyền).
BEGIN TRY
    IF NOT EXISTS (SELECT 1 FROM sys.dm_server_services
                   WHERE servicename LIKE N'SQL Server Agent%' AND status_desc = N'Running')
        PRINT N'Cảnh báo: SQL Server Agent chưa chạy; job đã tạo nhưng sẽ không tự chạy.';
END TRY
BEGIN CATCH
    PRINT N'Không đọc được trạng thái SQL Server Agent; kiểm tra trong SSMS > SQL Server Agent.';
END CATCH;
GO

-- ============================================================
-- Kiểm tra sau khi cài (bỏ chú thích để chạy)
-- ============================================================
-- 1. Chạy job ngay một lần, không chờ 00:00:
-- DECLARE @TenJob SYSNAME = N'FitLife - CN21 xét hạng Loyalty 00:00 VN - ' + DB_NAME();
-- EXEC msdb.dbo.sp_start_job @job_name = @TenJob;
--
-- 2. Xem kết quả các lần chạy (step_id 1 chứa câu PRINT số tài khoản xét/lên/xuống hạng):
-- SELECT TOP (20) h.run_date, h.run_time, h.step_id, h.run_status, h.message
-- FROM msdb.dbo.sysjobhistory h
-- JOIN msdb.dbo.sysjobs j ON j.job_id = h.job_id
-- WHERE j.name = N'FitLife - CN21 xét hạng Loyalty 00:00 VN - ' + DB_NAME()
-- ORDER BY h.instance_id DESC;
-- run_status: 1 = thành công, 0 = lỗi, 2 = đang thử lại.
--
-- 3. Đối soát dữ liệu: số dòng lịch sử đổi hạng của đêm nay theo giờ Việt Nam
-- SELECT COUNT(*) FROM dbo.LICH_SU_THAY_DOI_HANG
-- WHERE CONVERT(DATE, DATEADD(HOUR, 7, NgayDoiHang)) = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
--
-- 4. Gỡ job:
-- EXEC msdb.dbo.sp_delete_job @job_name = N'FitLife - CN21 xét hạng Loyalty 00:00 VN - <tên CSDL>';
