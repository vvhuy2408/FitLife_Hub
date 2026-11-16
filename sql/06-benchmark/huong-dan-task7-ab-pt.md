# Task 7 — A/B nhỏ cho KB2 và KB6 của Vỹ

Phiên bản `task7-pt-ab-v1`, ngày 14/11/2026. Đây là hai index thử và quy trình đối soát; chưa có kết quả hiệu năng. Task 9 mới đo trên bộ dữ liệu lớn để quyết định phương án cuối. Xem [quy ước đo chung](huong-dan-do-chung.md) và [tình huống PT](task3-pt.md).

## 1. Phạm vi A và B

A dùng schema và thủ tục hiện hành, giữ PK/FK/CHECK/UNIQUE cùng hai unique filtered index chống trùng lịch. A không có hai index tên `IX_TASK7_PT_*` bên dưới. Ghi lại toàn bộ index đã có để biết A thực tế gồm những gì; script này không gỡ index của task hoặc thành viên khác.

| Phép đo | Index bổ sung ở B | Lý do thử và chi phí cần kiểm tra |
| :--- | :--- | :--- |
| KB2 đặt lịch | `IX_TASK7_PT_DaDat_MaDK` trên `LICH_HEN_PT(MaDK)`, lọc `TrangThai = N'DaDat'` | Thử giảm dữ liệu đọc khi đếm lịch giữ chỗ của đúng đăng ký. Đặt mới phải thêm mục index; hủy/hoàn thành phải bỏ mục index. Chỉ số này không thay khóa dòng đăng ký hoặc chống trùng PT/HV. |
| KB6 xem lịch | `IX_TASK7_PT_HLV_NgayTap` trên `(MaHLV, NgayTap, MaCa, MaLichHen)`, kèm `MaHV, MaDK, MaCN, TrangThai` | Thử phục vụ lịch một PT/ngày, gồm cả lịch hủy, và hạn chế lookup về `LICH_HEN_PT`. Các bảng tên hội viên, ca, đăng ký vẫn phải nối. `ORDER BY GioBatDau` có thể còn Sort; không coi thứ tự MaCa là thứ tự giờ. Index chiếm thêm dung lượng và phải duy trì trên mọi lần ghi lịch. |

B hiện thử cả hai index như một gói. Điều này có thể làm KB2 tốn thêm công ghi index lịch dạy. Nếu muốn đánh giá riêng từng index, tách thành phép thử mới, ghi rõ thay đổi và lưu script chính xác; không ghép các kết quả đó vào cùng một bảng A/B.

## 2. Áp dụng và khôi phục index

Dùng [task7-pt-ab.sql](../02-index/task7-pt-ab.sql) trên CSDL thử dành riêng cho phép đo. Mặc định `KIEM_TRA` chỉ đọc metadata. Để thay đổi, sửa bản sao có `@XacNhanCSDL = N'TEN_CSDL_THU_THUC_TE'` khớp `DB_NAME()` và chọn:

1. `KHOI_PHUC_A`: bỏ hai index của file này nếu đang có và đúng cấu trúc/dấu sở hữu. Chạy lại không có index thì không đổi gì.
2. `AP_DUNG_B`: tạo index còn thiếu, gắn dấu `FitLifeHub.Task7PTAB = task7-pt-ab-v1`. Chạy lại với đúng hai index thì không tạo trùng.
3. `KIEM_TRA`: xem index đang có; lưu metadata trước/sau vào minh chứng.

Script kiểm tra hai unique filtered index chống trùng PT/HV đang bật và đúng cấu trúc. Script từ chối thêm/bỏ nếu index thử trùng tên có cấu trúc khác, thiếu dấu sở hữu, bị disable hoặc hypothetical. Khi đó giữ nguyên index và rà với người tích hợp; không tự gắn dấu để vượt kiểm tra. Chỉ chạy lúc không có phiên thay đổi DDL/nghiệp vụ khác. Khóa ứng dụng trong script chỉ phối hợp những lượt dùng cùng script. Script quản lý transaction riêng; không bọc transaction ngoài.

Khôi phục A ở đây chỉ khôi phục hai index thử. Dữ liệu do thủ tục đặt/hoàn thành/InBody ghi phải khôi phục riêng theo mục 3. Việc thêm rồi bỏ index có thể làm cache/plan thay đổi; lưu thứ tự chạy, dùng warmup và cách gọi giống nhau cho A/B. Không xóa cache dùng chung.

## 3. Đối soát và đo trên seed nhỏ

Chuẩn bị CSDL thử từ cùng `Final.sql`, cùng seed, cùng bộ thủ tục và quyền Task 7. Ghi phiên bản/hash, mã PT/HV/đăng ký/ca, ngày tập, máy, engine và compatibility theo [ghi-moi-truong.sql](ghi-moi-truong.sql). Dùng ngày tập tương lai cho ca đặt mới. Chạy script index và các bước chuẩn bị ngoài phần thống kê.

| Phép đo | File/lệnh nghiệp vụ | Đối soát và cách đưa về đầu lượt |
| :--- | :--- | :--- |
| KB2 ca đặt hợp lệ | `dbo.sp_DatLichHenPT` với cùng đầu vào; xem [hợp đồng Task 6](../04-procedure-function/huong-dan-task6-pt.md) | Đầu lượt cùng số buổi, lịch giữ chỗ và ca trống. Sau đúng một lịch `DaDat`, không đổi bộ đếm hoặc tạo chi tiết/hoa hồng. Phục hồi CSDL thử từ cùng backup/fixture trước warmup và mỗi lượt đo, rồi đối soát trước khi EXEC. Không dùng ROLLBACK bên ngoài vì thủ tục quản lý transaction riêng. |
| KB6 ngày có lịch | Cùng `dbo.sp_XemLichDayPT` hoặc cùng SELECT [kb6-xem-lich.sql](kb6-xem-lich.sql); chọn một hình thức cho cả A/B | So từng MaLichHen và mọi giá trị, thứ tự theo `GioBatDau, MaLichHen`, giữ cả lịch hủy nếu hợp đồng trả lịch hủy. Đọc thuần nên không reset dữ liệu khi dữ liệu được giữ ổn định. |
| KB6 ngày trống | Cùng điểm gọi với ngày không có lịch | Cả A/B trả không dòng, không lộ lịch PT khác. Đây là phép đo riêng với ngày có lịch. |

Khi phục hồi từ backup/fixture, ghi rõ bản A/B của lượt đó: phục hồi dữ liệu có thể đưa index về trạng thái trong backup. Chạy `KIEM_TRA`, rồi áp dụng/khôi phục index đúng nhánh trước mỗi chuỗi đo. Không xóa lịch bằng `MAX(MaLichHen)` hoặc reset dữ liệu trên CSDL chung. MaLichHen từ IDENTITY có thể khác giữa các bản phục hồi; đối soát thêm các thuộc tính nghiệp vụ và lưu ánh xạ mã, không reseed để làm đẹp kết quả.

Chạy một warmup và năm lượt đo riêng cho A/B bằng [khung-do-chung.sql](khung-do-chung.sql). Chỉ bao phần EXEC/SELECT nghiệp vụ trong `STATISTICS IO/TIME`; ghi rõ quyền/xác thực có nằm trong phạm vi hay không. Lưu reads, LOB reads, CPU, elapsed và trung vị riêng. Thu Actual Execution Plan ở lượt riêng; xem index thực sự dùng, số dòng, lookup, Sort/spill và chênh estimated/actual rows. Không ép index để làm B thắng.

Hai ca đồng thời KB2 là kết quả kiểm thử tính đúng riêng: hai hội viên tranh cùng PT/ngày/ca và một đăng ký tranh buổi khả dụng cuối ở hai ca khác nhau. Có thể dùng [bộ thử Task 6](../../scripts/test-task6-pt.ps1) hoặc [khung hai phiên](kb2-dong-thoi.sql) sau khi gắn EXEC thật. Cả A/B đều phải giữ đúng một yêu cầu đặt thành công, không đổi bộ đếm. Lưu timestamp/DMV chứng minh chờ hoặc chồng lấn; mốc hẹn không tự chứng minh tranh khóa. Không lấy trung vị chung của phiên thành công và phiên từ chối.

Lưu kết quả nhỏ trong `minh-chung/KB2/<ma-phep-do>/` và `minh-chung/KB6/<ma-phep-do>/` theo [mẫu kết quả](mau-ket-qua-do.md). Các thư mục/mẫu này chưa phải minh chứng đã chạy. Chưa có số đo thì để trạng thái “Chưa đo”; không suy từ seed nhỏ ra p95, tải lớn hoặc phương án tối ưu cuối.

## 4. Điểm nguồn cần giữ rõ khi bàn giao

- Báo cáo mục 2.1 (ghi chú ngày 13/11) và BR-PT07 bỏ quản lý chuyên môn/chứng chỉ PT. Word Task 7 còn yêu cầu chuyên môn/chứng chỉ; triển khai mới theo báo cáo, giữ rõ khác biệt để nhóm cập nhật phân công. `Final.sql` sau merge đã bỏ `HLV_CHUYEN_MON`; phép thử index không tạo lại bảng này hoặc tự xóa bảng nếu CSDL cũ còn giữ.
- Mã lỗi riêng script A/B và các SP Task 7 Vỹ dùng `58xxx` sau merge để tránh trùng mã Task 6 mới. Lỗi A/B là `587xx`; guard transaction bên gọi vẫn dùng RAISERROR số `50000`.
- `CHINH_SACH_HOA_HONG` vẫn xuất hiện ở báo cáo RB-REL-14 và `Final.sql`; ghi chú 13/11 không nói bỏ bảng này. Hoàn thành buổi phải dùng đúng điều kiện chính sách/nguồn giá theo bản nghiệp vụ được tích hợp. File A/B không tạo chính sách hoặc tự chốt cách tính mới.
- Mẫu Task 3 cũ còn TODO và mô tả trạng thái tại ngày viết. Dùng hợp đồng/thủ tục Task 7 thực khi chạy, ghi tên và hash; không biến mô tả kỳ vọng trong mẫu thành kết quả đã đo.

Tài liệu SQL Server cho các chi tiết kỹ thuật: [filtered index và các SET option](https://learn.microsoft.com/en-us/sql/relational-databases/indexes/create-filtered-indexes?view=sql-server-ver16), [metadata extended property của index](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/extended-properties-catalog-views-sys-extended-properties?view=sql-server-ver16).
