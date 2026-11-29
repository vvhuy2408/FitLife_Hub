USE FitLifeHubDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DieuChuyenNhanSu
    @MaNV               INT,            -- Mã nhân sự cần điều chuyển (PK trong NHAN_SU)
    @MaCN_Moi           INT,            -- Mã chi nhánh tiếp nhận công tác mới
    @NgayBatDau_Moi     DATE,           -- Ngày bắt đầu làm việc tại chi nhánh mới
    @MaNV_Duyet         INT             -- Mã nhân sự phê duyệt quyết định (Ban Giám đốc hoặc Quản lý có thẩm quyền)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- BƯỚC 1: KIỂM TRA ĐẦU VÀO CƠ BẢN
    IF @MaNV IS NULL OR @MaCN_Moi IS NULL OR @NgayBatDau_Moi IS NULL OR @MaNV_Duyet IS NULL
    BEGIN
        THROW 54000, N'Vui lòng cung cấp đầy đủ các tham số: @MaNV, @MaCN_Moi, @NgayBatDau_Moi, @MaNV_Duyet.', 1;
    END;

    -- BƯỚC 2: MỞ GIAO DỊCH VÀ KIỂM SOÁT ĐỒNG THỜI (CONCURRENCY CONTROL)
    -- Sử dụng khóa UPDLOCK, HOLDLOCK để ngăn ngừa Lost Update và hiện tượng đọc bóng ma (Phantom Read).
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Đồng bộ thứ tự khóa với sp_DatLichHenSpa: KTV trước NHAN_SU/công tác.
        -- Khóa giữ đến hết giao dịch, tránh vòng chờ công tác -> KTV -> công tác.
        -- Nhân sự không phải KTV không có dòng cần khóa ở bảng này.
        DECLARE @MaKTV_Khoa INT;
        SELECT @MaKTV_Khoa = MaKTV
        FROM dbo.KY_THUAT_VIEN WITH (UPDLOCK, HOLDLOCK)
        WHERE MaKTV = @MaNV;

        -- 2.1. Kiểm tra nhân sự cần điều chuyển có tồn tại trong hệ thống hay không
        DECLARE @HoTenNV NVARCHAR(100);
        DECLARE @MaCN_HienTai INT;

        SELECT 
            @HoTenNV = HoTen,
            @MaCN_HienTai = MaCN_HienTai
        FROM dbo.NHAN_SU WITH (UPDLOCK, HOLDLOCK)
        WHERE MaNV = @MaNV;

        IF @HoTenNV IS NULL
        BEGIN
            THROW 54003, N'[E4-03] Mã nhân sự cần điều chuyển (@MaNV) không tồn tại trong hệ thống.', 1;
        END;

        -- 2.2. Kiểm tra nhân sự phê duyệt quyết định: không tự duyệt và phải có thẩm quyền (Giám đốc / Quản lý)
        IF @MaNV_Duyet = @MaNV
        BEGIN
            THROW 54008, N'Người duyệt điều chuyển (@MaNV_Duyet) không được trùng với nhân sự cần điều chuyển.', 1;
        END;

        DECLARE @TenCVDuyet NVARCHAR(50);
        SELECT @TenCVDuyet = cv.TenCV
        FROM dbo.NHAN_SU ns WITH (NOLOCK)
        JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
        WHERE ns.MaNV = @MaNV_Duyet;

        IF @TenCVDuyet IS NULL
        BEGIN
            THROW 54004, N'[E4-04] Người duyệt điều chuyển (@MaNV_Duyet) không tồn tại trong hệ thống.', 1;
        END;

        IF @TenCVDuyet NOT IN (N'GiamDoc', N'QuanLy')
        BEGIN
            THROW 54004, N'[E4-04] Người duyệt điều chuyển (@MaNV_Duyet) không đủ thẩm quyền (chỉ Giám đốc hoặc Quản lý chi nhánh mới có quyền phê duyệt).', 1;
        END;

        -- 2.3. Kiểm tra chi nhánh tiếp nhận mới có tồn tại và đang hoạt động hay không
        DECLARE @TenCN_Moi NVARCHAR(100);
        DECLARE @TrangThaiCN_Moi NVARCHAR(20);

        SELECT 
            @TenCN_Moi = TenCN,
            @TrangThaiCN_Moi = TrangThai
        FROM dbo.CHI_NHANH WITH (NOLOCK)
        WHERE MaCN = @MaCN_Moi;

        IF @TenCN_Moi IS NULL OR @TrangThaiCN_Moi <> N'HoatDong'
        BEGIN
            THROW 54005, N'Chi nhánh tiếp nhận mới không tồn tại hoặc hiện không hoạt động.', 1;
        END;

        -- 2.4. Kiểm tra điều chuyển trùng chi nhánh hiện tại
        IF @MaCN_Moi = @MaCN_HienTai
        BEGIN
            THROW 54006, N'Nhân sự hiện tại đã đang công tác tại chi nhánh này, không thể điều chuyển tới cùng cơ sở.', 1;
        END;

        -- BƯỚC 3: XỬ LÝ LỊCH SỬ ĐIỀU CHUYỂN HIỆN TẠI VÀ CHỐNG CHỒNG LẤN MỐC THỜI GIAN
        DECLARE @MaDieuChuyenCu INT = NULL;
        DECLARE @MaCN_Cu INT = NULL;
        DECLARE @TenCN_Cu NVARCHAR(100) = NULL;
        DECLARE @NgayBatDau_Cu DATE = NULL;

        -- Tìm bản ghi điều chuyển đang mở hiện tại của nhân sự
        SELECT 
            @MaDieuChuyenCu = dc.MaDieuChuyen,
            @MaCN_Cu = dc.MaCN,
            @TenCN_Cu = cn.TenCN,
            @NgayBatDau_Cu = dc.NgayBatDau
        FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON dc.MaCN = cn.MaCN
        WHERE dc.MaNV = @MaNV AND dc.NgayKetThuc IS NULL;

        -- Nếu có bản ghi đang mở:
        IF @MaDieuChuyenCu IS NOT NULL
        BEGIN
            -- Kiểm tra mốc thời gian: Ngày bắt đầu mới phải sau ngày bắt đầu cũ ít nhất 1 ngày
            IF @NgayBatDau_Moi <= @NgayBatDau_Cu
            BEGIN
                THROW 54001, N'[E4-01] Khoảng thời gian công tác bị chồng lấn với quyết định điều chuyển khác (Ngày bắt đầu mới phải lớn hơn ngày bắt đầu của đợt công tác hiện tại).', 1;
            END;

            -- Đóng bản ghi công tác cũ: NgayKetThuc = NgayBatDau_Moi - 1 ngày
            DECLARE @NgayKetThuc_Cu DATE = DATEADD(DAY, -1, @NgayBatDau_Moi);

            -- Kiểm tra logic NgayKetThuc >= NgayBatDau (RC4-02, E4-02)
            IF @NgayKetThuc_Cu < @NgayBatDau_Cu
            BEGIN
                THROW 54002, N'[E4-02] Ngày kết thúc điều chuyển không được nhỏ hơn ngày bắt đầu.', 1;
            END;
        END
        ELSE
        BEGIN
            -- Trường hợp nhân sự chưa có bản ghi mở nào (mới tạo hồ sơ)
            -- Kiểm tra xem có bản ghi đã đóng nào trong quá khứ bị chồng lấn không
            IF EXISTS (
                SELECT 1 
                FROM dbo.LICH_SU_DIEU_CHUYEN WITH (UPDLOCK, HOLDLOCK)
                WHERE MaNV = @MaNV 
                  AND @NgayBatDau_Moi <= COALESCE(NgayKetThuc, '9999-12-31')
                  AND NgayBatDau <= @NgayBatDau_Moi
            )
            BEGIN
                THROW 54001, N'[E4-01] Khoảng thời gian công tác bị chồng lấn với quyết định điều chuyển khác trong quá khứ.', 1;
            END;
        END;

        -- Kiểm tra thêm trường hợp có bản ghi trong tương lai xa hơn đã lên lịch trước
        IF EXISTS (
            SELECT 1
            FROM dbo.LICH_SU_DIEU_CHUYEN WITH (UPDLOCK, HOLDLOCK)
            WHERE MaNV = @MaNV
              AND NgayBatDau >= @NgayBatDau_Moi
              AND MaDieuChuyen <> ISNULL(@MaDieuChuyenCu, -1)
        )
        BEGIN
            THROW 54001, N'[E4-01] Khoảng thời gian công tác bị chồng lấn với quyết định điều chuyển trong tương lai.', 1;
        END;

        -- BƯỚC 4: HLV chỉ được có lịch hẹn PT tại chi nhánh mà mình đang công tác hợp lệ vào ngày tập.
        DECLARE @SoLichPTXungDot INT = 0;

        SELECT @SoLichPTXungDot = COUNT(*)
        FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHLV = @MaNV
          AND TrangThai = N'DaDat'
          AND (
              -- Lịch hẹn từ ngày bắt đầu mới trở đi nhưng đặt ở chi nhánh khác chi nhánh mới
              (NgayTap >= @NgayBatDau_Moi AND MaCN <> @MaCN_Moi)
              -- Hoặc lịch hẹn trước ngày bắt đầu mới nhưng đặt ở chi nhánh khác chi nhánh cũ
              OR (@NgayBatDau_Cu IS NOT NULL AND NgayTap < @NgayBatDau_Moi AND MaCN <> @MaCN_Cu)
          );

        IF @SoLichPTXungDot > 0
        BEGIN
            THROW 54007, N'[E4-05] Không thể điều chuyển: Tồn tại lịch hẹn PT sắp tới bị xung đột chi nhánh theo quy tắc RB-REL-03. Vui lòng hủy hoặc dời lịch hẹn trước khi điều chuyển.', 1;
        END;

        -- BƯỚC 5: THỰC HIỆN CẬP NHẬT KỲ CŨ, MỞ KỲ MỚI VÀ ĐỒNG BỘ CHI NHÁNH HIỆN TẠI TRONG GIAO DỊCH
        -- 5.1. Đóng bản ghi công tác cũ
        IF @MaDieuChuyenCu IS NOT NULL
        BEGIN
            UPDATE dbo.LICH_SU_DIEU_CHUYEN
            SET NgayKetThuc = @NgayKetThuc_Cu
            WHERE MaDieuChuyen = @MaDieuChuyenCu;
        END;

        -- 5.2. Mở bản ghi điều chuyển mới tại chi nhánh tiếp nhận
        INSERT INTO dbo.LICH_SU_DIEU_CHUYEN
        (
            MaNV,
            MaCN,
            NgayBatDau,
            NgayKetThuc,
            MaNV_Duyet
        )
        VALUES
        (
            @MaNV,
            @MaCN_Moi,
            @NgayBatDau_Moi,
            NULL, -- Mở bản ghi hiện tại
            @MaNV_Duyet
        );

        DECLARE @MaDieuChuyenMoi INT = SCOPE_IDENTITY();

        -- 5.3. Cập nhật tức thời cột phi chuẩn hóa MaCN_HienTai trong bảng NHAN_SU
        UPDATE dbo.NHAN_SU
        SET MaCN_HienTai = @MaCN_Moi
        WHERE MaNV = @MaNV;

        -- Xác nhận giao dịch
        COMMIT TRANSACTION;

        -- BƯỚC 6: TRẢ VỀ KẾT QUẢ ĐIỀU CHUYỂN THÀNH CÔNG
        SELECT 
            @MaDieuChuyenMoi AS MaDieuChuyenMoi,
            @MaNV AS MaNV,
            @HoTenNV AS HoTenNhanVien,
            ISNULL(@MaCN_Cu, @MaCN_HienTai) AS MaCN_Cu,
            ISNULL(@TenCN_Cu, N'(Chưa có lịch sử)') AS TenCN_Cu,
            @MaCN_Moi AS MaCN_Moi,
            @TenCN_Moi AS TenCN_Moi,
            @NgayBatDau_Moi AS NgayBatDau_Moi,
            CASE 
                WHEN @MaDieuChuyenCu IS NOT NULL THEN DATEADD(DAY, -1, @NgayBatDau_Moi)
                ELSE NULL 
            END AS NgayKetThuc_Cu,
            @MaNV_Duyet AS MaNV_Duyet,
            N'Điều chuyển nhân sự thành công. Đã đóng kỳ cũ, mở kỳ mới và đồng bộ MaCN_HienTai.' AS ThongBao;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

