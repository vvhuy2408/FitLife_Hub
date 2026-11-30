# Hướng dẫn tái lập CSDL FitLife Hub

Dựng lại toàn bộ CSDL của nhóm (phần Huy, Vỹ, Quyên, Mỹ) từ CSDL trống, kèm web demo.

Yêu cầu: SQL Server 2022 trở lên (có SQL Server Agent), `sqlcmd` trong PATH, Node.js 22.12 trở lên, ODBC Driver 17 for SQL Server, Windows PowerShell. Chạy tại gốc repo.

## 1. Khai báo (chạy lại mỗi khi mở cửa sổ PowerShell mới)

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

## 2. Cài CSDL

| Bước | Phần | Lệnh | Kết quả mong muốn |
| --- | --- | --- | --- |
| 1 | Schema và seed nhỏ chung | `.\scripts\nap-task5-chung.ps1 -ServerInstance $S -TenCsdl $DB` | In `Da nap xong`; `HOA_DON` 46 dòng, `HOI_VIEN` 14 dòng |
| 2 | Huy: hội viên, thẻ, check-in, đăng ký gói, Spa, quyền | `cai sql/04-procedure-function/cai-task7-hoi-vien.sql` | Không lỗi |
| 3 | Quyên: bán lẻ, Loyalty, kho, quyền hóa đơn | `'sp-thanh-toan-ban-le-hoa-don','sp-xet-hang-loyalty','task7-kho-loyalty','task7-quyen-hoa-don' \| % { cai "sql/04-procedure-function/$_.sql" }` | Không lỗi |
| 4 | Vỹ: lịch PT, buổi tập, InBody, đánh giá, mục tiêu, trigger, quyền | `cai sql/04-procedure-function/cai-task7-pt.sql` | Không lỗi |
| 5 | Mỹ: điều chuyển, hoa hồng, báo cáo, thiết bị, index báo cáo | Đoạn lệnh mục 2.1 | Chỉ in các dòng `Cài ...` |
| 6 | Job 00:00 xét hạng, 01:00 tổng hợp KB5 | `cai sql/07-job/job-xet-hang-loyalty.sql`<br>`cai sql/07-job/job-tong-hop-kb5-01h00-vn.sql` | In tên 2 job có đuôi `FitLife_Task7_Chot` |
| 7 | Màn lễ tân web và voucher demo | `.\scripts\cai-task8-quyen.ps1 -ServerInstance $S -TenCsdl $DB` | In bảng voucher demo của HV_A, HV_B |

### 2.1. Bước 5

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

## 3. Kiểm tra đủ 4 phần

```powershell
sqlcmd -S $S -E -C -d $DB -Q "SELECT name FROM sys.procedures WHERE name IN ('sp_KiemTraCheckIn','sp_DatLichHenSpa','sp_DatLichHenPT','sp_HoanThanhBuoiPT','sp_LapHoaDonGoi','sp_XetHangLoyalty','sp_DieuChuyenNhanSu','sp_BaoCaoDoanhThu') ORDER BY name; SELECT name FROM msdb.dbo.sysjobs WHERE name LIKE N'%$DB'"
```

Kết quả mong muốn: 8 thủ tục (2 của mỗi người) và 2 job.

## 4. Kiểm thử

| Phần | Lệnh | Kết quả mong muốn |
| --- | --- | --- |
| Quyên (seed chung) | `cai sql/06-benchmark/kb3-doi-soat.sql` | Bảng `KiemTra` 0 dòng |
| Quyên (seed chung) | `cai sql/06-benchmark/kb3-thu-thanh-toan.sql` | 23/23 |
| Quyên (seed chung) | `cai sql/06-benchmark/kb3-thu-xet-hang.sql` | 9/9 |
| Quyên (CSDL riêng) | `.\scripts\test-task7-hoa-don.ps1 -ServerInstance $S` | `SUCCESS: 76 kiểm tra` |
| Vỹ (CSDL riêng) | `.\scripts\test-task7-pt-seed-chung.ps1 -ServerInstance $S -OutputDirectory minh-chung/task7-pt/tai-lap` | Các dòng `PASS`, không có lỗi |
| Huy (CSDL riêng) | `.\scripts\test-task7-hoi-vien-bo-sung.ps1 -ServerInstance $S` | `PASS <số ca>; Database retained: ...` |

Các bộ "CSDL riêng" tự tạo CSDL tên GUID, không đụng `FitLife_Task7_Chot`. Thư mục minh chứng của Vỹ phải là thư mục mới ở mỗi lượt chạy.

## 5. Chạy web demo

| Bước | Lệnh (thư mục) | Kết quả mong muốn |
| --- | --- | --- |
| 1 | Sửa `web/backend/.env`: `MSSQL_SERVER=localhost`, `MSSQL_DATABASE=FitLife_Task7_Chot` | — |
| 2 | `npm ci` (`web/backend` và `web/frontend`, lần đầu) | `found 0 vulnerabilities` |
| 3 | `npm run login-account -- le-tan NhanSu 49`<br>`npm run login-account -- ban-hang NhanSu 55` (`web/backend`) | In mật khẩu một lần, chép lại ngay |
| 4 | `npm run server` (`web/backend`) | `Backend local: http://127.0.0.1:3000/api` |
| 5 | `npm run dev -- --host 127.0.0.1` (`web/frontend`) | Mở được `http://127.0.0.1:5173`, đăng nhập được |

Mở web đúng địa chỉ `http://127.0.0.1:5173`, không dùng `localhost`.

## 6. Dựng lại từ đầu

```powershell
sqlcmd -S $S -E -C -Q "ALTER DATABASE [$DB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$DB];"
```

Lệnh xóa hẳn CSDL. Sau đó chạy lại từ mục 2, bước 1.
