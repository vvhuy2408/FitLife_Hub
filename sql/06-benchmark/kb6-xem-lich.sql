-- Task 03 / KB6-TH01: truy vấn tham chiếu chỉ đọc để xem lịch một PT/ngày.
-- Điền mã thật trong bản sao file; chọn CSDL thử đã ghép schema trước khi chạy.
-- Một SELECT, mỗi lịch một dòng; không nối trực tiếp các bảng chi tiết 1-N.
-- @MaHLV chỉ là tham số lọc. File này không xác thực người gọi hoặc cấp quyền.
-- Dùng kết quả làm tập đối soát cho chức năng thật; chưa chứng minh phân quyền.
-- Có thể đo riêng SELECT này bằng bộ đo chung của Huy, không gọi là toàn API.
SET NOCOUNT ON;

DECLARE @MaHLV INT = NULL;
DECLARE @NgayTap DATE = NULL;

IF @MaHLV IS NULL OR @NgayTap IS NULL
    THROW 52060, N'Điền @MaHLV và @NgayTap bằng mã/ngày thật trước khi chạy.', 1;

SELECT
    lh.MaLichHen,
    lh.MaHLV,
    ns.HoTen AS HoTenHLV,
    lh.MaHV,
    hv.HoTen AS HoTenHoiVien,
    lh.MaDK,
    lh.MaCN,
    lh.NgayTap,
    lh.MaCa,
    ca.TenCa,
    ca.GioBatDau,
    ca.GioKetThuc,
    lh.TrangThai,
    dk.SoBuoiConLai
FROM dbo.LICH_HEN_PT AS lh
INNER JOIN dbo.HOI_VIEN AS hv ON hv.MaHV = lh.MaHV
INNER JOIN dbo.NHAN_SU AS ns ON ns.MaNV = lh.MaHLV
INNER JOIN dbo.CA_DAY AS ca ON ca.MaCa = lh.MaCa
INNER JOIN dbo.DANG_KY_GOI AS dk ON dk.MaDK = lh.MaDK
WHERE lh.MaHLV = @MaHLV
  AND lh.NgayTap = @NgayTap
ORDER BY ca.GioBatDau, lh.MaLichHen;
