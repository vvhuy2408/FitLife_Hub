USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_ThongKePhanBoHangHoiVien
    File: sql/04-procedure-function/sp-thong-ke-phan-bo-hang-hoi-vien-cn16.sql
    Chức năng: CN16 — Thống kê tỷ lệ phân bổ hạng hội viên toàn chuỗi và theo chi nhánh

    QUY TẮC NGHIỆP VỤ (BUSINESS RULES):
      - BR-CN16-01 Thống kê theo hạng hiện tại:
          + Một hạng hội viên có nhiều tài khoản Loyalty (TAI_KHOAN_LOYALTY).
          + Mỗi tài khoản thuộc đúng một hạng tại thời điểm thống kê (MaHang).
          + Số hội viên của một hạng bằng số tài khoản đang ở hạng đó.
          + Tính tỷ lệ % hội viên trên tổng số tài khoản Loyalty trong phạm vi khảo sát.
      - BR-CN16-02 Phạm vi toàn hệ thống & Phân quyền:
          + Ban Giám đốc xem thống kê trên toàn bộ hệ thống 12 chi nhánh (@MaCN IS NULL)
            hoặc lọc theo một chi nhánh chỉ định.
          + Quản lý chi nhánh chỉ được xem phân bổ của các hội viên đăng ký tại cơ sở mình phụ trách.
            Nếu xem toàn chuỗi (@MaCN IS NULL) -> Lỗi 57004. Nếu xem chi nhánh khác -> Lỗi 57005.
          + Vai trò khác (PT, KTV, Lễ tân...) -> Lỗi 57003.
      - Thống kê chỉ đọc (SELECT), tuyệt đối không sửa đổi hạng hay điểm số của hội viên.
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_ThongKePhanBoHangHoiVien
    @MaNV           INT,                    -- Mã nhân sự yêu cầu tra cứu (bắt buộc)
    @MaCN           INT = NULL              -- Mã chi nhánh lọc (NULL: toàn bộ 12 chi nhánh cho Giám đốc)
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

    -- =============================================================================================
    -- BƯỚC 2: XÁC THỰC VÀ PHÂN QUYỀN TRUY CẬP (BR-CN16-02, BR-REP02)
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
        THROW 57003, N'Nhân sự không có quyền truy cập báo cáo hạng hội viên (chỉ Giám đốc hoặc Quản lý chi nhánh).', 1;
    END;

    IF @TenCV = N'QuanLy'
    BEGIN
        IF @MaCN IS NULL
        BEGIN
            THROW 57004, N'Quản lý chi nhánh không có quyền xem báo cáo phân bổ hạng toàn chuỗi (@MaCN không được để trống).', 1;
        END;
        IF @MaCN <> @MaCN_HienTai
        BEGIN
            THROW 57005, N'Quản lý chi nhánh chỉ được xem báo cáo của chi nhánh do mình phụ trách.', 1;
        END;
    END;

    IF @MaCN IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
    BEGIN
        THROW 57006, N'Chi nhánh chỉ định không tồn tại trong hệ thống.', 1;
    END;

    -- =============================================================================================
    -- BƯỚC 3: TÍNH TOÁN DỮ LIỆU TỔNG QUAN VÀ PHÂN BỔ HẠNG HỘI VIÊN
    -- =============================================================================================
    DECLARE @TongSoTaiKhoan INT = 0;
    DECLARE @TongDiemToanBo INT = 0;

    SELECT 
        @TongSoTaiKhoan = COUNT(tk.MaTK),
        @TongDiemToanBo = COALESCE(SUM(tk.DiemHienTai), 0)
    FROM dbo.TAI_KHOAN_LOYALTY tk WITH (NOLOCK)
    JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON tk.MaHV = hv.MaHV
    WHERE (@MaCN IS NULL OR hv.MaCN = @MaCN);

    -- KẾT QUẢ 1: TỔNG QUAN CHỈ SỐ HỘI VIÊN LOYALTY
    SELECT 
        @MaCN AS MaChiNhanh,
        COALESCE(cn.TenCN, N'Toàn hệ thống (12 chi nhánh)') AS PhamViThongKe,
        @TongSoTaiKhoan AS TongSoHoiVienLoyalty,
        @TongDiemToanBo AS TongDiemTichLuy,
        CAST(ROUND(@TongDiemToanBo * 1.0 / NULLIF(@TongSoTaiKhoan, 0), 1) AS DECIMAL(10,1)) AS DiemTrungBinhMoiHoiVien,
        SYSUTCDATETIME() AS ThoiDiemThongKeUTC
    FROM (SELECT 1 AS Dummy) x
    LEFT JOIN dbo.CHI_NHANH cn ON cn.MaCN = @MaCN;

    -- KẾT QUẢ 2: BẢNG PHÂN BỔ CHI TIẾT THEO TỪNG HẠNG (BR-CN16-01)
    -- Giữ đầy đủ tất cả các hạng hội viên trong danh mục HANG_HOI_VIEN
    SELECT 
        h.MaHang,
        h.TenHang,
        h.ChiTieuTu,
        h.ChiTieuDen,
        COUNT(tk.MaTK) AS SoLuongHoiVien,
        CAST(
            ROUND(
                COUNT(tk.MaTK) * 100.0 / NULLIF(@TongSoTaiKhoan, 0), 
                2
            ) AS DECIMAL(5,2)
        ) AS TyLePhanTram,
        COALESCE(SUM(tk.DiemHienTai), 0) AS TongDiemTichLuyHang,
        CAST(
            ROUND(
                COALESCE(SUM(tk.DiemHienTai), 0) * 1.0 / NULLIF(COUNT(tk.MaTK), 0), 
                1
            ) AS DECIMAL(10,1)
        ) AS DiemTrungBinhHang
    FROM dbo.HANG_HOI_VIEN h WITH (NOLOCK)
    LEFT JOIN (
        dbo.TAI_KHOAN_LOYALTY tk WITH (NOLOCK)
        JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON tk.MaHV = hv.MaHV
        AND (@MaCN IS NULL OR hv.MaCN = @MaCN)
    ) ON h.MaHang = tk.MaHang
    GROUP BY 
        h.MaHang,
        h.TenHang,
        h.ChiTieuTu,
        h.ChiTieuDen
    ORDER BY 
        h.ChiTieuTu ASC;
END;
GO
