/* Chỉ đọc; chạy cùng session còn #Task9PTNguon và #Task9PTConfig. */
SET NOCOUNT ON;
WITH L AS (
 SELECT l.* FROM dbo.LICH_HEN_PT l JOIN #Task9PTNguon n ON n.MaDK=l.MaDK
), B AS (
 SELECT b.*,l.MaHV,l.MaHLV,l.MaCN,l.MaDK,l.NgayTap,l.MaCa,l.TrangThai
 FROM dbo.CHI_TIET_BUOI_TAP b JOIN L l ON l.MaLichHen=b.MaLichHen
), I AS (
 SELECT i.* FROM dbo.CHI_SO_THE_HINH i JOIN B b ON b.MaBuoiTap=i.MaBuoiTap
), H AS (
 SELECT MaDK,SUM(CASE WHEN TrangThai=N'HoanThanh' THEN CONVERT(bigint,1) ELSE 0 END) HT,
 SUM(CASE WHEN TrangThai=N'DaDat' THEN CONVERT(bigint,1) ELSE 0 END) Cho FROM L GROUP BY MaDK
), R AS (
 SELECT N'01_SoLichTheoCongThuc' PhepKiem, ABS((SELECT COUNT_BIG(*) FROM L)-
  (SELECT CONVERT(bigint,DATEDIFF(day,TuNgay,DenNgay)+1)*(SoBuoiMoiNgay+SoLichHuyMoiNgay)+SoLichCho FROM #Task9PTConfig)) SoLoi
 UNION ALL SELECT N'02_SoBuoiHoanThanh',ABS((SELECT COUNT_BIG(*) FROM B)-
  (SELECT CONVERT(bigint,DATEDIFF(day,TuNgay,DenNgay)+1)*SoBuoiMoiNgay FROM #Task9PTConfig))
 UNION ALL SELECT N'03_MoiHoanThanhMotChiTiet',COUNT_BIG(*) FROM L l LEFT JOIN B b ON b.MaLichHen=l.MaLichHen WHERE (l.TrangThai=N'HoanThanh' AND b.MaBuoiTap IS NULL) OR (l.TrangThai<>N'HoanThanh' AND b.MaBuoiTap IS NOT NULL)
 UNION ALL SELECT N'04_SoDuVaGiuCho',COUNT_BIG(*) FROM #Task9PTNguon n JOIN dbo.DANG_KY_GOI d ON d.MaDK=n.MaDK
 LEFT JOIN H h ON h.MaDK=d.MaDK
 WHERE d.SoBuoiConLai<>d.SoBuoiTong-ISNULL(h.HT,0) OR d.SoBuoiConLai<ISNULL(h.Cho,0) OR d.TrangThai<>CASE WHEN d.SoBuoiConLai=0 THEN N'HetHan' ELSE N'DangHoatDong' END
 UNION ALL SELECT N'05_InBodyDungChuVaBMI',COUNT_BIG(*) FROM I i JOIN B b ON b.MaBuoiTap=i.MaBuoiTap
 WHERE i.MaHV<>b.MaHV OR i.MaHLV<>b.MaHLV OR i.NgayDo<>b.NgayTap OR i.BMI<>CONVERT(decimal(5,2),ROUND(i.CanNang/POWER(i.ChieuCao/100.0,2),2))
 UNION ALL SELECT N'06_ToiDaMotDoMoiKy7Ngay',COUNT_BIG(*) FROM (
 SELECT i.MaHV,DATEDIFF(day,c.TuNgay,i.NgayDo)/7 Ky FROM I i CROSS JOIN #Task9PTConfig c GROUP BY i.MaHV,DATEDIFF(day,c.TuNgay,i.NgayDo)/7 HAVING COUNT_BIG(*)<>1) x
 UNION ALL SELECT N'07_DuKyInBodyCoBuoiTap',ABS((SELECT COUNT_BIG(*) FROM I)-(SELECT COUNT_BIG(*) FROM (SELECT b.MaHV,DATEDIFF(day,c.TuNgay,b.NgayTap)/7 Ky FROM B b CROSS JOIN #Task9PTConfig c GROUP BY b.MaHV,DATEDIFF(day,c.TuNgay,b.NgayTap)/7) q))
 UNION ALL SELECT N'08_HuyTruocCaItNhat2Gio',COUNT_BIG(*) FROM L l JOIN dbo.CA_DAY ca ON ca.MaCa=l.MaCa
 WHERE l.TrangThai=N'DaHuy' AND DATEADD(hour,7,l.ThoiDiemHuy)>DATEADD(hour,-2,DATEADD(second,DATEDIFF(second,CONVERT(time,'00:00'),ca.GioBatDau),CONVERT(datetime2,l.NgayTap)))
 UNION ALL SELECT N'09_HoaHongDungNguonVaLamTron',COUNT_BIG(*) FROM (
 SELECT b.*,ROW_NUMBER() OVER(PARTITION BY b.MaDK ORDER BY b.NgayTap,b.MaLichHen) rn FROM B b) b
 JOIN dbo.DANG_KY_GOI d ON d.MaDK=b.MaDK JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD=d.MaHD AND ct.MaGoi=d.MaGoi
 LEFT JOIN dbo.HOA_HONG_BUOI_TAP h ON h.MaBuoiTap=b.MaBuoiTap
 WHERE h.MaHoaHong IS NULL OR h.MaHLV<>b.MaHLV OR h.MaCN<>b.MaCN OR h.SoTienHoaHong<>
  ROUND(CONVERT(decimal(28,8),ct.DonGia)*b.rn/d.SoBuoiTong/10,0)-ROUND(CONVERT(decimal(28,8),ct.DonGia)*(b.rn-1)/d.SoBuoiTong/10,0)
 UNION ALL SELECT N'10_LichDungDangKy',COUNT_BIG(*) FROM L l JOIN dbo.DANG_KY_GOI d ON d.MaDK=l.MaDK WHERE l.MaHV<>d.MaHV OR l.MaCN<>d.MaCN OR l.NgayTap<d.NgayBatDau
 UNION ALL SELECT N'11_KhongTrungCaPT',COUNT_BIG(*) FROM (SELECT MaHLV,NgayTap,MaCa FROM L WHERE TrangThai<>N'DaHuy' GROUP BY MaHLV,NgayTap,MaCa HAVING COUNT_BIG(*)>1) x
 UNION ALL SELECT N'12_KhongTrungCaHoiVien',COUNT_BIG(*) FROM (SELECT MaHV,NgayTap,MaCa FROM L WHERE TrangThai<>N'DaHuy' GROUP BY MaHV,NgayTap,MaCa HAVING COUNT_BIG(*)>1) x
 UNION ALL SELECT N'13_SoDongTungNgayTrangThai',COUNT_BIG(*) FROM (
 SELECT l.NgayTap FROM L l CROSS JOIN #Task9PTConfig c WHERE l.TrangThai<>N'DaDat'
 GROUP BY l.NgayTap,c.SoBuoiMoiNgay,c.SoLichHuyMoiNgay
 HAVING SUM(CASE WHEN l.TrangThai=N'HoanThanh' THEN 1 ELSE 0 END)<>c.SoBuoiMoiNgay
 OR SUM(CASE WHEN l.TrangThai=N'DaHuy' THEN 1 ELSE 0 END)<>c.SoLichHuyMoiNgay) x
 UNION ALL SELECT N'14_NgayVaSoLichCho',COUNT_BIG(*) FROM L l CROSS JOIN #Task9PTConfig c
 WHERE (l.TrangThai=N'DaDat' AND l.NgayTap<=c.NgayChot) OR (l.TrangThai<>N'DaDat' AND l.NgayTap NOT BETWEEN c.TuNgay AND c.DenNgay)
 UNION ALL SELECT N'15_DuSoLichCho',ABS((SELECT COUNT_BIG(*) FROM L WHERE TrangThai=N'DaDat')-(SELECT CONVERT(bigint,SoLichCho) FROM #Task9PTConfig))
 UNION ALL SELECT N'16_CongTacTaiNgayTap',COUNT_BIG(*) FROM (SELECT DISTINCT MaHLV,MaCN,NgayTap FROM L) l
 OUTER APPLY(SELECT COUNT_BIG(*) Tong,MIN(dc.MaCN) MaCN FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=l.MaHLV AND dc.NgayBatDau<=l.NgayTap AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=l.NgayTap)) a
 WHERE a.Tong<>1 OR a.MaCN<>l.MaCN
 UNION ALL SELECT N'17_ChinhSachTaiNgayTap',COUNT_BIG(*) FROM (SELECT DISTINCT MaCN,NgayTap FROM L) l
 OUTER APPLY(SELECT COUNT_BIG(*) Tong,SUM(CASE WHEN cs.TyLeHoaHong=10 AND cs.DonGia IS NULL AND cs.TrangThai=N'HieuLuc' THEN 1 ELSE 0 END) Dung FROM dbo.CHINH_SACH_HOA_HONG cs WHERE cs.MaCN=l.MaCN AND cs.LoaiGoi=N'GoiPT' AND cs.NgayHieuLuc<=l.NgayTap AND (cs.NgayHetHieuLuc IS NULL OR cs.NgayHetHieuLuc>=l.NgayTap)) a
 WHERE a.Tong<>1 OR a.Dung<>1
)
SELECT PhepKiem,SoLoi FROM R ORDER BY PhepKiem;
