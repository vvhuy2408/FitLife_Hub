# Hướng dẫn tái lập bộ cài CSDL FitLife Hub (Task 7)

SCRUM-86 · Quyên · lập ngày 29/11/2026, theo đúng lượt dựng lại thành công trên máy `ntqqqq`.

Mục đích: dựng lại toàn bộ CSDL (schema, seed nhỏ, nghiệp vụ, quyền, job) từ CSDL trống trên một máy bất kỳ, và biết kết quả đúng trông như thế nào ở từng bước. Dùng cho buổi dựng lại trên máy khác ngày 09/12.

## 1. Môi trường

| Thành phần | Yêu cầu | Đã chạy |
| --- | --- | --- |
| SQL Server | 2022 trở lên, compatibility 160 | 2025 Developer `17.0.1000.7` |
| SQL Server Agent | Cần để cài 2 job thật. Bản Express không có Agent: file job chỉ in hướng dẫn, gọi tay thủ tục để thử | Có |
| sqlcmd | Có trong `PATH` | Có |
| Đăng nhập | Windows Authentication, có quyền tạo CSDL | Có |
| Shell | **Windows PowerShell 5.1 hoặc PowerShell 7**. Không dùng Git Bash cho các lệnh dưới đây | PowerShell 5.1 |
| Thư mục chạy | Gốc repo `FitLife_Hub` | |

## 2. Khai báo một lần cho cả phiên PowerShell

```powershell
$S  = 'localhost'                 # instance SQL Server
$DB = 'FitLife_Task7_Chot'        # tên CSDL dựng lại

function cai($f) {
    sqlcmd -S $S -E -C -I -f 65001 -d $DB -b -i $f
    if ($LASTEXITCODE) { throw "Lỗi $f" }
}

# Dùng cho file còn dòng "USE FitLifeHubDB;" ở đầu (xem mục 6)
function caiBoUse($f) {
    $tmp = Join-Path $env:TEMP ([IO.Path]::GetFileName($f))
    Get-Content $f -Encoding UTF8 | Where-Object { $_ -notmatch '^\s*USE\s+FitLifeHubDB' } | Set-Content $tmp -Encoding UTF8
    cai $tmp
}
```

`-I` là bắt buộc: thiếu nó, thủ tục ghi vào bảng có filtered index (`HOA_DON`, `LICH_HEN_PT`…) sẽ lỗi 1934 khi chạy.

## 3. Thứ tự cài

| Bước | Lệnh | Cài gì | Kết quả đúng |
| --- | --- | --- | --- |
| 1 | `.\scripts\nap-task5-chung.ps1 -ServerInstance $S -TenCsdl $DB` | Tạo CSDL mới, `Final.sql`, seed nhỏ của cả nhóm | In bảng KB1 AUTH (7 dòng, 3 `True`), số dòng từng bảng (`HOA_DON` 46, `HOI_VIEN` 14, `NHAN_SU` 60…) và `Da nap xong` |
| 2 | `cai sql/04-procedure-function/cai-task7-hoi-vien.sql` | Huy: đăng ký gói, check-in, thanh toán gói, Spa, thẻ, tra cứu, quyền | Không in lỗi |
| 3 | `'sp-thanh-toan-ban-le-hoa-don','sp-xet-hang-loyalty','task7-kho-loyalty','task7-quyen-hoa-don' \| % { cai "sql/04-procedure-function/$_.sql" }` | Quyên: bán lẻ, xét hạng, kho, Loyalty, quyền `hd_api` | Không in lỗi |
| 4 | `cai sql/04-procedure-function/cai-task7-pt.sql` | Vỹ: lịch PT, hoàn thành buổi, InBody, đánh giá, mục tiêu, trigger, quyền | Không in lỗi |
| 5 | Vòng lặp ở mục 3.1 | Mỹ: trigger điều chuyển/hoa hồng, báo cáo, CN14–CN19, index báo cáo | Chỉ in các dòng `Cài ...`, **không** có `Changed database context to 'FitLifeHubDB'` |
| 6 | `cai sql/07-job/job-xet-hang-loyalty.sql`<br>`cai sql/07-job/job-tong-hop-kb5-01h00-vn.sql` | Job 00:00 xét hạng (CN21), job 01:00 tổng hợp KB5 | Mỗi file in tên job có đuôi tên CSDL, giờ chạy theo giờ máy chủ và độ lệch UTC 7 |

### 3.1. Bước 5: file của Mỹ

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

Thứ tự lấy từ `scripts/test-task8-phan-he-4.ps1`. Khi Mỹ đã bỏ dòng `USE FitLifeHubDB;` khỏi các file này, đổi `caiBoUse` thành `cai`.

Kiểm tra bước 5 cài đúng CSDL:

```powershell
sqlcmd -S $S -E -C -d $DB -Q "SELECT name FROM sys.objects WHERE name IN ('sp_DieuChuyenNhanSu','sp_BaoCaoDoanhThu','trg_LICH_SU_DIEU_CHUYEN_CheckOverlap','trg_CHINH_SACH_HOA_HONG_CheckOverlap')"
```

Phải trả đủ 4 dòng.

### 3.2. Tùy chọn: phần web demo (Task 8)

```powershell
.\scripts\cai-task8-quyen.ps1 -ServerInstance $S -TenCsdl $DB
```

Cài lại các thủ tục màn lễ tân (chạy lại an toàn, `CREATE OR ALTER`) và nạp voucher demo còn hạn. Sau đó đặt `MSSQL_DATABASE=FitLife_Task7_Chot` trong `web/backend/.env`.

## 4. Kiểm thử sau khi cài

| Lệnh | Kiểm gì | Kết quả ngày 29/11/2026 |
| --- | --- | --- |
| `cai sql/06-benchmark/kb3-doi-soat.sql` | Trạng thái đầu KB3 trên seed chung (chỉ đọc) | Phần 2 (`KiemTra`) trả 0 dòng |
| `cai sql/06-benchmark/kb3-thu-thanh-toan.sql` | Bán lẻ, gói, vé Spa, voucher, Loyalty; mỗi ca tự rollback | 23/23 |
| `cai sql/06-benchmark/kb3-thu-xet-hang.sql` | Xét hạng lên/xuống/giữ/sát ngưỡng, chạy lại, ngưỡng hở; tự rollback | 9/9 |
| `.\scripts\test-task7-hoa-don.ps1 -ServerInstance $S` | Toàn bộ phần Quyên và quyền, trên CSDL GUID riêng rồi tự xóa | 76/76 (`SKIP` job khi máy có Agent là bình thường) |

`kb3-thu-xet-hang.sql` in 4 dòng `Warning: Null value is eliminated...` từ bước đọc ngưỡng hạng; không ảnh hưởng kết quả.

Kiểm thử phần Huy, Vỹ, Mỹ: chạy bộ test của từng người theo hướng dẫn riêng (`huong-dan-task7-hoi-vien.md`, `huong-dan-task7-pt.md`, `test-task8-phan-he-4.ps1`). Chú ý: `test-task8-phan-he-4.ps1` mặc định dùng CSDL `FitLifeHubDB`; truyền `-TenCsdl $DB` để chạy trên bản dựng lại.

Bảng đối chiếu từng quy tắc với nơi thực thi và file kiểm thử: [doi-chieu-rb-br.md](../docs/bao-cao/doi-chieu-rb-br.md).

## 5. Khôi phục dữ liệu thử

- **Seed nhỏ:** các file kiểm thử KB3 tự rollback, không làm đổi seed. Nếu đã thao tác tay (web demo, gọi thủ tục ghi), dựng lại từ đầu: xóa CSDL rồi chạy lại mục 3. Lệnh xóa **không hoàn tác được**, kiểm tra đúng tên trước khi chạy:
  ```powershell
  sqlcmd -S $S -E -C -Q "ALTER DATABASE [$DB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$DB];"
  ```
  `nap-task5-chung.ps1` từ chối chạy nếu CSDL đã tồn tại, nên không thể nạp đè nhầm.
- **Bộ lớn Task 9:** `.\scripts\tao-task9-chung.ps1 -ServerInstance $S -QuyMo Lon` luôn tạo CSDL mới `FitLife_Task9_Chung_Lon_<mã>` (khoảng 3 phút, PASS 50/50 và PT 17/17). Sau khi dựng phải cài lại `sp-xet-hang-loyalty.sql` bản mới vào CSDL này. Phép đo A/B KB3 chỉ đọc nên không cần khôi phục giữa các lượt.

## 6. Lỗi đã gặp khi dựng lại và cách xử lý

| Hiện tượng | Nguyên nhân | Xử lý |
| --- | --- | --- |
| Bước 5 in `Changed database context to 'FitLifeHubDB'` | 13 file của Mỹ có `USE FitLifeHubDB;` ở dòng 1, nên cài nhầm sang CSDL khác | Dùng `caiBoUse`; đã báo Mỹ bỏ dòng này |
| `test-task7-hoa-don.ps1` báo `Preamble Final.sql đã đổi` | `Final.sql` có thêm `IF DB_ID('FitLifeHubDB') IS NOT NULL DROP DATABASE` ở đầu | Đã sửa regex dòng 170 của script để chấp nhận đoạn này |
| Lỗi 1934 khi gọi thủ tục ghi `HOA_DON` | Cài thủ tục bằng `sqlcmd` thiếu `-I` | Luôn cài bằng hàm `cai` |
| `The '<' operator is reserved` | Gõ nguyên chỗ điền `<tên ...>` trong lệnh mẫu | Thay bằng giá trị thật |
| `bash: =: command not found` hoặc Bash chạy file `.sql` như lệnh | Dán lệnh PowerShell vào Git Bash | Chạy trong PowerShell |
| Tên job hiện `x�t h?ng` | Console sqlcmd không hiển thị được tiếng Việt | Chỉ là hiển thị; xem tên đúng trong SSMS → SQL Server Agent → Jobs |

**Cảnh báo:** `Final.sql` hiện tự `DROP DATABASE FitLifeHubDB` khi chạy nguyên file. Không mở và chạy trực tiếp file này nếu `FitLifeHubDB` còn dữ liệu cần giữ; các script dựng lại ở trên đều cắt phần mở đầu này.

## 7. Điểm còn mở cho nhóm

- Mỹ bỏ `USE FitLifeHubDB;` ở 13 file trong mục 3.1.
- Ba bảng ánh xạ danh tính SQL (`sp_DanhTinh` có 3 bản theo schema của Huy, Vỹ, Quyên; Vỹ dùng `PT_DANH_TINH_SQL` và role `flh_task7_*`) cần gộp về một bảng và thống nhất tên role.
- Mã lỗi 58001 đang dùng trùng giữa `sp_BaoCaoDoanhThu12ChiNhanh6Thang` (Mỹ) và `sp_HoanThanhBuoiPT` (Vỹ).
- Các quy tắc thực thi một phần hoặc lệch câu chữ: xem mục "Việc cần nhóm xử lý" trong [doi-chieu-rb-br.md](../docs/bao-cao/doi-chieu-rb-br.md).
