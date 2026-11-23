# Task 09 — Vỹ: chuẩn bị đo KB2/KB6 từ 24/11/2026

Ngày chuẩn bị và đối soát: **23/11/2026**. Đã đối soát tự động A/B trên fixture nhỏ; **chưa có số đo hiệu năng và plan của lượt đo chính thức**. Runner chặn chế độ đo trước 24/11/2026 theo UTC+7. Không đổi đồng hồ hoặc sửa ngày chặn để tạo kết quả sớm.

## 1. Phạm vi và phiên bản A/B

| Kịch bản | Điểm gọi được đo | Phạm vi |
| --- | --- | --- |
| KB2 | `dbo.sp_DatLichHenPT` | Một yêu cầu đặt hợp lệ, từ đầu đến cuối thủ tục, gồm transaction và ghi lịch; chưa gồm HTTP/xác thực web |
| KB6 | `dbo.sp_XemLichDayPT` | Lịch một PT trong một ngày có dữ liệu; không đo hoàn thành buổi hoặc ghi InBody trong phép thử này |

A giữ schema và các index hiện có, không có hai index thử Task 7. B thêm cả gói hai index `IX_TASK7_PT_DaDat_MaDK` và `IX_TASK7_PT_HLV_NgayTap` theo [script A/B đã có](../../02-index/task7-pt-ab.sql). Cả hai bản giữ nguyên **`UQ_LICH_HEN_PT_HLV_NgayTap_MaCa`** và **`UQ_LICH_HEN_PT_HV_NgayTap_MaCa`**, gồm khóa, bộ lọc và trạng thái bật. Không ép index, xóa cache hoặc gỡ index của thành viên khác.

## 2. File và lệnh chạy

| File | Vai trò |
| --- | --- |
| [do-task9-pt.ps1](../../../scripts/do-task9-pt.ps1) | Đối soát, quản lý A/B, chạy phép đo, khôi phục và dọn file tạm |
| [task9-pt-thu-thap.ps1](../../../scripts/task9-pt-thu-thap.ps1) | Thu kết quả, raw Messages, bộ đếm SP và Actual Plan |
| [task9-pt-dong-thoi.ps1](../../../scripts/task9-pt-dong-thoi.ps1) | Hai phiên thật; kiểm tra và lưu riêng tranh ca, tranh buổi cuối |

Chạy từ gốc repo bằng Windows PowerShell 5.1. Cần SQL Server 2022, compatibility 160, quyền đọc DMV/SHOWPLAN và thêm/bỏ hai index thử; chế độ đối soát cần tạo/xóa CSDL GUID. SQL Server 2022 yêu cầu `VIEW SERVER PERFORMANCE STATE` để đọc bộ đếm dùng trong phép đo. Đây là quyền tài khoản kiểm thử CSDL, không phải role dịch vụ API.

Đối soát trên fixture nhỏ, có thể chạy từ 23/11:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\do-task9-pt.ps1 -CheDo DoiSoat
```

Từ **24/11/2026**, chạy lượt đo đầu trên bộ lớn đã bàn giao:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\do-task9-pt.ps1 -CheDo Do
```

Mặc định dùng manifest `data-gen/task9-pt/ket-qua-bo-lon.json` và ánh xạ `data-gen/output/task9-pt/bolon/anh-xa-nguon.csv` của [bộ sinh Task 9](../../../data-gen/task9-pt/README.md), instance `.\MSSQL2022`. Bộ lớn hiện tại là CSDL GUID thử riêng, không phải seed tích hợp của Quyên. Đổi bằng `-ServerInstance`, `-ManifestDuLieu`, `-NguonCsv`; các đường dẫn tính từ gốc repo. Runner chỉ nhận tên `FitLife_Task9_PT_Test_<GUID>` và từ chối số dòng khác manifest, bộ nhỏ trong chế độ đo, SP khác nguồn repo hoặc CSDL đang có phiên người dùng khác. Không chạy trên CSDL chung.

## 3. Thứ tự thực hiện và cách khôi phục

1. Ghi môi trường, phiên bản dữ liệu, hash mã nguồn, index ban đầu và tham số. Chọn một ngày đặt trong tương lai (`ngày VN lúc bắt đầu + 2`), giữ nguyên cho cả A/B. KB6 dùng một ngày lịch sử có lịch. Không lấy ngày 25/11 cố định từ ví dụ cũ.
2. Chạy A và B để so toàn bộ kết quả nghiệp vụ KB2/KB6, kiểm tra index, cùng hai ca tranh chấp. Chỉ tiếp tục lấy số sau khi mọi đối soát đạt.
3. Với từng bản A/B và từng KB, chạy **1 warmup + 5 lượt đo**, rồi **1 lượt lấy Actual Plan riêng**. Không dùng warmup, plan hoặc ca tranh chấp tính trung vị.
4. KB2 ghi mã `MaLichHen` OUTPUT, kiểm tra đúng hội viên/đăng ký/PT/ngày/ca, số buổi không đổi và đúng một lịch giữ chỗ. Xóa đúng lịch `DaDat` vừa tạo, chưa có chi tiết; so lại toàn bộ lịch của các đăng ký thử, số dư và các tổng liên quan. Chấp nhận IDENTITY có khoảng trống; không reseed hoặc xóa theo `MAX`.
5. Khôi phục trạng thái hai index thử về ban đầu, giữ các index nghiệp vụ. Đóng kết nối. Chỉ xóa CSDL GUID do chế độ đối soát tự tạo và thư mục tạm GUID của lượt đó. Chế độ đo giữ CSDL lớn và các file minh chứng chính thức.

Các bước chuẩn bị, chụp/reset, quan sát DMV và thay index nằm ngoài lượt gọi SP được đo. Không bọc transaction ngoài SP. Dữ liệu dùng chung cho A/B và các truy vấn chụp khiến phép đo thuộc điều kiện cache đã làm nóng; chưa đại diện tải lạnh hoặc nhiều người dùng.

## 4. Số đo và Actual Plan được lưu từ lượt chính thức

Mỗi lượt có mã `task9-pt_YYYYMMDD_HHMMSS_<id>`. Cấu trúc mặc định:

```text
minh-chung/
  task9-pt/<ma-phep-do>/manifest.json
  KB2/<ma-phep-do>/
    so-do.json
    A/ và B/: run01..05_messages.txt, run01..05_results.json
    A/ và B/: actual-plan_plan01.sqlplan, ...; plan-manifest.json
    dong-thoi/TRANH_CA/A.json và B.json
    dong-thoi/TRANH_BUOI_CUOI/A.json và B.json
  KB6/<ma-phep-do>/
    so-do.json
    A/ và B/: cùng cấu trúc số đo/plan
```

`manifest.json` chứa số đo thô từng lượt và **trung vị riêng** của logical reads, CPU, elapsed và thời gian phía client. CPU/elapsed/logical reads dùng chênh bộ đếm `sys.dm_exec_procedure_stats` trước/sau **đúng một lần hoàn tất SP**, kiểm cùng cached plan và `execution_count` tăng đúng 1. Đơn vị CPU/elapsed gốc là microsecond và được đổi sang ms; không suy độ chính xác tới microsecond. Thời gian client được ghi riêng. Không cộng các dòng thời gian câu con vào tổng thủ tục. Raw `STATISTICS IO/TIME`, gồm thông tin LOB và compile, vẫn được giữ để kiểm tra; chưa tổng hợp tự động LOB/compile vào trung vị. Cách đọc bộ đếm dựa trên [tài liệu Microsoft](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-objects/sys-dm-exec-procedure-stats-transact-sql?view=sql-server-ver16).

Mỗi XML Showplan trả về được lưu thành một `.sqlplan` riêng và hash trong `plan-manifest.json`; không thay bằng Estimated Plan hoặc plan cache. Lượt thu phải có `RunTimeCountersPerThread`. Plan thu riêng nên không làm tăng thời gian của năm lượt dùng so sánh. Xem thêm [quy ước đo chung](../huong-dan-do-chung.md) và [quy trình A/B Task 7](../huong-dan-task7-ab-pt.md).

Nếu cached plan thay đổi, có số lần gọi xen vào, đối soát/reset lỗi hoặc ghi file lỗi, lượt chạy báo lỗi và giữ phần bằng chứng đã thu; không tự đưa số thiếu vào trung vị. Nếu khôi phục chưa đạt, dùng mã CSDL/mã lịch trong manifest và JSON tranh chấp để kiểm tra trước lần tiếp theo.

## 5. Hai thử nghiệm tranh chấp lưu riêng

| Thử nghiệm | Dữ liệu đầu | Kết quả cần đạt |
| --- | --- | --- |
| `TRANH_CA` | Hai hội viên/đăng ký khác nhau cùng chi nhánh; cùng PT/ngày/ca trống | Một thành công, một từ chối trùng ca; tổng tăng đúng một lịch, không trừ buổi |
| `TRANH_BUOI_CUOI` | Cùng hội viên/đăng ký còn một buổi, chưa có lịch giữ chỗ; chọn hai ca khác nhau | Một thành công, một từ chối hết buổi khả dụng; còn một buổi và một giữ chỗ, khả dụng bằng 0 |

Cả hai bản A/B dùng blocker kiểm thử giữ khóa đăng ký đến khi quan sát được hai phiên chờ qua DMV, sau đó mới giải phóng. Đây là sự chồng lấn **có kiểm soát**. JSON giữ session, chuỗi chờ, mốc gọi/trả, lỗi thực tế, snapshot trước/sau/reset và index. Thời gian có blocker không phải độ trễ tự nhiên hoặc thông lượng KB2; không gộp thời gian phiên thắng và thua vào trung vị tuần tự.

## 6. Bằng chứng chuẩn bị ngày 23/11/2026

- [Đối soát A/B và kiểm bộ thu plan](doi-soat.json): đạt trên fixture nhỏ, A/B trả cùng dữ liệu, giữ hai unique filtered index, khôi phục index và xóa CSDL thử.
- [Tranh ca](doi-soat-tranh-ca.json): mỗi bản A/B có đúng một thành công và một lỗi trùng ca (`56011` hoặc `56013`). Thứ tự phiên thắng/thua và đường phát hiện trùng có thể đổi ở lần sau.
- [Tranh buổi cuối](doi-soat-tranh-buoi-cuoi.json): cả A/B có một `0`, một `56007`; số buổi không giảm và chỉ có một giữ chỗ.

Bộ thu Actual Plan đã được kiểm bằng bốn lượt riêng trên fixture (KB2/KB6 × A/B); các plan thử và đầu ra trung gian đã được dọn. Trường `DaThuSoDoChinhThuc=false` trong JSON xác nhận chưa lấy số hiệu năng. Đã thử gọi chế độ `Do` ngày 23/11 và bị chặn trước khi kết nối SQL hoặc tạo thư mục đo. Lượt đầu từ 24/11 cần chạy lệnh mục 2 để có số đo và `.sqlplan` chính thức; các kết quả hôm 23/11 không thay thế lượt đó.

Chưa có review/xác nhận của nhóm, số đo trên seed chung, p95 hoặc kết luận B nhanh hơn A. Chưa điền kết quả thực nghiệm vào báo cáo chính.

| Tác vụ / Mục đích | Kiến thức truyền cho AI (Prompt Input) | Kết quả nhận được (Output) | Đánh giá và Điều chỉnh |
| --- | --- | --- | --- |
| Task 09 Vỹ: chuẩn bị đo KB2/KB6 từ 24/11 | Yêu cầu giữ unique filtered index trong A/B, lưu riêng tranh ca và tranh buổi cuối; đối chiếu Word, báo cáo, bộ đo chung và SP/trigger thực | Runner có chặn ngày, bộ thu số liệu/Actual Plan, hai ca đồng thời, JSON đối soát và hướng dẫn | Đối soát tự động trên fixture đạt; giữ số liệu/plan chính thức ở trạng thái chưa thu ngày 23/11. Đã dọn CSDL và file thử, giữ JSON bằng chứng; chưa có đánh giá/xác nhận của Vỹ hoặc reviewer. |
