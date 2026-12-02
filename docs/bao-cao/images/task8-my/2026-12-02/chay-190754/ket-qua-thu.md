# Kết quả xác minh SQL thật và chụp ảnh Phân hệ 4 (Mỹ)

- **Trạng thái:** PASS
- **Commit:** `60537a35ca5792078177704cba60e0fa13541fcc`
- **SQL Server:** `17.0.1155.3` (Standard Developer Edition (64-bit)), compatibility `160`
- **CSDL thử:** `FitLife_Task8_My_Chung_96b73f86c0794f02b13ae8e314e3bb20` (đã dọn dẹp sau khi chạy, xem `cleanup.json`)
- **Nguồn dữ liệu:** Task 5 chung (scripts/nap-task5-chung.ps1) + 1 buổi PT hoàn thành qua sp_HoanThanhBuoiPT + 1 lịch DaDat tương lai qua sp_DatLichHenPT.
- **Xác thực:** Form đăng nhập React, cookie HttpOnly/SameSite Strict; không Bearer; tài khoản hash chỉ trong bộ nhớ lượt chạy.
- **Tổng hợp:** 12 ca PASS, 14 truy vấn đối soát SQL, 9 ảnh chụp UI, 0 lỗi JS.

## Danh sách ảnh chụp và truy vấn SQL đối soát

| STT | Ảnh giao diện | Query IDs đối soát | SHA-256 (12 ký tự đầu) |
| :---: | :--- | :--- | :--- |
| 1 | [01-job-01h-tong-hop-kb5.png](01-job-01h-tong-hop-kb5.png) | 1, 2, 3, 4 | `195d20dbeab5` |
| 2 | [02-kb5-lap-day-doanh-thu.png](02-kb5-lap-day-doanh-thu.png) | 5 | `6cee3b3d5a96` |
| 3 | [03-kb8-so-sanh-12-chi-nhanh.png](03-kb8-so-sanh-12-chi-nhanh.png) | 6 | `f15114dcab26` |
| 4 | [04-kb4-dieu-chuyen-va-hoa-hong.png](04-kb4-dieu-chuyen-va-hoa-hong.png) | 7, 8, 9 | `e028c4a1459c` |
| 5 | [05-cn14-top-ban-chay.png](05-cn14-top-ban-chay.png) | 10 | `d4ffdf4d59bd` |
| 6 | [06-cn16-phan-bo-hang-hoi-vien.png](06-cn16-phan-bo-hang-hoi-vien.png) | 11 | `42d825164ea3` |
| 7 | [07-cn18-nhan-su-va-lich-su.png](07-cn18-nhan-su-va-lich-su.png) | 12 | `581374d5dac1` |
| 8 | [08-cn19-thiet-bi-bao-tri-quan-ly.png](08-cn19-thiet-bi-bao-tri-quan-ly.png) | 13 | `220a53e594a5` |
| 9 | [09-chinh-sach-hoa-hong.png](09-chinh-sach-hoa-hong.png) | 14 | `232fcd803c40` |

## Các ca kiểm chứng đã đạt

1. **Đăng nhập qua form React với cookie HttpOnly cho Giám đốc (1), Quản lý CN1 (3) và Lễ tân (49)** — `PASS`
2. **Kiểm tra rào phân quyền HTTP 403: Lễ tân bị chặn báo cáo; Quản lý CN1 bị chặn toàn chuỗi, CN2 và Job 01:00** — `PASS`
3. **Job 01:00 tổng hợp KB5 khớp 100% dữ liệu nguồn (Delta doanh thu = 0, Delta check-in = 0)** — `PASS`
4. **KB5 Lấp đầy & Doanh thu CN1 khớp SQL tổng hợp** — `PASS`
5. **KB8 So sánh 12 chi nhánh 6 tháng khớp tổng doanh thu toàn chuỗi từ HOA_DON** — `PASS`
6. **KB4: Chặn điều chuyển xung đột PT (54007), điều chuyển MaNV 19 (CN2 -> CN3) và đối soát hoa hồng tháng 11/2026 khớp SQL** — `PASS`
7. **CN14 Top Gói & Sản phẩm bán chạy khớp SQL** — `PASS`
8. **CN16 Phân bổ hạng hội viên Loyalty khớp SQL** — `PASS`
9. **CN18 Nhân sự đang công tác và lịch sử điều chuyển khớp SQL** — `PASS`
10. **CN19 Quản lý CN1 xem đúng thiết bị CN1 và cập nhật trạng thái BaoTri khớp SQL** — `PASS`
11. **Chính sách hoa hồng: Quản lý đề xuất ChoDuyet -> trigger RB-TUP-07 chặn 54001 khi chồng lấn -> Giám đốc đóng cũ & duyệt mới thành HieuLuc** — `PASS`
12. **Không dùng Bearer và không có lỗi JavaScript ở tất cả màn hình Phân hệ 4** — `PASS`

Xem chi tiết đầy đủ câu truy vấn, tham số và kết quả từng bước tại [doi-soat-sql.json](doi-soat-sql.json).
