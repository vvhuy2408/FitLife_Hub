/* Task 3 — Vỹ: KB2-TH05. Mở HAI kết nối SSMS độc lập bằng bản sao file này.
   TRANH_CA: hai HV/đăng ký khác nhau tranh cùng PT/ngày/ca.
   TRANH_BUOI_CUOI: cùng HV/đăng ký, còn đúng 1 buổi khả dụng, đặt hai ca khác
   không chồng giờ của cùng PT/ngày. Unique lịch không tự chặn giữ quá số buổi.
   Cùng bộ tham số và biến thể, khác @Phien=1/2, cùng mốc UTC tối đa 60 giây tới.
   File dừng mặc định. Chưa có EXEC thật, không giả lập đặt lịch bằng INSERT.
   Không chạy file này bên trong khung-do-chung.sql: WAITFOR phải ngoài phần đo.
   Đợi đủ hai phiên kết thúc, lưu phản hồi rồi chụp SAU mọi đăng ký liên quan.
*/
SET NOCOUNT ON;
-- Loại toàn bộ preflight và WAITFOR khỏi phần đo, kể cả session còn bật đo cũ.
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
DECLARE @DaTichHopLenhThat BIT = 0;
DECLARE @BienThe NVARCHAR(30) = NULL; -- TRANH_CA hoặc TRANH_BUOI_CUOI.
DECLARE @Phien TINYINT = NULL; -- 1 ở cửa sổ thứ nhất, 2 ở cửa sổ thứ hai.
DECLARE @NhanLuot NVARCHAR(100) = NULL;
DECLARE @MaHV1 INT = NULL;
DECLARE @MaDK1 INT = NULL;
DECLARE @MaHV2 INT = NULL;
DECLARE @MaDK2 INT = NULL;
DECLARE @MaHLV INT = NULL;
DECLARE @MaCN INT = NULL;
DECLARE @NgayTap DATE = NULL;
DECLARE @MaCa1 INT = NULL;
DECLARE @MaCa2 INT = NULL;
DECLARE @BatDauUTC DATETIME2(3) = NULL;
DECLARE @BatDo BIT = 0; -- 1: lấy STATISTICS IO/TIME quanh khối EXEC, sau WAITFOR.

IF @DaTichHopLenhThat <> 1
    THROW 52140, N'Chưa gắn lệnh đặt lịch thật; file đồng thời hiện chỉ là khung.', 1;
IF @BienThe IS NULL OR @BienThe NOT IN (N'TRANH_CA', N'TRANH_BUOI_CUOI')
    OR @Phien IS NULL OR @Phien NOT IN (1, 2)
    OR NULLIF(LTRIM(RTRIM(@NhanLuot)), N'') IS NULL
    OR @MaHV1 IS NULL OR @MaDK1 IS NULL OR @MaHV2 IS NULL OR @MaDK2 IS NULL
    OR @MaHLV IS NULL OR @MaCN IS NULL OR @NgayTap IS NULL
    OR @MaCa1 IS NULL OR @MaCa2 IS NULL
    OR @BatDauUTC IS NULL
    THROW 52141, N'Điền biến thể, phiên, nhãn lượt, hai bộ HV/đăng ký/ca, PT/chi nhánh/ngày/mốc UTC.', 1;
IF @BienThe = N'TRANH_CA'
    AND (@MaHV1 = @MaHV2 OR @MaDK1 = @MaDK2 OR @MaCa1 <> @MaCa2)
    THROW 52142, N'TRANH_CA cần HV/đăng ký khác nhau và cùng mã ca.', 1;
IF @BienThe = N'TRANH_BUOI_CUOI'
    AND (@MaHV1 <> @MaHV2 OR @MaDK1 <> @MaDK2 OR @MaCa1 = @MaCa2)
    THROW 52147, N'TRANH_BUOI_CUOI cần cùng HV/đăng ký và hai mã ca khác nhau.', 1;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb') OR @@TRANCOUNT <> 0
    THROW 52143, N'Chọn CSDL thử; mỗi phiên phải bắt đầu ngoài transaction cũ.', 1;

-- Kiểm tra dữ liệu trước chờ/đo. Chạy kb2-kiem-tra-dau-vao.sql cho mỗi bộ mã
-- trước khi hẹn mốc; các kiểm tra sau không thay giao dịch/khóa trong thủ tục.
IF NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WHERE MaCa = @MaCa1)
    OR NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WHERE MaCa = @MaCa2)
    THROW 52148, N'Hai mã ca phải tồn tại trong bộ dữ liệu thử.', 1;
IF @BienThe = N'TRANH_BUOI_CUOI'
BEGIN
    IF EXISTS
    (
        SELECT 1 FROM dbo.CA_DAY c1 CROSS JOIN dbo.CA_DAY c2
        WHERE c1.MaCa = @MaCa1 AND c2.MaCa = @MaCa2
          AND c1.GioBatDau < c2.GioKetThuc AND c2.GioBatDau < c1.GioKetThuc
    )
        THROW 52149, N'Hai ca tranh buổi cuối phải không chồng giờ; được phép tiếp giáp.', 1;
    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.DANG_KY_GOI dk
        WHERE dk.MaDK = @MaDK1 AND dk.MaHV = @MaHV1
          AND CONVERT(BIGINT, dk.SoBuoiConLai) -
              (SELECT COUNT_BIG(*) FROM dbo.LICH_HEN_PT lh
               WHERE lh.MaDK = dk.MaDK AND lh.TrangThai = N'DaDat') = 1
    )
        THROW 52150, N'TRANH_BUOI_CUOI cần đăng ký đúng chủ còn đúng 1 buổi chưa giữ chỗ trước chờ.', 1;
END;

DECLARE @ChoMs BIGINT = DATEDIFF_BIG(MILLISECOND, SYSUTCDATETIME(), @BatDauUTC);
IF @ChoMs <= 0 OR @ChoMs > 60000
    THROW 52144, N'Chọn cùng mốc UTC còn ở phía trước và cách hiện tại không quá 60 giây.', 1;
DECLARE @KhoangCho TIME(3) = CONVERT(TIME(3), DATEADD(MILLISECOND,
    CONVERT(INT, @ChoMs), CONVERT(DATETIME2(3), '19000101', 112)));
DECLARE @MaHV INT = CASE @Phien WHEN 1 THEN @MaHV1 ELSE @MaHV2 END;
DECLARE @MaDK INT = CASE @Phien WHEN 1 THEN @MaDK1 ELSE @MaDK2 END;
DECLARE @MaCa INT = CASE @Phien WHEN 1 THEN @MaCa1 ELSE @MaCa2 END;
DECLARE @DaGoiThuTuc BIT = 0;
-- Tắt statistics trước chờ, kể cả session trước đó còn bật.
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
SELECT @NhanLuot AS NhanLuot, @BienThe AS BienThe, @Phien AS Phien, @@SPID AS SessionID,
       @MaHV AS MaHV, @MaDK AS MaDK, @MaHLV AS MaHLV, @MaCN AS MaCN,
       @NgayTap AS NgayTap, @MaCa AS MaCa, @BatDauUTC AS MocHenUTC,
       N'Sẵn sàng chờ; chưa thực hiện đặt lịch.' AS TrangThai;
WAITFOR DELAY @KhoangCho;

DECLARE @GoiLucUTC DATETIME2(7) = NULL;
DECLARE @TraVeLucUTC DATETIME2(7) = NULL;
BEGIN TRY
    IF @BatDo = 1
    BEGIN
        SET STATISTICS IO ON;
        SET STATISTICS TIME ON;
    END;
    /* TODO — gắn cùng lệnh EXEC đặt lịch thật ở CẢ HAI bản sao, tại chỗ bên dưới.
       Dùng @MaHV, @MaDK, @MaHLV, @MaCN, @NgayTap, @MaCa của phiên này.
       Cách xác thực người gọi phải đúng HV tương ứng; tự gửi mã chưa chứng minh quyền.
       Giữ hai mốc ngay sát trước/sau EXEC, không xen SELECT/đối soát hoặc xử lý cờ.
       Sau mốc TraVeLucUTC mới đặt SET @DaGoiThuTuc = 1 và đọc phản hồi thật.
       Nếu thủ tục trả mã lỗi thay vì THROW, lưu mã/phản hồi đó; trả về không đồng
       nghĩa thành công. Không ghi cứng kết quả thắng/thua trong khung này.
       Không thêm transaction/khóa/chờ giả để làm một phiên thắng theo ý định.
    */
    SET @GoiLucUTC = SYSUTCDATETIME();
    /* TODO: EXEC đặt lịch thật, nhận phản hồi theo chữ ký đã thống nhất. */
    SET @TraVeLucUTC = SYSUTCDATETIME();
    -- TODO: chỉ sau khi có EXEC thật mới thêm SET @DaGoiThuTuc = 1 ở đây.
    IF @DaGoiThuTuc <> 1
        THROW 52145, N'Chưa có EXEC thật trong khối TODO, chưa thử đặt lịch đồng thời.', 1;
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    IF @@TRANCOUNT <> 0
        THROW 52146, N'Thủ tục để lại transaction mở; cần xử lý trước khi đối soát.', 1;
    SELECT @NhanLuot AS NhanLuot, @BienThe AS BienThe, @Phien AS Phien, @@SPID AS SessionID,
           @MaHV AS MaHV, @MaDK AS MaDK, @MaCa AS MaCa,
           @GoiLucUTC AS GoiLucUTC, @TraVeLucUTC AS TraVeLucUTC,
           N'Đã trả về; kiểm tra phản hồi thật và trạng thái chung trước khi kết luận.' AS TrangThai;
END TRY
BEGIN CATCH
    -- Chụp ngay khi EXEC ném lỗi; giữ nguyên mốc đã có nếu lỗi xảy ra sau EXEC.
    IF @TraVeLucUTC IS NULL SET @TraVeLucUTC = SYSUTCDATETIME();
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    SELECT @NhanLuot AS NhanLuot, @BienThe AS BienThe, @Phien AS Phien, @@SPID AS SessionID,
           @MaHV AS MaHV, @MaDK AS MaDK, @MaCa AS MaCa,
           @GoiLucUTC AS GoiLucUTC, @TraVeLucUTC AS TraVeLucUTC,
           ERROR_NUMBER() AS MaLoiSQL, ERROR_MESSAGE() AS ThongBaoSQL,
           @@TRANCOUNT AS TranCount, XACT_STATE() AS XactState;
    THROW;
END CATCH;
-- Mốc hẹn chỉ giúp gửi gần nhau, không chứng minh hai giao dịch đã chồng thời gian.
-- Hai khoảng gọi chồng nhau cũng chưa tự chứng minh tranh khóa bên trong CSDL.
-- Giữ đủ log hai phiên, bằng chứng chờ/khóa nếu kết luận cơ chế đồng thời đã chạy.
-- Cả hai biến thể kỳ vọng đúng 1 đặt thành công; SoBuoiConLai không đổi khi đặt.
-- TRANH_BUOI_CUOI: tổng số lịch DaDat của MaDK chỉ được tăng 1, khả dụng còn 0.
