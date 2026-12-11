# Backend FitLife Hub

API Express cho hội viên, PT, check-in, Spa, bán hàng, kho, Loyalty, báo cáo và nhân sự. Tiền tố API là `/api`.

## Chạy local

Cài CSDL theo [Scripts](../../Scripts/HUONG_DAN.md). Tại `sourceApp/backend/`:

```powershell
npm ci
Copy-Item .env.example .env
# Điền server, tên CSDL và driver phù hợp.
npm run login-account -- demo HoiVien 1
npm run server
```

Thay `1` bằng mã hội viên thật. Với nhân viên, dùng `NhanSu` và mã nhân sự; chức vụ/chi nhánh được đọc từ CSDL. Mật khẩu ngẫu nhiên chỉ hiển thị một lần, hash được lưu trong `.local/accounts.json`. Khởi động lại server sau khi thêm tài khoản. Không chép đè `.env` hoặc tài khoản của một bản demo đang dùng.

Windows Authentication dùng `MSSQL_DRIVER=msnodesqlv8`, ODBC Driver và `MSSQL_TRUSTED_CONNECTION=true`. SQL Authentication dùng `tedious` cùng user/password được cấp; xem `.env.example`. Mặc định API ở `http://127.0.0.1:3000`.

## Cấu trúc và quyền

- `src/app.mjs`, `server.mjs`, `db/`: ghép API, khởi động và kết nối SQL.
- `modules/auth/`, `middleware/`: tài khoản, cookie, token và đối chiếu danh tính nghiệp vụ.
- `modules/hoi-vien/`, `check-in/`, `spa/`, `pt/`: hồ sơ, thẻ/gói, lịch hẹn, buổi tập, đánh giá và InBody.
- `modules/ban-goi/`, `ban-le/`, `loyalty/`: hóa đơn, gia hạn, kho và đổi thưởng.
- `modules/bao-cao/`: báo cáo, nhân sự, điều chuyển và chuyên môn KTV Spa CN18.
- `test/member-services/`, `test/sales-services/` và các test chung: kiểm tra API bằng repository giả.

API kiểm vai trò, chủ dữ liệu và chi nhánh từ phiên; không lấy danh tính tự khai trong body/query. Role hội viên mới là `fitlife_member_api`; SQL giữ tương thích role cũ. Endpoint token chuẩn `/api/identity/session`, alias cũ `/api/huy/session` còn được hỗ trợ.

Xem [đăng nhập](docs/dang-nhap-demo.md), [hội viên/check-in/Spa](docs/api-hoi-vien-va-check-in.md), [bán hàng/kho/Loyalty](docs/api-ban-hang-kho-va-loyalty.md).

## Kiểm thử

```powershell
npm test
npm run test:member-services
npm run test:sales-services
npm run test:reports
npm run test:sql
```

Bốn lệnh đầu không cần SQL Server. `test:sql` dùng chính bộ `Scripts/` trong bản nộp để tạo CSDL GUID mới, chạy 01–07, kiểm tra module/quyền và xóa đúng CSDL/job đó; cần Windows, SQL Server và `sqlcmd`. Đặt `MSSQL_SERVER` trong môi trường khi instance khác `.\MSSQL2022`. Bộ này kiểm tra cài đặt và nghiệp vụ mẫu, không thay kiểm thử trình duyệt hoặc benchmark dữ liệu lớn đã lưu trữ.
