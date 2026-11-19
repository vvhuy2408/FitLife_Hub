/*
    Task 7 — Vỹ: hồi quy tích hợp sau merge Task 6 Huy/Quyên/Mỹ.
    Chỉ chạy qua test-task7-pt.ps1 trong CSDL GUID của chính lượt thử.
    Fixture Task7I được giữ tới khi runner xóa CSDL; không có transaction ngoài,
    vì các SP PT quản lý transaction riêng. Không nạp/sửa dữ liệu nhóm.
    Cần cài schema hiện hành, SP tạo đăng ký/thanh toán/báo cáo và Task 7 PT.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET IMPLICIT_TRANSACTIONS OFF;
IF DB_NAME() NOT LIKE N'FitLife[_]Task7[_]PT[_]Test[_]%'
    THROW 59950,N'Bộ thử tích hợp chỉ chạy trong CSDL GUID Task 7 PT.',1;
IF @@TRANCOUNT<>0
BEGIN
    RAISERROR(N'Bộ thử tích hợp cần được gọi ngoài transaction.',16,1);
    RETURN;
END;

DECLARE @CNHD INT,@CNPT INT,@CVPT INT,@CVLT INT,@CVQL INT;
DECLARE @PTA INT,@PTB INT,@LTA INT,@LTB INT,@QL INT,@HV INT,@HVNhieu INT;
DECLARE @Hang INT,@TK INT,@TKKhac INT,@UuDai INT,@Doi INT;
DECLARE @Goi INT,@GoiNhieu INT,@HDCu INT,@DKCu INT,@HD INT,@DKMoi INT,@SoDK INT;
DECLARE @MaCa INT,@Lich INT,@Buoi INT,@InBody INT,@DanhGia INT;
DECLARE @HDNhieu INT,@DKNhieu1 INT,@DKNhieu2 INT,@LichNhieu INT,@BuoiNhieu INT;
DECLARE @NgayLapUTC DATETIME2(0)=DATETRUNC(SECOND,SYSUTCDATETIME());
DECLARE @HomNay DATE=CONVERT(DATE,DATEADD(HOUR,7,@NgayLapUTC));
DECLARE @NgayTap DATE=DATEADD(DAY,3,@HomNay),@NgayTapNhieu DATE=DATEADD(DAY,4,@HomNay);
DECLARE @SoKiemTra INT=0;

SELECT @CVPT=MaChucVu FROM dbo.CHUC_VU WHERE TenCV=N'PT';
IF @CVPT IS NULL BEGIN INSERT dbo.CHUC_VU(TenCV) VALUES(N'PT'); SET @CVPT=CONVERT(INT,SCOPE_IDENTITY()); END;
SELECT @CVLT=MaChucVu FROM dbo.CHUC_VU WHERE TenCV=N'LeTan';
IF @CVLT IS NULL BEGIN INSERT dbo.CHUC_VU(TenCV) VALUES(N'LeTan'); SET @CVLT=CONVERT(INT,SCOPE_IDENTITY()); END;
SELECT @CVQL=MaChucVu FROM dbo.CHUC_VU WHERE TenCV=N'QuanLy';
IF @CVQL IS NULL BEGIN INSERT dbo.CHUC_VU(TenCV) VALUES(N'QuanLy'); SET @CVQL=CONVERT(INT,SCOPE_IDENTITY()); END;
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Task7I CN hóa đơn',N'Fixture tích hợp cô lập','0987000001'); SET @CNHD=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Task7I CN tập PT',N'Fixture tích hợp cô lập','0987000002'); SET @CNPT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Task7I PT A','19900101',N'Nam','0987100001','870000000001',@CVPT,@CNHD,10000000,'20200101'); SET @PTA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Task7I PT B','19900101',N'Nam','0987100002','870000000002',@CVPT,@CNPT,10000000,'20200101'); SET @PTB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Task7I lễ tân A','19900101',N'Nam','0987100003','870000000003',@CVLT,@CNHD,10000000,'20200101'); SET @LTA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Task7I lễ tân B','19900101',N'Nam','0987100004','870000000004',@CVLT,@CNPT,10000000,'20200101'); SET @LTB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Task7I quản lý A','19900101',N'Nam','0987100005','870000000005',@CVQL,@CNHD,10000000,'20200101'); SET @QL=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet)
VALUES(@PTA,@CNHD,'20200101',@QL),(@PTB,@CNPT,'20200101',@QL),(@LTA,@CNHD,'20200101',@QL),(@LTB,@CNPT,'20200101',@QL),(@QL,@CNHD,'20200101',@QL);
INSERT dbo.HUAN_LUYEN_VIEN(MaHLV) VALUES(@PTA),(@PTB);
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'Task7I HV gia hạn','0987200001','871000000001',N'Nam','20000101',DATEADD(DAY,-90,@NgayLapUTC),@CNHD,@LTA); SET @HV=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'Task7I HV nhiều gói','0987200002','871000000002',N'Nam','20000101',DATEADD(DAY,-90,@NgayLapUTC),@CNHD,@LTA); SET @HVNhieu=CONVERT(INT,SCOPE_IDENTITY());
SELECT TOP(1) @Hang=MaHang FROM dbo.HANG_HOI_VIEN ORDER BY ChiTieuTu,MaHang;
IF @Hang IS NULL BEGIN
    INSERT dbo.HANG_HOI_VIEN(TenHang,ChiTieuTu,ChiTieuDen) VALUES(N'Task7I mặc định',0,NULL);
    SET @Hang=CONVERT(INT,SCOPE_IDENTITY());
END;
INSERT dbo.TAI_KHOAN_LOYALTY(MaHV,MaHang,DiemHienTai) VALUES(@HV,@Hang,900); SET @TK=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.TAI_KHOAN_LOYALTY(MaHV,MaHang,DiemHienTai) VALUES(@HVNhieu,@Hang,0); SET @TKKhac=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.UU_DAI_VOUCHER(TenUuDai,DiemCanDoi,GiaTriGiam,SoNgayHieuLuc) VALUES(N'Task7I giảm 100 nghìn',100,100000,30); SET @UuDai=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.DOI_VOUCHER(MaTK,MaUuDai,NgayDoi,HanSuDung,GiaTriGiam) VALUES(@TK,@UuDai,DATEADD(DAY,-1,@NgayLapUTC),DATEADD(DAY,29,@HomNay),100000); SET @Doi=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.LICH_SU_TICH_DIEM(MaTK,LoaiBienDong,SoDiem,MaDoi,ThoiGian) VALUES(@TK,N'TruDiem',100,@Doi,DATEADD(DAY,-1,@NgayLapUTC));
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,SoBuoiPT,GiaTien) VALUES(N'Task7I PT gia hạn',N'GoiPT',12,1000000); SET @Goi=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,SoBuoiPT,GiaTien) VALUES(N'Task7I PT nhiều đơn vị',N'GoiPT',12,1200000); SET @GoiNhieu=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
VALUES(DATEADD(DAY,-30,@NgayLapUTC),@HV,@LTB,@CNPT,N'TaiQuay',N'TienMat',1000000,0); SET @HDCu=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES(@HDCu,@Goi,1,1000000);
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
VALUES(@HV,@Goi,@HDCu,@CNPT,DATEADD(DAY,-30,@NgayLapUTC),DATEADD(DAY,-30,@HomNay),12,12); SET @DKCu=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,NgayKichHoat) VALUES(@HV,'Task7I_QR_GiaHan',DATEADD(DAY,-30,@NgayLapUTC));
INSERT dbo.CHINH_SACH_HOA_HONG(MaCN,LoaiGoi,TyLeHoaHong,NgayHieuLuc,MaNV_Duyet)
VALUES(@CNHD,N'GoiPT',10,'20200101',@QL),(@CNPT,N'GoiPT',10,'20200101',@QL);
SELECT TOP(1) @MaCa=MaCa FROM dbo.CA_DAY WHERE GioBatDau='17:00' AND GioKetThuc='18:00' ORDER BY MaCa;
IF @MaCa IS NULL THROW 59951,N'Runner cần ca 17–18 để chạy fixture tích hợp.',1;

-- Hóa đơn Online về CN hồ sơ, quyền PT mới giữ CN của đăng ký gia hạn.
DECLARE @DSGoi dbo.DS_GOI_BAN;
INSERT @DSGoi(MaGoi,SoLuong) VALUES(@Goi,1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV,@KenhBan=N'Online',@PhuongThucTT=N'VNPay',
    @DanhSachGoi=@DSGoi,@MaDoi=@Doi,@MaDKGiaHan=@DKCu,@NgayLapUTC=@NgayLapUTC,
    @MaHD=@HD OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
SELECT @DKMoi=MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=@HD;
IF @SoDK<>1 OR @DKMoi IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.HOA_DON WHERE MaHD=@HD AND MaCN=@CNHD AND MaNV IS NULL)
    OR NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK=@DKMoi AND MaCN=@CNPT AND SoBuoiTong=12 AND SoBuoiConLai=12)
    OR NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK=@DKCu AND MaCN=@CNPT AND SoBuoiConLai=12)
    THROW 59952,N'Gia hạn Online phải tạo đúng một đăng ký độc lập; CN hóa đơn khác CN quyền PT vẫn hợp lệ.',1;
SET @SoKiemTra+=1;
IF NOT EXISTS(SELECT 1 FROM dbo.HOA_DON WHERE MaHD=@HD AND TongTien=1000000 AND GiamGia=100000 AND ThanhTien=900000 AND MaDoi=@Doi)
    OR NOT EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON WHERE MaHD=@HD AND MaGoi=@Goi AND DonGia=1000000 AND SoLuong=1)
    OR (SELECT COUNT(*) FROM dbo.LICH_SU_TICH_DIEM WHERE MaHD=@HD AND LoaiBienDong=N'CongDiem' AND SoDiem=900)<>1
    OR NOT EXISTS(SELECT 1 FROM dbo.TAI_KHOAN_LOYALTY WHERE MaTK=@TK AND DiemHienTai=1800)
    THROW 59953,N'Thanh toán/Voucher/Loyalty không khớp giá gói 1 triệu, thực trả 900 nghìn.',1;
SET @SoKiemTra+=1;

-- Giá niêm yết đổi sau bán phải không đổi nguồn giá/hoa hồng của đăng ký cũ.
UPDATE dbo.GOI_DICH_VU SET GiaTien=6000000 WHERE MaGoi=@Goi;
EXEC dbo.sp_DatLichHenPT @MaHV=@HV,@MaDK=@DKMoi,@MaHLV=@PTB,@MaCN=@CNPT,@NgayTap=@NgayTap,@MaCa=@MaCa,@MaLichHen=@Lich OUTPUT;
IF @Lich IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK=@DKMoi AND SoBuoiConLai=12)
    THROW 59954,N'Đặt lịch phải dùng đúng CN quyền PT và chưa trừ buổi.',1;
SET @SoKiemTra+=1;
EXEC dbo.sp_HoanThanhBuoiPT @MaHLV=@PTB,@MaLichHen=@Lich,@NoiDungTap=N'Task7I hoàn thành sau gia hạn',@MaBuoiTap=@Buoi OUTPUT;
IF @Buoi IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT WHERE MaLichHen=@Lich AND TrangThai=N'HoanThanh' AND MaCN=@CNPT)
    OR NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK=@DKMoi AND SoBuoiConLai=11)
    OR (SELECT COUNT(*) FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen=@Lich)<>1
    OR (SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=@Buoi AND MaHLV=@PTB AND MaCN=@CNPT AND SoTienHoaHong=8333)<>1
    THROW 59955,N'Hoàn thành sau gia hạn khác CN phải trừ đúng một và ghi 8.333đ theo giá bán trước voucher, CN buổi.',1;
SET @SoKiemTra+=1;
EXEC dbo.sp_LuuInBody @MaHLV=@PTB,@MaHV=@HV,@MaBuoiTap=@Buoi,@NgayDo=@NgayTap,
    @ChieuCao=170,@CanNang=65,@TyLeMo_PBF=18,@KhoiLuongCo_SMM=30,@MaInBody=@InBody OUTPUT;
EXEC dbo.sp_GuiDanhGiaPT @MaHV=@HV,@MaBuoiTap=@Buoi,@SoSao=5,@NhanXet=N'Task7I đánh giá',@MaDanhGia=@DanhGia OUTPUT;
IF @InBody IS NULL OR @DanhGia IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.CHI_SO_THE_HINH WHERE MaInBody=@InBody AND BMI=22.49 AND MaHV=@HV AND MaHLV=@PTB)
    OR NOT EXISTS(SELECT 1 FROM dbo.DANH_GIA_PT WHERE MaDanhGia=@DanhGia AND MaBuoiTap=@Buoi AND SoSao=5)
    OR NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK=@DKMoi AND SoBuoiConLai=11)
    OR (SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=@Buoi)<>1
    THROW 59956,N'Luồng InBody/đánh giá sau hoàn thành không được trừ/ghi hoa hồng thêm.',1;
SET @SoKiemTra+=1;

-- Hai dòng trùng mã được gom thành SoLuong=2, hai đăng ký độc lập.
DECLARE @DSNhieu dbo.DS_GOI_BAN;
INSERT @DSNhieu(MaGoi,SoLuong) VALUES(@GoiNhieu,1),(@GoiNhieu,1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HVNhieu,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',
    @DanhSachGoi=@DSNhieu,@MaCN=@CNHD,@MaNV=@LTA,@NgayLapUTC=@NgayLapUTC,
    @MaHD=@HDNhieu OUTPUT,@SoDangKyTao=@SoDK OUTPUT;
SELECT @DKNhieu1=MIN(MaDK),@DKNhieu2=MAX(MaDK) FROM dbo.DANG_KY_GOI WHERE MaHD=@HDNhieu;
IF @SoDK<>2 OR @DKNhieu1=@DKNhieu2 OR @DKNhieu1 IS NULL
    OR (SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON WHERE MaHD=@HDNhieu AND MaGoi=@GoiNhieu)<>1
    OR NOT EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON WHERE MaHD=@HDNhieu AND MaGoi=@GoiNhieu AND SoLuong=2 AND DonGia=1200000)
    OR (SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaHD=@HDNhieu AND SoBuoiTong=12 AND SoBuoiConLai=12 AND MaCN=@CNHD)<>2
    THROW 59957,N'Mua hai đơn vị phải tạo hai đăng ký 12 buổi từ một dòng giá, không gộp thành 24 buổi.',1;
SET @SoKiemTra+=1;
EXEC dbo.sp_DatLichHenPT @MaHV=@HVNhieu,@MaDK=@DKNhieu1,@MaHLV=@PTA,@MaCN=@CNHD,@NgayTap=@NgayTapNhieu,@MaCa=@MaCa,@MaLichHen=@LichNhieu OUTPUT;
EXEC dbo.sp_HoanThanhBuoiPT @MaHLV=@PTA,@MaLichHen=@LichNhieu,@MaBuoiTap=@BuoiNhieu OUTPUT;
IF @BuoiNhieu IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK=@DKNhieu1 AND SoBuoiConLai=11)
    OR NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK=@DKNhieu2 AND SoBuoiConLai=12)
    OR (SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=@BuoiNhieu AND SoTienHoaHong=10000 AND MaCN=@CNHD)<>1
    THROW 59958,N'Hoàn thành một đăng ký chỉ trừ đúng đăng ký đó; hoa hồng không nhân SoLuong hóa đơn.',1;
SET @SoKiemTra+=1;

-- Gọi báo cáo Mỹ trên hai hóa đơn mới ở CN hóa đơn: kiểm tra tương thích và
-- hoa hồng giữ nguyên. Không thay bộ assertion tính doanh thu riêng của Mỹ.
DECLARE @BaoCaoTruoc NVARCHAR(MAX)=(SELECT * FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap IN(@Buoi,@BuoiNhieu) ORDER BY MaHoaHong FOR XML RAW,ROOT('hh'));
EXEC dbo.sp_BaoCaoDoanhThu @MaNV=@QL,@MaCN=@CNHD,@TuNgay=@HomNay,@DenNgay=@HomNay;
DECLARE @BaoCaoSau NVARCHAR(MAX)=(SELECT * FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap IN(@Buoi,@BuoiNhieu) ORDER BY MaHoaHong FOR XML RAW,ROOT('hh'));
IF @BaoCaoTruoc<>@BaoCaoSau OR @@TRANCOUNT<>0
    THROW 59959,N'Báo cáo doanh thu không được đổi hoa hồng hoặc để transaction mở.',1;
SET @SoKiemTra+=1;

SELECT @SoKiemTra AS SoKiemTraTichHop,
    N'Đạt: thanh toán/gia hạn khác CN, voucher/Loyalty, giá trước voucher, nhiều đơn vị, PT/InBody/đánh giá và gọi báo cáo Mỹ' AS KetQua,
    @HD AS MaHDGiaHan,@DKMoi AS MaDKGiaHan,@Buoi AS MaBuoiGiaHan,
    @CNHD AS MaCNHoaDon,@CNPT AS MaCNBuoiPT;
