<# Task 9 — Vỹ: đối soát trước, đo KB2/KB6 từ 24/11/2026 (UTC+7).
Chỉ thao tác CSDL GUID do bộ sinh Task 9 tạo. Không đo trên CSDL chung.
#>
param(
    [ValidateSet('DoiSoat','Do')][string]$CheDo='DoiSoat',
    [string]$ServerInstance='.\MSSQL2022',
    [string]$ManifestDuLieu='data-gen/task9-pt/ket-qua-bo-lon.json',
    [string]$NguonCsv='data-gen/output/task9-pt/bolon/anh-xa-nguon.csv',
    [string]$ThuMucMinhChung='minh-chung',
    [string]$ThuMucDoiSoat='sql/06-benchmark/task9-pt'
)
$ErrorActionPreference='Stop'
$repo=Split-Path -Parent $PSScriptRoot
$todayVN=[DateTimeOffset]::UtcNow.ToOffset([TimeSpan]::FromHours(7)).Date
if($CheDo -eq 'Do' -and $todayVN -lt [datetime]'2026-11-24') {
    throw 'Lượt đo chính thức chỉ bắt đầu từ 24/11/2026 theo UTC+7. Hôm nay dùng -CheDo DoiSoat.'
}
. (Join-Path $PSScriptRoot 'task9-pt-thu-thap.ps1')
. (Join-Path $PSScriptRoot 'task9-pt-dong-thoi.ps1')
$settings='SET NOCOUNT ON; SET LANGUAGE us_english; SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'
$work=Join-Path $repo ('data-gen/output/task9-pt/do-thu-'+[guid]::NewGuid().ToString('N'))
$db=$null; $callDb=$null; $master=$null; $testDb=$null; $owned=$false; $originalAB=$null; $failure=$null
$report=[ordered]@{PhienBan='task9-pt-measure-v1';CheDo=$CheDo;BatDauUTC=[datetime]::UtcNow.ToString('o');NgayVN=$todayVN.ToString('yyyy-MM-dd');TrangThai='DangChay';DaThuSoDoChinhThuc=$false}
$liveBookings=[Collections.Generic.HashSet[int]]::new()
$raceResults=[Collections.Generic.List[object]]::new()
$allRuns=[Collections.Generic.List[object]]::new()
if($CheDo -eq 'Do'){
    $runId='task9-pt_'+[DateTimeOffset]::UtcNow.ToOffset([TimeSpan]::FromHours(7)).ToString('yyyyMMdd_HHmmss')+'_'+[guid]::NewGuid().ToString('N').Substring(0,8)
    $evidenceRoot=[IO.Path]::GetFullPath((Join-Path $repo $ThuMucMinhChung));$report['MaPhepDo']=$runId
}
function T9Note([string]$value){Write-Host $value}
function T9Connection([string]$catalog){
    $b=[System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $b['Data Source']=$ServerInstance;$b['Initial Catalog']=$catalog;$b['Integrated Security']=$true
    $b['Encrypt']=$true;$b['TrustServerCertificate']=$true;$b['Connect Timeout']=5;$b['Pooling']=$false
    return [System.Data.SqlClient.SqlConnection]::new($b.ConnectionString)
}
function T9Sql([string]$text,$connection=$db){
    $c=$connection.CreateCommand();$c.CommandText=$text;$c.CommandTimeout=180
    try{$null=$c.ExecuteNonQuery()}finally{$c.Dispose()}
}
function T9Rows([string]$text,$connection=$db){
    $c=$connection.CreateCommand();$c.CommandText=$text;$c.CommandTimeout=180
    $a=[System.Data.SqlClient.SqlDataAdapter]::new($c);$t=[System.Data.DataTable]::new()
    try{$null=$a.Fill($t);foreach($r in $t.Rows){$o=[ordered]@{};foreach($col in $t.Columns){$v=$r[$col.ColumnName];if($v -is [DBNull]){$v=$null}elseif($v -is [datetime]){$v=$v.ToString('yyyy-MM-ddTHH:mm:ss.fffffff',[Globalization.CultureInfo]::InvariantCulture)};$o[$col.ColumnName]=$v};[pscustomobject]$o}}
    finally{$a.Dispose();$c.Dispose();$t.Dispose()}
}
function T9Json($value){return ConvertTo-Json -InputObject $value -Depth 28 -Compress}
function T9Write([string]$path,$value){
    $full=[IO.Path]::GetFullPath($path);$null=New-Item -ItemType Directory -Path (Split-Path -Parent $full) -Force
    [IO.File]::WriteAllText($full,(ConvertTo-Json -InputObject $value -Depth 32),[Text.UTF8Encoding]::new($false))
}
function T9Median($values){$sorted=@($values|Sort-Object);if($sorted.Count -ne 5){throw 'Trung vị cần đúng năm lượt đo.'};return $sorted[2]}
function T9ContentHash([string]$path){
    $body=[IO.File]::ReadAllText($path,[Text.UTF8Encoding]::new($false,$true)).Replace("`r`n","`n")
    $sha=[Security.Cryptography.SHA256]::Create()
    try{return [BitConverter]::ToString($sha.ComputeHash([Text.UTF8Encoding]::new($false).GetBytes($body))) -replace '-',''}finally{$sha.Dispose()}
}
function T9StateSummary([string]$snapshot){
    $state=ConvertFrom-Json $snapshot
    return [ordered]@{
        DangKy=@(foreach($row in $state.DangKy){[pscustomobject]@{
            MaDK=$row.MaDK;MaHV=$row.MaHV;TrangThai=$row.TrangThai
            SoBuoiConLai=$row.SoBuoiConLai;SoDaDat=$row.SoDaDat
            SoBuoiKhaDung=([long]$row.SoBuoiConLai-[long]$row.SoDaDat)
        }})
        SoLichCuaCacDangKy=@($state.Lich).Count
        TongSoDong=$state.Tong
    }
}
function T9TrialIndexSize {
    return @(T9Rows @'
SELECT i.name,SUM(p.row_count) SoDong,SUM(p.used_page_count)*8 UsedKB,
 SUM(p.reserved_page_count)*8 ReservedKB
FROM sys.indexes i JOIN sys.dm_db_partition_stats p
 ON p.object_id=i.object_id AND p.index_id=i.index_id
WHERE i.object_id=OBJECT_ID(N'dbo.LICH_HEN_PT')
 AND i.name IN(N'IX_TASK7_PT_DaDat_MaDK',N'IX_TASK7_PT_HLV_NgayTap')
GROUP BY i.name ORDER BY i.name;
'@)
}
function T9IndexSnapshot([switch]$ProtectedOnly){
    $filter=if($ProtectedOnly){"AND i.name IN(N'UQ_LICH_HEN_PT_HLV_NgayTap_MaCa',N'UQ_LICH_HEN_PT_HV_NgayTap_MaCa')"}else{''}
    return @(T9Rows @"
SELECT i.name,i.type_desc,i.is_unique,i.is_disabled,i.has_filter,i.filter_definition,
 c.name AS Cot,ic.key_ordinal,ic.is_included_column,ic.is_descending_key
FROM sys.indexes i JOIN sys.index_columns ic ON ic.object_id=i.object_id AND ic.index_id=i.index_id
 JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
WHERE i.object_id=OBJECT_ID(N'dbo.LICH_HEN_PT') $filter
ORDER BY i.name,ic.key_ordinal,c.name;
"@)
}
function T9AB([string]$variant){
    $action=if($variant -eq 'B'){'AP_DUNG_B'}else{'KHOI_PHUC_A'}
    $raw=Get-Content -LiteralPath (Join-Path $repo 'sql/02-index/task7-pt-ab.sql') -Raw -Encoding UTF8
    $a="DECLARE @HanhDong NVARCHAR(20) = N'KIEM_TRA';";$b='DECLARE @XacNhanCSDL SYSNAME = NULL;'
    if(-not $raw.Contains($a) -or -not $raw.Contains($b)){throw 'Hợp đồng script index A/B đã đổi.'}
    T9Sql ($raw.Replace($a,"DECLARE @HanhDong NVARCHAR(20) = N'$action';").Replace($b,'DECLARE @XacNhanCSDL SYSNAME = DB_NAME();'))
    if((T9Json (T9IndexSnapshot -ProtectedOnly)) -cne $protectedBaseline){throw 'Hai unique filtered index đã đổi trong A/B.'}
}
function T9Snapshot {
    return T9Json ([ordered]@{
        DangKy=@(T9Rows "SELECT d.*,(SELECT COUNT_BIG(*) FROM dbo.LICH_HEN_PT l WHERE l.MaDK=d.MaDK AND l.TrangThai=N'DaDat') SoDaDat FROM dbo.DANG_KY_GOI d WHERE d.MaDK IN ($dkList) ORDER BY d.MaDK;")
        Lich=@(T9Rows "SELECT * FROM dbo.LICH_HEN_PT WHERE MaDK IN ($dkList) ORDER BY MaLichHen;")
        Tong=@(T9Rows 'SELECT (SELECT COUNT_BIG(*) FROM dbo.LICH_HEN_PT) Lich,(SELECT COUNT_BIG(*) FROM dbo.CHI_TIET_BUOI_TAP) Buoi,(SELECT COUNT_BIG(*) FROM dbo.HOA_HONG_BUOI_TAP) HoaHong,(SELECT COUNT_BIG(*) FROM dbo.CHI_SO_THE_HINH) InBody;')
    })
}
function T9DeleteBooking([int]$id){
    if(-not $liveBookings.Contains($id)){throw 'Mã lịch không thuộc lượt gọi của runner.'}
    $p=$booking
    T9Sql @"
IF DB_NAME()<>N'$testDb' THROW 60300,N'CSDL reset đã thay đổi.',1;
IF EXISTS(SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen=$id) THROW 60301,N'Lịch thử có chi tiết; dừng reset.',1;
DELETE dbo.LICH_HEN_PT WHERE MaLichHen=$id AND MaHV=$($p.MaHV) AND MaDK=$($p.MaDK)
 AND MaHLV=$($p.MaHLV) AND MaCN=$($p.MaCN) AND MaCa=$($p.MaCa)
 AND NgayTap=CONVERT(date,'$($p.NgayTap.ToString('yyyyMMdd'))',112) AND TrangThai=N'DaDat';
IF @@ROWCOUNT<>1 THROW 60302,N'Không xóa đúng một lịch vừa tạo.',1;
"@
    $null=$liveBookings.Remove($id)
}
function T9Invoke([string]$operation,[string]$prefix='', [switch]$Metrics,[switch]$Plan){
    $p=if($operation -eq 'KB2'){$booking}else{$view}
    $before=T9Snapshot;$id=$null;$result=$null
    try{
        $result=Invoke-Task9PtCall -Connection $callDb -ObserverConnection $db -Operation $operation -Parameters $p -OutputPrefix $prefix -CollectMetrics:$Metrics -CollectPlan:$Plan
        if($operation -eq 'KB2'){
            $id=[int]$result.MaLichHen;if($id -le 0){throw 'SP đặt lịch không trả mã OUTPUT.'};$null=$liveBookings.Add($id)
            $rows=@(T9Rows "SELECT l.MaHV,l.MaDK,l.MaHLV,l.MaCN,l.NgayTap,l.MaCa,l.TrangThai,l.ThoiDiemHuy,d.SoBuoiConLai,(SELECT COUNT_BIG(*) FROM dbo.LICH_HEN_PT x WHERE x.MaDK=l.MaDK AND x.TrangThai=N'DaDat') SoDaDat FROM dbo.LICH_HEN_PT l JOIN dbo.DANG_KY_GOI d ON d.MaDK=l.MaDK WHERE l.MaLichHen=$id;")
            if($rows.Count -ne 1){throw 'Không tìm thấy đúng một lịch OUTPUT.'};$r=$rows[0]
            foreach($name in @('MaHV','MaDK','MaHLV','MaCN','MaCa')){if($r.$name -ne $p.$name){throw "Lịch sai $name."}}
            if($r.TrangThai -ne 'DaDat' -or $r.ThoiDiemHuy -or $r.SoBuoiConLai -ne 1 -or $r.SoDaDat -ne 1 -or $r.NgayTap.Substring(0,10) -cne $p.NgayTap.ToString('yyyy-MM-dd')){throw 'Đặt lịch sai trạng thái/số buổi/giữ chỗ/ngày.'}
            $result|Add-Member -NotePropertyName ChuKyNghiepVu -NotePropertyValue (T9Json $rows)
        }else{$result|Add-Member -NotePropertyName ChuKyNghiepVu -NotePropertyValue (T9Json $result.Results)}
    }catch{
        # Collector giữ OUTPUT nếu lỗi phát sinh sau khi SP đã commit.
        $ex=$_.Exception
        while($ex){if($ex.Data.Contains('Task9MaLichHen')){$id=[int]$ex.Data['Task9MaLichHen'];if($id -gt 0){$null=$liveBookings.Add($id)};break};$ex=$ex.InnerException}
        throw
    }finally{
        if($id -and $liveBookings.Contains($id)){T9DeleteBooking $id}
    }
    $afterReset=T9Snapshot
    if($afterReset -cne $before){throw "$operation chưa khôi phục trạng thái đầu lượt."}
    $result|Add-Member -NotePropertyName DoiSoatTrangThai -NotePropertyValue ([ordered]@{
        Truoc=(T9StateSummary $before)
        SauGiaoDich=$(if($operation -eq 'KB2'){[ordered]@{
            MaLichHen=$id;LichVaSoBuoi=$rows
            SoBuoiKhaDung=([long]$rows[0].SoBuoiConLai-[long]$rows[0].SoDaDat)
        }}else{[ordered]@{ThaoTac='ChiDoc';GhiDuLieu=$false}})
        SauKhoiPhuc=(T9StateSummary $afterReset)
    })
    $result|Add-Member -NotePropertyName DaKhoiPhuc -NotePropertyValue $true
    return $result
}
function T9CanonicalDefinition([string]$s){return ([regex]::Replace($s.Replace("`r`n","`n"),'(?i)CREATE\s+(?:OR\s+ALTER\s+)?(PROCEDURE|TRIGGER)\b','CREATE $1')).Trim()}
try{
    $null=New-Item -ItemType Directory -Path $work -Force
    if($CheDo -eq 'DoiSoat'){
        & (Join-Path $PSScriptRoot 'tao-task9-pt.ps1') -CheDo ThuNho -ServerInstance $ServerInstance -GiuCsdlThu -OutputDirectory (Join-Path $work 'seed')
        $source=Get-Content -LiteralPath (Join-Path $work 'seed/ket-qua.json') -Raw -Encoding UTF8|ConvertFrom-Json
        $testDb=$source.TenCsdl;$owned=$true;$sourceCsv=Join-Path $work 'seed/anh-xa-nguon.csv'
    }else{
        $source=Get-Content -LiteralPath ([IO.Path]::GetFullPath((Join-Path $repo $ManifestDuLieu))) -Raw -Encoding UTF8|ConvertFrom-Json
        $testDb=$source.TenCsdl;$sourceCsv=[IO.Path]::GetFullPath((Join-Path $repo $NguonCsv))
        if($source.TrangThai -ne 'Dat' -or $source.CsdlDaXoa){throw 'Manifest cần thuộc bộ lớn đã đạt và còn CSDL.'}
    }
    if($testDb -cnotmatch '^FitLife_Task9_PT_Test_[a-f0-9]{32}$'){throw 'Runner chỉ nhận CSDL GUID thử của bộ sinh Task 9.'}
    $master=T9Connection 'master';$master.Open();$db=T9Connection $testDb;$db.Open();$callDb=T9Connection $testDb;$callDb.Open()
    T9Sql $settings;T9Sql $settings $callDb
    $sid1=@(T9Rows 'SELECT @@SPID AS Id;')[0].Id;$sid2=@(T9Rows 'SELECT @@SPID AS Id;' $callDb)[0].Id
    if(@(T9Rows "SELECT session_id FROM sys.dm_exec_sessions WHERE is_user_process=1 AND database_id=DB_ID() AND session_id NOT IN($sid1,$sid2);").Count){throw 'CSDL đo đang có phiên người dùng khác; đóng các phiên đó trước.'}
    T9Sql "DECLARE @r int; EXEC @r=sys.sp_getapplock @Resource=N'FitLifeHub.Task9PTMeasure',@LockMode=N'Exclusive',@LockOwner=N'Session',@LockTimeout=0; IF @r<0 THROW 60303,N'Có runner PT khác đang dùng CSDL này.',1;"
    $report['CSDL']=$testDb;$report['ServerInstance']=$ServerInstance
    $report['DuLieu']=[ordered]@{PhienBan=$source.PhienBan;ThamSo=$source.ThamSo;ManifestSHA256=if($CheDo -eq 'DoiSoat'){(Get-FileHash -LiteralPath (Join-Path $work 'seed/ket-qua.json') -Algorithm SHA256).Hash}else{(Get-FileHash -LiteralPath (Join-Path $repo $ManifestDuLieu) -Algorithm SHA256).Hash};AnhXaSHA256=(Get-FileHash -LiteralPath $sourceCsv -Algorithm SHA256).Hash}
    $report['NguonNoiDungLF']=[ordered]@{}
    foreach($path in @('scripts/do-task9-pt.ps1','scripts/lay-schema-thu.ps1','scripts/task9-pt-thu-thap.ps1','scripts/task9-pt-dong-thoi.ps1',
        'sql/02-index/task7-pt-ab.sql','sql/01-schema/Final.sql',
        'sql/04-procedure-function/sp-dat-lich-hen-pt.sql','sql/04-procedure-function/task7-truy-van-pt.sql',
        'sql/05-trigger/task7-bao-ve-pt.sql')){$report.NguonNoiDungLF[$path]=T9ContentHash (Join-Path $repo $path)}
    $report['MoiTruong']=@(T9Rows "SELECT CONVERT(nvarchar(128),SERVERPROPERTY('ProductVersion')) Version,CONVERT(nvarchar(128),SERVERPROPERTY('Edition')) Edition,compatibility_level,@@LANGUAGE NgonNgu FROM sys.databases WHERE name=DB_NAME();")
    if($report.MoiTruong[0].Version -notlike '16.*' -or $report.MoiTruong[0].compatibility_level -ne 160){throw 'Cần SQL Server 2022, compatibility 160.'}
    $report['May']=@(T9Rows 'SELECT cpu_count,hyperthread_ratio,physical_memory_kb,committed_kb,scheduler_count FROM sys.dm_os_sys_info;')
    $report['SoDong']=@(T9Rows "SELECT N'LICH_HEN_PT' TenBang,COUNT_BIG(*) SoDong FROM dbo.LICH_HEN_PT UNION ALL SELECT N'CHI_TIET_BUOI_TAP',COUNT_BIG(*) FROM dbo.CHI_TIET_BUOI_TAP UNION ALL SELECT N'CHI_SO_THE_HINH',COUNT_BIG(*) FROM dbo.CHI_SO_THE_HINH;")
    foreach($item in $report.SoDong){$expected=@($source.SoDong|Where-Object {$_.TenBang -eq $item.TenBang});if($expected.Count -ne 1 -or $expected[0].SoDong -ne $item.SoDong){throw "Số dòng $($item.TenBang) không khớp manifest dữ liệu."}}
    if($CheDo -eq 'Do' -and @($report.SoDong|Where-Object {$_.TenBang -in @('LICH_HEN_PT','CHI_TIET_BUOI_TAP') -and $_.SoDong -lt 500000}).Count){throw 'Chế độ Do cần bộ lớn, ít nhất 500.000 lịch và buổi; dùng DoiSoat để kiểm fixture.'}
    $installedChecks=[Collections.Generic.List[object]]::new()
    foreach($pair in @(@('sp_DatLichHenPT','sql/04-procedure-function/sp-dat-lich-hen-pt.sql'),@('sp_XemLichDayPT','sql/04-procedure-function/task7-truy-van-pt.sql'))){
        $file=Get-Content -LiteralPath (Join-Path $repo $pair[1]) -Raw -Encoding UTF8
        $rx='(?ims)^CREATE OR ALTER PROCEDURE dbo\.'+[regex]::Escape($pair[0])+'\b.*?(?=^GO\s*$|\z)'
        $m=[regex]::Match($file,$rx);$installed=@(T9Rows "SELECT definition FROM sys.sql_modules WHERE object_id=OBJECT_ID(N'dbo.$($pair[0])');")
        if(-not $m.Success -or $installed.Count -ne 1 -or (T9CanonicalDefinition $m.Value) -cne (T9CanonicalDefinition $installed[0].definition)){throw "SP trong CSDL khác nguồn repo: $($pair[0])."}
        $installedChecks.Add([pscustomobject]@{Loai='PROCEDURE';Ten=('dbo.'+$pair[0]);TepNguon=$pair[1];KhopNguon=$true})
    }
    $triggerFile='sql/05-trigger/task7-bao-ve-pt.sql'
    $triggerSource=Get-Content -LiteralPath (Join-Path $repo $triggerFile) -Raw -Encoding UTF8
    $triggers=[regex]::Matches($triggerSource,'(?ims)^CREATE OR ALTER TRIGGER dbo\.(?<name>\w+)\b.*?(?=^GO\s*$|\z)')
    if($triggers.Count -ne 6){throw 'Danh sách trigger bảo vệ PT đã đổi; rà lại bộ đo trước khi chốt.'}
    foreach($trigger in $triggers){
        $name=$trigger.Groups['name'].Value
        $installed=@(T9Rows "SELECT m.definition,t.is_disabled FROM sys.sql_modules m JOIN sys.triggers t ON t.object_id=m.object_id WHERE m.object_id=OBJECT_ID(N'dbo.$name');")
        if($installed.Count -ne 1 -or $installed[0].is_disabled -or (T9CanonicalDefinition $trigger.Value) -cne (T9CanonicalDefinition $installed[0].definition)){throw "Trigger trong CSDL khác nguồn hoặc bị tắt: $name."}
        $installedChecks.Add([pscustomobject]@{Loai='TRIGGER';Ten=('dbo.'+$name);TepNguon=$triggerFile;KhopNguon=$true;DangBat=$true})
    }
    $report['DoiTuongDaCai']=$installedChecks.ToArray()
    T9Sql 'CREATE TABLE #T9Map(ThuTuHV int,ThuTuDK int,MaDK int PRIMARY KEY,MaHLV int,MaCa int);'
    $table=[System.Data.DataTable]::new();foreach($name in @('ThuTuHV','ThuTuDK','MaDK','MaHLV','MaCa')){$null=$table.Columns.Add($name,[int])}
    foreach($row in (Import-Csv -LiteralPath $sourceCsv -Encoding UTF8)){$null=$table.Rows.Add([int]$row.ThuTuHV,[int]$row.ThuTuDK,[int]$row.MaDK,[int]$row.MaHLV,[int]$row.MaCa)}
    $bulk=[System.Data.SqlClient.SqlBulkCopy]::new($db);$bulk.DestinationTableName='#T9Map';try{$bulk.WriteToServer($table)}finally{$bulk.Dispose();$table.Dispose()}
    $date=$todayVN.AddDays(2);$dateSql=$date.ToString('yyyyMMdd')
    T9Sql "SELECT MaDK,COUNT_BIG(*) SoDaDat INTO #T9Held FROM dbo.LICH_HEN_PT WHERE TrangThai=N'DaDat' GROUP BY MaDK; CREATE UNIQUE CLUSTERED INDEX CX_T9Held ON #T9Held(MaDK);"
    $candidates=@(T9Rows @"
SELECT n.ThuTuHV,n.MaDK,n.MaHLV,d.MaHV,d.MaCN FROM #T9Map n
 JOIN dbo.DANG_KY_GOI d ON d.MaDK=n.MaDK
 JOIN dbo.HUAN_LUYEN_VIEN h ON h.MaHLV=n.MaHLV
 LEFT JOIN #T9Held held ON held.MaDK=d.MaDK
WHERE d.SoBuoiConLai=1 AND d.TrangThai=N'DangHoatDong' AND h.TrangThai=N'DangLamViec'
 AND d.NgayBatDau<='$dateSql' AND d.NgayHetHan IS NULL
 AND held.MaDK IS NULL
 AND (SELECT COUNT(*) FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=n.MaHLV AND dc.MaCN=d.MaCN AND dc.NgayBatDau<='$dateSql' AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>='$dateSql'))=1
ORDER BY n.ThuTuHV,n.ThuTuDK;
"@)
    if($candidates.Count -lt 2){throw 'Cần hai đăng ký/hội viên cùng chi nhánh, còn đúng một buổi và chưa giữ chỗ.'}
    $first=$null;$second=$null
    foreach($a in $candidates){$others=@($candidates|Where-Object {$_.MaCN -eq $a.MaCN -and $_.MaHV -ne $a.MaHV});if($others.Count){$first=$a;$second=$others[0];break}}
    if(-not $second){throw 'Chưa có hai hội viên cùng chi nhánh phù hợp.'}
    $slots=@(T9Rows @"
SELECT c.MaCa,c.GioBatDau,c.GioKetThuc FROM dbo.CA_DAY c JOIN dbo.CHI_NHANH cn ON cn.MaCN=$($first.MaCN)
WHERE c.GioBatDau>=cn.GioMoCua AND c.GioKetThuc<=cn.GioDongCua
 AND NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT l WHERE l.NgayTap='$dateSql' AND l.MaCa=c.MaCa AND l.TrangThai<>N'DaHuy' AND (l.MaHLV=$($first.MaHLV) OR l.MaHV IN($($first.MaHV),$($second.MaHV))))
ORDER BY c.GioBatDau,c.MaCa;
"@)
    if($slots.Count -lt 2 -or $slots[0].GioKetThuc -gt $slots[1].GioBatDau){throw 'Cần hai ca trống không chồng giờ.'}
    $booking=@{MaHV=[int]$first.MaHV;MaDK=[int]$first.MaDK;MaHLV=[int]$first.MaHLV;MaCN=[int]$first.MaCN;NgayTap=$date;MaCa=[int]$slots[0].MaCa}
    $rival=$booking.Clone();$rival.MaHV=[int]$second.MaHV;$rival.MaDK=[int]$second.MaDK
    $last=$booking.Clone();$last.MaCa=[int]$slots[1].MaCa
    $dkList=@($booking.MaDK,$rival.MaDK|Sort-Object -Unique) -join ','
    $viewRow=@(T9Rows 'SELECT TOP(1) MaHLV,NgayTap,COUNT_BIG(*) SoLich FROM dbo.LICH_HEN_PT GROUP BY MaHLV,NgayTap ORDER BY COUNT_BIG(*) DESC,MaHLV,NgayTap;')[0]
    $view=@{MaHLV=[int]$viewRow.MaHLV;NgayTap=[datetime]$viewRow.NgayTap}
    $report['ThamSo']=[ordered]@{KB2=$booking;TranhCa=@($booking,$rival);TranhBuoiCuoi=@($booking,$last);KB6=$view}
    $originalIndexes=T9IndexSnapshot;$report['IndexBanDau']=$originalIndexes
    $abCount=@(T9Rows "SELECT name FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.LICH_HEN_PT') AND name IN(N'IX_TASK7_PT_DaDat_MaDK',N'IX_TASK7_PT_HLV_NgayTap');").Count
    if($abCount -notin @(0,2)){throw 'Index thử B đang có một phần; kiểm tra trước khi đo.'}
    $originalAB=$abCount
    $protectedBaseline=T9Json (T9IndexSnapshot -ProtectedOnly)
    $comparison=[ordered]@{};$comparisonStates=[ordered]@{};$indexStates=[ordered]@{};$indexCosts=[ordered]@{}
    foreach($variant in @('A','B')){
        $indexWatch=[Diagnostics.Stopwatch]::StartNew()
        try{T9AB $variant}finally{$indexWatch.Stop()}
        $indexCosts[$variant]=[ordered]@{ApDungScript_ms=$indexWatch.Elapsed.TotalMilliseconds;IndexThu=@(T9TrialIndexSize)}
        $indexStates[$variant]=T9IndexSnapshot
        $kb2=T9Invoke 'KB2';$kb6=T9Invoke 'KB6'
        $comparison[$variant]=[ordered]@{KB2=$kb2.ChuKyNghiepVu;KB6=$kb6.ChuKyNghiepVu}
        $comparisonStates[$variant]=[ordered]@{KB2=$kb2.DoiSoatTrangThai;KB6=$kb6.DoiSoatTrangThai}
        foreach($kind in @('TRANH_CA','TRANH_BUOI_CUOI')){
            $cases=if($kind -eq 'TRANH_CA'){@($booking,$rival)}else{@($booking,$last)}
            $race=Invoke-Task9PtRace -ConnectionString $db.ConnectionString -ObserverConnection $db -Cases $cases -Loai $kind -Variant $variant -OutputPath (Join-Path $work "$kind-$variant.json")
            $raceResults.Add($race)
        }
        T9Note "PASS: $variant giữ unique filtered index, đặt/reset đúng và hai ca đồng thời đạt."
    }
    if((T9Json $comparison.A) -cne (T9Json $comparison.B)){throw 'Kết quả nghiệp vụ A/B khác nhau.'}
    $report['ABDaDoiSoat']=$true;$report['DoiSoat']=$comparison;$report['IndexAB']=$indexStates
    $report['DoiSoatTrangThai']=$comparisonStates;$report['ChiPhiIndexAB']=$indexCosts
    if($CheDo -eq 'DoiSoat'){
        $checks=[Collections.Generic.List[object]]::new()
        foreach($variant in @('A','B')){T9AB $variant;foreach($op in @('KB2','KB6')){
            $test=T9Invoke $op (Join-Path $work "plan-check-$variant-$op") -Plan
            $checks.Add([pscustomobject]@{Ban=$variant;KB=$op;ThuActualPlanDat=(@($test.Plans|Where-Object {$_.HasActualCounters}).Count -gt 0);DaKhoiPhuc=$test.DaKhoiPhuc})
        }}
        $report['ThuBoThuPlan']=$checks.ToArray()
        T9Note 'PASS: đối soát A/B và kiểm bộ thu Actual Plan trên fixture; không thu số đo chính thức.'
    }else{
        foreach($variant in @('A','B')){
            T9AB $variant
            foreach($op in @('KB2','KB6')){
                $folder=Join-Path $evidenceRoot "$op/$runId/$variant"
                $warm=T9Invoke $op;$null=$warm
                foreach($n in 1..5){
                    $run=T9Invoke $op (Join-Path $folder ('run{0:00}' -f $n)) -Metrics
                    $allRuns.Add([pscustomobject]@{KB=$op;Ban=$variant;Luot=$n;Metrics=$run.Metrics;DoiSoatTrangThai=$run.DoiSoatTrangThai;DaKhoiPhuc=$run.DaKhoiPhuc})
                }
                $plan=T9Invoke $op (Join-Path $folder 'actual-plan') -Plan
                T9Write (Join-Path $folder 'plan-manifest.json') $plan.Plans
            }
        }
        $report['DaThuSoDoChinhThuc']=$true;$report['SoDo']=$allRuns.ToArray()
        $medians=@(foreach($op in @('KB2','KB6')){foreach($variant in @('A','B')){
            $items=@($allRuns|Where-Object {$_.KB -eq $op -and $_.Ban -eq $variant})
            [pscustomobject]@{KB=$op;Ban=$variant;SoLuot=$items.Count;LogicalReads=T9Median @($items|ForEach-Object {$_.Metrics.LogicalReads});CPU_ms=T9Median @($items|ForEach-Object {$_.Metrics.CPU_ms});Elapsed_ms=T9Median @($items|ForEach-Object {$_.Metrics.Elapsed_ms});ClientElapsed_ms=T9Median @($items|ForEach-Object {$_.Metrics.ClientElapsed_ms})}
        }})
        $report['TrungVi']=$medians
        foreach($op in @('KB2','KB6')){T9Write (Join-Path $evidenceRoot "$op/$runId/so-do.json") @($allRuns|Where-Object {$_.KB -eq $op})}
        foreach($race in $raceResults){T9Write (Join-Path $evidenceRoot "KB2/$runId/dong-thoi/$($race.Loai)/$($race.BienThe).json") $race}
    }
    $report['TrangThai']='Dat'
}catch{$failure=$_;$report['TrangThai']='Loi';$report['Loi']=$_.Exception.Message;T9Note ('FAIL: '+$_.Exception.Message)}
finally{
    if($db -and $db.State -eq 'Open'){
        try{
            foreach($id in @($liveBookings)){T9DeleteBooking $id}
            if($null -ne $originalAB){T9AB $(if($originalAB -eq 2){'B'}else{'A'});if((T9Json (T9IndexSnapshot)) -cne (T9Json $originalIndexes)){throw 'Index chưa về đúng trạng thái ban đầu.'}}
            $report['IndexDaKhoiPhuc']=$true
        }catch{if(-not $failure){$failure=$_};$report['TrangThai']='Loi';$report['LoiKhoiPhuc']=$_.Exception.Message}
    }
    if($callDb){$callDb.Dispose()};if($db){$db.Dispose()}
    if($owned -and $testDb){
        try{if($testDb -cnotmatch '^FitLife_Task9_PT_Test_[a-f0-9]{32}$'){throw 'Tên CSDL cleanup không hợp lệ.'};if(-not $master){$master=T9Connection 'master'};if($master.State -ne 'Open'){$master.Open()};T9Sql "ALTER DATABASE [$testDb] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$testDb];" $master;$report['CsdlThuDaXoa']=$true}
        catch{if(-not $failure){$failure=$_};$report['TrangThai']='Loi';$report['LoiDonCSDL']=$_.Exception.Message}
    }
    if($master){$master.Dispose()}
    $report['KetThucUTC']=[datetime]::UtcNow.ToString('o')
    if($CheDo -eq 'Do'){$report['SoDo']=$allRuns.ToArray()}
    # Giữ cả JSON lỗi của ca THROW trước khi caller kịp nhận kết quả.
    $raceResults.Clear()
    foreach($variant in @('A','B')){foreach($kind in @('TRANH_CA','TRANH_BUOI_CUOI')){
        $racePath=Join-Path $work "$kind-$variant.json"
        if(Test-Path -LiteralPath $racePath){$raceResults.Add((Get-Content -LiteralPath $racePath -Raw -Encoding UTF8|ConvertFrom-Json))}
    }}
    if($CheDo -eq 'DoiSoat'){
        $dest=[IO.Path]::GetFullPath((Join-Path $repo $ThuMucDoiSoat))
        T9Write (Join-Path $dest 'doi-soat.json') $report
        foreach($kind in @('TRANH_CA','TRANH_BUOI_CUOI')){T9Write (Join-Path $dest ('doi-soat-'+$kind.ToLowerInvariant().Replace('_','-')+'.json')) @($raceResults|Where-Object {$_.Loai -eq $kind})}
    }elseif($runId){
        foreach($race in $raceResults){T9Write (Join-Path $evidenceRoot "KB2/$runId/dong-thoi/$($race.Loai)/$($race.BienThe).json") $race}
        T9Write (Join-Path $evidenceRoot "task9-pt/$runId/manifest.json") $report
    }
    # Chỉ xóa thư mục tạm GUID vừa tự tạo, không chạm dữ liệu bàn giao trước.
    if(Test-Path -LiteralPath $work){
        $parent=[IO.Path]::GetFullPath((Join-Path $repo 'data-gen/output/task9-pt'))+[IO.Path]::DirectorySeparatorChar
        $full=[IO.Path]::GetFullPath($work)
        if(-not $full.StartsWith($parent,[StringComparison]::OrdinalIgnoreCase) -or (Split-Path -Leaf $full) -cnotmatch '^do-thu-[a-f0-9]{32}$'){throw 'Đường dẫn cleanup ngoài thư mục thử.'}
        Remove-Item -LiteralPath $full -Recurse -Force
    }
}
if($failure){throw $failure}
