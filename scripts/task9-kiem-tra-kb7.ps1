# Shared by runner and rollback fixtures; Query/Check are defined by caller.
function Test-Kb7Windows([System.Data.DataTable]$Samples,[switch]$SaveResults) {
 $counts=[System.Data.DataTable]::new('KB7')
 foreach($col in @('VaiTro','MaHV','Khoang','Nhanh','TuNgayVN','DenNgayLoaiTru','SoDongManifest','SoDongThucTe')){
  $null=$counts.Columns.Add($col)
 }
 foreach($sample in $Samples.Rows) {
  foreach($window in @('Ngan','Dai')) {
   $from=$sample["TuNgay$window"].ToString('yyyyMMdd')
   $until=$sample.DenNgayLoaiTru.ToString('yyyyMMdd')
   foreach($branch in @('checkin','goi','pt-danh-gia','inbody')) {
    $relative="sql/06-benchmark/kb7-$branch.sql";$path=Join-Path $repo $relative
    $sql=Get-Content -LiteralPath $path -Raw -Encoding UTF8
    if([regex]::Matches($sql,[regex]::Escape('DECLARE @MaHV INT = NULL;')).Count -ne 1){throw "Unexpected member input in $relative"}
    $sql=$sql.Replace('DECLARE @MaHV INT = NULL;',"DECLARE @MaHV INT = $($sample.MaHV);")
    if($branch -ne 'goi') {
     if(!$sql.Contains("'20261025'") -or !$sql.Contains("'20261101'")){throw "Unexpected date inputs in $relative"}
     # Replace literals simultaneously, avoiding chained replacement when a bound matches the old other bound.
     $sql=[regex]::Replace($sql,"'20261025'|'20261101'",[Text.RegularExpressions.MatchEvaluator]{param($m) if($m.Value -eq "'20261025'"){"'$from'"}else{"'$until'"}})
    }
    $data=Query $sql
    $expected=switch($branch){'checkin'{$sample["SoLuot$window"]};'goi'{$sample.SoGoi};'pt-danh-gia'{$sample["SoBuoiPT$window"]};'inbody'{$sample["SoInBody$window"]}}
    if($SaveResults){Save-Data $data "kb7-$($sample.VaiTro)-$window-$branch"}
    $actual=$data.Tables[0].Rows.Count
    Check ($actual -eq $expected) "KB7 $($sample.VaiTro) $window $branch = $actual / $expected rows"
    $null=$counts.Rows.Add([string]$sample.VaiTro,[string]$sample.MaHV,$window,$branch,$from,$until,[string]$expected,[string]$actual)
   }
  }
 }
 $ds=[System.Data.DataSet]::new();$ds.Tables.Add($counts)
 return ,$ds
}
