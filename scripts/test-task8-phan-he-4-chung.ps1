<# Task 8 Mỹ (Phân hệ 4): seed Task 5 chung, đăng nhập cookie, React/API/SQL Server thật.
Chỉ tạo và xóa CSDL GUID của lượt chạy; không dùng .env hoặc tài khoản local sẵn có.
#>
param(
    [string]$ServerInstance = 'DESKTOP-G5KTLFE',
    [string]$OdbcDriver = 'ODBC Driver 17 for SQL Server',
    [string]$EvidenceDirectory = '',
    [datetime]$NgayTap = '2026-11-12'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
if (-not $EvidenceDirectory) {
    $vnNow = [DateTimeOffset]::UtcNow.ToOffset([TimeSpan]::FromHours(7))
    $EvidenceDirectory = Join-Path $repoRoot ('docs/bao-cao/images/task8-my/' + $vnNow.ToString('yyyy-MM-dd') + '/chay-' + $vnNow.ToString('HHmmss'))
}
$EvidenceDirectory = [IO.Path]::GetFullPath($EvidenceDirectory)
$null = New-Item -ItemType Directory -Path $EvidenceDirectory -Force

$testDb = 'FitLife_Task8_My_Chung_' + [guid]::NewGuid().ToString('N')
$ownsTarget = $false
$master = $null
$db = $null
$failure = $null
$savedEnvironment = @{}
$log = [Collections.Generic.List[string]]::new()
$cleanup = [ordered]@{ Database = $testDb; DatabaseDropped = $false; ExistingDatabaseModified = $false }

function Record([string]$line) {
    $log.Add($line)
    Write-Output $line
}

function Connection([string]$catalog) {
    $builder = [Data.SqlClient.SqlConnectionStringBuilder]::new()
    $builder['Data Source'] = $ServerInstance
    $builder['Initial Catalog'] = $catalog
    $builder['Integrated Security'] = $true
    $builder['Encrypt'] = $true
    $builder['TrustServerCertificate'] = $true
    $builder['Connect Timeout'] = 10
    $builder['Pooling'] = $false
    return [Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
}

function Execute([string]$text, $connection) {
    $command = $connection.CreateCommand()
    $command.CommandText = $text
    $command.CommandTimeout = 120
    try { return $command.ExecuteScalar() } finally { $command.Dispose() }
}

function Set-TestEnv([string]$name, [string]$value) {
    $savedEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
    [Environment]::SetEnvironmentVariable($name, $value, 'Process')
}

try {
    foreach ($path in @(
        'web/backend/node_modules/mssql/package.json',
        'web/backend/node_modules/playwright-core/package.json',
        'web/frontend/node_modules/vite/package.json'
    )) {
        if (-not (Test-Path -LiteralPath (Join-Path $repoRoot $path))) {
            throw "Thiếu dependencies: $path. Chạy npm ci trong hai thư mục web."
        }
    }

    $master = Connection 'master'
    $master.Open()
    $version = [string](Execute "SELECT CONVERT(nvarchar(128),SERVERPROPERTY('ProductVersion'));" $master)
    if ([int](Execute "SELECT CASE WHEN DB_ID(N'$testDb') IS NULL THEN 0 ELSE 1 END;" $master) -ne 0) {
        throw 'Tên CSDL GUID đã tồn tại; dừng.'
    }
    $ownsTarget = $true
    Record "Task08 Mỹ (Phân hệ 4) seed chung; SQL $version; Server $ServerInstance; CSDL $testDb; ngày tập $($NgayTap.ToString('yyyy-MM-dd'))."

    & (Join-Path $PSScriptRoot 'nap-task5-chung.ps1') -ServerInstance $ServerInstance -TenCsdl $testDb -NgayTap $NgayTap 6>&1 |
        ForEach-Object { Record ([string]$_) }

    $db = Connection $testDb
    $db.Open()

    # Cài đặt đầy đủ trigger/SP Phân hệ 4 (Mỹ) và SP PT (Vỹ) để tạo dữ liệu hoa hồng & kiểm tra xung đột lịch PT thật
    $sqlFiles = @(
        'sql/05-trigger/trg-lich-su-dieu-chuyen-check-overlap.sql',
        'sql/05-trigger/trg-chinh-sach-hoa-hong-check-overlap.sql',
        'sql/04-procedure-function/sp-dieu-chuyen-nhan-su.sql',
        'sql/04-procedure-function/sp-bao-cao-hoa-hong-thang.sql',
        'sql/04-procedure-function/sp-cap-nhat-bang-tong-hop-kb5.sql',
        'sql/04-procedure-function/sp-bao-cao-lap-day-va-doanh-thu-chi-nhanh.sql',
        'sql/04-procedure-function/sp-bao-cao-doanh-thu-12-chi-nhanh-6-thang.sql',
        'sql/04-procedure-function/sp-bao-cao-doanh-thu.sql',
        'sql/04-procedure-function/sp-thong-ke-goi-va-san-pham-ban-chay-cn14.sql',
        'sql/04-procedure-function/sp-thong-ke-phan-bo-hang-hoi-vien-cn16.sql',
        'sql/04-procedure-function/sp-danh-sach-nhan-su-va-lich-su-dieu-chuyen-cn18.sql',
        'sql/04-procedure-function/sp-danh-sach-thiet-bi-va-bao-tri-cn19.sql',
        'sql/04-procedure-function/sp-quan-ly-chinh-sach-hoa-hong.sql',
        'sql/04-procedure-function/sp-dat-lich-hen-pt.sql',
        'sql/04-procedure-function/sp-hoan-thanh-buoi-pt.sql',
        'sql/05-trigger/task7-bao-ve-pt.sql'
    )

    foreach ($file in $sqlFiles) {
        $raw = Get-Content -LiteralPath (Join-Path $repoRoot $file) -Raw -Encoding UTF8
        $body = $raw -replace '(?im)^\s*USE\s+FitLifeHubDB\s*;?\s*$', ''
        if ($body -match '(?im)^\s*(USE\b|(CREATE|ALTER|DROP)\s+DATABASE\b|:)') {
            throw "Lệnh đổi CSDL/directive không được phép trong $file."
        }
        foreach ($batch in [regex]::Split($body, '(?im)^\s*GO\s*\r?$')) {
            if ($batch.Trim()) { $null = Execute $batch $db }
        }
        Record "Cài $file"
    }

    # Chuẩn bị 1 buổi PT hoàn thành thật qua sp_HoanThanhBuoiPT (để có hoa hồng thật tháng 11/2026)
    # và 1 lịch PT DaDat tương lai cho PT 36 (để kiểm tra ràng buộc xung đột RB-REL-03 khi điều chuyển)
    $prepSql = @'
SET NOCOUNT ON;
DECLARE @MaLichSeed INT, @MaHLV_Seed INT, @MaBuoiTap INT;
SELECT TOP 1 @MaLichSeed = MaLichHen, @MaHLV_Seed = MaHLV
FROM dbo.LICH_HEN_PT WHERE TrangThai = N'DaDat' ORDER BY MaLichHen;

EXEC dbo.sp_HoanThanhBuoiPT
    @MaLichHen = @MaLichSeed,
    @MaHLV = @MaHLV_Seed,
    @NoiDungTap = N'Hoàn thành buổi tập chuẩn bị đối soát hoa hồng KB4',
    @GhiChuTienDo = N'Tạo hoa hồng thật qua sp_HoanThanhBuoiPT';

DECLARE @MaDK_A INT, @MaHV_A INT, @MaCa17 INT, @NgayTuongLai DATE;
SELECT TOP 1 @MaDK_A = dk.MaDK, @MaHV_A = dk.MaHV
FROM dbo.DANG_KY_GOI dk
JOIN dbo.HOI_VIEN hv ON hv.MaHV = dk.MaHV
WHERE hv.SDT = '0990000505';

SELECT TOP 1 @MaCa17 = MaCa FROM dbo.CA_DAY WHERE GioBatDau = '17:00';
SET @NgayTuongLai = DATEADD(DAY, 3, CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME())));

EXEC dbo.sp_DatLichHenPT
    @MaDK = @MaDK_A,
    @MaHV = @MaHV_A,
    @MaHLV = 36,
    @MaCN = 1,
    @NgayTap = @NgayTuongLai,
    @MaCa = @MaCa17;
'@
    $null = Execute $prepSql $db
    Record 'Chuẩn bị dữ liệu nghiệp vụ thật: hoàn thành 1 buổi PT (hoa hồng tháng 11/2026) + 1 lịch DaDat tương lai cho PT 36.'

    Set-TestEnv 'MSSQL_DRIVER' 'msnodesqlv8'
    Set-TestEnv 'MSSQL_SERVER' $ServerInstance
    Set-TestEnv 'MSSQL_DATABASE' $testDb
    Set-TestEnv 'MSSQL_TRUSTED_CONNECTION' 'true'
    Set-TestEnv 'MSSQL_ENCRYPT' 'true'
    Set-TestEnv 'MSSQL_TRUST_SERVER_CERTIFICATE' 'true'
    Set-TestEnv 'MSSQL_ODBC_DRIVER' $OdbcDriver
    Set-TestEnv 'MY_EVIDENCE_DIR' $EvidenceDirectory

    Push-Location -LiteralPath (Join-Path $repoRoot 'web/backend')
    try {
        $oldPreference = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        & node test/phan-he-4-seed-chung-browser.mjs 2>&1 | ForEach-Object { Record ([string]$_) }
        $nodeExit = $LASTEXITCODE
        $ErrorActionPreference = $oldPreference
        if ($nodeExit -ne 0) {
            throw "Runner React/cookie/SQL Phân hệ 4 thất bại, exit $nodeExit."
        }
    } finally {
        Pop-Location
    }
} catch {
    $failure = $_
    Record ('FAIL: ' + $_.Exception.Message)
} finally {
    foreach ($name in $savedEnvironment.Keys) {
        [Environment]::SetEnvironmentVariable($name, $savedEnvironment[$name], 'Process')
    }
    if ($db) { $db.Dispose() }
    if ($ownsTarget) {
        try {
            if ($testDb -cnotmatch '^FitLife_Task8_My_Chung_[a-f0-9]{32}$') {
                throw 'Tên CSDL không thuộc lượt thử; từ chối xóa.'
            }
            if ($master.State -ne 'Open') { $master.Open() }
            $null = Execute "IF DB_ID(N'$testDb') IS NOT NULL BEGIN ALTER DATABASE [$testDb] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$testDb]; END;" $master
            $cleanup.DatabaseDropped = $true
            Record 'PASS cleanup: đã xóa đúng CSDL GUID của lượt thử.'
        } catch {
            if (-not $failure) { $failure = $_ }
            Record ('FAIL cleanup: ' + $_.Exception.Message)
        }
    }
    if ($master) { $master.Dispose() }
    $cleanup.CompletedUTC = [datetime]::UtcNow.ToString('o')
    $cleanup | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $EvidenceDirectory 'cleanup.json') -Encoding UTF8
    [IO.File]::WriteAllLines((Join-Path $EvidenceDirectory 'runner.log'), $log, [Text.UTF8Encoding]::new($false))
}

if ($failure) { throw $failure }
