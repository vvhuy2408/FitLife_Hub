# **Đặc Tả Quy Trình Nghiệp Vụ Hệ Thống Quản Lý Chuỗi Phòng Tập \- FitLife Hub**

## Mục lục

- [1\. Tổng quan](#1-tổng-quan)  
  - [1.1 Phạm vi và các quyết định](#11-phạm-vi-và-các-quyết-định-đã-chốt)  
  - [1.2 Sơ đồ nghiệp vụ tổng quan](#12-sơ-đồ-nghiệp-vụ-tổng-quan)  
  - [1.3 Bảng phân chia kịch bản](#13-bảng-phân-công-8-kịch-bản)  
  - [1.4 Tham số cốt lõi của Bảng giả định chung](#14-tham-số-cốt-lõi-của-bảng-giả-định-chung)  
  - [1.5 Mô tả quy trình và chính sách nền theo phân hệ](#15-mô-tả-quy-trình-và-chính-sách-nền-theo-phân-hệ)  
- [2\. Đặc tả nghiệp vụ trọng điểm](#2-đặc-tả-nghiệp-vụ-trọng-điểm-8-kịch-bản)  
  - [Kịch Bản 1: Check-in bằng mã QR tại cổng giờ cao điểm](#kb1-check-in-bằng-mã-qr-tại-cổng-giờ-cao-điểm)  
  - [Kịch Bản 2: Đặt lịch hẹn PT 1-1 và chống xung đột lịch (Overbooking)](#kb2-đặt-lịch-hẹn-pt-1-1-và-chống-xung-đột-lịch-overbooking)  
  - [Kịch Bản 3: Thanh toán hóa đơn, cập nhật điểm Loyalty và xét hạng hội viên](#kb3-thanh-toán-hóa-đơn-cập-nhật-điểm-loyalty-và-xét-hạng-hội-viên)  
  - [Kịch Bản 4: Điều chuyển PT giữa chi nhánh và tính hoa hồng theo mốc thời gian](#kb4-điều-chuyển-pt-giữa-chi-nhánh-và-tính-hoa-hồng-theo-mốc-thời-gian)  
  - [Kịch Bản 5: Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh](#kb5-báo-cáo-tỷ-lệ-lấp-đầy-theo-khung-giờ-và-doanh-thu-chi-nhánh)  
  - [Kịch Bản 6: PT tra cứu lịch dạy, xác nhận hoàn thành buổi tập và cập nhật tiến độ học viên](#kb6-pt-tra-cứu-lịch-dạy-xác-nhận-hoàn-thành-buổi-tập-và-cập-nhật-tiến-độ-học-viên)  
  - [Kịch Bản 7: Hội viên tra cứu lịch sử tập luyện, đánh giá PT và kiểm tra số buổi còn lại](#kb7-hội-viên-tra-cứu-lịch-sử-tập-luyện-đánh-giá-pt-và-kiểm-tra-số-buổi-còn-lại)  
  - [Kịch Bản 8: Báo cáo so sánh doanh thu 12 chi nhánh và gói dịch vụ doanh thu cao nhất 6 tháng](#kb8-báo-cáo-so-sánh-doanh-thu-12-chi-nhánh-và-gói-dịch-vụ-doanh-thu-cao-nhất-6-tháng)  
- [3\. Đặc tả chức năng mở rộng](#3-đặc-tả-chức-năng-mở-rộng-bản-rút-gọn)  
  - [3.0 Bảng chức năng mở rộng](#30-bảng-phân-công-chức-năng-mở-rộng)  
  - [Chức Năng 01: Đăng ký hội viên mới và cấp thẻ, mã QR](#cn01-đăng-ký-hội-viên-mới-và-cấp-thẻ-mã-qr)  
  - [Chức Năng 02: Bán và gia hạn gói dịch vụ tại quầy, gồm vé Spa lẻ](#cn02-bán-và-gia-hạn-gói-dịch-vụ-tại-quầy-gồm-vé-spa-lẻ)  
  - [Chức Năng 03: Hội viên gia hạn gói trực tuyến](#cn03-hội-viên-gia-hạn-gói-trực-tuyến)  
  - [Chức Năng 04: Danh sách hội viên check-in trong ngày theo khung giờ](#cn04-danh-sách-hội-viên-check-in-trong-ngày-theo-khung-giờ)  
  - [Chức Năng 05: Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại](#cn05-thống-kê-hội-viên-sắp-hết-hạn-hoặc-lâu-ngày-chưa-quay-lại)  
  - [Chức Năng 06: Đặt và hủy lịch hẹn Spa](#cn06-đặt-và-hủy-lịch-hẹn-spa)  
  - [Chức Năng 07: Lễ tân tra cứu nhanh tình trạng gói của hội viên tại quầy](#cn07-lễ-tân-tra-cứu-nhanh-tình-trạng-gói-của-hội-viên-tại-quầy)  
  - [Chức Năng 08: Quản lý xem hiệu suất làm việc của HLV](#cn08-quản-lý-xem-hiệu-suất-làm-việc-của-hlv)  
  - [Chức Năng 09: PT xem hiệu suất cá nhân và hoa hồng tạm tính theo tháng](#cn09-pt-xem-hiệu-suất-cá-nhân-và-hoa-hồng-tạm-tính-theo-tháng)  
  - [Chức Năng 10: PT xem danh sách học viên đang phụ trách và số buổi còn lại](#cn10-pt-xem-danh-sách-học-viên-đang-phụ-trách-và-số-buổi-còn-lại)  
  - [Chức Năng 11: Lập hóa đơn bán lẻ và tra cứu tồn kho](#cn11-lập-hóa-đơn-bán-lẻ-và-tra-cứu-tồn-kho)  
  - [Chức Năng 12: Hội viên tra cứu điểm Loyalty, hạng và lịch sử chi tiêu](#cn12-hội-viên-tra-cứu-điểm-loyalty-hạng-và-lịch-sử-chi-tiêu)  
  - [Chức Năng 13: Hội viên đổi điểm lấy voucher](#cn13-hội-viên-đổi-điểm-lấy-voucher)  
  - [Chức Năng 14: Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh](#cn14-thống-kê-gói-và-sản-phẩm-bán-chạy-nhất-tại-chi-nhánh)  
  - [Chức Năng 15: Báo cáo tồn kho thực phẩm bổ sung và phụ kiện](#cn15-báo-cáo-tồn-kho-thực-phẩm-bổ-sung-và-phụ-kiện)  
  - [Chức Năng 16: Thống kê tỷ lệ phân bổ hạng hội viên](#cn16-thống-kê-tỷ-lệ-phân-bổ-hạng-hội-viên)  
  - [Chức Năng 17: Nhập kho và điều chỉnh tồn kho](#cn17-nhập-kho-và-điều-chỉnh-tồn-kho)  
  - [Chức Năng 18: Danh sách nhân sự chi nhánh và lịch sử điều chuyển](#cn18-danh-sách-nhân-sự-chi-nhánh-và-lịch-sử-điều-chuyển)  
  - [Chức Năng 19: Danh sách thiết bị phòng tập và tình trạng](#cn19-danh-sách-thiết-bị-phòng-tập-và-tình-trạng)  
- [Phụ lục A: Quy ước và danh sách chuẩn](#phụ-lục-a-quy-ước-và-danh-sách-chuẩn)  
- [Phụ lục B: Hướng dẫn điền](#phụ-lục-b-hướng-dẫn-điền)

---

## 1\. Tổng quan

*Tác giả: Huy | Người review: Vỹ, Quyên, Mỹ*

### 1.1 Phạm vi và các quyết định

* Hệ thống quản lý chuỗi phòng tập FitLife Hub: 12 chi nhánh, đa dịch vụ (Gym, Yoga, GroupX, PT 1-1, Spa/Sauna, sản phẩm phụ trợ).  
* Hệ quản trị CSDL cho Giai đoạn 2: Microsoft SQL Server.  
* Hạng hội viên (Silver, Gold, Platinum) tính theo tổng chi tiêu 12 tháng gần nhất (cuộn theo thời gian). Điểm Loyalty: 1 điểm \= 1.000 VNĐ.  
* Spa có lịch hẹn riêng, quản lý theo kỹ thuật viên Spa; vé Spa lẻ là một loại gói và tạo hóa đơn riêng. GroupX là một loại gói, không đặt lịch theo buổi.  
* Vai trò: Hội viên, PT, Lễ tân, Nhân viên bán hàng, Kỹ thuật viên Spa, Quản lý chi nhánh, Giám đốc (Ban giám đốc).

### 1.2 Sơ đồ nghiệp vụ tổng quan

Sơ đồ gồm các tác nhân và 8 kịch bản trọng điểm. Cập nhật khi nhóm thay đổi tác nhân hoặc kịch bản.

flowchart LR

    member(\["Hội viên"\])

    pt(\["PT"\])

    reception(\["Lễ tân"\])

    seller(\["Nhân viên bán hàng"\])

    manager(\["Quản lý chi nhánh"\])

    director(\["Giám đốc"\])

    gate(\["Hệ thống cổng"\])

    KB1(\["KB1: Check-in bằng mã QR tại cổng"\])

    KB2(\["KB2: Đặt lịch hẹn PT, chống Overbooking"\])

    KB3(\["KB3: Thanh toán, điểm Loyalty, xét hạng"\])

    KB4(\["KB4: Điều chuyển PT, tính hoa hồng"\])

    KB5(\["KB5: Báo cáo lấp đầy và doanh thu chi nhánh"\])

    KB6(\["KB6: PT xác nhận buổi tập, cập nhật tiến độ"\])

    KB7(\["KB7: Hội viên tra cứu lịch sử, đánh giá PT"\])

    KB8(\["KB8: Báo cáo doanh thu 12 chi nhánh"\])

    member \--\> KB1

    gate \--\> KB1

    member \--\> KB2

    pt \--\> KB2

    member \--\> KB3

    reception \--\> KB3

    seller \--\> KB3

    director \--\> KB4

    manager \--\> KB4

    pt \--\> KB4

    manager \--\> KB5

    pt \--\> KB6

    member \--\> KB6

    member \--\> KB7

    pt \--\> KB7

    director \--\> KB8

### 1.3 Bảng phân chia kịch bản

| Kịch bản | Tên |
| :---- | :---- |
| Kịch Bản 1 | Check-in bằng mã QR tại cổng giờ cao điểm |
| Kịch Bản 2 | Đặt lịch hẹn PT 1-1 và chống xung đột lịch (Overbooking) |
| Kịch Bản 3 | Thanh toán hóa đơn, cập nhật điểm Loyalty và xét hạng hội viên |
| Kịch Bản 4 | Điều chuyển PT giữa chi nhánh và tính hoa hồng theo mốc thời gian |
| Kịch Bản 5 | Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh |
| Kịch Bản 6 | PT tra cứu lịch dạy, xác nhận hoàn thành buổi tập và cập nhật tiến độ học viên |
| Kịch Bản 7 | Hội viên tra cứu lịch sử tập luyện, đánh giá PT và kiểm tra số buổi còn lại |
| Kịch Bản 8 | Báo cáo so sánh doanh thu 12 chi nhánh và gói dịch vụ doanh thu cao nhất 6 tháng |

### 1.4 Tham số cốt lõi của Bảng giả định chung

Mọi con số tần suất trong đặc tả phải tính từ các tham số dưới đây (nguồn đầy đủ là Bảng giả định chung, mục 3 của kế hoạch). Muốn đổi tham số phải tạo task Jira.

* 12 chi nhánh; 36.000 hội viên hoạt động (khoảng 3.000 mỗi chi nhánh).  
* Mỗi hội viên tập 3,5 buổi mỗi tuần; 65% lượt check-in nằm trong khung 17h-20h.  
* Check-in: 18.000 lượt mỗi ngày; khoảng 11.700 lượt trong 17h-20h (khoảng 1,08 lượt mỗi giây trung bình, 3 đến 5,4 lượt mỗi giây khi tính hệ số đỉnh); khoảng 540.000 dòng log mỗi tháng.  
* Hóa đơn: 980 đến 1.240 mỗi ngày (giá trị tính toán 1.100), gồm đăng ký và gia hạn gói, gói PT, bán lẻ và vé Spa lẻ.  
* PT: 12% hội viên có gói PT (4.320 hội viên), 2,5 buổi mỗi tuần, khoảng 1.540 ca mỗi ngày; 384 PT, mỗi PT 4 ca mỗi ngày.  
* Spa: 180 đến 240 lịch hẹn mỗi ngày; 48 kỹ thuật viên (đề xuất, chờ nhóm xác nhận).  
* Báo cáo: 24 báo cáo đóng ca mỗi ngày, 1 báo cáo toàn chuỗi mỗi ngày (00:00), 5 đến 10 báo cáo nặng đầu tháng, 40 đến 60 truy vấn ad-hoc mỗi ngày.  
* Hệ số đỉnh giả định 3 đến 5 lần; sức chứa mỗi chi nhánh khoảng 600 người; một hội viên ở lại khoảng 1,5 giờ.

### 1.5 Mô tả quy trình và chính sách nền theo phân hệ

*Tác giả: Huy, Vỹ, Quyên, Mỹ (mỗi người viết phần của mình) | Người review: theo cặp cố định*

#### 1.5.1.1 \[Huy\] Danh mục dịch vụ và loại gói

* **Mô tả:** \[Gym, Yoga, GroupX (loại gói, không đặt lịch theo buổi), PT 1-1, Spa/Sauna, vé Spa lẻ; thời hạn và giá của từng loại gói.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** GOI\_DICH\_VU, DANG\_KY\_GOI

#### 1.5.1.2 \[Huy\] Quy trình đăng ký hội viên, cấp thẻ và mã QR, theo dõi thời hạn

* **Mô tả:** \[Luồng tổng quát từ đăng ký đến cấp thẻ, quy định về thời hạn và trạng thái gói.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** HOI\_VIEN, THE\_HOI\_VIEN, DANG\_KY\_GOI

#### 1.5.1.3 \[Huy\] Quản lý thông tin kỹ thuật viên Spa

* **Mô tả:** \[Thông tin kỹ thuật viên (chuyên môn, chi nhánh làm việc); kỹ thuật viên là thực thể con của NHAN\_SU.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** KY\_THUAT\_VIEN, NHAN\_SU

#### 1.5.2.1 \[Vỹ\] Quản lý thông tin HLV

* **Mô tả:** \[Chuyên môn, chứng chỉ, chi nhánh làm việc của HLV; HLV là thực thể con của NHAN\_SU.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** HUAN\_LUYEN\_VIEN, CHUYEN\_MON, NHAN\_SU

#### 1.5.2.2 \[Vỹ\] Quy định đặt, hủy lịch PT và khung giờ ca

* **Mô tả:** \[Khung giờ ca cố định (CA\_DAY), điều kiện hủy trước tối thiểu 2 giờ, số buổi PT khả dụng trong gói.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** CA\_DAY, LICH\_HEN\_PT, DANG\_KY\_GOI

#### 1.5.3.1 \[Quyên\] Quản lý kho hàng bán lẻ theo chi nhánh

* **Mô tả:** Mỗi chi nhánh có một quầy bán lẻ thực phẩm bổ sung và phụ kiện tập luyện (whey protein, nước khoáng, thanh năng lượng, bình nước, thảm yoga). Danh mục sản phẩm dùng chung toàn chuỗi: mỗi sản phẩm có mã SP, tên, một danh mục (DANH\_MUC\_SP) và giá bán. Số lượng tồn kho được quản lý riêng cho từng chi nhánh, theo từng cặp (chi nhánh, sản phẩm). Hàng về chi nhánh được ghi bằng phiếu kho loại Nhập, nhân viên bán hàng lập phiếu kho loại Điều chỉnh phải có ghi lý do. 
* **Quy tắc / chính sách:**  
  * **Danh mục sản phẩm:** Mã SP là duy nhất trên toàn chuỗi. Mỗi sản phẩm thuộc đúng một danh mục, một danh mục gồm nhiều sản phẩm. Sản phẩm ngừng kinh doanh chuyển sang trạng thái ngừng bán và không bị xóa, để hóa đơn cũ vẫn tham chiếu được.  
  * **Giá bán:** Một sản phẩm có một giá bán hiện hành áp dụng chung cho 12 chi nhánh.
  * **Tồn kho theo chi nhánh:** Mỗi cặp (chi nhánh, sản phẩm) có tối đa một dòng tồn kho. Số lượng tồn không âm. Nhân viên bán hàng không bán vượt số lượng tồn của chi nhánh mình.  
  * **Nhập kho:** Phiếu kho loại Nhập làm tăng tồn của đúng chi nhánh lập phiếu. Mỗi phiếu thuộc một chi nhánh, do một nhân viên bán hàng của chi nhánh đó lập, gồm nhiều dòng sản phẩm và không lặp sản phẩm trong cùng một phiếu.
  * **Điều chỉnh tồn:** Phiếu kho loại Điều chỉnh có thể tăng hoặc giảm tồn, bắt buộc ghi lý do (ví dụ kiểm kê lệch, hàng hỏng) và không làm tồn âm. Mỗi phiếu thuộc một chi nhánh và do đúng một nhân viên của chi nhánh đó lập.
* **Thực thể liên quan:** SAN\_PHAM, DANH\_MUC\_SP, TON\_KHO; PHIEU\_KHO, CHI\_TIET\_PHIEU\_KHO, NHAN\_SU, CHI\_NHANH.

#### 1.5.3.2 \[Quyên\] Quy trình xuất hóa đơn và phương thức thanh toán

* **Mô tả:** Hóa đơn ghi mã hóa đơn, ngày lập, nhân viên lập, chi nhánh, hội viên (nếu có), các dòng chi tiết (gói hoặc sản phẩm, số lượng, đơn giá), tổng tiền, voucher và phương thức thanh toán (tiền mặt, thẻ, VNPay). Lễ tân lập hóa đơn có liên quan đến gói hoặc vé Spa lẻ, nhân viên bán hàng lập hóa đơn bán lẻ chỉ bao gồm sản phẩm. Khi hội viên gia hạn gói trên ứng dụng, hóa đơn được hệ thống tự động lập sau khi thanh toán trực tuyến thành công. Hóa đơn có hội viên kích hoạt việc cập nhật điểm và hạng Loyalty.  
* **Quy tắc / chính sách:**  
  * **Người lập và chi nhánh:** Hóa đơn lập tại quầy có ghi nhận đúng một nhân viên lập và một chi nhánh. Hóa đơn trực tuyến không có nhân viên lập, chi nhánh thuộc về chi nhánh nơi hội viên đăng ký.  
  * **Hội viên:** Hóa đơn có liên quan đến gói hoặc vé Spa lẻ bắt buộc gắn hội viên. Hóa đơn bán lẻ có thể không gắn hội viên (khách vãng lai), khi đó không tích điểm.  
  * **Dòng chi tiết:** Các dòng của một hóa đơn cùng loại, hoặc toàn gói hoặc toàn sản phẩm. Vé Spa lẻ có hóa đơn riêng.
  * **Tiền:** Tổng tiền bằng tổng thành tiền các dòng, trước giảm giá khi áp dụng voucher. Giảm giá không âm và không vượt tổng tiền. Số tiền phải trả bằng tổng tiền trừ giảm giá.  
  * **Phương thức thanh toán:** Các phương thức thanh toán hợp lệ là: tiền mặt, thẻ, VNPay. Hóa đơn chỉ được lập khi thanh toán thành công. Thanh toán trực tuyến chỉ dùng thẻ hoặc VNPay.  
* **Thực thể liên quan:** HOA\_DON, CHI\_TIET\_HOA\_DON, HOI\_VIEN, NHAN\_SU, CHI\_NHANH, DOI\_VOUCHER.

#### 1.5.3.3 \[Quyên\] Chính sách Loyalty và quy tắc xét hạng

* **Mô tả:** Mỗi hội viên có một tài khoản Loyalty lưu điểm hiện tại, tổng chi tiêu 12 tháng và hạng hiện tại. Mỗi lần cộng/trừ điểm và mỗi lần đổi hạng đều có lịch sử. 1 điểm tương ứng 1.000 VNĐ. Hạng Silver, Gold, Platinum xét theo tổng chi tiêu 12 tháng gần nhất tính cuộn theo thời gian (không theo năm dương lịch). Điểm tích lũy dùng để đổi voucher ưu đãi.   
* **Quy tắc / chính sách:**  
  * **Tích điểm:** 1 điểm tương ứng 1.000 VNĐ, làm tròn xuống. Hóa đơn không gắn hội viên không tích điểm. Điểm tích lũy dựa trên số tiền thanh toán và không hết hạn. 
  * **Chi tiêu tính hạng:** Tổng số tiền đã chi tiêu của hội viên trong 12 tháng gần nhất tính cuộn theo thời gian.
  * **Ngưỡng hạng:** Silver: tổng chi tiêu từ 0 đến dưới 5.000.000 VNĐ; Gold: từ 5.000.000 đến dưới 15.000.000 VNĐ; Platinum: từ 15.000.000 VNĐ trở lên. Hội viên mới bắt đầu ở hạng Silver với 0 điểm.
  * **Thời điểm xét hạng:** Hạng được xét khi có hóa đơn mới. 
  * **Lịch sử thay đổi hạng:** Mỗi lần hạng thay đổi (lên hoặc xuống) được ghi lịch sử gồm hạng cũ, hạng mới và thời điểm.  
  * **Đổi voucher:** Hội viên chỉ đổi khi điểm hiện tại đủ số điểm của ưu đãi. Đổi thành công thì trừ điểm, tạo một voucher có hạn sử dụng và ghi lịch sử. Mỗi voucher chỉ dùng một lần, cho một hóa đơn của chính hội viên đã đổi, trước hạn sử dụng.
* **Thực thể liên quan:** TAI\_KHOAN\_LOYALTY, HANG\_HOI\_VIEN, LICH\_SU\_TICH\_DIEM, LICH\_SU\_THAY\_DOI\_HANG, UU\_DAI\_VOUCHER, DOI\_VOUCHER, HOA\_DON, HOI\_VIEN.

#### 1.5.4.1 \[Mỹ\] Cơ cấu 12 chi nhánh và phân quyền nhân sự

* **Mô tả:** \[Mã chi nhánh, địa chỉ, điện thoại, giờ mở và đóng cửa, dịch vụ và tiện ích có tại chi nhánh; phân quyền Lễ tân, Nhân viên bán hàng, Kỹ thuật viên Spa, Quản lý, Giám đốc.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** CHI\_NHANH, DICH\_VU\_CHI\_NHANH, NHAN\_SU, CHUC\_VU

#### 1.5.4.2 \[Mỹ\] Chính sách hoa hồng PT

* **Mô tả:** \[Đơn giá hoặc tỷ lệ hoa hồng theo buổi dạy, cách áp dụng theo chi nhánh tại thời điểm tập.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** CHINH\_SACH\_HOA\_HONG

#### 1.5.4.3 \[Mỹ\] Quản lý thiết bị phòng tập

* **Mô tả:** \[Danh mục thiết bị theo chi nhánh, loại thiết bị (gồm thiết bị cổng) và tình trạng.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** THIET\_BI

---

## 2\. Đặc tả nghiệp vụ trọng điểm

### Kịch Bản 1: Check-in bằng mã QR tại cổng giờ cao điểm

*Người phụ trách: Huy | Người review: Vỹ  | Task Jira: \[mã task\]*

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Xác thực hội viên và ghi nhận lượt check-in qua mã QR tại cổng kiểm soát  
* **Mô tả:** Hội viên quét mã QR tại cổng. Hệ thống kiểm tra hiệu lực gói tập, ghi lịch sử vào và mở cổng. Nghiệp vụ phải đáp ứng trên 10.000 lượt trong khung 17h-20h mà mỗi lượt xác thực vẫn dưới 50 ms (Bài toán 1: nghẽn check-in giờ cao điểm).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Hệ thống cổng

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 Thẻ hợp lệ**  
  * Hội viên đã được cấp thẻ hoặc mã QR (có bản ghi trong THE\_HOI\_VIEN).  
* **3.2 Gói tập còn hiệu lực**  
  * Hội viên có ít nhất một đăng ký gói (DANG\_KY\_GOI) còn hiệu lực tại thời điểm quét.  
* **3.3 Thiết bị cổng đã đăng ký**  
  * Thiết bị cổng có trong THIET\_BI và gắn với một chi nhánh.

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR1-01 Đăng ký còn hiệu lực**  
  * Chỉ cho vào khi tồn tại đăng ký gói có ngày hiện tại nằm trong khoảng từ ngày bắt đầu đến ngày hết hạn và đang ở trạng thái hoạt động.  
* **BR1-02 Thẻ bị khóa**  
  * Thẻ ở trạng thái khóa hoặc báo mất thì từ chối.  
* **BR1-03 Ghi lịch sử vào**  
  * Mỗi lượt được cho vào ghi đúng một dòng lịch sử gồm hội viên, chi nhánh, thiết bị cổng và giờ vào.

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. Hội viên quét mã QR; thiết bị cổng gửi mã QR và mã thiết bị đến hệ thống.  
  2. SELECT `THE_HOI_VIEN` theo mã QR: lấy MaHV và trạng thái thẻ.  
  3. Kiểm tra BR1-02: thẻ không bị khóa.  
  4. SELECT `DANG_KY_GOI` theo MaHV: tìm đăng ký còn hiệu lực tại ngày hiện tại (BR1-01).  
  5. SELECT `THIET_BI`: xác định chi nhánh của thiết bị cổng.  
  6. INSERT `LICH_SU_CHECKIN` (MaHV, MaCN, MaThietBi, GioVao) (BR1-03).  
  7. COMMIT. Hệ thống trả kết quả "hợp lệ" cho cổng; cổng mở.  
  8. Nghiệp vụ kết thúc.


* **5.2 Luồng rẽ nhánh (nếu có)**  
    
  * Không có.

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E1-01 | Mã QR không tồn tại hoặc thẻ bị khóa (BR1-02) | Từ chối, không ghi lịch sử, không mở cổng | "Thẻ không hợp lệ" |
| E1-02 | Không có đăng ký còn hiệu lực (BR1-01) | ROLLBACK nếu đã mở giao dịch; từ chối | "Gói tập đã hết hạn" |
| E1-03 | Lỗi khi ghi `LICH_SU_CHECKIN` | ROLLBACK; không mở cổng | "Hệ thống tạm thời gián đoạn, liên hệ lễ tân" |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * `LICH_SU_CHECKIN` có thêm một dòng cho lượt vào.  
* **7.2 Thất bại**  
  * Không bảng nào thay đổi.  
* **7.3 Bảng không được thay đổi**  
  * `THE_HOI_VIEN`, `DANG_KY_GOI`, `THIET_BI` chỉ đọc.

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| THE\_HOI\_VIEN | Đọc | Tra hội viên theo mã QR |
| DANG\_KY\_GOI | Đọc | Kiểm tra hiệu lực gói |
| THIET\_BI | Đọc | Xác định chi nhánh của cổng |
| LICH\_SU\_CHECKIN | Ghi | Ghi lượt vào |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt mỗi ngày | 36.000 hội viên x 3,5 buổi mỗi tuần / 7 (mục 3.2) | 18.000 |
| Số lượt trong 17h-20h | 18.000 x 65% (mục 3.2, 3.4) | khoảng 11.700 |
| Số lượt mỗi giây (trung bình) | 11.700 / 10.800 giây (mục 3.4) | khoảng 1,08 |
| Số lượt mỗi giây (đỉnh) | 1,08 x hệ số đỉnh 3 đến 5 (mục 3.4) | 3 đến 5,4 |

* **8.3 Thời gian phản hồi mục tiêu**  
  * Dưới 50 ms mỗi lượt xác thực.

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOI\_VIEN | MaHV (PK), HoTen |
| THE\_HOI\_VIEN | MaThe (PK), MaQR, MaHV (FK), TrangThai |
| DANG\_KY\_GOI | MaDK (PK), MaHV (FK), MaGoi (FK), NgayBatDau, NgayHetHan, TrangThai |
| LICH\_SU\_CHECKIN | MaCheckIn (PK), MaHV (FK), MaCN (FK), MaThietBi (FK), GioVao, GioRa |
| THIET\_BI | MaThietBi (PK), MaCN (FK), Loai |

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC1-01 Check-in cần đăng ký còn hiệu lực** (từ BR1-01)  
  * **Loại:** Liên quan hệ  
  * **Nội dung:** Một dòng `LICH_SU_CHECKIN` chỉ được tạo khi hội viên có đăng ký còn hiệu lực tại GioVao.  
  * **Cách xử lý dự kiến:** Stored procedure.  
* **RC1-02 Giờ ra không nhỏ hơn giờ vào**  
  * **Loại:** Liên thuộc tính  
  * **Nội dung:** Nếu GioRa có giá trị thì GioRa không nhỏ hơn GioVao.  
  * **Cách xử lý dự kiến:** CHECK.  
* **RC1-03 Trạng thái thẻ**  
  * **Loại:** Miền giá trị  
  * **Nội dung:** TrangThai của thẻ thuộc tập giá trị được định nghĩa (ví dụ hoạt động, khóa, báo mất).  
  * **Cách xử lý dự kiến:** CHECK theo danh sách.

#### 11\. Ghi chú định hướng Giai đoạn 2

* Chỉ mục để tra thẻ theo mã QR và tra đăng ký theo hội viên và ngày hết hạn.  
* Cân nhắc phân vùng `LICH_SU_CHECKIN` theo tháng.  
* Kịch bản đo cần mô phỏng tải dồn (nhiều phiên quét cùng lúc), không chỉ tải trung bình.  
* Chỉ số đo: số trang đọc (logical reads) và thời gian mỗi lượt xác thực.

---

### Kịch Bản 2: Đặt lịch hẹn PT 1-1 và chống xung đột lịch (Overbooking)

*Người phụ trách: Vỹ | Người review: Huy  | Task Jira: \[mã task\]*

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Đặt lịch hẹn PT 1-1 và chống xung đột lịch (Overbooking)  
* **Mô tả:** Hội viên chọn PT và khung giờ. Hệ thống kiểm tra lịch trống của PT, số buổi PT còn lại trong gói và khóa ca dạy để chống Overbooking khi nhiều hội viên cùng đặt một PT trong một ca (Bài toán 2).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** PT (người được đặt lịch)

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 \[Tên điều kiện\]**  
  * \[Điều kiện dữ liệu phải đúng trước khi bắt đầu, viết sao cho kiểm tra được\]  
* **3.2 \[Tên điều kiện\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Hội viên có đăng ký gói PT còn hiệu lực và còn buổi PT; PT thuộc chi nhánh được chọn tại ngày tập.*

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR2-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc, nêu rõ ngưỡng, điều kiện, ngoại lệ nếu có\]  
* **BR2-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Hủy lịch trước tối thiểu 2 giờ; một PT trong một ngày và một ca (CA\_DAY) chỉ có tối đa một lịch hẹn chưa hủy; số buổi PT còn lại không âm; ca tập là khung giờ cố định.*

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. \[Tác nhân thực hiện hành động hoặc hệ thống nhận yêu cầu.\]  
  2. \[SELECT `[BANG]`: điều kiện lọc, các cột lấy ra.\]  
  3. \[Kiểm tra quy tắc BR2-xx.\]  
  4. \[INSERT / UPDATE `[BANG]`: các cột được ghi.\]  
  5. \[COMMIT. Hệ thống trả kết quả cho tác nhân.\]  
  6. \[Nghiệp vụ kết thúc.\]


* **5.2 Luồng rẽ nhánh (nếu có)**  
    
  * **5.2.1 \[Tên nhánh\]**  
    * **\[Số bước\]. \[Điều kiện rẽ nhánh tại bước đó\]**  
      * \[Số bước\].1 \[...\]  
      * \[Số bước\].2 \[Luồng quay lại bước X của luồng chính hoặc kết thúc.\]

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E2-01 | \[Mô tả, trích BR2-xx\] | \[ROLLBACK / Từ chối, không ghi dữ liệu\] | \[Nội dung thông báo\] |
| E2-02 | \[...\] | \[...\] | \[...\] |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * \[Trạng thái các bảng sau khi COMMIT: bảng nào thêm dòng, bảng nào được cập nhật cột nào\]  
* **7.2 Thất bại**  
  * \[Không bảng nào thay đổi / các bảng nào vẫn giữ nguyên\]  
* **7.3 Bảng không được thay đổi**  
  * \[Danh sách bảng chỉ đọc trong nghiệp vụ này\]

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| \[BANG\_1\] | \[Đọc\] | \[...\] |
| \[BANG\_2\] | \[Ghi\] | \[...\] |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lịch hẹn thành công mỗi ngày | 4.320 hội viên có gói PT x 2,5 buổi mỗi tuần / 7 (mục 3.2) | khoảng 1.540 |
| Số lượt hủy mỗi ngày | 10% x 1.540 (mục 3.3) | khoảng 150 |
| \[Số lần trong giờ cao điểm\] | \[công thức\] | \[số\] |

* **8.3 Thời gian phản hồi mục tiêu**  
  * \[Ví dụ: dưới 50 ms mỗi lượt xác thực\]

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOI\_VIEN | \[MaXX (PK), ...\] |
| DANG\_KY\_GOI | \[MaXX (PK), ...\] |
| HUAN\_LUYEN\_VIEN | \[MaXX (PK), ...\] |
| CA\_DAY | \[MaXX (PK), ...\] |
| LICH\_HEN\_PT | \[MaXX (PK), ...\] |
| CHI\_NHANH | \[MaXX (PK), ...\] |

*Các thực thể trên là gợi ý từ kế hoạch; thêm hoặc bớt theo thực tế. Thực thể dùng chung chỉ tham chiếu, không tự thêm thuộc tính (mục 6.2 của kế hoạch).*

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC2-01 \[Tên ràng buộc\]** (từ BR2-xx)  
  * **Loại:** \[Miền giá trị / Khóa và liên bộ / Tham chiếu / Liên thuộc tính / Liên quan hệ\]  
  * **Nội dung:** \[...\]  
  * **Cách xử lý dự kiến:** \[Khai báo (CHECK, UNIQUE, FK) / Trigger / Stored procedure\]  
* **RC2-02 \[Tên ràng buộc\]**  
  * \[...\]

#### 11\. Ghi chú định hướng Giai đoạn 2

* \[Chỉ ghi hướng giải quyết, chưa cam kết kỹ thuật cụ thể.\]  
* \[Chỉ số sẽ đo: ví dụ số trang đọc, thời gian xử lý mỗi giao dịch.\]

*Gợi ý (đề xuất, nhóm xác nhận): Bài toán 2: chỉ mục duy nhất có điều kiện cùng khóa trong stored procedure và mức cô lập giao dịch; kịch bản đo cần nhiều phiên cùng đặt một PT và một ca.*  
---

### Kịch Bản 3: Thanh toán hóa đơn, cập nhật điểm Loyalty và xét hạng hội viên

*Người phụ trách: Quyên | Người review: Mỹ  | Task Jira: \[mã task\]* 

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Thanh toán hóa đơn, cập nhật điểm Loyalty và xét hạng hội viên  
* **Mô tả:** Hội viên gia hạn gói tại quầy hoặc trực tuyến, hoặc mua sản phẩm tại quầy. Hệ thống in hóa đơn, cập nhật điểm Loyalty và xét hạng mà không làm trễ giao dịch (Bài toán 4).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Lễ tân, Nhân viên bán hàng (lập hóa đơn)

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 Hội viên có tài khoản Loyalty**  
  * Với hóa đơn gắn hội viên, hội viên có đúng một dòng TAI\_KHOAN\_LOYALTY và hạng hiện tại của tài khoản thuộc HANG\_HOI\_VIEN.  
* **3.2 Nhân viên lập hợp lệ**  
  * Với hóa đơn lập tại quầy, nhân viên lập đang làm việc tại chi nhánh lập hóa đơn và có chức vụ Lễ tân hoặc Nhân viên bán hàng.  
* **3.3 Dòng hàng có đơn giá hiện hành**  
  * Mỗi gói trong hóa đơn có trong GOI\_DICH\_VU, mỗi sản phẩm có trong SAN\_PHAM ở trạng thái đang bán và có số lượng tồn lớn hơn 0.
* **3.4 Ngưỡng hạng đã khai báo**  
  * HANG\_HOI\_VIEN có đủ ba hạng Silver, Gold, Platinum, các khoảng chi tiêu liền nhau và không chồng lấn.

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR3-01 Hóa đơn thuộc về hội viên**   
  * Một hội viên có thể có nhiều hóa đơn. Mỗi hóa đơn được lập cho tối đa một hội viên. Hóa đơn có dòng gói hoặc vé Spa lẻ bắt buộc có hội viên, hóa đơn bán lẻ chỉ gồm sản phẩm có thể không có hội viên. 
* **BR3-02 Nhân viên lập hóa đơn**
  * Một nhân viên có thể lập nhiều hóa đơn. Mỗi hóa đơn lập tại quầy do đúng một nhân viên lập, hóa đơn gia hạn trực tuyến không có nhân viên lập. Lễ tân lập hóa đơn gói và vé Spa lẻ, nhân viên bán hàng lập hóa đơn bán lẻ.
* **BR3-03 Chi nhánh lập hóa đơn** 
  * Một chi nhánh có thể có nhiều Hóa đơn. Mỗi hóa đơn thuộc đúng một chi nhánh, nhân viên lập hóa đơn tại quầy phải đang làm việc tại chi nhánh đó vào ngày lập. Hóa đơn trực tuyến thuộc chi nhánh nơi hội viên đăng ký.   
* **BR3-04 Chi tiết hóa đơn**
  * Một Hóa đơn gồm ít nhất một dòng chi tiết. Một gói dịch vụ hoặc một sản phẩm có thể xuất hiện trên nhiều dòng chi tiết. Mỗi dòng chi tiết tham chiếu đúng một gói dịch vụ hoặc đúng một sản phẩm. Giá thay đổi sau này không ảnh hưởng hóa đơn cũ. Hóa đơn vé Spa lẻ, gói và sản phẩm không gộp với nhau.
* **BR3-05 Tổng tiền và giảm giá** 
  * Một hóa đơn có đúng một tổng tiền, bằng tổng của các dòng chi tiết thuộc hóa đơn đó. Giảm giá khi áp dụng voucher của hóa đơn không vượt tổng tiền, số tiền phải trả bằng tổng tiền trừ giảm giá.
* **BR3-06 Phương thức thanh toán** 
  * Một Hóa đơn thanh toán bằng đúng một phương thức trong các phương thức tiền mặt, thẻ hoặc VNPay. Một phương thức có thể được dùng cho nhiều Hóa đơn. Hóa đơn chỉ được lập khi thanh toán thành công, hóa đơn trực tuyến chỉ dùng thẻ hoặc VNPay.  
* **BR3-07 Tài khoản Loyalty của hội viên**
  * Một Hội viên có đúng một tài khoản Loyalty. Mỗi tài khoản Loyalty thuộc đúng một Hội viên.  
* **BR3-08 Quy đổi điểm khi thanh toán**
  * Nếu một hóa đơn gắn hội viên thì tạo ra đúng một dòng lịch sử tích điểm, với số điểm bằng số tiền phải trả chia 1.000, làm tròn xuống. Mỗi dòng lịch sử tích điểm do đúng một hóa đơn tạo ra. Một tài khoản Loyalty có nhiều dòng lịch sử tích điểm, mỗi dòng thuộc đúng một tài khoản.   
* **BR3-09 Ngưỡng hạng và xét hạng**
  * Một hạng có nhiều tài khoản Loyalty. Mỗi tài khoản thuộc đúng một hạng tại một thời điểm, hạng được xét lại mỗi khi lập hóa đơn mới dựa trên tổng tiền đã chi tiêu trong 12 tháng gần nhất của tài khoản: Silver từ 0 đến dưới 5.000.000 VNĐ, Gold từ 5.000.000 đến dưới 15.000.000 VNĐ, Platinum từ 15.000.000 VNĐ trở lên. Mỗi lần tăng/hạ hạng sinh ra bản ghi thay đổi hạng gồm tài khoản, hạng cũ, hạng mới, ngày đổi.
* **BR3-10 Áp dụng voucher trên hóa đơn**
  * Một lượt đổi voucher được dùng cho tối đa một hóa đơn, mỗi hóa đơn dùng tối đa một voucher. Voucher chỉ được dùng trên hóa đơn của hội viên nhận voucher khi còn hạn sử dụng.


#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính** (hóa đơn lập tại quầy, có hội viên)  
    
  1. Lễ tân hoặc Nhân viên bán hàng nhập hội viên, các dòng hàng (gói hoặc sản phẩm, số lượng), voucher (nếu có) và phương thức thanh toán bằng tiền mặt, thẻ hoặc VNPay.  
  2. SELECT `NHAN_SU`, `CHUC_VU`: lấy chi nhánh đang làm việc và chức vụ của nhân viên lập.  
  3. SELECT `GOI_DICH_VU`, `SAN_PHAM`, `TON_KHO`: lấy đơn giá hiện hành của từng dòng hàng.
  4. SELECT `TAI_KHOAN_LOYALTY`, `HANG_HOI_VIEN` theo MaHV: lấy điểm hiện tại, hạng hiện tại.  
  5. SELECT `DOI_VOUCHER`, `UU_DAI_VOUCHER` (nếu có voucher): kiểm tra voucher do chính hội viên của hóa đơn đổi, chưa có hóa đơn nào dùng (MaDoi chưa xuất hiện trong HOA_DON), còn hạn sử dụng.
  6. Tính tổng tiền, giảm giá và số tiền phải trả. Xử lý thanh toán theo phương thức đã chọn, chỉ in hóa đơn khi thanh toán thành công.  
  7. INSERT `HOA_DON` (MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi).  
  8. INSERT `CHI_TIET_HOA_DON`: mỗi dòng gồm MaHD, MaGoi hoặc MaSP, SoLuong, DonGia (đơn giá tại thời điểm bán).  
  9. UPDATE `TON_KHO`: trừ số lượng của các dòng sản phẩm tại chi nhánh lập, không để tồn âm.
  10. Tính điểm bằng số tiền phải trả chia 1.000, làm tròn xuống; INSERT `LICH_SU_TICH_DIEM`, gắn tài khoản của hội viên và hóa đơn vừa lập.
  11. SELECT `HOA_DON`: tính tổng số tiền phải trả của hội viên trong 12 tháng gần nhất tính đến ngày lập, gồm cả hóa đơn vừa lập. UPDATE `TAI_KHOAN_LOYALTY`: cộng điểm vào DiemHienTai và gán TongChiTieu12Thang bằng tổng vừa tính.  
  12. So TongChiTieu12Thang với ngưỡng trong `HANG_HOI_VIEN`; nếu thuộc hạng khác (lên hoặc xuống) thì UPDATE MaHang của `TAI_KHOAN_LOYALTY` và INSERT `LICH_SU_THAY_DOI_HANG` (tài khoản, hạng cũ, hạng mới, ngày đổi).  
  13. COMMIT. Hệ thống in hóa đơn và trả kết quả cho tác nhân. 
  14. Nghiệp vụ kết thúc.


* **5.2 Luồng rẽ nhánh (nếu có)**  
    
  * **5.2.1 Hóa đơn không gắn hội viên (khách vãng lai mua lẻ)**  
    * **4. Tác nhân không chọn hội viên**  
      * 4.1 Chỉ áp dụng khi hóa đơn toàn sản phẩm lẻ, do nhân viên bán hàng lập, không voucher. Bỏ qua bước 4, 5, 10, 11, 12.
  * **5.2.2 Hóa đơn có dòng gói hoặc vé Spa lẻ**  
    * **1. Hóa đơn có ít nhất một dòng gói hoặc vé Spa lẻ**  
      * 1.1 Hóa đơn bắt buộc có hội viên và do lễ tân lập, thiếu hội viên thì chuyển sang E3-03.  
      * 1.2 Hóa đơn trộn gói với sản phẩm, hoặc có vé Spa lẻ gộp với gói hoặc sản phẩm khác thì chuyển sang E3-04
    * **9. Hóa đơn có ít nhất một dòng gói**  
      * 9.1 Trong cùng giao dịch, hệ thống tạo hoặc gia hạn `DANG_KY_GOI` cho hội viên.  
      * 9.2 Luồng quay lại bước 10 của luồng chính.  
  * **5.2.3 Gia hạn trực tuyến**  
    * **1. Hội viên tự thanh toán trên ứng dụng bằng thẻ hoặc VNPay**  
      * 1.1 Không có nhân viên lập nên bỏ bước 2, chi nhánh của hóa đơn là chi nhánh đăng ký của hội viên (SELECT HOI_VIEN).  
      * 1.2 Mỗi lần gia hạn gồm một gói, thanh toán thành công thì tiếp tục từ bước 3, thêm bước 9.1 của mục 5.2.2.

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E3-01 | Nhân viên lập không đúng vai trò hoặc không làm việc tại chi nhánh lập hóa đơn | Từ chối, không ghi dữ liệu | "Nhân viên không được phép lập loại hóa đơn này tại chi nhánh" |
| E3-02 | Dòng chi tiết không hợp lệ: gói hoặc sản phẩm không tồn tại hoặc sản phẩm ngừng bán | Từ chối, không ghi dữ liệu | "Dòng hàng không hợp lệ" |
| E3-03 | Hóa đơn có dòng gói hoặc vé Spa lẻ nhưng không có hội viên | Từ chối, không ghi dữ liệu | "Cần chọn hội viên cho hóa đơn gói hoặc vé Spa" |
| E3-04 | Hóa đơn trộn gói với sản phẩm, hoặc có vé Spa lẻ gộp với gói hoặc sản phẩm khác | Từ chối, không ghi dữ liệu | "Gói, vé Spa lẻ và sản phẩm phải lập hóa đơn riêng" |
| E3-05 | Giảm giá âm, vượt tổng tiền, hoặc khác 0 khi không có voucher | Từ chối, không ghi dữ liệu | "Giảm giá không hợp lệ" |
| E3-06 | Voucher không thuộc hội viên của hóa đơn, đã được dùng cho hóa đơn khác hoặc đã hết hạn sử dụng | Từ chối, không ghi dữ liệu | "Voucher không hợp lệ, đã được sử dụng hoặc đã hết hạn" |
| E3-07 | Sản phẩm vượt số lượng tồn kho của chi nhánh | ROLLBACK | "Sản phẩm không đủ tồn kho tại chi nhánh" |
| E3-08 | Hội viên chưa có tài khoản Loyalty | Từ chối, không ghi dữ liệu | "Không tìm thấy tài khoản Loyalty của hội viên" |
| E3-09 | Lỗi khi ghi điểm hoặc cập nhật hạng | ROLLBACK toàn bộ giao dịch, không tạo hóa đơn | "Hệ thống tạm thời gián đoạn, vui lòng thử lại" |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * `HOA_DON` có thêm một dòng; `CHI_TIET_HOA_DON` có thêm một dòng cho mỗi dòng hàng.  
  * `TON_KHO` giảm số lượng tồn của các sản phẩm đã bán tại chi nhánh lập.  
  * Với hóa đơn gắn hội viên: `LICH_SU_TICH_DIEM` có thêm một dòng, `TAI_KHOAN_LOYALTY` tăng DiemHienTai và có TongChiTieu12Thang mới, nếu đổi hạng (lên hoặc xuống) thì MaHang được cập nhật và `LICH_SU_THAY_DOI_HANG` có thêm một dòng.  
  * `DANG_KY_GOI` được sửa đổi hoặc có thêm dòng mới khi có hội viên gia hạn hoặc đăng ký gói mới.
* **7.2 Thất bại**  
  * Không bảng nào thay đổi (ROLLBACK).  
* **7.3 Bảng không được thay đổi**  
  * `GOI_DICH_VU`, `SAN_PHAM`, `UU_DAI_VOUCHER`, `HANG_HOI_VIEN`, `HOI_VIEN`, `NHAN_SU`, `CHUC_VU`, `CHI_NHANH` chỉ đọc.

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOA\_DON | Đọc, Ghi | Lập hóa đơn; đọc hóa đơn 12 tháng gần nhất của hội viên để tính tổng chi tiêu |
| CHI\_TIET\_HOA\_DON | Ghi | Ghi từng dòng gói hoặc sản phẩm với đơn giá tại thời điểm bán |
| TON\_KHO | Đọc, Ghi | Kiểm tra tồn và trừ tồn các dòng sản phẩm |
| GOI\_DICH\_VU | Đọc | Lấy đơn giá gói |
| SAN\_PHAM | Đọc | Lấy đơn giá và trạng thái sản phẩm |
| NHAN\_SU | Đọc | Xác định nhân viên lập và chi nhánh làm việc |
| CHUC\_VU | Đọc | Kiểm tra vai trò lập hóa đơn (Lễ tân, Nhân viên bán hàng) |
| CHI\_NHANH | Đọc | Xác định chi nhánh của hóa đơn |
| HOI\_VIEN | Đọc | Xác định hội viên; lấy chi nhánh đăng ký cho hóa đơn trực tuyến |
| TAI\_KHOAN\_LOYALTY | Đọc, Ghi | Lấy và cập nhật điểm, tổng chi tiêu 12 tháng, hạng |
| HANG\_HOI\_VIEN | Đọc | Đối chiếu ngưỡng hạng |
| LICH\_SU\_TICH\_DIEM | Ghi | Ghi dòng tích điểm |
| LICH\_SU\_THAY\_DOI\_HANG | Ghi | Ghi vết khi tăng hoặc hạ hạng |
| DOI\_VOUCHER | Đọc | Kiểm tra voucher của hội viên |
| UU\_DAI\_VOUCHER | Đọc | Lấy giá trị ưu đãi của voucher |
| DANG\_KY\_GOI | Ghi | Gia hạn hoặc tạo gói đăng ký mới |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số hóa đơn mỗi ngày | 980 đến 1.240, giá trị tính toán 1.100 | 1.100 |
| Số hóa đơn trong 17h-20h | 1.100 x 65% | khoảng 715 (640 đến 810) |
| Số hóa đơn mỗi giờ mỗi chi nhánh (giờ cao điểm) | 715 / 3 giờ / 12 chi nhánh | khoảng 20 |
| Số lần cập nhật điểm và hạng mỗi ngày | 1.100 x 90% đến 95% hóa đơn có hội viên | khoảng 990 đến 1.045 |
| Số hóa đơn của một hội viên trong 12 tháng | 990 đến 1.045 x 365 / 36.000 hội viên | khoảng 10 đến 11 |

* **8.3 Thời gian phản hồi mục tiêu**  
  * Toàn bộ giao dịch in hóa đơn dưới 200 ms, riêng phần cập nhật điểm và hạng dưới 50 ms.

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOA\_DON | MaHD (PK), NgayLap, MaHV (FK, rỗng được), MaNV (FK, rỗng khi trực tuyến), MaCN (FK), KenhBan, PhuongThucTT, TongTien, GiamGia, MaDoi (FK, rỗng được, duy nhất khi khác rỗng) |
| CHI\_TIET\_HOA\_DON | MaCTHD (PK), MaHD (FK), MaGoi (FK, rỗng được), MaSP (FK, rỗng được), SoLuong, DonGia |
| TAI\_KHOAN\_LOYALTY | MaTK (PK), MaHV (FK, duy nhất), MaHang (FK), DiemHienTai, TongChiTieu12Thang |
| HANG\_HOI\_VIEN | MaHang (PK), TenHang, ChiTieuTu, ChiTieuDen |
| LICH\_SU\_TICH\_DIEM | MaLSTD (PK), MaTK (FK), LoaiBienDong, SoDiem, MaHD (FK, rỗng được), MaDoi (FK, rỗng được), ThoiGian |
| LICH\_SU\_THAY\_DOI\_HANG | MaLSH (PK), MaTK (FK), MaHangCu (FK), MaHangMoi (FK), NgayDoiHang, MaHD (FK, hóa đơn làm đổi hạng) |
| DOI\_VOUCHER | MaDoi (PK), MaHV (FK), MaUuDai (FK), NgayDoi, HanSuDung |
| UU\_DAI\_VOUCHER | MaUuDai (PK), TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai |
| HOI\_VIEN | MaHV (PK), HoTen, MaCN (FK, chi nhánh đăng ký) |
| NHAN\_SU | MaNV (PK), HoTen, MaCV (FK) |
| CHUC\_VU | MaCV (PK), TenCV |
| CHI\_NHANH | MaCN (PK), TenCN |
| GOI\_DICH\_VU | MaGoi (PK), TenGoi, GiaTien, LoaiGoi |
| SAN\_PHAM | MaSP (PK), TenSP, MaDM (FK), GiaBan |
| TON\_KHO | MaCN (PK, FK), MaSP (PK, FK), SoLuongTon |
| DANG\_KY\_GOI | MaDK (PK), MaHV (FK), MaGoi (FK), NgayBatDau, NgayHetHan, TrangThai |


#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC3-01 Ràng buộc thông tin khởi tạo hóa đơn** 
  * **Loại:** Liên quan hệ  
  * **Nội dung:** Hóa đơn gói hoặc vé Spa lẻ phải có MaHV. MaNV rỗng khi và chỉ khi KenhBan là trực tuyến; hóa đơn trực tuyến có MaCN là chi nhánh đăng ký của hội viên. Hóa đơn tại quầy: nhân viên làm việc tại MaCN vào ngày lập và đúng vai trò.  
  * **Cách xử lý dự kiến:** CHECK cho MaNV và KenhBan; stored procedure cho các điều kiện còn lại.  
* **RC3-02 Ràng buộc tính hợp lệ của dòng chi tiết** 
  * **Loại:** Liên thuộc tính, Miền giá trị  
  * **Nội dung:** Mỗi dòng chỉ có MaGoi hoặc MaSP, SoLuong lớn hơn 0, DonGia không âm. Các dòng của một hóa đơn cùng loại (toàn gói hoặc toàn sản phẩm); hóa đơn vé Spa lẻ chỉ gồm vé Spa lẻ.  
  * **Cách xử lý dự kiến:** CHECK cho cột MaGoi, MaSP, SoLuong, DonGia; stored procedure lập hóa đơn cho phần còn lại.  
* **RC3-03 Ràng buộc tính tiền và áp dụng voucher**
  * **Loại:** Liên quan hệ, Liên thuộc tính  
  * **Nội dung:** TongTien bằng tổng SoLuong nhân DonGia của các dòng. GiamGia từ 0 và không vượt quá TongTien, khác 0 chỉ khi có voucher. Voucher đúng hội viên, còn hạn, chưa dùng.  
  * **Cách xử lý dự kiến:** CHECK cho GiamGia, chỉ mục UNIQUE có lọc trên MaDoi của HOA\_DON; stored procedure tính TongTien và kiểm tra voucher.  
* **RC3-04 Ràng buộc phương thức thanh toán theo kênh bán** 
  * **Loại:** Miền giá trị  
  * **Nội dung:** PhuongThucTT thuộc tiền mặt, thẻ, VNPay; hóa đơn trực tuyến chỉ thẻ hoặc VNPay.  
  * **Cách xử lý dự kiến:** CHECK theo PhuongThucTT và KenhBan.  
* **RC3-05 Ràng buộc duy nhất tài khoản Loyalty** 
  * **Loại:** Khóa và liên bộ  
  * **Nội dung:** MaHV trong TAI\_KHOAN\_LOYALTY duy nhất.  
  * **Cách xử lý dự kiến:** UNIQUE, FK; tạo tài khoản khi đăng ký hội viên.  
#### 11\. Ghi chú định hướng Giai đoạn 2

* Bài toán 4: hạng chỉ xét khi có hóa đơn mới, không có tác vụ định kỳ. Mỗi hóa đơn tính lại tổng chi tiêu 12 tháng của riêng hội viên đó bằng SUM trên HOA\_DON theo chỉ mục (MaHV, NgayLap), khoảng 10 đến 11 dòng mỗi hội viên, rồi xét hạng lên hoặc xuống trong cùng giao dịch. Không quét toàn bộ hóa đơn của chuỗi.  
* Đánh giá thêm phương án bảng chi tiêu theo tháng của từng hội viên (hội viên, tháng, tổng chi tiêu): tổng 12 tháng là tổng của tối đa 12 dòng nhỏ; so sánh với phương án SUM trực tiếp. Phương án có lưu thêm dữ liệu là phi chuẩn hóa có kiểm soát, cần ghi vào nhật ký phi chuẩn hóa (chi phí duy trì nhất quán, cách duy trì, tiêu chí đo).  
* Chỉ mục: HOA\_DON theo (MaHV, NgayLap); LICH\_SU\_TICH\_DIEM theo (MaTK, ThoiGian).
* Kịch bản đo: so sánh (A) SUM trên HOA\_DON 12 tháng khi không có và khi có chỉ mục, (B) bảng chi tiêu theo tháng. Dữ liệu mô phỏng khoảng 800.000 hóa đơn trong 24 tháng để có hóa đơn rời khỏi khoảng 12 tháng (kiểm tra hạ hạng).  
* Chỉ số sẽ đo: số trang đọc (SET STATISTICS IO ON) và thời gian xử lý mỗi hóa đơn.  

---

### Kịch Bản 4: Điều chuyển PT giữa chi nhánh và tính hoa hồng theo mốc thời gian

*Người phụ trách: Mỹ | Người review: Quyên  | Task Jira: \[mã task\]* 

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Điều chuyển PT giữa chi nhánh và tính hoa hồng theo mốc thời gian  
* **Mô tả:** Ban quản lý điều chuyển PT giữa các chi nhánh trong tháng. Cuối tháng hệ thống tổng kết số buổi dạy để tính hoa hồng đúng theo chi nhánh PT công tác tại thời điểm tập (Bài toán 5).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Giám đốc  
* **Tác nhân phụ / hệ thống:** Quản lý chi nhánh, PT

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 \[Tên điều kiện\]**  
  * \[Điều kiện dữ liệu phải đúng trước khi bắt đầu, viết sao cho kiểm tra được\]  
* **3.2 \[Tên điều kiện\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): PT có bản ghi lịch sử công tác đang mở; chi nhánh nhận tồn tại.*

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR4-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc, nêu rõ ngưỡng, điều kiện, ngoại lệ nếu có\]  
* **BR4-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Mỗi nhân sự tại một thời điểm có đúng một bản ghi công tác đang mở; các khoảng thời gian công tác của cùng một nhân sự không chồng lấn; hoa hồng tính theo chi nhánh tại thời điểm buổi tập và theo CHINH\_SACH\_HOA\_HONG.*

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. \[Tác nhân thực hiện hành động hoặc hệ thống nhận yêu cầu.\]  
  2. \[SELECT `[BANG]`: điều kiện lọc, các cột lấy ra.\]  
  3. \[Kiểm tra quy tắc BR4-xx.\]  
  4. \[INSERT / UPDATE `[BANG]`: các cột được ghi.\]  
  5. \[COMMIT. Hệ thống trả kết quả cho tác nhân.\]  
  6. \[Nghiệp vụ kết thúc.\]


* **5.2 Luồng rẽ nhánh (nếu có)**  
    
  * **5.2.1 \[Tên nhánh\]**  
    * **\[Số bước\]. \[Điều kiện rẽ nhánh tại bước đó\]**  
      * \[Số bước\].1 \[...\]  
      * \[Số bước\].2 \[Luồng quay lại bước X của luồng chính hoặc kết thúc.\]

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E4-01 | \[Mô tả, trích BR4-xx\] | \[ROLLBACK / Từ chối, không ghi dữ liệu\] | \[Nội dung thông báo\] |
| E4-02 | \[...\] | \[...\] | \[...\] |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * \[Trạng thái các bảng sau khi COMMIT: bảng nào thêm dòng, bảng nào được cập nhật cột nào\]  
* **7.2 Thất bại**  
  * \[Không bảng nào thay đổi / các bảng nào vẫn giữ nguyên\]  
* **7.3 Bảng không được thay đổi**  
  * \[Danh sách bảng chỉ đọc trong nghiệp vụ này\]

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| \[BANG\_1\] | \[Đọc\] | \[...\] |
| \[BANG\_2\] | \[Ghi\] | \[...\] |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt điều chuyển mỗi tháng | 1% đến 2% x 384 PT (mục 3.3) | 4 đến 8 |
| Số buổi dạy cần tính hoa hồng cuối tháng | 1.540 ca mỗi ngày x 30 (mục 3.4) | khoảng 46.200 |
| Số PT cần tính hoa hồng | mục 3.2 | 384 |
| \[Số lần trong giờ cao điểm\] | \[công thức\] | \[số\] |

* **8.3 Thời gian phản hồi mục tiêu**  
  * \[Ví dụ: dưới 50 ms mỗi lượt xác thực\]

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| NHAN\_SU | \[MaXX (PK), ...\] |
| LICH\_SU\_DIEU\_CHUYEN | \[MaXX (PK), ...\] |
| CHI\_NHANH | \[MaXX (PK), ...\] |
| CHINH\_SACH\_HOA\_HONG | \[MaXX (PK), ...\] |
| HUAN\_LUYEN\_VIEN | \[MaXX (PK), ...\] |
| LICH\_HEN\_PT | \[MaXX (PK), ...\] |
| CHI\_TIET\_BUOI\_TAP | \[MaXX (PK), ...\] |

*Các thực thể trên là gợi ý từ kế hoạch; thêm hoặc bớt theo thực tế. Thực thể dùng chung chỉ tham chiếu, không tự thêm thuộc tính (mục 6.2 của kế hoạch).*

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC4-01 \[Tên ràng buộc\]** (từ BR4-xx)  
  * **Loại:** \[Miền giá trị / Khóa và liên bộ / Tham chiếu / Liên thuộc tính / Liên quan hệ\]  
  * **Nội dung:** \[...\]  
  * **Cách xử lý dự kiến:** \[Khai báo (CHECK, UNIQUE, FK) / Trigger / Stored procedure\]  
* **RC4-02 \[Tên ràng buộc\]**  
  * \[...\]

#### 11\. Ghi chú định hướng Giai đoạn 2

* \[Chỉ ghi hướng giải quyết, chưa cam kết kỹ thuật cụ thể.\]  
* \[Chỉ số sẽ đo: ví dụ số trang đọc, thời gian xử lý mỗi giao dịch.\]

*Gợi ý (đề xuất, nhóm xác nhận): Bài toán 5: truy vấn nối khoảng thời gian giữa buổi tập và lịch sử công tác; kiểm chứng trường hợp PT chuyển giữa tháng; chống chồng lấn khoảng thời gian bằng trigger hoặc stored procedure (SQL Server không có exclusion constraint).*

---

### Kịch Bản 5: Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh

*Người phụ trách: Mỹ | Người review: Quyên  | Task Jira: \[mã task\]* 

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh  
* **Mô tả:** Quản lý chi nhánh kết xuất báo cáo tỷ lệ lấp đầy phòng tập theo khung giờ và doanh thu chi nhánh trong tháng trên bảng log lớn (Bài toán 3).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 \[Tên điều kiện\]**  
  * \[Điều kiện dữ liệu phải đúng trước khi bắt đầu, viết sao cho kiểm tra được\]  
* **3.2 \[Tên điều kiện\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Có dữ liệu check-in và hóa đơn của chi nhánh trong kỳ báo cáo; sức chứa chi nhánh đã được khai báo.*

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR5-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc, nêu rõ ngưỡng, điều kiện, ngoại lệ nếu có\]  
* **BR5-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Tỷ lệ lấp đầy bằng số người có mặt cùng lúc chia sức chứa chi nhánh; doanh thu theo ngày, tháng, quý, năm tính từ hóa đơn của chi nhánh.*

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. \[Tác nhân thực hiện hành động hoặc hệ thống nhận yêu cầu.\]  
  2. \[SELECT `[BANG]`: điều kiện lọc, các cột lấy ra.\]  
  3. \[Kiểm tra quy tắc BR5-xx.\]  
  4. \[INSERT / UPDATE `[BANG]`: các cột được ghi.\]  
  5. \[COMMIT. Hệ thống trả kết quả cho tác nhân.\]  
  6. \[Nghiệp vụ kết thúc.\]


* **5.2 Luồng rẽ nhánh (nếu có)**  
    
  * **5.2.1 \[Tên nhánh\]**  
    * **\[Số bước\]. \[Điều kiện rẽ nhánh tại bước đó\]**  
      * \[Số bước\].1 \[...\]  
      * \[Số bước\].2 \[Luồng quay lại bước X của luồng chính hoặc kết thúc.\]

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E5-01 | \[Mô tả, trích BR5-xx\] | \[ROLLBACK / Từ chối, không ghi dữ liệu\] | \[Nội dung thông báo\] |
| E5-02 | \[...\] | \[...\] | \[...\] |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * \[Trạng thái các bảng sau khi COMMIT: bảng nào thêm dòng, bảng nào được cập nhật cột nào\]  
* **7.2 Thất bại**  
  * \[Không bảng nào thay đổi / các bảng nào vẫn giữ nguyên\]  
* **7.3 Bảng không được thay đổi**  
  * \[Danh sách bảng chỉ đọc trong nghiệp vụ này\]

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| \[BANG\_1\] | \[Đọc\] | \[...\] |
| \[BANG\_2\] | \[Ghi\] | \[...\] |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số báo cáo đóng ca mỗi ngày | 2 lần x 12 chi nhánh (mục 3.2) | 24 |
| Số truy vấn ad-hoc mỗi ngày | mục 3.2 | 40 đến 60 |
| Số dòng log phải quét mỗi tháng | 18.000 lượt x 30 (mục 3.4) | khoảng 540.000 |
| Số người có mặt cùng lúc tại cao điểm (mỗi chi nhánh) | 325 lượt mỗi giờ x 1,5 giờ ở lại (mục 3.3, 3.4) | khoảng 490 trên sức chứa 600 |
| \[Số lần trong giờ cao điểm\] | \[công thức\] | \[số\] |

* **8.3 Thời gian phản hồi mục tiêu**  
  * \[Ví dụ: dưới 50 ms mỗi lượt xác thực\]

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| LICH\_SU\_CHECKIN | \[MaXX (PK), ...\] |
| HOA\_DON | \[MaXX (PK), ...\] |
| CHI\_NHANH | \[MaXX (PK), ...\] |

*Các thực thể trên là gợi ý từ kế hoạch; thêm hoặc bớt theo thực tế. Thực thể dùng chung chỉ tham chiếu, không tự thêm thuộc tính (mục 6.2 của kế hoạch).*

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC5-01 \[Tên ràng buộc\]** (từ BR5-xx)  
  * **Loại:** \[Miền giá trị / Khóa và liên bộ / Tham chiếu / Liên thuộc tính / Liên quan hệ\]  
  * **Nội dung:** \[...\]  
  * **Cách xử lý dự kiến:** \[Khai báo (CHECK, UNIQUE, FK) / Trigger / Stored procedure\]  
* **RC5-02 \[Tên ràng buộc\]**  
  * \[...\]

#### 11\. Ghi chú định hướng Giai đoạn 2

* \[Chỉ ghi hướng giải quyết, chưa cam kết kỹ thuật cụ thể.\]  
* \[Chỉ số sẽ đo: ví dụ số trang đọc, thời gian xử lý mỗi giao dịch.\]

*Gợi ý (đề xuất, nhóm xác nhận): Bài toán 3: phân vùng LICH\_SU\_CHECKIN theo tháng; bảng tổng hợp (doanh thu theo ngày và chi nhánh, lượt check-in theo khung giờ và chi nhánh); kiểm tra tranh chấp khóa giữa ghi check-in và đọc báo cáo.*

---

### Kịch Bản 6: PT tra cứu lịch dạy, xác nhận hoàn thành buổi tập và cập nhật tiến độ học viên

*Người phụ trách: Vỹ | Người review: Huy | Task Jira: \[mã task\]*

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** PT tra cứu lịch dạy, xác nhận hoàn thành buổi tập và cập nhật tiến độ học viên  
* **Mô tả:** PT tra cứu lịch dạy trong ngày hoặc tuần, xác nhận hoàn thành buổi tập với học viên và cập nhật ghi chú tiến độ cùng chỉ số thể hình của học viên.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** PT  
* **Tác nhân phụ / hệ thống:** Hội viên (học viên được cập nhật)

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 \[Tên điều kiện\]**  
  * \[Điều kiện dữ liệu phải đúng trước khi bắt đầu, viết sao cho kiểm tra được\]  
* **3.2 \[Tên điều kiện\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): PT có lịch hẹn trong ngày hoặc tuần; buổi tập ở trạng thái Đã đặt trước khi được xác nhận.*

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR6-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc, nêu rõ ngưỡng, điều kiện, ngoại lệ nếu có\]  
* **BR6-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): PT chỉ xác nhận buổi của chính mình; chỉ buổi ở trạng thái hoàn thành mới có đánh giá và chỉ số thể hình; xác nhận hoàn thành làm giảm số buổi PT còn lại của gói.*

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. \[Tác nhân thực hiện hành động hoặc hệ thống nhận yêu cầu.\]  
  2. \[SELECT `[BANG]`: điều kiện lọc, các cột lấy ra.\]  
  3. \[Kiểm tra quy tắc BR6-xx.\]  
  4. \[INSERT / UPDATE `[BANG]`: các cột được ghi.\]  
  5. \[COMMIT. Hệ thống trả kết quả cho tác nhân.\]  
  6. \[Nghiệp vụ kết thúc.\]


* **5.2 Luồng rẽ nhánh (nếu có)**  
    
  * **5.2.1 \[Tên nhánh\]**  
    * **\[Số bước\]. \[Điều kiện rẽ nhánh tại bước đó\]**  
      * \[Số bước\].1 \[...\]  
      * \[Số bước\].2 \[Luồng quay lại bước X của luồng chính hoặc kết thúc.\]

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E6-01 | \[Mô tả, trích BR6-xx\] | \[ROLLBACK / Từ chối, không ghi dữ liệu\] | \[Nội dung thông báo\] |
| E6-02 | \[...\] | \[...\] | \[...\] |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * \[Trạng thái các bảng sau khi COMMIT: bảng nào thêm dòng, bảng nào được cập nhật cột nào\]  
* **7.2 Thất bại**  
  * \[Không bảng nào thay đổi / các bảng nào vẫn giữ nguyên\]  
* **7.3 Bảng không được thay đổi**  
  * \[Danh sách bảng chỉ đọc trong nghiệp vụ này\]

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| \[BANG\_1\] | \[Đọc\] | \[...\] |
| \[BANG\_2\] | \[Ghi\] | \[...\] |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt xác nhận hoàn thành mỗi ngày | bằng số ca PT mỗi ngày (mục 3.4) | khoảng 1.540 |
| Số lượt tra cứu lịch dạy mỗi ngày | 384 PT x 3 lượt (mục 3.3, 3.4) | khoảng 1.150 |
| Số lượt đo chỉ số thể hình mỗi ngày | 4.320 / 7 (mục 3.3) | khoảng 617 |
| \[Số lần trong giờ cao điểm\] | \[công thức\] | \[số\] |

* **8.3 Thời gian phản hồi mục tiêu**  
  * \[Ví dụ: dưới 50 ms mỗi lượt xác thực\]

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HUAN\_LUYEN\_VIEN | \[MaXX (PK), ...\] |
| LICH\_HEN\_PT | \[MaXX (PK), ...\] |
| CHI\_TIET\_BUOI\_TAP | \[MaXX (PK), ...\] |
| CHI\_SO\_THE\_HINH | \[MaXX (PK), ...\] |
| HOI\_VIEN | \[MaXX (PK), ...\] |
| DANG\_KY\_GOI | \[MaXX (PK), ...\] |

*Các thực thể trên là gợi ý từ kế hoạch; thêm hoặc bớt theo thực tế. Thực thể dùng chung chỉ tham chiếu, không tự thêm thuộc tính (mục 6.2 của kế hoạch).*

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC6-01 \[Tên ràng buộc\]** (từ BR6-xx)  
  * **Loại:** \[Miền giá trị / Khóa và liên bộ / Tham chiếu / Liên thuộc tính / Liên quan hệ\]  
  * **Nội dung:** \[...\]  
  * **Cách xử lý dự kiến:** \[Khai báo (CHECK, UNIQUE, FK) / Trigger / Stored procedure\]  
* **RC6-02 \[Tên ràng buộc\]**  
  * \[...\]

#### 11\. Ghi chú định hướng Giai đoạn 2

* \[Chỉ ghi hướng giải quyết, chưa cam kết kỹ thuật cụ thể.\]  
* \[Chỉ số sẽ đo: ví dụ số trang đọc, thời gian xử lý mỗi giao dịch.\]

*Gợi ý (đề xuất, nhóm xác nhận): Chỉ mục theo (PT, ngày) cho tra cứu lịch dạy; đo số trang đọc cho truy vấn lịch tuần.*

---

### Kịch Bản 7: Hội viên tra cứu lịch sử tập luyện, đánh giá PT và kiểm tra số buổi còn lại

*Người phụ trách: Huy | Người review: Vỹ | Task Jira: \[mã task\]* 

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Hội viên tra cứu lịch sử tập luyện, đánh giá PT và kiểm tra số buổi còn lại  
* **Mô tả:** Hội viên tra cứu lịch sử tập luyện và lịch hẹn PT của mình, đánh giá chất lượng buổi tập của PT và kiểm tra số buổi còn lại. Huy chịu trách nhiệm chính; Vỹ cung cấp thông tin về lịch hẹn và đánh giá PT.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** PT (người được đánh giá)

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 \[Tên điều kiện\]**  
  * \[Điều kiện dữ liệu phải đúng trước khi bắt đầu, viết sao cho kiểm tra được\]  
* **3.2 \[Tên điều kiện\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Hội viên đã đăng nhập; có lịch sử check-in hoặc lịch hẹn.*

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR7-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc, nêu rõ ngưỡng, điều kiện, ngoại lệ nếu có\]  
* **BR7-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Hội viên chỉ xem dữ liệu của chính mình; điểm đánh giá từ 1 đến 5 sao; mỗi buổi đã hoàn thành có tối đa một đánh giá; chỉ buổi đã hoàn thành mới được đánh giá.*

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. \[Tác nhân thực hiện hành động hoặc hệ thống nhận yêu cầu.\]  
  2. \[SELECT `[BANG]`: điều kiện lọc, các cột lấy ra.\]  
  3. \[Kiểm tra quy tắc BR7-xx.\]  
  4. \[INSERT / UPDATE `[BANG]`: các cột được ghi.\]  
  5. \[COMMIT. Hệ thống trả kết quả cho tác nhân.\]  
  6. \[Nghiệp vụ kết thúc.\]


* **5.2 Luồng rẽ nhánh (nếu có)**  
    
  * **5.2.1 \[Tên nhánh\]**  
    * **\[Số bước\]. \[Điều kiện rẽ nhánh tại bước đó\]**  
      * \[Số bước\].1 \[...\]  
      * \[Số bước\].2 \[Luồng quay lại bước X của luồng chính hoặc kết thúc.\]

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E7-01 | \[Mô tả, trích BR7-xx\] | \[ROLLBACK / Từ chối, không ghi dữ liệu\] | \[Nội dung thông báo\] |
| E7-02 | \[...\] | \[...\] | \[...\] |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * \[Trạng thái các bảng sau khi COMMIT: bảng nào thêm dòng, bảng nào được cập nhật cột nào\]  
* **7.2 Thất bại**  
  * \[Không bảng nào thay đổi / các bảng nào vẫn giữ nguyên\]  
* **7.3 Bảng không được thay đổi**  
  * \[Danh sách bảng chỉ đọc trong nghiệp vụ này\]

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| \[BANG\_1\] | \[Đọc\] | \[...\] |
| \[BANG\_2\] | \[Ghi\] | \[...\] |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt tra cứu mỗi ngày | 7.200 hội viên x 1 đến 2 lượt (mục 3.3, 3.4) | 7.200 đến 14.400 |
| Số lượt đánh giá PT mỗi ngày | 40% x 1.540 ca (mục 3.3) | khoảng 620 |
| \[Số lần trong giờ cao điểm\] | \[công thức\] | \[số\] |

* **8.3 Thời gian phản hồi mục tiêu**  
  * \[Ví dụ: dưới 50 ms mỗi lượt xác thực\]

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOI\_VIEN | \[MaXX (PK), ...\] |
| LICH\_SU\_CHECKIN | \[MaXX (PK), ...\] |
| DANG\_KY\_GOI | \[MaXX (PK), ...\] |
| LICH\_HEN\_PT | \[MaXX (PK), ...\] |
| CHI\_TIET\_BUOI\_TAP | \[MaXX (PK), ...\] |
| DANH\_GIA\_PT | \[MaXX (PK), ...\] |
| CHI\_SO\_THE\_HINH | \[MaXX (PK), ...\] |

*Các thực thể trên là gợi ý từ kế hoạch; thêm hoặc bớt theo thực tế. Thực thể dùng chung chỉ tham chiếu, không tự thêm thuộc tính (mục 6.2 của kế hoạch).*

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC7-01 \[Tên ràng buộc\]** (từ BR7-xx)  
  * **Loại:** \[Miền giá trị / Khóa và liên bộ / Tham chiếu / Liên thuộc tính / Liên quan hệ\]  
  * **Nội dung:** \[...\]  
  * **Cách xử lý dự kiến:** \[Khai báo (CHECK, UNIQUE, FK) / Trigger / Stored procedure\]  
* **RC7-02 \[Tên ràng buộc\]**  
  * \[...\]

#### 11\. Ghi chú định hướng Giai đoạn 2

* \[Chỉ ghi hướng giải quyết, chưa cam kết kỹ thuật cụ thể.\]  
* \[Chỉ số sẽ đo: ví dụ số trang đọc, thời gian xử lý mỗi giao dịch.\]

*Gợi ý (đề xuất, nhóm xác nhận): Chỉ mục theo (MaHV, thời gian) cho lịch sử; truy vấn phân trang cho lịch sử dài.*

---

### Kịch Bản 8: Báo cáo so sánh doanh thu 12 chi nhánh và gói dịch vụ doanh thu cao nhất 6 tháng

*Người phụ trách: Mỹ | Người review: Quyên | Task Jira: \[mã task\]*

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Báo cáo so sánh doanh thu 12 chi nhánh và gói dịch vụ doanh thu cao nhất 6 tháng  
* **Mô tả:** Ban giám đốc chạy báo cáo so sánh doanh thu giữa 12 chi nhánh và thống kê gói dịch vụ có doanh thu cao nhất trong 6 tháng gần nhất. Mỹ chịu trách nhiệm chính; dữ liệu hóa đơn do Quyên cung cấp.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Giám đốc  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 \[Tên điều kiện\]**  
  * \[Điều kiện dữ liệu phải đúng trước khi bắt đầu, viết sao cho kiểm tra được\]  
* **3.2 \[Tên điều kiện\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Có dữ liệu hóa đơn của 12 chi nhánh trong 6 tháng gần nhất.*

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR8-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc, nêu rõ ngưỡng, điều kiện, ngoại lệ nếu có\]  
* **BR8-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Doanh thu tính từ hóa đơn đã thanh toán; gói dịch vụ xếp hạng theo tổng doanh thu 6 tháng; so sánh giữa các chi nhánh dùng cùng kỳ báo cáo.*

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. \[Tác nhân thực hiện hành động hoặc hệ thống nhận yêu cầu.\]  
  2. \[SELECT `[BANG]`: điều kiện lọc, các cột lấy ra.\]  
  3. \[Kiểm tra quy tắc BR8-xx.\]  
  4. \[INSERT / UPDATE `[BANG]`: các cột được ghi.\]  
  5. \[COMMIT. Hệ thống trả kết quả cho tác nhân.\]  
  6. \[Nghiệp vụ kết thúc.\]


* **5.2 Luồng rẽ nhánh (nếu có)**  
    
  * **5.2.1 \[Tên nhánh\]**  
    * **\[Số bước\]. \[Điều kiện rẽ nhánh tại bước đó\]**  
      * \[Số bước\].1 \[...\]  
      * \[Số bước\].2 \[Luồng quay lại bước X của luồng chính hoặc kết thúc.\]

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E8-01 | \[Mô tả, trích BR8-xx\] | \[ROLLBACK / Từ chối, không ghi dữ liệu\] | \[Nội dung thông báo\] |
| E8-02 | \[...\] | \[...\] | \[...\] |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * \[Trạng thái các bảng sau khi COMMIT: bảng nào thêm dòng, bảng nào được cập nhật cột nào\]  
* **7.2 Thất bại**  
  * \[Không bảng nào thay đổi / các bảng nào vẫn giữ nguyên\]  
* **7.3 Bảng không được thay đổi**  
  * \[Danh sách bảng chỉ đọc trong nghiệp vụ này\]

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| \[BANG\_1\] | \[Đọc\] | \[...\] |
| \[BANG\_2\] | \[Ghi\] | \[...\] |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số báo cáo toàn chuỗi mỗi ngày | mục 3.2 | 1 (chạy lúc 00:00) |
| Số báo cáo nặng đầu tháng | mục 3.2 | 5 đến 10 |
| Số hóa đơn phải quét cho báo cáo 6 tháng | 1.100 x 180 ngày (mục 3.4) | khoảng 198.000 |
| \[Số lần trong giờ cao điểm\] | \[công thức\] | \[số\] |

* **8.3 Thời gian phản hồi mục tiêu**  
  * \[Ví dụ: dưới 50 ms mỗi lượt xác thực\]

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOA\_DON | \[MaXX (PK), ...\] |
| CHI\_TIET\_HOA\_DON | \[MaXX (PK), ...\] |
| GOI\_DICH\_VU | \[MaXX (PK), ...\] |
| CHI\_NHANH | \[MaXX (PK), ...\] |

*Các thực thể trên là gợi ý từ kế hoạch; thêm hoặc bớt theo thực tế. Thực thể dùng chung chỉ tham chiếu, không tự thêm thuộc tính (mục 6.2 của kế hoạch).*

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC8-01 \[Tên ràng buộc\]** (từ BR8-xx)  
  * **Loại:** \[Miền giá trị / Khóa và liên bộ / Tham chiếu / Liên thuộc tính / Liên quan hệ\]  
  * **Nội dung:** \[...\]  
  * **Cách xử lý dự kiến:** \[Khai báo (CHECK, UNIQUE, FK) / Trigger / Stored procedure\]  
* **RC8-02 \[Tên ràng buộc\]**  
  * \[...\]

#### 11\. Ghi chú định hướng Giai đoạn 2

* \[Chỉ ghi hướng giải quyết, chưa cam kết kỹ thuật cụ thể.\]  
* \[Chỉ số sẽ đo: ví dụ số trang đọc, thời gian xử lý mỗi giao dịch.\]

*Gợi ý (đề xuất, nhóm xác nhận): Báo cáo nặng: phân vùng hóa đơn theo tháng, bảng tổng hợp doanh thu; chạy ngoài giờ cao điểm.*

---

## 3\. Đặc tả chức năng mở rộng

Dùng cho các chức năng ở mục 5.5 của kế hoạch không phải là 8 kịch bản trọng điểm. Mỗi chức năng một khối rút gọn gồm: mô tả, tác nhân, quy tắc nghiệp vụ chính, bảng dữ liệu tác động và tần suất. Các chức năng "Nếu còn thời gian" chỉ làm khi các chức năng "Ưu tiên cao" đã xong; có thể bỏ khỏi báo cáo nếu bị trễ.

### 3.0 Bảng chức năng mở rộng

| Chức năng | Tên chức năng |
| :---- | :---- |
| Chức Năng 01 | Đăng ký hội viên mới và cấp thẻ, mã QR |
| Chức Năng 02 | Bán và gia hạn gói dịch vụ tại quầy, gồm vé Spa lẻ |
| Chức Năng 03 | Hội viên gia hạn gói trực tuyến |
| Chức Năng 04 | Danh sách hội viên check-in trong ngày theo khung giờ |
| Chức Năng 05 | Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại |
| Chức Năng 06 | Đặt và hủy lịch hẹn Spa |
| Chức Năng 07 | Lễ tân tra cứu nhanh tình trạng gói của hội viên tại quầy |
| Chức Năng 08 | Quản lý xem hiệu suất làm việc của HLV |
| Chức Năng 09 | PT xem hiệu suất cá nhân và hoa hồng tạm tính theo tháng |
| Chức Năng 10 | PT xem danh sách học viên đang phụ trách và số buổi còn lại |
| Chức Năng 11 | Lập hóa đơn bán lẻ và tra cứu tồn kho |
| Chức Năng 12 | Hội viên tra cứu điểm Loyalty, hạng và lịch sử chi tiêu |
| Chức Năng 13 | Hội viên đổi điểm lấy voucher |
| Chức Năng 14 | Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh |
| Chức Năng 15 | Báo cáo tồn kho thực phẩm bổ sung và phụ kiện |
| Chức Năng 16 | Thống kê tỷ lệ phân bổ hạng hội viên |
| Chức Năng 17 | Nhập kho và điều chỉnh tồn kho |
| Chức Năng 18 | Danh sách nhân sự chi nhánh và lịch sử điều chuyển |
| Chức Năng 19 | Danh sách thiết bị phòng tập và tình trạng |

---

### Chức Năng 01: Đăng ký hội viên mới và cấp thẻ, mã QR

*Mã chức năng: CN01 | Người phụ trách: Huy | Người review: Vỹ | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Đăng ký hội viên mới và cấp thẻ, mã QR  
* **Mô tả:** Lễ tân đăng ký thông tin hội viên mới tại quầy và cấp thẻ hoặc mã QR cho hội viên.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Lễ tân  
* **Tác nhân phụ / hệ thống:** Hội viên

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN01-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN01-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Mỗi hội viên có mã duy nhất; CCCD, SĐT, Email không trùng giữa các hội viên; mỗi mã QR gắn với đúng một hội viên.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| THE\_HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Khoảng 50 hội viên mới mỗi ngày, khoảng 4 mỗi chi nhánh (mục 3.3).*

---

### Chức Năng 02: Bán và gia hạn gói dịch vụ tại quầy, gồm vé Spa lẻ

*Mã chức năng: CN02 | Người phụ trách: Huy | Người review: Vỹ |  Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Bán và gia hạn gói dịch vụ tại quầy, gồm vé Spa lẻ  
* **Mô tả:** Lễ tân bán gói mới hoặc gia hạn gói cho hội viên (Gym, Yoga, GroupX, PT 1-1, Spa) và bán vé Spa lẻ; hóa đơn do Quyên lập (liên quan KB3).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Lễ tân  
* **Tác nhân phụ / hệ thống:** Hội viên

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN02-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN02-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Gói có thời hạn theo loại gói; gói PT kèm số buổi; vé Spa lẻ tạo hóa đơn riêng; mỗi giao dịch bán gói tạo một hóa đơn; quy tắc ngày bắt đầu, ngày hết hạn và trạng thái gói ghi ở mục này.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| GOI\_DICH\_VU | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | \[Đọc / Ghi\] | \[mục đích\] |
| HOA\_DON | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_HOA\_DON | \[Đọc / Ghi\] | \[mục đích\] |
| NHAN\_SU | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Đăng ký và gia hạn gói 150 đến 200 giao dịch mỗi ngày, gói PT 30 đến 50, vé Spa lẻ 180 đến 240 (mục 3.2).*

---

### Chức Năng 03: Hội viên gia hạn gói trực tuyến

*Mã chức năng: CN03 | Người phụ trách: Huy | Người review: Vỹ |  Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Hội viên gia hạn gói trực tuyến  
* **Mô tả:** Hội viên gia hạn gói tập trên ứng dụng; thanh toán trực tuyến tạo hóa đơn do Quyên lập (liên quan KB3).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN03-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN03-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Gia hạn cộng thời hạn vào đăng ký hiện có hoặc tạo đăng ký mới; thanh toán trực tuyến tạo hóa đơn; nhóm quyết định cách xử lý khi gói đang còn hiệu lực.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| GOI\_DICH\_VU | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | \[Đọc / Ghi\] | \[mục đích\] |
| HOA\_DON | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Khoảng 40 giao dịch mỗi ngày, bằng 30% số giao dịch gia hạn (mục 3.3).*

---

### Chức Năng 04: Danh sách hội viên check-in trong ngày theo khung giờ

*Mã chức năng: CN04 | Người phụ trách: Huy | Người review: Vỹ | Nguồn: Đề bài (mục 4 của đề, cấp chi nhánh) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Danh sách hội viên check-in trong ngày theo khung giờ  
* **Mô tả:** Quản lý chi nhánh xem danh sách hội viên đã check-in trong ngày, lọc theo khung giờ.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN04-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN04-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Quản lý chỉ xem dữ liệu của chi nhánh mình quản lý.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| LICH\_SU\_CHECKIN | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2); dữ liệu log khoảng 540.000 dòng mỗi tháng (mục 3.4).*

---

### Chức Năng 05: Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại

*Mã chức năng: CN05 | Người phụ trách: Huy | Người review: Vỹ | Nguồn: Đề bài (mục 4 của đề, cấp chi nhánh) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại  
* **Mô tả:** Quản lý chi nhánh xem danh sách hội viên có gói sắp hết hạn hoặc đã lâu không check-in.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN05-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN05-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Ngưỡng "sắp hết hạn" và "lâu ngày chưa quay lại" (số ngày) do nhóm quy định và ghi ở mục này.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| DANG\_KY\_GOI | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_CHECKIN | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày; có thể chạy trong báo cáo vận hành toàn chuỗi 1 lần mỗi ngày (mục 3.2).*

---

### Chức Năng 06: Đặt và hủy lịch hẹn Spa

*Mã chức năng: CN06 | Người phụ trách: Huy | Người review: Vỹ | Nguồn: Nhóm bổ sung (mục 5.5, Phần B) | Ưu tiên: Nếu còn thời gian | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Đặt và hủy lịch hẹn Spa  
* **Mô tả:** Hội viên đặt hoặc hủy lịch hẹn Spa theo kỹ thuật viên và ca; ràng buộc chống trùng lịch cùng loại với Overbooking PT.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Kỹ thuật viên Spa

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN06-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN06-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Một kỹ thuật viên Spa trong một ngày và một ca chỉ nhận tối đa một lịch hẹn chưa hủy; dùng chung khung giờ CA\_DAY với lịch PT; mỗi lịch hẹn Spa gắn với gói hoặc vé Spa của hội viên.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| LICH\_HEN\_SPA | \[Đọc / Ghi\] | \[mục đích\] |
| KY\_THUAT\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| CA\_DAY | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): 180 đến 240 lịch hẹn mỗi ngày; khoảng 20 đến 24 lượt hủy mỗi ngày (mục 3.2, 3.3).*

---

### Chức Năng 07: Lễ tân tra cứu nhanh tình trạng gói của hội viên tại quầy

*Mã chức năng: CN07 | Người phụ trách: Huy | Người review: Vỹ | Nguồn: Nhóm bổ sung (mục 5.5, Phần B) | Ưu tiên: Nếu còn thời gian | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Lễ tân tra cứu nhanh tình trạng gói của hội viên tại quầy  
* **Mô tả:** Lễ tân tra cứu nhanh gói còn hiệu lực, ngày hết hạn và trạng thái thẻ của hội viên (liên quan KB1).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Lễ tân  
* **Tác nhân phụ / hệ thống:** Hội viên

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN07-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN07-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Chức năng chỉ đọc, không thay đổi dữ liệu.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | \[Đọc / Ghi\] | \[mục đích\] |
| THE\_HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Khoảng 300 lượt mỗi ngày, khoảng 25 lượt mỗi chi nhánh (mục 3.3).*

---

### Chức Năng 08: Quản lý xem hiệu suất làm việc của HLV

*Mã chức năng: CN08 | Người phụ trách: Vỹ | Người review: Huy | Nguồn: Đề bài (mục 4 của đề, cấp chi nhánh) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Quản lý xem hiệu suất làm việc của HLV  
* **Mô tả:** Quản lý chi nhánh xem hiệu suất làm việc của từng HLV: số buổi dạy và điểm đánh giá.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** PT

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN08-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN08-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Hiệu suất gồm số buổi dạy và điểm đánh giá trung bình; chỉ tính buổi đã hoàn thành.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_BUOI\_TAP | \[Đọc / Ghi\] | \[mục đích\] |
| DANH\_GIA\_PT | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2); dữ liệu khoảng 46.200 buổi dạy mỗi tháng (mục 3.4).*

---

### Chức Năng 09: PT xem hiệu suất cá nhân và hoa hồng tạm tính theo tháng

*Mã chức năng: CN09 | Người phụ trách: Vỹ | Người review: Huy | Nguồn: Nhóm bổ sung (mục 5.5, Phần B); phối hợp Mỹ | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** PT xem hiệu suất cá nhân và hoa hồng tạm tính theo tháng  
* **Mô tả:** PT xem số buổi dạy, điểm đánh giá và hoa hồng tạm tính của chính mình trong tháng (liên quan KB4, Bài toán 5).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** PT  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN09-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN09-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): PT chỉ xem dữ liệu của chính mình; hoa hồng tạm tính theo chi nhánh tại thời điểm tập, chưa phải số chốt cuối tháng.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_BUOI\_TAP | \[Đọc / Ghi\] | \[mục đích\] |
| DANH\_GIA\_PT | \[Đọc / Ghi\] | \[mục đích\] |
| CHINH\_SACH\_HOA\_HONG | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_DIEU\_CHUYEN | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Mỗi PT 1 lượt mỗi tuần, khoảng 55 lượt mỗi ngày (mục 3.3).*

---

### Chức Năng 10: PT xem danh sách học viên đang phụ trách và số buổi còn lại

*Mã chức năng: CN10 | Người phụ trách: Vỹ | Người review: Huy | Nguồn: Nhóm bổ sung (mục 5.5, Phần B) | Ưu tiên: Nếu còn thời gian | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** PT xem danh sách học viên đang phụ trách và số buổi còn lại  
* **Mô tả:** PT xem danh sách học viên có gói PT còn hiệu lực với mình và số buổi PT còn lại của từng người.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** PT  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN10-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN10-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Chỉ liệt kê học viên có gói PT còn hiệu lực với PT đó.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| LICH\_HEN\_PT | \[Đọc / Ghi\] | \[mục đích\] |
| HUAN\_LUYEN\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Mỗi PT 2 lượt mỗi ngày, khoảng 770 lượt mỗi ngày (mục 3.3).*

---

### Chức Năng 11: Lập hóa đơn bán lẻ và tra cứu tồn kho

*Mã chức năng: CN11 | Người phụ trách: Quyên | Người review: Mỹ |  Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Lập hóa đơn bán lẻ và tra cứu tồn kho  
* **Mô tả:** Nhân viên bán hàng tra cứu tồn kho và lập hóa đơn bán lẻ sản phẩm phụ trợ (nước khoáng, whey, phụ kiện) tại chi nhánh.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Nhân viên bán hàng  
* **Tác nhân phụ / hệ thống:** Hội viên

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN11-01 Cấu trúc hóa đơn bán lẻ**  
  * Một hóa đơn bán lẻ gồm ít nhất một dòng chi tiết. Mỗi dòng chi tiết thuộc đúng một hóa đơn và bán đúng một sản phẩm, một sản phẩm có thể xuất hiện trên nhiều dòng chi tiết.
* **BR-CN11-02 Người lập, chi nhánh và hội viên của hóa đơn**  
  * Một nhân viên bán hàng có thể lập nhiều hóa đơn bán lẻ, một chi nhánh có nhiều hóa đơn bán lẻ. Mỗi hóa đơn bán lẻ do đúng một nhân viên bán hàng lập và thuộc đúng một chi nhánh. Mỗi hóa đơn gắn tối đa một hội viên, khách vãng lai thì không gắn hội viên.
* **BR-CN11-03 Trừ tồn**  
  * Một dòng tồn kho có thể bị trừ bởi nhiều dòng chi tiết hóa đơn. Mỗi dòng chi tiết bán sản phẩm trừ đúng một dòng tồn kho, là dòng tồn của chi nhánh lập hóa đơn và sản phẩm của dòng.
* **BR-CN11-04 Tra cứu tồn kho**  
  * Một chi nhánh có tồn kho của nhiều sản phẩm, một sản phẩm có tồn kho tại nhiều chi nhánh. Nhân viên bán hàng chỉ tra cứu tồn kho của chi nhánh mình công tác. 
* **BR-CN11-05 Tra cứu sản phẩm theo danh mục**  
  * Một danh mục sản phẩm gồm nhiều sản phẩm, mỗi sản phẩm thuộc đúng một danh mục, nhân viên có thể lọc sản phẩm theo danh mục khi tra cứu.

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOA\_DON | Ghi | Lập hóa đơn bán lẻ |
| CHI\_TIET\_HOA\_DON | Ghi | Ghi từng dòng sản phẩm với đơn giá tại thời điểm bán |
| SAN\_PHAM | Đọc | Tra cứu sản phẩm và lấy giá bán hiện hành |
| DANH\_MUC\_SP | Đọc | Lọc sản phẩm theo danh mục khi tra cứu |
| TON\_KHO | Đọc, Ghi | Tra cứu tồn kho, trừ tồn khi bán |
| NHAN\_SU | Đọc | Xác định nhân viên lập và chi nhánh công tác |
| CHI\_NHANH | Đọc | Xác định chi nhánh bán |
| HOI\_VIEN | Đọc | Xác định hội viên của hóa đơn (nếu có) |

Việc cập nhật điểm và hạng của hội viên (TAI\_KHOAN\_LOYALTY, LICH\_SU\_TICH\_DIEM, LICH\_SU\_THAY\_DOI\_HANG) thực hiện theo luồng KB3.

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số giao dịch bán lẻ mỗi ngày | 18.000 lượt check-in x 3,3% đến 4,2% có mua lẻ | 600 đến 750 (giá trị giữa 675) |
| Số giao dịch bán lẻ mỗi ngày mỗi chi nhánh | 675 / 12 chi nhánh | khoảng 56 |
| Số lượt tra cứu tồn kho mỗi ngày | (600 đến 750 giao dịch) / (1 - 30% lượt không dẫn đến bán) | khoảng 860 đến 1.070, dùng 1.000 |
| Số lượt tra cứu tồn kho mỗi ngày mỗi chi nhánh | 1.000 / 12 chi nhánh | khoảng 83 |
| Số lượt tra cứu tồn kho trong 17h-20h | 1.000 x 65% | khoảng 650 |

---

### Chức Năng 12: Hội viên tra cứu điểm Loyalty, hạng và lịch sử chi tiêu

*Mã chức năng: CN12 | Người phụ trách: Quyên | Người review: Mỹ |  Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Hội viên tra cứu điểm Loyalty, hạng và lịch sử chi tiêu  
* **Mô tả:** Hội viên xem điểm tích lũy hiện tại, hạng hiện tại và lịch sử chi tiêu, tích điểm của mình (liên quan KB3).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN12-01 Hội viên chỉ xem tài khoản của mình**  
  * Một hội viên có đúng một tài khoản Loyalty. Mỗi tài khoản Loyalty thuộc đúng một hội viên, và hội viên chỉ xem được tài khoản của chính mình. Chức năng chỉ đọc, không thay đổi dữ liệu.
* **BR-CN12-02 Hiển thị điểm và hạng hiện tại** 
  * Một Hạng có nhiều tài khoản Loyalty. Mỗi tài khoản thuộc đúng một hạng tại một thời điểm. Màn hình hiển thị điểm hiện tại, hạng hiện tại, tổng chi tiêu 12 tháng gần nhất và số tiền còn thiếu để lên hạng kế tiếp. Hạng và tổng chi tiêu hiển thị là giá trị tại lần xét gần nhất.
* **BR-CN12-03 Lịch sử tích điểm**  
  * Một Tài khoản Loyalty có nhiều dòng lịch sử tích điểm. Mỗi dòng thuộc đúng một tài khoản, dòng tích điểm gắn với đúng một hóa đơn, dòng đổi điểm gắn với đúng một lượt đổi voucher.
* **BR-CN12-04 Lịch sử chi tiêu**  
  * Một hội viên có thể có nhiều Hóa đơn. Mỗi Hóa đơn có gắn hội viên thuộc đúng một hội viên, và hội viên chỉ xem được hóa đơn của mình.  
* **BR-CN12-05 Lịch sử thay đổi hạng**  
  * Một tài khoản Loyalty có thể có nhiều lần thay đổi hạng. Mỗi lần thay đổi thuộc đúng một tài khoản, ghi hạng cũ, hạng mới và thời điểm.  

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| TAI\_KHOAN\_LOYALTY | Đọc | Lấy điểm hiện tại, tổng chi tiêu 12 tháng, hạng hiện tại |
| HANG\_HOI\_VIEN | Đọc | Lấy tên hạng và ngưỡng để tính phần còn thiếu để lên hạng |
| LICH\_SU\_TICH\_DIEM | Đọc | Xem lịch sử tích điểm và đổi điểm |
| LICH\_SU\_THAY\_DOI\_HANG | Đọc | Xem lịch sử lên, xuống hạng |
| HOA\_DON | Đọc | Xem lịch sử chi tiêu |
| HOI\_VIEN | Đọc | Xác định hội viên đang tra cứu |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số hội viên mở ứng dụng tra cứu mỗi ngày | 36.000 x 20% | 7.200 |
| Tổng lượt tra cứu của hội viên mỗi ngày | 7.200 x 1 đến 2 lượt | 7.200 đến 14.400 |

---

### Chức Năng 13: Hội viên đổi điểm lấy voucher

*Mã chức năng: CN13 | Người phụ trách: Quyên | Người review: Mỹ |  Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Hội viên đổi điểm lấy voucher  
* **Mô tả:** Hội viên dùng điểm tích lũy để đổi voucher ưu đãi.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN13-01 Chỉ đổi khi đủ điểm**  
  * Một ưu đãi voucher có thể được nhiều tài khoản Loyalty đổi nhiều lần. Mỗi lượt đổi thuộc đúng một ưu đãi và đúng một tài khoản, và chỉ thực hiện khi điểm hiện tại của tài khoản không nhỏ hơn số điểm cần đổi của ưu đãi. 
* **BR-CN13-02 Đổi thành công thì trừ điểm và ghi lịch sử**  
  * Mỗi lượt đổi voucher tạo đúng một dòng lịch sử tích điểm loại đổi điểm. Mỗi dòng loại đổi điểm do đúng một lượt đổi voucher tạo ra. Một tài khoản có nhiều dòng lịch sử. 
* **BR-CN13-03 Voucher có hạn và dùng một lần**  
  * Mỗi lượt đổi tạo một voucher có mã riêng và hạn sử dụng. Voucher dùng được một lần, cho một hóa đơn.

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| UU\_DAI\_VOUCHER | Đọc | Lấy ưu đãi đang áp dụng, số điểm cần đổi, giá trị và hạn dùng |
| DOI\_VOUCHER | Ghi | Ghi lượt đổi và tạo voucher (bảng đổi voucher, tên đề xuất) |
| TAI\_KHOAN\_LOYALTY | Đọc, Ghi | Kiểm tra điểm hiện tại và trừ điểm |
| LICH\_SU\_TICH\_DIEM | Ghi | Ghi dòng loại Đổi với số điểm âm |
| HOI\_VIEN | Đọc | Xác định hội viên đang đổi |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt đổi voucher mỗi ngày | 36.000 hội viên x 0,1% | 36, làm tròn 40 |
| Số lượt đổi mỗi ngày mỗi chi nhánh | 40 / 12 chi nhánh | khoảng 3 |
| Số dòng DOI\_VOUCHER mới mỗi năm | 40 x 365 | khoảng 14.600 |

---

### Chức Năng 14: Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh

*Mã chức năng: CN14 | Người phụ trách: Quyên | Người review: Mỹ | Nguồn: Đề bài (mục 4 của đề, cấp chi nhánh) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh  
* **Mô tả:** Quản lý chi nhánh xem gói tập và sản phẩm bán chạy nhất tại chi nhánh trong một kỳ.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN14-01 Tiêu chí bán chạy**  
  * Một sản phẩm có thể xuất hiện trên nhiều dòng chi tiết hóa đơn, một gói dịch vụ cũng vậy. Mỗi dòng chi tiết thuộc đúng một gói hoặc đúng một sản phẩm. Mặt hàng bán chạy xếp theo tổng số lượng bán của các dòng chi tiết, khi bằng nhau xếp trước mặt hàng có doanh thu cao hơn.
* **BR-CN14-02 Kỳ thống kê**  
  * Mỗi hóa đơn có đúng một ngày lập, chỉ hóa đơn có ngày lập trong kỳ được tính. Kỳ thống kê chỉ tính hóa đơn có ngày lập trong kỳ.
* **BR-CN14-03 Phạm vi theo chi nhánh**  
  * Một chi nhánh có nhiều hóa đơn. Mỗi hóa đơn thuộc đúng một chi nhánh, và quản lý chi nhánh chỉ thống kê trên hóa đơn của chi nhánh mình quản lý.  

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOA\_DON | Đọc | Lọc hóa đơn theo chi nhánh và kỳ |
| CHI\_TIET\_HOA\_DON | Đọc | Cộng số lượng và doanh thu theo gói, theo sản phẩm |
| SAN\_PHAM | Đọc | Lấy tên sản phẩm |
| GOI\_DICH\_VU | Đọc | Lấy tên gói |
| CHI\_NHANH | Đọc | Xác định chi nhánh thống kê |
| NHAN\_SU | Đọc | Xác định chi nhánh mà quản lý đang quản lý |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt thống kê mỗi ngày | gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày | tối đa 40 đến 60|
| Số lượt trong 17h-20h (cận trên) | 40 đến 60 x 65% (giả định bám theo tỷ lệ check-in, mục 3.2) | khoảng 26 đến 39 |
| Số hóa đơn của một chi nhánh mỗi ngày | 1.100 / 12 chi nhánh | khoảng 92 |
| Số hóa đơn phải quét cho kỳ 30 ngày | 92 x 30 | khoảng 2.750 |
| Số hóa đơn phải quét cho kỳ 12 tháng | 92 x 365 | khoảng 33.500 |

---

### Chức Năng 15: Báo cáo tồn kho thực phẩm bổ sung và phụ kiện

*Mã chức năng: CN15 | Người phụ trách: Quyên | Người review: Mỹ | Nguồn: Đề bài (mục 4 của đề, cấp chi nhánh) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Báo cáo tồn kho thực phẩm bổ sung và phụ kiện  
* **Mô tả:** Quản lý chi nhánh xem tồn kho theo từng sản phẩm tại chi nhánh.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN15-01 Tồn kho theo cặp (chi nhánh, sản phẩm)**  
  * Một chi nhánh có tồn kho của nhiều sản phẩm. Một sản phẩm có tồn kho tại nhiều chi nhánh. Mỗi dòng tồn kho thuộc đúng một cặp (chi nhánh, sản phẩm), và quản lý chi nhánh chỉ xem tồn kho của chi nhánh mình.   
* **BR-CN15-02 Danh mục và sản phẩm**  
  * Một danh mục gồm nhiều sản phẩm, mỗi sản phẩm thuộc đúng một danh mục.

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| TON\_KHO | Đọc | Lấy số lượng tồn theo chi nhánh và sản phẩm |
| SAN\_PHAM | Đọc | Lấy tên sản phẩm |
| DANH\_MUC\_SP | Đọc | Nhóm theo danh mục |
| CHI\_NHANH | Đọc | Xác định chi nhánh báo cáo |
| NHAN\_SU | Đọc | Xác định chi nhánh nhân viên công tác |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt xem báo cáo mỗi ngày | gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày | tối đa 40 đến 60 |

---

### Chức Năng 16: Thống kê tỷ lệ phân bổ hạng hội viên

*Mã chức năng: CN16 | Người phụ trách: Quyên | Người review: Mỹ | Nguồn: Đề bài (mục 4 của đề, cấp công ty) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Thống kê tỷ lệ phân bổ hạng hội viên  
* **Mô tả:** Ban giám đốc xem số lượng và tỷ lệ hội viên theo từng hạng Silver, Gold, Platinum.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Giám đốc  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN16-01 Thống kê theo hạng hiện tại**  
  * Một Hạng có nhiều tài khoản Loyalty. Mỗi tài khoản thuộc đúng một hạng tại thời điểm thống kê, nên số hội viên của một hạng bằng số tài khoản đang ở hạng đó. 
* **BR-CN16-02 Phạm vi toàn hệ thống**  
  * Giám đốc xem thống kê của toàn hệ thống 12 chi nhánh, thống kê chỉ đọc, không thay đổi hạng của tài khoản.

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| TAI\_KHOAN\_LOYALTY | Đọc | Đếm tài khoản theo hạng hiện tại |
| HANG\_HOI\_VIEN | Đọc | Lấy tên hạng |
| NHAN\_SU | Đọc | Xác định chức vụ Giám đốc để có quyền xem thống kê |
#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt xem ad-hoc mỗi ngày | gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày | tối đa 40 đến 60 |
| Số tài khoản phải đếm mỗi lần | 36.000 | 36.000 |

---

### Chức Năng 17: Nhập kho và điều chỉnh tồn kho

*Mã chức năng: CN17 | Người phụ trách: Quyên | Người review: Mỹ | Nguồn: Nhóm bổ sung (mục 5.5, Phần B) | Ưu tiên: Nếu còn thời gian | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Nhập kho và điều chỉnh tồn kho  
* **Mô tả:** Nhân viên bán hàng ghi phiếu kho (nhập hoặc điều chỉnh) của sản phẩm tại chi nhánh.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Nhân viên bán hàng  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN17-01 Phiếu thuộc một chi nhánh và một nhân viên lập**  
  * Một chi nhánh có nhiều phiếu kho. Mỗi phiếu thuộc đúng một chi nhánh. Một nhân viên bán hàng có thể lập nhiều phiếu, mỗi phiếu do đúng một nhân viên bán hàng lập, và nhân viên đó đang công tác tại chi nhánh của phiếu. Nếu là phiếu điều chỉnh thì phải ghi lý do.
* **BR-CN17-02 Phiếu gồm nhiều dòng sản phẩm**  
  * Một phiếu gồm ít nhất một dòng phiếu. Mỗi dòng phiếu thuộc đúng một sản phẩm, một sản phẩm không lặp hai lần trong cùng một phiếu. Một sản phẩm có thể xuất hiện trên nhiều phiếu.  

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| TON\_KHO | Đọc, Ghi | Đọc tồn hiện có, cộng hoặc trừ số lượng |
| SAN\_PHAM | Đọc | Xác định sản phẩm trên từng dòng phiếu |
| NHAN\_SU | Đọc | Xác định nhân viên lập và chi nhánh công tác |
| CHI\_NHANH | Đọc | Xác định chi nhánh của phiếu |
| PHIEU\_KHO | Ghi | Ghi phiếu nhập hoặc điều chỉnh |
| CHI\_TIET\_PHIEU\_KHO | Ghi | Ghi từng dòng sản phẩm của phiếu |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số phiếu mỗi ngày | 12 chi nhánh x 1 phiếu mỗi chi nhánh| 12 |
| Số dòng sản phẩm mỗi ngày | 12 phiếu x 10 dòng mỗi phiếu | 120 |
| Số lần cập nhật TON\_KHO mỗi ngày mỗi chi nhánh | 120 / 12 chi nhánh | 10 |
| Số phiếu mỗi năm | 12 x 365 | khoảng 4.380 |
| Số dòng phiếu mỗi năm | 120 x 365 | khoảng 43.800 |

---

### Chức Năng 18: Danh sách nhân sự chi nhánh và lịch sử điều chuyển

*Mã chức năng: CN18 | Người phụ trách: Mỹ | Người review: Quyên | Nguồn: Nhóm bổ sung (mục 5.5, Phần B) | Ưu tiên: Nếu còn thời gian | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Danh sách nhân sự chi nhánh và lịch sử điều chuyển  
* **Mô tả:** Quản lý chi nhánh xem danh sách nhân sự của chi nhánh và lịch sử điều chuyển đến, đi (liên quan KB4).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN18-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN18-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Lịch sử điều chuyển theo giai đoạn (ngày bắt đầu, ngày kết thúc, chi nhánh); bản ghi đang mở có ngày kết thúc để trống.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| NHAN\_SU | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_DIEU\_CHUYEN | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | \[Đọc / Ghi\] | \[mục đích\] |
| CHUC\_VU | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2).*

---

### Chức Năng 19: Danh sách thiết bị phòng tập và tình trạng

*Mã chức năng: CN19 | Người phụ trách: Mỹ | Người review: Quyên | Nguồn: Nhóm bổ sung (mục 5.5, Phần B) | Ưu tiên: Nếu còn thời gian | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Danh sách thiết bị phòng tập và tình trạng  
* **Mô tả:** Quản lý chi nhánh xem danh sách thiết bị của chi nhánh (gồm thiết bị cổng) và tình trạng hoạt động.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN19-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN19-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Thiết bị có loại (gồm thiết bị cổng) và tình trạng.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| THIET\_BI | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2).*

---

## Phụ lục A: Quy ước và danh sách chuẩn

### A1. Quy ước đặt mã

* Mã chức năng mở rộng: `CN[nn]` (CN01 đến CN19), ghi ở dòng in nghiêng đầu mỗi khối ở mục 3\.  
* Quy tắc nghiệp vụ của chức năng mở rộng: `BR-CN[nn]-[nn]` (ví dụ BR-CN01-01).  
* Quy tắc nghiệp vụ: `BR[số KB]-[nn]` (ví dụ BR2-01 là quy tắc 1 của KB2).  
* Mã lỗi ngoại lệ: `E[số KB]-[nn]` (ví dụ E2-01).  
* Ràng buộc ngữ nghĩa phát sinh: `RC[số KB]-[nn]` (ví dụ RC2-01).  
* Tên thực thể và bảng: viết hoa, snake case (ví dụ `HOI_VIEN`). Tên thuộc tính: PascalCase (ví dụ `MaHV`, `NgayHetHan`).

### A2. Danh sách chuẩn

* Tác nhân: Hội viên, PT, Lễ tân, Nhân viên bán hàng, Kỹ thuật viên Spa, Quản lý chi nhánh, Giám đốc, Hệ thống cổng.  
* Thao tác dữ liệu: SELECT, INSERT, UPDATE, DELETE, COMMIT, ROLLBACK.  
* Loại ràng buộc: Miền giá trị, Khóa và liên bộ, Tham chiếu, Liên thuộc tính, Liên quan hệ.
