param([string]$ServerInstance='.\MSSQL2022')
$ErrorActionPreference='Stop'
$testDb='FitLife_InstallTest_'+[guid]::NewGuid().ToString('N')
$builder=[System.Data.SqlClient.SqlConnectionStringBuilder]::new()
$builder['Data Source']=$ServerInstance;$builder['Initial Catalog']='master';$builder['Integrated Security']=$true
$builder['Encrypt']=$true;$builder['TrustServerCertificate']=$true;$builder['Pooling']=$false
$master=[System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
$owned=$false
function Scalar([string]$sql) {$c=$master.CreateCommand();$c.CommandText=$sql;try{$value=$c.ExecuteScalar();if($value -is [DBNull]){return $null};return $value}finally{$c.Dispose()}}
try {
    $master.Open()
    if (Scalar "SELECT DB_ID(N'$testDb');") { throw 'Test database already exists.' }
    $owned=$true
    & (Join-Path $PSScriptRoot 'cai-dat.ps1') -ServerInstance $ServerInstance -TenCsdl $testDb -ChayThu
    $verification=@'
IF (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0)<43 THROW 61099,'Missing tables',1;
IF OBJECT_ID(N'dbo.sp_TraCuuChuyenMonKtvSpa',N'P') IS NULL OR OBJECT_ID(N'dbo.sp_CapNhatChuyenMonKtvSpa',N'P') IS NULL THROW 61099,'Missing CN18 Spa procedures',1;
CREATE ROLE fitlife_huy_api;
CREATE USER legacy_member_service WITHOUT LOGIN;
ALTER ROLE fitlife_huy_api ADD MEMBER legacy_member_service;
'@
    & sqlcmd -S $ServerInstance -E -C -I -b -d $testDb -Q $verification
    if ($LASTEXITCODE) { throw 'Schema verification failed.' }
    & sqlcmd -S $ServerInstance -E -C -I -f 65001 -b -d master -v "TenCsdl=$testDb" -i (Join-Path $PSScriptRoot '05-phan-quyen.sql')
    if ($LASTEXITCODE) { throw 'Permission reinstall failed.' }
    $permission=@'
EXECUTE AS USER=N'legacy_member_service';
IF IS_ROLEMEMBER(N'fitlife_member_api')<>1 OR HAS_PERMS_BY_NAME(N'dbo.LICH_SU_CHECKIN',N'OBJECT',N'SELECT')<>1 OR HAS_PERMS_BY_NAME(N'dbo.sp_KiemTraCheckIn',N'OBJECT',N'EXECUTE')<>1 OR HAS_PERMS_BY_NAME(N'dbo.LICH_SU_CHECKIN',N'OBJECT',N'INSERT')<>0 THROW 61099,'Legacy role compatibility failed',1;
REVERT;
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
PRINT 'PASS schema, CN18 procedures and service permissions';
'@
    & sqlcmd -S $ServerInstance -E -C -I -b -d $testDb -Q $permission
    if ($LASTEXITCODE) { throw 'Permission verification failed.' }
    Write-Output 'PASS installation on a new database'
} finally {
    if ($owned -and $master.State -eq 'Open' -and (Scalar "SELECT DB_ID(N'$testDb');")) {
        if ($testDb -cnotmatch '^FitLife_InstallTest_[a-f0-9]{32}$') { throw 'Invalid test cleanup target.' }
        $c=$master.CreateCommand();$c.CommandText='SELECT DISTINCT j.job_id,j.name FROM msdb.dbo.sysjobs j JOIN msdb.dbo.sysjobsteps s ON s.job_id=j.job_id WHERE s.database_name=@db;'
        $null=$c.Parameters.AddWithValue('@db',$testDb);$a=[System.Data.SqlClient.SqlDataAdapter]::new($c);$jobs=[System.Data.DataTable]::new();$null=$a.Fill($jobs);$a.Dispose();$c.Dispose()
        foreach($job in $jobs.Rows) {
            if(-not $job.name.EndsWith($testDb)){throw 'Unexpected job ownership; refusing cleanup.'}
            $c=$master.CreateCommand();$c.CommandText='EXEC msdb.dbo.sp_delete_job @job_id=@id,@delete_unused_schedule=1;';$null=$c.Parameters.AddWithValue('@id',[guid]$job.job_id);try{$null=$c.ExecuteNonQuery()}finally{$c.Dispose()}
        }
        $null=Scalar "ALTER DATABASE [$testDb] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$testDb];"
        Write-Output "CLEANED $testDb"
    }
    $master.Dispose()
}
