# Task 7 — Màn bán gói cho web demo Task 8 (Quyên → Mỹ)

Mô tả màn hình bán gói để dựng web demo. Mọi thao tác gọi thủ tục SQL có sẵn; web không tự INSERT/UPDATE bảng.

- Ghi hóa đơn: `dbo.sp_LapHoaDonGoi` ([sp-thanh-toan-goi-hoa-don.sql](sp-thanh-toan-goi-hoa-don.sql)).
- Đọc dữ liệu cho màn hình: 6 thủ tục trong [task7-tra-cuu-ban-goi.sql](task7-tra-cuu-ban-goi.sql) (`sp_HoaDonCuaHoiVien` thêm ở SCRUM-90).
- Cài trên CSDL đã có Final.sql, dữ liệu Task 5 và các file thanh toán theo [huong-dan-task6-hoa-don.md](huong-dan-task6-hoa-don.md), sau đó chạy `task7-tra-cuu-ban-goi.sql`.

## 1. Vai trò và thao tác

| Vai trò | Thao tác | Kênh |
| --- | --- | --- |
| Lễ tân | Bán gói mới (Trọn gói, PT), bán vé Spa lẻ, gia hạn gói cho hội viên tại quầy | `TaiQuay` |
| Hội viên | Tự gia hạn gói đang có trên app | `Online` |

- Lễ tân: chi nhánh (`MaCN`) và người lập (`MaNV`) lấy từ tài khoản đang đăng nhập, **không cho nhập trên form**.
- Hội viên: `MaHV` lấy từ tài khoản đăng nhập; `MaNV` để trống; chi nhánh để trống (thủ tục tự lấy chi nhánh đăng ký của hội viên).
- Online **chỉ gia hạn**, không mua mới, và chỉ thanh toán Thẻ hoặc VNPay.

## 2. Luồng màn hình lễ tân

1. **Tìm hội viên.** Ô tìm theo SĐT, CCCD hoặc tên → `EXEC dbo.sp_TimHoiVienBanGoi @TuKhoa`.
   Hiện: họ tên, SĐT, chi nhánh đăng ký, thẻ đang hoạt động (có/không), hạng, điểm. Chọn một hội viên.
2. **Chọn loại giao dịch:** Mua mới / Gia hạn / Vé Spa lẻ.
3. **Gia hạn:** hiện danh sách `EXEC dbo.sp_DangKyCoTheGiaHan @MaHV` (gói, ngày bắt đầu, ngày hết hạn, số buổi còn lại, còn hiệu lực, `ChuaBatDau`), gồm cả Trọn gói đã mua trước chưa bắt đầu. Web hiện một dòng Trọn gói: gói có `NgayHetHan` xa nhất nếu còn hiệu lực, nếu không thì gói hết hạn gần nhất; khi gia hạn gửi `MaDKGiaHan` là đăng ký đã bắt đầu có hạn xa nhất. Gói PT hiện từng dòng, ẩn PT hết buổi nếu còn PT cùng chi nhánh.
4. **Chọn gói.** `EXEC dbo.sp_DanhSachGoiBan @LoaiGoi` (để trống = tất cả). Hiện tên, loại, thời hạn tháng hoặc số buổi PT, giá.
   - Mua mới: chọn một hoặc nhiều gói Trọn gói/PT, mỗi gói có số lượng.
   - Gia hạn: đúng **1 gói, số lượng 1, cùng loại** với đăng ký đã chọn (Trọn gói ↔ Trọn gói, PT ↔ PT).
   - Vé Spa lẻ: đúng **1 vé, số lượng 1**, không chung hóa đơn với gói tập.
5. **Voucher (không bắt buộc).** `EXEC dbo.sp_VoucherDungDuoc @MaHV` → danh sách voucher còn dùng được (tên ưu đãi, giá trị giảm, hạn dùng). Chọn tối đa một → `MaDoi`.
6. **Phương thức thanh toán:** Tiền mặt / Thẻ / VNPay (`TienMat` / `The` / `VNPay`).
7. **Tạm tính trên form** (chỉ để hiển thị): tổng = Σ số lượng × giá; giảm = min(giá trị voucher, tổng); phải trả = tổng − giảm. Số chính thức lấy từ hóa đơn sau khi lưu.
8. **Thanh toán** → gọi `sp_LapHoaDonGoi` (mục 4). Thành công → `EXEC dbo.sp_XemHoaDon @MaHD` để hiện kết quả (mục 5). Lỗi → hiện thông báo (mục 6), giữ nguyên form.

Màn gia hạn của hội viên dùng các bước 3–8 với `MaHV` của chính hội viên, kênh `Online`, phương thức chỉ Thẻ/VNPay.

## 3. Trường nhập

| Trường | Tham số | Bắt buộc | Ghi chú |
| --- | --- | --- | --- |
| Hội viên | `@MaHV` | Có | Từ bước tìm (lễ tân) hoặc tài khoản đăng nhập (hội viên) |
| Kênh bán | `@KenhBan` | Có | `TaiQuay` cho lễ tân, `Online` cho hội viên; web tự gán |
| Phương thức | `@PhuongThucTT` | Có | Online không có `TienMat` |
| Danh sách gói | `@DanhSachGoi` | Có | Kiểu bảng `dbo.DS_GOI_BAN (MaGoi, SoLuong)` |
| Chi nhánh | `@MaCN` | Tại quầy | Từ phiên đăng nhập lễ tân; Online để NULL |
| Người lập | `@MaNV` | Tại quầy | Từ phiên đăng nhập lễ tân; Online phải NULL |
| Voucher | `@MaDoi` | Không | Từ `sp_VoucherDungDuoc` |
| Đăng ký gia hạn | `@MaDKGiaHan` | Gia hạn | NULL khi mua mới; bắt buộc khi Online |

## 4. Gọi thủ tục lập hóa đơn

```sql
DECLARE @DG dbo.DS_GOI_BAN, @MaHD INT, @SoDK INT;
INSERT @DG (MaGoi, SoLuong) VALUES (1, 1);
EXEC dbo.sp_LapHoaDonGoi
    @MaHV = 8, @KenhBan = N'TaiQuay', @PhuongThucTT = N'The',
    @DanhSachGoi = @DG, @MaCN = 1, @MaNV = 49,
    @MaDoi = NULL, @MaDKGiaHan = NULL,
    @MaHD = @MaHD OUTPUT, @SoDangKyTao = @SoDK OUTPUT;
```

Node.js (`mssql`), truyền danh sách gói bằng table-valued parameter:

```js
const goi = new sql.Table('dbo.DS_GOI_BAN');
goi.columns.add('MaGoi', sql.Int);
goi.columns.add('SoLuong', sql.Int);
goi.rows.add(1, 1);

const r = await pool.request()
  .input('MaHV', sql.Int, maHV)
  .input('KenhBan', sql.NVarChar(20), 'TaiQuay')
  .input('PhuongThucTT', sql.NVarChar(20), 'The')
  .input('DanhSachGoi', goi)
  .input('MaCN', sql.Int, phien.maCN)
  .input('MaNV', sql.Int, phien.maNV)
  .input('MaDoi', sql.Int, maDoi ?? null)
  .input('MaDKGiaHan', sql.Int, maDKGiaHan ?? null)
  .output('MaHD', sql.Int)
  .output('SoDangKyTao', sql.Int)
  .execute('dbo.sp_LapHoaDonGoi');
// r.output.MaHD, r.output.SoDangKyTao
```

Mọi bước (hóa đơn, chi tiết, đăng ký gói, voucher, điểm, chi tiêu tháng) nằm trong một transaction của thủ tục. Lỗi thì không có gì được ghi; web chỉ cần báo lỗi và cho thử lại.

## 5. Kết quả hiển thị sau khi thanh toán

`EXEC dbo.sp_XemHoaDon @MaHD` trả 3 bảng:

| Bảng | Cột chính | Hiển thị |
| --- | --- | --- |
| 1. Đầu hóa đơn | `MaHD`, `NgayLapVN`, `HoiVien`, `TenCN`, `NguoiLap`, `KenhBan`, `PhuongThucTT`, `TongTien`, `GiamGia`, `ThanhTien`, `MaDoi`, `TenVoucher`, `GiaTriVoucher`, `DiemCong` | Thông tin hóa đơn, số tiền, voucher đã dùng (`GiamGia` có thể nhỏ hơn `GiaTriVoucher` khi voucher lớn hơn tiền hàng), điểm được cộng |
| 2. Dòng hóa đơn | `TenHang`, `SoLuong`, `DonGia`, `ThanhTienDong` | Bảng các gói đã mua |
| 3. Đăng ký tạo ra | `MaDK`, `TenGoi`, `NgayBatDau`, `NgayHetHan`, `SoBuoiTong` | Gói có hiệu lực từ ngày nào; vé Spa không có dòng |

Hạng hội viên **không đổi ngay** sau thanh toán; job 00:00 xét hạng. Màn hình không nên hiện "đã lên hạng".

Hóa đơn gần đây của hội viên (SCRUM-90): `EXEC dbo.sp_HoaDonCuaHoiVien @MaHV, @MaCN, @SoDong` trả `MaHD`, `NgayLapVN`, `MaCN`, `TenCN`, `KenhBan`, `PhuongThucTT`, `TongTien`, `GiamGia`, `ThanhTien`, `MaDoi`, `TenVoucher`, `SoDangKy`, mới nhất trước. Lễ tân truyền chi nhánh trong phiên; `@MaCN = NULL` lấy mọi chi nhánh. `@SoDong` 1–50 (lỗi 59411).

## 6. Lỗi

Thủ tục báo lỗi bằng `THROW` với mã và câu tiếng Việt. Web hiện nguyên câu `message`, có thể kèm mã. Các lỗi người dùng hay gặp:

| Mã | Khi nào | Cách xử lý trên form |
| --- | --- | --- |
| 59003, 59004 | Tài khoản đăng nhập không phải lễ tân hoặc không công tác ở chi nhánh | Báo lỗi phân quyền |
| 59013–59016 | Voucher sai chủ, chưa tới lúc dùng, hết hạn, đã dùng | Bỏ chọn voucher, tải lại danh sách voucher |
| 59201, 59207 | Phương thức sai; Online chọn tiền mặt | Chặn sẵn trên form |
| 59204, 59205 | Chưa chọn gói hoặc số lượng ≤ 0 | Chặn sẵn trên form |
| 59214, 59215 | Trộn vé Spa với gói tập; vé Spa số lượng khác 1 | Chặn sẵn trên form |
| 52606 | Online mà không chọn đăng ký gia hạn | Bắt chọn đăng ký |
| 52607 | Online nhưng hội viên không có thẻ hoạt động | Báo liên hệ quầy |
| 52608, 52609 | Gia hạn nhiều gói, khác loại, đăng ký chưa bắt đầu hoặc đã hủy | Lọc danh sách gói theo loại của đăng ký |
| 52610 | Gia hạn một Trọn gói đã hết hạn trong khi hội viên còn Trọn gói khác hiệu lực (mua mới không bị chặn, bắt đầu từ hôm nay; web cảnh báo dùng Gia hạn) | Gợi ý chọn đăng ký còn hiệu lực để gia hạn |
| 59401, 59402 | Từ khóa tìm quá ngắn; hóa đơn không tồn tại | Báo lỗi |

Danh sách đầy đủ ở mục "Mã lỗi" của [huong-dan-task6-hoa-don.md](huong-dan-task6-hoa-don.md).

## 7. Dữ liệu thử trên `FitLife_Task5_Chung`

- Lễ tân chi nhánh 1: `MaCN = 1`, `MaNV = 49`.
- Hội viên mẫu: tìm theo SĐT `0919300001` (HV_A), `0919300002` (HV_B).
- Ca demo chung với Huy: mua Trọn gói tại quầy → `sp_XemHoaDon` lấy `MaDK` → check-in ở màn của Huy.

**Trạng thái:** đã chạy ngày 19/11/2026 trên `FitLife_Task5_Chung`: cả 5 thủ tục đọc trả đúng dữ liệu; lập hóa đơn gói PT cho HV_A (lễ tân 49, chi nhánh 1) rồi `sp_XemHoaDon` trả đủ 3 bảng (1.000.000đ, 1.000 điểm, 1 đăng ký PT 12 buổi), sau đó rollback.
