USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_DanhSachThietBiVaBaoTri & dbo.sp_CapNhatTrangThaiThietBi
    File: sql/04-procedure-function/sp-danh-sach-thiet-bi-va-bao-tri-cn19.sql
    Chức năng: CN19 — Danh sách thiết bị phòng tập và tình trạng bảo trì

    QUY TẮC NGHIỆP VỤ (BUSINESS RULES):
      - BR-CN19-01 Phân quyền truy cập thiết bị theo chi nhánh:
          + Quản lý chi nhánh chỉ được phép tra cứu, xem và cập nhật danh sách thiết bị
            thuộc đúng chi nhánh do mình phụ trách (THIET_BI.MaCN = @MaCN).
          + Ban Giám đốc có quyền xem danh sách thiết bị toàn chuỗi (@MaCN IS NULL)
            hoặc lọc theo từng chi nhánh cụ thể.
          + Các vai trò khác bị từ chối truy cập (Mã lỗi 57003).
      - BR-CN19-02 Quan hệ chi nhánh – thiết bị phòng tập:
          + Mỗi thiết bị thuộc về đúng một chi nhánh cố định, không điều chuyển giữa các chi nhánh.
      - BR-CN19-03 Phân loại và theo dõi tình trạng thiết bị:
          + Phân loại Loai: N'MayTap', N'ThietBiCong', N'Khac'.
          + Trạng thái TrangThai: N'DangHoatDong', N'BaoTri', N'Hong'.
          + Theo dõi NgayBaoTriGanNhat và HanBaoTriTiepTheo:
            HanBaoTriTiepTheo >= NgayBaoTriGanNhat (ràng buộc CK_THIET_BI_HanBaoTri).
          + Cảnh báo bảo trì: Quá hạn bảo trì, Sắp đến hạn (trong vòng 7 ngày), Bình thường.
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_DanhSachThietBiVaBaoTri
    @MaNV               INT,                    -- Mã nhân sự yêu cầu tra cứu (bắt buộc)
    @MaCN               INT = NULL,             -- Mã chi nhánh (NULL: toàn chuỗi cho Giám đốc)
    @Loai               NVARCHAR(50) = NULL,    -- 'MayTap', 'ThietBiCong', 'Khac', NULL = tất cả
    @TrangThai          NVARCHAR(20) = NULL     -- 'DangHoatDong', 'BaoTri', 'Hong', NULL = tất cả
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

    IF @Loai IS NOT NULL AND @Loai NOT IN (N'MayTap', N'ThietBiCong', N'Khac')
    BEGIN
        THROW 57010, N'Loại thiết bị không hợp lệ (chỉ chấp nhận: MayTap, ThietBiCong, Khac).', 1;
    END;

    IF @TrangThai IS NOT NULL AND @TrangThai NOT IN (N'DangHoatDong', N'BaoTri', N'Hong')
    BEGIN
        THROW 57011, N'Trạng thái thiết bị không hợp lệ (chỉ chấp nhận: DangHoatDong, BaoTri, Hong).', 1;
    END;

    -- =============================================================================================
    -- BƯỚC 2: XÁC THỰC VÀ PHÂN QUYỀN TRUY CẬP (BR-CN19-01, BR-REP02)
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
        THROW 57003, N'Nhân sự không có quyền quản lý cơ sở vật chất và thiết bị (chỉ Giám đốc hoặc Quản lý chi nhánh).', 1;
    END;

    IF @TenCV = N'QuanLy'
    BEGIN
        IF @MaCN IS NULL
        BEGIN
            THROW 57004, N'Quản lý chi nhánh không có quyền tra cứu thiết bị toàn chuỗi (@MaCN không được để trống).', 1;
        END;
        IF @MaCN <> @MaCN_HienTai
        BEGIN
            THROW 57005, N'Quản lý chi nhánh chỉ được xem danh mục thiết bị của chi nhánh do mình phụ trách.', 1;
        END;
    END;

    IF @MaCN IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
    BEGIN
        THROW 57006, N'Chi nhánh chỉ định không tồn tại trong hệ thống.', 1;
    END;

    DECLARE @NgayHienTai DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));

    -- =============================================================================================
    -- KẾT QUẢ 1: TỔNG QUAN TÌNH TRẠNG THIẾT BỊ
    -- =============================================================================================
    SELECT 
        @MaCN AS MaChiNhanh,
        COALESCE(cn.TenCN, N'Toàn hệ thống (12 chi nhánh)') AS PhamViThongKe,
        COUNT(tb.MaThietBi) AS TongSoThietBi,
        COUNT(CASE WHEN tb.TrangThai = N'DangHoatDong' THEN 1 END) AS SoThietBiDangHoatDong,
        COUNT(CASE WHEN tb.TrangThai = N'BaoTri' THEN 1 END) AS SoThietBiDangBaoTri,
        COUNT(CASE WHEN tb.TrangThai = N'Hong' THEN 1 END) AS SoThietBiBiHong,
        COUNT(CASE WHEN tb.Loai = N'MayTap' THEN 1 END) AS SoLuongMayTap,
        COUNT(CASE WHEN tb.Loai = N'ThietBiCong' THEN 1 END) AS SoLuongThietBiCong,
        COUNT(CASE WHEN tb.Loai = N'Khac' THEN 1 END) AS SoLuongKhac,
        COUNT(CASE WHEN tb.HanBaoTriTiepTheo IS NOT NULL AND tb.HanBaoTriTiepTheo < @NgayHienTai THEN 1 END) AS SoThietBiQuaHanBaoTri,
        COUNT(CASE WHEN tb.HanBaoTriTiepTheo IS NOT NULL AND tb.HanBaoTriTiepTheo >= @NgayHienTai AND tb.HanBaoTriTiepTheo <= DATEADD(DAY, 7, @NgayHienTai) THEN 1 END) AS SoThietBiSapDenHanBaoTri
    FROM dbo.THIET_BI tb WITH (NOLOCK)
    LEFT JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON tb.MaCN = cn.MaCN
    WHERE (@MaCN IS NULL OR tb.MaCN = @MaCN)
      AND (@Loai IS NULL OR tb.Loai = @Loai)
      AND (@TrangThai IS NULL OR tb.TrangThai = @TrangThai)
    GROUP BY cn.TenCN;

    -- =============================================================================================
    -- KẾT QUẢ 2: DANH SÁCH CHI TIẾT THIẾT BỊ VÀ TÌNH TRẠNG BẢO TRÌ (BR-CN19-03)
    -- =============================================================================================
    SELECT 
        tb.MaThietBi,
        tb.TenThietBi,
        tb.MaCN AS MaChiNhanh,
        cn.TenCN AS TenChiNhanh,
        tb.Loai AS LoaiThietBi,
        tb.TrangThai AS TrangThaiHoatDong,
        tb.NgayBaoTriGanNhat,
        tb.HanBaoTriTiepTheo,
        CASE 
            WHEN tb.TrangThai = N'Hong' THEN N'Hư hỏng nghiêm trọng - Cần thay thế/sửa gấp'
            WHEN tb.TrangThai = N'BaoTri' THEN N'Đang trong quy trình bảo trì'
            WHEN tb.HanBaoTriTiepTheo IS NOT NULL AND tb.HanBaoTriTiepTheo < @NgayHienTai THEN N'Đã quá hạn bảo trì kỹ thuật'
            WHEN tb.HanBaoTriTiepTheo IS NOT NULL AND tb.HanBaoTriTiepTheo <= DATEADD(DAY, 7, @NgayHienTai) THEN N'Sắp đến hạn bảo trì (trong 7 ngày)'
            ELSE N'Bình thường'
        END AS CanhBaoBaoTri,
        CASE 
            WHEN tb.TrangThai = N'Hong' THEN 3
            WHEN tb.TrangThai = N'BaoTri' THEN 2
            WHEN tb.HanBaoTriTiepTheo IS NOT NULL AND tb.HanBaoTriTiepTheo < @NgayHienTai THEN 2
            WHEN tb.HanBaoTriTiepTheo IS NOT NULL AND tb.HanBaoTriTiepTheo <= DATEADD(DAY, 7, @NgayHienTai) THEN 1
            ELSE 0
        END AS MucDoUuTienBaoTri
    FROM dbo.THIET_BI tb WITH (NOLOCK)
    JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON tb.MaCN = cn.MaCN
    WHERE (@MaCN IS NULL OR tb.MaCN = @MaCN)
      AND (@Loai IS NULL OR tb.Loai = @Loai)
      AND (@TrangThai IS NULL OR tb.TrangThai = @TrangThai)
    ORDER BY 
        MucDoUuTienBaoTri DESC,
        tb.MaCN ASC,
        tb.Loai ASC,
        tb.MaThietBi ASC;
END;
GO

/*
====================================================================================================
    THỦ TỤC BỔ TRỢ: dbo.sp_CapNhatTrangThaiThietBi
    Cập nhật trạng thái và ngày bảo trì cho một thiết bị phòng tập
====================================================================================================
*/
CREATE OR ALTER PROCEDURE dbo.sp_CapNhatTrangThaiThietBi
    @MaNV                   INT,                    -- Mã nhân sự thực hiện cập nhật
    @MaThietBi              INT,                    -- Mã thiết bị cần cập nhật
    @TrangThaiMoi           NVARCHAR(20),           -- 'DangHoatDong', 'BaoTri', 'Hong'
    @NgayBaoTriGanNhat      DATE = NULL,            -- Ngày bảo trì vừa thực hiện (tùy chọn)
    @HanBaoTriTiepTheo      DATE = NULL             -- Hạn bảo trì kế tiếp (tùy chọn)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Kiểm tra đầu vào
    IF @MaNV IS NULL OR @MaThietBi IS NULL OR @TrangThaiMoi IS NULL
    BEGIN
        THROW 57000, N'Vui lòng cung cấp đầy đủ: @MaNV, @MaThietBi, @TrangThaiMoi.', 1;
    END;

    IF @TrangThaiMoi NOT IN (N'DangHoatDong', N'BaoTri', N'Hong')
    BEGIN
        THROW 57011, N'Trạng thái thiết bị mới không hợp lệ (chỉ chấp nhận: DangHoatDong, BaoTri, Hong).', 1;
    END;

    -- Kiểm tra thiết bị có tồn tại không
    DECLARE @MaCN_ThietBi INT;
    DECLARE @TenThietBi NVARCHAR(100);
    DECLARE @NgayBaoTriCu DATE;
    DECLARE @HanBaoTriCu DATE;

    SELECT 
        @MaCN_ThietBi = MaCN,
        @TenThietBi = TenThietBi,
        @NgayBaoTriCu = NgayBaoTriGanNhat,
        @HanBaoTriCu = HanBaoTriTiepTheo
    FROM dbo.THIET_BI WITH (UPDLOCK, HOLDLOCK)
    WHERE MaThietBi = @MaThietBi;

    IF @MaCN_ThietBi IS NULL
    BEGIN
        THROW 57012, N'Mã thiết bị không tồn tại trong hệ thống.', 1;
    END;

    -- Kiểm tra thẩm quyền nhân sự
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
        THROW 57003, N'Nhân sự không có quyền cập nhật trạng thái thiết bị.', 1;
    END;

    -- Quản lý chi nhánh chỉ được cập nhật thiết bị của chi nhánh mình
    IF @TenCV = N'QuanLy' AND @MaCN_HienTai <> @MaCN_ThietBi
    BEGIN
        THROW 57005, N'Quản lý chi nhánh chỉ được cập nhật thiết bị thuộc chi nhánh do mình phụ trách.', 1;
    END;

    -- Giữ lại ngày cũ nếu không truyền ngày mới
    IF @NgayBaoTriGanNhat IS NULL SET @NgayBaoTriGanNhat = @NgayBaoTriCu;
    IF @HanBaoTriTiepTheo IS NULL SET @HanBaoTriTiepTheo = @HanBaoTriCu;

    -- Kiểm tra ràng buộc ngày bảo trì (CK_THIET_BI_HanBaoTri)
    IF @HanBaoTriTiepTheo IS NOT NULL AND @NgayBaoTriGanNhat IS NOT NULL AND @HanBaoTriTiepTheo < @NgayBaoTriGanNhat
    BEGIN
        THROW 57013, N'Hạn bảo trì tiếp theo không được nhỏ hơn ngày bảo trì gần nhất.', 1;
    END;

    -- Thực hiện cập nhật
    UPDATE dbo.THIET_BI
    SET 
        TrangThai = @TrangThaiMoi,
        NgayBaoTriGanNhat = @NgayBaoTriGanNhat,
        HanBaoTriTiepTheo = @HanBaoTriTiepTheo
    WHERE MaThietBi = @MaThietBi;

    -- Trả về kết quả sau cập nhật
    SELECT 
        tb.MaThietBi,
        tb.TenThietBi,
        tb.MaCN,
        cn.TenCN AS TenChiNhanh,
        tb.Loai,
        tb.TrangThai AS TrangThaiMoi,
        tb.NgayBaoTriGanNhat,
        tb.HanBaoTriTiepTheo,
        @HoTenNV AS NguoiCapNhat,
        N'Cập nhật tình trạng thiết bị thành công.' AS ThongBao
    FROM dbo.THIET_BI tb WITH (NOLOCK)
    JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON tb.MaCN = cn.MaCN
    WHERE tb.MaThietBi = @MaThietBi;
END;
GO
