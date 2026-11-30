<# Task 7 — Quyên (SCRUM-82): kiểm thử CN11, CN12, CN13, CN15, CN17, CN21 và quyền hd_api.
Tạo CSDL GUID riêng từ Final.sql, cài thủ tục, chạy ca thành công/từ chối, xóa CSDL khi xong.
Cần quyền CREATE/DROP DATABASE và CREATE USER (Windows Authentication, máy local).
Không nạp CSDL chung. Không phải benchmark.
Chạy: powershell -ExecutionPolicy Bypass -File scripts/test-task7-hoa-don.ps1 -ServerInstance localhost
#>
param([string]$ServerInstance = 'localhost')
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$testDb = 'FitLife_Task7_HD_Test_' + [guid]::NewGuid().ToString('N')
$created = $false; $db = $null; $script:passes = 0

function Connection([string]$catalog) {
    $builder = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
    $builder['Data Source'] = $ServerInstance; $builder['Initial Catalog'] = $catalog
    $builder['Integrated Security'] = $true; $builder['Encrypt'] = $true
    $builder['TrustServerCertificate'] = $true; $builder['Connect Timeout'] = 5
    $builder['Pooling'] = $false
    return [System.Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
}
function Sql([string]$text, $connection = $db) {
    $cmd = $connection.CreateCommand(); $cmd.CommandTimeout = 60; $cmd.CommandText = $text
    try { $null = $cmd.ExecuteNonQuery() } finally { $cmd.Dispose() }
}
function QueryAll([string]$text, $connection = $db) {
    $cmd = $connection.CreateCommand(); $cmd.CommandTimeout = 60; $cmd.CommandText = $text
    $set = [System.Data.DataSet]::new(); $adapter = [System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    try { $null = $adapter.Fill($set); return ,$set } finally { $adapter.Dispose(); $cmd.Dispose() }
}
# Dấu phẩy giữ mảng khi chỉ có một dòng; PowerShell tự mở mảng một phần tử khi return.
function Rows([string]$text, [int]$table = 0) { return ,@((QueryAll $text).Tables[$table].Rows) }
function Scalar([string]$text, $connection = $db) {
    $cmd = $connection.CreateCommand(); $cmd.CommandTimeout = 60; $cmd.CommandText = $text
    try { return $cmd.ExecuteScalar() } finally { $cmd.Dispose() }
}
function Batches([string]$body) {
    foreach ($batch in [regex]::Split($body, '(?im)^\s*GO\s*\r?$')) { if ($batch.Trim()) { Sql $batch } }
}
function Install([string]$relative) {
    Batches (Get-Content -LiteralPath (Join-Path $repoRoot $relative) -Raw -Encoding UTF8)
}
function Check([bool]$ok, [string]$label) {
    if (-not $ok) { throw "FAIL: $label" }
    $script:passes++; Write-Output "PASS: $label"
}
function ErrorNumber($detail) {
    while ($detail.InnerException) { $detail = $detail.InnerException }
    if ($detail -isnot [System.Data.SqlClient.SqlException]) { throw $detail }
    return $detail.Number
}
function Snapshot {
    # So toàn bộ giá trị các bảng nghiệp vụ, không dùng CHECKSUM.
    return [string](Scalar @'
SELECT CONCAT(
  (SELECT * FROM dbo.TON_KHO ORDER BY MaCN, MaSP FOR XML RAW('r'), ROOT('tk')),
  (SELECT * FROM dbo.PHIEU_KHO ORDER BY MaPhieu FOR XML RAW('r'), ROOT('pk')),
  (SELECT * FROM dbo.CHI_TIET_PHIEU_KHO ORDER BY MaPhieu, MaSP FOR XML RAW('r'), ROOT('ctpk')),
  (SELECT * FROM dbo.TAI_KHOAN_LOYALTY ORDER BY MaTK FOR XML RAW('r'), ROOT('tkl')),
  (SELECT * FROM dbo.DOI_VOUCHER ORDER BY MaDoi FOR XML RAW('r'), ROOT('dv')),
  (SELECT * FROM dbo.LICH_SU_TICH_DIEM ORDER BY MaLSTD FOR XML RAW('r'), ROOT('ls')),
  (SELECT * FROM dbo.LICH_SU_THAY_DOI_HANG ORDER BY MaLSH FOR XML RAW('r'), ROOT('lsh')),
  (SELECT * FROM dbo.CHI_TIEU_THANG_HOI_VIEN ORDER BY MaHV, Nam, Thang FOR XML RAW('r'), ROOT('ct')),
  (SELECT * FROM dbo.HOA_DON ORDER BY MaHD FOR XML RAW('r'), ROOT('hd')),
  (SELECT * FROM dbo.CHI_TIET_HOA_DON ORDER BY MaCTHD FOR XML RAW('r'), ROOT('cthd')),
  (SELECT * FROM dbo.DANG_KY_GOI ORDER BY MaDK FOR XML RAW('r'), ROOT('dk')),
  (SELECT * FROM dbo.UU_DAI_VOUCHER ORDER BY MaUuDai FOR XML RAW('r'), ROOT('ud')));
'@)
}
function Reject([string]$body, [int]$expected, [string]$label) {
    $before = Snapshot; $actual = 0
    try { $null = QueryAll $body } catch { $actual = ErrorNumber $_.Exception }
    $closed = [int](Scalar 'SELECT @@TRANCOUNT;') -eq 0
    Check ($actual -eq $expected -and $closed -and (Snapshot) -ceq $before) "$label; mong đợi/thực tế lỗi $expected/$actual, dữ liệu giữ nguyên, giao dịch đóng"
}
# Chạy $body dưới quyền database user; lỗi được bắt trong T-SQL để luôn REVERT.
function AsUser([string]$user, [string]$body) {
    $escaped = $body.Replace("'", "''")
    $text = @"
EXECUTE AS USER = N'$user';
DECLARE @Loi INT = 0, @Msg NVARCHAR(4000) = NULL;
BEGIN TRY
    EXEC sp_executesql N'$escaped';
END TRY
BEGIN CATCH
    SELECT @Loi = ERROR_NUMBER(), @Msg = ERROR_MESSAGE();
END CATCH;
REVERT;
SELECT @Loi AS MaLoi, @Msg AS ThongBao, @@TRANCOUNT AS TranCount;
"@
    $set = QueryAll $text
    $last = $set.Tables[$set.Tables.Count - 1].Rows[0]
    if ([int]$last.TranCount -ne 0) { throw "Giao dịch còn mở sau khi chạy dưới quyền $user." }
    return [pscustomobject]@{ MaLoi = [int]$last.MaLoi; ThongBao = [string]$last.ThongBao; Data = $set }
}
function NewUser([string]$name, [string]$role, [string]$column, [int]$id) {
    Sql "CREATE USER [$name] WITHOUT LOGIN; ALTER ROLE [$role] ADD MEMBER [$name];"
    if ($column) {
        Sql "INSERT dbo.DANH_TINH_SQL (PrincipalSid, $column) SELECT sid, $id FROM sys.database_principals WHERE name = N'$name';"
    }
}

$fixture = @'
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @HomNay DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
INSERT dbo.CHUC_VU (TenCV) VALUES (N'LeTan'), (N'NhanVienBanHang'), (N'QuanLy'), (N'GiamDoc');
DECLARE @CVLT INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'LeTan'),
        @CVNV INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'NhanVienBanHang'),
        @CVQL INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'QuanLy'),
        @CVGD INT = (SELECT MaChucVu FROM dbo.CHUC_VU WHERE TenCV = N'GiamDoc');
DECLARE @CNA INT, @CNB INT, @QL INT, @GD INT, @LT INT, @NVA INT, @NVB INT, @NVCu INT;
INSERT dbo.CHI_NHANH (TenCN, DiaChi, Sdt) VALUES (N'T7HD chi nhánh A', N'Fixture', '0981000001'); SET @CNA = SCOPE_IDENTITY();
INSERT dbo.CHI_NHANH (TenCN, DiaChi, Sdt) VALUES (N'T7HD chi nhánh B', N'Fixture', '0981000002'); SET @CNB = SCOPE_IDENTITY();
INSERT dbo.NHAN_SU (HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
VALUES (N'T7HD quản lý A', '19850101', N'Nam', '0982000001', '880000000001', @CVQL, @CNA, 20000000, '20200101'); SET @QL = SCOPE_IDENTITY();
INSERT dbo.NHAN_SU (HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
VALUES (N'T7HD giám đốc', '19800101', N'Nam', '0982000002', '880000000002', @CVGD, @CNA, 40000000, '20200101'); SET @GD = SCOPE_IDENTITY();
INSERT dbo.NHAN_SU (HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
VALUES (N'T7HD lễ tân A', '19950101', N'Nữ', '0982000003', '880000000003', @CVLT, @CNA, 8000000, '20200101'); SET @LT = SCOPE_IDENTITY();
INSERT dbo.NHAN_SU (HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
VALUES (N'T7HD bán hàng A', '19960101', N'Nữ', '0982000004', '880000000004', @CVNV, @CNA, 7000000, '20200101'); SET @NVA = SCOPE_IDENTITY();
INSERT dbo.NHAN_SU (HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
VALUES (N'T7HD bán hàng B', '19960101', N'Nam', '0982000005', '880000000005', @CVNV, @CNB, 7000000, '20200101'); SET @NVB = SCOPE_IDENTITY();
INSERT dbo.NHAN_SU (HoTen, NgaySinh, GioiTinh, Sdt, CCCD, MaChucVu, MaCN_HienTai, LuongCoBan, NgayVaoLam)
VALUES (N'T7HD bán hàng đã nghỉ', '19960101', N'Nam', '0982000006', '880000000006', @CVNV, @CNA, 7000000, '20200101'); SET @NVCu = SCOPE_IDENTITY();
INSERT dbo.LICH_SU_DIEU_CHUYEN (MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet)
VALUES (@QL, @CNA, '20200101', NULL, @GD), (@GD, @CNA, '20200101', NULL, @GD),
       (@LT, @CNA, '20200101', NULL, @QL), (@NVA, @CNA, '20200101', NULL, @QL),
       (@NVB, @CNB, '20200101', NULL, @QL), (@NVCu, @CNA, '20200101', DATEADD(DAY, -1, @HomNay), @QL);

DECLARE @Silver INT, @Gold INT, @Plat INT;
INSERT dbo.HANG_HOI_VIEN (TenHang, ChiTieuTu, ChiTieuDen) VALUES (N'Silver', 0, 5000000); SET @Silver = SCOPE_IDENTITY();
INSERT dbo.HANG_HOI_VIEN (TenHang, ChiTieuTu, ChiTieuDen) VALUES (N'Gold', 5000000, 15000000); SET @Gold = SCOPE_IDENTITY();
INSERT dbo.HANG_HOI_VIEN (TenHang, ChiTieuTu, ChiTieuDen) VALUES (N'Platinum', 15000000, NULL); SET @Plat = SCOPE_IDENTITY();

DECLARE @HV1 INT, @HV2 INT, @HV3 INT, @TK1 INT, @TK2 INT;
INSERT dbo.HOI_VIEN (HoTen, SDT, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
VALUES (N'T7HD hội viên 1', '0983000001', '890000000001', N'Nu', '20000101', DATEADD(DAY, -400, SYSUTCDATETIME()), @CNA, @LT); SET @HV1 = SCOPE_IDENTITY();
INSERT dbo.HOI_VIEN (HoTen, SDT, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
VALUES (N'T7HD hội viên 2', '0983000002', '890000000002', N'Nam', '20000101', DATEADD(DAY, -400, SYSUTCDATETIME()), @CNA, @LT); SET @HV2 = SCOPE_IDENTITY();
INSERT dbo.HOI_VIEN (HoTen, SDT, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV)
VALUES (N'T7HD hội viên chưa có Loyalty', '0983000003', '890000000003', N'Nam', '20000101', DATEADD(DAY, -400, SYSUTCDATETIME()), @CNA, @LT); SET @HV3 = SCOPE_IDENTITY();
INSERT dbo.THE_HOI_VIEN (MaHV, MaQR) VALUES (@HV1, 'T7HD-QR-HV1');
INSERT dbo.TAI_KHOAN_LOYALTY (MaHV, MaHang, DiemHienTai) VALUES (@HV1, @Silver, 1000); SET @TK1 = SCOPE_IDENTITY();
INSERT dbo.TAI_KHOAN_LOYALTY (MaHV, MaHang, DiemHienTai) VALUES (@HV2, @Silver, 50);   SET @TK2 = SCOPE_IDENTITY();

DECLARE @DM1 INT, @DM2 INT, @DM3 INT, @SP1 INT, @SP2 INT, @SP3 INT, @SP4 INT;
INSERT dbo.DANH_MUC_SP (TenDM) VALUES (N'T7HD thực phẩm bổ sung'); SET @DM1 = SCOPE_IDENTITY();
INSERT dbo.DANH_MUC_SP (TenDM) VALUES (N'T7HD phụ kiện');         SET @DM2 = SCOPE_IDENTITY();
INSERT dbo.DANH_MUC_SP (TenDM) VALUES (N'T7HD danh mục trống');   SET @DM3 = SCOPE_IDENTITY();
INSERT dbo.SAN_PHAM (TenSP, MaDM, GiaBan) VALUES (N'Whey T7HD', @DM1, 500000);       SET @SP1 = SCOPE_IDENTITY();
INSERT dbo.SAN_PHAM (TenSP, MaDM, GiaBan) VALUES (N'Nước khoáng T7HD', @DM1, 10000); SET @SP2 = SCOPE_IDENTITY();
INSERT dbo.SAN_PHAM (TenSP, MaDM, GiaBan) VALUES (N'Khăn tập T7HD', @DM2, 50000);    SET @SP3 = SCOPE_IDENTITY();
INSERT dbo.SAN_PHAM (TenSP, MaDM, GiaBan) VALUES (N'Bình nước T7HD', @DM2, 80000);   SET @SP4 = SCOPE_IDENTITY();
INSERT dbo.TON_KHO (MaCN, MaSP, SoLuongTon) VALUES (@CNA, @SP1, 10), (@CNA, @SP2, 5), (@CNA, @SP3, 0), (@CNB, @SP1, 7);

DECLARE @UD1 INT, @UD2 INT, @UD3 INT, @G1 INT;
INSERT dbo.UU_DAI_VOUCHER (TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai) VALUES (N'T7HD giảm 50 nghìn', 300, 50000, 30, N'KhaDung');      SET @UD1 = SCOPE_IDENTITY();
INSERT dbo.UU_DAI_VOUCHER (TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai) VALUES (N'T7HD giảm 200 nghìn', 5000, 200000, 30, N'KhaDung');   SET @UD2 = SCOPE_IDENTITY();
INSERT dbo.UU_DAI_VOUCHER (TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai) VALUES (N'T7HD ngừng đổi', 10, 10000, 30, N'NgungApDung');     SET @UD3 = SCOPE_IDENTITY();
INSERT dbo.GOI_DICH_VU (TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien) VALUES (N'T7HD Trọn gói 1 tháng', N'TronGoi', 1, NULL, 600000); SET @G1 = SCOPE_IDENTITY();

SELECT @CNA AS CNA, @CNB AS CNB, @QL AS QL, @GD AS GD, @LT AS LT, @NVA AS NVA, @NVB AS NVB, @NVCu AS NVCu,
       @Silver AS Silver, @Gold AS Gold, @Plat AS Plat, @HV1 AS HV1, @HV2 AS HV2, @HV3 AS HV3, @TK1 AS TK1, @TK2 AS TK2,
       @DM1 AS DM1, @DM2 AS DM2, @DM3 AS DM3, @SP1 AS SP1, @SP2 AS SP2, @SP3 AS SP3, @SP4 AS SP4,
       @UD1 AS UD1, @UD2 AS UD2, @UD3 AS UD3, @G1 AS G1;
'@

$raw = Get-Content -LiteralPath (Join-Path $repoRoot 'sql/01-schema/Final.sql') -Raw -Encoding UTF8
$prefix = [regex]::new('(?is)\A\s*USE\s+master\s*;?\s*\r?\n\s*GO\s*\r?\n(?:\s*IF\s+DB_ID\(''FitLifeHubDB''\)\s+IS\s+NOT\s+NULL\s+DROP\s+DATABASE\s+FitLifeHubDB\s*;)?\s*CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*\r?\n\s*GO\s*\r?\n\s*USE\s+FitLifeHubDB\s*;\s*\r?\n\s*GO\s*\r?\n')
if (-not $prefix.IsMatch($raw)) { throw 'Preamble Final.sql đã đổi; kiểm tra trước khi chạy.' }
$ddl = $prefix.Replace($raw, '', 1)
if ($ddl -match '(?i)\bUSE\s|\bCREATE\s+DATABASE\b') { throw 'DDL còn lệnh đổi/tạo CSDL; dừng.' }

$installOrder = @(
    'sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql',   # Huy
    'sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql',           # Huy
    'sql/04-procedure-function/sp-thanh-toan-chung-hoa-don.sql',
    'sql/04-procedure-function/sp-thanh-toan-ban-le-hoa-don.sql',
    'sql/04-procedure-function/sp-thanh-toan-goi-hoa-don.sql',
    'sql/04-procedure-function/sp-xet-hang-loyalty.sql',
    'sql/04-procedure-function/task7-tra-cuu-ban-goi.sql',
    'sql/04-procedure-function/task7-kho-loyalty.sql',
    'sql/04-procedure-function/task7-quyen-hoa-don.sql')

$master = Connection 'master'
try {
    $master.Open(); Sql "CREATE DATABASE [$testDb];" $master; $created = $true
    Sql "ALTER DATABASE [$testDb] SET COMPATIBILITY_LEVEL = 160;" $master
    $db = Connection $testDb; $db.Open()
    Sql 'SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'
    Batches $ddl
    foreach ($file in $installOrder) { Install $file }
    Write-Output ("SQL Server {0}, compatibility 160, CSDL thử {1}" -f (Scalar "SELECT CONVERT(NVARCHAR(128), SERVERPROPERTY('ProductVersion'));"), $testDb)
    Write-Output ("Collation máy chủ: {0}; collation CSDL thử: {1}" -f (Scalar "SELECT CONVERT(NVARCHAR(128), SERVERPROPERTY('Collation'));"), (Scalar "SELECT CONVERT(NVARCHAR(128), DATABASEPROPERTYEX(DB_NAME(), 'Collation'));"))

    $row = (QueryAll $fixture).Tables[0].Rows[0]
    $f = @{}; foreach ($c in $row.Table.Columns) { $f[$c.ColumnName] = [int]$row[$c.ColumnName] }

    # ================= CN11: tra cứu tồn kho =================
    $r = Rows "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.NVA), @MaCN = $($f.CNA);"
    Check ($r.Count -eq 4 -and [int]($r | Where-Object { $_.MaSP -eq $f.SP1 }).SoLuongTon -eq 10 -and [int]($r | Where-Object { $_.MaSP -eq $f.SP4 }).SoLuongTon -eq 0) 'CN11: NV bán hàng CN A thấy 4 sản phẩm; sản phẩm chưa có dòng tồn hiện 0'
    $r = Rows "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.NVA), @MaCN = $($f.CNA), @MaDM = $($f.DM2);"
    Check ($r.Count -eq 2) 'CN11: lọc theo danh mục phụ kiện còn 2 sản phẩm (BR-CN11-05)'
    $r = Rows "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.NVA), @MaCN = $($f.CNA), @TuKhoa = N'whey';"
    $thucTe = ($r | ForEach-Object { "$($_.MaSP):$($_.TenSP)" }) -join ', '
    Check ($r.Count -eq 1 -and [int]$r[0].MaSP -eq $f.SP1) "CN11: tìm theo từ khóa 'whey' trả đúng sản phẩm Whey (mong đợi MaSP $($f.SP1); thực tế [$thucTe])"
    $r = Rows "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.NVA), @MaCN = $($f.CNA), @TuKhoa = N'nuoc';"
    $thucTe = ($r | ForEach-Object { "$($_.MaSP):$($_.TenSP)" }) -join ', '
    Check ($r.Count -eq 2) "CN11: tìm không dấu 'nuoc' khớp 'Nước khoáng' và 'Bình nước' (thực tế [$thucTe])"
    $r = Rows "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.NVB), @MaCN = $($f.CNB);"
    Check ($r.Count -eq 4 -and [int]($r | Where-Object { $_.MaSP -eq $f.SP1 }).SoLuongTon -eq 7) 'CN11: tồn kho mỗi chi nhánh độc lập (CN B whey = 7)'
    Reject "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.NVA), @MaCN = $($f.CNB);" 59602 'CN11: NV CN A không tra được tồn CN B (BR-CN11-04)'
    Reject "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.NVCu), @MaCN = $($f.CNA);" 59602 'CN11: NV đã hết kỳ công tác bị từ chối'
    Reject "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.LT), @MaCN = $($f.CNA);" 59602 'CN11: lễ tân không dùng chức năng tra tồn kho'
    Reject "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.NVA), @MaCN = $($f.CNA), @MaDM = 999999;" 59603 'CN11: danh mục không tồn tại'

    # ================= CN17: phiếu kho =================
    $r = Rows "DECLARE @P dbo.DS_DONG_PHIEU_KHO, @Ma INT; INSERT @P VALUES ($($f.SP1), 5), ($($f.SP4), 3); EXEC dbo.sp_LapPhieuKho @MaCN = $($f.CNA), @MaNV = $($f.NVA), @LoaiPhieu = N'Nhap', @DanhSach = @P, @MaPhieu = @Ma OUTPUT;"
    $maPhieuNhap = [int]$r[0].MaPhieu
    Check ($r.Count -eq 2 -and [int]($r | Where-Object { $_.MaSP -eq $f.SP1 }).TonTruoc -eq 10 -and [int]($r | Where-Object { $_.MaSP -eq $f.SP1 }).TonSau -eq 15 -and [int]($r | Where-Object { $_.MaSP -eq $f.SP4 }).TonSau -eq 3) 'CN17: phiếu nhập trả tồn trước/sau đúng (whey 10->15, bình nước 0->3)'
    Check ([int](Scalar "SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = $($f.CNA) AND MaSP = $($f.SP1);") -eq 15 -and [int](Scalar "SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = $($f.CNA) AND MaSP = $($f.SP4);") -eq 3 -and [int](Scalar "SELECT COUNT(*) FROM dbo.CHI_TIET_PHIEU_KHO WHERE MaPhieu = $maPhieuNhap;") -eq 2 -and [string](Scalar "SELECT CONCAT(LoaiPhieu, '|', MaCN, '|', MaNV) FROM dbo.PHIEU_KHO WHERE MaPhieu = $maPhieuNhap;") -eq "Nhap|$($f.CNA)|$($f.NVA)") 'CN17: nhập cộng tồn, tạo dòng tồn mới cho sản phẩm chưa có, ghi phiếu và 2 dòng phiếu'
    Check ([int](Scalar "SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = $($f.CNB) AND MaSP = $($f.SP1);") -eq 7) 'CN17: phiếu CN A không đổi tồn CN B (BR-INV02)'
    $r = Rows "DECLARE @P dbo.DS_DONG_PHIEU_KHO, @Ma INT; INSERT @P VALUES ($($f.SP1), -15), ($($f.SP3), 1); EXEC dbo.sp_LapPhieuKho @MaCN = $($f.CNA), @MaNV = $($f.NVA), @LoaiPhieu = N'DieuChinh', @DanhSach = @P, @LyDo = N'Kiểm kê cuối tháng', @MaPhieu = @Ma OUTPUT;"
    Check ([int](Scalar "SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = $($f.CNA) AND MaSP = $($f.SP1);") -eq 0 -and [int](Scalar "SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = $($f.CNA) AND MaSP = $($f.SP3);") -eq 1 -and [string](Scalar "SELECT LyDo FROM dbo.PHIEU_KHO WHERE MaPhieu = $([int]$r[0].MaPhieu);") -eq 'Kiểm kê cuối tháng') 'CN17: điều chỉnh tăng/giảm trong một phiếu, tồn về đúng 0, lưu lý do'
    $p = "DECLARE @P dbo.DS_DONG_PHIEU_KHO, @Ma INT;"
    $call = "EXEC dbo.sp_LapPhieuKho @MaCN = $($f.CNA), @MaNV = $($f.NVA), @DanhSach = @P, @MaPhieu = @Ma OUTPUT"
    Reject "$p INSERT @P VALUES ($($f.SP2), 1); $call, @LoaiPhieu = N'Xuat';" 59611 'CN17: loại phiếu sai (RB-DOM-11)'
    Reject "$p INSERT @P VALUES ($($f.SP2), -1); $call, @LoaiPhieu = N'DieuChinh', @LyDo = N'   ';" 59612 'CN17: điều chỉnh thiếu lý do (RB-ATT-09)'
    Reject "$p $call, @LoaiPhieu = N'Nhap';" 59613 'CN17: phiếu không có dòng (BR-INV05)'
    Reject "$p INSERT @P VALUES ($($f.SP2), NULL); $call, @LoaiPhieu = N'Nhap';" 59614 'CN17: dòng thiếu số lượng'
    Reject "$p INSERT @P VALUES ($($f.SP2), -2); $call, @LoaiPhieu = N'Nhap';" 59615 'CN17: phiếu nhập có số lượng âm (RB-DOM-10)'
    Reject "$p INSERT @P VALUES ($($f.SP2), 0); $call, @LoaiPhieu = N'DieuChinh', @LyDo = N'x';" 59616 'CN17: điều chỉnh số lượng 0 (RB-DOM-10)'
    Reject "$p INSERT @P VALUES ($($f.SP2), 5), ($($f.SP2), -5); $call, @LoaiPhieu = N'DieuChinh', @LyDo = N'x';" 59617 'CN17: một sản phẩm lặp hai dòng (RB-TUP-08), không gom thành 0'
    Reject "$p INSERT @P VALUES (999999, 1); $call, @LoaiPhieu = N'Nhap';" 59619 'CN17: sản phẩm không tồn tại'
    Reject "$p INSERT @P VALUES ($($f.SP2), 1); EXEC dbo.sp_LapPhieuKho @MaCN = $($f.CNA), @MaNV = $($f.LT), @LoaiPhieu = N'Nhap', @DanhSach = @P, @MaPhieu = @Ma OUTPUT;" 59620 'CN17: lễ tân không lập phiếu kho (BR-INV04)'
    Reject "$p INSERT @P VALUES ($($f.SP2), 1); EXEC dbo.sp_LapPhieuKho @MaCN = $($f.CNA), @MaNV = $($f.NVB), @LoaiPhieu = N'Nhap', @DanhSach = @P, @MaPhieu = @Ma OUTPUT;" 59621 'CN17: NV CN B lập phiếu cho CN A (RB-REL-13)'
    Reject "$p INSERT @P VALUES ($($f.SP2), 1); EXEC dbo.sp_LapPhieuKho @MaCN = $($f.CNA), @MaNV = $($f.NVCu), @LoaiPhieu = N'Nhap', @DanhSach = @P, @MaPhieu = @Ma OUTPUT;" 59621 'CN17: NV đã hết kỳ công tác'
    Reject "$p INSERT @P VALUES ($($f.SP2), 1), ($($f.SP1), -1); $call, @LoaiPhieu = N'DieuChinh', @LyDo = N'Hỏng';" 59622 'CN17: điều chỉnh làm tồn âm thì rollback cả phiếu, kể cả dòng hợp lệ (RB-DOM-09)'
    Reject "$p INSERT @P VALUES ($($f.SP3), -1); EXEC dbo.sp_LapPhieuKho @MaCN = $($f.CNB), @MaNV = $($f.NVB), @LoaiPhieu = N'DieuChinh', @DanhSach = @P, @LyDo = N'Mất', @MaPhieu = @Ma OUTPUT;" 59622 'CN17: giảm sản phẩm chưa có dòng tồn tại chi nhánh'

    # CN17: tra cứu phiếu kho đã lập.
    $set = QueryAll "EXEC dbo.sp_TraCuuPhieuKho @MaNV = $($f.NVA), @MaCN = $($f.CNA);"
    $dau = @($set.Tables[0].Rows); $dong = @($set.Tables[1].Rows)
    $pn = $dau | Where-Object { $_.MaPhieu -eq $maPhieuNhap }
    Check ($pn -and $pn.LoaiPhieu -eq 'Nhap' -and [int]$pn.SoDong -eq 2 -and [int]$pn.TongTang -eq 8 -and [int]$pn.TongGiam -eq 0 -and @($dong | Where-Object { $_.MaPhieu -eq $maPhieuNhap }).Count -eq 2 -and @($dau | Where-Object { $_.MaPhieu -ne $maPhieuNhap -and $_.LoaiPhieu -eq 'DieuChinh' -and [int]$_.TongGiam -eq 15 }).Count -ge 1) 'CN17: tra cứu phiếu trả đầu phiếu (số dòng, tổng tăng/giảm) và dòng phiếu của chi nhánh'
    $r = Rows "EXEC dbo.sp_TraCuuPhieuKho @MaNV = $($f.NVA), @MaCN = $($f.CNA), @LoaiPhieu = N'DieuChinh';"
    Check ($r.Count -ge 1 -and @($r | Where-Object { $_.LoaiPhieu -ne 'DieuChinh' }).Count -eq 0) 'CN17: tra cứu lọc theo loại phiếu'
    $r = Rows "EXEC dbo.sp_TraCuuPhieuKho @MaNV = $($f.NVA), @MaCN = $($f.CNA), @MaPhieu = $maPhieuNhap;"
    Check ($r.Count -eq 1 -and [int]$r[0].MaPhieu -eq $maPhieuNhap) 'CN17: tra cứu theo mã phiếu'
    Reject "EXEC dbo.sp_TraCuuPhieuKho @MaNV = $($f.QL), @MaCN = $($f.CNA);" 59633 'CN17: quản lý không xem phiếu kho (chỉ nhân viên bán hàng)'
    Reject "EXEC dbo.sp_TraCuuPhieuKho @MaNV = $($f.NVB), @MaCN = $($f.CNA);" 59633 'CN17: NV CN B không xem phiếu kho CN A'
    Reject "EXEC dbo.sp_TraCuuPhieuKho @MaNV = $($f.LT), @MaCN = $($f.CNA);" 59633 'CN17: lễ tân không xem phiếu kho'
    Reject "EXEC dbo.sp_TraCuuPhieuKho @MaNV = $($f.GD), @MaCN = $($f.CNA);" 59633 'CN17: giám đốc không xem phiếu kho (theo dõi kho qua CN15)'
    Reject "EXEC dbo.sp_TraCuuPhieuKho @MaNV = $($f.NVA), @MaCN = $($f.CNA), @TuNgay = '20261110', @DenNgay = '20261101';" 59631 'CN17: tra cứu phiếu với từ ngày sau đến ngày'
    Reject "EXEC dbo.sp_TraCuuPhieuKho @MaNV = $($f.NVA), @MaCN = $($f.CNA), @LoaiPhieu = N'Xuat';" 59632 'CN17: tra cứu phiếu với loại phiếu sai'

    # Bán lẻ sau nhập kho: hóa đơn dùng đúng tồn mới (hồi quy sp_LapHoaDonBanLe).
    $before = [int](Scalar "SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = $($f.CNA) AND MaSP = $($f.SP4);")
    Sql "DECLARE @DS dbo.DS_SAN_PHAM_BAN, @MaHD INT; INSERT @DS VALUES ($($f.SP4), 2); EXEC dbo.sp_LapHoaDonBanLe @MaCN = $($f.CNA), @MaNV = $($f.NVA), @PhuongThucTT = N'TienMat', @DanhSachSP = @DS, @MaHD = @MaHD OUTPUT;"
    Check ($before -eq 3 -and [int](Scalar "SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaCN = $($f.CNA) AND MaSP = $($f.SP4);") -eq 1) 'CN11/CN17: bán lẻ khách vãng lai trừ đúng tồn vừa nhập (3 -> 1)'

    # ================= CN15: báo cáo tồn kho =================
    $set = QueryAll "EXEC dbo.sp_BaoCaoTonKho @MaNV = $($f.QL), @MaCN = $($f.CNA), @NguongSapHet = 1;"
    $detail = @($set.Tables[0].Rows); $byDm = @($set.Tables[1].Rows)
    $dm3 = $byDm | Where-Object { $_.MaDM -eq $f.DM3 }
    $dm2 = $byDm | Where-Object { $_.MaDM -eq $f.DM2 }
    Check ($detail.Count -eq 4 -and @($detail | Where-Object { $_.SapHet -eq 1 }).Count -eq 3 -and [int]$dm3.SoSanPham -eq 0 -and [int]$dm2.TongSoLuongTon -eq 2 -and [decimal]$dm2.TongGiaTriTheoGiaBan -eq 130000) 'CN15: quản lý CN A xem đủ sản phẩm, đánh dấu sắp hết (<=1), tổng theo danh mục kể cả danh mục trống'
    $set = QueryAll "EXEC dbo.sp_BaoCaoTonKho @MaNV = $($f.GD), @MaCN = $($f.CNB);"
    Check (@($set.Tables[0].Rows).Count -eq 4 -and [int](@($set.Tables[0].Rows) | Where-Object { $_.MaSP -eq $f.SP1 }).SoLuongTon -eq 7) 'CN15: giám đốc xem được chi nhánh khác (Quyên chốt 22/11)'
    Reject "EXEC dbo.sp_BaoCaoTonKho @MaNV = $($f.QL), @MaCN = $($f.CNB);" 59804 'CN15: quản lý CN A không xem CN B (BR-CN15-01)'
    Reject "EXEC dbo.sp_BaoCaoTonKho @MaNV = $($f.NVA), @MaCN = $($f.CNA);" 59803 'CN15: nhân viên bán hàng không xem báo cáo'
    Reject "EXEC dbo.sp_BaoCaoTonKho @MaNV = $($f.QL), @MaCN = $($f.CNA), @NguongSapHet = -1;" 59801 'CN15: ngưỡng âm'
    Reject "EXEC dbo.sp_BaoCaoTonKho @MaNV = $($f.QL), @MaCN = 999999;" 59802 'CN15: chi nhánh không tồn tại'

    # ================= CN13: đổi điểm lấy voucher =================
    $r = Rows "EXEC dbo.sp_DanhSachUuDaiDoiDuoc @MaHV = $($f.HV2);"
    Check ($r.Count -eq 2 -and @($r | Where-Object { $_.DuDiem -eq 1 }).Count -eq 0 -and -not ($r | Where-Object { $_.MaUuDai -eq $f.UD3 })) 'CN13: danh sách chỉ gồm ưu đãi KhaDung, hội viên 50 điểm chưa đủ đổi'
    $r = Rows "DECLARE @Ma INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = $($f.HV1), @MaUuDai = $($f.UD1), @MaDoi = @Ma OUTPUT;"
    $maDoi1 = [int]$r[0].MaDoi
    $hanMongDoi = [datetime](Scalar 'SELECT DATEADD(DAY, 30, CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME())));')
    Check ([int]$r[0].DiemConLai -eq 700 -and [int](Scalar "SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaTK = $($f.TK1);") -eq 700 -and [datetime]$r[0].HanSuDung -eq $hanMongDoi) 'CN13: đổi 300 điểm, còn 700; hạn dùng = ngày đổi (giờ VN) + 30 (BR-LOY08)'
    Check ([string](Scalar "SELECT CONCAT(LoaiBienDong, '|', SoDiem, '|', ISNULL(MaHD, -1), '|', MaDoi) FROM dbo.LICH_SU_TICH_DIEM WHERE MaDoi = $maDoi1;") -eq "TruDiem|300|-1|$maDoi1" -and [decimal](Scalar "SELECT GiaTriGiam FROM dbo.DOI_VOUCHER WHERE MaDoi = $maDoi1;") -eq 50000) 'CN13: ghi đúng một dòng TruDiem gắn lượt đổi, chốt giá trị giảm 50.000 (RB-ATT-15, BR-LOY07)'
    Sql "UPDATE dbo.UU_DAI_VOUCHER SET GiaTriGiam = 99000, SoNgayHieuLuc = 1 WHERE MaUuDai = $($f.UD1);"
    Check ([decimal](Scalar "SELECT GiaTriGiam FROM dbo.DOI_VOUCHER WHERE MaDoi = $maDoi1;") -eq 50000 -and [datetime](Scalar "SELECT HanSuDung FROM dbo.DOI_VOUCHER WHERE MaDoi = $maDoi1;") -eq $hanMongDoi) 'CN13: sửa ưu đãi sau khi đổi không đổi voucher đã chốt (BR-LOY08)'
    Sql "UPDATE dbo.UU_DAI_VOUCHER SET GiaTriGiam = 50000, SoNgayHieuLuc = 30 WHERE MaUuDai = $($f.UD1);"
    Check (@((Rows "EXEC dbo.sp_VoucherDungDuoc @MaHV = $($f.HV1);") | Where-Object { $_.MaDoi -eq $maDoi1 }).Count -eq 1) 'CN13: voucher vừa đổi xuất hiện trong danh sách dùng được khi thanh toán'
    Reject "DECLARE @Ma INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = $($f.HV2), @MaUuDai = $($f.UD1), @MaDoi = @Ma OUTPUT;" 59505 'CN13: không đủ điểm (BR-CN13-01)'
    Reject "DECLARE @Ma INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = $($f.HV1), @MaUuDai = $($f.UD3), @MaDoi = @Ma OUTPUT;" 59504 'CN13: ưu đãi ngừng đổi'
    Reject "DECLARE @Ma INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = $($f.HV1), @MaUuDai = 999999, @MaDoi = @Ma OUTPUT;" 59503 'CN13: ưu đãi không tồn tại'
    Reject "DECLARE @Ma INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = $($f.HV3), @MaUuDai = $($f.UD1), @MaDoi = @Ma OUTPUT;" 59502 'CN13: hội viên chưa có tài khoản Loyalty'
    Reject "DECLARE @Ma INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 999999, @MaUuDai = $($f.UD1), @MaDoi = @Ma OUTPUT;" 59501 'CN13: hội viên không tồn tại'
    Sql "CREATE TRIGGER dbo.trg_Test_LoiGhiDiem ON dbo.LICH_SU_TICH_DIEM AFTER INSERT AS THROW 59999, N'Lỗi thử ghi lịch sử điểm', 1;"
    Reject "DECLARE @Ma INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = $($f.HV1), @MaUuDai = $($f.UD1), @MaDoi = @Ma OUTPUT;" 59999 'CN13: lỗi giữa chừng thì rollback cả lượt đổi, không mất điểm'
    Sql 'DROP TRIGGER dbo.trg_Test_LoiGhiDiem;'

    # ================= CN12: tra cứu Loyalty =================
    Sql @"
DECLARE @Dau DATE = DATEFROMPARTS(YEAR(DATEADD(HOUR, 7, SYSUTCDATETIME())), MONTH(DATEADD(HOUR, 7, SYSUTCDATETIME())), 1);
INSERT dbo.CHI_TIEU_THANG_HOI_VIEN (MaHV, Nam, Thang, TongChiTieu) VALUES
 ($($f.HV1), YEAR(@Dau), MONTH(@Dau), 2000000),
 ($($f.HV1), YEAR(DATEADD(MONTH, -11, @Dau)), MONTH(DATEADD(MONTH, -11, @Dau)), 1000000),
 ($($f.HV1), YEAR(DATEADD(MONTH, -12, @Dau)), MONTH(DATEADD(MONTH, -12, @Dau)), 9000000);
"@
    $set = QueryAll "EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = $($f.HV1);"
    $tq = $set.Tables[0].Rows[0]
    Check ($set.Tables.Count -eq 5 -and [string]$tq.TenHang -eq 'Silver' -and [int]$tq.DiemHienTai -eq 700 -and [decimal]$tq.ChiTieu12Thang -eq 3000000 -and [string]$tq.HangKeTiep -eq 'Gold' -and [decimal]$tq.ChiTieuConThieu -eq 2000000) 'CN12: tổng quan đúng hạng, điểm, chi tiêu 12 tháng (bỏ tháng thứ 13), còn thiếu 2 triệu lên Gold'
    Check (@($set.Tables[1].Rows).Count -eq 2 -and @($set.Tables[2].Rows).Count -eq 1 -and [int]$set.Tables[2].Rows[0].DiemBienDong -eq -300 -and [string]$set.Tables[2].Rows[0].TenUuDai -eq 'T7HD giảm 50 nghìn' -and @($set.Tables[4].Rows).Count -eq 0) 'CN12: 2 tháng chi tiêu trong cửa sổ, lịch sử điểm hiện -300 kèm tên ưu đãi, chưa đổi hạng'
    Reject "EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = 999999;" 59701 'CN12: hội viên không tồn tại'
    Reject "EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = $($f.HV3);" 59702 'CN12: hội viên chưa có tài khoản Loyalty'
    Reject "EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = $($f.HV1), @SoDongToiDa = 0;" 59703 'CN12: số dòng lịch sử ngoài 1–500'

    # ================= CN21: xét hạng (thủ tục job gọi) =================
    Sql "UPDATE dbo.CHI_TIEU_THANG_HOI_VIEN SET TongChiTieu = 4500000 WHERE MaHV = $($f.HV1) AND Nam = YEAR(DATEADD(HOUR, 7, SYSUTCDATETIME())) AND Thang = MONTH(DATEADD(HOUR, 7, SYSUTCDATETIME()));"
    $r = Rows "DECLARE @N INT, @L INT, @X INT; EXEC dbo.sp_XetHangLoyalty @SoTaiKhoanXet = @N OUTPUT, @SoLenHang = @L OUTPUT, @SoXuongHang = @X OUTPUT; SELECT @N AS N, @L AS L, @X AS X;"
    Check ([int]$r[0].N -eq 2 -and [int]$r[0].L -eq 1 -and [int]$r[0].X -eq 0 -and [int](Scalar "SELECT MaHang FROM dbo.TAI_KHOAN_LOYALTY WHERE MaTK = $($f.TK1);") -eq $f.Gold -and [int](Scalar 'SELECT COUNT(*) FROM dbo.LICH_SU_THAY_DOI_HANG;') -eq 1) 'CN21: chi tiêu 12 tháng 5,5 triệu lên Gold, ghi một dòng lịch sử'
    $before = Snapshot
    $null = Rows "DECLARE @N INT, @L INT, @X INT; EXEC dbo.sp_XetHangLoyalty @SoTaiKhoanXet = @N OUTPUT, @SoLenHang = @L OUTPUT, @SoXuongHang = @X OUTPUT; SELECT @N AS N;"
    Check ((Snapshot) -ceq $before) 'CN21: chạy lại cùng đêm không ghi thêm gì'
    $set = QueryAll "EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = $($f.HV1);"
    Check ([string]$set.Tables[0].Rows[0].TenHang -eq 'Gold' -and [string]$set.Tables[0].Rows[0].HangKeTiep -eq 'Platinum' -and [decimal]$set.Tables[0].Rows[0].ChiTieuConThieu -eq 9500000 -and @($set.Tables[4].Rows).Count -eq 1 -and [string]$set.Tables[4].Rows[0].ChieuThayDoi -eq 'LenHang') 'CN12: sau job hiện hạng Gold, còn thiếu 9,5 triệu lên Platinum, lịch sử 1 lần lên hạng'
    if ([int](Scalar "SELECT CONVERT(INT, SERVERPROPERTY('EngineEdition'));") -eq 4) {
        Install 'sql/07-job/job-xet-hang-loyalty.sql'
        Check ($true) 'CN21: script job chạy trên Express chỉ in hướng dẫn, không lỗi'
    } else {
        Write-Output 'SKIP: máy có SQL Server Agent; không tạo job thật trong lượt kiểm thử. Cài job-xet-hang-loyalty.sql thủ công.'
    }

    # ================= Quyền hd_api và login dịch vụ =================
    NewUser 'u_t7_letan' 'flh_le_tan' 'MaNV' $f.LT
    NewUser 'u_t7_nvban' 'flh_nv_ban_hang' 'MaNV' $f.NVA
    NewUser 'u_t7_quanly' 'flh_quan_ly' 'MaNV' $f.QL
    NewUser 'u_t7_hv1' 'flh_hoi_vien' 'MaHV' $f.HV1
    NewUser 'u_t7_hv2' 'flh_hoi_vien' 'MaHV' $f.HV2
    NewUser 'u_t7_chuagan' 'flh_hoi_vien' $null 0
    NewUser 'u_t7_api' 'flh_api' $null 0

    # CN02: lễ tân bán Trọn gói tại quầy qua thủ tục bọc; chi nhánh và người lập lấy từ danh tính.
    $a = AsUser 'u_t7_letan' "DECLARE @DG dbo.DS_GOI_BAN, @MaHD INT, @SoDK INT; INSERT @DG VALUES ($($f.G1), 1); EXEC hd_api.sp_LapHoaDonGoiTaiQuay @MaHV = $($f.HV1), @PhuongThucTT = N'The', @DanhSachGoi = @DG, @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT; SELECT @MaHD AS MaHD, @SoDK AS SoDK;"
    Check ($a.MaLoi -eq 0) "Quyền/CN02: lễ tân bán gói qua hd_api (lỗi: $($a.ThongBao))"
    $maHDQuay = [int]$a.Data.Tables[0].Rows[0].MaHD
    Check ([int]$a.Data.Tables[0].Rows[0].SoDK -eq 1 -and [string](Scalar "SELECT CONCAT(KenhBan, '|', MaCN, '|', MaNV, '|', ThanhTien) FROM dbo.HOA_DON WHERE MaHD = $maHDQuay;") -eq "TaiQuay|$($f.CNA)|$($f.LT)|600000") 'Quyền/CN02: hóa đơn ghi đúng chi nhánh và lễ tân đang đăng nhập, tạo 1 đăng ký'
    $dkCu = [int](Scalar "SELECT MaDK FROM dbo.DANG_KY_GOI WHERE MaHD = $maHDQuay;")

    # CN03: hội viên tự gia hạn online đúng đăng ký của mình.
    $a = AsUser 'u_t7_hv1' "DECLARE @DG dbo.DS_GOI_BAN, @MaHD INT, @SoDK INT; INSERT @DG VALUES ($($f.G1), 1); EXEC hd_api.sp_GiaHanGoiOnline @PhuongThucTT = N'VNPay', @DanhSachGoi = @DG, @MaDKGiaHan = $dkCu, @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT; SELECT @MaHD AS MaHD, @SoDK AS SoDK;"
    Check ($a.MaLoi -eq 0) "Quyền/CN03: hội viên gia hạn online qua hd_api (lỗi: $($a.ThongBao))"
    $maHDOnline = [int]$a.Data.Tables[0].Rows[0].MaHD
    Check ([string](Scalar "SELECT CONCAT(KenhBan, '|', MaCN, '|', ISNULL(MaNV, -1), '|', MaHV) FROM dbo.HOA_DON WHERE MaHD = $maHDOnline;") -eq "Online|$($f.CNA)|-1|$($f.HV1)" -and [int](Scalar "SELECT COUNT(*) FROM dbo.DANG_KY_GOI n JOIN dbo.DANG_KY_GOI c ON c.MaDK = $dkCu WHERE n.MaHD = $maHDOnline AND n.NgayBatDau > c.NgayBatDau;") -eq 1) 'Quyền/CN03: hóa đơn online không có nhân viên, thuộc chi nhánh hội viên; đăng ký mới nối sau đăng ký cũ'
    Check ([int](Scalar "SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaTK = $($f.TK1);") -eq 1900) 'CN02/CN03: mỗi hóa đơn 600.000đ cộng 600 điểm (700 -> 1.900)'

    # CN12, CN13 qua thủ tục bọc của hội viên.
    $a = AsUser 'u_t7_hv1' "DECLARE @Ma INT; EXEC hd_api.sp_DoiDiemLayVoucher @MaUuDai = $($f.UD1), @MaDoi = @Ma OUTPUT;"
    Check ($a.MaLoi -eq 0 -and [int](Scalar "SELECT DiemHienTai FROM dbo.TAI_KHOAN_LOYALTY WHERE MaTK = $($f.TK1);") -eq 1600) 'Quyền/CN13: hội viên đổi voucher cho chính mình (1.900 -> 1.600)'
    $a = AsUser 'u_t7_hv1' "EXEC hd_api.sp_TraCuuLoyaltyCuaToi;"
    Check ($a.MaLoi -eq 0 -and [int]$a.Data.Tables[0].Rows[0].MaHV -eq $f.HV1) 'Quyền/CN12: hội viên xem tài khoản của chính mình'
    $a = AsUser 'u_t7_hv1' "SELECT TOP (1) * FROM dbo.HOA_DON;"
    Check ($a.MaLoi -eq 229) "Quyền: hội viên không đọc trực tiếp bảng HOA_DON (lỗi $($a.MaLoi))"
    $a = AsUser 'u_t7_hv1' "DECLARE @Ma INT; EXEC dbo.sp_DoiDiemLayVoucher @MaHV = $($f.HV2), @MaUuDai = $($f.UD1), @MaDoi = @Ma OUTPUT;"
    Check ($a.MaLoi -eq 229) "Quyền: hội viên không gọi thẳng thủ tục dbo để đổi điểm thay người khác (lỗi $($a.MaLoi))"
    $a = AsUser 'u_t7_hv1' "EXEC hd_api.sp_TraCuuTonKho;"
    Check ($a.MaLoi -eq 229) "Quyền: hội viên không có quyền tra tồn kho (lỗi $($a.MaLoi))"
    $a = AsUser 'u_t7_chuagan' "EXEC hd_api.sp_TraCuuLoyaltyCuaToi;"
    Check ($a.MaLoi -eq 59921) "Quyền: user chưa ánh xạ danh tính bị từ chối (lỗi $($a.MaLoi))"

    # Xem hóa đơn theo phạm vi.
    $a = AsUser 'u_t7_hv1' "EXEC hd_api.sp_XemHoaDon @MaHD = $maHDQuay;"
    Check ($a.MaLoi -eq 0) 'Quyền: hội viên xem hóa đơn của mình'
    $a = AsUser 'u_t7_hv2' "EXEC hd_api.sp_XemHoaDon @MaHD = $maHDQuay;"
    Check ($a.MaLoi -eq 59925) "Quyền: hội viên khác không xem được hóa đơn (lỗi $($a.MaLoi))"
    $a = AsUser 'u_t7_nvban' "EXEC hd_api.sp_XemHoaDon @MaHD = $maHDQuay;"
    Check ($a.MaLoi -eq 0) 'Quyền: nhân viên chi nhánh A xem hóa đơn chi nhánh A'

    # CN11, CN17 qua thủ tục bọc của nhân viên bán hàng.
    $a = AsUser 'u_t7_nvban' "EXEC hd_api.sp_TraCuuTonKho @TuKhoa = N'nước';"
    Check ($a.MaLoi -eq 0 -and $a.Data.Tables[0].Rows.Count -ge 1) 'Quyền/CN11: NV bán hàng tra tồn chi nhánh mình qua hd_api'
    $a = AsUser 'u_t7_nvban' "DECLARE @P dbo.DS_DONG_PHIEU_KHO, @Ma INT; INSERT @P VALUES ($($f.SP2), 4); EXEC hd_api.sp_LapPhieuKho @LoaiPhieu = N'Nhap', @DanhSach = @P, @MaPhieu = @Ma OUTPUT;"
    Check ($a.MaLoi -eq 0 -and [string](Scalar "SELECT TOP (1) CONCAT(MaCN, '|', MaNV) FROM dbo.PHIEU_KHO ORDER BY MaPhieu DESC;") -eq "$($f.CNA)|$($f.NVA)") "Quyền/CN17: phiếu kho lấy chi nhánh và người lập từ danh tính (lỗi: $($a.ThongBao))"
    $a = AsUser 'u_t7_nvban' "EXEC hd_api.sp_TraCuuPhieuKho;"
    Check ($a.MaLoi -eq 0 -and $a.Data.Tables[0].Rows.Count -ge 1) 'Quyền/CN17: NV bán hàng tra cứu phiếu kho chi nhánh mình qua hd_api'
    $a = AsUser 'u_t7_letan' "EXEC hd_api.sp_TraCuuPhieuKho;"
    Check ($a.MaLoi -eq 229) "Quyền/CN17: lễ tân không được cấp quyền tra cứu phiếu kho (lỗi $($a.MaLoi))"
    $a = AsUser 'u_t7_letan' "EXEC hd_api.sp_TraCuuTonKho;"
    Check ($a.MaLoi -eq 229) "Quyền/CN11: lễ tân không được cấp quyền tra tồn kho (lỗi $($a.MaLoi))"
    $a = AsUser 'u_t7_letan' "DECLARE @Ma INT; EXEC hd_api.sp_DoiDiemLayVoucher @MaUuDai = $($f.UD1), @MaDoi = @Ma OUTPUT;"
    Check ($a.MaLoi -eq 229) "Quyền/CN13: lễ tân không đổi điểm thay hội viên (lỗi $($a.MaLoi))"

    # CN15 qua thủ tục bọc của quản lý.
    $a = AsUser 'u_t7_quanly' "EXEC hd_api.sp_BaoCaoTonKho @MaCN = $($f.CNA);"
    Check ($a.MaLoi -eq 0) 'Quyền/CN15: quản lý xem báo cáo chi nhánh mình'
    $a = AsUser 'u_t7_quanly' "EXEC hd_api.sp_BaoCaoTonKho @MaCN = $($f.CNB);"
    Check ($a.MaLoi -eq 59804) "Quyền/CN15: quản lý không xem chi nhánh khác (lỗi $($a.MaLoi))"

    # Login dịch vụ API: gọi thủ tục nghiệp vụ, không đọc bảng, không gọi thủ tục nội bộ.
    $a = AsUser 'u_t7_api' "EXEC dbo.sp_TraCuuTonKho @MaNV = $($f.NVA), @MaCN = $($f.CNA);"
    Check ($a.MaLoi -eq 0) "Quyền: login dịch vụ API gọi được thủ tục nghiệp vụ (lỗi: $($a.ThongBao))"
    $a = AsUser 'u_t7_api' "SELECT TOP (1) * FROM dbo.TON_KHO;"
    Check ($a.MaLoi -eq 229) "Quyền: login dịch vụ API không đọc trực tiếp bảng (lỗi $($a.MaLoi))"
    $a = AsUser 'u_t7_api' "EXEC dbo.sp_XetHangLoyalty;"
    Check ($a.MaLoi -eq 229) "Quyền: login dịch vụ API không chạy xét hạng (lỗi $($a.MaLoi))"

    # ================= Cài lại =================
    $before = Snapshot
    Install 'sql/04-procedure-function/task7-kho-loyalty.sql'
    Install 'sql/04-procedure-function/task7-quyen-hoa-don.sql'
    Check ((Snapshot) -ceq $before) 'Cài lại hai file Task 7 không đổi dữ liệu'
} finally {
    if ($db) { $db.Dispose() }
    [System.Data.SqlClient.SqlConnection]::ClearAllPools()
    try {
        if ($created) {
            if ($testDb -cnotmatch '^FitLife_Task7_HD_Test_[0-9a-f]{32}$') { throw 'Tên CSDL cleanup không hợp lệ; dừng.' }
            if ($master.State -ne 'Open') { $master.Close(); $master.Open() }
            Sql "ALTER DATABASE [$testDb] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$testDb];" $master
            Write-Output "Đã xóa đúng CSDL thử của lượt này: $testDb"
        }
    } finally { $master.Dispose() }
}
Write-Output "SUCCESS: $script:passes kiểm tra Task 7 Quyên trên CSDL cô lập; không phải dữ liệu chung hoặc benchmark."
