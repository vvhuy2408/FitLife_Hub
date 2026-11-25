# Task 9 — Mỹ: Sinh và đối soát dữ liệu Chi nhánh, Điều chuyển và Hoa hồng

Phạm vi theo yêu cầu ngày 23/11/2026: Sinh mạng lưới 12 chi nhánh, trang thiết bị, 36 cổng check-in QR, cơ cấu nhân sự (hỗ trợ cả bộ nhỏ 60 nhân sự và bộ lớn 434 nhân sự gồm 384 PT toàn chuỗi), nhật ký công tác/điều chuyển SCD Type 2, và chính sách hoa hồng. Bộ script cung cấp 19 phép đối soát toàn vẹn dữ liệu nguồn phục vụ 3 kịch bản: **KB4** (Bài toán 5), **KB5** (Bài toán 3) và **KB8** (Báo cáo chuỗi 6 tháng).

---

## 1. Danh sách file bàn giao và công dụng

| File | Đường dẫn | Công dụng |
| :--- | :--- | :--- |
| **Runner PowerShell** | [tao-task9-chi-nhanh.ps1](../../scripts/tao-task9-chi-nhanh.ps1) | Tự động tạo CSDL GUID, cài DDL/SP/Trigger, nạp seed, chạy đối soát và xuất kết quả |
| **Bộ sinh dữ liệu** | [sinh-chi-nhanh.sql](sinh-chi-nhanh.sql) | Nạp 12 chi nhánh, 48 dịch vụ, 36 cổng check-in, 60/434 nhân sự, điều chuyển và hoa hồng |
| **Fixture nền cô lập** | [fixture-nen.sql](fixture-nen.sql) | Dữ liệu mẫu khép kín (hóa đơn 6 tháng, log check-in mốc T, 10 ca tập) để chạy kiểm chứng độc lập |
| **Bộ đối soát nguồn** | [doi-soat.sql](doi-soat.sql) | 19 phép đối soát kiểm toán nguồn cho KB4, KB5, KB8 với thông báo `[PASS]`/`[FAIL]` rõ ràng |
| **Bằng chứng bộ nhỏ** | [ket-qua-thu-nho.json](ket-qua-thu-nho.json) | Kết quả kiểm toán đạt 19/19 tiêu chí ở quy mô nhỏ (60 nhân sự) |
| **Bằng chứng bộ lớn** | [ket-qua-bo-lon.json](ket-qua-bo-lon.json) | Kết quả kiểm toán đạt 19/19 tiêu chí ở quy mô lớn (434 nhân sự, 384 PT toàn chuỗi) |

---

## 2. Hướng dẫn chạy độc lập

Chạy từ thư mục gốc của repository bằng **Windows PowerShell 5.1** hoặc **PowerShell 7**, tài khoản Windows có quyền tạo CSDL trên SQL Server 2022 (compatibility level 160). Mặc định instance `localhost`; sử dụng tham số `-ServerInstance` nếu máy dùng instance khác (ví dụ: `.\SQLEXPRESS` hoặc `.\MSSQL2022`).

### 2.1. Chạy thử bộ nhỏ (ThuNho)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tao-task9-chi-nhanh.ps1 -CheDo ThuNho
```

### 2.2. Chạy bộ lớn và giữ lại CSDL để tra cứu (BoLon)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tao-task9-chi-nhanh.ps1 -CheDo BoLon -GiuCsdlThu
```

> [!NOTE]
> - Mặc định runner tự động xóa CSDL thử nghiệm GUID sau khi hoàn tất kiểm tra.
> - Thêm cờ `-GiuCsdlThu` nếu cần giữ lại CSDL để chạy truy vấn đối chiếu hoặc kiểm tra kế hoạch thực thi (Execution Plan).
> - Kết quả chạy được tự động ghi nhận vào thư mục `data-gen/output/task9-chi-nhanh/<chế-độ>/` gồm file `ket-qua.json` và `audit.log`.

---

## 3. Quy mô dữ liệu và phân bổ

| Thực thể / Bảng dữ liệu | Chế độ ThuNho | Chế độ BoLon | Ghi chú nghiệp vụ |
| :--- | :---: | :---: | :--- |
| **CHI_NHANH** | 12 | 12 | 12 cơ sở cao cấp tại TP.HCM (CN1-CN6) và Hà Nội (CN7-CN12), sức chứa 600 |
| **DICH_VU_CHI_NHANH** | 48 | 48 | 4 dịch vụ cốt lõi mỗi chi nhánh: Gym, Yoga Studio, Sauna, Bể sục Jacuzzi |
| **THIET_BI** | 48 | 48 | Gồm đúng **36 cổng check-in QR** hoạt động (3 cổng/CN: 2 vào, 1 ra) phục vụ KB1/KB5 |
| **CHUC_VU** | 6 | 6 | Ban Giám đốc, Quản lý, PT, Kỹ thuật viên Spa, Lễ tân, Nhân viên bán hàng |
| **NHAN_SU** | 60 | 434 | 2 Giám đốc, 12 Quản lý, 12 KTV, 12 Lễ tân, 12 Bán hàng + PT |
| **HUAN_LUYEN_VIEN (PT)** | 22 | 384 | 384 PT toàn chuỗi (32 PT/chi nhánh) khớp 100% tài liệu kiến trúc và đặc tả KB2/KB4 |
| **LICH_SU_DIEU_CHUYEN** | 63 | 437 | SCD Type 2: Đúng 1 bản ghi mở/nhân sự; các bản ghi lịch sử phục vụ test KB4 |
| **CHINH_SACH_HOA_HONG** | 24 | 24 | 12 chính sách lịch sử năm 2024 (8%) + 12 chính sách hiện hành năm 2025 (10%) |

---

## 4. Chi tiết 19 phép đối soát dữ liệu nguồn (doi-soat.sql)

### 4.1. Nhóm 1: Đối soát KB4 (Điều chuyển nhân sự & Hạch toán hoa hồng theo mốc thời gian)
1. **[DS4-01] Duy nhất bản ghi công tác đang mở**: Mỗi nhân sự có ĐÚNG 1 bản ghi `NgayKetThuc IS NULL` trong bảng `LICH_SU_DIEU_CHUYEN` (thỏa mãn Unique Filtered Index `IX_LICH_SU_DIEU_CHUYEN_DangMo`).
2. **[DS4-02] Khớp chi nhánh công tác hiện tại**: Giá trị `MaCN` trong bản ghi mở khớp 100% với cột phi chuẩn hóa `NHAN_SU.MaCN_HienTai`.
3. **[DS4-03] Không chồng lấn mốc thời gian (RB-TUP-08)**: Self-join xác nhận không có bất kỳ 2 giai đoạn công tác nào của cùng một nhân viên bị chồng lấn mốc ngày.
4. **[DS4-04] Ràng buộc hợp lệ ngày công tác**: 100% bản ghi lịch sử có `NgayKetThuc >= NgayBatDau` (Mã lỗi `E4-02`).
5. **[DS4-05] Thẩm quyền phê duyệt điều chuyển**: Người duyệt (`MaNV_Duyet`) bắt buộc thuộc Ban Giám đốc hoặc Quản lý chi nhánh (`TenCV IN ('GiamDoc', 'QuanLy')`, Mã lỗi `E4-04`) và không được tự duyệt.
6. **[DS4-06] Khung chính sách hoa hồng 12 chi nhánh**: Toàn bộ 12 chi nhánh đều có chính sách hoa hồng cho gói PT (`LoaiGoi = N'GoiPT'`) đang có hiệu lực.
7. **[DS4-07] Không chồng lấn chính sách hoa hồng (RB-TUP-07)**: Xác nhận không có cặp chính sách nào cùng `MaCN` và `LoaiGoi` có khoảng hiệu lực giao nhau.
8. **[DS4-08] Hạch toán hoa hồng 2 phía thời điểm điều chuyển**: PT 15 điều chuyển từ CN1 sang CN2 ngày 15/10/2026; thủ tục `sp_TinhHoaHongThang` tách chuẩn 5 ca trước ngày 15/10 ghi nhận cho CN1 và 5 ca sau ngày 15/10 ghi nhận cho CN2 vào snapshot `HOA_HONG_BUOI_TAP`.
9. **[DS4-09] Chốt chặn an toàn từ Trigger**: Trigger `trg_LICH_SU_DIEU_CHUYEN_CheckOverlap` và `trg_CHINH_SACH_HOA_HONG_CheckOverlap` chặn thành công các thao tác cố tình chèn dữ liệu chồng lấn (bắt lỗi kỳ vọng).

### 4.2. Nhóm 2: Đối soát KB5 (Lấp đầy phòng tập và Doanh thu chi nhánh theo thời gian thực)
10. **[DS5-01] Cấu hình 12 chi nhánh**: 100% cơ sở có `SucChua = 600`, giờ hoạt động `06:00 - 22:00`, trạng thái `HoatDong`.
11. **[DS5-02] Danh mục 36 cổng check-in**: Đủ 36 cổng check-in phân bổ đều (3 cổng/chi nhánh: 2 làn vào QR, 1 làn ra).
12. **[DS5-03] Đồng bộ bảng tổng hợp**: Batch job `sp_CapNhatBangTongHopKB5` nạp và cập nhật trơn tru dữ liệu vào `TONG_HOP_DOANH_THU_NGAY` và `TONG_HOP_CHECKIN_GIO`.
13. **[DS5-04] Doanh thu Online theo BR-REP06**: Hóa đơn mua Online (9006) lập tại CN khác của hội viên đăng ký hồ sơ tại CN1 được tính về doanh thu của CN1 (Doanh thu hôm nay đạt đúng 8.000.000 VNĐ gồm 5M tại quầy + 3M Online).
14. **[DS5-05] Lấp đầy mốc thời gian T theo cửa sổ 90 phút**: Thủ tục `sp_BaoCaoLapDayVaDoanhThuChiNhanh` lọc đúng các lượt check-in trong khoảng `[T - 90 phút, T]`.
15. **[DS5-06] Xử lý an toàn chi nhánh trống (E5-02)**: Chi nhánh mới chưa có giao dịch (CN12) trả về thông báo nghiệp vụ an toàn, loại bỏ hoàn toàn nguy cơ lỗi chia cho 0.

### 4.3. Nhóm 3: Đối soát KB8 (Báo cáo doanh thu 12 chi nhánh 6 tháng & Xếp hạng gói)
16. **[DS8-01] Hiển thị đủ 12 chi nhánh**: Thủ tục `sp_BaoCaoDoanhThu12ChiNhanh6Thang` sử dụng LEFT JOIN để hiển thị đầy đủ 12 cơ sở trong báo cáo so sánh, không bị mất chi nhánh chưa phát sinh doanh thu.
17. **[DS8-02] Đối soát doanh thu 6 tháng**: Tổng doanh thu khớp đúng 63.000.000 VNĐ tính trước, tự động loại trừ hóa đơn cũ năm 2024 nằm ngoài cửa sổ 6 tháng.
18. **[DS8-03] Xếp hạng gói dịch vụ (Result set 2)**: Bỏ qua dòng thiếu mã gói `MaGoi IS NULL` (ngoại lệ E8-02); xếp hạng doanh thu giảm dần và gắn cờ `LaGoiDoanhThuCaoNhatToanChuoi = 1` chính xác cho Gói Platinum VIP (45.000.000 VNĐ).
19. **[DS8-04] Kiểm chứng Partition Elimination**: Bảng `HOA_DON` phân vùng theo tháng trên cột `NgayLap`; truy vấn SARGable chỉ quét các partition thuộc 6 tháng báo cáo, loại bỏ phân vùng cũ.

---

## 5. Ghép vào bộ tích hợp chung của nhóm (Bàn giao Quyên, Huy, Vỹ)

1. **Khóa chính mạng lưới chi nhánh (MaCN)**: Giữ cố định 1 đến 12. Bến Nghé (1), Thảo Điền (2), Landmark 81 (3), Phú Mỹ Hưng (4), Cộng Hòa (5), Vạn Hạnh (6), Tràng Tiền (7), Liễu Giai (8), Duy Tân (9), Xuân Diệu (10), Quang Trung (11), Thái Hà (12).
2. **Cổng check-in QR cho Huy (KB1/KB7)**: Mỗi chi nhánh có 3 cổng liên tiếp. Ví dụ CN1 có MaThietBi 1, 2, 3; CN2 có 11, 12, 13,... (hoặc lấy trực tiếp qua `WHERE Loai = 'ThietBiCong' AND TrangThai = 'DangHoatDong'`).
3. **Danh sách PT cho Vỹ (KB2/KB6)**:
   - Bộ nhỏ: PT mang `MaNV` từ 15 đến 36.
   - Bộ lớn: 384 PT mang `MaNV` từ 15 đến 398, phân bổ đều 32 PT/chi nhánh.
   - Các PT có lịch sử điều chuyển giữa tháng để kiểm thử: PT 15 (CN1 -> CN2), PT 16 (CN3 -> CN4), PT 17 (CN7 -> CN8).
4. **Nhân sự lễ tân và bán hàng cho Quyên (KB3/Hóa đơn)**:
   - Lễ tân lập hóa đơn tại quầy: MaNV 49 (CN1), 50 (CN2), 51 (CN3),...
   - Chuyên viên bán hàng: MaNV 55 (CN1), 56 (CN2), 57 (CN3),...
5. **Chính sách hoa hồng**: Luôn áp dụng chính sách có hiệu lực với `TyLeHoaHong = 10.00%` cho `GoiPT`, không dùng đơn giá cố định trong môi trường tích hợp.

---

## 6. Kết quả nghiệm thu ngày 23/11/2026

- **Chế độ ThuNho**: Đạt **19/19** phép đối soát; hoàn tất trong 15 giây; kiểm chứng thành công phân bổ hoa hồng 2 phía thời điểm điều chuyển và quy tắc hóa đơn Online BR-REP06.
- **Chế độ BoLon**: Đạt **19/19** phép đối soát trên quy mô 434 nhân sự và 384 PT toàn chuỗi; kiểm toán SCD Type 2 đạt 100% không chồng lấn; các trigger chốt chặn bảo vệ toàn vẹn hoạt động chính xác.
- File runner PowerShell và SQL được định dạng UTF-8 chuẩn, đảm bảo không lỗi font trên các phiên bản Windows PowerShell.
