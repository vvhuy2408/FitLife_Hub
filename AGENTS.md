# Hướng dẫn AI agent cho FitLife Hub

## Phạm vi và cách bắt đầu

- File này áp dụng cho toàn bộ repo `FitLife_Hub`. Đây là đồ án môn Cơ sở dữ liệu nâng cao; không nhầm với các đồ án khác trong thư mục học tập của Huy.
- Đọc [HANDOFF.md](HANDOFF.md) để nắm trạng thái bàn giao, sau đó đọc phần liên quan trong báo cáo và kiểm tra file thực tế trước khi sửa. HANDOFF là ảnh chụp theo thời điểm, không thay thế tài liệu nguồn.
- Làm việc từ gốc repo. Khi chat mở ở thư mục cha `project`, đường dẫn trong hướng dẫn này vẫn tính từ `FitLife_Hub/`.
- Huy là sinh viên CNTT năm hai. Giải thích rõ căn cứ, giả định, đánh đổi và giới hạn; giúp nhóm hiểu và bảo vệ được thiết kế. Dùng cách trình bày đơn giản, tránh khẳng định thiếu bằng chứng.
- Tài liệu đồ án viết tiếng Việt có dấu; giữ nguyên tên bảng, cột và mã nghiệp vụ đang dùng. Khi trao đổi, tuân theo yêu cầu ngôn ngữ của người dùng.

## Nguồn thông tin và thứ tự ưu tiên

- Chỉ dẫn và đính chính mới nhất của người dùng có ưu tiên cao nhất đối với cách làm việc và quyết định của nhóm.
- [Báo cáo đang làm](docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md) là nguồn ưu tiên về thiết kế và nghiệp vụ hiện tại. Dù tên có `Template`, đây là file nhóm đang cùng hoàn thiện.
- [Đặc tả nghiệp vụ](docs/dac-ta/Dac_Ta_Nghiep_Vu_FitLife_Hub.md) dùng để hiểu luồng chi tiết, ngoại lệ, công thức tần suất và bối cảnh. Khi khác báo cáo, không tự đưa báo cáo về phương án cũ của đặc tả.
- [Kế hoạch giai đoạn 1](docs/quan-ly/ke-hoach/Ke_Hoach_Do_An_CSDLNC_FitLife_Hub_v2.md) dùng cho mốc thời gian, phân công, cách review và giả định chưa được báo cáo thay thế. Kế hoạch không chứng minh công việc đã hoàn thành.
- [README](README.md) là bản giới thiệu; một số mô tả cấu trúc và tiến độ có thể đã cũ.
- [Đề bài chính thức](docs/bao-cao/template/2627-CSDLNC-DA.CLC.pdf) xác định yêu cầu môn học. Phân biệt yêu cầu bắt buộc với giả định hoặc mở rộng của nhóm. Nếu báo cáo khác đề, nêu rõ sai khác để rà soát; không coi mọi nội dung trong báo cáo là đã được giảng viên chấp thuận.
- [Tham_Khao.md](docs/bao-cao/Tham_Khao.md) chứa nội dung AI soạn trước, có thể sai hoặc cũ. Các template và báo cáo khóa trước chỉ giúp tham khảo cấu trúc, phương pháp trình bày; không quyết định nghiệp vụ FitLife Hub.
- Nếu báo cáo tự mâu thuẫn giữa các mục, trích đúng vị trí, nêu tác động và đề xuất cách xử lý. Không âm thầm chọn một phương án rồi coi đó là quyết định đã chốt.

## Quy tắc sửa báo cáo và soạn nội dung AI

- Khi tạo phần mới trong `Bao_Cao_Template_FitLife_Hub.md`, chỉ tạo sườn: tiêu đề, hướng dẫn ngắn, bảng trống hoặc chỗ điền phù hợp. Để thành viên tự làm hoặc Huy chọn nội dung từ `Tham_Khao.md` đưa vào.
- Nội dung hoàn chỉnh do AI đề xuất mặc định soạn ở `Tham_Khao.md`, đúng mục tương ứng. Nếu nội dung đã có, chỉnh đúng phạm vi thay vì tạo bản lặp.
- Chỉ điền nội dung hoàn chỉnh vào báo cáo khi người dùng yêu cầu rõ việc điền, chép, sửa hoặc hoàn thiện phần đó. Không cần hỏi lại khi đã có yêu cầu cụ thể.
- Không xóa hoặc làm trống phần nhóm đã viết chỉ để biến toàn bộ báo cáo thành template. Giữ nguyên nội dung và thay đổi đang có ngoài phạm vi tác vụ.
- Không tự đồng bộ toàn bộ đặc tả, kế hoạch và tham khảo sau một thay đổi báo cáo. Chỉ sửa các file được yêu cầu hoặc thật sự cần cho tác vụ, và nêu những chỗ còn lệch.
- Phân biệt trạng thái: đề xuất, đã ghi trong báo cáo, đã được nhóm xác nhận, đã cài đặt, đã kiểm thử. Có nội dung trong file chưa đồng nghĩa với đã được review hoặc đã chạy đúng.
- Không biến giả định tải, kỹ thuật tối ưu dự kiến, kết quả mẫu hay lời kết trong bản AI thành kết quả thực nghiệm của nhóm.

## Sơ đồ chính thức và bản trong repo

- Theo xác nhận trực tiếp của Huy ngày 29/10/2026, ERD và lược đồ quan hệ chính thức nằm trên Google Drive.
- Các file `.drawio` trong repo chỉ là bản được đưa vào để AI kiểm tra hoặc chỉnh định dạng khi cần. Không tự chọn một file làm bản chính thức dựa trên tên, ngày sửa hoặc trạng thái Git.
- Kết luận kiểm tra bản local phải ghi rõ áp dụng cho bản local. Muốn kết luận về bản chính thức, cần có quyền truy cập đúng bản Drive hoặc bản mới nhất do Huy cung cấp.
- Không tự sửa bản Drive, thay thế bản chính thức hoặc đồng bộ hai nơi chỉ vì đã sửa bản local. Tác vụ soạn nội dung không phụ thuộc sơ đồ Drive vẫn tiếp tục bình thường.
- `scripts/generate_drawio.py` sinh sơ đồ từ dữ liệu khai báo sẵn và ghi đè `thiet-ke/erd/FitLife_Hub_ERD.drawio`. Không chạy để đọc context hoặc mặc định coi đầu ra của script là thiết kế đã chốt.

## Quy ước phân tích và thiết kế

- Dùng tên bảng viết hoa có gạch dưới và tên cột theo báo cáo; đối chiếu chính xác tên, khóa, kiểu dữ liệu, NULL và trạng thái giữa các mục. Không tự sửa hàng loạt `SDT`/`Sdt` hoặc đổi tên cột khi chưa xét các tham chiếu.
- Báo cáo hiện dùng các nhóm BR như `BR-MBR`, `BR-CHK`, `BR-PKG`, `BR-SPA`, `BR-PT`, `BR-SES`, `BR-INB`, `BR-REV`, `BR-GOAL`, `BR-BILL`, `BR-INV`, `BR-LOY`, `BR-ORG`, `BR-STAFF`, `BR-REP`; các nhóm RB là `RB-DOM`, `RB-ATT`, `RB-TUP`, `RB-REL`.
- Đặc tả cũ dùng `BR2-01`, `RC2-01`, `E2-01`, `BR-CN06-01`... Giữ mã theo ngữ cảnh nguồn, không coi hai hệ mã là đã ánh xạ tương đương nếu chưa kiểm tra.
- Tách mức quan niệm, mức logic và hướng hiện thực vật lý. SQL minh họa trong Markdown chưa phải script đã cài đặt trong `sql/`.
- Khi xét dạng chuẩn, xác định đầy đủ phụ thuộc hàm và khóa ứng viên theo nghiệp vụ. Khóa chính đơn không tự chứng minh 2NF/3NF/BCNF; thuộc tính lưu dư hoặc suy diễn phải được giải trình đúng.
- Mỗi quyết định phi chuẩn hóa cần có lý do gắn bài toán, nguồn dữ liệu, chi phí duy trì, cơ chế nhất quán và tiêu chí đo. Không khẳng định chỉ mục hoặc phân vùng luôn cải thiện hiệu năng khi chưa đo.
- Mọi công thức vị từ, câu SQL và bảng tầm ảnh hưởng phải dùng đúng thuộc tính có trong lược đồ. Phân biệt điều kiện trước giao dịch với bất biến của dữ liệu sau giao dịch.
- Tần suất phải có công thức, đơn vị, phạm vi chi nhánh/toàn chuỗi và nguồn giả định. Phân biệt số lượt trong một khoảng thời gian với số phiên đồng thời; phân biệt mục tiêu độ trễ với kết quả đã đo.
- Hệ quản trị mục tiêu là Microsoft SQL Server; báo cáo hiện ghi SQL Server 2022. Chưa mặc định có database, edition, máy thử nghiệm hoặc framework ứng dụng đã được thiết lập.

## Phân công và minh chứng

- Huy phụ trách Hội viên, Gói, Check-in và Spa; Vỹ phụ trách PT, Lịch tập và InBody; Quyên phụ trách Hóa đơn, Bán lẻ, Kho và Loyalty; Mỹ phụ trách Chi nhánh, Nhân sự và Báo cáo.
- Thực thể dùng chung phải được đối soát giữa hai phân hệ. Cặp review theo kế hoạch là Huy–Vỹ và Quyên–Mỹ; các đề xuất sửa quyết định chung cần được nhóm xử lý theo quy trình Jira.
- Jira là công cụ quản lý tiến độ theo tài liệu nhóm. Không bịa trạng thái task, kết quả review, mức đóng góp, chữ ký hoặc phần trăm hoàn thành.
- Kế hoạch yêu cầu nhật ký AI bốn cột: Tác vụ/Mục đích, Prompt Input, Output, Đánh giá và Điều chỉnh. Khi chuẩn bị nội dung nhật ký, để phần thẩm định thực tế của thành viên đúng với bằng chứng, không tự viết rằng nhóm đã xác nhận.

## Quy trình sửa và kiểm tra

- Trước khi sửa, đọc `git status` và diff liên quan; giữ nguyên các thay đổi có sẵn, kể cả file chưa được Git theo dõi. Không reset, clean, commit, push hoặc đổi nhánh chỉ để hoàn thành một tác vụ tài liệu.
- Thực hiện thay đổi nhỏ, đúng yêu cầu. Không dựng ứng dụng, sinh dữ liệu, chạy SQL hoặc chỉnh sơ đồ khi tác vụ chỉ yêu cầu tài liệu/context.
- Markdown dùng UTF-8, đường dẫn tương đối từ file và tiêu đề dễ tra cứu; khi thêm mục, kiểm tra liên kết và mục lục liên quan.
- Với thay đổi tài liệu, kiểm tra đường dẫn, code fence, số lượng bảng/mục, tên định danh và `git diff --check`. Không có lệnh build/test ứng dụng đã được xác lập trong repo hiện tại; không bịa kết quả kiểm thử.
- Khi có thay đổi đáng kể về quyết định hoặc tiến độ, cập nhật `HANDOFF.md` bằng ngày, nguồn và trạng thái thực tế. Chỉ sửa quy tắc lâu dài trong `AGENTS.md` khi cách làm việc thay đổi.
- Kết thúc tác vụ bằng các file đã sửa, phần đã kiểm tra, giới hạn còn lại và việc tiếp theo phù hợp; không tự biến các mục cần rà soát thành công việc đã được người dùng giao làm.
