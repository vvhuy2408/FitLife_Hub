# Bàn giao context đồ án FitLife Hub

## Thông tin bản bàn giao

- Phiên bản: 1.7, cập nhật ngày 01/11/2026, múi giờ Việt Nam (UTC+7). Ưu tiên cập nhật v1.7 về CRUD và các bổ sung sơ đồ Drive; các mục v1.0–v1.6 giữ làm lịch sử và phải kiểm tra lại file thực tế khi tiếp tục.
- Đây là trạng thái đọc từ working tree local, gồm cả nội dung chưa commit, kết hợp chỉ dẫn trực tiếp của Huy trong chat. Đọc [AGENTS.md](AGENTS.md) trước khi tiếp tục.
- HEAD đầu phiên v1.6: `22c8262`, nhánh `main`, đã commit báo cáo/HANDOFF của v1.5 theo yêu cầu Huy, chưa push. Lần kiểm tra remote trước đó ghi nhận `180bffa`; không kiểm tra lại remote ở phiên chỉ sửa tài liệu này.
- Trọng tâm hiện tại: nhóm đang hoàn thiện báo cáo giai đoạn 1, đặc biệt thiết kế logic và tính nhất quán giữa các mục. Không có bằng chứng trong repo rằng phần cài đặt và thực nghiệm đã hoàn tất.
- Không suy ra tiến độ hiện tại từ đoạn “Resume Context” cuối kế hoạch: đoạn đó còn mô tả công việc khởi đầu tuần 1 và đã cũ so với báo cáo.

## Cập nhật v1.7 ngày 01/11/2026 — hoàn thiện mục 3.6 theo phạm vi chức năng hiện tại

- Nguồn: sau khi nhận review tính hợp lý/đầy đủ của mục 3.6, Huy yêu cầu “giúp tui sửa đi”. Đã sửa báo cáo trực tiếp và đồng bộ cột bảng tác động của mục 2.5; không sửa đặc tả, Tham_Khao, sơ đồ, SQL hay phần thực nghiệm.
- Theo yêu cầu tiếp theo của Huy, đã rút G thành “Ghi chú đọc ma trận” với bốn ý: thao tác theo nhánh, cập nhật trạng thái/ghi hoa hồng, sử dụng voucher/Loyalty và giới hạn độ phủ. Bỏ diễn giải lặp quy tắc nghiệp vụ, dẫn chiếu mục 2.1/3.4; giữ nguyên toàn bộ ma trận và phần còn lại của báo cáo ở lượt rút gọn này.
- Mục 3.6 có bảng A đủ 8 KB + 21 CN, bốn ma trận B–E theo phân hệ dữ liệu với 39 tên bảng nghiệp vụ xuất hiện đúng một lần trong các tiêu đề cột, bảng F cho hai bảng tổng hợp vật lý và bảng nguồn, cùng ghi chú G về điều kiện/giới hạn. Các ma trận được đọc hợp theo mã chức năng; KB1–KB8 ánh xạ KB01–KB08 của 2.5.
- Đã bổ sung các chức năng thiếu và bảng đọc/ghi có căn cứ: chuyên môn/ca dạy của KB2; `CHI_TIET_BUOI_TAP R/C/U` trong KB6; đánh giá ở CN09; sản phẩm/danh mục/chi nhánh cho các luồng bán hàng, báo cáo và kho; `PHIEU_KHO C`, `CHI_TIET_PHIEU_KHO C` trong CN17; tài khoản Loyalty hạng Silver/0 điểm ở CN01. Cột R/W của 2.5 khớp hợp CRUD của 3.6 cho cả 29 mã; giữ nguyên nguồn yêu cầu đề bài, tần suất và các mô tả ngoài phạm vi sửa.
- Đã ghi rõ các nhánh: gia hạn đọc đăng ký cũ/tạo mới, không ghi đè; chỉ hóa đơn có hội viên mới ghi Loyalty/chi tiêu; nhánh Spa/bán lẻ không tạo đăng ký; online không cần nhân viên lập; thanh toán đọc voucher chứ không cập nhật cột trạng thái không tồn tại; chỉ KB6 ghi hoa hồng, KB4/CN09 tổng hợp bằng đọc. Tách danh sách từng hội viên của CN04 khỏi số lượt tổng hợp giờ; KB5 hiện tại đọc nguồn. Job 01:00 đọc chi nhánh để có dòng 0/đủ 24 giờ, chạy lại thay nguyên kỳ.
- Đã làm rõ tần suất KB3 là tải thanh toán bao gồm các nhánh CN02/CN03/CN11, 0,07 HĐ/s là cao điểm, không cộng chồng các nhóm ad-hoc/giả định mở ứng dụng. Giữ mục tiêu phản hồi hiện có, tách điều chuyển <2s và tổng hợp hoa hồng <5s theo dòng phi chuẩn hóa; chưa có kết quả đo thực nghiệm.
- Giới hạn ghi rõ trong báo cáo: 38/39 bảng có truy cập trực tiếp trong 29 mã; `DICH_VU_CHI_NHANH` chưa có tác vụ trực tiếp tương ứng. Khởi tạo dòng tồn cho cặp chi nhánh–sản phẩm mới và quản trị danh mục/hồ sơ ban đầu chưa có đặc tả tác vụ riêng; không tự gán CRUD hoặc tuyên bố toàn bộ đường ghi CSDL đã đầy đủ. CN17 hiện thể hiện cập nhật các dòng tồn đã có.
- Kiểm tra đạt: 29 mã duy nhất ở A, đủ 39 tiêu đề bảng nghiệp vụ trong B–E, cả 29 mã và quyền đọc/ghi khớp mục 2.5; KB3 bằng hợp thao tác ba nhánh thanh toán. Đối chiếu các ô trọng yếu/điều kiện trên, toàn bộ bảng Markdown đúng số cột, UTF-8/code fence hợp lệ, `git diff --check` đạt; ngoài mục 2.5/3.6 báo cáo giữ nguyên, gồm lược đồ/RB/từ điển/chương 5/phụ lục AI. Chỉ sửa báo cáo và HANDOFF trong repo, không commit/push. Bản trước sửa và kết quả kiểm tra lưu ngoài repo tại `../crud-review-2026-11-01/`.

## Bổ sung ngày 01/11/2026 — đã sửa ERD Drive theo yêu cầu Huy

- Nguồn: sau khi nhận kết quả review ERD/RDM, Huy yêu cầu “giúp tui sửa đi”; đã sửa ERD chính thức và cập nhật cùng file Drive ID `1RoeTcTCn0ANc9vLGgnw2NCEdesqBzvZm`.
- ERD có 37 thực thể/65 quan hệ, hai bảng nối chuyên môn biểu diễn bằng N–N. Đã thêm hoa hồng và ba liên kết, nối lại đích phiếu kho–chi nhánh, buộc InBody thuộc đúng một buổi, thêm thời điểm hủy Spa, thuộc tính chứng chỉ/ngày cấp trên quan hệ chuyên môn HLV, gạch chân khóa `(MaHV, Nam, Thang)` và thống nhất chú giải suy diễn. Hai quan hệ chuyên môn cho phép hồ sơ/danh mục chưa được phân công; đổi nhãn HLV–InBody cho đúng vai trò phụ trách buổi.
- Giữ ERD quan niệm theo 65 quan hệ mục 2.4; chú thích hai liên kết lưu dư chi nhánh–check-in và chi nhánh hiện tại–nhân sự nằm ở RDM. Không sửa báo cáo hay thêm chính sách/bảng/cột mới. Đã đặt thực thể hoa hồng vào khoảng trống, chỉnh đường nối tránh xuyên qua nó và render kiểm tra lại.
- Xác minh đạt: đủ 65 cặp quan hệ kể cả quan hệ lặp theo vai trò, không còn đầu cạnh rời, các thuộc tính quan niệm khớp từ điển. Đã tải lại bản Drive và so sánh từng byte: 107126 byte, SHA-256 `ccf1f70d76815623cefc8a2da6b790f512d42815825993e49cbf444dd85ada21`, thời gian lưu `2026-11-01T14:43:42.063Z`. Báo cáo giữ nguyên; RDM và sơ đồ local `thiet-ke/` không thay đổi ở lượt sửa ERD. Không commit/push, không chạy SQL.
- Bản sao trước/sau, ảnh render và chi tiết kiểm tra nằm trong [kết quả kiểm tra ERD/RDM](../diagram-review-2026-11-01/KET_QUA_KIEM_TRA_ERD_RDM.md). Mục review ngay dưới đây là lịch sử trước khi sửa ERD, không phải danh sách lỗi còn mở hiện tại.

## Bổ sung ngày 01/11/2026 — kiểm tra sơ đồ Drive và định dạng RDM (trước khi sửa ERD)

- Nguồn: Huy yêu cầu kiểm tra ERD/RDM trong Drive folder `ERD_and_RDM` theo báo cáo hiện tại, đồng thời bỏ đường nối FK của RDM và trình bày giống `D:/Huy/hk7/HQT_CSDL/project/3_BC1_RM.drawio`.
- Đã đọc đúng hai sơ đồ Drive. RDM thực tế có 39 bảng/223 cột/69 FK, tiêu đề 37 quan hệ đã cũ; bổ sung `LICH_HEN_SPA.ThoiDiemHuy` theo báo cáo. Bản RDM đã cập nhật trực tiếp lên cùng file Drive ID `1QcKwxSRSurePHQR3NYgr9sAsTkZdJX8q`: 39 bảng/224 cột, PK gạch chân, NULL đánh dấu `?`, đủ 69 FK ghi dưới từng bảng, không có đường nối. Không thêm hai bảng tổng hợp vật lý vào sơ đồ nghiệp vụ.
- Đã render và kiểm tra hình thức, đối chiếu tên/thứ tự cột/PK/NULL/FK với 3.1 và 4.1; tải lại Drive xác nhận trùng từng byte, SHA-256 `e6eca3080e76381f8cc1019ead9fa6ba389059fce22c7595778a439e102bbcff`. Đây là kiểm tra tài liệu/sơ đồ, chưa phải kiểm thử SQL.
- ERD chỉ được review, chưa sửa: thiếu thực thể hoa hồng và ba liên kết; cạnh phiếu kho–chi nhánh bị rời đích; InBody đang cho phép không gắn buổi; thiếu thời điểm hủy Spa; quan hệ chuyên môn HLV thiếu chứng chỉ/ngày cấp và đang bắt buộc tối thiểu một chuyên môn; khóa chi tiêu tháng chưa rõ. Mục 2.4 cũng chưa liệt kê trực tiếp hai FK lưu dư chi nhánh–check-in và chi nhánh hiện tại–nhân sự; cần làm rõ cách lược bớt liên kết suy ra ở mức quan niệm. Không tự coi các đề nghị review là quyết định mới đã chốt.
- Chi tiết và bản sao trước/sau nằm tại [kết quả kiểm tra](../diagram-review-2026-11-01/KET_QUA_KIEM_TRA_ERD_RDM.md). Không sửa báo cáo, ERD Drive hoặc bản sơ đồ trong `thiet-ke/`, không commit/push; giữ các thay đổi có sẵn trong working tree.

## Bổ sung ngày 01/11/2026 — bảng phân công Giai đoạn 1

- Nguồn: Huy yêu cầu điền bảng phân công Giai đoạn 1 trong báo cáo Markdown, không đưa lên Drive; Huy xác nhận cả bốn thành viên hoàn thành 100%, phần đánh giá để nhóm bổ sung.
- Đã điền họ tên, nhiệm vụ và sản phẩm thiết kế theo phân hệ; thể hiện mỗi người tham gia phân tích yêu cầu, thiết kế quan niệm và logic, kèm phần phối hợp và tổng hợp theo kế hoạch. Dùng “đánh giá dạng chuẩn” thay cho yêu cầu mặc định mọi bảng phải đạt BCNF.
- Chỉ cập nhật bảng Giai đoạn 1 và ghi chú của bảng; giữ nguyên các bảng Giai đoạn 2/3. Mức 100% là xác nhận của Huy cho Giai đoạn 1, không suy ra đã cài đặt hoặc kiểm thử SQL, hoàn thành thực nghiệm hay hoàn thành ứng dụng. Các ô nhận xét vẫn là `[Nhóm bổ sung]`.

## Cập nhật v1.6 ngày 01/11/2026 — sửa các mâu thuẫn còn lại theo phê duyệt

- Nguồn: sau khi nhận danh sách rà soát và toàn bộ đề xuất xử lý, Huy yêu cầu “giúp tui sửa hết đi”. Các lựa chọn dưới đây đã được Huy duyệt ở mức tài liệu; không phải giả định còn OPEN hoặc kết quả đã triển khai SQL.
- RB-REL-06 gom lượng bán theo sản phẩm/chi nhánh, kiểm tra tồn trước giao dịch, khóa và trừ đúng một lần trong transaction. RB-REL-07 buộc đúng chủ tài khoản/ưu đãi đang khả dụng và đủ điểm trước giao dịch bằng phép và; trừ điểm/ghi lịch sử/tạo voucher nguyên tử, không xét lịch sử bằng số dư sau khi trừ.
- Quy ước ngày nghiệp vụ UTC+7 được ghi ở phần B; thời điểm vẫn lưu UTC. Voucher dùng được đến hết ngày hạn, hóa đơn không trước lúc đổi; hạn cấp tính từ ngày đổi Việt Nam. Công thức voucher, công tác lập hóa đơn/phiếu kho và thuộc tính suy diễn đã bỏ CAST trực tiếp ngày UTC. NgayVN chỉ là ký hiệu chuyển đổi trong báo cáo, chưa phải hàm SQL cài sẵn.
- Chứng chỉ HLV và ngày cấp thành NOT NULL, chứng chỉ không rỗng; thủ tục nhập kiểm tra ngày cấp không sau ngày nhập theo UTC+7. PT có thể tạo hồ sơ trước, chỉ thêm chuyên môn khi đủ thông tin. BR-INB02 chỉ cho PT phụ trách nhập/cập nhật InBody; tách quyền KTV, không mở vai trò nhân viên y tế. Quan hệ nhân viên–hóa đơn đã phản ánh online không có nhân viên lập.
- Doanh thu theo dòng dùng giá trị thuần sau phân bổ GiamGia theo tỷ trọng SoLuong*DonGia, thứ tự MaCTHD, làm tròn lũy kế: tổng giảm dòng bằng GiamGia, tổng thực thu dòng bằng ThanhTien; T=0 thì D=0 và mọi dòng bằng 0. Là kết quả View/truy vấn, không thêm cột lưu. Xếp hạng doanh thu gói và phân xử đồng lượng bán dùng thuần; hoa hồng vẫn dùng đơn giá trước voucher. BR-REP03/04 và danh mục chức năng/từ điển/thuộc tính suy diễn đã đồng bộ.
- Ma trận KB2 đọc thêm GOI_DICH_VU/lịch sử công tác; KB6 đọc/tạo/cập nhật InBody và đọc/cập nhật đăng ký; KB4 cập nhật NHAN_SU.MaCN_HienTai. Danh mục KB01/KB02/CN03 đã bổ sung các bảng nguồn/ghi có căn cứ. Chưa coi đây là chứng minh đầy đủ mọi chức năng của hệ thống.
- Điểm trung bình tháng và KPI 90 ngày là hai chỉ số riêng, cùng dựa trên NgayTap; KPI tại d dùng d−89 đến d, không có đánh giá trả NULL, không gán 0. Chưa thiết kế công thức thưởng tiền. FD (ChieuCao,CanNang)->BMI được bổ sung; BMI do thủ tục tính từ chính lần đo, làm tròn 2 chữ số, không nhập độc lập; kết luận không đạt 3NF/BCNF giữ nguyên.
- Phạm vi thu gọn: quản lý tiện ích, thiết bị theo chi nhánh, khung ca/lịch PT–Spa; không lưu thiết bị theo từng phòng hoặc phân ca trực toàn bộ nhân viên. Nhân sự Ban Giám đốc gắn một chi nhánh trụ sở trong 12 cơ sở và có lịch sử công tác tương ứng; quyền toàn chuỗi theo chức vụ. Không thêm bảng/cột cho những quyết định này.
- Bổ sung RB-ATT-16 cho mẫu loại gói, miền thời hạn 1/3/6/12 và số buổi PT 12/24/36, cột không áp dụng NULL; CHECK có IS NOT NULL để không lọt UNKNOWN. Vé Spa bắt buộc một dòng và SoLuong=1 qua RB-REL-11/thủ tục đối chiếu loại gói. Danh mục hiện 67 mã (21 DOM, 14 ATT, 15 TUP, 17 REL), 28 đặc tả trọng yếu; giữ 39 bảng nghiệp vụ + 2 phụ trợ và 28 FK liên phân hệ. Mục 4.2 có 19 thuộc tính/kết quả suy diễn.
- Chỉ sửa báo cáo và HANDOFF; không sửa đặc tả/Tham_Khao/sơ đồ, không chạy SQL hoặc lịch tác vụ, không commit/push phiên này. Các khung thực nghiệm/website/AI vẫn là phần chưa hoàn thiện, không tự ghi tiến độ hoặc kết quả giả.
- Kiểm tra v1.6 đạt: 39 lược đồ nghiệp vụ khớp thứ tự cột với từ điển, 41 mục từ điển tổng cộng; 67 mã RB duy nhất, 28 đặc tả trọng yếu; số cột/STT bảng, mục lục, UTF-8 và code fence/khối công thức hợp lệ. Đối chiếu các trường bắt buộc, ô CRUD đã sửa và việc bỏ mô tả cũ; phụ lục AI giữ nguyên. Các ví dụ phân bổ bằng số hữu tỉ gồm tiền hàng 0, giảm 0/toàn bộ, tỷ trọng có phần lẻ đều cho tổng đúng và giá trị dòng không âm; ví dụ 18:30 UTC chuyển thành ngày kế tiếp tại UTC+7 đúng. Git diff --check đạt; không coi đây là kiểm thử SQL, đồng thời hay phân quyền đã triển khai.

## Cập nhật v1.5 ngày 01/11/2026 — chốt giá gói, làm tròn và bảng tổng hợp (lịch sử)

- Nguồn: Huy yêu cầu áp dụng toàn bộ đề xuất làm rõ cuối phiên trước: mỗi mã gói một dòng trong hóa đơn, làm tròn hoa hồng lũy kế, cấu trúc hai bảng tổng hợp và cơ chế chạy lại. Huy đính chính mốc thời gian là **01:00**, không phải 00:10; dùng 01:00 UTC+7 cho tổng hợp, không áp dụng đề xuất 00:30. CN21 vẫn 00:00. Các OPEN về giá nguồn, làm tròn và hai bảng tổng hợp ở v1.4 đã được xử lý ở mức tài liệu.
- BR-BILL05/RB-TUP-15 yêu cầu duy nhất `(MaHD, MaGoi)` trên dòng MaGoi khác NULL. Nhiều đơn vị cùng giá tăng SoLuong, khác giá tách hóa đơn. Không thêm MaCTHD vào DANG_KY_GOI; truy giá qua MaHD/MaGoi của đăng ký tới dòng chi tiết duy nhất, dùng DonGia trước voucher, không dùng giá hiện tại. Vé Spa giữ hóa đơn riêng/không tạo đăng ký. Đã đồng bộ chuẩn hóa, danh mục RB và ghi chú unique filtered index trong từ điển. Danh mục tăng thành 66 mã (21 DOM, 13 ATT, 15 TUP, 17 REL); 28 đặc tả trọng yếu giữ nguyên.
- Hoa hồng: với n tổng buổi, p đơn giá gói lúc mua, C(k)=ROUND(0.10*p*k/n,0), C(0)=0; khoản buổi thứ k là C(k)-C(k-1). Làm tròn gần nhất đến 1 VNĐ, phần lẻ từ 0,5 lên; k là thứ tự xác nhận hoàn thành của từng đăng ký, tính từ bộ đếm trước khi giảm dưới cùng khóa/transaction. Không suy thứ tự bằng NgayTap hoặc timestamp có thể trùng, không tăng k khi xác nhận lặp. Tổng đủ n buổi bằng ROUND(0.10*p,0). Đã thay công thức và xóa OPEN cũ tại BR, chức năng, 3.3, RB-REL-14, ma trận và thuộc tính suy diễn/từ điển.
- Giữ 39 bảng nghiệp vụ ở 3.1. Bổ sung 4.1.5 gồm hai bảng phụ trợ vật lý: TONG_HOP_DOANH_THU_NGAY (MaCN, Ngay, SoHoaDon, DoanhThu, ThoiDiemCapNhat), PK (MaCN, Ngay); TONG_HOP_CHECKIN_GIO (MaCN, Ngay, Gio, SoLuot, ThoiDiemCapNhat), PK (MaCN, Ngay, Gio). Cả hai FK MaCN tới CHI_NHANH, thuộc phần Mỹ. Tổng từ điển là 41 mục (39 nghiệp vụ + 2 phụ trợ), chưa triển khai bảng trong SQL. Không tự đưa hai bảng dẫn xuất vào ERD nghiệp vụ chính thức.
- Tác vụ 01:00 UTC+7 tổng hợp ngày hôm trước theo ngày/giờ Việt Nam, đọc ngày hóa đơn/check-in từ nguồn UTC. Làm mới nguyên kỳ trong transaction cho cả hai bảng, khóa theo kỳ; chạy lại/nạp bù không cộng dồn, lỗi rollback giữ bản hoàn chỉnh cũ. Ghi dòng 0 cho chi nhánh/ngày không có hóa đơn và đủ 24 giờ/chi nhánh/ngày cho check-in. Báo cáo lịch sử 01:00 đợi tác vụ thành công; lỗi phải thể hiện dữ liệu chưa mới, không coi thiếu là 0. Báo cáo hôm nay/lấp đầy tức thời vẫn đọc nguồn. CN21 là tác vụ riêng, báo cáo dùng hạng phải kiểm tra trạng thái CN21.
- Đã đồng bộ dòng 6 mục 3.3, ghi chú lược đồ, mục lục, từ điển 4.1.5, 15 thuộc tính suy diễn, ma trận E và khung KB8. Năm ma trận bổ sung nhau, vẫn là đối soát theo phạm vi chứ chưa tuyên bố mọi chức năng đã đủ. Chỉ báo cáo/HANDOFF được chỉnh; không chạy SQL, không sửa sơ đồ, không commit/push.
- Kiểm tra v1.5 đạt: 39 bảng nghiệp vụ và 2 bảng phụ trợ khớp thứ tự cột với 41 mục từ điển; 66 mã RB duy nhất (21 DOM/13 ATT/15 TUP/17 REL), 28 đặc tả trọng yếu, 28 FK liên phân hệ. STT/số cột bảng, 13 dòng 3.3, 15 thuộc tính suy diễn, mục lục/liên kết local, UTF-8 và khối công thức/code hợp lệ; phụ lục AI giữ nguyên, git diff --check đạt. Đối chiếu công thức làm tròn bằng số hữu tỉ cho các gói 12/24/36 buổi, phần lẻ và trường hợp nửa đồng: các khoản không âm, tổng bằng tổng mục tiêu đã làm tròn; ví dụ 1.000.000đ/12 buổi đạt 100.000đ. Đây là xác minh công thức/tài liệu, chưa phải kiểm thử SQL hoặc tác vụ lịch.

## Cập nhật v1.4 ngày 01/11/2026 — áp dụng các quyết định Huy đã chốt (lịch sử)

- Nguồn: Huy xác nhận trực tiếp trong chat: gộp 3.3 theo đề xuất; PT không kiểm tra hạn tháng; InBody bắt buộc gắn buổi hoàn thành; giới tính lưu không dấu; Loyalty cho phép dòng cộng 0 điểm; KB2 do Vỹ, KB4 do Mỹ; NHAN_SU giữ hai cột mới, bỏ cột lặp và lương DECIMAL(18,0). Các trạng thái chờ chốt tương ứng trong v1.3 đã được thay thế bằng quyết định này.
- Hoa hồng: Huy chốt 10% trên đơn giá một gói tại lúc bán trước voucher, chia tổng số buổi của đăng ký; ghi ngay trong transaction hoàn thành, cuối tháng chỉ tổng hợp. Huy chọn chưa thêm cột và giữ OPEN ánh xạ đăng ký tới đúng dòng giá bán. Không dùng giá niêm yết hiện tại thay cho giá lúc mua. Quy tắc làm tròn VNĐ chưa được chốt, được ghi OPEN riêng.
- Đã gộp mục 3.3 còn 13 dòng duy nhất, bỏ ba dòng mẫu và các dòng trùng, giữ nội dung riêng của Vỹ/Mỹ, gộp SoBuoiConLai vào dòng đăng ký gói. Giữ STT 1–9 của khối nội dung chính để bảo toàn tham chiếu cũ; thêm chi nhánh PT (10), hội viên PT (11), InBody (12), hoa hồng (13). TongTien dùng Stored Procedure như phần Quyên, ThanhTien là computed column; các chỉ tiêu là mục tiêu chưa thực nghiệm.
- Hai bảng TONG_HOP_DOANH_THU_NGAY/TONG_HOP_CHECKIN_GIO giữ là đề xuất vật lý trong dòng 6, chưa thêm vào lược đồ 39 bảng. Chưa chốt 00:00 hay 01:00; còn thiếu cấu trúc cột/khóa và cách duy trì. Không đồng nhất lịch đề xuất này với CN21 đã chốt 00:00 hoặc lịch xuất báo cáo 01:00.
- RB-REL-02 được viết theo trạng thái trước giao dịch, kiểm tra loại GoiPT, đúng hội viên/chi nhánh, trạng thái, ngày bắt đầu và số buổi chưa giữ chỗ; sửa lịch phải loại dòng đang sửa khỏi phép đếm. Không áp kiểm tra còn buổi ngược vào lịch đã hoàn thành. Đã sửa quan hệ InBody bắt buộc gắn buổi và làm rõ MaHLV là PT của buổi, không suy ra người trực tiếp nhập kết quả.
- Hoa hồng đã đồng bộ ở BR-STAFF05/06, BR-REV06, danh mục chức năng KB06/CN09/KB04, quan hệ thực thể, dòng 13 mục 3.3, RB-REL-10/14, từ điển chính sách/hoa hồng, thuộc tính suy diễn, ma trận D và kịch bản KB4. DonGia cố định được giữ là cột NULL không dùng; TyLeHoaHong mặc định/bắt buộc 10 trong chính sách PT hiện tại. Chưa xóa cột hoặc thêm bảng. Giá nguồn và làm tròn còn OPEN nên chưa có đặc tả đủ để triển khai trọn luồng hoàn thành.
- Loyalty giữ một dòng CongDiem cho mỗi hóa đơn hội viên, kể cả FLOOR(ThanhTien/1000)=0; dòng TruDiem vẫn phải >0. Đã đồng bộ BR-LOY02, RB-ATT-15 và từ điển SoDiem. HOI_VIEN/NHAN_SU dùng Nam/Nu/Khac; NHAN_SU còn 11 cột, không lặp, giữ ghi chú Ban Giám đốc chưa chốt.
- Chương 5 tiếp tục nhóm theo vai trò, bỏ người thực hiện ở tiêu đề nhóm và ghi người thực hiện từng KB: Huy KB1/KB7, Vỹ KB2/KB6, Quyên KB3, Mỹ KB4/KB5/KB8; mục lục và bảng phân công giai đoạn 2 đã khớp. Mã bảng/cột, 39 bảng, 65 mã RB và 28 FK liên phân hệ được giữ; phụ lục AI vẫn là khung chưa điền.
- Phạm vi chỉ báo cáo và HANDOFF, giữ các sửa có sẵn từ phiên v1.3. Không sửa đặc tả/Tham_Khao, không sửa sơ đồ Drive/local, không chạy SQL, không commit/push. OPEN khác vẫn còn: Ban Giám đốc gắn chi nhánh, quyền nhân viên y tế trong phân quyền và độ phủ CRUD ngoài các dòng đã đối soát.
- Kiểm tra v1.4 đạt: 39 lược đồ khớp đúng thứ tự cột với 39 mục từ điển; mọi bảng Markdown đúng số cột và STT liên tục; 13 dòng 3.3, 12 thuộc tính suy diễn; 65 mã RB duy nhất, 28 đặc tả chi tiết và 28 FK liên phân hệ khớp từ điển. Mục lục/liên kết local, UTF-8, code fence/khối công thức hợp lệ; phụ lục AI giữ nguyên. Đã đối chiếu tám người thực hiện/kịch bản và các thay đổi đã chốt; git diff --check đạt. Đây là kiểm tra tài liệu, chưa chứng minh SQL, đồng thời, scheduler hoặc hiệu năng.

## Cập nhật v1.3 ngày 01/11/2026 — rà soát lỗi ghép conflict (lịch sử)

- Huy yêu cầu kiểm tra toàn bộ báo cáo, truy lịch sử tác giả/thời điểm của các đoạn mâu thuẫn và sửa lỗi có căn cứ. Sau khi xem đề xuất, Huy yêu cầu giữ nguyên để chốt sau: toàn bộ mục 3.3; công thức RB-REL-02 về hạn gói PT; dòng quan hệ 46 của InBody; toàn bộ bảng từ điển `NHAN_SU`, gồm hai kiểu `LuongCoBan` đang lặp. Không coi các đề xuất bên dưới là đã duyệt.
- Fast-forward theo yêu cầu Huy đưa vào các thay đổi đã có trên GitHub của báo cáo và `Tham_Khao.md`; phần sửa thủ công của phiên chỉ nằm trong báo cáo và HANDOFF. Không commit/push và không sửa sơ đồ.
- Bản main mới có 39 bảng ở mục 3.1, gồm `HOA_HONG_BUOI_TAP`. Đã sửa các tổng số 38 còn sót, bổ sung thực thể này ở 2.3 và từ điển bảng 39 ở 4.1.4. Kiểu dữ liệu/cấu trúc từ điển đối chiếu bản đã ghi trong Git `eea4e82`; `MaBuoiTap` duy nhất theo khóa ứng viên đã có ở 3.2.4. Chưa coi công thức hoa hồng là hoàn chỉnh.
- Đã sửa bảng thành viên lệch cột, 6 liên kết mục lục, quy ước PK ghép, câu đếm nhầm ba khóa ứng viên thành hai, một dòng RB-REL-14 cũ bị lặp và các mã RB trỏ sai trong từ điển. Danh mục còn đúng 65 mã duy nhất (21 DOM, 13 ATT, 14 TUP, 17 REL), 28 đặc tả chi tiết; bảng FK của main mới đã có 28 liên kết liên phân hệ.
- Đã viết đủ tên thuộc tính cho 12 biểu thức `CHECK IN` viết tắt trong từ điển, bỏ tham chiếu cột `Tuoi` không tồn tại, sửa `NgayKetThuc`/`NgayBatDau` và RB-ATT-06, sửa miền trạng thái PT trong RB-REL-14 thành `HoanThanh`, làm rõ ca cho phép tiếp giáp. Không thay đổi chính sách của các điểm Huy đang giữ chờ chốt.
- Đã bỏ gợi ý chỉ mục dựa vào check-out ở 5.4.1; làm rõ tỷ lệ lấp đầy ở 4.2 là kết quả truy vấn ước lượng, không phải cột lưu trong `CHI_NHANH`. Chưa đo hiệu năng hoặc kiểm thử SQL.
- **OPEN — mục 3.3:** Đề xuất 13 dòng riêng biệt: giữ 9 chủ đề của khối dưới, bổ sung `LICH_HEN_PT.MaCN`, `LICH_HEN_PT.MaHV`, hai mã trong InBody và bảng hoa hồng; gộp dòng `SoBuoiConLai` vào dòng đăng ký gói, bỏ mẫu và các dòng trùng. Cần Huy chọn cơ chế `TongTien` (Trigger hay Stored Procedure) và lịch hai bảng tổng hợp (00:00 hay 01:00); hai bảng tổng hợp chưa có cấu trúc. Chưa áp dụng cách gộp hay đánh lại số dòng/tham chiếu.
- **OPEN — PT/InBody:** Công thức hạn PT do `vvhuy2408` thêm ở `2a43f08` ngày 29/10, trong khi chính sách không có hạn theo tháng đã có ở `ee79a92` ngày 24/10 và BR-PKG04 được làm rõ tại `0969b53` ngày 29/10. Dòng quan hệ InBody tùy chọn do `vvhuy2408` thêm ở `641ef07` ngày 27/10; BR-INB01 bắt buộc gắn buổi hoàn thành do `tranthaivy2602` cập nhật ở `129688a` ngày 29/10. Đề xuất cho hai đoạn cũ khớp BR hiện hành, đang chờ Huy chốt.
- **OPEN — NHAN_SU:** Hai khối từ điển lặp nhau; `NgaySinh`/`GioiTinh` và lương `(18,2)` truy về `cpm-201`, commit `8c2f756` ngày 29/10; dòng lương `(18,0)` hiện tại truy về `tranthaivy2602`, commit `6e95eb0` ngày 01/11. Đề xuất giữ hai cột mới, gộp các cột trùng và giữ ghi chú Ban Giám đốc; kiểu lương chờ Huy chọn. Tác giả Git không chứng minh ai soạn câu chữ hoặc có dùng AI.
- **Nguồn bảng hoa hồng/tổng hợp:** `HOA_HONG_BUOI_TAP` được nhắc trong RB ở `2a43f08` (`vvhuy2408`, 29/10), được `cpm-201` thêm lược đồ tại `9adf183` (31/10), đã merge vào main qua PR #18 ngày 01/11. Hai bảng tổng hợp được `cpm-201` đề xuất ở nhánh riêng tại `a0f4c98` (28/10), cũng được `vvhuy2408` đưa vào main tại `00ef4e7` (29/10); không kết luận tác giả sau sao chép nhánh trước chỉ từ thời gian commit.
- **OPEN khác:** RB-REL-14 thiếu công thức kiểm tra số tiền, cơ sở tính tỷ lệ, thời điểm ghi và bảo vệ khi cập nhật dữ liệu nguồn; không có cột `TrangThai` trong bảng chi tiết buổi tập. Mục 3.3 không thể kết luận bảng hoa hồng vi phạm BCNF chỉ vì có dữ liệu suy diễn. Loyalty còn trường hợp hóa đơn cho 0 điểm trái `SoDiem > 0`; mã giới tính có dấu/không dấu chưa khớp; KB2/KB4 có phân công khác nhau giữa đầu báo cáo và chương 5; CRUD còn sơ bộ. Chưa tự chốt các vấn đề này.
- Kiểm tra cuối phiên đạt: UTF-8, số cột bảng, liên kết mục lục/local, code fence và khối công thức đóng đủ; 39 lược đồ và 39 mục từ điển có tập tên cột khớp; 65 mã RB duy nhất, 28 RB chi tiết, 28 FK liên phân hệ khớp từ điển. Xác nhận các phần Huy giữ chờ chốt không đổi so với `180bffa`; chỉ hai bảng 3.3/NHAN_SU còn đánh số lặp có chủ đích chờ quyết định. `git diff --check` đạt; chưa chạy SQL, xuất PDF hay đối chiếu sơ đồ Drive.

## Chỉ dẫn trực tiếp của Huy cần giữ nguyên

- `FitLife_Hub` là repo GitHub chứa tài liệu chính của đồ án.
- Khi thông tin khác nhau giữa báo cáo, đặc tả và kế hoạch, ưu tiên báo cáo đang làm.
- Báo cáo khi thêm phần mới chỉ tạo sườn để thành viên điền. Nội dung AI soạn trước nằm trong `Tham_Khao.md`; Huy có thể chọn và đưa vào báo cáo khi cần.
- Báo cáo khóa trước dùng để tham khảo cấu trúc và cách làm, không phải nguồn nghiệp vụ của FitLife Hub.
- Huy xác nhận thêm ngày 29/10/2026: ERD và lược đồ quan hệ chính thức nằm trên Google Drive. Các file `.drawio` trong repo chỉ là bản đưa vào cho AI check hoặc format khi cần.
- Chưa có URL bản sơ đồ chính thức được cung cấp trong tác vụ này; phần liên kết Drive của báo cáo còn là placeholder. Chưa kiểm tra nội dung Drive hoặc Jira.
- Sau phiên tạo context, Huy đã yêu cầu sửa báo cáo và chốt hai chính sách: đổi thời hạn/định mức của mã gói đã phát sinh đăng ký phải tạo mã mới; vé Spa chỉ dùng tại chi nhánh lập hóa đơn. Chỉ các vấn đề ghi đã sửa trong bản 1.1 là hoàn tất ở mức tài liệu; không suy ra đã cài đặt hoặc kiểm thử SQL.

## Cập nhật v1.2 ngày 29/10/2026

- Theo yêu cầu Huy, sửa sơ bộ mục 3.6: KB2 chỉ đọc đăng ký gói, KB1 đọc thêm GOI_DICH_VU, CN06 có ma trận riêng cho lịch/ca/KTV/hóa đơn vé, thêm dòng CN21 xét hạng đêm.
- Đổi cột viết tắt thành đúng tên bảng; tách ma trận Loyalty để rõ tài khoản, lịch sử điểm, chi tiêu tháng, ngưỡng hạng, lịch sử hạng và voucher. Thanh toán không ghi lịch sử hạng; CN21 chỉ tạo lịch sử khi hạng đổi.
- Sửa dòng KB8 dư một ô làm lệch cột; ánh xạ lại các bảng hóa đơn/chi tiết/gói theo nguồn báo cáo. Không đánh dấu tồn kho hoặc đăng ký gói do lệch cột.
- Mục 3.6 có ba ma trận bổ sung nhau, 11 dòng ở ma trận tổng quan. Là vòng sửa sơ bộ, chưa xác nhận đủ mọi bảng/chức năng; cần review tổng thể khi thiết kế logic/từ điển ổn định. Chưa chốt thời gian hoàn tất batch CN21.
- Chưa triển khai/kiểm thử SQL. Commit trước phiên v1.2 là 646835f, chứa AGENTS, HANDOFF v1.1 và sửa phần Huy; kiểm tra Git để biết trạng thái commit/push hiện tại.

## Cập nhật v1.1 ngày 29/10/2026

- Huy đã chốt BR-PKG07: mã gói đã có đăng ký không đổi thời hạn tháng hoặc số buổi; thay đổi thì tạo mã mới. Tên gói không được tự đặt thành khóa ứng viên.
- Huy đã chốt BR-SPA04: vé Spa chỉ sử dụng tại chi nhánh lập hóa đơn; lịch phải cùng hội viên và chi nhánh hóa đơn. Vì vậy có FD `MaHD -> MaHV, MaCN` trong lịch Spa.
- Báo cáo đã sửa 3.2.1, các dòng liên quan ở 3.3, 3.4.1.1, bảng tổng hợp RB và từ điển 4.1.1/thuộc tính suy diễn 4.2. Mục 3.2.5 vẫn giữ sườn, sửa hướng dẫn để không đòi kết luận mọi bảng đều BCNF.
- RB-REL-01 dùng trạng thái trước giao dịch và QR thực tế được quét, giữ điều kiện PT còn buổi; không kiểm tra ngược log cũ khi khóa thẻ/hết gói. Bảng tầm ảnh hưởng phân biệt điều kiện giao dịch với FK.
- RB-REL-05 giữ một mã với hai điều kiện con, thêm index duy nhất có lọc theo hóa đơn; lịch hoàn thành vẫn chiếm vé, chỉ hủy hợp lệ mới giải phóng. RB-REL-04 bổ sung bảo vệ khi thay lịch sử công tác.
- Giữ nguyên 38 bảng, 55 mã RB và 25 RB chi tiết; chưa thêm cột hay bảng mới. Các sửa công thức/tên cột ở phân hệ khác và sai khác Loyalty chưa thuộc phạm vi hoàn tất.
- Chưa triển khai hoặc kiểm thử database. Chỉ kiểm tra cấu trúc Markdown, phạm vi diff, các định danh và sự nhất quán của nội dung đã sửa.

## Bản đồ nguồn và cách sử dụng

- [Đề bài 2627-CSDLNC-DA.CLC.pdf](docs/bao-cao/template/2627-CSDLNC-DA.CLC.pdf): 4 trang; nguồn yêu cầu chính thức của môn CSC12002, mã đồ án `2627.ADB.02`. Đã đọc nội dung các trang. Bản PDF cùng tên ngoài repo có nội dung nhị phân trùng bản trong repo.
- [Báo cáo đang làm](docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md): nguồn ưu tiên về thiết kế hiện tại; gồm phần A yêu cầu, B quy ước/tài nguyên, C thực hiện từ mục 1 đến 6 và kết luận. Đã đọc các phần nội dung và kiểm tra placeholder, số bảng, diff local.
- [Đặc tả nghiệp vụ](docs/dac-ta/Dac_Ta_Nghiep_Vu_FitLife_Hub.md): bối cảnh, bảng giả định, 8 kịch bản, CN01–CN19, luồng dữ liệu, ngoại lệ và mã quy tắc cũ. Dùng bổ sung chi tiết nhưng cần đối chiếu báo cáo, nhất là Loyalty.
- [Kế hoạch v2](docs/quan-ly/ke-hoach/Ke_Hoach_Do_An_CSDLNC_FitLife_Hub_v2.md): phạm vi dự kiến, giả định tải, phân công 4 thành viên, kế hoạch tuần, mốc freeze, review và yêu cầu nhật ký AI. Không dùng lịch trong kế hoạch làm bằng chứng đã hoàn thành.
- [Tham_Khao.md](docs/bao-cao/Tham_Khao.md): vùng soạn nội dung AI trước khi nhóm chọn sử dụng. Có phân tích mẫu về chuẩn hóa, RBTV và thiết kế vật lý; đồng thời có lược đồ cũ, giả định công nghệ, số liệu máy thử nghiệm và lời kết chưa được chứng minh.
- [Báo cáo khóa trước dạng Markdown](docs/bao-cao/template/23CLC01.ADB.11_Report.docx.md): tham khảo khung A/B/C, cách chia chức năng theo vai trò, trình bày PTH, tối ưu và website. Nội dung là hệ thống chăm sóc thú cưng; có ảnh base64 làm file lớn, không cần đưa nguyên ảnh vào context chat.
- [N03.pdf](docs/quan-ly/ke-hoach/N03.pdf): báo cáo PETCAREX khóa trước, 162 trang; dùng tham khảo cấu trúc và cách trình bày RBTV với bối cảnh, biểu thức và bảng tầm ảnh hưởng. Đã trích xuất văn bản toàn bộ và xem cấu trúc/phần phương pháp liên quan; không kiểm định mọi công thức hay mọi kết quả của báo cáo mẫu.
- [Template đặc tả](docs/dac-ta/Template_Dac_Ta_Nghiep_Vu_FitLife_Hub.md): khung v0.1, hướng dẫn điền, bảng ánh xạ task, danh sách mã và gợi ý ban đầu; không ưu tiên hơn bản đặc tả đã viết.
- [Tài liệu định nghĩa BR](docs/quan-ly/nhat-ky-ai/Dinh_nghia_BR.pdf): một trang ảnh slide; đã xem bằng ảnh vì gần như không trích được chữ. BR cần ngắn, chính xác, không mơ hồ, mô tả chính sách và ràng buộc dữ liệu/quan hệ.
- [README](README.md), [.gitignore](.gitignore), [script sinh sơ đồ](scripts/generate_drawio.py) và các bản `.drawio` local đã được kiểm tra để hiểu tổ chức repo. Script và sơ đồ local không xác nhận thiết kế chính thức trên Drive.
- Thư mục cha còn có tài liệu “Tổng Hợp Kế Hoạch & Kiến Thức Đồ Án CSDL Nâng Cao - FitLife Hub.md”, một bản ERD và thư mục `template báo cáo/`. Đây là tài liệu bổ trợ/phiên bản cũ ngoài repo, không phải nguồn ưu tiên; có chỗ khác kế hoạch v2 như Trello, lựa chọn DBMS và cách đánh số KB8.
- Các bản `N03.pdf` và `23CLC01.ADB.11_Report.docx.md` trong thư mục mẫu ngoài repo trùng bản tương ứng trong repo. Word/PDF mẫu bổ sung đã được xem về cấu trúc; không nhập nghiệp vụ mẫu Pizza/PetCare vào FitLife Hub.

## Bài toán và yêu cầu môn học

- FitLife Hub quản lý chuỗi 12 chi nhánh: Gym, Yoga, GroupX, PT 1-1, Spa/Sauna và bán lẻ sản phẩm phụ trợ.
- Đề bài chia hai giai đoạn: giai đoạn 1 phân tích quy trình, dữ liệu, ràng buộc, chức năng/tần suất, thiết kế quan niệm và logic; giai đoạn 2 thiết kế vật lý, cài đặt mô phỏng và so sánh hiệu quả tối ưu.
- Năm vấn đề bắt buộc: check-in giờ cao điểm dưới 50 ms; chống trùng lịch PT khi đồng thời; log tăng lớn và báo cáo chậm; xét hạng làm chậm thanh toán; truy đúng lịch sử công tác để tính hoa hồng PT.
- Đề yêu cầu mô tả 5–8 kịch bản liên quan. Nhóm hiện tổ chức 8 kịch bản, thêm chức năng Hội viên và PT.
- Thang điểm trong PDF: quan niệm 20%, logic 10%, vật lý 50%, ứng dụng 20%; tất cả thành viên đều tham gia các giai đoạn.
- PDF yêu cầu dữ liệu đủ lớn, ít nhất 70.000 dòng/bảng cho một số bảng cần minh họa, có toàn vẹn FK. Mức 500.000 dòng trong kế hoạch là ghi nhận định hướng bổ sung của nhóm/giảng viên, không phải câu chữ trong PDF và không áp dụng máy móc cho bảng danh mục.
- Cần có script, chỉ mục/phân vùng sử dụng thực tế, hình và giải thích kết quả trước/sau; ứng dụng có xem, tra cứu, thống kê cho Hội viên, PT và quản lý; có công cụ phân công/theo dõi nhóm và đánh giá cá nhân/nhóm.
- Yêu cầu nhật ký AI bốn cột được ghi trong kế hoạch nhóm. Không ghi thành điều khoản của PDF nếu chưa có căn cứ bổ sung.

## Nhóm và phân công

- Nhóm trong báo cáo: `ADB.24C03.04`, lớp `24HTTT03`, học kỳ 1 năm học 2026–2027; giảng viên ghi trong báo cáo là Nguyễn Trần Minh Thư và Hồ Thị Hoàng Vy.
- Vũ Việt Huy — `24127406`: Hội viên, Gói dịch vụ, Check-in, Spa và KTV; bài toán 1; KB1, KB7 theo kế hoạch; chủ biên phần yêu cầu và giả định chung.
- Trần Thái Vỹ — `24127264`: PT, Lịch tập, InBody; bài toán 2; KB2, KB6; chủ biên phần quan niệm theo kế hoạch.
- Ngô Tuyết Quyên — `24127527`: Hóa đơn, Bán lẻ, Kho, Loyalty; bài toán 4; KB3; chủ biên phần logic theo kế hoạch.
- Châu Phụng Mỹ — `24127453`: Chi nhánh, Nhân sự, Báo cáo; bài toán 3 và 5; KB4, KB5, KB8; tổng hợp định hướng vật lý và đánh giá theo kế hoạch.
- Đây là phân công theo phân hệ. Tiêu đề mục 5 của báo cáo đang gom kịch bản theo vai trò màn hình nên KB2 xuất hiện trong 5.1 của Huy, KB4 trong 5.2 của Vỹ; không tự coi đó là quyết định đổi người phụ trách.
- Cặp review: Huy–Vỹ, Quyên–Mỹ; tuần 3 có vòng đọc chéo phi chuẩn hóa. Jira là công cụ theo dõi của nhóm; chưa kiểm chứng board hoặc task thực tế.
- Mốc theo kế hoạch: ERD freeze 22/10/2026, logic freeze 29/10/2026, đóng gói 30/10–05/11, hạn nội bộ tối 04/11, Moodle 23:59 ngày 05/11/2026. Đây là mốc tài liệu, chưa xác minh trực tiếp trên Moodle và chưa chứng minh freeze đã được nhóm duyệt.

## Thiết kế nghiệp vụ hiện tại trong báo cáo

- Gói Trọn gói bao gồm Gym, Yoga, GroupX và Sauna; kỳ hạn 1/3/6/12 tháng, dùng toàn chuỗi. GroupX không bán riêng và không đặt lịch theo buổi.
- Gói PT 1-1 bán theo 12/24/36 buổi tại một chi nhánh; không có thời hạn tháng cố định, hết khi dùng hết buổi. Không tự thêm điều kiện bắt buộc có gói Trọn gói từ mô tả cũ nếu chưa đối chiếu BR hiện tại.
- Mỗi lần gia hạn tạo đăng ký mới, không sửa đè đăng ký cũ. Trọn gói còn hiệu lực thì đăng ký nối tiếp từ ngày hết hạn cũ + 1 ngày; gói hết hiệu lực thì bắt đầu từ ngày thanh toán.
- Cổng chỉ ghi lượt vào; không có check-out. Thẻ hoạt động và có Trọn gói hợp lệ toàn chuỗi hoặc PT hợp lệ đúng chi nhánh mới được vào. Check-in không trừ buổi PT.
- Đặt/hủy lịch PT không đổi số buổi còn lại; chỉ xác nhận hoàn thành mới trừ 1. Điều kiện đặt xét số buổi còn lại so với số lịch `DaDat` của chính đăng ký, trong cùng giao dịch. Mục 3.3 và dòng số buổi ở 4.2 đã sửa cho khớp quy tắc này trong bản 1.1.
- PT và Spa dùng chung `CA_DAY`, ca cố định 60 phút; không cho cùng PT/KTV nhận hai lịch chưa hủy trong cùng ngày, ca. Hủy trước giờ bắt đầu tối thiểu 2 giờ.
- Spa chỉ bán vé lẻ cho hội viên; mỗi vé có hóa đơn riêng, thanh toán trước, không sinh `DANG_KY_GOI`. Một hóa đơn vé gắn tối đa một lịch chưa hủy; hủy hợp lệ giải phóng vé để đặt lại.
- Hội viên đăng ký từ 16 tuổi; CCCD và SĐT bắt buộc, duy nhất; Email tùy chọn nhưng nếu có thì không trùng. Tối đa một thẻ hoạt động tại một thời điểm.
- Hóa đơn gói/Spa phải có hội viên; hóa đơn bán lẻ có thể là khách vãng lai, khi đó không tích điểm. Hóa đơn không trộn gói, vé Spa và sản phẩm. Đơn giá dòng là giá tại thời điểm bán.
- `ThanhTien = TongTien - GiamGia`, là số tiền sau voucher để tính chi tiêu/điểm. Một hóa đơn dùng tối đa một lượt đổi voucher, đúng chủ, còn hạn và chưa dùng.
- Thanh toán tại quầy: Tiền mặt, Thẻ, VNPay. Gia hạn online: Thẻ hoặc VNPay, hóa đơn không có nhân viên lập, doanh thu về chi nhánh đăng ký của hội viên.
- Loyalty theo báo cáo: 1 điểm/1.000 VNĐ; chi tiêu xét hạng là 12 tháng dương lịch gần nhất gồm tháng hiện tại và 11 tháng trước. Cộng điểm và cộng chi tiêu tháng trong giao dịch thanh toán; xét hạng hằng đêm qua CN21, không xét lại hạng ngay mỗi hóa đơn.
- Hạng Silver: dưới 5 triệu; Gold: từ 5 đến dưới 15 triệu; Platinum: từ 15 triệu VNĐ. Job CN21 chạy 00:00 trước CN16 và báo cáo cùng thời điểm, ghi lịch sử khi hạng thay đổi.
- Nhân sự có một chức vụ chính; PT và KTV là thực thể con của `NHAN_SU`, dùng PK đồng thời là FK dưới tên `MaHLV` và `MaKTV`.
- Công tác và hoa hồng phải xét chi nhánh/chính sách tại ngày buổi tập diễn ra; không lấy chi nhánh hiện tại khi chốt tháng áp cho toàn bộ quá khứ. Khoảng công tác không chồng lấn; bản ghi mở có `NgayKetThuc IS NULL`.
- Tồn kho theo `(MaCN, MaSP)`, không âm. BR hiện mô tả phiếu Nhập/Điều chỉnh; cách biểu diễn lượng điều chỉnh và danh mục trạng thái cần thống nhất thêm với từ điển.
- InBody và đánh giá gắn buổi PT đã hoàn thành; mỗi buổi tối đa một đánh giá 1–5 sao. BR-GOAL01–04 và CN20 đã mô tả mục tiêu tập luyện; chưa có giả định riêng về số lượt tạo/cập nhật mục tiêu.
- Occupancy là ước lượng từ lượt vào và thời gian lưu lại trung bình 1,5 giờ, không phải số người hiện diện đo chính xác. Không triển khai logic “khách chưa check-out” khi không có dữ liệu ra.

## Giả định tải cần giữ nhất quán

- Quy mô mô phỏng: 12 chi nhánh, khoảng 36.000 hội viên hoạt động, 3,5 lượt tập/tuần/hội viên; không phải số liệu đã đo từ một doanh nghiệp thật.
- Check-in: `36.000 × 3,5 / 7 = 18.000` lượt/ngày; 65% trong 17:00–20:00 là 11.700 lượt/3 giờ, trung bình khoảng 1,08 lượt/giây toàn chuỗi; hệ số burst 3–5 cho khoảng 3–5,4 lượt/giây.
- Không đồng nhất 11.700 lượt trong 3 giờ với hơn 10.000 yêu cầu đồng thời mà PDF mô tả. Cần giải trình mô hình tải và kiểm thử burst/đồng thời; chưa có kiểm thử như vậy trong repo.
- Hóa đơn theo báo cáo/đặc tả: 960–1.240/ngày, dùng 1.100 để tính; kế hoạch còn có chỗ ghi 980. PT khoảng 1.540 ca/ngày, 384 PT; Spa 180–240 lịch/ngày, 48 KTV.
- Các tần suất khác đã có ở mục 2.5 và mục 5: khoảng 1.150 lượt PT xem lịch/ngày, 617 lượt InBody, 620 đánh giá, 7.200–14.400 lượt hội viên tra cứu; 24 báo cáo đóng ca và 40–60 ad-hoc toàn chuỗi/ngày.
- Những lượt mở app/tra cứu được nhiều chức năng dùng chung không mặc nhiên là các nhóm độc lập để cộng thành tổng tải.
- Mục tiêu dữ liệu từ kế hoạch: check-in khoảng 1,6 triệu; lịch PT 600.000; chi tiết buổi tập 560.000; hóa đơn 800.000 trên 24 tháng; chi tiết hóa đơn khoảng 1,3 triệu; lịch sử điểm khoảng 740.000; Spa khoảng 80.000. Đây là kế hoạch, chưa có dữ liệu sinh ra trong repo.
- Các ngưỡng <50 ms, <100 ms, <200 ms, <1 s và logical reads trong tài liệu là yêu cầu/mục tiêu hoặc ví dụ đề xuất, không phải kết quả thực nghiệm.

## Lược đồ quan hệ hiện được ghi trong mục 3.1

- Tổng cộng 38 bảng được liệt kê, không phải 37. Đây là danh sách văn bản của báo cáo, không xác nhận bản sơ đồ chính thức trên Drive đã đồng bộ.
- Phân hệ Huy — 8 bảng: `HOI_VIEN`, `THE_HOI_VIEN`, `GOI_DICH_VU`, `DANG_KY_GOI`, `LICH_SU_CHECKIN`, `KY_THUAT_VIEN`, `KTV_CHUYEN_MON`, `LICH_HEN_SPA`.
- Phân hệ Vỹ — 9 bảng: `CHUYEN_MON`, `HUAN_LUYEN_VIEN`, `HLV_CHUYEN_MON`, `CA_DAY`, `LICH_HEN_PT`, `CHI_TIET_BUOI_TAP`, `CHI_SO_THE_HINH`, `DANH_GIA_PT`, `MUC_TIEU_TAP_LUYEN`.
- Phân hệ Quyên — 14 bảng: `DANH_MUC_SP`, `SAN_PHAM`, `TON_KHO`, `PHIEU_KHO`, `CHI_TIET_PHIEU_KHO`, `HANG_HOI_VIEN`, `TAI_KHOAN_LOYALTY`, `UU_DAI_VOUCHER`, `DOI_VOUCHER`, `HOA_DON`, `CHI_TIET_HOA_DON`, `LICH_SU_TICH_DIEM`, `LICH_SU_THAY_DOI_HANG`, `CHI_TIEU_THANG_HOI_VIEN`.
- Phân hệ Mỹ — 7 bảng: `CHUC_VU`, `CHI_NHANH`, `DICH_VU_CHI_NHANH`, `THIET_BI`, `NHAN_SU`, `LICH_SU_DIEU_CHUYEN`, `CHINH_SACH_HOA_HONG`.
- Khóa ghép cần đọc đúng: `TON_KHO(MaCN, MaSP)`, `CHI_TIET_PHIEU_KHO(MaPhieu, MaSP)`, `HLV_CHUYEN_MON(MaHLV, MaChuyenMon)`, `KTV_CHUYEN_MON(MaKTV, MaChuyenMon)`, `CHI_TIEU_THANG_HOI_VIEN(MaHV, Nam, Thang)`.
- Dòng quy ước “thuộc tính đầu tiên là PK” trong báo cáo không diễn đạt đủ các khóa ghép; phải đối chiếu phần chuẩn hóa/từ điển, không tự suy ra khóa chỉ gồm cột đầu.
- `HLV_CHUYEN_MON` và `KTV_CHUYEN_MON` triển khai hai quan hệ N–N với danh mục `CHUYEN_MON`. HLV lưu thêm chứng chỉ/ngày cấp; tránh quay lại cách nhét một chuỗi đa trị vào hồ sơ KTV/HLV từ bản cũ.
- `CHI_TIEU_THANG_HOI_VIEN` có PK ba cột; tổng hợp tối đa 12 tháng liên quan cho một lần xét hạng. Không khẳng định toàn bộ lịch sử bảng chỉ có tối đa 12 dòng/hội viên nếu chưa có chính sách lưu trữ.

## Tiến độ thực tế của báo cáo ngày 29/10/2026

- Trang bìa có nhóm, lớp, tên và MSSV; email, bảng phân công/đánh giá, phần trăm hoàn thành và các URL tài nguyên còn placeholder.
- Mục 1.1–1.8: đã có nội dung bối cảnh, phạm vi, các phân hệ và phân quyền.
- Mục 2.1: đã có BR theo phân hệ, gồm BR-GOAL và chính sách xét hạng hằng đêm mới hơn đặc tả.
- Mục 2.2: còn khung chèn ảnh ERD; `docs/bao-cao/images/` chưa có hình báo cáo. Việc này không có nghĩa nhóm chưa có sơ đồ trên Drive.
- Mục 2.3–2.5: đã có danh mục thực thể, 62 dòng quan hệ và bảng chức năng/tần suất; có CN20 mục tiêu và CN21 job xét hạng.
- Mục 3.1: đã ghi 38 quan hệ và có link tới bản `.drawio` local; link này không biến bản local thành bản chính thức.
- Mục 3.2.1 của Huy: đã sửa phân tích 8 bảng theo hai quyết định Huy chốt; `DANG_KY_GOI`, `LICH_SU_CHECKIN`, `LICH_HEN_SPA` được giải trình không đạt 3NF/BCNF theo FD đã xác định. Các bảng còn lại kết luận theo tập FD hiện có; chưa có xác nhận chấm/review của giảng viên.
- Mục 3.2.2, 3.2.3, 3.2.4: còn placeholder PTH và chứng minh lần lượt cho 9, 14 và 7 bảng. Mục 3.2.5 kết luận chung cũng là sườn.
- Mục 3.3: có 7 dòng giải trình; đã sửa dòng check-in, quyền lợi/số buổi đăng ký và thêm dòng giữ hội viên/chi nhánh trong lịch Spa. Cơ chế và chỉ số hiệu năng vẫn là dự kiến cho giai đoạn 2.
- Mục 3.4: danh mục có 55 RBTV: 17 DOM, 13 ATT, 11 TUP, 14 REL; có đặc tả chi tiết 25 RB trọng yếu. Có nội dung toán/SQL cần rà soát tên cột và ngữ nghĩa.
- Mục 3.5: đã có bảng 22 FK liên phân hệ; cần đối soát độ phủ, không coi danh sách là đã đầy đủ mọi FK.
- Mục 3.6: đã sửa sơ bộ ở v1.2, gồm 8 KB cùng CN06/CN11/CN21 và các ma trận Loyalty/Spa; chưa xác nhận đủ toàn bộ bảng/chức năng.
- Mục 4.1: có từ điển cho 37 bảng; thiếu `CHI_TIEU_THANG_HOI_VIEN` so với 38 bảng ở mục 3.1. Phân hệ Quyên vẫn ghi 13 bảng ở tiêu đề phần này.
- Mục 4.2: có 9 dòng; đã sửa quy tắc số buổi, thêm ngày hết hạn và tổng buổi của đăng ký, sửa ký tự LaTeX hỏng. Các dòng Loyalty/tên thuộc tính của phân hệ khác còn cần đối soát.
- Mục 5: đã có bảng phân tích tải cho 8 KB, khung SQL và các mục execution plan/giải pháp/thực nghiệm; chưa có kết quả benchmark, ảnh plan hoặc cấu hình máy thử nghiệm đã xác nhận.
- Mục 6 và kết luận: còn sườn. Chưa thấy mã nguồn website/API, cấu hình triển khai hoặc hướng dẫn chạy đã thực hiện trong repo.

## Trạng thái file và công cụ trong repo

- `sql/01-schema/`, `02-index/`, `03-partition/`, `04-procedure-function/`, `05-trigger/`, `06-benchmark/` chỉ có `.gitkeep`; chưa có script SQL triển khai riêng.
- `data-gen/` chỉ có `.gitkeep`; chưa có bộ sinh dữ liệu. README dự kiến seed cố định; output dữ liệu nằm trong `data-gen/output/` và bị bỏ qua khi commit.
- `docs/quan-ly/ban-ghi-hop/` chưa có biên bản thực tế. `docs/quan-ly/nhat-ky-ai/` có PDF định nghĩa BR, chưa có nhật ký AI bốn cột đã điền.
- `thiet-ke/erd/phan-ra/` và `thiet-ke/logic/chuan-hoa/` mới có `.gitkeep`. Nội dung chuẩn hóa hiện nằm trong báo cáo/tham khảo, không phải các hồ sơ tách riêng đã hoàn thiện.
- README mô tả báo cáo tách mỗi chương một file và script xuất PDF; thực tế hiện dùng một file báo cáo lớn, chưa thấy script xuất báo cáo PDF.
- `scripts/generate_drawio.py` chỉ dùng thư viện chuẩn Python, chứa dữ liệu sơ đồ khai báo sẵn và ghi đè một bản ERD local nếu chạy từ gốc repo. Có định danh/cấu trúc cũ như `MaDangKy`, `ChuyenMon` trong hồ sơ KTV; không dùng script làm nguồn chân lý.
- Có ba bản `.drawio` trong repo: `thiet-ke/erd/erd_fitlife_hub.drawio`, `thiet-ke/erd/FitLife_Hub_ERD.drawio`, `thiet-ke/logic/luoc_do_quan_he_fitlife_hub.drawio`. Chỉ đã đọc cấu trúc XML local; không kết luận chất lượng hình hay độ khớp với Drive.
- `.gitignore` bỏ dữ liệu sinh ra, CSV, backup/database SQL Server, cache Python, cấu hình IDE cá nhân và ảnh tạm. Không commit dữ liệu thử nghiệm hoặc bí mật kết nối.
- Trước khi tạo hai file bàn giao, báo cáo đã modified; PDF đề, Markdown mẫu khóa trước, N03, PDF BR, script sinh sơ đồ và hai sơ đồ mới đã untracked. Các trạng thái này có sẵn, không do tác vụ bàn giao tạo ra; luôn kiểm tra lại bằng `git status`.

## Những điểm cần rà soát, chưa tự sửa

- Loyalty mới so với đặc tả/kế hoạch: mục 1.5, BR-LOY05 và CN21 của báo cáo dùng 12 tháng dương lịch, xét hạng hằng đêm; đặc tả còn dùng cửa sổ cuộn và xét hạng mỗi hóa đơn. Khi viết tiếp, không lấy luồng KB3 cũ làm phương án mới.
- Loyalty còn lệch ngay trong báo cáo: mục 4.2 vẫn ghi 365 ngày, xét hạng khi thanh toán hoặc đầu tháng; mục 5.3 còn câu mỗi hóa đơn kích hoạt xét điểm/hạng. Cần đối chiếu với CN21 và thứ tự job 00:00.
- Đã sửa lỗi cộng lại buổi PT khi hủy tại 3.3 và 4.2; giữ quy tắc chỉ trừ khi hoàn thành và chống xác nhận lặp.
- Đã sửa `DANG_KY_GOI.NgayHetHan` cho NULL đối với PT, bổ sung phân loại gói ở từ điển và sửa RB-REL-01 theo thời điểm giao dịch. RB-REL-02 ở phần Vỹ còn dùng điều kiện ngày hết hạn chung và cần phối hợp rà soát.
- Đã sửa mâu thuẫn BCNF của `LICH_SU_CHECKIN` tại 3.2.1; ghi FD `MaThietBi -> MaCN` và ngoại lệ giữ dữ liệu ở 3.3. Không phục hồi kết luận mọi bảng đều đạt BCNF từ bản tham khảo.
- Đếm bảng và độ phủ: 3.1 có 38; 4.1 có 37, thiếu bảng chi tiêu tháng; tham khảo còn nhắc 37 và có lược đồ cũ chứa `PHONG_TAP`, `LO_HANG`, `VOUCHER`... không phải danh sách hiện tại.
- Tên cột trong RBTV: đã sửa `ci.MaThe`, `ThoiGianVao`, `dk.LoaiGoi` và giá trị loại gói cũ trong phần 3.4.1.1 của Huy. Các phần 3.4.1.2–3.4.1.4 vẫn còn `MaLich`, `MaDG`, `MaLSDC`, `MaPhieuKho`, `MaVoucher` không khớp 3.1. Voucher hiện qua `MaDoi` và tài khoản `MaTK`, không mặc định có `DOI_VOUCHER.MaHV`.
- Bảng ngoài lược đồ: RB-REL-14 nhắc `HOA_HONG_BUOI_TAP`; 3.3 nhắc `TONG_HOP_DOANH_THU_NGAY`, `TONG_HOP_CHECKIN_GIO`; các bảng này chưa có trong danh sách 38 bảng. Cần xác định là hướng vật lý dự kiến, kết quả truy vấn hay bảng cần đặc tả; không tự thêm vào ERD chính thức.
- NULL còn cần rà soát: `HOI_VIEN.MaNV` cho NULL trái với quy tắc đúng một lễ tân; `HOA_DON.MaNV` NOT NULL trái với hóa đơn online không có nhân viên. Email tùy chọn duy nhất đã được ghi hướng unique filtered index tại 3.2.1 và 4.1.1, chưa triển khai SQL.
- Đã thống nhất miền thẻ tại RB-DOM-03/4.1.1 theo BR-MBR05 (DangHoatDong, Khoa), và Spa dùng DaDat/DaHoanThanh/DaHuy. Các công thức của Huy đã dùng GoiPT/VeSpaLe. Các phần PT, phiếu kho và công thức thuộc phân hệ khác vẫn cần rà soát tên/trạng thái.
- InBody: BR-INB và từ điển bắt buộc gắn buổi đã hoàn thành; dòng quan hệ 46 còn cho phép không gắn buổi. Tên người có quyền nhập trong BR cũng cần khớp mô hình phân quyền thực tế.
- Tiền và thuộc tính suy diễn: kế hoạch đề nghị `DECIMAL(18,0)`, từ điển hiện dùng `(18,2)`; 4.2 nhắc `TongThanhToan`, `TenHang` trong tài khoản, `CHI_TIET_HOA_DON.ThanhTien` trong khi lược đồ hiện tại có tên/cấu trúc khác. Không lấy ví dụ computed column làm script đã có.
- Occupancy: mục 5.4.1 còn gợi ý “Filtered Index khách chưa ra” trái với thiết kế chỉ check-in. Báo cáo lấp đầy phải nêu rõ giả định 1,5 giờ và giới hạn ước lượng.
- Ràng buộc và ma trận: hủy trước 2 giờ cần giờ của `CA_DAY`, không chỉ thuộc tính trong một dòng lịch hẹn; kiểm tra số buổi/tồn kho/điểm trước ghi không nên biến thành bất biến so sánh với số dư sau khi trừ. CN20/CN21 và các bảng chuyên môn/chi tiêu tháng cần được đối soát với danh mục RB và CRUD.
- Yêu cầu môn học: phần phân công đầu báo cáo đang ghi tỷ lệ 30%/40%/30% cho ba giai đoạn, khác tỷ lệ 20%/10%/50%/20% trong PDF. Đề gốc ghi 1 điểm/100.000 VNĐ, báo cáo chọn 1 điểm/1.000 VNĐ; đề mô tả có giờ ra, nhóm chọn chỉ giờ vào. Giữ đúng context thiết kế hiện tại nhưng phải ghi nhận đây là khác biệt cần giải trình/xác nhận, không giả định giảng viên đã duyệt.
- Bản tham khảo có cấu hình máy, framework React/ASP.NET Core/Node.js và câu kết đã hoàn tất tối ưu/website. Chưa có bằng chứng triển khai trong repo; không đưa thành kết quả hay stack đã chọn.
- Các số 500.000 dòng, mốc freeze, mức điểm mong muốn và trạng thái đóng góp đến từ kế hoạch; không mặc định thành tiêu chí đã được giảng viên xác nhận hoặc tiến độ đã đạt.

## Cách tiếp tục phù hợp

- Nếu Huy giao viết phần mới: thêm sườn đúng vị trí trong báo cáo, soạn nội dung đề xuất vào `Tham_Khao.md`; ghi rõ nguồn và phần cần nhóm thẩm định.
- Nếu Huy giao rà soát: ưu tiên các mâu thuẫn ảnh hưởng nghiệp vụ và khóa/NULL trước, rồi PTH/dạng chuẩn, độ phủ bảng, FK và CRUD. Trình bày lỗi có dẫn mục và tác động, tránh sửa lan sang mọi tài liệu.
- Các phần còn chờ thành viên điền rõ nhất là 3.2.2–3.2.5, từ điển của bảng chi tiêu tháng và thông tin đánh giá/minh chứng. Giữ công việc của từng người có thể truy vết.
- Nếu cần check/format sơ đồ: làm trên đúng bản local Huy chỉ định và ghi rõ phạm vi; chỉ đối chiếu bản chính thức khi có bản Drive hoặc bản xuất mới nhất.
- Trước khi chuyển sang giai đoạn 2: nhóm cần thống nhất ngữ nghĩa còn lệch, rồi mới chọn/cài đặt DDL, dữ liệu giả lập, cơ chế đồng thời và benchmark. Chưa có lệnh chạy ứng dụng/test để tiếp tục ngay.
- Mọi cập nhật tiến độ trong file này cần dựa vào thay đổi thật hoặc xác nhận của người dùng. Không tự đánh dấu “đã chốt”, “đã test”, “đã nộp”.

## Nhật ký phiên bàn giao

- 29/10/2026 — v1.0: tạo `AGENTS.md` và `HANDOFF.md`; đọc/đối chiếu tài liệu chính, cấu trúc repo, phần mẫu liên quan và diff local; bổ sung chỉ dẫn của Huy về Drive.
- 29/10/2026 — phiên v1.0 chỉ tạo context, không sửa tài liệu nguồn. Phiên v1.1 sửa báo cáo theo yêu cầu Huy và cập nhật HANDOFF; không sửa đặc tả/kế hoạch/Tham_Khao hay sơ đồ Drive/local, không chạy SQL, không commit/push.
- Kiểm tra của phiên v1.0: 20 liên kết local trong hai file đều tồn tại; không có code fence chưa đóng, bullet lồng hoặc khoảng trắng cuối dòng; `git diff --check` không báo lỗi. Đối chiếu SHA-256 xác nhận 33 file nguồn giữ nguyên nội dung; repo chỉ thêm `AGENTS.md` và `HANDOFF.md`.
- Kiểm tra phiên v1.1: chỉ báo cáo và HANDOFF thay đổi so với đầu phiên; giữ nguyên các phần chuẩn hóa, RBTV và từ điển của thành viên khác cùng chương thiết kế vật lý. Đủ 38 bảng, 55 mã RB, 5 RB ở phần Huy, 7 dòng giải trình phi chuẩn hóa và 9 dòng thuộc tính suy diễn; tiêu đề/mục lục giữ nguyên, code fence và khối công thức cân bằng, không còn tab làm hỏng `\\text`. Chưa xuất PDF hoặc chạy kiểm thử SQL.
