/*
    Task 7 - Vỹ: đối soát các truy vấn với kết quả tính tay.
    Chỉ chạy từ test-task7-pt.ps1 trong CSDL GUID của lượt thử.
    Dữ liệu có tiền tố Task7Q; toàn bộ fixture rollback, không phải seed nhóm.
*/
SET NOCOUNT ON;
IF DB_NAME() NOT LIKE N'FitLife[_]Task7[_]PT[_]Test[_]%'
    THROW 58900, N'Bộ thử truy vấn chỉ được chạy trong CSDL GUID Task 7 PT.', 1;
IF @@TRANCOUNT <> 0
    THROW 58901, N'Kết thúc transaction cũ trước bộ thử truy vấn.', 1;
SET XACT_ABORT OFF; -- Cần CATCH lỗi phạm vi quyền mà vẫn rollback fixture cuối lượt.
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @CNA INT, @CNB INT, @CVPT INT, @CVQL INT, @CVGD INT;
    DECLARE @PTA INT, @PTB INT, @QL INT, @GD INT, @HVA INT, @HVB INT;
    DECLARE @Goi INT, @HDA INT, @HDB INT, @HDHV INT, @DKA INT, @DKB INT, @DKHet INT, @Ca INT;
    DECLARE @D DATE = CONVERT(DATE, '20261110', 112);
    DECLARE @D89 DATE = DATEADD(DAY, -89, @D), @D90 DATE = DATEADD(DAY, -90, @D);
    DECLARE @NgayXem DATE = CONVERT(DATE, '20261114', 112);
    SELECT @CVPT = MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'PT';
    IF @CVPT IS NULL BEGIN INSERT dbo.CHUC_VU(TenCV) VALUES(N'PT'); SET @CVPT = SCOPE_IDENTITY(); END;
    SELECT @CVQL = MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy';
    IF @CVQL IS NULL BEGIN INSERT dbo.CHUC_VU(TenCV) VALUES(N'QuanLy'); SET @CVQL = SCOPE_IDENTITY(); END;
    SELECT @CVGD = MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'GiamDoc';
    IF @CVGD IS NULL BEGIN INSERT dbo.CHUC_VU(TenCV) VALUES(N'GiamDoc'); SET @CVGD = SCOPE_IDENTITY(); END;
    INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Task7Q A',N'Fixture rollback','0977000001'); SET @CNA=SCOPE_IDENTITY();
    INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Task7Q B',N'Fixture rollback','0977000002'); SET @CNB=SCOPE_IDENTITY();
    INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
    VALUES(N'Task7Q An','19900101',N'Nam','0977100001','770000000001',@CVPT,@CNB,10000000,'20200101'); SET @PTA=SCOPE_IDENTITY();
    INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
    VALUES(N'Task7Q PT B','19900101',N'Nam','0977100002','770000000002',@CVPT,@CNA,10000000,'20200101'); SET @PTB=SCOPE_IDENTITY();
    INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
    VALUES(N'Task7Q quản lý','19900101',N'Nam','0977100003','770000000003',@CVQL,@CNA,10000000,'20200101'); SET @QL=SCOPE_IDENTITY();
    INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
    VALUES(N'Task7Q giám đốc','19900101',N'Nam','0977100004','770000000004',@CVGD,@CNA,10000000,'20200101'); SET @GD=SCOPE_IDENTITY();
    INSERT dbo.HUAN_LUYEN_VIEN(MaHLV) VALUES(@PTA),(@PTB);
    INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,NgayKetThuc,MaNV_Duyet)
    VALUES(@PTA,@CNA,'20200101','20261109',@GD),(@PTA,@CNB,'20261110',NULL,@GD),(@PTB,@CNA,'20200101',NULL,@GD);
    INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
    VALUES(N'Task7Q HV A','0977200001','771000000001',N'Nam','20000101','20250101',@CNA,@QL); SET @HVA=SCOPE_IDENTITY();
    INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
    VALUES(N'Task7Q HV B','0977200002','771000000002',N'Nam','20000101','20250101',@CNB,@QL); SET @HVB=SCOPE_IDENTITY();
    INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,SoBuoiPT,GiaTien)
    VALUES(N'Task7Q PT12',N'GoiPT',12,12000); SET @Goi=SCOPE_IDENTITY();
    INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
    VALUES('20260101',@HVA,@QL,@CNA,N'TaiQuay',N'TienMat',12000,0); SET @HDA=SCOPE_IDENTITY();
    INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
    VALUES('20261110',@HVA,@QL,@CNB,N'TaiQuay',N'TienMat',12000,0); SET @HDB=SCOPE_IDENTITY();
    INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
    VALUES('20260101',@HVB,@QL,@CNB,N'TaiQuay',N'TienMat',12000,0); SET @HDHV=SCOPE_IDENTITY();
    INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia)
    VALUES(@HDA,@Goi,1,12000),(@HDB,@Goi,1,12000),(@HDHV,@Goi,1,12000);
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
    VALUES(@HVA,@Goi,@HDA,@CNA,'20260101','20200101',12,7); SET @DKA=SCOPE_IDENTITY();
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
    VALUES(@HVA,@Goi,@HDB,@CNB,'20261110','20261110',12,10); SET @DKB=SCOPE_IDENTITY();
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
    VALUES(@HVB,@Goi,@HDHV,@CNB,'20260101','20200101',12,1); SET @DKHet=SCOPE_IDENTITY();
    SELECT TOP (1) @Ca=MaCa FROM dbo.CA_DAY WHERE GioBatDau='17:00' AND GioKetThuc='18:00' ORDER BY MaCa;
    IF @Ca IS NULL BEGIN INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'Task7Q 17-18','17:00','18:00'); SET @Ca=SCOPE_IDENTITY(); END;
    DECLARE @Lich TABLE(MaLichHen INT, NgayTap DATE, MaCN INT);
    DECLARE @Buoi TABLE(MaBuoiTap INT, MaLichHen INT);
    INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai)
    OUTPUT inserted.MaLichHen,inserted.NgayTap,inserted.MaCN INTO @Lich
    SELECT @HVA,@PTA,CASE WHEN v.MaCN=@CNA THEN @DKA ELSE @DKB END,@Ca,v.MaCN,v.NgayTap,N'HoanThanh'
    FROM (VALUES(@CNA,CONVERT(DATE,'20261031',112)),(@CNA,CONVERT(DATE,'20261101',112)),
        (@CNA,@D89),(@CNA,@D90),(@CNB,@D),(@CNB,DATEADD(DAY,1,@D)),
        (@CNA,CONVERT(DATE,'20261102',112))) v(MaCN,NgayTap);
    INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen,NoiDungTap)
    OUTPUT inserted.MaBuoiTap,inserted.MaLichHen INTO @Buoi
    SELECT MaLichHen,N'Task7Q buổi thử' FROM @Lich;
    INSERT dbo.DANH_GIA_PT(MaBuoiTap,SoSao,NgayDanhGia)
    SELECT b.MaBuoiTap,CASE l.NgayTap WHEN '20261031' THEN 5 WHEN '20261101' THEN 4
        WHEN @D89 THEN 1 WHEN @D90 THEN 5 WHEN @D THEN 2 ELSE 5 END,'20261114'
    FROM @Buoi b JOIN @Lich l ON l.MaLichHen=b.MaLichHen WHERE l.NgayTap<>'20261102';
    INSERT dbo.HOA_HONG_BUOI_TAP(MaBuoiTap,MaHLV,MaCN,SoTienHoaHong)
    SELECT b.MaBuoiTap,@PTA,l.MaCN,CASE l.NgayTap WHEN '20261031' THEN 100 WHEN '20261101' THEN 150
        WHEN @D89 THEN 50 WHEN @D90 THEN 70 WHEN @D THEN 200 ELSE 250 END
    FROM @Buoi b JOIN @Lich l ON l.MaLichHen=b.MaLichHen WHERE l.NgayTap<>'20261102';
    -- Fixture có một buổi thiếu hoa hồng có chủ ý để thử cột cảnh báo số liệu.
    INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap)
    VALUES(@HVA,@PTA,@DKB,@Ca,@CNB,'20261120'),(@HVB,@PTA,@DKHet,@Ca,@CNB,'20261121'),
        (@HVA,@PTA,@DKA,@Ca,@CNA,'20261030');
    DECLARE @DauThang DATE='20261101',@CuoiThang DATE='20261130';
    IF NOT EXISTS(SELECT 1 FROM dbo.fn_Task7HieuSuatPT(@PTA,NULL,@DauThang,@CuoiThang,@D89,@D)
        WHERE SoBuoiHoanThanhThang=4 AND SoDanhGiaThang=3
          AND ABS(DiemTrungBinhThang-CONVERT(DECIMAL(12,6),11.0/3))<0.00001
          AND SoDanhGia90Ngay=4 AND DiemKPI90Ngay=3
          AND TongHoaHongThang=600 AND SoBuoiThieuHoaHongThang=1)
        THROW 58902,N'Sai tháng/KPI d-89..d hoặc cộng hoa hồng sau điều chuyển.',1;
    IF NOT EXISTS(SELECT 1 FROM dbo.fn_Task7HieuSuatPT(@PTA,@CNA,@DauThang,@CuoiThang,@D89,@D)
        WHERE SoBuoiHoanThanhThang=2 AND SoDanhGiaThang=1 AND DiemTrungBinhThang=4
          AND SoDanhGia90Ngay=3 AND ABS(DiemKPI90Ngay-CONVERT(DECIMAL(12,6),10.0/3))<0.00001
          AND TongHoaHongThang=150 AND SoBuoiThieuHoaHongThang=1)
        THROW 58903,N'Sai phạm vi chi nhánh cũ của PT đã chuyển đi.',1;
    IF NOT EXISTS(SELECT 1 FROM dbo.fn_Task7HieuSuatPT(@PTA,@CNB,@DauThang,@CuoiThang,@D89,@D)
        WHERE SoBuoiHoanThanhThang=2 AND DiemTrungBinhThang=3.5 AND DiemKPI90Ngay=2
          AND TongHoaHongThang=450 AND SoBuoiThieuHoaHongThang=0)
        THROW 58904,N'Sai chi nhánh mới hoặc tính điểm theo ngày gửi thay vì ngày tập.',1;
    IF NOT EXISTS(SELECT 1 FROM dbo.fn_Task7HieuSuatPT(@PTB,@CNA,@DauThang,@CuoiThang,@D89,@D)
        WHERE SoBuoiHoanThanhThang=0 AND SoDanhGiaThang=0 AND DiemTrungBinhThang IS NULL
          AND SoDanhGia90Ngay=0 AND DiemKPI90Ngay IS NULL AND TongHoaHongThang=0)
        THROW 58905,N'PT chưa có đánh giá phải trả NULL, không phải 0 sao.',1;
    EXEC dbo.sp_XemHieuSuatCaNhanPT @MaHLV=@PTA,@Nam=2026,@Thang=11,@NgayBaoCao=@D;
    EXEC dbo.sp_XemHieuSuatPTChiNhanh @MaNguoiXem=@QL,@MaCN=@CNA,@Nam=2026,@Thang=11,@NgayBaoCao=@D;
    EXEC dbo.sp_XemHieuSuatPTChiNhanh @MaNguoiXem=@GD,@MaCN=@CNB,@Nam=2026,@Thang=11,@NgayBaoCao=@D;
    DECLARE @MaLoi INT=0;
    BEGIN TRY
        EXEC dbo.sp_XemHieuSuatPTChiNhanh @MaNguoiXem=@QL,@MaCN=@CNB,@Nam=2026,@Thang=11,@NgayBaoCao=@D;
    END TRY BEGIN CATCH SET @MaLoi=ERROR_NUMBER(); END CATCH;
    IF @MaLoi<>58304 THROW 58906,N'Quản lý được xem nhầm chi nhánh.',1;
    DECLARE @HocVien TABLE(MaHV INT,HoTenHoiVien NVARCHAR(100),MaDK INT,MaGoi INT,TenGoi NVARCHAR(100),
        MaCN INT,NgayBatDau DATE,SoBuoiTong INT,SoBuoiConLai INT,SoLichDaDat BIGINT,SoBuoiKhaDung BIGINT);
    INSERT @HocVien EXEC dbo.sp_XemHocVienPT @MaHLV=@PTA,@NgayXem=@NgayXem;
    IF (SELECT COUNT(*) FROM @HocVien)<>2
        OR NOT EXISTS(SELECT 1 FROM @HocVien WHERE MaDK=@DKA AND MaHV=@HVA
            AND SoBuoiConLai=7 AND SoLichDaDat=1 AND SoBuoiKhaDung=6)
        OR NOT EXISTS(SELECT 1 FROM @HocVien WHERE MaDK=@DKB AND MaHV=@HVA
            AND SoBuoiConLai=10 AND SoLichDaDat=1 AND SoBuoiKhaDung=9)
        THROW 58907,N'CN10 phải giữ đăng ký có buổi hoàn thành hoặc lịch sắp tới, loại hết buổi khả dụng và tính đúng giữ chỗ.',1;

    -- Review Huy ngày 15/11: ba ca tách riêng, không đổi fixture tính hiệu suất ở trên.
    DECLARE @HVBinh INT,@HVChi INT,@HVDung INT,@HDBinh INT,@HDChi INT,@HDDung INT;
    DECLARE @DKBinh INT,@DKChi INT,@DKDung INT,@DKKhacPT INT,@DKSaiChu INT,@DKDaHuy INT;
    DECLARE @LichChi INT,@BuoiChi INT,@LichDaHuy INT,@BuoiDaHuy INT;
    INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
    VALUES(N'Task7Q Bình','0977200003','771000000003',N'Nam','20000101','20250101',@CNB,@QL); SET @HVBinh=SCOPE_IDENTITY();
    INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
    VALUES(N'Task7Q Chi','0977200004','771000000004',N'Nu','20000101','20250101',@CNB,@QL); SET @HVChi=SCOPE_IDENTITY();
    INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
    VALUES(N'Task7Q Dũng','0977200005','771000000005',N'Nam','20000101','20250101',@CNB,@QL); SET @HVDung=SCOPE_IDENTITY();
    INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
    VALUES('20261110',@HVBinh,@QL,@CNB,N'TaiQuay',N'TienMat',12000,0); SET @HDBinh=SCOPE_IDENTITY();
    INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
    VALUES('20261110',@HVChi,@QL,@CNB,N'TaiQuay',N'TienMat',12000,0); SET @HDChi=SCOPE_IDENTITY();
    INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
    VALUES('20261110',@HVDung,@QL,@CNB,N'TaiQuay',N'TienMat',12000,0); SET @HDDung=SCOPE_IDENTITY();
    INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia)
    VALUES(@HDBinh,@Goi,1,12000),(@HDChi,@Goi,1,12000),(@HDDung,@Goi,1,12000);
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
    VALUES(@HVBinh,@Goi,@HDBinh,@CNB,'20261110','20261110',12,12); SET @DKBinh=SCOPE_IDENTITY();
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
    VALUES(@HVChi,@Goi,@HDChi,@CNB,'20261110','20261110',12,11); SET @DKChi=SCOPE_IDENTITY();
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
    VALUES(@HVDung,@Goi,@HDDung,@CNB,'20261110','20261110',12,12); SET @DKDung=SCOPE_IDENTITY();
    INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap)
    VALUES(@HVBinh,@PTA,@DKBinh,@Ca,@CNB,'20261122');
    INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai)
    VALUES(@HVChi,@PTA,@DKChi,@Ca,@CNB,'20261112',N'HoanThanh'); SET @LichChi=SCOPE_IDENTITY();
    INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen,NoiDungTap)
    VALUES(@LichChi,N'Task7Q Chi đã tập với An; chưa đặt lịch tiếp'); SET @BuoiChi=SCOPE_IDENTITY();
    INSERT dbo.HOA_HONG_BUOI_TAP(MaBuoiTap,MaHLV,MaCN,SoTienHoaHong)
    VALUES(@BuoiChi,@PTA,@CNB,100);
    INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai,ThoiDiemHuy)
    VALUES(@HVDung,@PTA,@DKDung,@Ca,@CNB,'20261123',N'DaHuy','20261114');

    -- Cùng hội viên của An nhưng đăng ký này chỉ có lịch với PT B: không lan quyền theo MaHV.
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
    VALUES(@HVA,@Goi,@HDA,@CNA,'20260101','20200101',12,12); SET @DKKhacPT=SCOPE_IDENTITY();
    INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap)
    VALUES(@HVA,@PTB,@DKKhacPT,@Ca,@CNA,'20261124');
    -- Dữ liệu lỗi có chủ ý: lịch trỏ đúng MaDK nhưng sai MaHV, để kiểm cả hai mã trong EXISTS.
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
    VALUES(@HVA,@Goi,@HDB,@CNB,'20261110','20261110',12,12); SET @DKSaiChu=SCOPE_IDENTITY();
    INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap)
    VALUES(@HVB,@PTA,@DKSaiChu,@Ca,@CNB,'20261126');
    -- Đăng ký đã hủy vẫn phải bị loại dù từng hoàn thành buổi với An.
    INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai,TrangThai)
    VALUES(@HVA,@Goi,@HDB,@CNB,'20261110','20261110',12,11,N'DaHuy'); SET @DKDaHuy=SCOPE_IDENTITY();
    INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai)
    VALUES(@HVA,@PTA,@DKDaHuy,@Ca,@CNB,'20261113',N'HoanThanh'); SET @LichDaHuy=SCOPE_IDENTITY();
    INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen,NoiDungTap)
    VALUES(@LichDaHuy,N'Task7Q đăng ký đã hủy sau buổi'); SET @BuoiDaHuy=SCOPE_IDENTITY();
    INSERT dbo.HOA_HONG_BUOI_TAP(MaBuoiTap,MaHLV,MaCN,SoTienHoaHong)
    VALUES(@BuoiDaHuy,@PTA,@CNB,100);
    UPDATE dbo.CHI_TIET_HOA_DON SET SoLuong=2 WHERE MaHD=@HDA AND MaGoi=@Goi;
    UPDATE dbo.CHI_TIET_HOA_DON SET SoLuong=3 WHERE MaHD=@HDB AND MaGoi=@Goi;
    UPDATE dbo.HOA_DON SET TongTien=24000 WHERE MaHD=@HDA;
    UPDATE dbo.HOA_DON SET TongTien=36000 WHERE MaHD=@HDB;

    DELETE FROM @HocVien;
    INSERT @HocVien EXEC dbo.sp_XemHocVienPT @MaHLV=@PTA,@NgayXem=@NgayXem;
    IF NOT EXISTS(SELECT 1 FROM @HocVien WHERE MaHV=@HVBinh AND MaDK=@DKBinh
        AND SoBuoiConLai=12 AND SoLichDaDat=1 AND SoBuoiKhaDung=11)
        THROW 58912,N'Bình có lịch DaDat sắp tới với An phải hiện.',1;
    IF NOT EXISTS(SELECT 1 FROM @HocVien WHERE MaHV=@HVChi AND MaDK=@DKChi
        AND SoBuoiConLai=11 AND SoLichDaDat=0 AND SoBuoiKhaDung=11)
        THROW 58913,N'Chi đã hoàn thành với An, chưa đặt tiếp và còn buổi khả dụng phải hiện.',1;
    IF EXISTS(SELECT 1 FROM @HocVien WHERE MaHV=@HVDung)
        THROW 58914,N'Dũng chỉ có lịch DaHuy với An không được hiện.',1;
    IF EXISTS(SELECT 1 FROM @HocVien WHERE MaDK=@DKKhacPT)
        THROW 58915,N'Không lan quyền của An sang đăng ký khác cùng hội viên chỉ do PT B phụ trách.',1;
    DECLARE @HocVienPTB TABLE(MaHV INT,HoTenHoiVien NVARCHAR(100),MaDK INT,MaGoi INT,TenGoi NVARCHAR(100),
        MaCN INT,NgayBatDau DATE,SoBuoiTong INT,SoBuoiConLai INT,SoLichDaDat BIGINT,SoBuoiKhaDung BIGINT);
    INSERT @HocVienPTB EXEC dbo.sp_XemHocVienPT @MaHLV=@PTB,@NgayXem=@NgayXem;
    IF (SELECT COUNT(*) FROM @HocVienPTB)<>1
        OR NOT EXISTS(SELECT 1 FROM @HocVienPTB WHERE MaDK=@DKKhacPT AND MaHV=@HVA)
        THROW 58916,N'PT B chỉ được thấy đúng đăng ký mình phụ trách, không thấy học viên của An.',1;
    IF EXISTS(SELECT 1 FROM @HocVien WHERE MaDK=@DKSaiChu)
        THROW 58917,N'Lịch cùng MaDK nhưng sai MaHV không được tạo quyền xem.',1;
    IF EXISTS(SELECT 1 FROM @HocVien WHERE MaDK=@DKDaHuy OR MaDK=@DKHet)
        THROW 58918,N'Đăng ký hủy hoặc hết buổi khả dụng phải bị loại kể cả có liên hệ với An.',1;
    SELECT v.TenHoiVien,v.KyVongHien,
        CONVERT(BIT,CASE WHEN EXISTS(SELECT 1 FROM @HocVien h WHERE h.MaHV=v.MaHV AND h.MaDK=v.MaDK)
            THEN 1 ELSE 0 END) AS ThucTeHien
    FROM (VALUES(N'Bình',@HVBinh,@DKBinh,CONVERT(BIT,1)),
        (N'Chi',@HVChi,@DKChi,CONVERT(BIT,1)),(N'Dũng',@HVDung,@DKDung,CONVERT(BIT,0)))
        v(TenHoiVien,MaHV,MaDK,KyVongHien);
    DECLARE @LichRS TABLE(MaLichHen INT,MaHLV INT,HoTenHLV NVARCHAR(100),MaHV INT,HoTenHoiVien NVARCHAR(100),
        MaDK INT,MaCN INT,NgayTap DATE,MaCa INT,TenCa NVARCHAR(50),GioBatDau TIME(0),GioKetThuc TIME(0),
        TrangThai NVARCHAR(20),SoBuoiConLai INT,MaBuoiTap INT,NoiDungTap NVARCHAR(500),GhiChuTienDo NVARCHAR(500));
    INSERT @LichRS EXEC dbo.sp_XemLichDayPT @MaHLV=@PTA,@NgayTap='20261231';
    IF EXISTS(SELECT 1 FROM @LichRS) THROW 58908,N'Ngày trống phải trả tập rỗng.',1;
    INSERT @LichRS EXEC dbo.sp_XemLichDayPT @MaHLV=@PTA,@NgayTap=@D;
    IF (SELECT COUNT(*) FROM @LichRS)<>1 OR NOT EXISTS(SELECT 1 FROM @LichRS WHERE MaHV=@HVA
        AND MaCN=@CNB AND MaBuoiTap IS NOT NULL AND TrangThai=N'HoanThanh')
        THROW 58909,N'Lịch dạy thiếu/sai dòng hoặc bị nhân bản bởi chi tiết.',1;
    DECLARE @HoSo TABLE(MaHLV INT,HoTen NVARCHAR(100),HangHLV NVARCHAR(20),TrangThai NVARCHAR(20),
        MaCN INT,TenCN NVARCHAR(100),NgayTap DATE);
    INSERT @HoSo EXEC dbo.sp_TraCuuHoSoPT @MaCN=@CNA,@NgayTap=@NgayXem;
    IF EXISTS(SELECT 1 FROM @HoSo WHERE MaHLV=@PTA) OR NOT EXISTS(SELECT 1 FROM @HoSo WHERE MaHLV=@PTB)
        THROW 58910,N'Tra hồ sơ dùng chi nhánh hiện tại/lịch sử công tác sai ngày.',1;
    ROLLBACK TRANSACTION;
    SET XACT_ABORT ON;
    IF @@TRANCOUNT<>0 OR EXISTS(SELECT 1 FROM dbo.CHI_NHANH WHERE TenCN IN(N'Task7Q A',N'Task7Q B'))
        THROW 58911,N'Fixture truy vấn chưa được rollback sạch.',1;
    SELECT 17 AS SoKiemTraTruyVan, N'Đạt: tháng/KPI, NULL, hoa hồng, chi nhánh, quyền quản lý, CN10 Bình/Chi/Dũng và phạm vi đăng ký, lịch và hồ sơ' AS KetQua;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    SET XACT_ABORT ON;
    THROW;
END CATCH;
