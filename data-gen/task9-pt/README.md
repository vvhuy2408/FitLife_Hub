# Task 9 — Vỹ: dữ liệu PT và InBody bàn giao Quyên

Phạm vi bộ sinh theo yêu cầu ngày 23/11/2026: sinh lịch PT, buổi tập và InBody cho KB2/KB6; bàn giao script, số dòng và mã mẫu. [Bộ đo riêng](../../sql/06-benchmark/task9-pt/README.md#10-chốt-kỹ-thuật-ngày-29112026) đã xác nhận và chốt gói B ngày 29/11, dùng lại bộ PT lớn này; mục 5.1.2/5.2.1 của [báo cáo](../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md) dùng số liệu chốt, chờ Huy review. Bộ sinh và bàn giao dữ liệu không được tạo lại chỉ để đổi nhãn kết quả.

[Bộ đo KB2/KB6](../../sql/06-benchmark/task9-pt/README.md) đã đối soát và đo lượt đầu trên bộ lớn ngày 26/11/2026, giữ hai unique filtered index. Có 20 mẫu đo, 26 Actual Plan và kết quả riêng hai ca đồng thời; dữ liệu/index đã khôi phục sau chạy.

## 1. File bàn giao và thứ tự chạy

| File | Công dụng |
| --- | --- |
| [tao-task9-pt.ps1](../../scripts/tao-task9-pt.ps1) | Chọn chế độ, nhận mã nền, chạy sinh/đối soát và xuất kết quả |
| [lay-schema-thu.ps1](../../scripts/lay-schema-thu.ps1) | Phụ thuộc của runner; đọc/xác thực thân DDL khi dựng CSDL GUID thử từ `Final.sql` |
| [sinh-pt.sql](sinh-pt.sql) | Sinh dữ liệu PT theo tập trong một giao dịch; không tạo dữ liệu nền chung |
| [doi-soat.sql](doi-soat.sql) | 17 phép đối soát sau nạp, chỉ đọc |
| [fixture-nen.sql](fixture-nen.sql) | Nền tổng hợp dùng riêng để kiểm chứng bộ sinh trong CSDL GUID trống |

Chạy từ gốc repository bằng Windows PowerShell 5.1 và Windows Authentication. Bộ sinh nhận SQL Server 2022 (`16.x`), compatibility `160`, hoặc SQL Server 2025 (`17.x`), compatibility `160`/`170` ([bảng phiên bản và compatibility của Microsoft](https://learn.microsoft.com/en-us/sql/t-sql/statements/alter-database-transact-sql-compatibility-level?view=sql-server-ver17)). `ThuNho`/`BoLon` vẫn tạo CSDL ở mức `160`; `Ghep` giữ nguyên mức của CSDL đích. Mặc định instance `.\MSSQL2022`; đổi `-ServerInstance` nếu máy khác. Không cần Python hoặc thư viện cài thêm.

Bổ sung ngày 26/11/2026 theo yêu cầu gỡ chặn ghép dữ liệu trên SQL Server `17.x`: đã mở kiểm tra môi trường trong bộ sinh. Khi rà nhánh ngày 27/11, [kết quả bộ chung do Quyên bàn giao](../task9-hoa-don/ket-qua-bo-lon.json) đã ghi nhận `Status=PASS`, `PT.Status=PASS` trên `17.0.1000.7`, compatibility `160`. Đây là kết quả trên máy Quyên theo tệp bàn giao, không phải lượt chạy lại trên máy Vỹ. Bộ đo riêng `do-task9-pt.ps1` vẫn yêu cầu `16.x`/`160`.

Thử nhỏ trước; mặc định tự xóa đúng CSDL GUID do lượt chạy tạo:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tao-task9-pt.ps1 -CheDo ThuNho
```

Sinh bộ lớn riêng và giữ CSDL để tra mã mẫu:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tao-task9-pt.ps1 -CheDo BoLon -GiuCsdlThu
```

`ThuNho`/`BoLon` không nhận tên CSDL có sẵn. Mỗi lượt tạo một CSDL mới có tên `FitLife_Task9_PT_Test_<GUID>`. Nếu không truyền `-GiuCsdlThu`, lượt chạy xóa CSDL sau kiểm tra. Đây là bộ thử độc lập; hóa đơn nền chưa có Loyalty/check-in và không đại diện bộ tích hợp của nhóm.

## 2. Kỳ dữ liệu và số lượng mặc định

| Nội dung | Cấu hình/công thức bộ lớn |
| --- | --- |
| Ngày lịch sử | 23/11/2025–22/11/2026, gồm 365 ngày |
| Ngày chốt dữ liệu | 23/11/2026; lịch chờ từ 24/11/2026 |
| Nền thử | 12 chi nhánh, 384 PT, 4.320 hội viên có PT |
| Buổi hoàn thành | `365 × 1.540 = 562.100` |
| Lịch hủy | `365 × 150 = 54.750` |
| Lịch chờ | 384 |
| `LICH_HEN_PT` | `562.100 + 54.750 + 384 = 617.234` |
| `CHI_TIET_BUOI_TAP` | 562.100 |
| `HOA_HONG_BUOI_TAP` | 562.100, để trạng thái hoàn thành nhất quán |
| `CHI_SO_THE_HINH` | 226.180 theo các kỳ có buổi hoàn thành |

Các mức khoảng 600.000 lịch/560.000 buổi trong kế hoạch là số xấp xỉ. Bộ này dùng đúng công thức theo ngày ở [KB2/KB6 của báo cáo](../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md) và giả định một lần đo/hội viên/tuần. Đây là dữ liệu mô phỏng, không phải thống kê hoạt động thực.

Kỳ đo là từng đoạn 7 ngày bắt đầu từ `TuNgay`: `[TuNgay + 7k, TuNgay + 7k + 6]`. Chọn buổi hoàn thành đầu tiên của từng **hội viên** trong kỳ, kể cả khi hội viên đổi đăng ký. Kỳ cuối thiếu ngày vẫn được lấy nếu có buổi. Không có buổi hoàn thành thì không tạo InBody. Quy ước này không yêu cầu mọi cặp lần đo cách nhau tối thiểu 7 ngày. Chỉ số chiều cao, cân nặng, mỡ, cơ là số giả lập; BMI tính từ chiều cao/cân nặng và làm tròn hai chữ số.

Lịch sử phân phối vòng qua các hội viên. Mỗi hội viên giữ một cặp PT/ca riêng; lịch hủy là một lần đặt trước đã hủy sớm 3 giờ rồi đặt lại cùng ca. Ngày tập/đo dùng ngày Việt Nam; thời điểm hoàn thành/hủy lưu UTC. Phân bố này phục vụ chuẩn bị bộ đo; chưa mô phỏng ngẫu nhiên mức tập trung cao điểm hoặc điều chuyển PT giữa năm.

## 3. Quyên ghép vào bộ dữ liệu chung

1. Dựng schema/FK từ [Final.sql](../../sql/01-schema/Final.sql), các thủ tục/trigger đã chốt. Giữ hai unique filtered index chống trùng PT và hội viên. Không tắt trigger/CHECK/FK để nạp bộ lớn.
2. Chuẩn bị mã chi nhánh, nhân sự PT/công tác/chính sách từ Mỹ; hội viên, gói và đăng ký từ Huy/Quyên. Mỗi đăng ký nguồn phải còn nguyên số buổi, `DangHoatDong`, chưa có lịch; gói `GoiPT` 12/24/36 buổi, không hạn tháng. Hóa đơn đúng chủ và có đúng một dòng giá của gói. Quyên chịu trách nhiệm phần hóa đơn/Loyalty của nền chung.
3. Tạo CSV ánh xạ UTF-8 gồm đúng các cột dưới đây. `ThuTuHV` là thứ tự phân phối từ 1 đến `SoHoiVien`, không phải mã hội viên. `ThuTuDK` bắt đầu từ 1, liên tiếp theo thứ tự tiêu buổi. Mã còn lại lấy từ CSDL đích; không chép mã fixture sang CSDL khác.

```csv
ThuTuHV,ThuTuDK,MaDK,MaHLV,MaCa
```

Mỗi `ThuTuHV` phải trỏ về cùng một hội viên, chi nhánh, PT và ca trong toàn kỳ; các hội viên dùng cặp PT/ca khác nhau. Đây là giới hạn của bộ sinh v1. Bộ này không tự sinh phân công của Mỹ hoặc suy mã từ tên. Đăng ký phải được mua trước giờ tập/hủy và bắt đầu không muộn hơn ngày tập. PT cần đúng chức vụ, còn làm việc và đúng một kỳ công tác tại chi nhánh vào từng ngày; chính sách PT đúng một kỳ có hiệu lực, tỷ lệ 10%, không đơn giá cố định. Không trộn thêm InBody có sẵn của cùng hội viên trong kỳ sinh.

Với cấu hình lớn mặc định, mỗi hội viên cần tối đa 131 lượt hoàn thành/chờ: 11 đăng ký độc lập × 12 buổi là đủ. Fixture dùng 47.520 đăng ký; đây là cách dựng nền thử, không yêu cầu nhóm mua đồng thời 11 gói trong mô hình hoạt động thực. Có thể dùng gói 24/36 buổi hoặc giảm số ngày/số buổi cho nền chung phù hợp.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tao-task9-pt.ps1 -CheDo Ghep -TenCsdl FitLife_Task9_Chung -NguonCsv data-gen\output\anh-xa-pt-chung.csv
```

Tên CSDL trong lệnh là ví dụ, phải thay bằng CSDL dữ liệu thử của Quyên. Các tham số `-TuNgay`, `-DenNgay`, `-NgayChot`, `-SoHoiVien`, `-SoBuoiMoiNgay`, `-SoLichHuyMoiNgay`, `-SoLichCho` đổi được; ngày dùng dạng `yyyy-MM-dd`. Yêu cầu `0 ≤ hủy/ngày ≤ hoàn thành/ngày ≤ số hội viên`. Nếu ánh xạ thiếu buổi hoặc có lịch trùng trong CSDL đích, script dừng và hoàn nguyên giao dịch.

`Ghep` chỉ thêm lịch/buổi/InBody/hoa hồng và cập nhật số dư/trạng thái của đăng ký đã ánh xạ. Script không sửa hóa đơn, công tác, chính sách, schema hoặc index. Giao dịch sinh thành công được commit trước bước đối soát/xuất file. Nếu mất kết nối hoặc bước sau commit lỗi, kiểm tra CSDL và log trước khi chạy tiếp; không tự xóa/reset hoặc nạp lại. Chạy lại trên nguồn đã dùng bị từ chối, không phải chế độ cập nhật seed.

### Bộ chung mới được ghi nhận khi rà ngày 27/11/2026

[Runner ghép chung](../../scripts/tao-task9-chung.ps1) gọi bộ sinh PT bằng `Ghep`, nhận CSV từ [script ánh xạ của Quyên](../task9-hoa-don/lam-anh-xa-pt.sql). Cấu hình PT của bộ chung là 3.600 hội viên dùng gói 36 buổi, 02/05–31/10/2026, 600 buổi hoàn thành/ngày, 60 lịch hủy/ngày và 384 lịch chờ. Theo JSON bàn giao, CSDL `FitLife_Task9_Chung_Lon_be96301836c0` trên máy `ntqqqq`, instance `localhost`, có:

| Nội dung PT trong bộ chung | Số dòng |
| --- | ---: |
| `LICH_HEN_PT` | 121.164 |
| `CHI_TIET_BUOI_TAP`, `HOA_HONG_BUOI_TAP` | 109.800 mỗi bảng |
| `CHI_SO_THE_HINH` | 94.200 |

Tệp tổng ghi 50/50 tiêu chí chung đạt và trạng thái PT đạt. Tệp chi tiết PT được chỉ đến bằng `pt-vy/ket-qua.json` trong output trên máy chạy; bản `ket-qua-bo-lon-pt.json` mà README Quyên nhắc chưa có trong repo hiện tại. Vì vậy lần rà này xác minh nội dung tệp tổng và hợp đồng gọi script, chưa kiểm độc lập đầy đủ 17 tiêu chí PT của lượt ghép đó. Không lấy mã mẫu hoặc số dòng của bộ riêng 617.234 lịch để dùng thay bộ chung.

## 4. Số dòng, phân bố và mã mẫu

Mỗi lượt xuất vào `data-gen/output/task9-pt/<chế độ>/`, hoặc thư mục chỉ định bằng `-OutputDirectory`:

- `ket-qua.json`: phiên bản, tên CSDL, kỳ dữ liệu, hash nguồn, số dòng, mã mẫu, tổng theo tháng/chi nhánh và kết quả kiểm tra.
- `phan-bo.json`: số lịch theo tháng × chi nhánh × trạng thái.
- `anh-xa-nguon.csv`: mã nguồn thực tế của lượt chạy, phục vụ ghép/đối chiếu.
- `kiem-thu.txt`: log thành công/lỗi; không phải log đo tốc độ.

Thư mục output bị Git bỏ qua. Khi chuyển sang máy khác, gửi script và file kết quả của **lượt chạy tại CSDL đích**; muốn giữ dữ liệu fixture thì dùng backup SQL Server theo cách nhóm thống nhất. Script sinh xác định theo đầu vào, nhưng không cam kết mã IDENTITY giống nhau trên các CSDL.

Từ lượt rà nhánh ngày 23/11, kết quả lưu hash của các file schema, bộ sinh, thủ tục và trigger trong repo. `SHA256` đối chiếu từng byte; `SHA256NoiDung` đọc UTF-8, bỏ BOM và đổi CRLF thành LF trước khi tính, để Git checkout trên Windows không gây báo lệch nội dung. Quy ước được ghi trong `QuyUocHashNoiDung`; các khoảng trắng khác vẫn được giữ nguyên. Chế độ `Ghep` không xác nhận định nghĩa SP/trigger đang cài trên CSDL đích.

Trong `MaMau`, nhóm `KB6_HoanThanh` có mã lịch/buổi/InBody để truy vết; `KB6_DaDat` là lịch chờ; `KB6_DaHuy` chứng minh lịch hủy không có chi tiết. Mẫu KB2 được mô tả theo `Loai` trong kết quả. Không dùng các mã này để ghi thử vào dữ liệu gốc mà chưa chuẩn bị bản khôi phục cho lượt đo.

Ví dụ chỉ đọc sau khi chọn đúng CSDL và thay mã theo `ket-qua.json`:

```sql
EXEC dbo.sp_XemLichDayPT @MaHLV = 1, @NgayTap = '20251123';
SELECT i.* FROM dbo.CHI_SO_THE_HINH AS i WHERE i.MaHV = 1 ORDER BY i.NgayDo, i.MaInBody;
```

## 5. Kết quả đã chạy ngày 23/11/2026

[Bộ nhỏ](ket-qua-thu-nho.json) đạt 17/17 phép đối soát: 652 lịch, 560 buổi, 560 khoản hoa hồng, 192 InBody; ca lỗi InBody hoàn nguyên đúng toàn bộ lượt sinh. CSDL nhỏ đã xóa. [Bộ lớn](ket-qua-bo-lon.json) đạt 17/17 với số dòng ở mục 2; gọi lại ở cả hai quy mô bị từ chối, không thay đổi số dòng hoặc số dư. Môi trường thực: SQL Server 2022 Express `16.0.1220.3`, compatibility `160`.

Rà lại trên nhánh `task-09/vy`, HEAD `f1c1e80`, ngày 23/11/2026: so với commit Task 9 `6d4e74b`, schema, thủ tục/trigger PT và logic sinh không đổi; web đã chuyển sang `web/backend/`. Bộ sinh gọi trực tiếp SQL nên tiếp tục dùng được với cấu trúc này. Đã chạy lại bộ nhỏ và cập nhật JSON bằng chứng: 17/17 đạt, lỗi ghi InBody hoàn nguyên đúng, gọi lại bị từ chối và giữ nguyên số dư/số dòng. Các file đầu ra thử đã được dọn sau khi lưu bằng chứng.

Kết quả bộ lớn và mã mẫu bên dưới thuộc lượt sinh trước; lần rà nhánh này kiểm tra bằng bộ nhỏ. Hash trong JSON bộ lớn là hash byte của lượt cũ: ba SQL khớp khi đổi CRLF về LF; runner cũ khớp thêm BOM UTF-8. Runner hiện bổ sung thông tin nguồn/hash, còn số lượng và cách sinh PT/InBody giữ nguyên.

Bản manifest bộ lớn ghi instance `.\MSSQL2022`, CSDL `FitLife_Task9_PT_Test_1a99acaa402f445e8c40b6cdf36e0d55`, `CsdlDaXoa=false` tại lượt sinh. Lần rà tài liệu không kiểm lại sự tồn tại của CSDL. Các mã dưới đây trích đúng `MaMau` của manifest này:

| Mẫu | MaHV | MaHLV | MaDK | MaCN | MaCa | MaLichHen | MaBuoiTap | MaInBody |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hoàn thành, ngày 23/11/2025 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 |
| Đã hủy, ngày 23/11/2025 | 1 | 1 | 1 | 1 | 1 | 562101 | — | — |
| Chờ, ngày 24/11/2026 | 501 | 117 | 5511 | 4 | 2 | 616851 | — | — |
| Tham số ca trống, ngày 25/11/2026 | 884 | 116 | 9724 | 4 | 3 | Chưa tạo | — | — |

Mẫu ca trống dùng `MaCN=4`, `MaCa=3`; tại lúc sinh, đăng ký còn buổi khả dụng và ca của PT/hội viên chưa có lịch. Đây là tham số chuẩn bị KB2, chưa phải kết quả đo hoặc ca tranh chấp đã chạy. File JSON có đủ các mã mẫu khác, chi nhánh và ca tương ứng. Output đầy đủ theo tháng × chi nhánh nằm tại `data-gen/output/task9-pt/bolon/phan-bo.json` trên máy sinh.

Sau lượt chuẩn bị đã dọn các file đầu ra của lượt nhỏ và bản JSON/log trùng lặp trong thư mục output. Hai JSON bằng chứng ở mục này được giữ; output bộ lớn còn CSV ánh xạ nguồn và JSON phân bố chi tiết. Các lệnh chạy lại vẫn xuất đủ bốn file như mục 4.

### Xác nhận tái lập ngày 29/11/2026

Đầu `Final.sql` hiện có thêm `IF DB_ID(...) ... DROP DATABASE FitLifeHubDB;`, làm kiểm tra preamble cũ của bộ sinh từ chối. Bộ sinh đã chuyển sang [helper đọc schema thử](../../scripts/lay-schema-thu.ps1): chỉ nhận hai preamble đã biết gắn đúng tên `FitLifeHubDB`, bỏ toàn bộ phần đổi/tạo/xóa CSDL, rồi chạy thân DDL trong CSDL GUID do runner vừa tạo. Helper không thực thi SQL và từ chối lệnh đổi/tạo/sửa/xóa CSDL còn lọt trong thân DDL.

[Kiểm tra parser](../../minh-chung/task9-pt/xac-nhan-20261129/kiem-tra-parser.json) đạt **14/14 ca**, gồm preamble cũ/mới, CRLF, file hiện tại, tên CSDL sai và lệnh CSDL còn trong thân. [Lượt bộ nhỏ mới](../../minh-chung/task9-pt/xac-nhan-20261129/sinh-nho-final/ket-qua.json) trên SQL Server 2022 Express `16.0.1220.3`, compatibility `160`, đạt **17/17 đối soát**: 652 lịch, 560 buổi/hoa hồng và 192 InBody. Lỗi InBody hoàn nguyên toàn bộ, gọi lại bị từ chối và số dư không đổi; `CsdlDaXoa=true` xác nhận đã xóa CSDL thử do lượt này sở hữu.

Không sinh lại bộ lớn: phần DDL bảng, logic sinh, hai SP và index được đo không đổi. Giữ nguyên JSON bộ lớn và bằng chứng lượt đo 26/11; lượt xác nhận mới chỉ chứng minh khả năng dựng/đối soát bộ nhỏ với mã hiện tại. Chưa có kiểm độc lập đủ 17 tiêu chí của bộ chung trên máy Quyên hoặc xác nhận nghiệm thu nhóm.

## 6. Kiểm chứng và giới hạn

17 phép đối soát kiểm công thức số dòng, từng ngày/trạng thái, số dư/giữ chỗ, chủ thể và BMI, đủ kỳ InBody, hủy đúng hạn, hoa hồng theo giá bán/làm tròn, liên kết đăng ký, trùng ca, công tác và chính sách. Chế độ `ThuNho` còn cố ý làm lỗi tại bước ghi InBody để xác nhận rollback cả lịch/buổi/hoa hồng/số dư. Fixture thử gọi lại phải bị từ chối và giữ nguyên bốn bảng sự kiện cùng số dư.

Kết quả trên CSDL GUID chứng minh bộ sinh chạy được với schema/thủ tục/trigger PT của lượt thử. Bản bàn giao mới của Quyên đã ghi nhận ghép PT vào bộ chung như mục 3; chưa có xác nhận reviewer hoặc kiểm độc lập mọi trigger/tiêu chí trên máy đó. Số đo A/B và Actual Plan ngày 26/11 thuộc bộ riêng; ca chờ khóa có kiểm soát chưa chứng minh thông lượng tranh chấp tự nhiên. Bộ chung có quy mô và engine khác, cần phép đo riêng nếu chọn dùng cho KB2/KB6.

| Tác vụ / Mục đích | Kiến thức truyền cho AI (Prompt Input) | Kết quả nhận được (Output) | Đánh giá và Điều chỉnh |
| --- | --- | --- | --- |
| Task 9 phần Vỹ: sinh dữ liệu PT/InBody | Yêu cầu trực tiếp ngày 23/11 chỉ làm dữ liệu và bàn giao; đối chiếu phân công Word, báo cáo KB2/KB6, Final.sql và SP/trigger thực | Bộ sinh, fixture độc lập, đối soát, hướng dẫn ghép và kết quả chạy lưu theo phiên bản | Dùng kỳ 7 ngày theo hội viên, giữ số dư và hoa hồng nhất quán, tách fixture khỏi nền chung. Bằng chứng chạy ghi trong kết quả; chưa có đánh giá/xác nhận của Vỹ hoặc Quyên. |
| Rà lại sau bổ sung các nhánh ngày 27/11/2026 | Đối chiếu thay đổi Git, 8 hash nguồn bộ đo và kết quả bộ chung mới của Quyên | Ghi nhận kết quả ghép PT trên SQL Server 17.x, cập nhật quy mô/nguồn chứng cứ, phân biệt với lượt đo riêng ngày 26/11 | Không đổi logic hoặc số đo cũ; chưa có bản JSON chi tiết 17 tiêu chí PT của bộ chung trong repo, không tự khẳng định đã chạy lại hoặc được reviewer xác nhận. |
