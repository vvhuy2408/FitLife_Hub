:ON ERROR EXIT
-- FitLife Hub: Thủ tục, hàm và kiểu bảng nghiệp vụ. SQL Server 2022, UTF-8.
USE [$(TenCsdl)];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO
IF DB_ID() <= 4 OR NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'FitLifeGoiBanGiao' AND value=N'20261208')
 THROW 61001,N'Chọn đúng CSDL đã cài bằng file 01 của bộ bàn giao.',1;
GO
-- Bên gọi chịu trách nhiệm xác thực hội viên/nhân sự, xác nhận thanh toán và COMMIT/ROLLBACK.
CREATE OR ALTER PROCEDURE dbo.sp_TaoDangKyGoi
    @MaHD INT,
    @MaDKGiaHan INT = NULL,
    @SoDangKyTao INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @SoDangKyTao = 0;

    IF XACT_STATE() <> 1
        THROW 52600, N'Cần transaction thanh toán còn hiệu lực.', 1;

    DECLARE @MaHV INT, @MaCNHoaDon INT, @KenhBan NVARCHAR(20), @NgayLapUTC DATETIME2(0);
    SELECT @MaHV = MaHV, @MaCNHoaDon = MaCN, @KenhBan = KenhBan, @NgayLapUTC = NgayLap
    FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK)
    WHERE MaHD = @MaHD;

    IF @NgayLapUTC IS NULL
        THROW 52601, N'Không tìm thấy hóa đơn thanh toán.', 1;

    DECLARE @Dong TABLE (
        MaGoi INT NULL,
        LoaiGoi NVARCHAR(50) NULL,
        SoLuong INT NOT NULL,
        ThoiHanThang INT NULL,
        SoBuoiPT INT NULL
    );
    INSERT @Dong (MaGoi, LoaiGoi, SoLuong, ThoiHanThang, SoBuoiPT)
    SELECT ct.MaGoi, CASE WHEN ct.MaSP IS NOT NULL THEN N'BanLe' ELSE g.LoaiGoi END,
        ct.SoLuong, g.ThoiHanThang, g.SoBuoiPT
    FROM dbo.CHI_TIET_HOA_DON ct WITH (HOLDLOCK)
    LEFT JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = ct.MaGoi
    WHERE ct.MaHD = @MaHD;

    IF NOT EXISTS (SELECT 1 FROM @Dong)
        OR EXISTS (SELECT 1 FROM @Dong WHERE LoaiGoi IS NULL)
        OR EXISTS (SELECT 1 FROM @Dong WHERE MaGoi IS NOT NULL GROUP BY MaGoi HAVING COUNT(*) > 1)
        THROW 52602, N'Hóa đơn phải có chi tiết hợp lệ và mỗi mã gói chỉ xuất hiện một lần.', 1;

    IF EXISTS (SELECT 1 FROM @Dong WHERE LoaiGoi IN (N'BanLe', N'VeSpaLe'))
    BEGIN
        IF @KenhBan <> N'TaiQuay' OR @MaDKGiaHan IS NOT NULL
            OR EXISTS (SELECT 1 FROM @Dong WHERE LoaiGoi IN (N'TronGoi', N'GoiPT'))
            OR (EXISTS (SELECT 1 FROM @Dong WHERE LoaiGoi = N'VeSpaLe')
                AND (@MaHV IS NULL OR (SELECT COUNT(*) FROM @Dong) <> 1
                    OR EXISTS (SELECT 1 FROM @Dong WHERE SoLuong <> 1)))
            THROW 52603, N'Hóa đơn bán lẻ hoặc vé Spa sai loại, số lượng hoặc kênh bán.', 1;
        RETURN;
    END;

    -- Khóa theo hội viên để hai hóa đơn gia hạn không cùng tính từ một mốc.
    DECLARE @MaCNDangKyHV INT;
    SELECT @MaCNDangKyHV = MaCN
    FROM dbo.HOI_VIEN WITH (UPDLOCK, HOLDLOCK)
    WHERE MaHV = @MaHV;
    IF @MaCNDangKyHV IS NULL
        THROW 52604, N'Hóa đơn gói phải thuộc một hội viên.', 1;

    IF EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI WITH (READCOMMITTEDLOCK) WHERE MaHD = @MaHD)
        THROW 52605, N'Hóa đơn đã có đăng ký. Không tạo trùng khi gọi lại.', 1;

    IF @KenhBan = N'Online'
    BEGIN
        IF @MaDKGiaHan IS NULL OR @MaCNDangKyHV <> @MaCNHoaDon
            THROW 52606, N'Gia hạn online cần đăng ký cũ và hóa đơn thuộc chi nhánh của hội viên.', 1;
        IF NOT EXISTS (
            SELECT 1 FROM dbo.THE_HOI_VIEN WITH (HOLDLOCK)
            WHERE MaHV = @MaHV AND TrangThai = N'DangHoatDong'
        )
            THROW 52607, N'Gia hạn online cần thẻ đang hoạt động.', 1;
    END;

    DECLARE @NgayMuaVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayLapUTC));
    DECLARE @NgayBatDauTron DATE = @NgayMuaVN, @MaCNPT INT = @MaCNHoaDon;

    IF @MaDKGiaHan IS NOT NULL
    BEGIN
        IF (SELECT COUNT(*) FROM @Dong) <> 1 OR EXISTS (SELECT 1 FROM @Dong WHERE SoLuong <> 1)
            THROW 52608, N'Mỗi hóa đơn gia hạn chỉ gồm một gói, số lượng một.', 1;

        DECLARE @LoaiMoi NVARCHAR(50) = (SELECT LoaiGoi FROM @Dong);
        DECLARE @LoaiCu NVARCHAR(50), @TrangThaiCu NVARCHAR(20), @NgayHetHanCu DATE, @MaCNCu INT;
        SELECT @LoaiCu = g.LoaiGoi, @TrangThaiCu = dk.TrangThai,
            @NgayHetHanCu = dk.NgayHetHan, @MaCNCu = dk.MaCN
        FROM dbo.DANG_KY_GOI dk WITH (HOLDLOCK)
        JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = dk.MaGoi
        WHERE dk.MaDK = @MaDKGiaHan AND dk.MaHV = @MaHV
            AND dk.NgayBatDau <= @NgayMuaVN AND dk.TrangThai <> N'DaHuy';
        IF @LoaiCu IS NULL OR @LoaiCu <> @LoaiMoi
            THROW 52609, N'Đăng ký gia hạn phải đúng hội viên, cùng loại, đã bắt đầu và chưa hủy.', 1;

        IF @LoaiMoi = N'GoiPT'
            SET @MaCNPT = @MaCNCu;
        ELSE IF @TrangThaiCu = N'DangHoatDong' AND @NgayHetHanCu >= @NgayMuaVN
        BEGIN
            DECLARE @HanNoiTiep DATE = @NgayHetHanCu;
            WHILE @HanNoiTiep IS NOT NULL
            BEGIN
                SET @NgayBatDauTron = DATEADD(DAY, 1, @HanNoiTiep);
                SELECT @HanNoiTiep = MAX(dk.NgayHetHan)
                FROM dbo.DANG_KY_GOI dk WITH (READCOMMITTEDLOCK)
                JOIN dbo.GOI_DICH_VU g WITH (READCOMMITTEDLOCK) ON g.MaGoi = dk.MaGoi
                WHERE dk.MaHV = @MaHV AND g.LoaiGoi = N'TronGoi' AND dk.TrangThai = N'DangHoatDong'
                    AND dk.NgayBatDau <= @NgayBatDauTron AND dk.NgayHetHan >= @NgayBatDauTron;
            END;
        END
        ELSE IF EXISTS (
            SELECT 1
            FROM dbo.DANG_KY_GOI dk WITH (READCOMMITTEDLOCK)
            JOIN dbo.GOI_DICH_VU g WITH (READCOMMITTEDLOCK) ON g.MaGoi = dk.MaGoi
            WHERE dk.MaHV = @MaHV AND g.LoaiGoi = N'TronGoi' AND dk.TrangThai = N'DangHoatDong'
                AND @NgayMuaVN BETWEEN dk.NgayBatDau AND dk.NgayHetHan
        )
            THROW 52610, N'Hội viên còn Trọn gói hiệu lực. Chọn đăng ký còn hiệu lực để gia hạn.', 1;
    END;

    INSERT dbo.DANG_KY_GOI (MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau,
        NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
    SELECT @MaHV, d.MaGoi, @MaHD, CASE WHEN d.LoaiGoi = N'GoiPT' THEN @MaCNPT END, @NgayLapUTC,
        CASE WHEN d.LoaiGoi = N'TronGoi' THEN @NgayBatDauTron ELSE @NgayMuaVN END,
        DATEADD(MONTH, d.ThoiHanThang, @NgayBatDauTron), d.SoBuoiPT, d.SoBuoiPT, N'DangHoatDong'
    FROM @Dong d
    CROSS APPLY GENERATE_SERIES(1, d.SoLuong);

    SET @SoDangKyTao = @@ROWCOUNT;
END;
GO
-- Một lần gọi độc lập. Chỉ trả DuocVao = 1 sau khi commit đúng một log.
CREATE OR ALTER PROCEDURE dbo.sp_KiemTraCheckIn
    @MaQR VARCHAR(8000),
    @MaThietBi INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Check-in cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;

    DECLARE @MaKetQua VARCHAR(32) = 'DAU_VAO_KHONG_HOP_LE';
    DECLARE @MaHV INT, @MaCN INT, @MaCheckIn BIGINT;
    DECLARE @GioVao DATETIME2(0), @NgayVN DATE;

    IF NULLIF(LTRIM(RTRIM(@MaQR)), '') IS NOT NULL
        AND DATALENGTH(@MaQR) <= 255 AND @MaThietBi IS NOT NULL
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Giữ khóa đọc đến khi ghi log xong, cho phép các lượt quét khác cùng đọc.
        SELECT @MaCN = MaCN
        FROM dbo.THIET_BI WITH (HOLDLOCK)
        WHERE MaThietBi = @MaThietBi AND Loai = N'ThietBiCong' AND TrangThai = N'DangHoatDong';

        IF @MaCN IS NULL
            SET @MaKetQua = 'CONG_KHONG_HOP_LE';
        ELSE
        BEGIN
            SELECT @MaHV = MaHV
            FROM dbo.THE_HOI_VIEN WITH (HOLDLOCK)
            WHERE MaQR = CONVERT(VARCHAR(255), @MaQR)
                AND CONVERT(VARBINARY(255), MaQR) = CONVERT(VARBINARY(255), @MaQR)
                AND TrangThai = N'DangHoatDong';

            IF @MaHV IS NULL
                SET @MaKetQua = 'THE_KHONG_HOP_LE';
            ELSE
            BEGIN
                DECLARE @GoiUngVien TABLE (
                    LoaiGoi NVARCHAR(50) NOT NULL,
                    NgayBatDau DATE NOT NULL,
                    NgayHetHan DATE NULL
                );
                -- Đọc và giữ khóa trên các gói có thể cấp quyền trước khi lấy ngày xét.
                INSERT @GoiUngVien (LoaiGoi, NgayBatDau, NgayHetHan)
                SELECT g.LoaiGoi, dk.NgayBatDau, dk.NgayHetHan
                FROM dbo.DANG_KY_GOI dk WITH (HOLDLOCK)
                JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = dk.MaGoi
                WHERE dk.MaHV = @MaHV AND dk.TrangThai = N'DangHoatDong'
                    AND (g.LoaiGoi = N'TronGoi'
                      OR (g.LoaiGoi = N'GoiPT' AND dk.MaCN = @MaCN AND dk.SoBuoiConLai > 0));

                -- Dùng giờ sau khi chờ khóa và cắt phần lẻ để giữ đúng ngày.
                SET @GioVao = DATETRUNC(SECOND, SYSUTCDATETIME());
                SET @NgayVN = CONVERT(DATE, DATEADD(HOUR, 7, @GioVao));

                IF NOT EXISTS (
                    SELECT 1 FROM @GoiUngVien
                    WHERE NgayBatDau <= @NgayVN AND (LoaiGoi = N'GoiPT' OR NgayHetHan >= @NgayVN)
                )
                    SET @MaKetQua = 'GOI_KHONG_DU_DIEU_KIEN';
                ELSE
                BEGIN
                    INSERT dbo.LICH_SU_CHECKIN (MaHV, MaCN, MaThietBi, GioVao)
                    VALUES (@MaHV, @MaCN, @MaThietBi, @GioVao);

                    SET @MaCheckIn = CONVERT(BIGINT, SCOPE_IDENTITY());
                    SET @MaKetQua = 'OK';
                END;
            END;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT CONVERT(BIT, CASE WHEN @MaCheckIn IS NULL THEN 0 ELSE 1 END) AS DuocVao,
        @MaKetQua AS MaKetQua, @MaCheckIn AS MaCheckIn,
        CASE WHEN @MaCheckIn IS NOT NULL THEN @MaHV END AS MaHV,
        CASE WHEN @MaCheckIn IS NOT NULL THEN @MaCN END AS MaCN,
        CASE WHEN @MaCheckIn IS NOT NULL THEN @MaThietBi END AS MaThietBi,
        CASE WHEN @MaCheckIn IS NOT NULL THEN @GioVao END AS GioVaoUTC;
END;
GO
-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Thời điểm lưu theo UTC; ngày nghiệp vụ tính theo UTC+7.
-- Mã lỗi phần chung: 590xx.

-- ============================================================
-- 1. Kiểu bảng truyền danh sách dòng hóa đơn vào thủ tục
-- ============================================================
-- Không đặt khóa chính để bên gọi có thể gửi trùng mã; thủ tục tự gom theo mã.
IF TYPE_ID(N'dbo.DS_SAN_PHAM_BAN') IS NULL
    CREATE TYPE dbo.DS_SAN_PHAM_BAN AS TABLE
    (
        MaSP    INT NULL,
        SoLuong INT NULL
    );
GO
IF TYPE_ID(N'dbo.DS_GOI_BAN') IS NULL
    CREATE TYPE dbo.DS_GOI_BAN AS TABLE
    (
        MaGoi   INT NULL,
        SoLuong INT NULL
    );
GO
-- ============================================================
-- 2. Kiểm tra người lập hóa đơn tại quầy (BR-BILL02, RB-REL-12)
-- ============================================================
-- Đúng chức vụ, đã vào làm và đang công tác tại chi nhánh vào ngày lập (UTC+7).
-- Gọi trong transaction của thủ tục thanh toán để giữ khóa đọc lịch sử công tác.
CREATE OR ALTER PROCEDURE dbo.sp_KiemTraNguoiLapHoaDon
    @MaNV       INT,
    @MaCN       INT,
    @NgayLapUTC DATETIME2(0),
    @TenCV      NVARCHAR(50)    -- N'NhanVienBanHang' cho bán lẻ, N'LeTan' cho gói/vé Spa
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayLapUTC));

    IF @MaNV IS NULL
        THROW 59001, N'Hóa đơn tại quầy phải có nhân viên lập (RB-ATT-13).', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.NHAN_SU ns
        JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
        WHERE ns.MaNV = @MaNV
          AND cv.TenCV = @TenCV
          AND ns.NgayVaoLam <= @NgayVN
    )
        THROW 59003, N'Nhân viên không tồn tại, sai chức vụ lập loại hóa đơn này hoặc chưa vào làm (BR-BILL02).', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.LICH_SU_DIEU_CHUYEN WITH (HOLDLOCK)
        WHERE MaNV = @MaNV
          AND MaCN = @MaCN
          AND NgayBatDau <= @NgayVN
          AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayVN)
    )
        THROW 59004, N'Nhân viên không công tác tại chi nhánh vào ngày lập hóa đơn (RB-REL-12).', 1;
END;
GO
-- ============================================================
-- 3. Kiểm tra voucher và tính giảm giá (BR-LOY09, BR-BILL07, RB-REL-08)
-- ============================================================
-- @MaDoi NULL: không dùng voucher, @GiamGia = 0.
-- Giảm giá = giá trị giảm đã chốt trên lượt đổi (BR-LOY08), không vượt tổng tiền (RB-ATT-02).
-- Khóa lượt đổi và kiểm tra chưa dùng; unique filtered index UQ_HOA_DON_MaDoi chặn tiếp khi đồng thời.
CREATE OR ALTER PROCEDURE dbo.sp_KiemTraVoucherHoaDon
    @MaDoi      INT,
    @MaHV       INT,
    @NgayLapUTC DATETIME2(0),
    @TongTien   DECIMAL(18,0),
    @GiamGia    DECIMAL(18,0) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @GiamGia = 0;

    IF @MaDoi IS NULL
        RETURN;

    IF XACT_STATE() <> 1
        THROW 59010, N'Kiểm tra voucher phải chạy trong transaction thanh toán.', 1;

    IF @MaHV IS NULL
        THROW 59011, N'Khách vãng lai không được dùng voucher (BR-LOY09).', 1;

    DECLARE @MaHVChu INT, @NgayDoi DATETIME2(0), @HanSuDung DATE, @GiaTriGiam DECIMAL(18,0);

    SELECT @MaHVChu    = tk.MaHV,
           @NgayDoi    = dv.NgayDoi,
           @HanSuDung  = dv.HanSuDung,
           @GiaTriGiam = dv.GiaTriGiam
    FROM dbo.DOI_VOUCHER dv WITH (UPDLOCK, HOLDLOCK)
    JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
    WHERE dv.MaDoi = @MaDoi;

    IF @NgayDoi IS NULL
        THROW 59012, N'Voucher không tồn tại.', 1;

    IF @MaHVChu <> @MaHV
        THROW 59013, N'Voucher không thuộc hội viên của hóa đơn (RB-REL-08).', 1;

    IF @NgayLapUTC < @NgayDoi
        THROW 59014, N'Hóa đơn không được lập trước thời điểm đổi voucher (RB-REL-08).', 1;

    -- Dùng được đến hết ngày HanSuDung theo giờ Việt Nam.
    IF CONVERT(DATE, DATEADD(HOUR, 7, @NgayLapUTC)) > @HanSuDung
        THROW 59015, N'Voucher đã hết hạn sử dụng (BR-LOY09).', 1;

    IF EXISTS (SELECT 1 FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK) WHERE MaDoi = @MaDoi)
        THROW 59016, N'Voucher đã được dùng cho hóa đơn khác (BR-BILL07).', 1;

    SET @GiamGia = CASE WHEN @GiaTriGiam > @TongTien THEN @TongTien ELSE @GiaTriGiam END;
END;
GO
-- ============================================================
-- 4. Ghi Loyalty cho một hóa đơn vừa lập (BR-LOY02, BR-LOY10)
-- ============================================================
-- Hóa đơn không gắn hội viên: không tích điểm, không cộng chi tiêu.
-- Điểm = ThanhTien / 1.000, làm tròn xuống. Cộng DiemHienTai và ghi lịch sử cùng transaction.
-- Cộng ThanhTien vào chi tiêu tháng (UTC+7); tạo dòng tháng nếu chưa có.
-- Không xét lại hạng; hạng do job hằng đêm xử lý.
CREATE OR ALTER PROCEDURE dbo.sp_GhiLoyaltyHoaDon
    @MaHD INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF XACT_STATE() <> 1
        THROW 59020, N'Ghi Loyalty phải chạy trong transaction thanh toán.', 1;

    DECLARE @MaHV INT, @ThanhTien DECIMAL(18,0), @NgayLap DATETIME2(0);

    SELECT @MaHV = MaHV, @ThanhTien = ThanhTien, @NgayLap = NgayLap
    FROM dbo.HOA_DON
    WHERE MaHD = @MaHD;

    IF @NgayLap IS NULL
        THROW 59021, N'Không tìm thấy hóa đơn để ghi Loyalty.', 1;

    IF @MaHV IS NULL
        RETURN;

    DECLARE @MaTK INT;
    SELECT @MaTK = MaTK
    FROM dbo.TAI_KHOAN_LOYALTY WITH (UPDLOCK, HOLDLOCK)
    WHERE MaHV = @MaHV;

    IF @MaTK IS NULL
        THROW 59022, N'Hội viên chưa có tài khoản Loyalty (BR-LOY01).', 1;

    DECLARE @Diem INT = CONVERT(INT, FLOOR(@ThanhTien / 1000));

    -- Mỗi hóa đơn gắn hội viên tạo đúng một dòng CongDiem, kể cả khi 0 điểm
    -- (ví dụ voucher giảm hết tiền) theo BR-LOY02, RB-ATT-15.
    INSERT dbo.LICH_SU_TICH_DIEM (MaTK, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian)
    VALUES (@MaTK, N'CongDiem', @Diem, @MaHD, NULL, @NgayLap);

    IF @Diem > 0
        UPDATE dbo.TAI_KHOAN_LOYALTY
        SET DiemHienTai = DiemHienTai + @Diem
        WHERE MaTK = @MaTK;

    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayLap));
    DECLARE @Nam SMALLINT = YEAR(@NgayVN), @Thang TINYINT = MONTH(@NgayVN);

    UPDATE dbo.CHI_TIEU_THANG_HOI_VIEN WITH (UPDLOCK, HOLDLOCK)
    SET TongChiTieu = TongChiTieu + @ThanhTien
    WHERE MaHV = @MaHV AND Nam = @Nam AND Thang = @Thang;

    IF @@ROWCOUNT = 0
        INSERT dbo.CHI_TIEU_THANG_HOI_VIEN (MaHV, Nam, Thang, TongChiTieu)
        VALUES (@MaHV, @Nam, @Thang, @ThanhTien);
END;
GO
-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Phân vai: thủ tục này lo tiền, voucher, chi tiết hóa đơn và Loyalty; dbo.sp_TaoDangKyGoi
-- tạo đăng ký trong cùng transaction (Trọn gói có hạn, PT có số buổi và chi nhánh, vé Spa không tạo).
CREATE OR ALTER PROCEDURE dbo.sp_LapHoaDonGoi
    @MaHV          INT,
    @KenhBan       NVARCHAR(20),                -- TaiQuay / Online
    @PhuongThucTT  NVARCHAR(20),                -- TienMat / The / VNPay (Online: The / VNPay)
    @DanhSachGoi   dbo.DS_GOI_BAN READONLY,
    @MaCN          INT          = NULL,         -- TaiQuay: bắt buộc. Online: NULL = chi nhánh đăng ký của hội viên
    @MaNV          INT          = NULL,         -- TaiQuay: lễ tân lập. Online: phải NULL
    @MaDoi         INT          = NULL,         -- lượt đổi voucher muốn dùng
    @MaDKGiaHan    INT          = NULL,         -- đăng ký cũ khi gia hạn; NULL khi mua mới
    @NgayLapUTC    DATETIME2(0) = NULL,         -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/nạp lại
    @MaHD          INT          = NULL OUTPUT,
    @SoDangKyTao   INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaHD = NULL;
    SET @SoDangKyTao = NULL;

    IF @NgayLapUTC IS NULL
        SET @NgayLapUTC = SYSUTCDATETIME();

    -- ===== A. Kiểm tra đầu vào không cần đọc bảng =====
    IF @PhuongThucTT IS NULL OR @PhuongThucTT NOT IN (N'TienMat', N'The', N'VNPay')
        THROW 59201, N'Phương thức thanh toán phải là TienMat, The hoặc VNPay (RB-DOM-07).', 1;

    IF @KenhBan IS NULL OR @KenhBan NOT IN (N'TaiQuay', N'Online')
        THROW 59202, N'Kênh bán phải là TaiQuay hoặc Online (RB-DOM-08).', 1;

    IF @MaHV IS NULL
        THROW 59203, N'Hóa đơn gói hoặc vé Spa phải gắn hội viên (RB-REL-11).', 1;

    IF NOT EXISTS (SELECT 1 FROM @DanhSachGoi)
        THROW 59204, N'Hóa đơn phải có ít nhất một dòng gói (BR-BILL04).', 1;

    IF EXISTS (SELECT 1 FROM @DanhSachGoi WHERE MaGoi IS NULL OR SoLuong IS NULL OR SoLuong <= 0)
        THROW 59205, N'Mỗi dòng phải có mã gói và số lượng lớn hơn 0 (RB-DOM-10).', 1;

    IF @KenhBan = N'Online'
    BEGIN
        IF @MaNV IS NOT NULL
            THROW 59206, N'Hóa đơn Online không có nhân viên lập (RB-ATT-13).', 1;
        IF @PhuongThucTT = N'TienMat'
            THROW 59207, N'Hóa đơn Online chỉ thanh toán bằng thẻ hoặc VNPay (RB-ATT-13).', 1;
    END
    ELSE
    BEGIN
        IF @MaNV IS NULL
            THROW 59208, N'Hóa đơn tại quầy phải có nhân viên lập (RB-ATT-13).', 1;
        IF @MaCN IS NULL
            THROW 59209, N'Hóa đơn tại quầy phải có chi nhánh.', 1;
    END;

    -- Mỗi mã gói chỉ một dòng trong hóa đơn (BR-BILL05, RB-TUP-15): gom số lượng theo mã.
    DECLARE @Gom TABLE
    (
        MaGoi   INT           NOT NULL PRIMARY KEY,
        SoLuong INT           NOT NULL,
        LoaiGoi NVARCHAR(50)  NULL,
        DonGia  DECIMAL(18,0) NULL
    );
    INSERT @Gom (MaGoi, SoLuong)
    SELECT MaGoi, SUM(SoLuong)
    FROM @DanhSachGoi
    GROUP BY MaGoi;

    DECLARE @MaCNHV INT, @TongTien DECIMAL(18,0), @GiamGia DECIMAL(18,0), @SoDKCan INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- ===== B. Hội viên, chi nhánh, người lập =====
        SELECT @MaCNHV = MaCN FROM dbo.HOI_VIEN WHERE MaHV = @MaHV;
        IF @MaCNHV IS NULL
            THROW 59210, N'Hội viên không tồn tại.', 1;

        IF @KenhBan = N'Online'
        BEGIN
            -- Hóa đơn online thuộc chi nhánh đăng ký của hội viên (BR-BILL03).
            IF @MaCN IS NULL
                SET @MaCN = @MaCNHV;
            ELSE IF @MaCN <> @MaCNHV
                THROW 59211, N'Hóa đơn Online phải thuộc chi nhánh đăng ký của hội viên (BR-BILL03).', 1;
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
                THROW 59212, N'Chi nhánh không tồn tại.', 1;

            -- Lễ tân lập hóa đơn gói và vé Spa (BR-BILL02, RB-REL-12).
            EXEC dbo.sp_KiemTraNguoiLapHoaDon
                @MaNV = @MaNV, @MaCN = @MaCN, @NgayLapUTC = @NgayLapUTC, @TenCV = N'LeTan';
        END;

        -- ===== C. Loại gói và giá hiện tại =====
        UPDATE g
        SET LoaiGoi = gd.LoaiGoi,
            DonGia  = gd.GiaTien
        FROM @Gom g
        JOIN dbo.GOI_DICH_VU gd ON gd.MaGoi = g.MaGoi;

        IF EXISTS (SELECT 1 FROM @Gom WHERE LoaiGoi IS NULL)
            THROW 59213, N'Có mã gói không tồn tại.', 1;

        -- ===== D. Các dòng cùng loại; vé Spa riêng một dòng, số lượng 1 (BR-BILL04, RB-REL-11) =====
        IF EXISTS (SELECT 1 FROM @Gom WHERE LoaiGoi = N'VeSpaLe')
           AND EXISTS (SELECT 1 FROM @Gom WHERE LoaiGoi <> N'VeSpaLe')
            THROW 59214, N'Không gộp vé Spa lẻ với gói tập trong cùng hóa đơn (BR-BILL04).', 1;

        IF EXISTS (SELECT 1 FROM @Gom WHERE LoaiGoi = N'VeSpaLe')
           AND ((SELECT COUNT(*) FROM @Gom) <> 1 OR EXISTS (SELECT 1 FROM @Gom WHERE SoLuong <> 1))
            THROW 59215, N'Mỗi vé Spa lẻ phải lập một hóa đơn riêng, số lượng 1 (RB-REL-11).', 1;

        -- ===== E. Tính tiền và voucher =====
        SELECT @TongTien = SUM(SoLuong * DonGia) FROM @Gom;

        EXEC dbo.sp_KiemTraVoucherHoaDon
            @MaDoi = @MaDoi, @MaHV = @MaHV, @NgayLapUTC = @NgayLapUTC,
            @TongTien = @TongTien, @GiamGia = @GiamGia OUTPUT;

        -- ===== F. Ghi hóa đơn và chi tiết =====
        INSERT dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
        VALUES (@NgayLapUTC, @MaHV, @MaNV, @MaCN, @KenhBan, @PhuongThucTT, @TongTien, @GiamGia, @MaDoi);

        SET @MaHD = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
        SELECT @MaHD, MaGoi, NULL, SoLuong, DonGia
        FROM @Gom
        ORDER BY MaGoi;

        -- ===== G. Tạo đăng ký gói (phần của Huy) =====
        EXEC dbo.sp_TaoDangKyGoi
            @MaHD = @MaHD,
            @MaDKGiaHan = @MaDKGiaHan,
            @SoDangKyTao = @SoDangKyTao OUTPUT;

        -- Mỗi đơn vị Trọn gói/PT tạo đúng một đăng ký; vé Spa không tạo (BR-BILL08).
        SELECT @SoDKCan = ISNULL(SUM(SoLuong), 0)
        FROM @Gom
        WHERE LoaiGoi IN (N'TronGoi', N'GoiPT');

        IF ISNULL(@SoDangKyTao, -1) <> @SoDKCan
            THROW 59216, N'Số đăng ký tạo ra không khớp số đơn vị gói đã bán (BR-BILL08).', 1;

        -- ===== H. Điểm và chi tiêu tháng (không xét hạng) =====
        EXEC dbo.sp_GhiLoyaltyHoaDon @MaHD = @MaHD;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SET @MaHD = NULL;
        SET @SoDangKyTao = NULL;
        THROW;
    END CATCH;
END;
GO
-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- (lễ tân tại quầy, hội viên gia hạn Online).
-- Ngày nghiệp vụ theo giờ Việt Nam (UTC+7); thời điểm lưu UTC.

-- ============================================================
-- 1. Tìm hội viên: SĐT hoặc CCCD đúng, hoặc một phần họ tên
-- ============================================================
CREATE OR ALTER PROCEDURE dbo.sp_TimHoiVienBanGoi
    @TuKhoa NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET @TuKhoa = LTRIM(RTRIM(@TuKhoa));
    IF @TuKhoa IS NULL OR LEN(@TuKhoa) < 2
        THROW 59401, N'Nhập ít nhất 2 ký tự để tìm hội viên.', 1;

    SELECT TOP (20)
           hv.MaHV, hv.HoTen, hv.SDT, hv.CCCD,
           hv.MaCN, cn.TenCN AS ChiNhanhDangKy,
           CASE WHEN EXISTS (SELECT 1 FROM dbo.THE_HOI_VIEN t
                             WHERE t.MaHV = hv.MaHV AND t.TrangThai = N'DangHoatDong')
                THEN 1 ELSE 0 END AS CoTheHoatDong,
           h.TenHang, tk.DiemHienTai
    FROM dbo.HOI_VIEN hv
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = hv.MaCN
    LEFT JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = hv.MaHV
    LEFT JOIN dbo.HANG_HOI_VIEN h ON h.MaHang = tk.MaHang
    WHERE hv.SDT = @TuKhoa
       OR hv.CCCD = @TuKhoa
       OR hv.HoTen LIKE N'%' + @TuKhoa + N'%'
    ORDER BY IIF(hv.SDT = @TuKhoa OR hv.CCCD = @TuKhoa, 0, 1), hv.HoTen;
END;
GO
-- ============================================================
-- 2. Danh mục gói bán (Trọn gói, PT, vé Spa lẻ)
-- ============================================================
-- Schema chưa có cờ ngừng bán: trả mọi gói. @LoaiGoi NULL = tất cả.
CREATE OR ALTER PROCEDURE dbo.sp_DanhSachGoiBan
    @LoaiGoi NVARCHAR(50) = NULL      -- TronGoi / GoiPT / VeSpaLe
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien
    FROM dbo.GOI_DICH_VU
    WHERE @LoaiGoi IS NULL OR LoaiGoi = @LoaiGoi
    ORDER BY CASE LoaiGoi WHEN N'TronGoi' THEN 1 WHEN N'GoiPT' THEN 2 ELSE 3 END,
             ThoiHanThang, SoBuoiPT, GiaTien;
END;
GO
-- ============================================================
-- 3. Voucher hội viên còn dùng được tại thời điểm lập
-- ============================================================
-- Cùng điều kiện với sp_KiemTraVoucherHoaDon: đã đổi, còn hạn đến hết ngày HanSuDung (VN), chưa dùng.
CREATE OR ALTER PROCEDURE dbo.sp_VoucherDungDuoc
    @MaHV       INT,
    @ThoiDiemUTC DATETIME2(0) = NULL     -- NULL: giờ hệ thống
AS
BEGIN
    SET NOCOUNT ON;
    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));

    SELECT dv.MaDoi, u.TenUuDai, dv.GiaTriGiam, dv.HanSuDung,
           DATEADD(HOUR, 7, dv.NgayDoi) AS NgayDoiVN
    FROM dbo.DOI_VOUCHER dv
    JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = dv.MaTK
    JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE tk.MaHV = @MaHV
      AND dv.NgayDoi <= @ThoiDiemUTC
      AND dv.HanSuDung >= @NgayVN
      AND NOT EXISTS (SELECT 1 FROM dbo.HOA_DON h WHERE h.MaDoi = dv.MaDoi)
    ORDER BY dv.HanSuDung, dv.GiaTriGiam DESC;
END;
GO
-- ============================================================
-- 4. Đăng ký có thể chọn để gia hạn
-- ============================================================
-- Cùng điều kiện cơ bản với sp_TaoDangKyGoi (lỗi 52609): đúng hội viên, Trọn gói hoặc PT,
-- đã bắt đầu, chưa hủy. Gói mới phải cùng LoaiGoi với đăng ký chọn.
-- Trọn gói mua sau luôn nối tiếp (sp_TaoDangKyGoi), nên NgayHetHan xa nhất là ngày cuối khách
-- còn được tập; web hiện dòng đó. Không dùng dòng ChuaBatDau = 1 làm MaDKGiaHan vì
-- sp_TaoDangKyGoi chỉ nhận đăng ký đã bắt đầu.
CREATE OR ALTER PROCEDURE dbo.sp_DangKyCoTheGiaHan
    @MaHV        INT,
    @ThoiDiemUTC DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));

    SELECT dk.MaDK, g.TenGoi, g.LoaiGoi, dk.NgayBatDau, dk.NgayHetHan,
           dk.SoBuoiTong, dk.SoBuoiConLai, dk.MaCN AS MaCN_PT, dk.TrangThai,
           IIF(dk.TrangThai = N'DangHoatDong'
               AND (dk.NgayHetHan >= @NgayVN OR dk.SoBuoiConLai > 0), 1, 0) AS ConHieuLuc,
           IIF(dk.NgayBatDau > @NgayVN, 1, 0) AS ChuaBatDau
    FROM dbo.DANG_KY_GOI dk
    JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
    WHERE dk.MaHV = @MaHV
      AND g.LoaiGoi IN (N'TronGoi', N'GoiPT')
      AND dk.TrangThai <> N'DaHuy'
      AND (dk.NgayBatDau <= @NgayVN
           OR (g.LoaiGoi = N'TronGoi' AND dk.TrangThai = N'DangHoatDong'))
    ORDER BY ConHieuLuc DESC, dk.NgayBatDau DESC;
END;
GO
-- ============================================================
-- 5. Xem hóa đơn sau thanh toán: 3 bảng kết quả
-- ============================================================
-- Bảng 1: đầu hóa đơn và điểm cộng. Bảng 2: các dòng. Bảng 3: đăng ký gói tạo từ hóa đơn.
CREATE OR ALTER PROCEDURE dbo.sp_XemHoaDon
    @MaHD INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.HOA_DON WHERE MaHD = @MaHD)
        THROW 59402, N'Hóa đơn không tồn tại.', 1;

    SELECT h.MaHD, DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN,
           h.MaHV, hv.HoTen AS HoiVien, h.MaCN, cn.TenCN,
           h.MaNV, ns.HoTen AS NguoiLap, h.KenhBan, h.PhuongThucTT,
           h.TongTien, h.GiamGia, h.ThanhTien, h.MaDoi,
           u.TenUuDai AS TenVoucher, dv.GiaTriGiam AS GiaTriVoucher,
           (SELECT SUM(SoDiem) FROM dbo.LICH_SU_TICH_DIEM l
            WHERE l.MaHD = h.MaHD AND l.LoaiBienDong = N'CongDiem') AS DiemCong
    FROM dbo.HOA_DON h
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    LEFT JOIN dbo.HOI_VIEN hv ON hv.MaHV = h.MaHV
    LEFT JOIN dbo.NHAN_SU ns ON ns.MaNV = h.MaNV
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE h.MaHD = @MaHD;

    SELECT ct.MaCTHD, ct.MaGoi, ct.MaSP, COALESCE(g.TenGoi, sp.TenSP) AS TenHang,
           ct.SoLuong, ct.DonGia, ct.SoLuong * ct.DonGia AS ThanhTienDong
    FROM dbo.CHI_TIET_HOA_DON ct
    LEFT JOIN dbo.GOI_DICH_VU g ON g.MaGoi = ct.MaGoi
    LEFT JOIN dbo.SAN_PHAM sp ON sp.MaSP = ct.MaSP
    WHERE ct.MaHD = @MaHD
    ORDER BY ct.MaCTHD;

    SELECT dk.MaDK, g.TenGoi, g.LoaiGoi, dk.NgayBatDau, dk.NgayHetHan,
           dk.SoBuoiTong, dk.MaCN AS MaCN_PT
    FROM dbo.DANG_KY_GOI dk
    JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
    WHERE dk.MaHD = @MaHD
    ORDER BY dk.MaDK;
END;
GO
-- ============================================================
-- ============================================================
-- Màn lễ tân xem lại hóa đơn của hội viên đang chọn: đối chiếu voucher đã dùng và tra lại
-- trước khi thanh toán lần hai khi mất phản hồi. Chỉ đọc.
-- @MaCN NULL: mọi chi nhánh (hội viên xem của mình). Lễ tân: API truyền chi nhánh trong phiên,
-- cùng phạm vi với xem một hóa đơn.
CREATE OR ALTER PROCEDURE dbo.sp_HoaDonCuaHoiVien
    @MaHV   INT,
    @MaCN   INT = NULL,
    @SoDong INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    IF @SoDong IS NULL OR @SoDong < 1 OR @SoDong > 50
        THROW 59411, N'Số hóa đơn cần xem phải từ 1 đến 50.', 1;

    SELECT TOP (@SoDong)
           h.MaHD, DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN, h.MaCN, cn.TenCN,
           h.KenhBan, h.PhuongThucTT, h.TongTien, h.GiamGia, h.ThanhTien,
           h.MaDoi, u.TenUuDai AS TenVoucher,
           (SELECT COUNT(*) FROM dbo.DANG_KY_GOI dk WHERE dk.MaHD = h.MaHD) AS SoDangKy
    FROM dbo.HOA_DON h
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE h.MaHV = @MaHV
      AND (@MaCN IS NULL OR h.MaCN = @MaCN)
    ORDER BY h.NgayLap DESC, h.MaHD DESC;
END;
GO
-- ============================================================
-- 7. Chặn mua mới Trọn gói khi hội viên còn Trọn gói hiệu lực
-- ============================================================
-- sp_TaoDangKyGoi (Huy) cho Trọn gói mua mới bắt đầu ngay hôm nay, kể cả khi hội viên
-- còn gói, nên hai gói chồng thời gian. API bán gói tại quầy gọi thủ tục này trước
-- sp_LapHoaDonGoi khi mua mới; muốn kéo dài thời hạn thì dùng Gia hạn (nối tiếp ngày hết hạn).
-- Một hóa đơn mua mới chỉ gồm tối đa một Trọn gói, số lượng một. Chỉ đọc. Mã lỗi 59412–59413.
CREATE OR ALTER PROCEDURE dbo.sp_KiemTraMuaMoiTronGoi
    @MaHV        INT,
    @DanhSachGoi dbo.DS_GOI_BAN READONLY,
    @ThoiDiemUTC DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));

    DECLARE @SoTronGoi INT = (
        SELECT ISNULL(SUM(d.SoLuong), 0)
        FROM @DanhSachGoi d
        JOIN dbo.GOI_DICH_VU g ON g.MaGoi = d.MaGoi
        WHERE g.LoaiGoi = N'TronGoi');
    IF @SoTronGoi = 0 RETURN;
    IF @SoTronGoi > 1
        THROW 59413, N'Mỗi hóa đơn mua mới chỉ gồm một Trọn gói, số lượng một.', 1;

    DECLARE @HanDen DATE = (
        SELECT MAX(dk.NgayHetHan)
        FROM dbo.DANG_KY_GOI dk
        JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
        WHERE dk.MaHV = @MaHV AND g.LoaiGoi = N'TronGoi'
          AND dk.TrangThai = N'DangHoatDong' AND dk.NgayHetHan >= @NgayVN);
    IF @HanDen IS NOT NULL
    BEGIN
        DECLARE @Loi NVARCHAR(200) = CONCAT(N'Hội viên còn Trọn gói đến ', CONVERT(CHAR(10), @HanDen, 103),
            N'. Chọn Gia hạn để gói mới nối tiếp sau ngày hết hạn.');
        THROW 59412, @Loi, 1;
    END;
END;
GO
-- ============================================================
-- 8. Hội viên tra cứu hóa đơn của mình, phân trang (30/11/2026)
-- ============================================================
-- Màn hội viên "Hóa đơn của tôi": mỗi trang @SoDong hóa đơn (mặc định 10), mới nhất trước,
-- lọc ngay trong truy vấn để số trang và tổng tiền đúng với bộ lọc. Hóa đơn ở mọi chi nhánh
-- (BR-REV01: chỉ của chính hội viên; API lấy @MaHV từ phiên). Chỉ đọc.
-- Ngày lọc theo giờ Việt Nam, đổi sang mốc UTC để so trực tiếp NgayLap (SARGable).
-- @TuKhoa là số: tìm đúng MaHD; còn lại: tìm trong tên chi nhánh hoặc tên voucher.
-- Bảng 1: TongSo, TongThanhTien, SoTrang, Trang. Bảng 2: các hóa đơn của trang.
-- Không sửa sp_HoaDonCuaHoiVien vì màn lễ tân đang dùng. Mã lỗi 59414–59417.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuHoaDonCuaToi
    @MaHV    INT,
    @Trang   INT           = 1,
    @SoDong  INT           = 10,
    @KenhBan NVARCHAR(20)  = NULL,
    @TuNgay  DATE          = NULL,
    @DenNgay DATE          = NULL,
    @TuKhoa  NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @SoDong IS NULL OR @SoDong NOT BETWEEN 1 AND 50
        THROW 59414, N'Số hóa đơn mỗi trang phải từ 1 đến 50.', 1;
    IF @Trang IS NULL OR @Trang < 1
        THROW 59415, N'Số trang phải từ 1 trở lên.', 1;
    IF @KenhBan IS NOT NULL AND @KenhBan NOT IN (N'TaiQuay', N'Online')
        THROW 59416, N'Kênh bán phải là TaiQuay hoặc Online.', 1;
    IF @TuNgay IS NOT NULL AND @DenNgay IS NOT NULL AND @TuNgay > @DenNgay
        THROW 59417, N'Từ ngày không được lớn hơn đến ngày.', 1;

    SET @TuKhoa = NULLIF(LTRIM(RTRIM(@TuKhoa)), N'');
    DECLARE @MaHDTim INT = TRY_CONVERT(INT, REPLACE(@TuKhoa, N'#', N''));
    DECLARE @Mau NVARCHAR(400) = CASE WHEN @TuKhoa IS NULL OR @MaHDTim IS NOT NULL THEN NULL
        ELSE N'%' + REPLACE(REPLACE(REPLACE(@TuKhoa, N'[', N'[[]'), N'%', N'[%]'), N'_', N'[_]') + N'%' END;
    DECLARE @TuUTC  DATETIME2(0) = DATEADD(HOUR, -7, CAST(@TuNgay AS DATETIME2(0)));
    DECLARE @DenUTC DATETIME2(0) = DATEADD(HOUR, -7, CAST(DATEADD(DAY, 1, @DenNgay) AS DATETIME2(0)));

    -- Một hội viên chỉ có vài chục hóa đơn: lọc một lần vào biến bảng rồi đếm và cắt trang.
    DECLARE @Loc TABLE (MaHD INT PRIMARY KEY, NgayLap DATETIME2(0) NOT NULL, ThanhTien DECIMAL(18,0) NOT NULL);
    INSERT @Loc (MaHD, NgayLap, ThanhTien)
    SELECT h.MaHD, h.NgayLap, h.ThanhTien
    FROM dbo.HOA_DON h
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE h.MaHV = @MaHV
      AND (@KenhBan IS NULL OR h.KenhBan = @KenhBan)
      AND (@TuUTC IS NULL OR h.NgayLap >= @TuUTC)
      AND (@DenUTC IS NULL OR h.NgayLap < @DenUTC)
      AND (@TuKhoa IS NULL
           OR (@MaHDTim IS NOT NULL AND h.MaHD = @MaHDTim)
           OR (@Mau IS NOT NULL AND (cn.TenCN LIKE @Mau OR u.TenUuDai LIKE @Mau)))
    OPTION (RECOMPILE);

    DECLARE @TongSo INT = (SELECT COUNT(*) FROM @Loc);

    -- Bảng 1: tổng theo bộ lọc
    SELECT @TongSo AS TongSo,
           ISNULL((SELECT SUM(ThanhTien) FROM @Loc), 0) AS TongThanhTien,
           CASE WHEN @TongSo = 0 THEN 1 ELSE (@TongSo + @SoDong - 1) / @SoDong END AS SoTrang,
           @Trang AS Trang, @SoDong AS SoDong;

    -- Bảng 2: hóa đơn của trang, mới nhất trước
    SELECT h.MaHD, DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN, h.MaCN, cn.TenCN,
           h.KenhBan, h.PhuongThucTT, h.TongTien, h.GiamGia, h.ThanhTien,
           h.MaDoi, u.TenUuDai AS TenVoucher
    FROM @Loc l
    JOIN dbo.HOA_DON h ON h.MaHD = l.MaHD
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = h.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    ORDER BY l.NgayLap DESC, l.MaHD DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY;
END;
GO
-- ============================================================
-- ============================================================
-- EXEC dbo.sp_TimHoiVienBanGoi @TuKhoa = N'0919300001';
-- EXEC dbo.sp_DanhSachGoiBan;
-- EXEC dbo.sp_VoucherDungDuoc @MaHV = 8;
-- EXEC dbo.sp_DangKyCoTheGiaHan @MaHV = 8;
-- EXEC dbo.sp_XemHoaDon @MaHD = 1;
-- EXEC dbo.sp_HoaDonCuaHoiVien @MaHV = 8, @MaCN = 1, @SoDong = 10;
-- EXEC dbo.sp_TraCuuHoaDonCuaToi @MaHV = 8, @Trang = 2, @SoDong = 10, @KenhBan = N'TaiQuay';
-- DECLARE @G dbo.DS_GOI_BAN; INSERT @G VALUES (1, 1); EXEC dbo.sp_KiemTraMuaMoiTronGoi @MaHV = 8, @DanhSachGoi = @G;
GO
/*
  CN06. MaHV phải đến từ phiên hội viên đã xác thực.
  Đặt/sửa/hủy khóa cùng hóa đơn trước lịch. Đổi lịch giữ nguyên chủ vé và chi nhánh.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_DatLichHenSpa
    @MaHV INT,
    @MaHD INT,
    @MaKTV INT,
    @MaChuyenMon INT,
    @NgayHen DATE,
    @MaCa INT,
    @MaLichSpa INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Gọi thủ tục Spa ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaHV IS NULL OR @MaHD IS NULL OR @MaKTV IS NULL OR @MaChuyenMon IS NULL
       OR @NgayHen IS NULL OR @MaCa IS NULL
        THROW 56200, N'Thiếu thông tin đặt lịch Spa.', 1;

    DECLARE @MaCN INT, @NgayLap DATETIME2(0), @GioBatDau TIME(0), @GioKetThuc TIME(0);
    DECLARE @BatDauVN DATETIME2(7), @BatDauCuVN DATETIME2(7);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaCN = MaCN, @NgayLap = NgayLap
        FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHD = @MaHD AND MaHV = @MaHV AND KenhBan = N'TaiQuay';

        IF @MaCN IS NULL OR 1 <> (SELECT COUNT_BIG(*) FROM dbo.CHI_TIET_HOA_DON WITH (HOLDLOCK) WHERE MaHD = @MaHD)
           OR NOT EXISTS (
               SELECT 1 FROM dbo.CHI_TIET_HOA_DON ct WITH (HOLDLOCK)
               JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = ct.MaGoi
               WHERE ct.MaHD = @MaHD AND ct.SoLuong = 1 AND ct.MaSP IS NULL AND g.LoaiGoi = N'VeSpaLe'
           )
            THROW 56201, N'Cần hóa đơn vé Spa lẻ tại quầy thuộc đúng hội viên.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM dbo.KY_THUAT_VIEN WITH (UPDLOCK, HOLDLOCK)
            WHERE MaKTV = @MaKTV AND TrangThai = N'DangLamViec'
        ) OR NOT EXISTS (
            SELECT 1 FROM dbo.KTV_CHUYEN_MON WITH (HOLDLOCK)
            WHERE MaKTV = @MaKTV AND MaChuyenMon = @MaChuyenMon
        )
            THROW 56202, N'Kỹ thuật viên đang nghỉ hoặc không được phân công dịch vụ này.', 1;

        IF 1 <> (
            SELECT COUNT_BIG(*) FROM dbo.LICH_SU_DIEU_CHUYEN WITH (HOLDLOCK)
            WHERE MaNV = @MaKTV AND NgayBatDau <= @NgayHen
              AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayHen)
        ) OR NOT EXISTS (
            SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN WITH (HOLDLOCK)
            WHERE MaNV = @MaKTV AND MaCN = @MaCN AND NgayBatDau <= @NgayHen
              AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayHen)
        )
            THROW 56203, N'Kỹ thuật viên không công tác tại chi nhánh bán vé vào ngày hẹn.', 1;

        SELECT @GioBatDau = GioBatDau, @GioKetThuc = GioKetThuc
        FROM dbo.CA_DAY WITH (HOLDLOCK) WHERE MaCa = @MaCa;

        IF @GioBatDau IS NULL OR NOT EXISTS (
            SELECT 1 FROM dbo.CHI_NHANH WITH (HOLDLOCK)
            WHERE MaCN = @MaCN AND TrangThai = N'HoatDong'
              AND GioMoCua <= @GioBatDau AND GioDongCua >= @GioKetThuc
        )
            THROW 56204, N'Ca Spa hoặc giờ hoạt động chi nhánh không hợp lệ.', 1;

        SET @BatDauVN = DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), @GioBatDau),
                                      CONVERT(DATETIME2(7), @NgayHen));

        IF @MaLichSpa IS NOT NULL
        BEGIN
            SELECT @BatDauCuVN = DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), c.GioBatDau),
                                                               CONVERT(DATETIME2(7), l.NgayHen))
            FROM dbo.LICH_HEN_SPA l WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.CA_DAY c WITH (HOLDLOCK) ON c.MaCa = l.MaCa
            WHERE l.MaLichSpa = @MaLichSpa AND l.MaHV = @MaHV AND l.MaHD = @MaHD
              AND l.MaCN = @MaCN AND l.TrangThai = N'DaDat';
            IF @BatDauCuVN IS NULL
                THROW 56205, N'Chỉ được đổi lịch Đã đặt thuộc đúng hội viên và vé.', 1;
        END;

        IF EXISTS (
            SELECT 1 FROM dbo.LICH_HEN_SPA WITH (UPDLOCK, HOLDLOCK)
            WHERE MaHD = @MaHD AND TrangThai <> N'DaHuy'
              AND (@MaLichSpa IS NULL OR MaLichSpa <> @MaLichSpa)
        )
            THROW 56206, N'Vé đã được giữ chỗ hoặc đã sử dụng.', 1;

        -- Mã ca khác nhau vẫn có thể chồng giờ trong danh mục dùng chung.
        IF EXISTS (
            SELECT 1 FROM dbo.LICH_HEN_SPA l WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.CA_DAY c WITH (HOLDLOCK) ON c.MaCa = l.MaCa
            WHERE l.MaKTV = @MaKTV AND l.NgayHen = @NgayHen AND l.TrangThai <> N'DaHuy'
              AND (@MaLichSpa IS NULL OR l.MaLichSpa <> @MaLichSpa)
              AND c.GioBatDau < @GioKetThuc AND c.GioKetThuc > @GioBatDau
        )
            THROW 56207, N'Kỹ thuật viên đã có lịch trùng giờ.', 1;

        DECLARE @HienTaiUTC DATETIME2(7) = SYSUTCDATETIME();
        DECLARE @HienTaiVN DATETIME2(7) = DATEADD(HOUR, 7, @HienTaiUTC);
        -- NgayLap có độ chính xác giây. So cùng kiểu để khớp cách SQL Server làm tròn khi lưu.
        IF @NgayLap > CONVERT(DATETIME2(0), @HienTaiUTC) OR @BatDauVN <= @HienTaiVN
           OR (@BatDauCuVN IS NOT NULL AND @HienTaiVN > DATEADD(HOUR, -2, @BatDauCuVN))
            THROW 56208, N'Hóa đơn có ngày lập trong tương lai, ca đã bắt đầu hoặc đã quá hạn đổi lịch.', 1;

        IF @MaLichSpa IS NULL
        BEGIN
            INSERT dbo.LICH_HEN_SPA (MaHV, MaHD, MaCN, MaKTV, MaChuyenMon, NgayHen, MaCa)
            VALUES (@MaHV, @MaHD, @MaCN, @MaKTV, @MaChuyenMon, @NgayHen, @MaCa);
            SET @MaLichSpa = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
            UPDATE dbo.LICH_HEN_SPA
            SET MaKTV = @MaKTV, MaChuyenMon = @MaChuyenMon, NgayHen = @NgayHen, MaCa = @MaCa
            WHERE MaLichSpa = @MaLichSpa;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
/* CN06. Giải phóng vé bằng trạng thái DaHuy, giữ nguyên dịch vụ đã ghi. */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_HuyLichHenSpa
    @MaHV INT,
    @MaLichSpa INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Gọi thủ tục Spa ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    DECLARE @MaHD INT, @HoaDonKhoa INT, @BatDauVN DATETIME2(7);
    SELECT @MaHD = MaHD FROM dbo.LICH_HEN_SPA WHERE MaLichSpa = @MaLichSpa AND MaHV = @MaHV;
    IF @MaHD IS NULL
        THROW 56210, N'Không tìm thấy lịch Spa thuộc hội viên.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @HoaDonKhoa = MaHD FROM dbo.HOA_DON WITH (UPDLOCK, HOLDLOCK) WHERE MaHD = @MaHD;
        SELECT @BatDauVN = DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), c.GioBatDau),
                                                           CONVERT(DATETIME2(7), l.NgayHen))
        FROM dbo.LICH_HEN_SPA l WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.CA_DAY c WITH (HOLDLOCK) ON c.MaCa = l.MaCa
        WHERE l.MaLichSpa = @MaLichSpa AND l.MaHV = @MaHV AND l.MaHD = @HoaDonKhoa AND l.TrangThai = N'DaDat';

        IF @BatDauVN IS NULL
            THROW 56211, N'Chỉ được hủy lịch Spa đang ở trạng thái Đã đặt.', 1;
        DECLARE @HienTaiUTC DATETIME2(7) = SYSUTCDATETIME();
        IF DATEADD(HOUR, 7, @HienTaiUTC) > DATEADD(HOUR, -2, @BatDauVN)
            THROW 56212, N'Chỉ được hủy lịch Spa trước giờ bắt đầu ca ít nhất hai giờ.', 1;

        UPDATE dbo.LICH_HEN_SPA
        SET TrangThai = N'DaHuy', ThoiDiemHuy = DATETRUNC(SECOND, @HienTaiUTC)
        WHERE MaLichSpa = @MaLichSpa;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_DangKyHoiVien
 @HoTen NVARCHAR(100),@SDT VARCHAR(15),@CCCD VARCHAR(20),@NgaySinh DATE,
 @GioiTinh NVARCHAR(10),@MaCN INT,@MaNV INT,@Email VARCHAR(100)=NULL,@MaHV INT=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
 IF @@TRANCOUNT<>0 BEGIN RAISERROR(N'Đăng ký hội viên phải gọi ngoài transaction.',16,1);RETURN;END;
 SET XACT_ABORT ON;
 SET @MaHV=NULL;
 SELECT @HoTen=LTRIM(RTRIM(@HoTen)),@SDT=LTRIM(RTRIM(@SDT)),@CCCD=LTRIM(RTRIM(@CCCD)),@Email=NULLIF(LTRIM(RTRIM(@Email)),'');
 DECLARE @Now DATETIME2(0)=SYSUTCDATETIME(),@Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())),@Hang INT;
 IF NULLIF(@HoTen,N'') IS NULL OR NULLIF(@SDT,'') IS NULL OR NULLIF(@CCCD,'') IS NULL OR @NgaySinh IS NULL
  OR @GioiTinh IS NULL OR @GioiTinh NOT IN(N'Nam',N'Nu',N'Khac') OR @MaCN IS NULL OR @MaNV IS NULL
  THROW 59300,N'Thiếu hoặc sai thông tin hội viên.',1;
 IF @NgaySinh>DATEADD(YEAR,-16,@Ngay) THROW 59301,N'Hội viên phải đủ 16 tuổi vào ngày đăng ký.',1;
 BEGIN TRY
  BEGIN TRANSACTION;
  IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_SU ns WITH(HOLDLOCK) JOIN dbo.CHUC_VU cv WITH(HOLDLOCK) ON cv.MaChucVu=ns.MaChucVu
   JOIN dbo.LICH_SU_DIEU_CHUYEN dc WITH(HOLDLOCK) ON dc.MaNV=ns.MaNV JOIN dbo.CHI_NHANH cn WITH(HOLDLOCK) ON cn.MaCN=dc.MaCN
   WHERE ns.MaNV=@MaNV AND cv.TenCV=N'LeTan' AND dc.MaCN=@MaCN AND cn.TrangThai=N'HoatDong'
    AND dc.NgayBatDau<=@Ngay AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@Ngay))
   THROW 59302,N'Cần lễ tân công tác tại chi nhánh đăng ký đang hoạt động.',1;
  SELECT @Hang=MaHang FROM dbo.HANG_HOI_VIEN WITH(HOLDLOCK) WHERE TenHang=N'Silver' AND ChiTieuTu=0;
  IF @Hang IS NULL THROW 59303,N'Chưa có cấu hình hạng Silver với ngưỡng từ 0.',1;
  IF EXISTS(SELECT 1 FROM dbo.HOI_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE SDT=@SDT OR CCCD=@CCCD OR (@Email IS NOT NULL AND Email=@Email))
   THROW 59304,N'SĐT, CCCD hoặc email đã thuộc hội viên khác.',1;
  INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,NgaySinh,GioiTinh,Email,NgayDangKy,MaCN,MaNV)
  VALUES(@HoTen,@SDT,@CCCD,@NgaySinh,@GioiTinh,@Email,@Now,@MaCN,@MaNV);
  SET @MaHV=CONVERT(INT,SCOPE_IDENTITY());
  INSERT dbo.TAI_KHOAN_LOYALTY(MaHV,MaHang,DiemHienTai) VALUES(@MaHV,@Hang,0);
  COMMIT;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  SET @MaHV=NULL;
  THROW;
 END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_QuanLyTheHoiVien
 @MaHV INT,@ThaoTac VARCHAR(10),@MaThe INT=NULL,@MaTheMoi INT=NULL OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
 IF @@TRANCOUNT<>0 BEGIN RAISERROR(N'Quản lý thẻ phải gọi ngoài transaction.',16,1);RETURN;END;
 SET XACT_ABORT ON;
 SET @MaTheMoi=NULL;
 IF @MaHV IS NULL OR @ThaoTac IS NULL OR @ThaoTac NOT IN('CAP','KHOA','MO_KHOA')
  THROW 59310,N'Thao tác thẻ chỉ nhận CAP/KHOA/MO_KHOA.',1;
 BEGIN TRY
  BEGIN TRANSACTION;
  -- Khóa cùng hội viên để hai yêu cầu cấp/mở khóa không tạo hai thẻ hoạt động.
  IF NOT EXISTS(SELECT 1 FROM dbo.HOI_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE MaHV=@MaHV)
   THROW 59311,N'Không có hội viên.',1;
  IF @ThaoTac='KHOA'
  BEGIN
   UPDATE dbo.THE_HOI_VIEN SET TrangThai=N'Khoa' WHERE MaThe=@MaThe AND MaHV=@MaHV;
   IF @@ROWCOUNT<>1 THROW 59312,N'Thẻ không thuộc hội viên.',1;
  END
  ELSE
  BEGIN
   -- BR-MBR04: cần ít nhất một đăng ký đã mua; không đòi gói hiện tại còn hạn.
   IF NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI dk WITH(HOLDLOCK) JOIN dbo.HOA_DON hd WITH(HOLDLOCK) ON hd.MaHD=dk.MaHD AND hd.MaHV=dk.MaHV
    WHERE dk.MaHV=@MaHV AND hd.NgayLap<=CONVERT(DATETIME2(0),SYSUTCDATETIME())
    AND EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON ct WITH(HOLDLOCK) WHERE ct.MaHD=hd.MaHD AND ct.MaGoi=dk.MaGoi AND ct.SoLuong>0))
    THROW 59313,N'Chỉ cấp/mở thẻ sau khi có đăng ký gói đã thanh toán.',1;
   IF EXISTS(SELECT 1 FROM dbo.THE_HOI_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE MaHV=@MaHV AND TrangThai=N'DangHoatDong'
     AND (@ThaoTac='CAP' OR MaThe<>@MaThe)) THROW 59314,N'Hội viên đã có thẻ hoạt động.',1;
   IF @ThaoTac='CAP'
   BEGIN
    INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,NgayKichHoat,TrangThai)
    VALUES(@MaHV,CONVERT(VARCHAR(36),NEWID()),SYSUTCDATETIME(),N'DangHoatDong');
    SET @MaTheMoi=CONVERT(INT,SCOPE_IDENTITY());
   END
   ELSE
   BEGIN
    UPDATE dbo.THE_HOI_VIEN SET TrangThai=N'DangHoatDong' WHERE MaThe=@MaThe AND MaHV=@MaHV;
    IF @@ROWCOUNT<>1 THROW 59312,N'Thẻ không thuộc hội viên.',1;
    SET @MaTheMoi=@MaThe;
   END;
  END;
  COMMIT;
 END TRY
 BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  SET @MaTheMoi=NULL;THROW;
 END CATCH;
END;
GO
-- CN04/CN05/CN07. Thủ tục dbo chỉ cho lớp gọi tin cậy; quyền qua hv_api.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuTinhTrangGoi
 @MaHV INT=NULL,@SDT VARCHAR(15)=NULL,@CCCD VARCHAR(20)=NULL,@MaQR VARCHAR(255)=NULL,@MaThe INT=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF (CASE WHEN @MaHV IS NULL THEN 0 ELSE 1 END+CASE WHEN @SDT IS NULL THEN 0 ELSE 1 END+
  CASE WHEN @CCCD IS NULL THEN 0 ELSE 1 END+CASE WHEN @MaQR IS NULL THEN 0 ELSE 1 END+CASE WHEN @MaThe IS NULL THEN 0 ELSE 1 END)<>1
  THROW 59320,N'Tra cứu chi tiết bằng đúng một định danh.',1;
 DECLARE @HV INT=@MaHV,@Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
 IF @SDT IS NOT NULL SELECT @HV=MaHV FROM dbo.HOI_VIEN WHERE SDT=@SDT;
 IF @CCCD IS NOT NULL SELECT @HV=MaHV FROM dbo.HOI_VIEN WHERE CCCD=@CCCD;
 IF @MaQR IS NOT NULL SELECT @HV=MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR=@MaQR;
 IF @MaThe IS NOT NULL SELECT @HV=MaHV FROM dbo.THE_HOI_VIEN WHERE MaThe=@MaThe;
 SELECT h.MaHV,h.HoTen,h.SDT,h.CCCD,h.MaCN,t.MaThe,t.MaQR,t.TrangThai TrangThaiThe
 FROM dbo.HOI_VIEN h LEFT JOIN dbo.THE_HOI_VIEN t ON t.MaHV=h.MaHV WHERE h.MaHV=@HV ORDER BY t.MaThe DESC;
 SELECT dk.*,g.TenGoi,g.LoaiGoi,
 CONVERT(BIT,CASE WHEN dk.TrangThai=N'DangHoatDong' AND dk.NgayBatDau<=@Ngay
  AND ((g.LoaiGoi=N'TronGoi' AND dk.NgayHetHan>=@Ngay) OR (g.LoaiGoi=N'GoiPT' AND dk.SoBuoiConLai>0)) THEN 1 ELSE 0 END) ConHieuLuc,
 CASE WHEN g.LoaiGoi=N'GoiPT' THEN dk.SoBuoiConLai-(SELECT COUNT(*) FROM dbo.LICH_HEN_PT lh WHERE lh.MaDK=dk.MaDK AND lh.TrangThai=N'DaDat') END SoBuoiKhaDung
 FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi WHERE dk.MaHV=@HV ORDER BY dk.NgayDangKy DESC,dk.MaDK DESC;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_DanhSachCheckInTheoGio
 @MaCN INT,@NgayVN DATE,@TuGio INT=0,@DenGio INT=24
AS
BEGIN
 SET NOCOUNT ON;
 IF @MaCN IS NULL OR @NgayVN IS NULL OR @TuGio IS NULL OR @DenGio IS NULL OR @TuGio<0 OR @DenGio>24 OR @TuGio>=@DenGio
  THROW 59321,N'Chọn chi nhánh, ngày và khoảng giờ [0,24) hợp lệ.',1;
 DECLARE @Tu DATETIME2(0)=DATEADD(HOUR,@TuGio-7,CONVERT(DATETIME2(0),@NgayVN)),
 @Den DATETIME2(0)=DATEADD(HOUR,@DenGio-7,CONVERT(DATETIME2(0),@NgayVN));
 SELECT l.MaCheckIn,l.MaHV,h.HoTen,l.MaCN,l.MaThietBi,l.GioVao GioVaoUTC,DATEADD(HOUR,7,l.GioVao) GioVaoVN
 FROM dbo.LICH_SU_CHECKIN l JOIN dbo.HOI_VIEN h ON h.MaHV=l.MaHV
 WHERE l.MaCN=@MaCN AND l.GioVao>=@Tu AND l.GioVao<@Den ORDER BY l.GioVao,l.MaCheckIn;
 SELECT DATEPART(HOUR,DATEADD(HOUR,7,l.GioVao)) GioVN,COUNT_BIG(*) SoLuot,COUNT(DISTINCT l.MaHV) SoHoiVien
 FROM dbo.LICH_SU_CHECKIN l WHERE l.MaCN=@MaCN AND l.GioVao>=@Tu AND l.GioVao<@Den
 GROUP BY DATEPART(HOUR,DATEADD(HOUR,7,l.GioVao)) ORDER BY GioVN;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_HoiVienCanChamSoc @MaCN INT=NULL,@NgayVN DATE=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF @NgayVN IS NULL SET @NgayVN=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
 ;WITH lastvisit AS (SELECT MaHV,MAX(GioVao) LanCuoi FROM dbo.LICH_SU_CHECKIN
  WHERE GioVao<DATEADD(HOUR,17,CONVERT(DATETIME2(0),@NgayVN)) GROUP BY MaHV),
 ds AS (
 SELECT h.MaHV,h.HoTen,h.SDT,dk.MaDK,g.LoaiGoi,dk.NgayHetHan,dk.SoBuoiConLai,v.LanCuoi,
 CONVERT(BIT,CASE WHEN (g.LoaiGoi=N'TronGoi' AND dk.NgayHetHan BETWEEN @NgayVN AND DATEADD(DAY,7,@NgayVN))
  OR (g.LoaiGoi=N'GoiPT' AND dk.SoBuoiConLai<=3) THEN 1 ELSE 0 END) SapHet,
 CONVERT(BIT,CASE WHEN (v.LanCuoi IS NOT NULL AND DATEDIFF(DAY,CONVERT(DATE,DATEADD(HOUR,7,v.LanCuoi)),@NgayVN)>=30)
  OR (v.LanCuoi IS NULL AND DATEDIFF(DAY,dk.NgayBatDau,@NgayVN)>30) THEN 1 ELSE 0 END) LauNgayChuaQuayLai
 FROM dbo.HOI_VIEN h JOIN dbo.DANG_KY_GOI dk ON dk.MaHV=h.MaHV JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
 LEFT JOIN lastvisit v ON v.MaHV=h.MaHV
 WHERE dk.TrangThai=N'DangHoatDong' AND dk.NgayBatDau<=@NgayVN
  AND ((g.LoaiGoi=N'TronGoi' AND dk.NgayHetHan>=@NgayVN AND (@MaCN IS NULL OR h.MaCN=@MaCN))
    OR (g.LoaiGoi=N'GoiPT' AND dk.SoBuoiConLai>0 AND (@MaCN IS NULL OR dk.MaCN=@MaCN)))
 ) SELECT * FROM ds WHERE SapHet=1 OR LauNgayChuaQuayLai=1 ORDER BY MaHV,MaDK;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemLichSuHoiVien @MaHV INT,@TuNgayVN DATE,@DenNgayVN DATE
AS
BEGIN
 SET NOCOUNT ON;
 IF @MaHV IS NULL OR @TuNgayVN IS NULL OR @DenNgayVN IS NULL OR @TuNgayVN>=@DenNgayVN THROW 59322,N'Khoảng lịch sử [từ,đến) không hợp lệ.',1;
 DECLARE @Tu DATETIME2(0)=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@TuNgayVN)),@Den DATETIME2(0)=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@DenNgayVN));
 SELECT MaCheckIn,MaHV,MaCN,MaThietBi,GioVao FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@MaHV AND GioVao>=@Tu AND GioVao<@Den ORDER BY GioVao DESC,MaCheckIn DESC;
 SELECT lh.MaLichHen,bt.MaBuoiTap,lh.MaHV,lh.NgayTap,lh.MaCa,lh.MaCN,lh.MaHLV,ns.HoTen TenHLV,bt.NoiDungTap,bt.GhiChuTienDo,
 dg.MaDanhGia,dg.SoSao,dg.NhanXet,dg.NgayDanhGia,CONVERT(BIT,CASE WHEN dg.MaDanhGia IS NULL THEN 0 ELSE 1 END) DaDanhGia
 FROM dbo.LICH_HEN_PT lh JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen JOIN dbo.NHAN_SU ns ON ns.MaNV=lh.MaHLV
 LEFT JOIN dbo.DANH_GIA_PT dg ON dg.MaBuoiTap=bt.MaBuoiTap WHERE lh.MaHV=@MaHV AND lh.TrangThai=N'HoanThanh' AND lh.NgayTap>=@TuNgayVN AND lh.NgayTap<@DenNgayVN ORDER BY lh.NgayTap DESC,lh.MaLichHen DESC;
 SELECT MaInBody,MaHV,MaHLV,MaBuoiTap,NgayDo,ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM,BMI,GhiChu FROM dbo.CHI_SO_THE_HINH WHERE MaHV=@MaHV AND NgayDo>=@TuNgayVN AND NgayDo<@DenNgayVN ORDER BY NgayDo DESC,MaInBody DESC;
 SELECT dk.MaDK,dk.MaHV,dk.MaGoi,g.TenGoi,g.LoaiGoi,dk.MaCN,dk.NgayDangKy,dk.NgayBatDau,dk.NgayHetHan,dk.SoBuoiTong,dk.SoBuoiConLai,dk.TrangThai
 FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi WHERE dk.MaHV=@MaHV ORDER BY dk.NgayDangKy DESC,dk.MaDK DESC;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemLichSpaHoiVien @MaHV INT,@TuNgay DATE,@DenNgay DATE
AS
BEGIN
 SET NOCOUNT ON;
 IF @MaHV IS NULL OR @TuNgay IS NULL OR @DenNgay IS NULL OR @TuNgay>=@DenNgay THROW 59322,N'Khoảng ngày không hợp lệ.',1;
 SELECT l.*,cm.TenChuyenMon,c.GioBatDau,c.GioKetThuc FROM dbo.LICH_HEN_SPA l
 JOIN dbo.CHUYEN_MON cm ON cm.MaChuyenMon=l.MaChuyenMon JOIN dbo.CA_DAY c ON c.MaCa=l.MaCa
 WHERE l.MaHV=@MaHV AND l.NgayHen>=@TuNgay AND l.NgayHen<@DenNgay ORDER BY l.NgayHen,l.MaCa,l.MaLichSpa;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuCaSpa @MaCN INT,@MaChuyenMon INT,@NgayHen DATE
AS
BEGIN
 SET NOCOUNT ON;
 IF @MaCN IS NULL OR @MaChuyenMon IS NULL OR @NgayHen IS NULL THROW 59323,N'Thiếu chi nhánh, dịch vụ hoặc ngày Spa.',1;
 SELECT k.MaKTV,ns.HoTen,c.MaCa,c.GioBatDau,c.GioKetThuc FROM dbo.KY_THUAT_VIEN k JOIN dbo.NHAN_SU ns ON ns.MaNV=k.MaKTV
 JOIN dbo.KTV_CHUYEN_MON km ON km.MaKTV=k.MaKTV AND km.MaChuyenMon=@MaChuyenMon
 CROSS JOIN dbo.CA_DAY c JOIN dbo.CHI_NHANH cn ON cn.MaCN=@MaCN
 WHERE k.TrangThai=N'DangLamViec' AND cn.TrangThai=N'HoatDong'
 AND c.GioBatDau>=cn.GioMoCua AND c.GioKetThuc<=cn.GioDongCua
 AND DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME,'00:00'),c.GioBatDau),CONVERT(DATETIME2,@NgayHen))>DATEADD(HOUR,7,SYSUTCDATETIME())
 AND EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=k.MaKTV AND dc.MaCN=@MaCN AND dc.NgayBatDau<=@NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@NgayHen))
 AND NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA l JOIN dbo.CA_DAY old ON old.MaCa=l.MaCa WHERE l.MaKTV=k.MaKTV AND l.NgayHen=@NgayHen AND l.TrangThai<>N'DaHuy' AND old.GioBatDau<c.GioKetThuc AND old.GioKetThuc>c.GioBatDau)
 ORDER BY k.MaKTV,c.GioBatDau;
END;
GO
-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_LapHoaDonBanLe
    @MaCN          INT,
    @MaNV          INT,                         -- nhân viên bán hàng lập hóa đơn
    @PhuongThucTT  NVARCHAR(20),                -- TienMat / The / VNPay
    @DanhSachSP    dbo.DS_SAN_PHAM_BAN READONLY,
    @MaHV          INT          = NULL,         -- NULL: khách vãng lai, không tích điểm
    @MaDoi         INT          = NULL,         -- lượt đổi voucher muốn dùng
    @NgayLapUTC    DATETIME2(0) = NULL,         -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/nạp lại
    @MaHD          INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaHD = NULL;

    IF @NgayLapUTC IS NULL
        SET @NgayLapUTC = SYSUTCDATETIME();

    -- ===== A. Kiểm tra đầu vào không cần đọc bảng =====
    IF @PhuongThucTT IS NULL OR @PhuongThucTT NOT IN (N'TienMat', N'The', N'VNPay')
        THROW 59101, N'Phương thức thanh toán phải là TienMat, The hoặc VNPay (RB-DOM-07).', 1;

    IF NOT EXISTS (SELECT 1 FROM @DanhSachSP)
        THROW 59102, N'Hóa đơn phải có ít nhất một sản phẩm (BR-BILL04).', 1;

    IF EXISTS (SELECT 1 FROM @DanhSachSP WHERE MaSP IS NULL OR SoLuong IS NULL OR SoLuong <= 0)
        THROW 59103, N'Mỗi dòng phải có mã sản phẩm và số lượng lớn hơn 0 (RB-DOM-10).', 1;

    -- Gom các dòng cùng sản phẩm trước khi kiểm tra tồn (RB-REL-06).
    DECLARE @Gom TABLE
    (
        MaSP     INT           NOT NULL PRIMARY KEY,
        SoLuong  INT           NOT NULL,
        DonGia   DECIMAL(18,0) NULL,
        TonTruoc INT           NULL
    );
    INSERT @Gom (MaSP, SoLuong)
    SELECT MaSP, SUM(SoLuong)
    FROM @DanhSachSP
    GROUP BY MaSP;

    DECLARE @Msg NVARCHAR(2048), @TongTien DECIMAL(18,0), @GiamGia DECIMAL(18,0), @SoDong INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- ===== B. Chi nhánh, hội viên, người lập =====
        IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
            THROW 59104, N'Chi nhánh không tồn tại.', 1;

        IF @MaHV IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
            THROW 59105, N'Hội viên không tồn tại.', 1;

        EXEC dbo.sp_KiemTraNguoiLapHoaDon
            @MaNV = @MaNV, @MaCN = @MaCN, @NgayLapUTC = @NgayLapUTC, @TenCV = N'NhanVienBanHang';

        -- ===== C. Giá bán hiện tại =====
        UPDATE g
        SET DonGia = sp.GiaBan
        FROM @Gom g
        JOIN dbo.SAN_PHAM sp ON sp.MaSP = g.MaSP;

        IF EXISTS (SELECT 1 FROM @Gom WHERE DonGia IS NULL)
            THROW 59106, N'Có sản phẩm không tồn tại.', 1;

        -- ===== D. Khóa và kiểm tra tồn của chi nhánh (RB-REL-06) =====
        -- UPDLOCK + HOLDLOCK giữ dòng tồn đến hết transaction để giao dịch khác không bán chồng.
        UPDATE g
        SET TonTruoc = tk.SoLuongTon
        FROM @Gom g
        JOIN dbo.TON_KHO tk WITH (UPDLOCK, HOLDLOCK)
          ON tk.MaCN = @MaCN AND tk.MaSP = g.MaSP;

        IF EXISTS (SELECT 1 FROM @Gom WHERE TonTruoc IS NULL OR TonTruoc < SoLuong)
        BEGIN
            SELECT @Msg = N'Không đủ tồn kho (RB-REL-06): '
                + STRING_AGG(CONCAT(N'MaSP ', MaSP, N' cần ', SoLuong, N', còn ', ISNULL(TonTruoc, 0)), N'; ')
            FROM @Gom
            WHERE TonTruoc IS NULL OR TonTruoc < SoLuong;
            THROW 59107, @Msg, 1;
        END;

        -- ===== E. Tính tiền và voucher =====
        SELECT @TongTien = SUM(SoLuong * DonGia) FROM @Gom;

        EXEC dbo.sp_KiemTraVoucherHoaDon
            @MaDoi = @MaDoi, @MaHV = @MaHV, @NgayLapUTC = @NgayLapUTC,
            @TongTien = @TongTien, @GiamGia = @GiamGia OUTPUT;

        -- ===== F. Ghi hóa đơn, chi tiết (ThanhTien là cột tính sẵn) =====
        INSERT dbo.HOA_DON (NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
        VALUES (@NgayLapUTC, @MaHV, @MaNV, @MaCN, N'TaiQuay', @PhuongThucTT, @TongTien, @GiamGia, @MaDoi);

        SET @MaHD = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.CHI_TIET_HOA_DON (MaHD, MaGoi, MaSP, SoLuong, DonGia)
        SELECT @MaHD, NULL, MaSP, SoLuong, DonGia
        FROM @Gom
        ORDER BY MaSP;

        -- ===== G. Trừ tồn đúng một lần (BR-INV02, RB-DOM-09) =====
        UPDATE tk
        SET SoLuongTon = tk.SoLuongTon - g.SoLuong
        FROM dbo.TON_KHO tk
        JOIN @Gom g ON g.MaSP = tk.MaSP
        WHERE tk.MaCN = @MaCN;

        SET @SoDong = @@ROWCOUNT;
        IF @SoDong <> (SELECT COUNT(*) FROM @Gom)
            THROW 59108, N'Số dòng tồn kho được trừ không khớp số sản phẩm bán.', 1;

        -- ===== H. Điểm và chi tiêu tháng (không xét hạng) =====
        EXEC dbo.sp_GhiLoyaltyHoaDon @MaHD = @MaHD;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SET @MaHD = NULL;
        THROW;
    END CATCH;
END;
GO
-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- cũng gọi trực tiếp được để kiểm thử hoặc chạy bù.
-- Mã lỗi: 593xx.

-- Cửa sổ xét: tháng chứa ngày chạy (UTC+7) và 11 tháng trước, đọc từ CHI_TIEU_THANG_HOI_VIEN.
-- Tài khoản không có dòng chi tiêu trong cửa sổ có chi tiêu 0 (Silver).
-- Chỉ ghi LICH_SU_THAY_DOI_HANG khi hạng đổi. Chạy lại cùng đêm không đổi gì thêm.
CREATE OR ALTER PROCEDURE dbo.sp_XetHangLoyalty
    @NgayChayUTC   DATETIME2(0) = NULL,     -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/chạy bù
    @SoTaiKhoanXet INT          = NULL OUTPUT,
    @SoLenHang     INT          = NULL OUTPUT,
    @SoXuongHang   INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT @SoTaiKhoanXet = 0, @SoLenHang = 0, @SoXuongHang = 0;

    IF @NgayChayUTC IS NULL
        SET @NgayChayUTC = SYSUTCDATETIME();

    DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayChayUTC));
    DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
    DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
    -- Tách năm/tháng hai đầu cửa sổ, cùng kiểu cột Nam/Thang, để lọc thẳng trên cột (không bọc hàm).
    DECLARE @NamDau  SMALLINT = YEAR(@ThangDau),  @ThangDauSo  TINYINT = MONTH(@ThangDau);
    DECLARE @NamCuoi SMALLINT = YEAR(@ThangCuoi), @ThangCuoiSo TINYINT = MONTH(@ThangCuoi);

    CREATE TABLE #Xet
    (
        MaTK       INT           NOT NULL PRIMARY KEY,
        MaHangCu   INT           NOT NULL,
        ChiTieu12T DECIMAL(18,0) NOT NULL,
        MaHangMoi  INT           NULL
    );

    BEGIN TRY
        BEGIN TRANSACTION;

        -- ===== A. Chỉ một lượt xét hạng chạy tại một thời điểm =====
        DECLARE @KhoaJob INT;
        EXEC @KhoaJob = sys.sp_getapplock
            @Resource = N'FitLife_XetHangLoyalty', @LockMode = N'Exclusive',
            @LockOwner = N'Transaction', @LockTimeout = 0;
        IF @KhoaJob < 0
            THROW 59302, N'Đang có lượt xét hạng khác chạy. Thử lại sau.', 1;

        -- ===== B. Bảng ngưỡng phải phủ liền từ 0, không hở, không chồng (BR-LOY04) =====
        -- HOLDLOCK giữ ngưỡng không đổi cho đến khi xét xong.
        IF NOT EXISTS (SELECT 1 FROM dbo.HANG_HOI_VIEN WITH (HOLDLOCK) WHERE ChiTieuTu = 0)
           OR (SELECT COUNT(*) FROM dbo.HANG_HOI_VIEN WITH (HOLDLOCK) WHERE ChiTieuDen IS NULL) <> 1
           OR EXISTS (
                SELECT 1 FROM dbo.HANG_HOI_VIEN h WITH (HOLDLOCK)
                WHERE h.ChiTieuDen IS NOT NULL
                  AND NOT EXISTS (SELECT 1 FROM dbo.HANG_HOI_VIEN n WITH (HOLDLOCK) WHERE n.ChiTieuTu = h.ChiTieuDen))
           OR EXISTS (
                SELECT 1
                FROM dbo.HANG_HOI_VIEN a WITH (HOLDLOCK)
                JOIN dbo.HANG_HOI_VIEN b WITH (HOLDLOCK) ON b.MaHang <> a.MaHang
                WHERE a.ChiTieuTu < ISNULL(b.ChiTieuDen, 999999999999999999)
                  AND b.ChiTieuTu < ISNULL(a.ChiTieuDen, 999999999999999999))
            THROW 59301, N'Bảng ngưỡng hạng phải bắt đầu từ 0, liền nhau, không chồng lấn và có đúng một hạng không giới hạn trên (BR-LOY04).', 1;

        -- ===== C. Chi tiêu 12 tháng của từng tài khoản =====
        INSERT #Xet (MaTK, MaHangCu, ChiTieu12T)
        SELECT tk.MaTK, tk.MaHang, ISNULL(SUM(ct.TongChiTieu), 0)
        FROM dbo.TAI_KHOAN_LOYALTY tk
        LEFT JOIN dbo.CHI_TIEU_THANG_HOI_VIEN ct
               ON ct.MaHV = tk.MaHV
              -- Cửa sổ đúng 12 tháng liên tiếp nên nằm trong tối đa 2 năm.
              -- Khi @NamDau = @NamCuoi thì @ThangDauSo = 1, @ThangCuoiSo = 12 nên vẫn lấy đủ cả năm.
              AND (   (ct.Nam = @NamDau  AND ct.Thang >= @ThangDauSo)
                   OR (ct.Nam = @NamCuoi AND ct.Thang <= @ThangCuoiSo))
        GROUP BY tk.MaTK, tk.MaHang;

        -- ===== D. Đối chiếu ngưỡng: ChiTieuTu <= chi tiêu < ChiTieuDen =====
        -- Đọc bảng ngưỡng MỘT lần ra biến (thứ tự theo ChiTieuTu), rồi xếp hạng bằng CASE.
        -- Trước đây nối khoảng với HANG_HOI_VIEN làm SQL Server seek bảng ngưỡng một lần cho
        -- Ngưỡng vẫn lấy từ bảng, không gõ cứng số tiền; mục B đã bảo đảm ngưỡng liền từ 0.
        DECLARE @Hang1 INT, @Hang2 INT, @Hang3 INT,
                @Nguong2 DECIMAL(18,0), @Nguong3 DECIMAL(18,0);
        WITH h AS (
            SELECT MaHang, ChiTieuTu, ROW_NUMBER() OVER (ORDER BY ChiTieuTu) AS Bac
            FROM dbo.HANG_HOI_VIEN
        )
        SELECT @Hang1   = MAX(IIF(Bac = 1, MaHang, NULL)),
               @Hang2   = MAX(IIF(Bac = 2, MaHang, NULL)),
               @Nguong2 = MAX(IIF(Bac = 2, ChiTieuTu, NULL)),
               @Hang3   = MAX(IIF(Bac = 3, MaHang, NULL)),
               @Nguong3 = MAX(IIF(Bac = 3, ChiTieuTu, NULL))
        FROM h;

        UPDATE #Xet
        SET MaHangMoi = CASE WHEN ChiTieu12T >= @Nguong3 THEN @Hang3
                             WHEN ChiTieu12T >= @Nguong2 THEN @Hang2
                             ELSE @Hang1 END;

        IF EXISTS (SELECT 1 FROM #Xet WHERE MaHangMoi IS NULL)
            THROW 59303, N'Có tài khoản không xác định được hạng mới.', 1;

        -- ===== E. Ghi lịch sử và cập nhật hạng, chỉ khi hạng đổi (BR-LOY05) =====
        INSERT dbo.LICH_SU_THAY_DOI_HANG (MaTK, MaHangCu, MaHangMoi, NgayDoiHang)
        SELECT tk.MaTK, tk.MaHang, x.MaHangMoi, @NgayChayUTC
        FROM #Xet x
        JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK = x.MaTK
        WHERE tk.MaHang <> x.MaHangMoi;

        UPDATE tk
        SET MaHang = x.MaHangMoi
        FROM dbo.TAI_KHOAN_LOYALTY tk
        JOIN #Xet x ON x.MaTK = tk.MaTK
        WHERE tk.MaHang <> x.MaHangMoi;

        -- Đếm lên/xuống theo bậc hạng (1 < 2 < 3), không nối lại HANG_HOI_VIEN cho từng tài khoản.
        SELECT @SoTaiKhoanXet = COUNT(*),
               @SoLenHang     = ISNULL(SUM(IIF(b.Moi > b.Cu, 1, 0)), 0),
               @SoXuongHang   = ISNULL(SUM(IIF(b.Moi < b.Cu, 1, 0)), 0)
        FROM #Xet x
        CROSS APPLY (SELECT CASE x.MaHangCu  WHEN @Hang1 THEN 1 WHEN @Hang2 THEN 2 WHEN @Hang3 THEN 3 END AS Cu,
                            CASE x.MaHangMoi WHEN @Hang1 THEN 1 WHEN @Hang2 THEN 2 WHEN @Hang3 THEN 3 END AS Moi) b;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SELECT @SoTaiKhoanXet = 0, @SoLenHang = 0, @SoXuongHang = 0;
        THROW;
    END CATCH;
END;
GO
--   CN11  dbo.sp_TraCuuTonKho              Nhân viên bán hàng tra cứu tồn kho chi nhánh mình
--   CN12  dbo.sp_TraCuuLoyaltyHoiVien      Hội viên xem điểm, hạng, chi tiêu, lịch sử
--   CN13  dbo.sp_DanhSachUuDaiDoiDuoc      Danh sách ưu đãi đang mở đổi
--         dbo.sp_DoiDiemLayVoucher         Đổi điểm lấy voucher
--   CN15  dbo.sp_BaoCaoTonKho              Quản lý xem tồn kho chi nhánh mình
--   CN17  dbo.sp_LapPhieuKho               Nhập kho / điều chỉnh tồn kho
--         dbo.sp_TraCuuPhieuKho            Tra cứu phiếu kho đã lập
--
-- Thời điểm lưu theo UTC; ngày nghiệp vụ theo giờ Việt Nam (UTC+7).
-- Mã lỗi: 595xx đổi voucher, 596xx kho, 597xx tra cứu Loyalty, 598xx báo cáo tồn.
-- Danh tính người gọi (@MaNV, @MaHV) do điểm gọi tin cậy truyền vào: API lấy từ phiên đăng nhập,

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- ============================================================
-- 0. Dùng chung
-- ============================================================

-- Kiểu bảng dòng phiếu kho. Khác DS_SAN_PHAM_BAN vì phiếu điều chỉnh cho phép số âm.
-- Không đặt khóa chính để thủ tục tự phát hiện sản phẩm lặp và báo lỗi rõ.
IF TYPE_ID(N'dbo.DS_DONG_PHIEU_KHO') IS NULL
    CREATE TYPE dbo.DS_DONG_PHIEU_KHO AS TABLE
    (
        MaSP    INT NULL,
        SoLuong INT NULL
    );
GO
-- Nhân sự và chi nhánh công tác vào một ngày (UTC+7).
-- Trả 0 dòng nếu chưa vào làm hoặc không có kỳ công tác phủ ngày đó.
-- Trigger chống chồng kỳ của Mỹ bảo đảm tối đa một kỳ công tác phủ một ngày.
CREATE OR ALTER FUNCTION dbo.fn_CongTacNhanSu
(
    @MaNV   INT,
    @NgayVN DATE
)
RETURNS TABLE
AS
RETURN
    SELECT ns.MaNV, cv.TenCV, ct.MaCN
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN ct
      ON ct.MaNV = ns.MaNV
     AND ct.NgayBatDau <= @NgayVN
     AND (ct.NgayKetThuc IS NULL OR ct.NgayKetThuc >= @NgayVN)
    WHERE ns.MaNV = @MaNV
      AND ns.NgayVaoLam <= @NgayVN;
GO
-- ============================================================
-- 1. CN11 — Tra cứu tồn kho (BR-CN11-04, BR-CN11-05, BR-INV01, BR-INV02)
-- ============================================================
-- Nhân viên bán hàng chỉ tra cứu tồn kho chi nhánh mình đang công tác.
-- Trả mọi sản phẩm (lọc theo danh mục/từ khóa); sản phẩm chưa có dòng TON_KHO hiện tồn 0.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuTonKho
    @MaNV        INT,
    @MaCN        INT,
    @MaDM        INT           = NULL,     -- NULL: mọi danh mục
    @TuKhoa      NVARCHAR(100) = NULL,     -- một phần tên sản phẩm
    @ThoiDiemUTC DATETIME2(0)  = NULL      -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử
AS
BEGIN
    SET NOCOUNT ON;

    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));
    SET @TuKhoa = NULLIF(LTRIM(RTRIM(@TuKhoa)), N'');

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
        THROW 59601, N'Chi nhánh không tồn tại.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.fn_CongTacNhanSu(@MaNV, @NgayVN)
                   WHERE TenCV = N'NhanVienBanHang' AND MaCN = @MaCN)
        THROW 59602, N'Chỉ nhân viên bán hàng đang công tác tại chi nhánh mới tra cứu được tồn kho của chi nhánh đó (BR-CN11-04).', 1;

    IF @MaDM IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC_SP WHERE MaDM = @MaDM)
        THROW 59603, N'Danh mục sản phẩm không tồn tại.', 1;

    SELECT sp.MaSP, sp.TenSP, dm.MaDM, dm.TenDM, sp.GiaBan,
           ISNULL(tk.SoLuongTon, 0) AS SoLuongTon
    FROM dbo.SAN_PHAM sp
    JOIN dbo.DANH_MUC_SP dm ON dm.MaDM = sp.MaDM
    LEFT JOIN dbo.TON_KHO tk ON tk.MaCN = @MaCN AND tk.MaSP = sp.MaSP
    WHERE (@MaDM IS NULL OR sp.MaDM = @MaDM)
      -- So khớp không phân biệt hoa/thường và dấu, không phụ thuộc collation của máy chủ.
      AND (@TuKhoa IS NULL
           OR sp.TenSP COLLATE Latin1_General_100_CI_AI LIKE (N'%' + @TuKhoa + N'%') COLLATE Latin1_General_100_CI_AI)
    ORDER BY dm.TenDM, sp.TenSP, sp.MaSP
    OPTION (RECOMPILE);
END;
GO
-- ============================================================
-- 2. CN17 — Lập phiếu nhập kho / điều chỉnh tồn kho
--    (BR-INV02–05, BR-CN17-01, BR-CN17-02, RB-DOM-09–11, RB-ATT-09, RB-TUP-08, RB-REL-13)
-- ============================================================
-- Nhap: mọi số lượng > 0, cộng vào tồn; tạo dòng TON_KHO nếu chi nhánh chưa có sản phẩm.
-- DieuChinh: số lượng khác 0 (dương tăng, âm giảm), bắt buộc lý do; tồn sau không âm.
-- Phiếu, dòng phiếu và cập nhật tồn trong một transaction. Trả bảng dòng phiếu với tồn trước/sau.
CREATE OR ALTER PROCEDURE dbo.sp_LapPhieuKho
    @MaCN       INT,
    @MaNV       INT,                         -- nhân viên bán hàng lập phiếu
    @LoaiPhieu  NVARCHAR(20),                -- Nhap / DieuChinh
    @DanhSach   dbo.DS_DONG_PHIEU_KHO READONLY,
    @LyDo       NVARCHAR(255) = NULL,        -- bắt buộc với DieuChinh
    @NgayLapUTC DATETIME2(0)  = NULL,        -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/nạp lại
    @MaPhieu    INT           = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaPhieu = NULL;

    IF @NgayLapUTC IS NULL SET @NgayLapUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayLapUTC));
    SET @LyDo = NULLIF(LTRIM(RTRIM(@LyDo)), N'');

    -- ===== A. Kiểm tra đầu vào không cần đọc bảng =====
    IF @LoaiPhieu IS NULL OR @LoaiPhieu NOT IN (N'Nhap', N'DieuChinh')
        THROW 59611, N'Loại phiếu phải là Nhap hoặc DieuChinh (RB-DOM-11).', 1;

    IF @LoaiPhieu = N'DieuChinh' AND @LyDo IS NULL
        THROW 59612, N'Phiếu điều chỉnh bắt buộc ghi lý do (RB-ATT-09).', 1;

    IF NOT EXISTS (SELECT 1 FROM @DanhSach)
        THROW 59613, N'Phiếu kho phải có ít nhất một dòng sản phẩm (BR-INV05).', 1;

    IF EXISTS (SELECT 1 FROM @DanhSach WHERE MaSP IS NULL OR SoLuong IS NULL)
        THROW 59614, N'Mỗi dòng phiếu phải có mã sản phẩm và số lượng.', 1;

    IF @LoaiPhieu = N'Nhap' AND EXISTS (SELECT 1 FROM @DanhSach WHERE SoLuong <= 0)
        THROW 59615, N'Số lượng nhập kho phải lớn hơn 0 (RB-DOM-10).', 1;

    IF @LoaiPhieu = N'DieuChinh' AND EXISTS (SELECT 1 FROM @DanhSach WHERE SoLuong = 0)
        THROW 59616, N'Số lượng điều chỉnh phải khác 0 (RB-DOM-10).', 1;

    -- Không gom dòng lặp: gom +5 và -5 thành 0 sẽ che lỗi nhập liệu.
    IF EXISTS (SELECT MaSP FROM @DanhSach GROUP BY MaSP HAVING COUNT(*) > 1)
        THROW 59617, N'Mỗi sản phẩm chỉ xuất hiện một dòng trong một phiếu (BR-INV05, RB-TUP-08).', 1;

    DECLARE @Dong TABLE
    (
        MaSP     INT NOT NULL PRIMARY KEY,
        SoLuong  INT NOT NULL,
        TonTruoc INT NULL,       -- NULL: chi nhánh chưa có dòng tồn của sản phẩm
        TonSau   INT NULL
    );
    INSERT @Dong (MaSP, SoLuong)
    SELECT MaSP, SoLuong FROM @DanhSach;

    DECLARE @Msg NVARCHAR(2048), @SoDong INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- ===== B. Chi nhánh, sản phẩm, người lập =====
        IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
            THROW 59618, N'Chi nhánh không tồn tại.', 1;

        IF EXISTS (SELECT 1 FROM @Dong d WHERE NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM sp WHERE sp.MaSP = d.MaSP))
            THROW 59619, N'Có sản phẩm không tồn tại.', 1;

        IF @MaNV IS NULL OR NOT EXISTS (
            SELECT 1
            FROM dbo.NHAN_SU ns
            JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
            WHERE ns.MaNV = @MaNV AND cv.TenCV = N'NhanVienBanHang' AND ns.NgayVaoLam <= @NgayVN)
            THROW 59620, N'Người lập phiếu phải là nhân viên bán hàng đã vào làm (BR-INV04).', 1;

        -- HOLDLOCK giữ kỳ công tác không bị sửa cho tới khi phiếu ghi xong.
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.LICH_SU_DIEU_CHUYEN WITH (HOLDLOCK)
            WHERE MaNV = @MaNV
              AND MaCN = @MaCN
              AND NgayBatDau <= @NgayVN
              AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayVN))
            THROW 59621, N'Nhân viên không công tác tại chi nhánh của phiếu vào ngày lập (RB-REL-13).', 1;

        -- ===== C. Khóa tồn kho các sản phẩm của phiếu =====
        -- UPDLOCK + HOLDLOCK khóa cả dòng đang có lẫn khoảng khóa của dòng chưa có,
        -- để giao dịch bán lẻ hay phiếu khác không đổi tồn hoặc chèn trùng giữa chừng.
        UPDATE d
        SET TonTruoc = tk.SoLuongTon
        FROM @Dong d
        LEFT JOIN dbo.TON_KHO tk WITH (UPDLOCK, HOLDLOCK)
               ON tk.MaCN = @MaCN AND tk.MaSP = d.MaSP;

        UPDATE @Dong SET TonSau = ISNULL(TonTruoc, 0) + SoLuong;

        IF EXISTS (SELECT 1 FROM @Dong WHERE TonSau < 0)
        BEGIN
            SELECT @Msg = N'Điều chỉnh làm tồn kho âm (RB-DOM-09): '
                + STRING_AGG(CONCAT(N'MaSP ', MaSP, N' còn ', ISNULL(TonTruoc, 0), N', giảm ', -SoLuong), N'; ')
            FROM @Dong
            WHERE TonSau < 0;
            THROW 59622, @Msg, 1;
        END;

        -- ===== D. Ghi phiếu và dòng phiếu =====
        INSERT dbo.PHIEU_KHO (MaCN, MaNV, LoaiPhieu, NgayLap, LyDo)
        VALUES (@MaCN, @MaNV, @LoaiPhieu, @NgayLapUTC, @LyDo);

        SET @MaPhieu = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.CHI_TIET_PHIEU_KHO (MaPhieu, MaSP, SoLuong)
        SELECT @MaPhieu, MaSP, SoLuong
        FROM @Dong
        ORDER BY MaSP;

        -- ===== E. Cập nhật tồn đúng một lần mỗi sản phẩm (BR-INV03) =====
        UPDATE tk
        SET SoLuongTon = d.TonSau
        FROM dbo.TON_KHO tk
        JOIN @Dong d ON d.MaSP = tk.MaSP
        WHERE tk.MaCN = @MaCN AND d.TonTruoc IS NOT NULL;

        SET @SoDong = @@ROWCOUNT;

        INSERT dbo.TON_KHO (MaCN, MaSP, SoLuongTon)
        SELECT @MaCN, MaSP, TonSau
        FROM @Dong
        WHERE TonTruoc IS NULL;

        SET @SoDong += @@ROWCOUNT;

        IF @SoDong <> (SELECT COUNT(*) FROM @Dong)
            THROW 59623, N'Số dòng tồn kho được cập nhật không khớp số dòng phiếu.', 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SET @MaPhieu = NULL;
        THROW;
    END CATCH;

    SELECT @MaPhieu AS MaPhieu, d.MaSP, sp.TenSP, d.SoLuong,
           ISNULL(d.TonTruoc, 0) AS TonTruoc, d.TonSau
    FROM @Dong d
    JOIN dbo.SAN_PHAM sp ON sp.MaSP = d.MaSP
    ORDER BY d.MaSP;
END;
GO
-- ============================================================
-- 2b. CN17 — Tra cứu phiếu kho đã lập
-- ============================================================
-- Chỉ nhân viên bán hàng đang công tác tại chi nhánh xem phiếu kho của chi nhánh đó (cùng người lập phiếu ở CN17).
-- Quản lý/giám đốc theo dõi kho qua báo cáo tồn CN15.
-- Lọc theo khoảng ngày lập (giờ Việt Nam, mặc định 30 ngày gần nhất, tối đa 366 ngày), loại phiếu, mã phiếu.
-- Bảng 1: đầu phiếu (tối đa 200 phiếu mới nhất). Bảng 2: dòng phiếu của các phiếu ở bảng 1.
-- Tồn trước/sau không lưu trong CHI_TIET_PHIEU_KHO nên chỉ có ở kết quả sp_LapPhieuKho lúc ghi.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuPhieuKho
    @MaNV        INT,
    @MaCN        INT,
    @TuNgay      DATE         = NULL,   -- ngày lập theo giờ Việt Nam
    @DenNgay     DATE         = NULL,
    @LoaiPhieu   NVARCHAR(20) = NULL,   -- NULL: cả Nhap và DieuChinh
    @MaPhieu     INT          = NULL,
    @ThoiDiemUTC DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));
    IF @DenNgay IS NULL SET @DenNgay = @NgayVN;
    IF @TuNgay  IS NULL SET @TuNgay  = DATEADD(DAY, -29, @DenNgay);

    IF @TuNgay > @DenNgay OR DATEDIFF(DAY, @TuNgay, @DenNgay) > 365
        THROW 59631, N'Khoảng ngày tra cứu phiếu kho không hợp lệ (từ ngày không sau đến ngày, tối đa 366 ngày).', 1;

    IF @LoaiPhieu IS NOT NULL AND @LoaiPhieu NOT IN (N'Nhap', N'DieuChinh')
        THROW 59632, N'Loại phiếu phải là Nhap hoặc DieuChinh.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
        THROW 59634, N'Chi nhánh không tồn tại.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.fn_CongTacNhanSu(@MaNV, @NgayVN)
                   WHERE TenCV = N'NhanVienBanHang' AND MaCN = @MaCN)
        THROW 59633, N'Chỉ nhân viên bán hàng đang công tác tại chi nhánh mới xem được phiếu kho của chi nhánh đó.', 1;

    -- NgayLap lưu UTC; đổi biên ngày Việt Nam sang UTC để so sánh thẳng trên cột NgayLap, không bọc hàm.
    DECLARE @TuUTC  DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay)),
            @DenUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), DATEADD(DAY, 1, @DenNgay)));

    CREATE TABLE #Phieu (MaPhieu INT NOT NULL PRIMARY KEY);
    INSERT #Phieu (MaPhieu)
    SELECT TOP (200) pk.MaPhieu
    FROM dbo.PHIEU_KHO pk
    WHERE pk.MaCN = @MaCN
      AND pk.NgayLap >= @TuUTC AND pk.NgayLap < @DenUTC
      AND (@LoaiPhieu IS NULL OR pk.LoaiPhieu = @LoaiPhieu)
      AND (@MaPhieu IS NULL OR pk.MaPhieu = @MaPhieu)
    ORDER BY pk.MaPhieu DESC
    OPTION (RECOMPILE);

    SELECT pk.MaPhieu, pk.LoaiPhieu, pk.NgayLap AS NgayLapUTC,
           DATEADD(HOUR, 7, pk.NgayLap) AS NgayLapVN,
           pk.MaNV, ns.HoTen AS NguoiLap, pk.LyDo,
           COUNT(ct.MaSP) AS SoDong,
           ISNULL(SUM(CASE WHEN ct.SoLuong > 0 THEN ct.SoLuong END), 0)  AS TongTang,
           ISNULL(SUM(CASE WHEN ct.SoLuong < 0 THEN -ct.SoLuong END), 0) AS TongGiam
    FROM #Phieu p
    JOIN dbo.PHIEU_KHO pk ON pk.MaPhieu = p.MaPhieu
    JOIN dbo.NHAN_SU ns ON ns.MaNV = pk.MaNV
    LEFT JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = pk.MaPhieu
    GROUP BY pk.MaPhieu, pk.LoaiPhieu, pk.NgayLap, pk.MaNV, ns.HoTen, pk.LyDo
    ORDER BY pk.MaPhieu DESC;

    SELECT ct.MaPhieu, ct.MaSP, sp.TenSP, ct.SoLuong
    FROM #Phieu p
    JOIN dbo.CHI_TIET_PHIEU_KHO ct ON ct.MaPhieu = p.MaPhieu
    JOIN dbo.SAN_PHAM sp ON sp.MaSP = ct.MaSP
    ORDER BY ct.MaPhieu DESC, sp.TenSP;
END;
GO
-- ============================================================
-- 3. CN15 — Báo cáo tồn kho chi nhánh (BR-CN15-01, BR-CN15-02)
-- ============================================================
-- Quản lý chỉ xem chi nhánh mình đang công tác. Giám đốc xem chi nhánh bất kỳ
-- (giả định theo BR-REP02, cần nhóm xác nhận vì đặc tả CN15 chỉ nêu quản lý).
-- Bảng 1: từng sản phẩm. Bảng 2: tổng theo danh mục.
-- @NguongSapHet: đánh dấu sản phẩm có tồn <= ngưỡng để lên kế hoạch nhập; NULL = không đánh dấu.
CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoTonKho
    @MaNV         INT,
    @MaCN         INT,
    @MaDM         INT          = NULL,
    @NguongSapHet INT          = NULL,
    @ThoiDiemUTC  DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));

    IF @NguongSapHet IS NOT NULL AND @NguongSapHet < 0
        THROW 59801, N'Ngưỡng sắp hết phải không âm.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
        THROW 59802, N'Chi nhánh không tồn tại.', 1;

    DECLARE @TenCV NVARCHAR(50);
    SELECT @TenCV = cv.TenCV
    FROM dbo.NHAN_SU ns
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    WHERE ns.MaNV = @MaNV AND ns.NgayVaoLam <= @NgayVN;

    IF @TenCV IS NULL OR @TenCV NOT IN (N'QuanLy', N'GiamDoc')
        THROW 59803, N'Chỉ quản lý chi nhánh hoặc giám đốc được xem báo cáo tồn kho.', 1;

    IF @TenCV = N'QuanLy' AND NOT EXISTS (
        SELECT 1 FROM dbo.fn_CongTacNhanSu(@MaNV, @NgayVN) WHERE MaCN = @MaCN)
        THROW 59804, N'Quản lý chỉ xem tồn kho của chi nhánh mình đang công tác (BR-CN15-01).', 1;

    IF @MaDM IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC_SP WHERE MaDM = @MaDM)
        THROW 59805, N'Danh mục sản phẩm không tồn tại.', 1;

    SELECT cn.MaCN, cn.TenCN, dm.MaDM, dm.TenDM, sp.MaSP, sp.TenSP, sp.GiaBan,
           ISNULL(tk.SoLuongTon, 0) AS SoLuongTon,
           ISNULL(tk.SoLuongTon, 0) * sp.GiaBan AS GiaTriTonTheoGiaBan,
           CASE WHEN @NguongSapHet IS NOT NULL AND ISNULL(tk.SoLuongTon, 0) <= @NguongSapHet
                THEN 1 ELSE 0 END AS SapHet
    FROM dbo.SAN_PHAM sp
    JOIN dbo.DANH_MUC_SP dm ON dm.MaDM = sp.MaDM
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = @MaCN
    LEFT JOIN dbo.TON_KHO tk ON tk.MaCN = @MaCN AND tk.MaSP = sp.MaSP
    WHERE @MaDM IS NULL OR sp.MaDM = @MaDM
    ORDER BY dm.TenDM, sp.TenSP, sp.MaSP
    OPTION (RECOMPILE);

    SELECT dm.MaDM, dm.TenDM,
           COUNT(sp.MaSP)                                    AS SoSanPham,
           ISNULL(SUM(ISNULL(tk.SoLuongTon, 0)), 0)          AS TongSoLuongTon,
           ISNULL(SUM(ISNULL(tk.SoLuongTon, 0) * sp.GiaBan), 0) AS TongGiaTriTheoGiaBan,
           SUM(CASE WHEN sp.MaSP IS NOT NULL AND ISNULL(tk.SoLuongTon, 0) = 0 THEN 1 ELSE 0 END) AS SoSanPhamHetHang
    FROM dbo.DANH_MUC_SP dm
    LEFT JOIN dbo.SAN_PHAM sp ON sp.MaDM = dm.MaDM
    LEFT JOIN dbo.TON_KHO tk ON tk.MaCN = @MaCN AND tk.MaSP = sp.MaSP
    WHERE @MaDM IS NULL OR dm.MaDM = @MaDM
    GROUP BY dm.MaDM, dm.TenDM
    ORDER BY dm.TenDM
    OPTION (RECOMPILE);
END;
GO
-- ============================================================
-- 4. CN12 — Hội viên tra cứu điểm, hạng, chi tiêu và lịch sử
--    (BR-CN12-01–05, BR-LOY04)
-- ============================================================
-- Chỉ đọc. Hạng là hạng đã chốt ở lần xét gần nhất (job 00:00);
-- chi tiêu 12 tháng tính trực tiếp từ CHI_TIEU_THANG_HOI_VIEN theo cùng cửa sổ của job
-- (tháng hiện tại theo UTC+7 và 11 tháng trước), nên có thể đã gồm hóa đơn sau lần xét.
-- Bảng 1: tổng quan. Bảng 2: chi tiêu từng tháng trong cửa sổ. Bảng 3: lịch sử điểm.
-- Bảng 4: hóa đơn. Bảng 5: lịch sử đổi hạng. Bảng 3–5 lấy @SoDongToiDa dòng mới nhất.
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuLoyaltyHoiVien
    @MaHV        INT,
    @SoDongToiDa INT          = 50,
    @ThoiDiemUTC DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @ThoiDiemUTC IS NULL SET @ThoiDiemUTC = SYSUTCDATETIME();
    IF @SoDongToiDa IS NULL OR @SoDongToiDa NOT BETWEEN 1 AND 500
        THROW 59703, N'Số dòng lịch sử phải từ 1 đến 500.', 1;

    DECLARE @NgayVN    DATE = CONVERT(DATE, DATEADD(HOUR, 7, @ThoiDiemUTC));
    DECLARE @ThangCuoi DATE = DATEFROMPARTS(YEAR(@NgayVN), MONTH(@NgayVN), 1);
    DECLARE @ThangDau  DATE = DATEADD(MONTH, -11, @ThangCuoi);
    -- Đổi (Nam, Thang) thành số tháng liên tục để so khoảng mà không gọi hàm trên cột.
    DECLARE @KyDau  INT = YEAR(@ThangDau) * 12 + MONTH(@ThangDau);
    DECLARE @KyCuoi INT = YEAR(@ThangCuoi) * 12 + MONTH(@ThangCuoi);

    IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
        THROW 59701, N'Hội viên không tồn tại.', 1;

    DECLARE @MaTK INT, @MaHang INT, @Diem INT;
    SELECT @MaTK = MaTK, @MaHang = MaHang, @Diem = DiemHienTai
    FROM dbo.TAI_KHOAN_LOYALTY
    WHERE MaHV = @MaHV;

    IF @MaTK IS NULL
        THROW 59702, N'Hội viên chưa có tài khoản Loyalty (BR-LOY01).', 1;

    DECLARE @ChiTieu12T DECIMAL(18,0) =
        ISNULL((SELECT SUM(TongChiTieu)
                FROM dbo.CHI_TIEU_THANG_HOI_VIEN
                WHERE MaHV = @MaHV
                  AND Nam * 12 + Thang BETWEEN @KyDau AND @KyCuoi), 0);

    -- Bảng 1: tổng quan
    SELECT hv.MaHV, hv.HoTen, @MaTK AS MaTK, @Diem AS DiemHienTai,
           h.MaHang, h.TenHang, h.ChiTieuTu AS NguongHangHienTai,
           @ChiTieu12T AS ChiTieu12Thang, @ThangDau AS TuThang, @ThangCuoi AS DenThang,
           hk.TenHang AS HangKeTiep, hk.ChiTieuTu AS NguongHangKeTiep,
           CASE WHEN hk.MaHang IS NULL THEN NULL
                WHEN hk.ChiTieuTu > @ChiTieu12T THEN hk.ChiTieuTu - @ChiTieu12T
                ELSE 0 END AS ChiTieuConThieu
    FROM dbo.HOI_VIEN hv
    JOIN dbo.HANG_HOI_VIEN h ON h.MaHang = @MaHang
    OUTER APPLY (SELECT TOP (1) x.MaHang, x.TenHang, x.ChiTieuTu
                 FROM dbo.HANG_HOI_VIEN x
                 WHERE x.ChiTieuTu > h.ChiTieuTu
                 ORDER BY x.ChiTieuTu) hk
    WHERE hv.MaHV = @MaHV;

    -- Bảng 2: chi tiêu từng tháng trong cửa sổ (chỉ tháng có phát sinh, BR-LOY10)
    SELECT Nam, Thang, TongChiTieu
    FROM dbo.CHI_TIEU_THANG_HOI_VIEN
    WHERE MaHV = @MaHV
      AND Nam * 12 + Thang BETWEEN @KyDau AND @KyCuoi
    ORDER BY Nam DESC, Thang DESC;

    -- Bảng 3: lịch sử điểm; DiemBienDong âm với dòng trừ điểm
    SELECT TOP (@SoDongToiDa)
           l.MaLSTD, DATEADD(HOUR, 7, l.ThoiGian) AS ThoiGianVN, l.LoaiBienDong,
           IIF(l.LoaiBienDong = N'TruDiem', -l.SoDiem, l.SoDiem) AS DiemBienDong,
           l.MaHD, l.MaDoi, u.TenUuDai
    FROM dbo.LICH_SU_TICH_DIEM l
    LEFT JOIN dbo.DOI_VOUCHER dv ON dv.MaDoi = l.MaDoi
    LEFT JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai
    WHERE l.MaTK = @MaTK
    ORDER BY l.ThoiGian DESC, l.MaLSTD DESC;

    -- Bảng 4: hóa đơn của chính hội viên (BR-CN12-04)
    SELECT TOP (@SoDongToiDa)
           h.MaHD, DATEADD(HOUR, 7, h.NgayLap) AS NgayLapVN, cn.TenCN, h.KenhBan,
           h.TongTien, h.GiamGia, h.ThanhTien
    FROM dbo.HOA_DON h
    JOIN dbo.CHI_NHANH cn ON cn.MaCN = h.MaCN
    WHERE h.MaHV = @MaHV
    ORDER BY h.NgayLap DESC, h.MaHD DESC;

    -- Bảng 5: lịch sử đổi hạng (BR-CN12-05)
    SELECT TOP (@SoDongToiDa)
           ls.MaLSH, DATEADD(HOUR, 7, ls.NgayDoiHang) AS NgayDoiHangVN,
           hc.TenHang AS HangCu, hm.TenHang AS HangMoi,
           IIF(hm.ChiTieuTu > hc.ChiTieuTu, N'LenHang', N'XuongHang') AS ChieuThayDoi
    FROM dbo.LICH_SU_THAY_DOI_HANG ls
    JOIN dbo.HANG_HOI_VIEN hc ON hc.MaHang = ls.MaHangCu
    JOIN dbo.HANG_HOI_VIEN hm ON hm.MaHang = ls.MaHangMoi
    WHERE ls.MaTK = @MaTK
    ORDER BY ls.NgayDoiHang DESC, ls.MaLSH DESC;
END;
GO
-- ============================================================
-- 5. CN13 — Danh sách ưu đãi đang mở đổi
-- ============================================================
-- Chỉ ưu đãi TrangThai = KhaDung. DuDiem = 1 khi điểm hiện tại đủ đổi.
CREATE OR ALTER PROCEDURE dbo.sp_DanhSachUuDaiDoiDuoc
    @MaHV INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
        THROW 59501, N'Hội viên không tồn tại.', 1;

    DECLARE @Diem INT;
    SELECT @Diem = DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV = @MaHV;
    IF @Diem IS NULL
        THROW 59502, N'Hội viên chưa có tài khoản Loyalty (BR-LOY01).', 1;

    SELECT u.MaUuDai, u.TenUuDai, u.DiemCanDoi, u.GiaTriGiam, u.SoNgayHieuLuc,
           @Diem AS DiemHienTai,
           IIF(@Diem >= u.DiemCanDoi, 1, 0) AS DuDiem
    FROM dbo.UU_DAI_VOUCHER u
    WHERE u.TrangThai = N'KhaDung'
    ORDER BY IIF(@Diem >= u.DiemCanDoi, 0, 1), u.DiemCanDoi, u.MaUuDai;
END;
GO
-- ============================================================
-- 6. CN13 — Đổi điểm lấy voucher (BR-LOY06–08, BR-CN13-01–03, RB-REL-07, RB-ATT-15, RB-TUP-12)
-- ============================================================
-- Trong một transaction: khóa tài khoản, kiểm tra ưu đãi và điểm, tạo lượt đổi với
-- giá trị giảm và hạn dùng chốt tại lúc đổi, ghi một dòng TruDiem, trừ điểm.
-- HanSuDung = ngày đổi (UTC+7) + SoNgayHieuLuc; dùng được đến hết ngày đó (BR-LOY09).
-- Trả một dòng thông tin voucher vừa đổi.
CREATE OR ALTER PROCEDURE dbo.sp_DoiDiemLayVoucher
    @MaHV       INT,
    @MaUuDai    INT,
    @NgayDoiUTC DATETIME2(0) = NULL,     -- NULL: giờ hệ thống; chỉ truyền khi kiểm thử/nạp lại
    @MaDoi      INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaDoi = NULL;

    IF @NgayDoiUTC IS NULL SET @NgayDoiUTC = SYSUTCDATETIME();
    DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NgayDoiUTC));

    IF @MaHV IS NULL OR @MaUuDai IS NULL
        THROW 59506, N'Phải có hội viên và ưu đãi cần đổi.', 1;

    DECLARE @MaTK INT, @Diem INT,
            @TenUuDai NVARCHAR(150), @DiemCanDoi INT, @GiaTriGiam DECIMAL(18,0),
            @SoNgay INT, @TrangThai NVARCHAR(20), @HanSuDung DATE, @Msg NVARCHAR(2048);

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
            THROW 59501, N'Hội viên không tồn tại.', 1;

        -- Khóa tài khoản trước để hai lượt đổi đồng thời không cùng tiêu một số điểm.
        -- Cùng thứ tự khóa với thanh toán: không giữ khóa DOI_VOUCHER khi chờ tài khoản.
        SELECT @MaTK = MaTK, @Diem = DiemHienTai
        FROM dbo.TAI_KHOAN_LOYALTY WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHV = @MaHV;

        IF @MaTK IS NULL
            THROW 59502, N'Hội viên chưa có tài khoản Loyalty (BR-LOY01).', 1;

        -- HOLDLOCK giữ điểm cần đổi, giá trị và số ngày hiệu lực không đổi tới khi chốt.
        SELECT @TenUuDai = TenUuDai, @DiemCanDoi = DiemCanDoi, @GiaTriGiam = GiaTriGiam,
               @SoNgay = SoNgayHieuLuc, @TrangThai = TrangThai
        FROM dbo.UU_DAI_VOUCHER WITH (HOLDLOCK)
        WHERE MaUuDai = @MaUuDai;

        IF @TenUuDai IS NULL
            THROW 59503, N'Ưu đãi không tồn tại.', 1;

        IF @TrangThai <> N'KhaDung'
            THROW 59504, N'Ưu đãi không còn mở đổi.', 1;

        IF @Diem < @DiemCanDoi
        BEGIN
            SET @Msg = CONCAT(N'Không đủ điểm để đổi (BR-CN13-01): cần ', @DiemCanDoi, N', hiện có ', @Diem, N'.');
            THROW 59505, @Msg, 1;
        END;

        SET @HanSuDung = DATEADD(DAY, @SoNgay, @NgayVN);

        INSERT dbo.DOI_VOUCHER (MaTK, MaUuDai, NgayDoi, HanSuDung, GiaTriGiam)
        VALUES (@MaTK, @MaUuDai, @NgayDoiUTC, @HanSuDung, @GiaTriGiam);

        SET @MaDoi = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.LICH_SU_TICH_DIEM (MaTK, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian)
        VALUES (@MaTK, N'TruDiem', @DiemCanDoi, NULL, @MaDoi, @NgayDoiUTC);

        UPDATE dbo.TAI_KHOAN_LOYALTY
        SET DiemHienTai = DiemHienTai - @DiemCanDoi
        WHERE MaTK = @MaTK;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SET @MaDoi = NULL;
        THROW;
    END CATCH;

    SELECT @MaDoi AS MaDoi, @MaUuDai AS MaUuDai, @TenUuDai AS TenUuDai,
           @GiaTriGiam AS GiaTriGiam, @HanSuDung AS HanSuDung,
           @DiemCanDoi AS DiemDaTru, @Diem - @DiemCanDoi AS DiemConLai;
END;
GO
-- ============================================================
-- Gọi thử (bỏ chú thích để chạy)
-- ============================================================
-- EXEC dbo.sp_TraCuuTonKho @MaNV = 55, @MaCN = 1, @MaDM = NULL, @TuKhoa = N'whey';
-- DECLARE @P dbo.DS_DONG_PHIEU_KHO, @MaPhieu INT;
-- INSERT @P VALUES (3, 20), (5, 10);
-- EXEC dbo.sp_LapPhieuKho @MaCN = 1, @MaNV = 55, @LoaiPhieu = N'Nhap', @DanhSach = @P, @MaPhieu = @MaPhieu OUTPUT;
-- EXEC dbo.sp_TraCuuPhieuKho @MaNV = 55, @MaCN = 1, @LoaiPhieu = NULL;
-- EXEC dbo.sp_BaoCaoTonKho @MaNV = 2, @MaCN = 1, @NguongSapHet = 5;
-- EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = 8;
-- EXEC dbo.sp_DanhSachUuDaiDoiDuoc @MaHV = 8;
-- DECLARE @MaDoi INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 8, @MaUuDai = 1, @MaDoi = @MaDoi OUTPUT;
GO
/*
    Task 6 — Vỹ: BR-PT01–04, BR-PT06, RB-REL-02–03, RB-TUP-01/10/11.
    Cài sau schema và FK của nhóm; giữ nguyên hai unique filtered index lịch PT.
    Điểm gọi tin cậy đã xác thực hội viên và truyền MaHV tương ứng.
    MaHV là tham số nghiệp vụ, không thay thế xác thực/phân quyền ứng dụng.
    Gọi độc lập ngoài transaction. NgayTap/giờ ca dùng lịch Việt Nam (UTC+7).
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_DatLichHenPT
    @MaHV INT,
    @MaDK INT,
    @MaHLV INT,
    @MaCN INT,
    @NgayTap DATE,
    @MaCa INT,
    @MaLichHen INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @MaLichHen = NULL;
    -- Không rollback hoặc làm hỏng transaction do bên gọi sở hữu.
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Đặt lịch PT cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaHV IS NULL OR @MaDK IS NULL OR @MaHLV IS NULL
        OR @MaCN IS NULL OR @NgayTap IS NULL OR @MaCa IS NULL
        THROW 56000, N'Đặt lịch cần đủ hội viên, đăng ký, PT, chi nhánh, ngày tập và ca.', 1;

    DECLARE @ChuDK INT, @Goi INT, @CNDK INT, @NgayBatDau DATE,
        @NgayHetHan DATE, @TrangThaiDK NVARCHAR(20), @TongBuoi INT, @ConLai INT;
    DECLARE @LoaiGoi NVARCHAR(20), @DinhMuc INT;
    DECLARE @GioBatDau TIME(0), @GioKetThuc TIME(0),
        @GioMoCua TIME(0), @GioDongCua TIME(0);
    DECLARE @TrangThaiCN NVARCHAR(20), @BatDauCaVN DATETIME2(7), @HienTaiVN DATETIME2(7);
    DECLARE @SoCongTac BIGINT, @SoCongTacDungCN BIGINT, @DangGiuCho BIGINT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Mọi đường đặt/hủy/hoàn thành phải khóa cùng MaDK trước khi sửa lịch.
        -- Hai ca khác nhau vẫn tranh khóa này nếu cùng dùng buổi khả dụng cuối.
        SELECT @ChuDK = MaHV, @Goi = MaGoi, @CNDK = MaCN,
            @NgayBatDau = NgayBatDau, @NgayHetHan = NgayHetHan,
            @TrangThaiDK = TrangThai, @TongBuoi = SoBuoiTong, @ConLai = SoBuoiConLai
        FROM dbo.DANG_KY_GOI WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDK;

        IF @ChuDK IS NULL
            THROW 56002, N'Không tìm thấy đăng ký gói.', 1;
        IF @ChuDK <> @MaHV
            THROW 56003, N'Đăng ký không thuộc hội viên đặt lịch.', 1;

        SELECT @LoaiGoi = LoaiGoi, @DinhMuc = SoBuoiPT
        FROM dbo.GOI_DICH_VU WITH (HOLDLOCK) WHERE MaGoi = @Goi;
        IF @LoaiGoi IS NULL OR @LoaiGoi <> N'GoiPT'
            OR @TongBuoi IS NULL OR @TongBuoi <= 0 OR @ConLai IS NULL
            OR @ConLai < 0 OR @ConLai > @TongBuoi OR @NgayHetHan IS NOT NULL
            OR @DinhMuc IS NULL OR @TongBuoi <> @DinhMuc
            THROW 56004, N'Đăng ký phải là gói PT có quyền lợi số buổi hợp lệ, không có hạn tháng.', 1;
        IF @CNDK IS NULL OR @CNDK <> @MaCN
            THROW 56005, N'Chi nhánh tập phải đúng chi nhánh đăng ký PT.', 1;
        IF @TrangThaiDK <> N'DangHoatDong' OR @NgayBatDau > @NgayTap
            THROW 56006, N'Đăng ký chưa hoạt động hoặc chưa bắt đầu vào ngày tập.', 1;

        -- Đếm toàn đăng ký, không giới hạn ngày tập hoặc PT đang chọn.
        -- Khóa MaDK ở trên tuần tự hóa các đường ghi nghiệp vụ của đăng ký này.
        SELECT @DangGiuCho = COUNT_BIG(*)
        FROM dbo.LICH_HEN_PT WITH (READCOMMITTEDLOCK)
        WHERE MaDK = @MaDK AND TrangThai = N'DaDat';
        IF @ConLai <= @DangGiuCho
            THROW 56007, N'Đăng ký không còn buổi khả dụng sau khi trừ các lịch đang giữ chỗ.', 1;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.HUAN_LUYEN_VIEN h WITH (HOLDLOCK)
            JOIN dbo.NHAN_SU n WITH (HOLDLOCK) ON n.MaNV = h.MaHLV
            JOIN dbo.CHUC_VU cv WITH (HOLDLOCK) ON cv.MaChucVu = n.MaChucVu
            WHERE h.MaHLV = @MaHLV AND h.TrangThai = N'DangLamViec'
                AND cv.TenCV = N'PT' AND n.NgayVaoLam <= @NgayTap
        )
            THROW 56008, N'PT phải có hồ sơ đang làm việc, đúng chức vụ PT và đã vào làm vào ngày tập.', 1;

        SELECT @SoCongTac = COUNT_BIG(*),
            @SoCongTacDungCN = COALESCE(SUM(CONVERT(BIGINT, CASE WHEN MaCN = @MaCN THEN 1 ELSE 0 END)), 0)
        FROM dbo.LICH_SU_DIEU_CHUYEN WITH (HOLDLOCK)
        WHERE MaNV = @MaHLV AND NgayBatDau <= @NgayTap
            AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayTap);
        IF @SoCongTac <> 1 OR @SoCongTacDungCN <> 1
            THROW 56009, N'PT phải có đúng một khoảng công tác tại ngày tập, thuộc chi nhánh đã chọn.', 1;

        SELECT @GioBatDau = GioBatDau, @GioKetThuc = GioKetThuc
        FROM dbo.CA_DAY WITH (HOLDLOCK) WHERE MaCa = @MaCa;
        IF @GioBatDau IS NULL OR @GioKetThuc IS NULL
            OR DATEDIFF(SECOND, @GioBatDau, @GioKetThuc) <> 3600
            OR @GioBatDau < CONVERT(TIME(0), '06:00:00')
            OR @GioKetThuc > CONVERT(TIME(0), '21:00:00')
            THROW 56010, N'Ca phải được khai báo, dài 60 phút và nằm trong 06:00–21:00.', 1;
        IF EXISTS
        (
            SELECT 1 FROM dbo.CA_DAY WITH (HOLDLOCK)
            WHERE MaCa <> @MaCa AND GioBatDau < @GioKetThuc AND @GioBatDau < GioKetThuc
        )
            THROW 56010, N'Ca được chọn chồng giờ với ca khác trong danh mục.', 1;

        SELECT @GioMoCua = GioMoCua, @GioDongCua = GioDongCua, @TrangThaiCN = TrangThai
        FROM dbo.CHI_NHANH WITH (HOLDLOCK) WHERE MaCN = @MaCN;
        IF @TrangThaiCN IS NULL OR @TrangThaiCN <> N'HoatDong'
            THROW 56016, N'Chỉ được đặt PT tại chi nhánh đang hoạt động.', 1;
        IF @GioMoCua IS NULL OR @GioDongCua IS NULL
            OR @GioBatDau < @GioMoCua OR @GioKetThuc > @GioDongCua
            THROW 56014, N'Ca tập phải nằm trong giờ hoạt động của chi nhánh.', 1;

        -- Kiểm tra trước để trả lý do dễ hiểu; hai unique index vẫn quyết định
        -- tính duy nhất khi hai đăng ký khác nhau cùng vượt qua kiểm tra này.
        IF EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT WITH (READCOMMITTEDLOCK)
            WHERE MaHLV = @MaHLV AND NgayTap = @NgayTap AND MaCa = @MaCa AND TrangThai <> N'DaHuy')
            THROW 56011, N'PT đã có lịch chưa hủy trong ngày và ca này.', 1;
        IF EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT WITH (READCOMMITTEDLOCK)
            WHERE MaHV = @MaHV AND NgayTap = @NgayTap AND MaCa = @MaCa AND TrangThai <> N'DaHuy')
            THROW 56012, N'Hội viên đã có lịch chưa hủy trong ngày và ca này.', 1;

        -- Lấy giờ sau các bước có thể chờ khóa, ngay trước khi tạo giữ chỗ.
        -- Ngày tập/giờ ca và đồng hồ so sánh cùng theo Việt Nam (UTC+7).
        -- Không cắt/làm tròn giây: đúng lúc ca bắt đầu cũng phải từ chối.
        SET @BatDauCaVN = DATEADD(SECOND,
            DATEDIFF(SECOND, CONVERT(TIME(0), '00:00:00'), @GioBatDau),
            CONVERT(DATETIME2(7), @NgayTap));
        SET @HienTaiVN = DATEADD(HOUR, 7, SYSUTCDATETIME());
        IF @BatDauCaVN <= @HienTaiVN
            THROW 56015, N'Không được đặt lịch PT khi ca đã bắt đầu hoặc đã qua.', 1;

        INSERT dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
        VALUES (@MaHV, @MaHLV, @MaDK, @MaCa, @MaCN, @NgayTap, N'DaDat');
        SET @MaLichHen = CONVERT(INT, SCOPE_IDENTITY());

        -- Không UPDATE SoBuoiConLai; đặt lịch chỉ giữ chỗ.
        COMMIT TRANSACTION;

        SELECT @MaLichHen AS MaLichHen, @MaHV AS MaHV, @MaDK AS MaDK,
            @MaHLV AS MaHLV, @MaCN AS MaCN, @NgayTap AS NgayTap, @MaCa AS MaCa,
            N'DaDat' AS TrangThai, @ConLai AS SoBuoiConLai,
            @DangGiuCho + 1 AS SoLichDangGiuCho;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @MaLichHen = NULL;
        IF ERROR_NUMBER() IN (2601, 2627)
            THROW 56013, N'Ca vừa được giữ bởi yêu cầu khác; PT hoặc hội viên bị trùng lịch.', 1;
        THROW;
    END CATCH;
END;
GO
/*
    Task 6 - Vỹ: hủy lịch PT (BR-PT05–06, RB-REL-15).
    Cài sau schema/FK trong CSDL đã chọn; SQL Server 2022.
    Điểm gọi tin cậy đã xác thực hội viên và truyền đúng MaHV.
    Tham số MaHV chỉ dùng kiểm tra chủ lịch, không tự chứng minh danh tính.
    NgayTap/GioBatDau là giờ Việt Nam; ThoiDiemHuy do thủ tục này ghi là UTC.
    Gọi độc lập ngoài transaction; đặt/hủy/hoàn thành cùng khóa MaDK trước lịch.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_HuyLichHenPT
    @MaHV INT,
    @MaLichHen INT
AS
BEGIN
    SET NOCOUNT ON;
    -- RAISERROR không hủy transaction do bên gọi đang quản lý.
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Hủy lịch PT cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;

    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET ANSI_NULLS ON;
    SET QUOTED_IDENTIFIER ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaHV IS NULL OR @MaLichHen IS NULL
        THROW 56100, N'Hủy lịch PT cần MaHV và MaLichHen.', 1;

    DECLARE @MaDKBanDau INT, @MaDKKhoa INT, @MaHV_DK INT;
    DECLARE @MaDKSau INT, @MaHV_Lich INT, @MaCa INT;
    DECLARE @NgayTap DATE, @TrangThai NVARCHAR(20), @ThoiDiemHuyCu DATETIME2(0);
    DECLARE @GioBatDau TIME(0), @GioKetThuc TIME(0);
    DECLARE @BatDauUTC DATETIME2(7), @HienTaiUTC DATETIME2(7), @ThoiDiemHuyUTC DATETIME2(0);

    -- Chỉ dò MaDK; không giữ khóa lịch rồi mới xin khóa đăng ký.
    -- MaDK và các điều kiện sẽ được đọc lại sau khi đã có khóa.
    SELECT @MaDKBanDau = MaDK
    FROM dbo.LICH_HEN_PT WITH (READCOMMITTEDLOCK)
    WHERE MaLichHen = @MaLichHen;
    IF @MaDKBanDau IS NULL
        THROW 56101, N'Lịch PT không tồn tại.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaDKKhoa = MaDK, @MaHV_DK = MaHV
        FROM dbo.DANG_KY_GOI WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDKBanDau;
        IF @MaDKKhoa IS NULL
            THROW 56105, N'Lịch PT không có đăng ký nguồn hợp lệ.', 1;

        SELECT @MaDKSau = MaDK, @MaHV_Lich = MaHV, @MaCa = MaCa,
               @NgayTap = NgayTap, @TrangThai = TrangThai, @ThoiDiemHuyCu = ThoiDiemHuy
        FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE MaLichHen = @MaLichHen;
        IF @MaDKSau IS NULL
            THROW 56101, N'Lịch PT không còn tồn tại.', 1;
        IF @MaDKSau <> @MaDKBanDau
            THROW 56106, N'Đăng ký của lịch đã thay đổi; đọc lại lịch trước khi gửi yêu cầu mới.', 1;
        IF @MaHV_Lich <> @MaHV
            THROW 56102, N'Hội viên chỉ được hủy lịch PT của mình.', 1;
        IF @TrangThai <> N'DaDat'
            THROW 56103, N'Chỉ được hủy lịch PT đang ở trạng thái DaDat.', 1;
        IF @MaHV_DK <> @MaHV_Lich OR @ThoiDiemHuyCu IS NOT NULL
            THROW 56105, N'Liên kết hoặc trạng thái dữ liệu lịch PT không hợp lệ.', 1;

        -- Không xét hiệu lực/số buổi đăng ký: hủy không cần còn buổi để giữ chỗ.
        -- Từ chối bộ dữ liệu lỗi đã có chi tiết buổi tập nhưng lịch vẫn DaDat.
        IF EXISTS (SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP WITH (HOLDLOCK) WHERE MaLichHen = @MaLichHen)
            THROW 56105, N'Lịch DaDat đã có chi tiết buổi tập; cần kiểm tra dữ liệu trước khi hủy.', 1;

        SELECT @GioBatDau = GioBatDau, @GioKetThuc = GioKetThuc
        FROM dbo.CA_DAY WITH (HOLDLOCK)
        WHERE MaCa = @MaCa;
        IF @GioBatDau IS NULL OR @GioKetThuc IS NULL OR @NgayTap IS NULL
            OR @NgayTap < CONVERT(DATE, '00010102', 112)
            OR DATEDIFF(SECOND, @GioBatDau, @GioKetThuc) <> 3600
            OR @GioBatDau < CONVERT(TIME(0), '06:00:00')
            OR @GioKetThuc > CONVERT(TIME(0), '21:00:00')
            THROW 56105, N'Ngày tập hoặc ca của lịch PT không hợp lệ.', 1;

        SET @BatDauUTC = DATEADD(HOUR, -7,
            DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00:00'), @GioBatDau),
                    CONVERT(DATETIME2(7), @NgayTap)));

        -- Lấy giờ SAU chờ khóa; so sánh đủ phần lẻ trước khi cắt giây để lưu.
        -- Đúng mốc hai giờ được phép, muộn hơn mốc dù chỉ phần lẻ giây bị từ chối.
        SET @HienTaiUTC = SYSUTCDATETIME();
        IF @HienTaiUTC > DATEADD(HOUR, -2, @BatDauUTC)
            THROW 56104, N'Chỉ được hủy lịch PT trước giờ bắt đầu ca ít nhất hai giờ.', 1;
        SET @ThoiDiemHuyUTC = DATETRUNC(SECOND, @HienTaiUTC);

        UPDATE dbo.LICH_HEN_PT
        SET TrangThai = N'DaHuy', ThoiDiemHuy = @ThoiDiemHuyUTC
        WHERE MaLichHen = @MaLichHen;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    SELECT @MaLichHen AS MaLichHen, N'DaHuy' AS TrangThai,
           @ThoiDiemHuyUTC AS ThoiDiemHuyUTC;
END;
GO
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
/*
    Task 7 — Vỹ: BR-INB01/02, RB-REL-09; SQL Server 2022.
    NULL MaInBody: thêm một lần đo. Có MaInBody: sửa đúng bản ghi đó.
    Không đổi liên kết lần đo; không trừ buổi/ghi hoa hồng khi nhập bổ sung.
    Điểm gọi tin cậy truyền MaHLV đã xác thực và MaHV của buổi tập.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuInBody
    @MaHLV INT,
    @MaHV INT,
    @MaBuoiTap INT,
    @NgayDo DATE,
    @ChieuCao DECIMAL(5,2),
    @CanNang DECIMAL(5,2),
    @TyLeMo_PBF DECIMAL(5,2),
    @KhoiLuongCo_SMM DECIMAL(5,2),
    @GhiChu NVARCHAR(255) = NULL,
    @MaInBody INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaInBodyNhap INT = @MaInBody;
    SET @MaInBody = NULL;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Lưu InBody cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaHLV IS NULL OR @MaHLV <= 0 OR @MaHV IS NULL OR @MaHV <= 0
        OR @MaBuoiTap IS NULL OR @MaBuoiTap <= 0 OR @NgayDo IS NULL
        OR (@MaInBodyNhap IS NOT NULL AND @MaInBodyNhap <= 0)
        THROW 58100, N'Cần đúng mã PT, hội viên, buổi tập, ngày đo và mã InBody khi sửa.', 1;
    IF @ChieuCao IS NULL OR @ChieuCao <= 0 OR @CanNang IS NULL OR @CanNang <= 0
        OR @TyLeMo_PBF IS NULL OR @TyLeMo_PBF <= 0
        OR @KhoiLuongCo_SMM IS NULL OR @KhoiLuongCo_SMM <= 0
        THROW 58101, N'Các chỉ số InBody phải dương và thuộc miền DECIMAL(5,2) của lược đồ.', 1;

    DECLARE @MaLichHen INT, @MaDKBanDau INT, @MaDKSau INT, @DKKhoa INT,
        @PTLich INT, @HVLich INT, @TrangThai NVARCHAR(20), @BuoiKhoa INT,
        @InBodyKhoa INT, @PTCu INT, @HVCu INT, @BuoiCu INT, @BMI DECIMAL(5,2);
    DECLARE @TuSoBMI DECIMAL(38,0), @MauSoBMI DECIMAL(38,0),
        @DuBMI DECIMAL(38,0), @BMIx100 DECIMAL(38,0), @CaoX100 DECIMAL(38,0);
    -- BMI=kg*10000/cm^2. Tính số phần trăm BMI bằng số nguyên chính xác,
    -- rồi làm tròn half-up; tránh làm tròn sớm trong phép chia DECIMAL.
    SET @CaoX100 = CONVERT(DECIMAL(38,0), @ChieuCao * 100);
    SET @TuSoBMI = CONVERT(DECIMAL(38,0), @CanNang * 100) * 100000000;
    SET @MauSoBMI = @CaoX100 * @CaoX100;
    SET @DuBMI = @TuSoBMI % @MauSoBMI;
    SET @BMIx100 = (@TuSoBMI - @DuBMI) / @MauSoBMI
        + CASE WHEN @DuBMI * 2 >= @MauSoBMI THEN 1 ELSE 0 END;
    IF @BMIx100 <= 0 OR @BMIx100 > 99999
        THROW 58102, N'BMI sau làm tròn phải dương và lưu được trong DECIMAL(5,2).', 1;
    SET @BMI = CONVERT(DECIMAL(5,2), @BMIx100 / 100.0);

    SELECT @MaLichHen = bt.MaLichHen, @MaDKBanDau = lh.MaDK
    FROM dbo.CHI_TIET_BUOI_TAP bt WITH (READCOMMITTEDLOCK)
    JOIN dbo.LICH_HEN_PT lh WITH (READCOMMITTEDLOCK) ON lh.MaLichHen = bt.MaLichHen
    WHERE bt.MaBuoiTap = @MaBuoiTap;
    IF @MaLichHen IS NULL THROW 58103, N'Buổi tập không tồn tại.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT @DKKhoa = MaDK FROM dbo.DANG_KY_GOI WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDKBanDau;
        SELECT @MaDKSau = MaDK, @PTLich = MaHLV, @HVLich = MaHV, @TrangThai = TrangThai
        FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK) WHERE MaLichHen = @MaLichHen;
        SELECT @BuoiKhoa = MaBuoiTap FROM dbo.CHI_TIET_BUOI_TAP WITH (HOLDLOCK)
        WHERE MaBuoiTap = @MaBuoiTap AND MaLichHen = @MaLichHen;
        IF @DKKhoa IS NULL OR @MaDKSau IS NULL OR @MaDKSau <> @MaDKBanDau OR @BuoiKhoa IS NULL
            THROW 58104, N'Liên kết buổi tập đã thay đổi; tải lại dữ liệu trước khi lưu.', 1;
        IF @PTLich <> @MaHLV
            THROW 58105, N'Chỉ PT phụ trách buổi tập được thêm hoặc sửa InBody.', 1;
        IF @HVLich <> @MaHV
            THROW 58106, N'Hội viên được đo phải đúng hội viên của buổi tập.', 1;
        IF @TrangThai <> N'HoanThanh'
            THROW 58107, N'Chỉ được lưu InBody cho buổi tập đã hoàn thành.', 1;

        IF @MaInBodyNhap IS NULL
        BEGIN
            INSERT dbo.CHI_SO_THE_HINH
                (MaHV, MaHLV, MaBuoiTap, NgayDo, ChieuCao, CanNang, TyLeMo_PBF, KhoiLuongCo_SMM, BMI, GhiChu)
            VALUES (@MaHV, @MaHLV, @MaBuoiTap, @NgayDo, @ChieuCao, @CanNang,
                @TyLeMo_PBF, @KhoiLuongCo_SMM, @BMI, @GhiChu);
            SET @MaInBody = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            SELECT @InBodyKhoa = MaInBody, @PTCu = MaHLV, @HVCu = MaHV, @BuoiCu = MaBuoiTap
            FROM dbo.CHI_SO_THE_HINH WITH (UPDLOCK, HOLDLOCK) WHERE MaInBody = @MaInBodyNhap;
            IF @InBodyKhoa IS NULL
                THROW 58108, N'Bản ghi InBody cần sửa không tồn tại.', 1;
            IF @PTCu <> @MaHLV OR @HVCu <> @MaHV OR @BuoiCu <> @MaBuoiTap
                THROW 58109, N'Không được đổi PT, hội viên hoặc buổi tập của bản ghi InBody.', 1;
            UPDATE dbo.CHI_SO_THE_HINH
            SET NgayDo = @NgayDo, ChieuCao = @ChieuCao, CanNang = @CanNang,
                TyLeMo_PBF = @TyLeMo_PBF, KhoiLuongCo_SMM = @KhoiLuongCo_SMM,
                BMI = @BMI, GhiChu = @GhiChu
            WHERE MaInBody = @MaInBodyNhap;
            SET @MaInBody = @MaInBodyNhap;
        END;
        COMMIT TRANSACTION;
        SELECT @MaInBody AS MaInBody, @MaBuoiTap AS MaBuoiTap,
            @MaHV AS MaHV, @MaHLV AS MaHLV, @NgayDo AS NgayDo, @BMI AS BMI,
            CASE WHEN @MaInBodyNhap IS NULL THEN N'ThemMoi' ELSE N'CapNhat' END AS ThaoTac;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @MaInBody = NULL;
        THROW;
    END CATCH;
END;
GO
/*
    Task 7 — Vỹ: BR-REV02–04, RB-DOM-06, RB-TUP-06, RB-REL-09.
    Điểm gọi tin cậy lấy MaHV từ danh tính đã xác thực. SQL Server 2022.
    Không sửa chi tiết buổi tập để đánh dấu: tồn tại DANH_GIA_PT là đã đánh giá.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_GuiDanhGiaPT
    @MaHV INT,
    @MaBuoiTap INT,
    @SoSao INT,
    @NhanXet NVARCHAR(500) = NULL,
    @MaDanhGia INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @MaDanhGia = NULL;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Gửi đánh giá PT cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    DECLARE @MaLichHen INT, @MaDKBanDau INT, @MaDKSau INT, @DKKhoa INT,
        @HVLich INT, @TrangThai NVARCHAR(20), @BuoiKhoa INT, @NgayDanhGiaUTC DATETIME2(0);
    IF @MaHV IS NULL OR @MaHV <= 0 OR @MaBuoiTap IS NULL OR @MaBuoiTap <= 0
        THROW 58200, N'Cần mã hội viên và mã buổi tập hợp lệ để gửi đánh giá.', 1;
    IF @SoSao IS NULL OR @SoSao NOT BETWEEN 1 AND 5
        THROW 58201, N'Điểm đánh giá phải là số nguyên từ 1 đến 5.', 1;
    SELECT @MaLichHen = bt.MaLichHen, @MaDKBanDau = lh.MaDK
    FROM dbo.CHI_TIET_BUOI_TAP bt WITH (READCOMMITTEDLOCK)
    JOIN dbo.LICH_HEN_PT lh WITH (READCOMMITTEDLOCK) ON lh.MaLichHen = bt.MaLichHen
    WHERE bt.MaBuoiTap = @MaBuoiTap;
    IF @MaLichHen IS NULL THROW 58202, N'Buổi tập không tồn tại.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        SELECT @DKKhoa = MaDK FROM dbo.DANG_KY_GOI WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDKBanDau;
        SELECT @MaDKSau = MaDK, @HVLich = MaHV, @TrangThai = TrangThai
        FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK) WHERE MaLichHen = @MaLichHen;
        SELECT @BuoiKhoa = MaBuoiTap FROM dbo.CHI_TIET_BUOI_TAP WITH (HOLDLOCK)
        WHERE MaBuoiTap = @MaBuoiTap AND MaLichHen = @MaLichHen;
        IF @DKKhoa IS NULL OR @MaDKSau IS NULL OR @MaDKSau <> @MaDKBanDau OR @BuoiKhoa IS NULL
            THROW 58203, N'Liên kết buổi tập đã thay đổi; tải lại dữ liệu trước khi đánh giá.', 1;
        IF @HVLich <> @MaHV
            THROW 58204, N'Hội viên chỉ được đánh giá buổi tập của chính mình.', 1;
        IF @TrangThai <> N'HoanThanh'
            THROW 58205, N'Chỉ được đánh giá buổi tập đã hoàn thành.', 1;
        IF EXISTS (SELECT 1 FROM dbo.DANH_GIA_PT WITH (UPDLOCK, HOLDLOCK) WHERE MaBuoiTap = @MaBuoiTap)
            THROW 58206, N'Buổi tập đã được đánh giá; mỗi buổi chỉ được gửi một lần.', 1;
        SET @NgayDanhGiaUTC = DATETRUNC(SECOND, SYSUTCDATETIME());
        INSERT dbo.DANH_GIA_PT (MaBuoiTap, SoSao, NhanXet, NgayDanhGia)
        VALUES (@MaBuoiTap, @SoSao, @NhanXet, @NgayDanhGiaUTC);
        SET @MaDanhGia = CONVERT(INT, SCOPE_IDENTITY());
        COMMIT TRANSACTION;
        SELECT @MaDanhGia AS MaDanhGia, @MaBuoiTap AS MaBuoiTap,
            @SoSao AS SoSao, @NhanXet AS NhanXet, @NgayDanhGiaUTC AS NgayDanhGiaUTC;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        SET @MaDanhGia = NULL;
        IF ERROR_NUMBER() IN (2601, 2627)
            THROW 58206, N'Buổi tập đã được đánh giá; mỗi buổi chỉ được gửi một lần.', 1;
        THROW;
    END CATCH;
END;
GO
/*
    Task 7 - Vỹ: lịch dạy, hiệu suất CN08/CN09, học viên CN10, hồ sơ/ca PT.
    Cài sau Final.sql trong CSDL đã chọn; SQL Server 2022.
    Các mã chủ thể phải do điểm gọi tin cậy/ánh xạ SQL USER cung cấp.
    Tham số lọc không tự xác thực người gọi. Không cấp quyền SELECT TVF nội bộ.
    Báo cáo 13/11/2026 bỏ chuyên môn/chứng chỉ HLV: không dùng HLV_CHUYEN_MON.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER FUNCTION dbo.fn_Task7HieuSuatPT
(
    @MaHLV INT, @MaCN INT,
    @DauThang DATE, @CuoiThang DATE, @DauKPI DATE, @NgayBaoCao DATE
)
RETURNS TABLE
AS
RETURN
(
    WITH BuoiHopLe AS
    (
        SELECT lh.MaHLV, lh.MaCN, lh.NgayTap, bt.MaBuoiTap
        FROM dbo.LICH_HEN_PT AS lh
        INNER JOIN dbo.CHI_TIET_BUOI_TAP AS bt ON bt.MaLichHen = lh.MaLichHen
        WHERE lh.TrangThai = N'HoanThanh'
          AND (@MaHLV IS NULL OR lh.MaHLV = @MaHLV)
          AND (@MaCN IS NULL OR lh.MaCN = @MaCN)
    ), Thang AS
    (
        SELECT b.MaHLV,
               COUNT_BIG(*) AS SoBuoiHoanThanhThang,
               COUNT_BIG(dg.MaDanhGia) AS SoDanhGiaThang,
               AVG(CONVERT(DECIMAL(9,4), dg.SoSao)) AS DiemTrungBinhThang,
               SUM(CONVERT(DECIMAL(38,2), ISNULL(hh.SoTienHoaHong, 0))) AS TongHoaHongThang,
               SUM(CONVERT(BIGINT, CASE WHEN hh.MaHoaHong IS NULL THEN 1 ELSE 0 END))
                   AS SoBuoiThieuHoaHongThang
        FROM BuoiHopLe AS b
        LEFT JOIN dbo.DANH_GIA_PT AS dg ON dg.MaBuoiTap = b.MaBuoiTap
            AND dg.SoSao BETWEEN 1 AND 5
        LEFT JOIN dbo.HOA_HONG_BUOI_TAP AS hh ON hh.MaBuoiTap = b.MaBuoiTap
            AND hh.MaHLV = b.MaHLV AND hh.MaCN = b.MaCN
        WHERE b.NgayTap BETWEEN @DauThang AND @CuoiThang
        GROUP BY b.MaHLV
    ), KPI AS
    (
        SELECT b.MaHLV, COUNT_BIG(dg.MaDanhGia) AS SoDanhGia90Ngay,
               AVG(CONVERT(DECIMAL(9,4), dg.SoSao)) AS DiemKPI90Ngay
        FROM BuoiHopLe AS b
        INNER JOIN dbo.DANH_GIA_PT AS dg ON dg.MaBuoiTap = b.MaBuoiTap
            AND dg.SoSao BETWEEN 1 AND 5
        WHERE b.NgayTap BETWEEN @DauKPI AND @NgayBaoCao
        GROUP BY b.MaHLV
    )
    SELECT h.MaHLV, ns.HoTen, h.HangHLV, h.TrangThai AS TrangThaiHLV,
           ISNULL(t.SoBuoiHoanThanhThang, CONVERT(BIGINT, 0)) AS SoBuoiHoanThanhThang,
           ISNULL(t.SoDanhGiaThang, CONVERT(BIGINT, 0)) AS SoDanhGiaThang,
           t.DiemTrungBinhThang,
           ISNULL(k.SoDanhGia90Ngay, CONVERT(BIGINT, 0)) AS SoDanhGia90Ngay,
           k.DiemKPI90Ngay,
           ISNULL(t.TongHoaHongThang, CONVERT(DECIMAL(38,2), 0)) AS TongHoaHongThang,
           ISNULL(t.SoBuoiThieuHoaHongThang, CONVERT(BIGINT, 0)) AS SoBuoiThieuHoaHongThang
    FROM dbo.HUAN_LUYEN_VIEN AS h
    INNER JOIN dbo.NHAN_SU AS ns ON ns.MaNV = h.MaHLV
    LEFT JOIN Thang AS t ON t.MaHLV = h.MaHLV
    LEFT JOIN KPI AS k ON k.MaHLV = h.MaHLV
    WHERE (@MaHLV IS NULL OR h.MaHLV = @MaHLV)
      AND (@MaCN IS NULL OR ns.MaCN_HienTai = @MaCN
           OR t.MaHLV IS NOT NULL OR k.MaHLV IS NOT NULL)
);
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemLichDayPT
    @MaHLV INT, @NgayTap DATE
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaHLV IS NULL OR @NgayTap IS NULL
        THROW 58300, N'Cần MaHLV và NgayTap để xem lịch dạy.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaHLV)
        THROW 58301, N'Hồ sơ PT không tồn tại.', 1;

    SELECT lh.MaLichHen, lh.MaHLV, ns.HoTen AS HoTenHLV,
           lh.MaHV, hv.HoTen AS HoTenHoiVien, lh.MaDK, lh.MaCN,
           lh.NgayTap, lh.MaCa, ca.TenCa, ca.GioBatDau, ca.GioKetThuc,
           lh.TrangThai, dk.SoBuoiConLai, bt.MaBuoiTap,
           bt.NoiDungTap, bt.GhiChuTienDo
    FROM dbo.LICH_HEN_PT AS lh
    INNER JOIN dbo.HOI_VIEN AS hv ON hv.MaHV = lh.MaHV
    INNER JOIN dbo.NHAN_SU AS ns ON ns.MaNV = lh.MaHLV
    INNER JOIN dbo.CA_DAY AS ca ON ca.MaCa = lh.MaCa
    INNER JOIN dbo.DANG_KY_GOI AS dk ON dk.MaDK = lh.MaDK
    LEFT JOIN dbo.CHI_TIET_BUOI_TAP AS bt ON bt.MaLichHen = lh.MaLichHen
    WHERE lh.MaHLV = @MaHLV AND lh.NgayTap = @NgayTap
    ORDER BY ca.GioBatDau, lh.MaLichHen;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemHieuSuatCaNhanPT
    @MaHLV INT, @Nam INT, @Thang INT, @NgayBaoCao DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaHLV IS NULL OR NOT EXISTS
        (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaHLV)
        THROW 58301, N'Hồ sơ PT không tồn tại.', 1;
    IF @Nam IS NULL OR @Nam NOT BETWEEN 1 AND 9999
       OR @Thang IS NULL OR @Thang NOT BETWEEN 1 AND 12
        THROW 58302, N'Năm/tháng không hợp lệ.', 1;
    SET @NgayBaoCao = ISNULL(@NgayBaoCao, CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME())));
    IF @NgayBaoCao < CONVERT(DATE, '00010331', 112)
        THROW 58303, N'Ngày báo cáo không đủ 90 ngày trong miền DATE.', 1;

    DECLARE @DauThang DATE = DATEFROMPARTS(@Nam, @Thang, 1);
    DECLARE @CuoiThang DATE = EOMONTH(@DauThang);
    DECLARE @DauKPI DATE = DATEADD(DAY, -89, @NgayBaoCao);
    SELECT *, @DauThang AS DauThang, @CuoiThang AS CuoiThang,
           @DauKPI AS DauKPI, @NgayBaoCao AS NgayBaoCao
    FROM dbo.fn_Task7HieuSuatPT(@MaHLV, NULL, @DauThang, @CuoiThang, @DauKPI, @NgayBaoCao);

    -- Tập thứ hai đối soát hoa hồng tháng theo chi nhánh buổi, kể cả sau điều chuyển.
    SELECT lh.MaCN, cn.TenCN, COUNT_BIG(*) AS SoBuoiHoanThanh,
           SUM(CONVERT(DECIMAL(38,2), ISNULL(hh.SoTienHoaHong, 0))) AS TongHoaHong,
           SUM(CONVERT(BIGINT, CASE WHEN hh.MaHoaHong IS NULL THEN 1 ELSE 0 END)) AS SoBuoiThieuHoaHong
    FROM dbo.LICH_HEN_PT AS lh
    INNER JOIN dbo.CHI_TIET_BUOI_TAP AS bt ON bt.MaLichHen = lh.MaLichHen
    INNER JOIN dbo.CHI_NHANH AS cn ON cn.MaCN = lh.MaCN
    LEFT JOIN dbo.HOA_HONG_BUOI_TAP AS hh ON hh.MaBuoiTap = bt.MaBuoiTap
        AND hh.MaHLV = lh.MaHLV AND hh.MaCN = lh.MaCN
    WHERE lh.MaHLV = @MaHLV AND lh.TrangThai = N'HoanThanh'
      AND lh.NgayTap BETWEEN @DauThang AND @CuoiThang
    GROUP BY lh.MaCN, cn.TenCN
    ORDER BY lh.MaCN;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemHieuSuatPTChiNhanh
    @MaNguoiXem INT, @MaCN INT, @Nam INT, @Thang INT, @NgayBaoCao DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaNguoiXem IS NULL OR @MaCN IS NULL OR NOT EXISTS
    (
        SELECT 1 FROM dbo.NHAN_SU AS ns
        INNER JOIN dbo.CHUC_VU AS cv ON cv.MaChucVu = ns.MaChucVu
        WHERE ns.MaNV = @MaNguoiXem
          AND (cv.TenCV = N'GiamDoc' OR (cv.TenCV = N'QuanLy' AND ns.MaCN_HienTai = @MaCN))
    )
        THROW 58304, N'Người xem không có quyền quản lý chi nhánh này.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
        THROW 58305, N'Chi nhánh không tồn tại.', 1;
    IF @Nam IS NULL OR @Nam NOT BETWEEN 1 AND 9999
       OR @Thang IS NULL OR @Thang NOT BETWEEN 1 AND 12
        THROW 58302, N'Năm/tháng không hợp lệ.', 1;
    SET @NgayBaoCao = ISNULL(@NgayBaoCao, CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME())));
    IF @NgayBaoCao < CONVERT(DATE, '00010331', 112)
        THROW 58303, N'Ngày báo cáo không đủ 90 ngày trong miền DATE.', 1;
    DECLARE @DauThang DATE = DATEFROMPARTS(@Nam, @Thang, 1);
    DECLARE @CuoiThang DATE = EOMONTH(@DauThang);
    DECLARE @DauKPI DATE = DATEADD(DAY, -89, @NgayBaoCao);
    SELECT *, @MaCN AS MaCNBaoCao, @DauThang AS DauThang, @CuoiThang AS CuoiThang,
           @DauKPI AS DauKPI, @NgayBaoCao AS NgayBaoCao
    FROM dbo.fn_Task7HieuSuatPT(NULL, @MaCN, @DauThang, @CuoiThang, @DauKPI, @NgayBaoCao)
    ORDER BY MaHLV;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemHocVienPT
    @MaHLV INT, @NgayXem DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaHLV IS NULL OR NOT EXISTS
        (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaHLV)
        THROW 58301, N'Hồ sơ PT không tồn tại.', 1;
    SET @NgayXem = ISNULL(@NgayXem, CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME())));

    SELECT dk.MaHV, hv.HoTen AS HoTenHoiVien, dk.MaDK, dk.MaGoi, g.TenGoi, dk.MaCN,
           dk.NgayBatDau, dk.SoBuoiTong, dk.SoBuoiConLai,
           giu.SoLichDaDat, CONVERT(BIGINT, dk.SoBuoiConLai) - giu.SoLichDaDat AS SoBuoiKhaDung
    FROM dbo.DANG_KY_GOI AS dk
    INNER JOIN dbo.HOI_VIEN AS hv ON hv.MaHV = dk.MaHV
    INNER JOIN dbo.GOI_DICH_VU AS g ON g.MaGoi = dk.MaGoi
    CROSS APPLY
    (
        SELECT COUNT_BIG(*) AS SoLichDaDat
        FROM dbo.LICH_HEN_PT AS lh
        WHERE lh.MaDK = dk.MaDK AND lh.TrangThai = N'DaDat'
    ) AS giu
    WHERE g.LoaiGoi = N'GoiPT' AND dk.TrangThai = N'DangHoatDong'
      AND dk.NgayBatDau <= @NgayXem AND dk.NgayHetHan IS NULL
      AND dk.SoBuoiConLai > giu.SoLichDaDat
      AND EXISTS
      (
          SELECT 1 FROM dbo.LICH_HEN_PT AS lh
          WHERE lh.MaDK = dk.MaDK AND lh.MaHV = dk.MaHV
            AND lh.MaHLV = @MaHLV
            -- Review Huy 15/11: giữ quan hệ với PT đã dạy chính đăng ký này,
            -- kể cả khi chưa đặt lịch tiếp; chỉ lịch hủy không tạo quan hệ.
            AND ((lh.TrangThai = N'DaDat' AND lh.NgayTap >= @NgayXem)
                 OR lh.TrangThai = N'HoanThanh')
      )
    ORDER BY dk.MaHV, dk.MaDK;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuHoSoPT
    @MaCN INT, @NgayTap DATE
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaCN IS NULL OR @NgayTap IS NULL
        THROW 58306, N'Cần chi nhánh và ngày tập để tra cứu PT.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN AND TrangThai = N'HoatDong')
        THROW 58305, N'Chi nhánh không tồn tại hoặc đang ngừng hoạt động.', 1;
    SELECT h.MaHLV, ns.HoTen, h.HangHLV, h.TrangThai, @MaCN AS MaCN, cn.TenCN,
           @NgayTap AS NgayTap
    FROM dbo.HUAN_LUYEN_VIEN AS h
    INNER JOIN dbo.NHAN_SU AS ns ON ns.MaNV = h.MaHLV
    INNER JOIN dbo.CHUC_VU AS cv ON cv.MaChucVu = ns.MaChucVu AND cv.TenCV = N'PT'
    INNER JOIN dbo.CHI_NHANH AS cn ON cn.MaCN = @MaCN
    WHERE h.TrangThai = N'DangLamViec'
      AND (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_DIEU_CHUYEN AS dc
           WHERE dc.MaNV = h.MaHLV AND dc.NgayBatDau <= @NgayTap
             AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap)) = 1
      AND EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN AS dc
                  WHERE dc.MaNV = h.MaHLV AND dc.MaCN = @MaCN AND dc.NgayBatDau <= @NgayTap
                    AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap))
    ORDER BY h.MaHLV;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuLichTrongPT
    @MaHV INT, @MaCN INT, @NgayTap DATE, @MaHLV INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaHV IS NULL OR @MaCN IS NULL OR @NgayTap IS NULL
        THROW 58306, N'Cần hội viên, chi nhánh và ngày tập để tra cứu lịch.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
        THROW 58307, N'Hội viên không tồn tại.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN AND TrangThai = N'HoatDong')
        THROW 58305, N'Chi nhánh không tồn tại hoặc đang ngừng hoạt động.', 1;
    IF @MaHLV IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaHLV)
        THROW 58301, N'Hồ sơ PT không tồn tại.', 1;
    DECLARE @HienTaiVN DATETIME2(7) = DATEADD(HOUR, 7, SYSUTCDATETIME());
    SELECT h.MaHLV, ns.HoTen, h.HangHLV, @MaCN AS MaCN, @NgayTap AS NgayTap,
           ca.MaCa, ca.TenCa, ca.GioBatDau, ca.GioKetThuc
    FROM dbo.HUAN_LUYEN_VIEN AS h
    INNER JOIN dbo.NHAN_SU AS ns ON ns.MaNV = h.MaHLV
    INNER JOIN dbo.CHUC_VU AS cv ON cv.MaChucVu = ns.MaChucVu AND cv.TenCV = N'PT'
    INNER JOIN dbo.CHI_NHANH AS cn ON cn.MaCN = @MaCN
    CROSS JOIN dbo.CA_DAY AS ca
    WHERE h.TrangThai = N'DangLamViec' AND (@MaHLV IS NULL OR h.MaHLV = @MaHLV)
      AND ca.GioBatDau >= cn.GioMoCua AND ca.GioKetThuc <= cn.GioDongCua
      AND DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), ca.GioBatDau),
                  CONVERT(DATETIME2(7), @NgayTap)) > @HienTaiVN
      AND NOT EXISTS (SELECT 1 FROM dbo.CA_DAY AS khac
                      WHERE khac.MaCa <> ca.MaCa AND khac.GioBatDau < ca.GioKetThuc
                        AND ca.GioBatDau < khac.GioKetThuc)
      AND (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_DIEU_CHUYEN AS dc
           WHERE dc.MaNV = h.MaHLV AND dc.NgayBatDau <= @NgayTap
             AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap)) = 1
      AND EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN AS dc
                  WHERE dc.MaNV = h.MaHLV AND dc.MaCN = @MaCN AND dc.NgayBatDau <= @NgayTap
                    AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap))
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.LICH_HEN_PT AS lh
          INNER JOIN dbo.CA_DAY AS daDat ON daDat.MaCa = lh.MaCa
          WHERE lh.NgayTap = @NgayTap AND lh.TrangThai <> N'DaHuy'
            AND (lh.MaHLV = h.MaHLV OR lh.MaHV = @MaHV)
            AND daDat.GioBatDau < ca.GioKetThuc AND ca.GioBatDau < daDat.GioKetThuc
      )
    ORDER BY ca.GioBatDau, h.MaHLV;
END;
GO
/*
    Task 7 - Vỹ: CN20 / BR-GOAL01–04, mục tiêu thuộc đúng hội viên.
    Cài sau Final.sql trong CSDL đã chọn; SQL Server 2022.
    MaHV phải đến từ điểm gọi tin cậy/ánh xạ SQL USER, không lấy trực tiếp từ UI.
    Không tự kết luận đạt mục tiêu từ InBody; hội viên cập nhật trạng thái.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuMucTieuTapLuyen
    @MaHV INT,
    @LoaiMucTieu NVARCHAR(50),
    @CanNangMucTieu DECIMAL(5,2) = NULL,
    @HanHoanThanh DATE = NULL,
    @TrangThai NVARCHAR(20) = N'DangThucHien',
    @MaMucTieu INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0
    BEGIN
        RAISERROR (N'Lưu mục tiêu cần được gọi ngoài giao dịch của bên gọi.', 16, 1);
        RETURN;
    END;
    SET XACT_ABORT ON;
    SET IMPLICIT_TRANSACTIONS OFF;
    IF @MaHV IS NULL OR @LoaiMucTieu IS NULL
       OR @LoaiMucTieu NOT IN (N'Giảm mỡ', N'Tăng cơ', N'Giữ dáng')
       OR (@CanNangMucTieu IS NOT NULL AND @CanNangMucTieu <= 0)
       OR @TrangThai IS NULL OR @TrangThai NOT IN (N'DangThucHien', N'DatDuoc', N'Huy')
        THROW 58400, N'Hội viên, loại mục tiêu, cân nặng hoặc trạng thái không hợp lệ.', 1;
    IF @MaMucTieu IS NULL AND @TrangThai <> N'DangThucHien'
        THROW 58401, N'Mục tiêu mới phải ở trạng thái DangThucHien.', 1;
    DECLARE @MaMoi INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WITH (HOLDLOCK) WHERE MaHV = @MaHV)
            THROW 58402, N'Hội viên không tồn tại.', 1;
        IF @MaMucTieu IS NULL
        BEGIN
            INSERT dbo.MUC_TIEU_TAP_LUYEN
                (MaHV, LoaiMucTieu, CanNangMucTieu, HanHoanThanh, TrangThai)
            VALUES (@MaHV, @LoaiMucTieu, @CanNangMucTieu, @HanHoanThanh, N'DangThucHien');
            SET @MaMoi = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.MUC_TIEU_TAP_LUYEN WITH (UPDLOCK, HOLDLOCK)
                           WHERE MaMucTieu = @MaMucTieu AND MaHV = @MaHV)
                THROW 58403, N'Mục tiêu không tồn tại hoặc không thuộc hội viên này.', 1;
            UPDATE dbo.MUC_TIEU_TAP_LUYEN
            SET LoaiMucTieu = @LoaiMucTieu, CanNangMucTieu = @CanNangMucTieu,
                HanHoanThanh = @HanHoanThanh, TrangThai = @TrangThai
            WHERE MaMucTieu = @MaMucTieu AND MaHV = @MaHV;
            SET @MaMoi = @MaMucTieu;
        END;
        COMMIT TRANSACTION;
        SET @MaMucTieu = @MaMoi;
        SELECT MaMucTieu, MaHV, LoaiMucTieu, CanNangMucTieu, HanHoanThanh, TrangThai
        FROM dbo.MUC_TIEU_TAP_LUYEN WHERE MaMucTieu = @MaMoi AND MaHV = @MaHV;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemMucTieuTapLuyen
    @MaHV INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaHV IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
        THROW 58402, N'Hội viên không tồn tại.', 1;
    SELECT MaMucTieu, MaHV, LoaiMucTieu, CanNangMucTieu, HanHoanThanh, TrangThai
    FROM dbo.MUC_TIEU_TAP_LUYEN
    WHERE MaHV = @MaHV
    ORDER BY MaMucTieu DESC;

    -- Tập thứ hai: lần đo gần nhất hợp lệ; không suy trạng thái mục tiêu tự động.
    SELECT TOP (1) i.MaInBody, i.MaHV, i.MaHLV, i.MaBuoiTap, i.NgayDo,
           i.ChieuCao, i.CanNang, i.TyLeMo_PBF, i.KhoiLuongCo_SMM, i.BMI, i.GhiChu
    FROM dbo.CHI_SO_THE_HINH AS i
    INNER JOIN dbo.CHI_TIET_BUOI_TAP AS bt ON bt.MaBuoiTap = i.MaBuoiTap
    INNER JOIN dbo.LICH_HEN_PT AS lh ON lh.MaLichHen = bt.MaLichHen
    WHERE i.MaHV = @MaHV AND lh.MaHV = i.MaHV AND lh.MaHLV = i.MaHLV
      AND lh.TrangThai = N'HoanThanh'
    ORDER BY i.NgayDo DESC, i.MaInBody DESC;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_DieuChuyenNhanSu
    @MaNV               INT,            -- Mã nhân sự cần điều chuyển (PK trong NHAN_SU)
    @MaCN_Moi           INT,            -- Mã chi nhánh tiếp nhận công tác mới
    @NgayBatDau_Moi     DATE,           -- Ngày bắt đầu làm việc tại chi nhánh mới
    @MaNV_Duyet         INT             -- Mã nhân sự phê duyệt quyết định (Ban Giám đốc có thẩm quyền)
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

        -- 2.2. Kiểm tra nhân sự phê duyệt quyết định: không tự duyệt và phải có thẩm quyền (Ban Giám đốc)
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

        IF @TenCVDuyet NOT IN (N'GiamDoc')
        BEGIN
            THROW 54004, N'[E4-04] Người duyệt điều chuyển (@MaNV_Duyet) không đủ thẩm quyền (chỉ Giám đốc mới có quyền phê duyệt).', 1;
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
CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoHoaHongThang
    @Thang          INT,            -- Tháng báo cáo (1 - 12)
    @Nam            INT,            -- Năm báo cáo (>= 2020)
    @MaCN           INT = NULL,     -- Mã chi nhánh cần lọc (NULL: toàn bộ hệ thống)
    @MaHLV          INT = NULL      -- Mã huấn luyện viên cần lọc (NULL: toàn bộ HLV)
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    -- BƯỚC 1: KIỂM TRA ĐẦU VÀO VÀ THIẾT LẬP KHOẢNG THỜI GIAN SARGABLE
    IF @Thang IS NULL OR @Nam IS NULL OR @Thang NOT BETWEEN 1 AND 12 OR @Nam < 2020
    BEGIN
        THROW 54010, N'Thông tin tháng hoặc năm không hợp lệ (@Thang từ 1-12, @Nam >= 2020).', 1;
    END;

    DECLARE @NgayDauThang DATE = DATEFROMPARTS(@Nam, @Thang, 1);
    DECLARE @NgayCuoiThang DATE = EOMONTH(@NgayDauThang);

    -- BƯỚC 2: TRÍCH XUẤT TẬP HẸP BUỔI HOA HỒNG THEO NGÀY TẬP VÀ CHI NHÁNH BUỔI
    -- Lọc lhp.TrangThai = N'HoanThanh' để khớp filtered index IX_LICH_HEN_PT_NgayTap_TrangThai;
    -- chỉ lưu các khóa tối thiểu vào #HoaHongThang và chỉ nối bảng tra cứu sau khi gom nhóm / lọc điều chuyển.
    IF OBJECT_ID('tempdb..#HoaHongThang') IS NOT NULL DROP TABLE #HoaHongThang;
    IF OBJECT_ID('tempdb..#TongHopHLV') IS NOT NULL DROP TABLE #TongHopHLV;
    IF OBJECT_ID('tempdb..#HLVDieuChuyen') IS NOT NULL DROP TABLE #HLVDieuChuyen;

    SELECT
        hh.MaBuoiTap,
        hh.MaHLV,
        hh.MaCN,
        hh.SoTienHoaHong,
        hh.ThoiGianGhiNhan,
        lhp.MaLichHen,
        lhp.NgayTap,
        lhp.MaDK
    INTO #HoaHongThang
    FROM dbo.LICH_HEN_PT lhp WITH (NOLOCK)
    JOIN dbo.CHI_TIET_BUOI_TAP ct WITH (NOLOCK)
      ON ct.MaLichHen = lhp.MaLichHen
    JOIN dbo.HOA_HONG_BUOI_TAP hh WITH (NOLOCK)
      ON hh.MaBuoiTap = ct.MaBuoiTap
    WHERE lhp.NgayTap >= @NgayDauThang
      AND lhp.NgayTap <= @NgayCuoiThang
      AND lhp.TrangThai = N'HoanThanh'
      AND (@MaCN IS NULL OR hh.MaCN = @MaCN)
      AND (@MaHLV IS NULL OR hh.MaHLV = @MaHLV);

    SELECT
        h.MaHLV,
        h.MaCN,
        COUNT(h.MaBuoiTap) AS SoBuoiHoanThanh,
        SUM(h.SoTienHoaHong) AS TongHoaHong,
        CAST(ROUND(AVG(h.SoTienHoaHong), 0) AS DECIMAL(18,0)) AS HoaHongTrungBinhBuoi
    INTO #TongHopHLV
    FROM #HoaHongThang h
    GROUP BY
        h.MaHLV,
        h.MaCN;

    -- KẾT QUẢ 1: BẢNG TỔNG HỢP HOA HỒNG THEO TỪNG HLV VÀ TỪNG CHI NHÁNH TRONG THÁNG
    SELECT
        t.MaHLV,
        ns.HoTen AS HoTenPT,
        t.MaCN,
        cn.TenCN AS TenChiNhanh,
        t.SoBuoiHoanThanh,
        t.TongHoaHong,
        t.HoaHongTrungBinhBuoi,
        @Thang AS Thang,
        @Nam AS Nam
    FROM #TongHopHLV t
    JOIN dbo.NHAN_SU ns WITH (NOLOCK)
      ON t.MaHLV = ns.MaNV
    JOIN dbo.CHI_NHANH cn WITH (NOLOCK)
      ON t.MaCN = cn.MaCN
    ORDER BY
        t.MaHLV ASC,
        t.MaCN ASC;

    -- KẾT QUẢ 2: CHI TIẾT HOA HỒNG TỪNG BUỔI CỦA CÁC HLV CÓ ĐIỀU CHUYỂN TRONG THÁNG
    IF @MaHLV IS NOT NULL
    BEGIN
        SELECT
            h.MaHLV,
            ns.HoTen AS HoTenPT,
            h.MaBuoiTap,
            h.MaLichHen,
            h.NgayTap,
            g.TenGoi,
            g.LoaiGoi,
            h.MaCN,
            cn.TenCN AS TenChiNhanh,
            h.SoTienHoaHong,
            h.ThoiGianGhiNhan
        FROM #HoaHongThang h
        JOIN dbo.NHAN_SU ns WITH (NOLOCK)
          ON h.MaHLV = ns.MaNV
        JOIN dbo.CHI_NHANH cn WITH (NOLOCK)
          ON h.MaCN = cn.MaCN
        JOIN dbo.DANG_KY_GOI dk WITH (NOLOCK)
          ON h.MaDK = dk.MaDK
        JOIN dbo.GOI_DICH_VU g WITH (NOLOCK)
          ON dk.MaGoi = g.MaGoi
        ORDER BY
            h.MaHLV ASC,
            h.NgayTap ASC,
            h.MaBuoiTap ASC;
    END
    ELSE
    BEGIN
        SELECT MaHLV
        INTO #HLVDieuChuyen
        FROM #TongHopHLV
        GROUP BY MaHLV
        HAVING COUNT(DISTINCT MaCN) > 1;

        SELECT
            h.MaHLV,
            ns.HoTen AS HoTenPT,
            h.MaBuoiTap,
            h.MaLichHen,
            h.NgayTap,
            g.TenGoi,
            g.LoaiGoi,
            h.MaCN,
            cn.TenCN AS TenChiNhanh,
            h.SoTienHoaHong,
            h.ThoiGianGhiNhan
        FROM #HoaHongThang h
        JOIN #HLVDieuChuyen dc
          ON h.MaHLV = dc.MaHLV
        JOIN dbo.NHAN_SU ns WITH (NOLOCK)
          ON h.MaHLV = ns.MaNV
        JOIN dbo.CHI_NHANH cn WITH (NOLOCK)
          ON h.MaCN = cn.MaCN
        JOIN dbo.DANG_KY_GOI dk WITH (NOLOCK)
          ON h.MaDK = dk.MaDK
        JOIN dbo.GOI_DICH_VU g WITH (NOLOCK)
          ON dk.MaGoi = g.MaGoi
        ORDER BY
            h.MaHLV ASC,
            h.NgayTap ASC,
            h.MaBuoiTap ASC;
    END;

    -- KẾT QUẢ 3: KPI TỔNG QUAN HOA HỒNG TOÀN CHUỖI / CHI NHÁNH TRONG THÁNG
    SELECT
        ISNULL(SUM(t.SoBuoiHoanThanh), 0) AS TongBuoiTapToanHeThong,
        ISNULL(SUM(t.TongHoaHong), 0) AS TongHoaHongChiTra,
        COUNT(DISTINCT t.MaHLV) AS SoHLVDuocChiTra,
        @Thang AS Thang,
        @Nam AS Nam,
        @MaCN AS MaCN_Loc
    FROM #TongHopHLV t;

    IF OBJECT_ID('tempdb..#HLVDieuChuyen') IS NOT NULL DROP TABLE #HLVDieuChuyen;
    IF OBJECT_ID('tempdb..#TongHopHLV') IS NOT NULL DROP TABLE #TongHopHLV;
    IF OBJECT_ID('tempdb..#HoaHongThang') IS NOT NULL DROP TABLE #HoaHongThang;
END;
GO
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
CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh
    @MaCN           INT,                        -- Mã chi nhánh cần xem báo cáo
    @TuNgay         DATE,                       -- Từ ngày (theo giờ Việt Nam UTC+7)
    @DenNgay        DATE,                       -- Đến ngày (theo giờ Việt Nam UTC+7)
    @LoaiKy         VARCHAR(10) = 'THANG',      -- Loại kỳ báo cáo: 'NGAY', 'THANG', 'QUY', 'NAM'
    @MocThoiGian    DATETIME2(0) = NULL         -- Mốc thời gian khảo sát tức thời (tùy chọn, theo giờ VN UTC+7)
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    -- BƯỚC 1: KIỂM TRA TÍNH HỢP LỆ THAM SỐ
    IF @MaCN IS NULL OR @TuNgay IS NULL OR @DenNgay IS NULL
    BEGIN
        THROW 55000, N'Báo cáo yêu cầu cung cấp đầy đủ: Mã chi nhánh (@MaCN), Từ ngày (@TuNgay), Đến ngày (@DenNgay).', 1;
    END;

    IF @TuNgay > @DenNgay
    BEGIN
        THROW 55003, N'Khoảng thời gian không hợp lệ: Từ ngày (@TuNgay) không được lớn hơn Đến ngày (@DenNgay).', 1;
    END;

    SET @LoaiKy = UPPER(ISNULL(@LoaiKy, 'THANG'));
    IF @LoaiKy NOT IN ('NGAY', 'THANG', 'QUY', 'NAM')
    BEGIN
        THROW 55005, N'Loại kỳ báo cáo (@LoaiKy) không hợp lệ. Chỉ chấp nhận: ''NGAY'', ''THANG'', ''QUY'', ''NAM''.', 1;
    END;

    -- BƯỚC 2: KIỂM TRA SỰ TỒN TẠI VÀ SỨC CHỨA CỦA CHI NHÁNH (BR5-01, RC5-01, Mã lỗi E5-01)
    DECLARE @TenCN NVARCHAR(100);
    DECLARE @DiaChiCN NVARCHAR(255);
    DECLARE @SucChua INT;

    SELECT
        @TenCN = TenCN,
        @DiaChiCN = DiaChi,
        @SucChua = SucChua
    FROM dbo.CHI_NHANH WITH (NOLOCK)
    WHERE MaCN = @MaCN;

    IF @TenCN IS NULL
    BEGIN
        THROW 55004, N'Chi nhánh được yêu cầu (@MaCN) không tồn tại trong hệ thống FitLife Hub.', 1;
    END;

    IF @SucChua IS NULL OR @SucChua <= 0
    BEGIN
        THROW 55001, N'[E5-01] Chưa cấu hình sức chứa tối đa cho chi nhánh. Không thể tính tỷ lệ lấp đầy.', 1;
    END;

    -- BƯỚC 3: KIỂM TRA NGOẠI LỆ DỮ LIỆU TRỐNG (Mã lỗi E5-02)
    DECLARE @CoDuLieuCheckIn BIT = 0;
    DECLARE @CoDuLieuDoanhThu BIT = 0;

    IF EXISTS (
        SELECT 1
        FROM dbo.TONG_HOP_CHECKIN_GIO WITH (NOLOCK)
        WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay
    ) OR EXISTS (
        SELECT 1
        FROM dbo.LICH_SU_CHECKIN WITH (NOLOCK)
        WHERE MaCN = @MaCN
          AND GioVao >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay))
          AND GioVao <= DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))))
    )
        SET @CoDuLieuCheckIn = 1;

    IF EXISTS (
        SELECT 1
        FROM dbo.TONG_HOP_DOANH_THU_NGAY WITH (NOLOCK)
        WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay
    ) OR EXISTS (
        SELECT 1
        FROM dbo.HOA_DON WITH (NOLOCK)
        WHERE (MaCN = @MaCN OR KenhBan = N'Online')
          AND NgayLap >= DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay))
          AND NgayLap <= DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))))
    )
        SET @CoDuLieuDoanhThu = 1;

    IF @CoDuLieuCheckIn = 0 AND @CoDuLieuDoanhThu = 0
    BEGIN
        -- Kết quả 1 rỗng kèm thông báo E5-02
        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            @TuNgay AS TuNgay,
            @DenNgay AS DenNgay,
            N'[E5-02] Không có dữ liệu trong khoảng thời gian được chọn.' AS ThongBao;

        -- Kết quả 2 rỗng kèm thông báo E5-02
        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            @TuNgay AS TuNgay,
            @DenNgay AS DenNgay,
            N'[E5-02] Không có dữ liệu trong khoảng thời gian được chọn.' AS ThongBao;
        RETURN;
    END;

    -- KẾT QUẢ TÙY CHỌN: LẤP ĐẦY ƯỚC TÍNH TẠI MỐC THỜI GIAN T (NẾU CUNG CẤP @MocThoiGian)
    -- Lọc log check-in theo chi nhánh trong cửa sổ 90 phút [T - 90 phút, T]
    IF @MocThoiGian IS NOT NULL
    BEGIN
        DECLARE @MocThoiGianUTC DATETIME2(0) = DATEADD(HOUR, -7, @MocThoiGian);
        DECLARE @CuaSoBatDauUTC DATETIME2(0) = DATEADD(MINUTE, -90, @MocThoiGianUTC);

        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            @SucChua AS SucChuaToiDa,
            @MocThoiGian AS MocKhaoSatVN,
            DATEADD(MINUTE, -90, @MocThoiGian) AS CuaSoBatDauVN,
            COUNT(ci.MaCheckIn) AS SoKhachDangTapUocTinh,
            CAST(
                ROUND(COUNT(ci.MaCheckIn) * 100.0 / @SucChua, 2)
                AS DECIMAL(5,2)
            ) AS TyLeLapDayUocTinhPhanTram,
            CASE
                WHEN COUNT(ci.MaCheckIn) * 100.0 / @SucChua >= 90.0 THEN N'Báo động quá tải (>= 90%)'
                WHEN COUNT(ci.MaCheckIn) * 100.0 / @SucChua >= 70.0 THEN N'Đông đúc (70 - 89%)'
                WHEN COUNT(ci.MaCheckIn) * 100.0 / @SucChua >= 30.0 THEN N'Bình thường (30 - 69%)'
                ELSE N'Thấp (< 30%)'
            END AS TrangThaiCongSuat,
            N'Cửa sổ 90 phút (thời gian lưu lại trung bình 1,5 giờ theo BR-REP01)' AS PhuongPhapUocLuong
        FROM dbo.LICH_SU_CHECKIN ci WITH (NOLOCK)
        WHERE ci.MaCN = @MaCN
          AND ci.GioVao >= @CuaSoBatDauUTC
          AND ci.GioVao <= @MocThoiGianUTC;
    END;

    -- Số ngày thực tế trong khoảng thời gian để tính trung bình ngày
    DECLARE @SoNgayTrongKy INT = DATEDIFF(DAY, @TuNgay, @DenNgay) + 1;
    IF @SoNgayTrongKy <= 0 SET @SoNgayTrongKy = 1;

    -- KẾT QUẢ 1: TỶ LỆ LẤP ĐẦY THEO KHUNG GIỜ (0H - 23H) TRONG KỲ (BR5-01, BR-REP01)
    -- Sử dụng CTE số sinh đủ 24 khung giờ, LEFT JOIN bảng tổng hợp TONG_HOP_CHECKIN_GIO
    -- Ước tính số người có mặt đồng thời theo thời gian ở lại 1,5 giờ (90 phút).
    ;WITH GioTrongNgay AS (
        SELECT 0 AS KhungGio
        UNION ALL
        SELECT KhungGio + 1 FROM GioTrongNgay WHERE KhungGio < 23
    ),
    TongHopGio AS (
        SELECT
            KhungGio,
            SUM(SoLuotCheckIn) AS TongLuotCheckIn,
            MAX(SoLuotCheckIn) AS LuotCheckInCaoNhat
        FROM dbo.TONG_HOP_CHECKIN_GIO WITH (NOLOCK)
        WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay
        GROUP BY KhungGio
    )
    SELECT
        @MaCN AS MaCN,
        @TenCN AS TenCN,
        g.KhungGio,
        RIGHT('0' + CAST(g.KhungGio AS VARCHAR(2)), 2) + ':00 - ' + RIGHT('0' + CAST(g.KhungGio AS VARCHAR(2)), 2) + ':59' AS KhungGioHienThi,
        ISNULL(th.TongLuotCheckIn, 0) AS TongLuotCheckIn,
        CAST(ROUND(ISNULL(th.TongLuotCheckIn, 0) * 1.0 / @SoNgayTrongKy, 1) AS DECIMAL(7,1)) AS TrungBinhLuotMoiNgay,
        @SucChua AS SucChuaToiDa,
        -- Số khách có mặt đồng thời ước tính trung bình theo cửa sổ 1,5 giờ (BR-REP01)
        CAST(
            ROUND((ISNULL(th.TongLuotCheckIn, 0) * 1.0 / @SoNgayTrongKy) * 1.5, 0)
            AS INT
        ) AS SoKhachCoMatDongThoiUocTinh,
        -- Tỷ lệ lấp đầy ước tính theo sức chứa dựa trên cửa sổ 1,5 giờ
        CAST(
            ROUND(
                ((ISNULL(th.TongLuotCheckIn, 0) * 1.0 / @SoNgayTrongKy) * 1.5) * 100.0 / @SucChua,
                2
            ) AS DECIMAL(5,2)
        ) AS TyLeLapDayUocTinhPhanTram,
        -- Tỷ lệ lấp đầy tại đỉnh điểm cao nhất ghi nhận trong kỳ
        CAST(
            ROUND(
                ISNULL(th.LuotCheckInCaoNhat, 0) * 100.0 / @SucChua,
                2
            ) AS DECIMAL(5,2)
        ) AS TyLeLapDayDinhDiemPhanTram
    FROM GioTrongNgay g
    LEFT JOIN TongHopGio th ON g.KhungGio = th.KhungGio
    ORDER BY g.KhungGio ASC;

    -- KẾT QUẢ 2: TỔNG HỢP DOANH THU CHI NHÁNH THEO KỲ BÁO CÁO (BR5-02)
    -- Gom nhóm doanh thu và số hóa đơn theo @LoaiKy: 'NGAY', 'THANG', 'QUY', 'NAM'
    -- Đọc từ TONG_HOP_DOANH_THU_NGAY (nếu có) hoặc tính từ HOA_DON chuẩn hóa theo BR-REP06.
    IF EXISTS (SELECT 1 FROM dbo.TONG_HOP_DOANH_THU_NGAY WITH (NOLOCK) WHERE MaCN = @MaCN AND Ngay >= @TuNgay AND Ngay <= @DenNgay)
    BEGIN
        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            CASE @LoaiKy
                WHEN 'NGAY'  THEN CONVERT(VARCHAR(10), dt.Ngay, 120)
                WHEN 'THANG' THEN FORMAT(dt.Ngay, 'yyyy-MM')
                WHEN 'QUY'   THEN CAST(YEAR(dt.Ngay) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, dt.Ngay) AS VARCHAR(1))
                WHEN 'NAM'   THEN CAST(YEAR(dt.Ngay) AS VARCHAR(4))
            END AS KyBaoCao,
            SUM(dt.SoHoaDon) AS TongSoHoaDon,
            SUM(dt.TongDoanhThu) AS TongDoanhThu,
            CAST(
                ROUND(
                    CASE WHEN SUM(dt.SoHoaDon) > 0 THEN SUM(dt.TongDoanhThu) * 1.0 / SUM(dt.SoHoaDon) ELSE 0 END,
                    0
                ) AS DECIMAL(18,0)
            ) AS DoanhThuTrungBinhMoiHoaDon
        FROM dbo.TONG_HOP_DOANH_THU_NGAY dt WITH (NOLOCK)
        WHERE dt.MaCN = @MaCN AND dt.Ngay >= @TuNgay AND dt.Ngay <= @DenNgay
        GROUP BY
            CASE @LoaiKy
                WHEN 'NGAY'  THEN CONVERT(VARCHAR(10), dt.Ngay, 120)
                WHEN 'THANG' THEN FORMAT(dt.Ngay, 'yyyy-MM')
                WHEN 'QUY'   THEN CAST(YEAR(dt.Ngay) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, dt.Ngay) AS VARCHAR(1))
                WHEN 'NAM'   THEN CAST(YEAR(dt.Ngay) AS VARCHAR(4))
            END
        ORDER BY KyBaoCao ASC;
    END
    ELSE
    BEGIN
        -- Đọc trực tiếp từ HOA_DON nếu bảng tổng hợp chưa chạy batch
        DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
        DECLARE @KetThucUTC DATETIME2(0) = DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))));

        ;WITH HoaDonChiNhanh AS (
            SELECT
                hd.MaHD,
                hd.ThanhTien,
                CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap)) AS NgayLapVN
            FROM dbo.HOA_DON hd WITH (NOLOCK)
            LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
            WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
              AND (
                  (hd.KenhBan = N'TaiQuay' AND hd.MaCN = @MaCN)
                  OR (hd.KenhBan = N'Online' AND hv.MaCN = @MaCN)
              )
        )
        SELECT
            @MaCN AS MaCN,
            @TenCN AS TenCN,
            CASE @LoaiKy
                WHEN 'NGAY'  THEN CONVERT(VARCHAR(10), hd.NgayLapVN, 120)
                WHEN 'THANG' THEN FORMAT(hd.NgayLapVN, 'yyyy-MM')
                WHEN 'QUY'   THEN CAST(YEAR(hd.NgayLapVN) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, hd.NgayLapVN) AS VARCHAR(1))
                WHEN 'NAM'   THEN CAST(YEAR(hd.NgayLapVN) AS VARCHAR(4))
            END AS KyBaoCao,
            COUNT(hd.MaHD) AS TongSoHoaDon,
            ISNULL(SUM(hd.ThanhTien), 0) AS TongDoanhThu,
            CAST(
                ROUND(
                    CASE WHEN COUNT(hd.MaHD) > 0 THEN ISNULL(SUM(hd.ThanhTien), 0) * 1.0 / COUNT(hd.MaHD) ELSE 0 END,
                    0
                ) AS DECIMAL(18,0)
            ) AS DoanhThuTrungBinhMoiHoaDon
        FROM HoaDonChiNhanh hd
        GROUP BY
            CASE @LoaiKy
                WHEN 'NGAY'  THEN CONVERT(VARCHAR(10), hd.NgayLapVN, 120)
                WHEN 'THANG' THEN FORMAT(hd.NgayLapVN, 'yyyy-MM')
                WHEN 'QUY'   THEN CAST(YEAR(hd.NgayLapVN) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, hd.NgayLapVN) AS VARCHAR(1))
                WHEN 'NAM'   THEN CAST(YEAR(hd.NgayLapVN) AS VARCHAR(4))
            END
        ORDER BY KyBaoCao ASC;
    END;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang
    @NgayChot       DATE = NULL     -- Mốc ngày chốt báo cáo (NULL: lấy ngày hiện tại CAST(GETDATE() AS DATE))
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    -- BƯỚC 1: XÁC ĐỊNH KỲ BÁO CÁO 6 THÁNG GẦN NHẤT THEO BIÊN THÁNG DƯƠNG LỊCH
    -- Căn chuẩn biên đầu tháng thứ 6 tính lùi để khớp với ranh giới phân vùng vật lý tháng của HOA_DON.
    IF @NgayChot IS NULL
    BEGIN
        SET @NgayChot = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
    END;

    -- Xác định biên 6 tháng trọn vẹn: từ ngày 1 của tháng thứ 6 tính lùi đến ngày chốt
    DECLARE @TuNgay DATE = DATEFROMPARTS(YEAR(DATEADD(MONTH, -5, @NgayChot)), MONTH(DATEADD(MONTH, -5, @NgayChot)), 1);
    DECLARE @DenNgay DATE = @NgayChot;

    -- BƯỚC 2: QUY ĐỔI MỐC THỜI GIAN THEO CHUẨN UTC ĐỂ KÍCH HOẠT PARTITION ELIMINATION
    DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
    DECLARE @KetThucUTC DATETIME2(0) = DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))));

    -- BƯỚC 3: KIỂM TRA NGOẠI LỆ HÓA ĐƠN TRỐNG (Mã lỗi E8-01)
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.HOA_DON WITH (NOLOCK)
        WHERE NgayLap >= @BatDauUTC AND NgayLap <= @KetThucUTC
    )
    BEGIN
        THROW 58001, N'[E8-01] Không có dữ liệu hóa đơn trong 6 tháng gần nhất để thống kê.', 1;
    END;

    -- KẾT QUẢ 1: BẢNG SO SÁNH DOANH THU 12 CHI NHÁNH TRONG 6 THÁNG GẦN NHẤT (BR8-01)
    ;WITH HoaDonHopLe AS (
        SELECT
            hd.MaHD,
            hd.ThanhTien,
            -- BR-REP06: Doanh thu Online tính về chi nhánh hội viên đăng ký hồ sơ
            CASE
                WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                ELSE hd.MaCN
            END AS MaCN_GhiNhan
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
    ),
    ChiNhanhDoanhThu AS (
        SELECT
            cn.MaCN,
            cn.TenCN,
            cn.DiaChi,
            cn.SucChua,
            COUNT(hd.MaHD) AS SoHoaDon,
            ISNULL(SUM(hd.ThanhTien), 0) AS TongDoanhThu
        FROM dbo.CHI_NHANH cn WITH (NOLOCK)
        LEFT JOIN HoaDonHopLe hd ON cn.MaCN = hd.MaCN_GhiNhan
        GROUP BY
            cn.MaCN,
            cn.TenCN,
            cn.DiaChi,
            cn.SucChua
    ),
    TongToanHeThong AS (
        SELECT
            ISNULL(SUM(TongDoanhThu), 0) AS DoanhThuToanChuoi,
            ISNULL(SUM(SoHoaDon), 0) AS TongHoaDonToanChuoi
        FROM ChiNhanhDoanhThu
    )
    SELECT
        c.MaCN,
        c.TenCN,
        c.DiaChi,
        c.SucChua,
        c.SoHoaDon,
        c.TongDoanhThu,
        CAST(
            ROUND(
                CASE
                    WHEN t.DoanhThuToanChuoi > 0 THEN c.TongDoanhThu * 100.0 / t.DoanhThuToanChuoi
                    ELSE 0
                END,
                2
            ) AS DECIMAL(5,2)
        ) AS TyTrongDoanhThuPhanTram,
        DENSE_RANK() OVER (ORDER BY c.TongDoanhThu DESC) AS XepHangDoanhThu,
        @TuNgay AS TuNgay,
        @DenNgay AS DenNgay
    FROM ChiNhanhDoanhThu c
    CROSS JOIN TongToanHeThong t
    ORDER BY
        c.TongDoanhThu DESC,
        c.MaCN ASC;

    -- KẾT QUẢ 2: XẾP HẠNG GÓI DỊCH VỤ BÁN CHẠY THEO SỐ LƯỢNG VÀ DOANH THU 6 THÁNG (BR8-02)
    -- Xếp hạng theo số lượng bán (TongSoLuongBan) và theo doanh thu (TongDoanhThuGoi).
    ;WITH ChiTietGoiHopLe AS (
        SELECT
            ct.MaGoi,
            ct.SoLuong,
            ct.DonGia,
            CAST(ct.SoLuong * ct.DonGia AS DECIMAL(18,0)) AS ThanhTienDong
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        JOIN dbo.CHI_TIET_HOA_DON ct WITH (NOLOCK) ON hd.MaHD = ct.MaHD
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
          AND ct.MaGoi IS NOT NULL -- E8-02: Bỏ qua dòng không có mã gói dịch vụ
    ),
    ThongKeGoiDichVu AS (
        SELECT
            g.MaGoi,
            g.TenGoi,
            g.LoaiGoi,
            g.GiaTien AS GiaNiemYet,
            g.ThoiHanThang,
            g.SoBuoiPT,
            ISNULL(SUM(ct.SoLuong), 0) AS TongSoLuongBan,
            ISNULL(SUM(ct.ThanhTienDong), 0) AS TongDoanhThuGoi
        FROM dbo.GOI_DICH_VU g WITH (NOLOCK)
        JOIN ChiTietGoiHopLe ct ON g.MaGoi = ct.MaGoi
        GROUP BY
            g.MaGoi,
            g.TenGoi,
            g.LoaiGoi,
            g.GiaTien,
            g.ThoiHanThang,
            g.SoBuoiPT
    ),
    XepHangGoi AS (
        SELECT
            t.MaGoi,
            t.TenGoi,
            t.LoaiGoi,
            t.GiaNiemYet,
            t.ThoiHanThang,
            t.SoBuoiPT,
            t.TongSoLuongBan,
            t.TongDoanhThuGoi,
            DENSE_RANK() OVER (ORDER BY t.TongSoLuongBan DESC) AS XepHangSoLuongBan,
            DENSE_RANK() OVER (ORDER BY t.TongDoanhThuGoi DESC) AS XepHangDoanhThu,
            ROW_NUMBER() OVER (ORDER BY t.TongSoLuongBan DESC, t.TongDoanhThuGoi DESC) AS HangUuTienSoLuong,
            ROW_NUMBER() OVER (ORDER BY t.TongDoanhThuGoi DESC, t.TongSoLuongBan DESC) AS HangUuTienDoanhThu
        FROM ThongKeGoiDichVu t
    )
    SELECT
        x.MaGoi,
        x.TenGoi,
        x.LoaiGoi,
        x.GiaNiemYet,
        x.ThoiHanThang,
        x.SoBuoiPT,
        x.TongSoLuongBan,
        x.TongDoanhThuGoi,
        x.XepHangSoLuongBan,
        x.XepHangDoanhThu,
        CASE WHEN x.HangUuTienSoLuong = 1 THEN 1 ELSE 0 END AS LaGoiBanChayNhatToanChuoi,
        CASE WHEN x.HangUuTienDoanhThu = 1 THEN 1 ELSE 0 END AS LaGoiDoanhThuCaoNhatToanChuoi,
        @TuNgay AS TuNgay,
        @DenNgay AS DenNgay
    FROM XepHangGoi x
    ORDER BY
        x.TongSoLuongBan DESC,
        x.TongDoanhThuGoi DESC,
        x.MaGoi ASC;
END;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoDoanhThu
    @MaNV       INT,            -- Mã nhân sự yêu cầu xem báo cáo (để kiểm tra phân quyền BR-REP02)
    @MaCN       INT = NULL,     -- Mã chi nhánh cần xem (NULL: Ban Giám đốc xem toàn hệ thống 12 chi nhánh)
    @TuNgay     DATE,           -- Ngày bắt đầu khoảng thời gian báo cáo (theo giờ Việt Nam UTC+7)
    @DenNgay    DATE            -- Ngày kết thúc khoảng thời gian báo cáo (theo giờ Việt Nam UTC+7)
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

    -- BƯỚC 1: KIỂM TRA TÍNH HỢP LỆ CỦA CÁC THAM SỐ ĐẦU VÀO
    IF @MaNV IS NULL OR @TuNgay IS NULL OR @DenNgay IS NULL
        THROW 57000, N'Báo cáo yêu cầu cung cấp đầy đủ: Mã nhân viên (@MaNV), Từ ngày (@TuNgay) và Đến ngày (@DenNgay).', 1;

    IF @TuNgay > @DenNgay
        THROW 57001, N'Khoảng thời gian không hợp lệ: Từ ngày (@TuNgay) không được lớn hơn Đến ngày (@DenNgay).', 1;

    -- BƯỚC 2: XÁC THỰC VÀ PHÂN QUYỀN TRUY CẬP (BR-REP02)
    DECLARE @TenCV NVARCHAR(50);
    DECLARE @MaCN_NhanSu INT;
    DECLARE @HoTenNV NVARCHAR(100);

    SELECT
        @TenCV = cv.TenCV,
        @MaCN_NhanSu = ns.MaCN_HienTai,
        @HoTenNV = ns.HoTen
    FROM dbo.NHAN_SU ns WITH (NOLOCK)
    JOIN dbo.CHUC_VU cv WITH (NOLOCK) ON ns.MaChucVu = cv.MaChucVu
    WHERE ns.MaNV = @MaNV;

    IF @TenCV IS NULL
        THROW 57002, N'Mã nhân sự (@MaNV) không tồn tại trong hệ thống FitLife Hub.', 1;

    -- Chỉ có Giám đốc và Quản lý chi nhánh mới có thẩm quyền truy cập báo cáo doanh thu
    IF @TenCV NOT IN (N'GiamDoc', N'QuanLy')
        THROW 57003, N'Quyền truy cập bị từ chối: Chỉ Ban Giám đốc và Quản lý cơ sở mới có quyền xem báo cáo doanh thu (BR-REP02).', 1;

    -- Kiểm tra phạm vi đối với Quản lý chi nhánh
    IF @TenCV = N'QuanLy'
    BEGIN
        IF @MaCN IS NULL
            THROW 57004, N'Quyền truy cập bị từ chối: Quản lý chi nhánh không có thẩm quyền xem báo cáo tổng hợp toàn chuỗi (BR-REP02).', 1;

        IF @MaCN <> @MaCN_NhanSu
            THROW 57005, N'Quyền truy cập bị từ chối: Quản lý chi nhánh chỉ được xem báo cáo tại cơ sở do mình phụ trách (BR-REP02).', 1;
    END;

    -- Kiểm tra chi nhánh có tồn tại trong hệ thống hay không nếu có truyền @MaCN
    IF @MaCN IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WITH (NOLOCK) WHERE MaCN = @MaCN)
        THROW 57006, N'Chi nhánh được yêu cầu (@MaCN) không tồn tại trong hệ thống FitLife Hub.', 1;

    -- BƯỚC 3: QUY ĐỔI MỐC THỜI GIAN THEO CHUẨN UTC ĐỂ TỐI ƯU HÓA TRUY VẤN (SARGABLE)
    DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
    DECLARE @KetThucUTC DATETIME2(0) = DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay))));

    -- BƯỚC 4: TẬP BẢN GHI HÓA ĐƠN HỢP LỆ VÀ HẠCH TOÁN CHI NHÁNH (BR-REP03, BR-REP06)
    ;WITH HoaDonHopLe AS (
        SELECT
            hd.MaHD,
            hd.NgayLap,
            CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap)) AS NgayLapVN,
            hd.MaHV,
            hd.MaNV,
            hd.MaCN AS MaCN_Lap,
            hd.KenhBan,
            hd.PhuongThucTT,
            hd.TongTien,
            hd.GiamGia,
            hd.ThanhTien,
            -- BR-REP06: Hạch toán chi nhánh ghi nhận
            CASE
                WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                ELSE hd.MaCN
            END AS MaCN_GhiNhan
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
    ),
    HoaDonPhuHop AS (
        SELECT *
        FROM HoaDonHopLe
        WHERE (@MaCN IS NULL OR MaCN_GhiNhan = @MaCN)
    )

    -- KẾT QUẢ 1: TỔNG QUAN DOANH THU KỲ BÁO CÁO (EXECUTIVE SUMMARY KPI)
    SELECT
        CASE
            WHEN @MaCN IS NULL THEN N'Toàn hệ thống (12 chi nhánh)'
            ELSE (SELECT TenCN FROM dbo.CHI_NHANH WITH (NOLOCK) WHERE MaCN = @MaCN)
        END AS PhamViBaoCao,
        @TuNgay AS TuNgay,
        @DenNgay AS DenNgay,
        @HoTenNV AS NguoiLapBaoCao,
        @TenCV AS ChucVuNguoiLap,
        ISNULL(COUNT(h.MaHD), 0) AS SoLuongHoaDon,
        ISNULL(SUM(h.TongTien), 0) AS TongTienHang,
        ISNULL(SUM(h.GiamGia), 0) AS TongGiamGia,
        ISNULL(SUM(h.ThanhTien), 0) AS DoanhThuThuan,
        ISNULL(SUM(CASE WHEN h.KenhBan = N'TaiQuay' THEN h.ThanhTien ELSE 0 END), 0) AS DoanhThuTaiQuay,
        ISNULL(SUM(CASE WHEN h.KenhBan = N'Online'  THEN h.ThanhTien ELSE 0 END), 0) AS DoanhThuOnline
    FROM (SELECT 1 AS Dummy) d
    LEFT JOIN HoaDonPhuHop h ON 1 = 1;

    -- KẾT QUẢ 2: CƠ CẤU DOANH THU THEO KÊNH BÁN VÀ PHƯƠNG THỨC THANH TOÁN
    ;WITH HoaDonHopLe AS (
        SELECT
            hd.MaHD,
            hd.KenhBan,
            hd.PhuongThucTT,
            hd.ThanhTien,
            CASE
                WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                ELSE hd.MaCN
            END AS MaCN_GhiNhan
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
    )
    SELECT
        h.KenhBan,
        h.PhuongThucTT,
        COUNT(h.MaHD) AS SoHoaDon,
        ISNULL(SUM(h.ThanhTien), 0) AS DoanhThuThuan,
        CASE
            WHEN (SELECT SUM(ThanhTien) FROM HoaDonHopLe WHERE (@MaCN IS NULL OR MaCN_GhiNhan = @MaCN)) > 0
            THEN CONVERT(DECIMAL(5,2),
                SUM(h.ThanhTien) * 100.0 / (SELECT SUM(ThanhTien) FROM HoaDonHopLe WHERE (@MaCN IS NULL OR MaCN_GhiNhan = @MaCN)))
            ELSE 0.00
        END AS TyTrongPhanTram
    FROM HoaDonHopLe h
    WHERE (@MaCN IS NULL OR h.MaCN_GhiNhan = @MaCN)
    GROUP BY h.KenhBan, h.PhuongThucTT
    ORDER BY DoanhThuThuan DESC;

    -- KẾT QUẢ 3: DOANH THU THEO NHÓM MẶT HÀNG (GÓI TẬP / DỊCH VỤ VS SẢN PHẨM BÁN LẺ)
    ;WITH HoaDonHopLe AS (
        SELECT
            hd.MaHD,
            hd.TongTien,
            hd.GiamGia,
            hd.ThanhTien,
            CASE
                WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                ELSE hd.MaCN
            END AS MaCN_GhiNhan
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
    )
    SELECT
        CASE
            WHEN ct.MaGoi IS NOT NULL THEN N'Gói tập & Dịch vụ'
            WHEN ct.MaSP IS NOT NULL  THEN N'Sản phẩm bán lẻ (F&B / Phụ kiện)'
            ELSE N'Khác'
        END AS NhomMatHang,
        COUNT(DISTINCT h.MaHD) AS SoHoaDonChuaMatHang,
        SUM(ct.SoLuong) AS TongSoLuongBan,
        SUM(ct.SoLuong * ct.DonGia) AS TienHangGoc,
        -- Phân bổ giảm giá hóa đơn cho từng dòng chi tiết theo tỷ trọng doanh thu (BR-REP03)
        SUM(CONVERT(DECIMAL(18,0),
            ROUND(ct.SoLuong * ct.DonGia * (1.0 - (CASE WHEN h.TongTien > 0 THEN CONVERT(DECIMAL(18,4), h.GiamGia) / h.TongTien ELSE 0 END)), 0)
        )) AS DoanhThuThuanPhanBo
    FROM HoaDonHopLe h
    JOIN dbo.CHI_TIET_HOA_DON ct WITH (NOLOCK) ON h.MaHD = ct.MaHD
    WHERE (@MaCN IS NULL OR h.MaCN_GhiNhan = @MaCN)
    GROUP BY
        CASE
            WHEN ct.MaGoi IS NOT NULL THEN N'Gói tập & Dịch vụ'
            WHEN ct.MaSP IS NOT NULL  THEN N'Sản phẩm bán lẻ (F&B / Phụ kiện)'
            ELSE N'Khác'
        END
    ORDER BY DoanhThuThuanPhanBo DESC;

    -- KẾT QUẢ 4: DOANH THU THEO CHI NHÁNH VÀ THEO NGÀY (CỘNG HOA_DON.ThanhTien THEO CHI NHÁNH/NGÀY)
    ;WITH HoaDonHopLe AS (
        SELECT
            hd.MaHD,
            hd.TongTien,
            hd.GiamGia,
            hd.ThanhTien,
            CONVERT(DATE, DATEADD(HOUR, 7, hd.NgayLap)) AS NgayLapVN,
            CASE
                WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
                ELSE hd.MaCN
            END AS MaCN_GhiNhan
        FROM dbo.HOA_DON hd WITH (NOLOCK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
        WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap <= @KetThucUTC
    )
    SELECT
        h.MaCN_GhiNhan AS MaCN,
        cn.TenCN,
        h.NgayLapVN AS Ngay,
        COUNT(h.MaHD) AS SoHoaDon,
        ISNULL(SUM(h.TongTien), 0) AS TongTienHang,
        ISNULL(SUM(h.GiamGia), 0) AS TongGiamGia,
        ISNULL(SUM(h.ThanhTien), 0) AS DoanhThuThuan
    FROM HoaDonHopLe h
    JOIN dbo.CHI_NHANH cn WITH (NOLOCK) ON h.MaCN_GhiNhan = cn.MaCN
    WHERE (@MaCN IS NULL OR h.MaCN_GhiNhan = @MaCN)
    GROUP BY h.MaCN_GhiNhan, cn.TenCN, h.NgayLapVN
    ORDER BY h.MaCN_GhiNhan ASC, h.NgayLapVN ASC;

END;
GO
/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Tên thủ tục: dbo.sp_ThongKeGoiVaSanPhamBanChay
    File: sql/04-procedure-function/sp-thong-ke-goi-va-san-pham-ban-chay-cn14.sql
    Chức năng: CN14 — Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh

    QUY TẮC NGHIỆP VỤ (BUSINESS RULES):
      - BR-CN14-01 Tiêu chí bán chạy:
          + Mặt hàng bán chạy xếp theo tổng số lượng bán của các dòng chi tiết (SUM(ct.SoLuong)).
          + Khi bằng nhau về số lượng, xếp trước mặt hàng có doanh thu cao hơn (doanh thu thuần sau phân bổ voucher).
      - BR-CN14-02 Kỳ thống kê:
          + Lọc theo HOA_DON.NgayLap trong kỳ [TuNgay, DenNgay] theo giờ Việt Nam (UTC+7).
          + Quy đổi SARGable sang khoảng thời gian UTC nửa mở [BatDauUTC, KetThucUTC).
      - BR-CN14-03 Phạm vi theo chi nhánh & Phân quyền:
          + Quản lý chi nhánh chỉ được xem thống kê trên hóa đơn của chi nhánh mình phụ trách.
            Nếu xem toàn chuỗi (MaCN IS NULL) -> Lỗi 57004. Nếu xem chi nhánh khác -> Lỗi 57005.
          + Giám đốc có quyền xem chi nhánh chỉ định hoặc toàn bộ hệ thống (MaCN IS NULL).
          + Vai trò khác (PT, KTV, Lễ tân...) -> Lỗi 57003.
      - BR-REP06: Hóa đơn Online tính về chi nhánh của hội viên (HOI_VIEN.MaCN), Tại quầy tính về HOA_DON.MaCN.
====================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_ThongKeGoiVaSanPhamBanChay
    @MaNV           INT,                    -- Mã nhân sự yêu cầu tra cứu (bắt buộc)
    @MaCN           INT = NULL,             -- Mã chi nhánh cần thống kê (NULL: toàn chuỗi cho Giám đốc)
    @TuNgay         DATE,                   -- Ngày bắt đầu thống kê (giờ VN UTC+7)
    @DenNgay        DATE,                   -- Ngày kết thúc thống kê (giờ VN UTC+7)
    @TopGoi         INT = 5,                -- Giới hạn Top gói (mặc định Top 5)
    @TopSanPham     INT = 10                -- Giới hạn Top sản phẩm (mặc định Top 10)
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
    IF @MaNV IS NULL OR @TuNgay IS NULL OR @DenNgay IS NULL
    BEGIN
        THROW 57000, N'Vui lòng cung cấp đầy đủ các tham số: @MaNV, @TuNgay, @DenNgay.', 1;
    END;

    IF @TuNgay > @DenNgay
    BEGIN
        THROW 57001, N'Khoảng thời gian không hợp lệ: Từ ngày (@TuNgay) không được lớn hơn Đến ngày (@DenNgay).', 1;
    END;

    IF @TopGoi <= 0 SET @TopGoi = 5;
    IF @TopSanPham <= 0 SET @TopSanPham = 10;

    -- =============================================================================================
    -- BƯỚC 2: XÁC THỰC VÀ PHÂN QUYỀN TRUY CẬP (BR-CN14-03, BR-REP02)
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
        THROW 57003, N'Nhân sự không có quyền truy cập báo cáo quản trị chi nhánh (chỉ Giám đốc hoặc Quản lý chi nhánh).', 1;
    END;

    IF @TenCV = N'QuanLy'
    BEGIN
        IF @MaCN IS NULL
        BEGIN
            THROW 57004, N'Quản lý chi nhánh không có quyền xem báo cáo bán chạy toàn chuỗi (@MaCN không được để trống).', 1;
        END;
        IF @MaCN <> @MaCN_HienTai
        BEGIN
            THROW 57005, N'Quản lý chi nhánh chỉ được xem báo cáo của chi nhánh do mình phụ trách.', 1;
        END;
    END;

    -- Kiểm tra chi nhánh hợp lệ nếu truyền @MaCN
    IF @MaCN IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
    BEGIN
        THROW 57006, N'Chi nhánh chỉ định không tồn tại trong hệ thống.', 1;
    END;

    -- =============================================================================================
    -- BƯỚC 3: QUY ĐỔI MỐC THỜI GIAN THEO CHUẨN SARGABLE UTC (Múi giờ UTC+7)
    -- Khoảng thời gian nửa mở: [BatDauUTC, KetThucUTC)
    -- =============================================================================================
    DECLARE @BatDauUTC DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @TuNgay));
    DECLARE @KetThucUTC DATETIME2(0) = DATEADD(DAY, 1, DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @DenNgay)));

    -- =============================================================================================
    -- BƯỚC 4: TRÍCH XUẤT TẬP DỮ LIỆU DÒNG CHI TIẾT HÓA ĐƠN TRONG KỲ
    -- Áp dụng BR-REP06 (Hóa đơn Online tính về hội viên) và phân bổ voucher theo dòng (Anti Fan-out)
    -- =============================================================================================
    IF OBJECT_ID('tempdb..#DongChiTietBanChay') IS NOT NULL DROP TABLE #DongChiTietBanChay;

    SELECT
        hd.MaHD,
        CASE
            WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
            ELSE hd.MaCN
        END AS MaCN_GhiNhan,
        ct.MaGoi,
        ct.MaSP,
        ct.SoLuong,
        ct.DonGia,
        CAST(ct.SoLuong * ct.DonGia AS DECIMAL(18,0)) AS TienHangGoc,
        -- Phân bổ giảm giá của hóa đơn theo tỷ trọng doanh thu hàng (BR-REP03)
        CAST(
            ROUND(
                (ct.SoLuong * ct.DonGia) * (1.0 - (CAST(hd.GiamGia AS DECIMAL(18,4)) / NULLIF(hd.TongTien, 0))),
                0
            ) AS DECIMAL(18,0)
        ) AS DoanhThuThuan
    INTO #DongChiTietBanChay
    FROM dbo.HOA_DON hd WITH (NOLOCK)
    JOIN dbo.CHI_TIET_HOA_DON ct WITH (NOLOCK) ON hd.MaHD = ct.MaHD
    LEFT JOIN dbo.HOI_VIEN hv WITH (NOLOCK) ON hd.MaHV = hv.MaHV
    WHERE hd.NgayLap >= @BatDauUTC AND hd.NgayLap < @KetThucUTC
      AND (@MaCN IS NULL OR (
          CASE
              WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
              ELSE hd.MaCN
          END = @MaCN
      ));

    -- =============================================================================================
    -- KẾT QUẢ 1: TỔNG QUAN KỲ THỐNG KÊ
    -- =============================================================================================
    SELECT
        @TuNgay AS TuNgay,
        @DenNgay AS DenNgay,
        @MaCN AS MaChiNhanh,
        COALESCE(cn.TenCN, N'Toàn hệ thống (12 chi nhánh)') AS PhamViThongKe,
        COUNT(DISTINCT d.MaHD) AS TongSoHoaDon,
        COALESCE(SUM(d.DoanhThuThuan), 0) AS TongDoanhThuThuan,
        COALESCE(SUM(CASE WHEN d.MaGoi IS NOT NULL THEN d.SoLuong ELSE 0 END), 0) AS TongSoGoiDaBan,
        COALESCE(SUM(CASE WHEN d.MaSP IS NOT NULL THEN d.SoLuong ELSE 0 END), 0) AS TongSoSanPhamDaBan
    FROM #DongChiTietBanChay d
    LEFT JOIN dbo.CHI_NHANH cn ON cn.MaCN = @MaCN
    GROUP BY cn.TenCN;

    -- =============================================================================================
    -- KẾT QUẢ 2: TOP GÓI DỊCH VỤ BÁN CHẠY NHẤT (BR-CN14-01: Ưu tiên Số lượng -> Doanh thu)
    -- =============================================================================================
    ;WITH XepHangGoi AS (
        SELECT
            g.MaGoi,
            g.TenGoi,
            g.LoaiGoi,
            g.GiaTien AS GiaNiemYet,
            SUM(d.SoLuong) AS TongSoLuongBan,
            SUM(d.DoanhThuThuan) AS TongDoanhThuThuan,
            ROW_NUMBER() OVER (
                ORDER BY SUM(d.SoLuong) DESC, SUM(d.DoanhThuThuan) DESC, g.MaGoi ASC
            ) AS XepHang
        FROM #DongChiTietBanChay d
        JOIN dbo.GOI_DICH_VU g WITH (NOLOCK) ON d.MaGoi = g.MaGoi
        GROUP BY g.MaGoi, g.TenGoi, g.LoaiGoi, g.GiaTien
    )
    SELECT
        XepHang,
        MaGoi,
        TenGoi,
        LoaiGoi,
        GiaNiemYet,
        TongSoLuongBan,
        TongDoanhThuThuan,
        CAST(ROUND(TongDoanhThuThuan * 1.0 / NULLIF(TongSoLuongBan, 0), 0) AS DECIMAL(18,0)) AS DoanhThuTrungBinhMoiLuot
    FROM XepHangGoi
    WHERE XepHang <= @TopGoi
    ORDER BY XepHang ASC;

    -- =============================================================================================
    -- KẾT QUẢ 3: TOP SẢN PHẨM BÁN CHẠY NHẤT (BR-CN14-01: Ưu tiên Số lượng -> Doanh thu)
    -- =============================================================================================
    ;WITH XepHangSP AS (
        SELECT
            sp.MaSP,
            sp.TenSP,
            dm.TenDM AS TenDanhMuc,
            sp.GiaBan AS GiaNiemYet,
            SUM(d.SoLuong) AS TongSoLuongBan,
            SUM(d.DoanhThuThuan) AS TongDoanhThuThuan,
            ROW_NUMBER() OVER (
                ORDER BY SUM(d.SoLuong) DESC, SUM(d.DoanhThuThuan) DESC, sp.MaSP ASC
            ) AS XepHang
        FROM #DongChiTietBanChay d
        JOIN dbo.SAN_PHAM sp WITH (NOLOCK) ON d.MaSP = sp.MaSP
        JOIN dbo.DANH_MUC_SP dm WITH (NOLOCK) ON sp.MaDM = dm.MaDM
        GROUP BY sp.MaSP, sp.TenSP, dm.TenDM, sp.GiaBan
    )
    SELECT
        XepHang,
        MaSP,
        TenSP,
        TenDanhMuc,
        GiaNiemYet,
        TongSoLuongBan,
        TongDoanhThuThuan,
        CAST(ROUND(TongDoanhThuThuan * 1.0 / NULLIF(TongSoLuongBan, 0), 0) AS DECIMAL(18,0)) AS DoanhThuTrungBinhMoiSP
    FROM XepHangSP
    WHERE XepHang <= @TopSanPham
    ORDER BY XepHang ASC;

    IF OBJECT_ID('tempdb..#DongChiTietBanChay') IS NOT NULL DROP TABLE #DongChiTietBanChay;
END;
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
