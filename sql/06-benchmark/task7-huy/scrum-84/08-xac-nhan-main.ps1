#requires -Version 5.1
param(
 [string]$ServerInstance='localhost',
 [Parameter(Mandatory)][string]$SeedDirectory,
 [Parameter(Mandatory)][string]$SourceRoot,
 [Parameter(Mandatory)][string]$OutputDirectory
)
$ErrorActionPreference='Stop'
$seedPath=(Resolve-Path -LiteralPath $SeedDirectory).Path
$manifestPath=Join-Path $seedPath 'ban-ghep-thu.json'
$seed=Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
if($seed.Status -ne 'PASS' -or $seed.Database -cnotmatch '^FitLife_Ghep_Huy_[0-9a-f]{32}$'){throw 'Need fresh isolated integration clone.'}
$out=[IO.Path]::GetFullPath($OutputDirectory)
if(Test-Path -LiteralPath $out){throw 'OutputDirectory must be new.'}
$null=New-Item -ItemType Directory -Path $out
$db=[Data.SqlClient.SqlConnection]::new("Server=$ServerInstance;Database=$($seed.Database);Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Pooling=False")
function Q([string]$text){
 $cmd=$db.CreateCommand();$cmd.CommandText=$text;$cmd.CommandTimeout=120
 $da=[Data.SqlClient.SqlDataAdapter]::new($cmd)
 try{$ds=[Data.DataSet]::new();$null=$da.Fill($ds);return ,$ds}finally{$da.Dispose();$cmd.Dispose()}
}
function Save($value,[string]$file){ConvertTo-Json -InputObject $value -Depth 12|Set-Content -LiteralPath (Join-Path $out $file) -Encoding UTF8}
function Snapshot {
 $result=[ordered]@{}
 foreach($item in @(
  @('HOA_DON','MaHD,MaHV,MaCN,MaNV,KenhBan,PhuongThucTT,TongTien,GiamGia,ThanhTien,NgayLap','MaHD'),
  @('DANG_KY_GOI','MaDK,MaHV,MaGoi,MaHD,MaCN,NgayBatDau,NgayHetHan,SoBuoiTong,SoBuoiConLai,TrangThai','MaDK'),
  @('LICH_SU_CHECKIN','MaCheckIn,MaHV,MaCN,MaThietBi,GioVao','MaCheckIn'),
  @('LICH_HEN_SPA','MaLichSpa,MaHV,MaHD,MaKTV,MaCN,MaCa,MaChuyenMon,NgayHen,TrangThai','MaLichSpa'),
  @('LICH_SU_TICH_DIEM','MaHD,SoDiem','MaHD'),
  @('TAI_KHOAN_LOYALTY','MaHV,DiemHienTai','MaHV'))){
   $result[$item[0]]=@((Q "SELECT (SELECT $($item[1]) FROM dbo.$($item[0]) ORDER BY $($item[2]) FOR JSON PATH,INCLUDE_NULL_VALUES) J;").Tables[0].Rows[0].J | ConvertFrom-Json)
 }
 return $result
}
$started=[datetime]::UtcNow.ToString('o')
try{
 $db.Open()
 $null=Q 'SET ANSI_NULLS ON;SET QUOTED_IDENTIFIER ON;SET ARITHABORT ON;SET ANSI_WARNINGS ON;SET ANSI_PADDING ON;SET CONCAT_NULL_YIELDS_NULL ON;SET NUMERIC_ROUNDABORT OFF;'
 Save (Snapshot) 'truoc.json'
 $path=Join-Path $PSScriptRoot '06-luong-that.sql'
 $sql=Get-Content -Raw -Encoding UTF8 -LiteralPath $path
 $result=Q $sql
 $sets=@(foreach($table in $result.Tables){,@(foreach($row in $table.Rows){
  $o=[ordered]@{};foreach($col in $table.Columns){$o[$col.ColumnName]=if($row[$col] -is [DBNull]){$null}else{$row[$col]}}
  [pscustomobject]$o
 })})
 Save $sets 'ket-qua.json'
 Save (Snapshot) 'sau.json'
 $paths=@('sql/01-schema/Final.sql','scripts/nap-task5-chung.ps1','data-gen/task7-hoi-vien-tich-hop.sql')+
  @(Get-ChildItem -LiteralPath (Join-Path $SourceRoot 'data-gen') -Filter 'task5-*.sql'|ForEach-Object {'data-gen/'+$_.Name})+
  @('sql/04-procedure-function/sp-thanh-toan-chung-hoa-don.sql','sql/04-procedure-function/sp-thanh-toan-goi-hoa-don.sql',
    'sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql','sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql',
    'sql/04-procedure-function/sp-dat-lich-hen-spa.sql','sql/04-procedure-function/sp-huy-lich-hen-spa.sql')
 $hashes=@(foreach($rel in $paths){@{Path=$rel;SHA256=(Get-FileHash -LiteralPath (Join-Path $SourceRoot $rel)).Hash}})
 $runtime=(Q "SELECT CONVERT(varchar(32),SERVERPROPERTY('ProductVersion')) Version,compatibility_level Compatibility FROM sys.databases WHERE database_id=DB_ID();").Tables[0].Rows[0]
 $sourceCommit=(& git -C $SourceRoot rev-parse HEAD).Trim()
 Save @{Status='PASS';SourceCommit=$sourceCommit;Server=$ServerInstance;Database=$seed.Database;
  Version=$runtime.Version;Compatibility=$runtime.Compatibility;StartedUTC=$started;FinishedUTC=[datetime]::UtcNow.ToString('o');
  SeedManifest=$seed;SourceHashes=$hashes;TestSha256=(Get-FileHash -LiteralPath $path).Hash;
  Scope='Main source with Task5 seed and supplementary integration fixture; team acceptance pending'} 'manifest.json'
 Copy-Item -LiteralPath $path -Destination $out
 Write-Host 'PASS BUY-CHECKIN, RENEW-CHECKIN, SPA-BOOK-CANCEL-REUSE; before/after saved.'
}finally{$db.Dispose()}
