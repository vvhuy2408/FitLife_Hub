USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_TinhHoaHongThang
    File: sql/04-procedure-function/sp-tinh-hoa-hong-thang.sql
    Kịch bản: KB4 (Bài toán 5 - Tính hoa hồng theo mốc thời gian điều chuyển)

    MỤC TIÊU NGHIỆP VỤ & RÀNG BUỘC THỰC THI:
      - BR4-05: Hoa hồng chỉ được tính cho các buổi tập hoàn thành (TrangThai = 'HoanThanh' trong LICH_HEN_PT
        và có ghi nhận trong CHI_TIET_BUOI_TAP).
      - BR4-06 (Giải quyết triệt để Bài toán 5): Ánh xạ từng buổi tập sang LICH_SU_DIEU_CHUYEN theo điều kiện:
            NgayTap BETWEEN NgayBatDau AND COALESCE(NgayKetThuc, '9999-12-31')
        để xác định đúng MaCN nơi PT thực tế công tác tại thời điểm dạy, xử lý chuẩn xác trường hợp PT
        chuyển chi nhánh giữa tháng (ví dụ 10 ca đầu ở CN1, 15 ca sau ở CN2).
      - BR4-04: Áp dụng đơn giá/tỷ lệ hoa hồng từ CHINH_SACH_HOA_HONG có hiệu lực tại cơ sở vào ngày dạy.
        + Ưu tiên DonGia cố định nếu được thiết lập.
        + Nếu tính theo tỷ lệ: TyLeHoaHong (%) * GiaTien / SoBuoiPT.
      - Chốt sổ định kỳ (Snapshot): Nếu @LuuSnapshot = 1, lưu/cập nhật vào bảng HOA_HONG_BUOI_TAP bằng MERGE.
      - Kết quả trả về: 
          + Result set 1: Bảng tổng hợp hoa hồng phân bổ theo từng PT và chi nhánh trong tháng.
          + Result set 2: Chi tiết các buổi dạy của những PT có điều chuyển chi nhánh trong tháng.
      - Hiệu năng mục tiêu: Xử lý ~46.200 buổi/tháng của 384 PT dưới 5 giây.
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_TinhHoaHongThang
    @Thang          INT,            -- Tháng cần tính hoa hồng (1 - 12)
    @Nam            INT,            -- Năm cần tính hoa hồng (>= 2020)
    @LuuSnapshot    BIT = 1         -- 1: Ghi nhận vào HOA_HONG_BUOI_TAP; 0: Chỉ truy vấn đối soát
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- =============================================================================================
    -- BƯỚC 1: KIỂM TRA ĐẦU VÀO VÀ THIẾT LẬP KHOẢNG THỜI GIAN SARGABLE
    -- =============================================================================================
    IF @Thang IS NULL OR @Nam IS NULL OR @Thang NOT BETWEEN 1 AND 12 OR @Nam < 2020
    BEGIN
        THROW 54010, N'Thông tin tháng hoặc năm không hợp lệ (@Thang từ 1-12, @Nam >= 2020).', 1;
    END;

    DECLARE @NgayDauThang DATE = DATEFROMPARTS(@Nam, @Thang, 1);
    DECLARE @NgayCuoiThang DATE = EOMONTH(@NgayDauThang);

    -- =============================================================================================
    -- BƯỚC 2: TẬP HỢP TẤT CẢ CÁC BUỔI TẬP HOÀN THÀNH TRONG THÁNG VÀ NỐI LỊCH SỬ ĐIỀU CHUYỂN
    -- (Ánh xạ NgayTap vào khoảng [NgayBatDau, NgayKetThuc] của LICH_SU_DIEU_CHUYEN)
    -- =============================================================================================
    IF OBJECT_ID('tempdb..#BuoiTapChiTiet') IS NOT NULL DROP TABLE #BuoiTapChiTiet;

    SELECT 
        ct.MaBuoiTap,
        lhp.MaLichHen,
        lhp.MaHLV,
        ns.HoTen AS HoTenPT,
        lhp.NgayTap,
        lhp.MaDK,
        g.MaGoi,
        g.TenGoi,
        g.LoaiGoi,
        g.GiaTien,
        g.SoBuoiPT,
        -- Ánh xạ chi nhánh công tác hợp lệ tại thời điểm dạy (BR4-06)
        dc.MaCN AS MaCN_TaiThoiDiemTap,
        cn.TenCN AS TenCN_TaiThoiDiemTap,
        dc.MaDieuChuyen,
        dc.NgayBatDau AS NgayBatDauCongTac,
        dc.NgayKetThuc AS NgayKetThucCongTac,
        -- Chính sách hoa hồng hiệu lực tại cơ sở vào ngày dạy
        cs.MaChinhSach,
        cs.DonGia AS DonGiaChinhSach,
        cs.TyLeHoaHong AS TyLeHoaHongChinhSach,
        -- Tính số tiền hoa hồng của từng buổi tập:
        -- Ưu tiên 1: DonGia cố định
        -- Ưu tiên 2: TyLeHoaHong * GiaTien / SoBuoiPT
        CAST(
            CASE 
                WHEN cs.DonGia IS NOT NULL THEN cs.DonGia
                WHEN cs.TyLeHoaHong IS NOT NULL AND ISNULL(g.SoBuoiPT, 0) > 0 
                    THEN ROUND(
                        (CASE WHEN cs.TyLeHoaHong > 1.0 THEN cs.TyLeHoaHong / 100.0 ELSE cs.TyLeHoaHong END)
                        * (CAST(g.GiaTien AS FLOAT) / g.SoBuoiPT), 
                        0
                    )
                ELSE 0
            END AS DECIMAL(18,2)
        ) AS SoTienHoaHong
    INTO #BuoiTapChiTiet
    FROM dbo.CHI_TIET_BUOI_TAP ct WITH (NOLOCK)
    JOIN dbo.LICH_HEN_PT lhp WITH (NOLOCK) 
      ON ct.MaLichHen = lhp.MaLichHen
    JOIN dbo.HUAN_LUYEN_VIEN hlv WITH (NOLOCK)
      ON lhp.MaHLV = hlv.MaHLV
    JOIN dbo.NHAN_SU ns WITH (NOLOCK)
      ON hlv.MaHLV = ns.MaNV
    JOIN dbo.DANG_KY_GOI dk WITH (NOLOCK)
      ON lhp.MaDK = dk.MaDK
    JOIN dbo.GOI_DICH_VU g WITH (NOLOCK)
      ON dk.MaGoi = g.MaGoi
    -- Ánh xạ lịch sử công tác theo mốc thời gian (SCD Type 2)
    LEFT JOIN dbo.LICH_SU_DIEU_CHUYEN dc WITH (NOLOCK)
      ON dc.MaNV = lhp.MaHLV
     AND lhp.NgayTap >= dc.NgayBatDau
     AND lhp.NgayTap <= COALESCE(dc.NgayKetThuc, '9999-12-31')
    LEFT JOIN dbo.CHI_NHANH cn WITH (NOLOCK)
      ON dc.MaCN = cn.MaCN
    -- Ánh xạ khung chính sách hoa hồng hiệu lực tại chi nhánh vào ngày tập
    LEFT JOIN dbo.CHINH_SACH_HOA_HONG cs WITH (NOLOCK)
      ON cs.MaCN = dc.MaCN
     AND cs.LoaiGoi = g.LoaiGoi
     AND cs.TrangThai = N'HieuLuc'
     AND lhp.NgayTap >= cs.NgayHieuLuc
     AND lhp.NgayTap <= COALESCE(cs.NgayHetHieuLuc, '9999-12-31')
    WHERE lhp.TrangThai = N'HoanThanh'
      AND lhp.NgayTap >= @NgayDauThang 
      AND lhp.NgayTap <= @NgayCuoiThang;

    -- =============================================================================================
    -- BƯỚC 3: KIỂM TRA TÍNH TOÀN VẸN LỊCH SỬ CÔNG TÁC (RC4-03, Mã lỗi E4-03)
    -- Nếu có bất kỳ buổi tập nào mà PT không có bản ghi điều chuyển công tác hợp lệ vào ngày đó:
    -- Báo lỗi E4-03 để bảo vệ dữ liệu kế toán tài chính.
    -- =============================================================================================
    IF EXISTS (SELECT 1 FROM #BuoiTapChiTiet WHERE MaCN_TaiThoiDiemTap IS NULL)
    BEGIN
        DECLARE @MaBuoiLoi INT, @MaHLVLoi INT, @NgayTapLoi DATE;
        SELECT TOP 1 
            @MaBuoiLoi = MaBuoiTap,
            @MaHLVLoi = MaHLV,
            @NgayTapLoi = NgayTap
        FROM #BuoiTapChiTiet
        WHERE MaCN_TaiThoiDiemTap IS NULL;

        THROW 54003, N'[E4-03] Không tìm thấy thông tin chi nhánh công tác của PT tại thời điểm tập.', 1;
    END;

    -- =============================================================================================
    -- BƯỚC 4: LƯU SNAPSHOT VÀO BẢNG HOA_HONG_BUOI_TAP (NẾU @LuuSnapshot = 1)
    -- Sử dụng MERGE an toàn để tránh trùng khóa Unique trên MaBuoiTap.
    -- =============================================================================================
    IF @LuuSnapshot = 1
    BEGIN
        BEGIN TRY
            BEGIN TRANSACTION;

            MERGE dbo.HOA_HONG_BUOI_TAP AS target
            USING #BuoiTapChiTiet AS source
            ON target.MaBuoiTap = source.MaBuoiTap
            WHEN MATCHED THEN
                UPDATE SET 
                    target.MaHLV = source.MaHLV,
                    target.MaCN = source.MaCN_TaiThoiDiemTap,
                    target.SoTienHoaHong = source.SoTienHoaHong,
                    target.ThoiGianGhiNhan = SYSUTCDATETIME()
            WHEN NOT MATCHED THEN
                INSERT (MaBuoiTap, MaHLV, MaCN, SoTienHoaHong, ThoiGianGhiNhan)
                VALUES (source.MaBuoiTap, source.MaHLV, source.MaCN_TaiThoiDiemTap, source.SoTienHoaHong, SYSUTCDATETIME());

            COMMIT TRANSACTION;
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
            THROW;
        END CATCH;
    END;

    -- =============================================================================================
    -- KẾT QUẢ 1: BẢNG TỔNG HỢP HOA HỒNG THEO TỪNG PT & CHI NHÁNH TRONG THÁNG
    -- Phân bổ rạch ròi theo từng chi nhánh mà PT đã thực tế đứng lớp giảng dạy trong kỳ.
    -- =============================================================================================
    SELECT 
        b.MaHLV,
        b.HoTenPT,
        b.MaCN_TaiThoiDiemTap AS MaCN,
        b.TenCN_TaiThoiDiemTap AS TenChiNhanh,
        COUNT(b.MaBuoiTap) AS SoBuoiHoanThanh,
        SUM(b.SoTienHoaHong) AS TongHoaHong,
        @Thang AS Thang,
        @Nam AS Nam
    FROM #BuoiTapChiTiet b
    GROUP BY 
        b.MaHLV,
        b.HoTenPT,
        b.MaCN_TaiThoiDiemTap,
        b.TenCN_TaiThoiDiemTap
    ORDER BY 
        b.MaHLV ASC,
        b.MaCN_TaiThoiDiemTap ASC;

    -- =============================================================================================
    -- KẾT QUẢ 2: CHI TIẾT HOA HỒNG TỪNG BUỔI CỦA CÁC PT CÓ ĐIỀU CHUYỂN TRONG THÁNG
    -- Minh chứng giải quyết triệt để Bài toán 5: Tách rõ các ca trước và sau ngày chuyển cơ sở.
    -- =============================================================================================
    ;WITH PTHaveTransfer AS (
        SELECT MaHLV
        FROM #BuoiTapChiTiet
        GROUP BY MaHLV
        HAVING COUNT(DISTINCT MaCN_TaiThoiDiemTap) > 1
    )
    SELECT 
        b.MaHLV,
        b.HoTenPT,
        b.MaBuoiTap,
        b.MaLichHen,
        b.NgayTap,
        b.TenGoi,
        b.LoaiGoi,
        b.MaCN_TaiThoiDiemTap AS MaCN,
        b.TenCN_TaiThoiDiemTap AS TenChiNhanh,
        b.SoTienHoaHong,
        CASE 
            WHEN b.DonGiaChinhSach IS NOT NULL THEN N'Đơn giá cố định'
            ELSE N'Theo tỷ lệ gói (' + CAST(b.TyLeHoaHongChinhSach AS NVARCHAR(10)) + N'%)'
        END AS LoaiChinhSachApDung,
        b.NgayBatDauCongTac,
        b.NgayKetThucCongTac
    FROM #BuoiTapChiTiet b
    JOIN PTHaveTransfer pt ON b.MaHLV = pt.MaHLV
    ORDER BY 
        b.MaHLV ASC,
        b.NgayTap ASC,
        b.MaBuoiTap ASC;

    -- Dọn dẹp bảng tạm
    IF OBJECT_ID('tempdb..#BuoiTapChiTiet') IS NOT NULL DROP TABLE #BuoiTapChiTiet;
END;
GO
