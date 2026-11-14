/*
    Task 7 — Vỹ: BR-PT06, BR-SES01/03–06, RB-REL-10/14.
    SQL Server 2022. Cài sau schema/FK và các thủ tục Task 6.
    Điểm gọi tin cậy lấy MaHLV từ danh tính đã xác thực; tham số không tự xác thực.
    Khóa cùng thứ tự MaDK → lịch như đặt/hủy. Gọi ngoài transaction của bên gọi.
    Giá nguồn: đúng một dòng hóa đơn (MaHD, MaGoi), trước voucher.
    Không cập nhật lại lịch sử hoa hồng; mọi thay đổi hoàn thành cùng transaction.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_HoanThanhBuoiPT
    @MaHLV INT,
    @MaLichHen INT,
    @NoiDungTap NVARCHAR(500) = NULL,
    @GhiChuTienDo NVARCHAR(500) = NULL,
    @MaBuoiTap INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @MaBuoiTap = NULL;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Hoàn thành buổi PT cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaHLV IS NULL OR @MaHLV <= 0 OR @MaLichHen IS NULL OR @MaLichHen <= 0
        THROW 58000, N'Cần mã PT và mã lịch hẹn hợp lệ để hoàn thành buổi.', 1;

    DECLARE @MaDKBanDau INT, @MaDKSau INT, @MaHV INT, @MaHVLich INT,
        @MaHLLich INT, @MaCN INT, @MaCNLich INT, @MaGoi INT, @MaHD INT,
        @Tong INT, @ConLai INT, @DinhMuc INT, @NgayBatDau DATE, @NgayTap DATE,
        @NgayHetHan DATE, @TrangThaiDK NVARCHAR(20), @TrangThaiLich NVARCHAR(20),
        @LoaiGoi NVARCHAR(50), @ThoiDiemHuy DATETIME2(0);
    DECLARE @SoDaDat BIGINT, @SoCongTac BIGINT, @SoCongTacDungCN BIGINT,
        @SoChinhSach BIGINT, @SoChinhSachDung BIGINT, @SoDongGia BIGINT,
        @Gia DECIMAL(18,0), @ThuTu INT, @SoTien DECIMAL(18,0),
        @LuyKeTruoc DECIMAL(38,0), @LuyKeSau DECIMAL(38,0),
        @TuSoTruoc DECIMAL(38,0), @TuSoSau DECIMAL(38,0), @MauSo DECIMAL(38,0),
        @DuTruoc DECIMAL(38,0), @DuSau DECIMAL(38,0), @GhiNhanUTC DATETIME2(0);

    -- Chỉ dò liên kết; đọc lại sau khi có khóa đăng ký, không đảo thứ tự khóa.
    SELECT @MaDKBanDau = MaDK
    FROM dbo.LICH_HEN_PT WITH (READCOMMITTEDLOCK) WHERE MaLichHen = @MaLichHen;
    IF @MaDKBanDau IS NULL THROW 58001, N'Lịch PT không tồn tại.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaHV = MaHV, @MaCN = MaCN, @MaGoi = MaGoi, @MaHD = MaHD,
            @Tong = SoBuoiTong, @ConLai = SoBuoiConLai, @TrangThaiDK = TrangThai,
            @NgayBatDau = NgayBatDau, @NgayHetHan = NgayHetHan
        FROM dbo.DANG_KY_GOI WITH (UPDLOCK, HOLDLOCK) WHERE MaDK = @MaDKBanDau;
        IF @MaHV IS NULL THROW 58002, N'Đăng ký nguồn của lịch không tồn tại.', 1;

        SELECT @MaDKSau = MaDK, @MaHVLich = MaHV, @MaHLLich = MaHLV,
            @MaCNLich = MaCN, @NgayTap = NgayTap, @TrangThaiLich = TrangThai,
            @ThoiDiemHuy = ThoiDiemHuy
        FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK) WHERE MaLichHen = @MaLichHen;
        IF @MaDKSau IS NULL THROW 58001, N'Lịch PT không còn tồn tại.', 1;
        IF @MaDKSau <> @MaDKBanDau
            THROW 58002, N'Đăng ký của lịch đã đổi; tải lại lịch trước khi gửi yêu cầu.', 1;
        IF @MaHLLich <> @MaHLV
            THROW 58003, N'PT chỉ được hoàn thành lịch do chính mình phụ trách.', 1;
        IF @TrangThaiLich <> N'DaDat'
            THROW 58004, N'Chỉ lịch DaDat được hoàn thành; lịch hủy hoặc hoàn thành không được xác nhận lại.', 1;
        IF @MaHVLich <> @MaHV OR @MaCN IS NULL OR @MaCNLich <> @MaCN
            OR @ThoiDiemHuy IS NOT NULL
            THROW 58005, N'Lịch không khớp hội viên, chi nhánh hoặc trạng thái đăng ký nguồn.', 1;

        SELECT @LoaiGoi = LoaiGoi, @DinhMuc = SoBuoiPT
        FROM dbo.GOI_DICH_VU WITH (HOLDLOCK) WHERE MaGoi = @MaGoi;
        IF @LoaiGoi IS NULL OR @LoaiGoi <> N'GoiPT' OR @Tong IS NULL OR @Tong <= 0
            OR @ConLai IS NULL OR @ConLai <= 0 OR @ConLai > @Tong
            OR @DinhMuc IS NULL OR @DinhMuc <> @Tong OR @NgayHetHan IS NOT NULL
            OR @TrangThaiDK <> N'DangHoatDong' OR @NgayBatDau > @NgayTap
            THROW 58006, N'Đăng ký PT phải hoạt động, đúng quyền lợi và còn buổi để hoàn thành lịch.', 1;
        SELECT @SoDaDat = COUNT_BIG(*)
        FROM dbo.LICH_HEN_PT WITH (READCOMMITTEDLOCK)
        WHERE MaDK = @MaDKBanDau AND TrangThai = N'DaDat';
        IF @SoDaDat > @ConLai
            THROW 58007, N'Số lịch đang giữ chỗ vượt số buổi còn lại; cần đối soát đăng ký trước.', 1;
        IF EXISTS (SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP WITH (HOLDLOCK) WHERE MaLichHen = @MaLichHen)
            THROW 58008, N'Lịch DaDat đã có chi tiết buổi tập; cần đối soát dữ liệu trước.', 1;

        -- Theo lịch sử tại ngày tập; không dùng chi nhánh hiện tại của PT.
        SELECT @SoCongTac = COUNT_BIG(*),
            @SoCongTacDungCN = COALESCE(SUM(CONVERT(BIGINT, CASE WHEN MaCN = @MaCNLich THEN 1 ELSE 0 END)), 0)
        FROM dbo.LICH_SU_DIEU_CHUYEN WITH (HOLDLOCK)
        WHERE MaNV = @MaHLV AND NgayBatDau <= @NgayTap
            AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayTap);
        IF @SoCongTac <> 1 OR @SoCongTacDungCN <> 1
            THROW 58009, N'PT phải có đúng một kỳ công tác đúng chi nhánh tại ngày tập.', 1;

        -- Đếm mọi kỳ trùng ngày trước khi xét giá trị; không chọn một kỳ tùy ý.
        SELECT @SoChinhSach = COUNT_BIG(*),
            @SoChinhSachDung = COALESCE(SUM(CONVERT(BIGINT,
                CASE WHEN TyLeHoaHong = 10 AND DonGia IS NULL AND TrangThai = N'HieuLuc'
                    THEN 1 ELSE 0 END)), 0)
        FROM dbo.CHINH_SACH_HOA_HONG WITH (HOLDLOCK)
        WHERE MaCN = @MaCNLich AND LoaiGoi = N'GoiPT' AND NgayHieuLuc <= @NgayTap
            AND (NgayHetHieuLuc IS NULL OR NgayHetHieuLuc >= @NgayTap);
        IF @SoChinhSach <> 1 OR @SoChinhSachDung <> 1
            THROW 58010, N'Cần đúng một chính sách PT hiệu lực tại ngày tập, tỷ lệ 10% và không có đơn giá cố định.', 1;

        -- Gia hạn PT giữ chi nhánh đăng ký cũ, còn hóa đơn online thuộc chi nhánh
        -- hồ sơ hội viên. Nguồn giá phải đúng hóa đơn/hội viên/gói, không suy
        -- chi nhánh tập từ chi nhánh ghi nhận doanh thu của hóa đơn.
        IF NOT EXISTS (SELECT 1 FROM dbo.HOA_DON WITH (HOLDLOCK)
            WHERE MaHD = @MaHD AND MaHV = @MaHV)
            THROW 58011, N'Hóa đơn nguồn phải thuộc đúng hội viên của đăng ký PT.', 1;
        SELECT @SoDongGia = COUNT_BIG(*)
        FROM dbo.CHI_TIET_HOA_DON WITH (HOLDLOCK)
        WHERE MaHD = @MaHD AND MaGoi = @MaGoi;
        IF @SoDongGia <> 1
            THROW 58011, N'Cần đúng một dòng hóa đơn theo MaHD/MaGoi để xác định giá gói lúc bán.', 1;
        SELECT @Gia = DonGia
        FROM dbo.CHI_TIET_HOA_DON WITH (HOLDLOCK)
        WHERE MaHD = @MaHD AND MaGoi = @MaGoi AND MaSP IS NULL AND SoLuong > 0;
        IF @Gia IS NULL OR @Gia < 0
            THROW 58011, N'Dòng hóa đơn nguồn có giá hoặc loại dòng không hợp lệ.', 1;

        SET @ThuTu = @Tong - @ConLai + 1;
        SET @MauSo = CONVERT(DECIMAL(38,0), @Tong) * 10;
        SET @TuSoTruoc = CONVERT(DECIMAL(38,0), @Gia) * (@ThuTu - 1);
        SET @TuSoSau = CONVERT(DECIMAL(38,0), @Gia) * @ThuTu;
        -- R(p*k/(10*n)): chia phần nguyên và xét phần dư để không làm tròn
        -- sớm khi DECIMAL bị giảm scale trong phép chia. Giá không âm.
        SET @DuTruoc = @TuSoTruoc % @MauSo;
        SET @DuSau = @TuSoSau % @MauSo;
        SET @LuyKeTruoc = (@TuSoTruoc - @DuTruoc) / @MauSo
            + CASE WHEN @DuTruoc * 2 >= @MauSo THEN 1 ELSE 0 END;
        SET @LuyKeSau = (@TuSoSau - @DuSau) / @MauSo
            + CASE WHEN @DuSau * 2 >= @MauSo THEN 1 ELSE 0 END;
        SET @SoTien = CONVERT(DECIMAL(18,0), @LuyKeSau - @LuyKeTruoc);
        SET @GhiNhanUTC = DATETRUNC(SECOND, SYSUTCDATETIME());

        UPDATE dbo.LICH_HEN_PT SET TrangThai = N'HoanThanh'
        WHERE MaLichHen = @MaLichHen;
        INSERT dbo.CHI_TIET_BUOI_TAP (MaLichHen, ThoiDiemHoanThanh, NoiDungTap, GhiChuTienDo)
        VALUES (@MaLichHen, @GhiNhanUTC, @NoiDungTap, @GhiChuTienDo);
        SET @MaBuoiTap = CONVERT(INT, SCOPE_IDENTITY());
        -- BR-PKG04: dùng hết quyền lợi thì đóng đăng ký, giữ lịch sử đã ghi.
        UPDATE dbo.DANG_KY_GOI
        SET SoBuoiConLai = SoBuoiConLai - 1,
            TrangThai = CASE WHEN SoBuoiConLai = 1 THEN N'HetHan' ELSE TrangThai END
        WHERE MaDK = @MaDKBanDau;
        INSERT dbo.HOA_HONG_BUOI_TAP (MaBuoiTap, MaHLV, MaCN, SoTienHoaHong, ThoiGianGhiNhan)
        VALUES (@MaBuoiTap, @MaHLV, @MaCNLich, @SoTien, @GhiNhanUTC);

        COMMIT TRANSACTION;
        SELECT @MaBuoiTap AS MaBuoiTap, @MaLichHen AS MaLichHen,
            N'HoanThanh' AS TrangThai, @MaDKBanDau AS MaDK,
            @ConLai - 1 AS SoBuoiConLai, @ThuTu AS ThuTuHoanThanh,
            @SoTien AS SoTienHoaHong, @GhiNhanUTC AS ThoiDiemHoanThanhUTC;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @MaBuoiTap = NULL;
        IF ERROR_NUMBER() IN (2601, 2627)
            THROW 58012, N'Buổi tập hoặc hoa hồng đã được ghi bởi yêu cầu khác; tải lại trạng thái.', 1;
        THROW;
    END CATCH;
END;
GO

-- Bổ sung/sửa giáo án sau hoàn thành; không gọi lại đường trừ buổi/ghi hoa hồng.
CREATE OR ALTER PROCEDURE dbo.sp_CapNhatTienDoBuoiPT
    @MaHLV INT,
    @MaBuoiTap INT,
    @NoiDungTap NVARCHAR(500) = NULL,
    @GhiChuTienDo NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Cập nhật tiến độ cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    DECLARE @MaLichHen INT, @MaDKBanDau INT, @MaDKSau INT,
        @PT INT, @TrangThai NVARCHAR(20), @DKKhoa INT;
    IF @MaHLV IS NULL OR @MaHLV <= 0 OR @MaBuoiTap IS NULL OR @MaBuoiTap <= 0
        THROW 58030, N'Cần mã PT và mã buổi tập hợp lệ để cập nhật tiến độ.', 1;
    SELECT @MaLichHen = bt.MaLichHen, @MaDKBanDau = lh.MaDK
    FROM dbo.CHI_TIET_BUOI_TAP bt WITH (READCOMMITTEDLOCK)
    JOIN dbo.LICH_HEN_PT lh WITH (READCOMMITTEDLOCK) ON lh.MaLichHen = bt.MaLichHen
    WHERE bt.MaBuoiTap = @MaBuoiTap;
    IF @MaLichHen IS NULL THROW 58031, N'Buổi tập không tồn tại.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT @DKKhoa = MaDK FROM dbo.DANG_KY_GOI WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDKBanDau;
        SELECT @MaDKSau = MaDK, @PT = MaHLV, @TrangThai = TrangThai
        FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK) WHERE MaLichHen = @MaLichHen;
        IF @DKKhoa IS NULL OR @MaDKSau IS NULL OR @MaDKSau <> @MaDKBanDau
            THROW 58032, N'Liên kết buổi tập đã thay đổi; tải lại dữ liệu.', 1;
        IF @PT <> @MaHLV THROW 58033, N'PT chỉ được cập nhật tiến độ buổi do mình phụ trách.', 1;
        IF @TrangThai <> N'HoanThanh'
            THROW 58034, N'Chỉ được cập nhật tiến độ của buổi đã hoàn thành.', 1;
        UPDATE dbo.CHI_TIET_BUOI_TAP
        SET NoiDungTap = @NoiDungTap, GhiChuTienDo = @GhiChuTienDo
        WHERE MaBuoiTap = @MaBuoiTap AND MaLichHen = @MaLichHen;
        IF @@ROWCOUNT <> 1 THROW 58032, N'Buổi tập đã thay đổi; tải lại dữ liệu.', 1;
        COMMIT TRANSACTION;
        SELECT @MaBuoiTap AS MaBuoiTap, @MaLichHen AS MaLichHen,
            @NoiDungTap AS NoiDungTap, @GhiChuTienDo AS GhiChuTienDo;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
