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
