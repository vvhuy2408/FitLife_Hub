<#
Task 9 / Quyên. Đo lượt đầu A/B KB3 (chi tiêu 12 tháng) theo huong-dan-do-chung.md.
Chỉ đọc nên không cần khôi phục dữ liệu giữa các lượt.

Mỗi ca (TOAN_BO = mọi tài khoản như job CN21; MOT_HV = một hội viên như CN12), mỗi bản A/B:
  1 lượt warmup (không tính) + 5 lượt đo qua khung-do-chung.sql bằng sqlcmd,
  rồi 1 lượt riêng lấy Actual Execution Plan (.sqlplan).
Trung vị lấy riêng từng chỉ số (giá trị thứ 3 sau khi sắp 5 lượt).
CPU/elapsed = tổng "SQL Server Execution Times" giữa BEGIN_MEASURE và END_MEASURE
(phạm vi = toàn bộ câu lệnh của file truy vấn); parse/compile ghi riêng.

Trước khi đo phải PASS: scripts\kb3-ab-doi-soat.ps1 trên cùng CSDL và cùng mốc.
Chạy từ gốc repo:
  powershell -NoProfile -ExecutionPolicy Bypass -File scripts\do-task9-kb3.ps1 -TenCsdl <CSDL bộ lớn> -NgayChayUTC 2026-10-31T17:00:00 -MaHV 2720
#>
param(
    [string]$ServerInstance = 'localhost',
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z][A-Za-z0-9_]{0,127}$')][string]$TenCsdl,
    [Parameter(Mandatory)][datetime]$NgayChayUTC,
    [Parameter(Mandatory)][int]$MaHV,
    [string]$OutDir
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) { throw 'Cần sqlcmd trong PATH.' }
$inv = [Globalization.CultureInfo]::InvariantCulture
$ngay = "'" + $NgayChayUTC.ToString('yyyy-MM-ddTHH:mm:ss', $inv) + "'"
$stamp = (Get-Date).ToString('yyyyMMdd-HHmm', $inv)
if (-not $OutDir) { $OutDir = Join-Path $repo "sql/06-benchmark/minh-chung/KB3/lan-dau-$stamp" }
$OutDir = [IO.Path]::GetFullPath($OutDir)
if (Test-Path -LiteralPath $OutDir) { throw "Thư mục $OutDir đã có; dùng thư mục mới để không ghi đè." }
if ($OutDir -match '\s') { throw 'Đường dẫn minh chứng không được có khoảng trắng (khung :r).' }
$null = New-Item -ItemType Directory -Path $OutDir
$khung = (Resolve-Path (Join-Path $repo 'sql/06-benchmark/khung-do-chung.sql')).Path

function Set-Input([string]$Text, [string]$Name, [string]$Value) {
    $re = [regex]::new('(?im)^([ \t]*DECLARE[ \t]+@' + $Name + '[ \t]+(?:INT|DATETIME2\(0\))[ \t]*=[ \t]*)NULL([ \t]*;)')
    if ($re.Matches($Text).Count -ne 1) { throw "Không tìm thấy đúng một dòng DECLARE @$Name = NULL." }
    $re.Replace($Text, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $m.Groups[1].Value + $Value + $m.Groups[2].Value })
}

function New-QueryFile([string]$Ban, [string]$Ca) {
    $src = Join-Path $repo "sql/06-benchmark/kb3-ab-chi-tieu-$Ban.sql"
    $sql = Set-Input (Get-Content -LiteralPath $src -Raw -Encoding UTF8) 'NgayChayUTC' $ngay
    if ($Ca -eq 'MOT_HV') { $sql = Set-Input $sql 'MaHV' ([string]$MaHV) }
    $path = Join-Path $OutDir "KB3_lon_${Ban}_${Ca}_query.sql"
    [IO.File]::WriteAllText($path, $sql, [Text.UTF8Encoding]::new($true))
    return $path
}

function Invoke-Khung([string]$Query, [string]$Tag) {
    $out = Join-Path $OutDir ($Tag + '_messages.txt')
    & sqlcmd -S $ServerInstance -d $TenCsdl -E -C -b -f 65001 -y 0 -i $khung -v "QueryFile=`"$Query`"" "NhanLuot=`"$Tag`"" -o $out
    if ($LASTEXITCODE -ne 0) { throw "Lượt $Tag lỗi (sqlcmd exit $LASTEXITCODE); xem $out. Không đưa vào trung vị." }
    return $out
}

function Read-Stats([string]$Path, [string]$Tag) {
    $lines = Get-Content -LiteralPath $Path -Encoding UTF8
    $in = $false; $mode = ''
    $reads = 0L; $lob = 0L; $cpu = 0; $ela = 0; $cCpu = 0; $cEla = 0; $nExec = 0; $bang = @{}
    foreach ($l in $lines) {
        if ($l -match "BEGIN_MEASURE $Tag") { $in = $true; continue }
        if ($l -match "END_MEASURE $Tag") { $in = $false; break }
        if (-not $in) { continue }
        if ($l -match "Table '([^']+)'\. Scan count \d+, logical reads (\d+).*?lob logical reads (\d+)") {
            $reads += [long]$Matches[2]; $lob += [long]$Matches[3]
            $bang[$Matches[1]] = [long]$bang[$Matches[1]] + [long]$Matches[2]
            continue
        }
        if ($l -match 'SQL Server Execution Times') { $mode = 'exec'; continue }
        if ($l -match 'SQL Server parse and compile time') { $mode = 'compile'; continue }
        if ($l -match 'CPU time = (\d+) ms,\s+elapsed time = (\d+) ms') {
            if ($mode -eq 'exec') { $cpu += [int]$Matches[1]; $ela += [int]$Matches[2]; $nExec++ }
            elseif ($mode -eq 'compile') { $cCpu += [int]$Matches[1]; $cEla += [int]$Matches[2] }
            $mode = ''
        }
    }
    if ($nExec -eq 0 -or $bang.Count -eq 0) { throw "Không đọc được STATISTICS IO/TIME trong $Path." }
    [pscustomobject]@{
        Luot = $Tag; LogicalReads = $reads; LobLogicalReads = $lob; CPU_ms = $cpu; Elapsed_ms = $ela
        Compile_CPU_ms = $cCpu; Compile_Elapsed_ms = $cEla
        ReadsTheoBang = (($bang.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join '; ')
    }
}

function Save-ActualPlan([string]$Query, [string]$Path) {
    $sql = Get-Content -LiteralPath $Query -Raw -Encoding UTF8
    $cn = [System.Data.SqlClient.SqlConnection]::new(
        "Server=$ServerInstance;Database=$TenCsdl;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Pooling=False")
    $cn.Open()
    try {
        $cmd = $cn.CreateCommand(); $cmd.CommandTimeout = 600
        $cmd.CommandText = "SET ARITHABORT ON; SET STATISTICS XML ON;`n" + $sql
        $rd = $cmd.ExecuteReader()
        $best = ''
        do {
            if ($rd.FieldCount -eq 1 -and $rd.GetName(0) -like '*Showplan*') {
                while ($rd.Read()) { $x = $rd.GetString(0); if ($x.Length -gt $best.Length -and $x -match 'HANG_HOI_VIEN') { $best = $x } }
            } else { while ($rd.Read()) { } }
        } while ($rd.NextResult())
        $rd.Close()
        if (-not $best) { throw 'Không nhận được Actual Plan của câu SELECT.' }
        [IO.File]::WriteAllText($Path, $best, [Text.UTF8Encoding]::new($false))
    } finally { $cn.Dispose() }
}

function Median([object[]]$Rows, [string]$Col) { ($Rows | ForEach-Object { [double]$_.$Col } | Sort-Object)[2] }

# Môi trường, chạy ngoài phần đo
& sqlcmd -S $ServerInstance -d $TenCsdl -E -C -b -f 65001 -y 0 -i (Join-Path $repo 'sql/06-benchmark/ghi-moi-truong.sql') -o (Join-Path $OutDir 'KB3_lon_environment.txt')
if ($LASTEXITCODE -ne 0) { throw 'Không ghi được môi trường.' }

$ketQua = [ordered]@{}
foreach ($ca in 'TOAN_BO', 'MOT_HV') {
    $tomTat = @{}
    foreach ($ban in 'A', 'B') {
        $q = New-QueryFile $ban $ca
        Write-Host "KB3 $ca $ban : warmup"
        $null = Invoke-Khung $q "KB3_lon_${ban}_${ca}_warmup"
        $luot = foreach ($i in 1..5) {
            $tag = "KB3_lon_${ban}_${ca}_run0$i"
            Write-Host "KB3 $ca $ban : run0$i"
            Read-Stats (Invoke-Khung $q $tag) $tag
        }
        Write-Host "KB3 $ca $ban : Actual Plan"
        Save-ActualPlan $q (Join-Path $OutDir "KB3_lon_${ban}_${ca}_plan.sqlplan")
        $tomTat[$ban] = [pscustomobject]@{
            Ban = $ban; QueryHash = (Get-FileHash $q -Algorithm SHA256).Hash; Luot = @($luot)
            TV_LogicalReads = Median $luot 'LogicalReads'; TV_LobLogicalReads = Median $luot 'LobLogicalReads'
            TV_CPU_ms = Median $luot 'CPU_ms'; TV_Elapsed_ms = Median $luot 'Elapsed_ms'
        }
    }
    $ketQua[$ca] = $tomTat
}

$md = [Text.StringBuilder]::new()
$null = $md.AppendLine("# KB3 lượt đo đầu — $TenCsdl")
$null = $md.AppendLine('')
$null = $md.AppendLine("Mốc xét hạng UTC $($ngay.Trim("'")); MaHV ca MOT_HV = $MaHV; 1 warmup + 5 lượt mỗi bản, warm cache, sqlcmd. A cộng HOA_DON 12 tháng; B đọc CHI_TIEU_THANG_HOI_VIEN.")
foreach ($ca in $ketQua.Keys) {
    $a = $ketQua[$ca]['A']; $b = $ketQua[$ca]['B']
    $null = $md.AppendLine(''); $null = $md.AppendLine("## $ca"); $null = $md.AppendLine('')
    $null = $md.AppendLine('| Chỉ số (trung vị 5 lượt) | A | B | Giảm % |')
    $null = $md.AppendLine('| --- | ---: | ---: | ---: |')
    foreach ($c in 'LogicalReads', 'LobLogicalReads', 'CPU_ms', 'Elapsed_ms') {
        $va = $a."TV_$c"; $vb = $b."TV_$c"
        $pct = if ($va -eq 0) { 'n/a' } else { ([math]::Round(100 * ($va - $vb) / $va, 2)).ToString($inv) }
        $null = $md.AppendLine("| $c | $va | $vb | $pct |")
    }
    $null = $md.AppendLine(''); $null = $md.AppendLine('| Lượt | Logical reads | CPU ms | Elapsed ms | Compile CPU/elapsed ms | Reads theo bảng |')
    $null = $md.AppendLine('| --- | ---: | ---: | ---: | ---: | --- |')
    foreach ($r in @($a.Luot) + @($b.Luot)) {
        $null = $md.AppendLine("| $($r.Luot) | $($r.LogicalReads) | $($r.CPU_ms) | $($r.Elapsed_ms) | $($r.Compile_CPU_ms)/$($r.Compile_Elapsed_ms) | $($r.ReadsTheoBang) |")
    }
}
[IO.File]::WriteAllText((Join-Path $OutDir 'KB3_lon_tong-hop.md'), $md.ToString(), [Text.UTF8Encoding]::new($true))
[ordered]@{ CSDL = $TenCsdl; NgayChayUTC = $ngay.Trim("'"); MaHV = $MaHV; KetQua = $ketQua } |
    ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $OutDir 'KB3_lon_ket-qua.json') -Encoding UTF8

Write-Host ''
Write-Host $md.ToString()
Write-Host "Minh chứng: $OutDir"
Write-Host 'Xóa *_messages.txt của ca TOAN_BO trước khi commit nếu quá lớn (có 80.000 dòng kết quả); giữ tong-hop.md, ket-qua.json, .sqlplan, query.sql, environment.txt.'
