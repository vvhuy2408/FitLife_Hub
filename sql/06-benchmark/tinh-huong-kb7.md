# KB7 — Tình huống kiểm thử lịch sử của Huy

Phiên bản `task3-huy-v1`, ngày 07/11/2026. Người viết: Huy với hỗ trợ AI; người review: Vỹ, chưa có xác nhận. Bốn tình huống gốc theo sườn Task 3; kết quả thực tế của nhóm để trống.

## 1. Chốt dữ liệu và phạm vi

- Chuẩn bị dữ liệu hợp lệ của hội viên, đăng ký/gói, check-in, lịch PT, buổi hoàn thành, đánh giá, InBody và nhân sự PT. Huy nhận phần PT/InBody từ Vỹ và nhân sự/thiết bị từ Mỹ; chưa dùng mã tự đoán.
- Mốc đề xuất T = đầu ngày 01/11/2026 tại Việt Nam. Khoảng ngắn: `[25/10/2026, 01/11/2026)`; khoảng dài: `[01/05/2026, 01/11/2026)`. Đây là tham số chuẩn bị, không khẳng định đã có dữ liệu.
- Với check-in lưu UTC, khoảng ngắn tương ứng `[2026-10-24T17:00:00Z, 2026-10-31T17:00:00Z)`; khoảng dài `[2026-04-30T17:00:00Z, 2026-10-31T17:00:00Z)`. Chuyển biên một lần, không áp hàm lên `GioVao` trong WHERE.
- Chọn hai hội viên ít/nhiều lịch sử từ cùng dataset; ghi số dòng thật từng nhánh trong khoảng dài. Có thể chọn người có ít nhất/nhiều nhất check-in có phát sinh, kèm số buổi PT/InBody/gói thực tế; không mặc định người nhiều check-in cũng nhiều InBody. Nếu bộ nhỏ chưa phân hóa thì ghi hạn chế, không sinh số liệu để giả đạt quy mô lớn.
- Manifest: dataset = ; HV_it = ; HV_nhieu = ; T = ; số check-in/PT/InBody/gói của mỗi HV = ; mã các bản ghi biên/đối chứng = ; file tham số/hash = .
- Bốn nhánh đo tách riêng: `CHECKIN` theo GioVao; `PT_DANHGIA` theo NgayTap, một dòng/buổi hoàn thành; `INBODY` theo NgayDo, một dòng/lần đo; `GOI` trả toàn bộ đăng ký/số buổi ở trạng thái dataset, không lọc theo cửa sổ lịch sử và không tái tạo số dư quá khứ.
- Truy vấn mẫu: [kb7-checkin.sql](kb7-checkin.sql), [kb7-pt-danh-gia.sql](kb7-pt-danh-gia.sql), [kb7-inbody.sql](kb7-inbody.sql), [kb7-goi.sql](kb7-goi.sql). Sao chép và điền `@MaHV`; đổi cùng biên ngày ở ba nhánh có lọc thời gian.
- `@MaHV` là định danh phải lấy từ người dùng đã được lớp gọi xác thực. Các SELECT benchmark không tự xác thực người dùng và không chứng minh BR-REV01 đã được ứng dụng bảo vệ.

## 2. Cách chạy và đối soát chung

- Chạy truy vấn kiểm đếm/đối soát trên fixture trước phần đo, lưu tập khóa và giá trị chuẩn của từng nhánh. Với bộ nhỏ, liệt kê thủ công các bản ghi thuộc/ngoài khoảng để có kết quả độc lập, không dùng chính truy vấn đang thử làm bằng chứng duy nhất.
- Chạy từng file nhánh qua bộ đo chung: một warmup, năm lượt, Actual Plan ở lượt riêng. Không cộng trung vị bốn nhánh rồi coi đó là trung vị toàn API.
- Mỗi nhánh phải chỉ có MaHV đang thử. Check-in và InBody có ORDER BY thời gian giảm dần rồi PK giảm dần; PT theo ngày và mã lịch. A/B giữ cùng thứ tự và không thêm TOP/phân trang ở riêng một bản.
- PT/đánh giá dùng LEFT JOIN để giữ buổi chưa đánh giá; `DaDanhGia` suy từ bản ghi đánh giá, không sửa chi tiết buổi. InBody lấy riêng để nhiều lần đo không nhân dòng PT/đánh giá.
- Đối soát gói theo MaDK và số buổi tại dataset, không trừ buổi khi tra cứu. Với PT, có thể kiểm lại `SoBuoiTong - số buổi hoàn thành` theo liên kết lịch để phát hiện dữ liệu nền sai, ngoài phần đo.
- Các nhánh đều chỉ đọc: so số dòng/dữ liệu trước-sau của fixture, không cần reset. Nếu chạy thêm gửi đánh giá, đó là tình huống ghi riêng và cần reset riêng.
- Minh chứng: `minh-chung/KB7/<ma-phep-do>/KB7_<dataset>_<A/B>_THnn_<CHECKIN/PT_DANHGIA/INBODY/GOI>_runmm_messages.txt`; lưu result, manifest và plan tương ứng.

## 3. KB7-TH01 — Ít lịch sử, khoảng ngắn

- Mục tiêu: BR-REV01; kiểm tra tra cứu đúng hội viên và biên khoảng ngắn.
- Dữ liệu đầu: HV_it đã chọn, số dòng chuẩn theo từng nhánh; có bản ghi ngoài khoảng và của hội viên khác để phát hiện lọc sai. Ghi cả nhánh trả rỗng nếu fixture thực tế không có dữ liệu.
- Đầu vào: `@MaHV=HV_it`, `@TuNgayVN='20261025'`, `@DenNgayVN='20261101'`; người gọi trong ca nghiệp vụ là chính HV_it.
- Bước chạy: lưu đối soát chuẩn → điền/sao chép bốn file → chạy từng nhánh → so tập khóa/giá trị/thứ tự → đo bằng quy trình chung khi kết quả đã đúng.
- Mong đợi: từng nhánh chỉ trả đúng HV_it và đúng thời gian áp dụng cho nhánh; GOI trả snapshot toàn bộ đăng ký. Buổi chưa đánh giá vẫn có dòng với SoSao NULL/DaDanhGia=0; không có thay đổi dữ liệu.
- Reset: không cần cho truy vấn chỉ đọc; xác nhận dataset không bị phiên khác thay đổi.
- Kết quả thực tế/số dòng/số đo: chưa có dữ liệu nhóm; review chưa có.

## 4. KB7-TH02 — Ít lịch sử, khoảng dài

- Mục tiêu: so phạm vi thời gian trên cùng HV, giữ đúng dữ liệu khi nối bảng.
- Dữ liệu đầu: dùng đúng HV_it và dataset của TH01; chuẩn bị tập kết quả dài, không thay dữ liệu giữa TH01/TH02.
- Đầu vào: `@MaHV=HV_it`, `@TuNgayVN='20260501'`, `@DenNgayVN='20261101'`; GOI dùng cùng MaHV và không có bộ lọc thời gian.
- Bước chạy: giữ T, đổi ngày bắt đầu trong ba file có lọc → đối soát → chạy từng nhánh theo bộ đo chung.
- Mong đợi: tập khóa TH01 là tập con của TH02 cho CHECKIN/PT_DANHGIA/INBODY nếu dataset không đổi; số dòng/giá trị khớp chuẩn. GOI giống TH01 vì chỉ đổi cửa sổ lịch sử. Không nhân/mất dòng do JOIN; không mặc định khoảng dài chắc chắn chậm hơn.
- Reset: không cần; kết quả thực tế/số đo chưa có, review chưa có.

## 5. KB7-TH03 — Nhiều lịch sử, khoảng ngắn

- Mục tiêu: kiểm tra/đo trên HV có lịch sử lớn hơn, cùng khoảng ngắn.
- Dữ liệu đầu: HV_nhieu theo manifest; ghi số dòng từng nhánh thực tế, không yêu cầu số dòng trả về trong 7 ngày luôn nhiều hơn HV_it.
- Đầu vào: `@MaHV=HV_nhieu`, `@TuNgayVN='20261025'`, `@DenNgayVN='20261101'`; người gọi nghiệp vụ là chính HV_nhieu.
- Bước chạy: lưu kết quả chuẩn của HV_nhieu → đổi MaHV ở cả bốn file, giữ biên ngắn → chạy/đối soát từng nhánh → đo nếu đúng.
- Mong đợi: chỉ dữ liệu HV_nhieu, đúng biên và đúng đơn vị dòng; không lẫn HV_it. Không thay gói/số buổi/đánh giá. Lưu số dòng thật để giải thích chi phí; chưa có kết luận hiệu năng.
- Reset: không cần; kết quả thực tế/số đo chưa có, review chưa có.

## 6. KB7-TH04 — Nhiều lịch sử, khoảng dài

- Mục tiêu: kiểm tra/đo trên cùng HV_nhieu với khoảng dài, phát hiện nhân dòng do JOIN nhiều-nhiều.
- Dữ liệu đầu: cùng HV_nhieu/dataset của TH03; nên có ít nhất một buổi có nhiều lần đo InBody và một buổi chưa đánh giá khi fixture hỗ trợ.
- Đầu vào: `@MaHV=HV_nhieu`, `@TuNgayVN='20260501'`, `@DenNgayVN='20261101'`; GOI không lọc thời gian.
- Bước chạy: đổi biên dài ở ba nhánh → kiểm tra số buổi PT theo MaBuoiTap và số lần đo theo MaInBody độc lập → so chuẩn → đo từng nhánh.
- Mong đợi: TH03 là tập con TH04 đối với ba nhánh lịch sử; PT vẫn đúng một dòng mỗi buổi hoàn thành, InBody giữ từng lần đo; GOI giống TH03. A/B phải trả cùng nội dung/thứ tự trước khi so reads/CPU/elapsed.
- Reset: không cần; kết quả thực tế/số đo chưa có, review chưa có.

## 7. Kiểm tra bổ sung và phụ thuộc nghiệp vụ

- Bản ghi đúng cận dưới được lấy, đúng cận trên bị loại; thử check-in tại 17:00 UTC để phát hiện sai ngày Việt Nam. HV không có lịch sử phải trả danh sách rỗng, không rơi sang dữ liệu người khác.
- Thử người dùng HV_it yêu cầu MaHV của HV_nhieu tại API/thủ tục có xác thực: phải bị từ chối hoặc bị cố định về chủ tài khoản theo thiết kế. Việc chạy SELECT trực tiếp bằng tài khoản quản trị không kiểm tra được quyền này.
- Khi triển khai phần gửi đánh giá của KB7, cần thử riêng: buổi hoàn thành đúng chủ được chấm 1–5 sao một lần; buổi chưa hoàn thành, sai chủ, sao ngoài miền hoặc đánh giá lặp phải bị từ chối. Trạng thái “đã đánh giá” suy từ DANH_GIA_PT. Tên/lệnh gọi và mã lỗi cần phối hợp Vỹ; Task 3 này chưa viết thủ tục gửi đánh giá.
- Thiếu lịch sử lớn, dữ liệu nhỏ hoặc thiếu API/procedure xác thực thì ghi hạn chế. Mục tiêu <150 ms trong báo cáo chưa được chứng minh bằng truy vấn mẫu hoặc kiểm tra công cụ cô lập.
