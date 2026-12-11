param(
    [string]$ServerInstance = '.\MSSQL2022',
    [ValidatePattern('^FitLife_[A-Za-z0-9_]{1,111}$')][string]$TenCsdl = 'FitLife_BanGiao',
    [switch]$BoQuaJob,
    [switch]$ChayThu
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) { throw 'Can sqlcmd trong PATH.' }
$files = Get-ChildItem -LiteralPath $PSScriptRoot -File | Where-Object { $_.Name -match '^0[1-6]-.*\.sql$' } | Sort-Object Name
if ($files.Count -ne 6) { throw 'Bo cai phai co du file 01-06.' }
foreach ($file in $files) {
    if ($BoQuaJob -and $file.Name -like '06-*') { Write-Output 'SKIP SQL Server Agent jobs'; continue }
    & sqlcmd -S $ServerInstance -E -C -I -f 65001 -b -d master -v "TenCsdl=$TenCsdl" -i $file.FullName
    if ($LASTEXITCODE -ne 0) { throw "Dung tai $($file.Name); giu CSDL de kiem tra loi." }
    Write-Output "PASS $($file.Name)"
}
if ($ChayThu) {
    & sqlcmd -S $ServerInstance -E -C -I -f 65001 -b -d master -v "TenCsdl=$TenCsdl" -i (Join-Path $PSScriptRoot '07-chay-thu-nghiep-vu.sql')
    if ($LASTEXITCODE -ne 0) { throw 'Chay thu nghiep vu chua dat.' }
    Write-Output 'PASS business samples KB1-KB8'
}
Write-Output "PASS database $TenCsdl"
