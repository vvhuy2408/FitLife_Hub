-- Task 3: nhanh PT_DANHGIA. Mot dong moi BUOI DA HOAN THANH; giu buoi chua danh gia.
-- InBody lay o nhanh rieng de khong nhan dong khi mot buoi co nhieu lan do.
DECLARE @MaHV INT = NULL;
DECLARE @TuNgayVN DATE = '20261025';
DECLARE @DenNgayVN DATE = '20261101';
IF @MaHV IS NULL OR @TuNgayVN IS NULL OR @DenNgayVN IS NULL OR @TuNgayVN>=@DenNgayVN
    THROW 52011, N'Dien MaHV that va khoang ngay hop le [TuNgayVN,DenNgayVN).', 1;
SELECT lh.MaLichHen,bt.MaBuoiTap,lh.MaHV,lh.NgayTap,lh.MaCa,lh.MaCN,
       lh.MaHLV,ns.HoTen AS TenHLV,bt.NoiDungTap,bt.GhiChuTienDo,
       dg.MaDanhGia,dg.SoSao,dg.NhanXet,dg.NgayDanhGia,
       CONVERT(BIT,CASE WHEN dg.MaDanhGia IS NULL THEN 0 ELSE 1 END) AS DaDanhGia
FROM dbo.LICH_HEN_PT lh
JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen
JOIN dbo.NHAN_SU ns ON ns.MaNV=lh.MaHLV
LEFT JOIN dbo.DANH_GIA_PT dg ON dg.MaBuoiTap=bt.MaBuoiTap
WHERE lh.MaHV=@MaHV AND lh.TrangThai=N'HoanThanh'
  AND lh.NgayTap>=@TuNgayVN AND lh.NgayTap<@DenNgayVN
ORDER BY lh.NgayTap DESC,lh.MaLichHen DESC;
