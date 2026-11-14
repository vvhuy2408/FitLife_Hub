<#
Task 1 smoke tests. Run from PowerShell with permission to CREATE/DROP DATABASE:
    ./scripts/test-schema-hoi-vien.ps1 -ServerInstance localhost
Creates a uniquely named disposable DB at compatibility level 160, then drops it.
External modules are PK-only TEST STUBS, not the team's implementation.
Never loads data into an existing project DB. No credentials are stored.
#>
param([string]$ServerInstance = 'localhost')

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$testDbName = 'FitLife_Task1_Test_' + [guid]::NewGuid().ToString('N')
$connectionString = "Server=$ServerInstance;Database=master;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5"
$master = [System.Data.SqlClient.SqlConnection]::new($connectionString)
$db = $null
$created = $false
$script:passed = 0

function Invoke-Sql($connection, [string]$sql) {
    $command = $connection.CreateCommand()
    try {
        $command.CommandTimeout = 30
        $command.CommandText = $sql
        $null = $command.ExecuteNonQuery()
    } finally { $command.Dispose() }
}

function Get-Scalar($connection, [string]$sql) {
    $command = $connection.CreateCommand()
    try {
        $command.CommandText = $sql
        return $command.ExecuteScalar()
    } finally { $command.Dispose() }
}

function Invoke-SchemaFile([string]$relativePath) {
    $sql = Get-Content -LiteralPath (Join-Path $repoRoot $relativePath) -Raw -Encoding utf8
    foreach ($batch in [regex]::Split($sql, '(?im)^\s*GO\s*\r?$')) {
        if ($batch.Trim()) { Invoke-Sql $db $batch }
    }
}

function Test-Case([string]$name, [string]$sql, [int]$expectedError = 0, [string]$objectName = '') {
    $transaction = $db.BeginTransaction()
    $command = $db.CreateCommand()
    $command.Transaction = $transaction
    $command.CommandText = $sql
    $actualError = 0
    $errorText = ''
    try {
        try { $null = $command.ExecuteNonQuery() }
        catch [System.Data.SqlClient.SqlException] {
            $actualError = $_.Exception.Number
            $errorText = $_.Exception.Message
        }
        if ($actualError -ne $expectedError) {
            throw "$name : expected SQL error $expectedError, got $actualError. $errorText"
        }
        if ($objectName -and -not $errorText.Contains($objectName)) {
            throw "$name : expected constraint/index $objectName. $errorText"
        }
        $script:passed++
        Write-Output "PASS $name"
    } finally {
        $transaction.Rollback()
        $transaction.Dispose()
        $command.Dispose()
    }
}

try {
    $master.Open()
    Write-Output ('Engine: ' + (Get-Scalar $master "SELECT CONVERT(varchar(30),SERVERPROPERTY('ProductVersion'))"))
    Invoke-Sql $master "CREATE DATABASE [$testDbName]"
    $created = $true
    Invoke-Sql $master "ALTER DATABASE [$testDbName] SET COMPATIBILITY_LEVEL = 160"
    $builder = [System.Data.SqlClient.SqlConnectionStringBuilder]::new($connectionString)
    $builder['Initial Catalog'] = $testDbName
    $db = [System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
    $db.Open()

    Invoke-SchemaFile 'sql/01-schema/tables-hoi-vien.sql'
    if ((Get-Scalar $db 'SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0') -ne 9) {
        throw 'Expected exactly 9 Huy tables before adding test stubs.'
    }
    # FK file must fail clearly BEFORE any FK is installed if dependencies are missing.
    try {
        Invoke-SchemaFile 'sql/01-schema/foreign-keys-hoi-vien.sql'
        throw 'Expected missing-dependency error 51002.'
    } catch [System.Data.SqlClient.SqlException] {
        if ($_.Exception.Number -ne 51002) { throw }
    }
    if ((Get-Scalar $db 'SELECT COUNT(*) FROM sys.foreign_keys') -ne 0) {
        throw 'Partial FK installation after missing-dependency failure.'
    }
    Write-Output 'PASS missing FK dependencies leave zero partial FKs'

    Invoke-Sql $db @'
CREATE TABLE dbo.CHI_NHANH (MaCN INT NOT NULL PRIMARY KEY);
CREATE TABLE dbo.NHAN_SU (MaNV INT NOT NULL PRIMARY KEY);
CREATE TABLE dbo.THIET_BI (MaThietBi INT NOT NULL PRIMARY KEY);
CREATE TABLE dbo.HOA_DON (MaHD INT NOT NULL PRIMARY KEY);
CREATE TABLE dbo.CA_DAY (MaCa INT NOT NULL PRIMARY KEY);
INSERT dbo.CHI_NHANH VALUES (1), (2);
INSERT dbo.NHAN_SU VALUES (1), (2), (3);
INSERT dbo.THIET_BI VALUES (1);
INSERT dbo.HOA_DON VALUES (1), (2), (3), (4), (5), (6);
INSERT dbo.CHUYEN_MON (TenChuyenMon, LoaiChuyenMon) VALUES (N'Massage thu gian', N'Spa');
INSERT dbo.CA_DAY VALUES (1), (2);
'@
    Invoke-SchemaFile 'sql/01-schema/foreign-keys-hoi-vien.sql'
    if ((Get-Scalar $db 'SELECT COUNT(*) FROM sys.foreign_keys WHERE is_disabled = 0 AND is_not_trusted = 0') -ne 19) {
        throw 'Expected 19 enabled and trusted FKs.'
    }
    if ((Get-Scalar $db 'SELECT COUNT(*) FROM sys.check_constraints WHERE is_disabled = 0 AND is_not_trusted = 0') -ne 12) {
        throw 'Expected 12 enabled and trusted CHECK constraints.'
    }
    if ((Get-Scalar $db 'SELECT COUNT(*) FROM sys.indexes WHERE is_unique = 1 AND has_filter = 1') -ne 4) {
        throw 'Expected 4 unique filtered indexes.'
    }
    Write-Output 'PASS 9 tables, 19 trusted FKs, 12 CHECKs, 4 unique filtered indexes'
    # Deliberate reruns must fail, preserve existing objects, and leave no open transaction.
    foreach ($file in @('tables-hoi-vien.sql', 'foreign-keys-hoi-vien.sql')) {
        $failed = $false
        try { Invoke-SchemaFile "sql/01-schema/$file" }
        catch [System.Data.SqlClient.SqlException] { $failed = $true }
        if (-not $failed -or (Get-Scalar $db 'SELECT @@TRANCOUNT') -ne 0) {
            throw "Unexpected rerun behavior: $file"
        }
    }
    Write-Output 'PASS reruns fail without leaving open transactions'

    Invoke-Sql $db @'
SET XACT_ABORT OFF;
INSERT dbo.HOI_VIEN (HoTen,SDT,Email,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES (N'Hoi vien 1','0900000001','hv1@example.test','000000000001',N'Nam','20000101','20261105',1,1),
       (N'Hoi vien 2','0900000002',NULL,'000000000002',N'Nu','20000101','20261105',1,1);
INSERT dbo.GOI_DICH_VU (TenGoi,LoaiGoi,ThoiHanThang,SoBuoiPT,GiaTien)
VALUES (N'Tron goi',N'TronGoi',1,NULL,1000000), (N'PT',N'GoiPT',NULL,12,2400000),
       (N'Spa',N'VeSpaLe',NULL,NULL,300000);
INSERT dbo.KY_THUAT_VIEN (MaKTV) VALUES (2), (3);
INSERT dbo.KTV_CHUYEN_MON VALUES (2,1);
INSERT dbo.THE_HOI_VIEN (MaHV,MaQR) VALUES (1,'QR-1');
INSERT dbo.LICH_HEN_SPA (MaHV,MaKTV,MaCN,MaCa,MaHD,NgayHen,MaChuyenMon)
VALUES (1,2,1,1,1,'20261110',1);
'@

    $memberInsert = "INSERT dbo.HOI_VIEN (HoTen,SDT,Email,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV) VALUES "
    Test-Case 'two NULL emails allowed' ($memberInsert + "(N'A','0900000003',NULL,'000000000003',N'Khac','20000101','20261105',1,1)")
    Test-Case 'duplicate email rejected' ($memberInsert + "(N'A','0900000003','hv1@example.test','000000000003',N'Nam','20000101','20261105',1,1)") 2601 'UQ_HOI_VIEN_Email'
    Test-Case 'duplicate phone rejected' ($memberInsert + "(N'A','0900000001',NULL,'000000000003',N'Nam','20000101','20261105',1,1)") 2627 'UQ_HOI_VIEN_SDT'
    Test-Case 'duplicate CCCD rejected' ($memberInsert + "(N'A','0900000003',NULL,'000000000001',N'Nam','20000101','20261105',1,1)") 2627 'UQ_HOI_VIEN_CCCD'
    Test-Case 'gender domain' "UPDATE dbo.HOI_VIEN SET GioiTinh=N'Invalid' WHERE MaHV=1" 547 'CK_HOI_VIEN_GioiTinh'
    Test-Case 'age exactly 16 at Vietnam midnight' ($memberInsert + "(N'A','0900000003',NULL,'000000000003',N'Nam','20101106','2026-11-05T17:00:00',1,1)")
    Test-Case 'age one second before Vietnam birthday' ($memberInsert + "(N'A','0900000003',NULL,'000000000003',N'Nam','20101106','2026-11-05T16:59:59',1,1)") 547 'CK_HOI_VIEN_Du16Tuoi'
    Test-Case 'leap birthday too early' ($memberInsert + "(N'A','0900000003',NULL,'000000000003',N'Nam','20080229','2024-02-28T00:00:00',1,1)") 547 'CK_HOI_VIEN_Du16Tuoi'
    Test-Case 'leap birthday exactly 16' ($memberInsert + "(N'A','0900000003',NULL,'000000000003',N'Nam','20080229','2024-02-29T00:00:00',1,1)")
    Test-Case 'one active card per member' "INSERT dbo.THE_HOI_VIEN(MaHV,MaQR) VALUES(1,'QR-2')" 2601 'UQ_THE_HOI_VIEN_MaHV_DangHoatDong'
    Test-Case 'multiple locked cards allowed' "INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,TrangThai) VALUES(1,'QR-2',N'Khoa'),(1,'QR-3',N'Khoa')"
    Test-Case 'card can be replaced after locking old card' "UPDATE dbo.THE_HOI_VIEN SET TrangThai=N'Khoa' WHERE MaHV=1; INSERT dbo.THE_HOI_VIEN(MaHV,MaQR) VALUES(1,'QR-2')"
    Test-Case 'QR unique across locked cards' "INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,TrangThai) VALUES(2,'QR-1',N'Khoa')" 2627 'UQ_THE_HOI_VIEN_MaQR'
    Test-Case 'card status domain' "UPDATE dbo.THE_HOI_VIEN SET TrangThai=N'Invalid' WHERE MaHV=1" 547 'CK_THE_HOI_VIEN_TrangThai'
    Test-Case 'package price positive' 'UPDATE dbo.GOI_DICH_VU SET GiaTien=0 WHERE MaGoi=1' 547 'CK_GOI_DICH_VU_GiaTien'
    Test-Case 'package type domain' "UPDATE dbo.GOI_DICH_VU SET LoaiGoi=N'Invalid' WHERE MaGoi=1" 547
    Test-Case 'TronGoi missing months rejected' 'UPDATE dbo.GOI_DICH_VU SET ThoiHanThang=NULL WHERE MaGoi=1' 547 'CK_GOI_DICH_VU_ThoiHan_SoBuoi'
    Test-Case 'TronGoi invalid months rejected' 'UPDATE dbo.GOI_DICH_VU SET ThoiHanThang=2 WHERE MaGoi=1' 547 'CK_GOI_DICH_VU_ThoiHan_SoBuoi'
    Test-Case 'PT missing sessions rejected' 'UPDATE dbo.GOI_DICH_VU SET SoBuoiPT=NULL WHERE MaGoi=2' 547 'CK_GOI_DICH_VU_ThoiHan_SoBuoi'
    Test-Case 'PT invalid sessions rejected' 'UPDATE dbo.GOI_DICH_VU SET SoBuoiPT=13 WHERE MaGoi=2' 547 'CK_GOI_DICH_VU_ThoiHan_SoBuoi'
    Test-Case 'Spa cannot have months' 'UPDATE dbo.GOI_DICH_VU SET ThoiHanThang=1 WHERE MaGoi=3' 547 'CK_GOI_DICH_VU_ThoiHan_SoBuoi'
    $registration = 'INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayBatDau,NgayHetHan,SoBuoiTong,SoBuoiConLai) VALUES'
    Test-Case 'valid TronGoi registration' ($registration + "(1,1,2,NULL,'20261106','20261206',NULL,NULL)")
    Test-Case 'valid PT with zero remaining sessions' ($registration + "(1,2,2,1,'20261106',NULL,12,0)")
    Test-Case 'negative remaining sessions' ($registration + "(1,2,2,1,'20261106',NULL,12,-1)") 547 'CK_DANG_KY_GOI_MauQuyenLoi'
    Test-Case 'remaining exceeds total' ($registration + "(1,2,2,1,'20261106',NULL,12,13)") 547 'CK_DANG_KY_GOI_MauQuyenLoi'
    Test-Case 'PT missing remaining sessions' ($registration + "(1,2,2,1,'20261106',NULL,12,NULL)") 547 'CK_DANG_KY_GOI_MauQuyenLoi'
    Test-Case 'PT missing branch' ($registration + "(1,2,2,NULL,'20261106',NULL,12,12)") 547 'CK_DANG_KY_GOI_MauQuyenLoi'
    Test-Case 'all rights NULL rejected' ($registration + "(1,1,2,NULL,'20261106',NULL,NULL,NULL)") 547 'CK_DANG_KY_GOI_MauQuyenLoi'
    Test-Case 'expiry before start rejected' ($registration + "(1,1,2,NULL,'20261106','20261105',NULL,NULL)") 547 'CK_DANG_KY_GOI_NgayHetHan'
    Test-Case 'registration status domain' ($registration + "(1,1,2,NULL,'20261106','20261206',NULL,NULL); UPDATE dbo.DANG_KY_GOI SET TrangThai=N'Invalid'") 547 'CK_DANG_KY_GOI_TrangThai'
    Test-Case 'duplicate composite specialty key rejected' 'INSERT dbo.KTV_CHUYEN_MON VALUES(2,1)' 2627 'PK_KTV_CHUYEN_MON'
    $spa = 'INSERT dbo.LICH_HEN_SPA(MaHV,MaKTV,MaCN,MaCa,MaHD,NgayHen,MaChuyenMon) VALUES'
    Test-Case 'Spa requires valid service FK' ($spa + "(2,2,1,2,2,'20261110',999)") 547 'FK_LICH_HEN_SPA_CHUYEN_MON_MaChuyenMon'
    Test-Case 'Spa KTV overlap rejected' ($spa + "(2,2,1,1,2,'20261110',1)") 2601 'UQ_LICH_HEN_SPA_MaKTV_NgayHen_MaCa'
    Test-Case 'Spa ticket reuse rejected' ($spa + "(1,3,1,2,1,'20261111',1)") 2601 'UQ_LICH_HEN_SPA_MaHD'
    Test-Case 'completed Spa still consumes ticket' ("UPDATE dbo.LICH_HEN_SPA SET TrangThai=N'DaHoanThanh'; " + $spa + "(1,3,1,2,1,'20261111',1)") 2601 'UQ_LICH_HEN_SPA_MaHD'
    Test-Case 'completed Spa still occupies slot' ("UPDATE dbo.LICH_HEN_SPA SET TrangThai=N'DaHoanThanh'; " + $spa + "(2,2,1,1,2,'20261110',1)") 2601 'UQ_LICH_HEN_SPA_MaKTV_NgayHen_MaCa'
    Test-Case 'cancel frees both ticket and slot' ("UPDATE dbo.LICH_HEN_SPA SET TrangThai=N'DaHuy',ThoiDiemHuy='20261106'; " + $spa + "(1,2,1,1,1,'20261110',1)")
    Test-Case 'cancel requires timestamp' "UPDATE dbo.LICH_HEN_SPA SET TrangThai=N'DaHuy'" 547 'CK_LICH_HEN_SPA_ThoiDiemHuy'
    Test-Case 'active Spa cannot carry cancellation timestamp' "UPDATE dbo.LICH_HEN_SPA SET ThoiDiemHuy='20261106'" 547 'CK_LICH_HEN_SPA_ThoiDiemHuy'
    Test-Case 'Spa status domain' "UPDATE dbo.LICH_HEN_SPA SET TrangThai=N'HoanThanh'" 547 'CK_LICH_HEN_SPA_TrangThai'
    Test-Case 'multiple check-ins per day allowed' "INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi) VALUES(1,1,1),(1,1,1)"
    Test-Case 'required member name' 'UPDATE dbo.HOI_VIEN SET HoTen=NULL WHERE MaHV=1' 515
    Test-Case 'KTV defaults to DangLamViec' "INSERT dbo.KY_THUAT_VIEN(MaKTV) VALUES(1); IF NOT EXISTS(SELECT 1 FROM dbo.KY_THUAT_VIEN WHERE MaKTV=1 AND TrangThai=N'DangLamViec') THROW 51010,N'Wrong KTV default',1;"
    Test-Case 'KTV DaNghiViec accepted and history retained' "UPDATE dbo.KY_THUAT_VIEN SET TrangThai=N'DaNghiViec' WHERE MaKTV=2; IF NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA WHERE MaKTV=2) THROW 51011,N'Missing Spa history',1;"
    Test-Case 'KTV invalid status rejected' "UPDATE dbo.KY_THUAT_VIEN SET TrangThai=N'TamNghi' WHERE MaKTV=3" 547 'CK_KY_THUAT_VIEN_TrangThai'
    Test-Case 'KTV NULL status rejected' 'UPDATE dbo.KY_THUAT_VIEN SET TrangThai=NULL WHERE MaKTV=3' 515

    # Check EVERY FK with an orphan value. All other columns remain valid.
    $fkCommand = $db.CreateCommand()
    $fkCommand.CommandText = @'
SELECT fk.name, OBJECT_NAME(fk.parent_object_id) AS TableName,
       COL_NAME(fkc.parent_object_id,fkc.parent_column_id) AS ColumnName
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fk.object_id=fkc.constraint_object_id
ORDER BY fk.name;
'@
    $fkRows = [System.Data.DataTable]::new()
    $adapter = [System.Data.SqlClient.SqlDataAdapter]::new($fkCommand)
    $null = $adapter.Fill($fkRows)
    $adapter.Dispose()
    $fkCommand.Dispose()
    foreach ($row in $fkRows.Rows) {
        $prepare = ''
        $rowFilter = ''
        if ($row.TableName -eq 'DANG_KY_GOI') {
            $prepare = $registration + "(1,2,2,1,'20261106',NULL,12,12); "
        } elseif ($row.TableName -eq 'LICH_SU_CHECKIN') {
            $prepare = 'INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi) VALUES(1,1,1); '
        } elseif ($row.TableName -eq 'KY_THUAT_VIEN') {
            # KTV 3 has no child rows, so its own FK is the one being tested.
            $rowFilter = ' WHERE MaKTV=3'
        }
        Test-Case $row.name ($prepare + "UPDATE dbo.[$($row.TableName)] SET [$($row.ColumnName)]=999999$rowFilter;") 547 $row.name
    }
    Write-Output "SUCCESS: $script:passed data cases plus schema/dependency/rerun checks."
    Write-Output 'LIMIT: external tables are test stubs; no procedure/trigger, concurrency or performance tests.'
} finally {
    if ($db) { $db.Dispose() }
    if ($created -and $master.State -eq 'Open') {
        # Only the DB created by this invocation can reach this cleanup block.
        [System.Data.SqlClient.SqlConnection]::ClearAllPools()
        Invoke-Sql $master "DROP DATABASE [$testDbName]"
        Write-Output 'Disposed isolated test database.'
    }
    $master.Dispose()
}
