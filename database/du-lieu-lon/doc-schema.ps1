
function Get-FitLifeTestSchema {
 param([Parameter(Mandatory=$true)][string]$RepoRoot)
 $path=Join-Path $RepoRoot 'du-lieu-lon/schema-nen.sql'
 $ddl=[IO.File]::ReadAllText($path,[Text.UTF8Encoding]::new($false,$true))
 $commands=[regex]::Replace($ddl,'(?s)/\*.*?\*/|--[^\r\n]*',' ')
 if(-not $ddl.Trim() -or $commands -match '(?i)\bUSE\s|\b(?:CREATE|ALTER|DROP)\s+DATABASE\b'){throw 'Schema nền không được chứa lệnh đổi/tạo/xóa CSDL.'}
 $ddl
}
