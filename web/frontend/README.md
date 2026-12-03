# FitLife Hub — Frontend Web Demo

Giao diện React + Vite + Tailwind CSS phục vụ demo UI cho đồ án **FitLife Hub** (hệ thống quản lý chuỗi 12 phòng tập).

---

## Khởi chạy nhanh

Khởi động backend và chuẩn bị tài khoản theo [hướng dẫn demo](../backend/docs/dang-nhap-demo.md), rồi từ gốc repo chạy:

```bash
cd web/frontend
npm ci
npm run dev -- --host 127.0.0.1
```

Mở [FitLife Hub](http://127.0.0.1:5173). Mặc định giao diện dùng đăng nhập chung và dữ liệu API thật, gồm cả PT. Tải lại trang sẽ đọc phiên từ backend. Đặt `VITE_AUTH_MODE=token` nếu cần chạy giao diện cũ hoặc xem các tab minh họa.

---

## Vị trí file `api.js` của từng thành viên

| Thành viên | Module | Vị trí file `api.js` | Phân hệ |
|:---|:---|:---|:---|
| **Quyên** | Bán Gói Dịch Vụ | `src/features/ban-goi/api.js` | KB3: Bán gói mới, Gia hạn, Vé Spa lẻ, Voucher, Hóa đơn |
| **Huy** | Check-in & Hội viên | `src/features/check-in/api.js` | KB1: Cổng kiểm soát QR |
| **Huy** | Hội viên | `src/features/hoi-vien/api.js` | KB7: Gói sở hữu, lịch sử check-in, buổi tập, đánh giá và xem InBody |
| **Vỹ** | Đặt/Hủy lịch PT, mục tiêu | `src/features/hoi-vien/api-pt.js` | KB2: Hồ sơ PT, lịch hẹn, ca trống, đặt/hủy; CN20: mục tiêu/InBody gần nhất |
| **Vỹ** | PT | `src/features/pt/api.js` | KB6: Lịch dạy, hoàn thành/sửa tiến độ, InBody; CN08/09: hiệu suất; CN10: học viên |
| **Mỹ** | Báo cáo | `src/features/bao-cao/api.js` | KB4,5,8: Lấp đầy, Doanh thu, 12 CN 6 tháng, Hoa hồng |

---

## Cấu hình token và dữ liệu minh họa

Chế độ token dùng biến trong [.env.example](.env.example). Có thể đặt `VITE_HUY_USE_MOCK=true` để xem dữ liệu mẫu của Huy. Xem [cách chạy API và token của Huy](../backend/docs/huy.md). `npm run test:huy` kiểm tra tương tác React của check-in, lịch sử và phiên PT cũ.

### Chia phần trang Hội viên cho Huy và Vỹ

- **Huy** sửa [HoiVienPage.jsx](src/features/hoi-vien/HoiVienPage.jsx) và [api.js](src/features/hoi-vien/api.js): gói đang sở hữu, lịch sử check-in, buổi tập, đánh giá và xem InBody.
- **Vỹ** sửa [DatLichPTTab.jsx](src/features/hoi-vien/DatLichPTTab.jsx) và [api-pt.js](src/features/hoi-vien/api-pt.js): toàn bộ tab đặt/hủy PT, gồm state, tải lịch hẹn, ca trống và xử lý đặt/hủy.
- Trang cha truyền `maHV` và `dsGoi` cho chế độ mock. Khi gọi API thật, tab PT tự lấy danh tính từ `/api/pt/session` và đăng ký từ `/api/pt/dang-ky`; không dùng gói mock của trang cha để đặt lịch.
- Tab PT được giữ mount và ẩn bằng `hidden` khi chọn tab khác để giữ ngày, gói, ca đang chọn và trạng thái lịch hẹn.
- [Mục tiêu tập luyện CN20](src/features/pt/MucTieuTapLuyenTab.jsx) thuộc Vỹ, được nhúng bằng một tab riêng trong trang Hội viên; tạo/sửa và tự cập nhật trạng thái, đối chiếu InBody gần nhất. CN09/CN10 mở ở trang PT; CN08 nhúng trong trang Báo cáo. Các tab này gọi API thật trong chế độ đăng nhập chung, không lấy số liệu mẫu khi API lỗi.
- Phần Huy cấu hình bằng `VITE_HUY_*`; `api-pt.js` giữ cấu hình riêng của Vỹ. Khi Vỹ dùng mock, tab PT vẫn có gói minh họa mà không cần API Huy. Khi Vỹ tắt mock, tab PT tự lấy phiên và đăng ký từ API PT, không phụ thuộc trạng thái kết nối Huy. Tab PT thật vẫn mở được khi tài khoản demo của khung chưa có MaHV.

Kiểm thử các phần bổ sung của Vỹ từ `web/frontend`:

```powershell
node --test --test-concurrency=1 test/pt-workspace.test.mjs test/pt-member-pages.test.mjs
```

Ngày 30/11/2026: 14/14 ca mới đạt; hồi quy `npm run test:huy` 35/35 và màn báo cáo 1/1 đạt; build thành công. [Minh chứng trình duyệt và SQL thật](../../docs/bao-cao/images/task8-vy/2026-11-30/bo-sung-pt/manifest.json) có 21 ca/75 truy vấn/11 ảnh, gồm cả các luồng PT trước đây. Xem [hợp đồng API và cách chạy lại](../backend/README.md#hợp-đồng-api).

### Kiểm thử PT với token Bearer

Khởi động [backend chung](../backend/README.md) trên cổng 3000 và tạo token local cho hội viên/PT có thật trong CSDL đã cấu hình. Từ `web/frontend`, chạy PowerShell:

```powershell
$env:VITE_AUTH_MODE = 'token'
$env:VITE_PT_USE_MOCK = 'false'
npm run dev -- --host 127.0.0.1
```

Vite chuyển toàn bộ `/api` sang backend chung `http://127.0.0.1:3000`; có thể đặt `API_PROXY_TARGET` nếu dùng cổng khác. Module PT dùng tiền tố `/api/pt` trên cùng server.

Trong DevTools của tab local, đặt `sessionStorage.setItem('fitlife.pt.token', '<token local>')` rồi tải lại trang. Dùng tab trình duyệt riêng cho hội viên và PT. Token phải được backend cấp đúng danh tính; Role Switcher của khung demo chỉ đổi giao diện, không cấp quyền API. Không đưa token lên URL, ảnh báo cáo hoặc Git.

Chọn **Hội Viên → Đặt & Hủy lịch PT** hoặc **Lịch Dạy PT**. Mã hội viên/PT trong vùng Vỹ lấy từ API. Các thẻ gói phía trên, lịch sử và tên tài khoản của khung chung vẫn có thể là mock; ảnh bằng chứng chỉ chụp vùng Vỹ đã đối soát SQL.

Để tự dựng CSDL thử, thao tác và chụp ảnh, từ gốc repo chạy `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-task8-pt.ps1 -CaptureUi`. Xem [hướng dẫn bằng chứng](../backend/README.md#chạy-lại-và-chụp-ảnh-sau-đối-soát-sql).

---

## Cấu trúc thư mục

```
web/frontend/
├── src/
│   ├── context/AppContext.jsx     ← State toàn cục, demo accounts, role switcher
│   ├── components/                ← Layout, TopNavigation, Header, Modal, StatCard, Toast
│   ├── features/
│   │   ├── ban-goi/               ← Quyên (KB3)
│   │   ├── check-in/              ← Huy (KB1)
│   │   ├── hoi-vien/              ← Huy (HoiVienPage.jsx, api.js); Vỹ (DatLichPTTab.jsx, api-pt.js)
│   │   ├── pt/                    ← Vỹ (KB6)
│   │   └── bao-cao/               ← Mỹ (KB4, KB5, KB8)
│   └── mock/index.js              ← Dữ liệu mock chung (khớp 100% cấu trúc API)
├── package.json
├── vite.config.js
├── tailwind.config.js
└── README.md
```

---

## Tài khoản demo

| Vai trò | Tên | MaNV / MaHV | MaCN |
|:---|:---|:---|:---|
| Lễ tân CN01 | Nguyễn Thị Lan | MaNV: 49 | CN 1 |
| Hội viên | Trần Minh Hùng | MaHV: 6 | CN 1 |
| Huấn luyện viên PT | Võ Văn Thắng | MaNV/MaHLV: 77704 | CN 1 |
| Quản lý CN01 | Lê Văn Quản | MaNV: 2 | CN 1 |
| Giám đốc | Phạm Thị Giám | MaNV: 1 | — |

Chuyển đổi nhanh bằng **Role Switcher** ở góc trên bên phải của ứng dụng.

---

## Phụ trách & Liên hệ

- Khung UI dùng chung: Mỹ (Châu Phụng Mỹ — MSSV: 24127453)
- Backend SP references: xem `sql/04-procedure-function/huong-dan-demo-phan-he-4.md`
