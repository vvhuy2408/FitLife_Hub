/* Task 3 — Vỹ: KB2-TH05. Mở HAI kết nối SSMS độc lập bằng bản sao file này.
   Cùng bộ tham số, khác @Phien=1/2, cùng mốc UTC tối đa 60 giây phía trước.
   File dừng mặc định. Chưa có EXEC thật, không giả lập đặt lịch bằng INSERT.
   Không chạy file này bên trong khung-do-chung.sql: WAITFOR phải ngoài phần đo.
   Đợi đủ hai phiên kết thúc, lưu phản hồi, rồi chụp SAU cho CẢ HAI đăng ký.
*/
SET NOCOUNT ON;
DECLARE @DaTichHopLenhThat BIT = 0;
DECLARE @Phien TINYINT = NULL; -- 1 ở cửa sổ thứ nhất, 2 ở cửa sổ thứ hai.
DECLARE @NhanLuot NVARCHAR(100) = NULL;
DECLARE @MaHV1 INT = NULL;
DECLARE @MaDK1 INT = NULL;
DECLARE @MaHV2 INT = NULL;
DECLARE @MaDK2 INT = NULL;
DECLARE @MaHLV INT = NULL;
DECLARE @MaCN INT = NULL;
DECLARE @NgayTap DATE = NULL;
DECLARE @MaCa INT = NULL;
DECLARE @BatDauUTC DATETIME2(3) = NULL;
DECLARE @BatDo BIT = 0; -- 1: lấy STATISTICS IO/TIME quanh khối EXEC, sau WAITFOR.

IF @DaTichHopLenhThat <> 1
    THROW 52140, N'Chưa gắn lệnh đặt lịch thật; file đồng thời hiện chỉ là khung.', 1;
IF @Phien IS NULL OR @Phien NOT IN (1, 2)
    OR NULLIF(LTRIM(RTRIM(@NhanLuot)), N'') IS NULL
    OR @MaHV1 IS NULL OR @MaDK1 IS NULL OR @MaHV2 IS NULL OR @MaDK2 IS NULL
    OR @MaHLV IS NULL OR @MaCN IS NULL OR @NgayTap IS NULL OR @MaCa IS NULL
    OR @BatDauUTC IS NULL
    THROW 52141, N'Điền phiên, nhãn lượt, hai hội viên/đăng ký và PT/chi nhánh/ngày/ca/mốc UTC.', 1;
IF @MaHV1 = @MaHV2 OR @MaDK1 = @MaDK2
    THROW 52142, N'TH05 dùng hai hội viên và hai đăng ký khác nhau để tách lỗi trùng hội viên.', 1;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb') OR @@TRANCOUNT <> 0
    THROW 52143, N'Chọn CSDL thử; mỗi phiên phải bắt đầu ngoài transaction cũ.', 1;

DECLARE @ChoMs BIGINT = DATEDIFF_BIG(MILLISECOND, SYSUTCDATETIME(), @BatDauUTC);
IF @ChoMs <= 0 OR @ChoMs > 60000
    THROW 52144, N'Chọn cùng mốc UTC còn ở phía trước và cách hiện tại không quá 60 giây.', 1;
DECLARE @KhoangCho TIME(3) = CONVERT(TIME(3), DATEADD(MILLISECOND,
    CONVERT(INT, @ChoMs), CONVERT(DATETIME2(3), '19000101', 112)));
DECLARE @MaHV INT = CASE @Phien WHEN 1 THEN @MaHV1 ELSE @MaHV2 END;
DECLARE @MaDK INT = CASE @Phien WHEN 1 THEN @MaDK1 ELSE @MaDK2 END;
DECLARE @DaGoiThuTuc BIT = 0;
-- Tắt statistics trước chờ, kể cả session trước đó còn bật.
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
SELECT @NhanLuot AS NhanLuot, @Phien AS Phien, @@SPID AS SessionID,
       @MaHV AS MaHV, @MaDK AS MaDK, @BatDauUTC AS MocHenUTC,
       N'Sẵn sàng chờ; chưa thực hiện đặt lịch.' AS TrangThai;
WAITFOR DELAY @KhoangCho;

DECLARE @GoiLucUTC DATETIME2(7) = SYSUTCDATETIME();
BEGIN TRY
    IF @BatDo = 1
    BEGIN
        SET STATISTICS IO ON;
        SET STATISTICS TIME ON;
    END;
    /* TODO — gắn cùng lệnh EXEC đặt lịch thật ở CẢ HAI bản sao.
       Dùng @MaHV, @MaDK, @MaHLV, @MaCN, @NgayTap, @MaCa của phiên này.
       Cách xác thực người gọi phải đúng HV tương ứng; tự gửi mã chưa chứng minh quyền.
       Sau EXEC đặt SET @DaGoiThuTuc = 1; lấy mã lịch/phản hồi theo chữ ký thật.
       Không thêm transaction/khóa/chờ giả để làm một phiên thắng theo ý định.
    */
    IF @DaGoiThuTuc <> 1
        THROW 52145, N'Chưa có EXEC thật trong khối TODO, chưa thử đặt lịch đồng thời.', 1;
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    IF @@TRANCOUNT <> 0
        THROW 52146, N'Thủ tục để lại transaction mở; cần xử lý trước khi đối soát.', 1;
    SELECT @NhanLuot AS NhanLuot, @Phien AS Phien, @@SPID AS SessionID,
           @MaHV AS MaHV, @MaDK AS MaDK, @GoiLucUTC AS GoiLucUTC,
           SYSUTCDATETIME() AS TraVeLucUTC,
           N'Đã trả về; kiểm tra phản hồi thật và trạng thái chung trước khi kết luận.' AS TrangThai;
END TRY
BEGIN CATCH
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    SELECT @NhanLuot AS NhanLuot, @Phien AS Phien, @@SPID AS SessionID,
           @GoiLucUTC AS GoiLucUTC, SYSUTCDATETIME() AS TraVeLucUTC,
           ERROR_NUMBER() AS MaLoiSQL, ERROR_MESSAGE() AS ThongBaoSQL,
           @@TRANCOUNT AS TranCount, XACT_STATE() AS XactState;
    THROW;
END CATCH;
-- Mốc hẹn chỉ giúp gửi gần nhau, không chứng minh hai giao dịch đã chồng thời gian.
-- Giữ đủ log hai phiên; chưa có đúng 1 yêu cầu thành công thì chưa đạt TH05.
