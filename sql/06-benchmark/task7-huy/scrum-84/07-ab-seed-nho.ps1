$ErrorActionPreference='Stop'
$root=$PSScriptRoot
$src=Join-Path $root 'source-main'
$run=Get-Content -Raw (Join-Path $root '03-kb1-kb7/tong-ket.json')|ConvertFrom-Json
$ids=@(Get-Content -Raw (Join-Path $root '03-kb1-kb7/manifest.json')|ConvertFrom-Json)[0]
if($run.Status -ne 'PASS' -or $run.Server -ne 'localhost' -or $run.Database -cne 'FitLife_Task7_Demo_6013a37c08d24e1dabbbc33230e5ebc4'){throw 'Sai CSDL riêng.'}
$from=([datetime]$run.From).ToString('yyyyMMdd')
$until=([datetime]$run.Until).ToString('yyyyMMdd')
$day=([datetime]$run.Until).AddDays(-1).ToString('yyyy-MM-dd')
$conn=[Data.SqlClient.SqlConnection]::new("Server=localhost;Database=$($run.Database);Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Pooling=False")
function Invoke-Query([string]$sql){
  $cmd=$conn.CreateCommand();$cmd.CommandText=$sql
  $adapter=[Data.SqlClient.SqlDataAdapter]::new($cmd)
  try {
    $ds=[Data.DataSet]::new();$null=$adapter.Fill($ds)
    $rows=@(if($ds.Tables.Count -gt 0){foreach($r in $ds.Tables[0].Rows){
      $item=[ordered]@{}
      foreach($col in $ds.Tables[0].Columns){
        $value=$r[$col.ColumnName]
        $item[$col.ColumnName]=if($value -is [DBNull]){$null}else{$value}
      }
      [pscustomobject]$item
    }})
    return ,$rows
  } finally {$adapter.Dispose();$cmd.Dispose()}
}
function Read-Repo([string]$file){Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $src $file)}
function Json($v){ConvertTo-Json -InputObject $v -Depth 12 -Compress}
$k1=@(foreach($row in @(@('Tron','T5-HUY-TRON_HET_HAN',$true),@('PT','T5-HUY-PT_A',$true),@('Khoa','T5-HUY-THE_KHOA',$false))){
  $q=(Read-Repo 'sql/06-benchmark/kb1-xac-thuc.sql').Replace('DECLARE @MaQR VARCHAR(255) = NULL;', "DECLARE @MaQR VARCHAR(255) = '$($row[1])';")
  $q=$q.Replace('DECLARE @MaThietBi INT = NULL;', 'DECLARE @MaThietBi INT = 1;')
  $q=$q.Replace('DECLARE @ThoiDiemUTC DATETIME2(0) = NULL;', "DECLARE @ThoiDiemUTC DATETIME2(0) = '$($day)T03:00:00';")
  @{Id="KB1-$($row[0])";Query=$q;Allow=$row[2]}
})
$k7=@(foreach($branch in 'checkin','pt-danh-gia','inbody','goi'){
  foreach($person in 'HVA','HVB','HVTrong'){
    $member=[int]$ids.$person
    $q=(Read-Repo "sql/06-benchmark/kb7-$branch.sql").Replace('DECLARE @MaHV INT = NULL;', "DECLARE @MaHV INT = $member;")
    $q=$q.Replace("'20261025'","'$from'").Replace("'20261101'","'$until'")
    @{Id="KB7-$branch-$person";Query=$q;Member=$member;Empty=$person -eq 'HVTrong'}
  }
})
$groups=@(
 @{Cases=$k1;File='sql/02-index/task9-huy-kb1-ab.sql';Name='IX_T9_HUY_KB1_DangKy_HV_TrangThai';Target='dbo.DANG_KY_GOI'},
 @{Cases=$k7;File='sql/02-index/task9-huy-kb7-ab.sql';Name='IX_T9_HUY_KB7_CheckIn_HV_GioVao';Target='dbo.LICH_SU_CHECKIN'}
)
$state="SELECT OBJECT_NAME(object_id) Bang,name,is_unique,is_disabled,has_filter,filter_definition FROM sys.indexes WHERE OBJECT_SCHEMA_NAME(object_id)=N'dbo' AND name IS NOT NULL ORDER BY Bang,name;"
$proof=[Collections.Generic.List[object]]::new()
try {
 $conn.Open()
 $null=Invoke-Query 'SET ANSI_NULLS ON;SET QUOTED_IDENTIFIER ON;SET ARITHABORT ON;SET ANSI_WARNINGS ON;SET ANSI_PADDING ON;SET CONCAT_NULL_YIELDS_NULL ON;SET NUMERIC_ROUNDABORT OFF;'
 $before=Invoke-Query $state
 foreach($g in $groups){
   if($before.Name -contains $g.Name){throw 'Index thử tồn tại trước khi đo.'}
   $a=@{}
   foreach($c in $g.Cases){
     $r=Invoke-Query $c.Query
     if($c.ContainsKey('Allow')){
       if($r.Count -ne 1 -or $r[0].DuDieuKienThamChieu -ne $c.Allow){throw "Sai AUTH: $($c.Id)"}
     } elseif(($c.Empty -and $r.Count -ne 0) -or @($r|Where-Object MaHV -ne $c.Member).Count -ne 0){throw "Sai lịch sử: $($c.Id)"}
     $a[$c.Id]=$r
   }
   $null=Invoke-Query (Read-Repo $g.File)
   try {
     $mid=Invoke-Query $state
     if($mid.Name -notcontains $g.Name -or (Json @($mid|Where-Object Name -ne $g.Name)) -cne (Json $before)){throw 'B thay đổi index nghiệp vụ ngoài phạm vi.'}
     foreach($c in $g.Cases){
       $b=Invoke-Query $c.Query
       if((Json $a[$c.Id]) -cne (Json $b)){throw "A/B không khớp: $($c.Id)"}
       $proof.Add([pscustomobject]@{Case=$c.Id;Rows=$b.Count;A=$a[$c.Id];B=$b;Query=$c.Query})
       Write-Output "PASS $($c.Id), $($b.Count) dòng"
     }
   } finally { $null=Invoke-Query "DROP INDEX [$($g.Name)] ON $($g.Target);" }
   if((Json (Invoke-Query $state)) -cne (Json $before)){throw 'Chưa hoàn nguyên index.'}
 }
 if($proof.Count -ne 15){throw 'Không đủ 15 ca.'}
 @{Status='PASS';Database=$run.Database;Git='bf087a28d97ef3e5bab2b1eaf539b1b12b60645d';Passed=$proof.Count;IndexRestored=$true;Cases=$proof} |
   ConvertTo-Json -Depth 12 | Set-Content -LiteralPath (Join-Path $root '07-ab-seed-nho.json') -Encoding UTF8
}finally{$conn.Dispose()}
