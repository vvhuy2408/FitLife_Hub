# Đăng nhập và kết nối web

Web mặc định dùng phiên đăng nhập chung qua cookie. Cả frontend và backend dùng cùng bộ tài khoản đã chuẩn bị; quyền được đối chiếu lại từ CSDL.

## Chọn bộ dữ liệu

- Dùng dữ liệu demo lớn: làm theo `HUONG_DAN.md` ở gốc bộ Source web và gói `FitLife-Demo.zip` riêng của nhóm. Gói demo cung cấp backup và tài khoản tương ứng; không dùng ID của seed nhỏ cho bộ này.
- Dựng CSDL nhỏ mới: cài bộ [Scripts SQL](https://drive.google.com/drive/folders/1nW5hHUEWtrAbU_3Kq8p1gGFFWaYlI8kT), rồi chỉnh `MSSQL_SERVER`, `MSSQL_DATABASE` và driver trong `sourceApp/backend/.env` theo máy nhận. Dùng `.env.example` làm mẫu.

## Tạo tài khoản cho CSDL tự dựng

Tại `sourceApp/backend/`, sau khi cài thư viện bằng `npm ci`:

```powershell
npm run login-account -- ten-dang-nhap HoiVien MA_HOI_VIEN
```

Thay `MA_HOI_VIEN` bằng số ID có thật trong CSDL. Với nhân sự, thay `HoiVien` bằng `NhanSu` và dùng `MaNV` phù hợp; chức vụ và chi nhánh được lấy từ hồ sơ/công tác. Lệnh in mật khẩu ngẫu nhiên một lần và lưu hash trong `.local/accounts.json`. Lưu mật khẩu riêng và khởi động lại backend sau khi thêm tài khoản.

Nếu đã nhận bộ tài khoản của gói demo, sử dụng đúng bộ đó; không chạy lệnh tạo lại để mong lấy cùng mật khẩu.

## Chạy web

- Tại `sourceApp/backend/`: chạy `npm run server`.
- Tại `sourceApp/frontend/`: chạy `npm ci` lần đầu, rồi `npm run dev -- --host 127.0.0.1`.
- Mở http://127.0.0.1:5173. Nếu đổi địa chỉ frontend, chỉnh `AUTH_ORIGIN` đúng giao thức, host và cổng.
- Tên người dùng/vai trò trên giao diện đến từ phiên. API lấy danh tính từ phiên và kiểm tra quyền sở hữu/chi nhánh, không tin mã người gọi tự gửi trong body/query.
- Token Bearer và chế độ dữ liệu giả còn được giữ để phục vụ các chế độ kiểm thử cũ. Cấu hình mặc định của bộ bàn giao là `VITE_AUTH_MODE=session`.

## Phiên đăng nhập và đặt lại mật khẩu

- Các điểm gọi chung: `POST /api/auth/login`, `GET /api/auth/me`, `POST /api/auth/logout`. Cookie phiên dùng `HttpOnly`, `SameSite=Strict`; thao tác ghi kiểm tra `Origin` đã cấu hình.
- Phiên mặc định có hạn 120 phút, điều chỉnh bằng `AUTH_SESSION_MINUTES`. Khởi động lại backend làm các phiên cũ hết hiệu lực. Với HTTPS, cấu hình `AUTH_SECURE_COOKIE=true`.
- Hội viên dùng **Quên mật khẩu?**, nhập tên đăng nhập và email khớp hồ sơ. Luồng email giả lập chỉ dành cho local, cần `AUTH_DEMO_MAIL=true`; mã đặt lại dùng một lần, có hiệu lực 5 phút. Dữ liệu thật cần cơ chế xác minh qua email phù hợp.
- Nhân viên được Giám đốc cấp lại mật khẩu từ màn **Tài khoản nhân viên**. Mật khẩu mới chỉ hiển thị một lần; các phiên cũ của tài khoản hết hiệu lực.

Không đưa `.env`, `.local`, token, mật khẩu hoặc cookie vào source hay URL. Các lệnh kiểm thử SQL/browser cần CSDL và môi trường thử riêng; xem README backend và dùng repo đầy đủ khi runner cần source SQL ngoài thư mục web.
