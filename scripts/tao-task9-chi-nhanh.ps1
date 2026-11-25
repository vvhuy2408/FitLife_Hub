﻿<#
====================================================================================================
    DỰ ÁN: FITLIFE HUB - HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP
    Phân hệ: Phân hệ 4 - Cơ cấu Chi nhánh, Nhân sự và Báo cáo (Châu Phụng Mỹ - MSSV: 24127453)
    Task: Task 9 - Runner tự động hóa sinh và đối soát dữ liệu chi nhánh, điều chuyển & hoa hồng
    File: scripts/tao-task9-chi-nhanh.ps1
    Môi trường: Windows PowerShell 5.1 / PowerShell 7, SQL Server 2022 (compatibility level 160)
====================================================================================================
#>
param(
    [ValidateSet('ThuNho', 'BoLon')][string]$CheDo = 'ThuNho',
    [string]$ServerInstance = 'localhost',
    [string]$TenCsdl = '',
    [string]$OutputDirectory = '',
    [switch]$GiuCsdlThu
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$taskRoot = Join-Path $repo 'data-gen/task9-chi-nhanh'
$created = $false
$db = $null
$master = $null
$evidence = [System.Collections.Generic.List[string]]::new()
$report = [ordered]@{
    PhienBan = 'task9-chi-nhanh-v1'
    TacGia = 'Chau Phung My - 24127453'
    CheDo = $CheDo
    BatDauUTC = [datetime]::UtcNow.ToString('o')
    TrangThai = 'DangChay'
}

function Note([string]$line) {
    $evidence.Add($line)
    Write-Host $line
}

function Connection([string]$catalog) {
    $b = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $b['Data Source'] = $ServerInstance
    $b['Initial Catalog'] = $catalog
    $b['Integrated Security'] = $true
    $b['Encrypt'] = $true
    $b['TrustServerCertificate'] = $true
    $b['Connect Timeout'] = 10
    $b['Pooling'] = $false
    return [System.Data.SqlClient.SqlConnection]::new($b.ConnectionString)
}

function Sql([string]$text, $connection = $db) {
    $c = $connection.CreateCommand()
    $c.CommandText = $text
    $c.CommandTimeout = 1800
    try {
        $null = $c.ExecuteNonQuery()
    }
    finally {
        $c.Dispose()
    }
}

function Batches([string]$text, $connection = $db) {
    foreach ($batch in [regex]::Split($text, '(?im)^\s*GO\s*\r?$')) {
        $trimmed = $batch.Trim()
        if ($trimmed) { Sql $trimmed $connection }
    }
}

function ReadRepo([string]$path) {
    Get-Content -LiteralPath (Join-Path $repo $path) -Raw -Encoding UTF8
}

function ContentHash([string]$path) {
    $body = [System.IO.File]::ReadAllText((Join-Path $repo $path), [System.Text.UTF8Encoding]::new($false, $true)).Replace("`r`n", "`n")
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        return ([BitConverter]::ToString($sha.ComputeHash([System.Text.UTF8Encoding]::new($false).GetBytes($body))) -replace '-', '')
    }
    finally {
        $sha.Dispose()
    }
}

function JsonFile([string]$name, $value) {
    [System.IO.File]::WriteAllText((Join-Path $OutputDirectory $name), ($value | ConvertTo-Json -Depth 12), [System.Text.UTF8Encoding]::new($false))
}

# 1. Khởi tạo đường dẫn và thư mục xuất kết quả
if (-not $OutputDirectory) {
    $OutputDirectory = Join-Path $repo ('data-gen/output/task9-chi-nhanh/' + $CheDo.ToLowerInvariant())
}
$OutputDirectory = [System.IO.Path]::GetFullPath($OutputDirectory)
$null = New-Item -ItemType Directory -Path $OutputDirectory -Force

if (-not $TenCsdl) {
    $TenCsdl = 'FitLife_Task9_ChiNhanh_' + $CheDo + '_' + [guid]::NewGuid().ToString('N')
    $created = $true
}

$report['TenCsdl'] = $TenCsdl
$report['ServerInstance'] = $ServerInstance
$report['OutputDirectory'] = $OutputDirectory

Note "================================================================================"
Note "  BẮT ĐẦU RUNNER TASK 9: CHI NHÁNH, ĐIỀU CHUYỂN & HOA HỒNG (CHÂU PHỤNG MỸ)"
Note "  Chế độ: $CheDo | CSDL: $TenCsdl | Server: $ServerInstance"
Note "================================================================================"

try {
    # 2. Tạo CSDL thử nghiệm
    $master = Connection 'master'
    $master.Open()
    Note "--> 1. Đang tạo CSDL thử nghiệm: $TenCsdl..."
    Sql "IF DB_ID(N'$TenCsdl') IS NOT NULL THROW 58910, N'Database đã tồn tại.', 1;" $master
    Sql "CREATE DATABASE [$TenCsdl];" $master
    Sql "ALTER DATABASE [$TenCsdl] SET COMPATIBILITY_LEVEL = 160;" $master

    # 3. Kết nối CSDL mới và cài đặt DDL
    $db = Connection $TenCsdl
    $db.Open()

    Note "--> 2. Cài đặt lược đồ dữ liệu từ Final.sql..."
    $schemaSql = ReadRepo 'sql/01-schema/Final.sql'
    $schemaClean = [regex]::Replace($schemaSql, '(?im)^use master[\s\S]*?USE FitLifeHubDB;\s*GO', '')
    $schemaClean = [regex]::Replace($schemaClean, '(?im)^\s*USE\s+FitLifeHubDB\s*;?\s*GO', '')
    Batches $schemaClean $db

    Note "--> 3. Cài đặt các Stored Procedure & Trigger phân hệ..."
    $spFiles = @(
        'sql/04-procedure-function/sp-dieu-chuyen-nhan-su.sql',
        'sql/04-procedure-function/sp-tinh-hoa-hong-thang.sql',
        'sql/04-procedure-function/sp-cap-nhat-bang-tong-hop-kb5.sql',
        'sql/04-procedure-function/sp-bao-cao-lap-day-va-doanh-thu-chi-nhanh.sql',
        'sql/04-procedure-function/sp-bao-cao-doanh-thu-12-chi-nhanh-6-thang.sql',
        'sql/05-trigger/trg-chinh-sach-hoa-hong-check-overlap.sql',
        'sql/05-trigger/trg-lich-su-dieu-chuyen-check-overlap.sql'
    )
    foreach ($sp in $spFiles) {
        $spSql = (ReadRepo $sp) -replace '(?im)^\s*USE\s+FitLifeHubDB\s*;?\s*GO', ''
        Batches $spSql $db
    }

    # 4. Nạp cấu hình chế độ chạy
    Note "--> 4. Thiết lập cấu hình chế độ $CheDo..."
    Sql "CREATE TABLE #Task9ChiNhanhConfig (CheDo NVARCHAR(20) NOT NULL);" $db
    Sql "INSERT INTO #Task9ChiNhanhConfig (CheDo) VALUES (N'$CheDo');" $db

    # 5. Sinh dữ liệu chi nhánh, nhân sự, điều chuyển và chính sách
    Note "--> 5. Sinh dữ liệu chi nhánh, điều chuyển và hoa hồng..."
    $sinhSql = (ReadRepo 'data-gen/task9-chi-nhanh/sinh-chi-nhanh.sql') -replace '(?im)^\s*USE\s+FitLifeHubDB\s*;?\s*GO', ''
    Batches $sinhSql $db

    # 6. Nạp Fixture nền độc lập
    Note "--> 6. Nạp Fixture nền độc lập phục vụ kiểm chứng KB4/KB5/KB8..."
    $fixtureSql = (ReadRepo 'data-gen/task9-chi-nhanh/fixture-nen.sql') -replace '(?im)^\s*USE\s+FitLifeHubDB\s*;?\s*GO', ''
    Batches $fixtureSql $db

    # 7. Chạy đối soát
    Note "--> 7. Thực thi 100% các phép đối soát nguồn cho KB4/KB5/KB8..."
    $doiSoatSql = (ReadRepo 'data-gen/task9-chi-nhanh/doi-soat.sql') -replace '(?im)^\s*USE\s+FitLifeHubDB\s*;?\s*GO', ''
    Batches $doiSoatSql $db

    # 8. Thu thập số liệu thống kê
    Note "--> 8. Thu thập số liệu kiểm toán tổng hợp..."
    $c = $db.CreateCommand()
    $c.CommandText = @'
    SELECT 'CHI_NHANH' AS Bang, COUNT(*) AS SoDong FROM dbo.CHI_NHANH
    UNION ALL SELECT 'DICH_VU_CHI_NHANH', COUNT(*) FROM dbo.DICH_VU_CHI_NHANH
    UNION ALL SELECT 'THIET_BI', COUNT(*) FROM dbo.THIET_BI
    UNION ALL SELECT 'CHUC_VU', COUNT(*) FROM dbo.CHUC_VU
    UNION ALL SELECT 'NHAN_SU', COUNT(*) FROM dbo.NHAN_SU
    UNION ALL SELECT 'HUAN_LUYEN_VIEN', COUNT(*) FROM dbo.HUAN_LUYEN_VIEN
    UNION ALL SELECT 'LICH_SU_DIEU_CHUYEN', COUNT(*) FROM dbo.LICH_SU_DIEU_CHUYEN
    UNION ALL SELECT 'CHINH_SACH_HOA_HONG', COUNT(*) FROM dbo.CHINH_SACH_HOA_HONG
    UNION ALL SELECT 'HOA_HONG_BUOI_TAP', COUNT(*) FROM dbo.HOA_HONG_BUOI_TAP
    UNION ALL SELECT 'TONG_HOP_DOANH_THU_NGAY', COUNT(*) FROM dbo.TONG_HOP_DOANH_THU_NGAY
    UNION ALL SELECT 'TONG_HOP_CHECKIN_GIO', COUNT(*) FROM dbo.TONG_HOP_CHECKIN_GIO;
'@
    $da = [System.Data.SqlClient.SqlDataAdapter]::new($c)
    $ds = [System.Data.DataSet]::new()
    $null = $da.Fill($ds)
    $thongKe = @{}
    foreach ($row in $ds.Tables[0].Rows) {
        $thongKe[$row.Bang] = [int]$row.SoDong
    }
    $report['SoDong'] = $thongKe

    # Ghi lại hash các file
    $report['HashTep'] = [ordered]@{
        'sinh-chi-nhanh.sql' = ContentHash 'data-gen/task9-chi-nhanh/sinh-chi-nhanh.sql'
        'fixture-nen.sql'     = ContentHash 'data-gen/task9-chi-nhanh/fixture-nen.sql'
        'doi-soat.sql'        = ContentHash 'data-gen/task9-chi-nhanh/doi-soat.sql'
    }

    $report['KetThucUTC'] = [datetime]::UtcNow.ToString('o')
    $report['TrangThai'] = 'ThanhCong'
    Note "================================================================================"
    Note "  ĐỐI SOÁT HOÀN TẤT VỚI KẾT QUẢ THÀNH CÔNG 100%!"
    Note "================================================================================"
}
catch {
    $report['TrangThai'] = 'ThatBai'
    $report['Loi'] = $_.Exception.Message
    Note "[LỖI RUNNER] $($_.Exception.Message)"
    throw
}
finally {
    if ($report['TrangThai'] -eq 'ThanhCong') {
        JsonFile 'ket-qua.json' $report
        [System.IO.File]::WriteAllLines((Join-Path $OutputDirectory 'audit.log'), $evidence, [System.Text.UTF8Encoding]::new($false))
    }
    if ($db) { $db.Close(); $db.Dispose() }
    if ($master) {
        if ($created -and -not $GiuCsdlThu) {
            Note "--> Dọn dẹp CSDL tạm: $TenCsdl..."
            try {
                Sql "ALTER DATABASE [$TenCsdl] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$TenCsdl];" $master
            }
            catch {}
        }
        $master.Close(); $master.Dispose()
    }
}
