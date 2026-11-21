USE FitLifeHubDB;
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
