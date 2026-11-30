<# Task 8 Vỹ: seed Task 5 chung, đăng nhập cookie, React/API/SQL Server 2022.
Chỉ tạo và xóa CSDL GUID của lượt chạy; không dùng .env hoặc tài khoản local sẵn có.
#>
param(
    [string]$ServerInstance = '.\MSSQL2022',
    [string]$OdbcDriver = 'ODBC Driver 17 for SQL Server',
    [string]$EvidenceDirectory = '',
    [datetime]$NgayTap = ([DateTimeOffset]::UtcNow.ToOffset([TimeSpan]::FromHours(7)).Date.AddDays(3))
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
if (-not $EvidenceDirectory) {
    $vnNow = [DateTimeOffset]::UtcNow.ToOffset([TimeSpan]::FromHours(7))
    $EvidenceDirectory = Join-Path $repoRoot ('docs/bao-cao/images/task8-vy/' + $vnNow.ToString('yyyy-MM-dd') + '/chay-' + $vnNow.ToString('HHmmss'))
}
$EvidenceDirectory = [IO.Path]::GetFullPath($EvidenceDirectory)
$null = New-Item -ItemType Directory -Path $EvidenceDirectory -Force
$testDb = 'FitLife_Task8_PT_Chung_' + [guid]::NewGuid().ToString('N')
$ownsTarget = $false
$master = $null
$db = $null
$failure = $null
$savedEnvironment = @{}
$log = [Collections.Generic.List[string]]::new()
$cleanup = [ordered]@{ Database = $testDb; DatabaseDropped = $false; ExistingDatabaseModified = $false }
function Record([string]$line) { $log.Add($line); Write-Output $line }
function Connection([string]$catalog) {
    $builder = [Data.SqlClient.SqlConnectionStringBuilder]::new()
    $builder['Data Source'] = $ServerInstance
    $builder['Initial Catalog'] = $catalog
    $builder['Integrated Security'] = $true
    $builder['Encrypt'] = $true
    $builder['TrustServerCertificate'] = $true
    $builder['Connect Timeout'] = 5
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
    foreach ($path in @('web/backend/node_modules/mssql/package.json','web/backend/node_modules/playwright-core/package.json','web/frontend/node_modules/vite/package.json')) {
        if (-not (Test-Path -LiteralPath (Join-Path $repoRoot $path))) { throw "Thiếu dependencies: $path. Chạy npm ci trong hai thư mục web." }
    }
    $master = Connection 'master'
    $master.Open()
    $version = [string](Execute "SELECT CONVERT(nvarchar(128),SERVERPROPERTY('ProductVersion'));" $master)
    if ($version -notlike '16.*') { throw "Yêu cầu engine SQL Server 2022 (16.x), nhận $version." }
    if ([int](Execute "SELECT CASE WHEN DB_ID(N'$testDb') IS NULL THEN 0 ELSE 1 END;" $master) -ne 0) { throw 'Tên CSDL GUID đã tồn tại; dừng.' }
    $ownsTarget = $true
    Record "Task08 Vỹ seed chung; SQL $version; CSDL $testDb; ngày tập $($NgayTap.ToString('yyyy-MM-dd'))."
    & (Join-Path $PSScriptRoot 'nap-task5-chung.ps1') -ServerInstance $ServerInstance -TenCsdl $testDb -NgayTap $NgayTap 6>&1 | ForEach-Object { Record ([string]$_) }
    $db = Connection $testDb
    $db.Open()
    $files = @(
        'sql/04-procedure-function/sp-dat-lich-hen-pt.sql',
        'sql/04-procedure-function/sp-huy-lich-hen-pt.sql',
        'sql/04-procedure-function/sp-hoan-thanh-buoi-pt.sql',
        'sql/04-procedure-function/sp-luu-inbody.sql',
        'sql/04-procedure-function/sp-gui-danh-gia-pt.sql',
        'sql/04-procedure-function/task7-truy-van-pt.sql',
        'sql/04-procedure-function/task7-muc-tieu-pt.sql',
        'sql/05-trigger/task7-bao-ve-pt.sql',
        'sql/04-procedure-function/task7-quyen-pt.sql',
        'web/backend/src/modules/pt/quyen-service-pt.sql'
    )
    foreach ($file in $files) {
        $body = Get-Content -LiteralPath (Join-Path $repoRoot $file) -Raw -Encoding UTF8
        if ($body -match '(?im)^\s*(USE\b|(CREATE|ALTER|DROP)\s+DATABASE\b|:)') { throw "Lệnh đổi CSDL/directive không được phép trong $file." }
        foreach ($batch in [regex]::Split($body, '(?im)^\s*GO\s*\r?$')) {
            if ($batch.Trim()) { $null = Execute $batch $db }
        }
        Record "Cài $file"
    }
    Set-TestEnv 'MSSQL_DRIVER' 'msnodesqlv8'
    Set-TestEnv 'MSSQL_SERVER' $ServerInstance
    Set-TestEnv 'MSSQL_DATABASE' $testDb
    Set-TestEnv 'MSSQL_TRUSTED_CONNECTION' 'true'
    Set-TestEnv 'MSSQL_ENCRYPT' 'true'
    Set-TestEnv 'MSSQL_TRUST_SERVER_CERTIFICATE' 'true'
    Set-TestEnv 'MSSQL_ODBC_DRIVER' $OdbcDriver
    Set-TestEnv 'PT_CHUNG_EVIDENCE_DIR' $EvidenceDirectory
    Set-TestEnv 'PT_CHUNG_NGAY_TAP' $NgayTap.ToString('yyyy-MM-dd')
    Push-Location -LiteralPath (Join-Path $repoRoot 'web/backend')
    try {
        $oldPreference = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        & node test/pt-seed-chung-browser.mjs 2>&1 | ForEach-Object { Record ([string]$_) }
        $nodeExit = $LASTEXITCODE
        $ErrorActionPreference = $oldPreference
        if ($nodeExit -ne 0) { throw "Runner React/cookie/SQL thất bại, exit $nodeExit." }
    } finally { Pop-Location }
} catch {
    $failure = $_
    Record ('FAIL: ' + $_.Exception.Message)
} finally {
    foreach ($name in $savedEnvironment.Keys) { [Environment]::SetEnvironmentVariable($name, $savedEnvironment[$name], 'Process') }
    if ($db) { $db.Dispose() }
    if ($ownsTarget) {
        try {
            if ($testDb -cnotmatch '^FitLife_Task8_PT_Chung_[a-f0-9]{32}$') { throw 'Tên CSDL không thuộc lượt thử; từ chối xóa.' }
            if ($master.State -ne 'Open') { $master.Open() }
            $null = Execute "IF DB_ID(N'$testDb') IS NOT NULL BEGIN ALTER DATABASE [$testDb] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$testDb]; END;" $master
            $cleanup.DatabaseDropped = $true
            Record 'PASS cleanup: đã xóa đúng CSDL GUID của lượt thử.'
        } catch { if (-not $failure) { $failure = $_ }; Record ('FAIL cleanup: ' + $_.Exception.Message) }
    }
    if ($master) { $master.Dispose() }
    $cleanup.CompletedUTC = [datetime]::UtcNow.ToString('o')
    $cleanup | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $EvidenceDirectory 'cleanup.json') -Encoding UTF8
    [IO.File]::WriteAllLines((Join-Path $EvidenceDirectory 'runner.log'), $log, [Text.UTF8Encoding]::new($false))
}
if ($failure) { throw $failure }
