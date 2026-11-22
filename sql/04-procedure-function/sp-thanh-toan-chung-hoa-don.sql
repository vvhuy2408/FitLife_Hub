-- Thủ tục ghi vào bảng có filtered index/cột tính toán cần QUOTED_IDENTIFIER ON lúc tạo (lỗi 1934).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Task 6 / Quyên. Phần dùng chung của thanh toán: kiểu bảng đầu vào, kiểm tra người lập,
-- kiểm tra voucher và ghi Loyalty. Cài sau Final.sql, trước hai file thanh toán bán lẻ/gói.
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
