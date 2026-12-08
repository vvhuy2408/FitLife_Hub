:ON ERROR EXIT
-- FitLife Hub: Trigger ràng buộc nghiệp vụ. SQL Server 2022, UTF-8.
USE [$(TenCsdl)];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO
IF DB_ID() <= 4 OR NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'FitLifeGoiBanGiao' AND value=N'20261208')
 THROW 61001,N'Chọn đúng CSDL đã cài bằng file 01 của bộ bàn giao.',1;
GO
CREATE OR ALTER TRIGGER dbo.trg_GiuQuyenLoiGoiDaDangKy
ON dbo.GOI_DICH_VU
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted d ON d.MaGoi = i.MaGoi
        WHERE (i.LoaiGoi IS DISTINCT FROM d.LoaiGoi
            OR i.ThoiHanThang IS DISTINCT FROM d.ThoiHanThang
            OR i.SoBuoiPT IS DISTINCT FROM d.SoBuoiPT)
          AND EXISTS (
              SELECT 1 FROM dbo.DANG_KY_GOI dk WITH (READCOMMITTEDLOCK)
              WHERE dk.MaGoi = i.MaGoi
          )
    )
        THROW 52620, N'Mã gói đã phát sinh đăng ký. Tạo mã mới để đổi loại hoặc định mức.', 1;
END;
GO
GO
/* BR-SPA07. Cho thu hồi phân công sau khi đã xử lý lịch tương lai bị ảnh hưởng. */
CREATE OR ALTER TRIGGER dbo.trg_GiuPhanCongLichSpa
ON dbo.KTV_CHUYEN_MON
AFTER DELETE, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @HienTaiVN DATETIME2(7) = DATEADD(HOUR, 7, SYSUTCDATETIME());

    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN dbo.LICH_HEN_SPA l WITH (UPDLOCK, HOLDLOCK)
          ON l.MaKTV = d.MaKTV AND l.MaChuyenMon = d.MaChuyenMon AND l.TrangThai = N'DaDat'
        JOIN dbo.CA_DAY c WITH (HOLDLOCK) ON c.MaCa = l.MaCa
        WHERE l.NgayHen >= CONVERT(DATE, @HienTaiVN)
          AND DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00'), c.GioBatDau),
                       CONVERT(DATETIME2(7), l.NgayHen)) >= @HienTaiVN
          AND NOT EXISTS (
              SELECT 1 FROM inserted i
              WHERE i.MaKTV = d.MaKTV AND i.MaChuyenMon = d.MaChuyenMon
          )
    )
        THROW 56213, N'Phải xử lý lịch Spa sắp tới trước khi thu hồi phân công.', 1;
END;
GO
-- Khóa X trên dòng KTV của câu UPDATE phối hợp với UPDLOCK của sp_DatLichHenSpa.
CREATE OR ALTER TRIGGER dbo.trg_GiuTrangThaiKtvLichSpa
ON dbo.KY_THUAT_VIEN AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i JOIN deleted d ON d.MaKTV=i.MaKTV
        JOIN dbo.LICH_HEN_SPA l WITH(UPDLOCK,HOLDLOCK) ON l.MaKTV=i.MaKTV AND l.TrangThai=N'DaDat'
        JOIN dbo.CA_DAY c WITH(HOLDLOCK) ON c.MaCa=l.MaCa
        WHERE i.TrangThai<>N'DangLamViec'
          AND DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),c.GioBatDau),CONVERT(DATETIME2(7),l.NgayHen))
              >=DATEADD(HOUR,7,SYSUTCDATETIME())
    ) THROW 56214,N'Phải xử lý lịch Spa sắp tới trước khi cho KTV nghỉ việc.',1;
END;
GO
-- Bảo vệ mọi INSERT/UPDATE/DELETE công tác, không thay thủ tục điều chuyển của Mỹ.
-- Với câu lệnh nhiều nhân sự: kiểm đủ cả mã cũ lẫn mã mới.
-- RB-REL-04: giữ kỳ công tác của lịch đã hoàn thành, không phụ thuộc ngày hiện tại.
-- Đường điều chuyển nên khóa dòng KTV trước công tác như đường đặt lịch;
-- nếu sửa trực tiếp theo thứ tự ngược, SQL có thể hủy một giao dịch do deadlock.
CREATE OR ALTER TRIGGER dbo.trg_GiuCongTacKtvLichSpa
ON dbo.LICH_SU_DIEU_CHUYEN AFTER INSERT,UPDATE,DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Affected TABLE(MaNV INT PRIMARY KEY);
    INSERT @Affected SELECT MaNV FROM inserted UNION SELECT MaNV FROM deleted;
    DECLARE @Locked INT;
    SELECT @Locked=k.MaKTV FROM dbo.KY_THUAT_VIEN k WITH(UPDLOCK,HOLDLOCK)
    JOIN @Affected a ON a.MaNV=k.MaKTV ORDER BY k.MaKTV;
    IF EXISTS (
        SELECT 1 FROM dbo.LICH_HEN_SPA l WITH(UPDLOCK,HOLDLOCK)
        JOIN @Affected a ON a.MaNV=l.MaKTV JOIN dbo.CA_DAY c WITH(HOLDLOCK) ON c.MaCa=l.MaCa
        WHERE (l.TrangThai=N'DaHoanThanh' OR (l.TrangThai=N'DaDat'
          AND DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),c.GioBatDau),CONVERT(DATETIME2(7),l.NgayHen))
              >=DATEADD(HOUR,7,SYSUTCDATETIME())))
          AND (1<>(SELECT COUNT_BIG(*) FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH(UPDLOCK,HOLDLOCK)
                    WHERE dc.MaNV=l.MaKTV AND dc.NgayBatDau<=l.NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=l.NgayHen))
               OR NOT EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH(UPDLOCK,HOLDLOCK)
                    WHERE dc.MaNV=l.MaKTV AND dc.MaCN=l.MaCN AND dc.NgayBatDau<=l.NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=l.NgayHen)))
    ) THROW 56215,N'Đổi công tác làm mất kỳ hợp lệ của lịch Spa đã hoàn thành hoặc lịch sắp tới; giữ lịch sử và xử lý lịch tương lai trước.',1;
END;
GO
GO
/*
 Task 7 — Vỹ: bảo vệ các đường ghi PT, SQL Server 2022.
 Không tự trừ buổi hoặc tính hoa hồng trong trigger: SP là nơi cập nhật duy nhất.
 Trigger kiểm tra theo tập inserted/deleted; lỗi sẽ hủy câu lệnh/giao dịch.
 Không sửa công tác, hóa đơn hoặc chính sách của phân hệ khác.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.HUAN_LUYEN_VIEN') AND name=N'CK_TASK7_HLV_TrangThai')
    ALTER TABLE dbo.HUAN_LUYEN_VIEN WITH CHECK ADD CONSTRAINT CK_TASK7_HLV_TrangThai
        CHECK(TrangThai IN(N'DangLamViec',N'DaNghiViec'));
GO
CREATE OR ALTER TRIGGER dbo.trg_Task7_LichPT_LichSu
ON dbo.LICH_HEN_PT AFTER UPDATE,DELETE
AS
BEGIN
    SET NOCOUNT ON;
    -- Cho phép bước DaDat -> HoanThanh trước INSERT chi tiết trong SP.
    -- Một khi đã hoàn thành/có chi tiết, không đổi người/gói/ca/ngày/trạng thái.
    IF EXISTS(
        SELECT 1 FROM deleted d LEFT JOIN inserted i ON i.MaLichHen=d.MaLichHen
        WHERE (d.TrangThai=N'HoanThanh' OR EXISTS(
            SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP b WITH(HOLDLOCK) WHERE b.MaLichHen=d.MaLichHen))
        AND (i.MaLichHen IS NULL OR i.MaHV<>d.MaHV OR i.MaHLV<>d.MaHLV
            OR i.MaDK<>d.MaDK OR i.MaCN<>d.MaCN OR i.MaCa<>d.MaCa
            OR i.NgayTap<>d.NgayTap OR i.TrangThai<>d.TrangThai))
        THROW 58600,N'Không được đổi hoặc xóa liên kết/trạng thái lịch PT đã hoàn thành.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Task7_CaDay
ON dbo.CA_DAY AFTER INSERT,UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM deleted d JOIN inserted i ON i.MaCa=d.MaCa
        WHERE (i.GioBatDau<>d.GioBatDau OR i.GioKetThuc<>d.GioKetThuc)
        AND (EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT l WITH(HOLDLOCK) WHERE l.MaCa=d.MaCa)
             OR EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA s WITH(HOLDLOCK) WHERE s.MaCa=d.MaCa)))
        THROW 58608,N'Ca đã có lịch PT/Spa: tạo mã ca mới thay vì đổi giờ lịch sử.',1;
    -- HOLDLOCK/UPDLOCK trên danh mục cũng bảo vệ kiểm tra trước chèn ca đồng thời.
    -- Khi hai câu lệnh giành khóa ngược nhau, SQL Server có thể chọn deadlock
    -- victim; điểm gọi phải retry toàn giao dịch, không bỏ qua kiểm tra này.
    IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.CA_DAY c WITH(UPDLOCK,HOLDLOCK)
        ON c.MaCa<>i.MaCa AND c.GioBatDau<i.GioKetThuc AND i.GioBatDau<c.GioKetThuc)
        THROW 58609,N'Các ca dạy không được chồng giờ; hai ca liền nhau được phép.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Task7_ChiTietBuoiTap
ON dbo.CHI_TIET_BUOI_TAP AFTER INSERT,UPDATE,DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM deleted d LEFT JOIN inserted i ON i.MaBuoiTap=d.MaBuoiTap
        WHERE i.MaBuoiTap IS NULL OR i.MaLichHen<>d.MaLichHen OR i.ThoiDiemHoanThanh<>d.ThoiDiemHoanThanh)
        THROW 58601,N'Không được xóa hoặc đổi liên kết/thời điểm của buổi tập; chỉ sửa nội dung và tiến độ.',1;
    IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN dbo.LICH_HEN_PT l WITH(HOLDLOCK) ON l.MaLichHen=i.MaLichHen
        WHERE l.MaLichHen IS NULL OR l.TrangThai<>N'HoanThanh')
        THROW 58602,N'Chi tiết buổi tập phải gắn lịch PT đã hoàn thành.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Task7_InBody
ON dbo.CHI_SO_THE_HINH AFTER INSERT,UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM inserted i
        LEFT JOIN dbo.CHI_TIET_BUOI_TAP b WITH(HOLDLOCK) ON b.MaBuoiTap=i.MaBuoiTap
        LEFT JOIN dbo.LICH_HEN_PT l WITH(HOLDLOCK) ON l.MaLichHen=b.MaLichHen
        WHERE l.MaLichHen IS NULL OR l.TrangThai<>N'HoanThanh' OR i.MaHV<>l.MaHV OR i.MaHLV<>l.MaHLV)
        THROW 58603,N'InBody phải đúng hội viên, PT và buổi đã hoàn thành.',1;
    IF EXISTS(SELECT 1 FROM deleted d JOIN inserted i ON i.MaInBody=d.MaInBody
        WHERE i.MaHV<>d.MaHV OR i.MaHLV<>d.MaHLV OR i.MaBuoiTap<>d.MaBuoiTap)
        THROW 58604,N'Không được chuyển bản đo InBody sang hội viên, PT hoặc buổi khác.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Task7_DanhGia
ON dbo.DANH_GIA_PT AFTER INSERT,UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM inserted i
        LEFT JOIN dbo.CHI_TIET_BUOI_TAP b WITH(HOLDLOCK) ON b.MaBuoiTap=i.MaBuoiTap
        LEFT JOIN dbo.LICH_HEN_PT l WITH(HOLDLOCK) ON l.MaLichHen=b.MaLichHen
        WHERE l.MaLichHen IS NULL OR l.TrangThai<>N'HoanThanh')
        THROW 58605,N'Đánh giá phải gắn buổi PT đã hoàn thành.',1;
    IF EXISTS(SELECT 1 FROM deleted d JOIN inserted i ON i.MaDanhGia=d.MaDanhGia WHERE i.MaBuoiTap<>d.MaBuoiTap)
        THROW 58606,N'Không được chuyển đánh giá sang buổi tập khác.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Task7_HLV_NghiViec
ON dbo.HUAN_LUYEN_VIEN AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.MaHLV=i.MaHLV
        JOIN dbo.LICH_HEN_PT l WITH(READCOMMITTEDLOCK) ON l.MaHLV=i.MaHLV AND l.TrangThai=N'DaDat'
        JOIN dbo.CA_DAY c WITH(HOLDLOCK) ON c.MaCa=l.MaCa
        WHERE i.TrangThai=N'DaNghiViec' AND d.TrangThai<>i.TrangThai
        AND DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),c.GioBatDau),CONVERT(DATETIME2(7),l.NgayTap))
            > DATEADD(HOUR,7,SYSUTCDATETIME()))
        THROW 58607,N'PT còn lịch DaDat sắp tới; xử lý lịch trước khi cho nghỉ việc.',1;
END;
GO
GO
/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Đối tượng: TRIGGER trg_LICH_SU_DIEU_CHUYEN_CheckOverlap
    Bảng tác động: dbo.LICH_SU_DIEU_CHUYEN
    Loại kích hoạt: AFTER INSERT, UPDATE
    Mã kịch bản: KB4 (Bài toán 5 - Quản lý lịch sử điều chuyển PT & Tính hoa hồng)

    MỤC TIÊU & RÀNG BUỘC TOÀN VẸN:
      - RC4-01: Đối với cùng một nhân sự (MaNV), các khoảng thời gian công tác [NgayBatDau, COALESCE(NgayKetThuc, '9999-12-31')]
        tuyệt đối không được phép chồng lấn lên nhau.
      - RC4-02: NgayKetThuc >= NgayBatDau (nếu NgayKetThuc khác NULL).
      - Tại mọi thời điểm, mỗi nhân sự chỉ có tối đa 1 bản ghi đang mở (NgayKetThuc IS NULL).
      - Do SQL Server không có Exclusion Constraint, trigger này đóng vai trò chốt chặn toàn vẹn vật lý:
        + Bắt lỗi E4-02 nếu NgayKetThuc < NgayBatDau.
        + Bắt lỗi E4-01 nếu xảy ra chồng lấn khoảng thời gian hoặc có nhiều hơn 1 bản ghi đang mở.
====================================================================================================
*/

CREATE OR ALTER TRIGGER dbo.trg_LICH_SU_DIEU_CHUYEN_CheckOverlap
ON dbo.LICH_SU_DIEU_CHUYEN
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Bỏ qua nếu không có dòng nào bị ảnh hưởng
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    -- =============================================================================================
    -- BƯỚC 1: KIỂM TRA TÍNH HỢP LỆ CỦA MỐC THỜI GIAN (RC4-02, Mã lỗi E4-02)
    -- =============================================================================================
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE NgayKetThuc IS NOT NULL AND NgayKetThuc < NgayBatDau
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 54002, N'[E4-02] Ngày kết thúc điều chuyển không được nhỏ hơn ngày bắt đầu.', 1;
        RETURN;
    END;

    -- =============================================================================================
    -- BƯỚC 2: KIỂM TRA CHỈ CÓ TỐI ĐA 1 BẢN GHI ĐANG MỞ CHO MỖI NHÂN SỰ (RC4-01, Mã lỗi E4-01)
    -- =============================================================================================
    IF EXISTS (
        SELECT dc.MaNV
        FROM dbo.LICH_SU_DIEU_CHUYEN dc
        WHERE dc.MaNV IN (SELECT DISTINCT MaNV FROM inserted)
          AND dc.NgayKetThuc IS NULL
        GROUP BY dc.MaNV
        HAVING COUNT(*) > 1
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 54001, N'[E4-01] Khoảng thời gian công tác bị chồng lấn với quyết định điều chuyển khác (mỗi nhân sự chỉ được có tối đa một bản ghi điều chuyển đang mở).', 1;
        RETURN;
    END;

    -- =============================================================================================
    -- BƯỚC 3: KIỂM TRA CHỐNG CHỒNG LẤN KHOẢNG THỜI GIAN CÔNG TÁC (RC4-01, Mã lỗi E4-01)
    -- Hai khoảng thời gian [StartA, EndA] và [StartB, EndB] của cùng một MaNV bị chồng lấn khi:
    --   StartA <= EndB AND StartB <= EndA
    -- Ở đây coi NgayKetThuc IS NULL là mốc vô hạn '9999-12-31'.
    -- =============================================================================================
    IF EXISTS (
        SELECT 1
        FROM dbo.LICH_SU_DIEU_CHUYEN a
        JOIN dbo.LICH_SU_DIEU_CHUYEN b
          ON a.MaNV = b.MaNV
         AND a.MaDieuChuyen < b.MaDieuChuyen
        WHERE a.MaNV IN (SELECT DISTINCT MaNV FROM inserted)
          AND a.NgayBatDau <= COALESCE(b.NgayKetThuc, '9999-12-31')
          AND b.NgayBatDau <= COALESCE(a.NgayKetThuc, '9999-12-31')
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 54001, N'[E4-01] Khoảng thời gian công tác bị chồng lấn với quyết định điều chuyển khác.', 1;
        RETURN;
    END;
END;
GO
GO
/*
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - 24127453)
    Đối tượng: TRIGGER trg_CHINH_SACH_HOA_HONG_CheckOverlap
    Bảng tác động: dbo.CHINH_SACH_HOA_HONG
    Loại kích hoạt: AFTER INSERT, UPDATE
    Mã kịch bản: KB4 (Bài toán 5 - Quản lý khung chính sách hoa hồng)

    MỤC TIÊU & RÀNG BUỘC TOÀN VẸN:
      - BR4-04: Mỗi chi nhánh (MaCN) áp dụng khung chính sách hoa hồng riêng theo từng loại gói (LoaiGoi).
      - Ràng buộc toàn vẹn thời gian: Chặn chồng lấn khoảng hiệu lực [NgayHieuLuc, COALESCE(NgayHetHieuLuc, '9999-12-31')]
        của các chính sách đang có hiệu lực (TrangThai = N'HieuLuc') thuộc cùng một chi nhánh và cùng loại gói tập.
      - Kiểm tra NgayHetHieuLuc >= NgayHieuLuc (nếu NgayHetHieuLuc khác NULL).
      - Nếu vi phạm thì ROLLBACK giao dịch và báo lỗi:
        + Bắt lỗi E4-02 nếu NgayHetHieuLuc < NgayHieuLuc.
        + Bắt lỗi E4-01 nếu xảy ra xung đột/chồng lấn khoảng thời gian hiệu lực.
====================================================================================================
*/

CREATE OR ALTER TRIGGER dbo.trg_CHINH_SACH_HOA_HONG_CheckOverlap
ON dbo.CHINH_SACH_HOA_HONG
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Bỏ qua nếu không có dòng nào bị ảnh hưởng
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    -- =============================================================================================
    -- BƯỚC 1: KIỂM TRA TÍNH HỢP LỆ CỦA MỐC HIỆU LỰC (Mã lỗi E4-02)
    -- =============================================================================================
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE NgayHetHieuLuc IS NOT NULL AND NgayHetHieuLuc < NgayHieuLuc
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 54002, N'[E4-02] Ngày hết hiệu lực chính sách hoa hồng không được nhỏ hơn ngày hiệu lực.', 1;
        RETURN;
    END;

    -- =============================================================================================
    -- BƯỚC 2: KIỂM TRA CHỐNG CHỒNG LẤN KHOẢNG HIỆU LỰC CHÍNH SÁCH CÙNG MaCN VÀ LoaiGoi (Mã lỗi E4-01)
    -- Chỉ xét các chính sách đang ở trạng thái 'HieuLuc'
    -- Hai khoảng thời gian [StartA, EndA] và [StartB, EndB] bị chồng lấn khi:
    --   StartA <= EndB AND StartB <= EndA
    -- =============================================================================================
    IF EXISTS (
        SELECT 1
        FROM dbo.CHINH_SACH_HOA_HONG a
        JOIN dbo.CHINH_SACH_HOA_HONG b
          ON a.MaCN = b.MaCN
         AND a.LoaiGoi = b.LoaiGoi
         AND a.MaChinhSach < b.MaChinhSach
        JOIN (SELECT DISTINCT MaCN, LoaiGoi FROM inserted WHERE TrangThai = N'HieuLuc') i
          ON a.MaCN = i.MaCN AND a.LoaiGoi = i.LoaiGoi
        WHERE a.TrangThai = N'HieuLuc'
          AND b.TrangThai = N'HieuLuc'
          AND a.NgayHieuLuc <= COALESCE(b.NgayHetHieuLuc, '9999-12-31')
          AND b.NgayHieuLuc <= COALESCE(a.NgayHetHieuLuc, '9999-12-31')
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 54001, N'[E4-01] Khoảng thời gian hiệu lực của chính sách hoa hồng bị chồng lấn với chính sách khác cùng chi nhánh và loại gói.', 1;
        RETURN;
    END;
END;
GO
GO
