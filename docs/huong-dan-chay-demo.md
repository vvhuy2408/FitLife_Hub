# Hướng dẫn chạy FitLife Hub

## 1. Chuẩn bị

Máy cần có:

- SQL Server 2022.
- Node.js từ 22.12 trở lên.
- ODBC Driver 17 hoặc 18.
- Tài khoản Windows có quyền tạo CSDL trên SQL Server.

Nhận `FitLife-Demo.zip` từ Huy, giải nén rồi mở thư mục `FitLife-Demo`. Gói có sẵn code, backup DB và tài khoản. Không cần chép vào repo đang làm.

## 2. Khôi phục CSDL

Mở PowerShell tại thư mục vừa giải nén và chạy:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\khoi-phuc-demo.ps1 -ServerInstance '.\MSSQL2022'
```

Thay `.\MSSQL2022` bằng tên server bạn dùng trong SSMS. Khi báo **PASS**, chuyển sang bước 3.

Nếu máy dùng ODBC Driver 18, dùng lệnh này:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\khoi-phuc-demo.ps1 -ServerInstance '.\MSSQL2022' -OdbcDriver 'ODBC Driver 18 for SQL Server'
```

Script tự khôi phục DB, chép tài khoản và tạo cấu hình kết nối. Không xóa hoặc ghi đè DB cũ. Nếu báo DB `FitLifeHubDB` đã có, gửi thông báo cho Huy; không tự xóa DB.

Máy dùng SQL Express hoặc chưa có quyền tạo job: thêm `-BoQuaJob` vào cuối lệnh. Nếu báo không đọc được file `.bak`, gửi lỗi để kiểm tra quyền đọc của SQL Server.

## 3. Chạy web

Mở **PowerShell thứ nhất** tại thư mục `FitLife-Demo`:

```powershell
cd .\web\backend
npm ci
npm run server
```

Mở **PowerShell thứ hai** tại cùng thư mục:

```powershell
cd .\web\frontend
npm ci
npm run dev -- --host 127.0.0.1
```

Giữ hai cửa sổ đang chạy và mở **http://127.0.0.1:5173**.

`npm ci` chỉ cần chạy lần đầu hoặc khi thay đổi thư viện. Nếu lệnh báo lỗi, dừng và gửi lỗi cho Huy. Nếu cổng 3000 hoặc 5173 đang được dùng, không mở thêm một bản web cùng cổng.

## 4. Đăng nhập

Xem mật khẩu trong `tai-khoan/TAI_KHOAN_DEMO.txt`. Không cần tạo lại tài khoản.

- Lễ tân: `le-tan`.
- Hội viên A: `hoi-vien-a`.
- Hội viên B: `hoi-vien-b`.
- Huấn luyện viên: `pt-demo`.
- Quản lý: `quan-ly`.
- Giám đốc: `giam-doc`.
- Nhân viên bán hàng: `ban-hang`.

Để xem lịch sử mẫu, chọn khoảng ngày trong tháng 10–11/2026. Khi đặt lịch mới, chọn ngày và ca tương lai còn trống. Hạn gói/voucher và lịch Spa phụ thuộc ngày thực tế.

## 5. Job tự động

Máy có SQL Server Agent: mở PowerShell bằng **Run as administrator**, chạy:

```powershell
Start-Service -Name 'SQLAgent$MSSQL2022'
```

Thay `MSSQL2022` bằng tên instance thực tế. Instance mặc định dùng tên dịch vụ `SQLSERVERAGENT`. SQL Express bỏ qua bước này.

- **00:00:** xét hạng Loyalty.
- **01:00:** tổng hợp doanh thu và check-in.

Máy và Agent phải đang chạy khi đến giờ. Nếu Agent ở chế độ `Manual`, cần bật lại sau khi khởi động Windows. Script khôi phục không tự bật dịch vụ.

## Lưu ý

- Mỗi thành viên dùng DB riêng trên máy mình. Dữ liệu ban đầu giống nhau, sau khi thao tác sẽ khác nhau.
- Gói có mật khẩu demo, chỉ chia sẻ trong nhóm, không đưa lên Git.
- Khi gặp lỗi, gửi ảnh lỗi cùng tên server SQL cho Huy.

## Dùng script từ Git

Script trong repo không chứa backup hoặc tài khoản. Nếu muốn dùng bản script trên Git với gói đã giải nén:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\csdl-web\khoi-phuc-demo.ps1 -ThuMucGoi 'C:\FitLife-Demo' -ServerInstance '.\MSSQL2022'
```

Thay đường dẫn gói và tên server theo máy mình. Minh chứng kỹ thuật nằm trong thư mục `ky-thuat` của gói; không cần đọc để chạy web.
