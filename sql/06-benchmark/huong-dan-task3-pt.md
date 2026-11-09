# Task 3 — Script chuẩn bị KB2/KB6 của Vỹ

Phiên bản task3-pt-v3, ngày 09/11/2026. Phạm vi: phần Vỹ trong file Word Task 3, các tình huống chi tiết tại [task3-pt.md](task3-pt.md). Đã có bộ đo của Huy trong repo. Chưa có mã dữ liệu nhỏ, thủ tục đặt/hoàn thành/InBody, cách xác thực người gọi và script khôi phục được xác nhận để thử trọn nghiệp vụ.

Phân công, tiến độ và nhận xét review dùng Google Docs theo quy ước nhóm. Các file này lưu SQL và mô tả cách thử đi cùng phiên bản; chưa cập nhật Google Docs, chưa gửi Huy hoặc nhận review.

## 1. Các file và mức độ sử dụng

| File | Công dụng | Cần điền trước khi dùng |
| :--- | :--- | :--- |
| [kb2-kiem-tra-dau-vao.sql](kb2-kiem-tra-dau-vao.sql) | Chỉ đọc: gói, buổi khả dụng, lịch giữ chỗ, trùng PT/HV, công tác và ca. Chạy ngoài phần đo. | MaHV, MaDK, MaHLV, MaCN, NgayTap, MaCa. |
| [kb6-xem-lich.sql](kb6-xem-lich.sql) | SELECT tham chiếu xem lịch theo PT/ngày; có thể đo riêng bằng bộ Huy. | MaHLV, NgayTap. |
| [kb6-kiem-tra-dau-vao.sql](kb6-kiem-tra-dau-vao.sql) | Chỉ đọc: lịch, chi tiết, gói, nguồn giá, chính sách, hoa hồng, InBody và các điều kiện tham khảo. Chạy ngoài phần đo. | MaHLV khai báo sẽ gọi chức năng, MaLichHen; MaHVNhap/MaHLVNhap nếu thử sai chủ/PT; số đo theo biến thể. |
| [pt-chup-trang-thai.sql](pt-chup-trang-thai.sql) | Xuất các dòng trước/sau: đăng ký, lịch, chi tiết, hoa hồng, InBody, đánh giá. Chạy ngoài phần đo. | MaDK1; MaDK2 khi có đăng ký thứ hai; NhanLuot; GiaiDoan = TRUOC hoặc SAU. |
| [pt-goi-nghiep-vu-mau.sql](pt-goi-nghiep-vu-mau.sql) | Khung để tích hợp một lệnh gọi đặt lịch, hoàn thành, thêm/sửa InBody khi có thủ tục. **Hiện dừng mặc định, chưa chạy được nghiệp vụ.** | Thay TODO bằng EXEC/cách xác thực thật, điền tham số theo thao tác và đặt các cờ tích hợp như chú thích. |
| [kb2-dong-thoi.sql](kb2-dong-thoi.sql) | Khung cho hai phiên đặt cùng PT/ngày/ca, hẹn mốc UTC rồi gọi thủ tục. **Hiện dừng mặc định, chưa thử được tranh chấp thật.** | Thay TODO ở hai bản sao; điền cả hai HV/DK, PT/CN/ngày/ca, nhãn lượt, Phien = 1 hoặc 2 và cùng BatDauUTC. |

Mã thật mặc định NULL để tránh lấy nhầm bản ghi. Các số đo 170 cm, 65 kg, 18% và 30 kg chỉ là đầu vào ví dụ, không phải dữ liệu đã nạp. Không chạy Final.sql để thu thập context hoặc thử lại cấu trúc trong CSDL đang có; chọn CSDL thử đã được dựng theo quy trình nhóm.

Hai file khung chưa có EXEC thật. Chỉ đổi cờ tích hợp mà không thay khối TODO vẫn bị chặn; không coi thông báo dừng của khung là kết quả từ chối nghiệp vụ. Không thêm INSERT/UPDATE thay cho thủ tục đang thiếu.

## 2. Thứ tự chạy một tình huống

1. Nhận dữ liệu nhỏ và mã liên kết từ Huy/Mỹ/Quyên theo mục 2.2 trong tài liệu tình huống. Lưu manifest: mã TH/biến thể, ngày giờ, mã HV/DK/PT/CN/ca/lịch/buổi, số buổi và nguồn giá. Chọn CSDL thử từ SSMS; các file không tự USE một CSDL cố định.
2. Tạo bản sao script theo TH và điền mã thật. Với KB2 chạy kiểm tra đầu vào; với KB6 xem lịch/chạy kiểm tra đầu vào. DAP_UNG/KHONG_DAP_UNG là trạng thái dữ liệu tham khảo, chưa phải Đạt/Không đạt của thao tác. TH sai điều kiện chủ đích phải hiện đúng lý do, còn các điều kiện khác hợp lệ.
3. Chạy pt-chup-trang-thai.sql với GiaiDoan = TRUOC, lưu toàn bộ Results. Chụp cả hai MaDK ở TH đồng thời; ở TH trùng PT/HV nên chụp cả đăng ký có lịch cũ nếu khác đăng ký đang thử. Các SELECT phải chạy khi dữ liệu ổn định; bản chụp nhiều bảng không tự tạo một snapshot nguyên tử.
4. Khi có thủ tục thật, tích hợp bản sao khung gọi: ghi tên/chữ ký, cách xác thực, tham số đầu vào, phản hồi/mã trả về và mã bản ghi tạo mới. Gọi đúng một lần. Tham số MaNguoiGoi/MaHLV không tự xác thực người dùng; cần điểm gọi nghiệp vụ thật để kiểm tra quyền.
5. Chạy bản chụp với GiaiDoan = SAU, cùng nhãn và phạm vi mã; lưu riêng file, không ghi đè bản TRUOC. So tập khóa và giá trị với kết quả mong đợi. Khung chỉ ghi “trả về không có lỗi SQL”, không tự kết luận nghiệp vụ thành công; thủ tục có thể trả lỗi nghiệp vụ bằng mã hoặc result mà không THROW.
6. Khôi phục bằng bộ dữ liệu đầu hoặc script do chủ thủ tục xác nhận, rồi đối soát. Không tự xóa MAX(mã), không reseed để che khoảng trống IDENTITY, không mặc định ROLLBACK bọc ngoài sẽ khôi phục được mọi thủ tục. Chưa có script khôi phục thật trong bộ chuẩn bị này.

Trường hợp lỗi SQL: giữ nguyên Messages/Results, xem XACT_STATE/@@TRANCOUNT và hướng dẫn của chủ thủ tục trước khi xử lý. Không coi mọi lỗi SQL là “đạt tình huống bị từ chối”; cần đúng nguyên nhân và dữ liệu nghiệp vụ không thay đổi. Nếu còn transaction mở thì không bắt đầu lượt tiếp theo.

Các bản chụp chỉ bao phủ đăng ký được chọn và các dòng liên quan. Không dùng chúng để tuyên bố toàn CSDL không có thay đổi; bổ sung phạm vi đối soát nếu thủ tục thật còn ghi bảng khác.

## 3. Ánh xạ script với tình huống trong Word

| Tình huống | Chuẩn bị / gọi / tiêu chí chính |
| :--- | :--- |
| KB2-TH01 | Kiểm tra đầu vào với DK_A còn 12 buổi/0 lịch DaDat, ca trống → chụp TRUOC → gọi DAT_LICH → chụp SAU. Đúng 1 lịch mới DaDat; bộ đếm vẫn 12, giữ chỗ từ 0 thành 1; chưa có chi tiết/hoa hồng/InBody. |
| KB2-TH02 | Thử riêng lịch cũ DaDat và HoanThanh của PT_A với HV_B. HV_A trống và còn khả dụng. Kiểm tra phải chỉ đúng trùng PT; gọi DAT_LICH phải bị từ chối, lịch cũ và số buổi không đổi. |
| KB2-TH03 | HV_A đã có lịch với PT_A, đề nghị PT_B trống cùng ngày/ca. Kiểm tra chỉ đúng trùng hội viên; gọi DAT_LICH bị từ chối, dữ liệu không đổi. |
| KB2-TH04 | Thử riêng còn 0 buổi và còn 1 buổi nhưng đã có 1 lịch DaDat ở ca/ngày khác. Lịch sử phải khớp tổng trừ số buổi hoàn thành. Gọi DAT_LICH bị từ chối, không tăng lịch giữ chỗ hoặc đổi bộ đếm. |
| KB2-TH05 | Kiểm tra riêng hai yêu cầu đều hợp lệ → chụp cả DK_A/DK_B → dùng hai bản sao kb2-dong-thoi.sql theo mục 4 → đợi cả hai kết thúc → chụp SAU. Đúng 1 yêu cầu thành công, tổng 1 lịch mới, hai bộ đếm không đổi. |
| KB6-TH01 | Chạy kb6-xem-lich.sql với PT_A/ngày D làm kết quả tham chiếu; dữ liệu có PT_B/ngày D và PT_A/ngày khác để đối chứng. Khi có điểm gọi xác thực, thử PT_A gửi mã PT_B: không được lộ lịch PT_B. SELECT bằng tài khoản quản trị chưa chứng minh phân quyền. |
| KB6-TH02 | Kiểm tra đầu vào với LH_A DaDat, đúng PT, còn 12 buổi, nguồn giá/công tác/chính sách hợp lệ → chụp → gọi HOAN_THANH → chụp. Lịch HoanThanh, 1 chi tiết, còn 11 buổi, 1 hoa hồng đúng PT/CN. TH02b thiếu giá/chính sách phải giữ nguyên toàn bộ; lỗi bị chặn từ đầu chưa chứng minh mọi nhánh rollback. |
| KB6-TH03 | Dùng trạng thái sau TH02 thành công làm TRUOC của TH03; gọi lại HOAN_THANH. Không thêm chi tiết/hoa hồng, vẫn còn 11 buổi. Không reset lịch về DaDat giữa các lượt xác nhận lặp. |
| KB6-TH04 | Kiểm tra BT_A đã hoàn thành, đúng chủ/PT, số đo hợp lệ → chụp → gọi THEM_INBODY, sau đó thử riêng SUA_INBODY với đúng MaInBody. Mẫu 170 cm/65 kg có BMI 22,49; đổi 66 kg có BMI 22,84. Thêm tăng 1 dòng, sửa giữ số dòng; không trừ buổi/thêm hoa hồng. |
| KB6-TH05 | Thử riêng buổi chưa hoàn thành, sai HV, sai PT/người gọi, chiều cao 0 và cân nặng -1. Chỉ thay điều kiện đang thử. Kiểm tra đầu vào chỉ giúp xác định dữ liệu; điểm gọi thật phải từ chối và không làm thay đổi dữ liệu. |

KB6-TH05a: lịch DaDat chưa có MaBuoiTap trong dữ liệu hợp lệ. Nếu API cho chọn MaLichHen, thử qua API đó; nếu thủ tục chỉ nhận MaBuoiTap thì cần thống nhất cách thử nhánh trạng thái. Gửi mã buổi không tồn tại chỉ kiểm tra tham chiếu không tồn tại. Khung InBody hiện yêu cầu MaBuoiTap; không dùng nó để tuyên bố đã thử nhánh buổi chưa hoàn thành. Không tự thêm chi tiết cho lịch chưa hoàn thành trong dữ liệu chung.

## 4. Hai phiên tranh cùng ca PT

1. Tạo hai bản sao kb2-dong-thoi.sql. Cùng MaHLV/MaCN/NgayTap/MaCa, cùng MaHV1/MaDK1/MaHV2/MaDK2 và NhanLuot; một bản Phien = 1, bản kia Phien = 2. Mỗi bản dùng người gọi đúng hội viên tương ứng theo cơ chế xác thực thật. Hai hội viên và hai đăng ký phải khác nhau.
2. Gắn cùng lệnh đặt lịch thật vào khối TODO của hai bản, lấy mã lịch/phản hồi theo chữ ký thật, rồi đặt cờ như chú thích. File chưa tích hợp hoặc chỉ đổi cờ vẫn báo lỗi chuẩn bị. Không thêm khóa/chờ giả để ép phiên thắng.
3. Sau khi chuẩn bị cả hai, lấy giờ UTC hiện tại bằng SELECT SYSUTCDATETIME() ngoài phần đo. Chọn một mốc chung còn tối đa 60 giây phía trước, điền vào BatDauUTC. Mở hai kết nối có SessionID khác nhau và khởi chạy đủ sớm trước mốc đó.
4. BatDo = 0 để thử luồng; khi cần thu chỉ số riêng từng phiên thì đặt 1. File chỉ bật STATISTICS sau WAITFOR, tắt trước xuất chẩn đoán và cả trong nhánh lỗi. Không chạy nguyên file đồng thời qua khung đo Huy vì WAITFOR sẽ lọt vào phần đo bên ngoài.
5. Lưu đủ kết quả, lỗi/mã phản hồi, SessionID và thời điểm gọi/trả về của mỗi phiên; đối soát khi cả hai kết thúc. Ngoài bản chụp hai đăng ký, chạy lại kb2-kiem-tra-dau-vao.sql với cùng PT/ngày/ca và xem danh sách lịch chưa hủy của tài nguyên: phải có đúng một lịch tại ca trước đó trống. Không định trước người thắng. Nếu cả hai lỗi thì chưa đạt luồng mong đợi; nếu trả thành công nhưng có hai lịch thì sai dữ liệu.
6. Khôi phục bộ đầu ngoài phần đo, kiểm tra ca trống và bộ đếm hai đăng ký. Lặp lại và đổi thứ tự khởi chạy. Mốc hẹn giúp gửi gần nhau, không tự chứng minh hai giao dịch đã chồng thời gian; cần giữ minh chứng thời gian/thông tin chờ thực tế khi đánh giá tranh chấp.

Elapsed từ STATISTICS TIME khác khoảng gọi/trả về ghi bằng SYSUTCDATETIME. Không cộng elapsed hai phiên thành thời gian một yêu cầu, không gộp lượt thành công với lượt bị từ chối khi lấy trung vị. Giữ thông tin timeout/deadlock nếu có; không tự chọn một lỗi bất kỳ làm lỗi nghiệp vụ mong đợi.

## 5. Dùng bộ đo của Huy

- Đọc [hướng dẫn bộ đo chung](huong-dan-do-chung.md). Đối soát, kiểm tra đầu vào và khôi phục đều nằm ngoài phần đo. Hai file kiểm tra nhiều bảng và bản chụp không đại diện cho thời gian đặt/hoàn thành/InBody.
- Có thể dùng bản sao đã điền tham số của kb6-xem-lich.sql làm QueryFile đo riêng phần SELECT tham chiếu. Không gọi số đo này là thời gian API hoặc bằng chứng phân quyền.
- Với ghi dữ liệu, sau khi tích hợp thủ tục hãy lưu file riêng chỉ có khai báo tham số và đúng EXEC cần đo. Không dùng nguyên pt-goi-nghiep-vu-mau.sql làm QueryFile vì có guard/chẩn đoán ngoài nghiệp vụ. Phần xác thực nằm trong/ngoài phạm vi đo phải được ghi rõ; A/B dùng giống nhau.
- Dùng cùng SET options theo Huy; tắt Actual Plan/Live Query Statistics khi lấy thời gian. Kiểm tra tính đúng trước, 1 warmup không tính rồi 5 lượt cùng đầu vào/trạng thái đầu; khôi phục sau warmup và trước từng lượt ghi. Thu Actual Plan ở lượt riêng; lấy trung vị riêng reads/LOB reads/CPU/elapsed bằng tong-hop-trung-vi.sql sau khi có số liệu thật.
- Khung SQLCMD hiện dùng :r $(QueryFile) chưa quote biến. Với đường dẫn workspace có khoảng trắng, dùng SSMS thường và chỉ bật/tắt STATISTICS quanh đúng lệnh đo; hoặc bản sao khung với đường dẫn :r được đặt trong dấu ngoặc kép theo hướng dẫn Huy. Lưu bản sao và hash cùng minh chứng; không sửa bộ đo Huy cho phần Vỹ.
- Sau lỗi ở SSMS, tắt SET STATISTICS IO OFF và SET STATISTICS TIME OFF trước thao tác khác. Với thử đồng thời, dùng phạm vi bật/tắt có sẵn trong file hai phiên, không bao thêm khung có chứa phần chờ.

Nơi lưu khi có dữ liệu: minh-chung/KB2/<ma-phep-do>/ và minh-chung/KB6/<ma-phep-do>/. Đây là quy ước, chưa có kết quả tạo sẵn. Dùng nhánh DAT_LICH/XEM_LICH/HOAN_THANH/INBODY_THEM/INBODY_SUA; thêm S1/S2 khi đồng thời, TRUOC/SAU cho bản chụp. Lưu manifest/mã thật, phiên bản/hash script, nguồn dữ liệu, Results/Messages, phản hồi và plan theo [mẫu kết quả](mau-ket-qua-do.md).

## 6. Giới hạn và phần còn chờ

- Kiểm tra cú pháp bằng TSql160Parser chỉ chứng minh SQL có cú pháp SQL Server 2022, chưa chứng minh chạy được với CSDL thật hoặc nghiệp vụ đúng. Chưa chạy SQL trên CSDL, chưa đo A/B, chưa thử giao dịch đồng thời hoặc phân quyền.
- Final.sql hiện lưu HOA_HONG_BUOI_TAP.SoTienHoaHong DECIMAL(18,2), thời điểm mặc định GETDATE(), trong khi báo cáo mô tả tiền làm tròn VNĐ và UTC. Các script giữ kỳ vọng theo báo cáo để đối soát; không tự đổi DDL hoặc coi thời điểm nguồn là UTC.
- Kiểm tra nguồn giá/chính sách/công tác đọc theo ngày tập. Không lấy giá niêm yết hiện tại thay giá bán; không lấy chi nhánh hiện tại thay công tác lịch sử. Các phép SELECT không thay thế khóa và transaction của thủ tục thật.
- Bộ nhỏ dùng kiểm tra nghiệp vụ/cách đo; chưa đủ kết luận hiệu năng bộ lớn, tải giờ cao điểm hoặc p95. Kết quả, ngày chạy và nhận xét của Huy chỉ điền khi có bằng chứng.
