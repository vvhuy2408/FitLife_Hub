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
# Demo Task 7 — Check-in và lịch sử của Huy

## Chạy toàn bộ demo

Từ gốc repo `FitLife_Hub`, chạy bằng PowerShell có quyền kết nối và tạo CSDL trên SQL Server local:

```powershell
./scripts/test-task7-demo.ps1 -ServerInstance localhost -PtSourceRoot ../FitLife_Hub-task7-tich-hop
```

- `PtSourceRoot` là repo/worktree đang chứa ba thủ tục `sp_HoanThanhBuoiPT`, `sp_LuuInBody`, `sp_GuiDanhGiaPT` và `sql/05-trigger/task7-bao-ve-pt.sql` của Vỹ. Khi các file đã có trong repo hiện tại, truyền `-PtSourceRoot .`.
- Mỗi lượt tạo CSDL mới `FitLife_Task7_Demo_<GUID>`. Loader từ chối tên đã tồn tại. Runner giữ CSDL để kiểm tra lại, không nạp vào CSDL nhóm.
- Seed dùng nguyên bộ nạp chung `nap-task5-chung.ps1`. Ngày lịch PT chọn là hôm qua theo ngày Việt Nam trên SQL Server để có dữ liệu lịch sử; thêm lịch quá khứ của hội viên đối chứng chỉ là chuẩn bị fixture.
- Hoàn thành buổi, lưu InBody và gửi đánh giá đều gọi thủ tục thật. Không INSERT trực tiếp chi tiết buổi, InBody hoặc đánh giá để giả lập kết quả thành công.
- Bốn file `sql/06-benchmark/kb7-*.sql` được đọc và chạy trực tiếp. Runner chỉ gắn tham số hội viên/ngày bằng SQL parameters; khoảng ngày demo bao gồm dữ liệu mới. Các mốc benchmark cố định trong file gốc giữ nguyên.
- Runner lưu transcript, môi trường, SHA-256 nguồn SQL/seed, manifest mã thật, từng bảng kết quả JSON và tổng kết tại thư mục `_artifacts/task7-demo-<GUID>` bên cạnh repo. Có thể chọn nơi lưu bằng `-OutputDirectory`.
- Cả lượt thất bại cũng giữ CSDL/thư mục minh chứng để chẩn đoán. Sửa lỗi rồi chạy lượt mới; không chạy lại từng script ghi trên CSDL đã dùng.

## Các ca đối soát

- KB1 trước/sau mua: gói hết hạn bị từ chối, không ghi log; hóa đơn mua mô phỏng tạo đúng một đăng ký có hiệu lực; quét lại tạo đúng một log đúng hội viên/chi nhánh/cổng. Lịch sử hiển thị log vừa tạo và cả đăng ký cũ/mới.
- KB1 dùng PT: hội viên chỉ có một đăng ký PT, đã bắt đầu, còn buổi và đúng chi nhánh. Phản hồi phải `OK`, log tăng đúng một và khớp mã/thời gian trả về. `SoBuoiConLai` trước/sau bằng nhau.
- PT/đánh giá: A và B mỗi người có một buổi hoàn thành riêng; truy vấn giữ cả buổi chưa đánh giá với `DaDanhGia=0`, thông tin đánh giá NULL, không lẫn chủ lịch.
- InBody: A có một lần đo, B có hai lần đo cùng một buổi; giữ đúng các mã lần đo, cân nặng, BMI và thứ tự. Hai lần đo không làm nhân dòng lịch sử PT.
- Gói: sau hoàn thành buổi, mỗi đăng ký PT còn 11 buổi; check-in trước đó vẫn giữ 12. Hội viên có gói nhưng chưa tập vẫn nhận danh sách đăng ký của mình.
- Rỗng: hội viên tồn tại nhưng chưa có gói/check-in/PT/InBody trả 0 dòng ở cả bốn nhánh. Hội viên có gói mà chưa tập chỉ rỗng ở ba nhánh lịch sử phát sinh.
- Ngày: bản ghi PT/InBody đúng ngày cận dưới được lấy, đúng cận trên bị loại; cửa sổ check-in theo ngày Việt Nam lấy log hôm nay. Mốc cũ kết thúc 01/11 loại dữ liệu PT/InBody mới của demo khi ngày tập từ 01/11 trở đi.
- Đánh giá: xem B chưa đánh giá → A gửi đánh giá buổi B bị từ chối `58204`, dữ liệu giữ nguyên → B gửi 5 sao và nhận xét → xem B vẫn đúng một buổi, `DaDanhGia=1`, đúng thông tin → A chỉ thấy buổi riêng chưa đánh giá → B gửi lặp bị từ chối `58206`, dữ liệu giữ nguyên.
- Các SELECT không đổi dữ liệu nghiệp vụ. Gửi đánh giá không đổi chi tiết buổi, đăng ký/số buổi, hoa hồng, InBody hoặc log check-in. Kết thúc demo không còn transaction mở.

## Phạm vi và giới hạn

- Đây là kiểm thử tích hợp SQL trên seed nhóm và fixture bổ sung trong CSDL thử riêng. Chưa kiểm tra trên CSDL nhóm đang sử dụng.
- Mã hội viên trong runner do người kiểm thử truyền để đối soát bộ lọc và điều kiện đúng chủ của thủ tục. Chưa kiểm tra xác thực API, chống giả mạo `MaHV` ở ứng dụng hoặc hiển thị trình duyệt.
- Thao tác mua gói của KB1 vẫn mô phỏng đầu/chi tiết hóa đơn rồi gọi `sp_TaoDangKyGoi`; chưa phải kiểm thử đầu cuối luồng thanh toán của Quyên.
- Không dùng kết quả này làm bằng chứng hiệu năng. Môi trường/phiên bản engine thực tế nằm trong `moi-truong.json`, compatibility trong `tong-ket.json`.

## Kết quả chạy ngày 16/11/2026

- Lượt cuối đạt 32/32 kiểm tra trên SQL Server 2025 Standard Developer 17.0.1155.3, compatibility 160. Chưa xác nhận trên engine SQL Server 2022.
- CSDL giữ lại: `FitLife_Task7_Demo_9518dcd09c4643bb896f200b5350b8ea`. Hội viên A/B/rỗng lần lượt 1/2/15. Đăng ký PT A/B là 5/6; buổi A/B là 1/2.
- PT/InBody ngày 15/11/2026; cửa sổ demo `[15/11/2026,17/11/2026)`. Cửa sổ check-in sau mua và quét PT hôm nay là `[16/11/2026,17/11/2026)`.
- Tổng kết JSON và transcript nằm trên máy chạy tại `_artifacts/task7-demo-9518dcd09c4643bb896f200b5350b8ea/`, cùng các bảng kết quả trước/sau, manifest và nguồn SHA-256; thư mục này nằm ngoài repo.
