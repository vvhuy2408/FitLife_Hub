-- Task 3: nhanh CHECKIN. @MaHV phai lay tu nguoi dung da xac thuc o lop goi.
-- SQL benchmark khong thay the phan quyen API. Khong co TOP/pagination an.
DECLARE @MaHV INT = 18306;
DECLARE @TuNgayVN DATE = '2026-08-01';
DECLARE @DenNgayVN DATE = '2026-11-01'; -- Can tren KHONG bao gom; 7 ngay truoc T.
IF @MaHV IS NULL OR @TuNgayVN IS NULL OR @DenNgayVN IS NULL OR @TuNgayVN>=@DenNgayVN
    THROW 52011, N'Dien MaHV that va khoang ngay hop le [TuNgayVN,DenNgayVN).', 1;
DECLARE @TuUTC DATETIME2(0)=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@TuNgayVN));
DECLARE @DenUTC DATETIME2(0)=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@DenNgayVN));
SELECT ci.MaCheckIn,ci.MaHV,ci.MaCN,ci.MaThietBi,ci.GioVao
FROM dbo.LICH_SU_CHECKIN ci
WHERE ci.MaHV=@MaHV AND ci.GioVao>=@TuUTC AND ci.GioVao<@DenUTC
ORDER BY ci.GioVao DESC,ci.MaCheckIn DESC;

