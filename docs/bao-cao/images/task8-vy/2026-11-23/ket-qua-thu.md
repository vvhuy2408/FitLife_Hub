# Task 8 — Vỹ: kết quả thử local ngày 2026-11-23

Đã chạy React → API Node.js → SQL Server thật: bộ HTTP đạt **16/16 ca con** (Node tính cả ca cha là **17/17**), bộ giao diện đạt **4/4 bước**. Mỗi ảnh được chụp sau khi truy vấn SQL trực tiếp và kiểm tra kết quả tương ứng đã đạt.

## Môi trường và phạm vi

- SQL Server 16.0.1220.3, Express Edition (64-bit), compatibility 160; Windows Authentication, ODBC Driver 17 for SQL Server.
- CSDL thử: `FitLife_Task8_PT_Test_836a464660db45bea7e0d750140283c4`. Nguồn là DDL/SP/trigger trong working tree và fixture tổng hợp; không phải seed chung hoặc benchmark. Chưa kiểm thử HTTP qua SQL service login thật.
- Ngày chạy theo giờ Việt Nam: **2026-11-23**; ngày tập/ngày đo của ca UI: **2026-11-27**. SQL hiện chưa quy định giờ sớm nhất được hoàn thành; ca này minh họa giao dịch, không kiểm chứng ràng buộc mốc giờ hoàn thành.
- UI chạy sau bộ HTTP trên cùng CSDL thử; số buổi trước UI được đọc trực tiếp là **11**, có thể khác giữa các lượt do hai HTTP tranh ca.
- Ảnh chỉ gồm màn đặt lịch và màn PT của Vỹ. Khung tài khoản và các phân hệ còn dùng mock không nằm trong ảnh.

## Kết quả đã đối soát SQL

Mã dùng trong ca UI: `MaHV=1`, `MaHLV=1`, `MaDK=1`, `MaLichHen=3`, `MaBuoiTap=2`, `MaInBody=2`.

| Bước | HTTP | Trạng thái lịch | Buổi còn lại | Chi tiết buổi | Dòng hoa hồng | Tiền hoa hồng (đ) | Lần đo | BMI |
| :--- | ---: | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| Đặt lịch | 201 | `DaDat` | 11 | 0 | 0 | — | 0 | — |
| PT hoàn thành | 200 | `HoanThanh` | 10 | 1 | 1 | 8.334 | 0 | — |
| Thêm InBody | 201 | `HoanThanh` | 10 | 1 | 1 | 8.334 | 1 | 22,49 |
| Sửa InBody | 200 | `HoanThanh` | 10 | 1 | 1 | 8.334 | 1 | 23,53 |

Đặt lịch giữ nguyên số buổi. Hoàn thành trừ đúng một buổi, tạo một chi tiết và một khoản hoa hồng. Thêm số đo 170 cm/65 kg cho BMI 22,49; sửa cùng mã lần đo thành 68 kg cho BMI 23,53. Hai thao tác InBody giữ nguyên số buổi, chi tiết và hoa hồng.

Giá bán trước voucher trong hóa đơn là **1.000.000đ/12 buổi**, tỷ lệ hoa hồng **10%**. Đây là buổi hoàn thành thứ **2** của đăng ký: khoản buổi = `ROUND(2 × 100000 / 12) − ROUND(1 × 100000 / 12)` = **8.334đ**. Cụ thể, 16.667 − 8.333 = 8.334đ; chênh một đồng do làm tròn lũy kế.

Bộ HTTP còn kiểm tra trùng ca (một 201/một 409), sai quyền/chủ thể, hủy đúng hạn, gọi hoàn thành lặp và dữ liệu không đổi khi bị từ chối. Chi tiết ở [log HTTP và UI](../../../../../web/task8-pt/test/ket-qua-tich-hop.txt); truy vấn, tham số, kết quả thực, thời điểm xác minh/chụp và SHA-256 ảnh/mã nguồn ở [JSON đối soát SQL](doi-soat-sql.json).

## Ảnh dùng cho báo cáo

1. [Đặt lịch thành công, chưa trừ buổi](01-dat-lich.png).
2. [PT xác nhận hoàn thành, số buổi và mã buổi đã tải lại từ SQL](02-hoan-thanh.png).
3. [Thêm InBody, BMI 22,49](03-inbody.png).
4. [Sửa cùng lần đo, BMI 23,53](04-sua-inbody.png).

Runner dọn API/Vite/trình duyệt, profile/cache/ảnh trung gian và CSDL GUID trong các khối `finally`. Kết quả dọn thực tế được ghi ở cuối log; ảnh và kết quả thử được giữ lại.
