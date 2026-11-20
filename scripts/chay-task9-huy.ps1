<# Tạo CSDL GUID mới, giữ CSDL/minh chứng. Không ghi CSDL nhóm, không đo A/B.
Fixture hóa đơn chỉ để thử độc lập pipeline Huy; Quyên thay bằng hóa đơn thật khi ghép.
#>
param(
 [string]$ServerInstance='localhost',
 [ValidateSet('Nho','Lon')][string]$QuyMo='Nho',
 [int]$Seed=20261105,
 [string]$OutputDirectory
)
$ErrorActionPreference='Stop'
$repo=Split-Path -Parent $PSScriptRoot
$name='FitLife_Task9_Huy_'+[guid]::NewGuid().ToString('N')
if (!$OutputDirectory) { $OutputDirectory=Join-Path $repo ('../_artifacts/task9-huy-'+$name.Substring(18)) }
$OutputDirectory=[IO.Path]::GetFullPath($OutputDirectory)
if (Test-Path -LiteralPath $OutputDirectory) { throw 'OutputDirectory phải mới để không ghi đè minh chứng.' }
$null=New-Item -ItemType Directory -Path $OutputDirectory
$config=if ($QuyMo -eq 'Lon') {
 @{SoHoiVien=80000;SoHoatDong=36000;SoDangKy=200000;LuotMoiNgay=18000;TuNgay="'20260801'";DenNgay="'20261101'"}
} else {
 @{SoHoiVien=120;SoHoatDong=72;SoDangKy=300;LuotMoiNgay=600;TuNgay="'20261025'";DenNgay="'20261101'"}
}
$config.CsdlThu="N'$name'"; $config.Seed=$Seed; $config.MaCNHoSo=1; $config.MaNVHoSo=49
$cn=[System.Data.SqlClient.SqlConnection]::new("Server=$ServerInstance;Database=master;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5;Pooling=False")
$started=[datetime]::UtcNow
$sources=[Collections.Generic.List[object]]::new()
$checks=0
function Query([string]$Sql) {
 $cmd=$cn.CreateCommand();$cmd.CommandText=$Sql;$cmd.CommandTimeout=600
 $adapter=[System.Data.SqlClient.SqlDataAdapter]::new($cmd)
 try { $ds=[System.Data.DataSet]::new();$null=$adapter.Fill($ds);return ,$ds }
 finally {$adapter.Dispose();$cmd.Dispose()}
}
function Save-Data($Data,[string]$Label) {
 for($i=0;$i -lt $Data.Tables.Count;$i++) {
  $rows=@(foreach($row in $Data.Tables[$i].Rows) {
   $o=[ordered]@{};foreach($col in $Data.Tables[$i].Columns) {
    $v=$row[$col.ColumnName]
    $o[$col.ColumnName]=if($v -is [DBNull]){$null} elseif($v -is [datetime]){$v.ToString('yyyy-MM-ddTHH:mm:ss')}else{$v}
   };[pscustomobject]$o
  })
  ConvertTo-Json -InputObject $rows -Depth 5 | Set-Content -LiteralPath (Join-Path $OutputDirectory "$Label-$i.json") -Encoding UTF8
  if($rows.Count) {$rows | Export-Csv -LiteralPath (Join-Path $OutputDirectory "$Label-$i.csv") -NoTypeInformation -Encoding UTF8}
 }
}
function Run-File([string]$Relative,[switch]$Schema,[switch]$MySeed) {
 $path=Join-Path $repo $Relative
 $sources.Add([pscustomobject]@{Path=$Relative;SHA256=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash})
 $sql=Get-Content -LiteralPath $path -Raw -Encoding UTF8
 if($Schema){$sql=$sql -replace '(?im)^\s*(USE\s+master|CREATE\s+DATABASE\s+FitLifeHubDB|USE\s+FitLifeHubDB)\s*;?\s*$',''}
 if($MySeed){$sql=$sql -replace '(?im)^\s*USE\s+FitLifeHubDB\s*;\s*$',''}
 foreach($key in $config.Keys) {
  $pattern='(?im)(DECLARE\s+@'+[regex]::Escape($key)+'\s+(?:INT|SYSNAME|DATE)\s*=\s*)NULL(\s*;)'
  $value=[string]$config[$key]
  $sql=[regex]::Replace($sql,$pattern,[Text.RegularExpressions.MatchEvaluator]{param($m) $m.Groups[1].Value+$value+$m.Groups[2].Value})
 }
 if($cn.Database -cne $name -or $sql -match '(?im)^\s*(USE\b|(CREATE|ALTER|DROP)\s+DATABASE\b|:)') {throw "Sai đích hoặc chỉ thị CSDL: $Relative"}
 Write-Host "RUN $Relative"
 $last=$null
 foreach($batch in [regex]::Split($sql,'(?im)^[ \t]*GO[ \t]*\r?$')) {if($batch.Trim()) {$last=Query $batch}}
 return ,$last
}
function Check([bool]$Condition,[string]$Label) {
 if(!$Condition){throw "FAIL $Label"};$script:checks++;Write-Host "PASS $script:checks $Label"
}
try {
 Start-Transcript -LiteralPath (Join-Path $OutputDirectory 'ket-qua.txt') | Out-Null
 $cn.Open()
 $null=Query "IF DB_ID(N'$name') IS NOT NULL THROW 59050,'Database exists',1; CREATE DATABASE [$name];"
 $null=Query "ALTER DATABASE [$name] SET COMPATIBILITY_LEVEL=160;";$cn.ChangeDatabase($name)
 $envData=Query "SELECT @@VERSION AS Version,SERVERPROPERTY('MachineName') MachineName,SERVERPROPERTY('Edition') Edition,SERVERPROPERTY('ProductVersion') ProductVersion,(SELECT compatibility_level FROM sys.databases WHERE name=DB_NAME()) Compatibility;"
 Save-Data $envData 'moi-truong'
 $null=Run-File 'sql/01-schema/Final.sql' -Schema
 $null=Run-File 'data-gen/data-chi-nhanh.sql' -MySeed
 $profiles=Run-File 'data-gen/task9-hoi-vien-goi.sql';Save-Data $profiles 'ban-giao-quyen'
 $null=Run-File 'scripts/task9-huy-hoa-don-gia-lap.sql'
 $pt=Run-File 'data-gen/task9-dang-ky-the.sql';Save-Data $pt 'ban-giao-vy'
 $null=Run-File 'data-gen/task9-checkin.sql'
 $audit=Run-File 'data-gen/task9-doi-soat.sql';Save-Data $audit 'doi-soat'
 foreach($row in $audit.Tables[0].Rows) {Check ($row.SoLoi -eq 0) $row.TieuChi}
 $constraint=Query 'DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;'
 Check ((@($constraint.Tables | Where-Object {$_.Rows.Count -gt 0})).Count -eq 0) 'DBCC CHECKCONSTRAINTS'
 # Chạy các file KB7 thật; so số dòng với phép đếm độc lập.
 foreach($m in $audit.Tables[4].Rows) {
  foreach($branch in @('checkin','goi','pt-danh-gia','inbody')) {
   $relative="sql/06-benchmark/kb7-$branch.sql";$path=Join-Path $repo $relative
   $sources.Add([pscustomobject]@{Path=$relative;SHA256=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash})
   $query=Get-Content -LiteralPath $path -Raw -Encoding UTF8
   $query=$query.Replace('DECLARE @MaHV INT = NULL;',"DECLARE @MaHV INT = $($m.MaHV);")
   $query=$query.Replace("'20261025'",$config.TuNgay).Replace("'20261101'",$config.DenNgay)
   $data=Query $query
   $expected=switch($branch){'checkin'{$m.SoLuot};'goi'{$m.SoGoi};'pt-danh-gia'{$m.SoBuoiPT};'inbody'{$m.SoInBody}}
   Check ($data.Tables[0].Rows.Count -eq $expected) "KB7 $($m.VaiTro) $branch = $expected rows"
   Save-Data $data "kb7-$($m.VaiTro)-$branch"
  }
 }
 # Lưu trạng thái hoàn tất; số đo ở đây là thời gian chuẩn bị, không phải benchmark.
 $summary=[ordered]@{Status='PASS';Database=$name;Server=$ServerInstance;QuyMo=$QuyMo;Config=$config;Checks=$checks;
  StartedUTC=$started.ToString('o');FinishedUTC=[datetime]::UtcNow.ToString('o');
  Scope='Huy generation and reconciliation only; isolated invoice fixture; PT history pending Vy; no A/B measured'}
 $summary | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $OutputDirectory 'tong-ket.json') -Encoding UTF8
 Write-Host "PASS $checks; retained database $name; evidence $OutputDirectory"
} catch {
 @{Status='FAIL';Database=$name;Checks=$checks;Error=$_.Exception.Message} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $OutputDirectory 'tong-ket.json') -Encoding UTF8
 throw
} finally {
 $sources | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $OutputDirectory 'nguon-sha256.json') -Encoding UTF8
 $cn.Dispose();Stop-Transcript -ErrorAction SilentlyContinue | Out-Null
}
