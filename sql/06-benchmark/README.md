# Task 3 — Phần Huy

Phiên bản `task3-huy-v1`, cập nhật 07/11/2026. Bộ chuẩn bị đã được soạn và kiểm tra công cụ cô lập; chưa có số đo hiệu năng của đồ án hoặc xác nhận review của Vỹ.

- Bắt đầu từ [hướng dẫn bộ đo chung](huong-dan-do-chung.md): file SQL, cách chạy, 1 warmup + 5 lượt đo, Actual Plan, reset và minh chứng.
- Phần cần Huy bàn giao: [KB1 — Check-in](tinh-huong-kb1.md), [KB7 — Lịch sử](tinh-huong-kb7.md), [mẫu kết quả A/B](mau-ket-qua-do.md) và [mẫu tình huống dùng chung](mau-tinh-huong.md).
- Các truy vấn mẫu còn mã thật để NULL sẽ báo lỗi rõ; điền từ manifest dữ liệu trước khi chạy. Không tự coi mã bản ghi của kiểm tra công cụ là mã dùng chung của nhóm.
- Bước còn phụ thuộc: dữ liệu nhỏ hợp lệ, thủ tục check-in thật, thông tin người gọi xác thực và Vỹ review. Bộ SQL này không thay thế Task 4 ghép CSDL, Task 5 dữ liệu hay Task 6 thủ tục nghiệp vụ.
- Phân công, tiến độ và ghi chú review theo dõi trên [Task mức vật lí](https://docs.google.com/document/d/1h3XpW390-X94S38uXVKm8uXky6ogvPOZkra0vC9Hn1M) và [tài liệu Task 3](https://docs.google.com/document/d/181O7YJMtVcEyHoHdaLj-dUkgFrXYTpSa4t3zQFfEEio/edit). Các file Markdown trong repo lưu mô tả kiểm thử chi tiết đi cùng SQL để theo dõi cùng phiên bản. Không lưu file ghi chú rà soát riêng trong repo.

## Script chuẩn bị phần Vỹ — KB2/KB6

- Bắt đầu từ [hướng dẫn Task 3 phần PT](huong-dan-task3-pt.md) và [10 tình huống KB2/KB6](task3-pt.md).
- Chỉ đọc: [kiểm tra đầu vào KB2](kb2-kiem-tra-dau-vao.sql), [xem lịch PT](kb6-xem-lich.sql), [kiểm tra đầu vào KB6](kb6-kiem-tra-dau-vao.sql), [chụp trạng thái trước/sau](pt-chup-trang-thai.sql).
- Khung chờ thủ tục thật: [gọi một thao tác](pt-goi-nghiep-vu-mau.sql), [hai phiên tranh ca PT hoặc buổi khả dụng cuối của một đăng ký](kb2-dong-thoi.sql). Mặc định dừng, chưa có lệnh EXEC nghiệp vụ. Các truy vấn kiểm tra/bản chụp nằm ngoài phần đo; khi gọi thật dùng SET options theo bộ Huy.
- Các mã để NULL phải được điền từ dữ liệu nhỏ. Script chuẩn bị không thay thế thủ tục, xác thực hoặc khôi phục dữ liệu; chưa có kết quả nghiệp vụ, hiệu năng hoặc kiểm thử đồng thời của phần Vỹ.
