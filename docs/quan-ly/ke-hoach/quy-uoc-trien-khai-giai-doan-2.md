# T03 — Quy ước lưu và ghép bài giai đoạn 2

Ngày soạn: 05/11/2026. Huy tổng hợp để nhóm đọc và thống nhất trước khi viết SQL.

## 1. Lưu file ở đâu?

Đường dẫn tính từ thư mục gốc `FitLife_Hub/`.

- `sql/01-schema/`: tạo bảng và thêm khóa ngoại (FK).
- `sql/02-index/`: chỉ mục tối ưu hiệu năng.
- `sql/03-partition/`: phân vùng dữ liệu.
- `sql/04-procedure-function/`: thủ tục và hàm.
- `sql/05-trigger/`: trigger.
- `sql/06-benchmark/`: script kiểm thử, đo hiệu năng và minh chứng.
- `data-gen/`: script sinh hoặc nạp dữ liệu; dữ liệu sinh ra để trong `data-gen/output/`.

## 2. Đặt tên thế nào?

- Tên file viết thường, không dấu, dùng gạch ngang.
- Dùng đuôi phân hệ: Huy `hoi-vien`, Vỹ `pt`, Quyên `hoa-don`, Mỹ `chi-nhanh`. Mỗi đuôi bao gồm toàn bộ bảng người đó phụ trách theo [HANDOFF](../../../HANDOFF.md).
- Mỗi người bàn giao hai file trong `sql/01-schema/`: `tables-<phan-he>.sql` và `foreign-keys-<phan-he>.sql`. Ví dụ Huy dùng `tables-hoi-vien.sql` và `foreign-keys-hoi-vien.sql`.
- File tạo bảng chứa cột, PK, UNIQUE, CHECK, DEFAULT và cột tính toán theo thiết kế; file FK chỉ bổ sung khóa ngoại. Chỉ mục bảo đảm duy nhất đi cùng phần tạo bảng; chỉ mục tăng tốc để riêng ở `02-index/`.
- Giữ tên bảng/cột theo bản báo cáo chung ở T02. Mỗi bảng có một người tạo; người tạo bảng chứa FK viết FK đó.
- Đặt tên đối tượng: `PK_<BANG>`, `FK_<BANG_NGUON>_<BANG_DICH>_<COT>`, `UQ_<BANG>_<COT>`, `CK_<BANG>_<NOI_DUNG>`, `DF_<BANG>_<COT>`, `IX_<BANG>_<COT>`. Với nhiều cột, ghi các cột theo thứ tự.

## 3. Gửi bài và kiểm tra chéo

- Mỗi người làm trên nhánh riêng, tự chạy thử rồi gửi bạn cùng cặp kiểm tra: Huy–Vỹ, Quyên–Mỹ.
- Khi gửi, ghi bốn ý: file nào; cần chạy gì trước; đã thử và kết quả ra sao; còn vướng gì. Phần chưa thử phải ghi rõ.
- Theo cách làm trong README hiện tại, người kiểm tra tạo Pull Request (đề nghị ghép nhánh) sau khi kiểm tra đạt và báo Huy để xem xét ghép vào `main`.
- Muốn đổi bảng dùng chung thì trao đổi với chủ bảng và người bị ảnh hưởng trước.

## 4. Ghép và chạy theo thứ tự nào?

- T09: Quyên ghép bộ SQL; mỗi người sửa lỗi phần mình. Huy tổng hợp hướng dẫn chạy.
- Trên CSDL thử mới: tạo đủ bảng của cả bốn người trước, sau đó mới chạy các file FK.
- T10: nạp dữ liệu theo phụ thuộc, ví dụ có hóa đơn trước khi nạp đăng ký gói tham chiếu hóa đơn đó. Huy tổng hợp thứ tự từ kế hoạch T07.
- Thủ tục, hàm, trigger và tối ưu chạy theo phụ thuộc của từng script; người viết ghi yêu cầu ở đầu file. Khi đo trước/sau, ghi rõ script tối ưu nào được áp dụng.
- Khi có đủ script, bổ sung danh sách tên file và thứ tự chạy cụ thể vào đây. Một thành viên khác dựng lại theo hướng dẫn để kiểm tra.

## 5. Lưu minh chứng và dữ liệu

- Minh chứng lưu theo KB, ví dụ `sql/06-benchmark/minh-chung/KB1/`.
- Tên mẫu: `KB1_v1_A_case01_run01_messages.txt`; plan: `KB1_v1_A_case01_plan.sqlplan`. `v1` là phiên bản dữ liệu, `A` là trước tối ưu, `B` là thêm index; `case01` là ca thử, `run01` là lần đo. Giải pháp khác phải ghi rõ trong hướng dẫn đo T08.
- Git lưu script, hướng dẫn và minh chứng nhỏ. Dữ liệu lớn/backup lưu ở thư mục dùng chung; người bàn giao ghi link và phiên bản cụ thể. Không đưa dữ liệu sinh ra, backup hoặc mật khẩu vào Git.

## 6. Khi nào xong T03?

- Huy đã có bản quy ước để gửi nhóm đọc.
- Cả nhóm thống nhất cách lưu, đặt tên, kiểm tra chéo và bàn giao; chỗ chưa rõ được bổ sung vào file này.
- Hướng dẫn chạy chi tiết được bổ sung khi có script T06/T09; kết quả chạy và minh chứng được ghi theo thực tế.

Bản này đã được soạn; chưa ghi nhận nhóm đã thống nhất hoặc đã ghép/chạy SQL.
