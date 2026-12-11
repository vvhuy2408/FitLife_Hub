# Backend FitLife Hub

API Node.js/Express dùng chung cho hội viên, PT, check-in, Spa, bán hàng, kho, Loyalty, báo cáo và nhân sự. Tất cả API có tiền tố `/api`.

## Cài đặt và chạy

Cần Node.js 22.12 trở lên và SQL Server 2022. Cài CSDL bằng [bộ Scripts SQL bàn giao](https://drive.google.com/drive/folders/1nW5hHUEWtrAbU_3Kq8p1gGFFWaYlI8kT); trong repo đầy đủ, nguồn nằm tại `database/`. Xem [đăng nhập và kết nối](docs/dang-nhap-demo.md) để tạo tài khoản theo đúng dữ liệu đang dùng.

```powershell
# Tại web/backend
npm ci
Copy-Item .env.example .env
# Điền thông số SQL Server/CSDL trong .env trước khi chạy.
npm run server
```

Mặc định backend lắng nghe `http://127.0.0.1:3000`. Windows Authentication dùng `MSSQL_DRIVER=msnodesqlv8`, `MSSQL_TRUSTED_CONNECTION=true` và ODBC Driver phù hợp. SQL Authentication dùng `tedious`, `MSSQL_USER`, `MSSQL_PASSWORD`; xem mẫu `.env.example`. Không đưa `.env`, `.local/`, mật khẩu hoặc token vào Git/Drive.

## Cấu trúc theo chức năng

- `src/app.mjs`, `src/server.mjs`: ghép API và khởi động server.
- `src/db/`: pool SQL và đối chiếu danh tính với CSDL.
- `src/modules/auth/`, `src/middleware/`: tài khoản, cookie, token và kiểm tra phiên; `identity-session.mjs` kiểm tra danh tính nghiệp vụ.
- `src/modules/hoi-vien/`, `check-in/`, `spa/`: đăng ký, thẻ, gói đang sở hữu, lịch sử, đánh giá, quét cổng và lịch Spa; xem [hợp đồng API](docs/api-hoi-vien-va-check-in.md).
- `src/modules/pt/`: hồ sơ, đặt/hủy lịch, lịch dạy, buổi tập, InBody, mục tiêu và hiệu suất.
- `src/modules/ban-goi/`, `ban-le/`, `loyalty/`: hóa đơn, gia hạn, bán lẻ, kho và đổi thưởng; xem [hợp đồng API](docs/api-ban-hang-kho-va-loyalty.md).
- `src/modules/bao-cao/`: báo cáo, nhân sự, điều chuyển và chính sách hoa hồng.
- `src/utils/request-validation.mjs`: kiểm tra trường, ID và khoảng ngày dùng chung.
- `test/member-services/`, `test/sales-services/`: kiểm thử theo nhóm chức năng. Các file test cấp trên kiểm xác thực, PT và báo cáo.

## Kiểm thử

```powershell
npm test
npm run test:member-services
npm run test:sales-services
npm run test:reports
```

`npm test` chạy toàn bộ bộ unit/API dùng repository giả, không cần SQL Server. Kiểm thử SQL, trình duyệt và fixture tạo CSDL riêng được chạy tách biệt:

```powershell
$env:MSSQL_SERVER='.\MSSQL2022'
npm run test:sql:member-services
npm run test:sql:cn01
npm run test:sql:cn07
npm run test:sql:cn06
npm run test:sql:cn03
npm run test:sql:cn04-cn05
npm run test:web:sales-services
```

Các runner SQL hội viên/bán hàng tạo CSDL GUID riêng rồi dọn đúng CSDL đó. Một số runner PT/báo cáo cần được gọi qua script chuẩn bị tại `scripts/` của repo; không trỏ chúng vào CSDL nhóm. Chỉ chạy runner trình duyệt khi máy đã có trình duyệt tương ứng. Xem `package.json` để biết các lệnh `test:browser:*`.

## Quyền và tương thích

DBA cấp tài khoản dịch vụ vào các role đúng module theo `database/05-phan-quyen.sql`; backend vẫn kiểm tra vai trò và chủ dữ liệu của từng người dùng. Role hội viên hiện dùng `fitlife_member_api`; script nối role tên cũ vào role mới để giữ quyền của user đã cấu hình. Không cấp quyền ghi bảng trực tiếp cho role này.

Phiên token dùng `GET /api/identity/session`. Alias cũ `/api/huy/session` được giữ cho bản frontend đã phát hành. Tài khoản đăng nhập chung dùng `/api/auth/*`; PT tiếp tục dùng hợp đồng `/api/pt/*` hiện hành.

`npm run demo:setup:member` dựng dữ liệu demo nhỏ và token local riêng, từ các nguồn SQL trong repo đầy đủ. Lệnh từ chối ghi đè `.env` hiện có; bản Source web riêng cần nhận thêm nguồn SQL nếu muốn dùng runner này. Với bộ demo đã bàn giao, dùng hướng dẫn khôi phục của chính bộ đó.
