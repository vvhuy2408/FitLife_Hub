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
      - Thủ tục batch job này chạy định kỳ (lịch 01:00 UTC+7 mỗi đêm) sử dụng lệnh MERGE để đồng bộ
        nhanh chóng, lũy kế chính xác dữ liệu từ bảng gốc sang bảng tổng hợp.
      - Tính Idempotent (Chạy lại an toàn): Lệnh MERGE dựa trên khóa tự nhiên duy nhất (MaCN, Ngay) và
        (MaCN, Ngay, KhungGio). Khi chạy lại cùng kỳ nhiều lần, dữ liệu được cập nhật ghi đè giá trị chuẩn,
        tuyệt đối không bị nhân đôi doanh thu hay đếm trùng lượt check-in.
      - Chuẩn hóa Biên ngày (Boundary Date): Quy đổi mốc ngày Việt Nam (UTC+7) sang khoảng thời gian nửa mở
        UTC [BatDauUTC, TiepTheoUTC) để không bỏ sót bất kỳ giây/mili-giây nào cuối ngày và tối ưu SARGable.
      - BR-REP06: Hóa đơn Online được tính về cơ sở đăng ký của hội viên (HOI_VIEN.MaCN).
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_CapNhatBangTongHopKB5
    @TuNgay                     DATE = NULL,    -- Ngày bắt đầu đồng bộ (giờ VN UTC+7), NULL = hôm qua
    @DenNgay                    DATE = NULL,    -- Ngày kết thúc đồng bộ (giờ VN UTC+7), NULL = hôm qua
    @SoBanGhiDoanhThuDongBo     INT = NULL OUTPUT,
    @SoBanGhiCheckInDongBo      INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- =============================================================================================
    -- BƯỚC 1: XỬ LÝ THAM SỐ MẶC ĐỊNH CHO TÁC VỤ BATCH JOB HẰNG ĐÊM LÚC 01:00
    -- Nếu không truyền tham số, thủ tục tự động lấy ngày hôm qua (theo giờ Việt Nam UTC+7)
    -- =============================================================================================
    DECLARE @HomQua DATE = CONVERT(DATE, DATEADD(DAY, -1, DATEADD(HOUR, 7, SYSUTCDATETIME())));

    IF @TuNgay IS NULL AND @DenNgay IS NULL
    BEGIN
        SET @TuNgay = @HomQua;
        SET @DenNgay = @HomQua;
    END
    ELSE IF @TuNgay IS NOT NULL AND @DenNgay IS NULL
    BEGIN
        SET @DenNgay = @TuNgay;
    END
    ELSE IF @TuNgay IS NULL AND @DenNgay IS NOT NULL
    BEGIN
        SET @TuNgay = @DenNgay;
    END;

    IF @TuNgay > @DenNgay
    BEGIN
        THROW 55011, N'Khoảng thời gian không hợp lệ: Từ ngày (@TuNgay) không được lớn hơn Đến ngày (@DenNgay).', 1;
    END;

    -- =============================================================================================
    -- BƯỚC 2: QUY ĐỔI MỐC THỜI GIAN THEO CHUẨN SARGABLE UTC NỬA MỞ [BatDauUTC, TiepTheoUTC)
    -- Bảng gốc lưu Datetime2 UTC (SYSUTCDATETIME()).
    -- Nghiệp vụ Việt Nam hoạt động theo múi giờ UTC+7:
    --   @BatDauUTC   = @TuNgay 00:00:00 VN - 7 giờ = (@TuNgay - 1) 17:00:00 UTC
    --   @TiepTheoUTC = (@DenNgay + 1) 00:00:00 VN - 7 giờ = @DenNgay 17:00:00 UTC
    -- Sử dụng điều kiện nửa mở [>= @BatDauUTC AND < @TiepTheoUTC] để bao trọn 100% thời gian,
    -- không bỏ sót bất kỳ bản ghi nào ở giây cuối cùng 23:59:59.xxx trong ngày.
    -- =============================================================================================
    DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
    DECLARE @TiepTheoUTC DATETIME2(0) = DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay)));

    DECLARE @SoDongDoanhThu INT = 0;
    DECLARE @SoDongCheckIn INT = 0;

    -- Khóa ứng dụng chống chạy song song 2 tác vụ tổng hợp cùng lúc
    DECLARE @LockResult INT;
    EXEC @LockResult = sp_getapplock
        @Resource = 'FitLife_Batch_sp_CapNhatBangTongHopKB5',
        @LockMode = 'Exclusive',
        @LockOwner = 'Session',
        @LockTimeout = 10000;

    IF @LockResult < 0
    BEGIN
        THROW 55012, N'Tác vụ tổng hợp bảng tổng hợp KB5 đang được thực thi bởi phiên khác. Vui lòng thử lại sau.', 1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- =========================================================================================
        -- PHẦN 1: ĐỒNG BỘ DỮ LIỆU TỪ HOA_DON VÀO TONG_HOP_DOANH_THU_NGAY
        -- Áp dụng BR-REP06: Hóa đơn Online tính về HOI_VIEN.MaCN, Tại quầy tính về HOA_DON.MaCN.
        -- Sử dụng MERGE dựa trên khóa duy nhất (MaCN, Ngay) -> Hoàn toàn IDEMPOTENT.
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
            WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap < @TiepTheoUTC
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
        -- Sử dụng MERGE dựa trên khóa duy nhất (MaCN, Ngay, KhungGio) -> Hoàn toàn IDEMPOTENT.
        -- =========================================================================================
        ;WITH NguonCheckIn AS (
            SELECT 
                ci.MaCN,
                CONVERT(DATE, DATEADD(HOUR, 7, ci.GioVao)) AS Ngay,
                DATEPART(HOUR, DATEADD(HOUR, 7, ci.GioVao)) AS KhungGio,
                COUNT(ci.MaCheckIn) AS SoLuotCheckIn
            FROM dbo.LICH_SU_CHECKIN ci WITH (NOLOCK)
            WHERE ci.GioVao >= @BatDauUTC AND ci.GioVao < @TiepTheoUTC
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

        -- Giải phóng app lock
        EXEC sp_releaseapplock @Resource = 'FitLife_Batch_sp_CapNhatBangTongHopKB5', @LockOwner = 'Session';

        -- Gán giá trị output
        SET @SoBanGhiDoanhThuDongBo = @SoDongDoanhThu;
        SET @SoBanGhiCheckInDongBo = @SoDongCheckIn;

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
        EXEC sp_releaseapplock @Resource = 'FitLife_Batch_sp_CapNhatBangTongHopKB5', @LockOwner = 'Session';
        THROW;
    END CATCH;
END;
GO
