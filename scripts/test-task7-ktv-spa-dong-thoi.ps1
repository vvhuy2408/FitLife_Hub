#requires -Version 5.1
param(
 [string]$ServerInstance='localhost',
 [Parameter(Mandatory)][string]$SeedDirectory,
 [Parameter(Mandatory)][string]$SourceRoot,
 [Parameter(Mandatory)][string]$OutputDirectory
)
$ErrorActionPreference='Stop'
$seed=Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $SeedDirectory 'ban-ghep-thu.json')|ConvertFrom-Json
$name=$seed.Database
if($seed.Status -ne 'PASS' -or $name -cnotmatch '^FitLife_Ghep_Huy_[0-9a-f]{32}$'){throw 'Need isolated integration clone manifest.'}
$out=[IO.Path]::GetFullPath($OutputDirectory)
if(Test-Path -LiteralPath $out){throw 'Use new output directory.'}
$null=New-Item -ItemType Directory -Path $out
$cs="Server=$ServerInstance;Database=$name;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Pooling=False"
$db=[Data.SqlClient.SqlConnection]::new($cs)
$sourceCommit=(& git -C $SourceRoot rev-parse HEAD).Trim()
if($LASTEXITCODE -ne 0){throw 'Need source Git checkout.'}
$hashes=@()
function Q([string]$text,$connection=$db){
 $cmd=$connection.CreateCommand();$cmd.CommandText=$text;$cmd.CommandTimeout=45
 $da=[Data.SqlClient.SqlDataAdapter]::new($cmd)
 try{$ds=[Data.DataSet]::new();$null=$da.Fill($ds);return ,$ds}finally{$da.Dispose();$cmd.Dispose()}
}
function Code($exception){
 while($exception){if($exception -is [Data.SqlClient.SqlException]){return $exception.Number};$exception=$exception.InnerException}
 throw 'Expected SQL error.'
}
function Rows($table){
 @(foreach($row in $table.Rows){
  $o=[ordered]@{};foreach($col in $table.Columns){$o[$col.ColumnName]=if($row[$col] -is [DBNull]){$null}else{$row[$col]}}
  [pscustomobject]$o
 })
}
$settings='SET NOCOUNT ON;SET ANSI_NULLS ON;SET QUOTED_IDENTIFIER ON;SET ANSI_PADDING ON;SET ANSI_WARNINGS ON;SET ARITHABORT ON;SET CONCAT_NULL_YIELDS_NULL ON;SET NUMERIC_ROUNDABORT OFF;'
$proof=@()
$clone='dbo.sp_DieuChuyenNhanSu_LockKtv_Test84'
$bookingClone='dbo.sp_DatLichHenSpa_Pause_Test84'
$createdTransfer=$false
$createdBooking=$false
try{
 $db.Open();$null=Q $settings
 $null=Q "IF OBJECT_ID(N'$clone') IS NOT NULL OR OBJECT_ID(N'$bookingClone') IS NOT NULL THROW 52000,'Test clones already exist.',1;"
 $null=Q "IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_SU WHERE MaNV=39 AND MaCN_HienTai=3) OR NOT EXISTS(SELECT 1 FROM dbo.NHAN_SU WHERE MaNV=43 AND MaCN_HienTai=7) THROW 52000,'Use fresh Task5 integration fixture for this race.',1;"

 foreach($rel in @('sql/05-trigger/trg-lich-su-dieu-chuyen-check-overlap.sql','sql/04-procedure-function/sp-dieu-chuyen-nhan-su.sql')){
  $p=Join-Path $SourceRoot $rel
  $hashes+=@{Path=$rel;SHA256=(Get-FileHash -LiteralPath $p).Hash}
  $raw=Get-Content -Raw -Encoding UTF8 -LiteralPath $p
  $text=$raw -replace '(?im)^\s*USE\s+FitLifeHubDB\s*;\s*$',''
  foreach($batch in [regex]::Split($text,'(?im)^\s*GO\s*$')){if($batch.Trim()){$null=Q $batch}}
  if($rel -like '*sp-dieu*'){$transfer=$text}
 }
 if((Q "SELECT OBJECT_ID(N'$clone') N;").Tables[0].Rows[0].N -isnot [DBNull]){throw 'Fixture clone already exists.'}
 $fixed=$transfer.Replace('dbo.sp_DieuChuyenNhanSu',$clone)
 $needle='BEGIN TRANSACTION;'
 if([regex]::Matches($fixed,[regex]::Escape($needle)).Count -ne 1){throw 'Transfer transaction preamble changed.'}
 $fixed=$fixed.Replace($needle,($needle+[Environment]::NewLine+"DECLARE @LockedKtv INT; SELECT @LockedKtv=MaKTV FROM dbo.KY_THUAT_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE MaKTV=@MaNV;"))
 foreach($batch in [regex]::Split($fixed,'(?im)^\s*GO\s*$')){if($batch.Trim()){$null=Q $batch}}
 $createdTransfer=$true

 $path=Join-Path $SourceRoot 'sql/04-procedure-function/sp-dat-lich-hen-spa.sql'
 $booking=Get-Content -Raw -Encoding UTF8 -LiteralPath $path
 $hashes+=@{Path='sql/04-procedure-function/sp-dat-lich-hen-spa.sql';SHA256=(Get-FileHash -LiteralPath $path).Hash}
 $booking=$booking.Replace('dbo.sp_DatLichHenSpa',$bookingClone)
 $hook='(?=        IF 1 <> \(\r?\n            SELECT COUNT_BIG\(\*\) FROM dbo.LICH_SU_DIEU_CHUYEN)'
 if([regex]::Matches($booking,$hook).Count -ne 1){throw 'Booking lock boundary changed.'}
 $booking=[regex]::Replace($booking,$hook,("        WAITFOR DELAY '00:00:03';"+[Environment]::NewLine))
 foreach($batch in [regex]::Split($booking,'(?im)^\s*GO\s*$')){if($batch.Trim()){$null=Q $batch}}
 $createdBooking=$true
 foreach($scenario in @(@{Mode='ORIGINAL';KTV=39;HV=[int]$seed.Manifest.HV_A;CN=3;NewCN=2;NV=51;Procedure='dbo.sp_DieuChuyenNhanSu'},
                       @{Mode='FIXTURE_LOCK_KTV_FIRST';KTV=43;HV=[int]$seed.Manifest.HV_B;CN=7;NewCN=8;NV=52;Procedure=$clone})){
  $ktv=$scenario.KTV;$hv=$scenario.HV;$cn=$scenario.CN;$nv=$scenario.NV
  $fixture=Q @"
IF NOT EXISTS(SELECT 1 FROM dbo.KY_THUAT_VIEN WHERE MaKTV=$ktv) INSERT dbo.KY_THUAT_VIEN(MaKTV) VALUES($ktv);
IF NOT EXISTS(SELECT 1 FROM dbo.KTV_CHUYEN_MON WHERE MaKTV=$ktv AND MaChuyenMon=$($seed.Manifest.CM)) INSERT dbo.KTV_CHUYEN_MON VALUES($ktv,$($seed.Manifest.CM));
IF EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA WHERE MaKTV=$ktv AND TrangThai=N'DaDat') THROW 52001,'Technician has preexisting future appointments.',1;
DECLARE @DS dbo.DS_GOI_BAN,@HD INT,@N INT;
INSERT @DS VALUES($($seed.Manifest.GOI_SPA),1);
EXEC dbo.sp_LapHoaDonGoi @MaHV=$hv,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@DS,@MaCN=$cn,@MaNV=$nv,@MaHD=@HD OUTPUT,@SoDangKyTao=@N OUTPUT;
SELECT @HD HD,CONVERT(char(8),DATEADD(day,3,DATEADD(hour,7,SYSUTCDATETIME())),112) DayVN;
"@
  $inputRow=$fixture.Tables[$fixture.Tables.Count-1].Rows[0];$hd=[int]$inputRow.HD;$day=$inputRow.DayVN
  $before=Rows (Q "SELECT MaNV,MaCN,NgayBatDau,NgayKetThuc FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=$ktv ORDER BY NgayBatDau;").Tables[0]
  $a=[Data.SqlClient.SqlConnection]::new($cs);$b=[Data.SqlClient.SqlConnection]::new($cs);$ca=$null;$cb=$null
  try{
   $a.Open();$b.Open();$null=Q $settings $a;$null=Q $settings $b
   $null=Q 'SET DEADLOCK_PRIORITY LOW;' $a
   $spidA=(Q 'SELECT @@SPID N;' $a).Tables[0].Rows[0].N
   $spidB=(Q 'SELECT @@SPID N;' $b).Tables[0].Rows[0].N
   $ca=$a.CreateCommand();$ca.CommandTimeout=30
   $ca.CommandText="DECLARE @L INT; EXEC $bookingClone $hv,$hd,$ktv,$($seed.Manifest.CM),'$day',$($seed.Manifest.CA),@L OUTPUT;"
   $started=[datetime]::UtcNow.ToString('o')
   $pendingA=$ca.BeginExecuteNonQuery()
   $paused=$false
   for($i=0;$i -lt 30;$i++){
    $wait=Q "SELECT wait_type FROM sys.dm_exec_requests WHERE session_id=$spidA AND wait_type='WAITFOR';"
    if($wait.Tables[0].Rows.Count){$paused=$true;break};Start-Sleep -Milliseconds 50
   }
   if(!$paused){throw 'Booking did not reach its test-only post-KTV pause.'}
   $cb=$b.CreateCommand();$cb.CommandTimeout=30
   $cb.CommandText="EXEC $($scenario.Procedure) @MaNV=$ktv,@MaCN_Moi=$($scenario.NewCN),@NgayBatDau_Moi='$day',@MaNV_Duyet=1;"
   $started=[datetime]::UtcNow.ToString('o')
   $pending=$cb.BeginExecuteNonQuery()
   $observed=@()
   for($i=0;$i -lt 50;$i++){
    $wait=Q "SELECT session_id,blocking_session_id,wait_type,wait_resource FROM sys.dm_exec_requests WHERE session_id=$spidB AND blocking_session_id=$spidA AND wait_type LIKE 'LCK%';"
    if($wait.Tables[0].Rows.Count){$observed=Rows $wait.Tables[0];break};Start-Sleep -Milliseconds 100
   }
   if(!$observed.Count){throw 'Could not establish deterministic blocking before booking.'}
   $codeA=0;$codeB=0
   try{$null=$ca.EndExecuteNonQuery($pendingA)}catch{$codeA=Code $_.Exception}
   try{$null=$cb.EndExecuteNonQuery($pending)}catch{$codeB=Code $_.Exception}
   $after=Rows (Q "SELECT MaNV,MaCN,NgayBatDau,NgayKetThuc FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=$ktv ORDER BY NgayBatDau;").Tables[0]
   $appointments=Rows (Q "SELECT MaLichSpa,MaHV,MaHD,MaKTV,MaCN,NgayHen,TrangThai FROM dbo.LICH_HEN_SPA WHERE MaHD=$hd;").Tables[0]
   $invalid=(Q "SELECT COUNT(*) N FROM dbo.LICH_HEN_SPA l WHERE l.MaHD=$hd AND l.TrangThai=N'DaDat' AND NOT EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=l.MaKTV AND dc.MaCN=l.MaCN AND dc.NgayBatDau<=l.NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=l.NgayHen));").Tables[0].Rows[0].N
   if($scenario.Mode -eq 'ORIGINAL'){
    if($codeA -ne 1205 -or $codeB -ne 0 -or $appointments.Count -ne 0){throw "Expected original deadlock A=1205 B=0, got $codeA/$codeB."}
   }else{
    if($codeA -ne 0 -or $codeB -ne 56215 -or $appointments.Count -ne 1 -or
       (ConvertTo-Json -InputObject $before -Depth 4) -cne (ConvertTo-Json -InputObject $after -Depth 4)){throw "KTV-first fixture failed A=$codeA B=$codeB."}
   }
   if($invalid -ne 0){throw 'Appointment lost work coverage.'}
   $proof+=@{Mode=$scenario.Mode;Input=$scenario;Ticket=$hd;DayVN=$day;Sessions=@($spidA,$spidB);ObservedBlocking=$observed;
    StartedUTC=$started;FinishedUTC=[datetime]::UtcNow.ToString('o');BookingCode=$codeA;TransferCode=$codeB;
    Before=$before;After=$after;Appointments=$appointments;InvalidAppointments=$invalid;Status='PASS'}
   Write-Host "PASS $($scenario.Mode) Booking=$codeA Transfer=$codeB"
  }finally{
   foreach($c in @($a,$b)){if($c.State -eq 'Open'){try{$null=Q 'IF @@TRANCOUNT>0 ROLLBACK;' $c}catch{}};$c.Dispose()}
   if($ca){$ca.Dispose()};if($cb){$cb.Dispose()}
  }
 }
 @{Status='PASS';Server=$ServerInstance;Database=$name;SourceCommit=$sourceCommit;SourceHashes=$hashes;
  Scope='Main booking cloned with only a post-KTV WAITFOR hook; original transfer vs test-only KTV-first transfer clone';Cases=$proof}|
  ConvertTo-Json -Depth 12|Set-Content -LiteralPath (Join-Path $out 'dong-thoi-ktv-spa.json') -Encoding UTF8
}finally{
 if($db.State -eq 'Open'){
  if($createdTransfer){$null=Q "DROP PROCEDURE IF EXISTS $clone;"}
  if($createdBooking){$null=Q "DROP PROCEDURE IF EXISTS $bookingClone;"}
 }
 $db.Dispose()
}
