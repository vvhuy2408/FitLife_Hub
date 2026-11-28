<# Task 9 — Quyên: ghép bộ dữ liệu chung (bộ lớn) từ CSDL trống và đối soát.
Thứ tự: Final.sql → thủ tục/trigger → Mỹ (chi nhánh, nhân sự) → Huy bước 1 (hội viên, yêu cầu hóa đơn)
→ Quyên (hóa đơn, voucher, Loyalty, kho) → Huy bước 2–3 (đăng ký/thẻ, check-in) → ánh xạ + Vỹ Ghep (PT/InBody)
→ đối soát Huy, Quyên, DBCC, gọi lại job xét hạng.
Luôn tạo CSDL mới; không ghi vào CSDL có sẵn, không tắt CHECK/FK/trigger, không thêm index tối ưu.
Chạy tại gốc repo: powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tao-task9-chung.ps1 -QuyMo Nho
#>
param(
    [string]$ServerInstance = 'localhost',
    [ValidateSet('Nho','Lon')][string]$QuyMo = 'Nho',
    [string]$TenCsdl = '',
    [switch]$BoQuaPT,
    [string]$OutputDirectory = ''
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
# v2 (27/11/2026): tên sản phẩm, vé Spa, ưu đãi của bộ sinh Quyên như dữ liệu thật (task9-quyen-v3).
$PhienBan = 'task9-chung-v2'
if (-not $TenCsdl) { $TenCsdl = 'FitLife_Task9_Chung_' + $QuyMo + '_' + [guid]::NewGuid().ToString('N').Substring(0, 12) }
if ($TenCsdl -notmatch '^[A-Za-z][A-Za-z0-9_]{0,127}$' -or $TenCsdl -in @('master','model','msdb','tempdb')) { throw 'Tên CSDL không hợp lệ.' }
if (-not $OutputDirectory) { $OutputDirectory = Join-Path $repo ('data-gen/output/task9-chung/' + $TenCsdl) }
$OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
if (Test-Path -LiteralPath $OutputDirectory) { throw 'OutputDirectory đã tồn tại; dùng thư mục mới để không ghi đè minh chứng.' }
$null = New-Item -ItemType Directory -Path $OutputDirectory

# ---------- Cấu hình hai quy mô ----------
if ($QuyMo -eq 'Lon') {
    $cheDoMy = 'BoLon'
    $huy = @{ SoHoiVien = 80000; SoHoatDong = 36000; SoDangKy = 200000; LuotMoiNgay = 18000; TuNgay = "'20260801'"; DenNgay = "'20261101'"; Seed = 20261105; MaCNHoSo = 1 }
    $quyen = @{ TuNgay = "'20241101'"; DenNgay = "'20261101'"; BanLeMoiNgay = 650; SpaMoiNgay = 180; TyLeVangLai = 8; BuocDiemDoi = 5000; Seed = 20261123 }
    $vy = @{ TuNgay = '2026-05-02'; DenNgay = '2026-10-31'; NgayChot = '2026-11-01'; SoBuoiMoiNgay = 600; SoLichHuyMoiNgay = 60; SoLichCho = 384 }
} else {
    $cheDoMy = 'ThuNho'
    $huy = @{ SoHoiVien = 120; SoHoatDong = 72; SoDangKy = 300; LuotMoiNgay = 600; TuNgay = "'20261025'"; DenNgay = "'20261101'"; Seed = 20261105; MaCNHoSo = 1 }
    $quyen = @{ TuNgay = "'20241101'"; DenNgay = "'20261101'"; BanLeMoiNgay = 20; SpaMoiNgay = 6; TyLeVangLai = 8; BuocDiemDoi = 2000; Seed = 20261123 }
    $vy = @{ TuNgay = '2026-05-02'; DenNgay = '2026-10-31'; NgayChot = '2026-11-01'; SoBuoiMoiNgay = 1; SoLichHuyMoiNgay = 0; SoLichCho = 7 }
}
$ptDen = ([datetime]$vy.NgayChot).AddDays(29).ToString('yyyyMMdd')
$anhXaPT = @{ TuNgayPT = "'" + ([datetime]$vy.TuNgay).ToString('yyyyMMdd') + "'"; DenNgayPT = "'" + $ptDen + "'" }

$report = [ordered]@{ PhienBan = $PhienBan; Status = 'RUNNING'; QuyMo = $QuyMo; TenCsdl = $TenCsdl; ServerInstance = $ServerInstance;
    StartedUTC = [datetime]::UtcNow.ToString('o'); PowerShell = $PSVersionTable.PSVersion.ToString();
    CauHinh = [ordered]@{ My = $cheDoMy; Huy = $huy; Quyen = $quyen; Vy = $vy; AnhXaPT = $anhXaPT };
    Buoc = [Collections.Generic.List[object]]::new(); KiemTra = [Collections.Generic.List[object]]::new();
    CaiDatLoi = [Collections.Generic.List[object]]::new(); Nguon = [Collections.Generic.List[object]]::new() }

function Note([string]$m) { Write-Host ('[' + (Get-Date).ToString('HH:mm:ss') + '] ' + $m) }
function ReadRepo([string]$rel) { Get-Content -LiteralPath (Join-Path $repo $rel) -Raw -Encoding UTF8 }
function ContentHash([string]$rel) {
    $bytes = [IO.File]::ReadAllBytes((Join-Path $repo $rel))
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $bytes = $bytes[3..($bytes.Length - 1)] }
    $text = [Text.Encoding]::UTF8.GetString($bytes).Replace("`r`n", "`n")
    $sha = [Security.Cryptography.SHA256]::Create()
    try { -join ($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($text)) | ForEach-Object { $_.ToString('x2') }) } finally { $sha.Dispose() }
}
function AddSource([string]$rel) {
    if (-not ($report.Nguon | Where-Object { $_.Path -eq $rel })) {
        $report.Nguon.Add([pscustomobject]@{ Path = $rel; SHA256 = (Get-FileHash -LiteralPath (Join-Path $repo $rel) -Algorithm SHA256).Hash; SHA256NoiDung = (ContentHash $rel) })
    }
}
function Connect([string]$db) {
    $b = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $b['Data Source'] = $ServerInstance; $b['Initial Catalog'] = $db; $b['Integrated Security'] = $true
    $b['Encrypt'] = $true; $b['TrustServerCertificate'] = $true; $b['Connect Timeout'] = 15; $b['Pooling'] = $false
    $c = [System.Data.SqlClient.SqlConnection]::new($b.ConnectionString)
    $c.add_InfoMessage({ param($s, $e) foreach ($line in ($e.Message -split "`n")) { if ($line.Trim()) { Write-Host ('    ' + $line.TrimEnd()) } } })
    $c.Open(); return $c
}
function Query($conn, [string]$sql) {
    $cmd = $conn.CreateCommand(); $cmd.CommandText = $sql; $cmd.CommandTimeout = 0
    $adapter = [System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    try { $ds = [System.Data.DataSet]::new(); $null = $adapter.Fill($ds); return ,$ds } finally { $adapter.Dispose(); $cmd.Dispose() }
}
function Rows($ds, [int]$i = 0) {
    if ($ds.Tables.Count -le $i) { return @() }
    $t = $ds.Tables[$i]
    return @(foreach ($r in $t.Rows) {
        $o = [ordered]@{}
        foreach ($col in $t.Columns) { $v = $r[$col.ColumnName]; $o[$col.ColumnName] = if ($v -is [DBNull]) { $null } elseif ($v -is [datetime]) { $v.ToString('yyyy-MM-ddTHH:mm:ss') } else { $v } }
        [pscustomobject]$o
    })
}
function SaveJson([string]$name, $obj) { ConvertTo-Json -InputObject $obj -Depth 8 | Set-Content -LiteralPath (Join-Path $OutputDirectory $name) -Encoding UTF8 }
function Prepare([string]$rel, [hashtable]$params) {
    AddSource $rel
    $sql = ReadRepo $rel
    $sql = [regex]::Replace($sql, '(?im)^\s*USE\s+FitLifeHubDB\s*;?\s*$', '')
    if ($params) {
        foreach ($key in $params.Keys) {
            $pattern = '(?im)(DECLARE\s+@' + [regex]::Escape($key) + '\s+(?:INT|SYSNAME|DATE)\s*=\s*)NULL(\s*;)'
            $value = [string]$params[$key]
            if (-not [regex]::IsMatch($sql, $pattern)) { throw "Không thấy tham số @$key trong $rel" }
            $sql = [regex]::Replace($sql, $pattern, [Text.RegularExpressions.MatchEvaluator] { param($m) $m.Groups[1].Value + $value + $m.Groups[2].Value })
        }
    }
    if ($sql -match '(?im)^\s*(USE\b|(CREATE|ALTER|DROP)\s+DATABASE\b|:r\b|:setvar\b|:on\b)') { throw "File còn lệnh đổi CSDL/SQLCMD: $rel" }
    return $sql
}
function RunSql($conn, [string]$sql) {
    $last = $null
    foreach ($batch in [regex]::Split($sql, '(?im)^[ \t]*GO[ \t]*\r?$')) { if ($batch.Trim()) { $last = Query $conn $batch } }
    return ,$last
}
function Step([string]$name, [scriptblock]$body) {
    Note "BƯỚC: $name"
    $t0 = [datetime]::UtcNow
    $result = & $body
    $sec = [math]::Round(([datetime]::UtcNow - $t0).TotalSeconds, 1)
    $report.Buoc.Add([pscustomobject]@{ Buoc = $name; GiayChay = $sec; Ghi = 'Thời gian nạp, không phải số đo hiệu năng' })
    Note "XONG: $name ($sec s)"
    return $result
}
function Check([string]$nguon, $rows) {
    foreach ($r in $rows) {
        $ok = ([int64]$r.SoLoi -eq 0)
        $report.KiemTra.Add([pscustomobject]@{ Nguon = $nguon; TieuChi = $r.TieuChi; SoLoi = [int64]$r.SoLoi; Dat = $ok })
        Write-Host ('  ' + $(if ($ok) { 'PASS' } else { 'FAIL' }) + " [$nguon] " + $r.TieuChi + ' — SoLoi=' + $r.SoLoi)
    }
}

$master = $null; $db = $null; $failure = $null
try {
    Start-Transcript -LiteralPath (Join-Path $OutputDirectory 'nhat-ky.txt') | Out-Null
    Note "Task 9 chung $PhienBan; quy mô $QuyMo; CSDL $TenCsdl; server $ServerInstance"
    $master = Connect 'master'
    $null = Query $master "IF DB_ID(N'$TenCsdl') IS NOT NULL THROW 59900, N'CSDL đã tồn tại; runner chỉ dựng từ CSDL trống.', 1; CREATE DATABASE [$TenCsdl];"
    $null = Query $master "ALTER DATABASE [$TenCsdl] SET COMPATIBILITY_LEVEL = 160; ALTER DATABASE [$TenCsdl] SET RECOVERY SIMPLE;"
    $db = Connect $TenCsdl
    $null = Query $db 'SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'
    $report.MoiTruong = (Rows (Query $db "SELECT CONVERT(nvarchar(128), SERVERPROPERTY('ProductVersion')) AS PhienBanSQL, CONVERT(nvarchar(128), SERVERPROPERTY('Edition')) AS Edition, CONVERT(nvarchar(128), SERVERPROPERTY('MachineName')) AS May, compatibility_level AS Compatibility FROM sys.databases WHERE name = DB_NAME();"))[0]
    Note ('SQL Server ' + $report.MoiTruong.PhienBanSQL + ' ' + $report.MoiTruong.Edition)

    Step 'Schema Final.sql' {
        AddSource 'sql/01-schema/Final.sql'
        $raw = ReadRepo 'sql/01-schema/Final.sql'
        $ddl = [regex]::Replace($raw, '(?im)^\s*(USE\s+master|CREATE\s+DATABASE\s+FitLifeHubDB|USE\s+FitLifeHubDB)\s*;?\s*$', '')
        if ($ddl -match '(?im)^\s*(USE\b|CREATE\s+DATABASE\b)') { throw 'Final.sql còn lệnh đổi/tạo CSDL.' }
        $null = RunSql $db $ddl
    }

    Step 'Thủ tục và trigger đã chốt' {
        $batBuoc = @('sql/05-trigger/trg-lich-su-dieu-chuyen-check-overlap.sql','sql/05-trigger/trg-chinh-sach-hoa-hong-check-overlap.sql',
            'sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql','sql/05-trigger/trg-giu-phan-cong-lich-spa.sql','sql/05-trigger/task7-bao-ve-pt.sql',
            'sql/04-procedure-function/sp-xet-hang-loyalty.sql')
        $tuyChon = @('sp-dieu-chuyen-nhan-su','sp-tinh-hoa-hong-thang','sp-cap-nhat-bang-tong-hop-kb5','sp-bao-cao-lap-day-va-doanh-thu-chi-nhanh',
            'sp-bao-cao-doanh-thu-12-chi-nhanh-6-thang','sp-bao-cao-doanh-thu','sp-bao-cao-hoa-hong-thang',
            'sp-dat-lich-hen-pt','sp-huy-lich-hen-pt','sp-hoan-thanh-buoi-pt','sp-luu-inbody','sp-gui-danh-gia-pt','task7-truy-van-pt','task7-muc-tieu-pt',
            'sp-tao-dang-ky-goi-hoi-vien','sp-kiem-tra-check-in-hoi-vien','sp-dat-lich-hen-spa','sp-huy-lich-hen-spa','task7-hoi-vien-the','task7-tra-cuu-hoi-vien','task7-tra-cuu-ban-goi',
            'sp-thanh-toan-chung-hoa-don','sp-thanh-toan-goi-hoa-don','sp-thanh-toan-ban-le-hoa-don','task7-kho-loyalty') | ForEach-Object { "sql/04-procedure-function/$_.sql" }
        foreach ($f in $batBuoc) { $null = RunSql $db (Prepare $f $null) }
        foreach ($f in $tuyChon) {
            if (-not (Test-Path -LiteralPath (Join-Path $repo $f))) { $report.CaiDatLoi.Add([pscustomobject]@{ File = $f; Loi = 'Không có file' }); continue }
            try { $null = RunSql $db (Prepare $f $null) }
            catch { $report.CaiDatLoi.Add([pscustomobject]@{ File = $f; Loi = $_.Exception.Message }); Note "  CẢNH BÁO cài $f lỗi: $($_.Exception.Message)" }
        }
    }

    Step "Mỹ: chi nhánh, nhân sự, điều chuyển, hoa hồng ($cheDoMy)" {
        $null = Query $db "IF OBJECT_ID('tempdb..#Task9ChiNhanhConfig') IS NOT NULL DROP TABLE #Task9ChiNhanhConfig; CREATE TABLE #Task9ChiNhanhConfig (CheDo NVARCHAR(20) NOT NULL); INSERT #Task9ChiNhanhConfig VALUES (N'$cheDoMy');"
        $null = RunSql $db (Prepare 'data-gen/task9-chi-nhanh/sinh-chi-nhanh.sql' $null)
        $null = Query $db 'DROP TABLE #Task9ChiNhanhConfig;'
    }

    $leTan = (Rows (Query $db @"
SELECT MIN(ns.MaNV) AS MaNV FROM dbo.NHAN_SU ns JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu
JOIN dbo.LICH_SU_DIEU_CHUYEN dc ON dc.MaNV = ns.MaNV
WHERE cv.TenCV = N'LeTan' AND dc.MaCN = $($huy.MaCNHoSo) AND dc.NgayBatDau <= '20241001' AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= '20241001');
"@))[0].MaNV
    if ($null -eq $leTan) { throw 'Không tìm thấy lễ tân chi nhánh hồ sơ của Huy.' }
    $huy.MaNVHoSo = $leTan
    $huy.CsdlThu = "N'$TenCsdl'"
    $quyen.CsdlThu = "N'$TenCsdl'"
    $chiCsdl = @{ CsdlThu = "N'$TenCsdl'" }

    Step 'Huy bước 1: hội viên, gói, yêu cầu hóa đơn' { $null = RunSql $db (Prepare 'data-gen/task9-hoi-vien-goi.sql' $huy) }

    $quyenOut = Step 'Quyên: hóa đơn, voucher, Loyalty, chi tiêu tháng, kho' { RunSql $db (Prepare 'data-gen/task9-hoa-don/sinh-hoa-don.sql' $quyen) }
    $report.MaMauKB3 = Rows $quyenOut 1
    $report.NhanVienMau = Rows $quyenOut 2

    Step 'Huy bước 2: đăng ký gói và thẻ từ hóa đơn thật' { $null = RunSql $db (Prepare 'data-gen/task9-dang-ky-the.sql' $chiCsdl) }
    Step 'Huy bước 3: log check-in' { $null = RunSql $db (Prepare 'data-gen/task9-checkin.sql' $chiCsdl) }

    if ($BoQuaPT) {
        $report.PT = 'BoQua theo tham số -BoQuaPT'
    } else {
        try {
            $map = Step 'Ánh xạ nguồn PT cho Vỹ' { RunSql $db (Prepare 'data-gen/task9-hoa-don/lam-anh-xa-pt.sql' ($chiCsdl + $anhXaPT)) }
            $csv = Join-Path $OutputDirectory 'anh-xa-pt.csv'
            $mapRows = Rows $map 0
            $mapRows | Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8
            $vyOut = Join-Path $OutputDirectory 'pt-vy'
            AddSource 'scripts/tao-task9-pt.ps1'; AddSource 'data-gen/task9-pt/sinh-pt.sql'; AddSource 'data-gen/task9-pt/doi-soat.sql'
            $db.Close()
            Step 'Vỹ Ghep: lịch PT, buổi tập, hoa hồng, InBody' {
                $exe = (Get-Process -Id $PID).Path
                & $exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'tao-task9-pt.ps1') -CheDo Ghep -TenCsdl $TenCsdl -NguonCsv $csv `
                    -ServerInstance $ServerInstance -TuNgay $vy.TuNgay -DenNgay $vy.DenNgay -NgayChot $vy.NgayChot -SoHoiVien $mapRows.Count `
                    -SoBuoiMoiNgay $vy.SoBuoiMoiNgay -SoLichHuyMoiNgay $vy.SoLichHuyMoiNgay -SoLichCho $vy.SoLichCho -OutputDirectory $vyOut
                if ($LASTEXITCODE -ne 0) { throw "tao-task9-pt.ps1 trả mã $LASTEXITCODE" }
            }
            $report.PT = [ordered]@{ Status = 'PASS'; SoHoiVienPT = $mapRows.Count; KetQua = 'pt-vy/ket-qua.json' }
        } catch {
            $report.PT = [ordered]@{ Status = 'FAIL'; Loi = $_.Exception.Message }
            Note "PT chưa ghép được: $($_.Exception.Message)"
        } finally {
            if ($db.State -ne 'Open') { $db = Connect $TenCsdl }
        }
    }

    Step 'Đối soát Huy' { Check 'Huy' (Rows (RunSql $db (Prepare 'data-gen/task9-doi-soat.sql' $chiCsdl)) 0) }
    Step 'Đối soát Quyên' {
        $ds = RunSql $db (Prepare 'data-gen/task9-hoa-don/doi-soat.sql' $chiCsdl)
        Check 'Quyen' (Rows $ds 0)
        $report.SoDongQuyen = Rows $ds 1
        SaveJson 'hoa-don-theo-thang.json' (Rows $ds 2)
        SaveJson 'hoa-don-theo-chi-nhanh.json' (Rows $ds 3)
        $report.PhanBoHang = Rows $ds 4
        $report.DoiHang = Rows $ds 5
        $report.Voucher = Rows $ds 6
    }
    Step 'Gọi lại job xét hạng tại đêm chốt (rollback)' {
        $r = (Rows (Query $db @"
DECLARE @Den DATE = (SELECT DenNgay FROM task9_quyen.CauHinh);
DECLARE @Chay DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @Den));
DECLARE @Xet INT, @Len INT, @Xuong INT, @LS0 BIGINT = (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_THAY_DOI_HANG);
BEGIN TRANSACTION;
EXEC dbo.sp_XetHangLoyalty @NgayChayUTC = @Chay, @SoTaiKhoanXet = @Xet OUTPUT, @SoLenHang = @Len OUTPUT, @SoXuongHang = @Xuong OUTPUT;
DECLARE @LS1 BIGINT = (SELECT COUNT_BIG(*) FROM dbo.LICH_SU_THAY_DOI_HANG);
ROLLBACK;
SELECT N'J01 Job đêm chốt không đổi thêm hạng (mô phỏng khớp thủ tục)' AS TieuChi, CONVERT(BIGINT, @Len + @Xuong) + (@LS1 - @LS0) AS SoLoi, @Xet AS SoTaiKhoanXet;
"@))
        Check 'Quyen' $r
    }
    Step 'DBCC CHECKCONSTRAINTS và FK tin cậy' {
        $dbcc = Query $db 'DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;'
        $n = 0; foreach ($t in $dbcc.Tables) { $n += $t.Rows.Count }
        Check 'Chung' @([pscustomobject]@{ TieuChi = 'C01 DBCC CHECKCONSTRAINTS không có vi phạm'; SoLoi = $n })
        Check 'Chung' (Rows (Query $db "SELECT N'C02 FK/CHECK đều bật và được tin cậy' AS TieuChi, (SELECT COUNT_BIG(*) FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1) + (SELECT COUNT_BIG(*) FROM sys.check_constraints WHERE is_disabled = 1 OR is_not_trusted = 1) AS SoLoi;"))
        Check 'Chung' (Rows (Query $db "SELECT N'C03 Trigger đều bật' AS TieuChi, COUNT_BIG(*) AS SoLoi FROM sys.triggers WHERE is_disabled = 1;"))
    }

    $report.SoDong = Rows (Query $db @"
SELECT t.name AS Bang, SUM(p.rows) AS SoDong
FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
WHERE SCHEMA_NAME(t.schema_id) = N'dbo' GROUP BY t.name ORDER BY t.name;
"@)
    AddSource 'scripts/tao-task9-chung.ps1'
    $fail = @($report.KiemTra | Where-Object { -not $_.Dat }).Count
    $ptFail = ($report.PT -is [System.Collections.IDictionary]) -and ($report.PT.Status -ne 'PASS')
    $report.Status = if ($fail -gt 0) { 'FAIL' } elseif ($ptFail) { 'PASS_CHUA_CO_PT' } else { 'PASS' }
    Note ("Kết quả: $($report.Status); kiểm tra đạt " + @($report.KiemTra | Where-Object { $_.Dat }).Count + '/' + $report.KiemTra.Count)
    if ($fail -gt 0) { $failure = "Có $fail tiêu chí đối soát không đạt." }
} catch {
    $report.Status = 'FAIL'; $report.Loi = $_.Exception.Message; $failure = $_.Exception.Message
    Note "LỖI: $failure"
} finally {
    $report.FinishedUTC = [datetime]::UtcNow.ToString('o')
    $report.GhiChu = 'Giữ CSDL để tra cứu và đo. Thời gian từng bước là thời gian nạp, không phải số đo A/B.'
    SaveJson 'ket-qua.json' $report
    if ($db) { $db.Dispose() }; if ($master) { $master.Dispose() }
    Note "Minh chứng: $OutputDirectory"
    Stop-Transcript -ErrorAction SilentlyContinue | Out-Null
}
if ($failure) { throw $failure }
