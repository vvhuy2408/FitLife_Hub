<# Task 7 — Vỹ: CSDL GUID cô lập; cần CREATE/DROP DATABASE, DMV và CREATE USER.
Không nạp CSDL chung. Không phải benchmark hay bằng chứng review của nhóm.
#>
param([string]$ServerInstance = '.\MSSQL2022')
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$testDb = 'FitLife_Task7_PT_Test_' + [guid]::NewGuid().ToString('N')
$created = $false; $db = $null; $script:passes = 0
function Connection([string]$catalog) {
    $builder = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $builder['Data Source'] = $ServerInstance; $builder['Initial Catalog'] = $catalog
    $builder['Integrated Security'] = $true; $builder['Encrypt'] = $true
    $builder['TrustServerCertificate'] = $true; $builder['Connect Timeout'] = 5
    $builder['Pooling'] = $false
    return [System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
}
function Sql([string]$text, $connection = $db) {
    $cmd = $connection.CreateCommand(); $cmd.CommandTimeout = 20; $cmd.CommandText = $text
    try { $null = $cmd.ExecuteNonQuery() } finally { $cmd.Dispose() }
}
function QueryAll([string]$text, $connection = $db) {
    $cmd = $connection.CreateCommand(); $cmd.CommandTimeout = 20; $cmd.CommandText = $text
    $set = [System.Data.DataSet]::new(); $adapter = [System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    try { $null = $adapter.Fill($set); return ,$set } finally { $adapter.Dispose(); $cmd.Dispose() }
}
function Scalar([string]$text, $connection = $db) {
    $cmd = $connection.CreateCommand(); $cmd.CommandTimeout = 20; $cmd.CommandText = $text
    try { return $cmd.ExecuteScalar() } finally { $cmd.Dispose() }
}
function Batches([string]$body) {
    foreach ($batch in [regex]::Split($body, '(?im)^\s*GO\s*\r?$')) { if ($batch.Trim()) { Sql $batch } }
}
function Check([bool]$ok, [string]$label) {
    if (-not $ok) { throw "FAIL: $label" }
    $script:passes++; Write-Output "PASS: $label"
}
function ErrorNumber($detail) {
    while ($detail.InnerException) { $detail = $detail.InnerException }
    if ($detail -isnot [System.Data.SqlClient.SqlException]) { throw $detail }
    return $detail.Number
}
function Snapshot {
    # So toàn bộ giá trị, không dùng CHECKSUM có thể trùng giá trị băm.
    return [string](Scalar @'
SELECT (SELECT * FROM dbo.LICH_HEN_PT ORDER BY MaLichHen FOR XML RAW('r'), ROOT('lh'))
 + (SELECT * FROM dbo.DANG_KY_GOI ORDER BY MaDK FOR XML RAW('r'), ROOT('dk'))
 + (SELECT * FROM dbo.CHI_TIET_BUOI_TAP ORDER BY MaBuoiTap FOR XML RAW('r'), ROOT('bt'))
 + (SELECT * FROM dbo.HOA_HONG_BUOI_TAP ORDER BY MaHoaHong FOR XML RAW('r'), ROOT('hh'))
 + (SELECT * FROM dbo.CHI_SO_THE_HINH ORDER BY MaInBody FOR XML RAW('r'), ROOT('ib'))
 + (SELECT * FROM dbo.DANH_GIA_PT ORDER BY MaDanhGia FOR XML RAW('r'), ROOT('dg'))
 + (SELECT * FROM dbo.HUAN_LUYEN_VIEN ORDER BY MaHLV FOR XML RAW('r'), ROOT('pt'))
 + (SELECT * FROM dbo.NHAN_SU ORDER BY MaNV FOR XML RAW('r'), ROOT('ns'))
 + (SELECT * FROM dbo.LICH_SU_DIEU_CHUYEN ORDER BY MaDieuChuyen FOR XML RAW('r'), ROOT('ct'))
 + (SELECT * FROM dbo.CA_DAY ORDER BY MaCa FOR XML RAW('r'), ROOT('ca'))
 + (SELECT * FROM dbo.CHI_NHANH ORDER BY MaCN FOR XML RAW('r'), ROOT('cn'))
 + (SELECT * FROM dbo.GOI_DICH_VU ORDER BY MaGoi FOR XML RAW('r'), ROOT('g'))
 + (SELECT * FROM dbo.MUC_TIEU_TAP_LUYEN ORDER BY MaMucTieu FOR XML RAW('r'), ROOT('mt'))
 + (SELECT * FROM dbo.CHINH_SACH_HOA_HONG ORDER BY MaChinhSach FOR XML RAW('r'), ROOT('cs'))
 + (SELECT * FROM dbo.HOA_DON ORDER BY MaHD FOR XML RAW('r'), ROOT('hd'))
 + (SELECT * FROM dbo.CHI_TIET_HOA_DON ORDER BY MaCTHD FOR XML RAW('r'), ROOT('cthd'));
'@)
}
function Reject([string]$body, [int]$expected, [string]$label) {
    $before = Snapshot; $actual = 0
    try { Sql $body } catch { $actual = ErrorNumber $_.Exception }
    $closed = (Scalar 'SELECT @@TRANCOUNT;') -eq 0
    Check ($actual -eq $expected -and $closed -and (Snapshot) -ceq $before) "$label; mong đợi/thực tế lỗi $expected/$actual, dữ liệu giữ nguyên, giao dịch đóng"
}
function Concurrency([string]$label, [string]$call1, [string]$call2, [int[]]$lockRegistrations, [int[]]$loserErrors) {
    $connections = @(); $commands = @(); $pending = @(); $blocker = Connection $testDb
    $summaries = @(); $waiting = 0
    try {
        $blocker.Open(); $blockerId = [int](Scalar 'SELECT @@SPID;' $blocker)
        $dkList = ($lockRegistrations | Select-Object -Unique) -join ','
        Sql "BEGIN TRANSACTION; SELECT MaDK FROM dbo.DANG_KY_GOI WITH (UPDLOCK,HOLDLOCK) WHERE MaDK IN ($dkList);" $blocker
        $sessionIds = @()
        foreach ($call in @($call1,$call2)) {
            $connection = Connection $testDb; $connection.Open(); $connections += $connection
            $sessionIds += [int](Scalar 'SELECT @@SPID;' $connection)
            $cmd = $connection.CreateCommand(); $cmd.CommandTimeout = 15
            $cmd.CommandText = @"
DECLARE @Started DATETIME2(7)=SYSUTCDATETIME();
BEGIN TRY
    $call
    SELECT 0 AS MaLoi,@Started AS BatDauUTC,SYSUTCDATETIME() AS KetThucUTC,@@TRANCOUNT AS TranCount;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS MaLoi,@Started AS BatDauUTC,SYSUTCDATETIME() AS KetThucUTC,@@TRANCOUNT AS TranCount;
END CATCH;
"@
            $commands += $cmd; $pending += $cmd.ExecuteReaderAsync()
        }
        $sidList = $sessionIds -join ','
        $until = [datetime]::UtcNow.AddSeconds(3)
        do {
            Start-Sleep -Milliseconds 100
            $dmv = QueryAll "SELECT session_id,blocking_session_id,status,wait_type,wait_resource FROM sys.dm_exec_requests WHERE session_id IN ($sidList) ORDER BY session_id;"
            $observations = @($dmv.Tables[0].Rows)
            $observationsById = @{}; $waitChains = @{}; $waiting = 0
            foreach ($observation in $observations) { $observationsById[[int]$observation.session_id] = $observation }
            foreach ($sessionId in $sessionIds) {
                $chain = [System.Collections.Generic.List[int]]::new()
                $seen = [System.Collections.Generic.HashSet[int]]::new()
                $currentId = [int]$sessionId; $reachesBlocker = $false
                # Hàng đợi U-lock có thể là phiên2 -> phiên1 -> blocker.
                # Chỉ đi qua hai phiên của ca thử; không chấp nhận blocker lạ.
                for ($hop = 0; $hop -le $sessionIds.Count; $hop++) {
                    $chain.Add($currentId)
                    if ($currentId -eq $blockerId) { $reachesBlocker = $true; break }
                    if (-not $seen.Add($currentId) -or -not $observationsById.ContainsKey($currentId)) { break }
                    $request = $observationsById[$currentId]
                    if ($request.wait_type -notlike 'LCK_M*') { break }
                    $currentId = [int]$request.blocking_session_id
                }
                $waitChains[[int]$sessionId] = $chain -join ' -> '
                if ($reachesBlocker) { $waiting++ }
            }
        } until ($waiting -eq 2 -or [datetime]::UtcNow -ge $until)
        # ExecuteReaderAsync có thể trả reader sau metadata trong khi SQL vẫn chờ.
        # Chứng cứ chờ lấy trực tiếp từ DMV, không suy từ trạng thái Task .NET.
        Write-Output ("  Chờ khóa: blocker={0}; sessions=[{1}]; waiting={2}/2; readerTasks=[{3},{4}]" -f $blockerId,$sidList,$waiting,$pending[0].Status,$pending[1].Status)
        foreach ($observation in $observations) {
            Write-Output ("  DMV: session={0}; blocker={1}; status={2}; wait_type={3}; wait_resource={4}; chain=[{5}]" -f $observation.session_id,$observation.blocking_session_id,$observation.status,$observation.wait_type,$observation.wait_resource,$waitChains[[int]$observation.session_id])
        }
        Check ($waiting -eq 2) "${label}: quan sát cả hai phiên chờ khóa đăng ký trước khi giải phóng (thực tế $waiting/2; xem DMV ở trên)"
        Sql 'COMMIT TRANSACTION;' $blocker
        foreach ($task in $pending) {
            $reader = $task.GetAwaiter().GetResult(); $summary = $null
            try {
                do {
                    while ($reader.Read()) {
                        if ($reader.GetName(0) -eq 'MaLoi') {
                            $summary = [pscustomobject]@{ MaLoi=[int]$reader['MaLoi']; BatDauUTC=$reader['BatDauUTC']; KetThucUTC=$reader['KetThucUTC']; TranCount=[int]$reader['TranCount'] }
                        }
                    }
                } while ($reader.NextResult())
            } finally { $reader.Dispose() }
            if ($null -eq $summary) { throw 'Không nhận được phản hồi tổng hợp của phiên đồng thời.' }
            $summaries += $summary
        }
        $wins = @($summaries | Where-Object MaLoi -eq 0)
        $losses = @($summaries | Where-Object MaLoi -ne 0)
        $codes = ($summaries | ForEach-Object { $_.MaLoi }) -join ','
        Check ($wins.Count -eq 1 -and $losses.Count -eq 1 -and $loserErrors -contains $losses[0].MaLoi -and @($summaries | Where-Object TranCount -ne 0).Count -eq 0) "${label}: mong đợi một thành công/một từ chối, thực tế mã [$codes], không còn giao dịch mở"
        foreach ($summary in $summaries) { Write-Output ("  EXEC: {0:o} → {1:o}; lỗi={2}" -f $summary.BatDauUTC,$summary.KetThucUTC,$summary.MaLoi) }
    } finally {
        if ($blocker.State -eq 'Open') { try { Sql 'IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;' $blocker } catch { } }
        foreach ($cmd in $commands) { $cmd.Dispose() }
        foreach ($connection in $connections) { $connection.Dispose() }
        $blocker.Dispose()
    }
}

function AsUser([string]$userName,[string]$body) {
    # Tên user là hằng của fixture, không lấy từ đầu vào bên ngoài.
    return "EXECUTE AS USER=N'$userName'; BEGIN TRY $body REVERT; END TRY BEGIN CATCH REVERT; THROW; END CATCH;"
}
function NewSchedule([int]$hv,[int]$dk,[int]$pt,[int]$offset,[int]$ca=$f.Ca17,[string]$status='DaDat') {
    $cancel = if ($status -eq 'DaHuy') { 'SYSUTCDATETIME()' } else { 'NULL' }
    return [int](Scalar "INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai,ThoiDiemHuy) VALUES($hv,$pt,$dk,$ca,$($f.CN),DATEADD(DAY,$offset,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),N'$status',$cancel); SELECT CONVERT(INT,SCOPE_IDENTITY());")
}
function Complete([int]$pt,[int]$lh) {
    return (QueryAll "EXEC dbo.sp_HoanThanhBuoiPT @MaHLV=$pt,@MaLichHen=$lh;").Tables[0].Rows[0]
}
function AB([string]$action) {
    $text = $abBody.Replace("@HanhDong NVARCHAR(20) = N'KIEM_TRA'", "@HanhDong NVARCHAR(20) = N'$action'").Replace('@XacNhanCSDL SYSNAME = NULL', '@XacNhanCSDL SYSNAME = DB_NAME()')
    if ($text -ceq $abBody -and $action -ne 'KIEM_TRA') { throw 'Khung A/B đã đổi; dừng thay tham số.' }
    Batches $text
}
function BookingAB {
    # So đầu ra nghiệp vụ, bỏ mã IDENTITY do mỗi lượt sinh mã mới.
    # Chỉ xóa đúng lịch do lượt gọi này tạo trong CSDL GUID thử.
    return (QueryAll @"
DECLARE @id INT,@d DATE=DATEADD(DAY,10,CONVERT(DATE,'$day'));
EXEC dbo.sp_DatLichHenPT $($f.HVB),$($f.DKB),$($f.PTB),$($f.CN),@d,$($f.Ca18),@id OUTPUT;
SELECT l.MaHV,l.MaDK,l.MaHLV,l.MaCN,l.NgayTap,l.MaCa,l.TrangThai,d.SoBuoiConLai,
       (SELECT COUNT(*) FROM dbo.LICH_HEN_PT x WHERE x.MaDK=l.MaDK AND x.TrangThai=N'DaDat') AS SoDaDat
FROM dbo.LICH_HEN_PT l JOIN dbo.DANG_KY_GOI d ON d.MaDK=l.MaDK WHERE l.MaLichHen=@id;
DELETE dbo.LICH_HEN_PT WHERE MaLichHen=@id;
"@).Tables[1].Rows[0].ItemArray -join '|'
}
$raw = Get-Content -LiteralPath (Join-Path $repoRoot 'sql/01-schema/Final.sql') -Raw -Encoding UTF8
$prefix = [regex]::new('(?is)\A\s*USE\s+master\s*;?\s*\r?\n\s*GO\s*\r?\n\s*CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*\r?\n\s*GO\s*\r?\n\s*USE\s+FitLifeHubDB\s*;\s*\r?\n\s*GO\s*\r?\n')
if (-not $prefix.IsMatch($raw)) { throw 'Preamble Final.sql đã đổi; kiểm tra trước khi chạy.' }
$ddl = $prefix.Replace($raw,'',1)
if ($ddl -match '(?i)\bUSE\s|\bCREATE\s+DATABASE\b') { throw 'DDL còn lệnh đổi/tạo CSDL; dừng.' }
$abBody = Get-Content -LiteralPath (Join-Path $repoRoot 'sql/02-index/task7-pt-ab.sql') -Raw -Encoding UTF8
$master = Connection 'master'
try {
    $master.Open(); Sql "CREATE DATABASE [$testDb];" $master; $created=$true
    Sql "ALTER DATABASE [$testDb] SET COMPATIBILITY_LEVEL=160;" $master
    $db = Connection $testDb; $db.Open()
    Sql 'SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'
    Batches $ddl
    # Cài đúng các đối tượng Task6 đã merge để thử phần PT trong cùng CSDL.
    $task6Files=@('sp-tao-dang-ky-goi-hoi-vien.sql','sp-thanh-toan-chung-hoa-don.sql',
        'sp-thanh-toan-ban-le-hoa-don.sql','sp-thanh-toan-goi-hoa-don.sql',
        'sp-bao-cao-doanh-thu.sql','sp-dat-lich-hen-spa.sql','sp-huy-lich-hen-spa.sql')
    foreach($file in $task6Files) {
        Batches (Get-Content -LiteralPath (Join-Path $repoRoot "sql/04-procedure-function/$file") -Raw -Encoding UTF8)
    }
    foreach($file in @('trg-giu-quyen-loi-goi-hoi-vien.sql','trg-giu-phan-cong-lich-spa.sql')) {
        Batches (Get-Content -LiteralPath (Join-Path $repoRoot "sql/05-trigger/$file") -Raw -Encoding UTF8)
    }
    foreach ($file in @('sp-dat-lich-hen-pt.sql','sp-huy-lich-hen-pt.sql','sp-hoan-thanh-buoi-pt.sql','sp-luu-inbody.sql','sp-gui-danh-gia-pt.sql','task7-truy-van-pt.sql','task7-muc-tieu-pt.sql','task7-quyen-pt.sql')) {
        Batches (Get-Content -LiteralPath (Join-Path $repoRoot "sql/04-procedure-function/$file") -Raw -Encoding UTF8)
    }
    Batches (Get-Content -LiteralPath (Join-Path $repoRoot 'sql/05-trigger/task7-bao-ve-pt.sql') -Raw -Encoding UTF8)
    $environment = (QueryAll "SELECT CONVERT(NVARCHAR(128),SERVERPROPERTY('ProductVersion')) AS Version,CONVERT(NVARCHAR(128),SERVERPROPERTY('Edition')) AS Edition,compatibility_level AS Compat FROM sys.databases WHERE name=DB_NAME();").Tables[0].Rows[0]
    Check ($environment.Version -like '16.*' -and $environment.Compat -eq 160) 'SQL Server 2022, compatibility 160'
    $ptErrors=@(); $otherErrors=@()
    $task7Objects=@('sp-hoan-thanh-buoi-pt.sql','sp-luu-inbody.sql','sp-gui-danh-gia-pt.sql',
        'task7-truy-van-pt.sql','task7-muc-tieu-pt.sql','task7-quyen-pt.sql')
    foreach($file in $task7Objects) {
        $content=Get-Content -LiteralPath (Join-Path $repoRoot "sql/04-procedure-function/$file") -Raw -Encoding UTF8
        $ptErrors+=@([regex]::Matches($content,'\bTHROW\s+(\d{5})\b') | ForEach-Object { $_.Groups[1].Value })
    }
    foreach($file in $task6Files) {
        $content=Get-Content -LiteralPath (Join-Path $repoRoot "sql/04-procedure-function/$file") -Raw -Encoding UTF8
        $otherErrors+=@([regex]::Matches($content,'\bTHROW\s+(\d{5})\b') | ForEach-Object { $_.Groups[1].Value })
    }
    Check (@($ptErrors | Where-Object { $otherErrors -contains $_ }).Count -eq 0) 'Mã lỗi Task7 Vỹ không trùng các thủ tục Task6 cài chung'
    Write-Output ("Environment: SQL Server {0}; {1}; compatibility {2}; isolated DB {3}" -f $environment.Version,$environment.Edition,$environment.Compat,$testDb)
    $fixture = QueryAll @'
DECLARE @CN INT,@CNKhac INT,@CVPT INT,@CVLT INT,@PTA INT,@PTB INT,@LT INT,@HVA INT,@HVB INT,@GoiPT INT,@GoiThang INT,@HDA INT,@HDB INT,@DKA INT,@DKA2 INT,@DKB INT,@DKThang INT,@Ca17 INT,@Ca18 INT;
INSERT dbo.CHUC_VU(TenCV) VALUES(N'PT'); SET @CVPT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHUC_VU(TenCV) VALUES(N'LeTan'); SET @CVLT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Fixture Task6 A',N'CSDL cô lập','0906000001'); SET @CN=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Fixture Task6 B',N'CSDL cô lập','0906000002'); SET @CNKhac=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'PT A','19900101',N'Nam','0906100001','600000000001',@CVPT,@CN,10000000,'20200101'); SET @PTA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'PT B','19900101',N'Nam','0906100002','600000000002',@CVPT,@CN,10000000,'20200101'); SET @PTB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Lễ tân','19900101',N'Nam','0906100003','600000000003',@CVLT,@CN,10000000,'20200101'); SET @LT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet) VALUES(@PTA,@CN,'20200101',@LT),(@PTB,@CN,'20200101',@LT),(@LT,@CN,'20200101',@LT);
INSERT dbo.HUAN_LUYEN_VIEN(MaHLV) VALUES(@PTA),(@PTB),(@LT);
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'HV A','0906200001','610000000001',N'Nam','20000101','20250101',@CN,@LT); SET @HVA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'HV B','0906200002','610000000002',N'Nam','20000101','20250101',@CN,@LT); SET @HVB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,SoBuoiPT,GiaTien) VALUES(N'Fixture PT12',N'GoiPT',12,6000000); SET @GoiPT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,ThoiHanThang,GiaTien) VALUES(N'Fixture tháng',N'TronGoi',1,600000); SET @GoiThang=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
VALUES('20260101',@HVA,@LT,@CN,N'TaiQuay',N'TienMat',12600000,0); SET @HDA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
VALUES('20260101',@HVB,@LT,@CN,N'TaiQuay',N'TienMat',6000000,0); SET @HDB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES(@HDA,@GoiPT,2,6000000),(@HDA,@GoiThang,1,600000),(@HDB,@GoiPT,1,6000000);
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
VALUES(@HVA,@GoiPT,@HDA,@CN,'20260101','20200101',12,12); SET @DKA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
VALUES(@HVA,@GoiPT,@HDA,@CN,'20260101','20200101',12,12); SET @DKA2=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
VALUES(@HVB,@GoiPT,@HDB,@CN,'20260101','20200101',12,12); SET @DKB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,NgayDangKy,NgayBatDau,NgayHetHan)
VALUES(@HVA,@GoiThang,@HDA,'20260101','20200101','20300101'); SET @DKThang=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'17-18','17:00','18:00'); SET @Ca17=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'18-19','18:00','19:00'); SET @Ca18=CONVERT(INT,SCOPE_IDENTITY());
SELECT @CN AS CN,@CNKhac AS CNKhac,@CVPT AS CVPT,@CVLT AS CVLT,@PTA AS PTA,@PTB AS PTB,@LT AS LT,@HVA AS HVA,@HVB AS HVB,@GoiPT AS GoiPT,@DKA AS DKA,@DKA2 AS DKA2,@DKB AS DKB,@DKThang AS DKThang,@Ca17 AS Ca17,@Ca18 AS Ca18,
    CONVERT(CHAR(10),DATEADD(DAY,3,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),23) AS NgayTap;
'@
    $f = $fixture.Tables[0].Rows[0]; $day=[string]$f.NgayTap
    # Các tài khoản chỉ tồn tại trong CSDL thử do lượt này tạo.
    Sql @"
CREATE USER task7_hva WITHOUT LOGIN; CREATE USER task7_hvb WITHOUT LOGIN;
CREATE USER task7_pta WITHOUT LOGIN; CREATE USER task7_ptb WITHOUT LOGIN;
CREATE USER task7_ql WITHOUT LOGIN; CREATE USER task7_unmapped WITHOUT LOGIN;
ALTER ROLE flh_task7_hoi_vien ADD MEMBER task7_hva; ALTER ROLE flh_task7_hoi_vien ADD MEMBER task7_hvb;
ALTER ROLE flh_task7_hoi_vien ADD MEMBER task7_unmapped;
ALTER ROLE flh_task7_pt ADD MEMBER task7_pta; ALTER ROLE flh_task7_pt ADD MEMBER task7_ptb;
ALTER ROLE flh_task7_quan_ly_pt ADD MEMBER task7_ql;
INSERT dbo.PT_DANH_TINH_SQL(PrincipalSid,Loai,MaHV) SELECT sid,N'HoiVien',$($f.HVA) FROM sys.database_principals WHERE name=N'task7_hva';
INSERT dbo.PT_DANH_TINH_SQL(PrincipalSid,Loai,MaHV) SELECT sid,N'HoiVien',$($f.HVB) FROM sys.database_principals WHERE name=N'task7_hvb';
INSERT dbo.PT_DANH_TINH_SQL(PrincipalSid,Loai,MaNV) SELECT sid,N'PT',$($f.PTA) FROM sys.database_principals WHERE name=N'task7_pta';
INSERT dbo.PT_DANH_TINH_SQL(PrincipalSid,Loai,MaNV) SELECT sid,N'PT',$($f.PTB) FROM sys.database_principals WHERE name=N'task7_ptb';
INSERT dbo.CHUC_VU(TenCV) VALUES(N'QuanLy');
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
SELECT N'QL Task7','19900101',N'Nam','0906100004','600000000004',MaChucVu,$($f.CN),10000000,'20200101' FROM dbo.CHUC_VU WHERE TenCV=N'QuanLy';
INSERT dbo.PT_DANH_TINH_SQL(PrincipalSid,Loai,MaNV) SELECT sid,N'QuanLy',(SELECT MaNV FROM dbo.NHAN_SU WHERE CCCD='600000000004') FROM sys.database_principals WHERE name=N'task7_ql';
UPDATE dbo.CHI_TIET_HOA_DON SET DonGia=1000000 WHERE MaGoi=$($f.GoiPT);
"@
    # Hai ca KB2 bắt buộc của Task7, trên đúng bản cài kèm quyền/trigger mới.
    Sql "UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=1 WHERE MaDK=$($f.DKA2);"
    $bookA="EXEC dbo.sp_DatLichHenPT $($f.HVA),$($f.DKA2),$($f.PTA),$($f.CN),'$day',$($f.Ca17);"
    $bookB="EXEC dbo.sp_DatLichHenPT $($f.HVA),$($f.DKA2),$($f.PTA),$($f.CN),'$day',$($f.Ca18);"
    Concurrency 'KB2 tranh buổi khả dụng cuối ở hai ca' $bookA $bookB @($f.DKA2) @(56007)
    Check ((Scalar "SELECT COUNT(*) FROM dbo.LICH_HEN_PT WHERE MaDK=$($f.DKA2) AND TrangThai=N'DaDat';") -eq 1 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA2);") -eq 1) 'Tranh buổi cuối: đúng 1 giữ chỗ, chưa trừ buổi'
    Sql "DELETE dbo.LICH_HEN_PT WHERE NgayTap='$day'; UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=12 WHERE MaDK=$($f.DKA2);"
    $bookB="EXEC dbo.sp_DatLichHenPT $($f.HVB),$($f.DKB),$($f.PTA),$($f.CN),'$day',$($f.Ca17);"
    Concurrency 'KB2 hai hội viên tranh PT/ngày/ca' $bookA $bookB @($f.DKA2,$f.DKB) @(56011,56013)
    Check ((Scalar 'SELECT COUNT(*) FROM dbo.LICH_HEN_PT;') -eq 1 -and (Scalar "SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaDK IN($($f.DKA2),$($f.DKB)) AND SoBuoiConLai<>12;") -eq 0) 'Tranh ca PT: đúng 1 lịch, các bộ đếm giữ nguyên'
    Sql "DELETE dbo.LICH_HEN_PT WHERE NgayTap='$day';"
    $first = NewSchedule $f.HVA $f.DKA $f.PTA -20
    Reject "EXEC dbo.sp_HoanThanhBuoiPT NULL,$first;" 58000 'Hoàn thành thiếu PT'
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),2147483647;" 58001 'Hoàn thành lịch không tồn tại'
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTB),$first;" 58003 'Hoàn thành sai PT'
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),$first;" 58010 'Thiếu chính sách hoa hồng'
    Sql "INSERT dbo.CHINH_SACH_HOA_HONG(MaCN,LoaiGoi,TyLeHoaHong,NgayHieuLuc,MaNV_Duyet) VALUES($($f.CN),N'GoiPT',10,'20200101',$($f.LT));"
    Sql "INSERT dbo.CHINH_SACH_HOA_HONG(MaCN,LoaiGoi,TyLeHoaHong,NgayHieuLuc,MaNV_Duyet) VALUES($($f.CN),N'GoiPT',10,'20200102',$($f.LT));"
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),$first;" 58010 'Chính sách chồng kỳ'
    Sql 'DELETE dbo.CHINH_SACH_HOA_HONG WHERE NgayHieuLuc=''20200102'';'
    Sql 'UPDATE dbo.CHINH_SACH_HOA_HONG SET TyLeHoaHong=15;'
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),$first;" 58010 'Chính sách khác 10%'
    Sql 'UPDATE dbo.CHINH_SACH_HOA_HONG SET TyLeHoaHong=10;'
    $hdA=[int](Scalar "SELECT MaHD FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);")
    Sql "UPDATE dbo.HOA_DON SET MaHV=$($f.HVB) WHERE MaHD=$hdA;"
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),$first;" 58011 'Nguồn hóa đơn khác chi nhánh được phép nhưng sai chủ vẫn bị từ chối'
    Sql "UPDATE dbo.HOA_DON SET MaHV=$($f.HVA) WHERE MaHD=$hdA;"
    Sql "INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES($hdA,$($f.GoiPT),1,1000000);"
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),$first;" 58011 'Nguồn giá trùng cùng giá'
    Sql "DELETE dbo.CHI_TIET_HOA_DON WHERE MaCTHD=(SELECT MAX(MaCTHD) FROM dbo.CHI_TIET_HOA_DON WHERE MaHD=$hdA AND MaGoi=$($f.GoiPT));"
    $priceRow=[int](Scalar "SELECT MaCTHD FROM dbo.CHI_TIET_HOA_DON WHERE MaHD=$hdA AND MaGoi=$($f.GoiPT);")
    Sql "UPDATE dbo.CHI_TIET_HOA_DON SET MaGoi=(SELECT MaGoi FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'TronGoi') WHERE MaCTHD=$priceRow;"
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),$first;" 58011 'Nguồn giá thiếu'
    Sql "UPDATE dbo.CHI_TIET_HOA_DON SET MaGoi=$($f.GoiPT) WHERE MaCTHD=$priceRow;"
    Batches "CREATE TRIGGER dbo.trg_Task7_TestHoaHong ON dbo.HOA_HONG_BUOI_TAP AFTER INSERT AS THROW 58991,N'Lỗi thử ghi hoa hồng',1;"
    try { Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),$first;" 58991 'Lỗi ghi hoa hồng rollback trạng thái, chi tiết và số buổi' } finally { Sql 'DROP TRIGGER dbo.trg_Task7_TestHoaHong;' }
    $done = (QueryAll (AsUser 'task7_pta' "EXEC pt_api.sp_HoanThanhBuoiPT @MaLichHen=$first;")).Tables[0].Rows[0]; $bt=[int]$done.MaBuoiTap
    Check ($done.SoBuoiConLai -eq 11 -and $done.SoTienHoaHong -eq 8333 -and (Scalar "SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=$bt;") -eq 1) 'Hoàn thành đầu: trừ 1, đúng 1 chi tiết/hoa hồng, giá lúc bán 1 triệu thay vì giá niêm yết 6 triệu'
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),$first;" 58004 'Hoàn thành lần hai giữ nguyên dữ liệu'
    $canceled=NewSchedule $f.HVA $f.DKA2 $f.PTA -21 $f.Ca17 'DaHuy'
    Reject "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTA),$canceled;" 58004 'Không hoàn thành lịch đã hủy'
    Reject (AsUser 'task7_ptb' "EXEC pt_api.sp_CapNhatTienDoBuoiPT @MaBuoiTap=$bt,@NoiDungTap=N'sai PT';") 58033 'Không sửa tiến độ buổi của PT khác'
    $counterBefore=Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);"
    Sql (AsUser 'task7_pta' "EXEC pt_api.sp_CapNhatTienDoBuoiPT @MaBuoiTap=$bt,@NoiDungTap=N'Tập chân',@GhiChuTienDo=N'Tiến độ bổ sung';")
    Check ((Scalar "SELECT NoiDungTap FROM dbo.CHI_TIET_BUOI_TAP WHERE MaBuoiTap=$bt;") -ceq 'Tập chân' -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);") -eq $counterBefore) 'PT sửa tiến độ sau buổi qua quyền thật, không trừ thêm buổi'
    $ibCall="@MaHV=$($f.HVA),@MaBuoiTap=$bt,@NgayDo='$day',@ChieuCao=170,@CanNang=65,@TyLeMo_PBF=18,@KhoiLuongCo_SMM=30"
    Reject (AsUser 'task7_ptb' "EXEC pt_api.sp_LuuInBody $ibCall;") 58105 'InBody sai PT'
    Reject "EXEC dbo.sp_LuuInBody @MaHLV=$($f.PTA),$($ibCall.Replace("@MaHV=$($f.HVA)","@MaHV=$($f.HVB)"));" 58106 'InBody sai hội viên'
    Reject "EXEC dbo.sp_LuuInBody @MaHLV=$($f.PTA),$($ibCall.Replace('@ChieuCao=170','@ChieuCao=0'));" 58101 'InBody chỉ số không dương'
    Reject "EXEC dbo.sp_LuuInBody @MaHLV=$($f.PTA),$($ibCall.Replace('@ChieuCao=170','@ChieuCao=0.01'));" 58102 'InBody BMI vượt miền lưu'
    $inbody=(QueryAll (AsUser 'task7_pta' "EXEC pt_api.sp_LuuInBody $ibCall;")).Tables[0].Rows[0]; $ib=[int]$inbody.MaInBody
    Check ($inbody.BMI -eq [decimal]22.49) 'InBody thêm đúng PT qua wrapper: BMI 65/1,7² = 22,49'
    Sql (AsUser 'task7_pta' "DECLARE @id INT=$ib; EXEC pt_api.sp_LuuInBody $($ibCall.Replace('@CanNang=65','@CanNang=66')),@MaInBody=@id OUTPUT;")
    Check ((Scalar "SELECT COUNT(*) FROM dbo.CHI_SO_THE_HINH WHERE MaBuoiTap=$bt;") -eq 1 -and (Scalar "SELECT BMI FROM dbo.CHI_SO_THE_HINH WHERE MaInBody=$ib;") -eq [decimal]22.84 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);") -eq 11 -and (Scalar "SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP WHERE MaBuoiTap=$bt;") -eq 1) 'InBody sửa đúng mã, BMI tính lại; không thêm đo/trừ buổi/hoa hồng'
    Reject "DECLARE @id INT=2147483647; EXEC dbo.sp_LuuInBody @MaHLV=$($f.PTA),$ibCall,@MaInBody=@id OUTPUT;" 58108 'InBody mã sửa không tồn tại'
    Reject (AsUser 'task7_hvb' "EXEC pt_api.sp_GuiDanhGiaPT @MaBuoiTap=$bt,@SoSao=5;") 58204 'Hội viên khác không gửi đánh giá'
    foreach($stars in @(0,6)) { Reject "EXEC dbo.sp_GuiDanhGiaPT $($f.HVA),$bt,$stars;" 58201 "Điểm sao $stars ngoài 1–5" }
    Sql (AsUser 'task7_hva' "EXEC pt_api.sp_GuiDanhGiaPT @MaBuoiTap=$bt,@SoSao=5,@NhanXet=N'Buổi tập tốt';")
    Check ((Scalar "SELECT SoSao FROM dbo.DANH_GIA_PT WHERE MaBuoiTap=$bt;") -eq 5) 'Hội viên đúng gửi đánh giá qua quyền thật'
    Reject (AsUser 'task7_hva' "EXEC pt_api.sp_GuiDanhGiaPT @MaBuoiTap=$bt,@SoSao=4;") 58206 'Gửi đánh giá lần hai bị từ chối'
    Reject "UPDATE dbo.LICH_HEN_PT SET TrangThai=N'DaDat' WHERE MaLichHen=$first;" 58600 'Trigger cấm quay lui lịch hoàn thành'
    Reject "DELETE dbo.CHI_TIET_BUOI_TAP WHERE MaBuoiTap=$bt;" 547 'FK chặn xóa buổi đã có InBody/đánh giá/hoa hồng trước khi AFTER trigger chạy'
    Reject "UPDATE dbo.CHI_SO_THE_HINH SET MaHV=$($f.HVB) WHERE MaInBody=$ib;" 58603 'Trigger chặn InBody sai chủ'
    $dangdat=NewSchedule $f.HVA $f.DKA2 $f.PTA -22
    Reject "INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen) VALUES($dangdat);" 58602 'Trigger chặn tạo buổi dưới lịch DaDat'
    # Chạy đủ định mức để kiểm tra cả tổng và chuỗi làm tròn lũy kế.
    $commission=@([int]$done.SoTienHoaHong)
    for($k=2;$k -le 12;$k++) {
        $lh=NewSchedule $f.HVA $f.DKA $f.PTA (-20+$k)
        $row=Complete $f.PTA $lh; $commission += [int]$row.SoTienHoaHong
    }
    Check (($commission -join ',') -eq '8333,8334,8333,8333,8334,8333,8333,8334,8333,8333,8334,8333') 'Đủ 12 khoản hoa hồng chính xác theo làm tròn lũy kế'
    Check ((Scalar "SELECT SUM(h.SoTienHoaHong) FROM dbo.HOA_HONG_BUOI_TAP h JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaBuoiTap=h.MaBuoiTap JOIN dbo.LICH_HEN_PT l ON l.MaLichHen=b.MaLichHen WHERE l.MaDK=$($f.DKA);") -eq 100000 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);") -eq 0 -and (Scalar "SELECT TrangThai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);") -eq 'HetHan') 'Đủ 12 buổi: tổng 100.000đ, số buổi 0 và gói HetHan'
    # Hai phiên xác nhận cùng lịch: một lần trừ/ghi duy nhất, có bằng chứng DMV.
    $race=NewSchedule $f.HVB $f.DKB $f.PTB -5
    Concurrency 'Hai PT request hoàn thành cùng lịch' "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTB),$race;" "EXEC dbo.sp_HoanThanhBuoiPT $($f.PTB),$race;" @($f.DKB) @(58004)
    Check ((Scalar "SELECT COUNT(*) FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen=$race;") -eq 1 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKB);") -eq 11) 'Sau xác nhận đồng thời chỉ 1 buổi, 1 lần trừ'
    # Mục tiêu: tạo, sửa, đúng chủ, mặc định trạng thái, đọc InBody gần nhất.
    $goal=(QueryAll (AsUser 'task7_hva' "EXEC pt_api.sp_LuuMucTieuTapLuyen @LoaiMucTieu=N'Giảm mỡ',@CanNangMucTieu=60;")).Tables[0].Rows[0]; $mt=[int]$goal.MaMucTieu
    Check ($goal.MaHV -eq $f.HVA -and $goal.TrangThai -eq 'DangThucHien') 'Tạo mục tiêu đúng hội viên đang thực hiện'
    Reject (AsUser 'task7_hvb' "DECLARE @id INT=$mt; EXEC pt_api.sp_LuuMucTieuTapLuyen @LoaiMucTieu=N'Tăng cơ',@MaMucTieu=@id OUTPUT;") 58403 'Không sửa mục tiêu hội viên khác'
    Reject "EXEC dbo.sp_LuuMucTieuTapLuyen @MaHV=$($f.HVA),@LoaiMucTieu=N'Khác';" 58400 'Mục tiêu sai loại'
    Reject "EXEC dbo.sp_LuuMucTieuTapLuyen @MaHV=$($f.HVA),@LoaiMucTieu=N'Giữ dáng',@TrangThai=N'DatDuoc';" 58401 'Mục tiêu mới phải đang thực hiện'
    Sql (AsUser 'task7_hva' "DECLARE @id INT=$mt; EXEC pt_api.sp_LuuMucTieuTapLuyen @LoaiMucTieu=N'Giảm mỡ',@TrangThai=N'DatDuoc',@MaMucTieu=@id OUTPUT;")
    $goals=QueryAll (AsUser 'task7_hva' 'EXEC pt_api.sp_XemMucTieuTapLuyen;')
    Check ($goals.Tables[0].Rows[0].TrangThai -eq 'DatDuoc' -and $goals.Tables[1].Rows[0].MaInBody -eq $ib) 'Mục tiêu sửa trạng thái và đối chiếu InBody gần nhất'
    # Phân quyền SQL thật: direct dbo/DML/helper/mạo danh/phạm vi.
    Reject (AsUser 'task7_unmapped' 'EXEC pt_api.sp_XemMucTieuTapLuyen;') 58500 'Có role nhưng chưa ánh xạ danh tính bị từ chối'
    Reject (AsUser 'task7_hva' 'SELECT * FROM dbo.CHI_SO_THE_HINH;') 229 'Hội viên không SELECT bảng toàn bộ'
    Reject (AsUser 'task7_pta' "UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=12 WHERE MaDK=$($f.DKA);") 229 'PT không tự sửa bộ đếm'
    Reject (AsUser 'task7_hva' "EXEC dbo.sp_XemLichDayPT $($f.PTB),'$day';") 229 'Không gọi core SP để giả mã PT'
    Reject (AsUser 'task7_hva' 'DECLARE @a INT; EXEC pt_api.sp_DanhTinh N''HoiVien'',@a OUTPUT;') 229 'Helper danh tính không có quyền gọi trực tiếp'
    Reject (AsUser 'task7_hva' "EXEC pt_api.sp_HoanThanhBuoiPT @MaLichHen=$race;") 229 'Role hội viên không có quyền hoàn thành buổi'
    Reject (AsUser 'task7_ql' "EXEC pt_api.sp_XemHieuSuatPTChiNhanh @MaCN=$($f.CNKhac),@Nam=2026,@Thang=11;") 58304 'Quản lý không xem chi nhánh khác'
    $ql=QueryAll (AsUser 'task7_ql' "EXEC pt_api.sp_XemHieuSuatPTChiNhanh @MaCN=$($f.CN),@Nam=2026,@Thang=11;")
    Check ($ql.Tables[0].Rows.Count -ge 2) 'Quản lý xem đúng chi nhánh qua quyền thật'
    $empty=QueryAll (AsUser 'task7_pta' "EXEC pt_api.sp_XemLichDayPT @NgayTap='20000101';")
    Check ($empty.Tables[0].Rows.Count -eq 0) 'Lịch dạy ngày trống trả tập rỗng'
    # Wrapper đặt/hủy giữ nguyên số buổi, nghỉ việc phải xử lý lịch sắp tới.
    Sql (AsUser 'task7_hvb' "EXEC pt_api.sp_DatLichHenPT @MaDK=$($f.DKB),@MaHLV=$($f.PTB),@MaCN=$($f.CN),@NgayTap='$day',@MaCa=$($f.Ca17);")
    $future=[int](Scalar "SELECT MaLichHen FROM dbo.LICH_HEN_PT WHERE MaHV=$($f.HVB) AND NgayTap='$day';")
    Reject "UPDATE dbo.HUAN_LUYEN_VIEN SET TrangThai=N'DaNghiViec' WHERE MaHLV=$($f.PTB);" 58607 'Không cho PT nghỉ khi có lịch sắp tới'
    Sql (AsUser 'task7_hvb' "EXEC pt_api.sp_HuyLichHenPT @MaLichHen=$future;")
    Check ((Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKB);") -eq 11) 'Đặt/hủy qua role giữ nguyên buổi'
    # A/B: cùng kết quả nghiệp vụ, thêm/bỏ index của task và giữ unique gốc.
    $baseline=(QueryAll "DECLARE @d DATE=(SELECT NgayTap FROM dbo.LICH_HEN_PT WHERE MaLichHen=$first); EXEC dbo.sp_XemLichDayPT $($f.PTA),@d;").GetXml()
    $baselineBooking=BookingAB
    $beforeAB=Snapshot
    $guardError=0
    Sql 'SET XACT_ABORT ON; BEGIN TRANSACTION;'
    try {
        try { AB 'KIEM_TRA' } catch { $guardError=ErrorNumber $_.Exception }
        Check ($guardError -eq 50000 -and (Scalar 'SELECT XACT_STATE();') -eq 1) 'A/B từ chối transaction ngoài mà không hủy hoặc làm hỏng transaction bên gọi'
    } finally { Sql 'IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;' }
    AB 'KIEM_TRA'
    Sql 'SET IMPLICIT_TRANSACTIONS ON;'
    AB 'AP_DUNG_B'
    Check ((Scalar 'SELECT @@TRANCOUNT;') -eq 0 -and (Scalar 'SELECT @@OPTIONS & 2;') -eq 0) 'A/B tắt implicit transactions và không để giao dịch mở'
    AB 'AP_DUNG_B'
    Check ((Scalar "SELECT COUNT(*) FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.LICH_HEN_PT') AND name LIKE N'IX_TASK7_PT_%';") -eq 2) 'B thêm hai index, chạy lại không trùng'
    $afterB=(QueryAll "DECLARE @d DATE=(SELECT NgayTap FROM dbo.LICH_HEN_PT WHERE MaLichHen=$first); EXEC dbo.sp_XemLichDayPT $($f.PTA),@d;").GetXml()
    Check ($baseline -ceq $afterB -and $beforeAB -ceq (Snapshot)) 'A/B lịch dạy giữ nguyên kết quả và dữ liệu nghiệp vụ'
    $afterBooking=BookingAB
    Check ($baselineBooking -ceq $afterBooking -and $beforeAB -ceq (Snapshot)) 'A/B đặt lịch: cùng đầu ra nghiệp vụ và số giữ chỗ, khôi phục đúng dòng của từng lượt'
    Sql "EXEC sys.sp_dropextendedproperty @name=N'FitLifeHub.Task7PTAB',@level0type=N'SCHEMA',@level0name=N'dbo',@level1type=N'TABLE',@level1name=N'LICH_HEN_PT',@level2type=N'INDEX',@level2name=N'IX_TASK7_PT_DaDat_MaDK';"
    $code=0; try { AB 'KHOI_PHUC_A' } catch { $code=ErrorNumber $_.Exception }
    Check ($code -eq 58705 -and (Scalar "SELECT COUNT(*) FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.LICH_HEN_PT') AND name LIKE N'IX_TASK7_PT_%';") -eq 2) 'A/B từ chối xóa index thiếu dấu sở hữu'
    Sql "EXEC sys.sp_addextendedproperty @name=N'FitLifeHub.Task7PTAB',@value=N'task7-pt-ab-v1',@level0type=N'SCHEMA',@level0name=N'dbo',@level1type=N'TABLE',@level1name=N'LICH_HEN_PT',@level2type=N'INDEX',@level2name=N'IX_TASK7_PT_DaDat_MaDK';"
    AB 'KHOI_PHUC_A'; AB 'KHOI_PHUC_A'
    Check ((Scalar "SELECT COUNT(*) FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.LICH_HEN_PT') AND name LIKE N'IX_TASK7_PT_%';") -eq 0 -and (Scalar "SELECT COUNT(*) FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.LICH_HEN_PT') AND is_unique=1 AND has_filter=1 AND is_disabled=0;") -eq 2) 'Khôi phục A chạy lại được, giữ hai unique filtered index'
    Reject "INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'Chồng','17:30','18:30');" 58609 'Trigger chặn ca mới chồng giờ'
    Reject "UPDATE dbo.CA_DAY SET GioBatDau='16:00',GioKetThuc='17:00' WHERE MaCa=$($f.Ca17);" 58608 'Không sửa giờ ca đã có lịch'
    # SQL assert riêng kiểm tháng/KPI/chi nhánh/học viên, tự rollback fixture.
    $queryTests=QueryAll (Get-Content -LiteralPath (Join-Path $repoRoot 'scripts/test-task7-truy-van-pt.sql') -Raw -Encoding UTF8)
    $querySummary=@($queryTests.Tables | Where-Object { $_.Columns.Contains('SoKiemTraTruyVan') })[0].Rows[0]
    Check ($querySummary.SoKiemTraTruyVan -gt 0 -and (Scalar 'SELECT @@TRANCOUNT;') -eq 0) 'Bộ assert truy vấn PT đạt và đóng transaction'
    Write-Output ("  Assertion truy vấn PT: {0}" -f $querySummary.SoKiemTraTruyVan)
    foreach($table in $queryTests.Tables) {
        if($table.Columns.Contains('TenHoiVien') -and $table.Columns.Contains('ThucTeHien')) {
            foreach($case in $table.Rows) {
                Write-Output ("  CN10: {0}; kỳ vọng hiện={1}; thực tế hiện={2}" -f $case.TenHoiVien,$case.KyVongHien,$case.ThucTeHien)
            }
        }
    }
    # Cài lại các đối tượng Task7 phải không mất dữ liệu hay quyền đã ánh xạ.
    $beforeReinstall=Snapshot
    foreach ($file in @('sp-hoan-thanh-buoi-pt.sql','sp-luu-inbody.sql','sp-gui-danh-gia-pt.sql','task7-truy-van-pt.sql','task7-muc-tieu-pt.sql','task7-quyen-pt.sql')) {
        Batches (Get-Content -LiteralPath (Join-Path $repoRoot "sql/04-procedure-function/$file") -Raw -Encoding UTF8)
    }
    Batches (Get-Content -LiteralPath (Join-Path $repoRoot 'sql/05-trigger/task7-bao-ve-pt.sql') -Raw -Encoding UTF8)
    Check ($beforeReinstall -ceq (Snapshot)) 'Cài lại Task7 giữ nguyên dữ liệu'
    Push-Location $repoRoot
    try {
        & sqlcmd -S $ServerInstance -E -C -f 65001 -d $testDb -b -i 'sql/04-procedure-function/cai-task7-pt.sql'
        Check ($LASTEXITCODE -eq 0 -and $beforeReinstall -ceq (Snapshot)) 'Bộ cài SQLCMD chạy đúng thứ tự, giữ nguyên dữ liệu'
    } finally { Pop-Location }
    $integration=QueryAll (Get-Content -LiteralPath (Join-Path $repoRoot 'scripts/test-task7-tich-hop-pt.sql') -Raw -Encoding UTF8)
    $integrationRow=@($integration.Tables | Where-Object { $_.Columns.Contains('SoKiemTraTichHop') })[0].Rows[0]
    Check ($integrationRow.SoKiemTraTichHop -gt 0 -and (Scalar 'SELECT @@TRANCOUNT;') -eq 0) 'Tích hợp thanh toán/gia hạn khác chi nhánh -> đặt -> hoàn thành -> InBody/đánh giá/báo cáo'
    Write-Output ("  Assertion tích hợp PT: {0}" -f $integrationRow.SoKiemTraTichHop)
    $spa=QueryAll (Get-Content -LiteralPath (Join-Path $repoRoot 'scripts/test-task7-tuong-thich-spa.sql') -Raw -Encoding UTF8)
    $spaRow=@($spa.Tables | Where-Object { $_.Columns.Contains('SoKiemTraSpa') })[0].Rows[0]
    Check ($spaRow.SoKiemTraSpa -gt 0 -and (Scalar 'SELECT @@TRANCOUNT;') -eq 0) 'Task7 CA_DAY tương thích đặt/hủy Spa có MaChuyenMon và bảo vệ ca chỉ Spa tham chiếu'
    Write-Output ("  Assertion tương thích Spa: {0}" -f $spaRow.SoKiemTraSpa)
} finally {
    if ($db) { $db.Dispose() }
    [System.Data.SqlClient.SqlConnection]::ClearAllPools()
    try {
        if ($created) {
            if ($testDb -cnotmatch '^FitLife_Task7_PT_Test_[0-9a-f]{32}$') { throw 'Tên CSDL cleanup không hợp lệ; dừng.' }
            if ($master.State -ne 'Open') { $master.Close(); $master.Open() }
            Sql "DROP DATABASE [$testDb];" $master
            Write-Output "Đã xóa đúng CSDL thử của lượt này: $testDb"
        }
    } finally { $master.Dispose() }
}
Write-Output "SUCCESS: $script:passes kiểm tra tích hợp PT cô lập; không phải dữ liệu chung, review nhóm hoặc benchmark hiệu năng."
