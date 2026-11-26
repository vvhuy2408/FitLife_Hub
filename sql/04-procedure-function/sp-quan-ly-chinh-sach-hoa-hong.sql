USE FitLifeHubDB;
GO

/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    File: sql/04-procedure-function/sp-quan-ly-chinh-sach-hoa-hong.sql
    Đối tượng:
        1. dbo.sp_LapChinhSachHoaHong: Đề xuất hoặc ban hành chính sách hoa hồng PT.
        2. dbo.sp_PheDuyetChinhSachHoaHong: Ban Giám đốc phê duyệt, từ chối hoặc ngừng hiệu lực chính sách.
        3. dbo.sp_TraCuuChinhSachHoaHong: Tra cứu danh sách chính sách và kiểm tra kỳ hiệu lực.

    QUY TẮC NGHIỆP VỤ (BUSINESS RULES):
      - BR4-04 & BR-STAFF04: Mỗi chi nhánh áp dụng khung chính sách hoa hồng theo loại gói tập (LoaiGoi).
        Hoa hồng có thể quy định theo Đơn giá cố định (DonGia) hoặc Tỷ lệ phần trăm (TyLeHoaHong).
      - RB-ATT-07: Ngày hết hiệu lực phải lớn hơn hoặc bằng ngày có hiệu lực (NgayHetHieuLuc >= NgayHieuLuc).
      - RB-TUP-07: Chặn chồng lấn thời gian hiệu lực giữa các chính sách 'HieuLuc' cùng chi nhánh và loại gói
        (được trigger trg_CHINH_SACH_HOA_HONG_CheckOverlap bảo vệ tự động).
      - Phân quyền phạm vi chi nhánh / toàn chuỗi:
          + Quản lý chi nhánh (QuanLy): Chỉ được lập đề xuất cho chi nhánh do mình phụ trách.
            Trạng thái khởi tạo luôn là 'ChoDuyet'. Không được tự duyệt hoặc ban hành toàn chuỗi.
          + Ban Giám đốc (GiamDoc): Có thẩm quyền duyệt chính sách sang 'HieuLuc', hoặc trực tiếp ban hành
            chính sách cho một chi nhánh cụ thể hay áp dụng đồng loạt cho toàn bộ 12 chi nhánh (Toàn chuỗi).
====================================================================================================
*/

-- =================================================================================================
-- THỦ TỤC 1: LẬP HOẶC ĐỀ XUẤT CHÍNH SÁCH HOA HỒNG
-- =================================================================================================
CREATE OR ALTER PROCEDURE dbo.sp_LapChinhSachHoaHong
    @MaNV               INT,                    -- Mã nhân sự đề xuất/lập chính sách (bắt buộc)
    @MaCN               INT = NULL,             -- Chi nhánh áp dụng (NULL = Toàn chuỗi, chỉ dành cho Giám đốc)
    @LoaiGoi            NVARCHAR(50) = N'GoiPT',-- Loại gói áp dụng (mặc định 'GoiPT')
    @DonGia             DECIMAL(18,2) = NULL,   -- Đơn giá hoa hồng cố định mỗi buổi (VNĐ)
    @TyLeHoaHong        DECIMAL(5,2) = NULL,    -- Tỷ lệ hoa hồng (%) trên đơn giá gói trước voucher
    @NgayHieuLuc        DATE,                   -- Ngày bắt đầu có hiệu lực (bắt buộc)
    @NgayHetHieuLuc     DATE = NULL,            -- Ngày hết hiệu lực (NULL = vô thời hạn đến khi có quyết định mới)
    @BanHanhNgay        BIT = 0                 -- 1 = Kích hoạt 'HieuLuc' ngay (chỉ Giám đốc được phép)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- BƯỚC 1: KIỂM TRA THAM SỐ CƠ BẢN
    IF @MaNV IS NULL OR @NgayHieuLuc IS NULL
    BEGIN
        THROW 57000, N'Vui lòng cung cấp đầy đủ mã nhân sự (@MaNV) và ngày hiệu lực (@NgayHieuLuc).', 1;
    END;

    IF @DonGia IS NULL AND @TyLeHoaHong IS NULL
    BEGIN
        THROW 57020, N'Chính sách hoa hồng phải có ít nhất một trong hai: Đơn giá cố định (@DonGia) hoặc Tỷ lệ hoa hồng (@TyLeHoaHong).', 1;
    END;

    IF @DonGia IS NOT NULL AND @DonGia < 0
    BEGIN
        THROW 57021, N'Đơn giá hoa hồng không được là số âm.', 1;
    END;

    IF @TyLeHoaHong IS NOT NULL AND (@TyLeHoaHong <= 0 OR @TyLeHoaHong > 100)
    BEGIN
        THROW 57022, N'Tỷ lệ hoa hồng phải nằm trong khoảng từ trên 0% đến tối đa 100%.', 1;
    END;

    IF @NgayHetHieuLuc IS NOT NULL AND @NgayHetHieuLuc < @NgayHieuLuc
    BEGIN
        THROW 54002, N'[E4-02] Ngày hết hiệu lực chính sách hoa hồng không được nhỏ hơn ngày hiệu lực.', 1;
    END;

    -- BƯỚC 2: PHÂN QUYỀN VÀ XÁC ĐỊNH PHẠM VI (BR-REP02)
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
        THROW 57003, N'Nhân sự không có quyền quản lý chính sách hoa hồng (chỉ Giám đốc hoặc Quản lý chi nhánh).', 1;
    END;

    IF @TenCV = N'QuanLy'
    BEGIN
        IF @MaCN IS NULL
        BEGIN
            THROW 57004, N'Quản lý chi nhánh không có quyền đề xuất chính sách cho toàn chuỗi (@MaCN không được để trống).', 1;
        END;
        IF @MaCN <> @MaCN_HienTai
        BEGIN
            THROW 57005, N'Quản lý chi nhánh chỉ được đề xuất chính sách hoa hồng cho chi nhánh mình phụ trách.', 1;
        END;
        -- Quản lý đề xuất thì không được tự ban hành
        SET @BanHanhNgay = 0;
    END;

    DECLARE @TrangThaiKhoiTao NVARCHAR(20) = CASE WHEN @BanHanhNgay = 1 AND @TenCV = N'GiamDoc' THEN N'HieuLuc' ELSE N'ChoDuyet' END;

    -- BƯỚC 3: MỞ GIAO DỊCH VÀ ÁP DỤNG CHÍNH SÁCH
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Bảng tạm lưu các mã chính sách được tạo
        CREATE TABLE #KetQuaTao (
            MaChinhSach INT,
            MaCN INT,
            TenCN NVARCHAR(100)
        );

        IF @MaCN IS NOT NULL
        BEGIN
            -- Áp dụng cho một chi nhánh cụ thể
            IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
            BEGIN
                THROW 57006, N'Chi nhánh chỉ định không tồn tại trong hệ thống.', 1;
            END;

            INSERT INTO dbo.CHINH_SACH_HOA_HONG (
                MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai
            )
            OUTPUT inserted.MaChinhSach, inserted.MaCN, N'' INTO #KetQuaTao(MaChinhSach, MaCN, TenCN)
            VALUES (
                @MaCN, @LoaiGoi, @DonGia, @TyLeHoaHong, @NgayHieuLuc, @NgayHetHieuLuc, @MaNV, @TrangThaiKhoiTao
            );
        END
        ELSE
        BEGIN
            -- Ban Giám đốc ban hành áp dụng đồng loạt cho toàn chuỗi (12 chi nhánh)
            INSERT INTO dbo.CHINH_SACH_HOA_HONG (
                MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai
            )
            OUTPUT inserted.MaChinhSach, inserted.MaCN, N'' INTO #KetQuaTao(MaChinhSach, MaCN, TenCN)
            SELECT 
                cn.MaCN, @LoaiGoi, @DonGia, @TyLeHoaHong, @NgayHieuLuc, @NgayHetHieuLuc, @MaNV, @TrangThaiKhoiTao
            FROM dbo.CHI_NHANH cn WITH (NOLOCK)
            WHERE cn.TrangThai = N'HoatDong';
        END;

        COMMIT TRANSACTION;

        -- Cập nhật tên chi nhánh vào bảng tạm để trả về kết quả
        UPDATE k
        SET k.TenCN = cn.TenCN
        FROM #KetQuaTao k
        JOIN dbo.CHI_NHANH cn ON k.MaCN = cn.MaCN;

        SELECT 
            k.MaChinhSach,
            k.MaCN,
            k.TenCN,
            @LoaiGoi AS LoaiGoi,
            @DonGia AS DonGia,
            @TyLeHoaHong AS TyLeHoaHong,
            @NgayHieuLuc AS NgayHieuLuc,
            @NgayHetHieuLuc AS NgayHetHieuLuc,
            @TrangThaiKhoiTao AS TrangThai,
            @HoTenNV AS NguoiLap,
            CASE 
                WHEN @TrangThaiKhoiTao = N'HieuLuc' THEN N'Chính sách đã được Giám đốc ban hành chính thức có hiệu lực.'
                ELSE N'Đề xuất chính sách đã được ghi nhận, đang chờ Ban Giám đốc phê duyệt.'
            END AS ThongBao
        FROM #KetQuaTao k
        ORDER BY k.MaCN ASC;

        DROP TABLE #KetQuaTao;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- =================================================================================================
-- THỦ TỤC 2: PHÊ DUYỆT HOẶC ĐIỀU CHỈNH CHÍNH SÁCH HOA HỒNG (BAN GIÁM ĐỐC)
-- =================================================================================================
CREATE OR ALTER PROCEDURE dbo.sp_PheDuyetChinhSachHoaHong
    @MaNV_Duyet         INT,                    -- Mã nhân sự phê duyệt (phải là Ban Giám đốc)
    @MaChinhSach        INT,                    -- Mã chính sách cần phê duyệt/xử lý
    @HanhDong           NVARCHAR(20)            -- 'PheDuyet', 'TuChoi', 'NgungHieuLuc'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaNV_Duyet IS NULL OR @MaChinhSach IS NULL OR @HanhDong IS NULL
    BEGIN
        THROW 57000, N'Vui lòng cung cấp đầy đủ: @MaNV_Duyet, @MaChinhSach, @HanhDong.', 1;
    END;

    IF @HanhDong NOT IN (N'PheDuyet', N'TuChoi', N'NgungHieuLuc')
    BEGIN
        THROW 57023, N'Hành động không hợp lệ (chỉ chấp nhận: PheDuyet, TuChoi, NgungHieuLuc).', 1;
    END;

    -- Kiểm tra thẩm quyền người duyệt
    DECLARE @TenCVDuyet NVARCHAR(50);
    DECLARE @HoTenDuyet NVARCHAR(100);

    SELECT 
        @TenCVDuyet = cv.TenCV,
        @HoTenDuyet = ns.HoTen
    FROM dbo.NHAN_SU ns WITH (NOLOCK)
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
    WHERE ns.MaNV = @MaNV_Duyet;

    IF @TenCVDuyet IS NULL
    BEGIN
        THROW 57002, N'Mã nhân sự phê duyệt không tồn tại trong hệ thống.', 1;
    END;

    IF @TenCVDuyet <> N'GiamDoc'
    BEGIN
        THROW 54004, N'[E4-04] Chỉ Ban Giám đốc mới có thẩm quyền phê duyệt chính sách hoa hồng trên hệ thống.', 1;
    END;

    -- Kiểm tra chính sách cần duyệt
    DECLARE @TrangThaiHienTai NVARCHAR(20);
    DECLARE @NgayHieuLuc DATE;
    DECLARE @MaCN INT;
    DECLARE @LoaiGoi NVARCHAR(50);

    SELECT 
        @TrangThaiHienTai = TrangThai,
        @NgayHieuLuc = NgayHieuLuc,
        @MaCN = MaCN,
        @LoaiGoi = LoaiGoi
    FROM dbo.CHINH_SACH_HOA_HONG WITH (UPDLOCK, HOLDLOCK)
    WHERE MaChinhSach = @MaChinhSach;

    IF @TrangThaiHienTai IS NULL
    BEGIN
        THROW 57024, N'Mã chính sách hoa hồng không tồn tại trong hệ thống.', 1;
    END;

    DECLARE @HomNay DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @HanhDong = N'PheDuyet'
        BEGIN
            IF @TrangThaiHienTai = N'HieuLuc'
            BEGIN
                THROW 57025, N'Chính sách này hiện đã đang ở trạng thái có hiệu lực, không cần duyệt lại.', 1;
            END;

            -- Trigger trg_CHINH_SACH_HOA_HONG_CheckOverlap sẽ tự động bắt lỗi nếu bị trùng lấn thời gian
            UPDATE dbo.CHINH_SACH_HOA_HONG
            SET 
                TrangThai = N'HieuLuc',
                MaNV_Duyet = @MaNV_Duyet
            WHERE MaChinhSach = @MaChinhSach;
        END
        ELSE IF @HanhDong = N'TuChoi'
        BEGIN
            UPDATE dbo.CHINH_SACH_HOA_HONG
            SET 
                TrangThai = N'TuChoi',
                MaNV_Duyet = @MaNV_Duyet
            WHERE MaChinhSach = @MaChinhSach;
        END
        ELSE IF @HanhDong = N'NgungHieuLuc'
        BEGIN
            -- Đóng ngày hết hiệu lực về hôm nay hoặc ngày hôm trước để ngừng áp dụng
            DECLARE @NgayDong DATE = CASE WHEN @HomNay >= @NgayHieuLuc THEN @HomNay ELSE @NgayHieuLuc END;

            UPDATE dbo.CHINH_SACH_HOA_HONG
            SET 
                TrangThai = N'HetHieuLuc',
                NgayHetHieuLuc = @NgayDong,
                MaNV_Duyet = @MaNV_Duyet
            WHERE MaChinhSach = @MaChinhSach;
        END;

        COMMIT TRANSACTION;

        SELECT 
            cs.MaChinhSach,
            cs.MaCN,
            cn.TenCN AS TenChiNhanh,
            cs.LoaiGoi,
            cs.DonGia,
            cs.TyLeHoaHong,
            cs.NgayHieuLuc,
            cs.NgayHetHieuLuc,
            cs.TrangThai,
            @HoTenDuyet AS NguoiDuyet,
            CONCAT(N'Xử lý chính sách hoa hồng thành công: ', @HanhDong) AS ThongBao
        FROM dbo.CHINH_SACH_HOA_HONG cs WITH (NOLOCK)
        JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON cs.MaCN = cn.MaCN
        WHERE cs.MaChinhSach = @MaChinhSach;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- =================================================================================================
-- THỦ TỤC 3: TRA CỨU CHÍNH SÁCH HOA HỒNG & KIỂM TRA KỲ HIỆU LỰC
-- =================================================================================================
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuChinhSachHoaHong
    @MaNV               INT,                    -- Mã nhân sự yêu cầu tra cứu (bắt buộc)
    @MaCN               INT = NULL,             -- Chi nhánh lọc (NULL: toàn chuỗi cho Giám đốc)
    @LoaiGoi            NVARCHAR(50) = NULL,    -- Lọc theo loại gói (NULL = tất cả)
    @NgayKhaoSat        DATE = NULL,            -- Ngày khảo sát hiệu lực (NULL = hôm nay)
    @TrangThai          NVARCHAR(20) = NULL     -- 'HieuLuc', 'ChoDuyet', 'TuChoi', 'HetHieuLuc', NULL = tất cả
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaNV IS NULL
    BEGIN
        THROW 57000, N'Vui lòng cung cấp mã nhân sự tra cứu (@MaNV).', 1;
    END;

    -- Xác thực và phân quyền
    DECLARE @TenCV NVARCHAR(50);
    DECLARE @MaCN_HienTai INT;

    SELECT 
        @TenCV = cv.TenCV,
        @MaCN_HienTai = ns.MaCN_HienTai
    FROM dbo.NHAN_SU ns WITH (NOLOCK)
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
    WHERE ns.MaNV = @MaNV;

    IF @TenCV IS NULL
    BEGIN
        THROW 57002, N'Mã nhân sự yêu cầu (@MaNV) không tồn tại trong hệ thống.', 1;
    END;

    IF @TenCV NOT IN (N'GiamDoc', N'QuanLy', N'PT')
    BEGIN
        THROW 57003, N'Nhân sự không có quyền tra cứu chính sách hoa hồng.', 1;
    END;

    IF @TenCV = N'QuanLy'
    BEGIN
        IF @MaCN IS NULL
        BEGIN
            THROW 57004, N'Quản lý chi nhánh không có quyền tra cứu chính sách hoa hồng toàn chuỗi.', 1;
        END;
        IF @MaCN <> @MaCN_HienTai
        BEGIN
            THROW 57005, N'Quản lý chi nhánh chỉ được xem chính sách hoa hồng của chi nhánh mình phụ trách.', 1;
        END;
    END;

    IF @TenCV = N'PT'
    BEGIN
        -- PT chỉ được xem chính sách của chi nhánh mình đang công tác
        SET @MaCN = @MaCN_HienTai;
    END;

    IF @NgayKhaoSat IS NULL
    BEGIN
        SET @NgayKhaoSat = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
    END;

    -- TRẢ VỀ DANH SÁCH CHÍNH SÁCH HOA HỒNG
    SELECT 
        cs.MaChinhSach,
        cs.MaCN AS MaChiNhanh,
        cn.TenCN AS TenChiNhanh,
        cs.LoaiGoi,
        cs.DonGia AS DonGiaHoaHong,
        cs.TyLeHoaHong AS TyLeHoaHongPhanTram,
        cs.NgayHieuLuc,
        cs.NgayHetHieuLuc,
        cs.TrangThai,
        cs.MaNV_Duyet,
        nsDuyet.HoTen AS HoTenNguoiDuyet,
        -- Kiểm tra kỳ hiệu lực tại ngày khảo sát
        CASE 
            WHEN cs.TrangThai = N'HieuLuc' 
             AND cs.NgayHieuLuc <= @NgayKhaoSat 
             AND (cs.NgayHetHieuLuc IS NULL OR cs.NgayHetHieuLuc >= @NgayKhaoSat) 
            THEN N'Đang có hiệu lực áp dụng'
            WHEN cs.TrangThai = N'HieuLuc' AND cs.NgayHieuLuc > @NgayKhaoSat 
            THEN N'Chưa đến ngày hiệu lực'
            WHEN cs.TrangThai = N'HieuLuc' AND cs.NgayHetHieuLuc < @NgayKhaoSat 
            THEN N'Đã hết hiệu lực'
            WHEN cs.TrangThai = N'ChoDuyet' 
            THEN N'Đang chờ Giám đốc duyệt'
            WHEN cs.TrangThai = N'TuChoi' 
            THEN N'Đã bị từ chối'
            ELSE cs.TrangThai
        END AS TinhTrangHieuLucKhaoSat,
        CASE 
            WHEN cs.DonGia IS NOT NULL THEN N'Đơn giá cố định'
            ELSE N'Theo tỷ lệ gói (' + CAST(cs.TyLeHoaHong AS NVARCHAR(10)) + N'%)'
        END AS HinhThucHoaHong
    FROM dbo.CHINH_SACH_HOA_HONG cs WITH (NOLOCK)
    JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON cs.MaCN = cn.MaCN
    LEFT JOIN dbo.NHAN_SU nsDuyet WITH (NOLOCK) ON cs.MaNV_Duyet = nsDuyet.MaNV
    WHERE (@MaCN IS NULL OR cs.MaCN = @MaCN)
      AND (@LoaiGoi IS NULL OR cs.LoaiGoi = @LoaiGoi)
      AND (@TrangThai IS NULL OR cs.TrangThai = @TrangThai)
    ORDER BY 
        cs.MaCN ASC,
        cs.LoaiGoi ASC,
        cs.NgayHieuLuc DESC;
END;
GO
