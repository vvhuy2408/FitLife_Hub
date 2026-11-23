-- Chỉ đọc: chạy trước/sau tích hợp trên CSDL thử chung, lưu cả hai result set.
SET NOCOUNT ON;
DECLARE @CsdlThu SYSNAME=NULL;
IF @CsdlThu IS NULL OR @CsdlThu<>DB_NAME() OR DB_ID()<=4
 THROW 59520,N'Xác nhận đúng CSDL thử cần đối soát.',1;
;WITH ds AS (
 SELECT l.MaLichSpa,l.MaKTV,l.MaCN,l.MaHD,l.NgayHen,l.MaCa,l.TrangThai TrangThaiLich,k.TrangThai TrangThaiKTV,
 CASE WHEN l.TrangThai=N'DaDat' AND (k.MaKTV IS NULL OR k.TrangThai<>N'DangLamViec') THEN 1 ELSE 0 END SaiTrangThai,
 CASE WHEN 1<>(SELECT COUNT(*) FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=l.MaKTV AND dc.NgayBatDau<=l.NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=l.NgayHen))
 OR NOT EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=l.MaKTV AND dc.MaCN=l.MaCN AND dc.NgayBatDau<=l.NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=l.NgayHen)) THEN 1 ELSE 0 END SaiCongTac,
 CASE WHEN l.TrangThai=N'DaDat' AND NOT EXISTS(SELECT 1 FROM dbo.KTV_CHUYEN_MON km WHERE km.MaKTV=l.MaKTV AND km.MaChuyenMon=l.MaChuyenMon) THEN 1 ELSE 0 END SaiChuyenMon
 FROM dbo.LICH_HEN_SPA l LEFT JOIN dbo.KY_THUAT_VIEN k ON k.MaKTV=l.MaKTV JOIN dbo.CA_DAY c ON c.MaCa=l.MaCa
 WHERE l.TrangThai=N'DaHoanThanh' OR (l.TrangThai=N'DaDat' AND DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),c.GioBatDau),CONVERT(DATETIME2(7),l.NgayHen))>=DATEADD(HOUR,7,SYSUTCDATETIME()))
) SELECT * INTO #SpaCanXuLy FROM ds WHERE SaiTrangThai=1 OR SaiCongTac=1 OR SaiChuyenMon=1;
SELECT DB_NAME() Csdl,SYSUTCDATETIME() KiemTraUTC,COUNT_BIG(*) SoLichCanXuLy FROM #SpaCanXuLy;
SELECT * FROM #SpaCanXuLy ORDER BY NgayHen,MaCa,MaLichSpa;
-- SoLichCanXuLy phải bằng 0. Trigger mới không tự sửa lịch đã sai từ trước.
