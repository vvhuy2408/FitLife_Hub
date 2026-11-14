<#
Task 6 integration checks against Final.sql and a synthetic dataset.
Requires CREATE/DROP DATABASE. Uses only a GUID-named disposable database.
#>
param([string]$ServerInstance = 'localhost')

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$name = 'FitLife_Task6_Test_' + [guid]::NewGuid().ToString('N')
$connectionString = "Server=$ServerInstance;Database=master;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5;Pooling=False"
$db = [System.Data.SqlClient.SqlConnection]::new($connectionString)
$created = $false
$script:passed = 0

function Invoke-Sql([string]$Text, [switch]$Rows, $Connection = $db) {
    $command = $Connection.CreateCommand()
    try {
        $command.CommandText = $Text
        $command.CommandTimeout = 10
        if ($Rows) {
            $reader = $command.ExecuteReader()
            try {
                $table = [System.Data.DataTable]::new()
                $table.Load($reader)
                $table.Rows
            } finally { $reader.Dispose() }
        } else { $null = $command.ExecuteNonQuery() }
    } finally { $command.Dispose() }
}

function Run-Batches([string]$Text) {
    foreach ($batch in [regex]::Split($Text, '(?im)^\s*GO\s*$')) {
        if ($batch.Trim()) { Invoke-Sql $batch }
    }
}

function Read-SqlFile([string]$Path) {
    Get-Content -LiteralPath (Join-Path $root $Path) -Raw -Encoding UTF8
}

function Check([bool]$Condition, [string]$Label) {
    if (!$Condition) { throw "FAIL $Label" }
    $script:passed++
    "PASS $Label"
}

function Expect-Error([string]$Text, [int]$Number, [string]$Label) {
    $actual = 0
    try { Invoke-Sql $Text }
    catch {
        $errorDetail = $_.Exception
        while ($errorDetail.InnerException) { $errorDetail = $errorDetail.InnerException }
        if ($errorDetail -isnot [System.Data.SqlClient.SqlException]) { throw }
        $actual = $errorDetail.Number
    }
    Check ($actual -eq $Number) "$Label (expected $Number, got $actual)"
}

function Count-CheckIns {
    (Invoke-Sql 'SELECT COUNT(*) AS N FROM dbo.LICH_SU_CHECKIN;' -Rows).N
}

function Check-Scan([string]$Arguments, [string]$Code, [int]$Member = 0, [int]$Branch = 0, [int]$Gate = 0) {
    $before = Count-CheckIns
    $result = Invoke-Sql "EXEC dbo.sp_KiemTraCheckIn $Arguments;" -Rows
    $after = Count-CheckIns
    if ($Code -eq 'OK') {
        $log = Invoke-Sql "SELECT * FROM dbo.LICH_SU_CHECKIN WHERE MaCheckIn = $($result.MaCheckIn);" -Rows
        Check ($result.DuocVao -and $result.MaKetQua -eq $Code -and $after -eq ($before + 1) -and
            $log.MaHV -eq $Member -and $log.MaCN -eq $Branch -and $log.MaThietBi -eq $Gate -and
            $result.GioVaoUTC -eq $log.GioVao -and
            [Math]::Abs(($log.GioVao - [datetime]::UtcNow).TotalSeconds) -lt 15) "$Arguments writes exactly one matching UTC log"
    } else {
        Check (!$result.DuocVao -and $result.MaKetQua -eq $Code -and $after -eq $before -and
            $result.IsNull('MaCheckIn') -and $result.IsNull('MaHV')) "$Arguments returns $Code without a log"
    }
}

function Check-ScanAfterLock([string]$Arguments, [string]$LockSql, [string]$Label, [string]$BeforeCommitSql = '') {
    $writer = [System.Data.SqlClient.SqlConnection]::new($connectionString)
    $scan = $db.CreateCommand()
    try {
        $writer.Open()
        $writer.ChangeDatabase($name)
        $before = Count-CheckIns
        Invoke-Sql "BEGIN TRANSACTION; $LockSql" -Connection $writer
        $scan.CommandText = "EXEC dbo.sp_KiemTraCheckIn $Arguments;"
        $scan.CommandTimeout = 10
        $pending = $scan.ExecuteReaderAsync()
        $completedBeforeCommit = $pending.Wait(300)
        Invoke-Sql "$BeforeCommitSql COMMIT TRANSACTION;" -Connection $writer
        $reader = $pending.GetAwaiter().GetResult()
        try {
            $denied = $reader.Read() -and !$reader['DuocVao'] -and
                $reader['MaKetQua'] -eq 'GOI_KHONG_DU_DIEU_KIEN' -and $reader.IsDBNull($reader.GetOrdinal('MaCheckIn'))
        } finally { $reader.Dispose() }
        Check (!$completedBeforeCommit -and $denied -and (Count-CheckIns) -eq $before) $Label
    } finally {
        $writer.Dispose()
        $scan.Dispose()
    }
}

$db.Open()
try {
    Invoke-Sql "CREATE DATABASE [$name];"
    $created = $true
    Invoke-Sql "ALTER DATABASE [$name] SET COMPATIBILITY_LEVEL = 160;"
    $db.ChangeDatabase($name)
    "SQL Server $($db.ServerVersion), compatibility 160, database $name"

    $ddl = (Read-SqlFile 'sql/01-schema/Final.sql') -replace '(?im)^[ \t]*(use master|create database FitLifeHubDB|use FitLifeHubDB;)[ \t\r]*$', ''
    if ($ddl -match '(?im)^\s*(USE\b|(CREATE|ALTER|DROP)\s+DATABASE\b)') {
        throw 'Unexpected database statement in Final.sql.'
    }
    Run-Batches $ddl
    $checkInSql = Read-SqlFile 'sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql'
    Run-Batches $checkInSql
    Run-Batches (Read-SqlFile 'sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql')
    Run-Batches (Read-SqlFile 'sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql')

    Invoke-Sql @'
INSERT dbo.CHUC_VU(TenCV) VALUES (N'LeTan');
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES (N'A',N'Address A','0999000001'),(N'B',N'Address B','0999000002');
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES (N'Test employee A','19900101',N'Nam','0999000003','990000000003',1,1,1000000,'20200101'),
       (N'Test employee B','19900101',N'Nam','0999000004','990000000004',1,2,1000000,'20200101');
INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet) VALUES (1,1,'20200101',1),(2,2,'20200101',2);
INSERT dbo.THIET_BI(MaCN,TenThietBi,Loai,TrangThai) VALUES
    (1,N'Gate A',N'ThietBiCong',N'DangHoatDong'),(2,N'Gate B',N'ThietBiCong',N'DangHoatDong'),
    (1,N'Machine A',N'MayTap',N'DangHoatDong'),(1,N'Gate maintenance',N'ThietBiCong',N'BaoTri');
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,MaCN,MaNV) VALUES
    (N'Valid','0999000011','990000000011',N'Nam','20000101',1,1),
    (N'Locked','0999000012','990000000012',N'Nam','20000101',1,1),
    (N'Future','0999000013','990000000013',N'Nam','20000101',1,1),
    (N'Expired','0999000014','990000000014',N'Nam','20000101',1,1),
    (N'Zero PT','0999000015','990000000015',N'Nam','20000101',1,1),
    (N'Valid PT','0999000016','990000000016',N'Nam','20000101',1,1),
    (N'New member','0999000017','990000000017',N'Nam','20000101',1,1);
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,ThoiHanThang,SoBuoiPT,GiaTien) VALUES
    (N'Monthly',N'TronGoi',1,NULL,600000),(N'PT12',N'GoiPT',NULL,12,1000000),
    (N'Spa',N'VeSpaLe',NULL,NULL,100000),(N'Unused PT',N'GoiPT',NULL,12,1000000);
INSERT dbo.DANH_MUC_SP(TenDM) VALUES (N'Test category');
INSERT dbo.SAN_PHAM(TenSP,MaDM,GiaBan) VALUES (N'Test product',1,100000);

DECLARE @Today DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
DECLARE @OldUTC DATETIME2(0) = DATEADD(MONTH, -3, SYSUTCDATETIME());
INSERT dbo.HOA_DON(MaHV,MaNV,MaCN,NgayLap,KenhBan,PhuongThucTT,TongTien,GiamGia)
SELECT MaHV,CASE WHEN MaHV=6 THEN 2 ELSE 1 END,CASE WHEN MaHV=6 THEN 2 ELSE 1 END,
    @OldUTC,N'TaiQuay',N'TienMat',CASE WHEN MaHV < 5 THEN 600000 ELSE 1000000 END,0
FROM dbo.HOI_VIEN WHERE MaHV <= 6 ORDER BY MaHV;
INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia)
SELECT MaHD,CASE WHEN MaHV < 5 THEN 1 ELSE 2 END,1,TongTien FROM dbo.HOA_DON;
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,NgayHetHan,SoBuoiTong,SoBuoiConLai,TrangThai)
SELECT hd.MaHV,ct.MaGoi,hd.MaHD,CASE WHEN ct.MaGoi = 2 THEN hd.MaCN END,@OldUTC,f.NgayBatDau,
    CASE WHEN ct.MaGoi = 1 THEN DATEADD(MONTH,1,f.NgayBatDau) END,
    CASE WHEN ct.MaGoi = 2 THEN 12 END, f.SoBuoiConLai, N'DangHoatDong'
FROM (VALUES
    (1,@Today,NULL),(2,@Today,NULL),(3,DATEADD(DAY,1,@Today),NULL),
    (4,DATEADD(MONTH,-2,@Today),NULL),(5,@Today,0),(6,@Today,12)
) f(MaHV,NgayBatDau,SoBuoiConLai)
JOIN dbo.HOA_DON hd ON hd.MaHV=f.MaHV JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD=hd.MaHD;
INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,NgayKichHoat,TrangThai) VALUES
    (1,'T6-VALID',@OldUTC,N'DangHoatDong'),(2,'T6-LOCKED',@OldUTC,N'Khoa'),
    (3,'T6-FUTURE',@OldUTC,N'DangHoatDong'),(4,'T6-EXPIRED',@OldUTC,N'DangHoatDong'),
    (5,'T6-ZERO',@OldUTC,N'DangHoatDong'),(6,'T6-PT',@OldUTC,N'DangHoatDong');
'@

    Check-Scan "'T6-VALID', 2" 'OK' 1 2 2
    Check-Scan "'T6-VALID', 2" 'OK' 1 2 2
    Check-Scan "'T6-PT', 2" 'OK' 6 2 2
    Check-Scan "'T6-PT', 1" 'GOI_KHONG_DU_DIEU_KIEN'
    Check-Scan "'T6-ZERO', 1" 'GOI_KHONG_DU_DIEU_KIEN'
    Check-Scan "'T6-EXPIRED', 1" 'GOI_KHONG_DU_DIEU_KIEN'
    Check-Scan "'T6-FUTURE', 1" 'GOI_KHONG_DU_DIEU_KIEN'
    Check-Scan "'T6-LOCKED', 1" 'THE_KHONG_HOP_LE'
    Check-Scan "'UNKNOWN', 1" 'THE_KHONG_HOP_LE'
    Check-Scan "'t6-valid', 1" 'THE_KHONG_HOP_LE'
    Check-Scan "'T6-VALID ', 1" 'THE_KHONG_HOP_LE'
    Check-Scan "'T6-VALID', 3" 'CONG_KHONG_HOP_LE'
    Check-Scan "'T6-VALID', 4" 'CONG_KHONG_HOP_LE'
    Check-Scan "'T6-VALID', 999" 'CONG_KHONG_HOP_LE'
    Check-Scan 'NULL, 1' 'DAU_VAO_KHONG_HOP_LE'
    Check-Scan "'T6-VALID', NULL" 'DAU_VAO_KHONG_HOP_LE'
    Invoke-Sql "UPDATE dbo.DANG_KY_GOI SET TrangThai=N'DaHuy' WHERE MaHV=1;"
    Check-Scan "'T6-VALID', 2" 'GOI_KHONG_DU_DIEU_KIEN'
    Invoke-Sql "UPDATE dbo.DANG_KY_GOI SET TrangThai=N'DangHoatDong' WHERE MaHV=1;"
    Check ((Invoke-Sql "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaHV=6;" -Rows).SoBuoiConLai -eq 12) 'Check-in does not consume a PT session'

    Check-ScanAfterLock "'T6-PT', 2" 'UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=0 WHERE MaHV=6;' 'Scan waits for a concurrent PT balance update and denies after commit'
    Invoke-Sql 'UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=12 WHERE MaHV=6;'

    # Simulate a midnight rollover while the scan waits on the package row.
    Invoke-Sql @'
DECLARE @Today DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
UPDATE dbo.DANG_KY_GOI SET NgayBatDau=DATEADD(MONTH,-1,@Today), NgayHetHan=@Today WHERE MaHV=3;
UPDATE dbo.THE_HOI_VIEN SET MaQR='T6-MIDNIGHT' WHERE MaHV=3;
CREATE TABLE dbo.TestCheckInClock (GioUTC DATETIME2(0) NOT NULL);
INSERT dbo.TestCheckInClock VALUES (DATEADD(SECOND,-1,DATEADD(HOUR,17,CONVERT(DATETIME2(0),@Today))));
'@
    if ([regex]::Matches($checkInSql, 'SYSUTCDATETIME\(\)').Count -ne 1) { throw 'Expected one check-in clock expression.' }
    Run-Batches ($checkInSql.Replace('SYSUTCDATETIME()', '(SELECT GioUTC FROM dbo.TestCheckInClock WITH (READUNCOMMITTED))'))
    try {
        Check-ScanAfterLock "'T6-MIDNIGHT', 1" 'UPDATE dbo.DANG_KY_GOI SET NgayHetHan=NgayHetHan WHERE MaHV=3;' `
            'Scan waiting across Vietnam midnight denies expired package without writing a log' `
            'UPDATE dbo.TestCheckInClock SET GioUTC=DATEADD(SECOND,2,GioUTC);'
    } finally {
        Run-Batches $checkInSql
        Invoke-Sql 'DROP TABLE dbo.TestCheckInClock;'
    }

    Invoke-Sql "CREATE TRIGGER dbo.trg_TestLogFailure ON dbo.LICH_SU_CHECKIN AFTER INSERT AS THROW 52961, 'Injected log write failure.', 1;"
    $before = Count-CheckIns
    Expect-Error "EXEC dbo.sp_KiemTraCheckIn 'T6-VALID', 1;" 52961 'Unexpected write failure surfaces'
    Check ((Count-CheckIns) -eq $before -and (Invoke-Sql 'SELECT @@TRANCOUNT AS N;' -Rows).N -eq 0) 'Log write and transaction roll back on failure'
    Invoke-Sql 'DROP TRIGGER dbo.trg_TestLogFailure;'

    Expect-Error 'EXEC dbo.sp_TaoDangKyGoi 1;' 52600 'Registration requires a payment transaction'
    $paymentCases = @(
        @{Label='Counter buys two PT and one all-branch package'; Member=7; Branch=2; Online=$false; Lines='(@hd,1,NULL,1,600000),(@hd,2,NULL,2,1000000)'; Old='NULL'; Count=3; Commit=$true},
        @{Label='Rollback owns all inserts'; Member=7; Branch=1; Online=$false; Lines='(@hd,2,NULL,1,1000000)'; Old='NULL'; Count=1; Commit=$false},
        @{Label='Spa ticket produces no registration'; Member=7; Branch=1; Online=$false; Lines='(@hd,3,NULL,1,100000)'; Old='NULL'; Count=0; Commit=$true},
        @{Label='Retail receipt produces no registration'; Member=7; Branch=1; Online=$false; Lines='(@hd,NULL,1,1,100000)'; Old='NULL'; Count=0; Commit=$true},
        @{Label='Renew current package online'; Member=1; Branch=1; Online=$true; Lines='(@hd,1,NULL,1,600000)'; Old='(SELECT MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=1)'; Count=1; Commit=$true; Renewal=$true},
        @{Label='Second renewal creates a registration'; Member=1; Branch=1; Online=$true; Lines='(@hd,1,NULL,1,600000)'; Old='(SELECT MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=1)'; Count=1; Commit=$true; Renewal=$true},
        @{Label='Renew expired package from Vietnam payment day'; Member=4; Branch=1; Online=$true; Lines='(@hd,1,NULL,1,600000)'; Old='(SELECT MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=4)'; Count=1; Commit=$true},
        @{Label='Renew PT with a different quota'; Member=6; Branch=1; Online=$true; Lines='(@hd,4,NULL,1,1000000)'; Old='(SELECT MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=6)'; Count=1; Commit=$true},
        @{Label='Locked card denies online renewal'; Member=2; Branch=1; Online=$true; Lines='(@hd,1,NULL,1,600000)'; Old='(SELECT MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=2)'; Error=52607},
        @{Label='Online invoice needs home branch'; Member=1; Branch=2; Online=$true; Lines='(@hd,1,NULL,1,600000)'; Old='(SELECT MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=1)'; Error=52606},
        @{Label='Online must supply old registration'; Member=1; Branch=1; Online=$true; Lines='(@hd,1,NULL,1,600000)'; Old='NULL'; Error=52606},
        @{Label='Online rejects two packages'; Member=1; Branch=1; Online=$true; Lines='(@hd,1,NULL,2,600000)'; Old='(SELECT MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=1)'; Error=52608},
        @{Label='Renewal rejects wrong member'; Member=1; Branch=1; Online=$true; Lines='(@hd,1,NULL,1,600000)'; Old='(SELECT MaDK FROM dbo.DANG_KY_GOI WHERE MaHD=2)'; Error=52609},
        @{Label='Mixed sale is rejected'; Member=7; Branch=1; Online=$false; Lines='(@hd,3,NULL,1,100000),(@hd,1,NULL,1,600000)'; Old='NULL'; Error=52603},
        @{Label='Duplicate invoice package lines are rejected'; Member=7; Branch=1; Online=$false; Lines='(@hd,2,NULL,1,1000000),(@hd,2,NULL,1,1000000)'; Old='NULL'; Error=52602}
    )
    # The changed PT SKU may be edited while unused. Its 24-session quota is snapped below.
    Invoke-Sql 'UPDATE dbo.GOI_DICH_VU SET SoBuoiPT=24 WHERE MaGoi=4;'
    $renewalInvoices = [System.Collections.Generic.List[int]]::new()
    foreach ($case in $paymentCases) {
        $staff, $channel, $method = if ($case.Online) { 'NULL', 'Online', 'The' } else { $case.Branch, 'TaiQuay', 'TienMat' }
        $sql = @"
SET XACT_ABORT ON;
DECLARE @hd INT, @old INT = $($case.Old), @n INT;
DECLARE @today DATE = CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.HOA_DON(MaHV,MaNV,MaCN,NgayLap,KenhBan,PhuongThucTT,TongTien,GiamGia)
    VALUES ($($case.Member),$staff,$($case.Branch),DATEADD(HOUR,-6,CONVERT(DATETIME2(0),@today)),N'$channel',N'$method',0,0);
    SET @hd=CONVERT(INT,SCOPE_IDENTITY());
    INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,MaSP,SoLuong,DonGia) VALUES $($case.Lines);
    UPDATE dbo.HOA_DON SET TongTien=(SELECT SUM(SoLuong*DonGia) FROM dbo.CHI_TIET_HOA_DON WHERE MaHD=@hd) WHERE MaHD=@hd;
    EXEC dbo.sp_TaoDangKyGoi @MaHD=@hd, @MaDKGiaHan=@old, @SoDangKyTao=@n OUTPUT;
"@
        if ($case.ContainsKey('Error')) {
            $before = (Invoke-Sql 'SELECT COUNT(*) AS N FROM dbo.HOA_DON;' -Rows).N
            $sql += " THROW 52962, 'Expected payment rejection.', 1; END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;"
            Expect-Error $sql $case.Error $case.Label
            Check ((Invoke-Sql 'SELECT COUNT(*) AS N FROM dbo.HOA_DON;' -Rows).N -eq $before) "$($case.Label) rolls back invoice"
            continue
        }
        $finish = if ($case.Commit) { 'COMMIT' } else { 'ROLLBACK' }
        $sql += @"

    IF @n <> $($case.Count) OR (SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaHD=@hd) <> @n
        THROW 52963, 'Wrong registration count.', 1;
    $finish TRANSACTION;
    SELECT @hd AS MaHD, @n AS SoDangKyTao, CASE WHEN EXISTS(SELECT 1 FROM dbo.HOA_DON WHERE MaHD=@hd) THEN 1 ELSE 0 END AS InvoiceExists;
END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
"@
        $row = Invoke-Sql $sql -Rows
        Check ($row.SoDangKyTao -eq $case.Count -and [bool]$row.InvoiceExists -eq $case.Commit) $case.Label
        if ($case.Renewal) { $renewalInvoices.Add($row.MaHD) }
    }

    $renewals = @(Invoke-Sql @"
SELECT MaHD, NgayBatDau, NgayHetHan
FROM dbo.DANG_KY_GOI
WHERE MaHV=1 AND MaGoi=1 AND MaHD IN (1, $($renewalInvoices[0]), $($renewalInvoices[1]))
ORDER BY MaHD;
"@ -Rows)
    Check ($renewals.Count -eq 3 -and $renewals[0].MaHD -eq 1 -and
        $renewals[1].MaHD -eq $renewalInvoices[0] -and $renewals[2].MaHD -eq $renewalInvoices[1] -and
        $renewals[1].NgayBatDau -eq $renewals[0].NgayHetHan.AddDays(1) -and
        $renewals[2].NgayBatDau -eq $renewals[1].NgayHetHan.AddDays(1) -and
        $renewals[1].NgayHetHan -eq $renewals[1].NgayBatDau.AddMonths(1) -and
        $renewals[2].NgayHetHan -eq $renewals[2].NgayBatDau.AddMonths(1)) 'Each renewal starts one day after the preceding package ends'

    $facts = Invoke-Sql @'
DECLARE @today DATE = CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
SELECT
    (SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaHV=7 AND MaGoi=2 AND MaCN=2 AND NgayHetHan IS NULL
        AND SoBuoiTong=12 AND SoBuoiConLai=12 AND NgayBatDau=@today) AS PT,
    (SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaHV=7 AND MaGoi=1 AND MaCN IS NULL
        AND SoBuoiTong IS NULL AND SoBuoiConLai IS NULL AND NgayBatDau=@today
        AND NgayHetHan=DATEADD(MONTH,1,@today)) AS Tron,
    (SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaHV=6 AND MaGoi=4 AND MaCN=2
        AND NgayHetHan IS NULL AND SoBuoiTong=24 AND SoBuoiConLai=24) AS PTrenewed,
    (SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaHV=4 AND MaGoi=1 AND MaHD<>4 AND NgayBatDau=@today) AS ExpiredRenewed;
'@ -Rows
    Check ($facts.PT -eq 2 -and $facts.Tron -eq 1 -and $facts.PTrenewed -eq 1 -and
        $facts.ExpiredRenewed -eq 1) 'Registration fields and Vietnam dates are correct'
    Expect-Error 'BEGIN TRY BEGIN TRANSACTION; EXEC dbo.sp_TaoDangKyGoi 1; COMMIT; END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;' 52605 'Repeated invoice cannot create more registrations'
    Expect-Error 'UPDATE dbo.GOI_DICH_VU SET SoBuoiPT=36 WHERE MaGoi=2;' 52620 'Reject PT quota change after sale'
    Expect-Error 'UPDATE dbo.GOI_DICH_VU SET ThoiHanThang=3 WHERE MaGoi=1;' 52620 'Reject monthly duration change after sale'
    Expect-Error "UPDATE dbo.GOI_DICH_VU SET LoaiGoi=N'VeSpaLe', SoBuoiPT=NULL WHERE MaGoi=2;" 52620 'Reject package type change after sale'
    Invoke-Sql 'UPDATE dbo.GOI_DICH_VU SET GiaTien=1200000 WHERE MaGoi=2;'
    Check ((Invoke-Sql 'SELECT GiaTien FROM dbo.GOI_DICH_VU WHERE MaGoi=2;' -Rows).GiaTien -eq 1200000) 'Catalog price may change'
    Run-Batches (Read-SqlFile 'sql/04-procedure-function/sp-dat-lich-hen-spa.sql')
    Run-Batches (Read-SqlFile 'sql/04-procedure-function/sp-huy-lich-hen-spa.sql')
    Run-Batches (Read-SqlFile 'sql/05-trigger/trg-giu-phan-cong-lich-spa.sql')
    $spaCatalog = Read-SqlFile 'data-gen/danh-muc-dich-vu-spa.sql'
    Run-Batches $spaCatalog
    Run-Batches $spaCatalog
    Run-Batches (Read-SqlFile 'scripts/kiem-tra-lich-spa.sql')
    Check $true 'Spa validates tickets, professionals and slots, and reuses a canceled ticket for a different service'
    "$script:passed checks passed."
} finally {
    try {
        if ($created -and $db.State -eq 'Open') {
            Invoke-Sql 'IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;'
            $db.ChangeDatabase('master')
            Invoke-Sql "DROP DATABASE [$name];"
            'Disposed of the test database.'
        }
    } finally { $db.Dispose() }
}
