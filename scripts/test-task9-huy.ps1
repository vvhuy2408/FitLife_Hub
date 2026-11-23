<# Kiểm tra lỗi/biên trên CSDL GUID do runner tạo. Thay đổi thử luôn ROLLBACK.
Đối soát trong transaction dùng bản SQL trong bộ nhớ chỉ bỏ guard transaction;
giữ nguyên toàn bộ phép kiểm dữ liệu. Không sửa script hoặc dữ liệu lưu bền.
#>
param([string]$ServerInstance='localhost',
 [Parameter(Mandatory)][ValidatePattern('^FitLife_Task9_Huy_[0-9a-f]{32}$')][string]$Database,
 [Parameter(Mandatory)][string]$OutputDirectory)
$ErrorActionPreference='Stop'
$repo=Split-Path -Parent $PSScriptRoot
$cn=[Data.SqlClient.SqlConnection]::new("Server=$ServerInstance;Database=$Database;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5;Pooling=False")
$passed=0
function Query([string]$Text) {
 $cmd=$cn.CreateCommand();$cmd.CommandText=$Text;$cmd.CommandTimeout=120
 $ad=[Data.SqlClient.SqlDataAdapter]::new($cmd)
 try {$ds=[Data.DataSet]::new();$null=$ad.Fill($ds);return ,$ds}finally{$ad.Dispose();$cmd.Dispose()}
}
function Check([bool]$OK,[string]$Text) {if(!$OK){throw "FAIL $Text"};$script:passed++;Write-Host "PASS $script:passed $Text"}
function Expect-Error([string]$Text,[int]$Code) {
 $matched=$false
 try {$null=Query $Text} catch {
  $e=$_.Exception
  while($e){if($e -is [Data.SqlClient.SqlException] -and @($e.Errors | Where-Object Number -eq $Code).Count){$matched=$true;break};$e=$e.InnerException}
  if(!$matched){throw}
 }
 Check $matched "Expected SQL error $Code"
}
function Read-Sql([string]$Path) {
 (Get-Content -LiteralPath (Join-Path $repo $Path) -Raw -Encoding UTF8) -replace 'DECLARE @CsdlThu SYSNAME\s*=\s*NULL;',"DECLARE @CsdlThu SYSNAME=N'$Database';"
}
try {
 $cn.Open()
 $audit=Read-Sql 'data-gen/task9-doi-soat.sql'
 $within=$audit.Replace(' OR @@TRANCOUNT<>0','')
 Expect-Error ($audit.Replace("N'$Database'","N'wrong_database'")) 59040
 Expect-Error (Read-Sql 'data-gen/task9-checkin.sql') 59031
 Expect-Error (Read-Sql 'data-gen/task9-dang-ky-the.sql') 59021
 foreach($change in @(
  'UPDATE dbo.LICH_SU_CHECKIN SET MaCN=CASE WHEN MaCN=1 THEN 2 ELSE 1 END WHERE MaCheckIn=(SELECT MIN(MaCheckIn) FROM task9_huy.Log);',
  "UPDATE dbo.DANG_KY_GOI SET TrangThai=N'DaHuy' WHERE MaDK IN(SELECT m.MaDK FROM task9_huy.DangKy m JOIN task9_huy.YeuCauHoaDon y ON y.STT=m.STT JOIN dbo.GOI_DICH_VU g ON g.MaGoi=y.MaGoi WHERE g.ThoiHanThang=6);",
  'UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=SoBuoiTong-1 WHERE MaDK=(SELECT MIN(dk.MaDK) FROM task9_huy.DangKy m JOIN dbo.DANG_KY_GOI dk ON dk.MaDK=m.MaDK WHERE dk.SoBuoiTong IS NOT NULL);'
 )) {
  try {$null=Query "SET XACT_ABORT OFF; BEGIN TRANSACTION; $change";Expect-Error $within 59041}
  finally {$null=Query 'IF @@TRANCOUNT>0 ROLLBACK;'}
 }
 # Trạng thái hết hạn hiện tại không làm mất quyền vào tại ngày lịch sử.
 try {
  $null=Query "BEGIN TRANSACTION; UPDATE dbo.DANG_KY_GOI SET TrangThai=N'HetHan' WHERE MaDK IN(SELECT MaDK FROM task9_huy.DangKy) AND NgayHetHan IS NOT NULL;"
  $null=Query $within;Check $true 'Historical rights remain valid when current state is HetHan'
 } finally {$null=Query 'IF @@TRANCOUNT>0 ROLLBACK;'}
 # Ba bản ghi độc lập ở cận dưới -1s, đúng cận dưới, đúng cận trên.
 # Midnight chỉ là fixture biên SELECT, không bàn giao làm log nghiệp vụ.
 try {
  $null=Query @'
BEGIN TRANSACTION;
DECLARE @HV INT=(SELECT MIN(MaHV) FROM task9_huy.HoiVien),@Tu DATETIME2(0),@Den DATETIME2(0);
SELECT @Tu=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),TuNgay)),@Den=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),DenNgay)) FROM task9_huy.CauHinh;
INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi,GioVao)
SELECT @HV,c.MaCN,c.MaThietBi,x.T FROM task9_huy.Cong c CROSS JOIN
(SELECT DATEADD(SECOND,-1,@Tu) T UNION ALL SELECT @Tu UNION ALL SELECT @Den) x WHERE c.STT=1;
'@
  $meta=(Query 'SELECT MIN(MaHV) MaHV FROM task9_huy.HoiVien; SELECT TuNgay,DenNgay FROM task9_huy.CauHinh;').Tables
  $q=Get-Content (Join-Path $repo 'sql/06-benchmark/kb7-checkin.sql') -Raw -Encoding UTF8
  $q=$q.Replace('DECLARE @MaHV INT = NULL;',"DECLARE @MaHV INT = $($meta[0].Rows[0].MaHV);").Replace("'20261025'","'$($meta[1].Rows[0].TuNgay.ToString('yyyyMMdd'))'").Replace("'20261101'","'$($meta[1].Rows[0].DenNgay.ToString('yyyyMMdd'))'")
  $data=Query $q
  $lower=$meta[1].Rows[0].TuNgay.AddHours(-7);$upper=$meta[1].Rows[0].DenNgay.AddHours(-7)
  Check (@($data.Tables[0].Rows | Where-Object {$_.GioVao -eq $lower}).Count -eq 1) 'KB7 includes exact UTC lower bound'
  Check (@($data.Tables[0].Rows | Where-Object {$_.GioVao -lt $lower -or $_.GioVao -ge $upper}).Count -eq 0) 'KB7 excludes lower-1s and exact upper bound'
 } finally {$null=Query 'IF @@TRANCOUNT>0 ROLLBACK;'}
 $finalAudit=Query $audit;Check $true 'Full audit passes after all rollback tests'
 $beforeSessions=(Query 'SELECT COUNT(*) N FROM dbo.CHI_TIET_BUOI_TAP;').Tables[0].Rows[0].N
 . (Join-Path $PSScriptRoot 'task9-thu-khoang-kb7.ps1')
 # KB1 dùng file tham chiếu chỉ đọc, ở mốc T cố định; không đo toàn giao dịch.
 foreach($member in $finalAudit.Tables[4].Rows) {
  $q=Get-Content (Join-Path $repo 'sql/06-benchmark/kb1-xac-thuc.sql') -Raw -Encoding UTF8
  $t=$member.MocTVN.ToString('yyyy-MM-dd')
  $q=$q.Replace('DECLARE @MaQR VARCHAR(255) = NULL;',"DECLARE @MaQR VARCHAR(255) = '$($member.MaQR)';").Replace('DECLARE @MaThietBi INT = NULL;',"DECLARE @MaThietBi INT = $($member.MaThietBi);").Replace('DECLARE @ThoiDiemUTC DATETIME2(0) = NULL;',"DECLARE @ThoiDiemUTC DATETIME2(0) = '${t}T03:00:00';")
  $allowed=(Query $q).Tables[0].Rows[0].DuDieuKienThamChieu
  Check ($allowed -eq ($member.VaiTro -ne 'RONG')) "KB1 reference $($member.VaiTro) at fixed T"
 }
 Check ((Query 'SELECT @@TRANCOUNT N;').Tables[0].Rows[0].N -eq 0) 'No transaction remains open'
 @{Status='PASS';Database=$Database;Passed=$passed;Scope='Input guards, negative reconciliation and UTC query boundaries; rolled back fixtures'} |
 ConvertTo-Json | Set-Content -LiteralPath (Join-Path $OutputDirectory 'kiem-tra-loi-bien.json') -Encoding UTF8
}finally{$cn.Dispose()}
