# Task 6 — Mỹ: Báo cáo Doanh thu Chi nhánh và Toàn chuỗi

Phiên bản `task6-bao-cao-v1`, cập nhật ngày 12/11/2026. Phân hệ phụ trách: **Phân hệ 4 — Cơ cấu Chi nhánh, Nhân sự và Báo cáo** (Châu Phụng Mỹ — 24127453).

Tài liệu này hướng dẫn cài đặt, đặc tả nghiệp vụ, giải thích giải pháp kỹ thuật và kết quả kiểm thử của thủ tục `dbo.sp_BaoCaoDoanhThu` theo đúng yêu cầu: triển khai **Báo cáo doanh thu** (BR-REP02, BR-REP03, BR-REP06), sau đó định hướng mở rộng sang BR-REP04, BR-REP01 và BR-REP05.

---

## 1. Cài đặt và Yêu cầu môi trường

- Hệ QTCSDL: Microsoft SQL Server 2022 trở lên, Compatibility Level $\ge 160$.
- CSDL mục tiêu: `FitLifeHubDB` (đã được tạo schema và khóa ngoại bằng [Final.sql](../01-schema/Final.sql)).
- Nạp thủ tục bằng file: [sp-bao-cao-doanh-thu.sql](sp-bao-cao-doanh-thu.sql).
- Dữ liệu thử nghiệm: Chạy script kiểm thử độc lập [test-task6-bao-cao.ps1](../../scripts/test-task6-bao-cao.ps1).

---

## 2. Đặc tả các Quy tắc Nghiệp vụ (Business Rules)

### 2.1. Phân quyền xem báo cáo (BR-REP02)
- **Ban Giám đốc (`GiamDoc`):** Có toàn quyền truy cập dữ liệu báo cáo:
  - Xem doanh thu của một chi nhánh cụ thể khi truyền `@MaCN` từ 1 đến 12.
  - Xem báo cáo tổng hợp hợp nhất toàn bộ 12 chi nhánh khi truyền `@MaCN = NULL`.
- **Quản lý chi nhánh (`QuanLy`):**
  - Chỉ được xem báo cáo tại đúng chi nhánh mà mình trực tiếp phụ trách (`@MaCN = NHAN_SU.MaCN_HienTai`).
  - **Bị từ chối** nếu cố ý xem báo cáo của chi nhánh khác (Mã lỗi `57005`).
  - **Bị từ chối** nếu cố ý xem báo cáo toàn chuỗi `@MaCN = NULL` (Mã lỗi `57004`).
- **Các vai trò khác (`PT`, `KTV_Spa`, `LeTan`, `NhanVienBanHang`):**
  - Tuyệt đối không có quyền truy cập báo cáo doanh thu; thủ tục chặn ngay ở tầng đầu vào (Mã lỗi `57003`).

### 2.2. Cách tính doanh thu và Ràng buộc số tiền (BR-REP03, RB-ATT-02, RB-ATT-03)
- Doanh thu là tổng `HOA_DON.ThanhTien` của các hóa đơn đã thanh toán hợp lệ trong kỳ.
- Trong lược đồ của Quyên, `ThanhTien = TongTien - GiamGia` là cột lưu (`PERSISTED NOT NULL`), bảo đảm bởi ràng buộc `RB-ATT-02` ($0 \le \text{GiamGia} \le \text{TongTien}$) và `RB-ATT-03`.
- Doanh thu được phân loại thành Doanh thu tại quầy (`KenhBan = N'TaiQuay'`) và Doanh thu trực tuyến (`KenhBan = N'Online'`).

### 2.3. Quy tắc hạch toán chi nhánh và Hóa đơn Online (BR-REP06)
- **Hóa đơn tại quầy (`TaiQuay`):** Tính cho chi nhánh nơi diễn ra giao dịch mua hàng (`HOA_DON.MaCN`).
- **Hóa đơn trực tuyến (`Online`):** Hội viên mua gói tập hoặc gia hạn trên ứng dụng FitLife Hub. Theo `BR-REP06`, **doanh thu của hóa đơn Online bắt buộc phải được tính về chi nhánh nơi hội viên đăng ký hồ sơ (`HOI_VIEN.MaCN`)**, bất kể giao dịch được xử lý qua máy chủ cổng nào.
- Biểu thức T-SQL chuẩn hóa trong thủ tục:
  ```sql
  CASE 
      WHEN hd.KenhBan = N'Online' AND hv.MaCN IS NOT NULL THEN hv.MaCN
      ELSE hd.MaCN 
  END AS MaCN_GhiNhan
  ```

---

## 3. Giải pháp Kỹ thuật: Chống Cộng lặp Doanh thu (Anti Fan-out Duplication)

### Vấn đề thực tế (Fan-out Problem)
Một hóa đơn (`HOA_DON`) thường chứa nhiều dòng chi tiết sản phẩm / gói tập (`CHI_TIET_HOA_DON`) theo quan hệ $1 - N$. Nếu viết câu truy vấn nối bảng (`JOIN`) thông thường:
```sql
-- LỖI NGHIÊM TRỌNG: Gây nhân bản doanh thu
SELECT SUM(hd.ThanhTien)
FROM HOA_DON hd
JOIN CHI_TIET_HOA_DON ct ON hd.MaHD = ct.MaHD
WHERE hd.MaCN = @MaCN;
```
Khi hóa đơn có 3 dòng chi tiết, dòng `hd.ThanhTien` sẽ bị nhân 3 lần, làm sai lệch báo cáo tài chính của chuỗi phòng tập.

### Giải pháp trong `sp_BaoCaoDoanhThu`
1. **Tách biệt tầng tổng hợp Hóa đơn:** Tổng doanh thu, tổng tiền hàng và tổng giảm giá kỳ báo cáo (Kết quả 1) được tính **trực tiếp và duy nhất từ tập bản ghi `HOA_DON`**, tuyệt đối không JOIN với `CHI_TIET_HOA_DON`.
2. **Kỹ thuật phân bổ dòng khi xem cơ cấu mặt hàng (Kết quả 3):**
   - Tiền hàng từng dòng: $\text{TienHangDong} = \text{SoLuong} \times \text{DonGia}$.
   - Phân bổ giảm giá voucher của hóa đơn cho từng dòng chi tiết theo tỷ trọng doanh thu hàng (BR-REP03):
     $$\text{DoanhThuThuanDong} = \text{TienHangDong} \times \left(1 - \frac{\text{GiamGia}_{\text{HD}}}{\text{TongTien}_{\text{HD}}}\right)$$
   - Tổng $\sum \text{DoanhThuThuanDong}$ của tất cả các dòng luôn bằng đúng $\sum \text{ThanhTien}_{\text{HD}}$, giải quyết trọn vẹn bài toán vừa xem được cơ cấu mặt hàng, vừa không làm lệch một đồng doanh thu nào của hóa đơn.

---

## 4. Hướng dẫn Gọi thủ tục và Mã lỗi

### 4.1. Cú pháp thực thi
```sql
-- Ví dụ 1: Quản lý chi nhánh 1 (MaNV = 2) xem doanh thu tháng 10/2026 tại chi nhánh mình
EXEC dbo.sp_BaoCaoDoanhThu
    @MaNV = 2,
    @MaCN = 1,
    @TuNgay = '2026-10-01',
    @DenNgay = '2026-10-31';

-- Ví dụ 2: Ban Giám đốc (MaNV = 1) xem doanh thu hợp nhất toàn bộ 12 chi nhánh
EXEC dbo.sp_BaoCaoDoanhThu
    @MaNV = 1,
    @MaCN = NULL,
    @TuNgay = '2026-10-01',
    @DenNgay = '2026-10-31';
```

### 4.2. Bảng mã lỗi nghiệp vụ

| Mã lỗi | Điều kiện từ chối / Bối cảnh kích hoạt | Quy tắc liên quan |
| :---: | :--- | :--- |
| `57000` | Thiếu một trong các tham số bắt buộc: `@MaNV`, `@TuNgay`, `@DenNgay`. | Quy chuẩn tham số |
| `57001` | Khoảng thời gian không hợp lệ: `@TuNgay > @DenNgay`. | Quy chuẩn thời gian |
| `57002` | Mã nhân sự `@MaNV` không tồn tại trong hệ thống. | Toàn vẹn tham chiếu |
| `57003` | Nhân sự có vai trò không phải `GiamDoc` hoặc `QuanLy` (như PT, KTV, Lễ tân). | **BR-REP02** |
| `57004` | Quản lý chi nhánh cố ý xem báo cáo toàn chuỗi (`@MaCN = NULL`). | **BR-REP02** |
| `57005` | Quản lý chi nhánh cố ý xem báo cáo của chi nhánh khác (`@MaCN <> MaCN_HienTai`). | **BR-REP02** |
| `57006` | Mã chi nhánh yêu cầu `@MaCN` không tồn tại trong bảng `CHI_NHANH`. | Toàn vẹn tham chiếu |

---

## 5. Kết quả Kiểm thử Tự động (12 Ca kiểm thử trên Dữ liệu mẫu nhỏ)

Bộ script kiểm thử tự động tại [test-task6-bao-cao.ps1](../../scripts/test-task6-bao-cao.ps1) đã được thiết kế và thực thi đầy đủ các trường hợp biên:

```powershell
.\scripts\test-task6-bao-cao.ps1 -ServerInstance 'localhost'
```

| Mã TC | Nội dung kiểm thử | Đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
| :---: | :--- | :--- | :--- | :--- | :---: |
| **TC01** | Giám đốc xem doanh thu CN1 trong tháng 10/2026 | `MaNV=1, MaCN=1, 2026-10-01 -> 2026-10-31` | 3 hóa đơn (HD1, HD2, HD3), Doanh thu = 13.000.000 VNĐ | Trả về đúng 3 HĐ, 13.000.000 VNĐ | <span style="color:green">**PASS**</span> |
| **TC02** | Kiểm tra chống cộng lặp doanh thu | Hóa đơn HD2 có 2 dòng chi tiết | Tổng doanh thu giữ nguyên 13.000.000 VNĐ, không bị nhân đôi lên 22M | Doanh thu = 13.000.000 VNĐ | <span style="color:green">**PASS**</span> |
| **TC03** | Hóa đơn Online thuộc chi nhánh hội viên (BR-REP06) | HD3 lập tại CN2 nhưng HV1 đăng ký tại CN1 | Doanh thu Online 3.000.000 VNĐ được tính về CN1 | DoanhThuOnline = 3.000.000 VNĐ | <span style="color:green">**PASS**</span> |
| **TC04** | Quản lý CN1 xem báo cáo chi nhánh mình phụ trách | `MaNV=2, MaCN=1` | Thành công, Doanh thu = 13.000.000 VNĐ | Thành công, 13.000.000 VNĐ | <span style="color:green">**PASS**</span> |
| **TC05** | Quản lý CN1 cố tình xem chi nhánh 2 | `MaNV=2, MaCN=2` | Bị từ chối với mã lỗi `57005` (BR-REP02) | Bắt đúng mã lỗi `57005` | <span style="color:green">**PASS**</span> |
| **TC06** | Quản lý CN1 cố tình xem toàn chuỗi | `MaNV=2, MaCN=NULL` | Bị từ chối với mã lỗi `57004` (BR-REP02) | Bắt đúng mã lỗi `57004` | <span style="color:green">**PASS**</span> |
| **TC07** | Huấn luyện viên PT xem báo cáo doanh thu | `MaNV=4 (PT), MaCN=1` | Bị từ chối với mã lỗi `57003` (BR-REP02) | Bắt đúng mã lỗi `57003` | <span style="color:green">**PASS**</span> |
| **TC08** | Lễ tân xem báo cáo doanh thu | `MaNV=5 (LeTan), MaCN=1` | Bị từ chối với mã lỗi `57003` (BR-REP02) | Bắt đúng mã lỗi `57003` | <span style="color:green">**PASS**</span> |
| **TC09** | Ban Giám đốc xem toàn hệ thống 12 chi nhánh | `MaNV=1, MaCN=NULL` | 4 hóa đơn tháng 10, Doanh thu = 18.000.000 VNĐ | Trả về 4 HĐ, 18.000.000 VNĐ | <span style="color:green">**PASS**</span> |
| **TC10** | Khoảng thời gian không có dữ liệu | `TuNgay='2026-09-01', DenNgay='2026-09-30'` | Trả về 1 dòng an toàn: `SoHoaDon=0, DoanhThu=0` | Trả về 0 hóa đơn, 0 VNĐ | <span style="color:green">**PASS**</span> |
| **TC11** | Khoảng ngày không hợp lệ | `TuNgay='2026-10-31', DenNgay='2026-10-01'` | Bị từ chối với mã lỗi `57001` | Bắt đúng mã lỗi `57001` | <span style="color:green">**PASS**</span> |
| **TC12** | Kiểm tra tính bất biến của dữ liệu (Snapshot) | So sánh tổng hóa đơn và chi tiết trước vs sau | Dữ liệu CSDL không bị thay đổi (Read-only) | Khớp 100% dữ liệu gốc | <span style="color:green">**PASS**</span> |
| **TC13** | Doanh thu theo chi nhánh và theo ngày (Kết quả 4) | `MaNV=1, MaCN=1, 2026-10-01 -> 2026-10-31` | Trả về 3 dòng theo ngày (10/10: 1M, 15/10: 9M, 20/10: 3M Online), Tổng = 13M | Khớp 3 mốc ngày, Tổng = 13.000.000 VNĐ | <span style="color:green">**PASS**</span> |
| **TC14** | Đặt lịch PT theo đúng kỳ công tác hợp lệ | `MaHLV=4 (CN1: 01/10-14/10), MaCN=1, NgayTap='2026-10-10'` | Đặt lịch thành công tại CN1 | Thành công, ghi nhận lịch DaDat | <span style="color:green">**PASS**</span> |
| **TC15** | Chặn ca làm lịch PT đặt sai chi nhánh (Mã 56009) | `MaHLV=4` đặt tại CN2 ngày 10/10 (chưa chuyển) hoặc CN1 ngày 20/10 (đã chuyển) | Bị từ chối với mã lỗi `56009` | Bắt đúng mã lỗi `56009` | <span style="color:green">**PASS**</span> |

---

## 6. Kế hoạch Mở rộng Tiếp theo của Mỹ

Sau khi hoàn thành và bảo vệ vững chắc thủ tục cốt lõi `sp_BaoCaoDoanhThu`, các chức năng mở rộng tiếp theo của phân hệ Báo cáo sẽ được tiếp tục triển khai:
1. **BR-REP04 — `sp_XepHangGoiVaSanPham`:** Xếp hạng các gói tập và sản phẩm bán chạy nhất tại chi nhánh và toàn chuỗi (dùng doanh thu thuần sau phân bổ).
2. **BR-REP01 — `sp_BaoCaoTyLeLapDay`:** Báo cáo tỷ lệ lấp đầy theo khung giờ (Occupancy Rate) kết hợp với bảng nhật ký check-in của Huy và sức chứa tối đa 600 người/cơ sở.
3. **BR-REP05 — `sp_ThongKePhanBoHangHoiVien`:** Thống kê tỷ lệ phân bổ hạng hội viên (Silver, Gold, Platinum) trên toàn chuỗi phục vụ Ban Giám đốc.

