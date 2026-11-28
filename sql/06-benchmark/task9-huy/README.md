# SCRUM-96 — Lượt đo A/B đầu của Huy

Ngày **25/11/2026**. Nền Git `97a99df`. Phân công theo [Task mức vật lí](https://docs.google.com/document/d/1h3XpW390-X94S38uXVKm8uXky6ogvPOZkra0vC9Hn1M/edit), mục Task 9.

## Phạm vi và dữ liệu

- **KB7 CHECKIN:** dùng [truy vấn lịch sử check-in](../kb7-checkin.sql) cho hai hội viên ít/nhiều lượt, mỗi người hai cửa sổ: 7 ngày và toàn kỳ 92 ngày. Ngày Việt Nam, cận trên 01/11/2026 không bao gồm.
- **KB1 AUTH:** dùng [truy vấn xác thực tham chiếu](../kb1-xac-thuc.sql) tại 10:00 ngày 01/11/2026 giờ Việt Nam. Hai mẫu được vào, một mẫu bị từ chối vì không có gói đủ điều kiện tại mốc thử. Phạm vi đo là câu SQL chỉ đọc trả bit quyền vào.
- **Bộ nhỏ:** 120 hội viên, 300 đăng ký, 4.200 check-in. **Bộ lớn:** 80.000 hồ sơ, 36.000 hoạt động tại mốc T, 200.000 đăng ký, 1.656.000 check-in. Hai CSDL dựng riêng bằng [runner sinh dữ liệu Huy](../../../scripts/chay-task9-huy.ps1), seed `20261105`. Cả hai lượt sinh đạt 39/39 kiểm tra. Hóa đơn dùng dữ liệu mô phỏng của Huy.
- **Môi trường:** SQL Server 2025 Standard Developer `17.0.1155.3`, compatibility 160, Intel Core i7-13620H (10 nhân, 16 luồng), RAM 16 GB, NVMe WD PC SN740. Dữ liệu nằm trên ổ D của máy thử.

## A/B và cách chạy lại

- A giữ nguyên schema và các ràng buộc. B của KB7 thêm [index covering lịch sử check-in](../../02-index/task9-huy-kb7-ab.sql). B của KB1 thêm [index đăng ký theo hội viên và trạng thái](../../02-index/task9-huy-kb1-ab.sql). Mỗi phép đo chỉ áp dụng index của chính nó. Runner gỡ index thử sau mỗi nhóm và xác nhận danh sách index trở về như A.
- Đối chiếu A/B đủ 7 ca trên bộ nhỏ trước. Trên bộ lớn, chạy cùng kết nối, truy vấn và tham số. Mỗi ca/bản có một lượt đối chiếu ngoài phép đo, 1 warmup, 5 lượt đo và lượt lấy Actual Plan riêng. Số đo CPU/elapsed cộng theo các câu lệnh trong batch trực tiếp, loại thời gian parse/compile. Logical reads cộng theo bảng, đọc LOB ghi riêng.
- Chạy từ gốc repo bằng Windows PowerShell 5.1. Dùng tài khoản có quyền tạo CSDL, chạy SHOWPLAN, đọc DMV và tạo/gỡ index trên CSDL thử. Runner chặn hai phiên đo chạy trùng CSDL. Đích output phải mới. Với lần chạy mới, đổi tên thư mục output và trỏ đúng manifest của lượt sinh.

```powershell
.\scripts\chay-task9-huy.ps1 -QuyMo Nho -OutputDirectory '..\_artifacts\t9-seed-nho'
.\scripts\do-task9-huy.ps1 -SeedDirectory '..\_artifacts\t9-seed-nho' -OutputDirectory '..\_artifacts\t9-ab-nho'

.\scripts\chay-task9-huy.ps1 -QuyMo Lon -OutputDirectory '..\_artifacts\t9-seed-lon'
.\scripts\do-task9-huy.ps1 -SeedDirectory '..\_artifacts\t9-seed-lon' -OutputDirectory '..\_artifacts\t9-ab-lon' -SmallEvidence '..\_artifacts\t9-ab-nho\tong-ket.json'
```

## Kết quả lượt xác nhận

Tất cả 7 ca khớp số dòng và toàn bộ nội dung/thứ tự giữa A và B trên cả hai bộ. Với KB1, bit trả về cũng khớp kỳ vọng. Bảng dưới là trung vị 5 lượt đo lại trên bộ lớn với phiên bản runner dùng để bàn giao. Logical reads giữ nguyên so với lượt đầu. CPU và elapsed tính bằng ms.

| Ca | Kết quả | Logical reads A → B | CPU A → B | Elapsed A → B |
| --- | --- | ---: | ---: | ---: |
| KB7 ít lượt, 7 ngày | 1 dòng | 7.334 → 3 | 265 → 0 | 80 → 0 |
| KB7 ít lượt, 92 ngày | 22 dòng | 7.334 → 3 | 312 → 0 | 84 → 0 |
| KB7 nhiều lượt, 7 ngày | 11 dòng | 7.334 → 3 | 267 → 0 | 81 → 0 |
| KB7 nhiều lượt, 92 ngày | 138 dòng | 7.334 → 3 | 266 → 0 | 82 → 0 |
| KB1 mẫu ít lượt | Được vào | 1.268 → 12 | 78 → 0 | 88 → 0 |
| KB1 mẫu nhiều lượt | Được vào | 1.370 → 12 | 94 → 0 | 99 → 0 |
| KB1 mẫu không có quyền | Từ chối | 1.714 → 10 | 125 → 0 | 113 → 0 |

- **KB7:** Logical reads giảm khoảng 99,96%. Actual Plan của A quét index khóa chính của `LICH_SU_CHECKIN` và có `Sort`. B dùng `Index Seek` trên index mới và bỏ `Sort` ở cả bốn ca.
- **KB1 AUTH:** Tổng logical reads giảm khoảng 99,05–99,42%. Actual Plan chuyển từ quét index khóa chính của `DANG_KY_GOI` sang tìm theo index mới. Chi phí duy trì index khi ghi thêm log/đăng ký chưa được đo.
- **Giới hạn:** `0 ms` là giá trị SQL Server ghi ở độ phân giải ms. Lượt này bao phủ truy vấn SQL tuần tự trên CSDL mô phỏng riêng. Còn cần số liệu trên bộ tích hợp của Quyên, dữ liệu PT/đánh giá/InBody cho các nhánh còn lại của KB7 và phép đo riêng nếu cần đánh giá giao dịch check-in có ghi log hoặc tải cao điểm. Môi trường đích trong báo cáo là SQL Server 2022.

## Minh chứng

- [Số đo 70 lượt và trung vị](minh-chung/ket-qua.json). Bốn Actual Plan đại diện: KB7 nhiều lượt 92 ngày [A](minh-chung/KB7-NHIEU-Dai-A-plan-1.sqlplan), [B](minh-chung/KB7-NHIEU-Dai-B-plan-1.sqlplan) và KB1 xác thực hợp lệ [A](minh-chung/KB1-NHIEU-A-plan-1.sqlplan), [B](minh-chung/KB1-NHIEU-B-plan-1.sqlplan). Hash trong JSON tính từ byte file trên checkout dùng để chạy, có thể khác nếu Git đổi kiểu xuống dòng.

- [Bộ nhỏ](minh-chung/scrum-96-20261125-final-nho/) lưu kết quả đối chiếu 7 ca A/B, SQL đã điền tham số, `tham-so.json`, `moi-truong.json` và `tong-ket.json`. Lượt này chỉ đối soát kết quả.
- [Bộ lớn](minh-chung/scrum-96-20261125-final-lon/) có kết quả A/B, tham số, môi trường, 70 log STATISTICS gốc, 14 log làm nóng, đủ 14 Actual Plan, `so-do.csv` và `trung-vi.csv`. Để đối chiếu một số đo, ghép mã ca, bản A/B và số lượt trong [so-do.csv](minh-chung/scrum-96-20261125-final-lon/so-do.csv) với tên log `<ca>-<bản>-run<lượt>.txt`. Các file của hai bộ giữ nguyên byte gốc để đối chiếu SHA-256.
- CSDL thử bộ lớn còn giữ lại: `FitLife_Task9_Huy_287fb887f95945cd84303a09f1a2f6c0`. Dùng lượt mới nếu muốn giữ nguyên minh chứng đã có.
