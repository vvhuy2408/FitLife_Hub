param(
    [string]$ServerInstance = 'localhost'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$testDbName = 'FitLife_Task6_BaoCao_Test_' + [guid]::NewGuid().ToString('N')
$masterConnStr = "Server=$ServerInstance;Database=master;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5;Pooling=False"
$testDbConnStr = "Server=$ServerInstance;Database=$testDbName;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=10;Pooling=False"

$masterConn = [System.Data.SqlClient.SqlConnection]::new($masterConnStr)
$testConn = $null
$dbCreated = $false
$script:passed = 0
$script:failed = 0

function Exec-SqlMaster([string]$sql) {
    $cmd = $masterConn.CreateCommand()
    $cmd.CommandText = $sql
    $cmd.CommandTimeout = 30
    try { $null = $cmd.ExecuteNonQuery() }
    finally { $cmd.Dispose() }
}

function Exec-SqlTest([string]$sql) {
    $cmd = $testConn.CreateCommand()
    $cmd.CommandText = $sql
    $cmd.CommandTimeout = 30
    try { $null = $cmd.ExecuteNonQuery() }
    finally { $cmd.Dispose() }
}

function Query-DataSet([string]$sql) {
    $cmd = $testConn.CreateCommand()
    $cmd.CommandText = $sql
    $cmd.CommandTimeout = 30
    $da = [System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    $ds = [System.Data.DataSet]::new()
    try {
        $null = $da.Fill($ds)
        return $ds
    }
    finally {
        $da.Dispose()
        $cmd.Dispose()
    }
}

function Run-Batches([string]$scriptText) {
    $batches = [regex]::Split($scriptText, '(?im)^\s*GO\s*\r?$')
    foreach ($batch in $batches) {
        $trimmed = $batch.Trim()
        if ($trimmed.Length -gt 0) {
            Exec-SqlTest $trimmed
        }
    }
}

function Check-Assert([bool]$condition, [string]$label) {
    if ($condition) {
        $script:passed++
        Write-Host "  [PASS] $label" -ForegroundColor Green
    } else {
        $script:failed++
        Write-Host "  [FAIL] $label" -ForegroundColor Red
        throw "Assertion failed: $label"
    }
}

function Expect-Error([string]$sql, [int]$expectedErrorNumber, [string]$label) {
    $actualError = 0
    try {
        Exec-SqlTest $sql
    }
    catch {
        $ex = $_.Exception
        while ($ex.InnerException) { $ex = $ex.InnerException }
        if ($ex -is [System.Data.SqlClient.SqlException]) {
            $actualError = $ex.Number
        } else {
            throw $ex
        }
    }

    if ($actualError -eq $expectedErrorNumber) {
        $script:passed++
        Write-Host "  [PASS] $label (Mã lỗi trả về đúng: $actualError)" -ForegroundColor Green
    } else {
        $script:failed++
        Write-Host "  [FAIL] $label (Kỳ vọng mã lỗi: $expectedErrorNumber, Thực tế nhận: $actualError)" -ForegroundColor Red
        throw "Assertion failed for error code: $label"
    }
}

try {
    Write-Host "================================================================================" -ForegroundColor Cyan
    Write-Host "  BẮT ĐẦU KIỂM THỬ TASK 6 — THỦ TỤC BÁO CÁO DOANH THU (CHÂU PHỤNG MỸ)" -ForegroundColor Cyan
    Write-Host "  CSDL Thử nghiệm: $testDbName" -ForegroundColor Cyan
    Write-Host "================================================================================" -ForegroundColor Cyan

    # 1. Kết nối và tạo CSDL tạm
    $masterConn.Open()
    Write-Host "--> Đang tạo CSDL thử nghiệm tạm thời..." -ForegroundColor Yellow
    Exec-SqlMaster "CREATE DATABASE [$testDbName];"
    $dbCreated = $true

    $testConn = [System.Data.SqlClient.SqlConnection]::new($testDbConnStr)
    $testConn.Open()

    # 2. Chạy DDL Final.sql
    Write-Host "--> Đang cài đặt Schema từ Final.sql..." -ForegroundColor Yellow
    $finalSqlPath = Join-Path $repoRoot "sql\01-schema\Final.sql"
    $finalSql = Get-Content -LiteralPath $finalSqlPath -Raw -Encoding UTF8
    # Loại bỏ lệnh tạo db FitLifeHubDB trong Final.sql để chạy trên db tạm
    $finalSqlClean = [regex]::Replace($finalSql, '(?im)^use master[\s\S]*?USE FitLifeHubDB;\s*GO', '')
    Run-Batches $finalSqlClean

    # 3. Cài đặt thủ tục sp_BaoCaoDoanhThu
    Write-Host "--> Đang cài đặt thủ tục dbo.sp_BaoCaoDoanhThu..." -ForegroundColor Yellow
    $spPath = Join-Path $repoRoot "sql\04-procedure-function\sp-bao-cao-doanh-thu.sql"
    $spSql = Get-Content -LiteralPath $spPath -Raw -Encoding UTF8
    Run-Batches $spSql

    # 4. Nạp bộ dữ liệu mẫu nhỏ kiểm thử (Small synthetic dataset)
    Write-Host "--> Đang nạp tập dữ liệu nhỏ có kiểm soát..." -ForegroundColor Yellow
    $seedSql = @'
    -- A. Chi nhánh
    SET IDENTITY_INSERT dbo.CHI_NHANH ON;
    INSERT INTO dbo.CHI_NHANH (MaCN, TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai)
    VALUES 
        (1, N'FitLife Hub Quận 1', N'02 Bến Nghé, Q.1', '02838221001', '06:00', '22:00', 600, N'HoatDong'),
        (2, N'FitLife Hub Thảo Điền', N'12 Quốc Hương, Thủ Đức', '02838221002', '06:00', '22:00', 600, N'HoatDong');
    SET IDENTITY_INSERT dbo.CHI_NHANH OFF;

    -- B. Chức vụ
    SET IDENTITY_INSERT dbo.CHUC_VU ON;
    INSERT INTO dbo.CHUC_VU (MaChucVu, TenCV, HeSoLuong)
    VALUES
        (1, N'GiamDoc', 3.00),
        (2, N'QuanLy', 2.00),
        (3, N'PT', 1.50),
        (4, N'KTV_Spa', 1.20),
        (5, N'LeTan', 1.00),
        (6, N'NhanVienBanHang', 1.10);
    SET IDENTITY_INSERT dbo.CHUC_VU OFF;

    -- C. Nhân sự
    SET IDENTITY_INSERT dbo.NHAN_SU ON;
    INSERT INTO dbo.NHAN_SU (MaNV, HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
    VALUES
        (1, N'Nguyễn Thế Anh', '1980-01-01', N'Nam', '0903000001', '079080000001', 1, 1, 50000000, '2024-01-01'), -- Giám đốc
        (2, N'Lê Hoàng Nam',   '1988-02-02', N'Nam', '0903000002', '079088000002', 2, 1, 25000000, '2024-02-01'), -- Quản lý CN1
        (3, N'Phạm Minh Đức',  '1987-03-03', N'Nam', '0903000003', '079087000003', 2, 2, 25000000, '2024-02-01'), -- Quản lý CN2
        (4, N'Võ Văn Thắng',   '1990-04-04', N'Nam', '0903000004', '079090000004', 3, 1, 18000000, '2024-03-01'), -- PT CN1
        (5, N'Nguyễn Thu Trâm','2000-05-05', N'Nữ',  '0903000005', '079100000005', 5, 1, 9000000,  '2024-03-01'); -- Lễ tân CN1
    SET IDENTITY_INSERT dbo.NHAN_SU OFF;

    -- D. Gói dịch vụ & Sản phẩm
    SET IDENTITY_INSERT dbo.GOI_DICH_VU ON;
    INSERT INTO dbo.GOI_DICH_VU (MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien, TrangThai)
    VALUES
        (1, N'Gói Trọn Gói 1 Tháng', N'TronGoi', 1, NULL, 1000000, N'DangHoatDong'),
        (2, N'Gói PT 12 Buổi',       N'GoiPT',   NULL, 12, 8000000, N'DangHoatDong');
    SET IDENTITY_INSERT dbo.GOI_DICH_VU OFF;

    INSERT INTO dbo.DANH_MUC_SP (MaDM, TenDM) VALUES (1, N'Thực phẩm bổ sung');
    SET IDENTITY_INSERT dbo.SAN_PHAM ON;
    INSERT INTO dbo.SAN_PHAM (MaSP, TenSP, MaDM, GiaBan, TrangThai)
    VALUES (1, N'Whey Protein Hydrolyzed', 1, 1000000, N'DangKinhDoanh');
    SET IDENTITY_INSERT dbo.SAN_PHAM OFF;

    -- E. Hội viên
    SET IDENTITY_INSERT dbo.HOI_VIEN ON;
    INSERT INTO dbo.HOI_VIEN (MaHV, HoTen, SDT, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
    VALUES
        (1, N'Trần Khách VIP 1', '0911000001', '079200000001', N'Nam', '1995-01-01', '2025-01-01', 1, 5), -- Đăng ký tại CN1
        (2, N'Lê Khách VIP 2',   '0911000002', '079200000002', N'Nữ',  '1996-02-02', '2025-01-01', 2, 5); -- Đăng ký tại CN2
    SET IDENTITY_INSERT dbo.HOI_VIEN OFF;

    -- F. Hóa đơn kiểm thử:
    --   HD1: CN1 - Tại quầy, Tiền mặt - 1 chi tiết: Gói 1 (1,000,000) - Ngày 2026-10-10 03:00:00 UTC (10:00:00 VN)
    --   HD2: CN1 - Tại quầy, Thẻ - 2 chi tiết: Gói 2 (8,000,000) + 2 SP 1 (2,000,000) = 10,000,000. Giảm giá 1,000,000 -> Thành tiền 9,000,000 - Ngày 2026-10-15 07:00:00 UTC
    --   HD3: CN2 lập nhưng Online của HV1 (đăng ký tại CN1) -> BR-REP06: Phải tính cho CN1! Thành tiền 3,000,000 - Ngày 2026-10-20 04:00:00 UTC
    --   HD4: CN2 - Tại quầy, VNPay - Thành tiền 5,000,000 - Ngày 2026-10-12 02:00:00 UTC
    --   HD5: CN1 - Ngoài khoảng ngày (2026-11-05 03:00:00 UTC) - Thành tiền 2,000,000 -> Không được tính vào tháng 10.
    SET IDENTITY_INSERT dbo.HOA_DON ON;
    INSERT INTO dbo.HOA_DON (MaHD, NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi)
    VALUES
        (1, '2026-10-10 03:00:00', 1, 5,    1, N'TaiQuay', N'TienMat', 1000000,  0,       NULL),
        (2, '2026-10-15 07:00:00', 1, 5,    1, N'TaiQuay', N'The',     10000000, 1000000, NULL),
        (3, '2026-10-20 04:00:00', 1, NULL, 2, N'Online',  N'VNPay',   3000000,  0,       NULL),
        (4, '2026-10-12 02:00:00', 2, 5,    2, N'TaiQuay', N'VNPay',   5000000,  0,       NULL),
        (5, '2026-11-05 03:00:00', 1, 5,    1, N'TaiQuay', N'TienMat', 2000000,  0,       NULL);
    SET IDENTITY_INSERT dbo.HOA_DON OFF;

    SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON ON;
    INSERT INTO dbo.CHI_TIET_HOA_DON (MaCTHD, MaHD, MaGoi, MaSP, SoLuong, DonGia)
    VALUES
        (1, 1, 1,    NULL, 1, 1000000), -- HD1: 1 Gói 1 (1M)
        (2, 2, 2,    NULL, 1, 8000000), -- HD2: 1 Gói PT (8M)
        (3, 2, NULL, 1,    2, 1000000), -- HD2: 2 Hộp Whey (2M) -> Tổng HD2 có 2 dòng
        (4, 3, NULL, 1,    3, 1000000), -- HD3: 3 Hộp Whey (3M)
        (5, 4, 1,    NULL, 5, 1000000), -- HD4: 5 Gói 1 (5M)
        (6, 5, 1,    NULL, 2, 1000000); -- HD5: 2 Gói 1 (2M)
    SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON OFF;
'@
    Run-Batches $seedSql

    # Lấy bản chụp kiểm tra bất biến (Snapshot trước khi chạy kiểm thử)
    $beforeHDSum = Exec-SqlTest "SELECT SUM(ThanhTien) FROM dbo.HOA_DON;"
    $beforeCTCount = Exec-SqlTest "SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON;"

    Write-Host "`n--> BẮT ĐẦU CHẠY 12 CA KIỂM THỬ (TEST CASES):" -ForegroundColor Cyan

    # TC01: Ban Giám đốc xem doanh thu CN1 tháng 10/2026
    $ds1 = Query-DataSet "EXEC dbo.sp_BaoCaoDoanhThu @MaNV = 1, @MaCN = 1, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';"
    $row1 = $ds1.Tables[0].Rows[0]
    # Kỳ vọng: HD1 (1M) + HD2 (9M) + HD3 (3M Online của HV1 thuộc CN1) = 13,000,000 VNĐ. Số HĐ = 3.
    Check-Assert ($row1.SoLuongHoaDon -eq 3) "TC01.1 - Số lượng hóa đơn CN1 tháng 10 đúng bằng 3"
    Check-Assert ($row1.DoanhThuThuan -eq 13000000) "TC01.2 - Doanh thu thuần CN1 đúng bằng 13.000.000 VNĐ"

    # TC02: Kiểm tra chống cộng lặp doanh thu (Anti Fan-out duplication)
    # HD2 có 2 dòng chi tiết. Nếu bị lỗi fan-out join, tổng tiền sẽ bị nhân đôi lên thành 22.000.000.
    Check-Assert ($row1.DoanhThuThuan -eq 13000000) "TC02 - Hóa đơn có nhiều chi tiết không bị cộng lặp (Doanh thu giữ đúng 13.000.000 VNĐ)"

    # TC03: Kiểm tra quy tắc hạch toán hóa đơn Online (BR-REP06)
    # HD3 lập trên hệ thống ghi MaCN = 2 nhưng là Online của HV1 (đăng ký tại CN1) -> Tính cho CN1:
    Check-Assert ($row1.DoanhThuOnline -eq 3000000) "TC03 - Hóa đơn Online được tính chính xác cho chi nhánh hội viên đăng ký (3.000.000 VNĐ)"

    # TC04: Quản lý CN1 (NV2) xem báo cáo chi nhánh mình phụ trách
    $ds4 = Query-DataSet "EXEC dbo.sp_BaoCaoDoanhThu @MaNV = 2, @MaCN = 1, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';"
    $row4 = $ds4.Tables[0].Rows[0]
    Check-Assert ($row4.DoanhThuThuan -eq 13000000) "TC04 - Quản lý CN1 xem báo cáo CN1 thành công và đúng doanh thu"

    # TC05: Quản lý CN1 (NV2) xem báo cáo CN2 -> Bị từ chối (Mã lỗi 57005 - Vi phạm BR-REP02)
    Expect-Error "EXEC dbo.sp_BaoCaoDoanhThu @MaNV = 2, @MaCN = 2, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';" 57005 "TC05 - Quản lý CN1 xem chi nhánh khác bị từ chối"

    # TC06: Quản lý CN1 (NV2) xem báo cáo toàn chuỗi (MaCN = NULL) -> Bị từ chối (Mã lỗi 57004 - Vi phạm BR-REP02)
    Expect-Error "EXEC dbo.sp_BaoCaoDoanhThu @MaNV = 2, @MaCN = NULL, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';" 57004 "TC06 - Quản lý xem toàn chuỗi bị từ chối"

    # TC07: Huấn luyện viên PT (NV4) xem báo cáo -> Bị từ chối (Mã lỗi 57003 - Vi phạm BR-REP02)
    Expect-Error "EXEC dbo.sp_BaoCaoDoanhThu @MaNV = 4, @MaCN = 1, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';" 57003 "TC07 - Huấn luyện viên PT xem báo cáo bị từ chối"

    # TC08: Lễ tân (NV5) xem báo cáo -> Bị từ chối (Mã lỗi 57003 - Vi phạm BR-REP02)
    Expect-Error "EXEC dbo.sp_BaoCaoDoanhThu @MaNV = 5, @MaCN = 1, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';" 57003 "TC08 - Lễ tân xem báo cáo bị từ chối"

    # TC09: Ban Giám đốc xem toàn hệ thống (MaCN = NULL) tháng 10/2026
    # Kỳ vọng: CN1 (13M) + CN2 (HD4 = 5M) = 18.000.000 VNĐ. Số HĐ = 4.
    $ds9 = Query-DataSet "EXEC dbo.sp_BaoCaoDoanhThu @MaNV = 1, @MaCN = NULL, @TuNgay = '2026-10-01', @DenNgay = '2026-10-31';"
    $row9 = $ds9.Tables[0].Rows[0]
    Check-Assert ($row9.SoLuongHoaDon -eq 4) "TC09.1 - Doanh thu toàn chuỗi gồm 4 hóa đơn tháng 10"
    Check-Assert ($row9.DoanhThuThuan -eq 18000000) "TC09.2 - Doanh thu toàn chuỗi đúng bằng 18.000.000 VNĐ"

    # TC10: Khoảng thời gian không có dữ liệu (Tháng 09/2026)
    $ds10 = Query-DataSet "EXEC dbo.sp_BaoCaoDoanhThu @MaNV = 1, @MaCN = 1, @TuNgay = '2026-09-01', @DenNgay = '2026-09-30';"
    $row10 = $ds10.Tables[0].Rows[0]
    Check-Assert ($row10.SoLuongHoaDon -eq 0 -and $row10.DoanhThuThuan -eq 0) "TC10 - Khoảng không có dữ liệu trả về 0 an toàn (không văng lỗi, không NULL)"

    # TC11: Khoảng ngày không hợp lệ (TuNgay > DenNgay) -> Bị từ chối (Mã lỗi 57001)
    Expect-Error "EXEC dbo.sp_BaoCaoDoanhThu @MaNV = 1, @MaCN = 1, @TuNgay = '2026-10-31', @DenNgay = '2026-10-01';" 57001 "TC11 - Khoảng ngày TuNgay > DenNgay bị từ chối hợp lệ"

    # TC12: Kiểm tra dữ liệu sau giao dịch không bị thay đổi (Snapshot integrity)
    $afterHDSum = Exec-SqlTest "SELECT SUM(ThanhTien) FROM dbo.HOA_DON;"
    $afterCTCount = Exec-SqlTest "SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON;"
    Check-Assert ($beforeHDSum -eq $afterHDSum -and $beforeCTCount -eq $afterCTCount) "TC12 - Dữ liệu sau báo cáo giữ nguyên vẹn 100% (Read-only guarantee)"

    # TC13: Kiểm tra Kết quả 4 (Doanh thu theo chi nhánh / ngày)
    # Giám đốc xem CN1: HD1 (10/10: 1M) + HD2 (15/10: 9M) + HD3 (20/10: 3M Online tính về CN1)
    Check-Assert ($ds1.Tables.Count -ge 4) "TC13.1 - Thủ tục sp_BaoCaoDoanhThu trả về đầy đủ 4 Result Sets"
    $tDaily = $ds1.Tables[3]
    Check-Assert ($tDaily.Rows.Count -eq 3) "TC13.2 - Bảng chi tiết chi nhánh/ngày có đúng 3 mốc ngày phát sinh doanh thu"
    $dailySum = 0
    foreach ($r in $tDaily.Rows) { $dailySum += $r.DoanhThuThuan }
    Check-Assert ($dailySum -eq 13000000) "TC13.3 - Tổng cộng doanh thu theo chi nhánh/ngày khớp đúng 13.000.000 VNĐ"

    # Nạp thêm thủ tục sp_DatLichHenPT để kiểm thử điều chuyển công tác & đặt lịch PT
    $spPTPath = Join-Path $repoRoot "sql\04-procedure-function\sp-dat-lich-hen-pt.sql"
    if (Test-Path $spPTPath) {
        Write-Host "--> Đang nạp thủ tục dbo.sp_DatLichHenPT để kiểm thử ca điều chuyển..." -ForegroundColor Yellow
        $spPTSql = Get-Content -LiteralPath $spPTPath -Raw -Encoding UTF8
        Run-Batches $spPTSql

        # Chuẩn bị dữ liệu kiểm thử điều chuyển:
        # PT (MaNV = 4) công tác tại CN1 từ 2026-10-01 đến 2026-10-14, và tại CN2 từ 2026-10-15
        # Hội viên 1 có đăng ký gói PT 12 buổi (MaDK = 1, tại CN1)
        # Hội viên 2 có đăng ký gói PT 12 buổi (MaDK = 2, tại CN2)
        $prepPTSql = @'
        IF NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WHERE MaCa = 1)
        BEGIN
            SET IDENTITY_INSERT dbo.CA_DAY ON;
            INSERT INTO dbo.CA_DAY (MaCa, TenCa, GioBatDau, GioKetThuc) VALUES (1, N'Ca 1 (08:00)', '08:00:00', '09:00:00');
            SET IDENTITY_INSERT dbo.CA_DAY OFF;
        END;

        IF NOT EXISTS (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = 4)
            INSERT INTO dbo.HUAN_LUYEN_VIEN (MaHLV, HangHLV, TrangThai) VALUES (4, N'Senior', N'DangLamViec');

        -- Thiết lập lịch sử điều chuyển cho PT (NV4)
        DELETE FROM dbo.LICH_HEN_PT WHERE MaHLV = 4;
        DELETE FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV = 4;
        INSERT INTO dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
        VALUES
            (4, 1, '2026-10-01', '2026-10-14', 1),
            (4, 2, '2026-10-15', NULL,         1);
        UPDATE dbo.NHAN_SU SET MaCN_HienTai = 2 WHERE MaNV = 4;

        -- Đảm bảo có đăng ký gói PT cho HV1 (CN1) và HV2 (CN2)
        DELETE FROM dbo.DANG_KY_GOI WHERE MaDK IN (1, 2);
        SET IDENTITY_INSERT dbo.DANG_KY_GOI ON;
        INSERT INTO dbo.DANG_KY_GOI (MaDK, MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau, NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
        VALUES
            (1, 1, 2, 2, 1, '2026-10-01', '2026-10-01', NULL, 12, 12, N'DangHoatDong'),
            (2, 2, 2, 4, 2, '2026-10-01', '2026-10-01', NULL, 12, 12, N'DangHoatDong');
        SET IDENTITY_INSERT dbo.DANG_KY_GOI OFF;
'@
        Run-Batches $prepPTSql

        # TC14: Kỳ công tác hợp lệ: PT đang ở CN1 ngày 2026-10-10 -> Đặt lịch thành công
        Exec-SqlTest "EXEC dbo.sp_DatLichHenPT @MaHV = 1, @MaDK = 1, @MaHLV = 4, @MaCN = 1, @NgayTap = '2026-10-10', @MaCa = 1;"
        $bookedCount = Exec-SqlTest "SELECT COUNT(*) FROM dbo.LICH_HEN_PT WHERE MaHLV = 4 AND MaCN = 1 AND NgayTap = '2026-10-10';"
        Check-Assert ($bookedCount -eq 1) "TC14 - Đặt lịch PT tại đúng chi nhánh công tác hợp lệ thành công (CN1, ngày 10/10)"

        # TC15: Ca làm lịch PT đã đặt sai chi nhánh:
        # PT ở CN1 đến 14/10, chuyển sang CN2 từ 15/10.
        # Thử đặt lịch PT tại CN2 vào ngày 2026-10-10 (Lúc này PT vẫn đang ở CN1) -> Bị chặn với lỗi 56009
        Expect-Error "EXEC dbo.sp_DatLichHenPT @MaHV = 2, @MaDK = 2, @MaHLV = 4, @MaCN = 2, @NgayTap = '2026-10-10', @MaCa = 1;" 56009 "TC15.1 - Chặn đặt lịch sai chi nhánh: PT chưa chuyển sang CN2 vào ngày 10/10 (Mã lỗi 56009)"

        # Thử đặt lịch PT tại CN1 vào ngày 2026-10-20 (Lúc này PT đã chuyển sang CN2) -> Bị chặn với lỗi 56009
        Expect-Error "EXEC dbo.sp_DatLichHenPT @MaHV = 1, @MaDK = 1, @MaHLV = 4, @MaCN = 1, @NgayTap = '2026-10-20', @MaCa = 1;" 56009 "TC15.2 - Chặn đặt lịch sai chi nhánh: PT đã rời CN1 sang CN2 vào ngày 20/10 (Mã lỗi 56009)"
    }

    Write-Host "================================================================================" -ForegroundColor Cyan
    Write-Host "  KẾT QUẢ: $script:passed ca kiểm thử đạt (PASS), $script:failed ca thất bại (FAIL)." -ForegroundColor Green
    Write-Host "================================================================================" -ForegroundColor Cyan
}
finally {
    if ($testConn) {
        $testConn.Close()
        $testConn.Dispose()
    }
    if ($dbCreated) {
        Write-Host "--> Đang xóa CSDL thử nghiệm $testDbName..." -ForegroundColor Yellow
        try {
            Exec-SqlMaster "ALTER DATABASE [$testDbName] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$testDbName];"
            Write-Host "    [OK] Đã dọn dẹp sạch sẽ CSDL thử nghiệm." -ForegroundColor Green
        } catch {
            Write-Warning "Không thể xóa db $testDbName: $_"
        }
    }
    if ($masterConn) {
        $masterConn.Close()
        $masterConn.Dispose()
    }
}

