param([string]$RepoRoot=(Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path)
$ErrorActionPreference='Stop'
. (Join-Path $RepoRoot 'scripts/lay-schema-thu.ps1')
$temporary=Join-Path $RepoRoot ('data-gen/output/kiem-tra-schema-'+[guid]::NewGuid().ToString('N'))
$results=[Collections.Generic.List[object]]::new()
$old="USE master`nGO`nCREATE DATABASE FitLifeHubDB`nGO`nUSE FitLifeHubDB;`nGO`n"
$new="USE master`nGO`nIF DB_ID('FitLifeHubDB') IS NOT NULL`n DROP DATABASE FitLifeHubDB;`nCREATE DATABASE FitLifeHubDB`nGO`nUSE FitLifeHubDB;`nGO`n"
$body="CREATE TABLE dbo.T (Ma int NOT NULL);`nGO`n"
$cases=@(
    @{Name='PreambleCu';Text=$old+$body;Accept=$true},
    @{Name='PreambleMoi';Text=$new+$body;Accept=$true},
    @{Name='PreambleMoiCRLF';Text=($new+$body).Replace("`n","`r`n");Accept=$true},
    @{Name='SaiTenKiemTra';Text=$new.Replace("DB_ID('FitLifeHubDB')","DB_ID('OtherDB')")+$body;Accept=$false},
    @{Name='SaiTenXoa';Text=$new.Replace('DROP DATABASE FitLifeHubDB','DROP DATABASE OtherDB')+$body;Accept=$false},
    @{Name='SaiTenTao';Text=$old.Replace('CREATE DATABASE FitLifeHubDB','CREATE DATABASE OtherDB')+$body;Accept=$false},
    @{Name='SaiTenUse';Text=$old.Replace('USE FitLifeHubDB','USE OtherDB')+$body;Accept=$false},
    @{Name='UseTrongDDL';Text=$old+$body+'USE OtherDB;';Accept=$false},
    @{Name='CreateTrongDDL';Text=$old+$body+'CREATE DATABASE OtherDB;';Accept=$false},
    @{Name='AlterTrongDDL';Text=$old+$body+'ALTER DATABASE OtherDB SET READ_ONLY;';Accept=$false},
    @{Name='DropTrongDDL';Text=$old+$body+'DROP DATABASE OtherDB;';Accept=$false},
    @{Name='DropQuaChuThich';Text=$old+$body+'DROP /* ghi chu */ DATABASE OtherDB;';Accept=$false},
    @{Name='ThanDDLTrong';Text=$old;Accept=$false}
)
try {
    $schemaDir=Join-Path $temporary 'sql/01-schema'
    $null=New-Item -ItemType Directory -Path $schemaDir -Force
    foreach($case in $cases) {
        [IO.File]::WriteAllText((Join-Path $schemaDir 'Final.sql'),$case.Text,[Text.UTF8Encoding]::new($false))
        $accepted=$false;$message=$null
        try {$ddl=Get-FitLifeTestSchema -RepoRoot $temporary;$accepted=$true} catch {$message=$_.Exception.Message}
        if($accepted -ne $case.Accept){throw ('Sai ket qua parser: '+$case.Name)}
        if($accepted -and $ddl.Replace("`r`n","`n") -cne $body){throw ('Than DDL bi doi: '+$case.Name)}
        $results.Add([pscustomobject]@{Ca=$case.Name;DuKienChapNhan=$case.Accept;ChapNhan=$accepted;Dat=$true;ThongBao=$message})
    }
    $current=Get-FitLifeTestSchema -RepoRoot $RepoRoot
    $results.Add([pscustomobject]@{Ca='FinalHienTai';DuKienChapNhan=$true;ChapNhan=($current.Length -gt 0);Dat=($current.Length -gt 0);ThongBao=$null})
} finally {
    if(Test-Path -LiteralPath $temporary) {
        $allowed=[IO.Path]::GetFullPath((Join-Path $RepoRoot 'data-gen/output'))+[IO.Path]::DirectorySeparatorChar
        $resolved=[IO.Path]::GetFullPath($temporary)
        if(-not $resolved.StartsWith($allowed,[StringComparison]::OrdinalIgnoreCase) -or (Split-Path -Leaf $resolved) -cnotmatch '^kiem-tra-schema-[a-f0-9]{32}$'){throw 'Tu choi don thu muc ngoai pham vi thu.'}
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}
$report=[ordered]@{NgayVN='2026-11-29';TrangThai='Dat';SoCa=$results.Count;CoChaySQL=$false;DaDonThuMucTam=$true;CacCa=$results.ToArray();HelperSHA256=(Get-FileHash -LiteralPath (Join-Path $RepoRoot 'scripts/lay-schema-thu.ps1') -Algorithm SHA256).Hash}
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'kiem-tra-parser.json'),($report|ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
Write-Host ('PASS parser: '+$results.Count+' ca; khong thuc thi SQL; da don thu muc tam.')
