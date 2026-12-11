# API hội viên, check-in và Spa

API có tiền tố `/api`; dùng cookie đăng nhập hoặc token Bearer tương thích. Danh tính, vai trò và chi nhánh được đối chiếu từ CSDL; không nhận danh tính tự khai từ body/query. Cài đặt theo [hướng dẫn đăng nhập](dang-nhap-demo.md).

## Hội viên và thẻ

- `GET /identity/session`: danh tính nghiệp vụ hiện tại.
- `GET /hoi-vien`, `POST /hoi-vien`: lễ tân đọc/tạo hồ sơ hội viên CN01; tạo Loyalty cùng hồ sơ, cấp thẻ bằng thao tác riêng.
- `POST /hoi-vien/:maHV/the`: cấp, khóa, mở hoặc cấp lại thẻ theo trạng thái hiện tại.
- `GET /hoi-vien/tim-ten`, `GET /hoi-vien/tra-cuu`: tìm sơ bộ theo tên và tra cứu chính xác CN07; mã QR là dữ liệu từ thẻ, không phải danh tính người gọi.
- `GET /hoi-vien/:maHV/dang-ky`: các gói của chính hội viên.
- `GET /hoi-vien/:maHV/check-in`, `/buoi-tap`, `/inbody`: lịch sử của chính hội viên theo khoảng ngày hợp lệ.
- `POST /buoi-tap/:maBuoiTap/danh-gia`: đánh giá PT của buổi hoàn thành thuộc mình; kiểm sao và trạng thái tại API/SQL.

## Check-in và chăm sóc

- `GET /check-in/thiet-bi`: cổng được phép vận hành.
- `POST /check-in`: body `{MaQR,MaThietBi}`; kiểm thẻ, quyền gói, chi nhánh và ghi kết quả qua thủ tục SQL.
- `GET /check-in/log`: nhật ký theo cổng trong phạm vi được phép.
- `GET /check-in/theo-gio?ngay=YYYY-MM-DD&tuGio=0&denGio=24&trang=1`: CN04, lượt vào theo giờ Việt Nam, khung `[từ,đến)`, không phải số người đang có mặt.
- `GET /check-in/can-cham-soc?trangSapHet=1&trangVang=1`: CN05, nhóm sắp hết gói và vắng lâu. Quản lý chỉ xem phạm vi chi nhánh đã xác thực.

CN05 giữ quy ước của thủ tục hiện hành: Trọn gói theo chi nhánh hồ sơ, PT theo chi nhánh gói. Tổng số đăng ký khác tổng số hội viên duy nhất. Phân trang tại API, mỗi trang 50 dòng; không dùng đây làm chứng cứ đo hiệu năng dữ liệu lớn.

## Spa và gia hạn

- `GET /spa/dich-vu`, `/spa/ve`, `/spa/lich`, `/spa/ca-trong`: dịch vụ, vé đã mua, lịch của mình và ca còn trống.
- Các thao tác đặt, đổi và hủy lịch dùng route trong `src/modules/spa/router.mjs`; kiểm quyền sở hữu, chuyên môn và hạn hủy tại API/SQL.
- CN03 gia hạn dùng lại `/ban-goi/*`, danh tính hội viên lấy từ phiên. Thanh toán mô phỏng; không có gateway thật.

## Kết quả và lỗi

Thành công trả `{data: ...}`; lỗi trả `{error: {code,message}}`. Giữ tên cột và mã nghiệp vụ SQL. Không tự gửi lại lệnh ghi khi mất phản hồi; đọc lại trạng thái hoặc đối chiếu hóa đơn trước khi tiếp tục. Đổi phiên/bộ lọc phải bỏ phản hồi đọc cũ.

Kiểm thử bằng `npm test` tại backend và frontend. Các lệnh `test:sql:cn01`, `test:sql:cn07`, `test:sql:cn06`, `test:sql:cn03`, `test:sql:cn04-cn05` cần SQL Server và tạo CSDL riêng; các lệnh `test:browser:*` cần thêm trình duyệt. Xem README backend để cấu hình và giới hạn bản source riêng.
