<# Được dot-source bởi runner; dùng Query/Check/Expect/As-User và seed của runner. #>
if($db.Database -notmatch '^FitLife_Task7_Huy_[0-9a-f]{32}$'){throw 'Review tests require isolated runner DB.'}
Write-Host 'REVIEW Task 7: CN07, CN05 PT, lifecycle and exact Spa cancellation boundary'
$look=As-User 't7_le_tan' "EXEC hv_api.sp_TraCuuTinhTrangGoi @MaThe=$($m.THE_B);"
Check ($look.Tables[0].Rows[0].MaHV -eq $m.HV_B) 'CN07 accepts numeric MaThe'
Expect "EXECUTE AS USER='t7_le_tan'; EXEC hv_api.sp_TraCuuTinhTrangGoi @MaThe=$($m.THE_A),@MaHV=$($m.HV_A);" 59320 'MaThe also participates in exactly-one-identifier guard'
$look=As-User 't7_le_tan' 'EXEC hv_api.sp_TraCuuTinhTrangGoi @MaThe=-1;'
Check ($look.Tables[0].Rows.Count -eq 0 -and $look.Tables[1].Rows.Count -eq 0) 'Unknown card returns empty results'
$names=As-User 't7_le_tan' "EXEC hv_api.sp_TimHoiVienTheoTen N'T7 Huy';"
Check ($names.Tables[0].Rows.Count -ge 2) 'Receptionist can use authorized preliminary name search'
Expect "EXECUTE AS USER='t7_a'; EXEC hv_api.sp_TimHoiVienTheoTen N'T7 Huy';" 229 'Member cannot search names'
Expect "EXECUTE AS USER='t7_le_tan'; EXEC dbo.sp_TimHoiVienBanGoi N'T7 Huy';" 229 'Name search cannot bypass wrapper'
# Thực sự có hồ sơ khác chi nhánh, không chỉ nhãn ca thử.
$foreign=$cases.CS_KHAC_CHI_NHANH
$look=As-User 't7_le_tan' "EXEC hv_api.sp_TraCuuTinhTrangGoi @MaHV=$foreign;"
Check ($look.Tables[0].Rows.Count -gt 0 -and $look.Tables[0].Rows[0].MaCN -eq 2) 'Receptionist at branch 1 looks up actual branch-2 member'
$names=As-User 't7_le_tan' "EXEC hv_api.sp_TimHoiVienTheoTen N'CS_KHAC_CHI_NHANH';"
Check (@($names.Tables[0].Rows|Where-Object {$_.MaHV -eq $foreign}).Count -eq 1) 'Preliminary name search works across branches'
# Chỉ đổi bộ đếm trong fixture rollback để thử truy vấn, không bàn giao gói sai lịch sử hoàn thành.
foreach($balance in @(1,3,4)){
 try{
  $null=Query "BEGIN TRANSACTION; UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=$balance WHERE MaDK=$($m.DK_B);"
  $carePT=As-User 't7_quan_ly' 'EXEC hv_api.sp_HoiVienCanChamSoc;'
  Check (@($carePT.Tables[0].Rows|Where-Object {$_.MaDK -eq $m.DK_B -and $_.SapHet}).Count -eq [int]($balance -le 3)) "CN05 PT remaining $balance sessions"
 }finally{$null=Query 'IF @@TRANCOUNT>0 ROLLBACK;'}
}
# Thời gian đúng 2 giờ cần đồng hồ cố định, không chờ canh giờ thực.
# Clone thủ tục trong CSDL test, chỉ thay tên và SYSUTCDATETIME(); SP thật không có tham số giả giờ.
$sources=@{
 Cancel='sql/04-procedure-function/sp-huy-lich-hen-spa.sql'
 Move='sql/04-procedure-function/sp-dat-lich-hen-spa.sql'
}
$boundaryDay=[datetime]::ParseExact($day,'yyyyMMdd',$null).AddDays(4).ToString('yyyyMMdd')
$boundarySpa=$spa.Replace("'$day'","'$boundaryDay'")
$clockBase=(Query "SELECT DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),GioBatDau),CONVERT(DATETIME2(7),'$boundaryDay')) N FROM dbo.CA_DAY WHERE MaCa=$($m.CA);").Tables[0].Rows[0].N.AddHours(-9)
$boundaryRows=@()
foreach($operation in @('Cancel','Move')){
 foreach($ticks in @(-1,0,1)){
  $text=Get-Content (Join-Path $repo $sources[$operation]) -Raw -Encoding UTF8
  $original=if($operation -eq 'Cancel'){'dbo.sp_HuyLichHenSpa'}else{'dbo.sp_DatLichHenSpa'}
  $clone=if($operation -eq 'Cancel'){'dbo.sp_T7_TestHuySpa'}else{'dbo.sp_T7_TestDoiSpa'}
  $fixed=$clockBase.AddTicks($ticks).ToString('yyyy-MM-ddTHH:mm:ss.fffffff',[Globalization.CultureInfo]::InvariantCulture)
  if([regex]::Matches($text,'SYSUTCDATETIME\(\)').Count -ne 1){throw 'Unexpected clock expression in source.'}
  $text=$text.Replace($original,$clone).Replace('SYSUTCDATETIME()',"CONVERT(DATETIME2(7),'$fixed')")
  foreach($batch in [regex]::Split($text,'(?im)^[ \t]*GO[ \t]*\r?$')){if($batch.Trim()){$null=Query $batch}}
  try{
   $null=As-User 't7_a' $boundarySpa
   $idBoundary=(Query "SELECT MaLichSpa FROM dbo.LICH_HEN_SPA WHERE MaHD=$($m.VE_1) AND TrangThai=N'DaDat';").Tables[0].Rows[0].MaLichSpa
   $snapshot=(Query "SELECT (SELECT * FROM dbo.LICH_HEN_SPA WHERE MaLichSpa=$idBoundary FOR JSON PATH) J;").Tables[0].Rows[0].J
   if($operation -eq 'Cancel'){$call="EXEC $clone $($m.HV_A),$idBoundary;";$code=56212}
   else{
    $next=[datetime]::ParseExact($boundaryDay,'yyyyMMdd',$null).AddDays(1).ToString('yyyyMMdd')
    $call="DECLARE @Id INT=$idBoundary; EXEC $clone $($m.HV_A),$($m.VE_1),$($m.KTV),$($m.CM),'$next',$($m.CA),@Id OUTPUT;";$code=56208
   }
   if($ticks -gt 0){
    Expect $call $code "$operation rejected 100ns after 2h limit"
    $after=(Query "SELECT (SELECT * FROM dbo.LICH_HEN_SPA WHERE MaLichSpa=$idBoundary FOR JSON PATH) J;").Tables[0].Rows[0].J
    Check ($after -ceq $snapshot) "$operation late refusal leaves appointment unchanged"
   }else{
    $null=Query $call
    $changed=(Query "SELECT TrangThai,NgayHen FROM dbo.LICH_HEN_SPA WHERE MaLichSpa=$idBoundary;").Tables[0].Rows[0]
    Check (($operation -eq 'Cancel' -and $changed.TrangThai -eq 'DaHuy') -or ($operation -eq 'Move' -and $changed.NgayHen.ToString('yyyyMMdd') -eq $next)) "$operation accepted at 2h boundary ticks=$ticks"
   }
   $boundaryRows+=@{Operation=$operation;FixedUTC=$fixed;OffsetTicks=$ticks;Accepted=($ticks -le 0);Appointment=$idBoundary;Source=$sources[$operation]}
  }finally{
   $remaining=(Query "SELECT MaLichSpa FROM dbo.LICH_HEN_SPA WHERE MaHD=$($m.VE_1) AND TrangThai=N'DaDat';").Tables[0]
   foreach($row in $remaining.Rows){$null=Query "EXEC dbo.sp_HuyLichHenSpa $($m.HV_A),$($row.MaLichSpa);"}
   $null=Query "DROP PROCEDURE IF EXISTS $clone;"
  }
 }
}
$boundaryRows|ConvertTo-Json -Depth 4|Set-Content (Join-Path $OutputDirectory 'bien-spa-2-gio.json') -Encoding UTF8
# Trigger Mỹ từ main đã chọn; thủ tục điều chuyển lấy file sửa được chỉ định và lưu hash.
$nhanSuCommit=$sourceCommit
$nhanSuSources=@()
foreach($rel in @('sql/05-trigger/trg-lich-su-dieu-chuyen-check-overlap.sql','sql/04-procedure-function/sp-dieu-chuyen-nhan-su.sql')){
 if($rel -like '*sp-dieu-chuyen-nhan-su.sql'){
  $raw=Get-Content -Raw -Encoding UTF8 -LiteralPath $TransferSourceFile
  $source=$TransferSourceFile
 }else{
  $source=Join-Path $repo $rel
  if(Test-Path -LiteralPath $source){
   $raw=Get-Content -Raw -Encoding UTF8 -LiteralPath $source
  }else{
   # Nhánh Huy cũ chưa chứa trigger Mỹ: giữ khả năng chạy như runner trước.
   $triggerCommit=(& git -C $repo rev-parse origin/main).Trim()
   if($LASTEXITCODE -ne 0){throw 'Need origin/main for personnel trigger.'}
   $raw=(& git -C $repo show ("{0}:{1}" -f $triggerCommit,$rel)) -join [Environment]::NewLine
   if($LASTEXITCODE -ne 0){throw "Cannot read personnel trigger $rel"}
   $source="{0}:{1}" -f $triggerCommit,$rel
  }
 }
 $filename=Split-Path $rel -Leaf
 $savedSource=Join-Path $OutputDirectory "my-$filename"
 $raw | Set-Content -LiteralPath $savedSource -Encoding UTF8
 $sourceHash=if(Test-Path -LiteralPath $source){(Get-FileHash -LiteralPath $source).Hash}else{(Get-FileHash -LiteralPath $savedSource).Hash}
 $nhanSuSources+=@{Path=$rel;Source=$source;SHA256=$sourceHash;SavedSHA256=(Get-FileHash -LiteralPath $savedSource).Hash}
 $text=$raw -replace '(?im)^\s*USE\s+FitLifeHubDB\s*;\s*$',''
 foreach($batch in [regex]::Split($text,'(?im)^[ \t]*GO[ \t]*\r?$')){if($batch.Trim()){$null=Query $batch}}
}
@{Commit=$nhanSuCommit;Sources=$nhanSuSources;Change='Strip USE only, install official candidate in isolated database'}|ConvertTo-Json|Set-Content (Join-Path $OutputDirectory 'nguon-cong-tac-my.json') -Encoding UTF8
$lifeDay=[datetime]::ParseExact($day,'yyyyMMdd',$null).AddDays(6).ToString('yyyyMMdd')
$lifeSpa=$spa.Replace("'$day'","'$lifeDay'")
$null=As-User 't7_a' $lifeSpa
$lifecycle=(Query "SELECT MaLichSpa FROM dbo.LICH_HEN_SPA WHERE MaHD=$($m.VE_1) AND TrangThai=N'DaDat';").Tables[0].Rows[0].MaLichSpa
Expect "UPDATE dbo.KY_THUAT_VIEN SET TrangThai=N'DaNghiViec' WHERE MaKTV=$($m.KTV);" 56214 'Cannot retire KTV with future DaDat'
Check ((Query "SELECT TrangThai FROM dbo.KY_THUAT_VIEN WHERE MaKTV=$($m.KTV);").Tables[0].Rows[0].TrangThai -eq 'DangLamViec') 'Retirement refusal rolls back technician state'
$workSnapshot=(Query "SELECT (SELECT * FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=$($m.KTV) ORDER BY MaDieuChuyen FOR JSON PATH) J;").Tables[0].Rows[0].J
Expect "UPDATE dbo.LICH_SU_DIEU_CHUYEN SET NgayKetThuc=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())) WHERE MaNV=$($m.KTV) AND NgayKetThuc IS NULL;" 56215 'Cannot shorten work period before booked Spa'
Expect "DELETE dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=$($m.KTV);" 56215 'Cannot delete work coverage for booked Spa'
Expect "EXEC dbo.sp_DieuChuyenNhanSu $($m.KTV),2,'$lifeDay',1;" 56215 'Actual My transfer procedure rejects conflicting future Spa'
$workAfter=(Query "SELECT (SELECT * FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=$($m.KTV) ORDER BY MaDieuChuyen FOR JSON PATH) J;").Tables[0].Rows[0].J
Check ($workAfter -ceq $workSnapshot -and (Query "SELECT MaCN_HienTai FROM dbo.NHAN_SU WHERE MaNV=$($m.KTV);").Tables[0].Rows[0].MaCN_HienTai -eq 1) 'Rejected transfer preserves work history and branch'
# Đổi hàng loạt cũng phải rollback đầy đủ, không chỉ kiểm dòng đầu.
Expect "UPDATE dbo.KY_THUAT_VIEN SET TrangThai=N'DaNghiViec';" 56214 'Multi-row retirement also protected'
$later=[datetime]::ParseExact($lifeDay,'yyyyMMdd',$null).AddDays(10).ToString('yyyyMMdd')
$null=Query "EXEC dbo.sp_DieuChuyenNhanSu $($m.KTV),2,'$later',1;"
Check ((Query "SELECT COUNT(*) N FROM dbo.LICH_HEN_SPA WHERE MaLichSpa=$lifecycle AND TrangThai=N'DaDat';").Tables[0].Rows[0].N -eq 1) 'Transfer after booked appointments keeps valid future Spa'
# Sau hủy/giải quyết lịch, cho nghỉ; không tự hủy lịch thay người dùng.
$future=(Query "SELECT MaLichSpa,MaHV FROM dbo.LICH_HEN_SPA WHERE MaKTV=$($m.KTV) AND TrangThai=N'DaDat';").Tables[0]
foreach($row in $future.Rows){$null=Query "EXEC dbo.sp_HuyLichHenSpa $($row.MaHV),$($row.MaLichSpa);"}
$null=Query "UPDATE dbo.KY_THUAT_VIEN SET TrangThai=N'DaNghiViec' WHERE MaKTV=$($m.KTV);"
Check ((Query "SELECT TrangThai FROM dbo.KY_THUAT_VIEN WHERE MaKTV=$($m.KTV);").Tables[0].Rows[0].TrangThai -eq 'DaNghiViec') 'Retirement allowed after all future appointments handled'
Expect "EXECUTE AS USER='t7_a'; $spa" 56202 'Retired technician cannot receive new appointment'
. (Join-Path $PSScriptRoot 'test-task7-spa-lich-su-cong-tac.ps1')
. (Join-Path $PSScriptRoot 'test-task7-seed-tich-hop.ps1')
