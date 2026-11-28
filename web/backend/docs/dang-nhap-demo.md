# Đăng nhập chung cho demo local

## Chạy demo

- Dùng CSDL thử có seed nhóm và thủ tục của các màn cần demo. Trên máy đã kiểm thử, `web/backend/.env` trỏ tới `FitLife_AuthDemo_20261127_f843633`. Trên máy khác, có thể tạo CSDL thử mới bằng [script nạp seed nhóm](../../../scripts/nap-task5-chung.ps1), cài [SQL bán gói, bán lẻ và check-in](../../../scripts/cai-task8-quyen.ps1), [SQL PT](../../../sql/04-procedure-function/cai-task7-pt.sql) và các thủ tục báo cáo theo [hướng dẫn phần hệ 4](../../../sql/04-procedure-function/huong-dan-demo-phan-he-4.md). Với file SQL có dòng `USE FitLifeHubDB`, chạy bản sao bỏ dòng đó khi đã chọn tên CSDL thử khác. Điền kết nối theo [cấu hình mẫu](../.env.example).
- Chạy `npm ci` trong cả hai thư mục web khi chưa cài phụ thuộc. Từ `web/backend`, chạy `npm run server`. Từ `web/frontend`, chạy `npm run dev -- --host 127.0.0.1`. Mở [giao diện demo local](http://127.0.0.1:5173) và đăng nhập. Nếu đổi địa chỉ trình duyệt, đặt `AUTH_ORIGIN` đúng địa chỉ đó, gồm giao thức và cổng.
- Trên máy đã kiểm thử, mật khẩu demo được bàn giao cục bộ trong `web/backend/.local/login-password-<tên>.txt`. File `accounts.json` chỉ lưu tên đăng nhập, mã liên kết seed và hash mật khẩu.
- Để cấp lại trên máy khác, từ `web/backend` chạy `npm run login-account -- <tên> <HoiVien|NhanSu> <mã>` với mã có trong CSDL đang cấu hình. Lệnh in mật khẩu sinh ngẫu nhiên một lần và lưu hash. Khởi động lại backend sau khi thêm tài khoản.

| Tên đăng nhập | Liên kết trong seed thử | Màn được cấp quyền |
| --- | --- | --- |
| `le-tan` | MaNV 49 | Bán gói, kiểm soát cổng |
| `hoi-vien-a`, `hoi-vien-b` | MaHV 1, 2 | Hồ sơ và lịch sử của mình, đặt/hủy lịch PT |
| `pt-demo` | MaNV và MaHLV 18 | Lịch dạy, hoàn thành buổi và InBody |
| `quan-ly` | MaNV 3, chi nhánh 1 | Báo cáo chi nhánh, kiểm soát cổng |
| `giam-doc` | MaNV 1 | Báo cáo toàn chuỗi, cấp lại mật khẩu nhân viên |
| `ban-hang` | MaNV 55, chi nhánh 1 | Bán lẻ |

## Quên mật khẩu

- Hội viên bấm **Quên mật khẩu?**. Nhập `hoi-vien-a` với email `hoi-vien-a@fitlife.example.invalid` đã gắn với MaHV 1 trong CSDL demo, rồi bấm **Gửi email giả lập**. Giao diện mở ngay form nhập mật khẩu mới. Tên đăng nhập và email phải khớp cùng hồ sơ. Mã đặt lại chỉ dùng một lần và có hiệu lực 5 phút. Nếu nạp lại seed, điền địa chỉ mẫu vào cột `HOI_VIEN.Email` cho MaHV 1 trong CSDL thử.
- Nhân viên liên hệ Giám đốc. Giám đốc đăng nhập bằng `giam-doc`, mở **Tài khoản nhân viên**, chọn tài khoản và xác nhận cấp lại. Hệ thống hiện mật khẩu mới một lần để giao lại cho nhân viên. Mật khẩu dùng được ngay và các phiên cũ của tài khoản hết hiệu lực. File bàn giao mật khẩu ban đầu chỉ có giá trị cho tới khi tài khoản được đặt lại.
- Bật `AUTH_DEMO_MAIL=true` trong backend local để dùng email giả lập. Demo hiển thị form thay cho việc gửi email thật. Luồng này mặc định tắt và chỉ được bật với địa chỉ loopback. Khi chạy bản dùng dữ liệu thật, cần gửi mã đặt lại qua email để xác minh người đang giữ hộp thư.

## Phiên và quyền

- `POST /api/auth/login` nhận `username` và `password`. `GET /api/auth/me` lấy lại hồ sơ khi tải trang. `POST /api/auth/logout` thu hồi phiên và xóa cookie. Thông tin vai trò, mã chủ thể và chi nhánh lấy từ SQL. API nghiệp vụ tiếp tục kiểm tra phạm vi của người gọi.
- Máy chủ tạo mã phiên ngẫu nhiên và giữ hash của mã trong bộ nhớ. Trình duyệt dùng cookie `HttpOnly`, `SameSite=Strict` trên `/api`. Login, logout và thao tác ghi dùng cookie chỉ nhận đúng `Origin` đã cấu hình. Phiên hết hạn tuyệt đối sau 120 phút theo mặc định. Đổi bằng `AUTH_SESSION_MINUTES` từ 1 đến 1440. Cookie HTTP chỉ dùng trên loopback. Khi dùng HTTPS, đặt `AUTH_SECURE_COOKIE=true`.
- Mỗi lần khởi động lại backend, các phiên cũ hết hiệu lực. Mô hình dành cho một backend demo local. Hệ thống dùng file cấu hình tài khoản, giới hạn số yêu cầu kiểm mật khẩu song song và chưa có hạ tầng tài khoản cho triển khai công khai.
- Token Bearer cũ tiếp tục dùng cho runner API và thiết bị cổng. Tạo bằng `npm run account -- ThietBi <MaThietBi>` rồi khởi động lại backend. Đặt `VITE_AUTH_MODE=token` nếu cần mở giao diện dùng token trước đây. Trong chế độ đó, đặt thêm `VITE_PT_USE_MOCK=false` để gọi API PT. Các tab chỉ có dữ liệu minh họa vẫn có trong chế độ token.

## Kết quả ngày 27/11/2026

Chạy trên Edge qua Vite và Express với seed nhóm trong CSDL thử riêng. SQL Server 2025 build 17.0.1155.3, compatibility 160. Chưa chạy trên engine SQL Server 2022.

- Lễ tân đăng nhập một lần, bán Trọn gói cho MaHV 6 và chuyển sang cổng 1. SQL ghi hóa đơn 47, một đăng ký gói và lượt check-in 9. Sai mật khẩu trả 401. Tải lại giữ phiên. Gửi lại cookie đã đăng xuất trả 401.
- Hội viên A và B đọc được lịch sử của mình và danh sách gói để đặt lịch PT. Hội viên B gọi thẳng API lịch sử của A nhận 403.
- PT MaHLV 18 mở lịch dạy. Ngày 27/11 có một lịch trùng mã với SQL.
- Quản lý mở báo cáo chi nhánh. API báo cáo toàn chuỗi và truy cập chi nhánh 2 đều trả 403. Giám đốc mở được bảng doanh thu có đủ 12 chi nhánh.
- Nhân viên bán hàng lập hóa đơn bán lẻ 48 cho khách vãng lai. Tồn MaSP 4 tại chi nhánh 1 giảm từ 78 xuống 77. Token cổng 1 đọc được đúng cổng 1 và bị từ chối khi xem log cổng 11.
- Phạm vi ghi nghiệp vụ qua trình duyệt gồm bán gói, check-in và bán lẻ. Ca dùng cookie để hoàn thành buổi PT, cập nhật InBody và điều chuyển nhân sự chưa chạy trên CSDL thử trong lượt này.
- Kiểm lại chức năng mật khẩu bằng Edge và bản sao file tài khoản. Email sai bị từ chối, email đúng mở ngay form đặt lại, và hội viên đăng nhập được bằng mật khẩu mới. Giám đốc cấp lại mật khẩu bán hàng và nhân viên đăng nhập được ngay. Trình duyệt dùng phiên cũ phải đăng nhập lại. API từ chối hội viên và nhân viên gọi quyền cấp lại. Bộ hồi quy đạt 84 ca backend, 18 ca frontend và build Vite.

Hai hóa đơn và lượt check-in trên được giữ lại để đối chiếu. Dùng CSDL mới nạp seed nếu cần lặp lại từ trạng thái ban đầu.
