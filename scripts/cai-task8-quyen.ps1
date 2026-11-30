# SCRUM-90 (Quyên): cài phần SQL cho màn lễ tân (bán gói, voucher, hóa đơn) lên CSDL dùng chung
# rồi nạp voucher demo còn hạn. Dùng sau khi đã dựng CSDL bằng scripts/nap-task5-chung.ps1.
# Chạy từ gốc repo:
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/cai-task8-quyen.ps1 -ServerInstance .\MSSQL2022
# Các file SQL đều CREATE OR ALTER nên chạy lại được; voucher demo không đổi thêm nếu đã có.
param(
    [string]$ServerInstance = 'localhost',
    [ValidatePattern('^[A-Za-z][A-Za-z0-9_]{0,127}$')]
    [string]$TenCsdl = 'FitLife_Task5_Chung',
    [switch]$BoQuaVoucherDemo
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw 'Cần sqlcmd (SQL Server Command Line Utilities) trong PATH.'
}

# Thứ tự theo huong-dan-task7-hoa-don.md mục 2, chỉ gồm phần màn lễ tân và check-in cần.
$files = @(
    'sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql',
    'sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql',
    'sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql',
    'sql/04-procedure-function/sp-thanh-toan-chung-hoa-don.sql',
    'sql/04-procedure-function/sp-thanh-toan-goi-hoa-don.sql',
    'sql/04-procedure-function/sp-thanh-toan-ban-le-hoa-don.sql',
    'sql/04-procedure-function/task7-tra-cuu-ban-goi.sql',
    'sql/04-procedure-function/task7-kho-loyalty.sql',
    # Cài sau cùng để cấp quyền flh_api cho mọi thủ tục ở trên (gồm sp_TraCuuHoaDonCuaToi, 30/11/2026).
    'sql/04-procedure-function/task7-quyen-hoa-don.sql'
)
if (-not $BoQuaVoucherDemo) { $files += 'scripts/task8-quyen-voucher-demo.sql' }

foreach ($f in $files) {
    $path = Join-Path $repo $f
    if (-not (Test-Path -LiteralPath $path)) { throw "Thiếu file $f" }
    Write-Host "Cài $f"
    # -I bật QUOTED_IDENTIFIER (thiếu sẽ lỗi 1934 khi ghi HOA_DON), -f 65001 đọc UTF-8, -b dừng khi lỗi.
    & sqlcmd -S $ServerInstance -E -C -I -f 65001 -d $TenCsdl -b -i $path
    if ($LASTEXITCODE -ne 0) { throw "Lỗi khi chạy $f (sqlcmd exit $LASTEXITCODE)." }
}

Write-Host ''
Write-Host "Xong trên $TenCsdl. Tiếp theo:"
Write-Host "  1. web/backend/.env: MSSQL_SERVER=$ServerInstance, MSSQL_DATABASE=$TenCsdl"
Write-Host '  2. cd web/backend; npm run account -- LeTan 49 1; npm run server'
Write-Host '  3. cd web/frontend; npm run dev -- --host 127.0.0.1, vào Bán gói, dán token lễ tân'
