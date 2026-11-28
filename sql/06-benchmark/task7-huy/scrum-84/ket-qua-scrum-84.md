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

Mỗi hàng xác định nơi thực thi, runner, ca và log. Những hàng chưa có ca âm hoặc ca riêng được ghi rõ. Các phần PT, hóa đơn và nhân sự được nêu chủ phối hợp.

| Mã | SQL | Ca thử | Trạng thái và phạm vi | Minh chứng |
| --- | --- | --- | --- | --- |
| BR-MBR01 | [task7-hoi-vien-the.sql](../../../../sql/04-procedure-function/task7-hoi-vien-the.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 1–5 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-MBR02 | [task7-hoi-vien-the.sql](../../../../sql/04-procedure-function/task7-hoi-vien-the.sql) và [task7-quyen-hoi-vien.sql](../../../../sql/04-procedure-function/task7-quyen-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 1; đúng lễ tân/chi nhánh trong đường gọi | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-MBR03 | [task7-hoi-vien-the.sql](../../../../sql/04-procedure-function/task7-hoi-vien-the.sql) và [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | Có định danh/thẻ duy nhất; token QR động cần lớp ứng dụng, chưa kiểm ở SQL | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-MBR04 | [task7-hoi-vien-the.sql](../../../../sql/04-procedure-function/task7-hoi-vien-the.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 6–7 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-MBR05 | [task7-hoi-vien-the.sql](../../../../sql/04-procedure-function/task7-hoi-vien-the.sql) và [sp-kiem-tra-check-in-hoi-vien.sql](../../../../sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 8–10 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-MBR06 | [task7-tra-cuu-hoi-vien.sql](../../../../sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 31–38 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-MBR07 | [task7-tra-cuu-hoi-vien.sql](../../../../sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql) và [task7-quyen-hoi-vien.sql](../../../../sql/04-procedure-function/task7-quyen-hoi-vien.sql) | [ca biên](../../../../scripts/test-task7-hoi-vien-review.ps1) | PASS 27–28, 48–55 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-CHK01 | [sp-kiem-tra-check-in-hoi-vien.sql](../../../../sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 2–3; trước/sau mua | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| BR-CHK02 | [sp-kiem-tra-check-in-hoi-vien.sql](../../../../sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 2–4; đúng một log | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| BR-CHK03 | [sp-kiem-tra-check-in-hoi-vien.sql](../../../../sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | Mã hiện không giới hạn lượt/ngày; chưa có ca riêng quét lặp trong ngày | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| BR-CHK04 | [sp-kiem-tra-check-in-hoi-vien.sql](../../../../sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | SQL chỉ ghi lượt vào; AUTH A/B và ca chức năng chưa xác nhận FULL <50 ms | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| BR-CHK05 | [task7-tra-cuu-hoi-vien.sql](../../../../sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql) và [task7-quyen-hoi-vien.sql](../../../../sql/04-procedure-function/task7-quyen-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 25,29 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-PKG01 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | Có DDL ba loại; DBCC đạt. Chưa có ca từ chối riêng từng mẫu loại gói | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-PKG02 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) và [sp-tao-dang-ky-goi-hoi-vien.sql](../../../../sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 5 giữ đồng thời gói cũ/mới; chưa kiểm toàn bộ miền trạng thái | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| BR-PKG03 | [sp-tao-dang-ky-goi-hoi-vien.sql](../../../../sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 11–12 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-PKG04 | [sp-tao-dang-ky-goi-hoi-vien.sql](../../../../sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql) và [sp-kiem-tra-check-in-hoi-vien.sql](../../../../sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 3,16 số dư PT và check-in; hoàn thành PT do Vỹ phụ trách | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| BR-PKG05 | [sp-tao-dang-ky-goi-hoi-vien.sql](../../../../sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 9–12; Online rollback khi thẻ khóa | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-PKG06 | [task7-tra-cuu-hoi-vien.sql](../../../../sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql) | [ca biên](../../../../scripts/test-task7-hoi-vien-review.ps1) | PASS 31,34,56–58; 7/8 ngày, 1/3/4 buổi | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-PKG07 | [trigger quyền lợi](../../../../sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | Có trigger bảo vệ quyền lợi; chưa có ca sửa thời hạn/định mức riêng trong gói này | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-SPA01 | [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) và [sp-tao-dang-ky-goi-hoi-vien.sql](../../../../sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql) | [luồng thật](06-luong-that.sql) | SPA-BOOK-CANCEL-REUSE, 0 đăng ký | [kết quả](xac-nhan-20261128/luong-that/ket-qua.json) |
| BR-SPA02 | [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) và [trigger Spa](../../../../sql/05-trigger/trg-giu-phan-cong-lich-spa.sql) | [ca biên](../../../../scripts/test-task7-hoi-vien-review.ps1) | PASS 67–76; định mức 4 KTV/chi nhánh thuộc dữ liệu nhân sự, chưa xác nhận ở seed này | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-SPA03 | [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) và [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 43–44 tranh cùng ca | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-SPA04 | [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) và [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 39,42,45–46; đúng chủ và tranh vé | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-SPA05 | [sp-huy-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-huy-lich-hen-spa.sql) | [ca biên](../../../../scripts/test-task7-hoi-vien-review.ps1) | PASS 59–62 mốc 2 giờ | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-SPA06 | [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) và [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 39,41 quyền chủ; FK tới hội viên có DBCC. Chưa có ca thiếu hồ sơ riêng | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-SPA07 | [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) và [trigger Spa](../../../../sql/05-trigger/trg-giu-phan-cong-lich-spa.sql) | [ca lịch sử](../../../../scripts/test-task7-spa-lich-su-cong-tac.ps1) | PASS 67–88 giữ công tác/trạng thái. Thu hồi chuyên môn chưa có ca riêng trong lượt này | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| BR-REV01 | [task7-quyen-hoi-vien.sql](../../../../sql/04-procedure-function/task7-quyen-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 10–20,29; scope SQL, API có kiểm riêng Task 8 | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| BR-REV02 | [sp-gui-danh-gia-pt.sql](../../../../sql/04-procedure-function/sp-gui-danh-gia-pt.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 27–28; sai chủ bị chặn | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| BR-REV03 | [sp-gui-danh-gia-pt.sql](../../../../sql/04-procedure-function/sp-gui-danh-gia-pt.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 31 đánh giá lặp; miền sao có DDL, chưa thử 0/6 ở lượt này | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| BR-REV04 | [task7-tra-cuu-hoi-vien.sql](../../../../sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 28,30 cờ suy ra và dữ liệu buổi giữ nguyên | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| RB-DOM-01 | [task7-hoi-vien-the.sql](../../../../sql/04-procedure-function/task7-hoi-vien-the.sql) và [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 3 tuổi dưới 16 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-DOM-02 | [task7-hoi-vien-the.sql](../../../../sql/04-procedure-function/task7-hoi-vien-the.sql) và [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | DDL + kiểm đầu vào; chưa có ca giới tính sai riêng | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-DOM-03 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 8 trạng thái khóa; chưa có ca trạng thái ngoài miền riêng | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-DOM-04 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | CHECK giá dương; chưa có ca giá 0/âm riêng | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-DOM-05 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) và [sp-tao-dang-ky-goi-hoi-vien.sql](../../../../sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 16 số buổi sau hoàn thành; chưa thử toàn bộ giá trị âm riêng | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| RB-DOM-06 | [sp-gui-danh-gia-pt.sql](../../../../sql/04-procedure-function/sp-gui-danh-gia-pt.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | CHECK 1–5 sao; chưa có ca 0/6 riêng | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| RB-DOM-16 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | CHECK miền lịch Spa; chưa thử từng trạng thái sai riêng | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-DOM-17 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | CHECK miền đăng ký; chưa có ca ngoài miền riêng | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| RB-DOM-22 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) và [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) | [ca biên](../../../../scripts/test-task7-hoi-vien-review.ps1) | PASS 67–76 KTV nghỉ, lịch mới bị chặn | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-ATT-01 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) và [sp-tao-dang-ky-goi-hoi-vien.sql](../../../../sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 11–12 gia hạn; chưa có ca mọi mẫu NULL sai riêng | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-ATT-16 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | Có CHECK mẫu loại gói; chưa đủ ca từ chối từng mẫu | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-TUP-02 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) và [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 43–44 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-TUP-05 | [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) và [task7-hoi-vien-the.sql](../../../../sql/04-procedure-function/task7-hoi-vien-the.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 7 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-TUP-06 | [sp-gui-danh-gia-pt.sql](../../../../sql/04-procedure-function/sp-gui-danh-gia-pt.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 31 | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| RB-REL-01 | [sp-kiem-tra-check-in-hoi-vien.sql](../../../../sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 2–4 | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| RB-REL-04 | [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) và [trigger Spa](../../../../sql/05-trigger/trg-giu-phan-cong-lich-spa.sql) | [ca lịch sử](../../../../scripts/test-task7-spa-lich-su-cong-tac.ps1) | PASS 67–88; deadlock có minh chứng riêng bên dưới | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-REL-05 | [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) và [DDL](../../../../sql/01-schema/tables-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 39,42,45–46; bảo vệ toàn bộ đường sửa hóa đơn cần Quyên phối hợp | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-REL-09 | [sp-gui-danh-gia-pt.sql](../../../../sql/04-procedure-function/sp-gui-danh-gia-pt.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 27–28 cho đánh giá; InBody/điều kiện hoàn thành thuộc Vỹ | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| RB-REL-10 | [sp-kiem-tra-check-in-hoi-vien.sql](../../../../sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql) | [runner KB7](../../../../scripts/test-task7-demo.ps1) | PASS 3,16; hoàn thành/trừ buổi thuộc Vỹ | [log 32](xac-nhan-20261128/kb1-kb7/ket-qua.txt) |
| RB-REL-11 | [sp-tao-dang-ky-goi-hoi-vien.sql](../../../../sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql) và [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) | [luồng thật](06-luong-that.sql) | Vé tạo 0 đăng ký, gói tạo 1; toàn nhánh hóa đơn thuộc Quyên | [kết quả](xac-nhan-20261128/luong-that/ket-qua.json) |
| RB-REL-12 | [sp-dat-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql) | [ca đồng thời](../../../../scripts/test-task7-ktv-spa-dong-thoi.ps1) | Vé bán bởi lễ tân đúng công tác; phần nhân sự thuộc Mỹ/Quyên | [JSON](xac-nhan-20261128/dong-thoi/dong-thoi-ktv-spa.json) |
| RB-REL-16 | [sp-huy-lich-hen-spa.sql](../../../../sql/04-procedure-function/sp-huy-lich-hen-spa.sql) | [ca biên](../../../../scripts/test-task7-hoi-vien-review.ps1) | PASS 59–66 | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |
| RB-REL-17 | [sp-tao-dang-ky-goi-hoi-vien.sql](../../../../sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql) và [trigger quyền lợi](../../../../sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql) | [runner](../../../../scripts/test-task7-hoi-vien-bo-sung.ps1) | PASS 11–12; đối soát tạo đăng ký, còn cần các ca sai mẫu riêng | [log 97](xac-nhan-20261128/hoi-vien-spa/ket-qua.txt) |

BR-REV05/06 do Vỹ phụ trách. Hai job 00:00/01:00 thuộc Quyên/Mỹ. Mục tiêu FULL dưới 50 ms và xác nhận engine SQL Server 2022 còn chờ.

## Chạy lại và bàn giao

Các log ngày 27/11 ở mục đầu giữ làm lịch sử. Bộ công cụ ngày 28/11 bên dưới dùng checkout main cụ thể và nhận tham số thay cho tên CSDL/đường dẫn ghi cứng. Manifest lịch sử đã được bổ sung để truy vết.

## Xác nhận ngày 28/11/2026 trên main

- Nguồn main mới nhất lúc kiểm tra là 7e84051e9671546f3b7994911f72c6a84f52ec0d. Dùng checkout tách riêng và seed Task 5 của commit đó. Runner KB1/KB7 nhận SourceRoot và đổi helper hash sang Get-FileHash -LiteralPath. Đã kiểm lại runner dựng seed và A/B trên Windows PowerShell 5.1. SQL nghiệp vụ lấy nguyên từ main.
- Chạy lại đạt [32/32 KB1/KB7](xac-nhan-20261128/kb1-kb7/tong-ket.json), [97/97 hội viên/Spa](xac-nhan-20261128/hoi-vien-spa/tong-ket.json), [15/15 A/B nhỏ](xac-nhan-20261128/ab/07-ab-seed-nho.json).
- Ba luồng thanh toán thật đạt trên bản ghép thử. [Manifest nguồn/seed](xac-nhan-20261128/luong-that/manifest.json), [đầu ra](xac-nhan-20261128/luong-that/ket-qua.json), [trước](xac-nhan-20261128/luong-that/truoc.json), [sau](xac-nhan-20261128/luong-that/sau.json) lưu mã và dữ liệu để đối chiếu. Mua mới sinh HD 55, DK 10, log 9. Gia hạn sinh HD 56, DK 11, log 10, giữ DK cũ 1. Vé HD 57 sinh 0 DK, đặt/hủy/dùng lại đúng một vé.
- A/B KB1 dùng AUTH SELECT chỉ đọc. Giao dịch check-in thật được kiểm chức năng ở các luồng mua/gia hạn. Các số này chưa xác nhận toàn giao dịch check-in dưới 50 ms. Engine thực tế là SQL Server 2025 17.0.1155.3, compatibility 160. Chưa có kết quả native SQL Server 2022.
- Đây là xác nhận trên main với CSDL thử mới. Nhóm vẫn cần chốt bộ cài/seed/job dùng để nghiệm thu chung với Quyên.

### Chạy lại A/B

~~~powershell
# SourceRoot là Git checkout main đã chọn, có đủ SQL và seed.
$source = 'D:/duong-dan/checkout-main'
$evidence = 'D:/duong-dan/minh-chung-moi'

# Từ nhánh Huy, runner nhận checkout main qua SourceRoot.
pwsh -File scripts/test-task7-demo.ps1 -ServerInstance localhost -SourceRoot $source -PtSourceRoot $source -OutputDirectory "$evidence/kb1-kb7"

# Từ nhánh Huy, chạy script A/B đã sửa.
pwsh -File sql/06-benchmark/task7-huy/scrum-84/07-ab-seed-nho.ps1 -SourceRoot $source -SeedDirectory "$evidence/kb1-kb7" -ServerInstance localhost -OutputDirectory "$evidence/ab"
~~~

Runner lưu commit nguồn, SHA-256 các query/index và manifest seed trong JSON. Database mặc định lấy từ tong-ket.json, có thể truyền -Database để kiểm tên CSDL đó. Runner chỉ nhận CSDL demo GUID của bộ thử. Mỗi lượt dùng thư mục output mới. Các mã ca và QR đi cùng seed Task 5 của runner.

### Điều chuyển KTV đồng thời với đặt Spa

[Runner hai phiên](../../../../scripts/test-task7-ktv-spa-dong-thoi.ps1) nhận server, manifest bản ghép mới, checkout nguồn và output. Chạy một lần trên fixture mới của runner hội viên/Spa. Ca dùng KTV 39 ở CN3 và KTV 43 ở CN7, đã kiểm đầu vào công tác.

- Với thủ tục điều chuyển nguyên bản của main, tái hiện lỗi 1205 ở phiên đặt Spa. Phiên điều chuyển hoàn tất và lịch đặt bị rollback. Hai thứ tự khóa đối nghịch là KTV → công tác ở đường đặt và công tác → KTV ở đường điều chuyển.
- Để điều khiển thời điểm cạnh tranh, runner tạo clone thủ tục đặt chỉ thêm WAITFOR sau khi giữ khóa KTV. Giữ nguyên guard transaction và toàn bộ điều kiện nghiệp vụ. Đường điều chuyển nguyên bản được gọi trực tiếp.
- Clone điều chuyển được thêm khóa KY_THUAT_VIEN WITH (UPDLOCK,HOLDLOCK) ngay sau BEGIN TRANSACTION, trước khóa NHAN_SU/công tác. Kết quả đặt thành công; điều chuyển đợi rồi bị từ chối 56215 vì làm lịch mất công tác. Kỳ công tác giữ nguyên và không có lịch sai chi nhánh. [JSON hai phiên, đầu vào, trạng thái và DMV chờ khóa](xac-nhan-20261128/dong-thoi/dong-thoi-ktv-spa.json).
- Mỹ cần đưa thứ tự khóa đã kiểm chứng vào thủ tục chính thức và review cùng Huy, rồi chạy lại trên bản nhóm. Các clone được xóa khi kết thúc. Nguồn Mỹ trên main chưa được sửa.

~~~powershell
# Output này được tạo bởi runner hội viên/Spa của checkout đã chọn.
pwsh -File "$source/scripts/test-task7-hoi-vien-bo-sung.ps1" -ServerInstance localhost -OutputDirectory "$evidence/hoi-vien-spa"

# Từ nhánh Huy, chạy ca hai phiên và luồng thanh toán thật.
pwsh -File scripts/test-task7-ktv-spa-dong-thoi.ps1 -ServerInstance localhost -SeedDirectory "$evidence/hoi-vien-spa" -SourceRoot $source -OutputDirectory "$evidence/dong-thoi"
pwsh -File sql/06-benchmark/task7-huy/scrum-84/08-xac-nhan-main.ps1 -ServerInstance localhost -SeedDirectory "$evidence/hoi-vien-spa" -SourceRoot $source -OutputDirectory "$evidence/luong-that"
~~~

Runner hội viên/Spa đọc nguồn Mỹ qua origin/main. Khi chạy lại bản đã chọn, checkout và origin/main cần cùng commit thử. Lưu commit, hash và fixture thực tế với mỗi lần chạy. CSDL bản ghép được giữ để review.

| Công việc | Đầu vào | Đầu ra | Đánh giá và điều chỉnh |
| --- | --- | --- | --- |
| Sửa review SCRUM-84 | Năm ý review của Huy và main 7e84051 | Runner A/B có tham số, index/manifest, ma trận, luồng thật và thử đồng thời | 32/32, 97/97, 15/15 đạt. Tái hiện deadlock và kiểm chứng khóa KTV trước bằng clone. Chờ Mỹ review sửa chính thức và nhóm chốt nghiệm thu. |
