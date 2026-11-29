<#
Demo Task 7 Huy trên seed chung trong CSDL mới có tên GUID. Giữ CSDL và minh chứng.
Đọc thủ tục Task 7 của Vỹ từ PtSourceRoot; không chép/merge mã vào nhánh Huy.
Chạy bốn file kb7-*.sql thật với tham số ngày demo, không đổi mốc benchmark gốc.
#>
param(
    [string]$ServerInstance = 'localhost',
    [string]$SourceRoot,
    [string]$PtSourceRoot,
    [string]$OutputDirectory
)
$ErrorActionPreference = 'Stop'
if (!$SourceRoot) { $SourceRoot = Split-Path -Parent $PSScriptRoot }
if (!$PtSourceRoot) { $PtSourceRoot = Join-Path $PSScriptRoot '../../FitLife_Hub-task7-tich-hop' }
$repo = (Resolve-Path -LiteralPath $SourceRoot).Path
$PtSourceRoot = (Resolve-Path -LiteralPath $PtSourceRoot).Path
$name = 'FitLife_Task7_Demo_' + [guid]::NewGuid().ToString('N')
if (!$OutputDirectory) {
    $OutputDirectory = Join-Path $repo ('../_artifacts/task7-demo-' + $name.Substring(19))
}
$OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
$null = New-Item -ItemType Directory -Path $OutputDirectory -Force
$script:passed = 0
$db = [System.Data.SqlClient.SqlConnection]::new(
    "Server=$ServerInstance;Database=master;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5;Pooling=False")
$transcribing = $false

function Invoke-Data([string]$Text, [hashtable]$Parameters = @{}) {
    $cmd = $db.CreateCommand()
    $adapter = [System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    try {
        $cmd.CommandText = $Text
        $cmd.CommandTimeout = 120
        foreach ($key in $Parameters.Keys) {
            $type = if ($Parameters[$key] -is [datetime]) { [System.Data.SqlDbType]::Date } else { [System.Data.SqlDbType]::Int }
            $null = $cmd.Parameters.Add($key, $type)
            $cmd.Parameters[$key].Value = $Parameters[$key]
        }
        $data = [System.Data.DataSet]::new()
        $null = $adapter.Fill($data)
        return ,$data
    } finally { $adapter.Dispose(); $cmd.Dispose() }
}

function Run-File([string]$Path) {
    $sql = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    if ($db.Database -cne $name -or $sql -match '(?im)^\s*(USE\b|(CREATE|ALTER|DROP)\s+DATABASE\b|:)') {
        throw "Unexpected target or database directive: $Path"
    }
    $result = $null
    foreach ($batch in [regex]::Split($sql, '(?im)^[ \t]*GO[ \t]*\r?$')) {
        if ($batch.Trim()) { $result = Invoke-Data $batch }
    }
    return ,$result
}

function Save-Table([System.Data.DataTable]$Table, [string]$Label) {
    $rows = @(foreach ($row in $Table.Rows) {
        $item = [ordered]@{}
        foreach ($col in $Table.Columns) {
            $value = $row[$col.ColumnName]
            $item[$col.ColumnName] = if ($value -is [DBNull]) { $null }
                elseif ($value -is [datetime]) { $value.ToString('yyyy-MM-ddTHH:mm:ss.fffffff', [Globalization.CultureInfo]::InvariantCulture) }
                else { $value }
        }
        [pscustomobject]$item
    })
    ConvertTo-Json -InputObject $rows -Depth 6 | Set-Content -LiteralPath (Join-Path $OutputDirectory "$Label.json") -Encoding UTF8
}

function Check([bool]$Condition, [string]$Label) {
    if (!$Condition) { throw "FAIL: $Label" }
    $script:passed++
    Write-Host "PASS $script:passed - $Label"
}

function Read-History([string]$Branch, [int]$Member, [datetime]$From, [datetime]$Until, [string]$Label) {
    $sql = Get-Content -LiteralPath (Join-Path $repo "sql/06-benchmark/kb7-$Branch.sql") -Raw -Encoding UTF8
    $inputs = @{ '@DemoMaHV' = $Member }
    $changes = @{ 'DECLARE @MaHV INT = NULL;' = 'DECLARE @MaHV INT = @DemoMaHV;' }
    if ($Branch -ne 'goi') {
        $changes["DECLARE @TuNgayVN DATE = '20261025';"] = 'DECLARE @TuNgayVN DATE = @DemoTu;'
        $changes["DECLARE @DenNgayVN DATE = '20261101';"] = 'DECLARE @DenNgayVN DATE = @DemoDen;'
        $inputs['@DemoTu'] = $From.Date
        $inputs['@DemoDen'] = $Until.Date
    }
    foreach ($old in $changes.Keys) {
        if ([regex]::Matches($sql, [regex]::Escape($old)).Count -ne 1) { throw "Unexpected query input in kb7-$Branch.sql: $old" }
        $sql = $sql.Replace($old, $changes[$old])
    }
    $table = (Invoke-Data $sql $inputs).Tables[0]
    Save-Table $table $Label
    Write-Host "RESULT $Label - $($table.Rows.Count) rows, MaHV=$Member, [$($From.ToString('yyyy-MM-dd')), $($Until.ToString('yyyy-MM-dd')))"
    return ,$table
}

function Snapshot([switch]$WithoutRating) {
    # So sánh dữ liệu thực, gồm liên kết/giá trị; không chỉ đếm dòng.
    $parts = foreach ($pair in @(
        @('DANG_KY_GOI','MaDK'), @('LICH_HEN_PT','MaLichHen'), @('CHI_TIET_BUOI_TAP','MaBuoiTap'),
        @('CHI_SO_THE_HINH','MaInBody'), @('DANH_GIA_PT','MaDanhGia'),
        @('HOA_HONG_BUOI_TAP','MaBuoiTap'), @('LICH_SU_CHECKIN','MaCheckIn'))) {
        if ($WithoutRating -and $pair[0] -eq 'DANH_GIA_PT') { continue }
        (Invoke-Data "SELECT (SELECT * FROM dbo.$($pair[0]) ORDER BY $($pair[1]) FOR JSON PATH, INCLUDE_NULL_VALUES) AS J;").Tables[0].Rows[0].J
    }
    $parts -join "`n"
}

function Expect-RatingError([int]$Member, [int]$Session, [int]$Code, [string]$Label) {
    $before = Snapshot
    $actual = 0
    try { $null = Invoke-Data 'EXEC dbo.sp_GuiDanhGiaPT @MaHV=@HV, @MaBuoiTap=@Buoi, @SoSao=4;' @{ '@HV'=$Member; '@Buoi'=$Session } }
    catch {
        $detail = $_.Exception
        while ($detail.InnerException) { $detail = $detail.InnerException }
        if ($detail -isnot [System.Data.SqlClient.SqlException]) { throw }
        $actual = $detail.Number
    }
    Check ($actual -eq $Code -and (Snapshot) -ceq $before) "$Label - error $actual, unchanged data"
}

try {
    $null = Start-Transcript -LiteralPath (Join-Path $OutputDirectory 'ket-qua.txt')
    $transcribing = $true
    $db.Open()
    $envTable = (Invoke-Data "SELECT CONVERT(VARCHAR(50),SERVERPROPERTY('ProductVersion')) AS ProductVersion, CONVERT(NVARCHAR(100),SERVERPROPERTY('Edition')) AS Edition, SYSUTCDATETIME() AS StartedUTC, CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())) AS NgayVN;").Tables[0]
    Save-Table $envTable 'moi-truong'
    $today = [datetime]$envTable.Rows[0].NgayVN
    $trainingDay = $today.AddDays(-1)
    if ($trainingDay -lt [datetime]'2026-10-01') { throw 'Demo requires a date after PT seed activation.' }
    Write-Host "DATABASE $name; SERVER $ServerInstance; VERSION $($envTable.Rows[0].ProductVersion); PT SOURCE $PtSourceRoot"

    $ptFiles = @('sql/04-procedure-function/sp-hoan-thanh-buoi-pt.sql',
        'sql/04-procedure-function/sp-luu-inbody.sql', 'sql/04-procedure-function/sp-gui-danh-gia-pt.sql',
        'sql/05-trigger/task7-bao-ve-pt.sql')
    $localFiles = @('scripts/task7-kb1-seed-chung.sql','scripts/task7-kb7-chuan-bi.sql','scripts/test-task7-demo.ps1',
        'scripts/nap-task5-chung.ps1','sql/01-schema/Final.sql',
        'data-gen/danh-muc-dich-vu-spa.sql','data-gen/data-chi-nhanh.sql',
        'data-gen/task5-hoi-vien-goi.sql','data-gen/task5-hoi-vien-kb3.sql',
        'data-gen/task5-hoa-don-kho-loyalty.sql','data-gen/task5-dang-ky-the-checkin.sql',
        'data-gen/task5-pt-danh-muc.sql','data-gen/task5-pt-lich.sql',
        'sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql',
        'sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql',
        'sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql',
        'sql/06-benchmark/kb7-checkin.sql','sql/06-benchmark/kb7-pt-danh-gia.sql',
        'sql/06-benchmark/kb7-inbody.sql','sql/06-benchmark/kb7-goi.sql')
    $sources = @(foreach ($p in $localFiles) { Join-Path $repo $p }; foreach ($p in $ptFiles) { Join-Path $PtSourceRoot $p })
    Get-FileHash -LiteralPath $sources -Algorithm SHA256 | Select-Object Path,Hash |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $OutputDirectory 'nguon-sha256.json') -Encoding UTF8
    # Loader từ chối tên CSDL đã tồn tại; không tái dùng hoặc xóa CSDL bất kỳ.
    & (Join-Path $repo 'scripts/nap-task5-chung.ps1') -ServerInstance $ServerInstance -TenCsdl $name -NgayTap $trainingDay
    $db.ChangeDatabase($name)
    $compat = (Invoke-Data 'SELECT compatibility_level AS C FROM sys.databases WHERE name=DB_NAME();').Tables[0].Rows[0].C
    Check ($compat -eq 160) 'Shared seed loaded in a new database, compatibility 160'
    foreach ($p in @('sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql',
        'sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql','sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql')) {
        $null = Run-File (Join-Path $repo $p)
    }
    foreach ($p in $ptFiles) { $null = Run-File (Join-Path $PtSourceRoot $p) }
    $kb1 = Run-File (Join-Path $repo 'scripts/task7-kb1-seed-chung.sql')
    for ($i=0; $i -lt $kb1.Tables.Count; $i++) { Save-Table $kb1.Tables[$i] "kb1-$i" }
    Check ($kb1.Tables.Count -eq 5 -and !$kb1.Tables[0].Rows[0].DuocVao -and
        $kb1.Tables[0].Rows[0].MaKetQua -eq 'GOI_KHONG_DU_DIEU_KIEN' -and
        $kb1.Tables[1].Rows[0].DuocVao -and $kb1.Tables[1].Rows[0].MaKetQua -eq 'OK') 'KB1 before/after purchase SQL assertions and responses passed'
    $ptScan = $kb1.Tables[3].Rows[0]
    $ptProof = $kb1.Tables[4].Rows[0]
    Check ($ptScan.DuocVao -and $ptScan.MaKetQua -eq 'OK' -and
        $ptScan.MaCheckIn -eq $ptProof.MaCheckIn -and $ptScan.MaHV -eq $ptProof.MaHV -and
        $ptScan.MaCN -eq $ptProof.MaCN -and $ptScan.MaThietBi -eq $ptProof.MaThietBi -and
        $ptScan.GioVaoUTC -eq $ptProof.GioVaoUTC -and $ptProof.SoBuoiTruoc -eq $ptProof.SoBuoiSau -and
        $ptProof.LogSau -eq $ptProof.LogTruoc + 1) 'PT check-in returns OK, matches exactly one new log and preserves session balance'
    $fixture = Run-File (Join-Path $repo 'scripts/task7-kb7-chuan-bi.sql')
    $manifestTable = $fixture.Tables[$fixture.Tables.Count-1]
    Save-Table $manifestTable 'manifest'
    $m = $manifestTable.Rows[0]
    $from = ([datetime]$m.NgayTap).Date
    $until = $today.AddDays(1)
    $state = Snapshot

    $buyer = $kb1.Tables[2].Rows[0]
    $buyerScan = Read-History 'checkin' $buyer.MaHV $today $until 'sau-mua-checkin'
    Check ($buyerScan.Rows.Count -eq 1 -and $buyerScan.Rows[0].MaHV -eq $buyer.MaHV -and
        $buyerScan.Rows[0].MaCheckIn -eq $kb1.Tables[1].Rows[0].MaCheckIn) 'History contains the check-in created after package purchase'
    $buyerPackages = Read-History 'goi' $buyer.MaHV $today $until 'sau-mua-goi'
    Check ($buyerPackages.Rows.Count -eq 2 -and
        @($buyerPackages.Rows | Where-Object { $_.MaHV -ne $buyer.MaHV }).Count -eq 0 -and
        @($buyerPackages.Rows | Where-Object { $_.MaDK -eq $buyer.MaDK -and $_.TrangThai -eq 'DangHoatDong' }).Count -eq 1) 'History contains both old and newly purchased package registrations of the buyer'

    foreach ($branch in @('checkin','pt-danh-gia','inbody','goi')) {
        $empty = Read-History $branch $m.HVTrong $from $until "trong-$branch"
        Check ($empty.Rows.Count -eq 0) "$branch - existing member with no history returns empty"
    }
    $expected = @{
        'checkin'=@(1,0); 'pt-danh-gia'=@(1,1); 'inbody'=@(1,2); 'goi'=@(1,1)
    }
    $beforeB = $null
    foreach ($branch in @('checkin','pt-danh-gia','inbody','goi')) {
        $a = Read-History $branch $m.HVA $from $until "truoc-A-$branch"
        $b = Read-History $branch $m.HVB $from $until "truoc-B-$branch"
        Check ($a.Rows.Count -eq $expected[$branch][0] -and $b.Rows.Count -eq $expected[$branch][1] -and
            @($a.Rows | Where-Object { $_.MaHV -ne $m.HVA }).Count -eq 0 -and
            @($b.Rows | Where-Object { $_.MaHV -ne $m.HVB }).Count -eq 0) "$branch - expected counts and separate owners A/B"
        switch ($branch) {
            'pt-danh-gia' {
                Check ($a.Rows[0].MaBuoiTap -eq $m.BuoiA -and $b.Rows[0].MaBuoiTap -eq $m.BuoiB -and
                    !$a.Rows[0].DaDanhGia -and !$b.Rows[0].DaDanhGia -and
                    $b.Rows[0].IsNull('MaDanhGia') -and $b.Rows[0].IsNull('SoSao') -and
                    $b.Rows[0].IsNull('NhanXet') -and $b.Rows[0].IsNull('NgayDanhGia')) 'PT - completed unrated sessions retained, rating fields NULL'
                $beforeB = $b.Rows[0]
            }
            'inbody' {
                Check ($a.Rows[0].MaInBody -eq $m.InBodyA -and
                    $b.Rows[0].MaInBody -eq $m.InBodyB2 -and $b.Rows[1].MaInBody -eq $m.InBodyB1 -and
                    $b.Rows[0].MaBuoiTap -eq $m.BuoiB -and $b.Rows[1].MaBuoiTap -eq $m.BuoiB -and
                    $b.Rows[0].CanNang -eq 71 -and $b.Rows[1].CanNang -eq 70 -and
                    $b.Rows[0].BMI -eq 23.18 -and $b.Rows[1].BMI -eq 22.86) 'InBody - both measurements retained in order with expected values/BMI'
            }
            'goi' {
                Check ($a.Rows[0].MaDK -eq $m.DKA -and $b.Rows[0].MaDK -eq $m.DKB -and
                    $a.Rows[0].SoBuoiConLai -eq 11 -and $b.Rows[0].SoBuoiConLai -eq 11) 'Packages - completion consumes one session, check-in consumes none'
            }
        }
    }
    # Hội viên có gói nhưng không có lịch sử vẫn nhìn thấy đăng ký của mình.
    $locked = (Invoke-Data "SELECT MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR='T5-HUY-THE_KHOA';").Tables[0].Rows[0].MaHV
    foreach ($branch in @('checkin','pt-danh-gia','inbody','goi')) {
        $t = Read-History $branch $locked $from $until "co-goi-chua-tap-$branch"
        $n = if ($branch -eq 'goi') { 1 } else { 0 }
        Check ($t.Rows.Count -eq $n) "$branch - member with package and no training history"
    }
    # Biên ngày: đúng cận dưới có dữ liệu, đúng cận trên không có dữ liệu.
    foreach ($branch in @('pt-danh-gia','inbody')) {
        $t = Read-History $branch $m.HVB $from.AddDays(-1) $from "can-tren-$branch"
        Check ($t.Rows.Count -eq 0) "$branch - exclusive upper date bound"
    }
    $scanToday = Read-History 'checkin' $m.HVA $today $until 'checkin-hom-nay'
    $scanBefore = Read-History 'checkin' $m.HVA $today.AddDays(-1) $today 'checkin-truoc-hom-nay'
    Check ($scanToday.Rows.Count -eq 1 -and $scanBefore.Rows.Count -eq 0) 'Check-in - Vietnam date windows separate today scan from the previous day'
    if ($from -ge [datetime]'2026-11-01') {
        foreach ($branch in @('pt-danh-gia','inbody')) {
            $t = Read-History $branch $m.HVB ([datetime]'2026-10-25') ([datetime]'2026-11-01') "moc-cu-$branch"
            Check ($t.Rows.Count -eq 0) "$branch - old benchmark window excludes new demo data"
        }
    }
    Check ((Snapshot) -ceq $state) 'All four history SELECTs leave business data unchanged'

    Expect-RatingError $m.HVA $m.BuoiB 58204 'Other member cannot rate B session'
    $protected = Snapshot -WithoutRating
    $rating = (Invoke-Data "DECLARE @ID INT; EXEC dbo.sp_GuiDanhGiaPT @MaHV=@HV,@MaBuoiTap=@Buoi,@SoSao=5,@NhanXet=N'T7-DEMO: hướng dẫn rõ ràng',@MaDanhGia=@ID OUTPUT; SELECT @ID AS MaDanhGia;" @{ '@HV'=[int]$m.HVB; '@Buoi'=[int]$m.BuoiB })
    $ratingId = $rating.Tables[$rating.Tables.Count-1].Rows[0].MaDanhGia
    $after = Read-History 'pt-danh-gia' $m.HVB $from $until 'sau-danh-gia-B'
    Check ($after.Rows.Count -eq 1 -and $after.Rows[0].MaBuoiTap -eq $m.BuoiB -and
        $after.Rows[0].MaLichHen -eq $beforeB.MaLichHen -and $after.Rows[0].DaDanhGia -and
        $after.Rows[0].MaDanhGia -eq $ratingId -and $after.Rows[0].SoSao -eq 5 -and
        $after.Rows[0].NhanXet -ceq 'T7-DEMO: hướng dẫn rõ ràng' -and !$after.Rows[0].IsNull('NgayDanhGia')) 'View -> submit -> view: same single session shows correct rating'
    $other = Read-History 'pt-danh-gia' $m.HVA $from $until 'sau-danh-gia-A'
    Check ($other.Rows.Count -eq 1 -and $other.Rows[0].MaBuoiTap -eq $m.BuoiA -and
        !$other.Rows[0].DaDanhGia -and $other.Rows[0].IsNull('MaDanhGia')) 'Other member sees own session only, no rating leakage from B'
    Check ((Snapshot -WithoutRating) -ceq $protected) 'Rating and subsequent views preserve sessions, balances, commission, measurements and check-in logs'
    Expect-RatingError $m.HVB $m.BuoiB 58206 'Duplicate rating rejected'
    Check ((Invoke-Data 'SELECT @@TRANCOUNT AS N;').Tables[0].Rows[0].N -eq 0) 'No open transaction after demo'
    $sourceCommit = (& git -C $repo rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'SourceRoot must be a Git checkout.' }
    [pscustomobject]@{ Database=$name; Server=$ServerInstance; Passed=$script:passed; Status='PASS';
        SourceRoot=$repo; SourceCommit=$sourceCommit; RunnerSha256=(Get-FileHash -LiteralPath $PSCommandPath).Hash;
        ProductVersion=$envTable.Rows[0].ProductVersion; Compatibility=$compat; PtSourceRoot=$PtSourceRoot;
        Scope='SQL demo and member filters; API authentication and browser UI not tested';
        TrainingDay=$from.ToString('yyyy-MM-dd'); From=$from.ToString('yyyy-MM-dd'); Until=$until.ToString('yyyy-MM-dd') } |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $OutputDirectory 'tong-ket.json') -Encoding UTF8
    Write-Host "PASS $script:passed checks. Database retained: $name"
    Write-Host "Evidence: $OutputDirectory"
} catch {
    [pscustomobject]@{ Database=$name; Passed=$script:passed; Status='FAIL'; Error=$_.Exception.Message } |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $OutputDirectory 'tong-ket.json') -Encoding UTF8
    throw
} finally {
    $db.Dispose()
    if ($transcribing) { $null = Stop-Transcript }
}
