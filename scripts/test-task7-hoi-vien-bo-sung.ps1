<# CN01/CN03..07 + phân quyền SQL ít quyền + hai phiên Spa. Giữ CSDL GUID và minh chứng. #>
param(
 [string]$ServerInstance='localhost',
 [string]$OutputDirectory,
 [string]$SourceRoot,
 [string]$TransferSourceFile
)
$ErrorActionPreference='Stop'
$runnerRoot=Split-Path -Parent $PSScriptRoot
if(!$SourceRoot){$SourceRoot=$runnerRoot}
$repo=[IO.Path]::GetFullPath($SourceRoot)
if(!$TransferSourceFile){$TransferSourceFile=Join-Path $runnerRoot 'sql/04-procedure-function/sp-dieu-chuyen-nhan-su.sql'}
if(!(Test-Path -LiteralPath $TransferSourceFile)){throw 'Transfer source file required.'}
$sourceCommit=(& git -C $repo rev-parse HEAD).Trim()
if($LASTEXITCODE -ne 0){throw 'Need source Git checkout.'}
$name='FitLife_Task7_Huy_'+[guid]::NewGuid().ToString('N')
if(!$OutputDirectory){$OutputDirectory=Join-Path $repo ('../_artifacts/task7-huy-'+$name.Substring(18))}
$OutputDirectory=[IO.Path]::GetFullPath($OutputDirectory)
if(Test-Path $OutputDirectory){throw 'Dùng thư mục minh chứng mới.'}
$null=New-Item -ItemType Directory -Path $OutputDirectory
$cs="Server=$ServerInstance;Database=$name;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5;Pooling=False"
$db=[Data.SqlClient.SqlConnection]::new($cs)
$passed=0;$hashes=@()
function Query([string]$Sql,$Connection=$db){
 $cmd=$Connection.CreateCommand();$cmd.CommandText=$Sql;$cmd.CommandTimeout=60
 $ad=[Data.SqlClient.SqlDataAdapter]::new($cmd)
 try{$ds=[Data.DataSet]::new();$null=$ad.Fill($ds);return ,$ds}finally{$ad.Dispose();$cmd.Dispose()}
}
function Run-File([string]$File){
 $path=Join-Path $repo $File
 $script:hashes+=@{Path=$File;SHA256=(Get-FileHash $path -Algorithm SHA256).Hash}
 $sql=Get-Content $path -Raw -Encoding UTF8
 $last=$null
 foreach($batch in [regex]::Split($sql,'(?im)^[ \t]*GO[ \t]*\r?$')){if($batch.Trim()){$last=Query $batch}}
 return ,$last
}
function Check([bool]$OK,[string]$Label){if(!$OK){throw "FAIL $Label"};$script:passed++;Write-Host "PASS $script:passed $Label"}
function Error-Code($Exception){$e=$Exception;while($e){if($e -is [Data.SqlClient.SqlException]){return $e.Number};$e=$e.InnerException};throw $Exception}
function Expect([string]$Sql,[int]$Expected,[string]$Label){
 $code=0;try{$null=Query $Sql}catch{$code=Error-Code $_.Exception}
 # REVERT ngay cả khi wrapper bị từ chối.
 $null=Query "IF USER_NAME()<>N'dbo' REVERT;"
 Check ($code -eq $Expected) "$Label ($code)"
}
function As-User([string]$User,[string]$Sql){
 try{return ,(Query "EXECUTE AS USER=N'$User'; $Sql REVERT;")}finally{$null=Query "IF USER_NAME()<>N'dbo' REVERT;"}
}
function Race([string]$Lock,[string]$One,[string]$Two,[string]$Label){
 $block=[Data.SqlClient.SqlConnection]::new($cs);$a=[Data.SqlClient.SqlConnection]::new($cs);$b=[Data.SqlClient.SqlConnection]::new($cs)
 $cmdA=$null;$cmdB=$null
 try{
  $block.Open();$a.Open();$b.Open()
  $idA=(Query 'SELECT @@SPID N;' $a).Tables[0].Rows[0].N;$idB=(Query 'SELECT @@SPID N;' $b).Tables[0].Rows[0].N
  $null=Query "BEGIN TRANSACTION; $Lock" $block
  $cmdA=$a.CreateCommand();$cmdA.CommandText=$One;$cmdA.CommandTimeout=30
  $cmdB=$b.CreateCommand();$cmdB.CommandText=$Two;$cmdB.CommandTimeout=30
  $started=[datetime]::UtcNow.ToString('o')
  $ra=$cmdA.BeginExecuteNonQuery();$rb=$cmdB.BeginExecuteNonQuery();$waits=0
  for($i=0;$i -lt 50;$i++){
   $waits=(Query "SELECT COUNT(*) N FROM sys.dm_exec_requests WHERE session_id IN($idA,$idB) AND wait_type LIKE 'LCK%';").Tables[0].Rows[0].N
   if($waits -eq 2){break};Start-Sleep -Milliseconds 100
  }
  $null=Query 'COMMIT;' $block
  $codes=@();foreach($pair in @(@($cmdA,$ra),@($cmdB,$rb))){try{$null=$pair[0].EndExecuteNonQuery($pair[1]);$codes+=0}catch{$codes+=Error-Code $_.Exception}}
  Check ($waits -eq 2 -and @($codes|Where-Object {$_ -eq 0}).Count -eq 1 -and @($codes|Where-Object {$_ -in @(56206,56207,2601,2627)}).Count -eq 1) "$Label observed two lock waits and exactly one winner ($codes)"
  @{Label=$Label;Sessions=@($idA,$idB);Waiters=$waits;Codes=$codes;StartedUTC=$started;FinishedUTC=[datetime]::UtcNow.ToString('o')} | ConvertTo-Json | Set-Content (Join-Path $OutputDirectory "$Label.json") -Encoding UTF8
 }finally{
  if($block.State -eq 'Open'){try{$null=Query 'IF @@TRANCOUNT>0 ROLLBACK;' $block}catch{}}
  if($cmdA){$cmdA.Dispose()};if($cmdB){$cmdB.Dispose()};$a.Dispose();$b.Dispose();$block.Dispose()
 }
}
try{
 Start-Transcript (Join-Path $OutputDirectory 'ket-qua.txt') | Out-Null
 & (Join-Path $repo 'scripts/nap-task5-chung.ps1') -ServerInstance $ServerInstance -TenCsdl $name *> (Join-Path $OutputDirectory 'nap-seed.txt')
 if(!$?){throw 'Không nạp được seed chung.'}
 $db.Open()
 $env=(Query "SELECT @@VERSION Version,SERVERPROPERTY('ProductVersion') ProductVersion,SERVERPROPERTY('MachineName') MachineName,(SELECT compatibility_level FROM sys.databases WHERE name=DB_NAME()) Compatibility;").Tables[0].Rows[0]
 @{Version=$env.Version;ProductVersion=$env.ProductVersion;Machine=$env.MachineName;Compatibility=$env.Compatibility} | ConvertTo-Json | Set-Content (Join-Path $OutputDirectory 'moi-truong.json') -Encoding UTF8
 foreach($file in @('sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql','sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql','sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql','sql/04-procedure-function/sp-thanh-toan-chung-hoa-don.sql','sql/04-procedure-function/sp-thanh-toan-goi-hoa-don.sql','sql/04-procedure-function/task7-tra-cuu-ban-goi.sql','sql/04-procedure-function/sp-dat-lich-hen-spa.sql','sql/04-procedure-function/sp-huy-lich-hen-spa.sql','sql/05-trigger/trg-giu-phan-cong-lich-spa.sql','sql/04-procedure-function/task7-hoi-vien-the.sql','sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql','sql/04-procedure-function/task7-quyen-hoi-vien.sql')){$null=Run-File $file}
 $seed=Run-File 'data-gen/task7-hoi-vien-bo-sung.sql'
 $m=@{};foreach($row in $seed.Tables[0].Rows){$m[$row.Ten]=[int]$row.Ma}
 $m | ConvertTo-Json | Set-Content (Join-Path $OutputDirectory 'ma-mau.json') -Encoding UTF8
 $null=Query @"
CREATE USER t7_le_tan WITHOUT LOGIN; CREATE USER t7_quan_ly WITHOUT LOGIN; CREATE USER t7_giam_doc WITHOUT LOGIN;
CREATE USER t7_a WITHOUT LOGIN; CREATE USER t7_b WITHOUT LOGIN; CREATE USER t7_chua_map WITHOUT LOGIN; CREATE USER t7_cong WITHOUT LOGIN;
ALTER ROLE flh_task7_le_tan ADD MEMBER t7_le_tan; ALTER ROLE flh_task7_quan_ly_hoi_vien ADD MEMBER t7_quan_ly; ALTER ROLE flh_task7_quan_ly_hoi_vien ADD MEMBER t7_giam_doc;
ALTER ROLE flh_task7_hoi_vien ADD MEMBER t7_a; ALTER ROLE flh_task7_hoi_vien ADD MEMBER t7_b; ALTER ROLE flh_task7_hoi_vien ADD MEMBER t7_chua_map; ALTER ROLE flh_task7_cong ADD MEMBER t7_cong;
INSERT dbo.HV_DANH_TINH_SQL(PrincipalSid,Loai,MaHV) SELECT sid,'HoiVien',$($m.HV_A) FROM sys.database_principals WHERE name='t7_a';
INSERT dbo.HV_DANH_TINH_SQL(PrincipalSid,Loai,MaHV) SELECT sid,'HoiVien',$($m.HV_B) FROM sys.database_principals WHERE name='t7_b';
INSERT dbo.HV_DANH_TINH_SQL(PrincipalSid,Loai,MaNV) SELECT sid,'NhanVien',49 FROM sys.database_principals WHERE name='t7_le_tan';
INSERT dbo.HV_DANH_TINH_SQL(PrincipalSid,Loai,MaNV) SELECT sid,'NhanVien',3 FROM sys.database_principals WHERE name='t7_quan_ly';
INSERT dbo.HV_DANH_TINH_SQL(PrincipalSid,Loai,MaNV) SELECT sid,'NhanVien',1 FROM sys.database_principals WHERE name='t7_giam_doc';
INSERT dbo.HV_DANH_TINH_SQL(PrincipalSid,Loai,MaThietBi) SELECT sid,'Cong',1 FROM sys.database_principals WHERE name='t7_cong';
"@
 $new=(As-User 't7_le_tan' "DECLARE @HV INT; EXEC hv_api.sp_DangKyHoiVien N'Đăng ký qua quyền','0987000003','999700000003','20000101',N'Khac',NULL,@HV OUTPUT; SELECT @HV MaHV;").Tables[0].Rows[0].MaHV
 Check ((Query "SELECT COUNT(*) N FROM dbo.TAI_KHOAN_LOYALTY tk JOIN dbo.HANG_HOI_VIEN h ON h.MaHang=tk.MaHang WHERE tk.MaHV=$new AND h.TenHang=N'Silver' AND tk.DiemHienTai=0;").Tables[0].Rows[0].N -eq 1) 'CN01 profile and exactly one zero-point Silver account'
 Expect "EXECUTE AS USER='t7_le_tan'; EXEC hv_api.sp_DangKyHoiVien N'Trùng','0987000003','999700000004','20000101',N'Nam';" 59304 'Duplicate profile refused'
 Expect "EXECUTE AS USER='t7_le_tan'; EXEC hv_api.sp_DangKyHoiVien N'Trẻ','0987000004','999700000004','20200101',N'Nam';" 59301 'Under-16 refused'
 $null=Query "CREATE TRIGGER dbo.tr_T7_FailLoyalty ON dbo.TAI_KHOAN_LOYALTY AFTER INSERT AS THROW 59590,N'Test rollback',1;"
 try {Expect "EXECUTE AS USER='t7_le_tan'; EXEC hv_api.sp_DangKyHoiVien N'Rollback','0987000004','999700000004','20000101',N'Nam';" 59590 'Forced Loyalty failure returned'}
 finally{$null=Query 'DROP TRIGGER dbo.tr_T7_FailLoyalty;'}
 Check ((Query "SELECT COUNT(*) N FROM dbo.HOI_VIEN WHERE SDT='0987000004';").Tables[0].Rows[0].N -eq 0) 'Loyalty failure rolls back new member too'
 Expect "EXECUTE AS USER='t7_le_tan'; EXEC hv_api.sp_QuanLyTheHoiVien $new,'CAP';" 59313 'No card before paid registration'
 Expect "EXECUTE AS USER='t7_le_tan'; EXEC hv_api.sp_QuanLyTheHoiVien $($m.HV_A),'CAP';" 59314 'No second active card'
 $null=As-User 't7_le_tan' "EXEC hv_api.sp_QuanLyTheHoiVien $($m.HV_A),'KHOA',$($m.THE_A);"
 $qr=(Query "SELECT MaQR FROM dbo.THE_HOI_VIEN WHERE MaThe=$($m.THE_A);").Tables[0].Rows[0].MaQR
 $scan=As-User 't7_cong' "EXEC hv_api.sp_CheckIn '$qr';"
 Check (!$scan.Tables[0].Rows[0].DuocVao) 'Locked card denied at mapped gate'
 $beforeHD=(Query 'SELECT COUNT(*) N FROM dbo.HOA_DON;').Tables[0].Rows[0].N
 $renew="DECLARE @DS dbo.DS_GOI_BAN; INSERT @DS SELECT MaGoi,1 FROM dbo.DANG_KY_GOI WHERE MaDK=$($m.DK_A); EXEC dbo.sp_LapHoaDonGoi @MaHV=$($m.HV_A),@KenhBan=N'Online',@PhuongThucTT=N'VNPay',@DanhSachGoi=@DS,@MaDKGiaHan=$($m.DK_A);"
 Expect $renew 52607 'Locked card blocks real Quyen online renewal'
 Check ((Query 'SELECT COUNT(*) N FROM dbo.HOA_DON;').Tables[0].Rows[0].N -eq $beforeHD) 'Failed renewal rolls back invoice'
 $null=As-User 't7_le_tan' "EXEC hv_api.sp_QuanLyTheHoiVien $($m.HV_A),'MO_KHOA',$($m.THE_A);"
 $beforeDK=(Query 'SELECT COUNT(*) N FROM dbo.DANG_KY_GOI;').Tables[0].Rows[0].N
 $null=Query $renew
 Check ((Query 'SELECT COUNT(*) N FROM dbo.DANG_KY_GOI;').Tables[0].Rows[0].N -eq $beforeDK+1) 'CN03 real online renewal creates one new registration'
 $old=(Query "SELECT * FROM dbo.DANG_KY_GOI WHERE MaDK=$($m.DK_A);").Tables[0].Rows[0]
 $latest=(Query "SELECT TOP(1) * FROM dbo.DANG_KY_GOI WHERE MaHV=$($m.HV_A) ORDER BY MaDK DESC;").Tables[0].Rows[0]
 Check ($latest.NgayBatDau -eq $old.NgayHetHan.AddDays(1)) 'Renewal starts after old expiry and leaves old registration intact'
 foreach($user in @('t7_a','t7_le_tan','t7_quan_ly','t7_cong')){
  Expect "EXECUTE AS USER='$user'; SELECT * FROM dbo.HOI_VIEN;" 229 "$user cannot read base profiles"
  Expect "EXECUTE AS USER='$user'; EXEC dbo.sp_TraCuuTinhTrangGoi @MaHV=$($m.HV_B);" 229 "$user cannot bypass wrapper"
 }
 Expect "EXECUTE AS USER='t7_chua_map'; EXEC hv_api.sp_XemGoiCuaToi;" 59401 'Unmapped user refused'
 Expect "EXECUTE AS USER='t7_a'; UPDATE dbo.HV_DANH_TINH_SQL SET MaHV=$($m.HV_B);" 229 'Member cannot replace identity mapping'
 Expect "EXECUTE AS USER='t7_a'; EXEC hv_api.sp_DanhTinh @Loai='HoiVien';" 229 'Identity helper is not a public entry point'
 Expect "EXECUTE AS USER='t7_a'; EXEC hv_api.sp_DanhSachCheckInTheoGio '20261101';" 229 'Member cannot invoke manager entry point'
 Expect "EXECUTE AS USER='t7_quan_ly'; EXEC hv_api.sp_DanhSachCheckInTheoGio '20261101',0,24,2;" 59406 'Manager cannot request another branch'
 $self=As-User 't7_a' 'EXEC hv_api.sp_XemGoiCuaToi;'
 Check (@($self.Tables[1].Rows | Where-Object {$_.MaHV -ne $m.HV_A}).Count -eq 0 -and $self.Tables[1].Rows.Count -gt 0) 'Member sees own packages only'
 $lookup=As-User 't7_le_tan' "EXEC hv_api.sp_TraCuuTinhTrangGoi @SDT='0987000002';"
 Check ($lookup.Tables[0].Rows[0].MaHV -eq $m.HV_B) 'CN07 receptionist exact lookup across chain'
 Expect "EXECUTE AS USER='t7_le_tan'; EXEC hv_api.sp_TraCuuTinhTrangGoi @SDT='0987000002',@MaHV=$($m.HV_A);" 59320 'CN07 ambiguous identifiers refused'
 # UTC biên CN04: 17h VN lấy đúng cận dưới, loại 18h; hội viên khác/chi nhánh khác không lẫn.
 $null=Query "INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi,GioVao) VALUES($($m.HV_A),1,1,'2026-11-01T10:00:00'),($($m.HV_A),1,1,'2026-11-01T11:00:00'),($($m.HV_B),2,11,'2026-11-01T10:00:00');"
 $list=As-User 't7_quan_ly' "EXEC hv_api.sp_DanhSachCheckInTheoGio '20261101',17,18;"
 Check ($list.Tables[0].Rows.Count -eq 1 -and $list.Tables[0].Rows[0].MaHV -eq $m.HV_A -and $list.Tables[1].Rows[0].SoLuot -eq 1) 'CN04 hour boundaries, branch filter and hourly count'
 $history=As-User 't7_a' "EXEC hv_api.sp_XemLichSuHoiVien '20261101','20261102';"
 Check ($history.Tables.Count -eq 4 -and $history.Tables[0].Rows.Count -eq 2) 'Four KB7 result sets with member scope'
 $null=Run-File 'scripts/task7-hoi-vien-cham-soc-fixture.sql'
 $care=As-User 't7_quan_ly' 'EXEC hv_api.sp_HoiVienCanChamSoc;'
 $cases=@{};foreach($r in (Query "SELECT Ten,Ma FROM dbo.T7_HUY_MAU WHERE Ten LIKE 'CS_%';").Tables[0].Rows){$cases[$r.Ten]=[int]$r.Ma}
 foreach($tag in @('CS_HAN_7','CS_LAN_CUOI_30','CS_CHUA_TAP_31')){
  Check (@($care.Tables[0].Rows|Where-Object {$_.MaHV -eq $cases[$tag]}).Count -eq 1) "CN05 includes $tag"
 }
 foreach($tag in @('CS_HAN_8','CS_LAN_CUOI_29','CS_CHUA_TAP_30','CS_KHAC_CHI_NHANH')){
  Check (@($care.Tables[0].Rows|Where-Object {$_.MaHV -eq $cases[$tag]}).Count -eq 0) "CN05 excludes $tag"
 }
 $all=As-User 't7_giam_doc' 'EXEC hv_api.sp_HoiVienCanChamSoc;'
 Check (@($all.Tables[0].Rows|Where-Object {$_.MaHV -eq $cases.CS_KHAC_CHI_NHANH}).Count -eq 1) 'Director can view care cases across branches'
 $day=(Query "SELECT CONVERT(VARCHAR(8),DATEADD(DAY,2,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),112) N;").Tables[0].Rows[0].N
 $spa="EXEC hv_api.sp_DatLichHenSpa $($m.VE_1),$($m.KTV),$($m.CM),'$day',$($m.CA);"
 Expect "EXECUTE AS USER='t7_b'; $spa" 56201 'Other member cannot book with A ticket'
 $null=As-User 't7_a' $spa
 $slots=As-User 't7_a' "EXEC hv_api.sp_TraCuuCaSpa 1,$($m.CM),'$day';"
 Check (@($slots.Tables[0].Rows | Where-Object {$_.MaKTV -eq $m.KTV -and $_.MaCa -eq $m.CA}).Count -eq 0) 'Booked Spa slot excluded from availability'
 $id=(Query "SELECT MaLichSpa FROM dbo.LICH_HEN_SPA WHERE MaHD=$($m.VE_1) AND TrangThai=N'DaDat';").Tables[0].Rows[0].MaLichSpa
 Expect "EXECUTE AS USER='t7_b'; EXEC hv_api.sp_HuyLichHenSpa $id;" 56210 'Other member cannot cancel A appointment'
 $null=As-User 't7_a' "EXEC hv_api.sp_HuyLichHenSpa $id;"
 $null=As-User 't7_a' $spa
 Check ((Query "SELECT COUNT(*) N FROM dbo.LICH_HEN_SPA WHERE MaHD=$($m.VE_1) AND TrangThai=N'DaDat';").Tables[0].Rows[0].N -eq 1) 'Canceled ticket reused exactly once'
 $newid=(Query "SELECT MaLichSpa FROM dbo.LICH_HEN_SPA WHERE MaHD=$($m.VE_1) AND TrangThai=N'DaDat';").Tables[0].Rows[0].MaLichSpa
 $null=As-User 't7_a' "EXEC hv_api.sp_HuyLichHenSpa $newid;"
 $one="EXECUTE AS USER='t7_a'; EXEC hv_api.sp_DatLichHenSpa $($m.VE_2),$($m.KTV),$($m.CM),'$day',$($m.CA); REVERT;"
 $two=$one.Replace([string]$m.VE_2,[string]$m.VE_3)
 Race "SELECT MaKTV FROM dbo.KY_THUAT_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE MaKTV=$($m.KTV);" $one $two 'tranh-cung-ca'
 Check ((Query "SELECT COUNT(*) N FROM dbo.LICH_HEN_SPA WHERE MaHD IN($($m.VE_2),$($m.VE_3)) AND TrangThai=N'DaDat';").Tables[0].Rows[0].N -eq 1) 'One actual appointment after slot race'
 $null=Query "DECLARE @Id INT=(SELECT MaLichSpa FROM dbo.LICH_HEN_SPA WHERE MaHD IN($($m.VE_2),$($m.VE_3)) AND TrangThai=N'DaDat'); EXEC dbo.sp_HuyLichHenSpa $($m.HV_A),@Id;"
 $one=$one.Replace([string]$m.VE_2,[string]$m.VE_4)
 $two=$one.Replace("'$day'","'"+([datetime]::ParseExact($day,'yyyyMMdd',$null).AddDays(1).ToString('yyyyMMdd'))+"'")
 Race "SELECT MaHD FROM dbo.HOA_DON WITH(UPDLOCK,HOLDLOCK) WHERE MaHD=$($m.VE_4);" $one $two 'tranh-cung-ve'
 Check ((Query "SELECT COUNT(*) N FROM dbo.LICH_HEN_SPA WHERE MaHD=$($m.VE_4) AND TrangThai=N'DaDat';").Tables[0].Rows[0].N -eq 1) 'One actual appointment after ticket race'
 Check ((Query "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($m.DK_B);").Tables[0].Rows[0].SoBuoiConLai -eq 12) 'Spa and check-in leave PT balance unchanged'
 . (Join-Path $PSScriptRoot 'test-task7-hoi-vien-review.ps1')
 Check ((Query 'SELECT @@TRANCOUNT N;').Tables[0].Rows[0].N -eq 0) 'No transaction leak'
 $constraint=Query 'DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;'
 Check (@($constraint.Tables|Where-Object {$_.Rows.Count -gt 0}).Count -eq 0) 'All FK and CHECK constraints pass'
 @{Status='PASS';SourceCommit=$sourceCommit;RunnerSha256=(Get-FileHash -LiteralPath $PSCommandPath).Hash;Database=$name;Passed=$passed;ProductVersion=$env.ProductVersion;Scope='CN01/CN03..07 and SQL user permissions; no web, Agent schedule or benchmark'} | ConvertTo-Json | Set-Content (Join-Path $OutputDirectory 'tong-ket.json') -Encoding UTF8
 Write-Host "PASS $passed; Database retained: $name; Evidence: $OutputDirectory"
}catch{
 @{Status='FAIL';Database=$name;Passed=$passed;Error=$_.Exception.Message} | ConvertTo-Json | Set-Content (Join-Path $OutputDirectory 'tong-ket.json') -Encoding UTF8
 throw
}finally{
 $hashes | ConvertTo-Json | Set-Content (Join-Path $OutputDirectory 'nguon-sha256.json') -Encoding UTF8
 $db.Dispose();Stop-Transcript -ErrorAction SilentlyContinue | Out-Null
}
