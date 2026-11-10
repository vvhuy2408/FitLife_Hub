/* Task 5 — Vỹ: tạo bộ lịch PT tối thiểu sau khi có đăng ký của Huy.
   Chạy task5-pt-danh-muc.sql trước, nhận mã ca/PT từ Results của file đó.
   Nhận MaHV/MaDK thật từ Huy; không mặc định các mã bằng 1 hoặc 2.
   Bộ đầu: CA17 trống; CA18 có 1 DaDat của HV_B/DK_B với PT_A.
   Không tạo buổi hoàn thành/InBody/đánh giá/hoa hồng, không đổi số buổi.
   Chạy lại chỉ tái dùng đúng lịch DaDat phù hợp; không tự reset lịch đã dùng.
*/
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;

DECLARE @MaCN INT = NULL;
DECLARE @MaHLV_A INT = NULL;
DECLARE @MaHLV_B INT = NULL;
DECLARE @MaHV_A INT = NULL;
DECLARE @MaHV_B INT = NULL;
DECLARE @MaDK_A INT = NULL;
DECLARE @MaDK_B INT = NULL;
DECLARE @NgayTap DATE = NULL;
DECLARE @MaCa17 INT = NULL;
DECLARE @MaCa18 INT = NULL;

IF @MaCN IS NULL OR @MaHLV_A IS NULL OR @MaHLV_B IS NULL
    OR @MaHV_A IS NULL OR @MaHV_B IS NULL OR @MaDK_A IS NULL OR @MaDK_B IS NULL
    OR @NgayTap IS NULL OR @MaCa17 IS NULL OR @MaCa18 IS NULL
    THROW 54100, N'Điền đủ mã Mỹ/Huy và mã ca từ bước danh mục trước khi nạp lịch.', 1;
IF @MaHLV_A = @MaHLV_B OR @MaHV_A = @MaHV_B OR @MaDK_A = @MaDK_B OR @MaCa17 = @MaCa18
    THROW 54101, N'Bộ thử cần hai PT, hai hội viên, hai đăng ký và hai ca khác nhau.', 1;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb') OR @@TRANCOUNT <> 0
    THROW 54102, N'Chọn CSDL thử đã ghép schema; không chạy trong transaction đang mở.', 1;

DECLARE @MaLichSeed INT = NULL, @SoLichKhop BIGINT, @SoDongThem INT = 0;
DECLARE @ConLaiA INT, @ConLaiB INT, @DaDatA BIGINT, @DaDatB BIGINT;
BEGIN TRY
    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WITH (HOLDLOCK) WHERE MaCN = @MaCN)
        THROW 54103, N'Chi nhánh không tồn tại.', 1;
    IF EXISTS
    (
        SELECT 1 FROM (VALUES (@MaHLV_A), (@MaHLV_B)) p(MaHLV)
        LEFT JOIN dbo.HUAN_LUYEN_VIEN h WITH (UPDLOCK, HOLDLOCK) ON h.MaHLV = p.MaHLV
        LEFT JOIN dbo.NHAN_SU n WITH (HOLDLOCK) ON n.MaNV = p.MaHLV
        LEFT JOIN dbo.CHUC_VU cv WITH (HOLDLOCK) ON cv.MaChucVu = n.MaChucVu
        WHERE h.MaHLV IS NULL OR n.MaNV IS NULL OR h.TrangThai <> N'DangLamViec'
            OR n.NgayVaoLam > @NgayTap OR cv.MaChucVu IS NULL OR cv.TenCV <> N'PT'
    )
        THROW 54104, N'Hai PT phải có nhân sự chức vụ PT, hồ sơ HLV DangLamViec và đã vào làm.', 1;
    IF EXISTS
    (
        SELECT 1 FROM (VALUES (@MaHLV_A), (@MaHLV_B)) p(MaHLV)
        CROSS APPLY
        (
            SELECT COUNT_BIG(*) AS Tong,
                   COUNT_BIG(CASE WHEN dc.MaCN = @MaCN THEN 1 END) AS DungCN
            FROM dbo.LICH_SU_DIEU_CHUYEN dc WITH (HOLDLOCK)
            WHERE dc.MaNV = p.MaHLV AND dc.NgayBatDau <= @NgayTap
              AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap)
        ) c
        WHERE c.Tong <> 1 OR c.DungCN <> 1
    )
        THROW 54105, N'Công tác tại ngày tập phải duy nhất và đúng chi nhánh cho cả hai PT.', 1;

    -- Lấy ca theo mã được bàn giao; không chọn TOP hoặc suy mã từ tên.
    IF NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
        WHERE MaCa = @MaCa17 AND GioBatDau = CONVERT(TIME(0), '17:00')
            AND GioKetThuc = CONVERT(TIME(0), '18:00'))
        OR NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
        WHERE MaCa = @MaCa18 AND GioBatDau = CONVERT(TIME(0), '18:00')
            AND GioKetThuc = CONVERT(TIME(0), '19:00'))
        THROW 54106, N'Mã ca phải đúng 17–18 và 18–19 giờ từ bước danh mục.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.CA_DAY c WITH (HOLDLOCK)
        JOIN dbo.CA_DAY chon ON chon.MaCa IN (@MaCa17, @MaCa18)
        WHERE c.MaCa <> chon.MaCa AND c.GioBatDau < chon.GioKetThuc
            AND c.GioKetThuc > chon.GioBatDau
    )
        THROW 54107, N'Danh mục ca đang có ca trùng/chồng giờ với ca được chọn.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN
        AND GioMoCua <= CONVERT(TIME(0), '17:00') AND GioDongCua >= CONVERT(TIME(0), '19:00'))
        THROW 54108, N'Chi nhánh phải mở cửa trong cả hai ca 17–19 giờ.', 1;

    IF EXISTS
    (
        SELECT 1 FROM (VALUES (@MaHV_A, @MaDK_A), (@MaHV_B, @MaDK_B)) i(MaHV, MaDK)
        LEFT JOIN dbo.HOI_VIEN hv WITH (HOLDLOCK) ON hv.MaHV = i.MaHV
        LEFT JOIN dbo.DANG_KY_GOI dk WITH (UPDLOCK, HOLDLOCK) ON dk.MaDK = i.MaDK
        LEFT JOIN dbo.GOI_DICH_VU g WITH (HOLDLOCK) ON g.MaGoi = dk.MaGoi
        LEFT JOIN dbo.HOA_DON hd WITH (HOLDLOCK) ON hd.MaHD = dk.MaHD
        WHERE hv.MaHV IS NULL OR dk.MaDK IS NULL OR g.MaGoi IS NULL OR hd.MaHD IS NULL
           OR dk.MaHV <> i.MaHV OR dk.MaCN IS NULL OR dk.MaCN <> @MaCN
           OR g.LoaiGoi <> N'GoiPT' OR dk.TrangThai <> N'DangHoatDong'
           OR dk.NgayBatDau > @NgayTap OR dk.NgayHetHan IS NOT NULL
           OR dk.SoBuoiTong IS NULL OR dk.SoBuoiTong <= 0 OR dk.SoBuoiConLai IS NULL
           OR dk.SoBuoiConLai < 0 OR dk.SoBuoiConLai > dk.SoBuoiTong
           OR g.SoBuoiPT IS NULL OR dk.SoBuoiTong <> g.SoBuoiPT
           OR hd.MaHV IS NULL OR hd.MaHV <> i.MaHV OR hd.MaCN <> @MaCN
    )
        THROW 54109, N'Đăng ký/hóa đơn PT phải đúng chủ, chi nhánh, loại, ngày, trạng thái và quyền lợi.', 1;
    -- KB6 lấy đúng giá bán qua (MaHD, MaGoi). EXISTS không chặn nguồn bị trùng.
    -- Kiểm cả hai đăng ký và giữ khóa nguồn đến khi kết thúc transaction nạp lịch.
    IF EXISTS
    (
        SELECT 1 FROM dbo.DANG_KY_GOI dk
        CROSS APPLY
        (
            SELECT COUNT_BIG(*) AS SoDongGia
            FROM dbo.CHI_TIET_HOA_DON ct WITH (UPDLOCK, HOLDLOCK)
            WHERE ct.MaHD = dk.MaHD AND ct.MaGoi = dk.MaGoi
        ) gia
        WHERE dk.MaDK IN (@MaDK_A, @MaDK_B) AND gia.SoDongGia <> 1
    )
        THROW 54118, N'Mỗi đăng ký PT cần đúng một dòng CHI_TIET_HOA_DON theo (MaHD, MaGoi); nguồn đang thiếu hoặc trùng, cần đối soát với Huy/Quyên.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.DANG_KY_GOI dk
        CROSS APPLY (SELECT COUNT_BIG(*) AS SoDaXong FROM dbo.LICH_HEN_PT lh WITH (HOLDLOCK)
            WHERE lh.MaDK = dk.MaDK AND lh.TrangThai = N'HoanThanh') c
        WHERE dk.MaDK IN (@MaDK_A, @MaDK_B)
          AND CONVERT(BIGINT, dk.SoBuoiConLai) <> CONVERT(BIGINT, dk.SoBuoiTong) - c.SoDaXong
    )
        THROW 54110, N'Số buổi nguồn chưa khớp lịch hoàn thành; phối hợp Huy đối soát, không tự sửa bộ đếm.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.LICH_HEN_PT lh WITH (HOLDLOCK)
        WHERE lh.MaDK IN (@MaDK_A, @MaDK_B)
          AND ((lh.TrangThai = N'HoanThanh' AND NOT EXISTS
                (SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP bt WHERE bt.MaLichHen = lh.MaLichHen))
            OR (lh.TrangThai <> N'HoanThanh' AND EXISTS
                (SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP bt WHERE bt.MaLichHen = lh.MaLichHen)))
    )
        THROW 54111, N'Lịch/chi tiết nguồn không khớp trạng thái; không nạp bộ lỗi cô lập vào dữ liệu chung.', 1;

    SELECT @ConLaiA = SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK_A;
    SELECT @ConLaiB = SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK_B;
    SELECT @DaDatA = COUNT_BIG(*) FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDK_A AND TrangThai = N'DaDat';
    SELECT @DaDatB = COUNT_BIG(*) FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDK = @MaDK_B AND TrangThai = N'DaDat';

    -- Khóa tự nhiên đủ các mã của bộ thử; lịch đã hủy/xong không được reset về DaDat.
    SELECT @SoLichKhop = COUNT_BIG(*), @MaLichSeed = MIN(MaLichHen)
    FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
    WHERE MaHV = @MaHV_B AND MaHLV = @MaHLV_A AND MaDK = @MaDK_B
        AND MaCN = @MaCN AND NgayTap = @NgayTap AND MaCa = @MaCa18;
    IF @SoLichKhop > 1
        THROW 54112, N'Có nhiều lịch cùng bộ mã thử; chọn bộ dữ liệu/ngày khác đã thống nhất.', 1;
    IF @SoLichKhop = 1 AND NOT EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT
        WHERE MaLichHen = @MaLichSeed AND TrangThai = N'DaDat' AND ThoiDiemHuy IS NULL)
        THROW 54113, N'Lịch bộ thử đã hủy/hoàn thành; không tự xóa hoặc đổi trạng thái để chạy lại.', 1;
    IF EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE NgayTap = @NgayTap AND MaCa = @MaCa17 AND TrangThai <> N'DaHuy'
          AND (MaHLV IN (@MaHLV_A, @MaHLV_B) OR MaHV IN (@MaHV_A, @MaHV_B)))
        THROW 54114, N'Ca 17 phải trống cho hai PT/hội viên của bộ thử; không ghi đè lịch hiện có.', 1;
    IF EXISTS (SELECT 1 FROM dbo.LICH_HEN_PT WITH (UPDLOCK, HOLDLOCK)
        WHERE NgayTap = @NgayTap AND MaCa = @MaCa18 AND TrangThai <> N'DaHuy'
          AND (MaHLV IN (@MaHLV_A, @MaHLV_B) OR MaHV IN (@MaHV_A, @MaHV_B))
          AND (@MaLichSeed IS NULL OR MaLichHen <> @MaLichSeed))
        THROW 54115, N'Ca 18 đã có lịch khác của PT/hội viên bộ thử; không tự thay lịch của nhóm.', 1;
    IF CONVERT(BIGINT, @ConLaiA) - @DaDatA < 1
        OR CONVERT(BIGINT, @ConLaiB) - @DaDatB - CASE WHEN @MaLichSeed IS NULL THEN 1 ELSE 0 END < 1
        THROW 54116, N'Cần A còn buổi để đặt và B còn buổi khả dụng SAU lịch seed để thử trùng hội viên riêng.', 1;

    IF @MaLichSeed IS NULL
    BEGIN
        INSERT dbo.LICH_HEN_PT (MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai)
        VALUES (@MaHV_B, @MaHLV_A, @MaDK_B, @MaCa18, @MaCN, @NgayTap, N'DaDat');
        SET @MaLichSeed = CONVERT(INT, SCOPE_IDENTITY());
        SET @SoDongThem = 1;
    END;
    IF EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI
        WHERE (MaDK = @MaDK_A AND SoBuoiConLai <> @ConLaiA)
           OR (MaDK = @MaDK_B AND SoBuoiConLai <> @ConLaiB))
        THROW 54117, N'Phát hiện bộ đếm bị đổi khi nạp lịch; rollback để kiểm tra cơ chế cập nhật.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

-- Bàn giao mã thật; các kết quả sau COMMIT chỉ là trạng thái đọc hiện tại.
SELECT DB_NAME() AS CSDL, @NgayTap AS NgayTap, @MaCN AS MaCN,
       @MaHLV_A AS MaHLV_A, @MaHLV_B AS MaHLV_B,
       @MaHV_A AS MaHV_A, @MaDK_A AS MaDK_A, @MaHV_B AS MaHV_B, @MaDK_B AS MaDK_B,
       @MaCa17 AS MaCa17, @MaCa18 AS MaCa18, @MaLichSeed AS MaLichHenBan,
       @SoDongThem AS SoLichThemMoi, 1 - @SoDongThem AS SoLichTaiDung;
SELECT dk.MaDK, dk.MaHV, dk.SoBuoiTong, dk.SoBuoiConLai,
       CASE WHEN dk.MaDK = @MaDK_A THEN @ConLaiA ELSE @ConLaiB END AS SoBuoiTruocNap,
       dat.SoDaDat, CONVERT(BIGINT, dk.SoBuoiConLai) - dat.SoDaDat AS SoBuoiKhaDung
FROM dbo.DANG_KY_GOI dk
CROSS APPLY (SELECT COUNT_BIG(*) AS SoDaDat FROM dbo.LICH_HEN_PT lh
    WHERE lh.MaDK = dk.MaDK AND lh.TrangThai = N'DaDat') dat
WHERE dk.MaDK IN (@MaDK_A, @MaDK_B) ORDER BY dk.MaDK;
SELECT N'DAT_THANH_CONG' AS TinhHuong, @MaHV_A AS MaHV, @MaDK_A AS MaDK,
       @MaHLV_A AS MaHLV, @MaCN AS MaCN, @NgayTap AS NgayTap, @MaCa17 AS MaCa
UNION ALL
SELECT N'TRUNG_PT', @MaHV_A, @MaDK_A, @MaHLV_A, @MaCN, @NgayTap, @MaCa18
UNION ALL
SELECT N'TRUNG_HOI_VIEN', @MaHV_B, @MaDK_B, @MaHLV_B, @MaCN, @NgayTap, @MaCa18;
