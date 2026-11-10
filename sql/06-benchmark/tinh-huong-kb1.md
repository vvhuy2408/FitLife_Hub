# KB1 — Tình huống kiểm thử Check-in của Huy

Phiên bản `task3-huy-v1`, ngày 07/11/2026. Người viết: Huy với hỗ trợ AI; người review: Vỹ, chưa có xác nhận. Bốn tình huống gốc theo sườn Task 3; chưa phải kết quả đã chạy trên dữ liệu nhóm.

## 1. Dữ liệu và cách chạy chung

- Cần đủ `HOI_VIEN`, `THE_HOI_VIEN`, `GOI_DICH_VU`, `DANG_KY_GOI`, `THIET_BI`, `LICH_SU_CHECKIN` và dữ liệu đích FK. Nhận chi nhánh/nhân sự/thiết bị từ Mỹ, hóa đơn từ Quyên; Huy chuẩn bị gói/đăng ký/thẻ sau khi có dữ liệu nền.
- Chọn hai chi nhánh A/B khác nhau, hai thiết bị cổng `ThietBiCong` đang `DangHoatDong`. Lấy chi nhánh từ thiết bị đã được hệ thống xác thực; không tin MaCN do người dùng tự gửi.
- Manifest để điền từ dữ liệu thật: dataset = ; CSDL = ; HV = ; QR = ; MaThe = ; MaDK = ; MaGoi/LoaiGoi = ; MaCN_A = ; MaCN_B = ; MaThietBi_A = ; MaThietBi_B = ; T_UTC = ; NgayVN(T) = . Không dùng các ký hiệu này như mã đã nạp.
- Với truy vấn tham chiếu, đề xuất T cố định `2026-10-31T10:00:00Z` (17:00 ngày 31/10 tại Việt Nam), chỉ dùng khi fixture bao phủ mốc này. Điền ba biến trong [kb1-xac-thuc.sql](kb1-xac-thuc.sql), chạy qua [khung chung](khung-do-chung.sql).
- Với thủ tục thật dùng đồng hồ hệ thống, chuẩn bị dữ liệu còn hiệu lực tại thời điểm chạy hoặc cơ chế clock thử do người triển khai cung cấp. Không truyền thời gian giả từ client vào luồng check-in thật chỉ để ca thử đạt.
- Trước thao tác, chụp trạng thái thẻ/đăng ký/số buổi và log của fixture trong CSDL thử cô lập. Khi có thủ tục thật, ghi rõ tên, chữ ký tham số, mã lỗi/kết quả trả về và lệnh gọi vào manifest; hiện chưa có procedure trong repo.
- Hai phạm vi riêng: `AUTH` là truy vấn tham chiếu chỉ đọc, trả một bit; `FULL` là xác thực + ghi log trong cùng transaction của thủ tục thật. Chỉ FULL mới kiểm tra được BR-CHK02 và tính nguyên tử. AUTH không chứng minh hệ thống mở cổng đúng hoặc chống tranh chấp.
- Mỗi tình huống chuẩn bị trạng thái → chụp trước → gọi đúng một lần → lưu output → đối soát sau → reset và kiểm tra lại nếu đo lặp. Chỉ bật STATISTICS cho lệnh cần đo, không gồm truy vấn chụp/reset.
- Minh chứng: `minh-chung/KB1/<ma-phep-do>/KB1_<dataset>_<A/B>_THnn_AUTH_runmm_messages.txt`; FULL dùng nhãn `FULL`. Lưu output, ảnh/truy vấn trạng thái trước/sau, file tham số và plan riêng.

## 2. KB1-TH01 — Check-in hợp lệ bằng Trọn gói

- Mục tiêu: BR-CHK01–04, RB-REL-01; Trọn gói áp dụng toàn chuỗi.
- Dữ liệu đầu: thẻ `DangHoatDong`; ít nhất một đăng ký `TronGoi`, `DangHoatDong`, `NgayBatDau <= NgayVN(T) <= NgayHetHan`, `MaCN` NULL. Cổng B hợp lệ, B có thể khác chi nhánh đăng ký hồ sơ.
- Đầu vào: QR của thẻ này, mã thiết bị tại B, T theo manifest. Ghi số buổi PT trước nếu hội viên còn sở hữu PT khác.
- Bước chạy: chụp trước → gọi AUTH với ba đầu vào → đối chiếu bit; khi có thủ tục FULL, reset rồi gọi đúng thủ tục với QR/thiết bị theo chữ ký thật và chụp sau.
- Mong đợi AUTH: đúng một dòng `DuDieuKienThamChieu=1`, không thay dữ liệu.
- Mong đợi FULL: chấp nhận; tăng đúng một dòng log cho đúng HV/thiết bị/chi nhánh B, `GioVao` do hệ thống ghi theo UTC. Mọi đăng ký và số buổi PT giữ nguyên; không có log check-out.
- Đối soát: so tập log trước/sau và mã log do thủ tục trả; dòng mới có `MaCN = THIET_BI.MaCN`. So toàn bộ số buổi trước/sau của HV. Không chỉ kiểm tra thông báo “thành công”.
- Reset: AUTH không cần. FULL phục hồi fixture/backup hoặc xóa đúng log của lượt đó bằng script đã được chủ thủ tục xác nhận; đối soát trạng thái đầu trước lượt tiếp theo.
- Kết quả thực tế: chưa chạy trên dữ liệu nhóm; thiếu mã thật và thủ tục FULL. Review: chưa có.

## 3. KB1-TH02 — Thẻ bị khóa

- Mục tiêu: BR-MBR05, RB-REL-01; tách riêng điều kiện thẻ.
- Dữ liệu đầu: cùng một gói Trọn gói đủ điều kiện như TH01 và thiết bị hợp lệ; chỉ đổi thẻ được quét sang `Khoa`. Không đồng thời tạo lỗi ngày/gói/thiết bị.
- Đầu vào: QR của chính thẻ bị khóa, thiết bị hợp lệ, cùng T.
- Bước chạy: lưu trạng thái gốc → khóa thẻ trong fixture → đối soát gói vẫn hợp lệ → gọi AUTH; khi có FULL, gọi trong trạng thái đầu tương đương → đối soát trước/sau.
- Mong đợi AUTH: một dòng bit 0. FULL: từ chối, không thêm log, không đổi thẻ/gói/số buổi do yêu cầu bị từ chối.
- Đối soát: tập log và số buổi trước/sau bằng nhau; lưu mã lỗi/thông báo thực tế của thủ tục khi có.
- Reset: trả thẻ về trạng thái fixture trước thử bằng script chuẩn bị, xác nhận không tạo hai thẻ hoạt động cho cùng HV.
- Kết quả thực tế: chưa chạy trên dữ liệu nhóm; review chưa có.

## 4. KB1-TH03 — Không còn gói đủ hiệu lực

- Mục tiêu: BR-CHK01, BR-PKG04, RB-REL-01; không cấp quyền từ gói hết hiệu lực.
- Dữ liệu đầu: thẻ hoạt động, cổng hợp lệ; Trọn gói có `NgayHetHan < NgayVN(T)` và không có gói hợp lệ thay thế. Giữ trạng thái `DangHoatDong` cho biến thể kiểm tra ngày để chứng minh không chỉ tin cột trạng thái.
- Đầu vào: QR/thiết bị/T đã ghi trong manifest; liệt kê toàn bộ đăng ký của HV để loại trừ quyền thay thế.
- Bước chạy: chụp thẻ/gói/log → xác nhận mọi đăng ký không cấp quyền → gọi AUTH; chuẩn bị cùng điều kiện trước khi thử FULL → đối soát sau.
- Mong đợi AUTH: một dòng bit 0. FULL: từ chối, không thêm log, số buổi/đăng ký không bị thay đổi bởi lần quét.
- Biến thể PT hết buổi: chạy riêng với `SoBuoiConLai=0`, đúng chi nhánh và đã bắt đầu, không có Trọn gói hợp lệ. Không dùng `NgayHetHan` để quyết định PT, vì PT để NULL.
- Đối soát/reset: so tập log và số buổi trước/sau; phục hồi đúng ngày/trạng thái/số buổi của fixture trước lượt sau, không sửa dữ liệu nhóm ngoài CSDL thử.
- Kết quả thực tế: chưa chạy trên dữ liệu nhóm; review chưa có.

## 5. KB1-TH04 — PT sai chi nhánh

- Mục tiêu: BR-CHK01, RB-REL-01; quyền PT chỉ áp dụng chi nhánh đăng ký.
- Dữ liệu đầu: thẻ hoạt động; chỉ có đăng ký `GoiPT`, `DangHoatDong`, đã bắt đầu, `MaCN=A`, `SoBuoiConLai>0`, `NgayHetHan` NULL. Không có Trọn gói hoặc PT tại B còn hiệu lực; cổng B hợp lệ.
- Đầu vào: QR của HV này, thiết bị tại B khác A, cùng T đã chốt.
- Bước chạy: đối soát quyền tại A và không có quyền B → chụp trước → gọi AUTH tại B → thử FULL tại B khi có thủ tục → chụp sau.
- Mong đợi AUTH: bit 0. FULL: từ chối tại B, không thêm log, không giảm số buổi.
- Đối chứng: thử riêng cùng QR tại A phải được chấp nhận khi mọi điều kiện còn lại hợp lệ; cả lần quét hợp lệ tại A cũng không trừ buổi PT.
- Reset: FULL đối chứng tại A cần phục hồi đúng log; số buổi PT phải không đổi cả trước và sau reset. AUTH không cần reset.
- Kết quả thực tế: chưa chạy trên dữ liệu nhóm; review chưa có.

## 6. Các biên cần đối chiếu khi triển khai

- Đúng ngày bắt đầu và đúng ngày hết hạn Trọn gói vẫn được vào; ngày kế tiếp hết quyền nếu không có gói thay thế. Ngày được tính UTC+7, không CAST ngày UTC trực tiếp.
- PT chưa đến ngày bắt đầu không cấp quyền; PT còn buổi tại đúng chi nhánh được vào dù `NgayHetHan` NULL.
- QR không tồn tại, thiết bị không phải cổng/không hợp lệ phải bị từ chối; không có log ghi dở.
- Có nhiều đăng ký, chỉ cần một đăng ký đủ điều kiện thì được chấp nhận; không dùng JOIN gây tạo nhiều log cho một lần quét.
- Gói/thẻ đổi trạng thái sau lượt vào không làm log hợp lệ trong quá khứ trở thành lỗi. Có nhiều lượt vào cùng ngày là hợp lệ, không tự thêm giới hạn một lượt/ngày.
- Mục tiêu <50 ms là mục tiêu của giao dịch check-in trong báo cáo. Chưa có FULL/dữ liệu lớn/thử tải thì không kết luận đã đạt từ AUTH hoặc vài lượt đo tuần tự.
