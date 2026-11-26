# Task 9 — Quyên: hóa đơn, voucher, Loyalty và bộ dữ liệu chung

Phạm vi theo Jira SCRUM-78 và phân công Task 9: sinh hóa đơn, chi tiết, voucher, dữ liệu chi tiêu/Loyalty đủ kỳ xét hạng; ghép bộ dữ liệu lớn của nhóm, ghi phiên bản, thứ tự nạp và đối soát. Chưa đo A/B KB3; phần đo làm sau khi bộ lớn đạt đối soát.

## 1. File bàn giao

| File | Công dụng |
| --- | --- |
| [tao-task9-chung.ps1](../../scripts/tao-task9-chung.ps1) | Dựng bộ chung từ CSDL trống, gọi bộ sinh của cả nhóm, đối soát, xuất JSON |
| [sinh-hoa-don.sql](sinh-hoa-don.sql) | Bộ sinh phần Quyên (8 lô, mỗi lô một giao dịch) |
| [doi-soat.sql](doi-soat.sql) | 32 tiêu chí chỉ đọc (`SoLoi = 0` là đạt) và bảng phân bố |
| [lam-anh-xa-pt.sql](lam-anh-xa-pt.sql) | Tạo `CA_DAY` và CSV ánh xạ để gọi bộ sinh PT của Vỹ ở chế độ `Ghep` |

Phiên bản: bộ chung `task9-chung-v1`, bộ sinh Quyên `task9-quyen-v1`. Mốc chốt dữ liệu `T = 01/11/2026 00:00` giờ Việt Nam, trùng mốc check-in của Huy.

## 2. Cách chạy

Windows PowerShell 5.1 hoặc PowerShell 7, tại thư mục gốc repo, tài khoản Windows có quyền tạo CSDL. Runner luôn tạo CSDL mới `FitLife_Task9_Chung_<QuyMo>_<mã>` và **giữ lại** để tra cứu/đo.

```powershell
# Thử nhỏ trước (vài phút)
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tao-task9-chung.ps1 -ServerInstance localhost -QuyMo Nho

# Bộ lớn
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tao-task9-chung.ps1 -ServerInstance localhost -QuyMo Lon
```

`-BoQuaPT` bỏ bước ghép PT của Vỹ. Minh chứng ghi vào `data-gen/output/task9-chung/<TenCsdl>/` (Git bỏ qua): `ket-qua.json`, `nhat-ky.txt`, `anh-xa-pt.csv`, `pt-vy/`, phân bố hóa đơn theo tháng và chi nhánh.

Nếu lỗi giữa chừng: giữ CSDL và thư mục để xem `ket-qua.json`; sửa nguyên nhân rồi chạy lượt mới. Không nạp nối vào CSDL đang dở.

## 3. Thứ tự nạp

| Bước | File | Người sở hữu |
| --- | --- | --- |
| 1 | `sql/01-schema/Final.sql` (bỏ `USE`/`CREATE DATABASE`) | Nhóm |
| 2 | 5 file `sql/05-trigger/` và `sp-xet-hang-loyalty.sql` bắt buộc; các thủ tục Task 6–7 khác cài thử, lỗi ghi vào `CaiDatLoi` | Nhóm |
| 3 | `data-gen/task9-chi-nhanh/sinh-chi-nhanh.sql` (`BoLon`/`ThuNho`) | Mỹ |
| 4 | `data-gen/task9-hoi-vien-goi.sql` | Huy |
| 5 | `data-gen/task9-hoa-don/sinh-hoa-don.sql`, ghi `task9_huy.HoaDon` | Quyên |
| 6 | `data-gen/task9-dang-ky-the.sql`, `data-gen/task9-checkin.sql` | Huy |
| 7 | `lam-anh-xa-pt.sql` → `scripts/tao-task9-pt.ps1 -CheDo Ghep` | Quyên → Vỹ |
| 8 | `data-gen/task9-doi-soat.sql`, `doi-soat.sql`, gọi lại `sp_XetHangLoyalty` (rollback), `DBCC CHECKCONSTRAINTS` | Huy, Quyên |

Không tắt CHECK/FK/trigger và không thêm index tối ưu lên bảng nghiệp vụ. Bảng hỗ trợ nằm ở schema `task9_quyen`/`task9_huy`.

## 4. Quy mô và cách sinh (bộ lớn)

| Nội dung | Cấu hình |
| --- | --- |
| Cửa sổ hóa đơn | 01/11/2024 – 31/10/2026 (730 ngày VN), đủ 24 tháng để có hóa đơn rời cửa sổ 12 tháng |
| Hóa đơn gói | 200.000, đúng các yêu cầu của Huy (1 dòng, 1 đơn vị, lễ tân của chi nhánh yêu cầu) |
| Hóa đơn bán lẻ | 650/ngày × 730 = 474.500; 8% khách vãng lai |
| Hóa đơn vé Spa | 180/ngày × 730 = 131.400 |
| Tổng `HOA_DON` dự kiến | 805.900 (đặc tả KB3: khoảng 800.000 hóa đơn/24 tháng) |
| Voucher | Hội viên có STT chia hết cho 3 đổi 1 voucher mỗi 5.000 điểm tích lũy; 75% voucher được chọn để dùng, nhưng chỉ gắn được khi chủ có hóa đơn bán lẻ/Spa sau đó trong 30 ngày |
| Hạng | Mô phỏng job 00:00 VN mỗi đêm, cùng công thức `sp_XetHangLoyalty`; hạng cuối là kết quả đêm 01/11/2026 |
| Kho | Tồn đầu 50/sản phẩm/chi nhánh; phiếu Nhập 05:30 mỗi ngày bằng lượng bán; phiếu Điều chỉnh −1 mỗi tuần |

Phân bố giờ: bán lẻ 65% trong 17:00–20:00, còn lại 06:00–17:00 và 20:00–22:00; Spa 09:00–21:00. Hội viên chọn theo ba nhóm chi tiêu (khoảng 2% nặng, 10% vừa, còn lại nhẹ); nhóm trượt 1% số hội viên mỗi 183 ngày nên có cả lên và xuống hạng. 85% hóa đơn tại chi nhánh nhà của hội viên. Ngẫu nhiên dùng băm SHA-256 theo `Seed`, cùng cấu hình thì cùng dữ liệu; không dựa vào IDENTITY giữa hai CSDL.

PT (Vỹ, bộ lớn): 3.600 hội viên có gói PT 36 buổi từ hóa đơn thật, mỗi người một cặp PT/ca tại chi nhánh đăng ký; tập 02/05–31/10/2026, 600 buổi hoàn thành/ngày, 60 lịch hủy/ngày, 384 lịch chờ.

Đây là dữ liệu mô phỏng theo giả định của nhóm, không phải thống kê vận hành thực.

## 5. Tiêu chí đối soát

- **Quy mô:** số hóa đơn đúng kế hoạch; hóa đơn gói khớp từng yêu cầu của Huy; mọi hóa đơn trong cửa sổ và sau ngày đăng ký hội viên.
- **Hóa đơn (B01–B10):** tổng tiền bằng tổng dòng; không trộn gói/sản phẩm/vé Spa; gói và Spa có hội viên; đơn giá đúng; người lập đúng vai trò và công tác tại chi nhánh ngày lập; số đăng ký bằng số lượng gói; bán lẻ/Spa không tạo đăng ký.
- **Voucher (V01–V04):** giảm giá = MIN(giá trị voucher, tổng tiền); đúng chủ, sau lúc đổi, còn hạn; mỗi voucher một hóa đơn; hạn và giá trị chốt đúng.
- **Điểm (L01–L06):** mỗi hội viên một tài khoản; mỗi hóa đơn có hội viên đúng một dòng cộng điểm (kể cả 0 điểm); mỗi lượt đổi đúng một dòng trừ; số dư không âm theo thời gian; điểm hiện tại bằng lịch sử.
- **Hạng (H01–H05, J01):** chi tiêu tháng khớp hóa đơn; hạng hiện tại khớp cửa sổ 12 tháng tại đêm chốt; lịch sử hạng liền mạch; đổi hạng đúng 00:00 VN; chạy lại `sp_XetHangLoyalty` tại đêm chốt không đổi thêm.
- **Kho (K01–K04):** tồn bằng nhập + điều chỉnh − bán; phiếu hợp lệ, đúng nhân viên bán hàng; tồn cuối ngày không âm.
- **Chung (C01–C03):** `DBCC CHECKCONSTRAINTS`, FK/CHECK được tin cậy, trigger đang bật. Đối soát của Huy và Vỹ chạy kèm.

## 6. Kết quả đã chạy ngày 26/11/2026

Môi trường: máy `ntqqqq`, SQL Server 2025 Standard Developer `17.0.1000.7`, compatibility 160, Windows PowerShell 5.1, instance `localhost`. Chạy với `-BoQuaPT` vì runner PT của Vỹ chỉ nhận SQL Server 2022 (`16.*`).

| Lượt | CSDL giữ lại | Kết quả | Thời gian nạp |
| --- | --- | --- | --- |
| Bộ nhỏ | `FitLife_Task9_Chung_Nho_bbfcb55869c9` | PASS 50/50 ([ket-qua-thu-nho.json](ket-qua-thu-nho.json)) | khoảng 7 giây |
| Bộ lớn | `FitLife_Task9_Chung_Lon_c492ad92edf5` | PASS 50/50 ([ket-qua-bo-lon.json](ket-qua-bo-lon.json)) | khoảng 2,5 phút |

50 tiêu chí gồm 14 của Huy, 32 của `doi-soat.sql`, J01 (gọi lại job xét hạng) và C01–C03. Thời gian là thời gian nạp, không phải số đo hiệu năng.

**Số dòng bộ lớn**

| Bảng | Số dòng | Bảng | Số dòng |
| --- | ---: | --- | ---: |
| `HOA_DON` | 805.900 | `LICH_SU_CHECKIN` (Huy) | 1.656.000 |
| `CHI_TIET_HOA_DON` | 1.111.103 | `DANG_KY_GOI` (Huy) | 200.000 |
| `LICH_SU_TICH_DIEM` | 782.529 | `HOI_VIEN`, `THE_HOI_VIEN`, `TAI_KHOAN_LOYALTY` | 80.000 mỗi bảng |
| `CHI_TIEU_THANG_HOI_VIEN` | 528.705 | `NHAN_SU` / `HUAN_LUYEN_VIEN` (Mỹ) | 434 / 384 |
| `LICH_SU_THAY_DOI_HANG` | 35.784 | `PHIEU_KHO` / `CHI_TIET_PHIEU_KHO` | 10.020 / 168.397 |
| `DOI_VOUCHER` | 14.633 | `TON_KHO` | 240 |

**Phân bố**

- Hóa đơn theo loại: 200.000 gói (278,88 tỷ đồng), 474.500 bán lẻ (115,17 tỷ), 131.400 vé Spa (52,22 tỷ). Đủ 24 tháng; mỗi chi nhánh 66.637–67.423 hóa đơn. Chi tiết theo tháng/chi nhánh nằm trong thư mục output của lượt chạy.
- Hạng tại đêm 01/11/2026: Silver 72.637, Gold 6.548, Platinum 815.
- Lượt đổi hạng: Silver→Gold 19.270, Gold→Silver 11.907, Gold→Platinum 2.711, Platinum→Gold 1.896.
- Voucher: 14.633 lượt đổi (khoảng 20/ngày), 5.207 đã dùng, 9.036 hết hạn chưa dùng, 390 còn hạn tại mốc chốt; 1.848 hóa đơn có voucher lớn hơn tiền hàng (ThanhTien = 0).

**Mã mẫu cho phép đo KB3 (chỉ đúng trong CSDL bộ lớn ở trên)**

| Mẫu | MaHV | Mã khác | Ghi chú |
| --- | ---: | --- | --- |
| Nhiều hóa đơn nhất | 2720 | | 89 hóa đơn; chi tiêu 12 tháng 21.922.000 |
| Ít hóa đơn | 36047 | | 2 hóa đơn |
| Sát dưới Gold | 9758 | | 4.999.000 |
| Đúng ngưỡng Gold | 10772 | | 5.000.000 |
| Sát dưới Platinum | 2797 | | 14.998.000 |
| Chi tiêu cao nhất | 2890 | | 27.348.000 |
| Lên hạng gần nhất | 2946 | MaLSH 35104 | đêm 01/11/2026 |
| Xuống hạng gần nhất | 1604 | MaLSH 35002 | đêm 01/11/2026 |
| Voucher còn hạn, chưa dùng | 15924 | MaDoi 931 | hạn 30/11/2026 |
| Voucher hết hạn, chưa dùng | 1737 | MaDoi 3 | hạn 31/05/2026 |
| Voucher đã dùng | 1035 | MaDoi 9390, MaHD 219864 | giảm 50.000 |
| Voucher lớn hơn tiền hàng | 1419 | MaDoi 786, MaHD 202358 | 30.000 − 300.000 → 0 |
| Hóa đơn vãng lai | | MaHD 805885 | CN 3 |

Nhân viên lập để gọi thử thủ tục thanh toán: lễ tân và bán hàng từng chi nhánh nằm ở `NhanVienMau` trong JSON. Với bộ lớn của Mỹ, lễ tân CN1 là MaNV 411, bán hàng CN1 là MaNV 423.

**Chỉnh sửa khi ghép**

- `data-gen/task9-chi-nhanh/sinh-chi-nhanh.sql` (Mỹ): bỏ cột `ChuyenMon` khi chèn `KY_THUAT_VIEN`, vì `Final.sql` đã chuyển chuyên môn sang `CHUYEN_MON`/`KTV_CHUYEN_MON` từ commit `e4f4286`. Cần Mỹ xác nhận.
- `sql/04-procedure-function/sp-bao-cao-lap-day-va-doanh-thu-chi-nhanh.sql` (Mỹ): thủ tục vẫn tạo được, nhưng cuối file có thêm `END;` / `GO` thừa nên báo lỗi cú pháp. Chưa sửa; báo Mỹ.

## 7. Giới hạn đã biết

- Hóa đơn gói của Huy dồn vào 4 ngày (01/11/2024, 01/05/2025, 01/11/2025, 01/05/2026) theo thiết kế bộ sinh của Huy. Doanh thu ngày ở các mốc này cao bất thường; cần nêu khi đo KB5/KB8.
- 80.000 hồ sơ hội viên (theo bộ của Huy) thay vì 36.000; số hóa đơn/hội viên/năm thấp hơn giả định 10–11 của KB3.
- Chưa sinh lịch hẹn Spa cho vé Spa; chưa có hóa đơn gia hạn trực tuyến (cần đăng ký gói tương ứng của Huy).
- Bộ chung hiện **chưa có dữ liệu PT/InBody**: runner của Vỹ yêu cầu SQL Server 2022 (`16.*`) còn máy chạy là SQL Server 2025. Cần Vỹ nới điều kiện phiên bản hoặc chạy lại trên máy có SQL Server 2022, không dùng `-BoQuaPT`.
- Tỷ lệ voucher được dùng thực tế khoảng 35% vì nhiều hội viên không mua lại trong 30 ngày sau khi đổi.
