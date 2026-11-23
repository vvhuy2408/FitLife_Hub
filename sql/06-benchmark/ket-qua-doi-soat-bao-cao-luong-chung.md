# Báo Cáo Đối Soát Báo Cáo Phân Hệ 4 Bằng Dữ Liệu Từ Các Luồng Chung

Tài liệu lưu trữ bộ lọc, dữ liệu đầu vào từ các phân hệ liên quan (Vỹ, Quyên, Huy) và kết quả đối soát thực nghiệm của các thủ tục báo cáo thuộc **Phân hệ 4 (Cơ cấu Chi nhánh, Nhân sự & Báo cáo)** do Châu Phụng Mỹ phụ trách.

Script kiểm thử T-SQL thực thi: [sql/06-benchmark/kiem-tra-bao-cao-luong-chung.sql](kiem-tra-bao-cao-luong-chung.sql)

---

## 1. Mục Tiêu Kiểm Thử Liên Phân Hệ (Integration Verification)

| Phân hệ nguồn | Chức năng nghiệp vụ nguồn | Báo cáo Phân hệ 4 kiểm thử | Mục tiêu đối soát chính |
| :--- | :--- | :--- | :--- |
| **Phân hệ PT (Vỹ)** | Xác nhận hoàn thành buổi tập (`sp_HoanThanhBuoiPT`) $\rightarrow$ ghi snapshot `HOA_HONG_BUOI_TAP` | **Báo cáo hoa hồng tháng** (`sp_BaoCaoHoaHongThang`) | Đối chiếu tổng tháng trước và sau điều chuyển. Xác nhận phân tách đúng 2 dòng chi nhánh theo ngày tập (`RB-REL-14`), không tính lại giá gói. |
| **Phân hệ Hóa đơn & Bán gói (Quyên)** | Lập hóa đơn tại quầy & online (`HOA_DON`, `CHI_TIET_HOA_DON`) | **Báo cáo doanh thu** (`sp_BaoCaoDoanhThu`) | Triệt tiêu lỗi cộng lặp (Anti Fan-out) khi hóa đơn có nhiều dòng chi tiết; hạch toán doanh thu Online về chi nhánh hồ sơ hội viên (`BR-REP06`). |
| **Phân hệ Check-in & Cổng (Huy)** | Xác thực quét mã QR qua cổng (`LICH_SU_CHECKIN`) | **Báo cáo tỷ lệ lấp đầy** (`sp_BaoCaoLapDayVaDoanhThuChiNhanh`) | Lọc chuẩn xác số khách có mặt trong cửa sổ lưu trú 90 phút $[T-90', T]$ (`BR-REP01`), loại bỏ log ngoài cửa sổ, tính tỷ lệ trên sức chứa tối đa. |

---

## 2. Bảng Lưu Trữ Bộ Lọc (Filter Parameters)

| Báo cáo | Tên thủ tục | Bộ lọc chi tiết sử dụng kiểm thử | Ý nghĩa bộ lọc |
| :--- | :--- | :--- | :--- |
| **Hoa hồng tháng** | `dbo.sp_BaoCaoHoaHongThang` | - `@Thang = 10`<br>- `@Nam = 2026`<br>- `@MaHLV = 77704` (Võ Văn Thắng)<br>- `@MaCN = NULL` | Xem toàn bộ các cơ sở mà HLV `77704` đã tham gia giảng dạy trong tháng 10/2026 để kiểm chứng tách dòng trước/sau điều chuyển. |
| **Doanh thu chi nhánh** | `dbo.sp_BaoCaoDoanhThu` | - `@MaNV = 77701` (Giám đốc)<br>- `@MaCN = 1` (FitLife Quận 1)<br>- `@TuNgay = '2026-10-01'`<br>- `@DenNgay = '2026-10-31'` | Kiểm tra thẩm quyền xem báo cáo cơ sở (`BR-REP02`), đối soát tổng thực thu của chi nhánh 1 trong tháng 10. |
| **Lấp đầy thời gian thực** | `dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh` | - `@MaCN = 1`<br>- `@TuNgay = '2026-10-15'`<br>- `@DenNgay = '2026-10-15'`<br>- `@LoaiKy = 'NGAY'`<br>- `@MocThoiGian = '2026-10-15 18:30:00'` | Khảo sát tức thời tại mốc $T = 18:30:00$ ngày 15/10/2026 với cửa sổ 90 phút $[17:00:00, 18:30:00]$. |

---

## 3. Dữ Liệu Nguồn & Kết Quả Đối Soát Chi Tiết

### A. Đối Soát Hoa Hồng Tháng Trước và Sau Điều Chuyển (Vỹ - Mỹ)

#### 1. Dữ liệu nguồn từ luồng của Vỹ:
- **Huấn luyện viên:** Võ Văn Thắng (`MaHLV = 77704`, `MaNV = 77704`).
- **Lịch sử điều chuyển:**
  - Kỳ 1: Công tác tại Chi nhánh 1 (`MaCN = 1`) từ `2026-10-01` đến `2026-10-14`.
  - Kỳ 2: Điều chuyển sang Chi nhánh 2 (`MaCN = 2`) từ `2026-10-15` (`NgayKetThuc IS NULL`).
- **2 Buổi dạy hoàn thành:**
  - *Buổi 1 (Trước chuyển):* Ngày `2026-10-10`, dạy tại CN1. Vỹ gọi `sp_HoanThanhBuoiPT` ghi nhận hoa hồng: **66.667 VNĐ** (10% của gói PT 8M / 12 buổi), gắn với `MaCN = 1`.
  - *Buổi 2 (Sau chuyển):* Ngày `2026-10-20`, dạy tại CN2. Vỹ gọi `sp_HoanThanhBuoiPT` ghi nhận hoa hồng: **66.667 VNĐ**, gắn với `MaCN = 2`.

#### 2. Kết quả thực thi `sp_BaoCaoHoaHongThang`:
Thủ tục trả về bảng tổng hợp phân tách rạch ròi 2 dòng:

| MaHLV | Họ tên HLV | MaCN | Tên Chi Nhánh | Số buổi | Tổng hoa hồng | Giai đoạn công tác |
| :---: | :--- | :---: | :--- | :---: | :---: | :--- |
| `77704` | Võ Văn Thắng | **1** | FitLife Hub Quận 1 | 1 | **66.667 VNĐ** | Trước ngày 15/10 (kỳ cũ) |
| `77704` | Võ Văn Thắng | **2** | FitLife Hub Thảo Điền | 1 | **66.667 VNĐ** | Từ ngày 15/10 (kỳ mới) |
| **Tổng tháng** | | | | **2** | **133.334 VNĐ** | Khớp 100% snapshot |

- **Kết luận:** **PASS**. Dữ liệu đọc trực tiếp từ `HOA_HONG_BUOI_TAP`, tuyệt đối không tính toán lại giá gói, phản ánh đúng chi nhánh công tác tại thời điểm diễn ra buổi tập theo `RB-REL-14`.

---

### B. Đối Soát Báo Cáo Doanh Thu Dùng Hóa Đơn Quyên Tạo (Quyên - Mỹ)

#### 1. Dữ liệu nguồn từ luồng của Quyên:
Tạo 3 hóa đơn kiểm thử tại tháng 10/2026:
- **Hóa đơn 1 (`MaHD = 77710`):** Bán tại quầy CN1. Đơn giá: 1.000.000 VNĐ, Thực thu: **1.000.000 VNĐ**.
- **Hóa đơn 2 (`MaHD = 77711`):** Bán tại quầy CN1. Có **2 dòng chi tiết**:
  - Dòng 1: Gói PT 12 buổi = 8.000.000 VNĐ.
  - Dòng 2: 2 hộp Whey Protein = 2.000.000 VNĐ.
  - Tổng tiền: 10.000.000 VNĐ, Giảm giá voucher: 1.000.000 VNĐ $\rightarrow$ Thực thu (`ThanhTien`): **9.000.000 VNĐ**.
- **Hóa đơn 3 (`MaHD = 77712`):** Bán Online thực hiện tại CN2, nhưng của hội viên `MaHV = 77701` đăng ký tại CN1. Thực thu: **3.000.000 VNĐ**.

#### 2. Kết quả đối soát thực thi `sp_BaoCaoDoanhThu`:
- **Chống cộng lặp (Anti Fan-out):** Hóa đơn `77711` có 2 dòng chi tiết nhưng tổng tiền hạch toán vào doanh thu chi nhánh vẫn giữ đúng **9.000.000 VNĐ**, không bị nhân đôi thành 18.000.000 VNĐ như các truy vấn `SUM()` ngây thơ.
- **Hạch toán doanh thu Online (`BR-REP06`):** Hóa đơn Online `77712` được tự động ghi nhận về doanh thu của Chi nhánh 1 (cơ sở đăng ký gốc của hội viên).
- **Tổng thực thu đối soát:** $1.000.000 + 9.000.000 + 3.000.000 =$ **13.000.000 VNĐ**.
- **Kết luận:** **PASS**. Báo cáo phản ánh chính xác từng đồng thực thu, bảo toàn thuộc tính dẫn xuất `ThanhTien = TongTien - GiamGia`.

---

### C. Đối Soát Báo Cáo Lấp Đầy Dùng Log Huy Ghi (Huy - Mỹ)

#### 1. Dữ liệu nguồn từ luồng của Huy:
Mốc thời gian khảo sát: $T =$ `2026-10-15 18:30:00` tại Chi nhánh 1 (Sức chứa 600 chỗ).
Quy tắc lưu trú trung bình: **1.5 giờ (90 phút)** theo `BR-REP01` $\rightarrow$ Cửa sổ thời gian: $[17:00:00, 18:30:00]$.

Huy ghi nhận 4 log check-in qua cổng xoay kiểm soát:
1. `16:50:00`: Cách mốc $T$ 100 phút $\rightarrow$ **Ngoài cửa sổ** (Hội viên đã về).
2. `17:15:00`: Cách mốc $T$ 75 phút $\rightarrow$ **Trong cửa sổ** (Đang có mặt trong phòng tập).
3. `18:00:00`: Cách mốc $T$ 30 phút $\rightarrow$ **Trong cửa sổ** (Đang có mặt trong phòng tập).
4. `18:35:00`: Sau mốc $T$ 5 phút $\rightarrow$ **Ngoài cửa sổ** (Chưa vào tại thời điểm $T$).

#### 2. Kết quả đối soát thực thi `sp_BaoCaoLapDayVaDoanhThuChiNhanh`:
- **Số khách có mặt ước tính:** Đúng **2 khách** (Log `17:15` và `18:00`). Hai log `16:50` và `18:35` bị loại trừ hoàn toàn.
- **Tỷ lệ lấp đầy ước tính:** $\frac{2}{600} \times 100\% =$ **0.33%**.
- **Trạng thái công suất:** `Thấp` ($< 30\%$).
- **Kết luận:** **PASS**. Thuật toán cửa sổ trượt 90 phút hoạt động chuẩn xác, ước tính đúng lượng khách đồng thời không cần dữ liệu check-out.

---

## 4. Bảng Tổng Kết Trạng Thái Kiểm Thử

| Mã kiểm thử | Nội dung kiểm thử | Kỳ vọng | Thực tế | Đánh giá |
| :---: | :--- | :--- | :--- | :---: |
| **KT-LC-01** | Báo cáo hoa hồng PT điều chuyển giữa tháng | Tách 2 dòng: CN1 (66.667đ) và CN2 (66.667đ) | Tách đúng 2 dòng, tổng 133.334đ | **PASS** |
| **KT-LC-02** | Khớp snapshot `HOA_HONG_BUOI_TAP` | Không tính toán lại giá gói | Đọc 100% từ snapshot của Vỹ | **PASS** |
| **KT-LC-03** | Chống cộng lặp doanh thu (Anti Fan-out) | HĐ 2 dòng chi tiết tính đúng 9.000.000đ | Doanh thu không bị nhân đôi | **PASS** |
| **KT-LC-04** | Hạch toán hóa đơn Online theo `BR-REP06` | Hóa đơn Online tính về cơ sở hội viên | Ghi nhận đúng về CN1 | **PASS** |
| **KT-LC-05** | Phân quyền xem doanh thu `BR-REP02` | Chặn PT và Quản lý xem chi nhánh khác | Ném đúng lỗi `57003`, `57005` | **PASS** |
| **KT-LC-06** | Cửa sổ trượt 90 phút lấp đầy `BR-REP01` | Lọc đúng 2 log trong $[17:00, 18:30]$ | 2 log hợp lệ, 2 log ngoài bị loại | **PASS** |
| **KT-LC-07** | Tỷ lệ lấp đầy trên sức chứa tối đa | $2 / 600 \times 100\% = 0.33\%$ | Khớp đúng $0.33\%$, trạng thái `Thấp` | **PASS** |
