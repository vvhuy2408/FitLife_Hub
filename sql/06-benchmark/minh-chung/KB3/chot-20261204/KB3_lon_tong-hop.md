# KB3 — Đo A/B chi tiêu 12 tháng để xét hạng Loyalty (bộ dữ liệu lớn)

## 1. Phạm vi và điều kiện đo
- Đo **phần đọc** của `sp_XetHangLoyalty` (tính chi tiêu 12 tháng để xét hạng), **chưa gồm** bước cập nhật hạng (UPDATE) cho tài khoản.
- Mốc xét hạng `@NgayChayUTC = '2026-10-31T17:00:00'` (cửa sổ 12/2025–11/2026).
- Hai ca: **TOAN_BO** (`@MaHV = NULL`, mọi tài khoản) và **MOT_HV** (hội viên 2720).
- Hai cách tính: **Bản A** — cộng `HOA_DON.ThanhTien` trực tiếp 12 tháng; **Bản B** — đọc bảng tổng hợp sẵn `CHI_TIEU_THANG_HOI_VIEN`.
- CSDL bộ lớn `FitLife_Task9_Chung_Lon_d89725933d3c`: `HOA_DON` 805.900 dòng; `CHI_TIEU_THANG_HOI_VIEN` 528.705 dòng; `TAI_KHOAN_LOYALTY` 80.000; `HANG_HOI_VIEN` 3.
- Đo bằng SSMS, cùng một kết nối, cache đã warm (1 lượt warmup không tính + 5 lượt đo, lấy trung vị = giá trị thứ 3 sau khi sắp). Đã kiểm trước đó: kết quả A và B trùng khớp 80.000/80.000 dòng, lệch 0.
- Không chạy `DBCC DROPCLEANBUFFERS`/`FREEPROCCACHE` — số đo phản ánh trạng thái cache đã warm, không phải cold-start.
- Thời gian 0 ms ở một số lượt (đặc biệt ca MOT_HV) là do dưới ngưỡng phân giải đồng hồ của `STATISTICS TIME`, không có nghĩa là truy vấn tốn 0 ms thật.

## 2. Bảng trung vị và % giảm (A → B)

### Ca TOAN_BO (mọi tài khoản)
| Chỉ số | Bản A | Bản B | % giảm (A−B)/A |
|---|---:|---:|---:|
| Logical reads | 10.264 | 2.155 | 79,00% |
| CPU (ms) | 423 | 325 | 23,17% |
| Elapsed (ms) | 104 | 92 | 11,54% |

### Ca MOT_HV (hội viên 2720)
| Chỉ số | Bản A | Bản B | % giảm (A−B)/A |
|---|---:|---:|---:|
| Logical reads | 9.848 | 16 | 99,84% |
| CPU (ms) | 110 | 0 | 100,00% |
| Elapsed (ms) | 14 | 0 | 100,00% |

## 3. Chi tiết 5 lượt đo (run01→run05, đã bỏ warmup)

**A_TOAN_BO** — reads: 10.264 (không đổi mọi lượt)
CPU (ms): 313, 423, 390, 562, 580 → sắp: 313, 390, **423**, 562, 580
Elapsed (ms): 106, 100, 106, 104, 104 → sắp: 100, 104, **104**, 106, 106

**B_TOAN_BO** — reads: 2.155 (không đổi mọi lượt)
CPU (ms): 325, 251, 372, 298, 394 → sắp: 251, 298, **325**, 372, 394
Elapsed (ms): 92, 235, 100, 91, 88 → sắp: 88, 91, **92**, 100, 235

**A_MOT_HV** — reads: 9.848 (không đổi mọi lượt)
CPU (ms): 125, 0, 110, 123, 78 → sắp: 0, 78, **110**, 123, 125
Elapsed (ms): 15, 15, 14, 12, 14 → sắp: 12, 14, **14**, 15, 15

**B_MOT_HV** — reads: 16 (không đổi mọi lượt)
CPU (ms): 0, 0, 0, 0, 0 → median **0**
Elapsed (ms): 0, 0, 0, 0, 0 → median **0**

Phân rã logical reads theo bảng (lượt run05, đại diện — các lượt khác giống hệt):
- A_TOAN_BO: HANG_HOI_VIEN 8 + TAI_KHOAN_LOYALTY 418 + HOA_DON 9.838 = 10.264
- B_TOAN_BO: HANG_HOI_VIEN 8 + TAI_KHOAN_LOYALTY 418 + CHI_TIEU_THANG_HOI_VIEN 1.729 = 2.155
- A_MOT_HV: HANG_HOI_VIEN 8 + HOA_DON 9.838 + TAI_KHOAN_LOYALTY 2 = 9.848
- B_MOT_HV: HANG_HOI_VIEN 8 + CHI_TIEU_THANG_HOI_VIEN 6 + TAI_KHOAN_LOYALTY 2 = 16

## 4. Nhận xét theo Actual Execution Plan
(Plan lấy từ `_query.sql`, cùng CSDL bộ lớn, xác nhận qua tooltip và XML của plan.)

- **A (cả hai ca) luôn Clustered Index Scan toàn bộ `HOA_DON`**, kể cả ca MOT_HV chỉ cần một hội viên (actual rows output 69 nhưng vẫn phải quét hết bảng để lọc theo `MaHV`) — vì `HOA_DON` chỉ có PK `MaHD` và UQ `MaDoi`, không có chỉ mục theo `MaHV`/`NgayLap`.
- **B ca TOAN_BO** cũng Clustered Index Scan toàn bộ `CHI_TIEU_THANG_HOI_VIEN` (actual rows 197.501/528.705), nhưng bảng này nhỏ hơn nhiều số trang so với `HOA_DON` nên logical reads thấp hẳn (1.729 so với 9.838). Không có operator Filter riêng — điều kiện lọc tháng được áp dụng ngay trong Scan (residual predicate).
- **B ca MOT_HV seek thẳng theo khóa `(MaHV, Nam, Thang)`** — Clustered Index Seek, actual rows chỉ 11, logical reads 6. Đây là trường hợp B chênh lệch rõ nhất với A.
- `TAI_KHOAN_LOYALTY`: Index Scan toàn bảng (80.000 dòng) ở ca TOAN_BO, Index Seek (1 dòng) ở ca MOT_HV — như nhau giữa A và B, không ảnh hưởng đến so sánh.

## 5. Giới hạn
- Ca TOAN_BO của bản B **vẫn phải quét toàn bộ** `CHI_TIEU_THANG_HOI_VIEN` vì PK sắp theo `MaHV` trước `Nam, Thang` — không seek được theo khoảng tháng khi câu hỏi là "mọi tài khoản". Lợi thế của B chỉ thật sự rõ khi lọc theo một `MaHV` cụ thể.
- Đánh đổi của bản B: phải **cộng dồn/duy trì** `CHI_TIEU_THANG_HOI_VIEN` ngay trong giao dịch thanh toán (ghi nhận hóa đơn) — chi phí ghi này không nằm trong phạm vi đo (chỉ đọc) của báo cáo này.
- Số đo chỉ phản ánh **một câu SELECT** đơn lẻ, phần đọc của `sp_XetHangLoyalty`; không đo chi phí cập nhật hạng, không đo tải đồng thời nhiều phiên.
- CPU/elapsed ở ca MOT_HV dao động khá mạnh giữa các lượt (có lượt 0 ms do dưới ngưỡng phân giải đồng hồ) — logical reads là chỉ số ổn định và đáng tin hơn để so sánh A/B ở ca này.

## 6. Minh chứng kèm theo (thư mục `chot-20261204/`)
- `01-moi-truong.png`, `02-doi-soat-ab.png`
- `KB3_lon_{A,B}_{TOAN_BO,MOT_HV}_messages.txt`
- Ảnh `03a–03d` là ảnh **ghép 5 lượt run01–run05** (file `*-5luot.png`), ghép từ 5 ảnh chụp riêng từng lượt trong tab Messages
- `KB3_lon_{A,B}_{TOAN_BO,MOT_HV}_plan.sqlplan`, ảnh `04a–04d`
