# Task 5 — Bộ dữ liệu nhỏ của Huy

Phiên bản `task5-huy-v1`. Dùng trên CSDL thử đã nạp [Final.sql](../sql/01-schema/Final.sql), có FK/CHECK bật. Mốc KB1 là 10:00 Việt Nam ngày 01/11/2026, tương ứng `2026-11-01T03:00:00` UTC. Các mã liên kết lấy từ CSDL sau khi chạy, còn số điện thoại/CCCD/QR trong script là định danh tổng hợp của bộ thử.

## Thứ tự nạp và bàn giao mã

1. **Mỹ → Huy.** Cần hai chi nhánh A/B, mỗi nơi có một `ThietBiCong` đang hoạt động. Cần lễ tân của A có lịch sử công tác tại A vào ngày 01/07/2026. Nhận các mã thực tế.
2. **Huy → Quyên.** Trong bản sao [task5-hoi-vien-goi.sql](task5-hoi-vien-goi.sql), điền `@CsdlThu`, `@MaCNA`, `@MaNVLeTanA`. Chạy để tạo 7 hội viên và 2 mã gói. Lưu hai bảng kết quả `MaCaThu → MaHV` và `LoaiGoi → MaGoi`. Quyên dùng chúng để nạp hóa đơn theo bảng bên dưới.
3. **Quyên → Huy.** Mỗi ca có đúng một hóa đơn tại A, đúng hội viên/ngày Việt Nam và một dòng đúng gói, số lượng 1. Dùng giá trong danh mục cho bộ cơ sở. Ghi `HOA_DON.NgayLap` theo UTC, ví dụ 10:00 Việt Nam là 03:00 UTC. Sau đó điền `@CsdlThu`, `@MaCongA`, `@MaCongB` trong bản sao [task5-dang-ky-the-checkin.sql](task5-dang-ky-the-checkin.sql). Script tìm đúng hóa đơn và nạp 7 đăng ký, 7 thẻ, 8 check-in. Lưu kết quả có `MaHV`, `MaGoi`, `MaHD`, `MaDK`, QR và mã cổng làm manifest.
4. **Huy → Vỹ.** Dùng `PT_A` và `PT_B` cho KB2, cùng chi nhánh A, mỗi gói ban đầu còn 12 buổi. Nạp lịch cho từng ca theo thiết kế KB2/KB6. Giữ bộ dữ liệu đầu riêng khi ca yêu cầu PT/hội viên/ca chưa có lịch. Hai hội viên này đủ để thử tranh cùng ca.
5. **Vỹ/Mỹ → Huy.** `PT_HET_BUOI` chỉ sẵn sàng sau khi nạp 12 lịch đã hoàn thành từ 01/08 đến 31/10/2026, kèm chi tiết và hoa hồng đúng. Dùng [task5-pt-het-buoi.sql](task5-pt-het-buoi.sql) để đối soát và đưa đăng ký về 0 buổi, `HetHan`. Chưa dùng bộ dữ liệu làm mốc chung trong lúc nạp lịch sử và chốt bộ đếm. Đối soát từng khoản hoa hồng theo thứ tự hoàn thành, ngoài việc kiểm tra tổng.

Mỗi file nhận đúng tên CSDL thử, có transaction riêng và báo lỗi khi thiếu phụ thuộc. Hai file nạp đầu dừng khi chạy lại trên dữ liệu đã nạp. Nếu cần chạy lại từ đầu, khôi phục bản sao CSDL thử ở mốc thích hợp.

## Đầu vào hóa đơn và kết quả check-in mong đợi

| Mã ca | Gói | Ngày mua (VN) | Ngày bắt đầu | Cổng thử | Kết quả KB1 AUTH tại mốc |
| --- | --- | --- | --- | --- | --- |
| TRON_HOP_LE | Trọn gói 3 tháng | 01/08/2026 | 01/08/2026 | B | 1, đúng ngày hết hạn và dùng được ở B |
| THE_KHOA | Trọn gói 3 tháng | 01/08/2026 | 01/08/2026 | B | 0, gói vẫn có hiệu lực nhưng thẻ khóa |
| TRON_HET_HAN | Trọn gói 3 tháng | 15/07/2026 | 15/07/2026 | B | 0, hết hạn 15/10/2026 |
| TRON_CHUA_BAT_DAU | Trọn gói 3 tháng | 31/10/2026 | 02/11/2026 | B | 0, đã thanh toán nhưng chưa tới ngày bắt đầu |
| PT_A | PT 12 buổi | 01/10/2026 | 01/10/2026 | A / B | 1 ở A, 0 ở B |
| PT_B | PT 12 buổi | 01/10/2026 | 01/10/2026 | A | 1 khi dùng trạng thái đầu |
| PT_HET_BUOI | PT 12 buổi | 01/08/2026 | 01/08/2026 | A | 0 sau phần 3 |

Kịch bản gói hết hạn dùng `HetHan` ở bộ cơ sở. Để thử riêng điều kiện ngày trong KB1-TH03, trên bản sao CSDL thử đổi tạm trạng thái thành `DangHoatDong`, giữ nguyên ngày hết hạn, kiểm tra kết quả 0 rồi hoàn tác.

## Đối soát KB7

- Chọn `PT_A` làm hội viên ít check-in, `TRON_HOP_LE` làm hội viên nhiều check-in. Khoảng ngắn `[25/10, 01/11)` trả lần lượt 1 và 3 lượt. Khoảng dài `[01/05, 01/11)` trả 1 và 6 lượt. Lượt 01/11 của `TRON_HOP_LE` nằm ngoài cả hai khoảng.
- Hai hội viên đều có một đăng ký ở trạng thái ban đầu. Lấy số lượng PT/đánh giá/InBody từ lịch sử Vỹ nạp sau đó.
- Bộ nhỏ dành cho kiểm tra dữ liệu và chạy thử cách đo. Lưu manifest của lần nạp, vì giá trị IDENTITY có thể khác giữa các CSDL.
