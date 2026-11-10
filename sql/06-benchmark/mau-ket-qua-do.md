# Mẫu ghi kết quả đo và so sánh A/B

Sao chép mẫu cho từng KB/TH/nhánh/bộ tham số. Số liệu để trống đến khi chạy thực tế.

## Thông tin phép đo

- Mã phép đo / mã tình huống / nhánh truy vấn:
- Người chạy / máy / ngày giờ:
- Engine / edition / compatibility / CPU / RAM / lưu trữ:
- CSDL / phiên bản dữ liệu / seed / cấu hình / số dòng liên quan:
- Phiên bản script / hash hoặc commit / file tham số:
- Đầu vào / mốc UTC và ngày UTC+7 / trạng thái đầu:
- Phạm vi: một SELECT / một thủ tục / toàn giao dịch / API:
- Bản A và các index/ràng buộc giữ nguyên:
- Bản B và đúng thay đổi cần đánh giá / file tối ưu:
- Đối soát kết quả A/B / số dòng / tập khóa / giá trị / thứ tự:
- Cache / cách gọi SSMS hoặc sqlcmd / SET options / MAXDOP / tác vụ nền:
- Cách reset / file reset / xác nhận trạng thái trước từng lượt ghi:
- File environment / file query/hash / thư mục minh chứng:

## Kết quả bản A

- Warmup: mã lượt / kết quả kiểm tra / file minh chứng: ; không tính trung vị.
- run01: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- run02: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- run03: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- run04: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- run05: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- Parse/compile ghi riêng / ghi chú nhiễu và lượt lỗi:
- Actual Plan: lượt riêng / file / toán tử chính / actual-estimated rows / cảnh báo:
- Partition thực tế đọc nếu có: toán tử / số lượng / tập partition:

## Kết quả bản B

- Warmup: mã lượt / kết quả kiểm tra / file minh chứng: ; không tính trung vị.
- run01: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- run02: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- run03: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- run04: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- run05: logical reads = ; LOB reads = ; CPU_ms = ; elapsed_ms = ; số dòng = ; đối soát = ; file = .
- Parse/compile ghi riêng / ghi chú nhiễu và lượt lỗi:
- Actual Plan: lượt riêng / file / toán tử chính / actual-estimated rows / cảnh báo:
- Partition thực tế đọc nếu có: toán tử / số lượng / tập partition:

## Chi tiết IO của từng lượt

- Mã lượt / câu lệnh hoặc phạm vi trong thủ tục:
- Bảng/index/Worktable/Workfile: tên = ; logical reads = ; LOB logical reads = .
- Thêm một bullet cho mỗi dòng IO; không cộng dòng tổng và dòng con trùng phạm vi.
- Tổng logical reads = ; tổng LOB reads = ; cách cộng = ; file Messages gốc = .

## So sánh trung vị

- Logical reads: A = ; B = ; giảm % = .
- LOB logical reads: A = ; B = ; giảm % = .
- CPU_ms: A = ; B = ; giảm % = .
- Elapsed_ms: A = ; B = ; giảm % = .
- Partition thực tế đọc nếu có: A = ; B = ; giải thích = .
- Công thức giảm: `(A-B)/A*100`; A=0 để trống phần trăm và ghi không tính được; số âm là tốn hơn. Dùng [script tổng hợp](tong-hop-trung-vi.sql) sau khi điền số thật.
- Kết luận dựa trên bằng chứng / mặt đánh đổi / giới hạn:
- Ngày review / người review / nhận xét:

Trạng thái ban đầu của mẫu: Chưa chạy, chưa có số liệu hoặc kết luận hiệu năng.
