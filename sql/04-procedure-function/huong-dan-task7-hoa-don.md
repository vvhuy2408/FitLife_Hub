# Task 7 — Chức năng bổ sung, quyền và job phân hệ Hóa đơn, Kho, Loyalty (Quyên, SCRUM-82)

Bàn giao CN02, CN03, CN11, CN12, CN13, CN15, CN17, CN21, job xét hạng 00:00 và quyền SQL của phân hệ. Mọi thao tác ghi nằm trong một transaction của thủ tục; lỗi ở bất kỳ bước nào thì rollback toàn bộ.

**Trạng thái (22/11/2026):** đã chạy [test-task7-hoa-don.ps1](../../scripts/test-task7-hoa-don.ps1) trên máy Quyên: **đạt 76/76 kiểm tra**, SQL Server 17.0.1000.7 (2025), compatibility 160, collation `Vietnamese_CI_AS`, CSDL GUID cô lập đã xóa sau chạy. [Log lượt chạy](../06-benchmark/ket-qua-task7-hoa-don.txt). Cùng ngày, trên `FitLife_Task5_Chung` dựng lại từ đầu: `kb3-thu-thanh-toan.sql` đạt 23/23, `kb3-thu-xet-hang.sql` đạt 9/9, job CN21 cài lịch 00:00 và chạy thử bằng `sp_start_job` thành công.

## 1. Chức năng và đối tượng SQL

| CN | Việc | Đối tượng | File | Trạng thái |
| --- | --- | --- | --- | --- |
| CN02 | Bán/gia hạn gói tại quầy, vé Spa lẻ | `sp_LapHoaDonGoi` (`TaiQuay`) | [sp-thanh-toan-goi-hoa-don.sql](sp-thanh-toan-goi-hoa-don.sql) | Có từ Task 6; Task 7 thêm thủ tục bọc theo danh tính |
| CN03 | Hội viên gia hạn online | `sp_LapHoaDonGoi` (`Online`) | như trên | Có từ Task 6; Task 7 thêm thủ tục bọc |
| CN11 | Bán lẻ | `sp_LapHoaDonBanLe` | [sp-thanh-toan-ban-le-hoa-don.sql](sp-thanh-toan-ban-le-hoa-don.sql) | Có từ Task 6 |
| CN11 | Tra cứu tồn kho | `sp_TraCuuTonKho` | [task7-kho-loyalty.sql](task7-kho-loyalty.sql) | Mới |
| CN12 | Tra cứu điểm, hạng, chi tiêu, lịch sử | `sp_TraCuuLoyaltyHoiVien` | task7-kho-loyalty.sql | Mới |
| CN13 | Đổi điểm lấy voucher | `sp_DanhSachUuDaiDoiDuoc`, `sp_DoiDiemLayVoucher` | task7-kho-loyalty.sql | Mới |
| CN15 | Báo cáo tồn kho | `sp_BaoCaoTonKho` | task7-kho-loyalty.sql | Mới |
| CN17 | Nhập kho, điều chỉnh tồn | `sp_LapPhieuKho`, kiểu `DS_DONG_PHIEU_KHO` | task7-kho-loyalty.sql | Mới |
| CN21 | Xét hạng hằng đêm | `sp_XetHangLoyalty` | [sp-xet-hang-loyalty.sql](sp-xet-hang-loyalty.sql) | Có từ Task 7 đợt đầu |
| CN21 | Job 00:00 giờ Việt Nam | SQL Server Agent job | [job-xet-hang-loyalty.sql](../07-job/job-xet-hang-loyalty.sql) | Mới |
| — | Quyền | schema `hd_api`, 6 role, bảng `DANH_TINH_SQL` | [task7-quyen-hoa-don.sql](task7-quyen-hoa-don.sql) | Mới |

Hàm dùng chung `dbo.fn_CongTacNhanSu(@MaNV, @NgayVN)` trả chức vụ và chi nhánh nhân sự đang công tác vào một ngày.

## 2. Thứ tự cài

Trên CSDL đã chạy [Final.sql](../01-schema/Final.sql):

1. [sp-tao-dang-ky-goi-hoi-vien.sql](sp-tao-dang-ky-goi-hoi-vien.sql) và [trg-giu-quyen-loi-goi-hoi-vien.sql](../05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql) (Huy).
2. [sp-thanh-toan-chung-hoa-don.sql](sp-thanh-toan-chung-hoa-don.sql), [sp-thanh-toan-ban-le-hoa-don.sql](sp-thanh-toan-ban-le-hoa-don.sql), [sp-thanh-toan-goi-hoa-don.sql](sp-thanh-toan-goi-hoa-don.sql).
3. [sp-xet-hang-loyalty.sql](sp-xet-hang-loyalty.sql), [task7-tra-cuu-ban-goi.sql](task7-tra-cuu-ban-goi.sql).
4. [task7-kho-loyalty.sql](task7-kho-loyalty.sql).
5. [task7-quyen-hoa-don.sql](task7-quyen-hoa-don.sql).
6. [job-xet-hang-loyalty.sql](../07-job/job-xet-hang-loyalty.sql), chạy trong CSDL đích.

Các file chạy lại được nhiều lần, không đổi dữ liệu. Cần SQL Server 2022, compatibility level 160.

Nếu cài bằng `sqlcmd`, **bắt buộc thêm `-I`** (bật `QUOTED_IDENTIFIER`); `sqlcmd` mặc định tắt tùy chọn này, thủ tục tạo ra sẽ lỗi 1934 khi ghi vào bảng có filtered index (ví dụ `HOA_DON`). SSMS và runner PowerShell mặc định đã bật. Ví dụ: `sqlcmd -S . -E -C -I -f 65001 -d FitLife_Task5_Chung -b -i <file>`.

## 3. Cách gọi

```sql
-- CN11: NV bán hàng tra tồn chi nhánh mình (lọc danh mục, tìm theo tên)
EXEC dbo.sp_TraCuuTonKho @MaNV = 55, @MaCN = 1, @MaDM = NULL, @TuKhoa = N'whey';

-- CN17: phiếu nhập (số dương) hoặc điều chỉnh (khác 0, bắt buộc lý do)
DECLARE @P dbo.DS_DONG_PHIEU_KHO, @MaPhieu INT;
INSERT @P (MaSP, SoLuong) VALUES (3, 20), (5, -2);
EXEC dbo.sp_LapPhieuKho @MaCN = 1, @MaNV = 55, @LoaiPhieu = N'DieuChinh',
     @DanhSach = @P, @LyDo = N'Kiểm kê tháng 11', @MaPhieu = @MaPhieu OUTPUT;

-- CN15: quản lý xem chi nhánh mình; đánh dấu sản phẩm tồn <= 5
EXEC dbo.sp_BaoCaoTonKho @MaNV = 2, @MaCN = 1, @MaDM = NULL, @NguongSapHet = 5;

-- CN12: hội viên xem tài khoản của mình
EXEC dbo.sp_TraCuuLoyaltyHoiVien @MaHV = 8, @SoDongToiDa = 50;

-- CN13: xem ưu đãi rồi đổi
EXEC dbo.sp_DanhSachUuDaiDoiDuoc @MaHV = 8;
DECLARE @MaDoi INT;
EXEC dbo.sp_DoiDiemLayVoucher @MaHV = 8, @MaUuDai = 1, @MaDoi = @MaDoi OUTPUT;

-- CN21: gọi tay (máy Express) hoặc để job gọi
EXEC dbo.sp_XetHangLoyalty;
```

## 4. Kết quả trả về

| Thủ tục | Kết quả |
| --- | --- |
| `sp_TraCuuTonKho` | `MaSP`, `TenSP`, `MaDM`, `TenDM`, `GiaBan`, `SoLuongTon`. Sản phẩm chưa có dòng tồn ở chi nhánh hiện 0. Tìm theo tên không phân biệt hoa/thường và dấu (`nuoc` khớp `Nước`), trừ `đ`/`d` |
| `sp_LapPhieuKho` | Mỗi dòng phiếu: `MaPhieu`, `MaSP`, `TenSP`, `SoLuong`, `TonTruoc`, `TonSau` |
| `sp_BaoCaoTonKho` | Bảng 1: từng sản phẩm với `SoLuongTon`, `GiaTriTonTheoGiaBan`, `SapHet`. Bảng 2: theo danh mục: số sản phẩm, tổng tồn, tổng giá trị, số sản phẩm hết hàng |
| `sp_TraCuuLoyaltyHoiVien` | Bảng 1: tổng quan (`TenHang`, `DiemHienTai`, `ChiTieu12Thang`, `HangKeTiep`, `ChiTieuConThieu`). Bảng 2: chi tiêu từng tháng. Bảng 3: lịch sử điểm (`DiemBienDong` âm khi đổi). Bảng 4: hóa đơn. Bảng 5: lịch sử đổi hạng |
| `sp_DanhSachUuDaiDoiDuoc` | Ưu đãi `KhaDung`: điểm cần đổi, giá trị, số ngày hiệu lực, `DuDiem` |
| `sp_DoiDiemLayVoucher` | `MaDoi`, `TenUuDai`, `GiaTriGiam`, `HanSuDung`, `DiemDaTru`, `DiemConLai` |

## 5. Quy tắc đã cài

| Quy tắc | Nơi thực thi |
| --- | --- |
| BR-CN11-04: NV bán hàng chỉ tra tồn chi nhánh mình công tác | `sp_TraCuuTonKho` (59602) |
| BR-INV02, RB-DOM-09: tồn mỗi chi nhánh độc lập, không âm | `sp_LapPhieuKho` khóa `UPDLOCK, HOLDLOCK` dòng tồn, kiểm tra tồn sau (59622); CHECK `CK_TON_KHO_SoLuongTon` |
| BR-INV03, RB-DOM-10: Nhập > 0; Điều chỉnh ≠ 0, tăng hoặc giảm | `sp_LapPhieuKho` (59615, 59616); CHECK `CK_CHI_TIET_PHIEU_KHO_SoLuong` |
| RB-ATT-09: điều chỉnh phải có lý do | `sp_LapPhieuKho` (59612, bỏ khoảng trắng); CHECK `CK_PHIEU_KHO_LyDo` |
| BR-INV04, RB-REL-13: người lập là NV bán hàng đang công tác tại chi nhánh của phiếu | `sp_LapPhieuKho` (59620, 59621) |
| BR-INV05, RB-TUP-08: phiếu có ít nhất một dòng, không lặp sản phẩm | `sp_LapPhieuKho` (59613, 59617); PK `CHI_TIET_PHIEU_KHO` |
| BR-CN15-01: quản lý chỉ xem chi nhánh mình | `sp_BaoCaoTonKho` (59803, 59804) |
| BR-CN12-01–05 | `sp_TraCuuLoyaltyHoiVien` nhận `MaHV`; thủ tục bọc `hd_api.sp_TraCuuLoyaltyCuaToi` lấy `MaHV` từ danh tính |
| BR-CN13-01, RB-REL-07: đủ điểm trước giao dịch | `sp_DoiDiemLayVoucher` khóa tài khoản rồi so điểm (59505) |
| BR-LOY07, RB-ATT-15, RB-TUP-12: một lượt đổi tạo đúng một dòng `TruDiem` | `sp_DoiDiemLayVoucher`; CHECK nguồn điểm; unique index `UQ_LICH_SU_TICH_DIEM_MaDoi` |
| BR-LOY08: giá trị và hạn chốt lúc đổi | `DOI_VOUCHER.GiaTriGiam`, `HanSuDung = ngày đổi (UTC+7) + SoNgayHieuLuc` |
| BR-LOY04, BR-LOY05: xét hạng 12 tháng, chỉ ghi khi đổi hạng | `sp_XetHangLoyalty`, job 00:00. Từ 29/11/2026 thủ tục đọc bảng ngưỡng một lần ra biến (theo thứ tự `ChiTieuTu`) rồi xếp hạng bằng `CASE`, thay cho nối khoảng với `HANG_HOI_VIEN` cho từng tài khoản; ngưỡng vẫn lấy từ bảng, cách xếp dùng cho 3 hạng như đề bài |

## 6. Mã lỗi mới

| Mã | Ý nghĩa |
| --- | --- |
| 59501, 59502 | Hội viên không tồn tại; chưa có tài khoản Loyalty |
| 59503, 59504, 59505 | Ưu đãi không tồn tại; không còn mở đổi; không đủ điểm |
| 59506 | Thiếu hội viên hoặc ưu đãi |
| 59601, 59602, 59603 | Tra tồn: chi nhánh không tồn tại; không phải NV bán hàng công tác tại chi nhánh; danh mục không tồn tại |
| 59611–59617 | Phiếu kho: loại sai; thiếu lý do; không có dòng; dòng thiếu dữ liệu; nhập ≤ 0; điều chỉnh = 0; sản phẩm lặp |
| 59618, 59619 | Phiếu kho: chi nhánh hoặc sản phẩm không tồn tại |
| 59620, 59621 | Người lập không phải NV bán hàng; không công tác tại chi nhánh |
| 59622, 59623 | Tồn sau điều chỉnh âm; số dòng tồn cập nhật không khớp |
| 59701, 59702, 59703 | Tra cứu Loyalty: hội viên không tồn tại; chưa có tài khoản; số dòng ngoài 1–500 |
| 59801–59805 | Báo cáo tồn: ngưỡng âm; chi nhánh không tồn tại; sai chức vụ; quản lý xem chi nhánh khác; danh mục không tồn tại |
| 59921–59925, 59929 | Quyền: user chưa ánh xạ; sai chức vụ; không đang công tác; không phải hội viên; hóa đơn ngoài phạm vi; schema `hd_api` sai chủ |
| 59971, 59972 | Job: chạy trong CSDL hệ thống; chưa cài `sp_XetHangLoyalty` |

## 7. Quyền

| Role | Được gọi (schema `hd_api`) |
| --- | --- |
| `flh_le_tan` | `sp_TimHoiVienBanGoi`, `sp_DanhSachGoiBan`, `sp_VoucherDungDuocHoiVien`, `sp_DangKyCoTheGiaHanHoiVien`, `sp_LapHoaDonGoiTaiQuay`, `sp_XemHoaDon` |
| `flh_nv_ban_hang` | `sp_TraCuuTonKho`, `sp_LapHoaDonBanLe`, `sp_LapPhieuKho`, `sp_VoucherDungDuocHoiVien`, `sp_XemHoaDon` |
| `flh_quan_ly`, `flh_giam_doc` | `sp_BaoCaoTonKho`, `sp_XemHoaDon` |
| `flh_hoi_vien` | `sp_DanhSachGoiBan`, `sp_DangKyGiaHanCuaToi`, `sp_VoucherCuaToi`, `sp_GiaHanGoiOnline`, `sp_TraCuuLoyaltyCuaToi`, `sp_DanhSachUuDaiDoiDuoc`, `sp_DoiDiemLayVoucher`, `sp_XemHoaDon` |
| `flh_api` | 14 thủ tục nghiệp vụ `dbo` (không có thủ tục nội bộ và `sp_XetHangLoyalty`); `sp_HoaDonCuaHoiVien` thêm ngày 26/11/2026 (SCRUM-90) |

- Thủ tục bọc `hd_api` lấy `MaHV`, `MaNV`, `MaCN` từ database user đang gọi qua bảng `DANH_TINH_SQL`. Lễ tân không chọn được chi nhánh hay người lập; hội viên chỉ thao tác trên tài khoản của mình.
- `hd_api.sp_XemHoaDon`: hội viên xem hóa đơn của mình; lễ tân, NV bán hàng, quản lý xem hóa đơn chi nhánh đang công tác; giám đốc xem tất cả.
- `flh_api` dành cho login dịch vụ của web demo. Khi dùng role này, **API phải lấy `MaNV`/`MaCN`/`MaHV` từ phiên đăng nhập**, vì thủ tục `dbo` tin tham số được truyền vào.
- Mọi role bị `DENY SELECT, INSERT, UPDATE, DELETE` trên schema `dbo`.
- Cách gán user và tạo login dịch vụ có ở cuối file quyền.

## 8. Job CN21

- Tên job: `FitLife - CN21 xét hạng Loyalty 00:00 VN - <tên CSDL>`. Script tự đổi 00:00 giờ Việt Nam sang giờ máy chủ.
- Bước job gọi `sp_XetHangLoyalty` và ghi số tài khoản xét, lên hạng, xuống hạng vào lịch sử job. Job thử lại 2 lần, cách nhau 5 phút; an toàn vì chạy lại cùng đêm không ghi thêm.
- **SQL Server Express không có Agent.** Script chỉ in hướng dẫn rồi dừng. Muốn chạy job thật, dùng bản Developer. Trên Express, gọi tay `EXEC dbo.sp_XetHangLoyalty;` để kiểm thử.
- Các câu kiểm tra (chạy ngay, xem lịch sử, đối soát) có ở cuối file job.

## 9. Kiểm thử

```powershell
powershell -ExecutionPolicy Bypass -File scripts/test-task7-hoa-don.ps1 -ServerInstance localhost
```

Script tạo CSDL tên GUID từ Final.sql, cài theo mục 2, tạo dữ liệu nhỏ riêng (2 chi nhánh, 6 nhân sự, 3 hội viên, 4 sản phẩm, 3 ưu đãi), chạy 76 kiểm tra (77 trên bản Express, thêm ca script job) rồi xóa CSDL. Không đụng CSDL chung. Các nhóm ca:

- **Thành công:** tra tồn theo chi nhánh/danh mục/từ khóa; phiếu nhập tạo dòng tồn mới; điều chỉnh tăng giảm trong một phiếu; bán lẻ sau nhập; báo cáo tồn có danh mục trống; đổi voucher chốt giá trị và hạn; tra cứu Loyalty bỏ tháng thứ 13; job lên Gold rồi chạy lại không đổi; bán gói tại quầy và gia hạn online qua `hd_api`.
- **Từ chối, dữ liệu giữ nguyên, transaction đóng:** sai chi nhánh, hết kỳ công tác, sai chức vụ, phiếu thiếu lý do, số lượng sai, sản phẩm lặp, tồn âm (rollback cả phiếu), không đủ điểm, ưu đãi ngừng, lỗi giữa chừng khi đổi điểm.
- **Quyền:** đọc bảng trực tiếp bị từ chối (229); hội viên không gọi thẳng thủ tục `dbo`; user chưa ánh xạ bị từ chối; hội viên khác không xem được hóa đơn; quản lý không xem chi nhánh khác; login API không chạy được xét hạng.

## 10. Giới hạn và điểm cần nhóm chốt

- Chưa kiểm thử hai phiên đồng thời cho đổi voucher và phiếu kho.
- **CN15 cho giám đốc xem mọi chi nhánh**, theo BR-REP02. Quyên chốt ngày 22/11/2026; đặc tả CN15 cần bổ sung giám đốc.
- **CN12, chi tiêu 12 tháng:** Quyên chốt ngày 22/11/2026 giữ cách hiện tại. Hạng là hạng của lần xét gần nhất (job 00:00); chi tiêu 12 tháng tính đến lúc xem, nên có thể đã gồm hóa đơn sau lần xét. Web ghi chú "Hạng được cập nhật lúc 00:00 hằng ngày". BR-CN12-02 cần sửa câu chữ cho khớp.
- **CN17 nhận số chênh lệch, không nhận số đếm thực tế** khi kiểm kê. Muốn nhập số đếm thực tế thì web tính `chênh lệch = số đếm - tồn hiện tại`.
- **Hai lượt đổi đồng thời** của cùng hội viên được xếp hàng nhờ khóa tài khoản; chưa có kiểm thử hai phiên thật.
- **Dải mã lỗi:** ngày 22/11/2026 Quyên chuyển toàn bộ mã lỗi phân hệ Hóa đơn, Kho, Loyalty từ 57xxx sang 59xxx, vì `sp_BaoCaoDoanhThu` của Mỹ đã dùng 57000–57006 trước (commit 12/11). Mã job dùng 5997x để tránh 59950–59959 mà bộ thử tích hợp của Vỹ đang dùng. Còn mở (không thuộc phần Quyên): `sp_BaoCaoDoanhThu12ChiNhanh6Thang` của Mỹ dùng 58001, trùng `sp_HoanThanhBuoiPT` của Vỹ.
- **Ghép quyền:** phần PT của Vỹ dùng bảng `PT_DANH_TINH_SQL` và role `flh_task7_*`. Ở đợt 27–29/11 nên gộp về một bảng ánh xạ và thống nhất tên role.
