# SCRUM-84 — Kiểm thử và chốt phần Huy

Ngày 27/11/2026 theo giờ Việt Nam. Mã nghiệp vụ lấy từ `main` commit `bf087a28d97ef3e5bab2b1eaf539b1b12b60645d`. SQL Server 2025 Standard Developer `17.0.1155.3`, compatibility 160, Windows Authentication. Tất cả các lần chạy dựng CSDL thử riêng từ seed nhỏ Task 5. Bản ghép bổ sung dùng mã chi nhánh, lễ tân và KTV của chính lần nạp.

## Kết quả và minh chứng

| Nhóm | Kết quả | Minh chứng |
| --- | --- | --- |
| KB1 và KB7 | 32/32. Check-in gói hết hạn từ chối; sau mua tạo một log; PT giữ số buổi. Bốn truy vấn KB7 giữ đúng hội viên, đánh giá/lịch sử InBody không nhân dòng. Gửi sai chủ hoặc lặp bị chặn. | [Tóm tắt](03-kb1-kb7/tong-ket.json), [log](03-kb1-kb7/ket-qua.txt) |
| CN01, CN03–CN07, quyền SQL và Spa | 97/97. Có quyền đúng/sai, rollback, tranh cùng ca và cùng vé, mốc hủy/đổi 2 giờ, nghỉ việc và điều chuyển KTV. Bản ghép thử nạp lại seed không nhân dữ liệu. | [Tóm tắt](05-hoi-vien-spa/tong-ket.json), [log](05-hoi-vien-spa/ket-qua.txt), [manifest bản ghép](05-hoi-vien-spa/ban-ghep-thu.json) |
| Mua gói thật → cấp thẻ → check-in | Hóa đơn 53, đăng ký 10, log 9 tại cổng 11. Hóa đơn sinh một đăng ký và một dòng cộng điểm. | [Transcript SQL](06-luong-that.txt) |
| Gia hạn online gói hết hạn → check-in | Trước gia hạn bị từ chối và giữ số log. Hóa đơn 54 sinh đăng ký 11 có hiệu lực trong ngày; giữ nguyên đăng ký cũ 1. Quét lại sinh log 10. | [Transcript SQL](06-luong-that.txt) |
| Mua vé Spa → đặt → hủy → dùng lại | Hóa đơn 55 sinh 0 đăng ký gói. Lịch 1 hủy đúng hạn, dùng lại cùng vé sinh lịch 2; lượt thử hủy lịch 2 sau khi xác nhận. | [Transcript SQL](06-luong-that.txt) |
| A/B nhỏ | 15/15: 3 ca xác thực KB1 và 4 truy vấn KB7 × 3 hội viên. Hai bản trả bằng nhau cả dữ liệu và thứ tự. Giữ index/ràng buộc nghiệp vụ, gỡ cả hai index thử sau khi xong. | [Kết quả A/B](07-ab-seed-nho.json) |

Bộ KB1/KB7 mô phỏng lập hóa đơn bằng SQL trực tiếp. Ba ca liên phân hệ bổ sung gọi thủ tục thanh toán thật `dbo.sp_LapHoaDonGoi` để xác minh trên bản ghép thử. A/B nhỏ kiểm tra kết quả, chưa thu số hiệu năng. Các nhóm ca có phần giao nhau, không cộng thành số ca độc lập.

Log công bố giữ dòng kiểm thử hữu ích cho review. JSON A/B lược tên và nội dung ghi chú. Hai bộ kết quả đầy đủ đã khớp trước khi lược các trường này.

## Rà ràng buộc phần Huy

| Quy tắc | Nơi thực thi | Ca đối chiếu |
| --- | --- | --- |
| BR-MBR01/02, BR-MBR04/05, RB-TUP-05 | Thủ tục đăng ký/cấp thẻ, quyền SQL và index duy nhất của thẻ hoạt động | Hồ sơ tối thiểu, trùng dữ liệu, thiếu tuổi, rollback Loyalty, thẻ thứ hai, thẻ khóa khi check-in/gia hạn. |
| BR-MBR06/07, BR-CHK05 | Thủ tục chăm sóc, tra cứu gói và thống kê check-in theo giờ, wrapper quyền `hv_api` | Mã thẻ/tên/định danh mơ hồ, quy tắc ngày/giờ và lọc đúng chi nhánh. |
| BR-CHK01/02, RB-REL-01 | `sp_KiemTraCheckIn` | Hợp lệ thêm đúng một log, gói hết hạn không thêm log, PT giữ số buổi. |
| BR-PKG03/05, RB-REL-17 | `sp_LapHoaDonGoi`, `sp_TaoDangKyGoi` và trigger giữ quyền lợi | Tạo đăng ký mới khi gia hạn, giữ bản cũ; từ chối thẻ khóa có rollback. |
| BR-SPA01/03/04/05, RB-TUP-02, RB-REL-04/05/16 | Thủ tục thanh toán, đặt/hủy Spa, index và trigger phân công | Vé không sinh đăng ký, vé sai chủ bị từ chối, giữ quyền vé lúc hủy/đặt lại, tranh ca/tranh vé, mốc 2 giờ, KTV điều chuyển. |
| BR-REV01–03, RB-TUP-06 | Bốn truy vấn KB7 và `sp_GuiDanhGiaPT` | Lịch sử đúng chủ, không nhân dòng InBody, lưu đánh giá đúng buổi, từ chối sai chủ và trùng. |

Bảng trỏ tới các ca đã chạy, chưa phải ma trận 67 RB/90 BR toàn nhóm. Mục tiêu thời gian dưới 50 ms của BR-CHK04 không nằm trong lượt này.

## Chạy lại và bàn giao

- Trong lần thử, `source-main` là bản trích xuất từ commit nêu trên. Dùng PowerShell 7. Khi chạy từ một Git checkout, dùng `Get-FileHash -LiteralPath $sources -Algorithm SHA256` trong bản sao runner KB1/KB7 để lấy hash. Runner Spa nguyên bản đọc hai file của Mỹ qua `origin/main`. Nếu `origin/main` đã đổi, dùng hai file từ commit thử nêu trên. Mã thủ tục và trigger đã kiểm thử giữ nguyên.
- Từ gốc Git checkout, chạy [runner KB1/KB7](../../../../scripts/test-task7-demo.ps1) với `-PtSourceRoot (Get-Location).Path` và [runner hội viên/Spa](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1). Dùng `-OutputDirectory` riêng cho từng lượt. [SQL bổ sung](06-luong-that.sql) chỉ dùng một lần trên bản ghép mới. [Script đối soát nhỏ](07-ab-seed-nho.ps1) đọc cây SQL từ thư mục `source-main` cạnh script và kết quả runner KB1/KB7 từ `03-kb1-kb7/`. Khi tái lập, sao chép script sang thư mục minh chứng mới và cập nhật tên CSDL kiểm thử từ JSON của lần chạy đó.
- Giữ ba CSDL thử đạt để Quyên đối chiếu nếu cần. Điểm còn lại của Task 7 toàn nhóm là Quyên dựng bộ cài chốt với đủ quyền/seed/job và tổng hợp 67 RB/90 BR. Lượt này SQL Server Agent ở trạng thái dừng, chưa xác nhận hai job chạy theo lịch hoặc kết quả trên engine SQL Server 2022.

| Công việc | Đầu vào | Đầu ra | Đánh giá và điều chỉnh |
| --- | --- | --- | --- |
| Kiểm thử SCRUM-84 | Phân công Task mức vật lí và source trên main | Log SQL, kết quả A/B nhỏ, bảng đối chiếu BR/RB phần Huy | Hai runner đạt trên PowerShell 7 sau chỉnh cách đọc nguồn trong bản sao; lưu riêng ca thanh toán thật và giới hạn môi trường. |
