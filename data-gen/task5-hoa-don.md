# Task 5 — Dữ liệu nhỏ phần Quyên (Hóa đơn, Kho, Loyalty)

Trạng thái: đã chạy thử ngày 10/11/2026 trên CSDL thử, với script thật của Huy và dữ liệu tạm thay Mỹ. Đối soát đạt (phần 2 trả 0 dòng). Chưa chạy với `data-chi-nhanh.sql` của Mỹ, chưa được Mỹ review.

## 1. Thứ tự chạy

| Bước | File | Người | Ghi chú |
|---|---|---|---|
| 1 | Dữ liệu chi nhánh, nhân sự, lịch sử điều chuyển | Mỹ | Cần ≥ 2 chi nhánh; mỗi chi nhánh có 1 NV bán hàng công tác liên tục 01/12/2025–30/11/2026; chi nhánh A có lễ tân. |
| 2 | `data-gen/task5-hoi-vien-goi.sql` | Huy | 7 hội viên T5-HUY và 2 gói. |
| 3 | `data-gen/task5-hoi-vien-kb3.sql` | Quyên | 7 hội viên KB3: HV_A…HV_G, SĐT 0919300001–07. Nhờ Huy review vì HOI_VIEN thuộc phần Huy. |
| 4 | `data-gen/task5-hoa-don-kho-loyalty.sql` | Quyên | Nạp 14 bảng của Quyên, gồm 7 hóa đơn gói cho 7 ca của Huy (chi nhánh A, đúng ngày mua). |
| 5 | `data-gen/task5-dang-ky-the-checkin.sql` | Huy | Tạo đăng ký, thẻ, check-in từ 7 hóa đơn gói ở bước 4. |
| 6 | `sql/06-benchmark/kb3-doi-soat.sql` | Quyên | Phần 2 phải trả 0 dòng. Kiểm tra số đăng ký chỉ đạt sau bước 5. |

Bước 4 chỉ chạy trên CSDL mới. Nếu bảng của Quyên đã có dữ liệu, script dừng để không nạp trùng.

Chi nhánh, nhân viên: để NULL thì script tự tìm theo tên chức vụ (“bán hàng”, “lễ tân”) và lịch sử điều chuyển. Không tìm thấy thì báo lỗi rõ.

## 2. Dữ liệu tạo ra

Kho (phiếu nhập 01/12/2025):

| Nhãn | Sản phẩm | Giá | CN A nhập | CN khác nhập | Dùng cho |
|---|---|---|---|---|---|
| SP_A | Bình nước thể thao 750ml | 150.000 | 10 | 5 | KB3 TH01–08 (không bán trước 15/11) |
| SP_B | Whey Protein 1kg | 950.000 | 2 | — | TH03 thiếu tồn |
| SP_C | Khăn tập thể thao | 50.000 | 200 | — | tạo lịch sử hóa đơn |
| SP_D | Nước suối 500ml | 10.000 | — | 100 | khách vãng lai |
| SP_E | Máy massage cầm tay | 500.000 | 50 | 10 | hóa đơn lớn cho job xét hạng |

Loyalty:
- 3 hạng: Silver 0–<5tr, Gold 5–<15tr, Platinum ≥15tr.
- 2 ưu đãi, đều hiệu lực 30 ngày: 200 điểm giảm 50.000; 400 điểm giảm 100.000.
- Mọi hội viên có tài khoản, bắt đầu Silver 0 điểm.

Dòng thời gian hội viên KB3 (giờ VN, tại CN A trừ khi ghi khác):

| Nhãn | Giao dịch | Trạng thái trước 15/11/2026 |
|---|---|---|
| HV_A | 15/09 mua 400.000 (+400) → 01/10 đổi VC_HET_HAN (−200, hạn 31/10) → 05/10 đổi VC_DA_DUNG (−200) → 10/10 mua 250.000, dùng VC_DA_DUNG, trả 200.000 (+200) → 20/10 đổi VC_HOP_LE (−200, hạn 19/11) | 0 điểm, 2 hóa đơn, chưa có dòng chi tiêu tháng 11, Silver |
| HV_B | 15 hóa đơn tháng 6–10/2026 + 10 hóa đơn 01–10/11/2026, mỗi hóa đơn 200.000 | 5.000 điểm, tháng 11 = 2.000.000, Gold từ đêm 11/11/2026 |
| HV_C | 01/10 mua 200.000 (+200) → 25/10 đổi VC_SAI_CHU (−200, hạn 24/11) | 0 điểm, voucher chưa dùng |
| HV_D | 10/03 1.500.000; 10/07 2.000.000; **30/11 20:00** 1.700.000 | Silver; năm 2026 = 5.200.000 → JOB01 lên Gold |
| HV_E | 10/12/2025 6.000.000; 12/04/2026 1.000.000 | Gold từ đêm 11/12/2025; năm 2026 = 1.000.000 → JOB02 xuống Silver |
| HV_F | 20/05 1.000.000 tại chi nhánh khác | Silver → JOB03 giữ hạng |
| HV_G | 14/02 1.000.000; 14/06 2.000.000; **30/11 19:00** 2.000.000 | Silver; năm 2026 = đúng 5.000.000 → JOB05 lên Gold (ngưỡng “≥”) |

- Hóa đơn tăng hạng của HV_D, HV_G đặt tối 30/11 để các đêm job trước chưa nâng hạng. Script mô phỏng job mỗi đêm đến 00:00 30/11/2026; đêm 01/12/2026 để dành cho KB3-JOB.
- Khách vãng lai: 05/11 tại chi nhánh khác 30.000; 14/11 tại CN A 50.000.
- Doanh thu bán lẻ để Mỹ đối chiếu (chưa gồm 7 hóa đơn gói): CN A 23.050.000; chi nhánh khác 1.030.000. Danh sách chi tiết in ở cuối bước 4 (“Gửi Mỹ”).

