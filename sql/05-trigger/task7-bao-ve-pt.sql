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
        THROW 57600,N'Không được đổi hoặc xóa liên kết/trạng thái lịch PT đã hoàn thành.',1;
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
        THROW 57608,N'Ca đã có lịch PT/Spa: tạo mã ca mới thay vì đổi giờ lịch sử.',1;
    -- HOLDLOCK/UPDLOCK trên danh mục cũng bảo vệ kiểm tra trước chèn ca đồng thời.
    -- Khi hai câu lệnh giành khóa ngược nhau, SQL Server có thể chọn deadlock
    -- victim; điểm gọi phải retry toàn giao dịch, không bỏ qua kiểm tra này.
    IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.CA_DAY c WITH(UPDLOCK,HOLDLOCK)
        ON c.MaCa<>i.MaCa AND c.GioBatDau<i.GioKetThuc AND i.GioBatDau<c.GioKetThuc)
        THROW 57609,N'Các ca dạy không được chồng giờ; hai ca liền nhau được phép.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Task7_ChiTietBuoiTap
ON dbo.CHI_TIET_BUOI_TAP AFTER INSERT,UPDATE,DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM deleted d LEFT JOIN inserted i ON i.MaBuoiTap=d.MaBuoiTap
        WHERE i.MaBuoiTap IS NULL OR i.MaLichHen<>d.MaLichHen OR i.ThoiDiemHoanThanh<>d.ThoiDiemHoanThanh)
        THROW 57601,N'Không được xóa hoặc đổi liên kết/thời điểm của buổi tập; chỉ sửa nội dung và tiến độ.',1;
    IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN dbo.LICH_HEN_PT l WITH(HOLDLOCK) ON l.MaLichHen=i.MaLichHen
        WHERE l.MaLichHen IS NULL OR l.TrangThai<>N'HoanThanh')
        THROW 57602,N'Chi tiết buổi tập phải gắn lịch PT đã hoàn thành.',1;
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
        THROW 57603,N'InBody phải đúng hội viên, PT và buổi đã hoàn thành.',1;
    IF EXISTS(SELECT 1 FROM deleted d JOIN inserted i ON i.MaInBody=d.MaInBody
        WHERE i.MaHV<>d.MaHV OR i.MaHLV<>d.MaHLV OR i.MaBuoiTap<>d.MaBuoiTap)
        THROW 57604,N'Không được chuyển bản đo InBody sang hội viên, PT hoặc buổi khác.',1;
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
        THROW 57605,N'Đánh giá phải gắn buổi PT đã hoàn thành.',1;
    IF EXISTS(SELECT 1 FROM deleted d JOIN inserted i ON i.MaDanhGia=d.MaDanhGia WHERE i.MaBuoiTap<>d.MaBuoiTap)
        THROW 57606,N'Không được chuyển đánh giá sang buổi tập khác.',1;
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
        THROW 57607,N'PT còn lịch DaDat sắp tới; xử lý lịch trước khi cho nghỉ việc.',1;
END;
GO
