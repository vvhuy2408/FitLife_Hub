# Lịch hẹn Spa

1. Với CSDL thử mới, chọn [Final.sql](../01-schema/Final.sql) hoặc chạy bộ script tạo bảng và FK theo hướng dẫn schema. Sau đó nạp [danh mục Spa](../../data-gen/danh-muc-dich-vu-spa.sql).
2. Tạo hồ sơ `KY_THUAT_VIEN` từ nhân sự Spa đã có và nhập từng cặp `(MaKTV, MaChuyenMon)` vào `KTV_CHUYEN_MON` theo phân công. Danh mục ba loại massage có thể nạp lại. Phân công KTV lấy từ dữ liệu nghiệp vụ.
3. Cài [thủ tục đặt hoặc đổi lịch](sp-dat-lich-hen-spa.sql), [thủ tục hủy](sp-huy-lich-hen-spa.sql) và [trigger giữ phân công](../05-trigger/trg-giu-phan-cong-lich-spa.sql) trên đúng CSDL đã chọn. Gọi thủ tục từ điểm gọi đã xác thực hội viên và truyền `MaHV` từ phiên đăng nhập. Cấp quyền ghi lịch qua thủ tục cho tài khoản ứng dụng.
4. Bán mặt hàng `GOI_DICH_VU.LoaiGoi = VeSpaLe` tại quầy, một đơn vị trên một hóa đơn riêng. Giá lấy theo danh mục bán; lịch hẹn giữ mã dịch vụ đã chọn. Xông hơi tự phục vụ nằm trong tiện ích chi nhánh.

Khi đặt mới, khai báo biến mã lịch kiểu `INT` với giá trị `NULL`, rồi truyền biến cho tham số `@MaLichSpa` kèm `OUTPUT` để nhận mã lịch. Truyền mã lịch đang Đã đặt để đổi lịch bằng chính vé đó, tại chi nhánh đã bán vé. Thủ tục áp dụng cùng mốc trước ca ít nhất hai giờ khi đổi hoặc hủy lịch. Hủy đúng hạn giải phóng vé để đặt lại và có thể chọn dịch vụ khác. Lịch đã hoàn thành vẫn chiếm vé. Ngày và ca theo giờ Việt Nam, còn thời điểm hủy lưu UTC.

`Final.sql` tạo schema mới. Với CSDL đang có dữ liệu, sao lưu trước khi nâng cấp. Cần đối soát dịch vụ thực tế cho từng lịch Spa cũ trước khi điền `MaChuyenMon` và bật `NOT NULL`/FK. Rà dữ liệu chuyên môn PT cũ trước khi chuyển danh mục sang Spa và bỏ bảng liên kết HLV. Các lịch đã phát sinh giữ dịch vụ đã ghi dù KTV sau đó ngừng được phân công.

Bộ thử `scripts/test-task6-hoi-vien.ps1` kiểm tra luồng Spa qua thủ tục trên CSDL GUID.
