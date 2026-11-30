<#
Task 7 Vỹ: nạp seed chung Task 5 vào CSDL GUID mới, kiểm thử SP thật và quyền SQL.
Không sửa CSDL đã tồn tại; luôn xóa đúng CSDL của lượt chạy và giữ minh chứng.
Ngày tập tương lai là fixture: báo cáo chưa đặt mốc giờ sớm nhất cho hoàn thành.
Không đổi trạng thái lịch/bộ đếm để giả lập hoàn thành; tranh buổi cuối dùng 11 lần hoàn thành thật.
#>
param(
    [string]$ServerInstance = '.\MSSQL2022',
    [string]$OutputDirectory = 'minh-chung/task7-pt/xac-nhan-20261129/seed-chung'
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$testDb = 'FitLife_Task7_PT_Seed_' + [guid]::NewGuid().ToString('N')
$OutputDirectory = [IO.Path]::GetFullPath((Join-Path $repoRoot $OutputDirectory))
if (Test-Path -LiteralPath $OutputDirectory) { throw 'Dùng thư mục minh chứng mới cho mỗi lượt chạy.' }
$null = New-Item -ItemType Directory -Path $OutputDirectory
$checks = [Collections.Generic.List[object]]::new()
$sources = [Collections.Generic.List[string]]::new()
$concurrent = [Collections.Generic.List[object]]::new()
$result = [ordered]@{Status='FAIL';Database=$testDb;Server=$ServerInstance;StartedUtc=[datetime]::UtcNow.ToString('o');Scope='Task5 shared seed in a new GUID database; real SP and low-privilege SQL users; no team acceptance or benchmark claim';Cleanup='PENDING';Checks=@()}
$db=$null; $master=$null; $owned=$false

function Connect([string]$catalog) {
    $b=[Data.SqlClient.SqlConnectionStringBuilder]::new()
    $b['Data Source']=$ServerInstance; $b['Initial Catalog']=$catalog
    $b['Integrated Security']=$true; $b['Encrypt']=$true; $b['TrustServerCertificate']=$true
    $b['Pooling']=$false; $b['Connect Timeout']=5
    return [Data.SqlClient.SqlConnection]::new($b.ConnectionString)
}
function Query([string]$sql,$connection=$db) {
    $cmd=$connection.CreateCommand(); $cmd.CommandTimeout=120; $cmd.CommandText=$sql
    $set=[Data.DataSet]::new(); $a=[Data.SqlClient.SqlDataAdapter]::new($cmd)
    try {$null=$a.Fill($set); return ,$set} finally {$a.Dispose();$cmd.Dispose()}
}
function Scalar([string]$sql,$connection=$db) {return (Query $sql $connection).Tables[0].Rows[0][0]}
function Exec([string]$sql,$connection=$db) {$null=Query $sql $connection}
function Check([bool]$ok,[string]$name,$actual=$null) {
    $checks.Add([pscustomobject]@{Name=$name;Passed=$ok;Actual=$actual})
    if(!$ok){throw "FAIL: $name"}
    Write-Host "PASS $($checks.Count): $name"
}
function Save([string]$name,$value) {$value|ConvertTo-Json -Depth 15|Set-Content -LiteralPath (Join-Path $OutputDirectory $name) -Encoding UTF8}
function Rows($table) {
    $items=@(foreach($row in $table.Rows){$item=[ordered]@{};foreach($col in $table.Columns){$v=$row[$col];$item[$col.ColumnName]=if($v -is [DBNull]){$null}else{$v}};[pscustomobject]$item})
    return ,$items
}
function Readback([string]$name,[string]$sql) {
    $set=Query $sql; $all=@(); foreach($t in $set.Tables){$all+=,@(Rows $t)}
    Save $name @{Sql=$sql;Tables=$all}; return ,$set
}
function Install([string]$path) {
    $sources.Add($path); $text=Get-Content -LiteralPath (Join-Path $repoRoot $path) -Raw -Encoding UTF8
    # Hai SP báo cáo của Mỹ có USE cố định; chỉ bỏ đúng preamble này.
    $text=[regex]::Replace($text,'(?is)\A\s*USE\s+FitLifeHubDB\s*;\s*GO\s*\r?\n','',1)
    if($text -match '(?im)^\s*(USE\b|(CREATE|ALTER|DROP)\s+DATABASE\b|:)'){throw "Unsafe directive in $path"}
    foreach($batch in [regex]::Split($text,'(?im)^\s*GO\s*\r?$')){if($batch.Trim()){Exec $batch}}
}
function Snapshot {return [string](Scalar @'
SELECT (SELECT * FROM dbo.LICH_HEN_PT ORDER BY MaLichHen FOR XML RAW,ROOT('l'))+
 (SELECT * FROM dbo.DANG_KY_GOI ORDER BY MaDK FOR XML RAW,ROOT('d'))+
 (SELECT * FROM dbo.CHI_TIET_BUOI_TAP ORDER BY MaBuoiTap FOR XML RAW,ROOT('b'))+
 (SELECT * FROM dbo.HOA_HONG_BUOI_TAP ORDER BY MaHoaHong FOR XML RAW,ROOT('h'))+
 (SELECT * FROM dbo.CHI_SO_THE_HINH ORDER BY MaInBody FOR XML RAW,ROOT('i'))+
 (SELECT * FROM dbo.DANH_GIA_PT ORDER BY MaDanhGia FOR XML RAW,ROOT('r'))+
 (SELECT * FROM dbo.MUC_TIEU_TAP_LUYEN ORDER BY MaMucTieu FOR XML RAW,ROOT('m'));
'@)}
function ErrorCode($errorValue) {
    while($errorValue.InnerException){$errorValue=$errorValue.InnerException}
    if($errorValue -isnot [Data.SqlClient.SqlException]){throw $errorValue};return [int]$errorValue.Number
}
function Reject([string]$sql,[int]$expected,[string]$name) {
    $before=Snapshot;$actual=0
    try{Exec $sql}catch{$actual=ErrorCode $_.Exception}
    Check ($actual -eq $expected -and (Snapshot) -ceq $before -and (Scalar 'SELECT @@TRANCOUNT;') -eq 0) $name @{Expected=$expected;Actual=$actual;Unchanged=((Snapshot) -ceq $before)}
}
function AsUser([string]$user,[string]$sql) {return "EXECUTE AS USER=N'$user'; BEGIN TRY $sql REVERT; END TRY BEGIN CATCH REVERT; THROW; END CATCH;"}
function Book([int]$hv,[int]$dk,[int]$pt,[string]$day,[int]$ca) {
    return "EXEC dbo.sp_DatLichHenPT @MaHV=$hv,@MaDK=$dk,@MaHLV=$pt,@MaCN=$($f.CN),@NgayTap='$day',@MaCa=$ca;"
}
function Race([string]$name,[string]$call1,[string]$call2,[int[]]$registrations,[int[]]$errors) {
    $blocker=Connect $testDb;$connections=@();$commands=@();$pending=@();$records=@()
    try {
        $blocker.Open();$blockerId=[int](Scalar 'SELECT @@SPID;' $blocker)
        $ids=($registrations|Select-Object -Unique)-join ','
        Exec "BEGIN TRAN; SELECT MaDK FROM dbo.DANG_KY_GOI WITH(UPDLOCK,HOLDLOCK) WHERE MaDK IN($ids);" $blocker
        $sessionIds=@()
        foreach($call in @($call1,$call2)) {
            $c=Connect $testDb;$c.Open();$connections+=,$c;$sessionIds+=[int](Scalar 'SELECT @@SPID;' $c)
            $cmd=$c.CreateCommand();$cmd.CommandTimeout=30
            $cmd.CommandText="DECLARE @start DATETIME2(7)=SYSUTCDATETIME(); BEGIN TRY $call SELECT 0 MaLoi,@start BatDauUTC,SYSUTCDATETIME() KetThucUTC,@@TRANCOUNT TranCount; END TRY BEGIN CATCH SELECT ERROR_NUMBER() MaLoi,@start BatDauUTC,SYSUTCDATETIME() KetThucUTC,@@TRANCOUNT TranCount; END CATCH;"
            $commands+=,$cmd;$pending+=,$cmd.ExecuteReaderAsync()
        }
        $until=[datetime]::UtcNow.AddSeconds(5);$waiting=0;$observations=@()
        do {
            Start-Sleep -Milliseconds 100
            $observations=Rows (Query "SELECT session_id,blocking_session_id,status,wait_type,wait_resource FROM sys.dm_exec_requests WHERE session_id IN($($sessionIds-join ','));").Tables[0]
            $byId=@{};foreach($o in $observations){$byId[[int]$o.session_id]=$o}
            $waiting=0
            foreach($sid in $sessionIds){$current=[int]$sid;for($hop=0;$hop -le 2;$hop++){if($current -eq $blockerId){$waiting++;break};if(!$byId.ContainsKey($current) -or $byId[$current].wait_type -notlike 'LCK_M*'){break};$current=[int]$byId[$current].blocking_session_id}}
        }until($waiting -eq 2 -or [datetime]::UtcNow -ge $until)
        Check ($waiting -eq 2) "$name : hai phiên thực sự chờ khóa" @{Blocker=$blockerId;Sessions=$sessionIds;Dmv=$observations}
        Exec 'COMMIT;' $blocker
        foreach($p in $pending){$reader=$p.GetAwaiter().GetResult();try{do{while($reader.Read()){if($reader.GetName(0) -eq 'MaLoi'){$records+=[pscustomobject]@{Error=[int]$reader['MaLoi'];StartedUtc=$reader['BatDauUTC'];EndedUtc=$reader['KetThucUTC'];TranCount=[int]$reader['TranCount']}}}}while($reader.NextResult())}finally{$reader.Dispose()}}
        $wins=@($records|Where-Object Error -eq 0);$loss=@($records|Where-Object Error -ne 0)
        Check ($wins.Count -eq 1 -and $loss.Count -eq 1 -and $errors -contains $loss[0].Error -and @($records|Where-Object TranCount -ne 0).Count -eq 0) "$name : một thành công, một từ chối, không transaction mở" $records
        $concurrent.Add(@{Name=$name;Calls=@($call1,$call2);Blocker=$blockerId;Sessions=$sessionIds;ObservedWaits=$observations;Results=$records})
    } finally {
        if($blocker.State -eq 'Open'){try{Exec 'IF @@TRANCOUNT>0 ROLLBACK;' $blocker}catch{}}
        foreach($cmd in $commands){$cmd.Dispose()};foreach($c in $connections){$c.Dispose()};$blocker.Dispose()
    }
}
function AB([string]$action) {
    $body=(Get-Content -LiteralPath (Join-Path $repoRoot 'sql/02-index/task7-pt-ab.sql') -Raw -Encoding UTF8).Replace("@HanhDong NVARCHAR(20) = N'KIEM_TRA'","@HanhDong NVARCHAR(20) = N'$action'").Replace('@XacNhanCSDL SYSNAME = NULL','@XacNhanCSDL SYSNAME = DB_NAME()')
    foreach($batch in [regex]::Split($body,'(?im)^\s*GO\s*\r?$')){if($batch.Trim()){Exec $batch}}
}
function BookingAB {
    $row=(Query (Book $f.HVA $newDk $f.PTB $abDay $f.Ca18)).Tables[0].Rows[0]
    $id=[int]$row.MaLichHen
    $value=(Query "SELECT MaHV,MaDK,MaHLV,MaCN,NgayTap,MaCa,TrangThai FROM dbo.LICH_HEN_PT WHERE MaLichHen=$id;").GetXml()
    # Chỉ xóa lịch vừa tạo chưa có chi tiết trong GUID của lượt này, không reseed IDENTITY.
    Exec "DELETE dbo.LICH_HEN_PT WHERE MaLichHen=$id;"
    return $value
}

Start-Transcript -LiteralPath (Join-Path $OutputDirectory 'ket-qua.txt') | Out-Null
try {
    $master=Connect 'master';$master.Open()
    Check ((Scalar "SELECT COUNT(*) FROM sys.databases WHERE name=N'$testDb';" $master) -eq 0) 'Tên GUID chưa tồn tại trước khi nạp'
    $today=[datetime](Scalar 'SELECT CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));' $master)
    $day=$today.AddDays(3).ToString('yyyyMMdd');$abDay=$today.AddDays(5).ToString('yyyyMMdd')
    $owned=$true
    & (Join-Path $repoRoot 'scripts/nap-task5-chung.ps1') -ServerInstance $ServerInstance -TenCsdl $testDb -NgayTap $today.AddDays(2)
    $db=Connect $testDb;$db.Open()
    $environment=Rows (Query "SELECT CONVERT(NVARCHAR(128),SERVERPROPERTY('ProductVersion')) ProductVersion,CONVERT(NVARCHAR(128),SERVERPROPERTY('Edition')) Edition,compatibility_level Compatibility FROM sys.databases WHERE name=DB_NAME();").Tables[0]
    Check ([int]($environment[0].ProductVersion.Split('.')[0]) -ge 16 -and $environment[0].Compatibility -eq 160) 'Engine SQL Server 2022 trở lên, compatibility 160' $environment
    $result.Environment=$environment;$result.TodayVietnam=$today.ToString('yyyy-MM-dd')
    $null=Readback 'seed-truoc.json' 'SELECT t.name Bang,SUM(p.rows) SoDong FROM sys.tables t JOIN sys.partitions p ON p.object_id=t.object_id AND p.index_id IN(0,1) GROUP BY t.name ORDER BY t.name; SELECT MaDK,MaHV,SoBuoiTong,SoBuoiConLai FROM dbo.DANG_KY_GOI ORDER BY MaDK;'
    foreach($p in @(
      'sp-tao-dang-ky-goi-hoi-vien.sql','sp-thanh-toan-chung-hoa-don.sql','sp-thanh-toan-goi-hoa-don.sql',
      'sp-dat-lich-hen-pt.sql','sp-huy-lich-hen-pt.sql','sp-hoan-thanh-buoi-pt.sql','sp-luu-inbody.sql','sp-gui-danh-gia-pt.sql',
      'task7-truy-van-pt.sql','task7-muc-tieu-pt.sql','task7-quyen-pt.sql','task7-tra-cuu-hoi-vien.sql','sp-bao-cao-hoa-hong-thang.sql')){Install "sql/04-procedure-function/$p"}
    foreach($p in @('trg-giu-quyen-loi-goi-hoi-vien.sql','task7-bao-ve-pt.sql')){Install "sql/05-trigger/$p"}
    $f=(Query @'
SELECT a.MaHV HVA,b.MaHV HVB,da.MaDK DKA,db.MaDK DKB,da.MaCN CN,da.MaGoi GoiPT,
 (SELECT MIN(MaHLV) FROM dbo.HUAN_LUYEN_VIEN) PTA,(SELECT MAX(MaHLV) FROM dbo.HUAN_LUYEN_VIEN) PTB,
 (SELECT MaCa FROM dbo.CA_DAY WHERE GioBatDau='17:00' AND GioKetThuc='18:00') Ca17,
 (SELECT MaCa FROM dbo.CA_DAY WHERE GioBatDau='18:00' AND GioKetThuc='19:00') Ca18,
 (SELECT MIN(n.MaNV) FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU c ON c.MaChucVu=n.MaChucVu WHERE c.TenCV=N'LeTan' AND n.MaCN_HienTai=da.MaCN) LeTan,
 (SELECT MIN(n.MaNV) FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU c ON c.MaChucVu=n.MaChucVu WHERE c.TenCV=N'QuanLy' AND n.MaCN_HienTai=da.MaCN) QuanLy
FROM dbo.THE_HOI_VIEN a JOIN dbo.DANG_KY_GOI da ON da.MaHV=a.MaHV AND da.SoBuoiTong IS NOT NULL
CROSS JOIN dbo.THE_HOI_VIEN b JOIN dbo.DANG_KY_GOI db ON db.MaHV=b.MaHV AND db.SoBuoiTong IS NOT NULL
WHERE a.MaQR='T5-HUY-PT_A' AND b.MaQR='T5-HUY-PT_B';
'@).Tables[0].Rows[0]
    Save 'ma-seed.json' (Rows $f.Table)
    Check ($f.HVA -ne $f.HVB -and $f.PTA -ne $f.PTB -and $f.Ca17 -ne $f.Ca18 -and $f.LeTan -gt 0 -and $f.QuanLy -gt 0) 'Nhận đủ mã thật từ seed chung, không giả mã fixture'
    # Phần bổ sung duy nhất: một hóa đơn/gói mới qua SP thanh toán thật cho hội viên seed A.
    $sale=(Query "DECLARE @ds dbo.DS_GOI_BAN,@hd INT,@n INT; INSERT @ds VALUES($($f.GoiPT),1); EXEC dbo.sp_LapHoaDonGoi @MaHV=$($f.HVA),@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@ds,@MaCN=$($f.CN),@MaNV=$($f.LeTan),@MaHD=@hd OUTPUT,@SoDangKyTao=@n OUTPUT; SELECT @hd MaHD,@n SoDangKyTao,d.MaDK,d.SoBuoiConLai,ct.DonGia FROM dbo.DANG_KY_GOI d JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD=d.MaHD AND ct.MaGoi=d.MaGoi WHERE d.MaHD=@hd;").Tables[0].Rows[0]
    $newDk=[int]$sale.MaDK;$sourcePrice=[decimal]$sale.DonGia
    Check ($sale.SoDangKyTao -eq 1 -and $sale.SoBuoiConLai -eq 12) 'Thanh toán thật tạo một đăng ký12 buổi độc lập' (Rows $sale.Table)
    $result.NewInvoice=[int]$sale.MaHD;$result.NewRegistration=$newDk;$result.SourcePrice=$sourcePrice
    Exec "CREATE USER t7_seed_a WITHOUT LOGIN; CREATE USER t7_seed_b WITHOUT LOGIN; CREATE USER t7_seed_pt WITHOUT LOGIN; CREATE USER t7_seed_ql WITHOUT LOGIN; ALTER ROLE flh_task7_hoi_vien ADD MEMBER t7_seed_a; ALTER ROLE flh_task7_hoi_vien ADD MEMBER t7_seed_b; ALTER ROLE flh_task7_pt ADD MEMBER t7_seed_pt; ALTER ROLE flh_task7_quan_ly_pt ADD MEMBER t7_seed_ql; INSERT dbo.PT_DANH_TINH_SQL(PrincipalSid,Loai,MaHV,MaNV) SELECT sid,N'HoiVien',$($f.HVA),NULL FROM sys.database_principals WHERE name='t7_seed_a' UNION ALL SELECT sid,N'HoiVien',$($f.HVB),NULL FROM sys.database_principals WHERE name='t7_seed_b' UNION ALL SELECT sid,N'PT',NULL,$($f.PTA) FROM sys.database_principals WHERE name='t7_seed_pt' UNION ALL SELECT sid,N'QuanLy',NULL,$($f.QuanLy) FROM sys.database_principals WHERE name='t7_seed_ql';"
    $book=(Query (AsUser 't7_seed_a' "EXEC pt_api.sp_DatLichHenPT @MaDK=$newDk,@MaHLV=$($f.PTA),@MaCN=$($f.CN),@NgayTap='$day',@MaCa=$($f.Ca17);" )).Tables[0].Rows[0]
    $lh=[int]$book.MaLichHen
    Check ((Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$newDk;") -eq 12) 'Đặt qua user hội viên thật giữ nguyên12 buổi' @{MaLichHen=$lh}
    $schedule=Query (AsUser 't7_seed_pt' "EXEC pt_api.sp_XemLichDayPT @NgayTap='$day';")
    Check ($schedule.Tables[0].Rows.Count -eq 1 -and $schedule.Tables[0].Rows[0].MaLichHen -eq $lh) 'PT xem đúng lịch vừa đặt qua quyền SQL'
    $empty=Query (AsUser 't7_seed_pt' "EXEC pt_api.sp_XemLichDayPT @NgayTap='$($today.AddDays(50).ToString('yyyyMMdd'))';")
    Check ($empty.Tables[0].Rows.Count -eq 0) 'Ngày trống trả tập rỗng'
    Exec (AsUser 't7_seed_a' "EXEC pt_api.sp_HuyLichHenPT @MaLichHen=$lh;")
    Check ((Scalar "SELECT TrangThai FROM dbo.LICH_HEN_PT WHERE MaLichHen=$lh;") -eq 'DaHuy' -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$newDk;") -eq 12) 'Hủy đúng hạn thật giải phóng ca và không cộng/trừ buổi'
    $lh=[int](Query (AsUser 't7_seed_a' "EXEC pt_api.sp_DatLichHenPT @MaDK=$newDk,@MaHLV=$($f.PTA),@MaCN=$($f.CN),@NgayTap='$day',@MaCa=$($f.Ca17);")).Tables[0].Rows[0].MaLichHen
    $done=(Query (AsUser 't7_seed_pt' "EXEC pt_api.sp_HoanThanhBuoiPT @MaLichHen=$lh,@NoiDungTap=N'T7 seed chung';")).Tables[0].Rows[0]
    $bt=[int]$done.MaBuoiTap;$firstCommission=[decimal][math]::Round($sourcePrice/120,0,[MidpointRounding]::AwayFromZero)
    Check ($done.SoBuoiConLai -eq 11 -and $done.SoTienHoaHong -eq $firstCommission -and (Scalar "SELECT COUNT(*) FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen=$lh;") -eq 1) 'Hoàn thành thật trừ1, tạo1 chi tiết và hoa hồng theo giá lúc bán' (Rows $done.Table)
    Reject (AsUser 't7_seed_pt' "EXEC pt_api.sp_HoanThanhBuoiPT @MaLichHen=$lh;") 58004 'Hoàn thành lặp bị từ chối, không trừ thêm'
    $ib=(Query (AsUser 't7_seed_pt' "EXEC pt_api.sp_LuuInBody @MaHV=$($f.HVA),@MaBuoiTap=$bt,@NgayDo='$day',@ChieuCao=170,@CanNang=65,@TyLeMo_PBF=18,@KhoiLuongCo_SMM=30;")).Tables[0].Rows[0]
    $ibId=[int]$ib.MaInBody
    Exec (AsUser 't7_seed_pt' "DECLARE @id INT=$ibId; EXEC pt_api.sp_LuuInBody @MaHV=$($f.HVA),@MaBuoiTap=$bt,@NgayDo='$day',@ChieuCao=170,@CanNang=66,@TyLeMo_PBF=18,@KhoiLuongCo_SMM=30,@MaInBody=@id OUTPUT;")
    Check ((Scalar "SELECT BMI FROM dbo.CHI_SO_THE_HINH WHERE MaInBody=$ibId;") -eq [decimal]22.84 -and (Scalar "SELECT COUNT(*) FROM dbo.CHI_SO_THE_HINH WHERE MaBuoiTap=$bt;") -eq 1 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$newDk;") -eq 11 -and (Scalar "SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=$bt;") -eq 1) 'Sửa InBody đúng mã tính lại BMI, không trừ/ghi hoa hồng lần hai'
    Reject (AsUser 't7_seed_b' "EXEC pt_api.sp_GuiDanhGiaPT @MaBuoiTap=$bt,@SoSao=5;") 58204 'Hội viên khác không đánh giá được'
    Reject (AsUser 't7_seed_a' "EXEC pt_api.sp_GuiDanhGiaPT @MaBuoiTap=$bt,@SoSao=6;") 58201 'Sao ngoài1–5 bị từ chối'
    Exec (AsUser 't7_seed_a' "EXEC pt_api.sp_GuiDanhGiaPT @MaBuoiTap=$bt,@SoSao=5,@NhanXet=N'T7 seed chung';")
    Reject (AsUser 't7_seed_a' "EXEC pt_api.sp_GuiDanhGiaPT @MaBuoiTap=$bt,@SoSao=5;") 58206 'Đánh giá lặp bị từ chối'
    Reject (AsUser 't7_seed_pt' 'SELECT * FROM dbo.DANG_KY_GOI;') 229 'PT không đọc bảng đăng ký trực tiếp'
    Reject (AsUser 't7_seed_pt' "EXEC dbo.sp_HoanThanhBuoiPT @MaHLV=$($f.PTA),@MaLichHen=$lh;") 229 'PT không gọi core để giả danh'
    $history=Readback 'lich-su.json' "EXEC dbo.sp_XemLichSuHoiVien @MaHV=$($f.HVA),@TuNgayVN='$day',@DenNgayVN='$($today.AddDays(4).ToString('yyyyMMdd'))';"
    $historyOther=Query "EXEC dbo.sp_XemLichSuHoiVien @MaHV=$($f.HVB),@TuNgayVN='$day',@DenNgayVN='$($today.AddDays(4).ToString('yyyyMMdd'))';"
    Check (@($history.Tables|Where-Object {$_.Columns.Contains('MaBuoiTap') -and @($_.Rows|Where-Object MaBuoiTap -eq $bt).Count -gt 0}).Count -gt 0 -and @($historyOther.Tables|Where-Object {$_.Columns.Contains('MaBuoiTap') -and @($_.Rows|Where-Object MaBuoiTap -eq $bt).Count -gt 0}).Count -eq 0) 'Lịch sử Huy chứa buổi/InBody/đánh giá đúng chủ, không lộ sang B'
    $month=([datetime]::ParseExact($day,'yyyyMMdd',$null)).Month;$year=([datetime]::ParseExact($day,'yyyyMMdd',$null)).Year
    $beforeReport=Snapshot
    $report=Readback 'hoa-hong-my.json' "EXEC dbo.sp_BaoCaoHoaHongThang @Thang=$month,@Nam=$year,@MaCN=$($f.CN),@MaHLV=$($f.PTA);"
    Check ($report.Tables[0].Rows.Count -eq 1 -and $report.Tables[0].Rows[0].TongHoaHong -eq $firstCommission -and (Snapshot) -ceq $beforeReport) 'Báo cáo Mỹ cộng đúng khoản hoa hồng đã ghi, không ghi đè lịch sử'
    $perf=Query (AsUser 't7_seed_pt' "EXEC pt_api.sp_XemHieuSuatCaNhanPT @Nam=$year,@Thang=$month,@NgayBaoCao='$day';")
    Check ($perf.Tables[0].Rows[0].TongHoaHongThang -eq $firstCommission -and $perf.Tables[0].Rows[0].DiemTrungBinhThang -eq 5) 'CN09 hiệu suất cá nhân khớp hoa hồng và đánh giá'
    $management=Query (AsUser 't7_seed_ql' "EXEC pt_api.sp_XemHieuSuatPTChiNhanh @MaCN=$($f.CN),@Nam=$year,@Thang=$month,@NgayBaoCao='$day';")
    Check (@($management.Tables[0].Rows|Where-Object {$_.MaHLV -eq $f.PTA -and $_.TongHoaHongThang -eq $firstCommission}).Count -eq 1) 'CN08 quản lý xem đúng hiệu suất chi nhánh'
    $students=Query (AsUser 't7_seed_pt' "EXEC pt_api.sp_XemHocVienPT @NgayXem='$day';")
    Check (@($students.Tables[0].Rows|Where-Object MaDK -eq $newDk).Count -eq 1) 'CN10 giữ học viên đã tập với PT trong đúng đăng ký'
    $goal=Query (AsUser 't7_seed_a' "EXEC pt_api.sp_LuuMucTieuTapLuyen @LoaiMucTieu=N'Giữ dáng',@CanNangMucTieu=65;")
    Check ($goal.Tables[0].Rows[0].MaHV -eq $f.HVA) 'CN20 tạo mục tiêu đúng hội viên qua quyền SQL'
    $goalRead=Query (AsUser 't7_seed_a' 'EXEC pt_api.sp_XemMucTieuTapLuyen;')
    Check ($goalRead.Tables[1].Rows[0].MaInBody -eq $ibId) 'CN20 đối chiếu đúng lần InBody gần nhất'
    # Kiểm tính đúng A/B trên cùng seed; không lấy thời gian runner làm benchmark.
    AB 'KHOI_PHUC_A';$beforeAB=Snapshot;$bookingA=BookingAB
    $calendarA=(Query "EXEC dbo.sp_XemLichDayPT @MaHLV=$($f.PTA),@NgayTap='$day';").GetXml()
    AB 'AP_DUNG_B';$bookingB=BookingAB
    $calendarB=(Query "EXEC dbo.sp_XemLichDayPT @MaHLV=$($f.PTA),@NgayTap='$day';").GetXml()
    Check ($bookingA -ceq $bookingB -and $calendarA -ceq $calendarB -and (Snapshot) -ceq $beforeAB) 'A/B nhỏ KB2/KB6 cùng đầu ra và dữ liệu nghiệp vụ'
    $null=Readback 'index-b.json' "SELECT name,is_unique,has_filter,filter_definition FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.LICH_HEN_PT') ORDER BY name;"
    AB 'KHOI_PHUC_A'
    Check ((Scalar "SELECT COUNT(*) FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.LICH_HEN_PT') AND name LIKE 'IX_TASK7_PT_%';") -eq 0 -and (Scalar "SELECT COUNT(*) FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.LICH_HEN_PT') AND is_unique=1 AND has_filter=1 AND is_disabled=0;") -eq 2) 'Khôi phục A bỏ index thử, giữ hai unique chống trùng'
    $raceDay=$today.AddDays(6).ToString('yyyyMMdd')
    Race 'Tranh cùng PT/ngày/ca' (Book $f.HVA $newDk $f.PTB $raceDay $f.Ca17) (Book $f.HVB $f.DKB $f.PTB $raceDay $f.Ca17) @($newDk,$f.DKB) @(56011,56013)
    $raceRows=Query "SELECT MaLichHen,MaHV FROM dbo.LICH_HEN_PT WHERE MaHLV=$($f.PTB) AND NgayTap='$raceDay' AND MaCa=$($f.Ca17) AND TrangThai=N'DaDat';"
    Check ($raceRows.Tables[0].Rows.Count -eq 1 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$newDk;") -eq 11 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKB);") -eq 12) 'Sau tranh ca có đúng1 lịch, các bộ đếm giữ nguyên'
    $winner=$raceRows.Tables[0].Rows[0];Exec "EXEC dbo.sp_HuyLichHenPT @MaHV=$($winner.MaHV),@MaLichHen=$($winner.MaLichHen);"
    # Đã hoàn thành1; hoàn thành thêm10 bằng SP thật để còn đúng1/12.
    for($i=0;$i -lt 10;$i++){
        $consumeDay=$today.AddDays(10+$i).ToString('yyyyMMdd')
        $next=[int](Query (Book $f.HVA $newDk $f.PTA $consumeDay $f.Ca17)).Tables[0].Rows[0].MaLichHen
        Exec "EXEC dbo.sp_HoanThanhBuoiPT @MaHLV=$($f.PTA),@MaLichHen=$next;"
    }
    Check ((Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$newDk;") -eq 1 -and (Scalar "SELECT COUNT(*) FROM dbo.LICH_HEN_PT l JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaLichHen=l.MaLichHen WHERE l.MaDK=$newDk AND l.TrangThai=N'HoanThanh';") -eq 11) 'Tranh buổi cuối bắt đầu từ11 hoàn thành thật, không sửa bộ đếm'
    $lastDay=$today.AddDays(25).ToString('yyyyMMdd')
    Race 'Tranh buổi khả dụng cuối ở hai ca' (Book $f.HVA $newDk $f.PTA $lastDay $f.Ca17) (Book $f.HVA $newDk $f.PTA $lastDay $f.Ca18) @($newDk) @(56007)
    Check ((Scalar "SELECT COUNT(*) FROM dbo.LICH_HEN_PT WHERE MaDK=$newDk AND TrangThai=N'DaDat';") -eq 1 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$newDk;") -eq 1) 'Sau tranh buổi cuối chỉ1 giữ chỗ, chưa trừ buổi'
    $finalLh=[int](Scalar "SELECT MaLichHen FROM dbo.LICH_HEN_PT WHERE MaDK=$newDk AND TrangThai=N'DaDat';")
    Race 'Hai yêu cầu hoàn thành cùng lịch' "EXEC dbo.sp_HoanThanhBuoiPT @MaHLV=$($f.PTA),@MaLichHen=$finalLh;" "EXEC dbo.sp_HoanThanhBuoiPT @MaHLV=$($f.PTA),@MaLichHen=$finalLh;" @($newDk) @(58004)
    $totalCommission=[decimal][math]::Round($sourcePrice/10,0,[MidpointRounding]::AwayFromZero)
    Check ((Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$newDk;") -eq 0 -and (Scalar "SELECT TrangThai FROM dbo.DANG_KY_GOI WHERE MaDK=$newDk;") -eq 'HetHan' -and (Scalar "SELECT SUM(h.SoTienHoaHong) FROM dbo.HOA_HONG_BUOI_TAP h JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaBuoiTap=h.MaBuoiTap JOIN dbo.LICH_HEN_PT l ON l.MaLichHen=b.MaLichHen WHERE l.MaDK=$newDk;") -eq $totalCommission) 'Đủ12 buổi thật về0/HetHan và tổng hoa hồng đúng10% giá bán'
    $null=Readback 'doi-soat-cuoi.json' "SELECT * FROM dbo.DANG_KY_GOI WHERE MaDK=$newDk; SELECT l.MaLichHen,l.NgayTap,l.MaCa,l.TrangThai,b.MaBuoiTap,h.SoTienHoaHong FROM dbo.LICH_HEN_PT l LEFT JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaLichHen=l.MaLichHen LEFT JOIN dbo.HOA_HONG_BUOI_TAP h ON h.MaBuoiTap=b.MaBuoiTap WHERE l.MaDK=$newDk ORDER BY l.NgayTap,l.MaLichHen;"
    $constraints=Query 'DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;'
    Check (@($constraints.Tables|Where-Object {$_.Rows.Count -gt 0}).Count -eq 0 -and (Scalar 'SELECT @@TRANCOUNT;') -eq 0) 'DBCC tất cả ràng buộc đạt và không transaction mở'
    $result.Status='PASS'
} catch {
    $result.Error=$_.Exception.Message
    throw
} finally {
    if($db){$db.Dispose()};[Data.SqlClient.SqlConnection]::ClearAllPools()
    try{
        if($owned){
            if($testDb -cnotmatch '^FitLife_Task7_PT_Seed_[0-9a-f]{32}$'){throw 'Invalid cleanup database name'}
            if($master.State -ne 'Open'){$master.Open()}
            Exec "IF DB_ID(N'$testDb') IS NOT NULL DROP DATABASE [$testDb];" $master
            $result.Cleanup='DROPPED';Check ((Scalar "SELECT COUNT(*) FROM sys.databases WHERE name=N'$testDb';" $master) -eq 0) 'Đã xóa đúng CSDL GUID, không để CSDL thử'
        }
    }catch{$result.Cleanup='FAILED';$result.Status='FAIL';$result.CleanupError=$_.Exception.Message;throw}
    finally{
        if($master){$master.Dispose()}
        $sources.Add('scripts/test-task7-pt-seed-chung.ps1');$sources.Add('scripts/nap-task5-chung.ps1');$sources.Add('scripts/lay-schema-thu.ps1');$sources.Add('sql/01-schema/Final.sql');$sources.Add('sql/02-index/task7-pt-ab.sql')
        foreach($p in @('data-chi-nhanh.sql','danh-muc-dich-vu-spa.sql','task5-hoi-vien-goi.sql','task5-hoi-vien-kb3.sql','task5-hoa-don-kho-loyalty.sql','task5-dang-ky-the-checkin.sql','task5-pt-danh-muc.sql','task5-pt-lich.sql')){$sources.Add("data-gen/$p")}
        $result.Checks=@($checks.ToArray());$result.Passed=@($checks|Where-Object Passed).Count;$result.CompletedUtc=[datetime]::UtcNow.ToString('o')
        $result.SourceCommit=(& git -C $repoRoot rev-parse HEAD);$result.WorktreeStatus=@(& git -C $repoRoot status --short)
        $result.SourceHashes=@(foreach($p in @($sources|Sort-Object -Unique)){[pscustomobject]@{Path=$p;Sha256=(Get-FileHash -LiteralPath (Join-Path $repoRoot $p) -Algorithm SHA256).Hash}})
        Save 'dong-thoi.json' $concurrent.ToArray();Save 'manifest.json' $result
        Stop-Transcript | Out-Null
    }
}
