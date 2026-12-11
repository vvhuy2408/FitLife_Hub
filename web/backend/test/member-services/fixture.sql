-- Chỉ được gọi bởi sql.test.mjs/setup-demo.mjs trong CSDL GUID vừa tạo từ Final.sql.
SET NOCOUNT ON;
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Test A',N'Test','0900000001'),(N'Test B',N'Test','0900000002');
INSERT dbo.CHUC_VU(TenCV,HeSoLuong) VALUES(N'LeTan',1),(N'PT',1);
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Lễ tân thử','19900101',N'Nam','0900000003','800000000001',1,1,10000000,'20200101'),
      (N'PT thử','19900101',N'Nam','0900000004','800000000002',2,1,10000000,'20200101');
INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet) VALUES(1,1,'20200101',1),(2,1,'20200101',1);
INSERT dbo.THIET_BI(MaCN,TenThietBi,Loai,TrangThai)
VALUES(1,N'Cổng A',N'ThietBiCong',N'DangHoatDong'),(2,N'Cổng B',N'ThietBiCong',N'DangHoatDong'),(1,N'Cổng hỏng',N'ThietBiCong',N'Hong');
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,MaCN,MaNV)
VALUES(N'Hội viên A','0900000005','900000000001',N'Nam','20000101',1,1),
      (N'Hội viên B','0900000006','900000000002',N'Nu','20000101',1,1),
      (N'Hội viên chưa có lịch sử','0900000007','900000000003',N'Nam','20000101',1,1);
INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,TrangThai) VALUES(1,'TASK8-A',N'DangHoatDong'),(2,'TASK8-B',N'DangHoatDong'),(3,'TASK8-LOCKED',N'Khoa');
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,ThoiHanThang,SoBuoiPT,GiaTien)
VALUES(N'Trọn gói thử',N'TronGoi',3,NULL,1200000),(N'PT thử',N'GoiPT',NULL,12,1200000),(N'Vé Spa thử',N'VeSpaLe',NULL,NULL,150000);
INSERT dbo.HANG_HOI_VIEN(TenHang,ChiTieuTu,ChiTieuDen) VALUES(N'Test',0,NULL);
INSERT dbo.TAI_KHOAN_LOYALTY(MaHV,MaHang) VALUES(1,1),(2,1),(3,1);
INSERT dbo.HOA_DON(MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
VALUES(1,1,1,N'TaiQuay',N'TienMat',1200000,0),(2,1,1,N'TaiQuay',N'TienMat',1200000,0);
INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES(1,2,1,1200000),(2,2,1,1200000);
DECLARE @Today DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayBatDau,NgayHetHan,SoBuoiTong,SoBuoiConLai,TrangThai)
VALUES(1,2,1,1,DATEADD(DAY,-30,@Today),NULL,12,0,N'HetHan'),(2,2,2,1,DATEADD(DAY,-30,@Today),NULL,12,10,N'DangHoatDong');
INSERT dbo.HUAN_LUYEN_VIEN(MaHLV) VALUES(2);
INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'Sáng','08:00','09:00');
INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai)
VALUES(1,2,1,1,1,DATEADD(DAY,-1,@Today),N'HoanThanh'),(2,2,2,1,1,DATEADD(DAY,-2,@Today),N'HoanThanh');
INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen,NoiDungTap) VALUES(1,N'Tập A'),(2,N'Tập B');
INSERT dbo.CHI_SO_THE_HINH(MaHV,MaHLV,MaBuoiTap,NgayDo,ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM,BMI)
VALUES(1,2,1,@Today,170,68,20,30,23.53),(1,2,1,@Today,170,67.5,19.5,30.1,23.36),(2,2,2,@Today,175,75,22,32,24.49);
