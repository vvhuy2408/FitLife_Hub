# Bàn Giao Kiểm Thử & Bộ Script A/B Task 9 — Phân Hệ 4 (Mỹ)

> **Phân hệ:** Phân hệ 4 — Cơ cấu chi nhánh, Nhân sự & Báo cáo (Châu Phụng Mỹ)  
> **Người nhận review:** Phân hệ 3 (Quyên)  
> **Mục tiêu:** Chốt đối soát liên phân hệ, chuẩn hóa phân vùng theo tháng cho KB8, tách bạch bộ script đo hiệu năng A/B (KB4, KB5, KB8) và hướng dẫn tái lập trước khi đo trên bộ dữ liệu lớn (`BoLon`).

---

## 1. Danh Sách Script Bàn Giao

| Thành phần | Đường dẫn | Mục đích |
| :--- | :--- | :--- |
| Partition theo tháng (`HOA_DON`) | [partition-chi-nhanh-theo-thang.sql](../03-partition/partition-chi-nhanh-theo-thang.sql) | Phân vùng `HOA_DON` theo **37 mốc tháng** (`2024-01-01` .. `2027-01-01`, `RANGE RIGHT`), khớp cửa sổ 6 tháng của KB8. |
| Bộ điều khiển bật/tắt A/B | [task9-my-ab.sql](../02-index/task9-my-ab.sql) | Bật (`AP_DUNG_B`) hoặc khôi phục (`KHOI_PHUC_A`) từng gói hoặc toàn bộ Index / Partition tháng / Columnstore (`NCCI_HOA_DON_BaoCao`). |
| Script A/B KB4 | [ab-kb4-hoa-hong.sql](./ab-kb4-hoa-hong.sql) | Đo A → tạo 3 index KB4 & đo B → khôi phục về A (`sp_BaoCaoHoaHongThang`). |
| Script A/B KB5 | [ab-kb5-lap-day-doanh-thu.sql](./ab-kb5-lap-day-doanh-thu.sql) | Đo A (quét trực tiếp) → chạy Job 01:00 tách batch (`STATISTICS OFF`) + đo B (`sp_BaoCaoLapDayVaDoanhThuChiNhanh`) → khôi phục về A. |
| Script A/B KB8 | [ab-kb8-bao-cao-6-thang.sql](./ab-kb8-bao-cao-6-thang.sql) | Đo A → dựng Partition tháng + 2 B-Tree index + `NCCI_HOA_DON_BaoCao` & đo B → gỡ sạch về A (`sp_BaoCaoDoanhThu12ChiNhanh6Thang`). |

---

## 2. Lưu Ý Kỹ Thuật & Mốc Dữ Liệu Lớn (`BoLon`)

1. **Columnstore Index trên `HOA_DON`:**
   - `HOA_DON.ThanhTien` là cột tính toán `PERSISTED` (`TongTien - GiamGia` trong [Final.sql](../01-schema/Final.sql#L291)) nên SQL Server không cho đưa trực tiếp vào Columnstore Index.
   - `NCCI_HOA_DON_BaoCao` phủ `(MaHD, NgayLap, MaCN, MaHV, KenhBan, TongTien, GiamGia)` (có `MaHD` để tránh Key Lookup khi `JOIN` `CHI_TIET_HOA_DON`) và tự align theo `ps_HoaDon_NgayLap(NgayLap)`.
2. **Tách ranh giới đo Job 01:00 ở KB5:**
   - Trong [ab-kb5-lap-day-doanh-thu.sql](./ab-kb5-lap-day-doanh-thu.sql), `sp_CapNhatBangTongHopKB5` chạy ở batch tiền điều kiện (`SET STATISTICS TIME, IO OFF`), chỉ bật `SET STATISTICS TIME, IO ON` cho riêng `sp_BaoCaoLapDayVaDoanhThuChiNhanh`.
3. **Khớp mốc ngày với cấu hình tích hợp `BoLon` ([ket-qua-bo-lon.json](../../data-gen/task9-hoa-don/ket-qua-bo-lon.json)):**
   - **KB4 (`@Thang = 10, @Nam = 2026`):** Khớp cửa sổ PT/Hoa hồng của Vỹ (`2026-05-02` .. `2026-10-31`).
   - **KB5 (`'2026-10-15'`, mốc `'18:30:00'`):** Khớp cửa sổ Check-in của Huy (`2026-08-01` .. `2026-11-01`, 18.000 lượt/ngày) và Hóa đơn của Quyên (`2024-11-01` .. `2026-11-01`).
   - **KB8 (`@NgayChot = '2026-10-31'`):** Chốt tại `'2026-10-31'` để kỳ 6 tháng (`05/2026`–`10/2026`) nằm trọn trong cửa sổ `[2024-11-01, 2026-11-01)` của Quyên mà không có ngày trống đầu tháng 11.

---

## 3. Cách Tái Lập Kiểm Thử & Chạy Đo A/B

- **Bước 1 — Chuẩn bị CSDL thử:**
  - Seed nhỏ: chạy `.\scripts\nap-task5-chung.ps1 -ServerInstance <Server> -TenCsdl <TenCSDL>` rồi nạp 2 trigger + 13 thủ tục Phân hệ 4.
  - Bộ lớn `BoLon`: dùng CSDL tích hợp chung đã có đủ dữ liệu của Huy, Quyên, Vỹ, Mỹ.
- **Bước 2 — Chạy kiểm thử đối soát & Job 01:00 (tùy chọn khi kiểm tra lại logic):**
  - Chạy [kiem-tra-job-tong-hop-kb5-va-doi-soat.sql](./kiem-tra-job-tong-hop-kb5-va-doi-soat.sql) (8 ca kiểm thử).
- **Bước 3 — Chạy tách bạch từng kịch bản A/B (trên CSDL thử, đo lặp lại sạch sẽ):**
  - **KB4:** Chạy [ab-kb4-hoa-hong.sql](./ab-kb4-hoa-hong.sql) (A → tạo index & B → khôi phục A).
  - **KB5:** Chạy [ab-kb5-lap-day-doanh-thu.sql](./ab-kb5-lap-day-doanh-thu.sql) (A → Job tiền điều kiện + B → khôi phục A).
  - **KB8:** Chạy [ab-kb8-bao-cao-6-thang.sql](./ab-kb8-bao-cao-6-thang.sql) (A → Partition tháng + Index + NCCI & B → khôi phục A, đã ngắt `GO` trước khi drop partition scheme).
- **Bước 4 — Điều khiển gộp/từng gói khi đo trên `BoLon` (khuyến nghị):**
  - Mở [task9-my-ab.sql](../02-index/task9-my-ab.sql):
    - Giữ `@HanhDong = N'KIEM_TRA'` để xem trạng thái index/partition hiện tại.
    - Đổi `@HanhDong = N'AP_DUNG_B'`, chọn `@GoiB` (`INDEX_KB4` / `INDEX_KB5` / `INDEX_KB8` / `PARTITION_THANG` / `COLUMNSTORE_KB8` / `KB8_FULL` / `ALL`), điền `@XacNhanCSDL = N'<TenCSDL>'` để bật tối ưu.
    - Đo xong đổi `@HanhDong = N'KHOI_PHUC_A'` để trả CSDL về trạng thái A sạch sẽ.

---

## 4. Kết Quả Kiểm Chứng Trên Seed Nhỏ (29/11/2026)

> Môi trường chạy: `DESKTOP-G5KTLFE`, SQL Server 2025 (`17.0.1155.3`), CSDL thử tạm tự động tạo và xóa sau khi chạy. Chưa có số đo thời gian thực thi trên `BoLon`.

| Kiểm thử | Kết quả |
| :--- | :---: |
| Job KB5 idempotent 2 lần cùng ngày ($\Delta\text{DoanhThu} = 0$) | ✅ PASS |
| Đối soát `HOA_DON.ThanhTien` $\times 1$/HD (Anti Fan-out) | ✅ PASS |
| Hóa đơn Online → `HOI_VIEN.MaCN` (`BR-REP06`) | ✅ PASS |
| Lấp đầy 90 phút / `LICH_SU_CHECKIN` (Huy) | ✅ PASS |
| Hoa hồng snapshot `CHI_TIET_BUOI_TAP` / `HOA_HONG_BUOI_TAP` (Vỹ) | ✅ PASS |
| Phân quyền `QuanLy` bị chặn khi xem chi nhánh khác (mã `54014`) | ✅ PASS |
| Phân quyền `GiamDoc` xem toàn chuỗi (`NULL`) | ✅ PASS |
| A/B KB4: index → kết quả nghiệp vụ A == B (3 result sets) | ✅ PASS |
| A/B KB5: index + bảng tổng hợp → A == B (90m / 24h / doanh thu) | ✅ PASS |
| A/B KB8: partition tháng + index + columnstore → A == B (2 result sets) | ✅ PASS |
| `KHOI_PHUC_A` (`ALL`): gỡ index / partition / columnstore về trạng thái A | ✅ PASS |
