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
