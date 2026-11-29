# Task 09 — Vỹ: chốt số đo, Actual Plan và báo cáo KB2/KB6

Đã chốt số liệu kỹ thuật ngày **29/11/2026**, chọn **gói B** cho hai điểm gọi trong phạm vi bộ PT riêng đã đo. Lượt chốt có **20 mẫu đo, 26 Actual Plan**, hai ca tranh chấp A/B và trạng thái trước/sau/reset; chi tiết ở mục 10. Kết quả này chờ Huy review, không ghi thay trạng thái Jira hoặc áp dụng index vào CSDL chung.

Lượt đầu ngày **26/11/2026** được giữ nguyên ở mục 6; rà nguồn ngày 27/11 ở mục 7, chuẩn bị ngày 23/11 ở mục 8 và sửa tái lập ngày 29/11 ở mục 9. Các lượt này dùng đúng mã phép đo của chúng, không trộn mẫu để tính trung vị.

## 1. Phạm vi và phiên bản A/B

| Kịch bản | Điểm gọi được đo | Phạm vi |
| --- | --- | --- |
| KB2 | `dbo.sp_DatLichHenPT` | Một yêu cầu đặt hợp lệ, từ đầu đến cuối thủ tục, gồm transaction và ghi lịch; chưa gồm HTTP/xác thực web |
| KB6 | `dbo.sp_XemLichDayPT` | Lịch một PT trong một ngày có dữ liệu; không đo hoàn thành buổi hoặc ghi InBody trong phép thử này |

A giữ schema và các index hiện có, không có hai index thử Task 7. B thêm cả gói hai index `IX_TASK7_PT_DaDat_MaDK` và `IX_TASK7_PT_HLV_NgayTap` theo [script A/B đã có](../../02-index/task7-pt-ab.sql). Cả hai bản giữ nguyên **`UQ_LICH_HEN_PT_HLV_NgayTap_MaCa`** và **`UQ_LICH_HEN_PT_HV_NgayTap_MaCa`**, gồm khóa, bộ lọc và trạng thái bật. Không ép index, xóa cache hoặc gỡ index của thành viên khác.

## 2. File và lệnh chạy

| File | Vai trò |
| --- | --- |
| [do-task9-pt.ps1](../../../scripts/do-task9-pt.ps1) | Đối soát nguồn đã cài, quản lý A/B, lưu trạng thái giao dịch/số đo/chi phí index, khôi phục và dọn file tạm |
| [task9-pt-thu-thap.ps1](../../../scripts/task9-pt-thu-thap.ps1) | Thu kết quả, raw Messages, bộ đếm SP và Actual Plan |
| [task9-pt-dong-thoi.ps1](../../../scripts/task9-pt-dong-thoi.ps1) | Hai phiên thật; kiểm tra và lưu riêng tranh ca, tranh buổi cuối |
| [task7-pt-ab.sql](../../02-index/task7-pt-ab.sql) | Script A/B được chốt: kiểm tra, thêm hai index B hoặc khôi phục A; giữ unique index nghiệp vụ |
| [tao-hinh-plan-pt.ps1](../../../scripts/tao-hinh-plan-pt.ps1) | Dựng hình trích bộ đếm XML của lượt chốt; nhận tham số để dựng lại lượt lịch sử |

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

## 6. Kết quả lượt đầu ngày 26/11/2026

Mã phép đo: `task9-pt_20261126_012112_2997dc24`. [Manifest tổng](../../../minh-chung/task9-pt/task9-pt_20261126_012112_2997dc24/manifest.json) ghi nhận `TrangThai=Dat`, `ABDaDoiSoat=true`, `DaThuSoDoChinhThuc=true`, 20 mẫu đo và `IndexDaKhoiPhuc=true`.

Môi trường thực: SQL Server 2022 Express `16.0.1220.3`, compatibility `160`, 8 CPU logic nhìn thấy bởi SQL Server, RAM máy khoảng 15,64 GiB. Bộ giả lập riêng có **617.234 lịch**, **562.100 buổi hoàn thành**, **226.180 InBody**. Đây là bộ PT đã sinh, chưa phải seed tích hợp của cả nhóm.

Tham số cố định cho A/B: KB2 dùng HV1, DK11 còn đúng một buổi, PT1, CN1, ca5 ngày **28/11/2026**; KB6 dùng PT1 ngày **04/01/2026**, trả **7 lịch**. Tranh ca thêm HV2/DK22 vào cùng PT/ngày/ca; tranh buổi cuối dùng DK11 ở ca5 và ca6. Các mã thuộc CSDL GUID được ghi trong manifest.

### Trung vị của năm lượt mỗi bản

| Phép đo | Logical reads A | Logical reads B | CPU A (ms) | CPU B (ms) | Elapsed A (ms) | Elapsed B (ms) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| KB2 — Đặt lịch | 4.988 | 54 | 64,646 | 3,164 | 77,676 | 6,804 |
| KB6 — Xem lịch | 5.082 | 85 | 27,275 | 0,954 | 27,276 | 0,955 |

Ở lượt này, logical reads giảm **98,92%** với KB2 và **98,33%** với KB6; elapsed giảm tương ứng **91,24%** và **96,50%**. Mỗi chỉ số lấy trung vị riêng, không lấy cùng một lần chạy đại diện cho tất cả chỉ số. [Số đo gốc KB2](../../../minh-chung/KB2/task9-pt_20261126_012112_2997dc24/so-do.json) và [KB6](../../../minh-chung/KB6/task9-pt_20261126_012112_2997dc24/so-do.json) giữ đủ năm lượt/bản; raw Messages và kết quả nằm trong thư mục `A/`, `B/` tương ứng. Thời gian client được lưu riêng trong manifest.

### Giải thích từ Actual Plan

| Phép đo | A | B | Ý nghĩa trong lượt này |
| --- | --- | --- | --- |
| KB2 — Đếm giữ chỗ của DK11 | [plan03 A](../../../minh-chung/KB2/task9-pt_20261126_012112_2997dc24/A/actual-plan_plan03.sqlplan), statement3/Node1: quét `PK_LICH_HEN_PT`, đọc 617.234 dòng, trả 0 | [plan03 B](../../../minh-chung/KB2/task9-pt_20261126_012112_2997dc24/B/actual-plan_plan03.sqlplan), cùng statement/Node: seek `IX_TASK7_PT_DaDat_MaDK`, trả 0, logical reads của operator là 2; XML không có `ActualRowsRead`, không suy số dòng đã đọc | Tránh quét toàn bộ lịch để biết đăng ký chưa có giữ chỗ |
| KB6 — Lọc PT1/ngày chọn | [plan02 A](../../../minh-chung/KB6/task9-pt_20261126_012112_2997dc24/A/actual-plan_plan02.sqlplan), statement2/Node12: quét 617.234 lịch, trả 7; còn scan hội viên | [plan02 B](../../../minh-chung/KB6/task9-pt_20261126_012112_2997dc24/B/actual-plan_plan02.sqlplan), statement2/Node8: seek `IX_TASK7_PT_HLV_NgayTap`, đọc/trả 7; seek đúng các hội viên liên quan | Giảm dữ liệu đọc trước khi nối bảng; vẫn còn Sort theo giờ ca và lookup chi tiết buổi tập |

Có 11 plan KB2 và 2 plan KB6 cho mỗi bản, tổng 26 file; các `plan-manifest.json` giữ hash và dấu có bộ đếm thực thi. Không thấy cảnh báo spill trong các plan này. KB6 A có cảnh báo cấp dư bộ nhớ: cấp 1.104 KB, dùng tối đa 24 KB. KB2 A/B cùng có cảnh báo parameterization với `IX_LICH_SU_DIEU_CHUYEN_DangMo`; đây không phải hai index PT đang thử.

INSERT lịch vẫn duy trì cả hai unique filtered index ở A/B. B phải duy trì thêm hai index thử, chi phí đó nằm trong phép đo đặt lịch. Chưa đo riêng dung lượng/build index hoặc tách đóng góp từng index của gói B.

### Kết quả tranh chấp và khôi phục

| Thử nghiệm | Bản A | Bản B | Đối soát cuối |
| --- | --- | --- | --- |
| Tranh cùng ca | [A.json](../../../minh-chung/KB2/task9-pt_20261126_012112_2997dc24/dong-thoi/TRANH_CA/A.json): một thành công, một `56013` | [B.json](../../../minh-chung/KB2/task9-pt_20261126_012112_2997dc24/dong-thoi/TRANH_CA/B.json): một thành công, một `56013` | Chỉ một lịch mới; số buổi không đổi; reset về đầu lượt |
| Tranh buổi cuối ở hai ca | [A.json](../../../minh-chung/KB2/task9-pt_20261126_012112_2997dc24/dong-thoi/TRANH_BUOI_CUOI/A.json): một thành công, một `56007` | [B.json](../../../minh-chung/KB2/task9-pt_20261126_012112_2997dc24/dong-thoi/TRANH_BUOI_CUOI/B.json): một thành công, một `56007` | Còn một buổi và chỉ một giữ chỗ; reset về đầu lượt |

Bốn JSON đều xác nhận hai phiên chờ khóa có kiểm soát, kết quả đúng, unique index giữ nguyên và `DaKhoiPhuc=true`. Không dùng thời gian có blocker để so độ trễ tự nhiên. Runner đã xóa lịch do từng lượt tạo, khôi phục index về A như trước chạy và dọn thư mục tạm. Đã xóa thêm bốn `actual-plan_messages.txt` rỗng của lượt lấy plan; giữ đủ Messages của 20 lượt đo và toàn bộ plan/hash/kết quả cần bàn giao (81 file minh chứng). CSDL lớn được giữ để chạy lại khi cần.

**Giới hạn lượt đầu 26/11:** cùng một bộ dữ liệu đã làm nóng và một bộ tham số; lịch chờ chỉ có 384 dòng nên index lọc có lợi rõ. Chưa đo tải lạnh, p95, nhiều người dùng tự nhiên, nhiều mức mật độ giữ chỗ hoặc seed chung. Tại lượt đầu chưa chốt phương án cuối hoặc có reviewer xác nhận. Lượt xác nhận chốt ngày 29/11 và số đang dùng tại mục 5.1.2/5.2.1 của [báo cáo](../../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md) nằm ở mục 10 bên dưới.

## 7. Rà lại sau bổ sung các nhánh ngày 27/11/2026

Đã đối chiếu HEAD `d21bfc13` với nguồn thực thi được ghi trong manifest lượt đầu: **8/8 hash nội dung nguồn đo vẫn khớp**, gồm schema, hai SP, trigger PT, script index và ba script đo. **26/26 plan vẫn đủ và khớp hash**. Thay đổi mở SQL Server `17.x` nằm ở bộ sinh `tao-task9-pt.ps1`, không đổi phương án A/B hoặc hai SP được đo. Vì vậy giữ nguyên số đo ngày 26/11; không tạo lượt đo mới chỉ để phản ánh merge không ảnh hưởng phép đo.

[Bản kết quả ghép chung của Quyên](../../../data-gen/task9-hoa-don/ket-qua-bo-lon.json) ghi nhận ghép PT đạt, nhưng là bộ dữ liệu/môi trường khác:

| Nội dung | Lượt đo riêng ngày 26/11 | Bộ chung theo bàn giao Quyên |
| --- | --- | --- |
| Engine/compatibility | `16.0.1220.3` / `160` | `17.0.1000.7` / `160` |
| CSDL | `FitLife_Task9_PT_Test_1a99acaa402f445e8c40b6cdf36e0d55` | `FitLife_Task9_Chung_Lon_be96301836c0`, máy `ntqqqq` |
| Lịch / buổi / InBody | 617.234 / 562.100 / 226.180 | 121.164 / 109.800 / 94.200 |
| Chứng cứ | 20 mẫu đo, 26 Actual Plan, hai ca tranh chấp A/B | JSON tổng `Status=PASS`, `PT.Status=PASS`; chưa có số đo KB2/KB6 cho bộ này |

Không truyền trực tiếp manifest bộ chung vào lệnh `Do` hiện tại: runner chỉ nhận manifest PT/CSDL GUID riêng, SQL Server `16.x`/`160`, ít nhất 500.000 lịch và buổi, cùng đăng ký còn đúng một buổi cho ca tranh buổi cuối. Bộ chung không đáp ứng hợp đồng đó. Giữ các guard; không hạ quy mô tối thiểu, sửa số buổi hoặc đổi tên CSDL để vượt kiểm tra. Nếu chọn bộ chung cho phép thử tiếp theo, cần chuẩn bị bản CSDL đo riêng, trường hợp buổi cuối hợp lệ và một manifest/phạm vi đo mới, giữ kết quả tách biệt với lượt đầu.

Lần rà này đọc source/manifest/plan trong repo, không chạy lại SQL, không sửa dữ liệu hoặc tạo file thử. Chưa có tệp chi tiết 17 phép đối soát PT của bộ chung trong repo nên chỉ ghi nhận trạng thái theo JSON tổng; không suy thành kiểm chứng độc lập trên máy Vỹ.

## 8. Bằng chứng chuẩn bị ngày 23/11/2026

- [Đối soát A/B và kiểm bộ thu plan](doi-soat.json): đạt trên fixture nhỏ, A/B trả cùng dữ liệu, giữ hai unique filtered index, khôi phục index và xóa CSDL thử.
- [Tranh ca](doi-soat-tranh-ca.json): mỗi bản A/B có đúng một thành công và một lỗi trùng ca (`56011` hoặc `56013`). Thứ tự phiên thắng/thua và đường phát hiện trùng có thể đổi ở lần sau.
- [Tranh buổi cuối](doi-soat-tranh-buoi-cuoi.json): cả A/B có một `0`, một `56007`; số buổi không giảm và chỉ có một giữ chỗ.

Bộ thu Actual Plan đã được kiểm bằng bốn lượt riêng trên fixture (KB2/KB6 × A/B); các plan thử và đầu ra trung gian đã được dọn. Trường `DaThuSoDoChinhThuc=false` trong JSON ngày 23/11 xác nhận lượt chuẩn bị chưa lấy số hiệu năng. Đã thử gọi chế độ `Do` ngày 23/11 và bị chặn trước khi kết nối SQL hoặc tạo thư mục đo. Lượt đo chính thức ngày 26/11 được ghi riêng ở mục 6; bằng chứng chuẩn bị vẫn giữ trạng thái lịch sử của nó.

Tại lượt chuẩn bị 23/11 chưa có số hiệu năng chính thức hoặc phương án cuối. Lượt đầu 26/11 ở mục 6, lượt xác nhận chốt 29/11 ở mục 10; hạn của Word là 06/12. Chưa có review của Huy, số đo trên seed chung hoặc p95.

## 9. Sửa tái lập và xác nhận ngày 29/11/2026

Đã sửa bộ sinh dùng [helper schema thử](../../../scripts/lay-schema-thu.ps1), nhận đầu `Final.sql` cũ và bản mới có điều kiện `DROP DATABASE` đúng tên `FitLifeHubDB`; các lệnh CSDL bị loại khỏi thân DDL trước khi chạy trong CSDL GUID do runner sở hữu. [Parser đạt 14/14 ca](../../../minh-chung/task9-pt/xac-nhan-20261129/kiem-tra-parser.json). [Bộ nhỏ mới](../../../minh-chung/task9-pt/xac-nhan-20261129/sinh-nho-final/ket-qua.json) đạt 17 đối soát cùng rollback/gọi lại.

[Đối soát A/B mới](../../../minh-chung/task9-pt/xac-nhan-20261129/doi-soat-final/doi-soat.json) trên SQL Server 2022 Express `16.0.1220.3`, compatibility `160`, ghi `TrangThai=Dat`, `ABDaDoiSoat=true`, `IndexDaKhoiPhuc=true`, `CsdlThuDaXoa=true`. Hai ca [tranh ca](../../../minh-chung/task9-pt/xac-nhan-20261129/doi-soat-final/doi-soat-tranh-ca.json) và [tranh buổi cuối](../../../minh-chung/task9-pt/xac-nhan-20261129/doi-soat-final/doi-soat-tranh-buoi-cuoi.json) đạt riêng cho A/B; bộ thu Actual Plan được kiểm trên fixture. `DaThuSoDoChinhThuc=false`: đây là xác nhận khả năng chạy lại, không tạo số hiệu năng mới.

Tham số mới `-ThuMucDoiSoat` cho phép lưu lượt xác nhận riêng, giữ nguyên JSON chuẩn bị ngày 23/11. Ví dụ:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\do-task9-pt.ps1 -CheDo DoiSoat -ThuMucDoiSoat minh-chung\task9-pt\xac-nhan-20261129\doi-soat-moi
```

Không đo lại bộ lớn: thân DDL bảng, SP, logic thu số đo/tranh chấp và gói index A/B không đổi. Hash `Final.sql` đổi vì preamble; hash runner đổi vì đường dẫn xuất đối soát và danh sách nguồn có helper. Vì vậy phát biểu 8/8 hash ở mục 7 chỉ đúng tại lần rà HEAD `d21bfc13` ngày 27/11, không mô tả mã sau lần sửa này. Giữ nguyên manifest/20 mẫu/26 plan ngày 26/11; hash nguồn bổ sung cho các lượt mới, không sửa nguồn gốc lịch sử. Đối soát SQL mới chạy trước lần bổ sung duy nhất tên helper vào danh sách hash của runner; phần thực thi/thu số đo không đổi.

Tại lượt rà ảnh Jira trước bước chốt, **6/8 hash nguồn** của manifest 26/11 khớp nội dung LF; hai file khác là `Final.sql` và runner vì các thay đổi nêu trên. **26/26 plan** cũ đúng hash và có bộ đếm thực thi; hash manifest bộ lớn và CSV ánh xạ khớp đầu vào lượt đo. Bốn JSON tranh chấp cũ có đúng một `0`/một từ chối (`56013` cho tranh ca, `56007` cho buổi cuối), giữ `ControlledBarrier=true`, `DaKhoiPhuc=true`. Lượt rà này chỉ đọc tệp/source; số đo mới và các kiểm tra bổ sung trong runner chốt được ghi riêng ở mục 10.

## 10. Chốt kỹ thuật ngày 29/11/2026

Nguồn yêu cầu: thẻ **[Task 9] Chốt số đo, execution plan và báo cáo — Vỹ** do người dùng cung cấp. Chỉ chốt KB2/KB6 của Vỹ; không làm lại bàn giao đã có hoặc viết nhật ký AI.

### 10.1. Ảnh hưởng Task 7 và lượt xác nhận chốt

So với lượt 26/11, thân DDL bảng, hai SP, trigger PT, gói index, thư viện thu số đo và thư viện đồng thời không đổi; không có ca nghiệp vụ bị ảnh hưởng cần sinh lại bộ lớn. Khác biệt trước đó ở preamble `Final.sql` và phần output/metadata runner đã được xác nhận riêng tại mục 9. Lượt chốt bổ sung kiểm định nghĩa **hai SP và sáu trigger đang bật ngay trên CSDL**, lưu `DoiSoatTrangThai` mỗi mẫu và đo chi phí áp dụng/dung lượng index ngoài thời gian SP. Bộ nhỏ đã kiểm tra [A/B/Actual Plan/tranh chấp](../../../minh-chung/task9-pt/chot-20261129/doi-soat-nho/doi-soat.json), khôi phục index và xóa CSDL GUID trước khi chạy lượt lớn.

Mã lượt chốt: **`task9-pt_20261129_232156_bd6b87ba`**. [Manifest tổng](../../../minh-chung/task9-pt/chot-20261129/task9-pt/task9-pt_20261129_232156_bd6b87ba/manifest.json) ghi SQL Server 2022 Express `16.0.1220.3`, compatibility 160, 8 CPU logic, RAM khoảng 15,64 GiB và 617.234 lịch/562.100 buổi/226.180 InBody. Dùng lại CSDL PT GUID riêng theo manifest dữ liệu, không đo hoặc sửa CSDL chung. KB2 dùng HV1/DK11/PT1/CN1/ca5 ngày **01/12/2026**; KB6 dùng PT1 ngày **04/01/2026**, trả bảy lịch.

### 10.2. Số đo và plan được chốt

Mỗi bản/mỗi KB: một warmup, năm mẫu hợp lệ, một lượt thu Actual Plan riêng. Trung vị từng chỉ số lấy từ năm mẫu; các lượt khác ngày không được gộp.

| Điểm gọi | Reads A → B | CPU ms A → B | Elapsed ms A → B | Giảm reads / CPU / elapsed |
| --- | ---: | ---: | ---: | ---: |
| KB2 đặt lịch | 4.988 → 54 | 67,102 → 3,439 | 70,621 → 6,855 | 98,92% / 94,87% / 90,29% |
| KB6 xem lịch | 5.082 → 85 | 78,575 → 1,058 | 78,583 → 1,059 | 98,33% / 98,65% / 98,65% |

[Số đo gốc KB2](../../../minh-chung/task9-pt/chot-20261129/KB2/task9-pt_20261129_232156_bd6b87ba/so-do.json) và [KB6](../../../minh-chung/task9-pt/chot-20261129/KB6/task9-pt_20261129_232156_bd6b87ba/so-do.json) giữ đủ 20 mẫu; raw Messages và kết quả ở `A/`, `B/` cùng thư mục. Không cộng thời gian câu con hoặc dùng thời gian có blocker làm độ trễ SP.

Có **26/26 Actual Plan đúng hash và có bộ đếm thực thi**: 11 plan KB2 và hai plan KB6 mỗi bản. [Plan03 KB2 A](../../../minh-chung/task9-pt/chot-20261129/KB2/task9-pt_20261129_232156_bd6b87ba/A/actual-plan_plan03.sqlplan) quét 617.234 lịch/4.941 reads, [B](../../../minh-chung/task9-pt/chot-20261129/KB2/task9-pt_20261129_232156_bd6b87ba/B/actual-plan_plan03.sqlplan) seek trả 0/2 reads; operator B không có `ActualRowsRead`. [Plan02 KB6 A](../../../minh-chung/task9-pt/chot-20261129/KB6/task9-pt_20261129_232156_bd6b87ba/A/actual-plan_plan02.sqlplan) quét 617.234 lịch/4.941 reads để trả bảy, [B](../../../minh-chung/task9-pt/chot-20261129/KB6/task9-pt_20261129_232156_bd6b87ba/B/actual-plan_plan02.sqlplan) đọc/trả bảy/ba reads. B vẫn có Sort và lookup chi tiết buổi; A cấp 1.104 KB bộ nhớ, dùng 24 KB. Không thấy spill; cảnh báo parameterization của `IX_LICH_SU_DIEU_CHUYEN_DangMo` vẫn ở KB2 A/B.

[Hình KB2](../../../docs/bao-cao/images/task9-vy/chot-20261129/kb2-ab-plan.svg) và [KB6](../../../docs/bao-cao/images/task9-vy/chot-20261129/kb6-ab-plan.svg) dựng từ XML, chỉ trích operator đọc lịch. Chúng không thay file `.sqlplan` hoặc được gọi là ảnh SSMS. [Báo cáo](../../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md) mục 5.1.2/5.2.1 dùng số và hình của lượt chốt này.

### 10.3. Đồng thời, số buổi và lịch sau giao dịch

Manifest lưu `DoiSoatTrangThai` trong từng mẫu và đối soát A/B: trước đặt DK11 còn **1 buổi/0 giữ chỗ/1 khả dụng**; sau đặt còn **1/1/0**, trạng thái `DaDat`; sau reset về **1/0/1**. Ví dụ A/run01 là lịch `617265`. Toàn bộ 20 trace trước/reset khớp; KB6 chỉ đọc. Tổng lịch/buổi/hoa hồng/InBody sau khôi phục khớp trạng thái đầu. Không reseed IDENTITY.

| Thử nghiệm | A | B | Trạng thái sau giao dịch |
| --- | --- | --- | --- |
| [Tranh ca](../../../minh-chung/task9-pt/chot-20261129/KB2/task9-pt_20261129_232156_bd6b87ba/dong-thoi/TRANH_CA/A.json) | Một `0`, một `56011` | Một `0`, một `56013` | Đúng một lịch; số buổi hai đăng ký không giảm |
| [Tranh buổi cuối](../../../minh-chung/task9-pt/chot-20261129/KB2/task9-pt_20261129_232156_bd6b87ba/dong-thoi/TRANH_BUOI_CUOI/A.json) | Một `0`, một `56007` | Một `0`, một `56007` | Còn một buổi/một giữ chỗ/khả dụng 0 |

Mỗi thư mục có bản B tương ứng. Cả bốn JSON ghi đúng hai phiên chờ khóa có điều khiển, `IsCorrect=true`, `DaKhoiPhuc=true`, unique index trước/sau khớp. Trạng thái sau transaction được chụp trước reset. Chứng cứ này xác nhận tính đúng khi tranh chấp, không phải đo tải đồng thời tự nhiên.

### 10.4. Quyết định và chi phí

**Chọn gói B cho KB2/KB6 trong phạm vi thực nghiệm đã xác định.** Cả hai SP giảm reads/CPU/elapsed, đầu ra A/B khớp và tính đúng vẫn được giữ. INSERT đã bao gồm chi phí duy trì hai index thêm. Snapshot dung lượng và thời gian áp dụng script được lưu trong `ChiPhiIndexAB`:

| Index B | Dòng | UsedKB | ReservedKB |
| --- | ---: | ---: | ---: |
| `IX_TASK7_PT_DaDat_MaDK` | 384 | 16 | 72 |
| `IX_TASK7_PT_HLV_NgayTap` | 617.234 | 33.344 | 33.416 |
| Tổng | — | 33.360 | 33.488 |

Đơn vị KB của snapshot là 1.024 byte: tổng dùng khoảng **32,58 MiB**. Một lần áp dụng script A/B tốn **202,3909/1.864,6148 ms**, gồm SQL/roundtrip/kiểm metadata; không phải thời gian build thuần hoặc trung vị. Các bước này không nằm trong năm mẫu SP.

Giữ giới hạn cache nóng, một bộ tham số, mật độ chỉ 384 lịch chờ, KB6 chỉ xem lịch và race có blocker. Chưa tách đóng góp từng index hoặc xác nhận p95, tải lạnh, mọi PT/ngày, mọi mật độ giữ chỗ và bộ chung Quyên. Không gán biến động CPU giữa ngày 26/11 và 29/11 cho thay đổi mã nghiệp vụ. Hai unique filtered index vẫn bắt buộc ở A/B.

### 10.5. Chạy lại và trạng thái hoàn thành

```powershell
# Xác nhận bộ đo trên CSDL nhỏ mới, tự xóa sau thử.
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\do-task9-pt.ps1 -CheDo DoiSoat -ThuMucDoiSoat minh-chung\task9-pt\luot-chot-moi\doi-soat-nho
# Đo trên bộ PT lớn đã bàn giao, tạo mã phép đo mới; không ghi đè lượt chốt cũ.
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\do-task9-pt.ps1 -CheDo Do -ThuMucMinhChung minh-chung\task9-pt\luot-chot-moi
# Dựng lại hai hình của lượt chốt hiện tại, không kết nối SQL.
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tao-hinh-plan-pt.ps1
```

Đã lưu script/nguồn/hash, số gốc, trung vị, Actual Plan, đối soát và nhận xét mục 5; số liệu kỹ thuật phần Vỹ được chốt trước hạn 06/12. Chưa ghi nhận Huy duyệt, không đổi Jira hoặc áp dụng B vào CSDL chung. Index và dữ liệu thử đã khôi phục; CSDL nhỏ đã xóa, CSDL lớn cùng CSV ánh xạ được giữ để chạy lại. Chỉ dọn file tạm/rỗng và hình cũ đã được thay trong báo cáo; giữ nguyên toàn bộ raw/plan của lượt đầu ngày 26/11.

| Tác vụ / Mục đích | Kiến thức truyền cho AI (Prompt Input) | Kết quả nhận được (Output) | Đánh giá và Điều chỉnh |
| --- | --- | --- | --- |
| Task 09 Vỹ: chuẩn bị đo KB2/KB6 từ 24/11 | Yêu cầu giữ unique filtered index trong A/B, lưu riêng tranh ca và tranh buổi cuối; đối chiếu Word, báo cáo, bộ đo chung và SP/trigger thực | Runner có chặn ngày, bộ thu số liệu/Actual Plan, hai ca đồng thời, JSON đối soát và hướng dẫn | Đối soát tự động trên fixture đạt; giữ số liệu/plan chính thức ở trạng thái chưa thu ngày 23/11. Đã dọn CSDL và file thử, giữ JSON bằng chứng; chưa có đánh giá/xác nhận của Vỹ hoặc reviewer. |
| Task 09 Vỹ: đo lượt đầu ngày 26/11/2026 | Người dùng yêu cầu tiếp tục đo khi A/B đã đối soát, giữ unique index, lưu riêng hai ca tranh chấp và dọn file thừa | Đối soát lại trên bộ lớn; 20 mẫu đo, 26 Actual Plan, 4 JSON tranh chấp, môi trường/hash/median và giải thích plan ở mục 6 | Lượt chạy đạt và trạng thái đã khôi phục; giữ nguyên dữ liệu/số đo thật, tách bằng chứng chuẩn bị. Kết luận giới hạn ở dữ liệu đã làm nóng/tham số đã chọn; chưa có đánh giá/xác nhận của Vỹ hoặc reviewer. |
| Rà nhánh bổ sung ngày 27/11/2026 | Người dùng yêu cầu kiểm tra ảnh hưởng tới Task 09 Vỹ và điều chỉnh nếu cần | 8 hash nguồn và 26 plan cũ vẫn khớp; ghi nhận bộ chung mới và các khác biệt engine/quy mô/manifest | Chỉ chỉnh tài liệu nguồn và giới hạn; không đo lại khi logic đo không đổi, không gắn số đo cũ cho bộ chung, không tự nới guard. Chưa có review nhóm hoặc phép đo trên bộ chung. |
