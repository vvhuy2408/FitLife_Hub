<#
Validate Task 3 tools, NOT project performance. Needs CREATE/DROP DATABASE.
Uses real Huy/PT table scripts with four small external test stubs.
Never changes an existing project DB. Drops only this invocation's GUID-named DB.
#>
param([string]$ServerInstance='localhost')
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$testDb='FitLife_Task3_Test_'+[guid]::NewGuid().ToString('N')
$work=Join-Path ([IO.Path]::GetTempPath()) $testDb
$null=New-Item -ItemType Directory -Path $work
$master=[System.Data.SqlClient.SqlConnection]::new("Server=$ServerInstance;Database=master;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5")
$db=$null
$created=$false
$script:passes=0
function Sql([string]$text,$connection=$db) {
    $cmd=$connection.CreateCommand()
    try { $cmd.CommandText=$text; $null=$cmd.ExecuteNonQuery() }
    finally { $cmd.Dispose() }
}
function Rows([string]$text) {
    $cmd=$db.CreateCommand()
    $cmd.CommandText=$text
    $table=[System.Data.DataTable]::new()
    $adapter=[System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    try { $null=$adapter.Fill($table); return ,$table }
    finally { $adapter.Dispose(); $cmd.Dispose() }
}
function FileSql([string]$path) { Get-Content -LiteralPath (Join-Path $root $path) -Raw -Encoding utf8 }
function Batches([string]$text) {
    foreach($batch in [regex]::Split($text,'(?im)^\s*GO\s*\r?$')) {
        if($batch.Trim()) { Sql $batch }
    }
}
function Check([bool]$ok,[string]$name) {
    if(-not $ok) { throw "FAIL $name" }
    $script:passes++
    Write-Output "PASS $name"
}
function MustFail([string]$text,[int]$number,[string]$name) {
    $actual=0
    try { Sql $text }
    catch [System.Data.SqlClient.SqlException] { $actual=$_.Exception.Number }
    Check ($actual -eq $number) $name
}
try {
    $master.Open()
    Sql "CREATE DATABASE [$testDb]" $master
    $created=$true
    Sql "ALTER DATABASE [$testDb] SET COMPATIBILITY_LEVEL=160" $master
    $db=[System.Data.SqlClient.SqlConnection]::new("Server=$ServerInstance;Database=$testDb;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5")
    $db.Open()
    Sql @'
CREATE TABLE dbo.CHI_NHANH(MaCN INT PRIMARY KEY);
CREATE TABLE dbo.NHAN_SU(MaNV INT PRIMARY KEY,HoTen NVARCHAR(100) NOT NULL);
CREATE TABLE dbo.THIET_BI(MaThietBi INT PRIMARY KEY,MaCN INT NOT NULL,Loai NVARCHAR(50),TrangThai NVARCHAR(20));
CREATE TABLE dbo.HOA_DON(MaHD INT PRIMARY KEY);
INSERT dbo.CHI_NHANH VALUES(1),(2);
INSERT dbo.NHAN_SU VALUES(1,N'Le tan thu'),(2,N'PT thu');
INSERT dbo.THIET_BI VALUES(1,1,N'ThietBiCong',N'DangHoatDong'),(2,2,N'ThietBiCong',N'DangHoatDong');
INSERT dbo.HOA_DON VALUES(1),(2);
'@
    foreach($file in @('tables-hoi-vien.sql','tables-pt.sql','foreign-keys-hoi-vien.sql','foreign-keys-pt.sql')) {
        Batches (FileSql "sql/01-schema/$file")
    }
    Sql @'
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'HV thu 1','0900000001','000000000001',N'Nam','20000101','20260101',1,1),
      (N'HV thu 2','0900000002','000000000002',N'Nu','20000101','20260101',2,1);
INSERT dbo.THE_HOI_VIEN(MaHV,MaQR) VALUES(1,'TASK3-QR-1'),(2,'TASK3-QR-2');
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,ThoiHanThang,SoBuoiPT,GiaTien)
VALUES(N'Tron goi thu',N'TronGoi',6,NULL,1000000),(N'PT thu',N'GoiPT',NULL,12,2400000);
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayBatDau,NgayHetHan,SoBuoiTong,SoBuoiConLai)
VALUES(1,1,1,NULL,'20260501','20261031',NULL,NULL),
      (1,2,1,1,'20260501',NULL,12,10),(2,2,2,2,'20260501',NULL,12,11);
INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi,GioVao)
VALUES(1,1,1,'2026-04-30T17:00:00'),(1,1,1,'2026-10-24T16:59:59'),
      (1,1,1,'2026-10-24T17:00:00'),(1,1,1,'2026-10-31T16:59:59'),
      (1,1,1,'2026-10-31T17:00:00'),(2,2,2,'2026-10-25T03:00:00');
INSERT dbo.HUAN_LUYEN_VIEN(MaHLV) VALUES(2);
INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'Ca 1','08:00','09:00');
INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai)
VALUES(1,2,2,1,1,'20261025',N'HoanThanh'),(1,2,2,1,1,'20261031',N'HoanThanh'),
      (2,2,3,1,2,'20261026',N'HoanThanh');
INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen,ThoiDiemHoanThanh)
VALUES(1,'2026-10-25T02:00:00'),(2,'2026-10-31T02:00:00'),(3,'2026-10-26T02:00:00');
INSERT dbo.DANH_GIA_PT(MaBuoiTap,SoSao) VALUES(1,5);
INSERT dbo.CHI_SO_THE_HINH(MaHV,MaHLV,MaBuoiTap,NgayDo,ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM,BMI)
VALUES(1,2,1,'20261025',170,65,20,30,22.49),(1,2,1,'20261025',170,66,20,30,22.84),
      (2,2,3,'20261026',170,68,20,30,23.53);
'@
    $checkin=(FileSql 'sql/06-benchmark/kb7-checkin.sql').Replace('DECLARE @MaHV INT = NULL;','DECLARE @MaHV INT = 1;')
    MustFail (FileSql 'sql/06-benchmark/kb7-checkin.sql') 52011 'unfilled member parameter fails clearly'
    $rows=Rows $checkin
    Check ($rows.Rows.Count -eq 2 -and $rows.Rows[0].MaCheckIn -eq 4 -and $rows.Rows[1].MaCheckIn -eq 3) 'short UTC+7 range includes lower, excludes upper, stable order and owner filter'
    $long=$checkin.Replace("'20261025'","'20260501'")
    Check ((Rows $long).Rows.Count -eq 4) 'long range includes four expected check-ins'
    Check ((Rows $checkin.Replace('DECLARE @MaHV INT = 1;','DECLARE @MaHV INT = 999;')).Rows.Count -eq 0) 'member with no history returns empty result'
    MustFail $checkin.Replace("'20261025'","'20261102'") 52011 'reversed range rejected'
    $pt=(FileSql 'sql/06-benchmark/kb7-pt-danh-gia.sql').Replace('DECLARE @MaHV INT = NULL;','DECLARE @MaHV INT = 1;')
    $rows=Rows $pt
    Check ($rows.Rows.Count -eq 2 -and $rows.Rows[0].MaHV -eq 1 -and $rows.Rows[1].MaHV -eq 1) 'PT returns only member 1 and does not duplicate sessions'
    Check ($rows.Rows[0].DaDanhGia -eq $false -and $rows.Rows[0].SoSao -is [DBNull]) 'unrated completed session retained with NULL rating'
    Check ($rows.Rows[1].DaDanhGia -eq $true -and $rows.Rows[1].SoSao -eq 5) 'rated session and derived rating flag correct'
    $rows=Rows $pt.Replace('DECLARE @MaHV INT = 1;','DECLARE @MaHV INT = 2;')
    Check ($rows.Rows.Count -eq 1 -and $rows.Rows[0].MaHV -eq 2) 'PT returns only member 2 when requested'
    $inbody=(FileSql 'sql/06-benchmark/kb7-inbody.sql').Replace('DECLARE @MaHV INT = NULL;','DECLARE @MaHV INT = 1;')
    $rows=Rows $inbody
    Check ($rows.Rows.Count -eq 2 -and $rows.Rows[0].MaHV -eq 1 -and $rows.Rows[1].MaHV -eq 1) 'InBody retains both measurements for member 1 only'
    $rows=Rows $inbody.Replace('DECLARE @MaHV INT = 1;','DECLARE @MaHV INT = 2;')
    Check ($rows.Rows.Count -eq 1 -and $rows.Rows[0].MaHV -eq 2) 'InBody returns only member 2 when requested'
    $packages=(FileSql 'sql/06-benchmark/kb7-goi.sql').Replace('DECLARE @MaHV INT = NULL;','DECLARE @MaHV INT = 1;')
    Check ((Rows $packages).Rows.Count -eq 2) 'package snapshot returns only requested member registrations'
    $auth=(FileSql 'sql/06-benchmark/kb1-xac-thuc.sql').Replace('DECLARE @MaQR VARCHAR(255) = NULL;',"DECLARE @MaQR VARCHAR(255) = 'TASK3-QR-1';").Replace('DECLARE @MaThietBi INT = NULL;','DECLARE @MaThietBi INT = 2;').Replace('DECLARE @ThoiDiemUTC DATETIME2(0) = NULL;',"DECLARE @ThoiDiemUTC DATETIME2(0) = '2026-10-31T16:59:59';")
    MustFail (FileSql 'sql/06-benchmark/kb1-xac-thuc.sql') 52010 'unfilled AUTH parameters rejected'
    Check ((Rows $auth).Rows[0][0] -eq $true) 'TronGoi grants access at the last second of the expiry date in Vietnam'
    # Only the scan time changes. The card and package stay active, and PT covers branch 1 only.
    $authAfterExpiry=$auth.Replace('2026-10-31T16:59:59','2026-10-31T17:00:00')
    Check ((Rows $authAfterExpiry).Rows[0][0] -eq $false) 'active TronGoi is denied after expiry at Vietnam midnight'
    Sql "UPDATE dbo.THE_HOI_VIEN SET TrangThai=N'Khoa' WHERE MaHV=1"
    Check ((Rows $auth).Rows[0][0] -eq $false) 'locked card denied even with valid package'
    Sql "UPDATE dbo.THE_HOI_VIEN SET TrangThai=N'DangHoatDong' WHERE MaHV=1; UPDATE dbo.DANG_KY_GOI SET TrangThai=N'HetHan' WHERE MaHV=1"
    Check ((Rows $auth).Rows[0][0] -eq $false) 'all inactive packages denied'
    Sql "UPDATE dbo.DANG_KY_GOI SET TrangThai=N'DangHoatDong' WHERE MaDK=2"
    Check ((Rows $auth).Rows[0][0] -eq $false) 'PT wrong branch denied without TronGoi fallback'
    $authAtA=$auth.Replace('DECLARE @MaThietBi INT = 2;','DECLARE @MaThietBi INT = 1;')
    Check ((Rows $authAtA).Rows[0][0] -eq $true) 'PT correct branch accepted with NULL expiry'
    Sql 'UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=0 WHERE MaDK=2'
    Check ((Rows $authAtA).Rows[0][0] -eq $false) 'exhausted PT denied'
    Sql "UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=10,NgayBatDau='20261101' WHERE MaDK=2"
    Check ((Rows $authAtA).Rows[0][0] -eq $false) 'not-yet-started PT denied'
    Sql "UPDATE dbo.DANG_KY_GOI SET NgayBatDau='20260501' WHERE MaDK=2"
    Sql "UPDATE dbo.THIET_BI SET Loai=N'MayTap' WHERE MaThietBi=1"
    Check ((Rows $authAtA).Rows[0][0] -eq $false) 'non-gate device denied'
    Sql "UPDATE dbo.THIET_BI SET Loai=N'ThietBiCong' WHERE MaThietBi=1"
    Check ((Rows $authAtA.Replace('TASK3-QR-1','UNKNOWN-QR')).Rows[0][0] -eq $false) 'unknown QR denied'
    $counts=Rows 'SELECT (SELECT COUNT(*) FROM dbo.LICH_SU_CHECKIN) AS Logs,(SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=2) AS Remaining'
    Check ($counts.Rows[0].Logs -eq 6 -and $counts.Rows[0].Remaining -eq 10) 'AUTH and history reads leave logs and remaining sessions unchanged'
    Batches (FileSql 'sql/06-benchmark/ghi-moi-truong.sql')
    Check $true 'environment collector executes with metadata/statistics queries'

    $summary=FileSql 'sql/06-benchmark/tong-hop-trung-vi.sql'
    MustFail $summary 52002 'blank result template refuses fabricated summary'
    # Synthetic reads, LOB reads, CPU and elapsed. Each metric has its own order.
    $samples=@{
        A=@('90,0,4,21','30,0,8,32','150,0,10,25','10,0,6,11','50,0,2,17')
        B=@('32,1,4,16','20,4,3,20','60,8,7,30','12,0,2,13','24,2,1,10')
    }
    foreach($variant in @('A','B')) {
        foreach($run in 1..5) {
            $metrics=$samples[$variant][$run-1]
            $summary=$summary.Replace("('$variant',$run,NULL,NULL,NULL,NULL)","('$variant',$run,$metrics)")
        }
    }
    $rows=Rows $summary
    $reads=@($rows.Rows | Where-Object ChiSo -eq 'LogicalReads')[0]
    Check ($reads.TrungVi_A -eq 50 -and $reads.TrungVi_B -eq 24 -and $reads.GiamPhanTram -eq 52) 'logical reads use their own sorted median'
    $cpu=@($rows.Rows | Where-Object ChiSo -eq 'CPU_ms')[0]
    Check ($cpu.TrungVi_A -eq 6 -and $cpu.TrungVi_B -eq 3 -and $cpu.GiamPhanTram -eq 50) 'CPU uses its own sorted median'
    $elapsed=@($rows.Rows | Where-Object ChiSo -eq 'Elapsed_ms')[0]
    Check ($elapsed.TrungVi_A -eq 21 -and $elapsed.TrungVi_B -eq 16 -and $elapsed.GiamPhanTram -eq [decimal]23.81) 'elapsed uses its own sorted median and rounded decrease percent'
    $lob=@($rows.Rows | Where-Object ChiSo -eq 'LobLogicalReads')[0]
    Check ($lob.TrungVi_A -eq 0 -and $lob.TrungVi_B -eq 2 -and $lob.GiamPhanTram -is [DBNull]) 'zero LOB baseline yields NULL percent even when B is positive'

    $queryPath=Join-Path $work 'query.sql'
    $outputPath=Join-Path $work 'messages.txt'
    [IO.File]::WriteAllText($queryPath,$checkin,[Text.UTF8Encoding]::new($false))
    $wrapper=Join-Path $root 'sql/06-benchmark/khung-do-chung.sql'
    & sqlcmd -S $ServerInstance -d $testDb -E -C -b -f 65001 -y 0 -i $wrapper -v "QueryFile=`"$queryPath`"" 'NhanLuot="SELFTEST_ONLY"' -o $outputPath
    Check ($LASTEXITCODE -eq 0) 'SQLCMD wrapper includes real query and executes'
    $raw=Get-Content -LiteralPath $outputPath -Raw
    Check ($raw.Contains('BEGIN_MEASURE SELFTEST_ONLY') -and $raw.Contains('END_MEASURE SELFTEST_ONLY')) 'measurement boundary markers emitted'
    Check ($raw.Contains('logical reads') -and $raw.Contains('CPU time') -and $raw.Contains('elapsed time')) 'raw IO and execution-time messages captured'
    Write-Output "SUCCESS: $script:passes tool checks; no project performance claim."
    Write-Output "Temporary self-test output: $work"
} finally {
    if($db) { $db.Dispose() }
    if($created -and $master.State -eq 'Open') {
        [System.Data.SqlClient.SqlConnection]::ClearAllPools()
        Sql "DROP DATABASE [$testDb]" $master
        Write-Output 'Disposed isolated Task 3 test database.'
    }
    $master.Dispose()
}
