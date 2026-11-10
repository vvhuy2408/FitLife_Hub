# Task 3 — Script chuẩn bị KB2/KB6 của Vỹ

Phiên bản task3-pt-v4, cập nhật 09/11/2026 theo review Huy do người dùng cung cấp. Phạm vi: phần Vỹ trong file Word Task 3, các tình huống chi tiết tại [task3-pt.md](task3-pt.md). Đã có bộ đo của Huy trong repo. Chưa có mã dữ liệu nhỏ chung, thủ tục đặt/hoàn thành/InBody, cách xác thực người gọi và script khôi phục được xác nhận để thử trọn nghiệp vụ.

Phân công, tiến độ và nhận xét review dùng Google Docs theo quy ước nhóm. Đã nhận review Huy qua người dùng và bổ sung thiết kế kiểm thử trong bản này; chưa cập nhật Google Docs hoặc nhận xác nhận sau chỉnh sửa.

## 1. Các file và mức độ sử dụng

| File | Công dụng | Cần điền trước khi dùng |
| :--- | :--- | :--- |
| [kb2-kiem-tra-dau-vao.sql](kb2-kiem-tra-dau-vao.sql) | Chỉ đọc: gói, buổi khả dụng, lịch giữ chỗ, trùng PT/HV, công tác và ca. Chạy ngoài phần đo. | MaHV, MaDK, MaHLV, MaCN, NgayTap, MaCa. |
| [kb6-xem-lich.sql](kb6-xem-lich.sql) | SELECT tham chiếu xem lịch theo PT/ngày; có thể đo riêng bằng bộ Huy. | MaHLV, NgayTap. |
| [kb6-kiem-tra-dau-vao.sql](kb6-kiem-tra-dau-vao.sql) | Chỉ đọc: lịch, chi tiết, gói, nguồn giá, chính sách, hoa hồng, InBody; soát lịch cha thật của mã buổi gửi lên. Chạy ngoài phần đo. | MaHLV khai báo sẽ gọi chức năng, MaLichHen; MaBuoiTapNhap nếu cần chọn mã buổi thật; MaHVNhap/MaHLVNhap nếu thử sai chủ/PT; số đo theo biến thể. |
| [pt-chup-trang-thai.sql](pt-chup-trang-thai.sql) | Xuất các dòng trước/sau: đăng ký, lịch, chi tiết, hoa hồng, InBody, đánh giá. Chạy ngoài phần đo. | MaDK1; MaDK2 khi có đăng ký thứ hai; NhanLuot; GiaiDoan = TRUOC hoặc SAU. |
| [pt-goi-nghiep-vu-mau.sql](pt-goi-nghiep-vu-mau.sql) | Khung để tích hợp một lệnh gọi đặt lịch, hoàn thành, thêm/sửa InBody khi có thủ tục. **Hiện dừng mặc định, chưa chạy được nghiệp vụ.** | Thay TODO bằng EXEC/cách xác thực thật; InBody chọn DinhDanhInBody = MA_LICH_HEN hoặc MA_BUOI_TAP đúng điểm gọi, rồi điền mã tương ứng. |
| [kb2-dong-thoi.sql](kb2-dong-thoi.sql) | Hai biến thể: tranh cùng ca PT hoặc cùng đăng ký tranh buổi khả dụng cuối ở hai ca khác nhau. **Hiện dừng mặc định, chưa thử được tranh chấp thật.** | BienThe = TRANH_CA hoặc TRANH_BUOI_CUOI; MaHV1/MaDK1/MaHV2/MaDK2, MaCa1/MaCa2, PT/CN/ngày, nhãn lượt, Phien = 1/2, cùng BatDauUTC và EXEC thật. |

Mã thật mặc định NULL để tránh lấy nhầm bản ghi. Các số đo 170 cm, 65 kg, 18% và 30 kg chỉ là đầu vào ví dụ, không phải dữ liệu đã nạp. Không chạy Final.sql để thu thập context hoặc thử lại cấu trúc trong CSDL đang có; chọn CSDL thử đã được dựng theo quy trình nhóm.

Hai file khung chưa có EXEC thật. Chỉ đổi cờ tích hợp mà không thay khối TODO vẫn bị chặn; không coi thông báo dừng của khung là kết quả từ chối nghiệp vụ. Không thêm INSERT/UPDATE thay cho thủ tục đang thiếu.

## 2. Thứ tự chạy một tình huống

1. Nhận dữ liệu nhỏ và mã liên kết từ Huy/Mỹ/Quyên theo mục 2.2 trong tài liệu tình huống. Lưu manifest: mã TH/biến thể, ngày giờ, mã HV/DK/PT/CN/ca/lịch/buổi, số buổi và nguồn giá. Chọn CSDL thử từ SSMS; các file không tự USE một CSDL cố định.
2. Tạo bản sao script theo TH và điền mã thật. Với KB2 chạy kiểm tra đầu vào; với KB6 xem lịch/chạy kiểm tra đầu vào. DAP_UNG/KHONG_DAP_UNG là trạng thái dữ liệu tham khảo, chưa phải Đạt/Không đạt của thao tác. TH sai điều kiện chủ đích phải hiện đúng lý do, còn các điều kiện khác hợp lệ.
3. Chạy pt-chup-trang-thai.sql với GiaiDoan = TRUOC, lưu toàn bộ Results. TH05a tranh ca chụp hai MaDK khác nhau; TH05b cùng MaDK chỉ điền MaDK1 = DK_A, MaDK2 = NULL. Ở TH trùng PT/HV nên chụp cả đăng ký có lịch cũ nếu khác đăng ký đang thử. Các SELECT phải chạy khi dữ liệu ổn định; bản chụp nhiều bảng không tự tạo một snapshot nguyên tử.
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
| KB2-TH05 | TH05a: hai HV/đăng ký khác nhau tranh cùng PT/ngày/ca. TH05b: cùng HV_A/DK_A còn 1 buổi khả dụng, đặt PT_A/ngày D ở CA_17 và CA_18 khác nhau, không chồng giờ. Cả hai biến thể dùng hai bản sao kb2-dong-thoi.sql theo mục 4; đúng 1 yêu cầu giữ chỗ thành công, bộ đếm chưa giảm. TH05b phải đếm lịch DaDat trên toàn DK_A: trước 0 → sau 1, SoBuoiConLai vẫn 1, khả dụng về 0. |
| KB6-TH01 | Chạy kb6-xem-lich.sql với PT_A/ngày D làm kết quả tham chiếu; dữ liệu có PT_B/ngày D và PT_A/ngày khác để đối chứng. Khi có điểm gọi xác thực, thử PT_A gửi mã PT_B: không được lộ lịch PT_B. SELECT bằng tài khoản quản trị chưa chứng minh phân quyền. |
| KB6-TH02 | TH02a: LH_A DaDat, đúng PT, còn 12 buổi, nguồn giá/công tác/chính sách hợp lệ → chụp → gọi HOAN_THANH → chụp. Thành công: lịch HoanThanh, 1 chi tiết, còn 11 buổi, 1 hoa hồng đúng PT/CN. TH02b: thiếu giá/chính sách. TH02c: giữ bộ đầu DaDat hợp lệ nhưng người gọi là PT_B thay PT_A. Hai biến thể bị từ chối phải giữ nguyên lịch, chi tiết, số buổi và hoa hồng. Lỗi bị chặn từ đầu chưa chứng minh mọi nhánh rollback. |
| KB6-TH03 | TH03a: dùng kết quả thành công TH02a, gọi lại HOAN_THANH; không thêm chi tiết/hoa hồng, vẫn còn 11 buổi. TH03b: bộ đầu riêng LH_A do PT_A phụ trách đã DaHuy, ThoiDiemHuy hợp lệ, chưa có chi tiết/hoa hồng, gói vẫn còn 12 buổi; PT_A gọi hoàn thành phải bị từ chối, bốn hạng mục giữ nguyên. Không trộn hai bộ đầu; TH03a không reset về DaDat giữa các lượt lặp. |
| KB6-TH04 | Kiểm tra BT_A đã hoàn thành, đúng chủ/PT, số đo hợp lệ → chụp → gọi THEM_INBODY, sau đó thử riêng SUA_INBODY với đúng MaInBody. Mẫu 170 cm/65 kg có BMI 22,49; đổi 66 kg có BMI 22,84. Thêm tăng 1 dòng, sửa giữ số dòng; không trừ buổi/thêm hoa hồng. |
| KB6-TH05 | Thử riêng buổi chưa hoàn thành, sai HV, sai PT/người gọi, chiều cao 0 và cân nặng -1. Chỉ thay điều kiện đang thử. Kiểm tra đầu vào chỉ giúp xác định dữ liệu; điểm gọi thật phải từ chối và không làm thay đổi dữ liệu. |

KB6-TH05a có hai cách tùy hợp đồng của điểm gọi thật:

- Nếu nhận MaLichHen: chọn trực tiếp LH_A đang DaDat; trong khung gọi chọn DinhDanhInBody = MA_LICH_HEN, điền MaLichHen thật. Các đầu vào HV/PT/số đo còn lại hợp lệ.
- Nếu chỉ nhận MaBuoiTap: dùng **bộ dữ liệu lỗi trong CSDL thử cô lập**, có BT_LOI tồn tại trong CHI_TIET_BUOI_TAP, trỏ tới LH_A đang DaDat. Chỉ cố ý làm sai quan hệ trạng thái, giữ các mã HV/PT/gói/ca và số đo đúng; chưa có InBody/hoa hồng cho BT_LOI. FK hiện tại chỉ yêu cầu MaLichHen tồn tại, không kiểm tra trạng thái; UNIQUE vẫn cho đúng một chi tiết. Vì vậy có thể chuẩn bị trường hợp này mà không tắt FK/CHECK hoặc sửa schema. Đây là dữ liệu sai nghiệp vụ có chủ đích, không nạp vào dữ liệu chung hoặc bộ lớn.
- Chạy kb6-kiem-tra-dau-vao.sql với MaLichHen = LH_A và MaBuoiTapNhap = BT_LOI. Điều kiện mã buổi tồn tại/đúng lịch phải DAP_UNG, còn lịch gốc HoanThanh phải KHONG_DAP_UNG. Khi gọi InBody dùng DinhDanhInBody = MA_BUOI_TAP và MaBuoiTap = BT_LOI, không dùng mã không tồn tại.
- Chụp TRUOC **sau khi đã chuẩn bị bộ lỗi** rồi gọi thật. Kỳ vọng từ chối; bản SAU giữ nguyên lịch DaDat, chính chi tiết BT_LOI đã có, số buổi, hoa hồng và InBody. Thủ tục không được tự sửa bộ lỗi để ca thử đạt. Giữ lỗi tham chiếu không tồn tại thành ca riêng nếu cần; nó không thay thế ca kiểm tra trạng thái này.
- Khôi phục lại chính bộ lỗi ban đầu trước lượt lặp; sau phép thử, phục hồi CSDL cô lập về bộ hợp lệ theo cách đã xác nhận. Các script Task 3 này không tự tạo/xóa BT_LOI hoặc khôi phục CSDL.

## 4. Hai phiên tranh ca hoặc tranh buổi khả dụng cuối

| Biến thể | Tham số chung của hai bản sao | Trạng thái đầu / kết quả mong đợi |
| :--- | :--- | :--- |
| KB2-TH05a — TRANH_CA | MaHV1 khác MaHV2, MaDK1 khác MaDK2; MaCa1 = MaCa2 = CA_17; cùng PT_A/CN_A/ngày D. | Mỗi đăng ký còn 12 buổi và 0 lịch DaDat. Sau: đúng 1 lịch mới ở tài nguyên đang tranh; cả hai bộ đếm vẫn 12. Chụp cả hai đăng ký. |
| KB2-TH05b — TRANH_BUOI_CUOI | MaHV1 = MaHV2 = HV_A, MaDK1 = MaDK2 = DK_A; MaCa1 = CA_17, MaCa2 = CA_18 khác nhau, không chồng giờ; cùng PT_A/CN_A/ngày D. | DK_A tổng 12 buổi, đã hoàn thành 11, SoBuoiConLai = 1, số lịch DaDat = 0. PT/HV đều trống ở hai ca. Sau: đúng 1 yêu cầu thành công, toàn DK_A có thêm 1 lịch DaDat, SoBuoiConLai vẫn 1, khả dụng = 0. File chụp chỉ điền MaDK1 = DK_A, MaDK2 = NULL. |

1. Chuẩn bị bộ đầu riêng cho từng biến thể; chạy kiểm tra KB2 một lần cho mỗi đầu vào trước khi hẹn. Chọn BienThe tương ứng ở hai bản sao kb2-dong-thoi.sql; giữ toàn bộ tham số chung giống nhau, một bản Phien = 1, bản kia Phien = 2. Thủ tục dùng MaHV/MaDK/MaCa đã được ánh xạ theo phiên. TH05b giữ cùng người gọi HV_A ở hai kết nối.
2. TH05a kiểm tra trùng ca bằng chỉ mục duy nhất. TH05b có hai khóa PT/ngày/ca và HV/ngày/ca khác nhau, nên chỉ mục không ngăn được giữ hai ca; cần kiểm tra và ghi trong cùng giao dịch với cơ chế khóa trên đăng ký theo RB-REL-02. Không lấy việc TH05a thành công để kết luận đã kiểm tra khóa buổi cuối.
3. Gắn cùng EXEC đặt lịch thật vào TODO của hai bản. Thiết lập ngữ cảnh xác thực trước mốc gọi. Giữ GoiLucUTC ngay trước EXEC và TraVeLucUTC ngay sau khi EXEC trả về, trước gán cờ/kiểm tra/log; nếu THROW thì chụp mốc kết thúc ngay khi vào CATCH. Lưu mã lỗi/phản hồi nếu thủ tục trả kết quả nghiệp vụ mà không THROW. Không thêm khóa/chờ giả để ép phiên thắng.
4. Lấy giờ UTC hiện tại bằng SELECT SYSUTCDATETIME() ngoài phần đo; chọn mốc chung tối đa 60 giây phía trước và điền BatDauUTC. Hai kết nối có SessionID khác nhau; khởi chạy đủ sớm trước mốc đó. Các guard và kiểm tra đầu của khung không thay khóa của thủ tục thật.
5. BatDo = 0 để thử luồng; khi cần chỉ số từng phiên thì đặt 1. WAITFOR nằm trước phần statistics; không chạy nguyên file qua khung Huy. Lưu bản sao chính xác, tham số và log hai phiên.
6. Đợi cả hai kết thúc mới chụp SAU. TH05a đối soát đúng một lịch chưa hủy ở PT/ngày/ca. TH05b đếm số DaDat trên **toàn MaDK**, không chỉ một ca: chỉ được tăng 1; bộ đếm chưa giảm. Cả hai phải có đúng 1 yêu cầu thành công, yêu cầu còn lại từ chối/xử lý xung đột. Không định trước phiên thắng; cả hai lỗi thì chưa đạt luồng mong đợi.
7. Khôi phục và đối soát bộ đầu trước mỗi lượt, đổi thứ tự khởi chạy. Lưu thêm bằng chứng chồng lấn/chờ khóa nếu dùng kết quả đánh giá tranh chấp: chẳng hạn ảnh hoặc bản ghi quan sát hai request theo SessionID với thời điểm, trạng thái chờ, blocking_session_id/wait_type và tài nguyên liên quan bằng quyền giám sát được cấp. Mốc hẹn hoặc hai lần chạy nối tiếp không chứng minh giao dịch đã chồng thời gian; nếu chưa có bằng chứng thì ghi chưa đánh giá được tranh chấp.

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

- Theo review Huy do người dùng cung cấp ngày 09/11/2026, bản trước chỉnh sửa (task3-pt-v3) đã được thử: 4 script chỉ đọc chạy với dữ liệu tổng hợp và 2 khung dừng mặc định trên SQL Server 2025, compatibility level 160. Đây là thông tin do Huy cung cấp, chưa phải lần chạy lại của bản v4.
- Bản v4 chỉ được kiểm tra tĩnh/cú pháp trong lần chỉnh sửa này; không chạy SQL hoặc tạo bộ dữ liệu lỗi. TSql160Parser chỉ chứng minh cú pháp SQL Server 2022, chưa chứng minh đã chạy trên engine 2022 hoặc nghiệp vụ đúng. Chưa chạy thủ tục thật, phân quyền, đồng thời, benchmark hoặc dữ liệu chung; việc thử bộ đo và góp ý sau chạy của Vỹ vẫn chờ bộ dữ liệu nhỏ.
- Final.sql hiện lưu HOA_HONG_BUOI_TAP.SoTienHoaHong DECIMAL(18,2), thời điểm mặc định GETDATE(), trong khi báo cáo mô tả tiền làm tròn VNĐ và UTC. Các script giữ kỳ vọng theo báo cáo để đối soát; không tự đổi DDL hoặc coi thời điểm nguồn là UTC.
- Kiểm tra nguồn giá/chính sách/công tác đọc theo ngày tập. Không lấy giá niêm yết hiện tại thay giá bán; không lấy chi nhánh hiện tại thay công tác lịch sử. Các phép SELECT không thay thế khóa và transaction của thủ tục thật.
- Bộ nhỏ dùng kiểm tra nghiệp vụ/cách đo; chưa đủ kết luận hiệu năng bộ lớn, tải giờ cao điểm hoặc p95. Kết quả, ngày chạy và nhận xét của Huy chỉ điền khi có bằng chứng.
