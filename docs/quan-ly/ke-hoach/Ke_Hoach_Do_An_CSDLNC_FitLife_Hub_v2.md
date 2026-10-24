# HỒ SƠ QUẢN LÝ DỰ ÁN CSDL NÂNG CAO \- HỆ THỐNG FITLIFE HUB

**Giai đoạn 1: Thiết kế Mức Quan niệm và Mức Logic**   
Thời gian thực hiện: 09/10/2026 \- 05/11/2026   
Quy mô nhóm: 04 thành viên   
---

## 1\. TỔNG QUAN YÊU CẦU VÀ NGUYÊN TẮC ĐỒ ÁN

### 1.1. Mục tiêu cốt lõi

- Hệ thống quản lý chuỗi phòng tập FitLife Hub: 12 chi nhánh, đa dịch vụ (Gym, Yoga, GroupX, PT 1-1, Spa/Sauna, sản phẩm phụ trợ).  
- Toàn bộ quy trình đi từ: Yêu cầu, Phân tích, Xây dựng Database, Tối ưu hóa mức vật lý, Minh chứng thực nghiệm.  
- Dữ liệu mô phỏng quy mô lớn để tạo khác biệt rõ rệt trước và sau khi áp dụng giải pháp tối ưu (thực hiện ở Giai đoạn 2): đề bài yêu cầu tối thiểu 70.000 dòng mỗi bảng cần minh họa; theo dặn của giảng viên, các bảng minh họa nên có ít nhất 500.000 dòng. Chi tiết ở mục 3.6.

### 1.2. Thang điểm và chiến lược đạt điểm tối đa (trên 8.5 điểm)

- Thang điểm môn học:  
  - Mức Quan niệm: 20% (đặc tả chi tiết, thiết kế ERD chuẩn, báo cáo).  
  - Mức Logic: 10% (chuyển lược đồ quan hệ, xác định ràng buộc, chuẩn hóa 3NF/BCNF, báo cáo).  
  - Mức Vật lý: 50% (script CSDL, index, partition, stored procedure, function, trigger, phân tích tần suất, đo lường chi phí trên 5-8 kịch bản).  
  - Cài đặt ứng dụng: 20% (ứng dụng demo cho Hội viên, PT, Quản lý).  
- Quy tắc phân tầng điểm số (theo định hướng của giảng viên):  
  - Mức cơ bản (8.5 điểm): giải quyết đủ 5 vấn đề hệ thống thực tế, 8 kịch bản trong đề bài.  
  - Mức tối đa (9.0-10.0 điểm): chủ động mở rộng nghiệp vụ, đặc biệt bổ sung đầy đủ chức năng cho hai vai trò Hội viên và Huấn luyện viên (PT).  
- Nguyên tắc phân công: cả 4 thành viên đều tham gia và có minh chứng đóng góp ở mọi giai đoạn (quan niệm, logic, vật lý, cài đặt). Không phân chia kiểu một người chỉ vẽ ERD, một người chỉ viết code.  
- Nguyên tắc tác giả: mỗi thành viên là tác giả của phần thuộc phân hệ mình trong mọi chương của báo cáo.

### 1.3. Quy định minh bạch sử dụng AI (AI Usage Log)

Mọi việc sử dụng AI (ChatGPT, Claude, Gemini...) phải được giải trình trong phụ lục báo cáo theo cấu trúc 4 cột:

1. Tác vụ / Mục đích: cần AI hỗ trợ việc gì (gợi ý thuộc tính, kiểm tra phụ thuộc hàm, script sinh dữ liệu...).  
2. Kiến thức truyền cho AI (Prompt Input): ngữ cảnh nghiệp vụ cụ thể của FitLife Hub, ràng buộc dữ liệu.  
3. Kết quả nhận được (Output): nội dung phản hồi từ AI.  
4. Đánh giá và Điều chỉnh: lý thuyết CSDL nào được dùng để thẩm định, điểm sai hoặc chưa tối ưu của AI, cách nhóm đã tinh chỉnh.

Quy tắc vận hành: mỗi thành viên ghi nhật ký ngay khi dùng AI (không dồn đến cuối), vào một file chung của nhóm theo đúng format (giống như môn nhập môn SE).

### 1.4. Danh sách đầu ra cần đạt (Deliverables)

- Tài liệu đặc tả yêu cầu và phân tích nghiệp vụ: quy trình hoạt động của FitLife Hub (12 chi nhánh), bảng danh mục chức năng theo phân quyền (Hội viên, PT, Lễ tân, Nhân viên bán hàng, Quản lý chi nhánh, Ban giám đốc), bảng tần suất giao dịch ước tính cho từng chức năng.  
- Mô hình CSDL mức quan niệm (ERD): đầy đủ thực thể, thuộc tính (đơn, đa trị, suy diễn), khóa chính, mối kết hợp và bản số.  
- Mô hình CSDL mức logic: lược đồ quan hệ chuyển từ ERD, kiểu dữ liệu, khóa chính, khóa ngoại, các ràng buộc toàn vẹn (miền giá trị, tham chiếu, liên bộ, liên thuộc tính, liên quan hệ).  
- Hồ sơ chuẩn hóa: tập phụ thuộc hàm của từng quan hệ, chứng minh đạt tối thiểu 3NF hoặc BCNF, nhật ký các quyết định phi chuẩn hóa có chủ đích.  
- Đặc tả kịch bản truy vấn mở rộng: 8 kịch bản trọng điểm tập trung vào Hội viên và PT, kèm tần suất ước tính.  
- Phụ lục minh bạch sử dụng AI.  
- Biên bản phân công và theo dõi tiến độ: dùng Jira.  
- Phần đánh giá cá nhân và đánh giá nhóm, cùng thông tin cá nhân và thông tin nhóm (đề bài yêu cầu rõ trong báo cáo).

---

## 2\. CHỐT PHẠM VI HỆ THỐNG (CÁC QUYẾT ĐỊNH ĐÃ CHỐT)

Các quyết định dưới đây áp dụng cho cả nhóm. Muốn thay đổi phải tạo task trên Jira và được cả nhóm đồng ý.

- Hệ quản trị CSDL cho Giai đoạn 2: Microsoft SQL Server. Hệ quả cho thiết kế:  
  - Kiểu dữ liệu mức logic được chọn theo SQL Server.  
  - SQL Server không có ràng buộc loại trừ khoảng thời gian chồng lấn (exclusion constraint). Các ràng buộc chống chồng lấn phải xử lý bằng chỉ mục duy nhất có điều kiện (filtered unique index), trigger hoặc stored procedure kèm cơ chế khóa. Ghi rõ điều này trong danh mục ràng buộc.  
  - Phân vùng dữ liệu sẽ dùng partition function và partition scheme (Giai đoạn 2).  
- Hạng hội viên (Silver, Gold, Platinum) tính theo tổng chi tiêu 12 tháng gần nhất (cuộn theo thời gian, không theo năm dương lịch). Điểm Loyalty: 1 điểm \= 1.000 VNĐ.  
- Spa: có lịch hẹn riêng (thực thể LICH\_HEN\_SPA), bên cạnh gói Spa và vé Spa lẻ. Lịch hẹn Spa được quản lý theo kỹ thuật viên Spa (thực thể KY\_THUAT\_VIEN, là thực thể con của NHAN\_SU): một kỹ thuật viên trong một ngày và một ca chỉ nhận tối đa một lịch hẹn chưa hủy. Vé Spa lẻ là một loại gói dịch vụ và tạo hóa đơn riêng khi bán.  
- GroupX: là một loại gói dịch vụ, không đặt lịch theo buổi.  
- Vai trò nhân sự gồm: PT, Lễ tân, Quản lý chi nhánh, Nhân viên bán hàng (theo đề), cộng thêm vai trò Ban giám đốc ở cấp công ty và vai trò Kỹ thuật viên Spa (do nhóm bổ sung, không có trong danh sách nhân sự của đề).  
- Công cụ quản lý tiến độ duy nhất: Jira (không dùng Trello hay công cụ khác).

---

## 3\. BẢNG GIẢ ĐỊNH CHUNG (NGUỒN DUY NHẤT CHO MỌI CON SỐ TẦN SUẤT)

### 3.1. Mục đích và quy tắc sử dụng

- Đề bài yêu cầu tần suất do sinh viên tự quan sát, phân tích và đề xuất. Nếu mỗi người tự giả định thì các kịch bản sẽ mâu thuẫn số liệu.  
- Mọi bảng tần suất, ma trận truy vấn x bảng và kế hoạch sinh dữ liệu ở Giai đoạn 2 đều phải tính ra từ bảng này. Không thành viên nào được dùng con số riêng.  
- Muốn đổi một tham số phải tạo task Jira, sau đó cập nhật lại các con số dẫn xuất ở mục 3.4.  
- Huy chịu trách nhiệm soạn và bảo trì bảng này.

### 3.2. Tham số đầu vào

Quy mô và hành vi hội viên:

- Số chi nhánh: 12\.  
- Số hội viên hoạt động trên toàn hệ thống: 36.000 (khoảng 3.000 mỗi chi nhánh).  
- Số buổi tập trung bình của một hội viên: 3,5 buổi mỗi tuần (chọn 3,5 thay vì 3 để lượt cao điểm vượt rõ ngưỡng "hơn 10.000 lượt" của đề mà không phải đổi số hội viên và các con số khác).  
- Tỷ lệ lượt check-in rơi vào khung 17h-20h: khoảng 65% số lượt trong ngày.

Hóa đơn (980 đến 1.240 hóa đơn mỗi ngày toàn hệ thống, khoảng 80 đến 105 hóa đơn mỗi chi nhánh mỗi ngày; giá trị dùng để tính toán là 1.100 hóa đơn mỗi ngày), gồm 4 nguồn. Ba nguồn đầu cộng lại khoảng 800 đến 1.000 hóa đơn mỗi ngày:

- Đăng ký mới và gia hạn gói hội viên: 150 đến 200 giao dịch mỗi ngày (giả định vòng đời gói trung bình 6 tháng; kiểm tra: 36.000 chia 180 ngày bằng 200).  
- Mua gói PT: 30 đến 50 giao dịch mỗi ngày.  
- Bán lẻ F\&B và thực phẩm bổ sung (nước khoáng, whey, thanh năng lượng): 600 đến 750 giao dịch mỗi ngày (tương đương 3,3% đến 4,2% lượt hội viên đến tập có mua lẻ; kiểm tra: 18.000 nhân 3,3% đến 4,2% bằng khoảng 600 đến 750).  
- Vé Spa lẻ: 180 đến 240 giao dịch mỗi ngày (giả định mỗi lịch hẹn Spa tương ứng một hóa đơn vé lẻ; vé Spa lẻ có hóa đơn riêng theo quyết định ở mục 2).

PT:

- Tỷ lệ hội viên có gói PT 1-1 còn hiệu lực: 12% tổng hội viên, tương đương 4.320 hội viên.  
- Số buổi PT trung bình: 2,5 buổi mỗi tuần mỗi hội viên (thực tế dao động 2 đến 3 buổi).  
- Tổng số ca PT toàn hệ thống mỗi ngày: 4.320 nhân 2,5 chia 7 bằng khoảng 1.540 ca (khoảng 128 ca mỗi chi nhánh).  
- Định mức giảng dạy: 4 ca mỗi ngày mỗi PT, mỗi ca 60 phút (tính trung bình trên cả 7 ngày trong tuần).  
- Số PT toàn hệ thống: 1.540 chia 4 bằng 385; làm tròn xuống 384 PT để chia đều 32 PT mỗi chi nhánh (384 PT nhân 4 ca bằng 1.536 ca mỗi ngày, sai lệch không đáng kể).

Spa:

- Số lịch hẹn Spa/Sauna và phục hồi cơ: 180 đến 240 lịch hẹn mỗi ngày toàn hệ thống (khoảng 15 đến 20 lịch hẹn mỗi chi nhánh mỗi ngày).  
- Lý do chọn quy mô này: Spa phục vụ nhóm khách VIP hoặc phát sinh sau buổi tập nặng; quy mô vừa đủ để xuất hiện bài toán trùng lịch khi nhiều hội viên cùng đặt một kỹ thuật viên trong một khung giờ.  
- Số kỹ thuật viên Spa: 48 (4 kỹ thuật viên mỗi chi nhánh), mỗi người nhận khoảng 4 đến 5 lịch hẹn mỗi ngày, mỗi ca 60 phút (đề xuất mới, cần nhóm xác nhận; kiểm tra: 210 lịch hẹn chia 48 bằng khoảng 4,4).

Báo cáo của Ban quản lý:

- Báo cáo định kỳ tự động:  
  - Báo cáo đóng ca và doanh thu chi nhánh: 2 lần mỗi ngày mỗi chi nhánh (cuối ca sáng và cuối ca tối), tức 24 lượt mỗi ngày.  
  - Báo cáo tổng hợp vận hành toàn chuỗi: 1 lần mỗi ngày, chạy lúc 00:00.  
  - Báo cáo tài chính, KPI và hoa hồng PT theo tháng: chạy vào ngày đầu tiên mỗi tháng, khoảng 5 đến 10 báo cáo nặng có phép gom nhóm dữ liệu lớn.  
- Báo cáo tức thời (ad-hoc) từ cấp quản lý: 40 đến 60 lượt mỗi ngày trên toàn hệ thống (tra cứu doanh thu theo thời gian thực, rà soát tỷ lệ check-in, giám sát ca PT). Đây là căn cứ để kiểm chứng tranh chấp khóa giữa tác vụ ghi check-in và tác vụ đọc báo cáo.

### 3.3. Tham số bổ sung

Các tham số dưới đây cần cho việc tính tần suất của các kịch bản và các chức năng mở rộng ở mục 5.5, nhưng chưa có trong bản nhóm đề xuất ban đầu. Đây là giá trị đề xuất, đã được nhóm trưởng chấp nhận làm giá trị khởi điểm; thành viên phụ trách từng phân hệ rà soát lại trong Tuần 1:

- Tỷ lệ lịch hẹn PT bị hủy: 10% (tương đương khoảng 150 lượt hủy mỗi ngày).  
- Số lượt điều chuyển PT giữa chi nhánh: 1% đến 2% số PT mỗi tháng (khoảng 4 đến 8 PT mỗi tháng).  
- Tỷ lệ hội viên mở ứng dụng để tra cứu (hạn gói, lịch sử tập, điểm Loyalty) mỗi ngày: 20% số hội viên (7.200 hội viên), mỗi người 1 đến 2 lượt.  
- Số lượt PT xem lịch dạy trên ứng dụng: 3 lượt mỗi ngày mỗi PT.  
- Thời gian một hội viên ở lại phòng tập: khoảng 1,5 giờ mỗi lượt.  
- Sức chứa tối đa mỗi chi nhánh: khoảng 600 người cùng lúc (làm mẫu số cho tỷ lệ lấp đầy ở KB5).  
- Hội viên mới đăng ký tại quầy: khoảng 50 mỗi ngày (khoảng 4 mỗi chi nhánh), tức khoảng 30% trong 150 đến 200 giao dịch đăng ký và gia hạn mỗi ngày. Mỗi năm khoảng 18.250 hội viên mới, khớp ước tính bảng HOI\_VIEN ở mục 3.6.  
- Gia hạn trực tuyến: khoảng 30% số giao dịch gia hạn (gia hạn chiếm khoảng 70%), tức khoảng 40 giao dịch mỗi ngày.  
- Lễ tân tra cứu nhanh tình trạng gói tại quầy: khoảng 300 lượt mỗi ngày (khoảng 25 lượt mỗi chi nhánh).  
- Nhân viên bán hàng tra cứu tồn kho: khoảng 1.000 lượt mỗi ngày (mỗi giao dịch bán lẻ một lượt, cộng khoảng 30% lượt tra cứu không dẫn đến bán).  
- Nhập kho và điều chỉnh tồn: 12 phiếu mỗi ngày (mỗi chi nhánh một phiếu), mỗi phiếu khoảng 10 dòng sản phẩm.  
- Tỷ lệ lịch hẹn Spa bị hủy: 10% (khoảng 20 đến 24 lượt hủy mỗi ngày).  
- Đổi điểm lấy voucher: khoảng 40 lượt mỗi ngày (khoảng 0,1% số hội viên).  
- Hội viên đánh giá PT sau buổi tập: khoảng 40% số ca hoàn thành, tức khoảng 620 đánh giá mỗi ngày.  
- Đo chỉ số thể hình (InBody): mỗi hội viên có gói PT một lần mỗi tuần, tức khoảng 617 lượt đo mỗi ngày (4.320 chia 7).  
- PT xem danh sách học viên đang phụ trách: 2 lượt mỗi ngày mỗi PT, khoảng 770 lượt mỗi ngày.  
- PT xem hiệu suất và hoa hồng tạm tính: 1 lượt mỗi tuần mỗi PT, khoảng 55 lượt mỗi ngày.  
- Các truy vấn quản lý khác (danh sách nhân sự, lịch sử điều chuyển, thiết bị, hội viên sắp hết hạn): không thêm tham số, gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày đã có.

### 3.4. Số liệu dẫn xuất theo kịch bản

- KB1 (check-in):  
  - Tổng lượt check-in mỗi ngày: 36.000 nhân 3,5 chia 7 bằng 18.000.  
  - Khung cao điểm 17h-20h: 65% bằng khoảng 11.700 lượt trong 3 giờ (10.800 giây), lớn hơn ngưỡng 10.000 của đề khoảng 17%. Tức khoảng 3.900 lượt mỗi giờ, trung bình khoảng 1,08 lượt mỗi giây trên toàn hệ thống, và khoảng 325 lượt mỗi giờ mỗi chi nhánh.  
  - Hệ số đỉnh giả định 3 đến 5 lần cho khoảng 3 đến 5,4 lượt mỗi giây.  
  - Mỗi lượt gồm 1 thao tác đọc (kiểm tra hạn gói) và 1 thao tác ghi log. Mục tiêu 50ms áp dụng cho từng lượt xác thực.  
- KB2 (đặt lịch PT chống Overbooking):  
  - Khoảng 1.540 lịch hẹn thành công mỗi ngày, cộng khoảng 150 lượt hủy mỗi ngày (tham số 3.3).  
  - Nhu cầu đặt tập trung vào buổi tối, nên kịch bản đo ở Giai đoạn 2 phải mô phỏng nhiều phiên cùng đặt một PT và một ca.  
- KB3 (thanh toán và cập nhật điểm, hạng):  
  - 980 đến 1.240 hóa đơn mỗi ngày (giá trị tính toán 1.100); nếu 65% rơi vào khung 17h-20h thì khoảng 640 đến 810 hóa đơn trong 3 giờ (khoảng 715 với giá trị 1.100), tức khoảng 0,06 đến 0,075 hóa đơn mỗi giây.  
  - Mỗi hóa đơn có hội viên kích hoạt 1 lần cập nhật điểm và hạng.  
- KB4 (điều chuyển PT và hoa hồng):  
  - Khoảng 4 đến 8 lượt điều chuyển mỗi tháng (tham số 3.3).  
  - Cuối tháng tính hoa hồng cho 384 PT trên khoảng 46.200 buổi dạy (1.540 nhân 30).  
- KB5 (báo cáo lấp đầy và doanh thu chi nhánh):  
  - 24 lượt báo cáo đóng ca mỗi ngày và 40 đến 60 lượt ad-hoc mỗi ngày.  
  - Mỗi báo cáo quét bảng log khoảng 540.000 dòng mỗi tháng (18.000 nhân 30).  
  - Tỷ lệ lấp đầy cao điểm: khoảng 325 lượt mỗi giờ nhân 1,5 giờ bằng khoảng 490 người cùng lúc trên sức chứa 600 người, tức khoảng 80% (tham số 3.3).  
- KB6 (PT tra cứu lịch và xác nhận buổi tập):  
  - Xác nhận hoàn thành khoảng 1.540 lượt mỗi ngày.  
  - Tra cứu lịch dạy khoảng 1.150 lượt mỗi ngày (384 PT nhân 3).  
- KB7 (hội viên tra cứu lịch sử, đánh giá PT, số buổi còn lại):  
  - Khoảng 7.200 đến 14.400 lượt tra cứu mỗi ngày (7.200 hội viên nhân 1 đến 2 lượt).  
  - Đánh giá PT tối đa bằng số ca hoàn thành, khoảng 1.540 lượt mỗi ngày.  
- KB8 (báo cáo Ban giám đốc):  
  - 1 báo cáo toàn chuỗi mỗi ngày và 5 đến 10 báo cáo nặng đầu tháng.  
  - Báo cáo 6 tháng gần nhất quét khoảng 198.000 hóa đơn (1.100 nhân 180 ngày).  
- Lịch hẹn Spa: 180 đến 240 lượt mỗi ngày, khoảng 15 đến 20 lượt mỗi chi nhánh mỗi ngày; mỗi kỹ thuật viên (48 người) nhận khoảng 4 đến 5 lịch hẹn mỗi ngày; khoảng 20 đến 24 lượt hủy mỗi ngày.  
- Chức năng mở rộng (mục 5.5): dùng trực tiếp tần suất ở mục 3.3. Khối lượng dữ liệu phát sinh tương ứng: khoảng 18.250 hội viên mới mỗi năm, khoảng 226.000 đánh giá PT mỗi năm (620 nhân 365), khoảng 225.000 lượt đo chỉ số thể hình mỗi năm (617 nhân 365).

### 3.5. Kiểm tra tính hợp lý và hệ quả cho thiết kế

- Khớp với đề:  
  - Khoảng 11.700 lượt cao điểm lớn hơn con số "hơn 10.000 lượt" của đề khoảng 17%, thỏa yêu cầu "hơn".  
  - 540.000 dòng log mỗi tháng phù hợp mô tả "hơn 300.000 dòng/tháng" của đề.  
- Ca PT là tập con của check-in: các buổi PT nằm trong số buổi tập chung của hội viên (2,5 buổi PT nhỏ hơn 3,5 buổi mỗi tuần). Số ca PT khoảng 1.540 mỗi ngày bằng khoảng 8,6% tổng lượt check-in (1.540 chia 18.000), hợp lý.  
- Kích thước dữ liệu mô phỏng: tần suất thực theo giả định không tự đạt ngưỡng 500.000 dòng ở mọi bảng (ví dụ hóa đơn chỉ khoảng 401.500 dòng mỗi năm, lịch hẹn Spa khoảng 80.000 dòng mỗi năm). Vì vậy nhóm kéo dài khoảng thời gian dữ liệu hoặc tăng khối lượng khi sinh dữ liệu thử nghiệm; danh sách bảng và số dòng mục tiêu nằm ở mục 3.6.  
- Hệ quả cho Bài toán 4: tải theo thời gian rất thấp (khoảng 0,07 hóa đơn mỗi giây), nên nghẽn không đến từ số giao dịch đồng thời mà từ chi phí mỗi lần tính lại hạng. Khi bảng hóa đơn một năm có khoảng 401.500 dòng, nếu không có chỉ mục theo hội viên và ngày lập thì mỗi lần tính lại phải quét toàn bảng; ngay cả có chỉ mục vẫn phải gom nhóm trong chính giao dịch in hóa đơn. Vì vậy ở Giai đoạn 2 nên đo thời gian xử lý mỗi hóa đơn, không đo thông lượng.  
- Hệ quả cho Bài toán 1: tải thực tế chỉ khoảng 1 đến 5 lượt mỗi giây trên toàn hệ thống, chưa đẩy truy vấn 50ms đến giới hạn. Kịch bản đo ở Giai đoạn 2 nên mô phỏng tải dồn (burst), ví dụ nhiều phiên cùng quét trong vài giây đầu mỗi giờ cao điểm, và ghi rõ giả định này trong báo cáo.  
- Hệ quả cho Bài toán 2: xung đột chỉ xảy ra khi hai phiên cùng đặt một PT trong một ca, nên kịch bản kiểm thử cần chủ động tạo đồng thời nhiều phiên cùng tranh một (PT, ca).  
- Hệ quả cho Spa: lịch hẹn Spa được quản lý theo kỹ thuật viên nên xuất hiện thêm một bài toán trùng lịch cùng loại với Overbooking PT (một kỹ thuật viên trong một ngày và ca chỉ có tối đa một lịch hẹn chưa hủy). Kịch bản kiểm thử ở Giai đoạn 2 nên có thêm trường hợp nhiều hội viên cùng đặt một kỹ thuật viên Spa.

### 3.6. Kế hoạch dữ liệu mô phỏng cho Giai đoạn 2

Cơ sở của mục này:

- Đề bài yêu cầu tối thiểu 70.000 dòng mỗi bảng cho một số bảng cần minh họa. Giảng viên dặn thêm: bảng dùng để minh họa nên có ít nhất 500.000 dòng thì mới thấy rõ khác biệt trước và sau khi tối ưu. Nhóm lấy 500.000 dòng làm mức sàn cho các bảng sự kiện dùng minh họa 5 bài toán.  
- Lý do cần bảng lớn: chi phí truy vấn tính theo số trang dữ liệu phải đọc; quét toàn bảng tăng theo kích thước bảng, còn tìm bằng chỉ mục gần như không đổi. Bảng nhỏ làm bộ tối ưu truy vấn chọn quét toàn bảng, bộ nhớ đệm che mất khác biệt, và phân vùng không có lợi.  
- Dữ liệu thử nghiệm được phép sinh nhiều hơn mức hoạt động thực (kéo dài khoảng thời gian hoặc tăng khối lượng). Báo cáo phải ghi rõ điều này.  
- Thời gian dữ liệu phải bao trùm cửa sổ nghiệp vụ: hạng hội viên tính theo 12 tháng nên hóa đơn phải trên 12 tháng; phân vùng theo tháng nên log phải có nhiều tháng.  
- Mục tiêu nên cao hơn mức sàn một chút (khoảng 1 đến 2 triệu dòng cho bảng lớn nhất) để có dư địa, nhưng không cần lớn hơn nữa vì sẽ tốn thời gian sinh và nạp mà không tăng thêm giá trị minh chứng.  
- Số dòng mục tiêu tính từ Bảng giả định chung; nếu đổi tham số ở mục 3.2 thì phải tính lại.

Danh sách bảng và số dòng mục tiêu (mỗi thành viên xác nhận bảng của phân hệ mình):

Bài toán 1 và 3 (Huy, Mỹ):

- LICH\_SU\_CHECKIN: khoảng 1,6 triệu dòng, tương đương 3 tháng (18.000 nhân 90). Chia phân vùng theo tháng thành 3 phân vùng, mỗi phân vùng khoảng 540.000 dòng. Bảng này dùng chung cho Bài toán 1 và Bài toán 3\. Một tháng log (khoảng 540.000 dòng) đã vượt mức sàn 500.000 dòng.  
- DANG\_KY\_GOI: khoảng 160.000 đến 240.000 dòng (24 đến 36 tháng, khoảng 215 đăng ký và gia hạn mỗi ngày, gồm cả gói PT). Được tra ở mỗi lượt quét cổng. Không cố đạt 500.000 dòng vì sẽ phải sinh khoảng 6 năm dữ liệu, không hợp lý về nghiệp vụ; xác nhận với giảng viên.  
- HOI\_VIEN: khoảng 70.000 đến 100.000 dòng, gồm cả hội viên đã hết hạn (36.000 hội viên đang hoạt động). Đây là giả định của người soạn, Huy xác nhận.  
- Bảng tổng hợp phục vụ Bài toán 3 (doanh thu theo ngày và chi nhánh, lượt check-in theo khung giờ và chi nhánh): chỉ khoảng vài nghìn dòng. Nhỏ là đúng mục đích, không cần đạt 500.000 dòng.

Bài toán 2 và 5 (Vỹ, Mỹ):

- LICH\_HEN\_PT: khoảng 600.000 dòng, tương đương 12 tháng, gồm cả lịch đã hủy (1.540 ca cộng khoảng 150 lượt hủy mỗi ngày, nhân 365).  
- CHI\_TIET\_BUOI\_TAP: khoảng 560.000 dòng (một dòng cho mỗi ca hoàn thành, 1.540 nhân 365).  
- LICH\_SU\_DIEU\_CHUYEN: vài trăm đến vài nghìn dòng. Nhỏ là đúng, vì chi phí của Bài toán 5 nằm ở phép nối khoảng thời gian giữa bảng buổi tập lớn và bảng lịch sử nhỏ. Nên cố ý sinh dữ liệu để khoảng 20% đến 30% PT có từ 2 lần chuyển chi nhánh trở lên và có trường hợp chuyển ngay giữa tháng, để kiểm chứng các trường hợp biên.  
- Bài toán 2 chủ yếu là bài toán đồng thời. Khối lượng dữ liệu chỉ làm rõ phép kiểm tra trùng lịch khi có và không có chỉ mục; kịch bản đo phải mô phỏng nhiều phiên cùng đặt một PT trong một ca.

Bài toán 4 (Quyên):

- HOA\_DON: khoảng 800.000 dòng, tương đương 24 tháng (1.100 nhân 730). Một năm chỉ có khoảng 401.500 dòng, chưa đạt mức sàn. Chọn 24 tháng còn để có dữ liệu "rời khỏi cửa sổ 12 tháng" nhằm kiểm tra trừ điểm và hạ hạng. Bảng này đồng thời phục vụ KB8 (doanh thu 6 tháng gần nhất) và báo cáo doanh thu của Bài toán 3\.  
- CHI\_TIET\_HOA\_DON: khoảng 1,3 triệu dòng (giả định trung bình 1,8 dòng mỗi hóa đơn thông thường và 1 dòng mỗi hóa đơn vé Spa lẻ; Quyên xác nhận).  
- LICH\_SU\_TICH\_DIEM: khoảng 740.000 dòng (một dòng cho mỗi hóa đơn có hội viên, giả định 90% đến 95% hóa đơn có hội viên).  
- TAI\_KHOAN\_LOYALTY và bảng chi tiêu theo tháng của hội viên: vài chục nghìn dòng. Đây là các bảng sau tối ưu nên nhỏ là đúng.

Dịch vụ Spa (ngoài 5 bài toán bắt buộc):

- LICH\_HEN\_SPA: khoảng 80.000 dòng (12 tháng, khoảng 210 lịch hẹn mỗi ngày), đạt mức tối thiểu 70.000 dòng của đề. Dù có thêm ràng buộc theo kỹ thuật viên, bảng này không thuộc 5 bài toán bắt buộc nên không tăng lên 500.000 dòng chỉ cho đủ số.

Nhóm bảng không cần đạt 500.000 dòng:

- Bảng danh mục: CHI\_NHANH (12 dòng), HANG\_HOI\_VIEN (3 dòng), CHUC\_VU, CA\_DAY, DANH\_MUC\_SP, CHUYEN\_MON.  
- Bảng quy mô nhỏ theo nghiệp vụ: NHAN\_SU (khoảng 500 dòng, gồm 384 PT, 48 kỹ thuật viên Spa và các nhân viên khác), SAN\_PHAM (vài trăm dòng), TON\_KHO (số sản phẩm nhân 12 chi nhánh).  
- Bảng mở rộng quy mô vừa: DANH\_GIA\_PT (khoảng 226.000 dòng mỗi năm) và CHI\_SO\_THE\_HINH (khoảng 225.000 dòng mỗi năm); không thuộc bảng minh họa 5 bài toán nên không cần đạt 500.000 dòng.  
- Việc cần làm: hỏi giảng viên xác nhận rằng ngưỡng 500.000 dòng áp dụng cho các bảng sự kiện dùng để minh họa 5 bài toán, không áp dụng cho mọi bảng.

Lưu ý khi sinh dữ liệu ở Giai đoạn 2:

- Tổng dung lượng cơ sở dữ liệu thử nghiệm ước lượng vài trăm MB, dưới 1 GB kể cả chỉ mục. Con số này nhỏ so với RAM máy cá nhân, nên khi đo phải bật SET STATISTICS IO ON và dùng số trang đọc làm chỉ số chính; thời gian chạy chỉ là chỉ số phụ.  
- Dữ liệu phải có phân phối thực tế, không đồng đều: khoảng 65% lượt check-in nằm trong khung 17h-20h; một số PT và hội viên chiếm nhiều lượt hơn hẳn. Phân phối đều làm thống kê và kế hoạch thực thi không phản ánh đúng tình huống của đề.  
- Phải bảo đảm toàn vẹn khóa ngoại (đề yêu cầu kiểm tra dữ liệu khóa ngoại) và sinh theo thứ tự phụ thuộc: bảng danh mục, hội viên và nhân sự, đăng ký gói, hóa đơn, log và lịch hẹn.  
- Việc sinh dữ liệu thuộc Giai đoạn 2, nhưng danh sách bảng và số dòng mục tiêu được chốt ở Giai đoạn 1 để khớp với Bảng giả định chung.

---

## 4\. KHUNG MẪU ĐẶC TẢ NGHIỆP VỤ CHUẨN CSDL

Tất cả 4 thành viên dùng thống nhất mẫu này cho từng nghiệp vụ phụ trách:

1. Tên nghiệp vụ: tên rõ ràng, ngắn gọn.  
2. Tác nhân (Actors): Hội viên, PT, Lễ tân, Nhân viên bán hàng, Quản lý chi nhánh, Giám đốc, Hệ thống cổng.  
3. Tiền điều kiện (Pre-conditions): điều kiện dữ liệu bắt buộc trước khi bắt đầu.  
4. Quy tắc nghiệp vụ (Business Rules): các ràng buộc logic doanh nghiệp.  
5. Luồng thao tác dữ liệu chính (Main Data Flow): trình tự các bước SELECT, INSERT, UPDATE tuần tự đến khi COMMIT.  
6. Luồng ngoại lệ / rẽ nhánh (Exception Flow): các điểm vi phạm dẫn đến ROLLBACK và mã lỗi.  
7. Hậu điều kiện (Post-conditions): trạng thái các bảng sau khi thay đổi thành công.  
8. Thông số kỹ thuật và tần suất truy vấn:  
   - Bảng dữ liệu tác động: danh sách bảng Đọc (Read) và bảng Ghi (Write).  
   - Tần suất thực thi: số lần mỗi ngày, số lần giờ cao điểm, thời gian phản hồi mục tiêu (tính từ Bảng giả định chung).

---

## 5\. CHIẾN LƯỢC PHÂN CHIA NGHIỆP VỤ VÀ GIẢI QUYẾT BÀI TOÁN

### 5.1. Bản chất của 5 vấn đề hệ thống thực tế

Đây là 5 bài toán nút thắt cổ chai (bottleneck) do đề bài đưa ra sẵn. Ở Giai đoạn 1, nhóm chỉ mô hình hóa đúng và ghi định hướng giải pháp; việc tối ưu và đo lường thực hiện ở Giai đoạn 2\.

- Bài toán 1 (nghẽn check-in giờ cao điểm): cần cấu trúc bảng, chỉ mục hoặc phân vùng để xác thực quyền vào cổng dưới 50ms.  
- Bài toán 2 (xung đột lịch PT \- Overbooking): cần ràng buộc và kỹ thuật khóa, mức cô lập giao dịch, trigger hoặc stored procedure để chặn tuyệt đối trùng lịch.  
- Bài toán 3 (bùng nổ log và báo cáo chậm): cần phân vùng theo thời gian, bảng tổng hợp hoặc view/trigger để tối ưu báo cáo.  
- Bài toán 4 (tính lại hạng hội viên làm chậm in hóa đơn): cần thiết kế lại cấu trúc lưu điểm và hạng (phi chuẩn hóa có kiểm soát hoặc cập nhật bất đồng bộ).  
- Bài toán 5 (điều chuyển nhân sự làm sai hoa hồng PT): cần mô hình lưu lịch sử công tác theo mốc thời gian (SCD Type 2 hoặc ngày hiệu lực) để tra đúng chi nhánh tại thời điểm buổi tập.

### 5.2. Phân chia theo thành viên

- Huy \- Phân hệ Hội viên, Gói dịch vụ, Check-in và Spa:  
  - Giải quyết Bài toán 1\.  
  - Nghiệp vụ mở rộng cho Hội viên: xem hạn gói tập, lịch sử check-in, gia hạn thẻ trực tuyến, đặt và hủy lịch hẹn Spa theo kỹ thuật viên.  
  - Quản lý thông tin kỹ thuật viên Spa (thực thể con của NHAN\_SU, phối hợp Mỹ).  
  - Soạn Bảng giả định chung và Bảng độ phủ yêu cầu của đề và chức năng mở rộng (mục 5.5).  
- Vỹ \- Phân hệ Huấn luyện viên (PT) và Lịch tập:  
  - Giải quyết Bài toán 2\.  
  - Nghiệp vụ mở rộng cho PT và Hội viên: đặt và hủy lịch hẹn PT (hủy trước tối thiểu 2 giờ), PT xem lịch dạy trong tuần, xác nhận hoàn thành buổi tập, ghi chỉ số thể hình (InBody), hội viên chấm sao cho PT, hiệu suất làm việc của PT.  
- Quyên \- Phân hệ Hóa đơn, Bán lẻ và Khách hàng thân thiết:  
  - Giải quyết Bài toán 4\.  
  - Nghiệp vụ mở rộng: kho hàng bán lẻ theo chi nhánh, thống kê sản phẩm và gói bán chạy, tích điểm, đổi voucher, tỷ lệ phân bổ hạng hội viên.  
  - Nhân viên bán hàng (lập hóa đơn bán lẻ) thuộc phân hệ này.  
- Mỹ \- Phân hệ Chi nhánh, Nhân sự và Báo cáo/Log:  
  - Giải quyết Bài toán 3 và Bài toán 5\.  
  - Nghiệp vụ mở rộng: dịch vụ và tiện ích theo chi nhánh, thiết bị (bao gồm thiết bị cổng), chính sách hoa hồng PT, báo cáo đa chi nhánh cho Ban giám đốc.

### 5.3. Tám kịch bản trọng điểm

- Kịch bản 1 (Bài toán 1, Hội viên): hội viên quét QR check-in giờ cao điểm 17h-20h. Hệ thống kiểm tra hiệu lực gói tập và ghi log tại cổng trong dưới 50ms.  
- Kịch bản 2 (Bài toán 2, Hội viên và PT): hội viên đặt lịch hẹn 1-1 với PT. Hệ thống kiểm tra lịch trống, số buổi còn lại trong gói và khóa ca dạy để chống Overbooking.  
- Kịch bản 3 (Bài toán 4, Hội viên): hội viên thanh toán gia hạn gói hoặc mua sản phẩm tại quầy. Hệ thống in hóa đơn, cập nhật điểm Loyalty và xét hạng mà không làm trễ giao dịch.  
- Kịch bản 4 (Bài toán 5, PT): Ban quản lý điều chuyển PT giữa các chi nhánh trong tháng; cuối tháng hệ thống tổng kết số buổi dạy để tính hoa hồng đúng theo chi nhánh tại thời điểm tập.  
- Kịch bản 5 (Bài toán 3, Quản lý chi nhánh): kết xuất báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh trong tháng.  
- Kịch bản 6 (mở rộng PT): PT tra cứu lịch dạy trong ngày, xác nhận hoàn thành buổi tập và cập nhật ghi chú tiến độ của học viên.  
- Kịch bản 7 (mở rộng Hội viên): hội viên tra cứu lịch sử tập luyện và lịch hẹn PT của mình, đánh giá chất lượng buổi tập của PT, kiểm tra số buổi còn lại. Huy chịu trách nhiệm chính, Vỹ cung cấp thông tin về lịch hẹn và đánh giá PT, và là người đọc chéo.  
- Kịch bản 8 (mở rộng Ban giám đốc): chạy báo cáo so sánh doanh thu giữa 12 chi nhánh và thống kê gói dịch vụ có doanh thu cao nhất trong 6 tháng gần nhất. Mỹ chịu trách nhiệm chính; dữ liệu hóa đơn do Quyên cung cấp.

Ghi chú: thống kê sản phẩm bán chạy và báo cáo tồn kho (Quyên) là chức năng mở rộng, không đánh số kịch bản.

### 5.4. Ma trận phân công

| Thành viên | Phân hệ phụ trách | Vấn đề hệ thống | Nghiệp vụ mở rộng | Kịch bản chính |
| :---- | :---- | :---- | :---- | :---- |
| Huy | Hội viên, Gói dịch vụ, Check-in, Lịch hẹn và kỹ thuật viên Spa | Bài toán 1 | Tra cứu hạn gói, lịch sử ra vào, gia hạn online, đặt/hủy Spa | KB1, KB7 |
| Vỹ | PT và Lịch tập | Bài toán 2 | PT xem ca dạy, chấm công buổi tập, chỉ số InBody, hiệu suất PT | KB2, KB6 |
| Quyên | Hóa đơn, Bán lẻ, Loyalty | Bài toán 4 | Kho hàng theo chi nhánh, đổi điểm lấy voucher, phân bổ hạng | KB3 |
| Mỹ | Chi nhánh, Nhân sự, Báo cáo | Bài toán 3 và 5 | Dịch vụ theo chi nhánh, thiết bị, hoa hồng, báo cáo Ban giám đốc | KB4, KB5, KB8 |

### 5.5. Bảng độ phủ yêu cầu của đề và chức năng mở rộng

Mục đích: bảo đảm mọi yêu cầu của đề đều có chức năng và người phụ trách, đồng thời gom các chức năng mở rộng theo vai trò để phục vụ phần cài đặt ứng dụng (đề yêu cầu tối thiểu các chức năng xem, tra cứu, thống kê cho hội viên, HLV và các báo cáo cấp quản lý). Huy soạn bảng này và cả nhóm xác nhận.

Quy ước mức ưu tiên cho phần B:

- Ưu tiên cao: gắn trực tiếp với một trong 8 kịch bản, phải có trong báo cáo và được ưu tiên cài đặt.  
- Nếu còn thời gian: chỉ làm khi các chức năng ưu tiên cao đã xong.

Quy ước mức đặc tả:

- 8 kịch bản: đặc tả đầy đủ theo khung 8 mục (mục 4).  
- Các chức năng còn lại: đặc tả ngắn gồm mô tả 1 đến 2 dòng, bảng đọc/ghi và tần suất (lấy từ Bảng giả định chung ở mục 3; nếu thiếu tham số thì bổ sung vào bảng đó).

#### Phần A. Yêu cầu gốc của đề (mục 4 của đề, bắt buộc)

Cấp Chi nhánh:

- Doanh thu theo ngày, tháng, quý, năm: Mỹ (KB5), dữ liệu nguồn từ hóa đơn của Quyên.  
- Danh sách hội viên check-in trong ngày theo khung giờ: Huy.  
- Gói tập và sản phẩm bán chạy nhất tại chi nhánh: Quyên.  
- Báo cáo tồn kho thực phẩm bổ sung và phụ kiện: Quyên.  
- Tra cứu lịch sử tập luyện và lịch hẹn PT của một hội viên: Huy (check-in) và Vỹ (lịch hẹn), thể hiện trong KB7.  
- Hiệu suất làm việc của HLV (số buổi dạy, điểm đánh giá): Vỹ.  
- Thống kê hội viên sắp hết hạn gói hoặc lâu ngày chưa quay lại: Huy.

Cấp Công ty và Ban giám đốc:

- Doanh thu toàn hệ thống và so sánh giữa các chi nhánh: Mỹ (KB8).  
- Gói dịch vụ mang lại doanh thu cao nhất trong 6 tháng gần nhất: Mỹ (KB8).  
- Tỷ lệ phân bổ hạng hội viên (Silver, Gold, Platinum): Quyên.  
- Quản lý nhân sự toàn hệ thống (điều chuyển, cập nhật lương, tính hoa hồng): Mỹ (KB4).

#### Phần B. Chức năng mở rộng do nhóm bổ sung, theo vai trò

Ghi chú về vai trò: Quản lý chi nhánh chính là cấp Chi nhánh của đề, và Ban giám đốc là cấp Công ty, nên không tạo cấp "Quản lý" riêng; các chức năng quản lý bổ sung được ghi vào mục "Bổ sung cho cấp Chi nhánh" bên dưới.

Cấp Hội viên:

- Xem hạn gói và số buổi PT còn lại: Huy (phối hợp Vỹ), KB7, ưu tiên cao.  
- Tra cứu lịch sử check-in cá nhân: Huy, KB7, ưu tiên cao.  
- Tra cứu lịch sử tập luyện và chỉ số thể hình (InBody) theo thời gian: Vỹ, KB7, ưu tiên cao.  
- Đặt, hủy lịch PT (hủy trước tối thiểu 2 giờ) và xem lịch hẹn: Vỹ, KB2, ưu tiên cao.  
- Chấm sao và đánh giá PT sau buổi tập: Vỹ, KB7, ưu tiên cao.  
- Tra cứu điểm Loyalty, hạng và lịch sử chi tiêu: Quyên, KB3, ưu tiên cao.  
- Gia hạn gói trực tuyến (hóa đơn do Quyên lập): Huy, KB3, ưu tiên cao.  
- Đổi điểm lấy voucher: Quyên, ưu tiên cao.  
- Đặt, hủy lịch Spa: Huy, nếu còn thời gian.

Cấp PT:

- Xem lịch dạy theo ngày và tuần: Vỹ, KB6, ưu tiên cao.  
- Xác nhận hoàn thành buổi tập: Vỹ, KB6, ưu tiên cao.  
- Cập nhật chỉ số thể hình và ghi chú tiến độ của học viên: Vỹ, KB6, ưu tiên cao.  
- Xem hiệu suất cá nhân (số buổi dạy, điểm đánh giá) và hoa hồng tạm tính theo tháng: Vỹ và Mỹ, KB4, ưu tiên cao. Chức năng này dùng chính dữ liệu lịch sử điều chuyển của Bài toán 5\.  
- Xem danh sách học viên đang phụ trách và số buổi còn lại: Vỹ, nếu còn thời gian.

Cấp Nhân viên tác nghiệp (Lễ tân, Nhân viên bán hàng):

- Lễ tân: đăng ký hội viên mới, bán và gia hạn gói, cấp thẻ hoặc mã QR: Huy, ưu tiên cao.  
- Nhân viên bán hàng: lập hóa đơn bán lẻ và tra cứu tồn kho: Quyên, KB3, ưu tiên cao.  
- Lễ tân: tra cứu nhanh tình trạng gói của hội viên tại quầy: Huy, KB1, nếu còn thời gian.  
- Nhân viên bán hàng: nhập kho và điều chỉnh tồn kho: Quyên, nếu còn thời gian.

Bổ sung cho cấp Chi nhánh (Quản lý chi nhánh), lấy từ mô tả 5 vấn đề của đề, không thuộc mục 4 của đề:

- Tỷ lệ lấp đầy phòng tập theo khung giờ: Mỹ, KB5, ưu tiên cao. Yêu cầu này nằm trong mô tả Bài toán 3 nhưng không có trong 7 yêu cầu của mục 4, nên ghi vào bảng để không bị sót.  
- Tính hoa hồng PT theo chi nhánh tại thời điểm tập: Mỹ, KB4, ưu tiên cao (từ Bài toán 5).  
- Danh sách nhân sự của chi nhánh và lịch sử điều chuyển đến, đi: Mỹ, nếu còn thời gian.  
- Danh sách thiết bị và tình trạng: Mỹ, nếu còn thời gian.

Cách dùng bảng này:

- Mỗi dòng ở Phần A và các dòng "ưu tiên cao" ở Phần B phải xuất hiện trong bảng tần suất giao dịch ở Chương 1 và trong ma trận truy vấn x bảng ở Chương 3\.  
- Dòng "nếu còn thời gian" chỉ cần đặc tả ngắn; có thể bỏ khỏi báo cáo nếu bị trễ (xem mục 10.6).  
- Danh sách chức năng cài đặt ở Giai đoạn 2 được chọn từ các dòng ưu tiên cao, bảo đảm có ít nhất một chức năng cho mỗi vai trò: Hội viên, PT, Quản lý chi nhánh và Ban giám đốc.

### 5.6. Cặp kiểm tra chéo (cross-review) cố định theo phụ thuộc dữ liệu

- Cặp 1: Huy và Vỹ.  
  - Lý do: lịch hẹn PT phụ thuộc mã gói tập và mã hội viên của Huy; khi hội viên tập với PT, hệ thống vừa sinh check-in vừa trừ buổi PT.  
  - Nội dung review: tính khớp giữa việc kiểm tra gói hợp lệ ở cổng và việc trừ buổi tập PT trong gói; tính thống nhất của khung giờ (CA\_DAY) giữa lịch PT và lịch Spa.  
- Cặp 2: Quyên và Mỹ.  
  - Lý do: hóa đơn do nhân viên nào lập, ở chi nhánh nào quyết định doanh thu chi nhánh; hoa hồng PT tính từ dữ liệu buổi tập gắn với lịch sử điều chuyển.  
  - Nội dung review: hóa đơn có đủ trường để phục vụ báo cáo doanh thu và tính hoa hồng; dữ liệu hoa hồng có truy xuất được.  
- Quy trình: người review đọc phần của người làm task, ghi nhận xét trực tiếp trên task Jira theo các loại: thiếu sót nghiệp vụ, trùng lặp, mâu thuẫn ràng buộc. Họp tổng 4 người để giải quyết các điểm chưa thống nhất trước khi chuyển bước.  
- Bổ sung: ở Tuần 3 có thêm một vòng đọc chéo giữa hai cặp về phần phi chuẩn hóa (Huy đọc Quyên, Vỹ đọc Mỹ, Quyên đọc Huy, Mỹ đọc Vỹ).

---

## 6\. QUY TRÌNH QUẢN LÝ NHÓM

### 6.1. Jira

- Mỗi thành viên có task riêng.  
- Mỗi task có người thực hiện, người review (theo cặp cố định) và có ghi log thời gian hoặc comment tiến độ để làm minh chứng đóng góp.  
- Thực thể dùng chung (xem mục 6.2): muốn đổi thuộc tính phải tạo task đề xuất cho chủ sở hữu.

### 6.2. Thực thể dùng chung và chủ sở hữu

Mỗi thực thể chỉ có một chủ sở hữu được quyền sửa. Người khác chỉ tham chiếu.

- HOI\_VIEN: Huy.  
- CHI\_NHANH, NHAN\_SU, THIET\_BI (bao gồm thiết bị cổng): Mỹ.  
- HUAN\_LUYEN\_VIEN (thực thể con của NHAN\_SU), CA\_DAY (danh mục khung giờ cố định, dùng chung cho lịch PT và lịch Spa): Vỹ.  
- KY\_THUAT\_VIEN (thực thể con của NHAN\_SU, kỹ thuật viên Spa): Huy (phối hợp Mỹ vì NHAN\_SU thuộc Mỹ).  
- TAI\_KHOAN\_LOYALTY, HOA\_DON: Quyên.

### 6.3. Mốc đóng băng (freeze) và hạn nộp

- Đóng băng ERD: hết ngày 22/10/2026. Sau mốc này chỉ sửa lỗi sai, có task Jira ghi lý do.  
- Đóng băng lược đồ logic: hết ngày 29/10/2026.  
- Hạn nộp nội bộ: tối ngày 04/11/2026. Ngày 05/11/2026 chỉ là dự phòng; hạn tuyệt đối của Moodle là 23h59 ngày 05/11/2026.

### 6.4. Lưu trữ tài liệu

- Báo cáo soạn bằng file md, xuất ra PDF. Lưu trong một kho dùng chung (ví dụ Git), mỗi người một nhánh; ảnh ERD và lược đồ lưu cùng kho.  
- File thiết kế: .drawio và ảnh .png hoặc .svg độ phân giải cao; lược đồ logic có thể ghi bằng dbdiagram.io.

---

## 7\. KẾ HOẠCH TUẦN 1: ĐẶC TẢ YÊU CẦU (09/10/2026 \- 15/10/2026)

### 7.1. Mục tiêu

Hoàn thành tài liệu đặc tả yêu cầu nghiệp vụ, danh mục chức năng theo vai trò, danh sách thực thể sơ bộ đã hợp nhất, Bảng giả định chung và bảng ước tính tần suất giao dịch cho 8 kịch bản.

### 7.2. Phân công

Huy \- Hội viên, Dịch vụ, Check-in và Spa:

- Thiết lập bảng công việc trên Jira theo mục 6.1, gửi link cho các thành viên.  
- Soạn Bảng giả định chung (mục 3\) và Bảng độ phủ yêu cầu của đề và chức năng mở rộng (mục 5.5), chốt cùng cả nhóm.  
- Viết đặc tả quy trình đăng ký hội viên mới, mua gói (Gym, Yoga, GroupX, PT 1-1, Spa), vé Spa lẻ (có hóa đơn riêng, do Quyên lập), theo dõi thời hạn, cấp thẻ và mã QR.  
- Viết đặc tả quy trình đặt, hủy lịch hẹn Spa (mỗi kỹ thuật viên chỉ nhận một lịch hẹn chưa hủy trong cùng ngày và ca).  
- Viết đặc tả quản lý thông tin kỹ thuật viên Spa (chuyên môn, chi nhánh làm việc), phối hợp Mỹ.  
- Viết đặc tả quy trình quét thẻ hoặc QR tại cổng: xác thực gói hợp lệ, ghi nhận lịch sử vào/ra và cửa kiểm soát.  
- Mô tả chi tiết Kịch bản 1 (nghẽn check-in 17h-20h, trên 10.000 lượt, dưới 50ms).  
- Mô tả chi tiết Kịch bản 7 (phần phía Hội viên), phối hợp với Vỹ.  
- Bổ sung chức năng Hội viên: xem hạn gói còn lại, tra cứu nhật ký ra/vào, thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại.

Vỹ \- PT và Lịch tập:

- Viết đặc tả quản lý thông tin HLV (chuyên môn, chứng chỉ, chi nhánh làm việc).  
- Viết đặc tả đặt lịch hẹn 1-1: chọn PT, chọn khung giờ (khung cố định), kiểm tra số buổi PT khả dụng trong gói.  
- Mô tả chi tiết Kịch bản 2 (hai hội viên cùng đặt một PT trong một khung giờ).  
- Mô tả chi tiết Kịch bản 6 (PT tra cứu ca dạy, xác nhận hoàn thành, cập nhật tiến độ học viên).  
- Bổ sung chức năng PT: xem ca dạy trong ngày và tuần, ghi nhận hoàn thành buổi tập, cập nhật chỉ số cơ thể, xem hiệu suất (số buổi dạy, điểm đánh giá).  
- Bổ sung chức năng Hội viên: đặt và hủy lịch PT (hủy trước tối thiểu 2 giờ), chấm sao cho PT.

Quyên \- Bán lẻ, Hóa đơn và Loyalty:

- Viết đặc tả quản lý kho hàng bán lẻ theo chi nhánh (mã SP, tên SP, danh mục, tồn kho theo từng chi nhánh).  
- Viết đặc tả xuất hóa đơn cho dịch vụ và sản phẩm, hỗ trợ tiền mặt, thẻ, VNPay; nêu rõ vai trò Nhân viên bán hàng và Lễ tân khi lập hóa đơn.  
- Viết đặc tả chính sách Loyalty (1 điểm \= 1.000 VNĐ) và quy tắc xét hạng Silver, Gold, Platinum theo chi tiêu 12 tháng gần nhất.  
- Mô tả chi tiết Kịch bản 3 (in hóa đơn nhanh, không để việc tính lại điểm và hạng làm nghẽn giao dịch).  
- Bổ sung chức năng Hội viên: tra cứu điểm tích lũy, lịch sử chi tiêu, đổi điểm lấy voucher.  
- Bổ sung thống kê: sản phẩm và gói bán chạy, tồn kho, tỷ lệ phân bổ hạng hội viên.

Mỹ \- Chi nhánh, Nhân sự và Báo cáo:

- Viết đặc tả cơ cấu 12 chi nhánh (mã CN, địa chỉ, điện thoại, giờ mở/đóng cửa, dịch vụ và tiện ích có tại chi nhánh) và phân quyền nhân sự (Lễ tân, Nhân viên bán hàng, Kỹ thuật viên Spa, Quản lý, Giám đốc).  
- Viết đặc tả điều chuyển nhân sự và PT giữa chi nhánh: lịch sử theo giai đoạn (ngày bắt đầu, ngày kết thúc, chi nhánh).  
- Viết đặc tả chính sách hoa hồng PT.  
- Mô tả chi tiết Kịch bản 4 (xác định đúng chi nhánh của PT tại thời điểm tập để tính hoa hồng).  
- Mô tả chi tiết Kịch bản 5 (báo cáo lấp đầy theo khung giờ và doanh thu tháng trên bảng log trên 300.000 dòng).  
- Mô tả chi tiết Kịch bản 8 (báo cáo so sánh doanh thu 12 chi nhánh, gói dịch vụ doanh thu cao nhất trong 6 tháng).  
- Bổ sung chức năng quản lý thiết bị phòng tập, bao gồm thiết bị cổng.

### 7.3. Cross-review Tuần 1

Thực hiện theo mục 5.6. Đầu ra cuối tuần: biên bản họp tổng 4 người, danh sách thực thể sơ bộ đã hợp nhất kèm chủ sở hữu từng thực thể dùng chung (mục 6.2), và bảng tần suất đã tính từ Bảng giả định chung.

---

## 8\. KẾ HOẠCH TUẦN 2: THIẾT KẾ CSDL MỨC QUAN NIỆM (16/10/2026 \- 22/10/2026)

### 8.1. Mục tiêu

Chuyển toàn bộ đặc tả của Tuần 1 thành ERD toàn cục (chiếm 20% điểm). Mỗi thành viên định nghĩa thực thể, thuộc tính, bản số và thiết kế mức quan niệm cho bài toán kỹ thuật của mình. Kết thúc tuần: ERD được đóng băng (hết 22/10/2026).

### 8.2. Nguyên tắc mô hình hóa riêng cho tuần này

- Mức quan niệm chỉ mô hình hóa đúng nghiệp vụ. Các giải pháp tối ưu hiệu năng (bảng tổng hợp, tách cột cho nhanh, chỉ mục) không đưa vào ERD; chỉ ghi dưới dạng "ghi chú định hướng cho Giai đoạn 2" hoặc đưa vào nhật ký phi chuẩn hóa ở Tuần 3\.  
- Đầu tuần, họp ngắn chốt "hợp đồng giữa các phân hệ": danh sách thực thể dùng chung, chủ sở hữu và khóa chính cố định (mục 6.2).  
- Mối quan hệ chuyên biệt hóa: HUAN\_LUYEN\_VIEN và KY\_THUAT\_VIEN (kỹ thuật viên Spa) là các thực thể con của NHAN\_SU (dùng chung khóa), để lịch sử điều chuyển của NHAN\_SU áp dụng được cho PT và kỹ thuật viên.

### 8.3. Phân công

Huy \- ERD Hội viên, Dịch vụ, Check-in và Spa:

- Thực thể: HOI\_VIEN, GOI\_DICH\_VU, DANG\_KY\_GOI, THE\_HOI\_VIEN (mã QR), LICH\_SU\_CHECKIN, KY\_THUAT\_VIEN (con của NHAN\_SU), LICH\_HEN\_SPA. Tham chiếu: NHAN\_SU (Mỹ), THIET\_BI loại cổng (Mỹ), CA\_DAY (Vỹ), CHI\_NHANH (Mỹ).  
- Không tạo thực thể NHAT\_KY\_SU\_DUNG: nhật ký sử dụng chính là tra cứu LICH\_SU\_CHECKIN, tạo riêng sẽ trùng lặp dữ liệu.  
- Xác định thuộc tính: khóa chính, thuộc tính đơn, đa trị, phức hợp, suy diễn (ví dụ ngày hết hạn, số buổi PT còn lại).  
- Thiết lập mối kết hợp và bản số: Hội viên và Gói qua DANG\_KY\_GOI (N-N), Hội viên và check-in (1-N), Hội viên và lịch hẹn Spa (1-N), kỹ thuật viên và lịch hẹn Spa (1-N).  
- Mức quan niệm cho Bài toán 1: mô hình LICH\_SU\_CHECKIN gồm hội viên, chi nhánh, thiết bị cổng, giờ vào (chỉ ghi nhận một chiều theo BR-CHK04). Ghi chú định hướng cho Giai đoạn 2 (chỉ mục, phân vùng); chưa quyết định kỹ thuật tại bước này.  
- Mức quan niệm cho lịch hẹn Spa: ràng buộc ngữ nghĩa "một kỹ thuật viên trong một ngày và một ca chỉ có tối đa một lịch hẹn Spa chưa hủy"; LICH\_HEN\_SPA gắn với đăng ký gói hoặc vé Spa lẻ của hội viên và dùng chung CA\_DAY với lịch PT.  
- Xuất ERD nhánh phân hệ 1 lên Draw.io.

Vỹ \- ERD PT và Lịch tập:

- Thực thể: HUAN\_LUYEN\_VIEN (con của NHAN\_SU), CHUYEN\_MON (và chứng chỉ nếu đa trị), CA\_DAY, LICH\_HEN\_PT, CHI\_TIET\_BUOI\_TAP, DANH\_GIA\_PT, CHI\_SO\_THE\_HINH.  
- CA\_DAY là danh mục khung giờ cố định (ví dụ mỗi ca 60 phút), dùng chung cho lịch PT và lịch Spa.  
- Xác định thuộc tính thời gian (NgayTap, ca), trạng thái lịch hẹn (Đã đặt, Đã hoàn thành, Hủy).  
- Thiết lập mối kết hợp và bản số: Hội viên, HLV và Lịch hẹn (ba ngôi hoặc chuẩn hóa về thực thể yếu).  
- Mức quan niệm cho Bài toán 2: ràng buộc ngữ nghĩa "một HLV trong một ngày và một ca chỉ có tối đa một lịch hẹn chưa bị hủy". Vì ca tập cố định nên khóa duy nhất là đủ; không cần xử lý chồng lấn khoảng thời gian.  
- Lịch hẹn PT phải gắn với chi nhánh nơi buổi tập diễn ra (cần cho Bài toán 5), phối hợp Mỹ.  
- Xuất ERD nhánh phân hệ 2 lên Draw.io.

Quyên \- ERD Hóa đơn, Bán lẻ, Loyalty:

- Thực thể: HOA\_DON, CHI\_TIET\_HOA\_DON, SAN\_PHAM, DANH\_MUC\_SP, TON\_KHO (quan hệ N-N giữa SAN\_PHAM và CHI\_NHANH, mang thuộc tính số lượng), HANG\_HOI\_VIEN, TAI\_KHOAN\_LOYALTY, LICH\_SU\_TICH\_DIEM, LICH\_SU\_THAY\_DOI\_HANG, UU\_DAI\_VOUCHER.  
- CHI\_TIET\_HOA\_DON dùng một bảng chi tiết có hai khóa ngoại (gói hoặc sản phẩm), mỗi dòng đúng một khóa khác rỗng. Ghi ràng buộc này vào danh mục ràng buộc ngữ nghĩa.  
- Tách TAI\_KHOAN\_LOYALTY (quan hệ 1-1 với HOI\_VIEN) lưu điểm hiện tại và hạng hiện tại, thay vì thêm vào HOI\_VIEN. Lý do: HOI\_VIEN được đọc rất nhiều, còn điểm và hạng bị cập nhật mỗi lần thanh toán; tách ra giảm tranh chấp và là nền cho Bài toán 4\.  
- Xác định thuộc tính tiền tệ, phương thức thanh toán, tỷ lệ quy đổi điểm.  
- Thiết lập mối kết hợp và bản số: Hóa đơn với Hội viên, Nhân viên lập, Chi nhánh; Hóa đơn với Sản phẩm hoặc Gói qua chi tiết hóa đơn.  
- Mức quan niệm cho Bài toán 4: mô hình hóa việc lưu điểm, hạng và vết biến động hạng (LICH\_SU\_THAY\_DOI\_HANG).  
- Xuất ERD nhánh phân hệ 3 lên Draw.io.

Mỹ \- ERD Chi nhánh, Nhân sự, Báo cáo:

- Thực thể: CHI\_NHANH, DICH\_VU\_CHI\_NHANH (dịch vụ và tiện ích có tại chi nhánh), NHAN\_SU, CHUC\_VU, LICH\_SU\_DIEU\_CHUYEN, THIET\_BI (có loại, trong đó có thiết bị cổng), CHINH\_SACH\_HOA\_HONG.  
- Thống nhất với Huy thực thể con KY\_THUAT\_VIEN của NHAN\_SU và danh mục chức vụ tương ứng.  
- Không đưa TONG\_HOP\_DOANH\_THU vào ERD: bảng tổng hợp là dữ liệu dẫn xuất thuộc thiết kế vật lý. Chỉ ghi chú định hướng; thiết kế ở Tuần 3 dưới dạng phi chuẩn hóa có chủ đích.  
- Xác định thuộc tính thời gian công tác (NgayBatDau, NgayKetThuc) và chi nhánh hiện tại.  
- Thiết lập mối kết hợp và bản số: Nhân sự và Chi nhánh qua LICH\_SU\_DIEU\_CHUYEN (một nhân sự có thể làm ở nhiều chi nhánh tại các mốc khác nhau).  
- Mức quan niệm cho Bài toán 3 và 5: đảm bảo lịch hẹn PT và buổi tập liên kết được với chi nhánh nơi diễn ra; mô hình đủ dữ liệu nguồn (check-in, hóa đơn theo chi nhánh) để về sau dựng bảng tổng hợp.  
- Xuất ERD nhánh phân hệ 4 lên Draw.io.

### 8.4. Quy chuẩn mô hình hóa ERD thống nhất

- Ký hiệu: Crow's Foot trên Draw.io hoặc dbdiagram.io, thể hiện bản số (1-1, 1-N, N-N, tùy chọn/bắt buộc).  
- Tên thực thể: viết hoa, snake case, danh từ số ít (ví dụ HOI\_VIEN, LICH\_HEN\_PT).  
- Tên thuộc tính: PascalCase (ví dụ MaHV, HoTen, NgayHetHan, DonGia). Thuộc tính khóa chính được gạch chân hoặc có ký hiệu (PK).  
- Mô tả ngữ nghĩa: mỗi thực thể có một đoạn giải thích ý nghĩa nghiệp vụ; mỗi mối kết hợp có câu phát biểu hai chiều (ví dụ "Một Chi nhánh có nhiều Nhân sự công tác; tại một thời điểm một Nhân sự chỉ thuộc một Chi nhánh chính").

### 8.5. Cross-review Tuần 2

Thực hiện theo mục 5.6. Trọng tâm: khóa ngoại và thực thể dùng chung (HOI\_VIEN, CHI\_NHANH, NHAN\_SU, CA\_DAY), bản số hai chiều, thực thể trùng lặp hoặc dư thừa.

### 8.6. Đầu ra cuối Tuần 2

- File ERD toàn cục: .drawio và ảnh .png hoặc .svg độ phân giải cao, đủ thực thể, thuộc tính, bản số.  
- Chương tài liệu "Thiết kế CSDL mức Quan niệm" gồm:  
  - Hình ERD tổng thể và hình phân rã từng phân hệ.  
  - Từ điển thực thể (tên, diễn giải, thuộc tính kèm kiểu dữ liệu ngữ nghĩa).  
  - Danh mục mối kết hợp và bản số hai chiều.  
  - Danh mục ràng buộc toàn vẹn ngữ nghĩa không biểu diễn được trên ERD (ví dụ hủy lịch trước 2 giờ, một dòng chi tiết hóa đơn chỉ thuộc gói hoặc sản phẩm, các khoảng thời gian công tác không chồng lấn).  
- ERD được đóng băng.

---

## 9\. KẾ HOẠCH TUẦN 3: CHUYỂN ĐỔI MỨC LOGIC VÀ CHUẨN HÓA (23/10/2026 \- 29/10/2026)

### 9.1. Mục tiêu và đầu ra

- Mục tiêu: chuyển ERD đã đóng băng thành lược đồ quan hệ hoàn chỉnh, có khóa, kiểu dữ liệu, ràng buộc, chứng minh chuẩn hóa tối thiểu 3NF hoặc BCNF và có nhật ký các quyết định phi chuẩn hóa. Kết thúc tuần: lược đồ logic được đóng băng (hết 29/10/2026).  
- Đầu ra:  
  - Lược đồ quan hệ toàn hệ thống (ghi bằng ký pháp quan hệ, import được vào dbdiagram.io).  
  - Hồ sơ phụ thuộc hàm và chuẩn hóa từng bảng.  
  - Nhật ký phi chuẩn hóa có chủ đích.  
  - Danh mục ràng buộc toàn vẹn.  
  - Từ điển dữ liệu hợp nhất.  
  - Ma trận truy vấn x bảng cho 8 kịch bản.  
  - Nhật ký AI cập nhật.

### 9.2. Quy ước thống nhất (chốt ở buổi họp đầu tuần, ghi thành một trang quy chuẩn)

- Quy tắc chuyển ER sang quan hệ:  
  - Thực thể thành bảng.  
  - Quan hệ 1-N: khóa ngoại đặt ở phía N.  
  - Quan hệ N-N: tách bảng trung gian.  
  - Thuộc tính đa trị: tách bảng riêng.  
  - Thực thể yếu: khóa gồm khóa của thực thể chủ cộng khóa riêng.  
  - Chuyên biệt hóa PT: khóa chính của bảng con đồng thời là khóa ngoại tới NHAN\_SU.  
- Quy ước kiểu dữ liệu (theo SQL Server), áp dụng thống nhất mọi bảng:  
  - Khóa mã: số nguyên (INT); bảng log lớn dùng BIGINT; khóa tự tăng dùng IDENTITY.  
  - Chuỗi tiếng Việt: NVARCHAR với độ dài thống nhất cho cùng một khái niệm.  
  - Tiền tệ: DECIMAL(18,0) ở mọi bảng.  
  - Ngày: DATE; ngày giờ: DATETIME2; khung giờ ca: TIME hoặc mã ca từ CA\_DAY.  
  - Trạng thái và danh mục giá trị: chọn một cách (ràng buộc CHECK theo danh sách hoặc bảng mã) và dùng thống nhất.  
- Tên khóa ngoại: dùng cùng tên cột với khóa chính được tham chiếu (ví dụ MaHV ở mọi bảng).  
- Phân loại ràng buộc để trình bày: miền giá trị, khóa và liên bộ, tham chiếu, liên thuộc tính (trong cùng một bảng), liên quan hệ (nhiều bảng). Ràng buộc không khai báo trực tiếp được thì ghi rõ cần trigger hoặc stored procedure ở Giai đoạn 2\.  
- Mẫu hồ sơ chuẩn hóa cho mỗi bảng: danh sách thuộc tính, tập phụ thuộc hàm, khóa ứng viên, kết luận dạng chuẩn cao nhất kèm lý do, ghi chú nếu cố ý vi phạm.  
- Mẫu nhật ký phi chuẩn hóa cho mỗi quyết định: nội dung phi chuẩn hóa, lý do (gắn Bài toán nào), chi phí duy trì nhất quán, cách duy trì dự kiến (trigger, stored procedure, tác vụ định kỳ), tiêu chí đo hiệu quả ở Giai đoạn 2\.

### 9.3. Phân công

Huy \- Phân hệ Hội viên, Gói, Check-in, Spa:

- Chuyển đổi các bảng: HOI\_VIEN, GOI\_DICH\_VU, DANG\_KY\_GOI, THE\_HOI\_VIEN, LICH\_SU\_CHECKIN, KY\_THUAT\_VIEN, LICH\_HEN\_SPA.  
- Phụ thuộc hàm: các thuộc tính phụ thuộc MaHV; CCCD, SĐT, Email là khóa ứng viên cần ràng buộc duy nhất.  
- Lập luận phi chuẩn hóa:  
  - Ngày hết hạn của đăng ký gói suy ra được từ ngày bắt đầu và thời hạn gói. Nếu lưu NgayHetHan trực tiếp để kiểm tra nhanh ở cổng (Bài toán 1\) thì ghi vào nhật ký phi chuẩn hóa. Tương tự với số buổi PT còn lại.  
  - Nếu thiết bị cổng xác định chi nhánh thì giữ thêm MaCN trong LICH\_SU\_CHECKIN là phụ thuộc bắc cầu (vi phạm 3NF). Giữ hay bỏ phải được giải trình (giữ để báo cáo theo chi nhánh nhanh và để phân vùng).  
- Ràng buộc: ngày hết hạn sau ngày bắt đầu; trạng thái gói thuộc miền cho phép; hội viên chỉ check-in khi có đăng ký còn hiệu lực (liên quan hệ, xử lý bằng thủ tục ở Giai đoạn 2); một kỹ thuật viên Spa không nhận hai lịch hẹn chưa hủy trong cùng ngày và ca (ràng buộc cùng loại với Overbooking PT; ở SQL Server xử lý bằng chỉ mục duy nhất có điều kiện cùng cơ chế khóa trong stored procedure).

Vỹ \- Phân hệ PT và Lịch tập:

- Chuyển đổi các bảng: HUAN\_LUYEN\_VIEN, CHUYEN\_MON và bảng trung gian, CA\_DAY, LICH\_HEN\_PT, CHI\_TIET\_BUOI\_TAP, DANH\_GIA\_PT, CHI\_SO\_THE\_HINH.  
- Phụ thuộc hàm: (HLV, Ngày, Ca) xác định một lịch hẹn; mã lịch hẹn xác định hội viên, HLV, ngày, ca. Đây là hai khóa ứng viên, cần kiểm tra BCNF.  
- Ràng buộc chống Overbooking mức logic: (HLV, Ngày, Ca) duy nhất đối với lịch hẹn không ở trạng thái Hủy. Ghi rõ cách hiện thực ở Giai đoạn 2 với SQL Server: chỉ mục duy nhất có điều kiện, kèm khóa trong stored procedure.  
- Ràng buộc nghiệp vụ: hủy trước ít nhất 2 giờ (liên thuộc tính, cần trigger hoặc thủ tục); số buổi PT còn lại không âm; điểm đánh giá từ 1 đến 5; mỗi buổi đã hoàn thành có tối đa một đánh giá; chỉ buổi ở trạng thái hoàn thành mới có đánh giá và chỉ số thể hình.  
- Xác nhận cùng Mỹ khóa ngoại chi nhánh trong lịch hẹn.

Quyên \- Phân hệ Hóa đơn, Bán lẻ, Loyalty:

- Chuyển đổi các bảng: HOA\_DON, CHI\_TIET\_HOA\_DON, SAN\_PHAM, DANH\_MUC\_SP, TON\_KHO, HANG\_HOI\_VIEN, TAI\_KHOAN\_LOYALTY, LICH\_SU\_TICH\_DIEM, LICH\_SU\_THAY\_DOI\_HANG, UU\_DAI\_VOUCHER và bảng đổi voucher.  
- Lập luận chuẩn hóa:  
  - Đơn giá lưu trong chi tiết hóa đơn là giá tại thời điểm bán, không phải dư thừa; giải thích để không bị coi là vi phạm 3NF.  
  - Tổng tiền hóa đơn suy ra từ chi tiết; nếu lưu sẵn thì là phi chuẩn hóa có chủ đích.  
- Thiết kế cho Bài toán 4 với hạng tính theo 12 tháng gần nhất (cuộn):  
  - TAI\_KHOAN\_LOYALTY lưu điểm hiện tại, hạng hiện tại và tổng chi tiêu 12 tháng gần nhất.  
  - Phương án nên đánh giá: thêm bảng chi tiêu theo tháng của từng hội viên (hội viên, tháng, tổng chi tiêu) để tổng chi tiêu 12 tháng chỉ là tổng của tối đa 12 dòng nhỏ, thay vì quét lại hóa đơn.  
  - Nêu rõ cách duy trì: cộng khi thanh toán; trừ phần chi tiêu rời khỏi cửa sổ 12 tháng bằng tác vụ định kỳ; chi phí đảm bảo nhất quán. Đây là nội dung trọng tâm của phần phi chuẩn hóa của nhóm.  
- Ràng buộc: giảm giá không âm và không vượt tổng tiền; phương thức thanh toán thuộc tập (Tiền mặt, Thẻ, VNPay); điểm không âm; hạng thuộc ba mức và khớp ngưỡng chi tiêu; chỉ đổi voucher khi đủ điểm; tồn kho không âm.

Mỹ \- Phân hệ Chi nhánh, Nhân sự, Báo cáo:

- Chuyển đổi các bảng: CHI\_NHANH, DICH\_VU\_CHI\_NHANH, NHAN\_SU, CHUC\_VU, LICH\_SU\_DIEU\_CHUYEN, THIET\_BI, CHINH\_SACH\_HOA\_HONG.  
- Lịch sử điều chuyển: khóa gồm (nhân sự, ngày bắt đầu); ngày kết thúc để trống nghĩa là đang công tác. Chốt quy ước khoảng thời gian (đóng hoặc mở ở đầu mút) để truy vấn "tại thời điểm tập, PT thuộc chi nhánh nào" không nhập nhằng.  
- Ràng buộc: ngày kết thúc không nhỏ hơn ngày bắt đầu; các khoảng thời gian của cùng một nhân sự không chồng lấn (SQL Server không có exclusion constraint, ghi rõ xử lý bằng trigger hoặc stored procedure); mỗi nhân sự có đúng một bản ghi đang mở; chi nhánh hiện tại của nhân sự khớp bản ghi đang mở (nếu giữ cột này là dư thừa có chủ đích, ghi vào nhật ký phi chuẩn hóa).  
- Bảng tổng hợp phục vụ Bài toán 3 (doanh thu theo ngày và chi nhánh; lượt check-in theo khung giờ và chi nhánh): trình bày như thiết kế phi chuẩn hóa có chủ đích, nêu nguồn dữ liệu, độ chi tiết và cách cập nhật dự kiến. Chi tiết kỹ thuật để Giai đoạn 2\.  
- Phối hợp Huy về thiết bị cổng trong THIET\_BI.

Toàn nhóm:

- Hợp nhất từ điển dữ liệu: một file thống nhất, mỗi dòng gồm bảng, cột, kiểu, cho phép rỗng hay không, khóa, giá trị mặc định, ràng buộc, mô tả, người phụ trách.  
- Lập bảng khóa ngoại liên phân hệ: mọi khóa ngoại đi qua ranh giới giữa các phân hệ, kèm người phụ trách hai phía. Đây là công cụ kiểm tra chính của cross-review.  
- Lập ma trận truy vấn x bảng cho 8 kịch bản: với mỗi kịch bản liệt kê các truy vấn chính, bảng đọc, bảng ghi, tần suất (lấy từ Bảng giả định chung), thời gian phản hồi mục tiêu.  
- Cập nhật nhật ký AI hằng ngày.

### 9.4. Cross-review Tuần 3

- Cặp 1 (Huy và Vỹ): khớp nối gói tập, buổi PT còn lại, check-in và lịch hẹn; khóa ngoại tới HOI\_VIEN, NHAN\_SU, CHI\_NHANH; thống nhất CA\_DAY giữa lịch PT và lịch Spa.  
- Cặp 2 (Quyên và Mỹ): hóa đơn có đủ cột phục vụ báo cáo doanh thu theo chi nhánh và nhân viên lập; hoa hồng PT truy xuất được từ lịch hẹn, lịch sử điều chuyển và chính sách hoa hồng.  
- Vòng chéo giữa hai cặp về phi chuẩn hóa: Huy đọc Quyên, Vỹ đọc Mỹ, Quyên đọc Huy, Mỹ đọc Vỹ.  
- Nhận xét ghi trên task Jira, phân loại: lỗi ngữ nghĩa, thiếu ràng buộc, sai dạng chuẩn, không khớp tên hoặc kiểu dữ liệu.

### 9.5. Tiêu chí hoàn thành (Definition of Done) cuối Tuần 3

- Mọi thực thể và mối quan hệ trong ERD có bảng tương ứng trong lược đồ; không có bảng "mồ côi".  
- Mọi bảng có hồ sơ phụ thuộc hàm, khóa ứng viên và kết luận dạng chuẩn.  
- Mọi quyết định phi chuẩn hóa có đủ: nội dung, lý do gắn Bài toán, chi phí duy trì nhất quán, hướng xử lý ở Giai đoạn 2\.  
- Mọi khóa ngoại liên phân hệ được cả hai bên xác nhận trên Jira.  
- Từ điển dữ liệu không còn sai khác kiểu dữ liệu giữa các bảng cùng một khái niệm.  
- Mỗi người có ít nhất một task đã được người khác review và đóng trên Jira.  
- Lược đồ logic được đóng băng.

---

## 10\. KẾ HOẠCH TUẦN 4: ĐÓNG GÓI BÁO CÁO VÀ KIỂM ĐỊNH CHẤT LƯỢNG (30/10/2026 \- 05/11/2026)

### 10.1. Mục tiêu và nguyên tắc

- Mục tiêu: hoàn thiện báo cáo Giai đoạn 1 và nộp lên Moodle trước hạn nội bộ (tối 04/11/2026)  
- Tuần này không thiết kế thêm. Mọi thay đổi ERD hoặc lược đồ chỉ chấp nhận khi sửa một lỗi sai, có task Jira ghi lý do.  
- Nguyên tắc tác giả (mục 1.2): mỗi người viết phần phân hệ của mình trong mọi chương; chủ biên chỉ ghép và thống nhất văn phong.

### 10.2. Cấu trúc báo cáo

- Trang bìa: thông tin cá nhân (họ tên, mã số) và thông tin nhóm.  
- Chương 1: Đặc tả yêu cầu: phạm vi và các quyết định đã chốt, Bảng giả định chung, danh mục chức năng theo vai trò, bảng tần suất giao dịch, bảng độ phủ yêu cầu của đề, 8 kịch bản theo khung đặc tả 8 mục.  
- Chương 2: Thiết kế mức quan niệm: ERD tổng thể và theo phân hệ, từ điển thực thể, danh mục quan hệ và bản số hai chiều, ràng buộc ngữ nghĩa.  
- Chương 3: Thiết kế mức logic: lược đồ quan hệ, từ điển dữ liệu, phụ thuộc hàm và chứng minh chuẩn hóa, nhật ký phi chuẩn hóa, danh mục ràng buộc, ma trận truy vấn x bảng.  
- Chương 4: Định hướng giải pháp mức vật lý cho 5 bài toán (ngắn gọn: nêu hướng, không cam kết chi tiết để tránh mâu thuẫn với Giai đoạn 2).  
- Chương 5: Đánh giá cá nhân và đánh giá nhóm, bảng đóng góp từng thành viên dựa trên Jira.  
- Phụ lục A: Nhật ký sử dụng AI theo cấu trúc 4 cột.  
- Phụ lục B: Minh chứng Jira (ảnh chụp board, lịch sử task, review).

### 10.3. Phân công

- Huy: chủ biên Chương 1; tổng hợp Phụ lục B (Jira); lo trang bìa và thông tin nhóm.  
- Vỹ: chủ biên Chương 2; phụ trách ghép toàn bộ file md và xuất PDF (kiểm tra ảnh, mục lục, phân trang).  
- Quyên: chủ biên Chương 3; tổng hợp Phụ lục A (mỗi người đã ghi nhật ký liên tục, Quyên rà soát đủ 4 cột và thống nhất cách trình bày).  
- Mỹ: chủ biên Chương 4 và Chương 5 (Chương 5 thu thập tự đánh giá của từng người, không viết thay).  
- Toàn nhóm: mỗi người tự viết phần phân hệ mình trong Chương 1, 2, 3 dựa trên sản phẩm các tuần trước; chủ biên chỉ hợp nhất.

### 10.4. Cross-review toàn bộ báo cáo

Phân công đọc: Huy đọc Chương 2, Vỹ đọc Chương 3, Quyên đọc Chương 4 và 5, Mỹ đọc Chương 1\. Mỗi người chạy danh sách kiểm tra dưới đây và ghi kết quả vào task Jira.

Danh sách kiểm tra nhất quán:

- Mọi thực thể trong Chương 2 có bảng tương ứng trong Chương 3, và ngược lại.  
- Mọi thuộc tính trong từ điển thực thể khớp với từ điển dữ liệu (tên, kiểu).  
- Mọi khóa ngoại trong lược đồ có quan hệ tương ứng trên ERD.  
- Mỗi kịch bản trong Chương 1 truy vết được: chức năng nào, bảng nào, tần suất bao nhiêu.  
- Mỗi bài toán trong 5 bài toán có đủ: mô tả vấn đề, quyết định mức quan niệm hoặc logic, định hướng cho Giai đoạn 2\.  
- Mọi con số tần suất khớp Bảng giả định chung.  
- Bảng độ phủ (11 yêu cầu của đề và các chức năng mở rộng ưu tiên cao ở mục 5.5) không còn dòng trống.  
- Quy ước đặt tên, ký hiệu và tên công cụ (Jira) thống nhất toàn báo cáo; không còn nhắc công cụ khác.  
- Hình ERD đủ nét, đọc được khi in; mục lục và số trang đúng.  
- Nhật ký AI đủ 4 cột; cột "Đánh giá và Điều chỉnh" nêu được kiến thức CSDL cụ thể.  
- Có đủ thông tin cá nhân, thông tin nhóm, đánh giá cá nhân và đánh giá nhóm.

### 10.5. Tiêu chí hoàn thành cuối Tuần 4

- PDF xuất từ file md hiển thị đúng toàn bộ hình và bảng.  
- Danh sách kiểm tra nhất quán không còn mục chưa đạt.  
- Mọi thành viên có minh chứng đóng góp ở cả bốn mảng (quan niệm, logic, chuẩn hóa, báo cáo) trên Jira.  
- Báo cáo được nộp lên Moodle trước hạn nội bộ, có ảnh chụp xác nhận đã nộp.

### 10.6. Phương án khi bị trễ (thứ tự cắt giảm)

- Giữ tuyệt đối: 5 bài toán bắt buộc, ERD, lược đồ logic, chuẩn hóa, bảng tần suất, nhật ký AI, đánh giá cá nhân và nhóm, minh chứng đóng góp của từng người.  
- Cắt đầu tiên: độ sâu mô tả của KB7 và KB8 (chỉ giữ khung đặc tả 8 mục và bảng tần suất).  
- Cắt tiếp theo: Chương 4 rút còn một trang tóm tắt định hướng.

---

## 11\. DANH MỤC CÔNG CỤ SỬ DỤNG

- Quản lý tiến độ nhóm (bắt buộc theo đề): Jira (board phân công và ghi nhận log đóng góp).  
- Thiết kế mô hình dữ liệu: Draw.io, dbdiagram.io.  
- Soạn thảo và cộng tác: file md xuất ra PDF, lưu trong kho dùng chung (ví dụ Git).  
- Hệ quản trị CSDL cho Giai đoạn 2: Microsoft SQL Server.

---

## 12\. ĐIỂM DỪNG HIỆN TẠI VÀ HƯỚNG TIẾP TỤC (RESUME CONTEXT)

- Trạng thái hiện tại: đã chốt phương pháp luận, chiến lược 8 kịch bản, khung đặc tả 8 mục, các quyết định phạm vi (mục 2\) và kế hoạch chi tiết cho Tuần 1 đến Tuần 4\.  
- Việc làm ngay: thiết lập Jira, soạn Bảng giả định chung, giao task Tuần 1 cho 4 thành viên.