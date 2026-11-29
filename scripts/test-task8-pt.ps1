<# Task 8 — Vỹ: kiểm thử HTTP thật trên CSDL GUID do chính lượt chạy tạo.
Không nạp hoặc sửa CSDL chung. Cần SQL Server 2022, Node và dependencies web/backend.
#>
param(
    [string]$ServerInstance = '.\MSSQL2022',
    [string]$OdbcDriver = 'ODBC Driver 17 for SQL Server',
    [string]$LogPath = '',
    [switch]$CaptureUi,
    [string]$EvidenceDirectory = '',
    [switch]$AllowNewerServer
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$appRoot = Join-Path $repoRoot 'web/backend'
if (-not $LogPath) { $LogPath = Join-Path $appRoot 'test/ket-qua-tich-hop.txt' }
if (-not $EvidenceDirectory) {
    $localDate = [DateTimeOffset]::UtcNow.ToOffset([TimeSpan]::FromHours(7)).ToString('yyyy-MM-dd')
    $EvidenceDirectory = Join-Path $repoRoot "docs/bao-cao/images/task8-vy/$localDate"
}
$testDb = 'FitLife_Task8_PT_Test_' + [guid]::NewGuid().ToString('N')
$created = $false
$db = $null
$master = $null
$failure = $null
$evidence = [System.Collections.Generic.List[string]]::new()
$savedEnvironment = @{}
function Evidence([string]$line) {
    $evidence.Add($line)
    Write-Output $line
}
function Connection([string]$catalog) {
    $builder = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $builder['Data Source'] = $ServerInstance
    $builder['Initial Catalog'] = $catalog
    $builder['Integrated Security'] = $true
    $builder['Encrypt'] = $true
    $builder['TrustServerCertificate'] = $true
    $builder['Connect Timeout'] = 5
    $builder['Pooling'] = $false
    return [System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
}
function Sql([string]$body, $connection = $db) {
    $command = $connection.CreateCommand()
    $command.CommandText = $body
    $command.CommandTimeout = 30
    try { $null = $command.ExecuteNonQuery() } finally { $command.Dispose() }
}
function Scalar([string]$body, $connection = $db) {
    $command = $connection.CreateCommand()
    $command.CommandText = $body
    $command.CommandTimeout = 30
    try { return $command.ExecuteScalar() } finally { $command.Dispose() }
}
function Batches([string]$body) {
    foreach ($batch in [regex]::Split($body, '(?im)^\s*GO\s*\r?$')) {
        if ($batch.Trim()) { Sql $batch }
    }
}
function SetTestEnvironment([string]$name, [string]$value) {
    $savedEnvironment[$name] = [System.Environment]::GetEnvironmentVariable($name, 'Process')
    [System.Environment]::SetEnvironmentVariable($name, $value, 'Process')
}

try {
    if (-not (Test-Path -LiteralPath (Join-Path $appRoot 'node_modules/mssql/package.json'))) {
        throw 'Chưa cài dependencies. Chạy npm ci trong web/backend trước.'
    }
    if ($CaptureUi) {
        if (-not (Test-Path -LiteralPath (Join-Path $appRoot 'node_modules/playwright-core/package.json')) -or
            -not (Test-Path -LiteralPath (Join-Path $repoRoot 'web/frontend/node_modules/vite/package.json'))) {
            throw 'Chụp UI cần dependencies frontend và playwright-core; xem README Task 8 trước khi chạy.'
        }
    }
    $raw = Get-Content -LiteralPath (Join-Path $repoRoot 'sql/01-schema/Final.sql') -Raw -Encoding UTF8
    $prefix = [regex]::new('(?is)\A\s*USE\s+master\s*;?\s*\r?\n\s*GO\s*\r?\n\s*CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*\r?\n\s*GO\s*\r?\n\s*USE\s+FitLifeHubDB\s*;\s*\r?\n\s*GO\s*\r?\n')
    if (-not $prefix.IsMatch($raw)) { throw 'Preamble Final.sql đã đổi; kiểm tra trước khi chạy.' }
    $ddl = $prefix.Replace($raw, '', 1)
    if ($ddl -match '(?i)\bUSE\s|\bCREATE\s+DATABASE\b') { throw 'DDL còn lệnh đổi/tạo CSDL; dừng.' }
    Evidence ('Task8 PT integration; UTC ' + [datetime]::UtcNow.ToString('o'))
    Evidence 'Nguồn: Final.sql và thủ tục/trigger PT thật trong working tree. Dữ liệu tổng hợp, không phải seed chung hoặc benchmark.'
    $master = Connection 'master'
    $master.Open()
    Sql "CREATE DATABASE [$testDb];" $master
    $created = $true
    Sql "ALTER DATABASE [$testDb] SET COMPATIBILITY_LEVEL=160;" $master
    $db = Connection $testDb
    $db.Open()
    Sql 'SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'
    Batches $ddl
    foreach ($file in @('sp-dat-lich-hen-pt.sql', 'sp-huy-lich-hen-pt.sql', 'sp-hoan-thanh-buoi-pt.sql', 'sp-luu-inbody.sql', 'sp-gui-danh-gia-pt.sql', 'task7-truy-van-pt.sql', 'task7-muc-tieu-pt.sql', 'task7-quyen-pt.sql')) {
        Batches (Get-Content -LiteralPath (Join-Path $repoRoot "sql/04-procedure-function/$file") -Raw -Encoding UTF8)
    }
    Batches (Get-Content -LiteralPath (Join-Path $repoRoot 'sql/05-trigger/task7-bao-ve-pt.sql') -Raw -Encoding UTF8)
    Batches (Get-Content -LiteralPath (Join-Path $appRoot 'src/modules/pt/quyen-service-pt.sql') -Raw -Encoding UTF8)
    Sql 'CREATE USER task8_service_probe WITHOUT LOGIN; ALTER ROLE flh_task8_service_pt ADD MEMBER task8_service_probe;'
    $limitedRights = [int](Scalar @'
EXECUTE AS USER=N'task8_service_probe';
SELECT CASE WHEN HAS_PERMS_BY_NAME(N'dbo.sp_HoanThanhBuoiPT',N'OBJECT',N'EXECUTE')=1
             AND HAS_PERMS_BY_NAME(N'dbo.CHI_SO_THE_HINH',N'OBJECT',N'SELECT')=1
             AND HAS_PERMS_BY_NAME(N'dbo.CHI_SO_THE_HINH',N'OBJECT',N'INSERT')=0
             AND HAS_PERMS_BY_NAME(N'dbo.DANG_KY_GOI',N'OBJECT',N'UPDATE')=0
             AND HAS_PERMS_BY_NAME(N'dbo.PT_DANH_TINH_SQL',N'OBJECT',N'SELECT')=0
            THEN 1 ELSE 0 END;
REVERT;
'@)
    if ($limitedRights -ne 1) { throw 'Role service PT chưa có đúng phạm vi quyền cần kiểm tra.' }
    Evidence 'PASS: user WITHOUT LOGIN trong role service có EXECUTE/SELECT cần thiết, không INSERT InBody/UPDATE đăng ký/đọc ánh xạ SID.'
    $version = [string](Scalar "SELECT CONVERT(NVARCHAR(128),SERVERPROPERTY('ProductVersion'));")
    if ($version -notlike '16.*') {
        if (-not $AllowNewerServer -or ([version]$version).Major -lt 17) { throw 'Bộ thử này yêu cầu SQL Server 2022. Dùng -AllowNewerServer để kiểm tra tương thích trên bản mới hơn.' }
        Evidence 'LƯU Ý: chạy kiểm tra tương thích trên bản SQL mới hơn; kết quả không phải bằng chứng chạy SQL Server 2022.'
    }
    Evidence "SQL Server $version; compatibility 160; CSDL GUID riêng; ODBC $OdbcDriver."
    $fixtureJson = [string](Scalar @'
DECLARE @CVPT INT,@CVLT INT,@CN INT,@PTA INT,@PTB INT,@LT INT,
        @HVA INT,@HVB INT,@Goi INT,@HDA INT,@HDB INT,@DKA INT,@DKB INT,@Ca1 INT,@Ca2 INT;
INSERT dbo.CHUC_VU(TenCV) VALUES(N'PT'); SET @CVPT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHUC_VU(TenCV) VALUES(N'LeTan'); SET @CVLT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Fixture Task8 PT',N'CSDL thử cô lập','0908000001'); SET @CN=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'PT A Task8','19900101',N'Nam','0908100001','800000000001',@CVPT,@CN,10000000,'20200101'); SET @PTA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'PT B Task8','19900101',N'Nam','0908100002','800000000002',@CVPT,@CN,10000000,'20200101'); SET @PTB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Lễ tân Task8','19900101',N'Nam','0908100003','800000000003',@CVLT,@CN,10000000,'20200101'); SET @LT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet)
VALUES(@PTA,@CN,'20200101',@LT),(@PTB,@CN,'20200101',@LT),(@LT,@CN,'20200101',@LT);
INSERT dbo.HUAN_LUYEN_VIEN(MaHLV) VALUES(@PTA),(@PTB);
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'Hội viên A Task8','0908200001','810000000001',N'Nam','20000101','20250101',@CN,@LT); SET @HVA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'Hội viên B Task8','0908200002','810000000002',N'Nam','20000101','20250101',@CN,@LT); SET @HVB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,SoBuoiPT,GiaTien)
VALUES(N'Fixture PT12 Task8',N'GoiPT',12,6000000); SET @Goi=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
VALUES('20260101',@HVA,@LT,@CN,N'TaiQuay',N'TienMat',1000000,0); SET @HDA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
VALUES('20260101',@HVB,@LT,@CN,N'TaiQuay',N'TienMat',1000000,0); SET @HDB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES(@HDA,@Goi,1,1000000),(@HDB,@Goi,1,1000000);
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
VALUES(@HVA,@Goi,@HDA,@CN,'20260101','20260101',12,12); SET @DKA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
VALUES(@HVB,@Goi,@HDB,@CN,'20260101','20260101',12,12); SET @DKB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'17-18','17:00','18:00'); SET @Ca1=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'18-19','18:00','19:00'); SET @Ca2=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHINH_SACH_HOA_HONG(MaCN,LoaiGoi,TyLeHoaHong,NgayHieuLuc,MaNV_Duyet)
VALUES(@CN,N'GoiPT',10,'20200101',@LT);
SELECT @HVA AS maHV,@HVB AS maHV2,@PTA AS maHLV,@PTB AS maHLV2,@DKA AS maDK,@DKB AS maDK2,
       @CN AS maCN,@Ca1 AS maCa,@Ca2 AS maCa2,
       CONVERT(CHAR(10),DATEADD(DAY,3,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),23) AS ngayTap,
       CONVERT(CHAR(10),DATEADD(DAY,3,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),23) AS ngayDo
FOR JSON PATH,WITHOUT_ARRAY_WRAPPER;
'@)
    SetTestEnvironment 'MSSQL_DRIVER' 'msnodesqlv8'
    SetTestEnvironment 'MSSQL_SERVER' $ServerInstance
    SetTestEnvironment 'MSSQL_DATABASE' $testDb
    SetTestEnvironment 'MSSQL_TRUSTED_CONNECTION' 'true'
    SetTestEnvironment 'MSSQL_ENCRYPT' 'true'
    SetTestEnvironment 'MSSQL_TRUST_SERVER_CERTIFICATE' 'true'
    SetTestEnvironment 'MSSQL_ODBC_DRIVER' $OdbcDriver
    SetTestEnvironment 'PT_TEST_FIXTURE' $fixtureJson
    Push-Location -LiteralPath $appRoot
    try {
        # Node test chỉ in nhãn/assertion; không in bearer token hoặc connection string.
        $savedPreference = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        & node --test test/sql-integration.test.mjs 2>&1 | ForEach-Object { Evidence ([string]$_) }
        $nodeExit = $LASTEXITCODE
        $ErrorActionPreference = $savedPreference
        if ($nodeExit -ne 0) { throw "Node integration tests thất bại, exit code $nodeExit." }
        if ($CaptureUi) {
            SetTestEnvironment 'PT_EVIDENCE_DIR' ([System.IO.Path]::GetFullPath($EvidenceDirectory))
            $ErrorActionPreference = 'Continue'
            & node test/ui-sql-evidence.mjs 2>&1 | ForEach-Object { Evidence ([string]$_) }
            $uiExit = $LASTEXITCODE
            $ErrorActionPreference = $savedPreference
            if ($uiExit -ne 0) { throw "Kiểm thử giao diện/ảnh SQL thất bại, exit code $uiExit." }
        }
    } finally { Pop-Location }
    Evidence 'PASS: kiểm thử HTTP + SQL thật kết thúc thành công.'
} catch {
    $failure = $_
    Evidence ('FAIL: ' + $_.Exception.Message)
} finally {
    foreach ($name in $savedEnvironment.Keys) {
        [System.Environment]::SetEnvironmentVariable($name, $savedEnvironment[$name], 'Process')
    }
    if ($db) { $db.Dispose() }
    if ($created) {
        try {
            if ($testDb -cnotmatch '^FitLife_Task8_PT_Test_[a-f0-9]{32}$') { throw 'Tên CSDL không thuộc fixture; từ chối xóa.' }
            if ($master.State -ne 'Open') { $master.Open() }
            Sql "ALTER DATABASE [$testDb] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$testDb];" $master
            Evidence 'PASS: đã xóa đúng CSDL GUID do lượt thử tạo; không nạp/sửa CSDL chung.'
        } catch {
            if (-not $failure) { $failure = $_ }
            Evidence ('FAIL: dọn CSDL thử chưa hoàn tất: ' + $_.Exception.Message)
        }
    }
    if ($master) { $master.Dispose() }
    $logDirectory = Split-Path -Parent ([System.IO.Path]::GetFullPath($LogPath))
    $null = New-Item -ItemType Directory -Path $logDirectory -Force
    [System.IO.File]::WriteAllLines([System.IO.Path]::GetFullPath($LogPath), $evidence, [System.Text.UTF8Encoding]::new($false))
}
if ($failure) { throw $failure }
