<#
Kiểm tra seed Task 5 phần Vỹ trên CSDL GUID riêng, dùng nguyên DDL Final.sql.
Không phải benchmark hoặc dữ liệu chung. Cần quyền CREATE/DROP DATABASE.
Chỉ thay DECLARE ... = NULL bằng mã fixture trong bộ nhớ; không sửa file nguồn.
Không đổi cấu hình SQL Server, không xóa file; finally chỉ xóa CSDL của lượt này.
#>
param([string]$ServerInstance = '.\SQLEXPRESS')
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$testDb = 'FitLife_Task5_PT_Test_' + [guid]::NewGuid().ToString('N')
$created = $false; $db = $null; $script:passes = 0
function Connection([string]$catalog) {
    $builder = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $builder['Data Source'] = $ServerInstance; $builder['Initial Catalog'] = $catalog
    $builder['Integrated Security'] = $true; $builder['Encrypt'] = $true
    $builder['TrustServerCertificate'] = $true; $builder['Connect Timeout'] = 5
    return [System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
}
function Sql([string]$text, $connection = $db) {
    $cmd = $connection.CreateCommand(); $cmd.CommandTimeout = 60; $cmd.CommandText = $text
    try { $null = $cmd.ExecuteNonQuery() } finally { $cmd.Dispose() }
}
function QueryAll([string]$text) {
    $cmd = $db.CreateCommand(); $cmd.CommandTimeout = 60; $cmd.CommandText = $text
    $set = [System.Data.DataSet]::new(); $adapter = [System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    try { $null = $adapter.Fill($set); return ,$set } finally { $adapter.Dispose(); $cmd.Dispose() }
}
function Scalar([string]$text) {
    $cmd = $db.CreateCommand(); $cmd.CommandTimeout = 60; $cmd.CommandText = $text
    try { return $cmd.ExecuteScalar() } finally { $cmd.Dispose() }
}
function Check([bool]$ok, [string]$name) {
    if (-not $ok) { throw "FAIL: $name" }
    $script:passes++; Write-Output "PASS: $name"
}
function FillInputs([string]$body, [hashtable]$values) {
    foreach ($name in $values.Keys) {
        $rx = [regex]::new('(?im)(\bDECLARE\s+@' + [regex]::Escape($name) + '\s+(?:INT|DATE)\s*=\s*)NULL(\s*;)')
        if ($rx.Matches($body).Count -ne 1) { throw "Không tìm thấy đúng một DECLARE NULL cho @$name." }
        $body = $rx.Replace($body, ('${1}' + [string]$values[$name] + '${2}'), 1)
    }
    return $body
}
function Snapshot {
    # So toàn bộ khóa/giá trị trong các bảng seed và quyền lợi nguồn; không dùng CHECKSUM.
    return [string](Scalar @'
SELECT (SELECT * FROM dbo.HUAN_LUYEN_VIEN ORDER BY MaHLV FOR XML RAW('r'), ROOT('pt'))
 + (SELECT * FROM dbo.CHUYEN_MON ORDER BY MaChuyenMon FOR XML RAW('r'), ROOT('cm'))
 + (SELECT * FROM dbo.HLV_CHUYEN_MON ORDER BY MaHLV,MaChuyenMon FOR XML RAW('r'), ROOT('hc'))
 + (SELECT * FROM dbo.CA_DAY ORDER BY MaCa FOR XML RAW('r'), ROOT('ca'))
 + (SELECT * FROM dbo.LICH_HEN_PT ORDER BY MaLichHen FOR XML RAW('r'), ROOT('lh'))
 + (SELECT * FROM dbo.DANG_KY_GOI ORDER BY MaDK FOR XML RAW('r'), ROOT('dk'))
 + (SELECT * FROM dbo.NHAN_SU ORDER BY MaNV FOR XML RAW('r'), ROOT('ns'))
 + (SELECT * FROM dbo.CHUC_VU ORDER BY MaChucVu FOR XML RAW('r'), ROOT('cv'))
 + (SELECT * FROM dbo.HOA_DON ORDER BY MaHD FOR XML RAW('r'), ROOT('hd'))
 + (SELECT * FROM dbo.CHI_TIET_HOA_DON ORDER BY MaCTHD FOR XML RAW('r'), ROOT('cthd'))
 + (SELECT * FROM dbo.CHI_TIET_BUOI_TAP ORDER BY MaBuoiTap FOR XML RAW('r'), ROOT('bt'))
 + (SELECT * FROM dbo.HOA_HONG_BUOI_TAP ORDER BY MaHoaHong FOR XML RAW('r'), ROOT('hh'));
'@)
}
function Reject([string]$body, [int]$expected, [string]$name) {
    $before = Snapshot; $actual = 0
    try { $null = QueryAll $body } catch [System.Data.SqlClient.SqlException] { $actual = $_.Exception.Number }
    Check ($actual -eq $expected -and (Snapshot) -ceq $before) "$name; lỗi $expected, dữ liệu giữ nguyên"
}
$raw = Get-Content -LiteralPath (Join-Path $repoRoot 'sql/01-schema/Final.sql') -Raw -Encoding UTF8
$prefix = [regex]::new('(?is)\A\s*USE\s+master\s*;?\s*\r?\n\s*GO\s*\r?\n\s*CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*\r?\n\s*GO\s*\r?\n\s*USE\s+FitLifeHubDB\s*;\s*\r?\n\s*GO\s*\r?\n')
if (-not $prefix.IsMatch($raw)) { throw 'Preamble Final.sql đã đổi; dừng để kiểm tra, không tự chọn CSDL khác.' }
$ddl = $prefix.Replace($raw, '', 1)
if ($ddl -match '(?i)\bUSE\s|\bCREATE\s+DATABASE\b') { throw 'DDL còn lệnh đổi/tạo CSDL; không thực thi.' }
$catalogSeed = Get-Content -LiteralPath (Join-Path $repoRoot 'data-gen/task5-pt-danh-muc.sql') -Raw -Encoding UTF8
$bookingSeed = Get-Content -LiteralPath (Join-Path $repoRoot 'data-gen/task5-pt-lich.sql') -Raw -Encoding UTF8
$master = Connection 'master'
try {
    $master.Open(); Sql "CREATE DATABASE [$testDb]" $master; $created = $true
    Sql "ALTER DATABASE [$testDb] SET COMPATIBILITY_LEVEL = 160" $master
    $db = Connection $testDb; $db.Open()
    Sql 'SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'
    foreach ($batch in [regex]::Split($ddl, '(?im)^\s*GO\s*\r?$')) { if ($batch.Trim()) { Sql $batch } }
    $env = QueryAll "SELECT CONVERT(NVARCHAR(128),SERVERPROPERTY('ProductVersion')) AS Version, CONVERT(NVARCHAR(128),SERVERPROPERTY('Edition')) AS Edition, compatibility_level AS Compat FROM sys.databases WHERE name=DB_NAME();"
    Write-Output ("Environment: SQL Server {0}; {1}; compatibility {2}; isolated DB {3}" -f $env.Tables[0].Rows[0].Version,$env.Tables[0].Rows[0].Edition,$env.Tables[0].Rows[0].Compat,$testDb)
    $fixture = QueryAll @'
DECLARE @CN INT,@CNKhac INT,@CVPT INT,@CVLT INT,@CVBH INT,@PTA INT,@PTB INT,@LT INT,@BH INT,@HVA INT,@HVB INT,@Goi INT,@HDA INT,@HDB INT,@DKA INT,@DKB INT;
INSERT dbo.CHUC_VU(TenCV) VALUES(N'PT'); SET @CVPT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHUC_VU(TenCV) VALUES(N'Lễ tân'); SET @CVLT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHUC_VU(TenCV) VALUES(N'Nhân viên bán hàng'); SET @CVBH=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Fixture A',N'CSDL kiểm tra cô lập','0900000001'); SET @CN=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_NHANH(TenCN,DiaChi,Sdt) VALUES(N'Fixture B',N'CSDL kiểm tra cô lập','0900000002'); SET @CNKhac=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'PT A','19900101',N'Nam','0900100001','000000000001',@CVPT,@CN,10000000,'20200101'); SET @PTA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'PT B','19900101',N'Nam','0900100002','000000000002',@CVPT,@CN,10000000,'20200101'); SET @PTB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Lễ tân','19900101',N'Nam','0900100003','000000000003',@CVLT,@CN,10000000,'20200101'); SET @LT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
VALUES(N'Bán hàng','19900101',N'Nam','0900100004','000000000004',@CVBH,@CN,10000000,'20200101'); SET @BH=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet) VALUES(@PTA,@CN,'20200101',@LT),(@PTB,@CN,'20200101',@LT),(@LT,@CN,'20200101',@LT),(@BH,@CN,'20200101',@LT);
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'HV A','0900200001','100000000001',N'Nam','20000101','20250101',@CN,@LT); SET @HVA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy,MaCN,MaNV)
VALUES(N'HV B','0900200002','100000000002',N'Nam','20000101','20250101',@CN,@LT); SET @HVB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,SoBuoiPT,GiaTien) VALUES(N'Fixture PT 12',N'GoiPT',12,6000000); SET @Goi=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
VALUES('20260101',@HVA,@BH,@CN,N'TaiQuay',N'TienMat',6000000,0); SET @HDA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.HOA_DON(NgayLap,MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
VALUES('20260101',@HVB,@BH,@CN,N'TaiQuay',N'TienMat',6000000,0); SET @HDB=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES(@HDA,@Goi,1,6000000),(@HDB,@Goi,1,6000000);
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
VALUES(@HVA,@Goi,@HDA,@CN,'20260101','20260101',12,12); SET @DKA=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,MaCN,NgayDangKy,NgayBatDau,SoBuoiTong,SoBuoiConLai)
VALUES(@HVB,@Goi,@HDB,@CN,'20260101','20260101',12,12); SET @DKB=CONVERT(INT,SCOPE_IDENTITY());
SELECT @CN AS CN,@CNKhac AS CNKhac,@PTA AS PTA,@PTB AS PTB,@LT AS LT,@CVPT AS CVPT,@CVLT AS CVLT,@HVA AS HVA,@HVB AS HVB,@DKA AS DKA,@DKB AS DKB,@HDA AS HDA,@HDB AS HDB,@Goi AS Goi;
'@
    $ids = $fixture.Tables[0].Rows[0]; $day = "'2026-11-10'"
    $catalogInputs = @{MaNVPT_A=$ids.PTA;MaNVPT_B=$ids.PTB;MaCN=$ids.CN;NgayTap=$day}
    $catalog = FillInputs $catalogSeed $catalogInputs
    Reject $catalogSeed 53201 'Danh mục chưa điền mã dừng trước khi ghi'
    Reject $bookingSeed 54100 'Lịch chưa điền mã dừng trước khi ghi'
    $wrongRole = $catalogInputs.Clone(); $wrongRole.MaNVPT_A = $ids.LT
    Reject (FillInputs $catalogSeed $wrongRole) 53215 'Không tạo hồ sơ PT cho lễ tân có công tác hợp lệ'
    $overlap = Scalar "INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'Ca ngoại lai','17:30','18:30'); SELECT CONVERT(INT,SCOPE_IDENTITY());"
    Reject $catalog 53214 'Ca chồng giờ làm rollback cả hồ sơ/chuyên môn vừa thêm'
    Sql "DELETE dbo.CA_DAY WHERE MaCa=$overlap;"
    $first = QueryAll $catalog; $codes = $first.Tables[0].Rows[0]
    Check ((Scalar "SELECT CASE WHEN (SELECT COUNT(*) FROM dbo.HUAN_LUYEN_VIEN WHERE TrangThai=N'DangLamViec')=2 AND (SELECT COUNT(*) FROM dbo.HLV_CHUYEN_MON WHERE NULLIF(LTRIM(RTRIM(ChungChi)),N'') IS NOT NULL AND NgayCap<=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())))=2 AND (SELECT COUNT(*) FROM dbo.CA_DAY)=2 THEN 1 ELSE 0 END;") -eq 1) 'Danh mục tạo hai PT/chứng chỉ hợp lệ và hai ca'
    $before = Snapshot; $again = QueryAll $catalog
    Check ((Snapshot) -ceq $before -and $again.Tables[0].Rows[0].MaCa_17 -eq $codes.MaCa_17 -and $again.Tables[0].Rows[0].MaCa_18 -eq $codes.MaCa_18) 'Chạy lại danh mục giữ nguyên mã/giá trị'
    $inputs = @{MaHLV_A=$ids.PTA;MaHLV_B=$ids.PTB;MaHV_A=$ids.HVA;MaHV_B=$ids.HVB;MaDK_A=$ids.DKA;MaDK_B=$ids.DKB;MaCN=$ids.CN;NgayTap=$day;MaCa17=$codes.MaCa_17;MaCa18=$codes.MaCa_18}
    $booking = FillInputs $bookingSeed $inputs
    Sql "UPDATE dbo.NHAN_SU SET MaChucVu=$($ids.CVLT) WHERE MaNV=$($ids.PTA);"
    Reject $catalog 53215 'Hồ sơ HLV đã có không cho phép tái dùng nhân sự sai chức vụ'
    Reject $booking 54104 'Nạp lịch từ chối nhân sự sai chức vụ dù đã có hồ sơ HLV'
    Sql "UPDATE dbo.NHAN_SU SET MaChucVu=$($ids.CVPT) WHERE MaNV=$($ids.PTA);"
    $sourcePrice = Scalar "SELECT MaCTHD FROM dbo.CHI_TIET_HOA_DON WHERE MaHD=$($ids.HDB) AND MaGoi=$($ids.Goi);"
    Sql "DELETE dbo.CHI_TIET_HOA_DON WHERE MaCTHD=$sourcePrice;"
    Reject $booking 54118 'Thiếu dòng giá nguồn bị từ chối trước khi tạo lịch'
    Sql "INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES($($ids.HDB),$($ids.Goi),1,6000000);"
    foreach ($duplicatePrice in @(6100000,6000000)) {
        $extraPrice = Scalar "INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES($($ids.HDB),$($ids.Goi),1,$duplicatePrice); SELECT CONVERT(INT,SCOPE_IDENTITY());"
        Reject $booking 54118 "Hai dòng giá nguồn (dòng thêm giá $duplicatePrice) bị từ chối, không chọn MIN/TOP"
        Sql "DELETE dbo.CHI_TIET_HOA_DON WHERE MaCTHD=$extraPrice;"
    }
    $seeded = QueryAll $booking; $lh = [int]$seeded.Tables[0].Rows[0].MaLichHenBan
    Check ((Scalar "SELECT CASE WHEN (SELECT COUNT(*) FROM dbo.LICH_HEN_PT)=1 AND EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT WHERE MaLichHen=$lh AND MaHV=$($ids.HVB) AND MaHLV=$($ids.PTA) AND MaDK=$($ids.DKB) AND MaCa=$($codes.MaCa_18) AND TrangThai=N'DaDat') AND NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_PT WHERE MaCa=$($codes.MaCa_17)) AND NOT EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI WHERE SoBuoiConLai<>12) AND NOT EXISTS(SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP) THEN 1 ELSE 0 END;") -eq 1) 'Lịch tạo đúng ca 18; ca 17 trống; số buổi không giảm'
    $before = Snapshot; $again = QueryAll $booking
    Check ((Snapshot) -ceq $before -and $again.Tables[0].Rows[0].MaLichHenBan -eq $lh) 'Chạy lại lịch giữ nguyên mã/trạng thái/bộ đếm'
    $bad = $inputs.Clone(); $bad.MaHV_A=$ids.HVB; $bad.MaHV_B=$ids.HVA
    Reject (FillInputs $bookingSeed $bad) 54109 'Đăng ký sai chủ bị từ chối'
    $bad = $inputs.Clone(); $bad.MaCN=$ids.CNKhac
    Reject (FillInputs $bookingSeed $bad) 54105 'Chi nhánh không có công tác hợp lệ bị từ chối'
    $foreign = Scalar "INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap) VALUES($($ids.HVA),$($ids.PTB),$($ids.DKA),$($codes.MaCa_18),$($ids.CN),$day); SELECT CONVERT(INT,SCOPE_IDENTITY());"
    Reject $booking 54115 'Không ghi đè lịch ngoại lai ở ca 18'
    Sql "DELETE dbo.LICH_HEN_PT WHERE MaLichHen=$foreign; UPDATE dbo.LICH_HEN_PT SET TrangThai=N'DaHuy',ThoiDiemHuy=DATEADD(HOUR,8,CONVERT(DATETIME2,$day)) WHERE MaLichHen=$lh;"
    Reject $booking 54113 'Không reset lịch đã hủy thành DaDat'
    Sql "UPDATE dbo.LICH_HEN_PT SET TrangThai=N'HoanThanh',ThoiDiemHuy=NULL WHERE MaLichHen=$lh; INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen) VALUES($lh); UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=11 WHERE MaDK=$($ids.DKB); INSERT dbo.HOA_HONG_BUOI_TAP(MaBuoiTap,MaHLV,MaCN,SoTienHoaHong) SELECT MaBuoiTap,$($ids.PTA),$($ids.CN),50000 FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen=$lh;"
    Reject $booking 54113 'Không reset lịch đã hoàn thành hoặc trừ thêm buổi'
} finally {
    if ($db) { $db.Dispose() }
    [System.Data.SqlClient.SqlConnection]::ClearAllPools()
    try {
        if ($created) {
            if ($testDb -cnotmatch '^FitLife_Task5_PT_Test_[0-9a-f]{32}$') { throw 'Tên CSDL cleanup không hợp lệ; dừng.' }
            if ($master.State -ne 'Open') { $master.Close(); $master.Open() }
            Sql "DROP DATABASE [$testDb]" $master
            Write-Output "Đã xóa đúng CSDL thử của lượt này: $testDb"
        }
    } finally { $master.Dispose() }
}
Write-Output "SUCCESS: $script:passes kiểm tra seed cô lập; không phải kết quả tích hợp/hiệu năng của nhóm."
