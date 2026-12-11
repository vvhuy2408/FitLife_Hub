#requires -Version 5.1
param(
 [string]$ServerInstance='.\MSSQL2022',
 [Parameter(Mandatory=$true)][ValidatePattern('^FitLife_[A-Za-z0-9_]+$')][string]$TenCsdl,
 [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+\.sql$')][string]$TruyVan,
 [hashtable]$ThamSo=@{},
 [ValidateRange(3,100)][int]$SoLuot=5,
 [string]$OutputDirectory=''
)
$ErrorActionPreference='Stop'
$path=Join-Path $PSScriptRoot ('truy-van/'+$TruyVan)
$text=[IO.File]::ReadAllText($path,[Text.UTF8Encoding]::new($false,$true))
$commands=[regex]::Replace($text,'(?s)/\*.*?\*/|--[^\r\n]*',' ')
if($commands -match '(?i)\b(INSERT|UPDATE|DELETE|MERGE|CREATE|ALTER|DROP|TRUNCATE|EXEC|EXECUTE)\b'){
 throw 'Bo do chi nhan truy van doc trong thu muc truy-van; khong nhan script cai dat hoac ghi du lieu.'
}
foreach($name in $ThamSo.Keys){
 if($name -notmatch '^[A-Za-z][A-Za-z0-9_]*$'){throw 'Ten tham so khong hop le.'}
 $value=$ThamSo[$name]
 $literal=if($null -eq $value){'NULL'}elseif($value -is [datetime]){"'"+$value.ToString('yyyy-MM-ddTHH:mm:ss',[Globalization.CultureInfo]::InvariantCulture)+"'"}
 elseif($value -is [bool]){[int]$value}elseif($value -is [ValueType]){[Convert]::ToString($value,[Globalization.CultureInfo]::InvariantCulture)}
 else{"N'"+([string]$value).Replace("'","''")+"'"}
 $regex=[regex]::new('(?im)(DECLARE\s+@'+[regex]::Escape($name)+'\s+[A-Za-z0-9_]+(?:\([0-9, ]+\))?\s*=\s*)[^;\r\n]+;')
 if($regex.Matches($text).Count -ne 1){throw "Khong tim thay dung mot DECLARE @$name."}
 $text=$regex.Replace($text,[Text.RegularExpressions.MatchEvaluator]{param($m)$m.Groups[1].Value+$literal+';'})
}
if(-not $OutputDirectory){$OutputDirectory=Join-Path $PSScriptRoot ('ket-qua/'+[guid]::NewGuid().ToString('N'))}
$OutputDirectory=[IO.Path]::GetFullPath($OutputDirectory)
if(Test-Path -LiteralPath $OutputDirectory){throw 'Thu muc ket qua phai moi.'}
$null=New-Item -ItemType Directory -Path $OutputDirectory
$b=[System.Data.SqlClient.SqlConnectionStringBuilder]::new()
$b['Data Source']=$ServerInstance;$b['Initial Catalog']=$TenCsdl;$b['Integrated Security']=$true
$b['Encrypt']=$true;$b['TrustServerCertificate']=$true;$b['Pooling']=$false
$db=[System.Data.SqlClient.SqlConnection]::new($b.ConnectionString)
$messages=[Collections.Generic.List[string]]::new()
$handler=[System.Data.SqlClient.SqlInfoMessageEventHandler]{param($s,$e)$messages.Add($e.Message)}
$db.add_InfoMessage($handler)
$runs=[Collections.Generic.List[object]]::new();$expectedHash=$null
try{
 $db.Open();$cmd=$db.CreateCommand()
 $cmd.CommandText="SELECT COUNT(*) FROM sys.extended_properties WHERE class=0 AND name=N'FitLifeGoiBanGiao' AND value=N'20261208';"
 if([int]$cmd.ExecuteScalar() -ne 1){throw 'Chi do tren CSDL thu do bo ban giao tao; khong do tren DB demo dang dung.'};$cmd.Dispose()
 for($i=0;$i -le $SoLuot;$i++){
  $messages.Clear();$all=[Collections.Generic.List[object]]::new();$timer=[Diagnostics.Stopwatch]::StartNew()
  foreach($batch in [regex]::Split($text,'(?im)^\s*GO\s*\r?$')){if($batch.Trim()){
   $cmd=$db.CreateCommand();$cmd.CommandText='SET NOCOUNT ON; SET STATISTICS IO ON; SET STATISTICS TIME ON; '+$batch;$cmd.CommandTimeout=300
   $a=[System.Data.SqlClient.SqlDataAdapter]::new($cmd);$ds=[System.Data.DataSet]::new()
   try{
    $null=$a.Fill($ds)
    foreach($t in $ds.Tables){$rows=@(foreach($row in $t.Rows){$o=[ordered]@{};foreach($col in $t.Columns){$v=$row[$col.ColumnName];$o[$col.ColumnName]=if($v -is [DBNull]){$null}elseif($v -is [datetime]){$v.ToString('o')}else{$v}};[pscustomobject]$o});$all.Add($rows)}
   }finally{$a.Dispose();$cmd.Dispose();$ds.Dispose()}
  }}
  $timer.Stop();$json=ConvertTo-Json -InputObject @($all.ToArray()) -Depth 15 -Compress
  $sha=[Security.Cryptography.SHA256]::Create();try{$hash=[BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($json)))}finally{$sha.Dispose()}
  if($null -eq $expectedHash){$expectedHash=$hash}elseif($hash -cne $expectedHash){throw 'Ket qua cac luot khong trung nhau; khong tong hop so do.'}
  if($i -gt 0){$runs.Add([pscustomobject]@{Luot=$i;ClientMs=$timer.Elapsed.TotalMilliseconds;ResultHash=$hash});[IO.File]::WriteAllLines((Join-Path $OutputDirectory ('luot-'+$i+'.txt')),$messages,[Text.UTF8Encoding]::new($false))}
 }
 $sorted=@($runs.ClientMs | Sort-Object);$n=$sorted.Count
 $median=if($n%2){$sorted[[int][math]::Floor($n/2)]}else{($sorted[$n/2-1]+$sorted[$n/2])/2}
 $report=[ordered]@{Status='PASS';Query=$TruyVan;Warmups=1;Runs=$SoLuot;ClientMedianMs=$median;ResultHash=$expectedHash;Samples=@($runs.ToArray());Scope='Thoi gian phia client gom thuc thi va nhan ket qua; khong phai do toan API, tai dong thoi hay Actual Plan.'}
 [IO.File]::WriteAllText((Join-Path $OutputDirectory 'ket-qua.json'),(ConvertTo-Json $report -Depth 8),[Text.UTF8Encoding]::new($false))
 [pscustomobject]$report
}finally{$db.Dispose()}
