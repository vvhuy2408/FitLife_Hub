param(
    [string]$ServerInstance = '.',
    [string]$TenCsdl = 'FitLifeHubDB'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host "  KIỂM THỬ TỔNG THỂ PHÂN HỆ 4 — CƠ CẤU CHI NHÁNH, NHÂN SỰ & BÁO CÁO (MỸ)" -ForegroundColor Cyan
Write-Host "  Máy chủ SQL: $ServerInstance | CSDL: $TenCsdl" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

# 1. Nạp seed chung nếu CSDL chưa tồn tại
$masterConnStr = "Server=$ServerInstance;Database=master;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=10;Pooling=False"
$conn = [System.Data.SqlClient.SqlConnection]::new($masterConnStr)
$conn.Open()
$cmd = $conn.CreateCommand()
$cmd.CommandText = "SELECT COUNT(*) FROM sys.databases WHERE name = '$TenCsdl';"
$dbExists = ($cmd.ExecuteScalar() -gt 0)
$conn.Close()

if (-not $dbExists) {
    Write-Host "-> CSDL $TenCsdl chưa tồn tại. Đang nạp seed chung từ scripts/nap-task5-chung.ps1..." -ForegroundColor Yellow
    & "$PSScriptRoot\nap-task5-chung.ps1" -ServerInstance $ServerInstance -TenCsdl $TenCsdl
} else {
    Write-Host "-> Đã tìm thấy CSDL $TenCsdl." -ForegroundColor Green
}

# 2. Cài đặt các Trigger, Stored Procedures và Chỉ mục của Phân hệ 4
$ph4Files = @(
    'sql/05-trigger/trg-lich-su-dieu-chuyen-check-overlap.sql',
    'sql/05-trigger/trg-chinh-sach-hoa-hong-check-overlap.sql',
    'sql/04-procedure-function/sp-dieu-chuyen-nhan-su.sql',
    'sql/04-procedure-function/sp-bao-cao-hoa-hong-thang.sql',
    'sql/04-procedure-function/sp-cap-nhat-bang-tong-hop-kb5.sql',
    'sql/04-procedure-function/sp-bao-cao-lap-day-va-doanh-thu-chi-nhanh.sql',
    'sql/04-procedure-function/sp-bao-cao-doanh-thu-12-chi-nhanh-6-thang.sql',
    'sql/04-procedure-function/sp-bao-cao-doanh-thu.sql',
    'sql/04-procedure-function/sp-thong-ke-goi-va-san-pham-ban-chay-cn14.sql',
    'sql/04-procedure-function/sp-thong-ke-phan-bo-hang-hoi-vien-cn16.sql',
    'sql/04-procedure-function/sp-danh-sach-nhan-su-va-lich-su-dieu-chuyen-cn18.sql',
    'sql/04-procedure-function/sp-danh-sach-thiet-bi-va-bao-tri-cn19.sql',
    'sql/04-procedure-function/sp-quan-ly-chinh-sach-hoa-hong.sql',
    'sql/02-index/index-chi-nhanh-bao-cao.sql',
    'sql/07-job/job-tong-hop-kb5-01h00-vn.sql'
)

Write-Host "-> Cài đặt/cập nhật toàn bộ đối tượng Phân hệ 4..." -ForegroundColor Cyan
foreach ($relPath in $ph4Files) {
    $fullPath = Join-Path $repoRoot $relPath
    if (-not (Test-Path $fullPath)) { throw "Không tìm thấy file: $relPath" }
    Write-Host "   + Đang chạy: $relPath" -ForegroundColor Gray
    sqlcmd -S $ServerInstance -E -C -d $TenCsdl -I -b -f 65001 -W -i $fullPath
    if ($LASTEXITCODE -ne 0) { throw "Lỗi khi thực thi $relPath" }
}
Write-Host "-> Cài đặt hoàn tất 100% đối tượng Phân hệ 4." -ForegroundColor Green

# 3. Chạy kịch bản kiểm thử đối soát, biên ngày và các chức năng mới
Write-Host "-> Bắt đầu chạy kịch bản kiểm thử đối soát..." -ForegroundColor Cyan
$testScriptPath = Join-Path $repoRoot 'sql/06-benchmark/kiem-tra-job-tong-hop-kb5-va-doi-soat.sql'
sqlcmd -S $ServerInstance -E -C -d $TenCsdl -I -b -f 65001 -W -i $testScriptPath
if ($LASTEXITCODE -ne 0) { throw "Kịch bản kiểm thử đối soát thất bại." }

Write-Host "================================================================================" -ForegroundColor Green
Write-Host "  CHÚC MỪNG: TOÀN BỘ CÁC BƯỚC KIỂM THỬ ĐÃ THÀNH CÔNG RỰC RỠ!" -ForegroundColor Green
Write-Host "================================================================================" -ForegroundColor Green
