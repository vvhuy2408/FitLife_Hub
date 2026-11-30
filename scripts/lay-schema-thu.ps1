<# Đọc DDL cho CSDL thử do runner sở hữu; không thực thi SQL.
Chỉ bỏ hai preamble Final.sql đã biết, luôn gắn với FitLifeHubDB.
#>
function Get-FitLifeTestSchema {
    [CmdletBinding()]
    param([Parameter(Mandatory=$true)][string]$RepoRoot)

    $path=Join-Path $RepoRoot 'sql/01-schema/Final.sql'
    $raw=[IO.File]::ReadAllText($path,[Text.UTF8Encoding]::new($false,$true))
    $prefix=[regex]::new(@'
(?is)\A\s*USE\s+master\s*;?\s*\r?\n\s*GO\s*\r?\n
\s*(?:IF\s+DB_ID\s*\(\s*'FitLifeHubDB'\s*\)\s+IS\s+NOT\s+NULL\s+DROP\s+DATABASE\s+FitLifeHubDB\s*;\s*)?
CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*\r?\n\s*GO\s*\r?\n
\s*USE\s+FitLifeHubDB\s*;\s*\r?\n\s*GO\s*(?:\r?\n|\z)
'@.Replace("`r",'').Replace("`n",''))
    $match=$prefix.Match($raw)
    if(-not $match.Success) {
        throw 'Preamble Final.sql không thuộc bản đã biết hoặc dùng tên CSDL khác FitLifeHubDB; từ chối dựng CSDL thử.'
    }
    $ddl=$raw.Substring($match.Length)
    # Bỏ chú thích khi tìm lệnh để không bỏ lọt DROP /* chú thích */ DATABASE.
    $commands=[regex]::Replace($ddl,'(?s)/\*.*?\*/|--[^\r\n]*',' ')
    if(-not $ddl.Trim() -or $commands -match '(?i)\bUSE\s|\b(?:CREATE|ALTER|DROP)\s+DATABASE\b') {
        throw 'Thân DDL rỗng hoặc còn lệnh đổi/tạo/sửa/xóa CSDL; từ chối dựng CSDL thử.'
    }
    return $ddl
}
