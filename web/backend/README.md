# Backend chung FitLife Hub

Huy chốt ngày 23/11/2026: đặt backend Node.js dùng chung tại `web/backend/`, ngang cấp với `web/frontend/`.

Hiện tại đây là khung thư mục để nhóm ghép code. Chưa có server chạy, kết nối SQL hoặc API nghiệp vụ trong thư mục này.

## Cấu trúc và phần phụ trách

- `src/config/`: cấu hình ứng dụng và đọc biến môi trường.
- `src/db/`: kết nối SQL Server và pool dùng chung. Môi trường mục tiêu là SQL Server 2022, compatibility 160.
- `src/middleware/`: xác thực người dùng, kiểm tra quyền và xử lý lỗi dùng chung.
- `src/utils/`: các hàm hỗ trợ dùng chung, gồm chuẩn hóa kết quả API khi tích hợp.
- `src/modules/check-in/`: API check-in của Huy.
- `src/modules/hoi-vien/`: API hội viên, gói đang sở hữu, lịch sử, đánh giá và Spa của Huy; phối hợp thủ tục PT của Vỹ khi cần.
- `src/modules/pt/`: API đặt/hủy lịch PT, lịch dạy, hoàn thành buổi và InBody của Vỹ.
- `src/modules/ban-goi/`: API bán gói, hóa đơn, voucher và các chức năng bán hàng của Quyên.
- `src/modules/bao-cao/`: API báo cáo và phạm vi chi nhánh của Mỹ.
- `test/`: kiểm thử backend chung và tích hợp các module.

Các file `.gitkeep` giữ thư mục trống trong Git; có thể bỏ khi thư mục đã có code.

## Cách ghép tiếp

- Bổ sung `package.json`, `src/app.mjs` để ghép middleware/router và `src/server.mjs` để khởi động một server Node.js chung. Chốt cấu hình chạy khi thực hiện bước này.
- Chuyển và điều chỉnh code từ `web/task8-pt/server/` sang module `pt/` và các phần dùng chung tương ứng. Cấu trúc hiện tại chưa chuyển hoặc xóa code PT cũ.
- Giữ giao diện và các hàm gọi API trong `web/frontend/src/features/`; các file `api.js` ở frontend gửi HTTP, không kết nối SQL trực tiếp.
- Khi ghép xong, đổi proxy `/api` của frontend về backend chung. Proxy hiện tại chưa được sửa.
- Lấy danh tính người gọi từ phiên/token được backend xác thực; kiểm tra quyền và chủ sở hữu trước khi thực hiện nghiệp vụ. Mã học viên hoặc PT được chọn trong yêu cầu là dữ liệu nghiệp vụ, cần kiểm tra riêng.
- Thống nhất định dạng phản hồi với lớp gọi API ở frontend, gồm dữ liệu thành công và mã/thông báo lỗi. Nếu dùng hợp đồng khác nhau giữa các module, giữ lớp chuyển đổi rõ ràng.
- Cấu hình thật và token local nằm trong `.env` hoặc `.local/`, được Git bỏ qua. Chỉ thêm `.env.example` với giá trị mẫu khi cấu hình kết nối đã được chốt.

Sau khi ghép, chạy lại frontend → backend chung → SQL Server 2022 trước khi chốt tích hợp.
