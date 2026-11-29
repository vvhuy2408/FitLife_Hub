# SCRUM-92 · Kết quả review ngày 28/11/2026

Phần Huy đạt 11/11 ca. Đã sửa nhãn giờ, chụp lại bảy ảnh và bổ sung đối soát SQL có thời điểm. Kết quả sẵn sàng để Vỹ review.

## Phiên bản và môi trường

- Commit code và runner đã kiểm thử là 3fbb171b6708978f35540fe70e9f28e75f578d19 trên task-08/huy, sau khi ghép main 7e84051 và sửa nhãn giờ tại 912d944. Các file minh chứng được commit sau lượt thử.
- Engine SQL Server 2022 Developer 16.0.1000.6, compatibility 160. Server localhost\MSSQL2022, Windows Authentication.
- CSDL FitLife_Task7_Scrum92_SQL2022_0bb81e11_review dùng seed nhỏ chung của Task 5 và thủ tục Task 7/8. Fixture chuẩn bị hai buổi PT hoàn thành ngày 27/11 và ba bản ghi InBody.
- Bảy ca chính chạy qua Edge, form đăng nhập chung, cookie, Vite, Express và SQL thật. Các ca từ chối đánh giá dùng HTTP trong phiên cookie đã đăng nhập trên trình duyệt. Ca chặn chi tiết lịch chưa hoàn thành gọi SQL trực tiếp.

## Kết quả

- PASS · Gói hết hạn bị từ chối và không thêm nhật ký.
- PASS · Lễ tân mua gói mới qua web và SQL có đúng hóa đơn/đăng ký.
- PASS · Cùng QR được vào ngay sau khi mua và SQL có đúng một log mới.
- PASS · Hội viên đối chứng dùng gói PT tại đúng chi nhánh, có log riêng.
- PASS · Lịch sử đúng hội viên 6 và truy cập lịch sử tài khoản kia trả 403.
- PASS · Lịch sử đúng hội viên 2 và truy cập lịch sử tài khoản kia trả 403.
- PASS · Đánh giá PT lưu đúng buổi và InBody hiển thị hai dòng đúng hội viên.
- PASS · Đánh giá lặp trả 409/58206 và SQL giữ nguyên.
- PASS · Đánh giá buổi của hội viên khác trả 403/58204 và SQL giữ nguyên.
- PASS · Buổi chưa hoàn thành chưa có mã buổi để đánh giá, API từ chối mã chưa tồn tại.
- PASS · SQL chặn tạo chi tiết cho lịch chưa hoàn thành bằng 58602, không tạo thêm buổi/đánh giá.

- Check-in PT giữ MaDK 6 ở 11 buổi trước và sau. Bước chuẩn bị buổi hoàn thành trước đó đã giảm từ 12 xuống 11.
- Hóa đơn mới 47 và đăng ký 8 thuộc hội viên 6. Quét lại sau mua tạo log 9. Check-in PT hội viên 2 tạo log 10.
- Đánh giá buổi 2 tạo đúng một dòng 5/5. Đánh giá lặp trả 409/58206, sai hội viên trả 403/58204. Toàn bộ dữ liệu đánh giá giữ nguyên sau các lần từ chối.
- Lịch 3 còn DaDat và chưa có MaBuoiTap. API danh sách buổi hoàn thành chỉ trả buổi 2. API đánh giá từ chối mã buổi chưa tồn tại bằng 404/58202. SQL chặn thêm chi tiết cho lịch DaDat bằng 58602, lịch vẫn DaDat, số chi tiết của lịch vẫn 0 và tổng đánh giá vẫn 1.
- Ca lịch chưa hoàn thành phản ánh dữ liệu hợp lệ của hệ thống. Nhánh phòng vệ 58205 của SP dành cho trường hợp có chi tiết buổi gắn lịch chưa hoàn thành chưa được thực thi trong lượt này.

## Bằng chứng SQL và ảnh

- [JSON đối soát](doi-soat-sql.json) lưu 27 lần thực thi SQL, câu truy vấn, tham số bind, kết quả và thời điểm từ server. Với truy vấn literal, giá trị nằm trực tiếp trong câu SQL.
- Mỗi ảnh có danh sách ID truy vấn đối soát và thời điểm bắt đầu/kết thúc chụp. Đã xác nhận các truy vấn liên quan hoàn tất trước khi chụp. Timestamp kết thúc bằng Z dùng UTC, giờ hiển thị trên web dùng UTC+7.
- Dữ liệu InBody được so sánh trực tiếp giữa SQL và API trước ảnh. Nhãn kết quả quét, nhật ký cổng và lịch sử hội viên đều là “Giờ vào (UTC+7)”.

- [images/01-goi-het-han.png](images/01-goi-het-han.png) · SQL IDs 1, 2, 3, 4 · chụp 2026-11-28T09:49:40.510Z.
- [images/02-hoa-don-goi-moi.png](images/02-hoa-don-goi-moi.png) · SQL IDs 5, 6, 7, 8 · chụp 2026-11-28T09:49:41.291Z.
- [images/03-check-in-goi-vua-mua.png](images/03-check-in-goi-vua-mua.png) · SQL IDs 9 · chụp 2026-11-28T09:49:41.760Z.
- [images/03b-check-in-goi-pt.png](images/03b-check-in-goi-pt.png) · SQL IDs 10, 11, 12, 13 · chụp 2026-11-28T09:49:42.105Z.
- [images/04-lich-su-hoi-vien-6.png](images/04-lich-su-hoi-vien-6.png) · SQL IDs 14 · chụp 2026-11-28T09:49:44.192Z.
- [images/05-lich-su-hoi-vien-2.png](images/05-lich-su-hoi-vien-2.png) · SQL IDs 15 · chụp 2026-11-28T09:49:44.437Z.
- [images/06-danh-gia-va-inbody.png](images/06-danh-gia-va-inbody.png) · SQL IDs 16, 17, 18 · chụp 2026-11-28T09:49:45.134Z.

## Log và kiểm tra hồi quy

- [Log nạp CSDL](nap-csdl.log), [log browser/API/SQL](browser-console.log), [manifest](manifest.json).
- [Backend](backend-tests.log) đạt 34/34. [Frontend](frontend-tests.log) đạt 21/21. [Build](frontend-build.log) thành công, còn cảnh báo bundle 751 kB vượt 500 kB.
- [Hướng dẫn chạy lại](chay-lai.md) ghi thư mục làm việc, seed, lệnh chạy và vị trí đầu ra. Runner trong scripts/scrum92-browser.mjs.

## Đối chiếu kết quả cũ và phạm vi

- [Lượt ngày 27/11](../ket-qua-scrum-92.md) chạy main bf087a2 trên SQL Server 2025. Bộ ngày 28/11 này xác nhận riêng engine SQL Server 2022 và code sau sửa nhãn.
- CSDL thử được giữ lại cùng hóa đơn, log, đánh giá và lịch mới để đối chiếu. Backend, frontend thử và trình duyệt đã đóng, file tài khoản tạm đã xóa.
- Tổng duyệt năm vai trò, camera vật lý và đo A/B cần các lượt kiểm thử tương ứng.
