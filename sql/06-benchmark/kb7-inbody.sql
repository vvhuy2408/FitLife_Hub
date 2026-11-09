-- Task 3: nhanh INBODY. Giu tung lan do, khong ep mot lan do moi buoi.
DECLARE @MaHV INT = NULL;
DECLARE @TuNgayVN DATE = '20261025';
DECLARE @DenNgayVN DATE = '20261101';
IF @MaHV IS NULL OR @TuNgayVN IS NULL OR @DenNgayVN IS NULL OR @TuNgayVN>=@DenNgayVN
    THROW 52011, N'Dien MaHV that va khoang ngay hop le [TuNgayVN,DenNgayVN).', 1;
SELECT MaInBody,MaHV,MaHLV,MaBuoiTap,NgayDo,ChieuCao,CanNang,
       TyLeMo_PBF,KhoiLuongCo_SMM,BMI,GhiChu
FROM dbo.CHI_SO_THE_HINH
WHERE MaHV=@MaHV AND NgayDo>=@TuNgayVN AND NgayDo<@DenNgayVN
ORDER BY NgayDo DESC,MaInBody DESC;
