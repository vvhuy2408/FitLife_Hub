# Task 8 — Quyên: API bán gói và luồng bán gói → đăng ký → check-in (SCRUM-74)

Phần này nối màn bán gói của Mỹ với SQL Server qua backend chung. API chỉ gọi thủ tục đã có của Task 6/7 ([hướng dẫn màn bán gói](../../../sql/04-procedure-function/huong-dan-task7-ban-goi.md)); web không tự INSERT/UPDATE bảng.

## Đã làm

| File | Nội dung |
| --- | --- |
| `src/modules/ban-goi/router.mjs` | 6 route `/api/ban-goi`, kiểm tra vai trò, đầu vào và phạm vi xem hóa đơn |
| `src/modules/ban-goi/repository.mjs` | Gọi `sp_TimHoiVienBanGoi`, `sp_DanhSachGoiBan`, `sp_VoucherDungDuoc`, `sp_DangKyCoTheGiaHan`, `sp_LapHoaDonGoi` (TVP `dbo.DS_GOI_BAN`), `sp_XemHoaDon` |
| `src/modules/ban-goi/errors.mjs` | Đổi mã lỗi SQL 590xx, 592xx, 526xx, 594xx sang HTTP và câu tiếng Việt |
| `src/app.mjs`, `src/server.mjs` | Mount `/api/ban-goi` vào backend chung |
| `test/quyen/ban-goi.test.mjs` | 13 ca API với repository giả |
| `../frontend/src/features/ban-goi/api.js`, `BanGoiPage.jsx` | Bỏ mock, gọi API thật bằng token lễ tân (dùng chung ô kết nối với màn check-in) |
| `../frontend/test/ban-goi-page.test.mjs` | 3 ca giao diện với fetch giả |
| `sql/04-procedure-function/task7-tra-cuu-ban-goi.sql` | `sp_DangKyCoTheGiaHan` trả thêm Trọn gói đã mua trước chưa bắt đầu (cột `ChuaBatDau`). Tab *Gia hạn* hiện một dòng Trọn gói: gói có ngày hết hạn xa nhất nếu còn hiệu lực, nếu không thì gói hết hạn gần nhất; PT hết buổi ẩn nếu còn PT cùng chi nhánh. Khung thanh toán báo ngày bắt đầu dự kiến của Trọn gói mới |

## Hợp đồng API

Thành công `{ "data": ... }`; lỗi `{ "error": { "code", "message" } }`. Tên cột giữ theo SQL. Mọi route cần `Authorization: Bearer <token>` của lễ tân (bán tại quầy) hoặc hội viên (tự gia hạn Online). Vai trò khác nhận 403.

| Method và đường dẫn | Vai trò | Thủ tục |
| --- | --- | --- |
| `GET /api/ban-goi/hoi-vien?tuKhoa=` | Lễ tân | `sp_TimHoiVienBanGoi` (2–100 ký tự) |
| `GET /api/ban-goi/goi?loaiGoi=` | Lễ tân, hội viên | `sp_DanhSachGoiBan`; `loaiGoi` là `TronGoi`/`GoiPT`/`VeSpaLe` hoặc bỏ trống |
| `GET /api/ban-goi/hoi-vien/:maHV/voucher` | Lễ tân; hội viên chỉ mã của mình | `sp_VoucherDungDuoc` |
| `GET /api/ban-goi/hoi-vien/:maHV/gia-han` | Lễ tân; hội viên chỉ mã của mình | `sp_DangKyCoTheGiaHan` |
| `POST /api/ban-goi/hoa-don` | Lễ tân, hội viên | `sp_LapHoaDonGoi` rồi `sp_XemHoaDon`; trả 201 |
| `GET /api/ban-goi/hoa-don/:maHD` | Lễ tân (chi nhánh mình), hội viên (hóa đơn của mình) | `sp_XemHoaDon` |

Body lập hóa đơn của lễ tân:

```json
{ "maHV": 8, "phuongThucTT": "The", "danhSachGoi": [{ "maGoi": 4, "soLuong": 1 }], "maDoi": null, "maDKGiaHan": null }
```

- Lễ tân: API tự gán `KenhBan='TaiQuay'`, `MaCN`/`MaNV` lấy từ token. Gửi thêm `maCN`, `maNV`, `kenhBan`, giá hoặc trường lạ đều bị 400.
- Hội viên: không gửi `maHV`; API gán `KenhBan='Online'`, bắt buộc `maDKGiaHan` và chỉ `The`/`VNPay`.
- Kết quả gồm đầu hóa đơn (`MaHD`, `TongTien`, `GiamGia`, `ThanhTien`, `DiemCong`…), `ChiTiet`, `DangKyMoi` (có `MaDK` dùng cho check-in) và `SoDangKyTao`.
- Nếu hóa đơn đã ghi nhưng đọc lại lỗi, API vẫn trả 201 với `MaHD` và `CanhBao` để lễ tân không thanh toán lần hai.
- Lỗi thường gặp: 409 `59013–59016` voucher sai chủ/hết hạn/đã dùng, 409 `2601` hai yêu cầu dùng cùng voucher, 409 `52610` gia hạn một Trọn gói đã hết hạn trong khi hội viên còn Trọn gói khác hiệu lực, 403 `59003/59004` không phải lễ tân hoặc không công tác ở chi nhánh, 400 `59214/59215` vé Spa sai cách bán. Lỗi SQL lạ trả 500 chung, không lộ câu SQL.

## Cách kiểm tra

### 1. Kiểm thử tự động (không cần SQL Server)

```powershell
cd web/backend
npm test              # toàn bộ backend, gồm 13 ca bán gói
npm run test:quyen    # chỉ phần bán gói
cd ../frontend
npm run test:quyen    # 4 ca giao diện bán gói
```

Đã chạy ngày 26/11/2026 trên bản sao repo (Node 22): backend 52/52 ca đạt (39 ca cũ của Vỹ/Huy + 13 ca mới), frontend bán gói 4/4, `test:huy` 6/6 và `vite build` thành công. Các ca này dùng repository/fetch giả, **chưa** chứng minh thủ tục SQL chạy qua API.

### 2. Chạy thật với SQL Server (luồng SCRUM-74)

1. **CSDL:** dùng `FitLife_Task5_Chung` (dựng bằng `scripts/nap-task5-chung.ps1`). Bảo đảm đã cài `sp-tao-dang-ky-goi-hoi-vien.sql`, `sp-thanh-toan-chung-hoa-don.sql`, `sp-thanh-toan-goi-hoa-don.sql`, `task7-tra-cuu-ban-goi.sql` và `sp-kiem-tra-check-in-hoi-vien.sql`.
2. **Cấu hình backend:** `web/backend/.env` trỏ `MSSQL_DATABASE=FitLife_Task5_Chung`. Bản demo dùng Windows Authentication như `.env.example`.
3. **Token lễ tân:** `npm run account -- LeTan 49 1`, rồi `npm run server`. Một token lễ tân dùng được cả màn bán gói và màn check-in.
4. **Frontend:** `cd web/frontend`, `npm run dev -- --host 127.0.0.1`, mở `http://127.0.0.1:5173`, vào **Bán gói**, dán token vào ô kết nối.
5. **Chọn hội viên thử** có thẻ hoạt động, có tài khoản Loyalty và chưa có Trọn gói hiệu lực:

   ```sql
   SELECT TOP (5) hv.MaHV, hv.HoTen, hv.SDT, t.MaQR
   FROM dbo.HOI_VIEN hv
   JOIN dbo.THE_HOI_VIEN t ON t.MaHV = hv.MaHV AND t.TrangThai = N'DangHoatDong'
   JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV = hv.MaHV
   WHERE hv.MaCN = 1
     AND NOT EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
                     WHERE dk.MaHV = hv.MaHV AND g.LoaiGoi = N'TronGoi' AND dk.TrangThai = N'DangHoatDong'
                       AND dk.NgayHetHan >= CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME())));
   ```

6. **Ca thành công:** tìm hội viên theo SĐT → tab *Mua mới* → chọn một Trọn gói → *Thẻ* → *Thanh toán*. Ghi lại `MaHD` và `MaDK` trên thẻ hóa đơn.
7. **Check-in:** sang màn **Check-in** (cùng token), chọn cổng chi nhánh 1, nhập `MaQR` của hội viên → phải được vào.
8. **Ca bị từ chối:** quét QR của thẻ bị khóa `T5-HUY-THE_KHOA` ở màn Check-in → web báo thẻ không hợp lệ, không thêm log. Rollback khi `sp_TaoDangKyGoi` từ chối sau khi đã ghi hóa đơn được kiểm ở ca TH22 của `sql/06-benchmark/kb3-thu-thanh-toan.sql`.
9. **Đối soát SQL** (thay `@MaHD`, `@MaHV`):

   ```sql
   SELECT * FROM dbo.HOA_DON          WHERE MaHD = @MaHD;   -- 1 dòng, MaNV = 49, MaCN = 1, KenhBan = TaiQuay
   SELECT * FROM dbo.CHI_TIET_HOA_DON WHERE MaHD = @MaHD;   -- đúng gói, số lượng
   SELECT * FROM dbo.DANG_KY_GOI      WHERE MaHD = @MaHD;   -- 1 đăng ký, MaDK khớp màn hình
   SELECT * FROM dbo.LICH_SU_TICH_DIEM WHERE MaHD = @MaHD;  -- 1 dòng CongDiem
   SELECT TOP (3) * FROM dbo.LICH_SU_CHECKIN WHERE MaHV = @MaHV ORDER BY GioVao DESC;  -- có lượt vừa quét
   ```

10. Lưu `MaHD`, `MaDK`, `MaCheckIn`, ảnh màn hình và kết quả truy vấn làm minh chứng cho Mỹ/Huy.

### Kết quả chạy ngày 26/11/2026

Trên `FitLife_Task5_Chung`, lễ tân MaNV 49 (chi nhánh 1), hội viên MaHV 6 (`0990000503`, QR `T5-HUY-TRON_HET_HAN`, trước đó chỉ có Trọn gói hết hạn):

| Bước | Kết quả |
| --- | --- |
| Bán Trọn gói 3 tháng qua web | MaHD 57: MaNV 49, MaCN 1, TaiQuay, VNPay, 1.200.000đ |
| Tạo đăng ký | MaDK 12, 26/11/2026 → 26/02/2027 |
| Check-in cổng 1 | MaCheckIn 9, MaHV 6, được vào (QR này trước đó bị từ chối vì gói hết hạn) |
| Gia hạn qua tab *Gia hạn* | Đăng ký mới nối tiếp sau ngày hết hạn xa nhất (MaDK 18: 28/05 → 28/08/2027) |

## Giới hạn

- Màn web hiện chỉ cho lễ tân. API đã hỗ trợ hội viên tự gia hạn Online nhưng menu hội viên chưa có màn này (làm tiếp ở CN02, 23–26/11).
- Chưa thử HTTP qua SQL login dịch vụ ít quyền; backend demo đang dùng Windows Authentication.
- **Mua mới Trọn gói khi còn Trọn gói hiệu lực:** `sp_TaoDangKyGoi` (Huy) chỉ nối tiếp khi *Gia hạn*; *Mua mới* bắt đầu từ hôm nay và trùng thời gian với gói cũ. Web cảnh báo lễ tân dùng tab *Gia hạn*.
- Dữ liệu thử trên `FitLife_Task5_Chung` làm hội viên 6 (QR `T5-HUY-TRON_HET_HAN`) còn Trọn gói, nên ca demo "gói hết hạn" của màn Check-in không còn bị từ chối trên CSDL này cho tới khi dựng lại CSDL.
