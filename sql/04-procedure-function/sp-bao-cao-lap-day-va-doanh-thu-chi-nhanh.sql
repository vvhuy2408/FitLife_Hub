USE FitLifeHubDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    @MaCN           INT,                        -- Mã chi nhánh cần xem báo cáo
    @TuNgay         DATE,                       -- Từ ngày (theo giờ Việt Nam UTC+7)
    @DenNgay        DATE,                       -- Đến ngày (theo giờ Việt Nam UTC+7)
    @LoaiKy         VARCHAR(10) = 'THANG',      -- Loại kỳ báo cáo: 'NGAY', 'THANG', 'QUY', 'NAM'
    @MocThoiGian    DATETIME2(0) = NULL         -- Mốc thời gian khảo sát tức thời (tùy chọn, theo giờ VN UTC+7)
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    -- BƯỚC 1: KIỂM TRA TÍNH HỢP LỆ THAM SỐ
    IF @MaCN IS NULL OR @TuNgay IS NULL OR @DenNgay IS NULL
    BEGIN
        THROW 55000, N'Báo cáo yêu cầu cung cấp đầy đủ: Mã chi nhánh (@MaCN), Từ ngày (@TuNgay), Đến ngày (@DenNgay).', 1;
    END;

    IF @TuNgay > @DenNgay
    BEGIN
        THROW 55003, N'Khoảng thời gian không hợp lệ: Từ ngày (@TuNgay) không được lớn hơn Đến ngày (@DenNgay).', 1;
    END;

    SET @LoaiKy = UPPER(ISNULL(@LoaiKy, 'THANG'));
    IF @LoaiKy NOT IN ('NGAY', 'THANG', 'QUY', 'NAM')
    BEGIN
        THROW 55005, N'Loại kỳ báo cáo (@LoaiKy) không hợp lệ. Chỉ chấp nhận: ''NGAY'', ''THANG'', ''QUY'', ''NAM''.', 1;
    END;

    -- BƯỚC 2: KIỂM TRA SỰ TỒN TẠI VÀ SỨC CHỨA CỦA CHI NHÁNH (BR5-01, RC5-01, Mã lỗi E5-01)
    DECLARE @TenCN NVARCHAR(100);
    DECLARE @DiaChiCN NVARCHAR(255);
    DECLARE @SucChua INT;

    SELECT
        @TenCN = TenCN,
        @DiaChiCN = DiaChi,
        @SucChua = SucChua
    FROM dbo.CHI_NHANH WITH (NOLOCK)
    WHERE MaCN = @MaCN;

    IF @TenCN IS NULL
    BEGIN
        THROW 55004, N'Chi nhánh được yêu cầu (@MaCN) không tồn tại trong hệ thống FitLife Hub.', 1;
    END;

    IF @SucChua IS NULL OR @SucChua <= 0
    BEGIN
        THROW 55001, N'[E5-01] Chưa cấu hình sức chứa tối đa cho chi nhánh. Không thể tính tỷ lệ lấp đầy.', 1;
    END;

    -- BƯỚC 3: KIỂM TRA NGOẠI LỆ DỮ LIỆU TRỐNG (Mã lỗi E5-02)
    DECLARE @CoDuLieuCheckIn BIT = 0;
    DECLARE @CoDuLieuDoanhThu BIT = 0;

    IF EXISTS (
        SELECT 1
        FROM dbo.TONG_HOP_CHECKIN_GIO WITH (NOLOCK)
        WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay
    ) OR EXISTS (
        SELECT 1
        FROM dbo.LICH_SU_CHECKIN WITH (NOLOCK)
        WHERE MaCN = @MaCN
          AND GioVao >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay))
          AND GioVao <= DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))))
    )
        SET @CoDuLieuCheckIn = 1;

    IF EXISTS (
        SELECT 1
        FROM dbo.TONG_HOP_DOANH_THU_NGAY WITH (NOLOCK)
        WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay
    ) OR EXISTS (
        SELECT 1
        FROM dbo.HOA_DON WITH (NOLOCK)
        WHERE (MaCN = @MaCN OR KenhBan = N'Online')
          AND NgayLap >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay))
          AND NgayLap <= DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))))
    )
        SET @CoDuLieuDoanhThu = 1;

    IF @CoDuLieuCheckIn = 0 AND @CoDuLieuDoanhThu = 0
    BEGIN
        -- Kết quả 1 rỗng kèm thông báo E5-02
        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            @TuNgay AS TuNgay,
            @DenNgay AS DenNgay,
            N'[E5-02] Không có dữ liệu trong khoảng thời gian được chọn.' AS ThongBao;

        -- Kết quả 2 rỗng kèm thông báo E5-02
        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            @TuNgay AS TuNgay,
            @DenNgay AS DenNgay,
            N'[E5-02] Không có dữ liệu trong khoảng thời gian được chọn.' AS ThongBao;
        RETURN;
    END;

    -- KẾT QUẢ TÙY CHỌN: LẤP ĐẦY ƯỚC TÍNH TẠI MỐC THỜI GIAN T (NẾU CUNG CẤP @MocThoiGian)
    -- Lọc log check-in theo chi nhánh trong cửa sổ 90 phút [T - 90 phút, T]
    IF @MocThoiGian IS NOT NULL
    BEGIN
        DECLARE @MocThoiGianUTC DATETIME2(0) = DATEADD(HOUR, -7, @MocThoiGian);
        DECLARE @CuaSoBatDauUTC DATETIME2(0) = DATEADD(MINUTE, -90, @MocThoiGianUTC);

        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            @SucChua AS SucChuaToiDa,
            @MocThoiGian AS MocKhaoSatVN,
            DATEADD(MINUTE, -90, @MocThoiGian) AS CuaSoBatDauVN,
            COUNT(ci.MaCheckIn) AS SoKhachDangTapUocTinh,
            CAST(
                ROUND(COUNT(ci.MaCheckIn) * 100.0 / @SucChua, 2)
                AS DECIMAL(5,2)
            ) AS TyLeLapDayUocTinhPhanTram,
            CASE
                WHEN COUNT(ci.MaCheckIn) * 100.0 / @SucChua >= 90.0 THEN N'Báo động quá tải (>= 90%)'
                WHEN COUNT(ci.MaCheckIn) * 100.0 / @SucChua >= 70.0 THEN N'Đông đúc (70 - 89%)'
                WHEN COUNT(ci.MaCheckIn) * 100.0 / @SucChua >= 30.0 THEN N'Bình thường (30 - 69%)'
                ELSE N'Thấp (< 30%)'
            END AS TrangThaiCongSuat,
            N'Cửa sổ 90 phút (thời gian lưu lại trung bình 1,5 giờ theo BR-REP01)' AS PhuongPhapUocLuong
        FROM dbo.LICH_SU_CHECKIN ci WITH (NOLOCK)
        WHERE ci.MaCN = @MaCN
          AND ci.GioVao >= @CuaSoBatDauUTC
          AND ci.GioVao <= @MocThoiGianUTC;
    END;

    -- Số ngày thực tế trong khoảng thời gian để tính trung bình ngày
    DECLARE @SoNgayTrongKy INT = DATEDIFF(DAY, @TuNgay, @DenNgay) + 1;
    IF @SoNgayTrongKy <= 0 SET @SoNgayTrongKy = 1;

    -- KẾT QUẢ 1: TỶ LỆ LẤP ĐẦY THEO KHUNG GIỜ (0H - 23H) TRONG KỲ (BR5-01, BR-REP01)
    -- Sử dụng CTE số sinh đủ 24 khung giờ, LEFT JOIN bảng tổng hợp TONG_HOP_CHECKIN_GIO
    -- Ước tính số người có mặt đồng thời theo thời gian ở lại 1,5 giờ (90 phút).
    ;WITH GioTrongNgay AS (
        SELECT 0 AS KhungGio
        UNION ALL
        SELECT KhungGio + 1 FROM GioTrongNgay WHERE KhungGio < 23
    ),
    TongHopGio AS (
        SELECT
            KhungGio,
            SUM(SoLuotCheckIn) AS TongLuotCheckIn,
            MAX(SoLuotCheckIn) AS LuotCheckInCaoNhat
        FROM dbo.TONG_HOP_CHECKIN_GIO WITH (NOLOCK)
        WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay
        GROUP BY KhungGio
    )
    SELECT
        @MaCN AS MaCN,
        @TenCN AS TenCN,
        g.KhungGio,
        RIGHT('0' + CAST(g.KhungGio AS VARCHAR(2)), 2) + ':00 - ' + RIGHT('0' + CAST(g.KhungGio AS VARCHAR(2)), 2) + ':59' AS KhungGioHienThi,
        ISNULL(th.TongLuotCheckIn, 0) AS TongLuotCheckIn,
        CAST(ROUND(ISNULL(th.TongLuotCheckIn, 0) * 1.0 / @SoNgayTrongKy, 1) AS DECIMAL(7,1)) AS TrungBinhLuotMoiNgay,
        @SucChua AS SucChuaToiDa,
        -- Số khách có mặt đồng thời ước tính trung bình theo cửa sổ 1,5 giờ (BR-REP01)
        CAST(
            ROUND((ISNULL(th.TongLuotCheckIn, 0) * 1.0 / @SoNgayTrongKy) * 1.5, 0)
            AS INT
        ) AS SoKhachCoMatDongThoiUocTinh,
        -- Tỷ lệ lấp đầy ước tính theo sức chứa dựa trên cửa sổ 1,5 giờ
        CAST(
            ROUND(
                ((ISNULL(th.TongLuotCheckIn, 0) * 1.0 / @SoNgayTrongKy) * 1.5) * 100.0 / @SucChua,
                2
            ) AS DECIMAL(5,2)
        ) AS TyLeLapDayUocTinhPhanTram,
        -- Tỷ lệ lấp đầy tại đỉnh điểm cao nhất ghi nhận trong kỳ
        CAST(
            ROUND(
                ISNULL(th.LuotCheckInCaoNhat, 0) * 100.0 / @SucChua,
                2
            ) AS DECIMAL(5,2)
        ) AS TyLeLapDayDinhDiemPhanTram
    FROM GioTrongNgay g
    LEFT JOIN TongHopGio th ON g.KhungGio = th.KhungGio
    ORDER BY g.KhungGio ASC;

    -- KẾT QUẢ 2: TỔNG HỢP DOANH THU CHI NHÁNH THEO KỲ BÁO CÁO (BR5-02)
    -- Gom nhóm doanh thu và số hóa đơn theo @LoaiKy: 'NGAY', 'THANG', 'QUY', 'NAM'
    -- Đọc từ TONG_HOP_DOANH_THU_NGAY (nếu có) hoặc tính từ HOA_DON chuẩn hóa theo BR-REP06.
    IF EXISTS (SELECT 1 FROM dbo.TONG_HOP_DOANH_THU_NGAY WITH (NOLOCK) WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay)
    BEGIN
        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            CASE @LoaiKy
                WHEN 'NGAY'  THEN CONVERT(VARCHAR(10), dt.Ngay, 120)
                WHEN 'THANG' THEN FORMAT(dt.Ngay, 'yyyy-MM')
                WHEN 'QUY'   THEN CAST(YEAR(dt.Ngay) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, dt.Ngay) AS VARCHAR(1))
                WHEN 'NAM'   THEN CAST(YEAR(dt.Ngay) AS VARCHAR(4))
            END AS KyBaoCao,
            SUM(dt.SoHoaDon) AS TongSoHoaDon,
            SUM(dt.TongDoanhThu) AS TongDoanhThu,
            CAST(
                ROUND(
                    CASE WHEN SUM(dt.SoHoaDon) > 0 THEN SUM(dt.TongDoanhThu) * 1.0 / SUM(dt.SoHoaDon) ELSE 0 END,
                    0
                ) AS DECIMAL(18,0)
            ) AS DoanhThuTrungBinhMoiHoaDon
        FROM dbo.TONG_HOP_DOANH_THU_NGAY dt WITH (NOLOCK)
        WHERE dt.MaCN = @MaCN AND dt.Ngay >= @TuNgay AND dt.Ngay <= @DenNgay
        GROUP BY
            CASE @LoaiKy
                WHEN 'NGAY'  THEN CONVERT(VARCHAR(10), dt.Ngay, 120)
                WHEN 'THANG' THEN FORMAT(dt.Ngay, 'yyyy-MM')
                WHEN 'QUY'   THEN CAST(YEAR(dt.Ngay) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, dt.Ngay) AS VARCHAR(1))
                WHEN 'NAM'   THEN CAST(YEAR(dt.Ngay) AS VARCHAR(4))
            END
        ORDER BY KyBaoCao ASC;
    END
    ELSE
    BEGIN
        -- Đọc trực tiếp từ HOA_DON nếu bảng tổng hợp chưa chạy batch
        DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
        DECLARE @KetThucUTC DATETIME2(0) = DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))));

        ;WITH HoaDonChiNhanh AS (
            SELECT
                hd.MaHD,
                hd.ThanhTien,
                CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap)) AS NgayLapVN
            FROM dbo.HOA_DON hd WITH (NOLOCK)
            LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
            WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
              AND (
                  (hd.KenhBan = N'TaiQuay' AND hd.MaCN = @MaCN)
                  OR (hd.KenhBan = N'Online' AND hv.MaCN = @MaCN)
              )
        )
        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            CASE @LoaiKy
                WHEN 'NGAY'  THEN CONVERT(VARCHAR(10), hd.NgayLapVN, 120)
                WHEN 'THANG' THEN FORMAT(hd.NgayLapVN, 'yyyy-MM')
                WHEN 'QUY'   THEN CAST(YEAR(hd.NgayLapVN) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, hd.NgayLapVN) AS VARCHAR(1))
                WHEN 'NAM'   THEN CAST(YEAR(hd.NgayLapVN) AS VARCHAR(4))
            END AS KyBaoCao,
            COUNT(hd.MaHD) AS TongSoHoaDon,
            ISNULL(SUM(hd.ThanhTien), 0) AS TongDoanhThu,
            CAST(
                ROUND(
                    CASE WHEN COUNT(hd.MaHD) > 0 THEN ISNULL(SUM(hd.ThanhTien), 0) * 1.0 / COUNT(hd.MaHD) ELSE 0 END,
                    0
                ) AS DECIMAL(18,0)
            ) AS DoanhThuTrungBinhMoiHoaDon
        FROM HoaDonChiNhanh hd
        GROUP BY
            CASE @LoaiKy
                WHEN 'NGAY'  THEN CONVERT(VARCHAR(10), hd.NgayLapVN, 120)
                WHEN 'THANG' THEN FORMAT(hd.NgayLapVN, 'yyyy-MM')
                WHEN 'QUY'   THEN CAST(YEAR(hd.NgayLapVN) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, hd.NgayLapVN) AS VARCHAR(1))
                WHEN 'NAM'   THEN CAST(YEAR(hd.NgayLapVN) AS VARCHAR(4))
            END
        ORDER BY KyBaoCao ASC;
    END;
END;
GO
END;
GO
