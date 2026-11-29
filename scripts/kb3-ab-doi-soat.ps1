<#
KB3 / Quyên. Đối soát A/B chi tiêu 12 tháng trước khi đo (Task 7 bước 9, bàn giao Task 9).
Chạy kb3-ab-chi-tieu-A.sql và kb3-ab-chi-tieu-B.sql với cùng tham số, so từng dòng
(MaTK, MaHV, ChiTieu12T, MaHangTinh) theo thứ tự MaTK. Chỉ đọc, không đổi dữ liệu.

Hai ca:
  1. TOAN_BO : mọi tài khoản Loyalty (giống job CN21).
  2. MOT_HV  : một hội viên (CN12). Mặc định lấy hội viên có nhiều hóa đơn nhất trong cửa sổ.

Chạy từ gốc repo:
  powershell -NoProfile -ExecutionPolicy Bypass -File scripts\kb3-ab-doi-soat.ps1 -TenCsdl FitLife_Task7_Chot -NgayChayUTC 2026-11-19T17:00:00
  powershell -NoProfile -ExecutionPolicy Bypass -File scripts\kb3-ab-doi-soat.ps1 -TenCsdl <CSDL bộ lớn> -NgayChayUTC 2026-10-31T17:00:00 -MaHV 2720
Thoát với lỗi nếu A và B lệch.
#>
param(
    [string]$ServerInstance = 'localhost',
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z][A-Za-z0-9_]{0,127}$')][string]$TenCsdl,
    [Parameter(Mandatory)][datetime]$NgayChayUTC,
    [int]$MaHV = 0,
    [string]$OutFile
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$fileA = 'sql/06-benchmark/kb3-ab-chi-tieu-A.sql'
$fileB = 'sql/06-benchmark/kb3-ab-chi-tieu-B.sql'
$inv = [Globalization.CultureInfo]::InvariantCulture
$ngay = "'" + $NgayChayUTC.ToString('yyyy-MM-ddTHH:mm:ss', $inv) + "'"

$db = [System.Data.SqlClient.SqlConnection]::new(
    "Server=$ServerInstance;Database=$TenCsdl;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5;Pooling=False")

function Invoke-Sql([string]$Text) {
    $cmd = $db.CreateCommand()
    $cmd.CommandText = $Text
    $cmd.CommandTimeout = 600
    $adapter = [System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    try { $t = [System.Data.DataTable]::new(); $null = $adapter.Fill($t); return ,$t }
    finally { $adapter.Dispose(); $cmd.Dispose() }
}

function Set-Input([string]$Text, [string]$Name, [string]$Value) {
    $pattern = '(?im)^([ \t]*DECLARE[ \t]+@' + $Name + '[ \t]+(?:INT|DATETIME2\(0\))[ \t]*=[ \t]*)NULL([ \t]*;)'
    $re = [regex]::new($pattern)
    if ($re.Matches($Text).Count -ne 1) { throw "Không tìm thấy đúng một dòng DECLARE @$Name = NULL." }
    $re.Replace($Text, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $m.Groups[1].Value + $Value + $m.Groups[2].Value })
}

function Run-Ab([string]$Path, [string]$MaHVValue) {
    $sql = Get-Content -LiteralPath (Join-Path $repo $Path) -Raw -Encoding UTF8
    $sql = Set-Input $sql 'NgayChayUTC' $ngay
    if ($MaHVValue) { $sql = Set-Input $sql 'MaHV' $MaHVValue }
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $t = Invoke-Sql $sql
    $sw.Stop()
    return [pscustomobject]@{ Bang = $t; Ms = $sw.ElapsedMilliseconds }
}

function Compare-Ab([string]$Ca, [string]$MaHVValue) {
    $a = Run-Ab $fileA $MaHVValue
    $b = Run-Ab $fileB $MaHVValue
    $cols = 'MaTK', 'MaHV', 'ChiTieu12T', 'MaHangTinh'
    $lech = [System.Collections.Generic.List[object]]::new()
    $n = [Math]::Max($a.Bang.Rows.Count, $b.Bang.Rows.Count)
    for ($i = 0; $i -lt $n; $i++) {
        $ra = if ($i -lt $a.Bang.Rows.Count) { $a.Bang.Rows[$i] } else { $null }
        $rb = if ($i -lt $b.Bang.Rows.Count) { $b.Bang.Rows[$i] } else { $null }
        $khac = (-not $ra) -or (-not $rb)
        if (-not $khac) { foreach ($c in $cols) { if ($ra[$c] -ne $rb[$c]) { $khac = $true } } }
        if ($khac) {
            $lech.Add([pscustomobject]@{
                Dong = $i + 1
                MaTK_A = if ($ra) { $ra.MaTK } else { $null }; MaTK_B = if ($rb) { $rb.MaTK } else { $null }
                MaHV_A = if ($ra) { $ra.MaHV } else { $null }; MaHV_B = if ($rb) { $rb.MaHV } else { $null }
                ChiTieu_A = if ($ra) { $ra.ChiTieu12T } else { $null }; ChiTieu_B = if ($rb) { $rb.ChiTieu12T } else { $null }
                Hang_A = if ($ra) { $ra.HangTinh } else { $null }; Hang_B = if ($rb) { $rb.HangTinh } else { $null }
            })
        }
    }
    $phanBo = ($a.Bang.Rows | Group-Object HangTinh | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ', '
    [pscustomobject]@{
        Ca = $Ca; MaHV = if ($MaHVValue) { [int]$MaHVValue } else { $null }
        SoDongA = $a.Bang.Rows.Count; SoDongB = $b.Bang.Rows.Count; SoDongLech = $lech.Count
        PhanBoHang = $phanBo; MsA_ThamKhao = $a.Ms; MsB_ThamKhao = $b.Ms
        KetQua = if ($lech.Count -eq 0 -and $a.Bang.Rows.Count -gt 0) { 'PASS' } else { 'FAIL' }
        Lech = $lech
    }
}

$db.Open()
try {
    $moiTruong = (Invoke-Sql @"
SELECT DB_NAME() AS CSDL, CAST(SERVERPROPERTY('ProductVersion') AS NVARCHAR(50)) AS PhienBan,
       (SELECT COUNT(*) FROM dbo.HOA_DON) AS SoHoaDon,
       (SELECT COUNT(*) FROM dbo.CHI_TIEU_THANG_HOI_VIEN) AS SoDongChiTieuThang,
       (SELECT COUNT(*) FROM dbo.TAI_KHOAN_LOYALTY) AS SoTaiKhoan
"@).Rows[0]

    if ($MaHV -le 0) {
        $ngayVN = $NgayChayUTC.AddHours(7)
        $thangCuoi = [datetime]::new($ngayVN.Year, $ngayVN.Month, 1)
        $tu = $thangCuoi.AddMonths(-11).AddHours(-7).ToString('yyyy-MM-ddTHH:mm:ss', $inv)
        $den = $thangCuoi.AddMonths(1).AddHours(-7).ToString('yyyy-MM-ddTHH:mm:ss', $inv)
        $mau = Invoke-Sql @"
SELECT TOP (1) hd.MaHV FROM dbo.HOA_DON hd JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = hd.MaHV
WHERE hd.NgayLap >= '$tu' AND hd.NgayLap < '$den'
GROUP BY hd.MaHV ORDER BY COUNT(*) DESC, hd.MaHV;
"@
        if ($mau.Rows.Count -eq 0) { throw 'Không có hóa đơn hội viên trong cửa sổ 12 tháng; kiểm tra @NgayChayUTC.' }
        $MaHV = $mau.Rows[0].MaHV
    }

    $ketQua = @(
        Compare-Ab 'TOAN_BO' $null
        Compare-Ab 'MOT_HV' ([string]$MaHV)
    )

    Write-Host "CSDL $($moiTruong.CSDL), SQL Server $($moiTruong.PhienBan); HOA_DON $($moiTruong.SoHoaDon), CHI_TIEU_THANG $($moiTruong.SoDongChiTieuThang), tài khoản $($moiTruong.SoTaiKhoan)"
    Write-Host "Mốc xét hạng UTC: $($ngay.Trim("'"))"
    $ketQua | Select-Object Ca, MaHV, SoDongA, SoDongB, SoDongLech, PhanBoHang, KetQua | Format-Table -AutoSize | Out-Host
    foreach ($k in $ketQua | Where-Object { $_.SoDongLech -gt 0 }) {
        Write-Host "Ca $($k.Ca): 20 dòng lệch đầu tiên"
        $k.Lech | Select-Object -First 20 | Format-Table -AutoSize | Out-Host
    }
    Write-Host 'Thời gian ms ở trên chỉ để tham khảo, không phải số đo; đo bằng khung-do-chung.sql.'

    if ($OutFile) {
        [ordered]@{
            ThoiDiemChayVN = (Get-Date).ToUniversalTime().AddHours(7).ToString('yyyy-MM-ddTHH:mm:ss', $inv)
            MoiTruong = [ordered]@{ CSDL = $moiTruong.CSDL; PhienBan = $moiTruong.PhienBan; SoHoaDon = $moiTruong.SoHoaDon
                                    SoDongChiTieuThang = $moiTruong.SoDongChiTieuThang; SoTaiKhoan = $moiTruong.SoTaiKhoan }
            NgayChayUTC = $ngay.Trim("'")
            HashA = (Get-FileHash (Join-Path $repo $fileA) -Algorithm SHA256).Hash
            HashB = (Get-FileHash (Join-Path $repo $fileB) -Algorithm SHA256).Hash
            KetQua = @($ketQua | Select-Object Ca, MaHV, SoDongA, SoDongB, SoDongLech, PhanBoHang, KetQua,
                                               @{n='Lech20';e={@($_.Lech | Select-Object -First 20)}})
        } | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $OutFile -Encoding UTF8
        Write-Host "Đã ghi $OutFile"
    }

    if ($ketQua | Where-Object KetQua -ne 'PASS') { throw 'A/B KB3 lệch; chưa được đo.' }
    Write-Host 'SUCCESS: A và B trùng từng dòng ở cả hai ca.'
} finally {
    $db.Dispose()
}
