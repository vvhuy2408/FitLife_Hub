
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

/*
====================================================================================================
    CN18 (BỔ SUNG): TRA CỨU CHUYÊN MÔN KTV SPA & LỊCH SẮP TỚI CẦN BẢO VỆ
    - Dùng cho Quản lý chi nhánh (trong phạm vi chi nhánh mình) và Ban Giám đốc.
    - Trả về 3 tập kết quả:
        1. Thông tin KTV Spa đang xét.
        2. Danh mục dịch vụ Spa (CHUYEN_MON), trạng thái đã gán (KTV_CHUYEN_MON) và số lịch DaDat
           sắp tới (theo giờ Việt Nam) đang bảo vệ từng chuyên môn (BR-SPA07 / trigger 56213).
        3. Danh sách các lịch Spa DaDat sắp tới của KTV để người quản lý đối soát.
====================================================================================================
*/
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuChuyenMonKtvSpa
    @MaNV   INT,
    @MaKTV  INT
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaNV IS NULL OR @MaKTV IS NULL
        THROW 57000, N'Vui lòng cung cấp đầy đủ @MaNV và @MaKTV.', 1;

    DECLARE @TenCV NVARCHAR(50), @MaCN_QuanLy INT;
    SELECT @TenCV = cv.TenCV, @MaCN_QuanLy = ns.MaCN_HienTai
    FROM dbo.NHAN_SU ns WITH (NOLOCK)
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
    WHERE ns.MaNV = @MaNV;

    IF @TenCV IS NULL
        THROW 57002, N'Mã nhân sự yêu cầu (@MaNV) không tồn tại trong hệ thống.', 1;
    IF @TenCV NOT IN (N'GiamDoc', N'QuanLy')
        THROW 57003, N'Nhân sự không có quyền tra cứu chuyên môn KTV Spa (chỉ Giám đốc hoặc Quản lý chi nhánh).', 1;

    DECLARE @MaCN_KTV INT, @TenCV_KTV NVARCHAR(50);
    SELECT
        @MaCN_KTV = ns.MaCN_HienTai,
        @TenCV_KTV = cv.TenCV
    FROM dbo.KY_THUAT_VIEN k WITH (NOLOCK)
    JOIN dbo.NHAN_SU ns WITH (NOLOCK) ON ns.MaNV = k.MaKTV
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON cv.MaChucVu = ns.MaChucVu
    WHERE k.MaKTV = @MaKTV;

    IF @MaCN_KTV IS NULL
        THROW 57007, N'Không tìm thấy hồ sơ Kỹ thuật viên Spa (@MaKTV).', 1;

    IF @TenCV = N'QuanLy' AND @MaCN_KTV <> @MaCN_QuanLy
        THROW 57005, N'Quản lý chi nhánh chỉ được xem chuyên môn KTV Spa tại chi nhánh do mình phụ trách.', 1;

    DECLARE @HienTaiVN DATETIME2(7) = DATEADD(HOUR, 7, SYSUTCDATETIME());

    -- Tập 1: Thông tin KTV Spa
    SELECT
        k.MaKTV,
        ns.HoTen,
        ns.Sdt,
        @TenCV_KTV AS ChucVu,
        ns.MaCN_HienTai AS MaChiNhanhHienTai,
        cn.TenCN AS TenChiNhanhHienTai,
        k.TrangThai AS TrangThaiLamViec
    FROM dbo.KY_THUAT_VIEN k WITH (NOLOCK)
    JOIN dbo.NHAN_SU ns WITH (NOLOCK) ON ns.MaNV = k.MaKTV
    JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON cn.MaCN = ns.MaCN_HienTai
    WHERE k.MaKTV = @MaKTV;

    -- Tập 2: Danh mục chuyên môn Spa + trạng thái phân công + số lịch DaDat sắp tới đang bảo vệ
    SELECT
        cm.MaChuyenMon,
        cm.TenChuyenMon,
        cm.LoaiChuyenMon,
        CONVERT(BIT, CASE WHEN km.MaChuyenMon IS NOT NULL THEN 1 ELSE 0 END) AS DaGanChoKTV,
        (
            SELECT COUNT(*)
            FROM dbo.LICH_HEN_SPA l WITH (NOLOCK)
            JOIN dbo.CA_DAY c WITH (NOLOCK) ON c.MaCa = l.MaCa
            WHERE l.MaKTV = @MaKTV
              AND l.MaChuyenMon = cm.MaChuyenMon
              AND l.TrangThai = N'DaDat'
              AND l.NgayHen >= CONVERT(DATE, @HienTaiVN)
              AND DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), c.GioBatDau),
                           CONVERT(DATETIME2(7), l.NgayHen)) >= @HienTaiVN
        ) AS SoLichSapToi
    FROM dbo.CHUYEN_MON cm WITH (NOLOCK)
    LEFT JOIN dbo.KTV_CHUYEN_MON km WITH (NOLOCK)
      ON km.MaKTV = @MaKTV AND km.MaChuyenMon = cm.MaChuyenMon
    WHERE cm.LoaiChuyenMon = N'Spa'
    ORDER BY cm.MaChuyenMon ASC;

    -- Tập 3: Danh sách chi tiết các lịch Spa DaDat sắp tới đang bảo vệ
    SELECT
        l.MaLichSpa,
        l.MaChuyenMon,
        cm.TenChuyenMon,
        CONVERT(CHAR(10), l.NgayHen, 23) AS NgayHen,
        l.MaCa,
        c.TenCa,
        CONVERT(CHAR(5), c.GioBatDau, 108) AS GioBatDau,
        CONVERT(CHAR(5), c.GioKetThuc, 108) AS GioKetThuc,
        l.TrangThai
    FROM dbo.LICH_HEN_SPA l WITH (NOLOCK)
    JOIN dbo.CA_DAY c WITH (NOLOCK) ON c.MaCa = l.MaCa
    JOIN dbo.CHUYEN_MON cm WITH (NOLOCK) ON cm.MaChuyenMon = l.MaChuyenMon
    WHERE l.MaKTV = @MaKTV
      AND l.TrangThai = N'DaDat'
      AND l.NgayHen >= CONVERT(DATE, @HienTaiVN)
      AND DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), c.GioBatDau),
                   CONVERT(DATETIME2(7), l.NgayHen)) >= @HienTaiVN
    ORDER BY l.NgayHen ASC, c.GioBatDau ASC, l.MaLichSpa ASC;
END;
GO

/*
====================================================================================================
    CN18 (BỔ SUNG): CẬP NHẬT CHUYÊN MÔN KTV SPA (THÊM / GỠ PHÂN CÔNG)
    - Khi gỡ ('Go'), DELETE trên dbo.KTV_CHUYEN_MON sẽ kích hoạt trigger dbo.trg_GiuPhanCongLichSpa
      để chặn (THROW 56213) nếu KTV đang có lịch hẹn Spa DaDat sắp tới cần chuyên môn này.
====================================================================================================
*/
CREATE OR ALTER PROCEDURE dbo.sp_CapNhatChuyenMonKtvSpa
    @MaNV           INT,
    @MaKTV          INT,
    @MaChuyenMon    INT,
    @HanhDong       NVARCHAR(20) -- 'Them' hoặc 'Go'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaNV IS NULL OR @MaKTV IS NULL OR @MaChuyenMon IS NULL OR @HanhDong IS NULL
        THROW 57000, N'Vui lòng cung cấp đầy đủ @MaNV, @MaKTV, @MaChuyenMon và @HanhDong.', 1;

    IF @HanhDong NOT IN (N'Them', N'Go')
        THROW 57009, N'Hành động cập nhật chuyên môn không hợp lệ (chỉ hỗ trợ Them hoặc Go).', 1;

    DECLARE @TenCV NVARCHAR(50), @MaCN_QuanLy INT;
    SELECT @TenCV = cv.TenCV, @MaCN_QuanLy = ns.MaCN_HienTai
    FROM dbo.NHAN_SU ns WITH (NOLOCK)
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
    WHERE ns.MaNV = @MaNV;

    IF @TenCV IS NULL
        THROW 57002, N'Mã nhân sự yêu cầu (@MaNV) không tồn tại trong hệ thống.', 1;
    IF @TenCV NOT IN (N'GiamDoc', N'QuanLy')
        THROW 57003, N'Nhân sự không có quyền cập nhật chuyên môn KTV Spa (chỉ Giám đốc hoặc Quản lý chi nhánh).', 1;

    DECLARE @TenChuyenMon NVARCHAR(100);
    SELECT @TenChuyenMon = TenChuyenMon
    FROM dbo.CHUYEN_MON WITH (NOLOCK)
    WHERE MaChuyenMon = @MaChuyenMon AND LoaiChuyenMon = N'Spa';

    IF @TenChuyenMon IS NULL
        THROW 57008, N'Chuyên môn Spa không tồn tại trong danh mục CHUYEN_MON.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @MaCN_KTV INT;
        SELECT @MaCN_KTV = ns.MaCN_HienTai
        FROM dbo.KY_THUAT_VIEN k WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.NHAN_SU ns WITH (UPDLOCK, HOLDLOCK) ON ns.MaNV = k.MaKTV
        WHERE k.MaKTV = @MaKTV;

        IF @MaCN_KTV IS NULL
            THROW 57007, N'Không tìm thấy hồ sơ Kỹ thuật viên Spa (@MaKTV).', 1;

        IF @TenCV = N'QuanLy' AND @MaCN_KTV <> @MaCN_QuanLy
            THROW 57005, N'Quản lý chi nhánh chỉ được cập nhật chuyên môn KTV Spa tại chi nhánh do mình phụ trách.', 1;

        IF @HanhDong = N'Them'
        BEGIN
            IF NOT EXISTS (
                SELECT 1 FROM dbo.KTV_CHUYEN_MON WITH (UPDLOCK, HOLDLOCK)
                WHERE MaKTV = @MaKTV AND MaChuyenMon = @MaChuyenMon
            )
            BEGIN
                INSERT INTO dbo.KTV_CHUYEN_MON (MaKTV, MaChuyenMon)
                VALUES (@MaKTV, @MaChuyenMon);
            END;

            COMMIT TRANSACTION;
            SELECT
                @MaKTV AS MaKTV,
                @MaChuyenMon AS MaChuyenMon,
                @TenChuyenMon AS TenChuyenMon,
                @HanhDong AS HanhDong,
                N'Đã gán chuyên môn Spa thành công cho kỹ thuật viên.' AS ThongBao;
            RETURN;
        END;

        -- Hành động 'Go': thu hồi phân công
        IF NOT EXISTS (
            SELECT 1 FROM dbo.KTV_CHUYEN_MON WITH (UPDLOCK, HOLDLOCK)
            WHERE MaKTV = @MaKTV AND MaChuyenMon = @MaChuyenMon
        )
            THROW 57010, N'Kỹ thuật viên hiện chưa được phân công chuyên môn này.', 1;

        -- Phòng hờ khi CSDL chưa cài trigger trg_GiuPhanCongLichSpa; khi đã cài trigger thì DELETE cũng bị trigger chặn 56213 dưới khóa.
        IF OBJECT_ID(N'dbo.trg_GiuPhanCongLichSpa', N'TR') IS NULL
        BEGIN
            DECLARE @HienTaiVN DATETIME2(7) = DATEADD(HOUR, 7, SYSUTCDATETIME());
            IF EXISTS (
                SELECT 1
                FROM dbo.LICH_HEN_SPA l WITH (UPDLOCK, HOLDLOCK)
                JOIN dbo.CA_DAY c WITH (HOLDLOCK) ON c.MaCa = l.MaCa
                WHERE l.MaKTV = @MaKTV
                  AND l.MaChuyenMon = @MaChuyenMon
                  AND l.TrangThai = N'DaDat'
                  AND l.NgayHen >= CONVERT(DATE, @HienTaiVN)
                  AND DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), c.GioBatDau),
                               CONVERT(DATETIME2(7), l.NgayHen)) >= @HienTaiVN
            )
                THROW 56213, N'Phải xử lý lịch Spa sắp tới trước khi thu hồi phân công.', 1;
        END;

        DELETE FROM dbo.KTV_CHUYEN_MON
        WHERE MaKTV = @MaKTV AND MaChuyenMon = @MaChuyenMon;

        COMMIT TRANSACTION;
        SELECT
            @MaKTV AS MaKTV,
            @MaChuyenMon AS MaChuyenMon,
            @TenChuyenMon AS TenChuyenMon,
            @HanhDong AS HanhDong,
            N'Đã gỡ chuyên môn Spa khỏi phân công của kỹ thuật viên.' AS ThongBao;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
