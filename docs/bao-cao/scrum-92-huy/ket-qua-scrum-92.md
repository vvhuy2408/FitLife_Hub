# SCRUM-92 · Kiểm thử và chốt demo local

Lượt ngày 27/11 đạt **7/7 ca** qua Edge, API thật và CSDL thử riêng trên SQL Server 2025. [Kết quả mới ngày 28/11 trên SQL Server 2022, sau sửa nhãn giờ và bổ sung ca từ chối](2026-11-28/ket-qua.md).

## Môi trường

- Bản `main` tại commit `bf087a28d97ef3e5bab2b1eaf539b1b12b60645d`, kiểm thử ngày 27/11/2026 theo giờ Việt Nam. [Commit trên GitHub](https://github.com/vvhuy2408/FitLife_Hub/commit/bf087a28d97ef3e5bab2b1eaf539b1b12b60645d)
- Microsoft Edge, SQL Server 2025 Standard Developer `17.0.1155.3`, compatibility level `160`. CSDL thử `FitLife_Task7_Scrum92_6056fded` dùng seed nhỏ chung và các script SQL đã merge cho bán gói, check-in và PT.
- Đăng nhập qua form chung bằng một tài khoản lễ tân và hai tài khoản hội viên. Mỗi tài khoản dùng phiên cookie riêng, bật `HttpOnly` và `SameSite=Strict`.
- Phạm vi theo phần Huy của Task 8, gồm ca nối màn bán gói của Quyên và ca dùng thủ tục đánh giá của Vỹ. [Docs Task mức vật lí](https://docs.google.com/document/d/1h3XpW390-X94S38uXVKm8uXky6ogvPOZkra0vC9Hn1M/edit)

## Kết quả và minh chứng

- **1. Gói hết hạn.** Quét QR của hội viên `6` tại cổng `1` khi đăng ký `1` đã hết hạn. Giao diện báo từ chối với mã `GOI_KHONG_DU_DIEU_KIEN`. Số log của hội viên vẫn là `0`. [Ảnh gói hết hạn](images/01-goi-het-han.png)
- **2. Mua gói mới qua web.** Lễ tân mua Trọn gói 3 tháng cho hội viên `6` với số tiền `1.200.000 đ`. SQL có hóa đơn `47`, một dòng gói và đúng một đăng ký mới `8` liên kết hóa đơn, hiệu lực từ `27/11/2026` đến `27/02/2027`. [Ảnh hóa đơn](images/02-hoa-don-goi-moi.png)
- **3. Quét lại sau khi mua.** Cùng QR và cổng `1` trả `OK`. SQL có đúng một log mới `9`, thuộc hội viên `6`. [Ảnh check-in sau khi mua](images/03-check-in-goi-vua-mua.png)
- **4. Check-in bằng gói PT.** Hội viên `2` còn buổi PT và quét tại đúng chi nhánh. Cổng trả `OK` và SQL thêm đúng một log `10` của hội viên `2`. [Ảnh check-in gói PT](images/03b-check-in-goi-pt.png)
- **5. Lịch sử hội viên `6`.** Web và API chỉ trả log `9`, trùng với SQL trong khoảng ngày đã chọn. Dùng phiên `6` xem lịch sử của hội viên `2` trả HTTP `403`. [Ảnh lịch sử hội viên 6](images/04-lich-su-hoi-vien-6.png)
- **6. Lịch sử hội viên `2`.** Web và API chỉ trả log `10`, trùng với SQL. Dùng phiên `2` xem lịch sử của hội viên `6` trả HTTP `403`. [Ảnh lịch sử hội viên 2](images/05-lich-su-hoi-vien-2.png)
- **7. Đánh giá PT và xem InBody.** Hội viên `2` gửi `5/5` cho buổi tập `2` và nhận HTTP `201`. SQL lưu đúng một đánh giá `1` với nội dung đã nhập. UI hiển thị trạng thái đã đánh giá và hai bản ghi InBody `2`, `3` của hội viên `2`. [Ảnh đánh giá và InBody](images/06-danh-gia-va-inbody.png)

Xem [kết quả đối soát SQL và API](doi-soat-sql.json) để kiểm tra ID, thời điểm, số dòng và phản hồi từng ca.

## Kiểm tra bổ sung và phạm vi

- `npm.cmd run test:huy` đạt `16/16`. `npm.cmd run build` thành công. Vite cảnh báo một chunk vượt `500 kB` sau khi minify.
- Lượt chạy này dùng ô nhập mã QR của demo local và SQL Server 2025. Việc xác nhận camera vật lý, chạy trên SQL Server 2022 và tổng duyệt demo đủ năm vai trò nằm ngoài phạm vi đã kiểm thử.
- CSDL thử được giữ lại để đối chiếu. Backend và frontend thử đã dừng, tài khoản đăng nhập tạm đã được bỏ khỏi thư mục kết quả.
