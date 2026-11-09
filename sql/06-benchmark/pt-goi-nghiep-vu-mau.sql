/* Task 3 — Vỹ. KHUNG CHỜ TÍCH HỢP lệnh gọi thật, không phải thủ tục nghiệp vụ.
   Tạo bản sao cho từng TH/biến thể. Điền dữ liệu từ manifest; không đo file này.
   Sau khi có thủ tục: thay khối TODO bằng đúng EXEC và cách xác thực đã thống nhất.
   MaNguoiGoi chỉ ghi đầu vào dự kiến; tự điền mã không chứng minh đã xác thực.
   Không thêm INSERT/UPDATE thay cho thủ tục, không tự bọc BEGIN TRAN/ROLLBACK.
   Khi đo bằng bộ Huy, dùng bản sao chỉ chứa tham số + đúng EXEC đã tích hợp;
   các guard, bản chụp, PRINT/SELECT chẩn đoán của file này nằm ngoài phần đo.
*/
SET NOCOUNT ON;
DECLARE @DaTichHopLenhThat BIT = 0; -- Chỉ đổi thành 1 khi đã thay TODO.
DECLARE @MaTinhHuong VARCHAR(20) = NULL; -- Ví dụ: KB2-TH01 hoặc KB6-TH05b.
DECLARE @ThaoTac VARCHAR(20) = NULL; -- DAT_LICH / HOAN_THANH / THEM_INBODY / SUA_INBODY.
DECLARE @MaNguoiGoi INT = NULL; -- HV đối với đặt lịch; PT đối với hoàn thành/InBody.
DECLARE @MaHV INT = NULL;
DECLARE @MaDK INT = NULL;
DECLARE @MaHLV INT = NULL;
DECLARE @MaCN INT = NULL;
DECLARE @NgayTap DATE = NULL;
DECLARE @MaCa INT = NULL;
DECLARE @MaLichHen INT = NULL;
DECLARE @MaBuoiTap INT = NULL;
DECLARE @MaInBody INT = NULL; -- Bắt buộc khi sửa.
DECLARE @NgayDo DATE = NULL;
DECLARE @ChieuCao DECIMAL(5,2) = 170.00;
DECLARE @CanNang DECIMAL(5,2) = 65.00;
DECLARE @TyLeMo_PBF DECIMAL(5,2) = 18.00;
DECLARE @KhoiLuongCo_SMM DECIMAL(5,2) = 30.00;
DECLARE @NoiDungTap NVARCHAR(500) = N'Nội dung tập của tình huống';
DECLARE @GhiChuTienDo NVARCHAR(500) = N'Ghi chú của tình huống';
DECLARE @GhiChu NVARCHAR(255) = N'InBody của tình huống';

IF @DaTichHopLenhThat <> 1
    THROW 52130, N'Chưa gắn lệnh gọi nghiệp vụ thật. File hiện chỉ là khung chuẩn bị.', 1;
IF NULLIF(LTRIM(RTRIM(@MaTinhHuong)), '') IS NULL OR @MaNguoiGoi IS NULL
    OR @ThaoTac IS NULL
    OR @ThaoTac NOT IN ('DAT_LICH', 'HOAN_THANH', 'THEM_INBODY', 'SUA_INBODY')
    THROW 52131, N'Điền mã tình huống, người gọi và thao tác hợp lệ.', 1;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb') OR @@TRANCOUNT <> 0
    THROW 52132, N'Chọn CSDL thử và kết thúc transaction cũ trước khi gọi nghiệp vụ.', 1;
IF @ThaoTac = 'DAT_LICH' AND (@MaHV IS NULL OR @MaDK IS NULL
    OR @MaHLV IS NULL OR @MaCN IS NULL OR @NgayTap IS NULL OR @MaCa IS NULL)
    THROW 52133, N'Đặt lịch cần đủ MaHV, MaDK, MaHLV, MaCN, NgayTap và MaCa.', 1;
IF @ThaoTac = 'HOAN_THANH' AND @MaLichHen IS NULL
    THROW 52134, N'Hoàn thành cần MaLichHen thật của tình huống.', 1;
IF @ThaoTac IN ('THEM_INBODY', 'SUA_INBODY') AND (@MaBuoiTap IS NULL
    OR @MaHV IS NULL OR @MaHLV IS NULL OR @NgayDo IS NULL)
    THROW 52135, N'InBody cần MaBuoiTap, MaHV, MaHLV và NgayDo.', 1;
IF @ThaoTac = 'SUA_INBODY' AND @MaInBody IS NULL
    THROW 52136, N'Sửa InBody cần MaInBody thật.', 1;

-- Không chặn số đo sai/chủ sai/PT sai tại đây: đó là đầu vào của TH từ chối.
-- TH05a chưa có MaBuoiTap: cần điểm gọi cho phép chọn lịch, xem hướng dẫn.
DECLARE @DaGoiThuTuc BIT = 0;
DECLARE @BatDauUTC DATETIME2(7) = SYSUTCDATETIME();
BEGIN TRY
    /* TODO — thay toàn bộ khối này:
       1. Gắn đúng cách xác thực người gọi do chủ thủ tục/API cung cấp.
       2. Chỉ gọi MỘT thao tác tương ứng @ThaoTac bằng EXEC thật.
       3. Lấy mã lịch/buổi/InBody và phản hồi theo chữ ký thật, lưu cùng minh chứng.
       4. Sau EXEC đặt SET @DaGoiThuTuc = 1;
       Chưa biết tên/tham số nên không đặt tên thủ tục giả trong khung.
    */
    IF @DaGoiThuTuc <> 1
        THROW 52137, N'Chưa có EXEC trong khối TODO; không ghi nhận đã chạy nghiệp vụ.', 1;

    IF @@TRANCOUNT <> 0
        THROW 52138, N'Lệnh gọi để lại transaction mở; xử lý theo hướng dẫn chủ thủ tục.', 1;
    SELECT @MaTinhHuong AS MaTinhHuong, @ThaoTac AS ThaoTac,
           @MaNguoiGoi AS MaNguoiGoiKhaiBao, @@SPID AS SessionID,
           @BatDauUTC AS BatDauUTC, SYSUTCDATETIME() AS KetThucUTC,
           N'Đã trả về không có lỗi SQL; còn phải kiểm tra phản hồi và đối soát dữ liệu.' AS TrangThai;
END TRY
BEGIN CATCH
    SELECT @MaTinhHuong AS MaTinhHuong, @ThaoTac AS ThaoTac,
           @@SPID AS SessionID, @BatDauUTC AS BatDauUTC,
           SYSUTCDATETIME() AS KetThucUTC, ERROR_NUMBER() AS MaLoiSQL,
           ERROR_MESSAGE() AS ThongBaoSQL, XACT_STATE() AS XactState,
           @@TRANCOUNT AS TranCount;
    -- Lỗi SQL không tự đồng nghĩa đạt TH từ chối; phải đúng lý do và dữ liệu không đổi.
    -- Không tự COMMIT/ROLLBACK thay chủ thủ tục; lưu lỗi và kiểm tra trước khi thử tiếp.
    THROW;
END CATCH;
