# Task 3 — Bộ đo chung của Huy

Phiên bản: `task3-huy-v1`, ngày 07/11/2026. Người review: Vỹ, chưa gửi/chưa có xác nhận review.

## 1. Sản phẩm bàn giao

- [khung-do-chung.sql](khung-do-chung.sql): bật/tắt STATISTICS IO/TIME và đánh dấu phạm vi một lượt.
- [ghi-moi-truong.sql](ghi-moi-truong.sql): lấy thông tin engine, compatibility, tùy chọn, số dòng metadata, index và thời điểm cập nhật statistics.
- [tong-hop-trung-vi.sql](tong-hop-trung-vi.sql): tính trung vị của 5 lượt A/B và phần trăm giảm; từ chối khi còn ô chưa có số liệu.
- [mau-ket-qua-do.md](mau-ket-qua-do.md): mẫu thông tin phép đo, kết quả từng lượt và so sánh A/B.
- [tinh-huong-kb1.md](tinh-huong-kb1.md), [tinh-huong-kb7.md](tinh-huong-kb7.md): tình huống kiểm thử thuộc phần Huy.
- [kb1-xac-thuc.sql](kb1-xac-thuc.sql): truy vấn tham chiếu chỉ đọc, dùng thử nhánh xác thực; chưa phải thủ tục check-in.
- Các truy vấn KB7: [check-in](kb7-checkin.sql), [buổi PT và đánh giá](kb7-pt-danh-gia.sql), [InBody](kb7-inbody.sql), [gói và số buổi](kb7-goi.sql).
- [mau-tinh-huong.md](mau-tinh-huong.md): mẫu chi tiết dùng chung cho cả nhóm.

Nguồn phân công: [Task mức vật lí](https://docs.google.com/document/d/1h3XpW390-X94S38uXVKm8uXky6ogvPOZkra0vC9Hn1M) và [sườn Task 3](https://docs.google.com/document/d/181O7YJMtVcEyHoHdaLj-dUkgFrXYTpSa4t3zQFfEEio/edit), đọc ngày 07/11/2026. Thiết kế theo [báo cáo chung](../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md), đặc biệt RB-REL-01, BR-REV01–04, từ điển và mục 5.1.1/5.1.3. Sườn mới dùng 1 lượt làm nóng + 5 lượt đo; đề xuất 7 lượt trong handoff cũ không áp dụng cho bộ này.

## 2. Chuẩn bị một phép đo

- Chọn CSDL thử đã ghép DDL và nạp dữ liệu hợp lệ. Không chạy trực tiếp trên CSDL đang phục vụ nghiệp vụ.
- Ghi mã phép đo, KB, mã tình huống, nhánh truy vấn, phạm vi, mốc thời gian, tham số, phiên bản dữ liệu/seed và script/hash. Chạy `ghi-moi-truong.sql` ngoài phần đo; tự bổ sung CPU/RAM/ổ đĩa và tác vụ nền.
- Bản A giữ đủ PK/FK/UNIQUE/CHECK/default và unique index nghiệp vụ. Bản B dùng cùng dữ liệu/đầu vào, chỉ thêm giải pháp được ghi rõ. Chưa có script tối ưu thì chưa được gọi lần chạy thứ hai là B.
- Kiểm tra kết quả nghiệp vụ trước khi đo. Lưu tập khóa, số dòng, giá trị và thứ tự theo ORDER BY; A/B phải tương đương. Chỉ so số dòng hoặc CHECKSUM không đủ chứng minh nội dung giống nhau.
- File truy vấn mẫu còn `@MaHV`, QR, thiết bị hoặc thời điểm NULL sẽ báo lỗi. Sao chép thành file riêng cho từng bộ tham số, điền mã thật từ dữ liệu, lưu file/hash cùng minh chứng; không mặc định mã 1 là mã thật của nhóm.
- Không có dữ liệu/thủ tục cần thiết: ghi `Chưa chạy — thiếu ...`; vẫn hoàn thành mô tả tình huống. Không thay dữ liệu thiếu bằng số đo giả.

## 3. Thứ tự chạy trong SSMS

- Mở file truy vấn đã điền tham số, chọn đúng CSDL và dùng cùng một kết nối cho một chuỗi đo. Chạy các SET options đầu `khung-do-chung.sql` để thống nhất môi trường, đặc biệt ARITHABORT và các tùy chọn unique filtered index.
- Tắt Include Actual Execution Plan và Live Query Statistics khi thu thời gian. Chạy một lượt làm nóng, không đưa vào bảng 5 lượt.
- Bật `SET STATISTICS IO ON; SET STATISTICS TIME ON;`, chạy đúng truy vấn hoặc lệnh gọi thủ tục cần đo rồi tắt bằng `SET STATISTICS IO OFF; SET STATISTICS TIME OFF;`. Có thể dùng khung SQLCMD ở mục 4 để bao đúng file.
- Lưu toàn bộ tab Messages và Results của mỗi lượt. Ghi mã tình huống, nhánh, tham số và `run01` đến `run05`; giữ cả lượt chậm, không chọn riêng lượt nhanh.
- Với đọc thuần, không đổi dữ liệu giữa các lượt. Với ghi dữ liệu, khôi phục và đối soát trước từng lượt, kể cả sau warmup; chạy reset và truy vấn đối soát ngoài phần đo.
- Lặp đủ 5 lượt. Lấy trung vị riêng từng chỉ số: sắp 5 giá trị và lấy giá trị thứ ba. Không chọn một lượt làm đại diện đồng thời cho cả reads/CPU/elapsed.
- Thu Actual Plan bằng lượt riêng theo mục 6. Nếu lượt lấy plan có ghi dữ liệu thì cũng phải chuẩn bị và khôi phục trạng thái như lượt đo.
- Làm lại cùng quy trình cho B. Giữ engine/máy/settings/dataset/cách gọi/đầu vào tương đương. Nếu thay nhiều yếu tố, ghi rõ đó là phép thử kết hợp.

## 4. Chạy bằng khung SQLCMD

Khung dùng lệnh `:r` để chèn file trực tiếp, tránh thêm lớp EXEC động vào phạm vi thời gian. Trong SSMS cần bật Query → SQLCMD Mode và thêm hai dòng sau ở đầu một bản sao của khung; dùng đường dẫn tuyệt đối:

```sql
:setvar QueryFile "D:\duong-dan-thuc-te\KB7-TH01-checkin.sql"
:setvar NhanLuot "KB7_v1_A_TH01_CHECKIN_run01"
```

Hoặc dùng PowerShell từ thư mục gốc repository, thay tên CSDL và đường dẫn file đầu vào thực tế:

```powershell
$khung = (Resolve-Path 'sql/06-benchmark/khung-do-chung.sql').Path
$query = (Resolve-Path 'duong-dan-file-da-dien-tham-so.sql').Path
$tag = 'KB7_v1_A_TH01_CHECKIN_run01'
$outDir = 'sql/06-benchmark/minh-chung/KB7/phep-do-moi'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$outFile = Join-Path $outDir ($tag + '_messages.txt')
if (Test-Path -LiteralPath $outFile) { throw 'File da ton tai; dung ma phep do moi.' }
& sqlcmd -S localhost -d TEN_CSDL_THU -E -C -b -f 65001 -y 0 `
    -i $khung -v "QueryFile=`"$query`"" "NhanLuot=`"$tag`"" -o $outFile
if ($LASTEXITCODE -ne 0) { throw 'Luot do loi; khong dua vao trung vi.' }
```

- Dùng tag chỉ có chữ, số, dấu gạch dưới/gạch ngang. File đầu vào không được gọi lại khung đo, đổi CSDL, tự bật/tắt statistics hoặc chứa bước reset.
- Với biến `QueryFile` trong khung hiện tại, dùng đường dẫn không chứa khoảng trắng. Nếu cần đường dẫn có khoảng trắng, tạo bản sao khung và thay dòng `:r $(QueryFile)` bằng đường dẫn thật có dấu ngoặc kép, ví dụ `:r "D:\Thu muc thu\query.sql"`; lưu bản sao cùng minh chứng.
- File `-o` của sqlcmd chứa cả kết quả và Messages; ghi rõ loại minh chứng kết hợp này trong mẫu. Với SSMS, có thể lưu riêng `_messages.txt` và `_result.txt`.
- Mỗi lần gọi sqlcmd mở một session mới; data cache/plan cache có thể vẫn được dùng chung. Ghi cách gọi này và dùng giống nhau cho A/B; không trộn số đo SSMS và sqlcmd trong cùng so sánh.
- Dùng tag `_warmup` cho lượt không tính, rồi `_run01` đến `_run05`. Nếu lệnh lỗi, dừng và giữ log lỗi; khung không tự chạy tiếp hoặc tự reset dữ liệu. Sau lỗi trong SSMS, tắt statistics trước khi làm việc khác.

## 5. Đọc chỉ số và tổng hợp

- Logical reads là số trang đọc từ data cache, không phải số dòng hoặc số byte. Lưu từng dòng IO theo bảng/index và cả Worktable/Workfile nếu có; ghi rõ phạm vi cộng tổng.
- Ghi LOB logical reads riêng, đặc biệt khi dùng kiểu LOB/columnstore. Không bỏ LOB rồi kết luận tổng IO đã giảm.
- Chỉ lấy CPU/elapsed của phần execution đang đo. Giữ thời gian parse/compile trong minh chứng nhưng ghi riêng. Thủ tục nhiều câu lệnh có thể có dòng tổng và dòng con; không cộng tổng thủ tục thêm một lần với các câu con. Nếu chưa xác định được dòng tương ứng, để trống số tổng và nhờ review.
- CPU có thể lớn hơn elapsed khi chạy song song. Giá trị 0 ms có thể do độ phân giải; không tự thay bằng 1 ms. Thời gian SQL không bao gồm toàn bộ API, mạng và thao tác cổng.
- Điền số thật vào `tong-hop-trung-vi.sql`, mỗi lần chỉ một KB/TH/nhánh/bộ tham số/máy/dataset. Script tính `(A-B)/A*100`; số âm là tốn hơn, A bằng 0 trả NULL và giải thích không tính được phần trăm.
- Quy ước này là phép đo warm cache: một warmup, năm lượt đo. Không chạy DBCC DROPCLEANBUFFERS/FREEPROCCACHE trên máy dùng chung; cold-cache là phép thử riêng cần ghi rõ môi trường và cách làm.
- Năm lượt không đủ để kết luận p95, tải giờ cao điểm hay khả năng chịu nhiều người đồng thời. Không suy số request/giây từ số session.

## 6. Lấy Actual Execution Plan

- Dùng cùng file/tham số/settings với phép đo, chuẩn bị lại trạng thái nếu có ghi. Trong SSMS bật Query → Include Actual Execution Plan (`Ctrl+M`), thực thi và mở tab Execution Plan.
- Bấm phải vùng plan → Save Execution Plan As, lưu `.sqlplan`; ảnh chụp chỉ bổ sung, không thay file plan. Cần quyền thực thi câu lệnh và SHOWPLAN trên các CSDL được tham chiếu.
- Ghi toán tử Seek/Scan, index dùng, actual/estimated rows, lookup, sort, spill/cảnh báo và số lần thực thi. Estimated cost không phải thời gian đã đo; Seek không tự chứng minh nhanh hơn Scan.
- Nếu thử partition, xem thuộc tính Runtime Partition Summary/Partitions Accessed tại toán tử đọc bảng/index phân vùng; ghi số và tập partition thực tế. Không lấy tổng partition đã tạo để thay số partition được đọc.
- Lưu plan riêng từng nhánh nếu một file có nhiều SELECT. Plan không có số liệu runtime thì ghi là Estimated Plan, không gọi là Actual Plan.

## 7. Khôi phục các tình huống ghi dữ liệu

- Chủ phân hệ cung cấp script reset sau khi có thủ tục thật; liệt kê bảng, số dư, trạng thái và truy vấn kiểm tra trước/sau. Không mặc định ROLLBACK bọc ngoài dùng được cho thủ tục có transaction riêng hoặc tác động bên ngoài SQL.
- KB1 toàn giao dịch: có thể dùng CSDL thử phục hồi từ cùng backup/fixture, hoặc reset đúng các dòng log của lượt thử theo mã trả về sau khi chủ thủ tục xác nhận. Không xóa theo MAX(MaCheckIn) trên CSDL có phiên khác.
- Sau reset, kiểm tra log/phần nghiệp vụ và số buổi khớp trạng thái đầu. IDENTITY có thể có khoảng trống sau rollback; không đòi số ID liên tục hoặc reseed để che khoảng trống.
- Tình huống bị từ chối phải giữ nguyên dữ liệu nghiệp vụ. Đo trường hợp từ chối riêng trường hợp thành công; không đưa thời gian lỗi vào trung vị thành công.

## 8. Lưu minh chứng và review

- Thư mục: `sql/06-benchmark/minh-chung/KB1/` đến `KB8/`; thêm thư mục mã phép đo để không ghi đè lần trước.
- Tên: `KBx_<dataset>_<A/B>_THnn_<nhanh>_runmm_messages.txt`, `_result.txt`; plan: `KBx_<dataset>_<A/B>_THnn_<nhanh>_plan.sqlplan`. Các chuỗi trên là mẫu tên, chưa phải file đã có.
- Lưu thêm manifest, script tham số/hash, script tối ưu/hash, thông tin môi trường, đối soát A/B và ghi chú tác vụ nền. Không đưa backup/dữ liệu lớn hoặc mật khẩu vào Git.
- Vỹ review bộ đo và KB1/KB7; Huy review KB2/KB6 khi có phần bàn giao của Vỹ. Chưa ghi nhận việc gửi, nhận xét hoặc chấp thuận review.

Tài liệu kỹ thuật: [STATISTICS IO](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-statistics-io-transact-sql?view=sql-server-ver16), [STATISTICS TIME](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-statistics-time-transact-sql?view=sql-server-ver16), [Actual Plan](https://learn.microsoft.com/en-us/sql/relational-databases/performance/display-an-actual-execution-plan?view=sql-server-ver16), [lưu plan](https://learn.microsoft.com/en-us/sql/relational-databases/performance/save-an-execution-plan-in-xml-format?view=sql-server-ver16).

## 9. Kiểm tra bộ công cụ

- Tám file SQL đã qua Microsoft ScriptDom `TSql160Parser` cho cú pháp SQL Server 2022; riêng lệnh điều khiển SQLCMD được kiểm tra bằng sqlcmd thật.
- Ngày 07/11/2026, [test-bo-do.ps1](../../scripts/test-bo-do.ps1) đạt 28 kiểm tra trên SQL Server 2025 `17.0.1145.4` với compatibility level 160. Script xóa CSDL thử sau khi chạy.
- Dùng DDL hiện có của Huy/Vỹ và bốn bảng ngoài phân hệ giả lập, chỉ nạp ít bản ghi tổng hợp để kiểm tra công cụ. Đã thử biên ngày UTC+7, lọc hội viên, buổi chưa đánh giá, nhiều lần đo InBody, các nhánh AUTH, bảo toàn log/số buổi, thiếu tham số, tính trung vị và mẫu chưa có số liệu.
- Khung SQLCMD đã xuất đủ BEGIN/END, logical reads, CPU time và elapsed time. Số kiểm tra đạt không phải số tình huống nghiệp vụ của nhóm đã được nghiệm thu.
- Chưa đo A/B trên dữ liệu nhóm/bộ lớn, chưa chạy thủ tục check-in FULL hoặc API phân quyền, chưa thu Actual Plan bằng SSMS, chưa thử tải/đồng thời và chưa có Vỹ review. Các ô kết quả nghiệp vụ/hiệu năng vẫn để trống.
- Ngày 09/11/2026, bộ kiểm thử sau khi sửa đạt **33 kiểm tra** trên CSDL thử. Các ca bổ sung kiểm tra lọc PT/InBody cho hai hội viên, trung vị từng chỉ số với dữ liệu xáo trộn và thời điểm hết hạn gói qua nửa đêm giờ Việt Nam. Sáu lỗi SQL cố tình đưa vào bản sao đều bị bài kiểm thử phát hiện.

Chạy lại kiểm tra công cụ từ thư mục gốc repo, bằng tài khoản có quyền tạo/xóa CSDL thử:

```powershell
./scripts/test-bo-do.ps1 -ServerInstance localhost
```
