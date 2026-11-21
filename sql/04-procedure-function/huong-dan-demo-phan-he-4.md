# Hướng Dẫn Demo & Kết Nối Web Task 8 — Phân Hệ 4 (Cơ Cấu Chi Nhánh, Nhân Sự & Báo Cáo)

Tài liệu hướng dẫn thực thi demo trên seed chung và cung cấp hợp đồng giao tiếp chi tiết (thủ tục lưu trữ, luồng màn hình, tham số, dữ liệu trả về, xử lý lỗi) để đội ngũ phát triển dựng màn hình Web Demo Task 8 cho **Phân hệ 4 — Cơ cấu Chi nhánh, Nhân sự và Báo cáo** (Châu Phụng Mỹ — MSSV: 24127453).

Mọi thao tác nghiệp vụ trên giao diện đều gọi trực tiếp các Stored Procedure T-SQL chuẩn hóa; ứng dụng Web tuyệt đối không tự ý chạy các câu lệnh `INSERT`, `UPDATE`, `DELETE` trực tiếp trên các bảng lõi.

---

## 1. Chạy Lại Demo SQL Trên Seed Chung

Từ thư mục gốc của repository `FitLife_Hub`, nạp seed dữ liệu chung vào CSDL thử nghiệm trên Microsoft SQL Server 2022 (Compatibility Level $\ge 160$):

```powershell
$demoDb = 'FitLife_Demo_PhanHe4'
.\scripts\nap-task5-chung.ps1 -ServerInstance localhost -TenCsdl $demoDb
if (-not $?) { throw 'Không nạp được seed chung.' }

$ph4Files = @(
    -- 1. Trigger kiểm soát toàn vẹn vật lý
    'sql/05-trigger/trg-lich-su-dieu-chuyen-check-overlap.sql'
    'sql/05-trigger/trg-chinh-sach-hoa-hong-check-overlap.sql'
    
    -- 2. Stored Procedures nghiệp vụ và báo cáo Phân hệ 4
    'sql/04-procedure-function/sp-dieu-chuyen-nhan-su.sql'
    'sql/04-procedure-function/sp-bao-cao-hoa-hong-thang.sql'
    'sql/04-procedure-function/sp-cap-nhat-bang-tong-hop-kb5.sql'
    'sql/04-procedure-function/sp-bao-cao-lap-day-va-doanh-thu-chi-nhanh.sql'
    'sql/04-procedure-function/sp-bao-cao-doanh-thu-12-chi-nhanh-6-thang.sql'
    'sql/04-procedure-function/sp-bao-cao-doanh-thu.sql'
    
    -- 3. Chỉ mục tăng tốc
    'sql/02-index/index-chi-nhanh-bao-cao.sql'
)

foreach ($file in $ph4Files) {
    sqlcmd -S localhost -E -C -d $demoDb -I -b -f 65001 -W -s '|' -i $file
    if ($LASTEXITCODE -ne 0) { throw "Lỗi khi cài đặt $file" }
}
Write-Host "-> Cài đặt toàn bộ Phân hệ 4 thành công trên CSDL $demoDb." -ForegroundColor Green
```

### Chạy các kịch bản kiểm thử & đo lường hiệu năng (Benchmark):
Sau khi cài đặt xong, thực thi tuần tự 3 kịch bản kiểm thử tự động tại thư mục [sql/06-benchmark/](../06-benchmark/):

```powershell
$benchmarkFiles = @(
    'sql/06-benchmark/kb4-dieu-chuyen-hoa-hong.sql'
    'sql/06-benchmark/kb5-lap-day-doanh-thu.sql'
    'sql/06-benchmark/kb8-bao-cao-sau-thang.sql'
)
foreach ($file in $benchmarkFiles) {
    Write-Host "--- Chạy benchmark $file ---" -ForegroundColor Cyan
    sqlcmd -S localhost -E -C -d $demoDb -I -b -f 65001 -W -s '|' -i $file
    if ($LASTEXITCODE -ne 0) { throw "Lỗi ở kịch bản $file" }
}
```

> **Lưu ý kỹ thuật:**
> - Tham số `-I` bắt buộc để bật `QUOTED_IDENTIFIER ON`, cần thiết khi thao tác trên các bảng có Filtered Index (như `UQ_LICH_HEN_PT_HLV_NgayTap_MaCa`).
> - Mọi thao tác tính toán ngày tháng trên CSDL đều quy đổi theo múi giờ Việt Nam (UTC+7), trong khi các cột timestamp lưu trữ vật lý theo chuẩn UTC (`SYSUTCDATETIME()`).

---

## 2. Kết Quả Thực Nghiệm Đối Soát Trên Seed Chung

Kết quả thực nghiệm trên môi trường Microsoft SQL Server 2022 (Compatibility Level 160):

| Kịch bản | Ca thử nghiệm | Đầu vào thử nghiệm | Bằng chứng đối soát & Kết quả |
| :--- | :--- | :--- | :--- |
| **KB4** | Chặn tự phê duyệt | `MaNV = 77704`, `MaNV_Duyet = 77704` | Bị chặn bởi mã lỗi `54008` ("Người duyệt không được trùng với nhân sự cần điều chuyển"). PASS. |
| **KB4** | Chặn lịch PT xung đột theo `RB-REL-03` | PT có lịch `DaDat` tại CN1 ngày 18/10, điều chuyển sang CN2 từ 15/10 | Bị chặn bởi mã lỗi `54007` (`[E4-05]` - xung đột chi nhánh công tác). Toàn bộ giao dịch bị ROLLBACK an toàn. PASS. |
| **KB4** | Điều chuyển hợp lệ giữa tháng | Chuyển PT sang CN2 từ ngày 15/10/2026 (`MaNV_Duyet = 1`) | Đóng kỳ cũ ngày 14/10, mở kỳ mới 15/10 (`NgayKetThuc IS NULL`), cập nhật `NHAN_SU.MaCN_HienTai = 2` trong cùng giao dịch. PASS. |
| **KB4** | Tính hoa hồng 2 phía thời điểm chuyển | 5 ca trước chuyển (CN1), 5 ca sau chuyển (CN2) | Tách chuẩn 5 ca CN1 (500k) + 5 ca CN2 (750k) = 1.250.000 VNĐ; snapshot 10 dòng vào `HOA_HONG_BUOI_TAP`. PASS. |
| **KB4** | Báo cáo hoa hồng tháng (`RB-REL-14`) | Tháng 10/2026, `MaHLV = 77704` | Thủ tục `sp_BaoCaoHoaHongThang` đọc đúng snapshot, hiển thị rạch ròi 2 dòng chi nhánh mà không tính toán lại. PASS. |
| **KB5** | Đối soát doanh thu hôm nay | Doanh thu ngày hiện tại tại CN1 | Hạch toán chuẩn `BR-REP06`: 1 HĐ quầy (5M) + 1 HĐ online (3M) của hội viên đăng ký tại CN1 = 8.000.000 VNĐ. PASS. |
| **KB5** | Đối soát lấp đầy cửa sổ 90 phút | Khảo sát mốc $T$ = 18:30:00, 4 log (16:50, 17:15, 18:00, 18:35) | Lọc đúng 2 log trong cửa sổ [17:00 - 18:30], loại bỏ 2 log ngoài cửa sổ. Tỷ lệ lấp đầy: $2 \times 100 / 600 = 0.33\%$. PASS. |
| **KB5** | Chi nhánh trống dữ liệu | `MaCN = 12` (chưa phát sinh giao dịch) | Xử lý an toàn ngoại lệ `[E5-02]`, không làm sập giao diện báo cáo. PASS. |
| **KB8** | So sánh doanh thu 12 chi nhánh 6 tháng | Căn chuẩn biên 6 tháng dương lịch theo ngày chốt | Hiển thị đủ 12 chi nhánh nhờ `LEFT JOIN`; tổng tiền khớp đúng 63.000.000 VNĐ; loại trừ HĐ ngoài biên. PASS. |
| **KB8** | Xếp hạng gói bán chạy 6 tháng | Dữ liệu chi tiết hóa đơn 6 tháng | Gói VIP đạt 3 lượt bán (45M) $\rightarrow$ TOP 1 cả số lượng lẫn doanh thu; Gói PT đạt 1 lượt (18M) $\rightarrow$ TOP 2. PASS. |
| **KB8** | Đo lường Partition Elimination | Truy vấn SARGable trên `HOA_DON.NgayLap` | SQL Server chỉ quét đúng các phân vùng thuộc 6 tháng, loại bỏ phân vùng lịch sử cũ. PASS. |

---

## 3. Ma Trận Phân Quyền Truy Cập (Role & Permission Matrix)

| Vai trò | Phê duyệt điều chuyển nhân sự | Xem tỷ lệ lấp đầy phòng tập | Xem báo cáo doanh thu & hoa hồng | Phạm vi dữ liệu được phép xem |
| :--- | :---: | :---: | :---: | :--- |
| **Ban Giám đốc (`GiamDoc`)** | Toàn quyền | Xem tất cả | Xem tất cả | Toàn hệ thống (12 chi nhánh) hoặc từng chi nhánh cụ thể |
| **Quản lý chi nhánh (`QuanLy`)** | Phê duyệt tại cơ sở | Xem tại cơ sở | Xem tại cơ sở | Chỉ xem tại cơ sở mình trực tiếp phụ trách (`MaCN_HienTai`) |
| **Huấn luyện viên (`PT`)** | Không | Không | Chỉ xem hoa hồng cá nhân | Chỉ xem hoa hồng các ca dạy của chính mình (`MaHLV = MaNV`) |
| **Nhân viên khác (Lễ tân, KTV...)** | Không | Không | Không | Bị chặn truy cập tầng thủ tục với mã lỗi `57003` |

---

## 4. Đặc Tả Màn Hình Web Demo Task 8

### MÀN HÌNH 1: ĐIỀU CHUYỂN NHÂN SỰ & PT (KB4 — Bài Toán 5)

#### 1. Luồng Thao Tác (Screen Flow)
1. **Tra cứu nhân sự:** Nhập mã nhân sự (`MaNV`), họ tên hoặc SĐT để tải thông tin công tác hiện tại.
2. **Hiển thị trạng thái hiện tại:** Họ tên, chức vụ, chi nhánh công tác hiện tại (`MaCN_HienTai`), mốc bắt đầu đợt công tác hiện tại.
3. **Thiết lập quyết định điều chuyển:**
   - Chọn chi nhánh tiếp nhận mới (`MaCN_Moi`). Hệ thống tự động vô hiệu hóa lựa chọn trùng với `MaCN_HienTai`.
   - Chọn ngày bắt đầu công tác mới (`NgayBatDau_Moi`). Ngày này bắt buộc phải lớn hơn ngày bắt đầu cũ.
4. **Kiểm tra người duyệt:** Hệ thống tự động gán `MaNV_Duyet` từ phiên đăng nhập của Quản lý/Giám đốc (không cho phép nhập tự do trên form).
5. **Thực thi:** Nhấn nút **"Xác nhận Điều chuyển"** $\rightarrow$ Web gọi thủ tục `dbo.sp_DieuChuyenNhanSu`.
   - Thành công: Hiển thị thông báo điều chuyển thành công, làm mới trạng thái nhân sự.
   - Thất bại do vi phạm `RB-REL-03`: Hiển thị cảnh báo lỗi `54007` (HLV đang có lịch PT đã đặt tại chi nhánh cũ trong thời gian tới), hướng dẫn quản lý hủy hoặc dời lịch trước khi tiếp tục.

#### 2. Bảng Tham Số Đầu Vào
| Tên trường | Tham số SQL | Kiểu dữ liệu | Bắt buộc | Ghi chú |
| :--- | :--- | :--- | :---: | :--- |
| Nhân sự điều chuyển | `@MaNV` | `INT` | Có | Chọn từ danh sách nhân viên |
| Chi nhánh tiếp nhận | `@MaCN_Moi` | `INT` | Có | Khác chi nhánh hiện tại |
| Ngày bắt đầu mới | `@NgayBatDau_Moi` | `DATE` | Có | Phải lớn hơn ngày bắt đầu cũ |
| Người phê duyệt | `@MaNV_Duyet` | `INT` | Có | Lấy từ tài khoản đăng nhập (Giám đốc/Quản lý) |

#### 3. Code Mẫu Gọi SQL & Node.js
```sql
EXEC dbo.sp_DieuChuyenNhanSu
    @MaNV = 77704,
    @MaCN_Moi = 2,
    @NgayBatDau_Moi = '2026-10-15',
    @MaNV_Duyet = 1;
```

```javascript
// Node.js (mssql)
const result = await pool.request()
    .input('MaNV', sql.Int, maNV)
    .input('MaCN_Moi', sql.Int, maCNMoi)
    .input('NgayBatDau_Moi', sql.Date, ngayBatDauMoi)
    .input('MaNV_Duyet', sql.Int, phienDangNhap.maNV)
    .execute('dbo.sp_DieuChuyenNhanSu');

console.log(result.recordset[0].ThongBao);
```

#### 4. Cấu Trúc Kết Quả Trả Về
Thủ tục trả về 1 Result Set:
- `MaDieuChuyenMoi`: Mã đợt công tác mới vừa mở.
- `HoTenNhanVien`, `TenCN_Cu`, `TenCN_Moi`.
- `NgayKetThuc_Cu`: Mốc ngày đóng kỳ cũ (`NgayBatDau_Moi - 1 ngày`).
- `NgayBatDau_Moi`: Mốc ngày bắt đầu tại cơ sở mới.
- `ThongBao`: Thông điệp xác nhận thành công.

---

### MÀN HÌNH 2: BÁO CÁO HOA HỒNG PT HẰNG THÁNG (KB4 — RB-REL-14)

#### 1. Luồng Thao Tác (Screen Flow)
1. **Bộ lọc kỳ báo cáo:** Chọn Tháng (1–12) và Năm ($\ge 2020$).
2. **Bộ lọc phạm vi:**
   - Ban Giám đốc: Tùy chọn xem toàn chuỗi (`MaCN = NULL`) hoặc chọn chi nhánh cụ thể.
   - Quản lý chi nhánh: Khóa cố định tại chi nhánh mình phụ trách.
   - Huấn luyện viên: Tự động lọc theo mã cá nhân (`MaHLV = MaNV`).
3. **Xem báo cáo:** Bấm **"Xem Báo Cáo"** $\rightarrow$ Web gọi `dbo.sp_BaoCaoHoaHongThang`.

#### 2. Cấu Trúc 3 Bảng Kết Quả Trả Về
| Result Set | Cột dữ liệu chính | Cách hiển thị trên giao diện |
| :--- | :--- | :--- |
| **1. Tổng hợp theo HLV & Chi nhánh** | `MaHLV`, `HoTenPT`, `MaCN`, `TenChiNhanh`, `SoBuoiHoanThanh`, `TongHoaHong`, `HoaHongTrungBinhBuoi` | Bảng tổng hợp chính. Nếu PT chuyển cơ sở giữa tháng, hiển thị 2 dòng riêng biệt cho từng chi nhánh. |
| **2. Chi tiết ca dạy có điều chuyển** | `MaBuoiTap`, `NgayTap`, `TenGoi`, `MaCN`, `TenChiNhanh`, `SoTienHoaHong`, `ThoiGianGhiNhan` | Bảng chi tiết minh chứng mốc thời gian công tác. |
| **3. Thẻ KPI tổng quan** | `TongBuoiTapToanHeThong`, `TongHoaHongChiTra`, `SoHLVDuocChiTra` | 3 thẻ KPI trên đầu trang dashboard. |

---

### MÀN HÌNH 3: GIÁM SÁT TỶ LỆ LẤP ĐẦY & DOANH THU CHI NHÁNH (KB5 — Bài Toán 3)

#### 1. Luồng Thao Tác (Screen Flow)
1. **Chọn chi nhánh:** Chọn chi nhánh cần giám sát (`MaCN`).
2. **Hai chế độ giám sát:**
   - **Chế độ thời gian thực (Mốc $T$):** Nhập mốc thời gian (hoặc chọn thời điểm hiện tại). Hệ thống lọc log check-in trong cửa sổ 90 phút $[T - 90 \text{ phút}, T]$ theo quy tắc lưu trú 1,5 giờ (`BR-REP01`).
   - **Chế độ theo kỳ:** Chọn khoảng ngày (`TuNgay` đến `DenNgay`) và loại kỳ (`NGAY`, `THANG`, `QUY`, `NAM`).
3. **Thực thi:** Gọi `dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh`.

#### 2. Cấu Trúc Kết Quả Trả Về
- **Thẻ lấp đầy mốc $T$ (nếu có `@MocThoiGian`):**
  - `SoKhachDangTapUocTinh`: Số lượng hội viên có mặt ước tính trong cửa sổ 90 phút.
  - `SucChuaToiDa`: Sức chứa tối đa của cơ sở (mặc định 600 chỗ).
  - `TyLeLapDayUocTinhPhanTram`: Tỷ lệ lấp đầy hiện tại.
  - `TrangThaiCongSuat`: Cảnh báo trực quan (Thấp / Bình thường / Đông đúc / Quá tải).
- **Kết quả 1: Biểu đồ 24 khung giờ:**
  - `KhungGioHienThi` (00:00 - 23:59), `TrungBinhLuotMoiNgay`, `SoKhachCoMatDongThoiUocTinh`, `TyLeLapDayUocTinhPhanTram`. Dùng để vẽ biểu đồ cột tỷ lệ lấp đầy.
- **Kết quả 2: Bảng doanh thu chi nhánh:**
  - `KyBaoCao`, `TongSoHoaDon`, `TongDoanhThu`, `DoanhThuTrungBinhMoiHoaDon` trong cùng phạm vi ngày/chi nhánh.

---

### MÀN HÌNH 4: DASHBOARD SO SÁNH 12 CHI NHÁNH & GÓI BÁN CHẠY 6 THÁNG (KB8)

#### 1. Luồng Thao Tác (Screen Flow)
1. **Chọn mốc chốt:** Chọn ngày chốt báo cáo (mặc định lấy ngày hôm nay). Hệ thống tự động xác định biên 6 tháng trọn vẹn theo tháng dương lịch.
2. **Thực thi:** Gọi `dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang`.
3. **Kết quả hiển thị:**
   - **Bảng 1 (So sánh 12 chi nhánh):** Luôn hiển thị đầy đủ 12 chi nhánh, tổng doanh thu 6 tháng, tỷ trọng đóng góp (%) và xếp hạng doanh thu toàn chuỗi (`XepHangDoanhThu`).
   - **Bảng 2 (Xếp hạng gói dịch vụ):** Danh sách toàn bộ gói tập, `TongSoLuongBan`, `TongDoanhThuGoi`, xếp hạng theo số lượng (`XepHangSoLuongBan`), xếp hạng theo doanh thu (`XepHangDoanhThu`), và gắn huy hiệu TOP 1 bán chạy nhất / doanh thu cao nhất.

---

## 5. Hợp Đồng API Đề Xuất Cho Tầng Backend Web

| Phương thức | Tuyến đường API (Endpoint) | Thủ tục SQL tương ứng | Chức năng chính |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/nhan-su/dieu-chuyen` | `dbo.sp_DieuChuyenNhanSu` | Thực hiện điều chuyển nhân sự giữa 2 chi nhánh |
| `GET` | `/api/bao-cao/hoa-hong-thang` | `dbo.sp_BaoCaoHoaHongThang` | Lấy dữ liệu tổng hợp hoa hồng theo PT và chi nhánh |
| `GET` | `/api/chi-nhanh/lap-day-doanh-thu` | `dbo.sp_BaoCaoLapDayVaDoanhThuChiNhanh` | Giám sát lấp đầy (cửa sổ 90 phút) và doanh thu cơ sở |
| `GET` | `/api/bao-cao/so-sanh-12-chi-nhanh` | `dbo.sp_BaoCaoDoanhThu12ChiNhanh6Thang` | Dashboard so sánh 12 chi nhánh và xếp hạng gói 6 tháng |
| `GET` | `/api/bao-cao/doanh-thu-chung` | `dbo.sp_BaoCaoDoanhThu` | Báo cáo doanh thu tài chính phân bổ (Task 6) |

---

## 6. Bảng Mã Lỗi và Hướng Dẫn Xử Lý Trên Giao Diện

Thủ tục SQL ném lỗi qua lệnh `THROW` kèm mã số $> 50000$ và thông điệp tiếng Việt. Giao diện Web hiển thị câu thông báo lỗi cho người dùng và xử lý tương ứng trên Form:

| Mã số SQL | Mã nghiệp vụ | Khi nào kích hoạt | Cách xử lý trên giao diện Form Web |
| :---: | :---: | :--- | :--- |
| `54000` | Tham số | Thiếu tham số điều chuyển bắt buộc | Đánh dấu đỏ các trường nhập còn thiếu |
| `54001` | `E4-01` | Mốc ngày bắt đầu mới bị chồng lấn với đợt trước | Yêu cầu chọn ngày bắt đầu lớn hơn ngày công tác cũ |
| `54002` | `E4-02` | Ngày kết thúc điều chuyển nhỏ hơn ngày bắt đầu | Báo lỗi logic ngày tháng |
| `54004` | `E4-04` | Người duyệt không đủ thẩm quyền (không phải GĐ/Quản lý) | Báo lỗi phân quyền, vô hiệu nút phê duyệt |
| `54007` | `E4-05` | Tồn tại lịch PT sắp tới bị xung đột chi nhánh (`RB-REL-03`) | **Hiện modal cảnh báo:** Yêu cầu chuyển ca hoặc hủy lịch hẹn PT trước khi điều chuyển |
| `54008` | Nghiệp vụ | Người phê duyệt trùng với nhân sự cần điều chuyển | Báo lỗi tự phê duyệt |
| `54010` | Tham số | Tháng không hợp lệ (ngoài khoảng 1–12) | Giới hạn `select box` tháng từ 1 đến 12 |
| `55001` | `E5-01` | Chi nhánh chưa cấu hình sức chứa tối đa ($\le 0$) | Thông báo liên hệ quản trị cấu hình sức chứa cơ sở |
| `55002` | `E5-02` | Không có dữ liệu check-in hoặc doanh thu trong kỳ | Hiển thị thông báo rỗng dạng cảnh báo vàng |
| `57003` | `BR-REP02` | Nhân sự không có quyền xem báo cáo doanh thu | Chặn hiển thị menu báo cáo, chuyển hướng trang chủ |
| `57004` | `BR-REP02` | Quản lý cố ý xem báo cáo toàn chuỗi | Khóa cứng lựa chọn chi nhánh theo `MaCN_HienTai` |
| `57005` | `BR-REP02` | Quản lý cố ý xem báo cáo của cơ sở khác | Khóa cứng lựa chọn chi nhánh theo `MaCN_HienTai` |
| `58001` | `E8-01` | Không có hóa đơn nào trong 6 tháng gần nhất | Hiển thị thông báo dữ liệu 6 tháng trống |

---

## 7. Dữ Liệu Thử Nghiệm Chuẩn Trên `FitLife_Task5_Chung`

Khi chạy thử nghiệm hoặc demo trên web, sử dụng các mã tài khoản có sẵn trong bộ dữ liệu seed chuẩn:
- **Tài khoản Ban Giám đốc:** `MaNV = 1` (xem toàn bộ 12 chi nhánh).
- **Tài khoản Quản lý CN1 (Quận 1):** `MaNV = 2` (`MaCN_HienTai = 1`).
- **Tài khoản Quản lý CN2 (Quận 7):** `MaNV = 3` (`MaCN_HienTai = 2`).
- **Huấn luyện viên PT thử nghiệm điều chuyển:** `MaNV = 77704` (Võ Văn Thắng), chức vụ HLV.
- **Chi nhánh thử nghiệm:** `MaCN = 1` (FitLife Quận 1) và `MaCN = 2` (FitLife Quận 7).
- **Ca demo liên hoàn:**
  1. Vào màn hình điều chuyển: Thử điều chuyển PT `77704` khi đang có lịch dạy $\rightarrow$ Web chặn lỗi `54007` (`RB-REL-03`).
  2. Xử lý lịch $\rightarrow$ Thực hiện điều chuyển thành công sang CN2 từ ngày 15/10/2026.
  3. Vào màn hình hoa hồng tháng $\rightarrow$ Xác nhận hoa hồng tách rạch ròi 2 phần cơ sở theo đúng ngày dạy.
  4. Vào màn hình giám sát lấp đầy CN1 $\rightarrow$ Kiểm tra cửa sổ 90 phút và biểu đồ 24 khung giờ.
  5. Vào màn hình dashboard 6 tháng $\rightarrow$ Đối soát doanh thu 12 chi nhánh và gói bán chạy nhất.

---

## 8. Trạng Thái Hoàn Thành & Đóng Gói
- Toàn bộ các file T-SQL và kịch bản benchmark liên quan đã được hoàn thiện tại:
  - Thủ tục điều chuyển: [sp-dieu-chuyen-nhan-su.sql](sp-dieu-chuyen-nhan-su.sql)
  - Thủ tục hoa hồng tháng: [sp-bao-cao-hoa-hong-thang.sql](sp-bao-cao-hoa-hong-thang.sql)
  - Thủ tục lấp đầy & doanh thu: [sp-bao-cao-lap-day-va-doanh-thu-chi-nhanh.sql](sp-bao-cao-lap-day-va-doanh-thu-chi-nhanh.sql)
  - Thủ tục so sánh 12 chi nhánh 6 tháng: [sp-bao-cao-doanh-thu-12-chi-nhanh-6-thang.sql](sp-bao-cao-doanh-thu-12-chi-nhanh-6-thang.sql)
  - Thủ tục báo cáo doanh thu tài chính: [sp-bao-cao-doanh-thu.sql](sp-bao-cao-doanh-thu.sql)
  - Tổng kết kỹ thuật: [tong-ket-trien-khai-phan-he-4.md](../06-benchmark/tong-ket-trien-khai-phan-he-4.md)
- Kiểm tra định dạng `git diff --check` đã xác nhận toàn bộ file sạch sẽ, sẵn sàng cho buổi demo Task 8.
