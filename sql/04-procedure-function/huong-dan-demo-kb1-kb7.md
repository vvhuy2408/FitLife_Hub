# Demo 22/11/2026 — KB1 và KB7 trên seed chung

Hạn SCRUM-68 và SCRUM-72 là 22/11/2026 theo bàn giao của Huy. Tài liệu ghi kết quả của lần chạy SQL và hợp đồng để Mỹ nối màn check-in.

## Chạy lại demo SQL

Từ thư mục gốc repo, nạp lại seed bằng tên CSDL thử mới trên SQL Server đã có sẵn. Script bán gói ghi dữ liệu thật vào CSDL thử và yêu cầu hội viên mẫu chưa có gói đang hiệu lực. Mỗi lượt chạy lại đầy đủ dùng một CSDL mới.

```powershell
$demoDb = 'FitLife_Task7_Demo2211'
.\scripts\nap-task5-chung.ps1 -ServerInstance localhost -TenCsdl $demoDb
if (-not $?) { throw 'Không nạp được seed chung.' }

$demoFiles = @(
    'sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql'
    'sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql'
    'sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql'
    'scripts/task7-kb1-seed-chung.sql'
)
foreach ($file in $demoFiles) {
    sqlcmd -S localhost -E -C -d $demoDb -I -b -f 65001 -W -s '|' -i $file
    if ($LASTEXITCODE -ne 0) { throw "Lỗi ở $file" }
}
```

`-I` bật `QUOTED_IDENTIFIER` khi cài thủ tục và chạy demo, cần cho thao tác ghi vào bảng có filtered index. SQL dùng ngày hiện tại theo giờ Việt Nam. Khi demo qua web, cài ba file đầu rồi thực hiện thao tác mua gói và quét QR qua ứng dụng. File cuối ở trên là phương án thử riêng ở tầng SQL, tự thực hiện cả hai lượt quét nên sẽ dùng mất trạng thái “trước khi mua”.

Để chạy KB7, mở bốn file `kb7-*.sql` ở [thư mục benchmark](../06-benchmark/), điền `MaHV` từ kết quả KB1. Với ba truy vấn có khoảng ngày, chọn cận trên **sau ngày check-in**, vì cận trên bị loại trừ. Dùng một hội viên khác làm đối chứng.

## Kết quả thực chạy ngày 14/11/2026

SQL Server local `localhost`, phiên bản 17.0.1155.3, compatibility 160. Seed nạp mới vào `FitLife_Task7_20261114_e4f4286` từ commit `e4f4286` qua [nap-task5-chung.ps1](../../scripts/nap-task5-chung.ps1). Trước thử có 14 hội viên, 46 hóa đơn, 7 đăng ký, 7 thẻ, 8 log check-in và 1 lịch PT.

| Ca | Đầu vào | Bằng chứng |
| --- | --- | --- |
| KB1 trước mua | QR giả lập `T5-HUY-TRON_HET_HAN`, `MaThietBi=1` | `DuocVao=0`, `GOI_KHONG_DU_DIEU_KIEN`, mã log NULL. Tổng log giữ 8. |
| Mua Trọn gói 3 tháng | `MaHV=6`, `MaGoi=1`, `MaCN=1`, `MaNV=49`, 1.200.000 đồng | Hóa đơn mô phỏng `MaHD=47` sinh đúng một đăng ký `MaDK=8`, hiệu lực 14/11/2026–14/02/2027. |
| KB1 sau mua | Cùng QR và cổng | `DuocVao=1`, `OK`, `MaCheckIn=9`, `MaHV=6`, `MaCN=1`, `MaThietBi=1`, UTC `2026-11-14 12:51:15`. Tổng log 8 → 9. |
| KB7 lịch sử và gói | `MaHV=6`, ngày `[2026-10-25, 2026-11-15)` | Trả log 9 và hai đăng ký 8, 1. Gói 8 đang hoạt động, gói 1 hết hạn. |
| KB7 đối chứng | `MaHV=2`, cùng khoảng ngày | Không thấy log 9 hay đăng ký 8. Trả gói PT `MaDK=6`, còn 12 buổi. |
| KB7 buổi PT / đánh giá / InBody | `MaHV=6` và `MaHV=2` | Hai nhánh chạy được và trả rỗng. Seed chỉ có lịch PT `MaLichHen=1` của hội viên 2 ở `DaDat`. Chưa có buổi hoàn thành, dòng đánh giá hoặc InBody để đối soát dương tính. |

Phần hóa đơn được mô phỏng bằng giao dịch SQL gọi `sp_TaoDangKyGoi`. Cần luồng thanh toán của Quyên để kiểm tra đầu cuối từ màn quầy, kể cả đối soát Loyalty. Cần dữ liệu buổi hoàn thành, đánh giá và InBody của Vỹ để kiểm tra nhánh dương tính và quyền hội viên qua API. Số liệu trên là kiểm tra tính đúng luồng trên seed nhỏ.

## Hợp đồng check-in cho màn của Mỹ

Đề xuất `POST /api/check-in` cho thao tác ghi nhận lượt quét. Tên route và HTTP dưới đây là hợp đồng tích hợp đề xuất. Cột và mã nghiệp vụ lấy trực tiếp từ [sp_KiemTraCheckIn](sp-kiem-tra-check-in-hoi-vien.sql).

- Nhận `MaQR` dạng chuỗi, giữ nguyên giá trị QR và tối đa 255 byte theo kiểu `VARCHAR`. Thiết bị dùng `MaThietBi` kiểu `INT`. Backend lấy hoặc đối chiếu mã cổng từ danh tính thiết bị đã xác thực trước khi gọi SQL.
- Backend gọi `dbo.sp_KiemTraCheckIn @MaQR, @MaThietBi` bằng tham số, ngoài giao dịch của bên gọi. Mỗi lần gọi hợp lệ được phép vào sẽ ghi một log. Với timeout chưa biết đã commit hay chưa, tránh tự gửi lại yêu cầu.
- Kết quả thành công trả `DuocVao=true`, `MaKetQua="OK"`, `MaCheckIn`, `MaHV`, `MaCN`, `MaThietBi`, `GioVaoUTC`. SQL trả mã log kiểu `BIGINT`. Nếu dùng JavaScript, đề xuất biểu diễn mã log bằng chuỗi trong JSON để giữ nguyên giá trị. Timestamp JSON có hậu tố `Z`.
- Kết quả từ chối nghiệp vụ trả `DuocVao=false`, mã dưới đây và các trường còn lại `null`. Đề xuất HTTP 200 cho quyết định vào cổng đã xử lý, 400 nếu body không đọc được hoặc sai kiểu, 401/403 khi thiết bị chưa được xác thực/không có quyền, 500 khi gọi SQL lỗi. Màn chỉ báo cho vào khi `DuocVao=true` và `MaKetQua="OK"`.

| Mã | Thông báo gợi ý cho màn check-in |
| --- | --- |
| `DAU_VAO_KHONG_HOP_LE` | Thiếu hoặc sai dữ liệu quét. |
| `CONG_KHONG_HOP_LE` | Cổng không hợp lệ hoặc đang ngừng hoạt động. |
| `THE_KHONG_HOP_LE` | Mã thẻ không hợp lệ hoặc thẻ đã bị khóa. |
| `GOI_KHONG_DU_DIEU_KIEN` | Hội viên chưa có gói đủ điều kiện để vào cổng. Vé Spa lẻ không cấp quyền check-in. |

Dùng cùng QR/cổng ở hai lượt trước và sau mua. Ghi mã hóa đơn, đăng ký, log và response thực tế vào biên bản. Phần nối vào màn còn chờ vị trí repo web và luồng bán gói của nhóm.

CN06 và phân công KTV Spa thuộc đợt sau luồng demo 22/11. Cách chuẩn bị dữ liệu và gọi thủ tục Spa nằm ở [hướng dẫn lịch Spa](huong-dan-lich-spa.md).
