<# Dựng bản ghép thử tên khác tiền tố runner. KHÔNG ghi CSDL nhóm đang dùng. #>
$script:commonName='FitLife_Ghep_Huy_'+[guid]::NewGuid().ToString('N')
$originalDb=$db.Database
try{
 & (Join-Path $repo 'scripts/nap-task5-chung.ps1') -ServerInstance $ServerInstance -TenCsdl $commonName *> (Join-Path $OutputDirectory 'nap-ban-ghep-thu.txt')
 if(!$?){throw 'Cannot prepare integration clone.'}
 $db.ChangeDatabase($commonName)
 foreach($file in @('sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql','sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql','sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql','sql/04-procedure-function/sp-thanh-toan-chung-hoa-don.sql','sql/04-procedure-function/sp-thanh-toan-goi-hoa-don.sql','sql/04-procedure-function/task7-tra-cuu-ban-goi.sql','sql/04-procedure-function/sp-dat-lich-hen-spa.sql','sql/04-procedure-function/sp-huy-lich-hen-spa.sql','sql/05-trigger/trg-giu-phan-cong-lich-spa.sql','sql/04-procedure-function/task7-hoi-vien-the.sql','sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql','sql/04-procedure-function/task7-quyen-hoi-vien.sql')){$null=Run-File $file}
 # Nền của Mỹ/Quyên cho bản ghép thử: dùng chi nhánh 2/3, không dùng mặc định 1/49.
 $config=(Query @'
SELECT 2 CN,3 CNKhac,
 (SELECT TOP(1) n.MaNV FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU cv ON cv.MaChucVu=n.MaChucVu WHERE cv.TenCV=N'LeTan' AND n.MaCN_HienTai=2 ORDER BY n.MaNV) LeTan,
 (SELECT TOP(1) n.MaNV FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU cv ON cv.MaChucVu=n.MaChucVu WHERE cv.TenCV=N'LeTan' AND n.MaCN_HienTai=3 ORDER BY n.MaNV) LeTanKhac,
 (SELECT TOP(1) n.MaNV FROM dbo.NHAN_SU n JOIN dbo.CHUC_VU cv ON cv.MaChucVu=n.MaChucVu WHERE cv.TenCV=N'KTV_Spa' AND n.MaCN_HienTai=2 ORDER BY n.MaNV) KTV,
 (SELECT MIN(MaChuyenMon) FROM dbo.CHUYEN_MON) CM,(SELECT MIN(MaCa) FROM dbo.CA_DAY) Ca,
 (SELECT MIN(MaGoi) FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'TronGoi') GoiTron,
 (SELECT MIN(MaGoi) FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'GoiPT') GoiPT;
'@).Tables[0].Rows[0]
 $null=Query "INSERT dbo.KY_THUAT_VIEN(MaKTV) VALUES($($config.KTV)); INSERT dbo.KTV_CHUYEN_MON VALUES($($config.KTV),$($config.CM)); INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,GiaTien) VALUES(N'T7 seed ghép thử Spa',N'VeSpaLe',200000);"
 $goiSpa=(Query "SELECT MaGoi FROM dbo.GOI_DICH_VU WHERE TenGoi=N'T7 seed ghép thử Spa';").Tables[0].Rows[0].MaGoi
 $inputs=@{CsdlThu="N'$commonName'";MaCN=$config.CN;MaLeTan=$config.LeTan;MaCNKhac=$config.CNKhac;MaLeTanKhac=$config.LeTanKhac;MaKTV=$config.KTV;MaChuyenMon=$config.CM;MaCa=$config.Ca;MaGoiTron=$config.GoiTron;MaGoiPT=$config.GoiPT;MaGoiSpa=$goiSpa}
 $rel='data-gen/task7-hoi-vien-tich-hop.sql';$path=Join-Path $repo $rel
 $script:hashes+=@{Path=$rel;SHA256=(Get-FileHash $path -Algorithm SHA256).Hash}
 $sql=Get-Content $path -Raw -Encoding UTF8
 foreach($key in $inputs.Keys){
  $pattern='(?im)(DECLARE\s+@'+[regex]::Escape($key)+'\s+(?:INT|SYSNAME)\s*=\s*)NULL(\s*;)'
  if([regex]::Matches($sql,$pattern).Count -ne 1){throw "Missing seed parameter $key"}
  $value=[string]$inputs[$key]
  $sql=[regex]::Replace($sql,$pattern,[Text.RegularExpressions.MatchEvaluator]{param($m) $m.Groups[1].Value+$value+$m.Groups[2].Value})
 }
 $snapshotSql="SELECT (SELECT (SELECT COUNT(*) FROM dbo.HOI_VIEN) HoSo,(SELECT COUNT(*) FROM dbo.HOA_DON) HoaDon,(SELECT COUNT(*) FROM dbo.DANG_KY_GOI) DangKy,(SELECT COUNT(*) FROM dbo.THE_HOI_VIEN) The,(SELECT SUM(ThanhTien) FROM dbo.HOA_DON) Tien FOR JSON PATH) J;"
 $before=(Query $snapshotSql).Tables[0].Rows[0].J
 $bad=[regex]::Replace($sql,'(?im)(DECLARE @MaKTV INT=)\d+;','${1}-1;')
 Expect $bad 59515 'Integration seed rejects invalid KTV before writing profiles'
 Check ((Query $snapshotSql).Tables[0].Rows[0].J -ceq $before) 'Failed integration seed leaves business data unchanged'
 $seed=Query $sql
 $manifest=@{};foreach($r in $seed.Tables[0].Rows){$manifest[$r.Khoa]=[int]$r.Ma}
 $manifest|ConvertTo-Json|Set-Content (Join-Path $OutputDirectory 'seed-ban-giao-ma-mau.json') -Encoding UTF8
 $after=(Query $snapshotSql).Tables[0].Rows[0].J
 $repeat=Query $sql
 Check ($seed.Tables[0].Rows.Count -eq 20 -and $repeat.Tables[1].Rows[0].TrangThai -eq 'DA_CO_KHONG_NAP_LAI' -and (Query $snapshotSql).Tables[0].Rows[0].J -ceq $after) 'Integration seed loads on arbitrary test DB and is idempotent'
 Check ((Query "SELECT MaCN FROM dbo.HOI_VIEN WHERE MaHV=$($manifest.HV_A);").Tables[0].Rows[0].MaCN -eq 2 -and (Query "SELECT MaCN FROM dbo.HOI_VIEN WHERE MaHV=$($manifest.HV_B);").Tables[0].Rows[0].MaCN -eq 3) 'Integration seed respects supplied branches and real generated IDs'
 Check ((Query "SELECT COUNT(*) N FROM dbo.HOA_DON h JOIN dbo.T7_HUY_BAN_GIAO m ON m.Ma=h.MaHD AND m.Khoa LIKE 'VE[_]%' JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD=h.MaHD WHERE h.MaHV=$($manifest.HV_A) AND ct.MaGoi=$goiSpa AND ct.SoLuong=1;").Tables[0].Rows[0].N -eq 4) 'All four integration tickets come from actual Quyen payment procedure'
 $null=Query "CREATE USER t7_ghep_letan WITHOUT LOGIN; ALTER ROLE flh_task7_le_tan ADD MEMBER t7_ghep_letan; INSERT dbo.HV_DANH_TINH_SQL(PrincipalSid,Loai,MaNV) SELECT sid,'NhanVien',$($config.LeTan) FROM sys.database_principals WHERE name='t7_ghep_letan';"
 $lookup=As-User 't7_ghep_letan' "EXEC hv_api.sp_TraCuuTinhTrangGoi @MaThe=$($manifest.THE_B);"
 Check ($lookup.Tables[0].Rows[0].MaHV -eq $manifest.HV_B -and $lookup.Tables[0].Rows[0].MaCN -eq 3) 'Shared-seed numeric-card lookup works across supplied branches'
 $check=Query 'DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;'
 Check (@($check.Tables|Where-Object {$_.Rows.Count -gt 0}).Count -eq 0) 'Integration clone passes FK and CHECK constraints'
 @{Database=$commonName;Scope='NEW integration clone, not shared team database';Status='PASS';Inputs=$inputs;Manifest=$manifest;Source= $rel;Readback=$after}|ConvertTo-Json -Depth 5|Set-Content (Join-Path $OutputDirectory 'ban-ghep-thu.json') -Encoding UTF8
}finally{$db.ChangeDatabase($originalDb)}
