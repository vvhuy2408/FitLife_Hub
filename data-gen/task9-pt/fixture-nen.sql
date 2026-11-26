/* Task 9 — Vỹ: nền tổng hợp CHỈ để kiểm tra bộ sinh trong CSDL GUID trống.
   Đây không phải seed nền dùng chung của Mỹ/Huy/Quyên.
   Caller tạo #Task9PTConfig và #Task9PTNguon trên cùng connection.
   Không giả định mã IDENTITY; OUTPUT giữ ánh xạ thứ tự nguồn sang mã thật.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;

DECLARE @TenFixture SYSNAME = DB_NAME(), @TienToFixture NVARCHAR(40) = N'FitLife_Task9_PT_Test_';
IF LEFT(@TenFixture, LEN(@TienToFixture)) <> @TienToFixture
    OR LEN(@TenFixture) <> LEN(@TienToFixture) + 32
    OR RIGHT(@TenFixture,32) COLLATE Latin1_General_100_BIN2 LIKE N'%[^0-9a-f]%'
    THROW 58900, N'Fixture nền chỉ được chạy trong CSDL GUID FitLife_Task9_PT_Test_ do runner tạo.', 1;
IF @@TRANCOUNT <> 0
    THROW 58901, N'Chạy fixture nền ngoài transaction đang mở.', 1;
IF OBJECT_ID(N'tempdb..#Task9PTConfig') IS NULL OR OBJECT_ID(N'tempdb..#Task9PTNguon') IS NULL
    THROW 58902, N'Caller phải tạo #Task9PTConfig và #Task9PTNguon trước.', 1;
IF (SELECT COUNT(*) FROM #Task9PTConfig) <> 1 OR EXISTS(SELECT 1 FROM #Task9PTNguon)
    THROW 58903, N'Cần đúng một cấu hình và bảng ánh xạ nguồn trống.', 1;

DECLARE @TuNgay DATE, @DenNgay DATE, @SoHV INT, @MoiNgay INT, @SoCho INT,
        @TongHoanThanh BIGINT, @SoDKMoiHV INT, @CVPT INT, @CVLT INT, @MaGoi INT;
SELECT @TuNgay=TuNgay, @DenNgay=DenNgay, @SoHV=SoHoiVien,
       @MoiNgay=SoBuoiMoiNgay, @SoCho=SoLichCho
FROM #Task9PTConfig;
IF @TuNgay IS NULL OR @DenNgay IS NULL OR @DenNgay < @TuNgay
    OR @SoHV IS NULL OR @SoHV NOT BETWEEN 1 AND 5760
    OR @MoiNgay IS NULL OR @MoiNgay NOT BETWEEN 1 AND @SoHV OR @SoCho IS NULL OR @SoCho < 0
    THROW 58904, N'Cấu hình fixture không hợp lệ; tối đa 5.760 HV (384 PT × 15 ca).', 1;
SET @TongHoanThanh = CONVERT(BIGINT,DATEDIFF(DAY,@TuNgay,@DenNgay)+1)*@MoiNgay;
-- Hoàn thành và lịch chờ có thể bắt đầu hai vòng phân phối riêng.
SET @SoDKMoiHV = CONVERT(INT,((@TongHoanThanh+@SoHV-1)/@SoHV
    +(CONVERT(BIGINT,@SoCho)+@SoHV-1)/@SoHV+11)/12);
IF @SoDKMoiHV NOT BETWEEN 1 AND 10000
    THROW 58905, N'Số đăng ký mỗi hội viên vượt giới hạn fixture.', 1;
IF EXISTS(SELECT 1 FROM dbo.CHUC_VU) OR EXISTS(SELECT 1 FROM dbo.CHI_NHANH)
    OR EXISTS(SELECT 1 FROM dbo.NHAN_SU) OR EXISTS(SELECT 1 FROM dbo.HOI_VIEN)
    OR EXISTS(SELECT 1 FROM dbo.GOI_DICH_VU) OR EXISTS(SELECT 1 FROM dbo.CA_DAY)
    OR EXISTS(SELECT 1 FROM dbo.HOA_DON) OR EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI)
    OR EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT)
    THROW 58906, N'Fixture nền cần các bảng nền và lịch PT trống; không ghép vào dữ liệu đã có.', 1;

CREATE TABLE #T9FixtureN(n INT NOT NULL PRIMARY KEY);
;WITH d(n) AS (SELECT n FROM (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n))
INSERT #T9FixtureN(n)
SELECT 1+a.n+10*b.n+100*c.n+1000*d.n
FROM d a CROSS JOIN d b CROSS JOIN d c CROSS JOIN d;
CREATE TABLE #T9FixtureCN(n INT NOT NULL PRIMARY KEY, MaCN INT NOT NULL);
CREATE TABLE #T9FixtureNS(n INT NOT NULL PRIMARY KEY, MaNV INT NOT NULL);
CREATE TABLE #T9FixtureHV(n INT NOT NULL PRIMARY KEY, MaHV INT NOT NULL);
CREATE TABLE #T9FixtureCa(n INT NOT NULL PRIMARY KEY, MaCa INT NOT NULL);
CREATE TABLE #T9FixtureHD(ThuTuHV INT NOT NULL, ThuTuDK INT NOT NULL, MaHD INT NOT NULL,
    PRIMARY KEY(ThuTuHV,ThuTuDK));
CREATE TABLE #T9FixtureDK(ThuTuHV INT NOT NULL, ThuTuDK INT NOT NULL, MaDK INT NOT NULL,
    PRIMARY KEY(ThuTuHV,ThuTuDK));

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.CHUC_VU(TenCV) VALUES(N'PT'); SET @CVPT=CONVERT(INT,SCOPE_IDENTITY());
    INSERT dbo.CHUC_VU(TenCV) VALUES(N'LeTan'); SET @CVLT=CONVERT(INT,SCOPE_IDENTITY());

    MERGE dbo.CHI_NHANH AS t
    USING (SELECT n FROM #T9FixtureN WHERE n<=12) s ON 1=0
    WHEN NOT MATCHED THEN INSERT(TenCN,DiaChi,Sdt,GioMoCua,GioDongCua)
        VALUES(CONCAT(N'Fixture Task9 CN ',s.n),N'Nền tổng hợp cô lập',
               CONCAT('097',RIGHT('0000000'+CONVERT(VARCHAR(7),s.n),7)),'06:00','22:00')
    OUTPUT s.n,inserted.MaCN INTO #T9FixtureCN;

    MERGE dbo.NHAN_SU AS t
    USING (SELECT f.n,c.MaCN FROM #T9FixtureN f JOIN #T9FixtureCN c
        ON c.n=CASE WHEN f.n<=384 THEN (f.n-1)/32+1 ELSE f.n-384 END
        WHERE f.n<=396) s ON 1=0
    WHEN NOT MATCHED THEN INSERT(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
        VALUES(CONCAT(N'Fixture Task9 ',CASE WHEN s.n<=384 THEN N'PT ' ELSE N'Lễ tân ' END,s.n),
            DATEADD(YEAR,-35,@TuNgay),N'Nam',
            CONCAT('099',RIGHT('0000000'+CONVERT(VARCHAR(7),s.n),7)),
            CONCAT('98',RIGHT('0000000000'+CONVERT(VARCHAR(10),s.n),10)),
            CASE WHEN s.n<=384 THEN @CVPT ELSE @CVLT END,s.MaCN,10000000,DATEADD(YEAR,-1,@TuNgay))
    OUTPUT s.n,inserted.MaNV INTO #T9FixtureNS;

    INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet)
    SELECT p.MaNV,c.MaCN,DATEADD(YEAR,-1,@TuNgay),lt.MaNV
    FROM #T9FixtureNS p JOIN #T9FixtureCN c
        ON c.n=CASE WHEN p.n<=384 THEN (p.n-1)/32+1 ELSE p.n-384 END
    JOIN #T9FixtureNS lt ON lt.n=384+c.n;
    INSERT dbo.HUAN_LUYEN_VIEN(MaHLV)
    SELECT MaNV FROM #T9FixtureNS WHERE n<=384;
    INSERT dbo.CHINH_SACH_HOA_HONG(MaCN,LoaiGoi,DonGia,TyLeHoaHong,NgayHieuLuc,MaNV_Duyet)
    SELECT c.MaCN,N'GoiPT',NULL,10,DATEADD(YEAR,-1,@TuNgay),lt.MaNV
    FROM #T9FixtureCN c JOIN #T9FixtureNS lt ON lt.n=384+c.n;

    MERGE dbo.CA_DAY AS t
    USING (SELECT n,CONVERT(TIME(0),DATEADD(HOUR,
        CASE WHEN n<=4 THEN n+16 ELSE n+1 END,CONVERT(DATETIME2(0),'20000101'))) AS Gio
        FROM #T9FixtureN WHERE n<=15) s ON 1=0
    WHEN NOT MATCHED THEN INSERT(TenCa,GioBatDau,GioKetThuc)
        VALUES(CONCAT(N'Fixture Task9 ca ',s.n),s.Gio,DATEADD(HOUR,1,s.Gio))
    OUTPUT s.n,inserted.MaCa INTO #T9FixtureCa;

    MERGE dbo.HOI_VIEN AS t
    USING (SELECT f.n,c.MaCN,lt.MaNV FROM #T9FixtureN f
        JOIN #T9FixtureCN c ON c.n=((f.n-1)%384)/32+1
        JOIN #T9FixtureNS lt ON lt.n=384+c.n WHERE f.n<=@SoHV) s ON 1=0
    WHEN NOT MATCHED THEN INSERT(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
        VALUES(CONCAT(N'Fixture Task9 HV ',s.n),
            CONCAT('098',RIGHT('0000000'+CONVERT(VARCHAR(7),s.n),7)),
            CONCAT('97',RIGHT('0000000000'+CONVERT(VARCHAR(10),s.n),10)),N'Khac',
            DATEADD(YEAR,-25,@TuNgay),DATEADD(DAY,-30,CONVERT(DATETIME2(0),@TuNgay)),s.MaCN,s.MaNV)
    OUTPUT s.n,inserted.MaHV INTO #T9FixtureHV;

    INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,SoBuoiPT,GiaTien)
    VALUES(N'Fixture Task9 PT 12 buổi',N'GoiPT',12,6000000);
    SET @MaGoi=CONVERT(INT,SCOPE_IDENTITY());

    -- Một hóa đơn/đăng ký, giá lúc bán 1.000.001đ khác giá danh mục để đối soát nguồn giá.
    MERGE dbo.HOA_DON AS t
    USING (SELECT h.n AS ThuTuHV,k.n AS ThuTuDK,h.MaHV,c.MaCN,lt.MaNV
        FROM #T9FixtureHV h CROSS JOIN #T9FixtureN k
        JOIN #T9FixtureCN c ON c.n=((h.n-1)%384)/32+1
        JOIN #T9FixtureNS lt ON lt.n=384+c.n WHERE k.n<=@SoDKMoiHV) s ON 1=0
    WHEN NOT MATCHED THEN INSERT(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
        VALUES(DATEADD(DAY,-1,CONVERT(DATETIME2(0),@TuNgay)),s.MaHV,s.MaNV,s.MaCN,
               N'TaiQuay',N'TienMat',1000001,0)
    OUTPUT s.ThuTuHV,s.ThuTuDK,inserted.MaHD INTO #T9FixtureHD;
    INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia)
    SELECT MaHD,@MaGoi,1,1000001 FROM #T9FixtureHD;

    -- Các đăng ký độc lập cùng bắt đầu TuNgay; không giả là giao dịch gia hạn.
    MERGE dbo.DANG_KY_GOI AS t
    USING (SELECT hd.ThuTuHV,hd.ThuTuDK,hd.MaHD,h.MaHV,c.MaCN
        FROM #T9FixtureHD hd JOIN #T9FixtureHV h ON h.n=hd.ThuTuHV
        JOIN #T9FixtureCN c ON c.n=((h.n-1)%384)/32+1) s ON 1=0
    WHEN NOT MATCHED THEN INSERT(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
        VALUES(s.MaHV,@MaGoi,s.MaHD,s.MaCN,
            DATEADD(DAY,-1,CONVERT(DATETIME2(0),@TuNgay)),@TuNgay,12,12)
    OUTPUT s.ThuTuHV,s.ThuTuDK,inserted.MaDK INTO #T9FixtureDK;

    INSERT #Task9PTNguon(ThuTuHV,ThuTuDK,MaDK,MaHLV,MaCa)
    SELECT d.ThuTuHV,d.ThuTuDK,d.MaDK,p.MaNV,c.MaCa
    FROM #T9FixtureDK d
    JOIN #T9FixtureNS p ON p.n=(d.ThuTuHV-1)%384+1
    JOIN #T9FixtureCa c ON c.n=(d.ThuTuHV-1)/384+1;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

DROP TABLE #T9FixtureDK;
DROP TABLE #T9FixtureHD;
DROP TABLE #T9FixtureCa;
DROP TABLE #T9FixtureHV;
DROP TABLE #T9FixtureNS;
DROP TABLE #T9FixtureCN;
DROP TABLE #T9FixtureN;
