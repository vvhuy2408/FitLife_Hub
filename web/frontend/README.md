# FitLife Hub — Frontend Web Demo

Giao diện React + Vite + Tailwind CSS phục vụ demo UI cho đồ án **FitLife Hub** (hệ thống quản lý chuỗi 12 phòng tập).

---

## Khởi chạy nhanh

```bash
cd web/frontend
npm install
npm run dev
```

Mở trình duyệt tại `http://localhost:5173`.

> **Lưu ý:** Mặc định `USE_MOCK = true` trong mỗi file `api.js` — UI chạy hoàn toàn với mock data, không cần kết nối backend.

---

## Vị trí file `api.js` của từng thành viên

| Thành viên | Module | Vị trí file `api.js` | Phân hệ |
|:---|:---|:---|:---|
| **Quyên** | Bán Gói Dịch Vụ | `src/features/ban-goi/api.js` | KB3: Bán gói mới, Gia hạn, Vé Spa lẻ, Voucher, Hóa đơn |
| **Huy** | Check-in & Hội viên | `src/features/check-in/api.js` | KB1: Cổng kiểm soát QR |
| **Huy & Vỹ** | Hội viên | `src/features/hoi-vien/api.js` | KB7: Hồ sơ, Lịch sử CI; KB2: Đặt/Hủy lịch PT, InBody |
| **Vỹ** | PT | `src/features/pt/api.js` | KB6: Lịch dạy, Hoàn thành buổi tập, InBody |
| **Mỹ** | Báo cáo | `src/features/bao-cao/api.js` | KB4,5,8: Lấp đầy, Doanh thu, 12 CN 6 tháng, Hoa hồng |

---

## Cách nối backend thực

Mở file `api.js` tương ứng của bạn, đổi:

```js
export const USE_MOCK = false          // ← tắt mock
export const BASE_URL = '/api'         // ← URL backend Express
```

Toàn bộ hàm sẽ tự động gọi đúng endpoint `fetch` / `axios` đã có sẵn trong file.

---

## Cấu trúc thư mục

```
web/frontend/
├── src/
│   ├── context/AppContext.jsx     ← State toàn cục, demo accounts, role switcher
│   ├── components/                ← Layout, Sidebar, Header, Modal, StatCard, Toast
│   ├── features/
│   │   ├── ban-goi/               ← Quyên (KB3)
│   │   ├── check-in/              ← Huy (KB1)
│   │   ├── hoi-vien/              ← Huy & Vỹ (KB7, KB2)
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
