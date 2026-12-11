# FitLife Hub - Đồ án Cơ sở dữ liệu nâng cao

Hệ thống quản lý chuỗi phòng tập FitLife Hub (12 chi nhánh, đa dịch vụ: Gym, Yoga, GroupX, PT 1-1, Spa/Sauna, sản phẩm phụ trợ).

Môn học: CSC12002 - Cơ sở dữ liệu nâng cao
Nhóm: 4 thành viên
Hệ quản trị CSDL: Microsoft SQL Server 2022, compatibility 160.

## Bộ SQL bàn giao

Bộ script gộp và hướng dẫn cài đặt nằm trong [database/](database/HUONG_DAN.md). Đây là thư mục dùng khi dẫn link mã thiết kế vật lý trong báo cáo.

- `01-tao-csdl-va-du-lieu-mau.sql`: tạo CSDL mới và bộ dữ liệu nhỏ chung.
- `02-tao-thu-tuc-va-ham.sql`: thủ tục, hàm và kiểu bảng nghiệp vụ.
- `03-tao-trigger.sql`: trigger ràng buộc nghiệp vụ.
- `04-tao-chi-muc.sql`: chỉ mục của bản bàn giao.
- `05-phan-quyen.sql`: quyền theo vai trò và dịch vụ backend.
- `06-tao-cong-viec-tu-dong.sql`: hai job Loyalty và tổng hợp báo cáo.
- `07-chay-thu-nghiep-vu.sql`: chạy mẫu KB1–KB8 sau cài, có ghi dữ liệu.

[Bộ sinh dữ liệu lớn](database/du-lieu-lon/README.md) và [công cụ đo/kiểm tra đồng thời](database/do-hieu-nang/README.md) có hướng dẫn riêng. Các nguồn tách nhỏ trong `sql/`, `data-gen/`, `scripts/` được giữ để phát triển và truy vết.

## Chạy demo

Nhận `FitLife-Demo.zip` riêng trong nhóm và làm theo [hướng dẫn chạy demo](docs/huong-dan-chay-demo.md). Backup và tài khoản demo không lưu trên GitHub.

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

Task 7 phần Vỹ bổ sung hoàn thành buổi/hoa hồng, InBody, đánh giá, lịch dạy, hiệu suất, học viên, mục tiêu, quyền và trigger: [danh sách phần đã làm, thứ tự cài và kết quả kiểm thử](sql/04-procedure-function/huong-dan-task7-pt.md). Ngày 29/11 đã kiểm lại trên SQL Server 2022: 37 bước trên seed chung (gồm dọn CSDL), hồi quy riêng 74/74 và 51/51; có luồng liên phân hệ, quyền, A/B nhỏ và ba ca đồng thời. Đây là kiểm thử kỹ thuật phần Vỹ, chưa thay nghiệm thu bộ cài toàn nhóm.

Task 9 phần Vỹ có [bộ sinh lịch PT, buổi tập và InBody](data-gen/task9-pt/README.md), kèm hướng dẫn chạy, số dòng và mã mẫu bàn giao Quyên. [Bản bàn giao bộ chung của Quyên](data-gen/task9-hoa-don/ket-qua-bo-lon.json) đã ghi nhận ghép PT đạt trên SQL Server 17.x; đây là bộ dữ liệu khác với bộ riêng dùng đo KB2/KB6 ngày 26/11.

[Bộ đo Task 9 KB2/KB6](sql/06-benchmark/task9-pt/README.md) đã chốt kỹ thuật ngày 29/11/2026: chọn gói B trong phạm vi đã đo, lưu 20 mẫu mới/26 Actual Plan, trạng thái trước/sau/reset, chi phí index và hai ca tranh chấp riêng. Mục 5 báo cáo dùng lượt chốt; lượt đầu 26/11 vẫn giữ nguyên để truy vết. Dữ liệu/index đã khôi phục, CSDL nhỏ đã dọn; CSDL PT lớn được giữ để chạy lại. Chờ Huy review, không tự áp dụng index vào CSDL chung.

Web dùng chung hai thư mục: [frontend React](web/frontend/README.md) và [backend Node.js](web/backend/README.md). Module PT của Vỹ nằm trong `web/backend/src/modules/pt/`; đặt/hủy lịch, xem lịch dạy, hoàn thành buổi và InBody gọi SQL Server thật. [Kết quả ngày 29/11/2026](docs/bao-cao/images/task8-vy/2026-11-29/xac-nhan-final/ket-qua-thu.md) đạt 14 ca qua form đăng nhập/cookie chung trên seed Task 5 và SQL Server 2022, lưu 31 truy vấn đối soát/năm ảnh; các lượt 23–24/11 vẫn được giữ riêng là kiểm thử fixture/token.

Web có API check-in, lịch sử và đánh giá tại `web/backend/src/modules/check-in/` và `hoi-vien/`, dùng chung server, pool SQL và xác thực với PT: [cách chạy và kiểm thử](web/backend/docs/api-hoi-vien-va-check-in.md).
