# Hướng dẫn tái lập CSDL FitLife Hub

Dựng lại toàn bộ CSDL của nhóm (phần Huy, Vỹ, Quyên, Mỹ) từ CSDL trống với seed nhỏ, kèm web demo.

Yêu cầu: SQL Server 2022 trở lên (có SQL Server Agent), `sqlcmd` trong PATH, Node.js 22.12 trở lên, ODBC Driver 17 for SQL Server, Windows PowerShell. Chạy tại gốc repo.

Mọi lệnh dưới đây chép nguyên khung vào PowerShell.

## 1. Khai báo

Chạy lại mỗi khi mở cửa sổ PowerShell mới.

```powershell
$S  = 'localhost'
$DB = 'FitLife_Task7_Chot'

function cai($f) {
    sqlcmd -S $S -E -C -I -f 65001 -d $DB -b -i $f
    if ($LASTEXITCODE) { throw "Lỗi $f" }
}

function caiBoUse($f) {
    $tmp = Join-Path $env:TEMP ([IO.Path]::GetFileName($f))
    Get-Content $f -Encoding UTF8 | Where-Object { $_ -notmatch '^\s*USE\s+FitLifeHubDB' } | Set-Content $tmp -Encoding UTF8
    cai $tmp
}
```

## 2. Xóa CSDL cũ (nếu có)

```powershell
sqlcmd -S $S -E -C -Q "IF DB_ID(N'$DB') IS NOT NULL BEGIN ALTER DATABASE [$DB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$DB]; END"
```

Kết quả mong muốn: không in lỗi.

## 3. Cài CSDL

**Bước 1. Schema và seed nhỏ chung**

```powershell
.\scripts\nap-task5-chung.ps1 -ServerInstance $S -TenCsdl $DB
```

Kết quả mong muốn: in `Da nap xong`; `HOA_DON` 46 dòng, `HOI_VIEN` 14 dòng.

**Bước 2. Huy: hội viên, thẻ, check-in, đăng ký gói, Spa, quyền**

```powershell
cai sql/04-procedure-function/cai-task7-hoi-vien.sql
```

**Bước 3. Quyên: bán lẻ, Loyalty, kho, quyền hóa đơn**

```powershell
foreach ($t in 'sp-thanh-toan-ban-le-hoa-don','sp-xet-hang-loyalty','task7-kho-loyalty','task7-quyen-hoa-don') {
    cai "sql/04-procedure-function/$t.sql"
}
```

**Bước 4. Vỹ: lịch PT, buổi tập, InBody, đánh giá, mục tiêu, trigger, quyền**

```powershell
cai sql/04-procedure-function/cai-task7-pt.sql
```

**Bước 5. Mỹ: điều chuyển, hoa hồng, báo cáo, thiết bị, index báo cáo**

```powershell
$ph4 = @(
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
  'sql/02-index/index-chi-nhanh-bao-cao.sql'
)
foreach ($f in $ph4) { Write-Host "Cài $f"; caiBoUse $f }
```

Kết quả mong muốn: chỉ in các dòng `Cài ...`.

**Bước 6. Job 00:00 xét hạng và 01:00 tổng hợp KB5**

```powershell
cai sql/07-job/job-xet-hang-loyalty.sql
cai sql/07-job/job-tong-hop-kb5-01h00-vn.sql
```

Kết quả mong muốn: in tên 2 job có đuôi `FitLife_Task7_Chot`.

**Bước 7. Màn lễ tân web và voucher demo**

```powershell
.\scripts\cai-task8-quyen.ps1 -ServerInstance $S -TenCsdl $DB
```

Kết quả mong muốn: in bảng voucher demo của HV_A, HV_B.

Bước 2–7 không báo lỗi thì không in `Lỗi ...`; các dòng thông báo khác của SQL là bình thường.

## 4. Kiểm tra đủ 4 phần

```powershell
sqlcmd -S $S -E -C -d $DB -Q "SELECT SCHEMA_NAME(schema_id) + '.' + name AS ThuTuc FROM sys.procedures WHERE name IN ('sp_KiemTraCheckIn','sp_DatLichHenSpa','sp_DatLichHenPT','sp_HoanThanhBuoiPT','sp_LapHoaDonGoi','sp_XetHangLoyalty','sp_DieuChuyenNhanSu','sp_BaoCaoDoanhThu') ORDER BY name, ThuTuc; SELECT name FROM msdb.dbo.sysjobs WHERE name LIKE N'%$DB'"
```

Kết quả mong muốn: 11 dòng thủ tục và 2 job. Gồm 8 thủ tục `dbo` (2 của mỗi người) và 3 bản gọi qua quyền `hv_api.sp_DatLichHenSpa`, `pt_api.sp_DatLichHenPT`, `pt_api.sp_HoanThanhBuoiPT`. Tên job có thể hiện dấu `?` thay chữ có dấu do cửa sổ PowerShell, không phải lỗi.

## 5. Kiểm thử

Trên CSDL vừa dựng (phần Quyên):

```powershell
cai sql/06-benchmark/kb3-doi-soat.sql        # bảng KiemTra 0 dòng
cai sql/06-benchmark/kb3-thu-thanh-toan.sql  # 23/23
cai sql/06-benchmark/kb3-thu-xet-hang.sql    # 9/9
```

Các bộ tự tạo CSDL riêng tên GUID, không đụng `FitLife_Task7_Chot`:

```powershell
.\scripts\test-task7-hoa-don.ps1 -ServerInstance $S
# Quyên: SUCCESS: 87 kiểm tra

.\scripts\test-task7-pt-seed-chung.ps1 -ServerInstance $S -OutputDirectory minh-chung/task7-pt/tai-lap
# Vỹ: các dòng PASS, không có lỗi. Thư mục minh chứng phải là thư mục mới ở mỗi lượt chạy.

.\scripts\test-task7-hoi-vien-bo-sung.ps1 -ServerInstance $S
# Huy: PASS <số ca>; Database retained: ...
```

## 6. Chạy web demo

**Bước 1.** Sửa `web/backend/.env`: `MSSQL_SERVER=localhost`, `MSSQL_DATABASE=FitLife_Task7_Chot`.

**Bước 2.** Cài thư viện (lần đầu). Kết quả mong muốn: `found 0 vulnerabilities`.

```powershell
cd web/backend;  npm ci
cd ../frontend;  npm ci
cd ../..
```

**Bước 3.** Tạo tài khoản đăng nhập cho 5 nhóm vai trò. Mỗi lệnh in mật khẩu một lần, chép lại ngay. Mỗi tên đăng nhập chỉ gắn với một người, không dùng chung.

```powershell
cd web/backend
npm run login-account -- le-tan   NhanSu 49    # Lễ tân: bán gói, check-in
npm run login-account -- ban-hang NhanSu 55    # Nhân viên bán hàng: bán lẻ, phiếu kho
npm run login-account -- quan-ly  NhanSu 3     # Quản lý CN 1: báo cáo, tồn kho CN15
npm run login-account -- giam-doc NhanSu 1     # Giám đốc: báo cáo toàn chuỗi
npm run login-account -- hv-a     HoiVien 8    # Hội viên có voucher, điểm, hóa đơn
npm run login-account -- hv-pt    HoiVien 1    # Hội viên có gói PT, lịch PT
```

Kết quả mong muốn: mỗi dòng in `Đã tạo <tên> (<vai trò>, mã <số>)` rồi mật khẩu. Nếu báo `Tên đăng nhập đã được tạo`: tài khoản đó đã có; muốn tạo lại toàn bộ thì xóa `web/backend/.local/accounts.json` rồi chạy lại.

**Bước 4.** Chạy backend (cửa sổ 1). Kết quả mong muốn: `Backend local: http://127.0.0.1:3000/api`.

```powershell
cd web/backend
npm run server
```

**Bước 5.** Chạy frontend (cửa sổ 2), mở `http://127.0.0.1:5173` (không dùng `localhost`).

```powershell
cd web/frontend
npm run dev -- --host 127.0.0.1
```
