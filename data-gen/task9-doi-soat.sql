-- Bước 4: chỉ đọc nghiệp vụ. Chạy lại sau khi Quyên/Vỹ ghép dữ liệu.
SET NOCOUNT ON;
DECLARE @CsdlThu SYSNAME=NULL;
IF @CsdlThu IS NULL OR @CsdlThu<>DB_NAME() OR DB_ID()<=4 OR @@TRANCOUNT<>0
 THROW 59040,N'Xác nhận CSDL thử, ngoài transaction.',1;
DECLARE @Tu DATE,@Den DATE,@MoiNgay INT,@HV INT,@DK INT,@HoatDong INT;
SELECT @Tu=TuNgay,@Den=DenNgay,@MoiNgay=LuotMoiNgay,@HV=SoHoiVien,@DK=SoDangKy,@HoatDong=SoHoatDong FROM task9_huy.CauHinh;
SELECT ci.* INTO #Log FROM task9_huy.Log m JOIN dbo.LICH_SU_CHECKIN ci ON ci.MaCheckIn=m.MaCheckIn;
DECLARE @KiemTra TABLE(TieuChi NVARCHAR(100),SoLoi BIGINT);
INSERT @KiemTra VALUES
 (N'Số hội viên',ABS(CONVERT(BIGINT,@HV)-(SELECT COUNT_BIG(*) FROM task9_huy.HoiVien))),
 (N'Số đăng ký',ABS(CONVERT(BIGINT,@DK)-(SELECT COUNT_BIG(*) FROM task9_huy.DangKy))),
 (N'Số log',ABS(CONVERT(BIGINT,DATEDIFF(DAY,@Tu,@Den))*@MoiNgay-(SELECT COUNT_BIG(*) FROM #Log))),
 (N'Không mất log qua liên kết',ABS((SELECT COUNT_BIG(*) FROM task9_huy.Log)-(SELECT COUNT_BIG(*) FROM #Log)));
INSERT @KiemTra SELECT N'Không mất hội viên/đăng ký qua liên kết',
 ABS(CONVERT(BIGINT,@HV)-(SELECT COUNT_BIG(*) FROM task9_huy.HoiVien m JOIN dbo.HOI_VIEN h ON h.MaHV=m.MaHV))+
 ABS(CONVERT(BIGINT,@DK)-(SELECT COUNT_BIG(*) FROM task9_huy.DangKy m JOIN dbo.DANG_KY_GOI d ON d.MaDK=m.MaDK));
SELECT ct.MaHD,COUNT_BIG(*) SoDong,MIN(ct.MaGoi) MaGoi,MIN(ct.SoLuong) SoLuong,
 SUM(CONVERT(DECIMAL(38,0),ct.SoLuong)*ct.DonGia) TongTien INTO #Tien
FROM dbo.CHI_TIET_HOA_DON ct JOIN task9_huy.HoaDon m ON m.MaHD=ct.MaHD GROUP BY ct.MaHD;
CREATE UNIQUE CLUSTERED INDEX IX_Tien ON #Tien(MaHD);
INSERT @KiemTra SELECT N'Đủ hóa đơn/chi tiết và số lượng gói',COUNT_BIG(*)
FROM task9_huy.YeuCauHoaDon y LEFT JOIN task9_huy.HoaDon m ON m.STT=y.STT
LEFT JOIN dbo.HOA_DON hd ON hd.MaHD=m.MaHD LEFT JOIN #Tien t ON t.MaHD=m.MaHD
WHERE hd.MaHD IS NULL OR t.MaHD IS NULL OR t.SoDong<>1 OR t.MaGoi IS NULL OR t.MaGoi<>y.MaGoi
OR t.SoLuong<>1 OR hd.TongTien<>t.TongTien;
INSERT @KiemTra SELECT N'Log đúng cửa sổ UTC',COUNT_BIG(*) FROM #Log
 WHERE GioVao<DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@Tu)) OR GioVao>=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@Den));
INSERT @KiemTra SELECT N'Cổng đúng chi nhánh, giờ mở cửa',COUNT_BIG(*) FROM #Log l
 LEFT JOIN dbo.THIET_BI tb ON tb.MaThietBi=l.MaThietBi LEFT JOIN dbo.CHI_NHANH cn ON cn.MaCN=l.MaCN
 WHERE tb.MaThietBi IS NULL OR tb.MaCN<>l.MaCN OR tb.Loai<>N'ThietBiCong'
 OR CONVERT(TIME,DATEADD(HOUR,7,l.GioVao))<cn.GioMoCua OR CONVERT(TIME,DATEADD(HOUR,7,l.GioVao))>=cn.GioDongCua;
-- Chỉ dùng các đăng ký sinh bởi Huy; trạng thái HetHan hiện tại không phủ nhận lịch sử.
SELECT dk.MaHV,dk.NgayDangKy,dk.NgayBatDau,dk.NgayHetHan INTO #Quyen
FROM task9_huy.DangKy m JOIN dbo.DANG_KY_GOI dk ON dk.MaDK=m.MaDK
JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi WHERE g.LoaiGoi=N'TronGoi' AND dk.TrangThai<>N'DaHuy';
CREATE INDEX IX_Quyen ON #Quyen(MaHV,NgayBatDau,NgayHetHan);
INSERT @KiemTra SELECT N'Quyền Trọn gói tại từng thời điểm',COUNT_BIG(*) FROM #Log l WHERE NOT EXISTS
 (SELECT 1 FROM #Quyen q WHERE q.MaHV=l.MaHV AND q.NgayDangKy<=l.GioVao
 AND CONVERT(DATE,DATEADD(HOUR,7,l.GioVao)) BETWEEN q.NgayBatDau AND q.NgayHetHan);
INSERT @KiemTra SELECT N'Thẻ đã kích hoạt trước log',COUNT_BIG(*) FROM #Log l WHERE NOT EXISTS
 (SELECT 1 FROM dbo.THE_HOI_VIEN th WHERE th.MaHV=l.MaHV AND th.MaQR LIKE 'T9-HUY-%' AND th.NgayKichHoat<=l.GioVao);
INSERT @KiemTra SELECT N'Đăng ký khớp hóa đơn, chủ, loại và quyền lợi',COUNT_BIG(*)
 FROM task9_huy.DangKy m JOIN dbo.DANG_KY_GOI dk ON dk.MaDK=m.MaDK
 JOIN task9_huy.YeuCauHoaDon y ON y.STT=m.STT JOIN task9_huy.HoaDon link ON link.STT=m.STT
 JOIN dbo.HOA_DON hd ON hd.MaHD=dk.MaHD JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
 WHERE dk.MaHD<>link.MaHD OR dk.MaHV<>hd.MaHV OR dk.MaHV<>y.MaHV OR dk.MaGoi<>y.MaGoi
 OR dk.NgayBatDau<>y.NgayBatDau OR dk.NgayDangKy<>hd.NgayLap
 OR (g.LoaiGoi=N'TronGoi' AND (dk.NgayHetHan<>DATEADD(MONTH,g.ThoiHanThang,dk.NgayBatDau) OR dk.MaCN IS NOT NULL))
 OR (g.LoaiGoi=N'GoiPT' AND (dk.NgayHetHan IS NOT NULL OR dk.MaCN<>hd.MaCN OR dk.SoBuoiTong<>g.SoBuoiPT));
INSERT @KiemTra SELECT N'Số buổi PT = tổng - hoàn thành',COUNT_BIG(*)
 FROM task9_huy.DangKy m JOIN dbo.DANG_KY_GOI dk ON dk.MaDK=m.MaDK
 JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
 WHERE g.LoaiGoi=N'GoiPT' AND dk.SoBuoiConLai<>dk.SoBuoiTong-
 (SELECT COUNT(*) FROM dbo.LICH_HEN_PT lh JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen
 WHERE lh.MaDK=dk.MaDK AND lh.TrangThai=N'HoanThanh');
INSERT @KiemTra SELECT N'Số lượt và 65% cao điểm từng ngày',COUNT_BIG(*) FROM
 (SELECT CONVERT(DATE,DATEADD(HOUR,7,GioVao)) NgayVN,COUNT_BIG(*) N,
 SUM(CASE WHEN DATEPART(HOUR,DATEADD(HOUR,7,GioVao)) BETWEEN 17 AND 19 THEN CONVERT(BIGINT,1) ELSE 0 END) Peak
 FROM #Log GROUP BY CONVERT(DATE,DATEADD(HOUR,7,GioVao))) d
 WHERE d.N<>@MoiNgay OR d.Peak<>@MoiNgay*65/100;
INSERT @KiemTra SELECT N'Không vô hiệu hóa FK/CHECK',COUNT_BIG(*) FROM
 (SELECT is_disabled,is_not_trusted FROM sys.foreign_keys UNION ALL SELECT is_disabled,is_not_trusted FROM sys.check_constraints) c
 WHERE is_disabled=1 OR is_not_trusted=1;
SELECT * FROM @KiemTra;
IF EXISTS(SELECT 1 FROM @KiemTra WHERE SoLoi<>0) THROW 59041,N'Đối soát thất bại. Chưa dùng dataset để đo.',1;
SELECT N'HOI_VIEN' Bang,COUNT_BIG(*) SoDong FROM task9_huy.HoiVien
UNION ALL SELECT N'DANG_KY_GOI',COUNT_BIG(*) FROM task9_huy.DangKy
UNION ALL SELECT N'THE_HOI_VIEN',COUNT_BIG(*) FROM dbo.THE_HOI_VIEN WHERE MaQR LIKE 'T9-HUY-%'
UNION ALL SELECT N'LICH_SU_CHECKIN',COUNT_BIG(*) FROM #Log;
SELECT CONVERT(CHAR(7),DATEADD(HOUR,7,GioVao),126) ThangVN,MaCN,COUNT_BIG(*) SoLuot
FROM #Log GROUP BY CONVERT(CHAR(7),DATEADD(HOUR,7,GioVao),126),MaCN ORDER BY ThangVN,MaCN;
SELECT DATEPART(HOUR,DATEADD(HOUR,7,GioVao)) GioVN,COUNT_BIG(*) SoLuot FROM #Log
GROUP BY DATEPART(HOUR,DATEADD(HOUR,7,GioVao)) ORDER BY GioVN;
SELECT h.STT,h.MaHV,COUNT_BIG(l.MaCheckIn) SoLuot INTO #TanSuat FROM task9_huy.HoiVien h LEFT JOIN #Log l ON l.MaHV=h.MaHV GROUP BY h.STT,h.MaHV;
SELECT * INTO #Mau FROM (
 SELECT TOP(1) 'IT' VaiTro,MaHV,SoLuot FROM #TanSuat WHERE SoLuot>0 ORDER BY SoLuot,STT
) a UNION ALL SELECT * FROM (
 SELECT TOP(1) 'NHIEU' VaiTro,MaHV,SoLuot FROM #TanSuat WHERE SoLuot>0 ORDER BY SoLuot DESC,STT
) b UNION ALL SELECT * FROM (
 SELECT TOP(1) 'RONG' VaiTro,MaHV,SoLuot FROM #TanSuat WHERE SoLuot=0 ORDER BY STT
) c;
-- Manifest riêng hai cửa sổ; tổng số lượt dùng chọn mẫu không thay số dòng truy vấn.
DECLARE @Ngan DATE=CASE WHEN DATEADD(DAY,-7,@Den)<@Tu THEN @Tu ELSE DATEADD(DAY,-7,@Den) END;
SELECT m.*,th.MaQR,cg.MaThietBi,@Den MocTVN,@Tu TuNgayDai,
 @Ngan TuNgayNgan,@Den DenNgayLoaiTru,
 (SELECT COUNT(*) FROM dbo.DANG_KY_GOI d WHERE d.MaHV=m.MaHV) SoGoi,
 (SELECT COUNT(*) FROM dbo.LICH_SU_CHECKIN l WHERE l.MaHV=m.MaHV
   AND l.GioVao>=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@Tu)) AND l.GioVao<DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@Den))) SoLuotDai,
 (SELECT COUNT(*) FROM dbo.LICH_SU_CHECKIN l WHERE l.MaHV=m.MaHV
   AND l.GioVao>=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@Ngan)) AND l.GioVao<DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@Den))) SoLuotNgan,
 (SELECT COUNT(*) FROM dbo.LICH_HEN_PT lh JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen
   JOIN dbo.NHAN_SU ns ON ns.MaNV=lh.MaHLV LEFT JOIN dbo.DANH_GIA_PT dg ON dg.MaBuoiTap=bt.MaBuoiTap
   WHERE lh.MaHV=m.MaHV AND lh.TrangThai=N'HoanThanh' AND lh.NgayTap>=@Tu AND lh.NgayTap<@Den) SoBuoiPTDai,
 (SELECT COUNT(*) FROM dbo.LICH_HEN_PT lh JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen
   JOIN dbo.NHAN_SU ns ON ns.MaNV=lh.MaHLV LEFT JOIN dbo.DANH_GIA_PT dg ON dg.MaBuoiTap=bt.MaBuoiTap
   WHERE lh.MaHV=m.MaHV AND lh.TrangThai=N'HoanThanh' AND lh.NgayTap>=@Ngan AND lh.NgayTap<@Den) SoBuoiPTNgan,
 (SELECT COUNT(*) FROM dbo.CHI_SO_THE_HINH cs WHERE cs.MaHV=m.MaHV AND cs.NgayDo>=@Tu AND cs.NgayDo<@Den) SoInBodyDai,
 (SELECT COUNT(*) FROM dbo.CHI_SO_THE_HINH cs WHERE cs.MaHV=m.MaHV AND cs.NgayDo>=@Ngan AND cs.NgayDo<@Den) SoInBodyNgan,
 (SELECT COUNT(*) FROM dbo.LICH_HEN_PT lh JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen
   JOIN dbo.DANH_GIA_PT dg ON dg.MaBuoiTap=bt.MaBuoiTap
   WHERE lh.MaHV=m.MaHV AND lh.TrangThai=N'HoanThanh' AND lh.NgayTap>=@Tu AND lh.NgayTap<@Den) SoDanhGiaDai,
 (SELECT COUNT(*) FROM dbo.LICH_HEN_PT lh JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen
   JOIN dbo.DANH_GIA_PT dg ON dg.MaBuoiTap=bt.MaBuoiTap
   WHERE lh.MaHV=m.MaHV AND lh.TrangThai=N'HoanThanh' AND lh.NgayTap>=@Ngan AND lh.NgayTap<@Den) SoDanhGiaNgan
FROM #Mau m JOIN dbo.THE_HOI_VIEN th ON th.MaHV=m.MaHV AND th.MaQR LIKE 'T9-HUY-%'
CROSS JOIN (SELECT TOP(1) MaThietBi FROM task9_huy.Cong ORDER BY STT) cg ORDER BY m.VaiTro;
SELECT N'PT_INBODY_DANHGIA' PhuThuoc,
CASE WHEN EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT lh JOIN task9_huy.HoiVien h ON h.MaHV=lh.MaHV
 JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen WHERE lh.TrangThai=N'HoanThanh')
 THEN 'CAN_DOI_SOAT_BAN_GHEP' ELSE 'CHO_DU_LIEU_VY' END TrangThai;
