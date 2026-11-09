-- Task 3: nhanh GOI, tra toan bo dang ky va so buoi cua HOI VIEN o trang thai dataset.
-- Khong phai tai tao so du trong qua khu; nhanh nay khong loc theo khoang lich su.
DECLARE @MaHV INT = NULL;
IF @MaHV IS NULL THROW 52011, N'Dien MaHV that cua tinh huong truoc khi chay.', 1;
SELECT dk.MaDK,dk.MaHV,dk.MaGoi,g.TenGoi,g.LoaiGoi,dk.MaCN,
       dk.NgayDangKy,dk.NgayBatDau,dk.NgayHetHan,
       dk.SoBuoiTong,dk.SoBuoiConLai,dk.TrangThai
FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
WHERE dk.MaHV=@MaHV ORDER BY dk.NgayDangKy DESC,dk.MaDK DESC;
