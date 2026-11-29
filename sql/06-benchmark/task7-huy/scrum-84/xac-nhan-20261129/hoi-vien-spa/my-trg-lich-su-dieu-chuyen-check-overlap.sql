USE FitLifeHubDB;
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

