/*
 Task 9 — Vỹ, phiên bản task9-pt-v1.
 SQL Server 2022; chạy một lần trên CSDL thử/bộ lớn do Quyên chuẩn bị.
 Đầu vào/đầu ra là các bảng tạm #Task9PT... trong README cùng thư mục.
 Không tạo/sửa dữ liệu nền, không tắt ràng buộc, không đo hiệu năng A/B.
 Dữ liệu lịch sử được sinh theo tập, tương đương trạng thái sau giao dịch:
 một chi tiết + một hoa hồng/buổi; trừ buổi đúng đăng ký; InBody theo kỳ 7 ngày.
 Các ngày là ngày Việt Nam; timestamp hoàn thành/hủy được đổi sang UTC.
*/
IF @@TRANCOUNT <> 0
BEGIN
    RAISERROR(N'Chạy seed PT ngoài transaction của bên gọi.', 16, 1);
    RETURN;
END;
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET IMPLICIT_TRANSACTIONS OFF;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;

IF DB_NAME() IN (N'master',N'model',N'msdb',N'tempdb')
    THROW 60000,N'Chọn CSDL dữ liệu thử, không chạy trong CSDL hệ thống.',1;
IF OBJECT_ID(N'tempdb..#Task9PTConfig') IS NULL
    OR OBJECT_ID(N'tempdb..#Task9PTNguon') IS NULL
    OR OBJECT_ID(N'tempdb..#Task9PTThongKe') IS NULL
    OR OBJECT_ID(N'tempdb..#Task9PTMaMau') IS NULL
    OR OBJECT_ID(N'tempdb..#Task9PTPhanBo') IS NULL
    THROW 60001,N'Thiếu bảng tạm cấu hình, ánh xạ nguồn hoặc đầu ra; xem README.',1;
IF (SELECT COUNT_BIG(*) FROM #Task9PTConfig) <> 1
    THROW 60002,N'Cấu hình phải có đúng một dòng.',1;
IF EXISTS(SELECT 1 FROM #Task9PTThongKe) OR EXISTS(SELECT 1 FROM #Task9PTMaMau)
    OR EXISTS(SELECT 1 FROM #Task9PTPhanBo)
    THROW 60021,N'Các bảng tạm đầu ra phải trống trước lượt sinh.',1;

DECLARE @TuNgay DATE,@DenNgay DATE,@NgayChot DATE,@SoHV INT,
    @MoiNgay INT,@HuyMoiNgay INT,@Cho INT,@SoNgay INT,
    @SoHT BIGINT,@SoHuy BIGINT,@SoLich BIGINT,@SoN BIGINT;
SELECT @TuNgay=TuNgay,@DenNgay=DenNgay,@NgayChot=NgayChot,@SoHV=SoHoiVien,
    @MoiNgay=SoBuoiMoiNgay,@HuyMoiNgay=SoLichHuyMoiNgay,@Cho=SoLichCho
FROM #Task9PTConfig;
IF @TuNgay IS NULL OR @DenNgay IS NULL OR @NgayChot IS NULL
    OR @TuNgay>@DenNgay OR @DenNgay>@NgayChot OR @SoHV IS NULL OR @SoHV<1
    OR @MoiNgay IS NULL OR @MoiNgay<1 OR @MoiNgay>@SoHV
    OR @HuyMoiNgay IS NULL OR @HuyMoiNgay<0 OR @HuyMoiNgay>@MoiNgay
    OR @Cho IS NULL OR @Cho<0 OR @NgayChot>='99990101'
    THROW 60003,N'Cấu hình ngày/số dòng không hợp lệ: 0 <= hủy/ngày <= hoàn thành/ngày <= số hội viên.',1;
SET @SoNgay=DATEDIFF(DAY,@TuNgay,@DenNgay)+1;
SET @SoHT=CONVERT(BIGINT,@SoNgay)*@MoiNgay;
SET @SoHuy=CONVERT(BIGINT,@SoNgay)*@HuyMoiNgay;
SET @SoLich=@SoHT+@SoHuy+@Cho;
SET @SoN=CASE WHEN @SoHT>@Cho THEN @SoHT ELSE @Cho END;
IF @SoLich>10000000 OR @SoN>10000000
    THROW 60004,N'Mỗi lần sinh tối đa 10 triệu lịch; chia phiên bản dữ liệu khi cần quy mô lớn hơn.',1;
IF EXISTS(SELECT 1 FROM #Task9PTNguon WHERE ThuTuHV IS NULL OR ThuTuHV NOT BETWEEN 1 AND @SoHV
    OR ThuTuDK IS NULL OR ThuTuDK<1 OR MaDK IS NULL OR MaHLV IS NULL OR MaCa IS NULL)
    OR (SELECT COUNT(DISTINCT ThuTuHV) FROM #Task9PTNguon)<>@SoHV
    OR EXISTS(SELECT 1 FROM #Task9PTNguon GROUP BY ThuTuHV,ThuTuDK HAVING COUNT_BIG(*)<>1)
    OR EXISTS(SELECT 1 FROM #Task9PTNguon GROUP BY MaDK HAVING COUNT_BIG(*)<>1)
    OR EXISTS(SELECT 1 FROM #Task9PTNguon GROUP BY ThuTuHV
        HAVING MIN(ThuTuDK)<>1 OR MAX(ThuTuDK)<>COUNT_BIG(*)
            OR MIN(MaHLV)<>MAX(MaHLV) OR MIN(MaCa)<>MAX(MaCa))
    THROW 60005,N'Ánh xạ cần đủ ordinal hội viên; đăng ký liên tiếp từ 1, duy nhất; mỗi hội viên cố định PT/ca.',1;
IF EXISTS(SELECT 1 FROM (SELECT DISTINCT ThuTuHV,MaHLV,MaCa FROM #Task9PTNguon) s
    GROUP BY MaHLV,MaCa HAVING COUNT_BIG(*)<>1)
    THROW 60006,N'Hai hội viên không được dùng cùng cặp PT/ca trong ánh xạ cố định.',1;
IF EXISTS(SELECT 1 FROM (VALUES
    (N'UQ_LICH_HEN_PT_HLV_NgayTap_MaCa'),(N'UQ_LICH_HEN_PT_HV_NgayTap_MaCa')) n(Ten)
    WHERE NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N'dbo.LICH_HEN_PT')
        AND i.name=n.Ten AND i.is_unique=1 AND i.has_filter=1 AND i.is_disabled=0))
    THROW 60007,N'Cần giữ hai unique filtered index chống trùng PT và hội viên.',1;

DROP TABLE IF EXISTS #T9Nguon;
DROP TABLE IF EXISTS #T9Gia;
DROP TABLE IF EXISTS #T9N;
DROP TABLE IF EXISTS #T9Raw;
DROP TABLE IF EXISTS #T9Plan;
DROP TABLE IF EXISTS #T9NgayPT;
DROP TABLE IF EXISTS #T9NgayCN;
DROP TABLE IF EXISTS #T9Lich;
DROP TABLE IF EXISTS #T9Buoi;
DROP TABLE IF EXISTS #T9Do;

BEGIN TRY
    BEGIN TRANSACTION;
    -- UPDLOCK/HOLDLOCK giữ phiên bản đăng ký trong toàn bộ lượt nạp.
    SELECT s.ThuTuHV,s.ThuTuDK,s.MaDK,s.MaHLV,s.MaCa,d.MaHV,d.MaCN,d.MaHD,d.MaGoi,
        d.SoBuoiTong,d.SoBuoiConLai,d.TrangThai,d.NgayBatDau,d.NgayDangKy,d.NgayHetHan,
        g.LoaiGoi,g.SoBuoiPT,h.MaHV AS HVHoaDon,c.GioBatDau,c.GioKetThuc,
        p.TrangThai AS TrangThaiPT,
        SUM(CONVERT(BIGINT,d.SoBuoiTong)) OVER(PARTITION BY s.ThuTuHV
            ORDER BY s.ThuTuDK ROWS UNBOUNDED PRECEDING) AS DenBuoi
    INTO #T9Nguon
    FROM #Task9PTNguon s
    LEFT JOIN dbo.DANG_KY_GOI d WITH(UPDLOCK,HOLDLOCK) ON d.MaDK=s.MaDK
    LEFT JOIN dbo.GOI_DICH_VU g WITH(HOLDLOCK) ON g.MaGoi=d.MaGoi
    LEFT JOIN dbo.HOA_DON h WITH(HOLDLOCK) ON h.MaHD=d.MaHD
    LEFT JOIN dbo.CA_DAY c WITH(HOLDLOCK) ON c.MaCa=s.MaCa
    LEFT JOIN dbo.HUAN_LUYEN_VIEN p WITH(HOLDLOCK) ON p.MaHLV=s.MaHLV;
    IF EXISTS(SELECT 1 FROM #T9Nguon WHERE MaHV IS NULL OR MaCN IS NULL
        OR LoaiGoi IS NULL OR LoaiGoi<>N'GoiPT' OR SoBuoiTong IS NULL OR SoBuoiTong NOT IN(12,24,36)
        OR SoBuoiPT IS NULL OR SoBuoiPT<>SoBuoiTong OR SoBuoiConLai IS NULL OR SoBuoiConLai<>SoBuoiTong
        OR TrangThai IS NULL OR TrangThai<>N'DangHoatDong' OR NgayHetHan IS NOT NULL
        OR HVHoaDon IS NULL OR HVHoaDon<>MaHV OR GioBatDau IS NULL
        OR GioBatDau<'06:00' OR GioKetThuc>'21:00'
        OR DATEDIFF(SECOND,GioBatDau,GioKetThuc)<>3600
        OR TrangThaiPT IS NULL OR TrangThaiPT<>N'DangLamViec')
        THROW 60008,N'Nguồn phải là đăng ký PT mới nguyên quyền lợi, đúng hóa đơn/hội viên, PT và ca hợp lệ.',1;
    IF EXISTS(SELECT 1 FROM #T9Nguon GROUP BY ThuTuHV
        HAVING MIN(MaHV)<>MAX(MaHV) OR MIN(MaCN)<>MAX(MaCN))
        OR EXISTS(SELECT 1 FROM (SELECT DISTINCT ThuTuHV,MaHV FROM #T9Nguon) s
            GROUP BY MaHV HAVING COUNT_BIG(*)<>1)
        THROW 60009,N'Mỗi ordinal phải ứng với một hội viên/chi nhánh; một hội viên chỉ có một ordinal.',1;
    IF EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT l WITH(HOLDLOCK) JOIN #T9Nguon s ON s.MaDK=l.MaDK)
        THROW 60010,N'Đăng ký nguồn đã có lịch; không nạp lặp hoặc dùng nguồn đã phát sinh nghiệp vụ.',1;
    CREATE UNIQUE CLUSTERED INDEX CX_T9Nguon ON #T9Nguon(ThuTuHV,DenBuoi);
    CREATE UNIQUE INDEX IX_T9Nguon_MaDK ON #T9Nguon(MaDK);

    -- Giá gói lúc bán: đúng một dòng theo hóa đơn/gói, trước giảm voucher.
    -- Gom nguồn giá một lần, tránh quét lại hóa đơn cho từng đăng ký.
    SELECT h.MaHD,h.MaGoi,COUNT_BIG(*) AS SoDong,MIN(h.DonGia) AS DonGia,
        MIN(CASE WHEN h.MaSP IS NULL AND h.SoLuong>0 AND h.DonGia>=0 THEN 1 ELSE 0 END) AS HopLe
    INTO #T9Gia
    FROM dbo.CHI_TIET_HOA_DON h WITH(HOLDLOCK)
    JOIN (SELECT DISTINCT MaHD,MaGoi FROM #T9Nguon) s ON s.MaHD=h.MaHD AND s.MaGoi=h.MaGoi
    GROUP BY h.MaHD,h.MaGoi
    OPTION(HASH JOIN);
    CREATE UNIQUE CLUSTERED INDEX CX_T9Gia ON #T9Gia(MaHD,MaGoi);
    IF EXISTS(SELECT 1 FROM #T9Nguon s LEFT JOIN #T9Gia h ON h.MaHD=s.MaHD AND h.MaGoi=s.MaGoi
        WHERE h.SoDong IS NULL OR h.SoDong<>1 OR h.HopLe<>1)
        THROW 60011,N'Mỗi đăng ký cần đúng một dòng giá hóa đơn nguồn hợp lệ.',1;

    ;WITH D(n) AS (SELECT n FROM (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n))
    SELECT TOP(@SoN) CONVERT(BIGINT,ROW_NUMBER() OVER(ORDER BY(SELECT NULL))-1) AS n
    INTO #T9N FROM D a CROSS JOIN D b CROSS JOIN D c CROSS JOIN D d
        CROSS JOIN D e CROSS JOIN D f CROSS JOIN D g;
    CREATE UNIQUE CLUSTERED INDEX CX_T9N ON #T9N(n);
    CREATE TABLE #T9Raw(EventId BIGINT NOT NULL PRIMARY KEY,ThuTuHV INT NOT NULL,
        ThuTuBuoi BIGINT NOT NULL,NgayTap DATE NOT NULL,TrangThai NVARCHAR(20) NOT NULL);
    INSERT #T9Raw
    SELECT n,CONVERT(INT,n%@SoHV+1),n/@SoHV+1,
        DATEADD(DAY,CONVERT(INT,n/@MoiNgay),@TuNgay),N'HoanThanh'
    FROM #T9N WHERE n<@SoHT;
    INSERT #T9Raw
    SELECT @SoHT+n,CONVERT(INT,n%@SoHV+1),n/@SoHV+1,
        DATEADD(DAY,CONVERT(INT,n/@MoiNgay),@TuNgay),N'DaHuy'
    FROM #T9N WHERE n<@SoHT AND n%@MoiNgay<@HuyMoiNgay;
    INSERT #T9Raw
    SELECT @SoHT*2+n,CONVERT(INT,(@SoHT+n)%@SoHV+1),(@SoHT+n)/@SoHV+1,
        DATEADD(DAY,CONVERT(INT,n/@MoiNgay)+1,@NgayChot),N'DaDat'
    FROM #T9N WHERE n<@Cho;

    SELECT r.EventId,r.ThuTuHV,r.ThuTuBuoi,r.NgayTap,r.TrangThai,
        s.MaDK,s.MaHV,s.MaHLV,s.MaCN,s.MaCa,s.SoBuoiTong,
        CONVERT(INT,r.ThuTuBuoi-(s.DenBuoi-s.SoBuoiTong)) AS BuoiTrongDK,
        h.DonGia,
        DATEADD(HOUR,-7,DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),s.GioBatDau),
            CONVERT(DATETIME2(0),r.NgayTap))) AS BatDauUTC,
        DATEADD(HOUR,-7,DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),s.GioKetThuc),
            CONVERT(DATETIME2(0),r.NgayTap))) AS KetThucUTC,
        s.NgayBatDau,s.NgayDangKy,CONVERT(INT,NULL) AS MaLichHen,CONVERT(INT,NULL) AS MaBuoiTap
    INTO #T9Plan
    FROM #T9Raw r JOIN #T9Nguon s ON s.ThuTuHV=r.ThuTuHV
        AND r.ThuTuBuoi BETWEEN s.DenBuoi-s.SoBuoiTong+1 AND s.DenBuoi
    JOIN #T9Gia h ON h.MaHD=s.MaHD AND h.MaGoi=s.MaGoi;
    IF (SELECT COUNT_BIG(*) FROM #T9Plan)<>@SoLich
        THROW 60012,N'Ánh xạ đăng ký thiếu quyền lợi cho số buổi hoàn thành và lịch chờ đã cấu hình.',1;
    IF EXISTS(SELECT 1 FROM #T9Plan WHERE NgayBatDau>NgayTap
        OR NgayDangKy>CASE WHEN TrangThai=N'DaHuy' THEN DATEADD(HOUR,-3,BatDauUTC) ELSE BatDauUTC END)
        THROW 60013,N'Đăng ký phải bắt đầu trước ngày tập và được mua trước giờ tập/hủy.',1;
    CREATE UNIQUE CLUSTERED INDEX CX_T9Plan ON #T9Plan(EventId);
    CREATE INDEX IX_T9Plan_DK ON #T9Plan(MaDK,TrangThai);

    SELECT DISTINCT MaHLV,MaCN,NgayTap INTO #T9NgayPT FROM #T9Plan;
    SELECT DISTINCT MaCN,NgayTap INTO #T9NgayCN FROM #T9Plan;
    IF EXISTS(SELECT 1 FROM #T9NgayPT p
        LEFT JOIN dbo.NHAN_SU ns WITH(HOLDLOCK) ON ns.MaNV=p.MaHLV
        LEFT JOIN dbo.CHUC_VU cv WITH(HOLDLOCK) ON cv.MaChucVu=ns.MaChucVu
        WHERE cv.TenCV IS NULL OR cv.TenCV<>N'PT' OR ns.NgayVaoLam>p.NgayTap)
        THROW 60022,N'Nhân sự HLV phải có chức vụ PT và đã vào làm tại ngày tập.',1;
    IF EXISTS(SELECT 1 FROM dbo.CHI_SO_THE_HINH i WITH(HOLDLOCK)
        JOIN (SELECT DISTINCT MaHV FROM #T9Nguon) s ON s.MaHV=i.MaHV
        WHERE i.NgayDo>=@TuNgay AND i.NgayDo<DATEADD(DAY,((@SoNgay-1)/7+1)*7,@TuNgay))
        THROW 60023,N'Hội viên nguồn đã có InBody trong kỳ sinh; tách nguồn hoặc đối soát trước khi ghép.',1;
    IF EXISTS(SELECT 1 FROM #T9NgayPT p LEFT JOIN dbo.LICH_SU_DIEU_CHUYEN d WITH(HOLDLOCK)
        ON d.MaNV=p.MaHLV AND d.NgayBatDau<=p.NgayTap
            AND (d.NgayKetThuc IS NULL OR d.NgayKetThuc>=p.NgayTap)
        GROUP BY p.MaHLV,p.MaCN,p.NgayTap
        HAVING COUNT_BIG(d.MaDieuChuyen)<>1 OR MAX(CASE WHEN d.MaCN=p.MaCN THEN 1 ELSE 0 END)<>1)
        THROW 60014,N'PT phải có đúng một kỳ công tác đúng chi nhánh tại mọi ngày sinh lịch.',1;
    IF EXISTS(SELECT 1 FROM #T9NgayCN p LEFT JOIN dbo.CHINH_SACH_HOA_HONG c WITH(HOLDLOCK)
        ON c.MaCN=p.MaCN AND c.LoaiGoi=N'GoiPT' AND c.NgayHieuLuc<=p.NgayTap
            AND (c.NgayHetHieuLuc IS NULL OR c.NgayHetHieuLuc>=p.NgayTap)
        GROUP BY p.MaCN,p.NgayTap
        HAVING COUNT_BIG(c.MaChinhSach)<>1 OR MAX(CASE WHEN c.TyLeHoaHong=10
            AND c.DonGia IS NULL AND c.TrangThai=N'HieuLuc' THEN 1 ELSE 0 END)<>1)
        THROW 60015,N'Cần đúng một chính sách PT 10%, HieuLuc, không đơn giá cố định tại mọi ngày sinh lịch.',1;
    IF EXISTS(SELECT 1 FROM #T9Plan p JOIN dbo.CHI_NHANH c WITH(HOLDLOCK) ON c.MaCN=p.MaCN
        JOIN dbo.CA_DAY a ON a.MaCa=p.MaCa WHERE c.TrangThai<>N'HoatDong'
            OR a.GioBatDau<c.GioMoCua OR a.GioKetThuc>c.GioDongCua)
        THROW 60016,N'Chi nhánh phải hoạt động và mở cửa trong ca tập.',1;

    -- Không ghi số ID cố định: ánh xạ lại qua khóa của chính lượt sinh.
    CREATE TABLE #T9Lich(MaLichHen INT NOT NULL PRIMARY KEY,MaDK INT NOT NULL,
        MaHV INT NOT NULL,NgayTap DATE NOT NULL,TrangThai NVARCHAR(20) NOT NULL);
    INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai,ThoiDiemHuy)
    OUTPUT inserted.MaLichHen,inserted.MaDK,inserted.MaHV,inserted.NgayTap,inserted.TrangThai INTO #T9Lich
    SELECT TOP(@SoLich) MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai,
        CASE WHEN TrangThai=N'DaHuy' THEN DATEADD(HOUR,-3,BatDauUTC) END
    FROM #T9Plan ORDER BY EventId;
    UPDATE p SET MaLichHen=l.MaLichHen FROM #T9Plan p JOIN #T9Lich l
        ON l.MaDK=p.MaDK AND l.MaHV=p.MaHV AND l.NgayTap=p.NgayTap AND l.TrangThai=p.TrangThai;
    IF EXISTS(SELECT 1 FROM #T9Plan WHERE MaLichHen IS NULL)
        THROW 60017,N'Không ánh xạ đủ mã lịch sau INSERT.',1;
    CREATE TABLE #T9Buoi(MaBuoiTap INT NOT NULL PRIMARY KEY,MaLichHen INT NOT NULL UNIQUE);
    INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen,ThoiDiemHoanThanh,NoiDungTap,GhiChuTienDo)
    OUTPUT inserted.MaBuoiTap,inserted.MaLichHen INTO #T9Buoi
    SELECT MaLichHen,KetThucUTC,N'Buổi PT tổng hợp Task 9',N'Dữ liệu sinh để chuẩn bị KB2/KB6'
    FROM #T9Plan WHERE TrangThai=N'HoanThanh';
    UPDATE p SET MaBuoiTap=b.MaBuoiTap FROM #T9Plan p JOIN #T9Buoi b ON b.MaLichHen=p.MaLichHen;

    -- Làm tròn lũy kế bằng thương/phần dư giống sp_HoanThanhBuoiPT.
    INSERT dbo.HOA_HONG_BUOI_TAP(MaBuoiTap,MaHLV,MaCN,SoTienHoaHong,ThoiGianGhiNhan)
    SELECT p.MaBuoiTap,p.MaHLV,p.MaCN,
        CONVERT(DECIMAL(18,0),
            (q.Sau-v.DuSau)/q.Mau+CASE WHEN v.DuSau*2>=q.Mau THEN 1 ELSE 0 END
            -(q.Truoc-v.DuTruoc)/q.Mau-CASE WHEN v.DuTruoc*2>=q.Mau THEN 1 ELSE 0 END),
        p.KetThucUTC
    FROM #T9Plan p
    CROSS APPLY(SELECT CONVERT(DECIMAL(38,0),p.DonGia)*p.BuoiTrongDK AS Sau,
        CONVERT(DECIMAL(38,0),p.DonGia)*(p.BuoiTrongDK-1) AS Truoc,
        CONVERT(DECIMAL(38,0),p.SoBuoiTong)*10 AS Mau) q
    CROSS APPLY(SELECT q.Sau%q.Mau AS DuSau,q.Truoc%q.Mau AS DuTruoc) v
    WHERE p.TrangThai=N'HoanThanh';

    ;WITH Dem AS(SELECT MaDK,COUNT_BIG(*) AS SoHT FROM #T9Plan
        WHERE TrangThai=N'HoanThanh' GROUP BY MaDK)
    UPDATE d SET SoBuoiConLai=d.SoBuoiTong-CONVERT(INT,c.SoHT),
        TrangThai=CASE WHEN d.SoBuoiTong=c.SoHT THEN N'HetHan' ELSE N'DangHoatDong' END
    FROM dbo.DANG_KY_GOI d JOIN Dem c ON c.MaDK=d.MaDK;

    -- Kỳ đo là [TuNgay+7*k, TuNgay+7*k+6]; chọn buổi đầu tiên của HV trong kỳ.
    ;WITH Ky AS(SELECT p.*,ROW_NUMBER() OVER(PARTITION BY p.MaHV,
        DATEDIFF(DAY,@TuNgay,p.NgayTap)/7 ORDER BY p.NgayTap,p.EventId) AS rn
        FROM #T9Plan p WHERE p.TrangThai=N'HoanThanh')
    SELECT MaHV,MaHLV,MaBuoiTap,NgayTap AS NgayDo,
        CONVERT(DECIMAL(5,2),155+ThuTuHV%36) AS ChieuCao,
        CONVERT(DECIMAL(5,2),55+ThuTuHV%36+(DATEDIFF(DAY,@TuNgay,NgayTap)/7)%5*0.10) AS CanNang,
        CONVERT(DECIMAL(5,2),12+ThuTuHV%19) AS TyLeMo_PBF,
        CONVERT(DECIMAL(5,2),24+ThuTuHV%17) AS KhoiLuongCo_SMM
    INTO #T9Do FROM Ky WHERE rn=1;
    INSERT dbo.CHI_SO_THE_HINH(MaHV,MaHLV,MaBuoiTap,NgayDo,ChieuCao,CanNang,
        TyLeMo_PBF,KhoiLuongCo_SMM,BMI,GhiChu)
    SELECT p.MaHV,p.MaHLV,p.MaBuoiTap,p.NgayDo,p.ChieuCao,p.CanNang,p.TyLeMo_PBF,p.KhoiLuongCo_SMM,
        CONVERT(DECIMAL(5,2),((q.TuSo-r.Du)/q.Mau+CASE WHEN r.Du*2>=q.Mau THEN 1 ELSE 0 END)/100.0),
        N'Task 9: lần đo đầu trong kỳ 7 ngày; chỉ số mô phỏng'
    FROM #T9Do p
    CROSS APPLY(SELECT CONVERT(DECIMAL(38,0),p.CanNang*100)*100000000 AS TuSo,
        CONVERT(DECIMAL(38,0),p.ChieuCao*100)*CONVERT(DECIMAL(38,0),p.ChieuCao*100) AS Mau) q
    CROSS APPLY(SELECT q.TuSo%q.Mau AS Du) r;

    -- Các tổng kiểm tra nằm trong transaction; lỗi bất kỳ hủy toàn bộ lượt sinh.
    IF (SELECT COUNT_BIG(*) FROM #T9Lich)<>@SoLich
        OR (SELECT COUNT_BIG(*) FROM #T9Buoi)<>@SoHT
        OR (SELECT COUNT_BIG(*) FROM dbo.HOA_HONG_BUOI_TAP h JOIN #T9Buoi b ON b.MaBuoiTap=h.MaBuoiTap)<>@SoHT
        OR (SELECT COUNT_BIG(*) FROM dbo.CHI_SO_THE_HINH i JOIN #T9Buoi b ON b.MaBuoiTap=i.MaBuoiTap)
            <>(SELECT COUNT_BIG(*) FROM #T9Do)
        THROW 60018,N'Số dòng lịch, buổi, hoa hồng hoặc InBody không đúng kế hoạch.',1;
    IF EXISTS(SELECT 1 FROM #T9Nguon s JOIN dbo.DANG_KY_GOI d ON d.MaDK=s.MaDK
        OUTER APPLY(SELECT COUNT_BIG(*) AS HT FROM #T9Plan p WHERE p.MaDK=s.MaDK AND p.TrangThai=N'HoanThanh') c
        OUTER APPLY(SELECT COUNT_BIG(*) AS Cho FROM #T9Plan p WHERE p.MaDK=s.MaDK AND p.TrangThai=N'DaDat') a
        WHERE d.SoBuoiConLai<>d.SoBuoiTong-c.HT OR a.Cho>d.SoBuoiConLai
            OR d.TrangThai<>CASE WHEN d.SoBuoiConLai=0 THEN N'HetHan' ELSE N'DangHoatDong' END)
        THROW 60019,N'Số buổi còn lại, lịch giữ chỗ hoặc trạng thái đăng ký bị lệch.',1;
    IF EXISTS(SELECT 1 FROM dbo.CHI_SO_THE_HINH i JOIN #T9Buoi b ON b.MaBuoiTap=i.MaBuoiTap
        JOIN dbo.LICH_HEN_PT l ON l.MaLichHen=b.MaLichHen
        WHERE i.MaHV<>l.MaHV OR i.MaHLV<>l.MaHLV OR l.TrangThai<>N'HoanThanh' OR i.NgayDo<>l.NgayTap)
        OR EXISTS(SELECT 1 FROM dbo.CHI_SO_THE_HINH i JOIN #T9Buoi b ON b.MaBuoiTap=i.MaBuoiTap
            GROUP BY i.MaHV,DATEDIFF(DAY,@TuNgay,i.NgayDo)/7 HAVING COUNT_BIG(*)<>1)
        THROW 60020,N'InBody sai chủ/buổi/ngày hoặc có hơn một lần đo trong kỳ.',1;

    INSERT #Task9PTThongKe(TenBang,SoDong) VALUES
        (N'LICH_HEN_PT',@SoLich),(N'CHI_TIET_BUOI_TAP',@SoHT),
        (N'HOA_HONG_BUOI_TAP',@SoHT),(N'CHI_SO_THE_HINH',(SELECT COUNT_BIG(*) FROM #T9Do));
    INSERT #Task9PTPhanBo(Nam,Thang,MaCN,TrangThai,SoDong)
    SELECT YEAR(NgayTap),MONTH(NgayTap),MaCN,TrangThai,COUNT_BIG(*)
    FROM #T9Plan GROUP BY YEAR(NgayTap),MONTH(NgayTap),MaCN,TrangThai;
    ;WITH Mau AS(SELECT p.*,ROW_NUMBER() OVER(PARTITION BY TrangThai ORDER BY EventId) AS rn
        FROM #T9Plan p)
    INSERT #Task9PTMaMau(Loai,MaHV,MaHLV,MaDK,MaLichHen,MaBuoiTap,MaInBody,NgayTap,MaCa)
    SELECT N'KB6_'+p.TrangThai,p.MaHV,p.MaHLV,p.MaDK,p.MaLichHen,p.MaBuoiTap,i.MaInBody,p.NgayTap,p.MaCa
    FROM Mau p LEFT JOIN dbo.CHI_SO_THE_HINH i ON i.MaBuoiTap=p.MaBuoiTap WHERE p.rn<=3;
    -- Mẫu tham số đặt lịch ở ngày sau toàn bộ nhóm chờ; chưa tạo lịch mới.
    DECLARE @NgayCaTrong DATE=DATEADD(DAY,CONVERT(INT,CONVERT(BIGINT,@Cho)/@MoiNgay)+2,@NgayChot);
    INSERT #Task9PTMaMau(Loai,MaHV,MaHLV,MaDK,MaLichHen,MaBuoiTap,MaInBody,NgayTap,MaCa)
    SELECT TOP(1) N'KB2_CaTrong',p.MaHV,p.MaHLV,p.MaDK,NULL,NULL,NULL,@NgayCaTrong,p.MaCa
    FROM #T9Plan p JOIN dbo.DANG_KY_GOI d ON d.MaDK=p.MaDK
    OUTER APPLY(SELECT COUNT_BIG(*) AS Cho FROM #T9Plan a WHERE a.MaDK=p.MaDK AND a.TrangThai=N'DaDat') a
    WHERE d.SoBuoiConLai>a.Cho AND d.NgayBatDau<=@NgayCaTrong
        AND NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT l WITH(HOLDLOCK)
            WHERE l.NgayTap=@NgayCaTrong AND l.MaCa=p.MaCa AND l.TrangThai<>N'DaHuy'
                AND (l.MaHLV=p.MaHLV OR l.MaHV=p.MaHV))
        AND (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH(HOLDLOCK)
            WHERE dc.MaNV=p.MaHLV AND dc.NgayBatDau<=@NgayCaTrong
                AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@NgayCaTrong))=1
        AND EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH(HOLDLOCK)
            WHERE dc.MaNV=p.MaHLV AND dc.MaCN=p.MaCN AND dc.NgayBatDau<=@NgayCaTrong
                AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@NgayCaTrong))
    ORDER BY p.EventId DESC;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
