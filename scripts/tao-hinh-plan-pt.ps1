<# Dựng hình trích Actual Plan KB2/KB6 từ XML đã lưu; không kết nối SQL. #>
param(
    [ValidatePattern('^task9-pt_[0-9]{8}_[0-9]{6}_[0-9a-f]{8}$')]
    [string]$MaPhepDo='task9-pt_20261129_232156_bd6b87ba',
    [string]$ThuMucMinhChung='minh-chung/task9-pt/chot-20261129',
    [string]$ThuMucAnh='docs/bao-cao/images/task9-vy/chot-20261129'
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$run = $MaPhepDo
$evidenceRoot = [IO.Path]::GetFullPath((Join-Path $repo $ThuMucMinhChung))
$manifest=Get-Content -LiteralPath (Join-Path $evidenceRoot "task9-pt/$run/manifest.json") -Raw -Encoding UTF8|ConvertFrom-Json
if($manifest.TrangThai -ne 'Dat' -or -not $manifest.DaThuSoDoChinhThuc){throw 'Chỉ dựng hình từ lượt đo chính thức đạt.'}
$ngayDo=([datetime]::ParseExact($manifest.NgayVN,'yyyy-MM-dd',$null)).ToString('dd/MM/yyyy')
$output = [IO.Path]::GetFullPath((Join-Path $repo $ThuMucAnh))
$null = New-Item -ItemType Directory -Path $output -Force
function Escape([string]$value) { [Security.SecurityElement]::Escape($value) }
function Read-Operator([string]$kb, [string]$variant, [int]$planNumber) {
    $relative = '{0}/{1}/{2}/actual-plan_plan{3:00}.sqlplan' -f $kb,$run,$variant,$planNumber
    $plan = [xml](Get-Content -LiteralPath (Join-Path $evidenceRoot $relative) -Raw -Encoding UTF8)
    $ns = [Xml.XmlNamespaceManager]::new($plan.NameTable)
    $ns.AddNamespace('p','http://schemas.microsoft.com/sqlserver/2004/07/showplan')
    $nodes = $plan.SelectNodes("//p:RelOp[p:IndexScan/p:Object[@Table='[LICH_HEN_PT]']]",$ns)
    if ($nodes.Count -ne 1) { throw "Cần đúng một operator đọc lịch trong $relative." }
    $node=$nodes[0]
    $threads = @($node.SelectNodes('p:RunTimeInformation/p:RunTimeCountersPerThread',$ns))
    if (-not $threads.Count) { throw "Thiếu bộ đếm thực thi: $relative" }
    $rows = 0L; $reads = 0L; $rowsRead = 0L; $hasRowsRead = $false
    foreach ($thread in $threads) {
        $rows += [long]$thread.GetAttribute('ActualRows')
        $reads += [long]$thread.GetAttribute('ActualLogicalReads')
        if ($thread.HasAttribute('ActualRowsRead')) {
            $hasRowsRead = $true
            $rowsRead += [long]$thread.GetAttribute('ActualRowsRead')
        }
    }
    [pscustomobject]@{
        Variant=$variant; Operator=$node.PhysicalOp; Node=$node.NodeId
        Index=$node.IndexScan.Object.Index; Rows=$rows; Reads=$reads
        RowsRead=$(if($hasRowsRead){$rowsRead.ToString('N0',[cultureinfo]'vi-VN')}else{'không có thuộc tính trong XML'})
        Source=$relative
    }
}
function Write-Figure([string]$kb,[string]$subtitle,$a,$b) {
    $cards = foreach ($item in @($a,$b)) {
        $x = if ($item.Variant -eq 'A') { 24 } else { 592 }
        $accent = if ($item.Variant -eq 'A') { '#9a3412' } else { '#047857' }
        $rows = $item.Rows.ToString('N0',[cultureinfo]'vi-VN')
        $reads = $item.Reads.ToString('N0',[cultureinfo]'vi-VN')
        @"
  <g transform="translate($x 112)">
    <rect width="544" height="276" rx="14" fill="#ffffff" stroke="#cbd5e1"/>
    <text x="24" y="38" class="variant" fill="$accent">Bản $($item.Variant) · Node $($item.Node)</text>
    <text x="24" y="76" class="operation">$(Escape $item.Operator)</text>
    <text x="24" y="106" class="index">$(Escape $item.Index)</text>
    <line x1="24" y1="126" x2="520" y2="126" stroke="#e2e8f0"/>
    <text x="24" y="160" class="metric">ActualRowsRead: $(Escape $item.RowsRead)</text>
    <text x="24" y="194" class="metric">ActualRows: $rows</text>
    <text x="24" y="228" class="metric">ActualLogicalReads: $reads</text>
    <text x="24" y="256" class="small">Đơn vị: dòng; logical reads: trang 8 KB</text>
  </g>
"@
    }
    $svg = @"
<svg xmlns="http://www.w3.org/2000/svg" width="1160" height="476" viewBox="0 0 1160 476" role="img" aria-labelledby="title desc">
  <title id="title">$kb — trích operator truy cập LICH_HEN_PT trong Actual Plan A/B</title>
  <desc id="desc">Hình dựng từ bộ đếm XML của lượt đo ngày $ngayDo. Không phải ảnh SSMS hoặc toàn bộ cây plan.</desc>
  <style>text{font-family:Arial,'Segoe UI',sans-serif;fill:#0f172a}.heading{font-size:25px;font-weight:700}.subtitle{font-size:17px;fill:#475569}.variant{font-size:19px;font-weight:700}.operation{font-size:23px;font-weight:700}.index{font-family:Consolas,monospace;font-size:17px}.metric{font-size:19px}.small{font-size:14px;fill:#64748b}.foot{font-size:15px;fill:#475569}</style>
  <rect width="1160" height="476" fill="#f8fafc"/>
  <text x="24" y="40" class="heading">$kb · Actual Plan: truy cập LICH_HEN_PT trước/sau</text>
  <text x="24" y="76" class="subtitle">$(Escape $subtitle)</text>
$($cards -join "`n")
  <text x="24" y="420" class="foot">Nguồn: $run · $ngayDo</text>
  <text x="24" y="450" class="foot">Chỉ số thuộc operator được trích; trung vị toàn thủ tục được trình bày riêng trong bảng thực nghiệm.</text>
</svg>
"@
    $name = $kb.ToLowerInvariant() + '-ab-plan.svg'
    [IO.File]::WriteAllText((Join-Path $output $name),$svg,[Text.UTF8Encoding]::new($false))
    $null = [xml]$svg
    Write-Output "Đã tạo và kiểm tra XML: $output/$name"
}
Write-Figure 'KB2' 'Đếm lịch giữ chỗ của đăng ký thử; statement 3, plan03 của mỗi bản.' (Read-Operator 'KB2' 'A' 3) (Read-Operator 'KB2' 'B' 3)
Write-Figure 'KB6' 'Lịch theo PT/ngày của lượt đo; statement 2, plan02 của mỗi bản.' (Read-Operator 'KB6' 'A' 2) (Read-Operator 'KB6' 'B' 2)
