<# Task 9 — Vỹ: sinh và đối soát dữ liệu, không đo hiệu năng.
ThuNho/BoLon tạo CSDL GUID riêng; Ghep nhận mã nền từ CSV của Quyên.
#>
param(
    [ValidateSet('ThuNho','BoLon','Ghep')][string]$CheDo = 'ThuNho',
    [string]$ServerInstance = '.\MSSQL2022',
    [string]$TenCsdl = '',
    [string]$NguonCsv = '',
    [datetime]$TuNgay = '2025-11-23',
    [datetime]$DenNgay = '2026-11-22',
    [datetime]$NgayChot = '2026-11-23',
    [int]$SoHoiVien = 4320,
    [int]$SoBuoiMoiNgay = 1540,
    [int]$SoLichHuyMoiNgay = 150,
    [int]$SoLichCho = 384,
    [string]$OutputDirectory = '',
    [switch]$GiuCsdlThu
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$seedRoot = Join-Path $repo 'data-gen/task9-pt'
$created = $false
$db = $null
$master = $null
$failure = $null
$evidence = [System.Collections.Generic.List[string]]::new()
$report = [ordered]@{ PhienBan = 'task9-pt-v1'; CheDo = $CheDo; BatDauUTC = [datetime]::UtcNow.ToString('o'); TrangThai = 'DangChay' }
function Note([string]$line) { $evidence.Add($line); Write-Host $line }
function Connection([string]$catalog) {
    $b = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $b['Data Source']=$ServerInstance; $b['Initial Catalog']=$catalog
    $b['Integrated Security']=$true; $b['Encrypt']=$true; $b['TrustServerCertificate']=$true
    $b['Connect Timeout']=5; $b['Pooling']=$false
    return [System.Data.SqlClient.SqlConnection]::new($b.ConnectionString)
}
function Sql([string]$text, $connection=$db) {
    $c=$connection.CreateCommand(); $c.CommandText=$text; $c.CommandTimeout=1800
    try { $null=$c.ExecuteNonQuery() } finally { $c.Dispose() }
}
function Rows([string]$text) {
    $c=$db.CreateCommand(); $c.CommandText=$text; $c.CommandTimeout=1800
    $a=[System.Data.SqlClient.SqlDataAdapter]::new($c); $t=[System.Data.DataTable]::new()
    try {
        $null=$a.Fill($t)
        foreach($row in $t.Rows) {
            $o=[ordered]@{}
            foreach($col in $t.Columns) {
                $v=$row[$col.ColumnName]
                if($v -is [DBNull]) { $v=$null }
                elseif($v -is [datetime]) { $v=$v.ToString('yyyy-MM-ddTHH:mm:ss') }
                $o[$col.ColumnName]=$v
            }
            [pscustomobject]$o
        }
    } finally { $a.Dispose(); $c.Dispose(); $t.Dispose() }
}
function Batches([string]$text) {
    foreach($batch in [regex]::Split($text,'(?im)^\s*GO\s*\r?$')) { if($batch.Trim()) { Sql $batch } }
}
function ReadRepo([string]$path) { Get-Content -LiteralPath (Join-Path $repo $path) -Raw -Encoding UTF8 }
function ContentHash([string]$path) {
    # Hash nội dung UTF-8, bỏ BOM và chuẩn hóa CRLF thành LF để đối chiếu sau checkout.
    $body=[IO.File]::ReadAllText((Join-Path $repo $path),[Text.UTF8Encoding]::new($false,$true)).Replace("`r`n","`n")
    $sha=[Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash([Text.UTF8Encoding]::new($false).GetBytes($body))) -replace '-','') }
    finally { $sha.Dispose() }
}
function SqlErrorNumbers($errorRecord) {
    $ex=$errorRecord.Exception
    while($ex) {
        if($ex -is [System.Data.SqlClient.SqlException]) { foreach($item in $ex.Errors) { [int]$item.Number } }
        $ex=$ex.InnerException
    }
}
function JsonFile([string]$name, $value) {
    [IO.File]::WriteAllText((Join-Path $OutputDirectory $name),($value | ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
}

if($CheDo -eq 'ThuNho') {
    if(-not $PSBoundParameters.ContainsKey('TuNgay')) { $TuNgay=[datetime]'2026-10-26' }
    if(-not $PSBoundParameters.ContainsKey('DenNgay')) { $DenNgay=[datetime]'2026-11-22' }
    if(-not $PSBoundParameters.ContainsKey('SoHoiVien')) { $SoHoiVien=48 }
    if(-not $PSBoundParameters.ContainsKey('SoBuoiMoiNgay')) { $SoBuoiMoiNgay=20 }
    if(-not $PSBoundParameters.ContainsKey('SoLichHuyMoiNgay')) { $SoLichHuyMoiNgay=3 }
    if(-not $PSBoundParameters.ContainsKey('SoLichCho')) { $SoLichCho=8 }
}
if($CheDo -eq 'Ghep') {
    if($TenCsdl -notmatch '^[A-Za-z][A-Za-z0-9_]{0,127}$' -or $TenCsdl -in @('master','model','msdb','tempdb')) { throw 'Ghep cần tên CSDL dữ liệu thử cụ thể.' }
    if(-not $NguonCsv -or -not (Test-Path -LiteralPath $NguonCsv -PathType Leaf)) { throw 'Ghep cần CSV ánh xạ mã nền đã được Quyên chuẩn bị.' }
    if($GiuCsdlThu) { throw 'GiuCsdlThu chỉ dành cho CSDL GUID do script tự tạo.' }
} else {
    if($TenCsdl -or $NguonCsv) { throw 'ThuNho/BoLon tự tạo CSDL riêng; không nhận TenCsdl/NguonCsv.' }
    $TenCsdl='FitLife_Task9_PT_Test_'+[guid]::NewGuid().ToString('N')
}
if($SoHoiVien -le 0 -or $SoBuoiMoiNgay -le 0 -or $SoBuoiMoiNgay -gt $SoHoiVien -or $SoLichHuyMoiNgay -lt 0 -or $SoLichHuyMoiNgay -gt $SoBuoiMoiNgay -or $SoLichCho -lt 0 -or $TuNgay.Date -gt $DenNgay.Date -or $DenNgay.Date -gt $NgayChot.Date) { throw 'Tham số kỳ dữ liệu/số lượng không hợp lệ.' }
if(-not $OutputDirectory) { $OutputDirectory=Join-Path $repo ('data-gen/output/task9-pt/'+$CheDo.ToLowerInvariant()) }
$OutputDirectory=[IO.Path]::GetFullPath($OutputDirectory)
$null=New-Item -ItemType Directory -Path $OutputDirectory -Force
$report['TenCsdl']=$TenCsdl
$report['ServerInstance']=$ServerInstance
$report['ThamSo']=[ordered]@{ TuNgay=$TuNgay.ToString('yyyy-MM-dd'); DenNgay=$DenNgay.ToString('yyyy-MM-dd'); NgayChot=$NgayChot.ToString('yyyy-MM-dd'); SoHoiVien=$SoHoiVien; SoBuoiMoiNgay=$SoBuoiMoiNgay; SoLichHuyMoiNgay=$SoLichHuyMoiNgay; SoLichCho=$SoLichCho }
try {
    Note "Task9 PT v1; chế độ $CheDo; CSDL $TenCsdl."
    $master=Connection 'master'; $master.Open()
    if($CheDo -ne 'Ghep') {
        Sql "CREATE DATABASE [$TenCsdl];" $master; $created=$true
        Sql "ALTER DATABASE [$TenCsdl] SET COMPATIBILITY_LEVEL=160;" $master
    }
    $db=Connection $TenCsdl; $db.Open()
    Sql 'SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'
    $report['MoiTruong']=@(Rows "SELECT CONVERT(nvarchar(128),SERVERPROPERTY('ProductVersion')) AS PhienBanSQL, CONVERT(nvarchar(128),SERVERPROPERTY('Edition')) AS Edition, compatibility_level AS Compatibility FROM sys.databases WHERE name=DB_NAME();")[0]
    $phienBanSQL=$report['MoiTruong'].PhienBanSQL
    $compatibility=$report['MoiTruong'].Compatibility
    # Nhận thêm SQL Server 17.x; Ghep giữ nguyên compatibility của CSDL đích.
    if($phienBanSQL -notmatch '^(16|17)\.' -or
       ($compatibility -ne 160 -and -not ($phienBanSQL -like '17.*' -and $compatibility -eq 170))) {
        throw "Bộ sinh này yêu cầu SQL Server 16.x với compatibility 160 hoặc 17.x với compatibility 160/170. Hiện tại: SQL Server $phienBanSQL, compatibility $compatibility."
    }
    if($created) {
        $raw=ReadRepo 'sql/01-schema/Final.sql'
        $prefix=[regex]::new('(?is)\A\s*USE\s+master\s*;?\s*\r?\n\s*GO\s*\r?\n\s*CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*\r?\n\s*GO\s*\r?\n\s*USE\s+FitLifeHubDB\s*;\s*\r?\n\s*GO\s*\r?\n')
        if(-not $prefix.IsMatch($raw)) { throw 'Preamble Final.sql đã đổi; cần kiểm tra trước khi chạy.' }
        $ddl=$prefix.Replace($raw,'',1)
        if($ddl -match '(?i)\bUSE\s|\bCREATE\s+DATABASE\b') { throw 'DDL còn lệnh đổi/tạo CSDL.' }
        Batches $ddl
        foreach($file in @('sp-dat-lich-hen-pt.sql','sp-huy-lich-hen-pt.sql','sp-hoan-thanh-buoi-pt.sql','sp-luu-inbody.sql','task7-truy-van-pt.sql')) { Batches (ReadRepo "sql/04-procedure-function/$file") }
        Batches (ReadRepo 'sql/05-trigger/task7-bao-ve-pt.sql')
        Batches (ReadRepo 'sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql')
    }
    Sql @'
CREATE TABLE #Task9PTConfig(TuNgay date,DenNgay date,NgayChot date,SoHoiVien int,SoBuoiMoiNgay int,SoLichHuyMoiNgay int,SoLichCho int);
CREATE TABLE #Task9PTNguon(ThuTuHV int NOT NULL,ThuTuDK int NOT NULL,MaDK int NOT NULL,MaHLV int NOT NULL,MaCa int NOT NULL,PRIMARY KEY(ThuTuHV,ThuTuDK),UNIQUE(MaDK));
CREATE TABLE #Task9PTThongKe(TenBang nvarchar(128),SoDong bigint);
CREATE TABLE #Task9PTMaMau(Loai nvarchar(80),MaHV int,MaHLV int,MaDK int,MaLichHen int,MaBuoiTap int NULL,MaInBody int NULL,NgayTap date,MaCa int);
CREATE TABLE #Task9PTPhanBo(Nam int,Thang int,MaCN int,TrangThai nvarchar(20),SoDong bigint);
'@
    $cfg=$db.CreateCommand()
    $cfg.CommandText='INSERT #Task9PTConfig VALUES(@tu,@den,@chot,@hv,@buoi,@huy,@cho);'
    foreach($pair in @(@('tu',$TuNgay.Date),@('den',$DenNgay.Date),@('chot',$NgayChot.Date),@('hv',$SoHoiVien),@('buoi',$SoBuoiMoiNgay),@('huy',$SoLichHuyMoiNgay),@('cho',$SoLichCho))) { $null=$cfg.Parameters.AddWithValue('@'+$pair[0],$pair[1]) }
    try { $null=$cfg.ExecuteNonQuery() } finally { $cfg.Dispose() }
    if($created) {
        Note 'Tạo mã nền giả lập riêng để thử bộ sinh; không thay thế seed chung.'
        Sql (ReadRepo 'data-gen/task9-pt/fixture-nen.sql')
    } else {
        $source=Import-Csv -LiteralPath $NguonCsv -Encoding UTF8
        $table=[System.Data.DataTable]::new()
        foreach($col in @('ThuTuHV','ThuTuDK','MaDK','MaHLV','MaCa')) { $null=$table.Columns.Add($col,[int]) }
        foreach($row in $source) {
            $values=foreach($col in $table.Columns) {
                $v=0
                if(-not [int]::TryParse([string]$row.($col.ColumnName),[ref]$v) -or $v -le 0) { throw "CSV có mã/thứ tự không hợp lệ tại cột $($col.ColumnName)." }
                $v
            }
            $null=$table.Rows.Add([object[]]$values)
        }
        $bulk=[System.Data.SqlClient.SqlBulkCopy]::new($db); $bulk.DestinationTableName='#Task9PTNguon'
        try { $bulk.WriteToServer($table) } finally { $bulk.Dispose(); $table.Dispose() }
    }
    $sourceRows=@(Rows 'SELECT ThuTuHV,ThuTuDK,MaDK,MaHLV,MaCa FROM #Task9PTNguon ORDER BY ThuTuHV,ThuTuDK;')
    $sourceRows | Export-Csv -LiteralPath (Join-Path $OutputDirectory 'anh-xa-nguon.csv') -NoTypeInformation -Encoding UTF8
    $report['SoDangKyNguon']=$sourceRows.Count
    $report['SHA256']=[ordered]@{}
    $report['SHA256NoiDung']=[ordered]@{}
    $report['QuyUocHashNoiDung']='UTF-8 không BOM; CRLF đổi thành LF; giữ nguyên nội dung và khoảng trắng khác.'
    $report['Nguon']='Các file trong working tree tại lúc chạy; không suy ra chỉ từ commit hoặc tên nhánh.'
    $dependencyFiles=@('sql/01-schema/Final.sql','data-gen/task9-pt/sinh-pt.sql','data-gen/task9-pt/fixture-nen.sql','data-gen/task9-pt/doi-soat.sql','scripts/tao-task9-pt.ps1',
        'sql/04-procedure-function/sp-dat-lich-hen-pt.sql','sql/04-procedure-function/sp-huy-lich-hen-pt.sql',
        'sql/04-procedure-function/sp-hoan-thanh-buoi-pt.sql','sql/04-procedure-function/sp-luu-inbody.sql',
        'sql/04-procedure-function/task7-truy-van-pt.sql','sql/05-trigger/task7-bao-ve-pt.sql',
        'sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql')
    foreach($file in $dependencyFiles) {
        $report['SHA256'][$file]=(Get-FileHash -LiteralPath (Join-Path $repo $file) -Algorithm SHA256).Hash
        $report['SHA256NoiDung'][$file]=ContentHash $file
    }
    if($CheDo -eq 'ThuNho') {
        # Cố ý gây lỗi sau khi đã ghi lịch/buổi/hoa hồng và trừ số dư.
        Sql "CREATE TRIGGER dbo.trg_Task9_ProbeRollback ON dbo.CHI_SO_THE_HINH AFTER INSERT AS THROW 60190,N'Fixture rollback Task9',1;"
        $rollbackRejected=$false
        try { Sql (ReadRepo 'data-gen/task9-pt/sinh-pt.sql') }
        catch { if(@(SqlErrorNumbers $_) -contains 60190) { $rollbackRejected=$true } else { throw } }
        finally { Sql 'DROP TRIGGER dbo.trg_Task9_ProbeRollback;' }
        if(-not $rollbackRejected) { throw 'Ca gây lỗi ghi InBody chưa bị từ chối.' }
        $probe=@(Rows @'
SELECT (SELECT COUNT_BIG(*) FROM dbo.LICH_HEN_PT)+(SELECT COUNT_BIG(*) FROM dbo.CHI_TIET_BUOI_TAP)
 +(SELECT COUNT_BIG(*) FROM dbo.HOA_HONG_BUOI_TAP)+(SELECT COUNT_BIG(*) FROM dbo.CHI_SO_THE_HINH)
 +(SELECT COUNT_BIG(*) FROM dbo.DANG_KY_GOI WHERE SoBuoiConLai<>SoBuoiTong OR TrangThai<>N'DangHoatDong') SoLoi;
'@)[0]
        if($probe.SoLoi -ne 0) { throw 'Lỗi InBody chưa hoàn nguyên toàn bộ lượt sinh.' }
        $report['ThuRollback']='LoiInBody_HoanNguyenLichBuoiHoaHongVaSoDu'
        Note 'PASS: lỗi cố ý khi ghi InBody hoàn nguyên lịch, buổi, hoa hồng và số dư.'
    }
    Note 'Sinh lịch, buổi, hoa hồng và InBody; kiểm tra trong cùng giao dịch.'
    Sql (ReadRepo 'data-gen/task9-pt/sinh-pt.sql')
    $report['SoDong']=@(Rows 'SELECT TenBang,SoDong FROM #Task9PTThongKe ORDER BY TenBang;')
    $report['MaMau']=@(Rows 'SELECT m.*,d.MaCN FROM #Task9PTMaMau m JOIN dbo.DANG_KY_GOI d ON d.MaDK=m.MaDK ORDER BY m.Loai,m.MaHV;')
    $distribution=@(Rows 'SELECT * FROM #Task9PTPhanBo ORDER BY Nam,Thang,MaCN,TrangThai;')
    JsonFile 'phan-bo.json' $distribution
    $report['TheoThang']=@(Rows 'SELECT Nam,Thang,TrangThai,SUM(SoDong) SoDong FROM #Task9PTPhanBo GROUP BY Nam,Thang,TrangThai ORDER BY Nam,Thang,TrangThai;')
    $report['TheoChiNhanh']=@(Rows 'SELECT MaCN,TrangThai,SUM(SoDong) SoDong FROM #Task9PTPhanBo GROUP BY MaCN,TrangThai ORDER BY MaCN,TrangThai;')
    $report['KiemTra']=@(Rows (ReadRepo 'data-gen/task9-pt/doi-soat.sql'))
    if(@($report['KiemTra'] | Where-Object { $_.SoLoi -ne 0 }).Count) { throw 'Đối soát sau nạp phát hiện dữ liệu lệch.' }
    Note ('PASS: '+$report['KiemTra'].Count+' phép đối soát; số dòng và mã mẫu đã xuất JSON.')
    # Thử gọi lại chỉ trên fixture: phải từ chối, không nhân đôi hoặc sửa số dư.
    if($created) {
        $snapshot='SELECT (SELECT COUNT_BIG(*) FROM dbo.LICH_HEN_PT) Lich,(SELECT COUNT_BIG(*) FROM dbo.CHI_TIET_BUOI_TAP) Buoi,(SELECT COUNT_BIG(*) FROM dbo.HOA_HONG_BUOI_TAP) HoaHong,(SELECT COUNT_BIG(*) FROM dbo.CHI_SO_THE_HINH) InBody,(SELECT SUM(CONVERT(bigint,SoBuoiConLai)) FROM dbo.DANG_KY_GOI) ConLai;'
        $before=@(Rows $snapshot)[0]
        Sql 'DELETE #Task9PTThongKe; DELETE #Task9PTMaMau; DELETE #Task9PTPhanBo;'
        $rejected=$false
        try { Sql (ReadRepo 'data-gen/task9-pt/sinh-pt.sql') } catch { $codes=@(SqlErrorNumbers $_); if(($codes -contains 60008) -or ($codes -contains 60010)) { $rejected=$true } else { throw } }
        if(-not $rejected) { throw 'Chạy lại chưa bị từ chối như hợp đồng.' }
        $after=@(Rows $snapshot)[0]
        foreach($key in @('Lich','Buoi','HoaHong','InBody','ConLai')) { if($before.$key -ne $after.$key) { throw "Chạy lại làm đổi $key." } }
        $report['GoiLai']='TuChoi_KhongDoiSoDongVaSoDu'
        Note 'PASS: gọi lại bị từ chối; lịch và số dư không đổi.'
    }
    $report['TrangThai']='Dat'
} catch {
    $failure=$_; $report['TrangThai']='Loi'; $report['Loi']=$_.Exception.Message
    Note ('FAIL: '+$_.Exception.Message)
} finally {
    if($db) { $db.Dispose() }
    $report['CsdlDaXoa']=$false
    if($created -and (-not $GiuCsdlThu -or $failure)) {
        try {
            if($TenCsdl -cnotmatch '^FitLife_Task9_PT_Test_[a-f0-9]{32}$') { throw 'Tên CSDL không thuộc fixture; từ chối xóa.' }
            if($master.State -ne 'Open') { $master.Open() }
            Sql "ALTER DATABASE [$TenCsdl] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$TenCsdl];" $master
            $report['CsdlDaXoa']=$true; Note 'Đã xóa đúng CSDL GUID do lượt chạy tạo.'
        } catch { if(-not $failure) { $failure=$_ }; $report['TrangThai']='Loi'; Note ('FAIL dọn CSDL: '+$_.Exception.Message) }
    } elseif($created) { Note "Giữ CSDL thử $TenCsdl để tra cứu các mã mẫu; không phải CSDL chung." }
    if($master) { $master.Dispose() }
    $report['KetThucUTC']=[datetime]::UtcNow.ToString('o')
    JsonFile 'ket-qua.json' $report
    [IO.File]::WriteAllLines((Join-Path $OutputDirectory 'kiem-thu.txt'),$evidence,[Text.UTF8Encoding]::new($false))
}
if($failure) { throw $failure }
