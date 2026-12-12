# FitLife Hub

FitLife Hub là ứng dụng quản lý chuỗi phòng tập, kết nối việc chăm sóc hội viên, tổ chức lịch tập và vận hành chi nhánh trên cùng một hệ thống. Hội viên có thể theo dõi dịch vụ của mình; nhân viên và quản lý làm việc trên giao diện phù hợp với vai trò được cấp.

Ứng dụng sử dụng React cho giao diện, Node.js/Express cho API và SQL Server 2022 để lưu trữ, xử lý dữ liệu nghiệp vụ.

## Tính năng chính

- **Hội viên và gói dịch vụ:** quản lý hồ sơ, đăng ký và gia hạn gói, cấp thẻ QR, tra cứu hóa đơn và lịch sử sử dụng dịch vụ.
- **Lịch tập và PT:** đặt hoặc hủy lịch, theo dõi lịch dạy, ghi nhận buổi tập, chỉ số InBody, mục tiêu tập luyện và đánh giá huấn luyện viên.
- **Check-in và Spa:** kiểm tra quyền vào phòng tập, theo dõi lượt check-in và quản lý lịch hẹn Spa.
- **Bán hàng và kho:** bán gói tập, bán lẻ sản phẩm, lập phiếu nhập hoặc điều chỉnh kho và theo dõi tồn kho.
- **Loyalty và ưu đãi:** theo dõi điểm, hạng thành viên, đổi và sử dụng voucher.
- **Quản lý chuỗi:** xem báo cáo vận hành, doanh thu, nhân sự, thiết bị và hoa hồng; quản lý điều chuyển nhân sự và tài khoản nhân viên.

## Các vai trò sử dụng

- **Hội viên:** quản lý gói đang dùng, lịch PT/Spa, kết quả tập luyện, điểm thưởng và hóa đơn cá nhân.
- **Huấn luyện viên PT:** theo dõi lịch dạy, ghi nhận kết quả buổi tập và chỉ số thể hình của học viên.
- **Lễ tân:** tiếp nhận hội viên, quản lý thẻ, bán hoặc gia hạn gói và kiểm soát check-in tại quầy.
- **Nhân viên bán hàng:** thực hiện bán lẻ, nhập kho và điều chỉnh tồn kho.
- **Quản lý chi nhánh:** giám sát check-in và các báo cáo vận hành trong phạm vi chi nhánh.
- **Giám đốc:** theo dõi số liệu toàn chuỗi, quản lý nhân sự, chính sách hoa hồng và tài khoản nhân viên.

Chức năng và dữ liệu hiển thị được xác định từ tài khoản đăng nhập, vai trò và chi nhánh trong cơ sở dữ liệu.

## Cài đặt và chạy trên máy cá nhân

Các lệnh dưới đây dùng PowerShell trên Windows và Windows Authentication để kết nối SQL Server.

### 1. Chuẩn bị môi trường

- Node.js **22.12 trở lên** và npm.
- SQL Server **2022** cùng công cụ `sqlcmd` trong `PATH`.
- Microsoft ODBC Driver **17 for SQL Server** khi dùng cấu hình Windows Authentication mẫu.
- Tài khoản Windows có quyền tạo cơ sở dữ liệu trên SQL Server đã chọn.

Tải mã nguồn và mở thư mục dự án:

```powershell
git clone https://github.com/vvhuy2408/FitLife_Hub.git
Set-Location FitLife_Hub
```

### 2. Tạo cơ sở dữ liệu

Chạy tại thư mục gốc của dự án, thay `ServerInstance` bằng tên SQL Server trên máy:

```powershell
.\Scripts\cai-dat.ps1 -ServerInstance '.\MSSQL2022' -TenCsdl 'FitLife_Local' -BoQuaJob
```

Bộ cài tạo cấu trúc dữ liệu, dữ liệu mẫu, các thủ tục nghiệp vụ và quyền truy cập. Tên cơ sở dữ liệu phải bắt đầu bằng `FitLife_` và chưa tồn tại; bộ cài từ chối ghi đè dữ liệu cũ.

`-BoQuaJob` phù hợp để chạy thử cục bộ và dùng với SQL Server Express. Nếu cần các tác vụ tự động xét hạng Loyalty và tổng hợp báo cáo, xem [hướng dẫn SQL](Scripts/HUONG_DAN.md) để cài và vận hành SQL Server Agent jobs.

### 3. Cấu hình và khởi động backend

```powershell
Set-Location sourceApp/backend
npm ci
Copy-Item .env.example .env
```

Mở `.env`, chỉnh kết nối theo cơ sở dữ liệu vừa tạo:

```dotenv
MSSQL_DRIVER=msnodesqlv8
MSSQL_SERVER=.\MSSQL2022
MSSQL_DATABASE=FitLife_Local
MSSQL_TRUSTED_CONNECTION=true
MSSQL_ODBC_DRIVER=ODBC Driver 17 for SQL Server
AUTH_ORIGIN=http://127.0.0.1:5173
PORT=3000
```

Nếu dùng SQL Authentication, xem cách cấu hình trong [README backend](sourceApp/backend/README.md). Với bản cài đã có cấu hình, cập nhật `.env` hiện tại thay vì chép lại file mẫu.

Tạo một tài khoản hội viên cho bộ dữ liệu mẫu mới rồi chạy API:

```powershell
npm run login-account -- hoi-vien HoiVien 1
npm run server
```

Lệnh tạo tài khoản hiển thị mật khẩu ngẫu nhiên một lần. Lưu mật khẩu này để đăng nhập. Mã `1` là hội viên trong cơ sở dữ liệu mẫu mới; khi dùng bộ dữ liệu khác, thay bằng `MaHV` có thật. Cách tạo tài khoản nhân viên và xác định vai trò được trình bày trong [hướng dẫn đăng nhập](sourceApp/backend/docs/dang-nhap-demo.md).

Backend mặc định chạy tại `http://127.0.0.1:3000`.

### 4. Khởi động giao diện

Mở terminal thứ hai tại thư mục gốc của dự án:

```powershell
Set-Location sourceApp/frontend
npm ci
npm run dev -- --host 127.0.0.1
```

Mở [FitLife Hub trên máy cá nhân](http://127.0.0.1:5173) và đăng nhập bằng tài khoản vừa tạo. Giữ cả backend và frontend chạy trong khi sử dụng. Giao diện mặc định kết nối API thật qua Vite proxy.

## Dữ liệu và tích hợp

Bộ cài đi kèm dữ liệu mẫu nhỏ để bắt đầu sử dụng và kiểm tra các chức năng. Có thể tạo bộ dữ liệu lớn theo [hướng dẫn dữ liệu](Scripts/du-lieu-lon/README.md). Các công cụ [đo hiệu năng](Scripts/do-hieu-nang/README.md) dành cho cơ sở dữ liệu thử nghiệm riêng.

Thanh toán, camera quét QR và email khôi phục mật khẩu hiện được mô phỏng. Các thao tác nghiệp vụ qua API sử dụng dữ liệu SQL Server. Cấu hình email mô phỏng và các chế độ kết nối khác được mô tả trong hướng dẫn backend.

Thông tin kết nối và tài khoản được lưu cục bộ. Giữ `.env`, `.local/`, mật khẩu và bản sao lưu cơ sở dữ liệu ngoài Git.

## Cấu trúc dự án

- [`sourceApp/frontend/`](sourceApp/frontend/README.md): giao diện React, Vite, Tailwind CSS và các kiểm thử giao diện.
- [`sourceApp/backend/`](sourceApp/backend/README.md): API Express, đăng nhập, phân quyền, kết nối SQL Server và các kiểm thử API.
- [`Scripts/`](Scripts/HUONG_DAN.md): bộ cài cơ sở dữ liệu, dữ liệu mẫu, thủ tục, trigger, chỉ mục và tác vụ tự động.

## Kiểm tra mã nguồn

- Tại `sourceApp/backend/`, chạy `npm test` để kiểm tra API và logic xử lý bằng dữ liệu giả lập; không cần SQL Server.
- Tại `sourceApp/frontend/`, chạy `npm test` để kiểm tra giao diện và `npm run build` để tạo bản build.
- Tại `sourceApp/backend/`, chạy `npm run test:sql` để kiểm tra bộ cài và nghiệp vụ mẫu trên cơ sở dữ liệu tạm mới. Lệnh cần Windows, SQL Server và `sqlcmd`, đồng thời tự dọn cơ sở dữ liệu và jobs do lượt kiểm tra tạo ra.
