<#
Task 6 — Vỹ: thử đặt/hủy PT trên CSDL GUID riêng từ nguyên DDL Final.sql.
Cần quyền CREATE/DROP DATABASE và đọc DMV để quan sát hai phiên chờ khóa.
Không phải bộ đo hiệu năng; không nạp dữ liệu hoặc sửa CSDL chung.
Các ca biên đặt/hủy dùng bản thủ tục trong bộ nhớ với đồng hồ cố định, rồi cài lại
nguyên file nguồn. Không thêm tham số thời gian vào thủ tục nghiệp vụ.
#>
param([string]$ServerInstance = '.\SQLEXPRESS')
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$testDb = 'FitLife_Task6_PT_Test_' + [guid]::NewGuid().ToString('N')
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
 + (SELECT * FROM dbo.GOI_DICH_VU ORDER BY MaGoi FOR XML RAW('r'), ROOT('g'));
'@)
}
function Reject([string]$body, [int]$expected, [string]$label) {
    $before = Snapshot; $actual = 0
    try { Sql $body } catch { $actual = ErrorNumber $_.Exception }
    $closed = (Scalar 'SELECT @@TRANCOUNT;') -eq 0
    Check ($actual -eq $expected -and $closed -and (Snapshot) -ceq $before) "$label; mong đợi/thực tế lỗi $expected/$actual, dữ liệu giữ nguyên, giao dịch đóng"
}
function BookText([int]$hv, [int]$dk, [int]$pt, [int]$ca, [string]$date = $day, [int]$cn = $f.CN) {
    return "EXEC dbo.sp_DatLichHenPT @MaHV=$hv,@MaDK=$dk,@MaHLV=$pt,@MaCN=$cn,@NgayTap='$date',@MaCa=$ca;"
}
function Book([int]$hv, [int]$dk, [int]$pt, [int]$ca, [string]$date = $day) {
    $rows = QueryAll (BookText $hv $dk $pt $ca $date)
    return $rows.Tables[0].Rows[0]
}
function CancelText([int]$hv, [int]$lh) {
    return "EXEC dbo.sp_HuyLichHenPT @MaHV=$hv,@MaLichHen=$lh;"
}
function Reset-Schedules {
    # Chỉ tác động fixture của CSDL GUID do chính lượt chạy này tạo.
    Sql "DELETE dbo.HOA_HONG_BUOI_TAP; DELETE dbo.CHI_SO_THE_HINH; DELETE dbo.DANH_GIA_PT; DELETE dbo.CHI_TIET_BUOI_TAP; DELETE dbo.LICH_HEN_PT; UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=12,TrangThai=N'DangHoatDong',NgayBatDau='20200101' WHERE MaGoi=$($f.GoiPT);"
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

$raw = Get-Content -LiteralPath (Join-Path $repoRoot 'sql/01-schema/Final.sql') -Raw -Encoding UTF8
$prefix = [regex]::new('(?is)\A\s*USE\s+master\s*;?\s*\r?\n\s*GO\s*\r?\n\s*CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*\r?\n\s*GO\s*\r?\n\s*USE\s+FitLifeHubDB\s*;\s*\r?\n\s*GO\s*\r?\n')
if (-not $prefix.IsMatch($raw)) { throw 'Preamble Final.sql đã đổi; cần kiểm tra lại trước khi chạy.' }
$ddl = $prefix.Replace($raw,'',1)
if ($ddl -match '(?i)\bUSE\s|\bCREATE\s+DATABASE\b') { throw 'DDL còn lệnh đổi/tạo CSDL; dừng.' }
$bookingBody = Get-Content -LiteralPath (Join-Path $repoRoot 'sql/04-procedure-function/sp-dat-lich-hen-pt.sql') -Raw -Encoding UTF8
$cancelBody = Get-Content -LiteralPath (Join-Path $repoRoot 'sql/04-procedure-function/sp-huy-lich-hen-pt.sql') -Raw -Encoding UTF8
$master = Connection 'master'
try {
    $master.Open(); Sql "CREATE DATABASE [$testDb];" $master; $created = $true
    Sql "ALTER DATABASE [$testDb] SET COMPATIBILITY_LEVEL=160;" $master
    $db = Connection $testDb; $db.Open()
    Sql 'SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'
    Batches $ddl; Batches $bookingBody; Batches $cancelBody
    $environment = (QueryAll "SELECT CONVERT(NVARCHAR(128),SERVERPROPERTY('ProductVersion')) AS Version,CONVERT(NVARCHAR(128),SERVERPROPERTY('Edition')) AS Edition,compatibility_level AS Compat FROM sys.databases WHERE name=DB_NAME();").Tables[0].Rows[0]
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
    $f = $fixture.Tables[0].Rows[0]; $day = [string]$f.NgayTap
    $valid = BookText $f.HVA $f.DKA $f.PTA $f.Ca17

    Reject "EXEC dbo.sp_DatLichHenPT NULL,$($f.DKA),$($f.PTA),$($f.CN),'$day',$($f.Ca17);" 56000 'Đặt thiếu hội viên'
    Reject (BookText $f.HVA 2147483647 $f.PTA $f.Ca17) 56002 'Đăng ký không tồn tại'
    Reject (BookText $f.HVB $f.DKA $f.PTA $f.Ca17) 56003 'Sai chủ đăng ký'
    Reject (BookText $f.HVA $f.DKThang $f.PTA $f.Ca17) 56004 'Trọn gói không được dùng đặt PT'
    Reject (BookText $f.HVA $f.DKA $f.PTA $f.Ca17 $day $f.CNKhac) 56005 'Sai chi nhánh đăng ký'
    Sql "UPDATE dbo.DANG_KY_GOI SET NgayBatDau=DATEADD(DAY,1,CONVERT(DATE,'$day')) WHERE MaDK=$($f.DKA);"
    Reject $valid 56006 'Ngày tập chưa đến ngày bắt đầu đăng ký'
    Sql "UPDATE dbo.DANG_KY_GOI SET NgayBatDau='20200101',TrangThai=N'DaHuy' WHERE MaDK=$($f.DKA);"
    Reject $valid 56006 'Đăng ký đã hủy'
    Sql "UPDATE dbo.DANG_KY_GOI SET TrangThai=N'DangHoatDong',SoBuoiConLai=0 WHERE MaDK=$($f.DKA);"
    Reject $valid 56007 'Không còn buổi'
    Sql "UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=1 WHERE MaDK=$($f.DKA); INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap) VALUES($($f.HVA),$($f.PTA),$($f.DKA),$($f.Ca18),$($f.CN),DATEADD(DAY,1,CONVERT(DATE,'$day')));"
    Reject $valid 56007 'Buổi cuối đã giữ ở ngày khác; phải đếm toàn đăng ký'
    Reset-Schedules

    $firstCall = QueryAll "DECLARE @New INT; EXEC dbo.sp_DatLichHenPT @MaHV=$($f.HVA),@MaDK=$($f.DKA),@MaHLV=$($f.PTA),@MaCN=$($f.CN),@NgayTap='$day',@MaCa=$($f.Ca17),@MaLichHen=@New OUTPUT; SELECT @New AS OutputMaLichHen;"
    $first = $firstCall.Tables[0].Rows[0]; $lh = [int]$first.MaLichHen
    Check ($lh -gt 0 -and $firstCall.Tables[1].Rows[0].OutputMaLichHen -eq $lh -and $first.TrangThai -eq 'DaDat' -and $first.SoBuoiConLai -eq 12 -and $first.SoLichDangGiuCho -eq 1 -and (Scalar "SELECT COUNT(*) FROM dbo.LICH_HEN_PT WHERE MaLichHen=$lh AND MaHV=$($f.HVA) AND MaHLV=$($f.PTA) AND MaDK=$($f.DKA) AND MaCN=$($f.CN) AND NgayTap='$day' AND MaCa=$($f.Ca17) AND ThoiDiemHuy IS NULL;") -eq 1 -and (Scalar 'SELECT COUNT(*) FROM dbo.CHI_TIET_BUOI_TAP;') -eq 0 -and (Scalar 'SELECT COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP;') -eq 0) 'Đặt thành công trả đúng mã OUTPUT, ghi một lịch, giữ nguyên 12 buổi, chưa ghi buổi tập/hoa hồng'
    Reject (BookText $f.HVB $f.DKB $f.PTA $f.Ca17) 56011 'Trùng PT với hội viên khác'
    Reject (BookText $f.HVA $f.DKA2 $f.PTB $f.Ca17) 56012 'Trùng hội viên với PT/đăng ký khác'
    Sql "UPDATE dbo.LICH_HEN_PT SET TrangThai=N'HoanThanh' WHERE MaLichHen=$lh; INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen) VALUES($lh); UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=11 WHERE MaDK=$($f.DKA);"
    Reject (BookText $f.HVB $f.DKB $f.PTA $f.Ca17) 56011 'Lịch HoanThanh vẫn chiếm ca PT'
    Reject (CancelText $f.HVA $lh) 56103 'Không hủy buổi đã hoàn thành'
    Reset-Schedules

    Reject (BookText $f.HVA $f.DKA $f.LT $f.Ca17) 56008 'Lễ tân có hồ sơ HLV lỗi vẫn không được nhận lịch PT'
    Sql "UPDATE dbo.HUAN_LUYEN_VIEN SET TrangThai=N'DaNghiViec' WHERE MaHLV=$($f.PTA);"
    Reject $valid 56008 'PT đã nghỉ việc'
    Sql "UPDATE dbo.HUAN_LUYEN_VIEN SET TrangThai=N'DangLamViec' WHERE MaHLV=$($f.PTA); UPDATE dbo.LICH_SU_DIEU_CHUYEN SET MaCN=$($f.CNKhac) WHERE MaNV=$($f.PTA);"
    Reject $valid 56009 'PT công tác tại chi nhánh khác vào ngày tập'
    Sql "UPDATE dbo.LICH_SU_DIEU_CHUYEN SET MaCN=$($f.CN),NgayBatDau=DATEADD(DAY,1,CONVERT(DATE,'$day')) WHERE MaNV=$($f.PTA);"
    Reject $valid 56009 'PT chưa bắt đầu công tác vào ngày tập'
    Sql "UPDATE dbo.LICH_SU_DIEU_CHUYEN SET NgayBatDau='20200101' WHERE MaNV=$($f.PTA);"
    $ambiguous = Scalar "INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,NgayKetThuc,MaNV_Duyet) VALUES($($f.PTA),$($f.CN),DATEADD(DAY,-1,CONVERT(DATE,'$day')),DATEADD(DAY,1,CONVERT(DATE,'$day')),$($f.LT)); SELECT CONVERT(INT,SCOPE_IDENTITY());"
    Reject $valid 56009 'Hai khoảng công tác cùng bao phủ ngày tập'
    Sql "DELETE dbo.LICH_SU_DIEU_CHUYEN WHERE MaDieuChuyen=$ambiguous; UPDATE dbo.NHAN_SU SET MaCN_HienTai=$($f.CNKhac) WHERE MaNV=$($f.PTA);"
    $history = Book $f.HVA $f.DKA $f.PTA $f.Ca17
    Check ($history.MaLichHen -gt 0) 'Chọn chi nhánh theo lịch sử tại ngày tập, không theo riêng MaCN_HienTai'
    Sql "UPDATE dbo.NHAN_SU SET MaCN_HienTai=$($f.CN) WHERE MaNV=$($f.PTA);"
    Reset-Schedules
    Reject (BookText $f.HVA $f.DKA $f.PTA 2147483647) 56010 'Ca không tồn tại'
    $overlap = Scalar "INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'Ca lỗi cô lập','17:30','18:30'); SELECT CONVERT(INT,SCOPE_IDENTITY());"
    Reject $valid 56010 'Ca được chọn chồng giờ với ca khác'
    Sql "DELETE dbo.CA_DAY WHERE MaCa=$overlap; UPDATE dbo.CHI_NHANH SET GioDongCua='16:00' WHERE MaCN=$($f.CN);"
    Reject $valid 56014 'Ca ngoài giờ chi nhánh'
    Sql "UPDATE dbo.CHI_NHANH SET GioDongCua='22:00' WHERE MaCN=$($f.CN);"

    $yesterdayVN = [string](Scalar "SELECT CONVERT(CHAR(10),DATEADD(DAY,-1,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),23);")
    Reject (BookText $f.HVA $f.DKA $f.PTA $f.Ca17 $yesterdayVN) 56015 'Ngày tập hôm qua theo đồng hồ SQL Server Việt Nam'
    Sql "UPDATE dbo.CHI_NHANH SET TrangThai=N'NgungHoatDong' WHERE MaCN=$($f.CN);"
    try { Reject $valid 56016 'Chi nhánh ngừng hoạt động không nhận lịch mới' }
    finally { Sql "UPDATE dbo.CHI_NHANH SET TrangThai=N'HoatDong' WHERE MaCN=$($f.CN);" }

    # Đồng hồ cố định chỉ nằm trong bản thủ tục cài vào CSDL GUID của ca thử.
    # 17:00 Việt Nam là 10:00 UTC; từ chối cả đúng giờ bắt đầu và sau đó 100 ns.
    $bookingClock = [regex]::new('(?i)\bSYSUTCDATETIME\s*\(\s*\)')
    if ($bookingClock.Matches($bookingBody).Count -ne 1) { throw 'Cần đúng một điểm lấy giờ của thủ tục đặt để thử biên bằng đồng hồ cố định.' }
    $startUTC = [string](Scalar "SELECT CONVERT(VARCHAR(33),DATEADD(HOUR,10,CONVERT(DATETIME2(7),'$day')),126);")
    try {
        Batches ($bookingClock.Replace($bookingBody,"CONVERT(DATETIME2(7),'$startUTC')",1))
        Reject $valid 56015 'Đồng hồ thử cô lập: đúng giờ bắt đầu ca không được đặt'
        Batches ($bookingClock.Replace($bookingBody,"DATEADD(NANOSECOND,100,CONVERT(DATETIME2(7),'$startUTC'))",1))
        Reject $valid 56015 'Đồng hồ thử cô lập: sau giờ bắt đầu ca 100 ns không được đặt'
        Batches ($bookingClock.Replace($bookingBody,"DATEADD(NANOSECOND,-100,CONVERT(DATETIME2(7),'$startUTC'))",1))
        $beforeStart = Book $f.HVA $f.DKA $f.PTA $f.Ca17
        Check ($beforeStart.MaLichHen -gt 0 -and $beforeStart.SoLichDangGiuCho -eq 1 -and $beforeStart.SoBuoiConLai -eq 12 -and (Scalar 'SELECT COUNT(*) FROM dbo.LICH_HEN_PT;') -eq 1 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);") -eq 12) 'Đồng hồ thử cô lập: trước giờ bắt đầu ca 100 ns được đặt, giữ đúng một chỗ và không trừ buổi'
    } finally { Batches $bookingBody; Reset-Schedules }

    $new = Book $f.HVA $f.DKA $f.PTA $f.Ca17; $lh = [int]$new.MaLichHen
    Reject "EXEC dbo.sp_HuyLichHenPT NULL,$lh;" 56100 'Hủy thiếu hội viên'
    Reject (CancelText $f.HVA 2147483647) 56101 'Lịch hủy không tồn tại'
    Reject (CancelText $f.HVB $lh) 56102 'Hội viên khác không hủy được lịch'
    $beforeCancel = [datetime]::UtcNow; $cancelled = (QueryAll (CancelText $f.HVA $lh)).Tables[0].Rows[0]
    Check ($cancelled.TrangThai -eq 'DaHuy' -and $cancelled.MaLichHen -eq $lh -and [Math]::Abs((([datetime]$cancelled.ThoiDiemHuyUTC)-$beforeCancel).TotalSeconds) -lt 10 -and (Scalar "SELECT COUNT(*) FROM dbo.LICH_HEN_PT WHERE MaLichHen=$lh AND TrangThai=N'DaHuy' AND ThoiDiemHuy IS NOT NULL;") -eq 1 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);") -eq 12) 'Hủy hợp lệ ghi mốc UTC, giữ nguyên số buổi'
    Reject (CancelText $f.HVA $lh) 56103 'Xác nhận hủy lặp bị từ chối'
    $rebooked = Book $f.HVA $f.DKA $f.PTA $f.Ca17
    Check ($rebooked.MaLichHen -ne $lh -and $rebooked.SoBuoiConLai -eq 12 -and $rebooked.SoLichDangGiuCho -eq 1) 'Ca đã hủy được đặt lại bằng lịch mới, không phục hồi dòng cũ'
    Sql "UPDATE dbo.DANG_KY_GOI SET TrangThai=N'DaHuy',SoBuoiConLai=0 WHERE MaDK=$($f.DKA);"
    $cancelNoEntitlement = (QueryAll (CancelText $f.HVA $rebooked.MaLichHen)).Tables[0].Rows[0]
    Check ($cancelNoEntitlement.TrangThai -eq 'DaHuy' -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);") -eq 0) 'Hủy không đòi đăng ký còn hoạt động/còn buổi và không cộng lại buổi'
    Reset-Schedules
    $late = Scalar "INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap) VALUES($($f.HVA),$($f.PTA),$($f.DKA),$($f.Ca17),$($f.CN),DATEADD(DAY,-1,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())))); SELECT CONVERT(INT,SCOPE_IDENTITY());"
    Reject (CancelText $f.HVA $late) 56104 'Hủy trễ theo đồng hồ SQL Server thật'
    Reset-Schedules

    # Chỉ thay biểu thức đồng hồ trong bản cài vào CSDL thử, không sửa file nguồn.
    $clock = [regex]::new('(?i)\bSYSUTCDATETIME\s*\(\s*\)')
    if ($clock.Matches($cancelBody).Count -ne 1) { throw 'Cần đúng một điểm lấy giờ của thủ tục hủy để thử biên bằng đồng hồ cố định.' }
    $deadline = [string](Scalar "SELECT CONVERT(VARCHAR(33),DATEADD(HOUR,8,CONVERT(DATETIME2(7),'$day')),126);")
    try {
        $new = Book $f.HVA $f.DKA $f.PTA $f.Ca17
        Batches ($clock.Replace($cancelBody,"CONVERT(DATETIME2(7),'$deadline')",1))
        $boundary = (QueryAll (CancelText $f.HVA $new.MaLichHen)).Tables[0].Rows[0]
        Check ($boundary.TrangThai -eq 'DaHuy') 'Đồng hồ thử cô lập: đúng hai giờ trước ca được hủy'
        $new = Book $f.HVA $f.DKA $f.PTA $f.Ca17
        Batches ($clock.Replace($cancelBody,"DATEADD(NANOSECOND,100,CONVERT(DATETIME2(7),'$deadline'))",1))
        Reject (CancelText $f.HVA $new.MaLichHen) 56104 'Đồng hồ thử cô lập: muộn 100 ns so với hạn hủy bị từ chối'
    } finally { Batches $cancelBody }
    Reset-Schedules

    foreach ($body in @($valid,(CancelText $f.HVA 2147483647))) {
        $before = Snapshot; $actual = 0; Sql 'BEGIN TRANSACTION;'
        try {
            try { Sql $body } catch { $actual = ErrorNumber $_.Exception }
            Check ($actual -eq 50000 -and (Scalar 'SELECT @@TRANCOUNT;') -eq 1 -and (Scalar 'SELECT XACT_STATE();') -eq 1 -and (Snapshot) -ceq $before) 'Từ chối transaction bên gọi, không rollback hoặc làm hỏng transaction đó'
        } finally { Sql 'IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;' }
    }
    Sql "CREATE TRIGGER dbo.trg_Task6_PT_Test_FailInsert ON dbo.LICH_HEN_PT AFTER INSERT AS BEGIN SET NOCOUNT ON; THROW 56990,N'Lỗi ghi lịch được chèn bởi bộ thử',1; END;"
    try { Reject $valid 56990 'Lỗi ghi INSERT làm rollback toàn bộ thao tác đặt' } finally { Sql 'DROP TRIGGER dbo.trg_Task6_PT_Test_FailInsert;' }
    $new = Book $f.HVA $f.DKA $f.PTA $f.Ca17
    Sql "CREATE TRIGGER dbo.trg_Task6_PT_Test_FailUpdate ON dbo.LICH_HEN_PT AFTER UPDATE AS BEGIN SET NOCOUNT ON; THROW 56991,N'Lỗi ghi hủy được chèn bởi bộ thử',1; END;"
    try { Reject (CancelText $f.HVA $new.MaLichHen) 56991 'Lỗi ghi UPDATE làm rollback toàn bộ thao tác hủy' } finally { Sql 'DROP TRIGGER dbo.trg_Task6_PT_Test_FailUpdate;' }
    Reset-Schedules

    Sql "UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=1 WHERE MaDK=$($f.DKA);"
    Concurrency 'Cùng đăng ký tranh buổi cuối ở hai ca' (BookText $f.HVA $f.DKA $f.PTA $f.Ca17) (BookText $f.HVA $f.DKA $f.PTA $f.Ca18) @($f.DKA) @(56007)
    Check ((Scalar "SELECT COUNT(*) FROM dbo.LICH_HEN_PT WHERE MaDK=$($f.DKA) AND TrangThai=N'DaDat';") -eq 1 -and (Scalar "SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=$($f.DKA);") -eq 1) 'Sau tranh buổi cuối: đúng một lịch giữ chỗ, bộ đếm vẫn là 1'
    Reset-Schedules
    Concurrency 'Hai hội viên tranh cùng PT/ngày/ca' (BookText $f.HVA $f.DKA $f.PTA $f.Ca17) (BookText $f.HVB $f.DKB $f.PTA $f.Ca17) @($f.DKA,$f.DKB) @(56011,56013)
    Check ((Scalar 'SELECT COUNT(*) FROM dbo.LICH_HEN_PT;') -eq 1 -and (Scalar "SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaGoi=$($f.GoiPT) AND SoBuoiConLai<>12;") -eq 0) 'Sau tranh PT: một lịch, các đăng ký giữ nguyên số buổi'
    Reset-Schedules
    Concurrency 'Cùng hội viên đặt hai PT cùng ngày/ca' (BookText $f.HVA $f.DKA $f.PTA $f.Ca17) (BookText $f.HVA $f.DKA2 $f.PTB $f.Ca17) @($f.DKA,$f.DKA2) @(56012,56013)
    Check ((Scalar 'SELECT COUNT(*) FROM dbo.LICH_HEN_PT;') -eq 1 -and (Scalar "SELECT COUNT(*) FROM dbo.DANG_KY_GOI WHERE MaGoi=$($f.GoiPT) AND SoBuoiConLai<>12;") -eq 0) 'Sau tranh lịch hội viên: một lịch, các đăng ký giữ nguyên số buổi'
} finally {
    if ($db) { $db.Dispose() }
    [System.Data.SqlClient.SqlConnection]::ClearAllPools()
    try {
        if ($created) {
            if ($testDb -cnotmatch '^FitLife_Task6_PT_Test_[0-9a-f]{32}$') { throw 'Tên CSDL cleanup không hợp lệ; dừng.' }
            if ($master.State -ne 'Open') { $master.Close(); $master.Open() }
            Sql "DROP DATABASE [$testDb];" $master
            Write-Output "Đã xóa đúng CSDL thử của lượt này: $testDb"
        }
    } finally { $master.Dispose() }
}
Write-Output "SUCCESS: $script:passes kiểm tra nghiệp vụ cô lập; chưa phải tích hợp dữ liệu/quyền hoặc benchmark của nhóm."
