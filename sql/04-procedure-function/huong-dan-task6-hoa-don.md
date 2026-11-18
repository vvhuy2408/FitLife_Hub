# Task 6 — Thanh toán hóa đơn (Quyên)

Thủ tục thanh toán gói, vé Spa lẻ và bán lẻ sản phẩm, dùng chung phần voucher và Loyalty. Mọi bước ghi nằm trong một transaction; lỗi ở bất kỳ bước nào thì rollback toàn bộ.

## Thứ tự cài

Trên CSDL đã chạy [Final.sql](../01-schema/Final.sql):

1. [sp-tao-dang-ky-goi-hoi-vien.sql](sp-tao-dang-ky-goi-hoi-vien.sql) và [trg-giu-quyen-loi-goi-hoi-vien.sql](../05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql) (Huy).
2. [sp-thanh-toan-chung-hoa-don.sql](sp-thanh-toan-chung-hoa-don.sql): kiểu bảng đầu vào và ba thủ tục dùng chung.
3. [sp-thanh-toan-ban-le-hoa-don.sql](sp-thanh-toan-ban-le-hoa-don.sql): `sp_LapHoaDonBanLe`.
4. [sp-thanh-toan-goi-hoa-don.sql](sp-thanh-toan-goi-hoa-don.sql): `sp_LapHoaDonGoi`.
5. [sp-xet-hang-loyalty.sql](sp-xet-hang-loyalty.sql): `sp_XetHangLoyalty` (Task 7, độc lập với các file trên, chỉ cần Final.sql).
6. [task7-tra-cuu-ban-goi.sql](task7-tra-cuu-ban-goi.sql): 5 thủ tục chỉ đọc cho màn bán gói (Task 7, phục vụ web Task 8). Mô tả màn hình ở [huong-dan-task7-ban-goi.md](huong-dan-task7-ban-goi.md).

Cần SQL Server 2022 trở lên, compatibility level 160 trở lên (thủ tục của Huy dùng `GENERATE_SERIES`).

## Các đối tượng

| Đối tượng | Việc làm | Mã nghiệp vụ |
| --- | --- | --- |
| `DS_SAN_PHAM_BAN`, `DS_GOI_BAN` | Kiểu bảng truyền danh sách dòng (mã, số lượng) | — |
| `sp_KiemTraNguoiLapHoaDon` | Đúng chức vụ, đã vào làm, công tác tại chi nhánh vào ngày lập (UTC+7) | BR-BILL02, RB-REL-12 |
| `sp_KiemTraVoucherHoaDon` | Voucher đúng chủ, không trước lúc đổi, còn hạn, chưa dùng; trả `GiamGia` không vượt tổng tiền | BR-LOY09, BR-BILL07, RB-REL-08, RB-ATT-02 |
| `sp_GhiLoyaltyHoaDon` | Cộng điểm (`ThanhTien / 1.000`, làm tròn xuống), ghi lịch sử, cộng chi tiêu tháng | BR-LOY02, BR-LOY10 |
| `sp_LapHoaDonBanLe` | Hóa đơn sản phẩm tại quầy: gom dòng, khóa và kiểm tra tồn, trừ tồn một lần | BR-BILL01–04, BR-INV02, RB-REL-06 |
| `sp_LapHoaDonGoi` | Hóa đơn Trọn gói/PT hoặc vé Spa; gọi `sp_TaoDangKyGoi` của Huy | BR-BILL01–05, BR-BILL08, RB-REL-11 |
| `sp_XetHangLoyalty` | Xét hạng toàn bộ tài khoản theo chi tiêu tháng hiện tại (UTC+7) và 11 tháng trước; chỉ ghi lịch sử khi hạng đổi; job 00:00 gọi thủ tục này (CN21) | BR-LOY04, BR-LOY05 |

Ba thủ tục dùng chung chỉ gọi từ bên trong transaction của hai thủ tục thanh toán.

## Cách gọi

```sql
-- Bán lẻ: nhân viên bán hàng lập; @MaHV NULL là khách vãng lai (không tích điểm, không dùng voucher).
DECLARE @DS dbo.DS_SAN_PHAM_BAN, @MaHD INT;
INSERT @DS (MaSP, SoLuong) VALUES (3, 2), (5, 1);
EXEC dbo.sp_LapHoaDonBanLe
    @MaCN = 1, @MaNV = 55, @PhuongThucTT = N'TienMat',
    @DanhSachSP = @DS, @MaHV = 8, @MaDoi = NULL,
    @MaHD = @MaHD OUTPUT;

-- Gói tại quầy: lễ tân lập. Vé Spa dùng cùng thủ tục, một dòng, số lượng 1.
DECLARE @DG dbo.DS_GOI_BAN, @MaHDGoi INT, @SoDK INT;
INSERT @DG (MaGoi, SoLuong) VALUES (1, 1);
EXEC dbo.sp_LapHoaDonGoi
    @MaHV = 8, @KenhBan = N'TaiQuay', @PhuongThucTT = N'The',
    @DanhSachGoi = @DG, @MaCN = 1, @MaNV = 49,
    @MaHD = @MaHDGoi OUTPUT, @SoDangKyTao = @SoDK OUTPUT;

-- Gia hạn Online: không có nhân viên, chỉ The/VNPay, chi nhánh lấy theo hội viên.
-- EXEC dbo.sp_LapHoaDonGoi @MaHV = 8, @KenhBan = N'Online', @PhuongThucTT = N'VNPay',
--      @DanhSachGoi = @DG, @MaDKGiaHan = <mã đăng ký cũ>, ...
```

- Thời điểm lập lấy giờ UTC của SQL Server. `@NgayLapUTC` chỉ truyền khi kiểm thử hoặc nạp lại dữ liệu ở một mốc cố định.
- Dòng trùng mã trong danh sách được gom thành một dòng chi tiết trước khi kiểm tra.
- Đơn giá lấy từ `SAN_PHAM.GiaBan` và `GOI_DICH_VU.GiaTien` tại lúc lập.
- Thanh toán không xét lại hạng; hạng do job hằng đêm xử lý.

## Quyền gọi

Theo báo cáo mục 1.8 (phân quyền vai trò), BR-BILL02, BR-STAFF01, BR-REP02 và đặc tả mục 1.5.4.1. Bảng này là quy định cho API; script tạo role và `GRANT` làm trong đợt 23–26/11.

| Thủ tục | Lễ tân | NV bán hàng | Quản lý CN | Ban giám đốc | Hội viên | Job | Phạm vi | Căn cứ |
| --- | :---: | :---: | :---: | :---: | :---: | :---: | --- | --- |
| `sp_LapHoaDonGoi` | ✓ | | | | ✓ | | Lễ tân: `TaiQuay`, chi nhánh và `MaNV` của chính mình. Hội viên: chỉ `Online` gia hạn, `MaHV` của chính mình | BR-BILL02, BR-BILL03, mục 1.8 |
| `sp_LapHoaDonBanLe` | | ✓ | | | | | Chi nhánh và `MaNV` của chính mình | BR-BILL02, mục 1.8 |
| `sp_XetHangLoyalty` | | | | | | ✓ | Job 00:00; quản trị CSDL gọi tay khi chạy bù | CN21 |
| `sp_TimHoiVienBanGoi` | ✓ | | | | | | Toàn chuỗi, vì hội viên mua/gia hạn được ở chi nhánh khác | Mục 1.8 (lễ tân tra cứu thẻ hội viên) |
| `sp_DanhSachGoiBan` | ✓ | | | | ✓ | | Toàn bộ danh mục gói | Mục 1.8 |
| `sp_VoucherDungDuoc` | ✓ | | | | ✓ | | Lễ tân: hội viên đang thanh toán. Hội viên: của chính mình | BR-LOY09 |
| `sp_DangKyCoTheGiaHan` | ✓ | | | | ✓ | | Lễ tân: hội viên đang thanh toán. Hội viên: của chính mình | Mục 1.8 (lễ tân xử lý gia hạn), BR-BILL02 |
| `sp_XemHoaDon` | ✓ | ✓ | ✓ | ✓ | ✓ | | Lễ tân, NV bán hàng, quản lý: hóa đơn chi nhánh mình. Ban giám đốc: mọi chi nhánh. Hội viên: hóa đơn của chính mình | BR-STAFF01, BR-REP02, CN12 |
| `sp_KiemTraNguoiLapHoaDon`, `sp_KiemTraVoucherHoaDon`, `sp_GhiLoyaltyHoaDon` | | | | | | | Nội bộ, không cấp quyền gọi trực tiếp; chỉ chạy qua thủ tục thanh toán | — |

- `MaCN`, `MaNV`, `MaHV` lấy từ phiên đăng nhập ở API, không nhận từ form. Thủ tục thanh toán đã kiểm tra lễ tân/nhân viên bán hàng đúng chức vụ và đang công tác tại chi nhánh (57003, 57004).
- Quản lý chi nhánh và ban giám đốc chỉ xem, không lập hóa đơn (BR-BILL02).
- Giới hạn "chi nhánh mình" và "của chính mình" hiện kiểm tra ở API. Khi làm script quyền, cân nhắc thủ tục bọc theo danh tính đăng nhập như phần PT của Vỹ.
- Không vai trò nào được ghi trực tiếp các bảng `HOA_DON`, `CHI_TIET_HOA_DON`, `TON_KHO`, `TAI_KHOAN_LOYALTY`, `LICH_SU_TICH_DIEM`, `CHI_TIEU_THANG_HOI_VIEN`, `LICH_SU_THAY_DOI_HANG`.

## Mã lỗi

| Mã | Ý nghĩa |
| --- | --- |
| 57001, 57003, 57004 | Thiếu nhân viên tại quầy; sai chức vụ hoặc chưa vào làm; không công tác tại chi nhánh |
| 57010–57016 | Voucher: ngoài transaction, khách vãng lai, không tồn tại, sai chủ, lập trước lúc đổi, hết hạn, đã dùng |
| 57020–57022 | Loyalty: ngoài transaction, không thấy hóa đơn, hội viên chưa có tài khoản |
| 57101–57108 | Bán lẻ: phương thức sai, danh sách rỗng, dòng sai, chi nhánh/hội viên/sản phẩm không tồn tại, thiếu tồn, trừ tồn lệch |
| 57201–57216 | Gói: phương thức/kênh sai, thiếu hội viên, danh sách sai, sai quy tắc Online/tại quầy, trộn loại, vé Spa sai, số đăng ký lệch |
| 526xx | Lỗi từ `sp_TaoDangKyGoi` của Huy, báo lại nguyên vẹn |
| 57301–57303 | Xét hạng: bảng ngưỡng hở/chồng, đang có lượt xét hạng khác chạy, tài khoản không xác định được hạng |

## Kiểm thử

[kb3-thu-thanh-toan.sql](../06-benchmark/kb3-thu-thanh-toan.sql) chạy 23 tình huống trên dữ liệu Task 5 tại mốc 10:00 ngày 15/11/2026 (UTC+7):

- Thành công: bán lẻ cho hội viên, gom dòng, khách vãng lai, voucher hợp lệ, Trọn gói, 2 gói PT, Trọn gói có voucher, vé Spa, hóa đơn 0 điểm (voucher giảm hết tiền).
- Từ chối: thiếu tồn (cả khi gom dòng), voucher sai chủ/hết hạn/đã dùng, khách vãng lai dùng voucher, nhân viên sai chi nhánh hoặc sai vai trò, phương thức sai, trộn loại, vé Spa số lượng 2, gói thiếu hội viên.
- Hủy toàn bộ: hóa đơn Online mua mới bị `sp_TaoDangKyGoi` từ chối sau khi đã ghi hóa đơn; kiểm tra không còn dòng nào được giữ.

Ca thành công chạy trong transaction rồi rollback. Ca bị từ chối so "dấu vết" (số hóa đơn, chi tiết, đăng ký, lịch sử điểm, tổng tồn, tổng điểm, chi tiêu tháng) trước và sau. Script tạo tạm một gói vé Spa và xóa ở cuối.

**Trạng thái:** đã chạy ngày 15/11/2026 trên CSDL `FitLife_Task5_Chung` (dựng bằng `scripts/nap-task5-chung.ps1`), đạt 23/23 tình huống. Chờ Mỹ review.

### Xét hạng Loyalty (Task 7)

```sql
DECLARE @Xet INT, @Len INT, @Xuong INT;
EXEC dbo.sp_XetHangLoyalty
    @SoTaiKhoanXet = @Xet OUTPUT, @SoLenHang = @Len OUTPUT, @SoXuongHang = @Xuong OUTPUT;
-- Kiểm thử hoặc chạy bù một đêm cụ thể: thêm @NgayChayUTC = '2026-11-19T17:00:00' (00:00 VN 20/11).
```

- Cửa sổ xét là tháng chứa ngày chạy theo giờ Việt Nam và 11 tháng trước, đọc `CHI_TIEU_THANG_HOI_VIEN`, không quét hóa đơn.
- Chạy lại cùng đêm không đổi hạng và không thêm lịch sử. `sp_getapplock` chặn hai lượt xét hạng chạy cùng lúc.
- [kb3-thu-xet-hang.sql](../06-benchmark/kb3-thu-xet-hang.sql) chạy 9 ca: lên hạng, xuống hạng do tháng cũ rời cửa sổ, giữ hạng ở đúng ngưỡng 5.000.000 và tháng đầu cửa sổ, sát dưới ngưỡng, đúng ngưỡng 15.000.000, không có chi tiêu, lịch sử ghi đúng, chạy lại cùng đêm, bảng ngưỡng bị hở. Mọi ca rollback, không để lại dữ liệu.
- **Trạng thái:** đã chạy ngày 19/11/2026 trên CSDL `FitLife_Task5_Chung`, đạt 9/9 tình huống. Chờ Mỹ review.

## Giới hạn và việc còn mở

- **Dòng cộng 0 điểm:** đã sửa `CK_LICH_SU_TICH_DIEM_SoDiem` trong `tables-hoa-don.sql` và `Final.sql` theo RB-ATT-15 (cộng `>= 0`, trừ `> 0`). Mỗi hóa đơn gắn hội viên luôn có một dòng `CongDiem`, kể cả 0 điểm. CSDL đã tạo từ bản cũ cần đổi lại CHECK này trước khi cài thủ tục.
- **Giá trị voucher:** lấy `DOI_VOUCHER.GiaTriGiam`, giá trị đã chốt lúc đổi (BR-LOY08). Sửa `UU_DAI_VOUCHER.GiaTriGiam` sau đó không ảnh hưởng voucher đã đổi. Thủ tục đổi voucher phải chép `GiaTriGiam` của ưu đãi vào lượt đổi. CSDL đã tạo từ bản cũ cần thêm cột trước khi cài lại thủ tục:

  ```sql
  ALTER TABLE dbo.DOI_VOUCHER ADD GiaTriGiam DECIMAL(18,0) NULL;
  GO
  UPDATE dv SET GiaTriGiam = u.GiaTriGiam
  FROM dbo.DOI_VOUCHER dv JOIN dbo.UU_DAI_VOUCHER u ON u.MaUuDai = dv.MaUuDai;
  ALTER TABLE dbo.DOI_VOUCHER ALTER COLUMN GiaTriGiam DECIMAL(18,0) NOT NULL;
  ALTER TABLE dbo.DOI_VOUCHER ADD CONSTRAINT CK_DOI_VOUCHER_GiaTriGiam CHECK (GiaTriGiam > 0);
  ```
- **Chức vụ:** kiểm tra theo `NHAN_SU.MaChucVu` hiện tại; schema chưa lưu lịch sử đổi chức vụ.
- **Transaction của bên gọi:** nếu bên gọi đã mở transaction, lỗi trong thủ tục rollback cả transaction đó.
- **Chưa làm:** trigger bảo vệ đường ghi ngoài thủ tục (RB-REL-11, RB-REL-12), chặn sửa trực tiếp `DiemHienTai`, thủ tục đổi voucher `sp_DoiVoucherLoyalty`, cài job SQL Server Agent gọi `sp_XetHangLoyalty` lúc 00:00, thử đồng thời và đo thời gian KB3.
