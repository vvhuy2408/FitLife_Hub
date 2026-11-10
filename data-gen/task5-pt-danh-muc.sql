/* Task 5 — Vỹ: dữ liệu nhỏ phần danh mục PT (SQL Server 2022).
   Nhận nhân sự/chi nhánh/công tác đã có từ Mỹ; điền 4 tham số thật bên dưới.
   Chạy trên CSDL thử theo Final.sql, ngoài transaction cũ. Không tạo nhân sự,
   chi nhánh, đăng ký gói; không sửa/xóa bản ghi đã có. Chứng chỉ là mô phỏng.
   Chạy lại: dùng lại đúng bản ghi hợp lệ; dữ liệu mơ hồ/sai thì dừng để kiểm tra.
   Các bước đọc để tạo dùng UPDLOCK/HOLDLOCK trong cùng transaction.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @MaNVPT_A INT = NULL;
DECLARE @MaNVPT_B INT = NULL;
DECLARE @MaCN INT = NULL;
DECLARE @NgayTap DATE = NULL; -- Ngày nghiệp vụ đã thống nhất với bộ dữ liệu nhóm.

IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb') OR @@TRANCOUNT <> 0
    THROW 53200, N'Chọn CSDL thử và kết thúc transaction cũ trước khi nạp danh mục PT.', 1;
IF @MaNVPT_A IS NULL OR @MaNVPT_B IS NULL OR @MaCN IS NULL OR @NgayTap IS NULL
    THROW 53201, N'Điền hai mã nhân sự PT, chi nhánh và ngày tập thật từ bộ dữ liệu nhóm.', 1;
IF @MaNVPT_A = @MaNVPT_B
    THROW 53202, N'Hai nhân sự PT_A và PT_B phải khác nhau.', 1;

DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
DECLARE @NgayCap DATE = CONVERT(DATE, '20260101', 112);
IF @NgayCap > @NgayVN
    THROW 53203, N'Ngày cấp chứng chỉ mô phỏng không được sau ngày nhập theo UTC+7.', 1;
DECLARE @PT TABLE (Nhan NCHAR(1) NOT NULL, MaNV INT PRIMARY KEY, ChungChi NVARCHAR(150) NOT NULL);
INSERT INTO @PT (Nhan, MaNV, ChungChi)
VALUES (N'A', @MaNVPT_A, N'TASK5-PT-A (mô phỏng)'),
       (N'B', @MaNVPT_B, N'TASK5-PT-B (mô phỏng)');
DECLARE @HLVMoi TABLE (MaHLV INT PRIMARY KEY);
DECLARE @LienKetMoi TABLE (MaHLV INT PRIMARY KEY);
DECLARE @MaChuyenMon INT, @MaCa17 INT, @MaCa18 INT, @SoCM BIGINT,
        @CMMoi BIT = 0, @Ca17Moi BIT = 0, @Ca18Moi BIT = 0,
        @GioMoCua TIME(0), @GioDongCua TIME(0);

BEGIN TRY
    BEGIN TRANSACTION;
    IF (SELECT COUNT_BIG(*) FROM dbo.NHAN_SU WITH (UPDLOCK, HOLDLOCK)
        WHERE MaNV IN (@MaNVPT_A, @MaNVPT_B)) <> 2
        THROW 53204, N'Chưa có đủ hai nhân sự được chọn; nhận mã từ phần Mỹ trước.', 1;
    -- Mã nhân sự/công tác hợp lệ chưa đủ: chỉ chức vụ PT mới được có hồ sơ HLV.
    -- Tra tên danh mục theo MaChucVu, không cố định mã chức vụ là 3.
    IF EXISTS
    (
        SELECT 1 FROM @PT p
        JOIN dbo.NHAN_SU ns WITH (UPDLOCK, HOLDLOCK) ON ns.MaNV = p.MaNV
        LEFT JOIN dbo.CHUC_VU cv WITH (HOLDLOCK) ON cv.MaChucVu = ns.MaChucVu
        WHERE cv.MaChucVu IS NULL OR cv.TenCV <> N'PT'
    )
        THROW 53215, N'Nhân sự được chọn phải có chức vụ PT trong CHUC_VU; không tạo/tái dùng HLV cho chức vụ khác.', 1;
    IF EXISTS (SELECT 1 FROM dbo.NHAN_SU WITH (UPDLOCK, HOLDLOCK)
               WHERE MaNV IN (@MaNVPT_A, @MaNVPT_B) AND NgayVaoLam > @NgayTap)
        THROW 53205, N'Ngày tập không được trước ngày vào làm của nhân sự PT.', 1;
    SELECT @GioMoCua = GioMoCua, @GioDongCua = GioDongCua
    FROM dbo.CHI_NHANH WITH (UPDLOCK, HOLDLOCK) WHERE MaCN = @MaCN;
    IF @GioMoCua IS NULL
        THROW 53206, N'Chi nhánh chưa tồn tại; nhận mã từ phần Mỹ trước.', 1;
    -- Hai ca cố định 17–18 và 18–19: mỗi ca 3.600 giây, nằm trong 06–21.
    IF @GioMoCua > CONVERT(TIME(0), '17:00:00') OR @GioDongCua < CONVERT(TIME(0), '19:00:00')
        THROW 53207, N'Giờ mở cửa chi nhánh không bao phủ hai ca 17–18 và 18–19.', 1;
    IF EXISTS
    (
        SELECT p.MaNV FROM @PT p
        LEFT JOIN dbo.LICH_SU_DIEU_CHUYEN dc WITH (UPDLOCK, HOLDLOCK)
          ON dc.MaNV = p.MaNV AND dc.NgayBatDau <= @NgayTap
         AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap)
        GROUP BY p.MaNV
        HAVING COUNT_BIG(dc.MaDieuChuyen) <> 1 OR MIN(dc.MaCN) <> @MaCN
    )
        THROW 53208, N'Mỗi PT cần đúng một công tác bao phủ ngày tập và thuộc chi nhánh được chọn.', 1;
    -- Kiểm tra lịch sử tại ngày tập, không lấy MaCN_HienTai thay cho lịch sử.
    IF EXISTS (SELECT 1 FROM dbo.KY_THUAT_VIEN WITH (UPDLOCK, HOLDLOCK)
               WHERE MaKTV IN (@MaNVPT_A, @MaNVPT_B))
        THROW 53209, N'Nhân sự được chọn đang có hồ sơ KTV; PT và KTV phải tách biệt.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHLV IN (@MaNVPT_A, @MaNVPT_B)
          AND (TrangThai <> N'DangLamViec' OR TrangThai IS NULL
               OR HangHLV NOT IN (N'Junior', N'Senior', N'Master') OR HangHLV IS NULL)
    )
        THROW 53210, N'Hồ sơ HLV đã có nhưng không hoạt động/hạng không hợp lệ; script không sửa đè.', 1;
    INSERT INTO dbo.HUAN_LUYEN_VIEN (MaHLV, HangHLV, TrangThai)
    OUTPUT inserted.MaHLV INTO @HLVMoi (MaHLV)
    SELECT p.MaNV, N'Junior', N'DangLamViec' FROM @PT p
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN h WITH (UPDLOCK, HOLDLOCK)
                      WHERE h.MaHLV = p.MaNV);

    SELECT @SoCM = COUNT_BIG(*), @MaChuyenMon = MIN(MaChuyenMon)
    FROM dbo.CHUYEN_MON WITH (UPDLOCK, HOLDLOCK)
    WHERE TenChuyenMon = N'Task 5 - Huấn luyện cá nhân' AND LoaiChuyenMon = N'PT';
    IF @SoCM > 1
        THROW 53211, N'Trùng cặp tên/loại chuyên môn Task 5; cần kiểm tra trước khi chọn mã.', 1;
    IF @SoCM = 0
    BEGIN
        INSERT INTO dbo.CHUYEN_MON (TenChuyenMon, LoaiChuyenMon)
        VALUES (N'Task 5 - Huấn luyện cá nhân', N'PT');
        SET @MaChuyenMon = CONVERT(INT, SCOPE_IDENTITY());
        SET @CMMoi = 1;
    END;
    IF EXISTS
    (
        SELECT 1 FROM dbo.HLV_CHUYEN_MON WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHLV IN (@MaNVPT_A, @MaNVPT_B) AND MaChuyenMon = @MaChuyenMon
          AND (NULLIF(LTRIM(RTRIM(ChungChi)), N'') IS NULL OR NgayCap IS NULL OR NgayCap > @NgayVN)
    )
        THROW 53212, N'Liên kết chuyên môn đã có nhưng thiếu/sai chứng chỉ hoặc ngày cấp; không sửa đè.', 1;
    INSERT INTO dbo.HLV_CHUYEN_MON (MaHLV, MaChuyenMon, ChungChi, NgayCap)
    OUTPUT inserted.MaHLV INTO @LienKetMoi (MaHLV)
    SELECT p.MaNV, @MaChuyenMon, p.ChungChi, @NgayCap FROM @PT p
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HLV_CHUYEN_MON hc WITH (UPDLOCK, HOLDLOCK)
                      WHERE hc.MaHLV = p.MaNV AND hc.MaChuyenMon = @MaChuyenMon);

    IF EXISTS
    (
        SELECT GioBatDau, GioKetThuc FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
        WHERE (GioBatDau = CONVERT(TIME(0), '17:00:00') AND GioKetThuc = CONVERT(TIME(0), '18:00:00'))
           OR (GioBatDau = CONVERT(TIME(0), '18:00:00') AND GioKetThuc = CONVERT(TIME(0), '19:00:00'))
        GROUP BY GioBatDau, GioKetThuc HAVING COUNT_BIG(*) > 1
    )
        THROW 53213, N'Có nhiều mã cho cùng ca 17–18 hoặc 18–19; script không tự chọn một mã.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
        WHERE GioBatDau < CONVERT(TIME(0), '19:00:00') AND GioKetThuc > CONVERT(TIME(0), '17:00:00')
          AND NOT ((GioBatDau = CONVERT(TIME(0), '17:00:00') AND GioKetThuc = CONVERT(TIME(0), '18:00:00'))
                OR (GioBatDau = CONVERT(TIME(0), '18:00:00') AND GioKetThuc = CONVERT(TIME(0), '19:00:00')))
    )
        THROW 53214, N'Có ca khác chồng giờ với hai ca dự kiến; không tự sửa danh mục ca dùng chung.', 1;
    SELECT @MaCa17 = MaCa FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
    WHERE GioBatDau = CONVERT(TIME(0), '17:00:00') AND GioKetThuc = CONVERT(TIME(0), '18:00:00');
    SELECT @MaCa18 = MaCa FROM dbo.CA_DAY WITH (UPDLOCK, HOLDLOCK)
    WHERE GioBatDau = CONVERT(TIME(0), '18:00:00') AND GioKetThuc = CONVERT(TIME(0), '19:00:00');
    IF @MaCa17 IS NULL
    BEGIN
        INSERT INTO dbo.CA_DAY (TenCa, GioBatDau, GioKetThuc)
        VALUES (N'Task 5 - 17:00-18:00', '17:00:00', '18:00:00');
        SET @MaCa17 = CONVERT(INT, SCOPE_IDENTITY());
        SET @Ca17Moi = 1;
    END;
    IF @MaCa18 IS NULL
    BEGIN
        INSERT INTO dbo.CA_DAY (TenCa, GioBatDau, GioKetThuc)
        VALUES (N'Task 5 - 18:00-19:00', '18:00:00', '19:00:00');
        SET @MaCa18 = CONVERT(INT, SCOPE_IDENTITY());
        SET @Ca18Moi = 1;
    END;
    COMMIT TRANSACTION;

    -- Lưu Results làm đầu vào thật cho bước lịch PT; không suy mã bằng MAX/1/2.
    SELECT @MaCN AS MaCN, @NgayTap AS NgayTap, @MaNVPT_A AS MaHLV_A, @MaNVPT_B AS MaHLV_B,
           @MaChuyenMon AS MaChuyenMon, @MaCa17 AS MaCa_17, @MaCa18 AS MaCa_18,
           @NgayVN AS NgayNhapVN;
    SELECT N'HUAN_LUYEN_VIEN' AS Bang, COUNT(*) AS SoDongThem, 2 - COUNT(*) AS SoDongTaiDung FROM @HLVMoi
    UNION ALL SELECT N'CHUYEN_MON', CONVERT(INT, @CMMoi), 1 - CONVERT(INT, @CMMoi)
    UNION ALL SELECT N'HLV_CHUYEN_MON', COUNT(*), 2 - COUNT(*) FROM @LienKetMoi
    UNION ALL SELECT N'CA_DAY', CONVERT(INT, @Ca17Moi) + CONVERT(INT, @Ca18Moi),
                     2 - CONVERT(INT, @Ca17Moi) - CONVERT(INT, @Ca18Moi);
    SELECT p.Nhan, h.MaHLV, ns.HoTen, ns.MaChucVu, cv.TenCV, h.HangHLV, h.TrangThai,
           ns.MaCN_HienTai, dc.MaCN AS MaCNCongTacTaiNgayTap, dc.NgayBatDau, dc.NgayKetThuc,
           hc.MaChuyenMon, hc.ChungChi, hc.NgayCap
    FROM @PT p JOIN dbo.HUAN_LUYEN_VIEN h ON h.MaHLV = p.MaNV
    JOIN dbo.NHAN_SU ns ON ns.MaNV = p.MaNV
    JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
    JOIN dbo.LICH_SU_DIEU_CHUYEN dc ON dc.MaNV = p.MaNV AND dc.NgayBatDau <= @NgayTap
      AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap)
    JOIN dbo.HLV_CHUYEN_MON hc ON hc.MaHLV = p.MaNV AND hc.MaChuyenMon = @MaChuyenMon
    ORDER BY p.Nhan;
    SELECT MaCa, TenCa, GioBatDau, GioKetThuc FROM dbo.CA_DAY
    WHERE MaCa IN (@MaCa17, @MaCa18) ORDER BY GioBatDau;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
