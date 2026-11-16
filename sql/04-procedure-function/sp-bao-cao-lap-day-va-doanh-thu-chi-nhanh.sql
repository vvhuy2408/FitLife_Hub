USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    File: sql/04-procedure-function/sp-bao-cao-lap-day-va-doanh-thu-chi-nhanh.sql
    Kịch bản: KB5 (Bài toán 3 - Giám sát tỷ lệ lấp đầy phòng tập và Doanh thu chi nhánh)

    MỤC TIÊU NGHIỆP VỤ & RÀNG BUỘC THỰC THI:
      - BR5-01: Tỷ lệ lấp đầy (Occupancy Rate) theo từng khung giờ (0 - 23h) = SoLuotCheckIn * 100 / SucChua.
      - BR5-02: Tổng hợp doanh thu chi nhánh theo các kỳ linh hoạt: 'NGAY', 'THANG', 'QUY', 'NAM'.
      - Đọc từ bảng tổng hợp TONG_HOP_CHECKIN_GIO và TONG_HOP_DOANH_THU_NGAY giúp tốc độ phản hồi < 50ms,
        hoàn toàn loại bỏ nguy cơ tranh chấp khóa với cổng check-in trong giờ cao điểm.
      - XỬ LÝ NGOẠI LỆ:
          + E5-01: Chi nhánh chưa cấu hình hoặc cấu hình sức chứa không hợp lệ (SucChua IS NULL OR SucChua <= 0).
          + E5-02: Không tìm thấy bất kỳ dữ liệu hóa đơn hoặc check-in nào trong khoảng thời gian chọn.
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    @MaCN       INT,                        -- Mã chi nhánh cần xem báo cáo
    @TuNgay     DATE,                       -- Từ ngày (theo giờ Việt Nam UTC+7)
    @DenNgay    DATE,                       -- Đến ngày (theo giờ Việt Nam UTC+7)
    @LoaiKy     VARCHAR(10) = 'THANG'       -- Loại kỳ báo cáo: 'NGAY', 'THANG', 'QUY', 'NAM'
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    -- =============================================================================================
    -- BƯỚC 1: KIỂM TRA TÍNH HỢP LỆ THAM SỐ
    -- =============================================================================================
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

    -- =============================================================================================
    -- BƯỚC 2: KIỂM TRA SỰ TỒN TẠI VÀ SỨC CHỨA CỦA CHI NHÁNH (BR5-01, RC5-01, Mã lỗi E5-01)
    -- =============================================================================================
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

    -- =============================================================================================
    -- BƯỚC 3: KIỂM TRA NGOẠI LỆ DỮ LIỆU TRỐNG (Mã lỗi E5-02)
    -- Nếu cả 2 bảng tổng hợp đều không có dữ liệu nào trong khoảng thời gian được chọn:
    -- Trả về bảng thông báo cảnh báo E5-02 theo đúng đặc tả nghiệp vụ.
    -- =============================================================================================
    DECLARE @CoDuLieuCheckIn BIT = 0;
    DECLARE @CoDuLieuDoanhThu BIT = 0;

    IF EXISTS (
        SELECT 1 
        FROM dbo.TONG_HOP_CHECKIN_GIO WITH (NOLOCK)
        WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay
    )
        SET @CoDuLieuCheckIn = 1;

    IF EXISTS (
        SELECT 1 
        FROM dbo.TONG_HOP_DOANH_THU_NGAY WITH (NOLOCK)
        WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay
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

    -- Số ngày thực tế trong khoảng thời gian để tính trung bình ngày
    DECLARE @SoNgayTrongKy INT = DATEDIFF(DAY, @TuNgay, @DenNgay) + 1;
    IF @SoNgayTrongKy <= 0 SET @SoNgayTrongKy = 1;

    -- =============================================================================================
    -- KẾT QUẢ 1: TỶ LỆ LẤP ĐẦY THEO KHUNG GIỜ (0H - 23H) (BR5-01)
    -- Sử dụng CTE số sinh đủ 24 khung giờ, LEFT JOIN bảng tổng hợp TONG_HOP_CHECKIN_GIO
    -- =============================================================================================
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
        -- Tỷ lệ lấp đầy trung bình theo sức chứa
        CAST(
            ROUND(
                (ISNULL(th.TongLuotCheckIn, 0) * 1.0 / @SoNgayTrongKy) * 100.0 / @SucChua, 
                2
            ) AS DECIMAL(5,2)
        ) AS TyLeLapDayTrungBinhPhanTram,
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

    -- =============================================================================================
    -- KẾT QUẢ 2: TỔNG HỢP DOANH THU CHI NHÁNH THEO KỲ BÁO CÁO (BR5-02)
    -- Gom nhóm doanh thu và số hóa đơn theo @LoaiKy: 'NGAY', 'THANG', 'QUY', 'NAM'
    -- =============================================================================================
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
END;
GO
