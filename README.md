# FitLife Hub - Đồ án Cơ sở dữ liệu nâng cao

Hệ thống quản lý chuỗi phòng tập FitLife Hub (12 chi nhánh, đa dịch vụ: Gym, Yoga, GroupX, PT 1-1, Spa/Sauna, sản phẩm phụ trợ).

Môn học: CSC12002 - Cơ sở dữ liệu nâng cao
Nhóm: 4 thành viên
Giai đoạn hiện tại: Giai đoạn 1 - Thiết kế mức quan niệm và mức logic (09/10/2026 - 05/11/2026)
Hạn nộp nội bộ: 04/11/2026. Hạn Moodle: 23h59 ngày 05/11/2026.
Hệ quản trị CSDL: Microsoft SQL Server (Giai đoạn 2)

## Thành viên

| Thành viên | Phân hệ phụ trách | Vai trò chính |
| :--- | :--- | :--- |
| Huy | Hội viên, Gói dịch vụ, Check-in, Lịch hẹn và kỹ thuật viên Spa | Bài toán 1; chủ biên Chương 1 |
| Vỹ | PT và Lịch tập | Bài toán 2; chủ biên Chương 2 |
| Quyên | Hóa đơn, Bán lẻ, Loyalty | Bài toán 4; chủ biên Chương 3 |
| Mỹ | Chi nhánh, Nhân sự, Báo cáo | Bài toán 3 và 5; chủ biên Chương 4 và 5 |

## Cấu trúc thư mục
docs/
dac-ta/ Đặc tả nghiệp vụ (đầu vào của báo cáo)
bao-cao/ Báo cáo, tách theo chương, mỗi chương một file md
quan-ly/ Kế hoạch, biên bản họp, nhật ký AI
thiet-ke/
erd/ ERD tổng thể và ERD từng phân hệ
logic/ Lược đồ logic, từ điển dữ liệu, chuẩn hóa
sql/ Script CSDL cho Giai đoạn 2
data-gen/ Script sinh dữ liệu mô phỏng (không chứa dữ liệu sinh ra)
scripts/ Script hỗ trợ (xuất PDF)

## Quy ước

- Tên thư mục và tên file: chữ thường, không dấu, nối bằng dấu gạch ngang (ví dụ dac-ta-nghiep-vu.md).
- Nội dung bên trong file viết tiếng Việt có dấu bình thường.
- Mỗi thành viên làm việc trên nhánh riêng (tv1-dac-ta, tv2-pt, tv3-hoa-don, tv4-chi-nhanh) và gộp vào main qua pull request.
- Reviewer sau khi review xong (ko có vấn đề) thì tạo Pull Request và báo cho nhóm trưởng (Huy) biết.
- Mã nghiệp vụ, mã lỗi và ràng buộc theo quy ước Phụ lục A1 của đặc tả.
- Jira là công cụ quản lý tiến độ chính. Git chỉ lưu sản phẩm, không lưu task.

## Sinh dữ liệu mô phỏng (Giai đoạn 2)

Script trong data-gen/ dùng seed cố định để mọi thành viên sinh cùng một bộ dữ liệu. File dữ liệu sinh ra nằm trong data-gen/output/ và không được commit.

Task 9 phần Huy có [bộ sinh và đối soát hội viên, đăng ký/thẻ và log check-in lớn](data-gen/task9-hoi-vien.md), kèm runner CSDL cô lập, bảng mã gửi Quyên/Vỹ và manifest mẫu KB1/KB7. Hóa đơn trong runner là fixture riêng; ghép bộ chung cần hóa đơn của Quyên và lịch sử PT của Vỹ.

Bộ dữ liệu nhỏ phần PT của Task 5 dùng hai script INSERT theo mã được nhóm bàn giao: [hướng dẫn PT, ca và lịch tập](data-gen/task5-pt.md). Nạp danh mục PT/ca sau dữ liệu Mỹ, rồi nạp lịch sau đăng ký PT của Huy; chưa có mã thật thì các script dừng ở bước kiểm tra đầu vào.

Task 6 phần Vỹ có thủ tục đặt và hủy lịch PT cùng bộ kiểm thử dữ liệu nhỏ: [hướng dẫn cài và gọi thủ tục PT](sql/04-procedure-function/huong-dan-task6-pt.md).

Task 7 phần Huy bổ sung CN01, CN04–CN07, phối hợp gia hạn CN03 và quyền hội viên/lễ tân/quản lý/cổng: [thứ tự cài, cách gọi, seed và kiểm thử](sql/04-procedure-function/huong-dan-task7-hoi-vien.md).

Task 7 phần Vỹ bổ sung hoàn thành buổi/hoa hồng, InBody, đánh giá, lịch dạy, hiệu suất, học viên, mục tiêu, quyền và trigger: [danh sách phần đã làm, thứ tự cài và kết quả kiểm thử](sql/04-procedure-function/huong-dan-task7-pt.md). Đã thử trên CSDL cô lập; chưa xác nhận tích hợp đầy đủ Task 7 trên seed chung.

Task 9 phần Vỹ có [bộ sinh lịch PT, buổi tập và InBody](data-gen/task9-pt/README.md), kèm hướng dẫn chạy, số dòng và mã mẫu bàn giao Quyên. [Bản bàn giao bộ chung của Quyên](data-gen/task9-hoa-don/ket-qua-bo-lon.json) đã ghi nhận ghép PT đạt trên SQL Server 17.x; đây là bộ dữ liệu khác với bộ riêng dùng đo KB2/KB6 ngày 26/11.

[Bộ đo Task 9 KB2/KB6](sql/06-benchmark/task9-pt/README.md) đã đo lượt đầu ngày 26/11/2026 sau đối soát A/B trên bộ lớn: 20 mẫu đo, 26 Actual Plan, giữ hai unique filtered index và lưu riêng tranh ca/tranh buổi cuối. Đã khôi phục dữ liệu/index và dọn file tạm; kết luận giới hạn ở bộ giả lập và tham số của lượt đầu.

Web dùng chung hai thư mục: [frontend React](web/frontend/README.md) và [backend Node.js](web/backend/README.md). Module PT của Vỹ nằm trong `web/backend/src/modules/pt/`; đặt/hủy lịch, xem lịch dạy, hoàn thành buổi và InBody gọi SQL Server thật. [Ảnh và kết quả ngày 23/11/2026](docs/bao-cao/images/task8-vy/2026-11-23/ket-qua-thu.md) dùng fixture cô lập; chưa xác nhận seed/đăng nhập chung.

Task 08 phần Huy có API check-in, lịch sử và đánh giá tại `web/backend/src/modules/check-in/` và `hoi-vien/`, dùng chung server, pool SQL và xác thực với PT: [cách chạy và kiểm thử](web/backend/docs/huy.md).
