# Hướng dẫn chạy FitLife Hub

Bản bàn giao 03/12/2026 dùng DB `FitLifeHub` đã chỉnh dữ liệu mẫu và giao diện menu ngang phía trên cho đủ sáu vai trò. Thành viên nhận ZIP mới từ Huy để dựng DB chính thức của đồ án trên máy mình; đây vẫn là dữ liệu giả lập phục vụ học tập, không phải dữ liệu khách hàng thật.

## 1. Chuẩn bị

Máy cần có:

- SQL Server 2022.
- Node.js từ 22.12 trở lên.
- ODBC Driver 17 hoặc 18.
- Tài khoản Windows có quyền tạo CSDL trên SQL Server.

Nhận `FitLife-Demo.zip` từ Huy, giải nén rồi mở thư mục `FitLife-Demo`. Gói có sẵn code, backup DB và tài khoản. Không cần chép vào repo đang làm.

Bản này dùng **DB lớn của cả bốn phân hệ**, có **43 bảng nghiệp vụ**, tên mặc định `FitLifeHub`. File sao lưu là `FitLifeHub.bak`; các bảng trung gian để sinh dữ liệu đã được bỏ khỏi bản web. Không dùng ZIP cũ để dựng lại DB.

- Huy: 80.000 hội viên, 200.001 đăng ký gói, 1.656.003 lượt check-in, 118.369 lịch Spa.
- Vỹ: 121.164 lịch PT, 109.800 buổi tập và hoa hồng, 94.201 InBody, 73.801 đánh giá, 3.600 mục tiêu.
- Quyên: 805.901 hóa đơn, 1.111.104 dòng chi tiết, 782.530 lịch sử tích điểm, 10.020 phiếu kho.
- Mỹ: 12 chi nhánh, 434 nhân sự (384 PT), 437 lịch sử công tác, 48 thiết bị; báo cáo đã có dữ liệu tổng hợp toàn kỳ.

Đây là dữ liệu tổng hợp để chạy và thử web. Danh mục và nhân sự giữ quy mô bộ lớn do nhóm xây dựng; không nhân số dòng mọi bảng lên cùng một mức. Lịch Spa, mục tiêu và tổng hợp báo cáo là phần bổ sung cho bản web, không phải số liệu benchmark mới.

Trong DB mới trên máy Huy, tên của 80.000 hội viên và nhân sự là tên tiếng Việt giả lập. Hồ sơ đã chia trên 12 chi nhánh/lễ tân, có thời gian đăng ký khác nhau và email theo tên dùng miền mẫu. Mã hội viên, tài khoản đăng nhập, SĐT/CCCD giữ nguyên; gói, hóa đơn, PT và InBody vẫn liên kết đúng chủ. Chi nhánh ghi nhận doanh thu Online được tổng hợp lại theo chi nhánh đăng ký mới. Đây vẫn là dữ liệu thử, không phải dữ liệu khách hàng thật.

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

Script tự khôi phục DB, đối chiếu số dòng của toàn bộ bảng, chép tài khoản và tạo cấu hình kết nối. Không xóa hoặc ghi đè DB cũ. Nếu báo DB `FitLifeHub` đã có, gửi thông báo cho Huy; không tự xóa DB. Luôn giải nén gói mới vào thư mục mới, vì script cũng từ chối ghi đè cấu hình backend đã có.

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

Để xem lịch sử mẫu, chọn tháng **10/2026**. Hóa đơn có từ **11/2024 đến 10/2026** và một giao dịch bổ sung ngày 29/11/2026; lịch sử PT từ **05–10/2026**. Nếu giao diện đang chọn tháng hiện tại, đổi bộ lọc về kỳ có dữ liệu. Bộ lịch sử giữ nguyên ngày gốc, không tự dời ngày theo máy.

Hội viên A ánh xạ tới `MaHV=1`, hội viên B tới `MaHV=3601`, PT tới `MaHLV=27`. Tên đăng nhập và mật khẩu giữ bộ cũ; mã đối tượng đã đổi theo DB lớn. Khi đặt lịch mới, cần gói còn hạn/còn buổi và ca tương lai còn trống. Có thể mua gói mới qua màn bán gói/gia hạn trước khi đặt; hạn gói và voucher phụ thuộc ngày thực tế.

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
