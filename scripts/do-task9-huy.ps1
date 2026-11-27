#requires -Version 5.1
[CmdletBinding()]
param(
    [string]$ServerInstance = 'localhost',
    [Parameter(Mandatory)][string]$SeedDirectory,
    [Parameter(Mandatory)][string]$OutputDirectory,
    [string]$SmallEvidence
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$seedPath = (Resolve-Path -LiteralPath $SeedDirectory).Path
$seed = Get-Content -LiteralPath (Join-Path $seedPath 'tong-ket.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if ($seed.Status -ne 'PASS' -or $seed.Database -cnotmatch '^FitLife_Task9_Huy_[0-9a-f]{32}$' -or
    $seed.Server -ne $ServerInstance -or $seed.QuyMo -notin @('Nho', 'Lon')) {
    throw 'Cần kết quả nạp PASS từ runner Huy trên đúng SQL Server thử.'
}
if ($seed.QuyMo -eq 'Lon' -and -not $SmallEvidence) {
    throw 'Truyền -SmallEvidence trỏ đến tong-ket.json của lượt đối soát trên bộ nhỏ.'
}
$out = [IO.Path]::GetFullPath($OutputDirectory)
if (Test-Path -LiteralPath $out) { throw 'OutputDirectory phải mới.' }
$null = New-Item -ItemType Directory -Path $out

function Save-Json($Value, [string]$Name) {
    ConvertTo-Json -InputObject $Value -Depth 10 | Set-Content -LiteralPath (Join-Path $out $Name) -Encoding UTF8
}

function Read-RepoSql([string]$Path) {
    Get-Content -LiteralPath (Join-Path $repo $Path) -Raw -Encoding UTF8
}

function Invoke-Sql([string]$Sql) {
    $cmd = $connection.CreateCommand()
    $cmd.CommandText = $Sql
    $cmd.CommandTimeout = 180
    $adapter = [System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    try {
        $data = [System.Data.DataSet]::new()
        $null = $adapter.Fill($data)
        return ,$data
    } finally {
        $adapter.Dispose()
        $cmd.Dispose()
    }
}

function Convert-Rows($Table) {
    foreach ($row in $Table.Rows) {
        $item = [ordered]@{}
        foreach ($col in $Table.Columns) {
            $value = $row[$col.ColumnName]
            $item[$col.ColumnName] = if ($value -is [DBNull]) { $null } else { $value }
        }
        [pscustomobject]$item
    }
}

function Set-Value([string]$Query, [string]$Name, [string]$Value) {
    $pattern = '(?m)(^DECLARE @' + [regex]::Escape($Name) + ' [^=;\r\n]+?=\s*)[^;\r\n]+;'
    if ([regex]::Matches($Query, $pattern).Count -ne 1) { throw "Thiếu biến duy nhất @$Name trong truy vấn mẫu." }
    [regex]::Replace($Query, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{
        param($match) $match.Groups[1].Value + $Value + ';'
    })
}

function Assert-Result($Case, $Data, [string]$Phase) {
    if ($Data.Tables.Count -ne 1 -or $Data.Tables[0].Rows.Count -ne $Case.ExpectedRows) {
        throw "$($Case.Id) $Phase trả sai số result set hoặc sai số dòng."
    }
    $rows = @(Convert-Rows $Data.Tables[0])
    if ($Case.Scope -eq 'KB1-AUTH' -and $rows[0].DuDieuKienThamChieu -ne $Case.ExpectedAllowed) {
        throw "$($Case.Id) $Phase trả sai quyền vào."
    }
    $serialized = ConvertTo-Json -InputObject $rows -Depth 5 -Compress
    if ($Case.Baseline -and $serialized -cne $Case.Baseline) {
        throw "$($Case.Id) $Phase khác dữ liệu hoặc thứ tự so với A."
    }
    $serialized
}

function Read-Metrics([string[]]$Raw) {
    $report = $Raw -join [Environment]::NewLine
    $io = [regex]::Matches($report, '(?im)^\s*Table ''([^'']+)''\..*?\blogical reads (\d+),.*?\blob logical reads (\d+),')
    $time = [regex]::Matches($report, '(?i)SQL Server Execution Times:\s*CPU time = (\d+) ms,\s*elapsed time = (\d+) ms\.')
    if ($time.Count -eq 0 -or $io.Count -eq 0) { throw 'Thiếu STATISTICS TIME hoặc IO trong lượt đo.' }

    # Tổng các câu lệnh trong batch trực tiếp, bỏ thời gian parse/compile.
    $reads = 0; $lobReads = 0; $cpu = 0; $elapsed = 0
    foreach ($item in $io) {
        $reads += [long]$item.Groups[2].Value
        $lobReads += [long]$item.Groups[3].Value
    }
    foreach ($item in $time) {
        $cpu += [long]$item.Groups[1].Value
        $elapsed += [long]$item.Groups[2].Value
    }
    [pscustomobject]@{ LogicalReads = $reads; LobReads = $lobReads; CpuMs = $cpu; ElapsedMs = $elapsed }
}

function Measure-Case($Case, [string]$Phase) {
    $label = "$($Case.Id)-$Phase"
    $null = Invoke-Sql 'SET STATISTICS IO ON; SET STATISTICS TIME ON;'
    try {
        for ($run = 0; $run -le 5; $run++) {
            $messages.Clear()
            $result = Invoke-Sql $Case.Query
            $raw = $messages.ToArray()
            $name = if ($run -eq 0) { "$label-warmup" } else { "$label-run0$run" }
            $raw | Set-Content -LiteralPath (Join-Path $out "$name.txt") -Encoding UTF8
            $null = Assert-Result $Case $result $name
            $metric = Read-Metrics $raw
            if ($run -gt 0) {
                $measurements.Add([pscustomobject]@{
                    Case = $Case.Id; Phase = $Phase; Run = $run; Rows = $Case.ExpectedRows
                    LogicalReads = $metric.LogicalReads; LobReads = $metric.LobReads
                    CpuMs = $metric.CpuMs; ElapsedMs = $metric.ElapsedMs
                })
            }
        }
    } finally {
        $null = Invoke-Sql 'SET STATISTICS IO OFF; SET STATISTICS TIME OFF;'
    }

    $null = Invoke-Sql 'SET STATISTICS XML ON;'
    try { $data = Invoke-Sql $Case.Query }
    finally { $null = Invoke-Sql 'SET STATISTICS XML OFF;' }

    $planCount = 0
    foreach ($table in $data.Tables) {
        if ($table.Columns.Count -ne 1 -or $table.Columns[0].ColumnName -notlike '*XML Showplan*') { continue }
        foreach ($row in $table.Rows) {
            $xml = [string]$row[0]
            $plan = [xml]$xml
            $runtime = $plan.SelectNodes("//*[local-name()='RunTimeCountersPerThread']")
            if ($runtime.Count -eq 0) { continue }
            $planCount++
            $planPath = Join-Path $out ("$label-plan-$planCount.sqlplan")
            [IO.File]::WriteAllText($planPath, $xml, [Text.UTF8Encoding]::new($false))
            foreach ($operator in $plan.SelectNodes("//*[local-name()='RelOp']")) {
                $objects = @($operator.SelectNodes("./*/*[local-name()='Object']") | ForEach-Object {
                    (($_.GetAttribute('Table'), $_.GetAttribute('Index')) -join ' ').Trim()
                })
                $plans.Add([pscustomobject]@{
                    Case = $Case.Id; Phase = $Phase; Plan = $planCount
                    PhysicalOp = $operator.GetAttribute('PhysicalOp'); Object = $objects -join ' | '
                })
            }
        }
    }
    if ($planCount -eq 0) { throw "Không thu được Actual Execution Plan cho $label." }
}

$features = @(
    @{
        Scope = 'KB7-CHECKIN'; Query = 'sql/06-benchmark/kb7-checkin.sql'
        IndexFile = 'sql/02-index/task9-huy-kb7-ab.sql'
        Table = 'dbo.LICH_SU_CHECKIN'; Index = 'IX_T9_HUY_KB7_CheckIn_HV_GioVao'
    }
    @{
        Scope = 'KB1-AUTH'; Query = 'sql/06-benchmark/kb1-xac-thuc.sql'
        IndexFile = 'sql/02-index/task9-huy-kb1-ab.sql'
        Table = 'dbo.DANG_KY_GOI'; Index = 'IX_T9_HUY_KB1_DangKy_HV_TrangThai'
    }
)
$sourcePaths = @('scripts/do-task9-huy.ps1', 'sql/01-schema/Final.sql')
foreach ($feature in $features) { $sourcePaths += @($feature.Query, $feature.IndexFile) }
$sources = [ordered]@{}
foreach ($path in $sourcePaths) { $sources[$path] = (Get-FileHash -LiteralPath (Join-Path $repo $path)).Hash }
if ($SmallEvidence) {
    $small = Get-Content -LiteralPath $SmallEvidence -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($small.Status -ne 'PASS' -or $small.Scale -ne 'Nho' -or $small.Comparisons -ne 7) {
        throw 'Minh chứng bộ nhỏ chưa đối soát đủ bảy ca A/B.'
    }
    foreach ($path in $sources.Keys) {
        $prior = $small.SourceHashes.PSObject.Properties[$path]
        if ($null -eq $prior -or $prior.Value -cne $sources[$path]) { throw "File $path khác lượt đối soát bộ nhỏ." }
    }
}
$seedHashes = Get-Content -LiteralPath (Join-Path $seedPath 'nguon-sha256.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$schema = @($seedHashes | Where-Object Path -eq 'sql/01-schema/Final.sql')
if ($schema.Count -ne 1 -or $schema[0].SHA256 -cne $sources['sql/01-schema/Final.sql']) {
    throw 'Schema của bộ dữ liệu khác schema hiện tại.'
}

$manifestPath = Join-Path $seedPath 'doi-soat-4.json'
$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
$cases = @(
    foreach ($sample in $manifest) {
        if ($sample.VaiTro -notin @('IT', 'NHIEU', 'RONG') -or $sample.MaQR -cnotmatch '^T9-HUY-[0-9]+$') {
            throw 'Mẫu sai định dạng trong manifest.'
        }
        if ($sample.VaiTro -ne 'RONG') {
            foreach ($window in @('Ngan', 'Dai')) {
                $start = $sample."TuNgay$window".Substring(0,10)
                $end = $sample.DenNgayLoaiTru.Substring(0,10)
                $query = Read-RepoSql $features[0].Query
                $query = Set-Value $query 'MaHV' ([string][int]$sample.MaHV)
                $query = Set-Value $query 'TuNgayVN' "'$start'"
                $query = Set-Value $query 'DenNgayVN' "'$end'"
                [pscustomobject]@{
                    Id = "KB7-$($sample.VaiTro)-$window"; Scope = 'KB7-CHECKIN'; Query = $query
                    ExpectedRows = [int]$sample."SoLuot$window"; Baseline = ''
                }
            }
        }
        $time = $sample.MocTVN.Substring(0,10) + 'T03:00:00'
        $query = Read-RepoSql $features[1].Query
        $query = Set-Value $query 'MaQR' "'$($sample.MaQR)'"
        $query = Set-Value $query 'MaThietBi' ([string][int]$sample.MaThietBi)
        $query = Set-Value $query 'ThoiDiemUTC' "'$time'"
        [pscustomobject]@{
            Id = "KB1-$($sample.VaiTro)"; Scope = 'KB1-AUTH'; Query = $query
            ExpectedRows = 1; ExpectedAllowed = $sample.VaiTro -ne 'RONG'; Baseline = ''
        }
    }
)
if ($cases.Count -ne 7 -or @($cases.Id | Select-Object -Unique).Count -ne 7) {
    throw 'Manifest phải có đủ ba mẫu IT, NHIEU, RONG.'
}
Copy-Item -LiteralPath $manifestPath -Destination (Join-Path $out 'tham-so.json')
foreach ($case in $cases) {
    $case.Query | Set-Content -LiteralPath (Join-Path $out "$($case.Id).sql") -Encoding UTF8
}
foreach ($feature in $features) {
    Copy-Item -LiteralPath (Join-Path $repo $feature.IndexFile) -Destination $out
}

$measurements = [System.Collections.Generic.List[object]]::new()
$plans = [System.Collections.Generic.List[object]]::new()
$messages = [System.Collections.Generic.List[string]]::new()
$listener = [System.Data.SqlClient.SqlInfoMessageEventHandler] {
    param($sender, $eventArgs) $messages.Add($eventArgs.Message)
}
$builder = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
$builder['Data Source'] = $ServerInstance
$builder['Initial Catalog'] = $seed.Database
$builder['Integrated Security'] = $true
$builder['Encrypt'] = $true
$builder['TrustServerCertificate'] = $true
$builder['Pooling'] = $false
$connection = [System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
$comparisons = 0

try {
    $connection.Open()
    $connection.add_InfoMessage($listener)
    $null = Invoke-Sql @'
SET NOCOUNT ON;
SET LANGUAGE us_english;
DECLARE @LockResult INT;
EXEC @LockResult = sys.sp_getapplock
    @Resource = N'FitLifeHub-Task9-Huy-AB', @LockMode = N'Exclusive',
    @LockOwner = N'Session', @LockTimeout = 0;
IF @LockResult < 0
    THROW 52002, N'CSDL thu dang duoc mot luot do khac su dung.', 1;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
'@
    $environment = Invoke-Sql @'
SELECT DB_NAME() AS DatabaseName, @@VERSION AS Engine,
       compatibility_level AS Compatibility, is_auto_create_stats_on AS AutoCreateStats,
       is_auto_update_stats_on AS AutoUpdateStats, @@OPTIONS AS SessionOptions
FROM sys.databases WHERE database_id = DB_ID();
SELECT cpu_count AS LogicalCpuCount, physical_memory_kb AS MemoryKB FROM sys.dm_os_sys_info;
SELECT 'LICH_SU_CHECKIN' AS TableName, COUNT_BIG(*) AS RowCountActual FROM dbo.LICH_SU_CHECKIN
UNION ALL SELECT 'DANG_KY_GOI', COUNT_BIG(*) FROM dbo.DANG_KY_GOI;
'@
    $startDate = [datetime]::ParseExact($seed.Config.TuNgay.Trim("'"), 'yyyyMMdd', [cultureinfo]::InvariantCulture)
    $endDate = [datetime]::ParseExact($seed.Config.DenNgay.Trim("'"), 'yyyyMMdd', [cultureinfo]::InvariantCulture)
    $logCount = [long]$seed.Config.LuotMoiNgay * ($endDate - $startDate).Days
    $rowCounts = @{}
    foreach ($row in $environment.Tables[2].Rows) { $rowCounts[$row.TableName] = [long]$row.RowCountActual }
    if ($connection.Database -cne $seed.Database -or $environment.Tables[0].Rows[0].Compatibility -ne 160 -or
        $rowCounts['LICH_SU_CHECKIN'] -ne $logCount -or
        $rowCounts['DANG_KY_GOI'] -ne [long]$seed.Config.SoDangKy) {
        throw 'CSDL, compatibility hoặc quy mô khác manifest nạp dữ liệu.'
    }
    Save-Json ([ordered]@{
        Sql = @(Convert-Rows $environment.Tables[0]); Host = @(Convert-Rows $environment.Tables[1])
        RowCounts = @(Convert-Rows $environment.Tables[2]); Seed = $seed.Config
    }) 'moi-truong.json'

    foreach ($feature in $features) {
        $featureCases = @($cases | Where-Object Scope -eq $feature.Scope)
        $indexStateSql = "SELECT name, type_desc, is_unique, is_disabled, filter_definition FROM sys.indexes WHERE object_id = OBJECT_ID(N'$($feature.Table)') ORDER BY index_id;"
        $state = Invoke-Sql $indexStateSql
        $before = @(Convert-Rows $state.Tables[0])
        if ($before.Name -contains $feature.Index) { throw "Đã có index thử $($feature.Index); cần A sạch." }
        Save-Json $before "$($feature.Scope)-index-A.json"

        foreach ($case in $featureCases) {
            $case.Baseline = Assert-Result $case (Invoke-Sql $case.Query) 'A'
            $case.Baseline | Set-Content -LiteralPath (Join-Path $out "$($case.Id)-A-result.json") -Encoding UTF8
            if ($seed.QuyMo -eq 'Lon') { Measure-Case $case 'A' }
        }

        $created = $false
        try {
            $null = Invoke-Sql (Read-RepoSql $feature.IndexFile)
            $created = $true
            $state = Invoke-Sql $indexStateSql
            Save-Json @(Convert-Rows $state.Tables[0]) "$($feature.Scope)-index-B.json"
            foreach ($case in $featureCases) {
                $b = Assert-Result $case (Invoke-Sql $case.Query) 'B'
                $b | Set-Content -LiteralPath (Join-Path $out "$($case.Id)-B-result.json") -Encoding UTF8
                $comparisons++
                if ($seed.QuyMo -eq 'Lon') { Measure-Case $case 'B' }
                Write-Host "PASS $($case.Id) A/B, $($case.ExpectedRows) dong ($($seed.QuyMo))"
            }
        } finally {
            if ($created) { $null = Invoke-Sql "DROP INDEX [$($feature.Index)] ON $($feature.Table);" }
        }
        $state = Invoke-Sql $indexStateSql
        $after = @(Convert-Rows $state.Tables[0])
        if ((ConvertTo-Json -InputObject $before -Compress) -cne (ConvertTo-Json -InputObject $after -Compress)) {
            throw "Danh sách index sau khi hoàn nguyên khác bản A: $($feature.Scope)."
        }
    }

    if ($seed.QuyMo -eq 'Lon') {
        if ($measurements.Count -ne 70) { throw 'Cần đúng 70 lượt đo.' }
        $measurements | Export-Csv -LiteralPath (Join-Path $out 'so-do.csv') -Encoding UTF8 -NoTypeInformation
        $plans | Export-Csv -LiteralPath (Join-Path $out 'toan-tu-plan.csv') -Encoding UTF8 -NoTypeInformation
        $median = @(foreach ($group in ($measurements | Group-Object Case, Phase)) {
            if ($group.Count -ne 5) { throw "Cần đúng 5 lượt cho $($group.Name)." }
            $item = $group.Group[0]
            [pscustomobject]@{
                Case = $item.Case; Phase = $item.Phase; Rows = $item.Rows
                LogicalReads = @($group.Group.LogicalReads | Sort-Object)[2]
                LobReads = @($group.Group.LobReads | Sort-Object)[2]
                CpuMs = @($group.Group.CpuMs | Sort-Object)[2]
                ElapsedMs = @($group.Group.ElapsedMs | Sort-Object)[2]
            }
        })
        $median | Export-Csv -LiteralPath (Join-Path $out 'trung-vi.csv') -Encoding UTF8 -NoTypeInformation
    }
    $smallHash = if ($SmallEvidence) { (Get-FileHash -LiteralPath $SmallEvidence).Hash }
    Save-Json ([ordered]@{
        Status = 'PASS'; Database = $seed.Database; Scale = $seed.QuyMo
        Comparisons = $comparisons; MeasuredRuns = $measurements.Count
        SeedManifestSha256 = (Get-FileHash -LiteralPath $manifestPath).Hash
        SmallEvidenceSha256 = $smallHash
        SourceHashes = $sources
    }) 'tong-ket.json'
} finally {
    $connection.Dispose()
}
