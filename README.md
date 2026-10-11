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
- Pull request cần được reviewer của cặp cố định approve trước khi merge.
- Mã nghiệp vụ, mã lỗi và ràng buộc theo quy ước Phụ lục A1 của đặc tả.
- Jira là công cụ quản lý tiến độ chính. Git chỉ lưu sản phẩm, không lưu task.

## Cách xuất báo cáo PDF

Yêu cầu: pandoc và một engine LaTeX hoặc wkhtmltopdf.

```bash
cd scripts
bash build-pdf.sh
```

File PDF sinh ra nằm trong thư mục build/ (không được commit). PDF nộp cuối kỳ đưa vào mục Releases của GitHub.

## Sinh dữ liệu mô phỏng (Giai đoạn 2)

Script trong data-gen/ dùng seed cố định để mọi thành viên sinh cùng một bộ dữ liệu. File dữ liệu sinh ra nằm trong data-gen/output/ và không được commit.

## Liên kết

- Jira: [điền link board]
- Google Doc đặc tả gốc: [điền link]
- Kế hoạch dự án: docs/quan-ly/ke-hoach/