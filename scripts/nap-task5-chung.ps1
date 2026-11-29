param(
    [string]$ServerInstance = 'localhost',
    [ValidatePattern('^[A-Za-z][A-Za-z0-9_]{0,127}$')]
    [string]$TenCsdl = 'FitLife_Task5_Chung',
    [datetime]$NgayTap = '2026-11-12'
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$builder = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
$builder['Data Source'] = $ServerInstance
$builder['Initial Catalog'] = 'master'
$builder['Integrated Security'] = $true
$builder['Encrypt'] = $true
$builder['TrustServerCertificate'] = $true
$builder['Connect Timeout'] = 5
$db = [System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)

function Invoke-Sql([string]$Text) {
    $command = $db.CreateCommand()
    $command.CommandText = $Text
    $command.CommandTimeout = 120
    $adapter = [System.Data.SqlClient.SqlDataAdapter]::new($command)
    try {
        $data = [System.Data.DataSet]::new()
        $null = $adapter.Fill($data)
        return ,$data
    } finally {
        $adapter.Dispose()
        $command.Dispose()
    }
}

function Read-Seed([string]$Path) {
    Get-Content -LiteralPath (Join-Path $repo $Path) -Raw -Encoding UTF8
}

function Set-Inputs([string]$Text, [hashtable]$Inputs) {
    foreach ($key in $Inputs.Keys) {
        $pattern = '(?im)^([ \t]*DECLARE[ \t]+@' + [regex]::Escape($key) +
            '[ \t]+(?:INT|DATE|DATETIME2\(0\)|SYSNAME|VARCHAR\(255\))[ \t]*=[ \t]*)NULL([ \t]*;)'
        $regex = [regex]::new($pattern)
        if ($regex.Matches($Text).Count -ne 1) { throw "Expected exactly one NULL input: @$key." }
        $Text = $regex.Replace($Text, [System.Text.RegularExpressions.MatchEvaluator]{
            param($match)
            $match.Groups[1].Value + $Inputs[$key] + $match.Groups[2].Value
        })
    }
    $Text
}

function Run-Step([string]$Path, [string]$Text) {
    if ($db.Database -cne $TenCsdl -or $Text -match '(?im)^\s*(USE\b|(CREATE|ALTER|DROP)\s+DATABASE\b|:)') {
        throw "Unexpected database or directive in $Path."
    }
    Write-Host "Nap $Path"
    $result = [System.Data.DataSet]::new()
    foreach ($batch in [regex]::Split($Text, '(?im)^[ \t]*GO[ \t]*\r?$')) {
        if ($batch.Trim()) { $result = Invoke-Sql $batch }
    }
    return ,$result
}

$schemaPath = 'sql/01-schema/Final.sql'
$myPath = 'data-gen/data-chi-nhanh.sql'
$schemaPreamble = "\A\s*USE\s+master\s*;?\s*GO\s*(?:IF\s+DB_ID\('FitLifeHubDB'\)\s+IS\s+NOT\s+NULL\s+DROP\s+DATABASE\s+FitLifeHubDB\s*;\s*)?CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*GO\s*USE\s+FitLifeHubDB\s*;?\s*GO\s+"
$schema = (Read-Seed $schemaPath) -replace $schemaPreamble, ''
$mySeed = (Read-Seed $myPath) -replace '(?im)^[ \t]*USE[ \t]+FitLifeHubDB[ \t]*;[ \t\r]*$', ''
$huyProfile = 'data-gen/task5-hoi-vien-goi.sql'
$huyAccess = 'data-gen/task5-dang-ky-the-checkin.sql'
$quyenProfile = 'data-gen/task5-hoi-vien-kb3.sql'
$quyenInvoices = 'data-gen/task5-hoa-don-kho-loyalty.sql'
$vyCatalog = 'data-gen/task5-pt-danh-muc.sql'
$vyBooking = 'data-gen/task5-pt-lich.sql'
$kb1 = Read-Seed 'sql/06-benchmark/kb1-xac-thuc.sql'
$dbInput = @{CsdlThu = "N'$TenCsdl'"}
$huyProfileSql = Set-Inputs (Read-Seed $huyProfile) $dbInput
$huyAccessSql = Set-Inputs (Read-Seed $huyAccess) $dbInput
$quyenProfileSql = Set-Inputs (Read-Seed $quyenProfile) @{MaCN_Ban = 1; MaNV_LeTan = 49}
$quyenInvoicesSql = Set-Inputs (Read-Seed $quyenInvoices) @{
    MaCN_Ban = 1; MaCN_Khac = 2; MaCN_Goi = 1
    MaNV_BanHang = 55; MaNV_BanHang_Khac = 56; MaNV_LeTan = 49
}
$ngay = "'" + $NgayTap.ToString('yyyyMMdd', [Globalization.CultureInfo]::InvariantCulture) + "'"
$vyCatalogSql = Set-Inputs (Read-Seed $vyCatalog) @{MaNVPT_A = 18; MaNVPT_B = 36; MaCN = 1; NgayTap = $ngay}
$vyBookingSql = Read-Seed $vyBooking

$db.Open()
try {
    $null = Invoke-Sql "IF DB_ID(N'$TenCsdl') IS NOT NULL THROW 52950, 'Test database already exists.', 1;"
    $null = Invoke-Sql "CREATE DATABASE [$TenCsdl];"
    $null = Invoke-Sql "ALTER DATABASE [$TenCsdl] SET COMPATIBILITY_LEVEL = 160;"
    $db.ChangeDatabase($TenCsdl)
    $null = Run-Step $schemaPath $schema
    $spaCatalog = 'data-gen/danh-muc-dich-vu-spa.sql'
    $null = Run-Step $spaCatalog (Read-Seed $spaCatalog)
    $null = Run-Step $myPath $mySeed
    $null = Run-Step $huyProfile $huyProfileSql
    $null = Run-Step $quyenProfile $quyenProfileSql
    $sales = Run-Step $quyenInvoices $quyenInvoicesSql
    $access = Run-Step $huyAccess $huyAccessSql
    $catalog = (Run-Step $vyCatalog $vyCatalogSql).Tables[0].Rows[0]
    $ptA = $access.Tables[0].Select("MaCaThu = 'PT_A'")[0]
    $ptB = $access.Tables[0].Select("MaCaThu = 'PT_B'")[0]
    $booking = Run-Step $vyBooking (Set-Inputs $vyBookingSql @{
        MaCN = $catalog.MaCN; MaHLV_A = $catalog.MaHLV_A; MaHLV_B = $catalog.MaHLV_B
        MaHV_A = $ptA.MaHV; MaDK_A = $ptA.MaDK; MaHV_B = $ptB.MaHV; MaDK_B = $ptB.MaDK
        NgayTap = $ngay; MaCa17 = $catalog.MaCa_17; MaCa18 = $catalog.MaCa_18
    })

    $balances = $booking.Tables[1]
    $balanceA = $balances.Select("MaDK = $($ptA.MaDK)")[0]
    $balanceB = $balances.Select("MaDK = $($ptB.MaDK)")[0]
    if ($booking.Tables[0].Rows[0].SoLichThemMoi -ne 1 -or $balanceA.SoDaDat -ne 0 -or $balanceB.SoDaDat -ne 1 -or
        $balanceA.SoBuoiConLai -ne 12 -or $balanceB.SoBuoiConLai -ne 12) {
        throw 'KB2: unexpected initial booking or session balance.'
    }

    $gates = $access.Tables[1].Rows[0]
    $checks = @(
        @{Ca = 'TRON_HOP_LE'; Cong = $gates.MaCongB; KetQua = $true},
        @{Ca = 'THE_KHOA'; Cong = $gates.MaCongB; KetQua = $false},
        @{Ca = 'TRON_HET_HAN'; Cong = $gates.MaCongB; KetQua = $false},
        @{Ca = 'TRON_CHUA_BAT_DAU'; Cong = $gates.MaCongB; KetQua = $false},
        @{Ca = 'PT_A'; Cong = $gates.MaCongA; KetQua = $true},
        @{Ca = 'PT_A'; Cong = $gates.MaCongB; KetQua = $false},
        @{Ca = 'PT_B'; Cong = $gates.MaCongA; KetQua = $true}
    )
    Write-Host 'KB1 AUTH'
    $kb1Rows = foreach ($case in $checks) {
        $fixture = $access.Tables[0].Select("MaCaThu = '$($case.Ca)'")[0]
        $qr = $fixture.MaQR.Replace("'", "''")
        $utc = $fixture.MocThuUTC.ToString('yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)
        $query = Set-Inputs $kb1 @{MaQR = "'$qr'"; MaThietBi = $case.Cong; ThoiDiemUTC = "'$utc'"}
        $actual = (Invoke-Sql $query).Tables[0].Rows[0].DuDieuKienThamChieu
        if ($actual -ne $case.KetQua) { throw "KB1: unexpected result for $($case.Ca), gate $($case.Cong)." }
        [pscustomobject]@{MaCaThu=$case.Ca; MaQR=$fixture.MaQR; MaCong=$case.Cong; MocUTC=$utc; DuDieuKien=$actual}
    }
    $kb1Rows | Format-Table -AutoSize | Out-Host
    Write-Host 'Ma hoi vien, hoa don, dang ky'
    $access.Tables[0] | Select-Object MaCaThu, MaHV, MaGoi, MaHD, MaDK, SoBuoiConLai | Format-Table -AutoSize | Out-Host
    Write-Host 'KB2'
    $booking.Tables[0] | Select-Object MaLichHenBan, SoLichThemMoi | Format-Table -AutoSize | Out-Host
    $booking.Tables[2] | Format-Table -AutoSize | Out-Host
    Write-Host 'KB3 - hoi vien, san pham va voucher'
    $sales.Tables[2] | Format-Table -AutoSize | Out-Host
    (Invoke-Sql 'SELECT MaSP, TenSP, GiaBan FROM dbo.SAN_PHAM ORDER BY MaSP;').Tables[0] | Format-Table -AutoSize | Out-Host
    (Invoke-Sql @'
SELECT v.MaDoi, tk.MaHV, DATEADD(HOUR,7,v.NgayDoi) AS NgayDoiVN, v.HanSuDung, h.MaHD AS HoaDonDaDung
FROM dbo.DOI_VOUCHER v JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaTK=v.MaTK
LEFT JOIN dbo.HOA_DON h ON h.MaDoi=v.MaDoi ORDER BY v.NgayDoi;
'@).Tables[0] | Format-Table -AutoSize | Out-Host
    $null = Invoke-Sql @'
IF EXISTS (
    SELECT 1 FROM dbo.HOA_DON h
    OUTER APPLY (SELECT SUM(c.SoLuong*c.DonGia) AS Tong FROM dbo.CHI_TIET_HOA_DON c WHERE c.MaHD=h.MaHD) d
    WHERE d.Tong IS NULL OR d.Tong<>h.TongTien
)
    THROW 52951, 'Invoice total differs from line items.', 1;
'@
    Write-Host 'Hoa don va doanh thu theo chi nhanh'
    (Invoke-Sql 'SELECT MaCN, COUNT(*) AS SoHoaDon, SUM(ThanhTien) AS DoanhThu FROM dbo.HOA_DON GROUP BY MaCN ORDER BY MaCN;').Tables[0] |
        Format-Table -AutoSize | Out-Host
    Write-Host 'So dong tung bang'
    (Invoke-Sql 'SELECT t.name AS Bang, SUM(p.rows) AS SoDong FROM sys.tables t JOIN sys.partitions p ON p.object_id=t.object_id AND p.index_id IN (0,1) GROUP BY t.name ORDER BY t.name;').Tables[0] |
        Format-Table -AutoSize | Out-Host
    Write-Host "Da nap xong $TenCsdl tren $ServerInstance."
} finally {
    $db.Dispose()
}
