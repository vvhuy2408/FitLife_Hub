USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_CapNhatBangTongHopKB5
    File: sql/04-procedure-function/sp-cap-nhat-bang-tong-hop-kb5.sql
    Kịch bản: KB5 (Bài toán 3 - Giám sát tỷ lệ lấp đầy phòng tập và Doanh thu chi nhánh)

    MỤC TIÊU KỸ THUẬT & GIẢI THÍCH GIẢI PHÁP:
      - Bối cảnh: Bảng log check-in (LICH_SU_CHECKIN) phát sinh hơn 540.000 dòng/tháng và bảng HOA_DON
        phát sinh ~33.000 dòng/tháng. Nếu truy vấn phân tích trực tiếp trên bảng gốc trong giờ cao điểm
        (17h-20h), việc quét bảng lớn sẽ gây khóa bảng, nghẽn cổng check-in và làm chậm POS bán hàng.
      - Giải pháp: Xây dựng bảng tổng hợp chuyên biệt (Aggregation Tables):
          + TONG_HOP_DOANH_THU_NGAY: Doanh thu theo từng chi nhánh và từng ngày.
          + TONG_HOP_CHECKIN_GIO: Lượt check-in theo từng chi nhánh, từng ngày và từng khung giờ (0-23h).
      - Thủ tục batch job này chạy định kỳ (hoặc kích hoạt theo lịch 01:00 UTC+7 mỗi đêm) sử dụng lệnh
        MERGE để đồng bộ nhanh chóng, lũy kế chính xác dữ liệu từ bảng gốc sang bảng tổng hợp.
      - BR-REP06: Hóa đơn Online được tính về cơ sở đăng ký của hội viên (HOI_VIEN.MaCN).
      - Tối ưu hóa SARGable: Quy đổi mốc ngày Việt Nam (UTC+7) sang chuẩn UTC để sử dụng index/partition.
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_CapNhatBangTongHopKB5
    @TuNgay     DATE,           -- Ngày bắt đầu đồng bộ (tính theo giờ Việt Nam UTC+7)
    @DenNgay    DATE            -- Ngày kết thúc đồng bộ (tính theo giờ Việt Nam UTC+7)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- =============================================================================================
    -- BƯỚC 1: KIỂM TRA TÍNH HỢP LỆ THAM SỐ
    -- =============================================================================================
    IF @TuNgay IS NULL OR @DenNgay IS NULL
    BEGIN
        THROW 55010, N'Vui lòng cung cấp đầy đủ khoảng thời gian: @TuNgay và @DenNgay.', 1;
    END;

    IF @TuNgay > @DenNgay
    BEGIN
        THROW 55011, N'Khoảng thời gian không hợp lệ: Từ ngày (@TuNgay) không được lớn hơn Đến ngày (@DenNgay).', 1;
    END;

    -- =============================================================================================
    -- BƯỚC 2: QUY ĐỔI MỐC THỜI GIAN THEO CHUẨN UTC ĐỂ TỐI ƯU HÓA TRUY VẤN SARGABLE
    -- Bảng gốc lưu Datetime2 UTC (SYSUTCDATETIME()).
    -- Nghiệp vụ Việt Nam hoạt động theo múi giờ UTC+7:
    --   @BatDauUTC  = @TuNgay 00:00:00 VN - 7 giờ
    --   @KetThucUTC = @DenNgay 23:59:59.999 VN - 7 giờ
    -- =============================================================================================
    DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
    DECLARE @KetThucUTC DATETIME2(0) = DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))));

    DECLARE @SoDongDoanhThu INT = 0;
    DECLARE @SoDongCheckIn INT = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- =========================================================================================
        -- PHẦN 1: ĐỒNG BỘ DỮ LIỆU TỪ HOA_DON VÀO TONG_HOP_DOANH_THU_NGAY
        -- Áp dụng BR-REP06: Hóa đơn Online tính về HOI_VIEN.MaCN, Tại quầy tính về HOA_DON.MaCN.
        -- =========================================================================================
        ;WITH NguonDoanhThu AS (
            SELECT 
                CASE 
                    WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                    ELSE hd.MaCN
                END AS MaCN,
                CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap)) AS Ngay,
                SUM(hd.ThanhTien) AS TongDoanhThu,
                COUNT(hd.MaHD) AS SoHoaDon
            FROM dbo.HOA_DON hd WITH (NOLOCK)
            LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
            WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
            GROUP BY 
                CASE 
                    WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                    ELSE hd.MaCN
                END,
                CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap))
        )
        MERGE dbo.TONG_HOP_DOANH_THU_NGAY AS target
        USING NguonDoanhThu AS source
        ON target.MaCN = source.MaCN AND target.Ngay = source.Ngay
        WHEN MATCHED THEN
            UPDATE SET 
                target.TongDoanhThu = source.TongDoanhThu,
                target.SoHoaDon = source.SoHoaDon,
                target.NgayCapNhatCuoi = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (MaCN, Ngay, TongDoanhThu, SoHoaDon, NgayCapNhatCuoi)
            VALUES (source.MaCN, source.Ngay, source.TongDoanhThu, source.SoHoaDon, SYSUTCDATETIME());

        SET @SoDongDoanhThu = @@ROWCOUNT;

        -- =========================================================================================
        -- PHẦN 2: ĐỒNG BỘ DỮ LIỆU TỪ LICH_SU_CHECKIN VÀO TONG_HOP_CHECKIN_GIO
        -- Gom nhóm theo MaCN, Ngay (VN) và KhungGio (0 đến 23)
        -- =========================================================================================
        ;WITH NguonCheckIn AS (
            SELECT 
                ci.MaCN,
                CONVERT(DATE, DATEADD(HOUR, 7, ci.GioVao)) AS Ngay,
                DATEPART(HOUR, DATEADD(HOUR, 7, ci.GioVao)) AS KhungGio,
                COUNT(ci.MaCheckIn) AS SoLuotCheckIn
            FROM dbo.LICH_SU_CHECKIN ci WITH (NOLOCK)
            WHERE ci.GioVao >= @BatDauUTC AND ci.GioVao <= @KetThucUTC
            GROUP BY 
                ci.MaCN,
                CONVERT(DATE, DATEADD(HOUR, 7, ci.GioVao)),
                DATEPART(HOUR, DATEADD(HOUR, 7, ci.GioVao))
        )
        MERGE dbo.TONG_HOP_CHECKIN_GIO AS target
        USING NguonCheckIn AS source
        ON target.MaCN = source.MaCN AND target.Ngay = source.Ngay AND target.KhungGio = source.KhungGio
        WHEN MATCHED THEN
            UPDATE SET 
                target.SoLuotCheckIn = source.SoLuotCheckIn,
                target.NgayCapNhatCuoi = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (MaCN, Ngay, KhungGio, SoLuotCheckIn, NgayCapNhatCuoi)
            VALUES (source.MaCN, source.Ngay, source.KhungGio, source.SoLuotCheckIn, SYSUTCDATETIME());

        SET @SoDongCheckIn = @@ROWCOUNT;

        COMMIT TRANSACTION;

        -- =========================================================================================
        -- BƯỚC 3: TRẢ VỀ BÁO CÁO KẾT QUẢ ĐỒNG BỘ
        -- =========================================================================================
        SELECT 
            @TuNgay AS TuNgay,
            @DenNgay AS DenNgay,
            @SoDongDoanhThu AS SoBanGhiDoanhThuDongBo,
            @SoDongCheckIn AS SoBanGhiCheckInDongBo,
            SYSUTCDATETIME() AS ThoiGianThucThiUTC,
            N'Đồng bộ dữ liệu bảng tổng hợp KB5 thành công mỹ mãn.' AS TrangThai;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
