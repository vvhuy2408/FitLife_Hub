# Run from the private FitLife-Demo bundle, or provide -ThuMucGoi when using this Git copy.
param(
    [string]$ServerInstance='.\MSSQL2022',
    [ValidatePattern('^[A-Za-z][A-Za-z0-9_]{0,100}$')][string]$TenCsdl='FitLifeHub',
    [string]$ThuMucGoi=$PSScriptRoot,
    [ValidateSet('ODBC Driver 17 for SQL Server','ODBC Driver 18 for SQL Server')]
    [string]$OdbcDriver='ODBC Driver 17 for SQL Server',
    [switch]$BoQuaJob
)
$ErrorActionPreference='Stop'
if($ServerInstance -match '[;{}\r\n]'){throw 'Tên server không hợp lệ.'}
$ThuMucGoi=(Resolve-Path -LiteralPath $ThuMucGoi).Path
$backend=Join-Path $ThuMucGoi 'web/backend'
$bak=Join-Path $ThuMucGoi 'FitLifeHub.bak'
$required=@('FitLifeHub.bak','manifest.json','tai-khoan/accounts.json',
    'tai-khoan/TAI_KHOAN_DEMO.txt','web/backend/package.json','web/frontend/package.json')
if(-not $BoQuaJob){$required+=@('sql-job/job-xet-hang-loyalty.sql','sql-job/job-tong-hop-kb5-01h00-vn.sql')}
foreach($file in $required){
    if(-not(Test-Path -LiteralPath (Join-Path $ThuMucGoi $file) -PathType Leaf)){
        throw "Thiếu $file. Giải nén đủ FitLife-Demo.zip; nếu chạy script từ Git, truyền -ThuMucGoi đường-dẫn-gói."
    }
}
foreach($file in @('.env','.local/accounts.json','.local/tai-khoan-demo.txt','.local/tai-khoan-demo.json')){
    if(Test-Path -LiteralPath (Join-Path $backend $file)){
        throw "Backend đã có $file; không ghi đè. Dùng thư mục giải nén mới để thiết lập lại."
    }
}
$manifest=Get-Content (Join-Path $ThuMucGoi 'manifest.json') -Raw -Encoding UTF8|ConvertFrom-Json
if(-not $manifest.files -or $manifest.files.Count -eq 0){throw 'Manifest không có danh sách file.'}
$checked=@{}
foreach($file in $manifest.files){
    $path=[IO.Path]::GetFullPath((Join-Path $ThuMucGoi ([string]$file.path)))
    if(-not $path.StartsWith($ThuMucGoi+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)){
        throw 'Đường dẫn manifest không hợp lệ.'
    }
    if(-not(Test-Path -LiteralPath $path -PathType Leaf) -or
        (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ine $file.sha256){
        throw "File thiếu hoặc sai SHA256: $($file.path). Giải nén lại gói đầy đủ."
    }
    $checked[$file.path.Replace('\','/')]=$true
}
foreach($file in $required){if($file -ne 'manifest.json' -and -not $checked.ContainsKey($file)){throw "Manifest chưa ghi $file."}}
$accountText=Get-Content (Join-Path $ThuMucGoi 'tai-khoan/accounts.json') -Raw -Encoding UTF8
$accounts=ConvertFrom-Json -InputObject $accountText
$names=@{}
if($accounts.Count -eq 0 -or $accounts.Count -gt 100){throw 'File tài khoản không hợp lệ.'}
foreach($a in $accounts){
    if($a.username -cnotmatch '^[a-z0-9][a-z0-9._-]{2,63}$' -or $names.ContainsKey($a.username) -or
        $a.kind -notin @('HoiVien','NhanSu') -or ($a.id -isnot [int] -and $a.id -isnot [long]) -or $a.id -le 0 -or $a.id -gt [int]::MaxValue -or
        $a.passwordHash -cnotmatch '^scrypt\$[a-f0-9]{32}\$[a-f0-9]{128}$'){
        throw 'File tài khoản sai định dạng; không khôi phục.'
    }
    $names[$a.username]=$true
}
$builder=[System.Data.SqlClient.SqlConnectionStringBuilder]::new()
$builder['Data Source']=$ServerInstance;$builder['Initial Catalog']='master'
$builder['Integrated Security']=$true;$builder['Encrypt']=$true;$builder['TrustServerCertificate']=$true
$db=[System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
function Query([string]$text){
    $cmd=$db.CreateCommand();$cmd.CommandText=$text;$cmd.CommandTimeout=300
    $ad=[System.Data.SqlClient.SqlDataAdapter]::new($cmd);$ds=[System.Data.DataSet]::new()
    try{$null=$ad.Fill($ds);return ,$ds}finally{$ad.Dispose();$cmd.Dispose()}
}
function Literal([string]$s){return "N'"+$s.Replace("'","''")+"'"}
$db.Open()
try{
    $instance=(Query "SELECT CONVERT(INT,SERVERPROPERTY('ProductMajorVersion')) Major,CONVERT(INT,SERVERPROPERTY('EngineEdition')) Edition,SERVERPROPERTY('InstanceDefaultDataPath') DataPath,SERVERPROPERTY('InstanceDefaultLogPath') LogPath;").Tables[0].Rows[0]
    if($instance.Major -ne 16){throw 'Chọn đúng instance SQL Server 2022 (major16).'}
    if((Query "SELECT DB_ID(N'$TenCsdl') Id;").Tables[0].Rows[0].Id -isnot [DBNull]){
        throw "DB $TenCsdl đã có; không xóa/ghi đè. Có thể chọn tên khác bằng -TenCsdl."
    }
    $installJobs=(-not $BoQuaJob -and $instance.Edition -ne 4)
    if($installJobs){
        $db.ChangeDatabase('msdb')
        $canJobs=(Query "SELECT CASE WHEN IS_SRVROLEMEMBER('sysadmin')=1 OR IS_MEMBER('SQLAgentUserRole')=1 OR IS_MEMBER('SQLAgentReaderRole')=1 OR IS_MEMBER('SQLAgentOperatorRole')=1 THEN 1 ELSE 0 END Allowed;").Tables[0].Rows[0].Allowed
        $db.ChangeDatabase('master')
        if($canJobs -ne 1){throw 'Thiếu quyền tạo job. Dùng tài khoản có quyền hoặc thêm -BoQuaJob để chỉ dựng DB/web.'}
    }
    $bakLiteral=Literal $bak
    $null=Query "RESTORE VERIFYONLY FROM DISK=$bakLiteral WITH CHECKSUM;"
    $files=(Query "RESTORE FILELISTONLY FROM DISK=$bakLiteral;").Tables[0]
    $moves=@();$n=0
    foreach($f in $files.Rows){
        $n++
        if($f.Type -eq 'D'){$path=Join-Path ([string]$instance.DataPath) ($TenCsdl+"_data$n.mdf")}
        elseif($f.Type -eq 'L'){$path=Join-Path ([string]$instance.LogPath) ($TenCsdl+"_log$n.ldf")}
        else{throw 'Loại file backup không được hỗ trợ.'}
        $moves+='MOVE '+(Literal $f.LogicalName)+' TO '+(Literal $path)
    }
    $null=Query ("RESTORE DATABASE [$TenCsdl] FROM DISK=$bakLiteral WITH CHECKSUM,RECOVERY,"+($moves -join ','))
    $db.ChangeDatabase($TenCsdl)
    if(-not $manifest.database_expected){throw 'Manifest thiếu số dòng dữ liệu lớn để đối chiếu.'}
    foreach($expected in $manifest.database_expected){
        if($expected.schema -cnotmatch '^[A-Za-z_][A-Za-z0-9_]*$' -or
           $expected.table -cnotmatch '^[A-Za-z_][A-Za-z0-9_]*$' -or [long]$expected.rows -lt 0){
            throw 'Danh sách bảng trong manifest không hợp lệ.'
        }
        $count=(Query "SELECT COUNT_BIG(*) N FROM [$($expected.schema)].[$($expected.table)];").Tables[0].Rows[0].N
        if([long]$count -ne [long]$expected.rows){throw "Số dòng sau restore không khớp bảng $($expected.schema).$($expected.table)."}
    }
    $check=Query "DBCC CHECKDB(N'$TenCsdl') WITH NO_INFOMSGS; DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS,NO_INFOMSGS;"
    foreach($table in $check.Tables){if($table.Rows.Count){throw 'CHECKDB/CHECKCONSTRAINTS có kết quả cần kiểm tra.'}}
    foreach($a in $accounts){
        $id=[int]$a.id
        if($a.kind -eq 'HoiVien'){$text="SELECT COUNT(*) N FROM dbo.HOI_VIEN WHERE MaHV=$id;"}
        else{$text="SELECT COUNT(*) N FROM dbo.NHAN_SU WHERE MaNV=$id;"}
        if((Query $text).Tables[0].Rows[0].N -ne 1){throw "Mã tài khoản $($a.username) không khớp DB đã restore."}
    }
    if($installJobs){
        foreach($f in @('job-xet-hang-loyalty.sql','job-tong-hop-kb5-01h00-vn.sql')){
            $text=Get-Content (Join-Path $ThuMucGoi "sql-job/$f") -Raw -Encoding UTF8
            foreach($batch in [regex]::Split($text,'(?im)^[ \t]*GO[ \t]*\r?$')){if($batch.Trim()){$null=Query $batch}}
        }
    }
    $local=Join-Path $backend '.local'
    if(-not(Test-Path -LiteralPath $local)){$null=New-Item -ItemType Directory -Path $local}
    Copy-Item -LiteralPath (Join-Path $ThuMucGoi 'tai-khoan/accounts.json') -Destination (Join-Path $local 'accounts.json')
    Copy-Item -LiteralPath (Join-Path $ThuMucGoi 'tai-khoan/TAI_KHOAN_DEMO.txt') -Destination (Join-Path $local 'tai-khoan-demo.txt')
    $credentialJson=Join-Path $ThuMucGoi 'tai-khoan/tai-khoan-demo.json'
    if(Test-Path -LiteralPath $credentialJson){Copy-Item -LiteralPath $credentialJson -Destination (Join-Path $local 'tai-khoan-demo.json')}
    $envText=@"
MSSQL_DRIVER=msnodesqlv8
MSSQL_SERVER=$ServerInstance
MSSQL_DATABASE=$TenCsdl
MSSQL_TRUSTED_CONNECTION=true
MSSQL_ODBC_DRIVER=$OdbcDriver
MSSQL_ENCRYPT=true
MSSQL_TRUST_SERVER_CERTIFICATE=true
AUTH_ORIGIN=http://127.0.0.1:5173
AUTH_SESSION_MINUTES=120
AUTH_SECURE_COOKIE=false
AUTH_DEMO_MAIL=false
PORT=3000
"@
    [IO.File]::WriteAllText((Join-Path $backend '.env'),$envText,[Text.UTF8Encoding]::new($false))
    Write-Output "PASS: đã khôi phục $ServerInstance / $TenCsdl và cấu hình web."
    if(-not $installJobs){Write-Output 'Bỏ qua job SQL Agent; DB/web vẫn đã được cấu hình.'}
    Write-Output 'Xem HUONG_DAN.md để chạy web. Script không cài thư viện, bật dịch vụ hoặc khởi động web.'
}finally{$db.Dispose()}
