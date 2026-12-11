# Frontend FitLife Hub

Giao diện React, Vite và Tailwind cho các chức năng hội viên, PT, check-in, Spa, bán hàng, kho, Loyalty, báo cáo và nhân sự.

## Chạy local

Chuẩn bị CSDL, backend và tài khoản theo [hướng dẫn đăng nhập](../backend/docs/dang-nhap-demo.md). Tại `sourceApp/frontend`:

```powershell
npm ci
npm run dev -- --host 127.0.0.1
```

Mở `http://127.0.0.1:5173`. Vite proxy `/api` về backend tại cổng 3000; có thể đổi bằng `API_PROXY_TARGET`. Mặc định dùng đăng nhập cookie và API thật. Chức năng và phạm vi dữ liệu phụ thuộc vai trò lấy từ backend.

## Cấu trúc theo chức năng

- `src/features/hoi-vien/`, `check-in/`, `pt/`: hồ sơ, thẻ, gói, lịch hẹn, lịch sử, buổi tập và báo cáo chuyên môn.
- `src/features/ban-goi/`, `ban-le/`, `thanh-toan/`: mua/gia hạn gói, bán lẻ và xác nhận thanh toán mô phỏng.
- `src/features/bao-cao/`, `auth/`: báo cáo, nhân sự và quản lý tài khoản.
- `src/features/api-client.mjs`: gửi request, token, timeout, hủy đọc và chuẩn hóa lỗi.
- `src/features/auth-session.js`: phiên đăng nhập chung và token tương thích.
- `src/features/TokenConnection.jsx`: form kết nối token trong chế độ demo token.
- `src/components/`, `context/`, `utils/`: thành phần giao diện, trạng thái và tiện ích dùng chung.
- `src/mock/`: dữ liệu minh họa cho chế độ mock; không thay thế kết quả API thật khi lỗi.
- `test/`: kiểm thử giao diện và thành phần React.

## Cấu hình và kiểm thử

`.env.example` dùng các tên `VITE_AUTH_MODE`, `VITE_API_URL`, `VITE_API_USE_MOCK` và `VITE_PT_USE_MOCK`. Chế độ mặc định là session. Chỉ bật `VITE_AUTH_MODE=token` khi cần demo token; tên `VITE_HUY_*` cũ vẫn được đọc tại lớp tương thích, nhưng cấu hình mới dùng `VITE_API_*`.

```powershell
npm test
npm run test:member-services
npm run test:sales-services
npm run test:reports
npm run build
```

`npm test` chạy mọi file unit test trong `test/` tuần tự; không cần SQL Server. `build` tạo `dist/`. Thư viện đã cài, bản build, token và cấu hình thật không thuộc gói source. Giao diện thanh toán hiện mô phỏng, chưa có kết nối ngân hàng/VNPay thật.
