#requires -Version 5.1
param([string]$ServerInstance='.\MSSQL2022',[Parameter(Mandatory=$true)][ValidatePattern('^FitLife_[A-Za-z0-9_]+$')][string]$TenCsdl)
$ErrorActionPreference='Stop'
$b=[System.Data.SqlClient.SqlConnectionStringBuilder]::new()
$b['Data Source']=$ServerInstance;$b['Initial Catalog']=$TenCsdl;$b['Integrated Security']=$true;$b['Encrypt']=$true;$b['TrustServerCertificate']=$true;$b['Pooling']=$false
$db=[System.Data.SqlClient.SqlConnection]::new($b.ConnectionString)
$workers=@();$results=@()
try{
 $db.Open();$cmd=$db.CreateCommand()
 $cmd.CommandText="IF NOT EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'FitLifeGoiBanGiao' AND value=N'20261208') THROW 61030,'Chi chay tren CSDL thu cua bo ban giao.',1; SELECT TOP(1) d.MaHV,d.MaDK,d.MaCN,h.MaHLV,(SELECT MIN(MaCa) FROM dbo.CA_DAY) MaCa,DATEADD(DAY,4,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))) NgayTap FROM dbo.DANG_KY_GOI d JOIN dbo.GOI_DICH_VU g ON g.MaGoi=d.MaGoi JOIN dbo.THE_HOI_VIEN t ON t.MaHV=d.MaHV JOIN dbo.NHAN_SU n ON n.MaCN_HienTai=d.MaCN JOIN dbo.HUAN_LUYEN_VIEN h ON h.MaHLV=n.MaNV WHERE t.MaQR='T5-HUY-PT_A' AND g.LoaiGoi=N'GoiPT' AND d.TrangThai=N'DangHoatDong' AND d.SoBuoiConLai>0 AND (d.NgayHetHan IS NULL OR d.NgayHetHan>=DATEADD(DAY,4,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())))) ORDER BY d.MaDK DESC,h.MaHLV;"
 $a=[System.Data.SqlClient.SqlDataAdapter]::new($cmd);$t=[System.Data.DataTable]::new();$null=$a.Fill($t);$a.Dispose();$cmd.Dispose()
 if($t.Rows.Count -ne 1){throw 'Can cai file 01-06 va chay file 07 tren CSDL thu moi truoc.'}
 $r=$t.Rows[0];$p=@{};foreach($k in @('MaHV','MaDK','MaCN','MaHLV','MaCa','NgayTap')){$p[$k]=$r[$k]}
 $cmd=$db.CreateCommand();$cmd.CommandText='SELECT COUNT(*) FROM dbo.LICH_HEN_PT WHERE MaHLV=@pt AND NgayTap=@ngay AND MaCa=@ca AND TrangThai<>N''DaHuy'';'
 $null=$cmd.Parameters.AddWithValue('@pt',$p.MaHLV);$null=$cmd.Parameters.AddWithValue('@ngay',$p.NgayTap);$null=$cmd.Parameters.AddWithValue('@ca',$p.MaCa)
 if([int]$cmd.ExecuteScalar() -ne 0){throw 'Ca thu da co lich; chon CSDL thu moi.'};$cmd.Dispose()
 $code={param($connectionString,$inputs)
  $ErrorActionPreference='Stop';$c=[System.Data.SqlClient.SqlConnection]::new($connectionString)
  try{$c.Open();$q=$c.CreateCommand();$q.CommandTimeout=30;$q.CommandText="WAITFOR DELAY '00:00:02'; DECLARE @id INT; EXEC dbo.sp_DatLichHenPT @MaHV=@hv,@MaDK=@dk,@MaHLV=@pt,@MaCN=@cn,@NgayTap=@ngay,@MaCa=@ca,@MaLichHen=@id OUTPUT; SELECT @id;"
   foreach($pair in @(@('hv','MaHV'),@('dk','MaDK'),@('pt','MaHLV'),@('cn','MaCN'),@('ngay','NgayTap'),@('ca','MaCa'))){$null=$q.Parameters.AddWithValue('@'+$pair[0],$inputs[$pair[1]])}
   [pscustomobject]@{Succeeded=$true;Id=[int]$q.ExecuteScalar();Number=0}
  }catch{$e=$_.Exception;while($e.InnerException){$e=$e.InnerException};[pscustomobject]@{Succeeded=$false;Id=0;Number=$e.Number}}
  finally{$c.Dispose()}
 }
 1..2 | ForEach-Object {$ps=[powershell]::Create();$null=$ps.AddScript($code).AddArgument($b.ConnectionString).AddArgument($p);$workers+=@{PS=$ps;Async=$ps.BeginInvoke()}}
 foreach($w in $workers){$results+=@($w.PS.EndInvoke($w.Async))}
 $ok=@($results | Where-Object {$_.Succeeded});$bad=@($results | Where-Object {-not $_.Succeeded})
 if($ok.Count -ne 1 -or $bad.Count -ne 1 -or [int]$bad[0].Number -lt 50000){throw 'Can dung mot luot dat thanh cong va mot luot bi rang buoc nghiep vu tu choi.'}
 [pscustomobject]@{Status='PASS';Sessions=2;SuccessfulBookings=$ok.Count;RejectedBookings=$bad.Count;RejectedError=[int]$bad[0].Number;Scope='Hai yeu cau dat cung mot ca PT; khong phai benchmark tai cao.'}
}finally{
 foreach($w in $workers){$w.PS.Dispose()}
 foreach($item in @($results | Where-Object {$_.Succeeded -and $_.Id -gt 0})){
  $cmd=$db.CreateCommand();$cmd.CommandText='EXEC dbo.sp_HuyLichHenPT @MaHV=@hv,@MaLichHen=@id;';$null=$cmd.Parameters.AddWithValue('@hv',$p.MaHV);$null=$cmd.Parameters.AddWithValue('@id',[int]$item.Id)
  try{$null=$cmd.ExecuteNonQuery()}finally{$cmd.Dispose()}
 }
 $db.Dispose()
}
