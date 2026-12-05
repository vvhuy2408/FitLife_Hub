<#
================================================================================
  Đo lường tự động Task 9 (Phân hệ 4 - Mỹ): KB4, KB5, KB8
  - Quy trình: 1 lượt làm nóng (Warm-up) + 5 lượt đo chính thức lấy Trung vị
  - Xuất kèm Actual Execution Plan (.sqlplan) theo từng kịch bản (KB4, KB5, KB8)
  - Tự động bật QUOTED_IDENTIFIER ON và hoàn nguyên về Pha A sau mỗi kịch bản
================================================================================
#>

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$ServerInstance = '.',

    [Parameter(Position = 1)]
    [string]$TenCsdl = 'FitLifeHub',

    [Parameter()]
    [int]$SoLuotChinhThuc = 5,

    [Parameter()]
    [string]$LogDir,

    [Parameter()]
    [switch]$SkipStandalonePartition,

    [Parameter()]
    [switch]$Help
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot

if ($Help) {
    Write-Host @"
SỬ DỤNG:
  .\scripts\test-task9-my-ab.ps1 [-ServerInstance <Server>] [-TenCsdl <DB>] [-SoLuotChinhThuc 5] [-LogDir <Path>] [-SkipStandalonePartition]

VÍ DỤ:
  .\scripts\test-task9-my-ab.ps1 -ServerInstance "localhost" -TenCsdl "FitLifeHub"
"@
    exit 0
}

# ------------------------------------------------------------------------------
# 1. THIẾT LẬP THƯ MỤC MINH CHỨNG & LOG CHIA THEO KỊCH BẢN
# ------------------------------------------------------------------------------
$timestamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
if (-not $LogDir) {
    $LogDir = Join-Path $repoRoot "sql/06-benchmark/minh-chung/task9-my"
}
$LogDir = [System.IO.Path]::GetFullPath($LogDir)
if (-not (Test-Path -LiteralPath $LogDir)) {
    $null = New-Item -ItemType Directory -Path $LogDir -Force
}

$runRootDir = Join-Path $LogDir "run-$timestamp"
$null = New-Item -ItemType Directory -Path $runRootDir -Force

$mainLogFile = Join-Path $runRootDir "tong-hop-benchmark-$timestamp.log"
$summaryMdFile = Join-Path $runRootDir "bang-trung-vi-$timestamp.md"
$tempDir = Join-Path $runRootDir "tmp"
$null = New-Item -ItemType Directory -Path $tempDir -Force

function Log-Write([string]$Message, [ConsoleColor]$Color = [ConsoleColor]::Gray, [bool]$NoConsole = $false, [string]$ExtraLogFile = '') {
    if (-not $NoConsole) {
        if ($Color -eq [ConsoleColor]::Gray) {
            Write-Host $Message
        } else {
            Write-Host $Message -ForegroundColor $Color
        }
    }
    [System.IO.File]::AppendAllText($mainLogFile, "$Message`r`n", [System.Text.Encoding]::UTF8)
    if ($ExtraLogFile) {
        [System.IO.File]::AppendAllText($ExtraLogFile, "$Message`r`n", [System.Text.Encoding]::UTF8)
    }
}

Log-Write "================================================================================" -Color Cyan
Log-Write "  FITLIFE HUB — BENCHMARK TỰ ĐỘNG TASK 9 (1 WARMUP + $SoLuotChinhThuc RUNS + .SQLPLAN)" -Color Cyan
Log-Write "  Máy chủ SQL: $ServerInstance | CSDL: $TenCsdl" -Color Cyan
Log-Write "  Thư mục xuất kết quả: $runRootDir" -Color Cyan
Log-Write "================================================================================" -Color Cyan

# ------------------------------------------------------------------------------
# 2. KIỂM TRA MÔI TRƯỜNG & KẾT NỐI SQL SERVER
# ------------------------------------------------------------------------------
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw 'Không tìm thấy tiện ích `sqlcmd` trong PATH.'
}

$candidates = @($ServerInstance, '.', 'DESKTOP-G5KTLFE', 'localhost', '.\SQLEXPRESS', 'localhost\SQLEXPRESS') | Select-Object -Unique
$connectedServer = $null
$connInfo = ""
$checkSql = "SELECT DB_NAME() AS CurrentDb, @@VERSION AS SqlVersion;"
$connTestOut = Join-Path $tempDir "conn_test.txt"

foreach ($cand in $candidates) {
    if (-not $cand) { continue }
    & sqlcmd -S $cand -d $TenCsdl -E -C -b -f 65001 -y 0 -Q $checkSql -o $connTestOut 2>$null
    if ($LASTEXITCODE -eq 0 -and (Test-Path -LiteralPath $connTestOut)) {
        $connectedServer = $cand
        $connInfo = Get-Content -LiteralPath $connTestOut -Raw -Encoding UTF8
        break
    }
}

if (-not $connectedServer) {
    throw "Không thể kết nối tới SQL Server với CSDL '$TenCsdl'. Đã thử: $($candidates -join ', ')."
}

$ServerInstance = $connectedServer
Log-Write "-> Đã kết nối SQL Server qua: $ServerInstance" -Color Green
Log-Write ($connInfo.Trim()) -Color DarkGray

# ------------------------------------------------------------------------------
# 3. HÀM THỰC THI SQL, PARSE THỐNG KÊ & TRÍCH XUẤT .SQLPLAN
# ------------------------------------------------------------------------------
function Execute-SqlScript {
    param(
        [string]$FilePath,
        [string]$StepName,
        [string]$ScenarioLogFile = '',
        [switch]$QuietLog
    )
    $stepOut = Join-Path $tempDir "$($StepName).out"
    # Thêm -I để bật QUOTED_IDENTIFIER ON mặc định trong sqlcmd
    & sqlcmd -S $ServerInstance -d $TenCsdl -E -C -I -b -f 65001 -y 0 -i $FilePath -o $stepOut
    $exitCode = $LASTEXITCODE
    
    $outText = ""
    if (Test-Path -LiteralPath $stepOut) {
        $outText = Get-Content -LiteralPath $stepOut -Raw -Encoding UTF8
        if (-not $QuietLog) {
            [System.IO.File]::AppendAllText($mainLogFile, "`r`n--- [$StepName] ---`r`n$outText`r`n", [System.Text.Encoding]::UTF8)
            if ($ScenarioLogFile) {
                [System.IO.File]::AppendAllText($ScenarioLogFile, "`r`n--- [$StepName] ---`r`n$outText`r`n", [System.Text.Encoding]::UTF8)
            }
        }
    }

    if ($exitCode -ne 0) {
        throw "Lỗi khi chạy $StepName (sqlcmd exit code: $exitCode). Xem chi tiết tại $mainLogFile"
    }

    return $outText
}

function Parse-StatsSection([string[]]$Lines, [string]$StartTag, [string]$EndTag) {
    $in = $false
    $reads = 0L
    $lobReads = 0L
    $cpuTime = 0
    $elapsedTime = 0
    $tableReads = [ordered]@{}
    $mode = ''

    foreach ($line in $Lines) {
        if ($line -match [regex]::Escape($StartTag)) { $in = $true; continue }
        if ($line -match [regex]::Escape($EndTag)) { $in = $false; break }
        if (-not $in) { continue }

        if ($line -match "Table '(?<tbl>[^']+)'.*?logical reads (?<reads>\d+).*?lob logical reads (?<lobs>\d+)") {
            $r = [long]$Matches['reads']
            $lob = [long]$Matches['lobs']
            $tbl = $Matches['tbl']
            $reads += $r
            $lobReads += $lob
            if ($tableReads.Contains($tbl)) { $tableReads[$tbl] += $r } else { $tableReads[$tbl] = $r }
            continue
        }
        elseif ($line -match "Table '(?<tbl>[^']+)'.*?logical reads (?<reads>\d+)") {
            $r = [long]$Matches['reads']
            $tbl = $Matches['tbl']
            $reads += $r
            if ($tableReads.Contains($tbl)) { $tableReads[$tbl] += $r } else { $tableReads[$tbl] = $r }
            continue
        }

        if ($line -match 'SQL Server Execution Times:') { $mode = 'exec'; continue }
        if ($line -match 'SQL Server parse and compile time:') { $mode = 'compile'; continue }
        if ($line -match 'CPU time = (?<cpu>\d+) ms,\s+elapsed time = (?<elapsed>\d+) ms') {
            if ($mode -eq 'exec') {
                $cpuTime += [int]$Matches['cpu']
                $elapsedTime += [int]$Matches['elapsed']
            }
            $mode = ''
            continue
        }
    }

    return [pscustomobject]@{
        LogicalReads  = $reads
        LobReads      = $lobReads
        CpuTimeMs     = $cpuTime
        ElapsedTimeMs = $elapsedTime
        TableReads    = $tableReads
    }
}

function Extract-SqlPlans([string]$RawOutput, [string]$StartTag, [string]$EndTag, [string]$OutFilePath) {
    $pattern = [regex]::Escape($StartTag) + '(?<block>[\s\S]*?)' + [regex]::Escape($EndTag)
    $m = [regex]::Match($RawOutput, $pattern)
    if (-not $m.Success) { return 0 }

    $block = $m.Groups['block'].Value
    $xmlMatches = [regex]::Matches($block, '<ShowPlanXML[\s\S]*?</ShowPlanXML>')
    if ($xmlMatches.Count -eq 0) { return 0 }

    if ($xmlMatches.Count -eq 1) {
        [System.IO.File]::WriteAllText($OutFilePath, $xmlMatches[0].Value, [System.Text.Encoding]::UTF8)
    } else {
        $idx = 1
        foreach ($xm in $xmlMatches) {
            $subPath = $OutFilePath -replace '\.sqlplan$', "_stmt$idx.sqlplan"
            [System.IO.File]::WriteAllText($subPath, $xm.Value, [System.Text.Encoding]::UTF8)
            $idx++
        }
    }
    return $xmlMatches.Count
}

function Get-Median([double[]]$Values) {
    if (-not $Values -or $Values.Count -eq 0) { return 0 }
    $sorted = $Values | Sort-Object
    $n = $sorted.Count
    if ($n % 2 -eq 1) {
        return $sorted[[int][math]::Floor($n / 2)]
    } else {
        return ($sorted[($n / 2) - 1] + $sorted[$n / 2]) / 2.0
    }
}

# ------------------------------------------------------------------------------
# 4. CHUẨN BỊ SCRIPT ĐO STATS IO/TIME VÀ SCRIPT XUẤT XML EXECUTION PLAN
# ------------------------------------------------------------------------------
function Prepare-BenchmarkScript([string]$RelPath, [string]$KbCode, [bool]$ForPlan = $false) {
    $fullPath = Join-Path $repoRoot $RelPath
    if (-not (Test-Path -LiteralPath $fullPath)) {
        throw "Không tìm thấy file nguồn: $RelPath"
    }
    $sql = Get-Content -LiteralPath $fullPath -Raw -Encoding UTF8

    $onCmd  = if ($ForPlan) { "SET STATISTICS XML ON;" } else { "SET STATISTICS IO ON;`r`nSET STATISTICS TIME ON;" }
    $offCmd = if ($ForPlan) { "SET STATISTICS XML OFF;" } else { "SET STATISTICS IO OFF;`r`nSET STATISTICS TIME OFF;" }

    if ($KbCode -eq 'KB4') {
        $sql = $sql -replace '(?im)(--\s*PHẦN 1:\s*TRUY VẤN A[^\r\n]*)', "`$1`r`nPRINT '>>> [START_PHA_A]';`r`n$onCmd"
        $sql = $sql -replace '(?im)(EXEC\s+dbo\.sp_BaoCaoHoaHongThang\s+@Thang\s*=\s*@Thang_A[^\r\n]*;)(\s*GO)', "`$1`r`n$offCmd`r`nPRINT '>>> [END_PHA_A]';`$2"

        $sql = $sql -replace '(?im)(DECLARE\s+@Thang_B\s+INT\s*=\s*10[^\r\n]*;)', "PRINT '>>> [START_PHA_B]';`r`n$onCmd`r`n`$1"
        $sql = $sql -replace '(?im)(EXEC\s+dbo\.sp_BaoCaoHoaHongThang\s+@Thang\s*=\s*@Thang_B[^\r\n]*;)(\s*GO)', "`$1`r`n$offCmd`r`nPRINT '>>> [END_PHA_B]';`$2"
        if ($sql -match '(?im)EXEC\s+dbo\.sp_BaoCaoHoaHongThang\s+@Thang\s*=\s*@Thang_B') {
            $sql = $sql -replace '(?im)(EXEC\s+dbo\.sp_BaoCaoHoaHongThang\s+@Thang\s*=\s*@Thang_B[^\r\n]*;)(\s*GO)', "`$1`r`n$offCmd`r`nPRINT '>>> [END_PHA_B]';`$2"
        } else {
            $sql = $sql -replace '(?im)(;\s*\r?\n)(\s*GO\s*\r?\n\s*--\s*PHẦN 3)', "`$1$offCmd`r`nPRINT '>>> [END_PHA_B]';`r`n`$2"
        }
    }
    elseif ($KbCode -eq 'KB5') {
        $sql = $sql -replace '(?im)(--\s*PHẦN 1:\s*TRUY VẤN A[^\r\n]*)', "`$1`r`nPRINT '>>> [START_PHA_A]';`r`n$onCmd"
        $sql = $sql -replace '(?im)(AND\s*\(CASE\s*WHEN\s*hd\.KenhBan\s*=\s*N''Online''[^\r\n]*=\s*@MaCN_A;)(\s*GO)', "`$1`r`n$offCmd`r`nPRINT '>>> [END_PHA_A]';`$2"

        $sql = $sql -replace '(?im)(SET\s+STATISTICS\s+TIME\s+ON;\s*SET\s+STATISTICS\s+IO\s+ON;)', "PRINT '>>> [START_PHA_B]';`r`n$onCmd"
        $sql = $sql -replace '(?im)(SET\s+STATISTICS\s+TIME\s+OFF;\s*SET\s+STATISTICS\s+IO\s+OFF;)(\s*GO\s*--\s*PHẦN 3)', "$offCmd`r`nPRINT '>>> [END_PHA_B]';`$2"
    }
    elseif ($KbCode -eq 'KB8') {
        $sql = $sql -replace '(?im)(--\s*PHẦN 1:\s*TRUY VẤN A[^\r\n]*)', "`$1`r`nPRINT '>>> [START_PHA_A]';`r`n$onCmd"
        $sql = $sql -replace '(?im)(EXEC\s+dbo\.sp_BaoCaoDoanhThu12ChiNhanh6Thang\s+@NgayChot\s*=\s*@NgayChot_A;)(\s*GO)', "`$1`r`n$offCmd`r`nPRINT '>>> [END_PHA_A]';`$2"

        $sql = $sql -replace '(?im)(DECLARE\s+@NgayChot_B\s+DATE\s*=\s*''2026-10-31'';)', "PRINT '>>> [START_PHA_B]';`r`n$onCmd`r`n`$1"
        $sql = $sql -replace '(?im)(EXEC\s+dbo\.sp_BaoCaoDoanhThu12ChiNhanh6Thang\s+@NgayChot\s*=\s*@NgayChot_B;)(\s*GO)', "`$1`r`n$offCmd`r`nPRINT '>>> [END_PHA_B]';`$2"
    }

    $suffix = if ($ForPlan) { "plan" } else { "stats" }
    $outPath = Join-Path $tempDir "$($KbCode)_$($suffix).sql"
    [System.IO.File]::WriteAllText($outPath, $sql, [System.Text.Encoding]::UTF8)
    return $outPath
}

$scenarios = @(
    @{ Code = 'KB4'; FolderName = 'KB4-hoa-hong'; Name = 'KB4: Báo cáo Hoa hồng tháng'; RelPath = 'sql/06-benchmark/ab-kb4-hoa-hong.sql' },
    @{ Code = 'KB5'; FolderName = 'KB5-lap-day-doanh-thu'; Name = 'KB5: Lấp đầy & Doanh thu CN'; RelPath = 'sql/06-benchmark/ab-kb5-lap-day-doanh-thu.sql' },
    @{ Code = 'KB8'; FolderName = 'KB8-doanh-thu-6-thang'; Name = 'KB8: Doanh thu 12 CN 6 tháng'; RelPath = 'sql/06-benchmark/ab-kb8-bao-cao-6-thang.sql' }
)

$benchmarkSummary = [ordered]@{}

try {
    # ==========================================================================
    # BƯỚC 1: KIỂM TRA TRẠNG THÁI NỀN BAN ĐẦU
    # ==========================================================================
    Log-Write "`r`n[BƯỚC 1/5] Kiểm tra trạng thái Index / Partition ban đầu (task9-my-ab.sql)" -Color Cyan
    $myAbSrc = Join-Path $repoRoot 'sql/02-index/task9-my-ab.sql'
    $myAbSql = Get-Content -LiteralPath $myAbSrc -Raw -Encoding UTF8
    $myAbSql = $myAbSql -replace 'DECLARE\s+@XacNhanCSDL\s+SYSNAME\s*=\s*NULL;', "DECLARE @XacNhanCSDL SYSNAME = N'$TenCsdl';"
    $myAbTestFile = Join-Path $tempDir "task9_my_ab_kiem_tra_pre.sql"
    [System.IO.File]::WriteAllText($myAbTestFile, $myAbSql, [System.Text.Encoding]::UTF8)
    $null = Execute-SqlScript -FilePath $myAbTestFile -StepName "01_pre_check"
    Log-Write "   -> Metadata nền hợp lệ." -Color Green

    # ==========================================================================
    # BƯỚC 2: CHẠY 6 LƯỢT (1 WARMUP + 5 ĐO CHÍNH THỨC) & XUẤT FILE THEO KỊCH BẢN
    # ==========================================================================
    $totalRuns = 1 + $SoLuotChinhThuc
    Log-Write "`r`n[BƯỚC 2/5] Bắt đầu chạy $totalRuns lượt liên tiếp (Lượt 0 = Warm-up, Lượt 1..$SoLuotChinhThuc = Đo chính thức)..." -Color Cyan

    foreach ($sc in $scenarios) {
        $code = $sc.Code
        $kbDir = Join-Path $runRootDir $sc.FolderName
        $kbPlansDir = Join-Path $kbDir "plans"
        $null = New-Item -ItemType Directory -Path $kbDir -Force
        $null = New-Item -ItemType Directory -Path $kbPlansDir -Force

        $kbLogFile = Join-Path $kbDir "$($code)-chi-tiet.log"
        $kbCsvFile = Join-Path $kbDir "$($code)-so-lieu-6-luot.csv"
        [System.IO.File]::WriteAllText($kbCsvFile, "Luot,LoaiLuot,PhaA_LogicalReads,PhaA_LobReads,PhaA_CpuMs,PhaA_ElapsedMs,PhaB_LogicalReads,PhaB_LobReads,PhaB_CpuMs,PhaB_ElapsedMs`r`n", [System.Text.Encoding]::UTF8)

        Log-Write "`r`n--------------------------------------------------------------------------------" -Color DarkCyan -ExtraLogFile $kbLogFile
        Log-Write "  KỊCH BẢN $($sc.Name) | Thư mục: $($sc.FolderName)" -Color Cyan -ExtraLogFile $kbLogFile
        Log-Write "--------------------------------------------------------------------------------" -Color DarkCyan -ExtraLogFile $kbLogFile

        $statsScript = Prepare-BenchmarkScript -RelPath $sc.RelPath -KbCode $code -ForPlan $false
        $planScript  = Prepare-BenchmarkScript -RelPath $sc.RelPath -KbCode $code -ForPlan $true

        $runsA = @()
        $runsB = @()

        for ($r = 0; $r -le $SoLuotChinhThuc; $r++) {
            $runLabel = if ($r -eq 0) { "Warmup (Lượt 0 - Bỏ qua khi tính trung vị)" } else { "Lượt đo chính thức $r/$SoLuotChinhThuc" }
            $runType  = if ($r -eq 0) { "Warmup" } else { "ChinhThuc" }
            $fileTag  = if ($r -eq 0) { "run0_warmup" } else { "run$r" }

            Log-Write "   [$code - $runLabel]" -Color Yellow -ExtraLogFile $kbLogFile

            # 1) Đo IO / TIME
            $outStats = Execute-SqlScript -FilePath $statsScript -StepName "$($code)_$($fileTag)_stats" -ScenarioLogFile $kbLogFile
            $lines = $outStats -split "`r?`n"
            $statA = Parse-StatsSection -Lines $lines -StartTag '>>> [START_PHA_A]' -EndTag '>>> [END_PHA_A]'
            $statB = Parse-StatsSection -Lines $lines -StartTag '>>> [START_PHA_B]' -EndTag '>>> [END_PHA_B]'

            Log-Write ("      Stats Pha A -> Reads: {0:N0} | CPU: {1} ms | Elapsed: {2} ms" -f $statA.LogicalReads, $statA.CpuTimeMs, $statA.ElapsedTimeMs) -Color White -ExtraLogFile $kbLogFile
            Log-Write ("      Stats Pha B -> Reads: {0:N0} | CPU: {1} ms | Elapsed: {2} ms" -f $statB.LogicalReads, $statB.CpuTimeMs, $statB.ElapsedTimeMs) -Color Green -ExtraLogFile $kbLogFile

            # Ghi dòng vào file CSV riêng của kịch bản
            $csvRow = "$r,$runType,$($statA.LogicalReads),$($statA.LobReads),$($statA.CpuTimeMs),$($statA.ElapsedTimeMs),$($statB.LogicalReads),$($statB.LobReads),$($statB.CpuTimeMs),$($statB.ElapsedTimeMs)`r`n"
            [System.IO.File]::AppendAllText($kbCsvFile, $csvRow, [System.Text.Encoding]::UTF8)

            # 2) Xuất Actual Execution Plan (.sqlplan) vào thư mục con plans của từng kịch bản
            $outPlan = Execute-SqlScript -FilePath $planScript -StepName "$($code)_$($fileTag)_plan" -QuietLog
            $planPathA = Join-Path $kbPlansDir "$($code)_$($fileTag)_A.sqlplan"
            $planPathB = Join-Path $kbPlansDir "$($code)_$($fileTag)_B.sqlplan"

            $cntA = Extract-SqlPlans -RawOutput $outPlan -StartTag '>>> [START_PHA_A]' -EndTag '>>> [END_PHA_A]' -OutFilePath $planPathA
            $cntB = Extract-SqlPlans -RawOutput $outPlan -StartTag '>>> [START_PHA_B]' -EndTag '>>> [END_PHA_B]' -OutFilePath $planPathB
            Log-Write "      Plan .sqlplan -> Đã xuất $cntA plan Pha A & $cntB plan Pha B vào $($sc.FolderName)\plans\" -Color DarkGray -ExtraLogFile $kbLogFile

            if ($r -ge 1) {
                $runsA += $statA
                $runsB += $statB
            }
        }

        # Tính trung vị 5 lượt đo chính thức
        $medA = [pscustomobject]@{
            LogicalReads  = [math]::Round((Get-Median ($runsA | ForEach-Object { [double]$_.LogicalReads })), 0)
            LobReads      = [math]::Round((Get-Median ($runsA | ForEach-Object { [double]$_.LobReads })), 0)
            CpuTimeMs     = [math]::Round((Get-Median ($runsA | ForEach-Object { [double]$_.CpuTimeMs })), 1)
            ElapsedTimeMs = [math]::Round((Get-Median ($runsA | ForEach-Object { [double]$_.ElapsedTimeMs })), 1)
        }
        $medB = [pscustomobject]@{
            LogicalReads  = [math]::Round((Get-Median ($runsB | ForEach-Object { [double]$_.LogicalReads })), 0)
            LobReads      = [math]::Round((Get-Median ($runsB | ForEach-Object { [double]$_.LobReads })), 0)
            CpuTimeMs     = [math]::Round((Get-Median ($runsB | ForEach-Object { [double]$_.CpuTimeMs })), 1)
            ElapsedTimeMs = [math]::Round((Get-Median ($runsB | ForEach-Object { [double]$_.ElapsedTimeMs })), 1)
        }

        # Ghi bảng tổng kết riêng cuối file log của từng kịch bản
        Log-Write "`r`n>>> TỔNG KẾT TRUNG VỊ ($SoLuotChinhThuc LƯỢT CHÍNH THỨC) — $($sc.Name):" -Color Cyan -ExtraLogFile $kbLogFile
        Log-Write ("    Pha A (Median): Reads={0:N0} | LOB={1:N0} | CPU={2} ms | Elapsed={3} ms" -f $medA.LogicalReads, $medA.LobReads, $medA.CpuTimeMs, $medA.ElapsedTimeMs) -Color White -ExtraLogFile $kbLogFile
        Log-Write ("    Pha B (Median): Reads={0:N0} | LOB={1:N0} | CPU={2} ms | Elapsed={3} ms" -f $medB.LogicalReads, $medB.LobReads, $medB.CpuTimeMs, $medB.ElapsedTimeMs) -Color Green -ExtraLogFile $kbLogFile

        $benchmarkSummary[$code] = @{
            Name       = $sc.Name
            FolderName = $sc.FolderName
            RunsA      = $runsA
            RunsB      = $runsB
            MedA       = $medA
            MedB       = $medB
        }
    }

    # ==========================================================================
    # BƯỚC 3: KIỂM THỬ ĐỘC LẬP PARTITION (partition-chi-nhanh-theo-thang.sql)
    # ==========================================================================
    if (-not $SkipStandalonePartition) {
        Log-Write "`r`n[BƯỚC 3/5] Kiểm thử độc lập phân vùng theo tháng (partition-chi-nhanh-theo-thang.sql)" -Color Cyan
        $partSrc = Join-Path $repoRoot 'sql/03-partition/partition-chi-nhanh-theo-thang.sql'
        $partSql = Get-Content -LiteralPath $partSrc -Raw -Encoding UTF8
        $partSql = $partSql -replace '(?im)^\s*USE\s+FitLifeHubDB\s*;?', "USE [$TenCsdl];"
        $partSql = "SET ANSI_NULLS ON;`r`nSET QUOTED_IDENTIFIER ON;`r`nGO`r`n" + $partSql
        $partTestFile = Join-Path $tempDir "05_partition_thang_standalone.sql"
        [System.IO.File]::WriteAllText($partTestFile, $partSql, [System.Text.Encoding]::UTF8)
        $null = Execute-SqlScript -FilePath $partTestFile -StepName "05_partition_thang_apply"
        Log-Write "   -> Áp dụng phân vùng độc lập thành công." -Color Green

        Log-Write "   -> Khôi phục bảng HOA_DON về PRIMARY bằng task9-my-ab.sql..." -Color Yellow
        $revertPartSql = $myAbSql -replace 'DECLARE\s+@HanhDong\s+NVARCHAR\(20\)\s*=\s*N''KIEM_TRA'';', "DECLARE @HanhDong NVARCHAR(20) = N'KHOI_PHUC_A';"
        $revertPartSql = $revertPartSql -replace 'DECLARE\s+@GoiB\s+NVARCHAR\(30\)\s*=\s*N''KB8_FULL'';', "DECLARE @GoiB NVARCHAR(30) = N'PARTITION_THANG';"
        $revertPartFile = Join-Path $tempDir "05_partition_revert.sql"
        [System.IO.File]::WriteAllText($revertPartFile, $revertPartSql, [System.Text.Encoding]::UTF8)
        $null = Execute-SqlScript -FilePath $revertPartFile -StepName "05_partition_revert"
        Log-Write "   -> Khôi phục bảng HOA_DON về PRIMARY thành công." -Color Green
    } else {
        Log-Write "`r`n[BƯỚC 3/5] Bỏ qua kiểm thử độc lập phân vùng (-SkipStandalonePartition)." -Color DarkGray
    }

    # ==========================================================================
    # BƯỚC 4: HẬU KIỂM TRẠNG THÁI SẠCH (task9-my-ab.sql — KIEM_TRA)
    # ==========================================================================
    Log-Write "`r`n[BƯỚC 4/5] Kiểm tra đối soát trạng thái hậu kiểm (task9-my-ab.sql)" -Color Cyan
    $null = Execute-SqlScript -FilePath $myAbTestFile -StepName "06_post_check"
    Log-Write "   -> CSDL đã hoàn nguyên 100% về Pha A." -Color Green

} finally {
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# ------------------------------------------------------------------------------
# 5. IN BẢNG CHI TIẾT 5 LƯỢT GỐC & XUẤT FILE MARKDOWN TRUNG VỊ TỔNG HỢP
# ------------------------------------------------------------------------------
Log-Write "`r`n==========================================================================================================" -Color Cyan
Log-Write "  BƯỚC 5/5: BẢNG SỐ ĐO GỐC 5 LƯỢT CHÍNH THỨC (BỎ LƯỢT 0 WARM-UP)" -Color Cyan
Log-Write "==========================================================================================================" -Color Cyan

$mdLines = @(
    "# Kết quả Đo lường Hiệu năng A/B — Phân hệ 4 (Mỹ)",
    "- **Thời điểm chạy:** $timestamp",
    "- **Máy chủ / CSDL:** ``$ServerInstance`` / ``$TenCsdl``",
    "- **Quy trình đo:** 1 lượt Warm-up (Lượt 0) + $SoLuotChinhThuc lượt chính thức lấy Trung vị (Median)",
    "",
    "## Bảng Tổng hợp Trung vị (Median)",
    "| Mã KB | Pha | Median Logical Reads | LOB Reads | Median CPU (ms) | Median Elapsed (ms) | Cải thiện (Trung vị) |",
    "| :--- | :---: | :---: | :---: | :---: | :---: | :--- |"
)

foreach ($kbKey in $benchmarkSummary.Keys) {
    $item = $benchmarkSummary[$kbKey]
    Log-Write "`r`n>>> $kbKey ($($item.Name)):" -Color Yellow
    for ($i = 0; $i -lt $item.RunsA.Count; $i++) {
        $ra = $item.RunsA[$i]
        $rb = $item.RunsB[$i]
        $idx = $i + 1
        Log-Write ("   Lượt {0}: [A] Reads={1:N0}, CPU={2}ms, Elapsed={3}ms  ||  [B] Reads={4:N0}, CPU={5}ms, Elapsed={6}ms" -f `
            $idx, $ra.LogicalReads, $ra.CpuTimeMs, $ra.ElapsedTimeMs, $rb.LogicalReads, $rb.CpuTimeMs, $rb.ElapsedTimeMs) -Color Gray
    }
}

Log-Write "`r`n==========================================================================================================" -Color Cyan
Log-Write "               BẢNG TỔNG HỢP TRUNG VỊ (MEDIAN CỦA $SoLuotChinhThuc LƯỢT) — PHÂN HỆ 4 (MỸ)                  " -Color Cyan
Log-Write "==========================================================================================================" -Color Cyan
Log-Write ("{0,-6} | {1,-4} | {2,14} | {3,10} | {4,13} | {5,17} | {6,-22}" -f "Mã KB", "Pha", "Median Reads", "LOB Reads", "Median CPU(ms)", "Median Elapsed", "Cải thiện (Trung vị)") -Color Yellow
Log-Write "-------+------+----------------+------------+---------------+-------------------+-----------------------" -Color DarkGray

foreach ($kbKey in $benchmarkSummary.Keys) {
    $item = $benchmarkSummary[$kbKey]
    $a = $item.MedA
    $b = $item.MedB

    $readPct = if ($a.LogicalReads -gt 0) { [math]::Round((($a.LogicalReads - $b.LogicalReads) / $a.LogicalReads) * 100, 1) } else { 0 }
    $timePct = if ($a.ElapsedTimeMs -gt 0) { [math]::Round((($a.ElapsedTimeMs - $b.ElapsedTimeMs) / $a.ElapsedTimeMs) * 100, 1) } else { 0 }

    $evalA = "Baseline (chưa tối ưu)"
    $evalB = "Giảm $timePct% Time, $readPct% IO"

    Log-Write ("{0,-6} | {1,-4} | {2,14:N0} | {3,10:N0} | {4,13:N1} | {5,17:N1} | {6,-22}" -f $kbKey, "A", $a.LogicalReads, $a.LobReads, $a.CpuTimeMs, $a.ElapsedTimeMs, $evalA) -Color White
    Log-Write ("{0,-6} | {1,-4} | {2,14:N0} | {3,10:N0} | {4,13:N1} | {5,17:N1} | {6,-22}" -f $kbKey, "B", $b.LogicalReads, $b.LobReads, $b.CpuTimeMs, $b.ElapsedTimeMs, $evalB) -Color Green
    Log-Write "-------+------+----------------+------------+---------------+-------------------+-----------------------" -Color DarkGray

    $mdLines += "| **$kbKey** | A | $($a.LogicalReads.ToString('N0')) | $($a.LobReads.ToString('N0')) | $($a.CpuTimeMs) | $($a.ElapsedTimeMs) | $evalA |"
    $mdLines += "| **$kbKey** | B | $($b.LogicalReads.ToString('N0')) | $($b.LobReads.ToString('N0')) | $($b.CpuTimeMs) | $($b.ElapsedTimeMs) | **$evalB** |"
}

[System.IO.File]::WriteAllLines($summaryMdFile, $mdLines, [System.Text.Encoding]::UTF8)

Log-Write "==========================================================================================================" -Color Cyan
Log-Write "  * Thư mục gốc đợt chạy        : $runRootDir" -Color Yellow
Log-Write "  * File Markdown bảng trung vị : $summaryMdFile" -Color Yellow
Log-Write "  * File log tổng hợp           : $mainLogFile" -Color Yellow
Log-Write "==========================================================================================================" -Color Cyan
