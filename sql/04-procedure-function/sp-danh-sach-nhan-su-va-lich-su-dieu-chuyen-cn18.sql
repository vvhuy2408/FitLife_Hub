USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_DanhSachNhanSuVaLichSuDieuChuyen
    File: sql/04-procedure-function/sp-danh-sach-nhan-su-va-lich-su-dieu-chuyen-cn18.sql
    Chức năng: CN18 — Danh sách nhân sự chi nhánh và lịch sử điều chuyển

    QUY TẮC NGHIỆP VỤ (BUSINESS RULES):
      - BR-CN18-01 Quy định phân quyền phạm vi dữ liệu theo chi nhánh:
          + Quản lý chi nhánh chỉ được phép tra cứu và xem danh sách nhân sự đã hoặc đang có
            lịch sử làm việc tại chi nhánh do mình phụ trách (MaCN_HienTai = @MaCN hoặc
            có bản ghi trong LICH_SU_DIEU_CHUYEN với MaCN = @MaCN).
          + Ban Giám đốc có toàn quyền tra cứu bất kỳ chi nhánh nào hoặc toàn chuỗi (@MaCN IS NULL).
          + Các vai trò khác bị từ chối truy cập (Mã lỗi 57003).
      - BR-CN18-02 Quy tắc hiển thị bản ghi mở và giai đoạn công tác:
          + Một nhân sự (NHAN_SU) có thể có nhiều bản ghi lịch sử điều chuyển (LICH_SU_DIEU_CHUYEN).
          + Bản ghi đang mở có NgayKetThuc IS NULL (đang công tác hiện tại).
          + Thủ tục trả về:
              1. Danh sách nhân sự hiện đang làm việc tại chi nhánh (MaCN_HienTai = @MaCN).
              2. Lịch sử biến động điều chuyển liên quan đến chi nhánh:
                 - Nhân sự mới chuyển đến (ChuyenDen): Chi nhánh nhận công tác.
                 - Nhân sự cũ từng làm việc tại chi nhánh đã chuyển đi nơi khác (ChuyenDi).
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_DanhSachNhanSuVaLichSuDieuChuyen
    @MaNV               INT,                -- Mã nhân sự yêu cầu tra cứu (bắt buộc)
    @MaCN               INT = NULL,         -- Mã chi nhánh cần tra cứu (NULL: toàn chuỗi cho Giám đốc)
    @MaNV_CanXem        INT = NULL,         -- Lọc riêng theo một nhân sự cụ thể (tùy chọn)
    @CheDoXem           NVARCHAR(20) = N'TatCa' -- 'HienTai', 'LichSu', 'TatCa'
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
    -- BƯỚC 1: KIỂM TRA THAM SỐ ĐẦU VÀO CƠ BẢN
    -- =============================================================================================
    IF @MaNV IS NULL
    BEGIN
        THROW 57000, N'Vui lòng cung cấp mã nhân sự tra cứu (@MaNV).', 1;
    END;

    IF @CheDoXem NOT IN (N'HienTai', N'LichSu', N'TatCa')
    BEGIN
        SET @CheDoXem = N'TatCa';
    END;

    -- =============================================================================================
    -- BƯỚC 2: XÁC THỰC VÀ PHÂN QUYỀN TRUY CẬP (BR-CN18-01, BR-REP02)
    -- =============================================================================================
    DECLARE @TenCV NVARCHAR(50);
    DECLARE @MaCN_HienTai INT;
    DECLARE @HoTenNV NVARCHAR(100);

    SELECT 
        @TenCV = cv.TenCV,
        @MaCN_HienTai = ns.MaCN_HienTai,
        @HoTenNV = ns.HoTen
    FROM dbo.NHAN_SU ns WITH (NOLOCK)
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
    WHERE ns.MaNV = @MaNV;

    IF @TenCV IS NULL
    BEGIN
        THROW 57002, N'Mã nhân sự yêu cầu (@MaNV) không tồn tại trong hệ thống.', 1;
    END;

    IF @TenCV NOT IN (N'GiamDoc', N'QuanLy')
    BEGIN
        THROW 57003, N'Nhân sự không có quyền truy cập hồ sơ nhân sự chi nhánh (chỉ Giám đốc hoặc Quản lý chi nhánh).', 1;
    END;

    IF @TenCV = N'QuanLy'
    BEGIN
        IF @MaCN IS NULL
        BEGIN
            THROW 57004, N'Quản lý chi nhánh không có quyền tra cứu nhân sự toàn chuỗi (@MaCN không được để trống).', 1;
        END;
        IF @MaCN <> @MaCN_HienTai
        BEGIN
            THROW 57005, N'Quản lý chi nhánh chỉ được xem nhân sự tại chi nhánh do mình phụ trách.', 1;
        END;
    END;

    IF @MaCN IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
    BEGIN
        THROW 57006, N'Chi nhánh chỉ định không tồn tại trong hệ thống.', 1;
    END;

    -- =============================================================================================
    -- KẾT QUẢ 1: TỔNG QUAN BIÊN CHẾ TẠI CHI NHÁNH
    -- =============================================================================================
    SELECT 
        @MaCN AS MaChiNhanh,
        COALESCE(cn.TenCN, N'Toàn hệ thống (12 chi nhánh)') AS PhamViTraCuu,
        COUNT(DISTINCT ns.MaNV) AS TongNhanSuHienTai,
        COUNT(DISTINCT CASE WHEN cv.TenCV = N'PT' THEN ns.MaNV END) AS SoLuongPT,
        COUNT(DISTINCT CASE WHEN cv.TenCV = N'KTV_Spa' THEN ns.MaNV END) AS SoLuongKTVSpa,
        COUNT(DISTINCT CASE WHEN cv.TenCV = N'LeTan' THEN ns.MaNV END) AS SoLuongLeTan,
        COUNT(DISTINCT CASE WHEN cv.TenCV = N'QuanLy' THEN ns.MaNV END) AS SoLuongQuanLy,
        COUNT(DISTINCT CASE WHEN cv.TenCV NOT IN (N'PT', N'KTV_Spa', N'LeTan', N'QuanLy') THEN ns.MaNV END) AS SoLuongKhac
    FROM dbo.NHAN_SU ns WITH (NOLOCK)
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
    LEFT JOIN dbo.CHI_NHANH cn ON cn.MaCN = @MaCN
    WHERE (@MaCN IS NULL OR ns.MaCN_HienTai = @MaCN)
      AND (@MaNV_CanXem IS NULL OR ns.MaNV = @MaNV_CanXem)
    GROUP BY cn.TenCN;

    -- =============================================================================================
    -- KẾT QUẢ 2: DANH SÁCH NHÂN SỰ HIỆN TẠI (Đang công tác tại chi nhánh)
    -- =============================================================================================
    IF @CheDoXem IN (N'HienTai', N'TatCa')
    BEGIN
        SELECT 
            ns.MaNV,
            ns.HoTen,
            ns.GioiTinh,
            ns.NgaySinh,
            ns.Sdt,
            ns.Email,
            ns.CCCD,
            cv.TenCV AS ChucVu,
            ns.MaCN_HienTai AS MaChiNhanhHienTai,
            cnHienTai.TenCN AS TenChiNhanhHienTai,
            ns.NgayVaoLam,
            ns.LuongCoBan,
            dcMo.NgayBatDau AS NgayBatDauTaiCNHienTai,
            DATEDIFF(DAY, dcMo.NgayBatDau, CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()))) AS SoNgayCongTacTaiCN,
            COALESCE(nsDuyet.HoTen, N'Hệ thống ban đầu') AS NguoiDuyetDieuChuyenGannhat
        FROM dbo.NHAN_SU ns WITH (NOLOCK)
        JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
        JOIN dbo.CHI_NHANH cnHienTai WITH (NOLOCK) ON ns.MaCN_HienTai = cnHienTai.MaCN
        LEFT JOIN dbo.LICH_SU_DIEU_CHUYEN dcMo WITH (NOLOCK) 
               ON ns.MaNV = dcMo.MaNV AND dcMo.NgayKetThuc IS NULL
        LEFT JOIN dbo.NHAN_SU nsDuyet WITH (NOLOCK) ON dcMo.MaNV_Duyet = nsDuyet.MaNV
        WHERE (@MaCN IS NULL OR ns.MaCN_HienTai = @MaCN)
          AND (@MaNV_CanXem IS NULL OR ns.MaNV = @MaNV_CanXem)
        ORDER BY cv.MaChucVu ASC, ns.HoTen ASC;
    END;

    -- =============================================================================================
    -- KẾT QUẢ 3: LỊCH SỬ BIẾN ĐỘNG ĐIỀU CHUYỂN LIÊN QUAN ĐẾN CHI NHÁNH (BR-CN18-02)
    -- Hiển thị: Bản ghi đang mở (NgayKetThuc IS NULL) và các giai đoạn công tác trong quá khứ.
    -- Phân loại: 'HienTai', 'ChuyenDen', 'ChuyenDi'.
    -- =============================================================================================
    IF @CheDoXem IN (N'LichSu', N'TatCa')
    BEGIN
        ;WITH LichSuChiNhanh AS (
            SELECT 
                dc.MaDieuChuyen,
                dc.MaNV,
                ns.HoTen AS HoTenNV,
                cv.TenCV AS ChucVu,
                dc.MaCN,
                cn.TenCN AS TenChiNhanh,
                dc.NgayBatDau,
                dc.NgayKetThuc,
                dc.MaNV_Duyet,
                nsDuyet.HoTen AS HoTenNguoiDuyet,
                ns.MaCN_HienTai,
                CASE 
                    WHEN dc.NgayKetThuc IS NULL THEN N'Đang công tác tại đây'
                    WHEN dc.MaCN = @MaCN AND ns.MaCN_HienTai <> @MaCN THEN N'Đã chuyển đi chi nhánh khác'
                    WHEN dc.MaCN = @MaCN THEN N'Đã từng công tác tại đây'
                    ELSE N'Giai đoạn công tác trước'
                END AS TrangThaiGiaiDoan,
                CASE 
                    WHEN dc.NgayKetThuc IS NULL THEN N'HienTai'
                    WHEN dc.MaCN = @MaCN THEN N'TungLamViec'
                    ELSE N'ChiNhanhKhac'
                END AS PhanLoaiLichSu
            FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH (NOLOCK)
            JOIN dbo.NHAN_SU ns WITH (NOLOCK) ON dc.MaNV = ns.MaNV
            JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
            JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON dc.MaCN = cn.MaCN
            LEFT JOIN dbo.NHAN_SU nsDuyet WITH (NOLOCK) ON dc.MaNV_Duyet = nsDuyet.MaNV
            WHERE (@MaCN IS NULL OR dc.MaCN = @MaCN OR ns.MaCN_HienTai = @MaCN)
              AND (@MaNV_CanXem IS NULL OR dc.MaNV = @MaNV_CanXem)
        )
        SELECT 
            MaDieuChuyen,
            MaNV,
            HoTenNV,
            ChucVu,
            MaCN AS MaChiNhanh,
            TenChiNhanh,
            NgayBatDau,
            NgayKetThuc,
            CASE WHEN NgayKetThuc IS NULL THEN 1 ELSE 0 END AS LaBanGhiDangMo,
            DATEDIFF(
                DAY, 
                NgayBatDau, 
                COALESCE(NgayKetThuc, CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME())))
            ) AS SoNgayCongTacTrongKy,
            MaNV_Duyet,
            HoTenNguoiDuyet,
            TrangThaiGiaiDoan,
            PhanLoaiLichSu
        FROM LichSuChiNhanh
        ORDER BY MaNV ASC, NgayBatDau DESC;
    END;
END;
GO
