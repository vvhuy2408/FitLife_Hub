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
| `GET /api/ban-goi/hoi-vien/:maHV/hoa-don?soDong=` | Lễ tân (chi nhánh mình); hội viên chỉ mã của mình | `sp_HoaDonCuaHoiVien`; `soDong` 1–50, mặc định 10 (SCRUM-90) |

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

## SCRUM-90 — Voucher và hóa đơn trên màn lễ tân (26/11/2026)

### Đã nối

| Phần | Nội dung |
| --- | --- |
| Ô voucher | Hiện số voucher dùng được. Khi voucher lớn hơn tiền hàng, form cảnh báo: chỉ giảm bằng tổng tiền, phần dư không hoàn và voucher tính là đã dùng (đúng `sp_KiemTraVoucherHoaDon`). Lỗi 59012–59016/2601 thì bỏ chọn và tải lại danh sách. Đổi hội viên nhanh không còn lấy voucher trả về muộn của hội viên trước (trước đây có thể áp nhầm và bị 59013). |
| Thẻ hóa đơn | Hiện tên voucher, `MaDoi`, giá trị voucher và ghi chú "chỉ giảm bằng tiền hàng" khi `GiamGia` nhỏ hơn giá trị voucher. |
| Hóa đơn gần đây | Bảng hóa đơn của hội viên đang chọn tại chi nhánh lễ tân, mới nhất trước, có cột voucher, nút *Mở* và *Tải lại*. Khi thanh toán mất phản hồi, màn tự tải lại bảng này để lễ tân kiểm tra trước khi thanh toán lần hai. |
| SQL | `task7-tra-cuu-ban-goi.sql`: `sp_XemHoaDon` trả thêm `TenVoucher`, `GiaTriVoucher`; thủ tục đọc mới `sp_HoaDonCuaHoiVien` (lỗi 59411, vì 59403–59406 đã dùng ở `task7-quyen-hoi-vien.sql`). `task7-quyen-hoa-don.sql` cấp EXECUTE thủ tục mới cho `flh_api`. |
| Cài đặt và seed | `scripts/cai-task8-quyen.ps1` cài 7 file SQL theo thứ tự rồi chạy `scripts/task8-quyen-voucher-demo.sql`. |

### Cấu hình SQL và seed cho bản demo chung (bàn giao Mỹ)

Voucher trong seed Task 5 đổi tháng 10, hạn 30 ngày, nên đều đã hết hạn (của HV_A hết ngày 19/11/2026, của HV_C hết ngày 24/11/2026). Không chạy bước 2 thì màn lễ tân không có voucher để áp.

```powershell
# Từ gốc repo. 1. Dựng CSDL chung (Final.sql + seed Task 5)
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/nap-task5-chung.ps1 -ServerInstance .\MSSQL2022
# 2. Cài SQL màn lễ tân/check-in và đổi voucher demo cho HV_A, HV_B (cần sqlcmd; chạy lại được)
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/cai-task8-quyen.ps1 -ServerInstance .\MSSQL2022
```

Thứ tự trong `cai-task8-quyen.ps1`: `sp-tao-dang-ky-goi-hoi-vien.sql` → `trg-giu-quyen-loi-goi-hoi-vien.sql` → `sp-kiem-tra-check-in-hoi-vien.sql` → `sp-thanh-toan-chung-hoa-don.sql` → `sp-thanh-toan-goi-hoa-don.sql` → `task7-tra-cuu-ban-goi.sql` → `task7-kho-loyalty.sql` → `task8-quyen-voucher-demo.sql`. Mỗi file chạy bằng `sqlcmd -E -C -I -f 65001 -b` (`-I` bắt buộc, thiếu sẽ lỗi 1934 khi ghi `HOA_DON`).

`task8-quyen-voucher-demo.sql` đổi voucher bằng `sp_DoiDiemLayVoucher` thật (trừ 1 điểm/lượt, ghi `TruDiem`). Hai ưu đãi demo chuyển `NgungApDung` sau khi đổi để hội viên không tự đổi thêm. Kết quả in `MaDoi` từng voucher:

| Hội viên | Voucher | Dùng cho ca |
| --- | --- | --- |
| HV_A `0919300001` | T8 demo giảm 100.000đ | Voucher hợp lệ |
| HV_A `0919300001` | T8 demo giảm 2.000.000đ | Voucher lớn hơn tiền hàng |
| HV_B `0919300002` | T8 demo giảm 100.000đ | Sai chủ (chỉ thử qua API, vì màn chỉ liệt kê voucher của hội viên đang chọn) |

Dùng hết voucher thì chạy lại `cai-task8-quyen.ps1` (hoặc riêng file seed) để đổi lượt mới.

`web/backend/.env` cho bản demo:

```ini
MSSQL_DRIVER=msnodesqlv8
MSSQL_SERVER=.\MSSQL2022
MSSQL_DATABASE=FitLife_Task5_Chung
MSSQL_TRUSTED_CONNECTION=true
MSSQL_ODBC_DRIVER=ODBC Driver 17 for SQL Server
MSSQL_ENCRYPT=true
MSSQL_TRUST_SERVER_CERTIFICATE=true
DEMO_IDENTITIES_FILE=.local/identities.json
PORT=3000
```

Token lễ tân chi nhánh 1: `npm run account -- LeTan 49 1`, rồi `npm run server`; frontend `npm run dev -- --host 127.0.0.1`, vào **Bán gói**, dán token.

### Ca demo trên màn lễ tân

| Ca | Thao tác | Kết quả cần thấy |
| --- | --- | --- |
| Voucher hợp lệ | Tìm `0919300001` → *Mua mới* → `T5-HUY PT 12 buổi` → chọn *T8 demo giảm 100.000đ* → *Thanh toán* | Tạm tính 900.000đ; thẻ hóa đơn có dòng voucher; voucher biến khỏi danh sách; hóa đơn mới đứng đầu *Hóa đơn gần đây* |
| Voucher lớn hơn tiền hàng | Cùng hội viên, chọn gói PT và *T8 demo giảm 2.000.000đ* | Form cảnh báo trước khi trả; hóa đơn giảm 1.000.000đ, thành tiền 0đ, +0 điểm, ghi chú "chỉ giảm bằng tiền hàng" |
| Bị từ chối: voucher vừa bị quầy khác dùng | Mở hai tab cùng token, cùng hội viên, cùng chọn một voucher; thanh toán tab 1 rồi tab 2 | Tab 2 báo 59016, bỏ chọn voucher, tải lại danh sách; SQL chỉ có một hóa đơn mang `MaDoi` đó |
| Bị từ chối: sai chủ, hết hạn | Gửi API `POST /api/ban-goi/hoa-don` với `MaDoi` của HV_B, hoặc voucher Task 5 đã hết hạn | 409 `59013` / `59015`, không thêm hóa đơn |

Đối soát sau mỗi ca (thay `@MaHD`):

```sql
SELECT MaHD, TongTien, GiamGia, ThanhTien, MaDoi FROM dbo.HOA_DON WHERE MaHD = @MaHD;
SELECT * FROM dbo.LICH_SU_TICH_DIEM WHERE MaHD = @MaHD;               -- 1 dòng CongDiem, kể cả 0 điểm
SELECT MaDoi, COUNT(*) FROM dbo.HOA_DON WHERE MaDoi IS NOT NULL
GROUP BY MaDoi HAVING COUNT(*) > 1;                                    -- phải rỗng
```

### Kiểm thử SCRUM-90

| Bộ | Lệnh | Trạng thái |
| --- | --- | --- |
| API, repository giả | `npm run test:quyen` (backend) | 15/15 đạt ngày 26/11/2026, gồm route hóa đơn gần đây và 8 mã lỗi voucher |
| Màn hình, fetch giả | `npm run test:quyen` (frontend) | 6/6 đạt: voucher lớn hơn tiền hàng, thẻ hóa đơn có voucher, mở hóa đơn từ danh sách, đổi hội viên nhanh |
| React → HTTP → SQL thật | `npm run test:web:quyen` (backend) | 10/10 ca đạt ngày 26/11/2026 trên máy Quyên, SQL Server 17.0.1000.7; CSDL GUID đã xóa sau chạy; minh chứng `test/quyen/ket-qua-web-sql.json` |

`test:web:quyen` dựng CSDL `FitLife_Task8_Quyen_Web_<GUID>` từ Final.sql, cài thủ tục thật, nạp [fixture](../test/quyen/fixture.sql) (điểm và voucher tạo bằng thủ tục nghiệp vụ), chạy 10 ca rồi xóa CSDL. Đọc `MSSQL_SERVER`/`MSSQL_DRIVER` từ `.env`. Kết quả ghi vào `test/quyen/ket-qua-web-sql.json`.

1. Dữ liệu đầu: API chỉ trả 4 voucher dùng được của A (ẩn voucher hết hạn và của B).
2. Màn React: Trọn gói 500.000đ − voucher 100.000đ → hóa đơn 400.000đ, `MaDoi` ghi đúng, +1 đăng ký, +400 điểm, voucher biến khỏi danh sách.
3. Màn React giữ voucher vừa bị quầy khác dùng → 59016, dữ liệu giữ nguyên, bỏ chọn và tải lại.
4. Sai chủ → 409 59013. 5. Hết hạn → 409 59015. 6. Dùng lại voucher của ca 2 → 409 59016. Cả ba: dữ liệu trước/sau giống hệt.
7. Voucher 2.000.000đ cho vé Spa 150.000đ → giảm 150.000đ, thành tiền 0, 0 điểm, một dòng `CongDiem` 0 điểm.
8. Hai yêu cầu đồng thời cùng voucher → một 201, một 409 (59016 hoặc 2601), đúng một hóa đơn, điểm cộng một lần.
9. Hóa đơn gần đây: lễ tân CN1 thấy đủ, mới nhất trước, có tên voucher; lễ tân CN2 thấy rỗng và mở hóa đơn CN1 bị 404.
10. Màn React mở hóa đơn từ bảng *Hóa đơn gần đây*.

## Bán lẻ sản phẩm CN11 trên web (27/11/2026)

Màn **Bán Lẻ Sản Phẩm (CN11)** cho nhân viên bán hàng, dựng theo mockup `ban-le-san-pham-cn11-mockup.pdf`. Ngoài phân công Task 8; cần Mỹ đồng ý giữ trong bản demo cuối và Huy xem phần sửa đăng nhập demo.

| Phần | Nội dung |
| --- | --- |
| Đăng nhập demo | Thêm vai trò `NhanVienBanHang` (cần `maNV`, `maCN`) vào `auth.mjs`, `create-demo-account.mjs`, `huy-session.mjs`. Phiên kiểm tra `CHUC_VU.TenCV = 'NhanVienBanHang'` và đang công tác tại chi nhánh như các vai trò khác |
| API `/api/ban-le` | `GET /san-pham?tuKhoa=&maDM=` → `sp_TraCuuTonKho`; `GET /hoi-vien?tuKhoa=`, `GET /hoi-vien/:maHV/voucher`; `POST /hoa-don` → `sp_LapHoaDonBanLe` (TVP `dbo.DS_SAN_PHAM_BAN`) rồi `sp_XemHoaDon`; `GET /hoa-don/:maHD` (chỉ chi nhánh của nhân viên). Chỉ vai trò `NhanVienBanHang`; `MaNV`/`MaCN` lấy từ token |
| Màn hình | Lưới sản phẩm có tồn (Còn / Sắp hết ≤ 5 / Hết hàng), lọc danh mục, tìm không dấu; giỏ hàng có cảnh báo vượt tồn; khách vãng lai hoặc hội viên; voucher chỉ cho hội viên; thẻ hóa đơn và tồn trước/sau đọc lại từ SQL |
| Lỗi | `59107` thiếu tồn: giữ chi tiết từ SQL, màn đổi `MaSP` sang tên và giữ giỏ hàng. `59602`/`59003`/`59004` sai chức vụ hoặc chi nhánh → 403. Voucher dùng chung mã 590xx với bán gói |
| Body `POST /hoa-don` | `{ "maHV": 8 \| null, "phuongThucTT": "TienMat", "danhSachSP": [{ "maSP": 5, "soLuong": 2 }], "maDoi": 6 \| null }`; mỗi `maSP` một dòng, số lượng 1–1000; khách vãng lai gửi `maDoi` bị 400 |

Bước xác nhận thu tiền (27/11/2026, dùng chung cho bán gói và bán lẻ, `src/features/thanh-toan/XacNhanThanhToan.jsx`): bấm *Thanh toán* chỉ mở cửa sổ xác nhận; tiền mặt phải nhập tiền khách đưa đủ (hiện tiền thối), thẻ phải tick "Máy POS đã báo giao dịch thành công", VNPay hiện QR minh họa và phải tick đã nhận thông báo. Chỉ khi bấm *Xác nhận đã thu tiền* web mới gọi API. Khớp mô hình CSDL hiện có (hóa đơn chỉ ghi khi thanh toán thành công), không đổi schema hay dữ liệu; tiền khách đưa và xác nhận POS/VNPay chỉ hiển thị, không lưu.

Giao diện theo hướng quầy bán thật (27/11/2026): không hiện mã kỹ thuật (MaSP, MaHV, MaNV, MaDoi) và không ghi chú kỹ thuật; lọc sản phẩm theo từng chữ (không dấu); nút **+** khóa khi số lượng trong giỏ bằng tồn của chi nhánh (vẫn giữ lỗi 59107 cho trường hợp quầy khác vừa bán trước).

Cài đặt: `cai-task8-quyen.ps1` đã thêm `sp-thanh-toan-ban-le-hoa-don.sql`. Tạo token nhân viên bán hàng rồi khởi động lại server:

```sql
-- Tìm nhân viên bán hàng đang công tác (seed nhỏ hoặc bộ lớn; bộ lớn CN1 là MaNV 423)
SELECT ns.MaNV, ns.HoTen, dc.MaCN
FROM dbo.NHAN_SU ns
JOIN dbo.CHUC_VU cv ON cv.MaChucVu = ns.MaChucVu AND cv.TenCV = N'NhanVienBanHang'
JOIN dbo.LICH_SU_DIEU_CHUYEN dc ON dc.MaNV = ns.MaNV AND dc.NgayKetThuc IS NULL;
```

```powershell
npm run account -- NhanVienBanHang <MaNV> <MaCN>
```

Kiểm thử: backend `test/quyen/ban-le.test.mjs` 8 ca, frontend `test/ban-le-page.test.mjs` 3 ca (repository/fetch giả), đạt ngày 27/11/2026. **Chưa chạy trên SQL Server thật.**

## Chặn mua mới Trọn gói khi còn hạn (27/11/2026)

`sp_TaoDangKyGoi` cho Trọn gói mua mới bắt đầu ngay hôm nay, nên hội viên còn gói vẫn mua thêm được một gói chồng thời gian. Phần Quyên chặn ở hai lớp, không sửa thủ tục của Huy:

- Màn bán gói: tab **Mua mới** khóa thẻ Trọn gói khi hội viên còn Trọn gói hiệu lực và nhắc chuyển sang **Gia hạn**; mỗi đơn mua mới tối đa một Trọn gói, số lượng 1.
- API: trước `sp_LapHoaDonGoi`, repository gọi `dbo.sp_KiemTraMuaMoiTronGoi` (`task7-tra-cuu-ban-goi.sql`, quyền `flh_api` trong `task7-quyen-hoa-don.sql`). Lỗi `59412` (409, câu báo có ngày hết hạn) và `59413` (400, quá một Trọn gói).

Kiểm tra là bước đọc riêng trước giao dịch lập hóa đơn, nên hai quầy cùng bán cho một hội viên trong cùng tích tắc vẫn có thể lọt; muốn chặn tuyệt đối cần đưa điều kiện vào `sp_TaoDangKyGoi` (thủ tục của Huy).

## Loyalty và hóa đơn trên màn hội viên CN12–CN13 (30/11/2026)

Trang **Hội viên** trước đây chỉ có tab Loyalty dùng dữ liệu giả và bị ẩn khi đăng nhập thật; hội viên chưa xem được điểm và hóa đơn. Phần này nối màn hội viên với thủ tục đã có trong `task7-kho-loyalty.sql` và `task7-tra-cuu-ban-goi.sql`, không đổi SQL.

| Phần | Nội dung |
| --- | --- |
| API `/api/loyalty` (`src/modules/loyalty/`) | Chỉ vai trò `HoiVien`; `MaHV` lấy từ phiên, không nhận từ URL/body (BR-REV01). `GET /cua-toi?soDong=` → `sp_TraCuuLoyaltyHoiVien` (5 bảng: `TongQuan`, `ChiTieuThang`, `LichSuDiem`, `HoaDon`, `LichSuHang`; `soDong` 1–500, mặc định 50); `GET /uu-dai` → `sp_DanhSachUuDaiDoiDuoc`; `GET /voucher` → `sp_VoucherDungDuoc`; `POST /doi-voucher` `{ "maUuDai": 1 }` → `sp_DoiDiemLayVoucher`, trả 201 |
| Lỗi | 59501–59506, 59701–59703 đổi sang HTTP; 59505 (không đủ điểm) giữ câu SQL có số điểm |
| Đầu trang hội viên | Thẻ tóm tắt hạng, điểm, chi tiêu 12 tháng; bấm để mở tab điểm |
| Tab *Điểm Loyalty (CN12)* | Hạng, điểm, chi tiêu 12 tháng, tiến độ lên hạng; lịch sử điểm (hiện 8 dòng, nút *Xem thêm*), chi tiêu tháng, lịch sử hạng |
| Tab *Voucher (CN13)* | Voucher chưa dùng gộp theo tên và mệnh giá thành một thẻ có nhãn ×N, hiện hạn gần nhất và các mốc hạn khi mở; danh sách ưu đãi đổi điểm dạng bảng gọn. Đổi điểm có hộp xác nhận, chặn bấm hai lần, mất phản hồi thì nhắc tải lại trước khi đổi lần nữa |
| Tab *Hóa đơn của tôi* | `GET /api/loyalty/hoa-don?trang=&soDong=&kenhBan=&tuNgay=&denNgay=&tuKhoa=` → thủ tục mới `sp_TraCuuHoaDonCuaToi` (`task7-tra-cuu-ban-goi.sql`, lỗi 59414–59417, quyền `flh_api` trong `task7-quyen-hoa-don.sql`). 10 hóa đơn mỗi trang, lọc và đếm trong SQL nên số trang, tổng tiền đúng theo bộ lọc; tìm theo số hóa đơn, tên chi nhánh hoặc voucher. Xem chi tiết qua `GET /api/ban-goi/hoa-don/:maHD` (hội viên chỉ xem hóa đơn của mình). `sp_HoaDonCuaHoiVien` của màn lễ tân giữ nguyên |

Cài đặt: `scripts/cai-task8-quyen.ps1 -ServerInstance <server> -TenCsdl <CSDL> -BoQuaVoucherDemo` (đã gồm `task7-tra-cuu-ban-goi.sql`, `task7-kho-loyalty.sql` và cuối cùng `task7-quyen-hoa-don.sql` để cấp quyền), rồi khởi động lại backend. Xem thêm `sql/huong-dan-tai-lap-bo-cai.md` bước 7. `HOA_DON` chưa có index theo `MaHV`; thủ tục chạy đúng nhưng chưa đo hiệu năng trên bộ dữ liệu lớn.

Kiểm thử ngày 30/11/2026 (repository/fetch giả, chạy trên bản sao Linux, Node 22): backend `test/quyen/loyalty.test.mjs` 9/9, toàn bộ `npm test` 124/124; frontend `test/loyalty-page.test.mjs` 3/3, `test:quyen` 18/18, `test:huy` 35/35, `vite build` thành công. **Chưa chạy trên SQL Server thật.** File cũ `src/features/hoi-vien/SpaLoyaltyTabs.jsx` (dữ liệu giả) không còn được dùng, có thể xóa.

## Giới hạn

- Chưa thử HTTP qua SQL login dịch vụ ít quyền; backend demo đang dùng Windows Authentication.
- **Mua mới Trọn gói khi còn Trọn gói hiệu lực:** `sp_TaoDangKyGoi` (Huy) chỉ nối tiếp khi *Gia hạn*; *Mua mới* bắt đầu từ hôm nay và trùng thời gian với gói cũ. Web cảnh báo lễ tân dùng tab *Gia hạn*.
- Dữ liệu thử trên `FitLife_Task5_Chung` làm hội viên 6 (QR `T5-HUY-TRON_HET_HAN`) còn Trọn gói, nên ca demo "gói hết hạn" của màn Check-in không còn bị từ chối trên CSDL này cho tới khi dựng lại CSDL.
