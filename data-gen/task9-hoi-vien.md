# Task 9 — Sinh và đối soát dữ liệu lớn của Huy

Phạm vi: hội viên/gói → nhận hóa đơn → đăng ký/thẻ → log check-in, phục vụ KB1/KB7. Reviewer dự kiến: Vỹ; chưa có xác nhận review. Nguồn phân công: [Task mức vật lí](https://docs.google.com/document/d/1h3XpW390-X94S38uXVKm8uXky6ogvPOZkra0vC9Hn1M/edit), phần Task 9 và T12.

## Cách chạy độc lập

Chạy Windows PowerShell 5.1 hoặc PowerShell 7 tại thư mục gốc repo, dùng tài khoản Windows có quyền tạo CSDL trên SQL Server đã cài. Runner luôn tạo tên `FitLife_Task9_Huy_<GUID>` mới và giữ lại CSDL/minh chứng; không nhận tên CSDL nhóm để ghi vào.

```powershell
# Thử nhỏ trước: 120 hội viên, 300 đăng ký, 4.200 log trong 7 ngày.
.\scripts\chay-task9-huy.ps1 -ServerInstance localhost -QuyMo Nho

# Bộ lớn: 80.000 hội viên, 200.000 đăng ký, 1.656.000 log trong 92 ngày.
.\scripts\chay-task9-huy.ps1 -ServerInstance localhost -QuyMo Lon
```

`-Seed` mặc định `20261105`; seed dịch cách phân bổ lượt cho hội viên/cổng, không đổi số dòng. Giữ cùng phiên bản script, cấu hình và dữ liệu nền để tái tạo cùng nội dung. Không dựa vào việc mã IDENTITY giữ nguyên giữa hai CSDL: các bước đều tra ánh xạ thật.

Runner dùng hóa đơn Online giả lập, đúng chủ/gói/ngày/số lượng để kiểm tra độc lập phần Huy. Đây không phải bộ hóa đơn, voucher, kho hoặc Loyalty của Quyên. Không dùng doanh thu/điểm từ fixture này làm minh chứng hoàn thành KB3/KB5/KB8. Runner nạp DDL và nền Mỹ, không tự cài toàn bộ trigger/thủ tục Task 7; kết quả là kiểm tra bộ sinh trên schema, không thay kiểm thử tích hợp nghiệp vụ.

Nếu lỗi giữa lượt, giữ CSDL/thư mục để xem `tong-ket.json`. Sửa nguyên nhân rồi tạo lượt mới; không chạy lại script log để nạp nối một bộ đang dở. Không có cơ chế tiếp tục từ ngày bị lỗi hoặc tự xóa dữ liệu cũ.

## Quy mô và phân bố

Mốc tham chiếu cố định `T=01/11/2026`, ngày nghiệp vụ UTC+7. `GioVao`, `NgayLap`, thời điểm đăng ký/kích hoạt thẻ lưu UTC. Bộ lớn có cửa sổ `[01/08/2026,01/11/2026)`, tương ứng UTC `[31/07/2026 17:00,31/10/2026 17:00)`. Các nhóm giả định dưới đây là cấu hình thử được chọn, chưa phải bộ dữ liệu chung đã được Quyên chốt.

- 80.000 hồ sơ tổng; 36.000 người có đăng ký Trọn gói 6 tháng tại T. Tài liệu cập nhật nhắm khoảng 36.000 hội viên, phần quy mô đề xuất cũ tách 80.000 hồ sơ/36.000 đang hoạt động. Runner giữ cách tách này và ghi rõ hai số, không coi hai đoạn là cùng một quy mô đã thống nhất.
- 200.000 đăng ký gồm 160.400 Trọn gói cũ hết hạn, 3.600 PT 36 buổi và 36.000 Trọn gói 6 tháng. PT không có hạn tháng; ban đầu chưa có buổi hoàn thành nên còn đủ 36 buổi.
- 18.000 check-in/ngày × 92 ngày = 1.656.000 dòng. Mỗi ngày có đúng 11.700 lượt trong `[17:00,20:00)` VN, tức 65%; 6.300 lượt còn lại ở `[06:00,17:00)` và `[20:00,22:00)`.
- Nhóm 20% hội viên hoạt động nhận 60% lượt; phần còn lại nhận 40%. Manifest chọn người ít/nhiều lịch sử theo số đếm thực tế, thêm người không có check-in. Không mặc định người nhiều check-in cũng nhiều InBody.
- Log trải trên đủ 12 chi nhánh; chỉ lấy cổng hoạt động ở chi nhánh mở từ 06:00 đến 22:00. Bộ v1 sinh log bằng quyền Trọn gói toàn chuỗi để không phụ thuộc số buổi PT sau khi Vỹ hoàn thành buổi. Chưa tạo tập log dùng riêng quyền PT.
- Các hồ sơ được tạo tại chi nhánh 1 bởi lễ tân 49 ngày 01/10/2024, theo lịch công tác trong nền Mỹ; đây là giới hạn fixture v1, không giả định có lễ tân tại cả 12 chi nhánh. Chi nhánh lập hóa đơn yêu cầu được phân bổ theo hội viên qua 12 cổng.

## Ghép vào bộ dữ liệu của Quyên

Mỗi file SQL có `@CsdlThu=NULL`, phải xác nhận đúng tên CSDL thử. Riêng bước 1 cần điền các tham số quy mô, seed, hai ngày, chi nhánh/lễ tân. Mẫu đầy đủ nằm trong cấu hình [runner](../scripts/chay-task9-huy.ps1). Vùng định danh: SĐT `0989xxxxxx`, CCCD `999999xxxxxx`, email `t9.huy.*@example.invalid`, QR `T9-HUY-<STT>`. Dừng nếu trùng dữ liệu hoặc đã có schema hỗ trợ `task9_huy`.

- Mỹ nạp nền có 12 chi nhánh/cổng và lễ tân đúng công tác. Nạp [hội viên/gói](task9-hoi-vien-goi.sql). Bước này tạo hồ sơ, danh mục và bảng yêu cầu hóa đơn; chưa tạo đăng ký hay log.
- Gửi Quyên `ban-giao-quyen-0.csv` (STT hội viên → MaHV thực) và `ban-giao-quyen-1.csv` (STT yêu cầu, MaHV, MaGoi, MaCN, ngày mua UTC, ngày bắt đầu VN, giá tham khảo, số lượng 1). Cột STT ở hai file thuộc hai bảng khác nhau; không nối chúng trực tiếp với nhau. Khóa bàn giao yêu cầu là `(phiên bản dataset, STT yêu cầu)`.
- Quyên lập hóa đơn/chi tiết thật, rồi nạp ánh xạ `task9_huy.HoaDon(STT,MaHD)` bằng STT yêu cầu. Không dùng [fixture hóa đơn](../scripts/task9-huy-hoa-don-gia-lap.sql) trong bộ chung. Các yêu cầu v1 là hóa đơn một dòng, một đơn vị gói; nếu nhóm đổi thành nhiều dòng/số lượng >1, cần sửa hợp đồng và kiểm tra trước khi ghép.
- Chạy [đăng ký/thẻ](task9-dang-ky-the.sql). Script kiểm chủ, gói, ngày, chi nhánh, tiền và số lượng trước khi tạo; có sai sót sẽ dừng. Thẻ được kích hoạt ở lần mua đầu, không chọn ngẫu nhiên thời điểm trước khi có gói.
- Gửi Vỹ `ban-giao-vy-0.csv`, gồm MaDK/MaHV/gói PT/chi nhánh/ngày bắt đầu/số buổi thật. Vỹ sinh lịch, buổi hoàn thành, InBody và đánh giá; phối hợp Mỹ ghi hoa hồng, rồi đối soát `SoBuoiConLai = SoBuoiTong - số buổi hoàn thành`. Huy không sinh thay các bảng này.
- Chạy [sinh check-in](task9-checkin.sql), commit theo lô một ngày. Trước mỗi lô kiểm thời điểm mua/kích hoạt thẻ và hiệu lực gói; không gọi hàng triệu lần thủ tục dùng đồng hồ hiện tại để tạo log lịch sử.
- Chạy [đối soát](task9-doi-soat.sql) và `DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS`. File đối soát chỉ đọc nghiệp vụ; bảng tạm/index hỗ trợ nằm trong tempdb. Không thêm/xóa index tối ưu trên bảng nghiệp vụ. Sau khi Vỹ/Quyên ghép lại, chạy trong kết nối mới để tránh trùng tên bảng tạm của lượt trước.

Ví dụ ánh xạ hóa đơn do Quyên bàn giao, dùng mã thật thay các số mẫu:

```sql
-- STT là khóa yêu cầu trong task9_huy.YeuCauHoaDon, không phải MaHV.
INSERT task9_huy.HoaDon(STT,MaHD) VALUES (1,12345);
```

## Minh chứng và tiêu chí đối soát

Runner ghi vào `../_artifacts/task9-huy-<GUID>/`. Các file CSV/JSON sinh ra không đưa vào Git.

- `tong-ket.json`: trạng thái PASS/FAIL, tên CSDL, cấu hình, seed, thời điểm và số kiểm tra.
- `moi-truong-0.json`: máy, phiên bản/edition SQL Server, compatibility. `nguon-sha256.json`: SHA-256 các file SQL đã dùng. `ket-qua.txt`: transcript.
- `doi-soat-0.json`: số lỗi theo tiêu chí; phải bằng 0. Kiểm số lượng, liên kết, tiền/số lượng gói trong hóa đơn, quyền lịch sử, cổng/chi nhánh/giờ mở, bộ đếm PT và trạng thái FK/CHECK.
- `doi-soat-1.json`: số dòng từng bảng của Huy; `doi-soat-2.json`: theo tháng VN/chi nhánh; `doi-soat-3.json`: theo giờ VN.
- `doi-soat-4.json`: mã mẫu `IT`, `NHIEU`, `RONG`, QR/cổng, T, khoảng ngắn/dài và số dòng thực tế từng nhánh. Từ bản sửa 23/11, dùng `SoLuotNgan/Dai`, `SoBuoiPTNgan/Dai`, `SoInBodyNgan/Dai`, `SoDanhGiaNgan/Dai`; `SoGoi` là snapshot chung hai khoảng. `SoLuot` giữ làm tổng lượt để chọn mẫu, không dùng thay số dòng của cửa sổ ngắn. `doi-soat-5.json` ghi rõ phụ thuộc PT, không chuyển số dòng 0 thành kết luận đã đủ dữ liệu PT.
- `kb7-<vai trò>-<Ngan/Dai>-<nhánh>-0.json`: kết quả SELECT thật; `kb7-so-dong-theo-khoang-0.json/csv` ghi ngày, số dòng manifest/thực tế của từng mẫu, khoảng và nhánh; chưa phải số đo hiệu năng. Truy vấn không thay phân quyền API.

Kiểm tra thêm lỗi/biên trên CSDL nhỏ do runner vừa tạo:

```powershell
.\scripts\test-task9-huy.ps1 -ServerInstance localhost `
  -Database FitLife_Task9_Huy_<GUID_cua_luot_nho> `
  -OutputDirectory ..\_artifacts\task9-huy-<GUID_cua_luot_nho>
```

Ca thử sửa sai chi nhánh, hủy quyền gói và làm lệch số buổi đều phải bị đối soát phát hiện. Thử hết hạn ở trạng thái hiện tại vẫn giữ quyền lịch sử. Thử SELECT đúng cận dưới/loại cận trên UTC. Các sửa đổi thử nằm trong transaction và rollback; một số fixture biên thời gian chỉ dùng để thử SELECT, không bàn giao thành log nghiệp vụ. File `kiem-tra-loi-bien.json` lưu kết quả.

## Kết quả đã chạy ngày 20/11/2026

Đã chạy trên SQL Server 2025 Standard Developer `17.0.1155.3`, compatibility 160. Đây không phải kiểm thử engine SQL Server 2022 native.

- Bộ nhỏ đạt 27/27 kiểm tra, có 120 hội viên, 300 đăng ký, 120 thẻ và 4.200 log. [Tổng kết](../../_artifacts/task9-huy-91225abf90e04a2498f25859e191290f/tong-ket.json). Bộ lỗi/biên đạt thêm 14/14, gồm ba ca tham chiếu KB1 tại T; [minh chứng](../../_artifacts/task9-huy-91225abf90e04a2498f25859e191290f/kiem-tra-loi-bien.json).
- Bộ lớn đạt 27/27 kiểm tra, có 80.000 hội viên, 200.000 đăng ký, 80.000 thẻ và 1.656.000 log. CSDL giữ lại `FitLife_Task9_Huy_09cfd8ef8a8e4229a809bb8365eddda5`. [Tổng kết](../../_artifacts/task9-huy-09cfd8ef8a8e4229a809bb8365eddda5/tong-ket.json), [số dòng](../../_artifacts/task9-huy-09cfd8ef8a8e4229a809bb8365eddda5/doi-soat-1.json), [mẫu KB7](../../_artifacts/task9-huy-09cfd8ef8a8e4229a809bb8365eddda5/doi-soat-4.json).
- Mẫu bộ lớn: MaHV `18306` có 22 lượt; MaHV `1` có 138 lượt; MaHV `36001` không có lượt. Đây là tổng cửa sổ 92 ngày. Ba nhánh PT/InBody/đánh giá chưa có dữ liệu dương tính và được ghi là chờ Vỹ.
- Phân bố log bộ lớn có 138.000 lượt/chi nhánh. Toàn kỳ có 1.076.400 lượt trong 17–20h, tức 65%; [phân bố tháng/chi nhánh](../../_artifacts/task9-huy-09cfd8ef8a8e4229a809bb8365eddda5/doi-soat-2.json), [giờ](../../_artifacts/task9-huy-09cfd8ef8a8e4229a809bb8365eddda5/doi-soat-3.json).
- Lượt phát triển lớn đầu bị dừng do bước kiểm hóa đơn quét lặp chi tiết. Đã sửa thành gom nhóm một lần và chạy lại từ CSDL mới như trên; giữ lượt dở để chẩn đoán. Không dùng thời gian nạp dữ liệu làm số đo hiệu năng KB1/KB7.

Các đường dẫn `_artifacts` là minh chứng local trong thư mục cha, không được đóng gói vào Git cùng script. Khi gửi nhóm cần gửi kèm thư mục minh chứng tương ứng hoặc để Quyên chạy lại runner.

## Phần còn chờ

Chờ Quyên ghép hóa đơn/Loyalty thật, Vỹ cung cấp lịch sử PT/InBody/đánh giá có dữ liệu dương tính và review, Mỹ đối soát báo cáo từ log. Bản này hoàn thành bộ sinh và đối soát riêng phần Huy; không xác nhận bộ lớn toàn nhóm đã chốt. Phép đo A/B, index/partition, logical reads, CPU, elapsed và Actual Execution Plan thuộc phần tiếp theo của Task 9, chưa thực hiện trong bàn giao này.

## Kiểm tra review ngày 23/11/2026

Cả hai ý review đúng trên commit `ae880fd` của `task-09/huy`.

- Runner UTF-8 không BOM có dấu tiếng Việt. Windows PowerShell `5.1.26100.9818` đọc mặc định sai mã và báo `Unexpected token` tại dòng 15. Đã lưu runner, script kiểm thử và hai helper Task 9 bằng **UTF-8 có BOM**; không bắt buộc người dùng cài PowerShell 7. Khi sửa file nhớ giữ BOM. Đọc SQL vẫn ghi rõ `-Encoding UTF8`.
- Bản cũ có ngày ngắn/dài trong manifest nhưng chỉ kiểm truy vấn ở khoảng dài. Tổng PT/InBody/đánh giá không lọc ngày nên có thể lệch khi ghép dữ liệu Vỹ. Đã thay bằng số đếm riêng từng khoảng, dùng `NgayTap` cho buổi PT/đánh giá, `NgayDo` cho InBody và biên VN đổi UTC cho check-in. Buổi chưa đánh giá vẫn được đếm ở nhánh PT vì dùng LEFT JOIN; nhiều lần InBody vẫn là nhiều dòng.
- Trường `SoBuoiPT`, `SoInBody`, `SoDanhGia` không phân biệt khoảng ở manifest cũ được thay bằng các trường hậu tố `Ngan`/`Dai`. Không sửa các truy vấn benchmark. Nhánh GOI không lọc ngày; cùng một số `SoGoi` cho cả hai khoảng.
- Runner chạy cả hai cửa sổ qua [helper đối chiếu](../scripts/task9-kiem-tra-kb7.ps1), lưu kết quả từng nhánh và bảng số dòng riêng. Bộ nhỏ chỉ có 7 ngày nên ngắn/dài bằng nhau; dùng fixture bổ sung có khoảng dài 01/10–01/11 và ngắn 25/10–01/11 để phát hiện lỗi đếm.

Runner trên Windows PowerShell 5.1 đạt **39/39**, [tổng kết](../../_artifacts/task9-huy-985cf2e594a742719bf46b6b14f46a05/tong-ket.json), [bảng số dòng](../../_artifacts/task9-huy-985cf2e594a742719bf46b6b14f46a05/kb7-so-dong-theo-khoang-0.json). Lượt kiểm PowerShell 7 cũng đạt 39/39. Bộ lỗi/biên mở rộng đạt **26/26**, trong đó fixture độc lập có PT ngắn/dài **2/3**, InBody **3/4**, đánh giá **0/1**, dữ liệu đúng cận dưới được lấy và đúng cận trên bị loại; [kết quả](../../_artifacts/task9-huy-985cf2e594a742719bf46b6b14f46a05/kiem-tra-loi-bien.json), [số dòng fixture](../../_artifacts/task9-huy-985cf2e594a742719bf46b6b14f46a05/kb7-fixture-theo-khoang.json). Fixture PT chỉ để kiểm SELECT và rollback sau chạy; không thay dữ liệu nghiệp vụ Vỹ.

Đã kiểm chỉ đọc lại trên bộ lớn 1.656.000 log còn giữ từ 20/11, không sinh lại. Đạt **38/38** (14 tiêu chí audit và 24 so sánh KB7, không chạy lại DBCC trong lượt chỉ đọc này). Mẫu ít MaHV 18306 có **1/22** lượt ngắn/dài; mẫu nhiều MaHV 1 có **11/138**; mẫu rỗng 36001 có **0/0**. [Manifest mới](../../_artifacts/task9-review-large-20261123/ma-mau.json), [bảng đối chiếu](../../_artifacts/task9-review-large-20261123/so-dong.json), [tổng kết](../../_artifacts/task9-review-large-20261123/tong-ket.json). Bộ lớn chưa ghép PT/InBody dương tính nên các số đó vẫn 0; kiểm cửa sổ dương tính dựa vào fixture rollback riêng, không coi đó là đã hoàn tất tích hợp dữ liệu nhóm.
