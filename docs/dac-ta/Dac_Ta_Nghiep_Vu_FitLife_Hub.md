# **Đặc Tả Quy Trình Nghiệp Vụ Hệ Thống Quản Lý Chuỗi Phòng Tập \- FitLife Hub**

## Mục lục

- [1\. Tổng quan](#1-tổng-quan)  
  - [1.1 Phạm vi và các quyết định](#11-phạm-vi-và-các-quyết-định)  
  - [1.2 Sơ đồ nghiệp vụ tổng quan](#12-sơ-đồ-nghiệp-vụ-tổng-quan)  
  - [1.3 Bảng phân chia kịch bản](#13-bảng-phân-công-8-kịch-bản)  
  - [1.4 Tham số cốt lõi của Bảng giả định chung](#14-tham-số-cốt-lõi-của-bảng-giả-định-chung)  
  - [1.5 Mô tả quy trình và chính sách nền theo phân hệ](#15-mô-tả-quy-trình-và-chính-sách-nền-theo-phân-hệ)  
- [2\. Đặc tả nghiệp vụ trọng điểm](#2-đặc-tả-nghiệp-vụ-trọng-điểm)  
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
* Spa có lịch hẹn riêng, quản lý theo kỹ thuật viên Spa; dịch vụ Spa chỉ cung cấp theo hình thức vé Spa lẻ (mỗi lần sử dụng là 1 hóa đơn riêng, không có gói Spa dài hạn theo tháng). GroupX là quyền lợi nằm trong gói Trọn gói, không bán riêng và không đặt lịch theo buổi.  
* Vai trò: Hội viên, PT, Lễ tân, Nhân viên bán hàng, Kỹ thuật viên Spa, Quản lý chi nhánh, Giám đốc (Ban giám đốc).
* Hệ thống chỉ lưu thông tin định danh. Thông tin nhận diện khuôn mặt và thông tin thẻ thanh toán của hội viên không nằm trong phạm vi của hệ thống.
* Cổng kiểm soát chỉ ghi nhận lượt vào (không ghi nhận lượt ra); tỷ lệ lấp đầy phòng tập được ước lượng dựa trên thời gian lưu lại trung bình (1,5 giờ).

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

Các tham số dưới đây là giả định của nhóm, dùng để mô phỏng quy mô vận hành của FitLife Hub và làm cơ sở tính tần suất truy vấn. Mọi con số tần suất trong đặc tả đều được tính từ các tham số này.

Nhóm 1. Quy mô và hành vi hội viên

| Tham số | Giá trị |
| :---- | :---- |
| Số chi nhánh | 12 |
| Số hội viên hoạt động toàn hệ thống | 36.000 (khoảng 3.000 mỗi chi nhánh) |
| Số buổi tập trung bình mỗi hội viên | 3,5 buổi mỗi tuần |
| Tỷ lệ lượt check-in trong khung 17h-20h | 65% số lượt trong ngày |
| Hệ số đỉnh | 3 đến 5 lần so với trung bình |
| Thời gian ở lại phòng tập | khoảng 1,5 giờ mỗi lượt |
| Sức chứa tối đa mỗi chi nhánh | khoảng 600 người cùng lúc |

Nhóm 2. Hóa đơn

| Tham số | Giá trị |
| :---- | :---- |
| Số hóa đơn mỗi ngày toàn hệ thống | 960 đến 1.240; giá trị dùng để tính toán là 1.100 |
| Đăng ký mới và gia hạn gói hội viên | 150 đến 200 giao dịch mỗi ngày |
| Mua gói PT | 30 đến 50 giao dịch mỗi ngày |
| Bán lẻ F&B và thực phẩm bổ sung | 600 đến 750 giao dịch mỗi ngày |
| Vé Spa lẻ (mỗi lịch hẹn Spa một hóa đơn riêng) | 180 đến 240 giao dịch mỗi ngày |
| Hội viên mới đăng ký tại quầy | khoảng 50 mỗi ngày (khoảng 4 mỗi chi nhánh) |
| Gia hạn trực tuyến | khoảng 30% số giao dịch gia hạn, khoảng 40 giao dịch mỗi ngày |

Nhóm 3. PT

| Tham số | Giá trị |
| :---- | :---- |
| Tỷ lệ hội viên có gói PT 1-1 còn hiệu lực | 12% (4.320 hội viên) |
| Số buổi PT trung bình | 2,5 buổi mỗi tuần mỗi hội viên |
| Định mức giảng dạy | 4 ca mỗi ngày mỗi PT, mỗi ca 60 phút |
| Số PT toàn hệ thống | 384 (32 mỗi chi nhánh) |
| Tỷ lệ lịch hẹn PT bị hủy | 10% |
| Số lượt điều chuyển PT giữa chi nhánh | 1% đến 2% số PT mỗi tháng (khoảng 4 đến 8 PT) |
| Hội viên đánh giá PT sau buổi tập | khoảng 40% số ca hoàn thành |
| Đo chỉ số thể hình (InBody) | mỗi hội viên có gói PT một lần mỗi tuần |
| PT xem lịch dạy trên ứng dụng | 3 lượt mỗi ngày mỗi PT |
| PT xem danh sách học viên đang phụ trách | 2 lượt mỗi ngày mỗi PT |
| PT xem hiệu suất và hoa hồng tạm tính | 1 lượt mỗi tuần mỗi PT |

Nhóm 4. Spa

| Tham số | Giá trị |
| :---- | :---- |
| Số lịch hẹn Spa mỗi ngày | 180 đến 240 (khoảng 15 đến 20 mỗi chi nhánh) |
| Số kỹ thuật viên Spa | 48 (4 mỗi chi nhánh); mỗi người nhận khoảng 4 đến 5 lịch hẹn mỗi ngày, mỗi ca 60 phút |
| Tỷ lệ lịch hẹn Spa bị hủy | 10% (khoảng 20 đến 24 lượt mỗi ngày) |

Nhóm 5. Hội viên tra cứu, Loyalty, bán lẻ và kho

| Tham số | Giá trị |
| :---- | :---- |
| Hội viên mở ứng dụng để tra cứu | 20% số hội viên (7.200 người) mỗi ngày, mỗi người 1 đến 2 lượt |
| Đổi điểm lấy voucher | khoảng 40 lượt mỗi ngày |
| Lễ tân tra cứu nhanh tình trạng gói | khoảng 300 lượt mỗi ngày (khoảng 25 mỗi chi nhánh) |
| Nhân viên bán hàng tra cứu tồn kho | khoảng 1.000 lượt mỗi ngày |
| Nhập kho và điều chỉnh tồn | 12 phiếu mỗi ngày (mỗi chi nhánh một phiếu), khoảng 10 dòng sản phẩm mỗi phiếu |

Nhóm 6. Báo cáo của Ban quản lý

| Tham số | Giá trị |
| :---- | :---- |
| Báo cáo đóng ca và doanh thu chi nhánh | 2 lần mỗi ngày mỗi chi nhánh (24 lượt mỗi ngày) |
| Báo cáo tổng hợp vận hành toàn chuỗi | 1 lần mỗi ngày, chạy lúc 00:00 |
| Báo cáo tài chính, KPI, hoa hồng PT theo tháng | 5 đến 10 báo cáo nặng, chạy vào ngày đầu tiên mỗi tháng |
| Báo cáo tức thời (ad-hoc) từ cấp quản lý | 40 đến 60 lượt mỗi ngày |

### 1.5 Mô tả quy trình và chính sách nền theo phân hệ

*Tác giả: Huy, Vỹ, Quyên, Mỹ (mỗi người viết phần của mình) | Người review: theo cặp cố định*

#### 1.5.1.1 Danh mục dịch vụ và loại gói

* **Mô tả:**
  * FitLife Hub cung cấp các dịch vụ: Gym, Yoga, GroupX, PT 1-1, Spa/Sauna. Gym, Yoga, GroupX và Sauna được bán chung trong gói Trọn gói. GroupX là một quyền lợi của gói, không đặt lịch theo buổi. PT 1-1 là gói riêng, bán kèm theo hội viên đã có gói Trọn gói. Vé Spa lẻ được mua riêng theo nhu cầu, mỗi lần bán tạo một hóa đơn riêng.
  * Thời hạn của gói tính theo tháng (1, 3, 6 hoặc 12 tháng). Giá ghi trong bảng là tổng giá của cả gói, không phải giá mỗi tháng.
  * Danh mục gói:

| Loại gói | Thời hạn | Phạm vi sử dụng | Giá cả gói (VNĐ) | Quy đổi mỗi tháng (VNĐ) |
| :---- | :---- | :---- | :---- | :---- |
| Trọn gói | 1 tháng | Toàn hệ thống | 499.000 | 499.000 |
| Trọn gói | 3 tháng | Toàn hệ thống | 1.199.000 | khoảng 399.700 |
| Trọn gói | 6 tháng | Toàn hệ thống | 1.949.000 | khoảng 324.800 |
| Trọn gói | 12 tháng | Toàn hệ thống | 2.699.000 | khoảng 224.900 |
| PT 1-1 | 12 buổi | 1 chi nhánh | 4.199.000 | không áp dụng |
| PT 1-1 | 24 buổi | 1 chi nhánh | 6.999.000 | không áp dụng |
| PT 1-1 | 36 buổi | 1 chi nhánh | 8.799.000 | không áp dụng |
| Vé Spa lẻ | 1 lượt | 1 chi nhánh | 399.000 | không áp dụng |

  * Quyền lợi của gói Trọn gói: sử dụng Gym, Yoga, GroupX và Sauna. Gói Trọn gói không bao gồm buổi PT 1-1 và không bao gồm lịch hẹn Spa có kỹ thuật viên.

* **Quy tắc / chính sách:**
  * Thời hạn gói Trọn gói chỉ nhận một trong các giá trị 1, 3, 6, 12 tháng. Ngày hết hạn bằng ngày bắt đầu cộng số tháng của gói.
  * Hội viên có gói Trọn gói còn hiệu lực được dùng Gym, Yoga, GroupX và Sauna không giới hạn số lần. 
  * Việc đặt lịch hẹn Spa và buổi PT 1-1 không nằm trong quyền lợi trọn gói.
  * Hội viên có gói Trọn gói được tham gia lớp GroupX mà không cần đặt chỗ theo buổi.
  * Gói PT 1-1 là gói riêng.
  * Vé Spa lẻ bán theo lượt, chỉ bán nội bộ hệ thống (là hội viên).
  * Một hội viên có thể có nhiều đăng ký gói tại cùng thời điểm.
  * Hệ thống không hỗ trợ trừ tiền định kỳ tự động. Muốn kéo dài thời hạn, hội viên gia hạn thủ công tại quầy hoặc trực tuyến.
 
* **Thực thể liên quan:** GOI\_DICH\_VU, DANG\_KY\_GOI

#### 1.5.1.2 Quy trình đăng ký hội viên, cấp thẻ và mã QR, theo dõi thời hạn

* **Mô tả:**
  * Lễ tân đăng ký hội viên mới tại quầy. Các bước của luồng tổng quát:
    * Bước 1. Lễ tân thu thập thông tin của khách: họ tên, ngày sinh, số điện thoại, email, CCCD. Các thủ tục giấy (hợp đồng, cam kết) thực hiện ngoài hệ thống và không lưu trong cơ sở dữ liệu.
    * Bước 2. Hệ thống kiểm tra CCCD, số điện thoại, email chưa tồn tại, sau đó tạo mã hội viên.
    * Bước 3. Hội viên mua gói đầu tiên.
    * Bước 4. Sau khi thanh toán, hệ thống tạo đăng ký gói và cấp thẻ hoặc mã QR gắn với hội viên. Thẻ vật lý và mã QR trên ứng dụng dùng chung một mã định danh.
    * Bước 5. Hội viên đăng nhập ứng dụng để xem trạng thái gói, ngày hết hạn và số buổi PT còn lại.
  * Trạng thái của đăng ký gói gồm: đang hoạt động, hết hạn, hủy. Trạng thái của thẻ gồm: hoạt động, khóa.
  
* **Quy tắc / chính sách:**
  * Họ tên, ngày sinh, số điện thoại và CCCD là bắt buộc khi đăng ký. Email là tùy chọn; nếu có cung cấp Email thì Email không được trùng với hội viên khác.
  * CCCD, số điện thoại không được trùng giữa các hội viên.
  * Hội viên phải đủ 16 tuổi trở lên.
  * Mỗi hội viên được cấp một mã định danh duy nhất dùng chung cho cả thẻ vật lý và mã QR trên ứng dụng; mỗi mã định danh gắn với đúng một hội viên.
  * Mỗi hội viên có tối đa một thẻ ở trạng thái hoạt động tại một thời điểm.
  * Thẻ chỉ nhận các giá trị hoạt động, khóa.
  * Chỉ nhận các giá trị đang hoạt động, hết hạn, hủy.
  * Ngày bắt đầu không nhỏ hơn ngày mua; ngày hết hạn lớn hơn ngày bắt đầu.
  * Chỉ cấp thẻ cho hội viên khi có ít nhất một đăng ký gói đã thanh toán.

* **Thực thể liên quan:** HOI\_VIEN, THE\_HOI\_VIEN, DANG\_KY\_GOI

#### 1.5.1.3 Quản lý thông tin kỹ thuật viên Spa

* **Mô tả:**
  * Kỹ thuật viên Spa là nhân sự thực hiện các dịch vụ Spa, Sauna và phục hồi cơ theo lịch hẹn. Kỹ thuật viên là thực thể con của nhân sự: các thông tin chung (họ tên, ngày sinh, CCCD, số điện thoại, chi nhánh công tác, lịch sử điều chuyển) do nhân sự quản lý.
  * Thông tin riêng của kỹ thuật viên: chuyên môn có thể có nhiều chuyên môn.
  * Số lượng kỹ thuật viên theo Bảng giả định chung: 48 người, 4 người mỗi chi nhánh.
  * Số khách phục vụ trong tháng không lưu trong cơ sở dữ liệu; hệ thống tính khi cần từ lịch sử cuộc hẹn spa.
  * Quản lý chi nhánh cập nhật thông tin kỹ thuật viên.

* **Quy tắc / chính sách:**
  * Kỹ thuật viên chỉ nhận lịch hẹn Spa tại chi nhánh mình đang công tác tại ngày hẹn.
  * Mỗi kỹ thuật viên trong một ngày và một ca chỉ nhận tối đa một lịch hẹn chưa hủy.

* **Thực thể liên quan:** KY\_THUAT\_VIEN, NHAN\_SU

#### 1.5.2.1 \[Vỹ\] Quản lý thông tin HLV

* **Mô tả:** Quản lý hồ sơ huấn luyện viên/PT gồm chuyên môn, chứng chỉ nghề nghiệp, trạng thái làm việc và chi nhánh công tác hiện tại. Huấn luyện viên là một loại nhân sự, kế thừa thông tin cá nhân, chức vụ và lịch sử điều chuyển từ hồ sơ nhân sự.
* **Quy tắc / chính sách:**
  * Một huấn luyện viên phải có hồ sơ nhân sự hợp lệ và được phân công vai trò PT/HLV.
  * Một huấn luyện viên có thể có nhiều chuyên môn và chứng chỉ; chứng chỉ được dùng để phân công ca dạy phải còn hiệu lực.
  * Chi nhánh làm việc hiện tại của huấn luyện viên được xác định theo lịch sử công tác hoặc điều chuyển.
  * Khi tính hiệu suất hoặc hoa hồng, phải xác định chi nhánh nơi huấn luyện viên công tác tại thời điểm diễn ra buổi tập.
* **Thực thể liên quan:** HUAN\_LUYEN\_VIEN, CHUYEN\_MON, NHAN\_SU

#### 1.5.2.2 \[Vỹ\] Quy định đặt, hủy lịch PT và khung giờ ca

* **Mô tả:** Lịch PT 1-1 sử dụng các khung giờ ca cố định, mỗi ca kéo dài 60 phút. Các khung giờ này được dùng thống nhất khi đặt lịch, hủy lịch, xác nhận hoàn thành buổi tập và kiểm tra trùng lịch. Khi hội viên đặt hoặc hủy lịch, hệ thống kiểm tra số buổi PT còn lại trong gói và trạng thái lịch hẹn.
* **Quy tắc / chính sách:**
  * Mỗi ca dạy kéo dài 60 phút.
  * Một huấn luyện viên trong cùng một ngày và một ca chỉ có tối đa một lịch hẹn chưa hủy.
  * Hội viên chỉ được đặt lịch khi có gói PT còn hiệu lực và còn số buổi PT khả dụng.
  * Số buổi PT chỉ giảm khi buổi tập được xác nhận hoàn thành và không được âm.
  * Hội viên chỉ được hủy lịch trước giờ bắt đầu ca tối thiểu 2 giờ. Yêu cầu hủy trễ bị từ chối hoặc chuyển sang quy trình xử lý thủ công.
* **Thực thể liên quan:** CA\_DAY, LICH\_HEN\_PT, DANG\_KY\_GOI

#### 1.5.3.1 \[Quyên\] Quản lý kho hàng bán lẻ theo chi nhánh

* **Mô tả:** Mỗi chi nhánh có một quầy bán lẻ thực phẩm bổ sung và phụ kiện tập luyện (whey protein, nước khoáng, thanh năng lượng, bình nước, thảm yoga). Danh mục sản phẩm dùng chung toàn chuỗi: mỗi sản phẩm có mã SP, tên, một danh mục (DANH\_MUC\_SP) và giá bán. Số lượng tồn kho được quản lý riêng cho từng chi nhánh, theo từng cặp (chi nhánh, sản phẩm). Hàng về chi nhánh được ghi bằng phiếu kho loại Nhập, nhân viên bán hàng lập phiếu kho loại Điều chỉnh phải có ghi lý do. 
* **Quy tắc / chính sách:**  
  * **Danh mục sản phẩm:** Mã SP là duy nhất trên toàn chuỗi. Mỗi sản phẩm thuộc đúng một danh mục, một danh mục gồm nhiều sản phẩm.  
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

*Tác giả: Vũ Việt Huy | Người review: Trần Thái Vỹ | Task Jira: [mã task]*

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Xác thực hội viên và ghi nhận lượt check-in qua mã QR tại cổng kiểm soát.
* **Mô tả:** Hội viên quét mã QR tại cổng. Hệ thống kiểm tra hiệu lực gói tập, ghi lịch sử vào và mở cổng. Nghiệp vụ phải đáp ứng trong khung 17h-20h mà mỗi lượt xác thực vẫn dưới 50 ms. Hệ thống chỉ ghi nhận lượt vào, không ghi nhận lượt ra.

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

* **BR1-01:**
  * Hội viên chỉ được vào khi có ít nhất một đăng ký gói còn hiệu lực tại thời điểm quét.
* **BR1-02:**
  * Thẻ ở trạng thái khóa thì không được dùng để vào. 
* **BR1-03:**
  * Mỗi lượt vào hợp lệ tạo đúng một lượt check-in.
* **BR1-04:**
  * Mỗi lượt check-in thuộc về đúng một hội viên, một chi nhánh và một thiết bị cổng.
* **BR1-05:**  
  * Một hội viên có thể có nhiều lượt check-in.
* **BR1-06:** 
  * Mỗi hội viên không giới hạn tối đa số lượt check-in tại mỗi chi nhánh.

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**

  1. Hội viên quét mã QR; thiết bị cổng gửi mã QR và mã thiết bị đến hệ thống.
  2. BEGIN TRANSACTION.
  3. SELECT `THE_HOI_VIEN` theo mã QR: lấy MaHV và trạng thái thẻ.
  4. Kiểm tra BR1-02: thẻ không bị khóa.
  5. SELECT `DANG_KY_GOI` theo MaHV: tìm đăng ký còn hiệu lực tại ngày hiện tại.
  6. SELECT `THIET_BI`: xác định chi nhánh của thiết bị cổng.
  7. INSERT `LICH_SU_CHECKIN` (MaHV, MaCN, MaThietBi, GioVao).
  8. COMMIT TRANSACTION. Hệ thống trả kết quả "hợp lệ" cho cổng.
  9. Nghiệp vụ kết thúc.

* **5.2 Luồng rẽ nhánh (nếu có)**

  * Không có.

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E1-01 | Mã QR không tồn tại hoặc thẻ bị khóa (BR1-02) | ROLLBACK TRANSACTION; từ chối, không ghi lịch sử, không mở cổng | "Thẻ không hợp lệ" |
| E1-02 | Không có đăng ký còn hiệu lực (BR1-01) | ROLLBACK TRANSACTION; từ chối | "Gói tập đã hết hạn" |
| E1-03 | Lỗi khi ghi `LICH_SU_CHECKIN` | ROLLBACK TRANSACTION; không mở cổng | "Hệ thống tạm thời gián đoạn, liên hệ lễ tân" |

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

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số lượt check-in mỗi ngày (toàn hệ thống) | 36.000 hội viên x 3,5 buổi mỗi tuần / 7 | 18.000 |
| Số lượt check-in mỗi ngày (mỗi chi nhánh) | 18.000 / 12 chi nhánh | 1.500 |
| Số lượt trong khung 17h-20h (toàn hệ thống) | 18.000 x 65% | khoảng 11.700 |
| Số lượt mỗi giờ trong khung cao điểm | 11.700 / 3 giờ | khoảng 3.900 |
| Số lượt mỗi giờ trong khung cao điểm (mỗi chi nhánh) | 3.900 / 12 chi nhánh | khoảng 325 |
| Số lượt mỗi giây (trung bình cao điểm) | 11.700 / 10.800 giây | khoảng 1,08 |
| Số lượt mỗi giây (đỉnh) | 1,08 x hệ số đỉnh 3 đến 5 | khoảng 3 đến 5,4 |
| Số thao tác đọc mỗi ngày (kiểm tra thẻ và đăng ký gói) | 1 lượt đọc x 18.000 lượt | 18.000 lượt kiểm tra |
| Số thao tác ghi mỗi ngày | 1 dòng log x 18.000 lượt | 18.000 dòng |
| Số dòng log mới mỗi tháng | 18.000 x 30 | khoảng 540.000 |
| Số dòng log của bảng thử nghiệm (3 tháng) | 18.000 x 90 | khoảng 1,6 triệu |

* **8.3 Thời gian phản hồi mục tiêu**
  * Dưới 50 ms mỗi lượt xác thực.

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOI\_VIEN | MaHV (PK), HoTen |
| THE\_HOI\_VIEN | MaThe (PK), MaQR, MaHV (FK), TrangThai |
| DANG\_KY\_GOI | MaDK (PK), MaHV (FK), MaGoi (FK), NgayBatDau, NgayHetHan, TrangThai |
| LICH\_SU\_CHECKIN | MaCheckIn (PK), MaHV (FK), MaCN (FK), MaThietBi (FK), GioVao |
| THIET\_BI | MaThietBi (PK), MaCN (FK), Loai |

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC1-01 Check-in cần đăng ký còn hiệu lực**
  * **Loại:** Liên quan hệ
  * **Nội dung:** Một dòng `LICH_SU_CHECKIN` chỉ được tạo khi hội viên có đăng ký còn hiệu lực tại GioVao.
  * **Cách xử lý dự kiến:** Stored procedure.
* **RC1-02 Trạng thái thẻ**
  * **Loại:** Miền giá trị
  * **Nội dung:** TrangThai của thẻ thuộc tập giá trị được định nghĩa (đang hoạt động, khóa).
  * **Cách xử lý dự kiến:** CHECK theo danh sách.

#### 11\. Ghi chú định hướng Giai đoạn 2

* Chỉ mục để tra thẻ theo mã QR và tra đăng ký theo hội viên và ngày hết hạn.
* Cân nhắc phân vùng `LICH_SU_CHECKIN` theo tháng.
* Bảng LICH\_SU\_CHECKIN chỉ INSERT, không UPDATE, nên không phát sinh tranh chấp khóa cập nhật với các báo cáo (liên quan Bài toán 3).
* Hệ thống không ghi giờ ra; tỷ lệ lấp đầy ở KB5 là ước lượng theo thời gian ở lại trung bình 1,5 giờ (mục 3.3 của Bảng giả định chung), ghi rõ đây là giả định trong báo cáo.
* Kịch bản đo cần mô phỏng tải dồn (nhiều phiên quét cùng lúc), không chỉ tải trung bình.
* Chỉ số đo: số trang đọc (logical reads) và thời gian mỗi lượt xác thực.

---

### Kịch Bản 2: Đặt lịch hẹn PT 1-1 và chống xung đột lịch (Overbooking)

*Người phụ trách: Vỹ | Người review: Huy  | Task Jira: \[mã task\]*

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Đặt lịch hẹn PT 1-1 và chống xung đột lịch (Overbooking)  
* **Mô tả:** Hội viên đặt hoặc hủy lịch PT 1-1 theo huấn luyện viên, chi nhánh, ngày và ca dạy. Hệ thống kiểm tra lịch trống, số buổi còn lại trong gói PT và ngăn hai hội viên cùng đặt một huấn luyện viên trong cùng một ca.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** PT (người được đặt lịch)

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 Hội viên đã xác thực**
  * Tài khoản đang đăng nhập phải xác định được hội viên thực hiện đặt hoặc hủy lịch.
* **3.2 Gói PT hợp lệ**
  * Hội viên có gói PT đang hiệu lực và còn số buổi PT khả dụng.
* **3.3 Huấn luyện viên và ca dạy hợp lệ**
  * Huấn luyện viên đang làm việc tại chi nhánh được chọn vào ngày tập; ca dạy được chọn tồn tại trong danh mục ca cố định.
* **3.4 Lịch hẹn cần hủy**
  * Khi hủy lịch, lịch hẹn phải thuộc hội viên đang đăng nhập và đang ở trạng thái “Đã đặt”.

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR2-01**
  * Hội viên chỉ được đặt lịch khi có gói PT còn hiệu lực và còn số buổi PT khả dụng.
* **BR2-02**
  * Mỗi ca dạy có khung giờ cố định và kéo dài 60 phút.
* **BR2-03**
  * Một huấn luyện viên trong cùng một ngày và một ca chỉ có tối đa một lịch hẹn chưa hủy.
* **BR2-04**
  * Hội viên chỉ được hủy lịch trước giờ bắt đầu ca tối thiểu 2 giờ; yêu cầu hủy trễ bị từ chối hoặc chuyển sang quy trình xử lý thủ công.
* **BR2-05**
  * Số buổi PT chỉ giảm khi buổi tập được xác nhận hoàn thành và không được âm.

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. Hội viên chọn chi nhánh, huấn luyện viên, ngày tập và ca dạy.
  2. SELECT `HOI_VIEN` và `DANG_KY_GOI` theo hội viên đang đăng nhập để kiểm tra gói PT còn hiệu lực và số buổi còn lại theo BR2-01.
  3. SELECT `HUAN_LUYEN_VIEN`, thông tin công tác của huấn luyện viên và `CA_DAY` để kiểm tra huấn luyện viên, chi nhánh, ngày tập và ca dạy theo BR2-02.
  4. BEGIN TRANSACTION; SELECT `LICH_HEN_PT` theo huấn luyện viên, ngày tập và ca dạy để kiểm tra BR2-03.
  5. INSERT `LICH_HEN_PT` gồm hội viên, huấn luyện viên, gói PT, chi nhánh, ngày tập, ca dạy và trạng thái “Đã đặt”.
  6. COMMIT. Hệ thống trả thông tin lịch hẹn cho hội viên.
  7. Nghiệp vụ kết thúc.


* **5.2 Luồng rẽ nhánh (nếu có)**  
    
  1. Hội viên chọn một lịch hẹn PT cần hủy.
  2. BEGIN TRANSACTION; SELECT `LICH_HEN_PT` và `CA_DAY` để kiểm tra lịch hẹn thuộc hội viên, đang ở trạng thái “Đã đặt” và còn đủ thời gian hủy theo BR2-04.
  3. UPDATE `LICH_HEN_PT`: chuyển trạng thái sang “Hủy” và ghi thời điểm hủy.
  4. COMMIT. Hệ thống trả kết quả hủy lịch; số buổi PT không thay đổi vì chỉ giảm khi hoàn thành theo BR2-05.

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E2-01 | Hội viên không có gói PT còn hiệu lực hoặc không còn số buổi PT (BR2-01) | Từ chối, không ghi dữ liệu | “Gói PT không còn buổi khả dụng” |
| E2-02 | Huấn luyện viên đã có lịch hẹn chưa hủy trong ngày và ca được chọn (BR2-03) | ROLLBACK | “Khung giờ này của huấn luyện viên đã được đặt” |
| E2-03 | Huấn luyện viên, chi nhánh, ngày tập hoặc ca dạy không hợp lệ | Từ chối, không ghi dữ liệu | “Thông tin lịch hẹn không hợp lệ” |
| E2-04 | Lịch hẹn không thuộc hội viên, đã hủy hoặc hủy muộn (BR2-04) | ROLLBACK | “Không thể hủy lịch hẹn này” |
| E2-05 | Hai yêu cầu cùng đặt một huấn luyện viên trong cùng ca hoặc lỗi ghi lịch hẹn | ROLLBACK | “Không thể ghi nhận lịch hẹn, vui lòng chọn ca khác” |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**
  * Khi đặt lịch thành công, `LICH_HEN_PT` có thêm một lịch hẹn ở trạng thái “Đã đặt”. Khi hủy thành công, trạng thái lịch hẹn được chuyển sang “Hủy” và có thời điểm hủy.
* **7.2 Thất bại**
  * Không có lịch hẹn mới hoặc thay đổi trạng thái nào được ghi; số buổi PT còn lại giữ nguyên.
* **7.3 Bảng không được thay đổi**
  * `HOI_VIEN`, `DANG_KY_GOI`, `HUAN_LUYEN_VIEN`, `CA_DAY` và `CHI_NHANH` chỉ được đọc trong nghiệp vụ này.

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOI\_VIEN | Đọc | Xác định hội viên đang đặt hoặc hủy lịch |
| DANG\_KY\_GOI | Đọc | Kiểm tra gói PT còn hiệu lực và số buổi PT khả dụng |
| HUAN\_LUYEN\_VIEN | Đọc | Kiểm tra huấn luyện viên đang làm việc |
| CA\_DAY | Đọc | Kiểm tra ca dạy cố định và thời điểm bắt đầu ca |
| CHI\_NHANH | Đọc | Kiểm tra chi nhánh diễn ra buổi tập |
| LICH\_HEN\_PT | Đọc/Ghi | Kiểm tra trùng lịch; tạo lịch hẹn hoặc chuyển trạng thái sang hủy |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lịch hẹn thành công mỗi ngày | 4.320 hội viên có gói PT x 2,5 buổi mỗi tuần / 7 | khoảng 1.540 |
| Số lượt hủy mỗi ngày | 10% x 1.540 | khoảng 150 |
| Số thao tác đặt/hủy trong 17h-20h | (1.540 lịch hẹn thành công + 150 lượt hủy) x 65% | khoảng 1.100 |

* **8.3 Thời gian phản hồi mục tiêu**
  * Kiểm tra và ghi lịch hẹn hoặc hủy lịch dưới 500 ms trong điều kiện dữ liệu mô phỏng của Giai đoạn 2; không được tạo hai lịch chưa hủy cho cùng một huấn luyện viên, ngày và ca.

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOI\_VIEN | MaHV (PK), HoTen, TrangThai |
| DANG\_KY\_GOI | MaDangKy (PK), MaHV, MaGoi, SoBuoiPTConLai, NgayBatDau, NgayHetHan, TrangThai |
| HUAN\_LUYEN\_VIEN | MaHLV (PK, FK tới NHAN\_SU), TrangThai |
| CA\_DAY | MaCa (PK), GioBatDau, GioKetThuc, ThoiLuongPhut |
| LICH\_HEN\_PT | MaLichPT (PK), MaHV, MaHLV, MaDangKy, MaCa, NgayTap, MaCN, TrangThai, ThoiDiemHuy |
| CHI\_NHANH | MaCN (PK), TenCN, TrangThai |

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC2-01 Không trùng lịch hẹn PT** (từ BR2-03)
  * **Loại:** Khóa và liên bộ
  * **Nội dung:** Một huấn luyện viên trong cùng một ngày và ca chỉ có tối đa một lịch hẹn không ở trạng thái “Hủy”.
  * **Cách xử lý dự kiến:** Chỉ mục UNIQUE có điều kiện trên huấn luyện viên, ngày tập và ca dạy; stored procedure kiểm tra trong cùng giao dịch.
* **RC2-02 Hủy lịch trước giờ ca tối thiểu 2 giờ** (từ BR2-04)
  * **Loại:** Liên thuộc tính
  * **Nội dung:** Thời điểm hủy phải sớm hơn thời điểm bắt đầu ca ít nhất 2 giờ.
  * **Cách xử lý dự kiến:** Stored procedure hoặc trigger đối chiếu ngày tập, giờ bắt đầu ca và thời điểm hủy.
* **RC2-03 Số buổi PT còn lại không âm** (từ BR2-01, BR2-05)
  * **Loại:** Liên thuộc tính
  * **Nội dung:** Số buổi PT còn lại của một gói không được nhỏ hơn 0; lịch hẹn phải tham chiếu đến gói PT của chính hội viên.
  * **Cách xử lý dự kiến:** CHECK kết hợp khóa ngoại và stored procedure xác nhận hoàn thành buổi tập.

#### 11\. Ghi chú định hướng Giai đoạn 2

* Dùng chỉ mục duy nhất có điều kiện cùng khóa trong stored procedure để chặn Overbooking khi nhiều hội viên đồng thời đặt cùng một huấn luyện viên và ca.
* Đo logical reads, thời gian xử lý giao dịch và số yêu cầu bị từ chối trong kịch bản nhiều phiên đồng thời đặt cùng một ca.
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
  * Mỗi gói trong hóa đơn có trong GOI\_DICH\_VU, mỗi sản phẩm có trong SAN\_PHAM và có số lượng tồn lớn hơn 0.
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
| HOA\_DON | MaHD (PK), NgayLap, MaHV (FK, rỗng được), MaNV (FK, rỗng khi trực tuyến), MaCN (FK), KenhBan, PhuongThucTT, TongTien, ThanhTien, GiamGia, MaDoi (FK, rỗng được, duy nhất khi khác rỗng) |
| CHI\_TIET\_HOA\_DON | MaCTHD (PK), MaHD (FK), MaGoi (FK, rỗng được), MaSP (FK, rỗng được), SoLuong, DonGia |
| TAI\_KHOAN\_LOYALTY | MaTK (PK), MaHV (FK, duy nhất), MaHang (FK), DiemHienTai, TongChiTieu12Thang |
| HANG\_HOI\_VIEN | MaHang (PK), TenHang, ChiTieuTu, ChiTieuDen |
| LICH\_SU\_TICH\_DIEM | MaLSTD (PK), MaTK (FK), LoaiBienDong, SoDiem, MaHD (FK, rỗng được), MaDoi (FK, rỗng được), ThoiGian |
| LICH\_SU\_THAY\_DOI\_HANG | MaLSH (PK), MaTK (FK), MaHangCu (FK), MaHangMoi (FK), NgayDoiHang, MaHD (FK, hóa đơn làm đổi hạng) |
| DOI\_VOUCHER | MaDoi (PK), MaHV (FK), MaUuDai (FK), NgayDoi, HanSuDung |
| UU\_DAI\_VOUCHER | MaUuDai (PK), TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai |
| HOI\_VIEN | MaHV (PK), HoTen, MaCN (FK, chi nhánh đăng ký) |
| NHAN\_SU | MaNV (PK), HoTen, Sdt, MaChucVu (FK),  |
| CHUC\_VU | MaChucVu (PK), TenCV |
| CHI\_NHANH | MaCN (PK), TenCN |
| GOI\_DICH\_VU | MaGoi (PK), TenGoi, GiaTien, LoaiGoi |
| SAN\_PHAM | MaSP (PK), TenSP, MaDM (FK), GiaBan |
| TON\_KHO | MaCN (PK, FK), MaSP (PK, FK), SoLuongTon |
| DANG\_KY\_GOI | MaDK (PK), MaHV (FK), MaGoi (FK), NgayBatDau, NgayHetHan, TrangThai |
| DANH\_MUC\_SP | MaDM (PK), TenDM |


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

* **3.1 PT hợp lệ**
  * Tài khoản đang đăng nhập ánh xạ được tới một HLV/PT trong `HUAN_LUYEN_VIEN` và nhân sự này đang ở trạng thái làm việc.
* **3.2 Có lịch hẹn cần xử lý**
  * `LICH_HEN_PT` tồn tại trong ngày hoặc tuần được chọn và gắn với đúng PT đang thao tác.
* **3.3 Buổi tập đủ điều kiện hoàn thành**
  * Buổi tập cần xác nhận đang ở trạng thái "Đã đặt", chưa bị hủy và gói PT liên quan còn số buổi khả dụng lớn hơn 0.
* **3.4 Dữ liệu tiến độ gắn với đúng học viên**
  * Ghi chú tiến độ và chỉ số thể hình, nếu có, phải gắn với hội viên của chính lịch hẹn được xác nhận.

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR6-01**
  * PT chỉ được tra cứu, xác nhận hoàn thành và cập nhật tiến độ cho các lịch hẹn có `MaHLV` trùng với HLV/PT của tài khoản đang đăng nhập.
* **BR6-02**
  * Một buổi tập chỉ được xác nhận hoàn thành khi đang ở trạng thái "Đã đặt"; lịch đã hủy hoặc đã hoàn thành không được xác nhận lại.
* **BR6-03**
  * Khi buổi tập được xác nhận hoàn thành, số buổi PT còn lại của gói giảm 1 và không được âm.
* **BR6-04**
  * Mỗi lịch hẹn đã hoàn thành có tối đa một dòng `CHI_TIET_BUOI_TAP` ghi nội dung buổi tập và ghi chú tiến độ.
* **BR6-05**
  * Chỉ số thể hình chỉ được thêm/cập nhật cho hội viên của buổi tập đã hoàn thành; các chỉ số định lượng phải nằm trong miền giá trị hợp lệ do nhóm chốt ở lược đồ logic.

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**

  1. PT chọn xem lịch dạy theo ngày hoặc theo tuần.
  2. SELECT `LICH_HEN_PT` theo `MaHLV`, khoảng ngày, trạng thái; JOIN `CA_DAY`, `HOI_VIEN` và `DANG_KY_GOI` để hiển thị ca, học viên và số buổi còn lại.
  3. PT chọn một lịch hẹn để xác nhận hoàn thành và nhập ghi chú tiến độ, chỉ số thể hình nếu có.
  4. BEGIN TRANSACTION; SELECT `LICH_HEN_PT` theo mã lịch hẹn và `MaHLV` để kiểm tra BR6-01, BR6-02.
  5. SELECT/UPDATE `DANG_KY_GOI`: kiểm tra số buổi PT còn lại và trừ 1 buổi theo BR6-03.
  6. UPDATE `LICH_HEN_PT`: chuyển trạng thái sang "Đã hoàn thành", ghi thời điểm xác nhận.
  7. INSERT `CHI_TIET_BUOI_TAP` (MaLichPT, MaHV, MaHLV, ThoiDiemHoanThanh, GhiChuTienDo, NoiDungTap) theo BR6-04.
  8. Nếu PT nhập chỉ số thể hình, INSERT `CHI_SO_THE_HINH` (MaHV, MaHLV, MaLichPT/MaBuoiTap, NgayDo, các chỉ số đo, GhiChu) theo BR6-05.
  9. COMMIT. Hệ thống trả kết quả và cập nhật lại lịch dạy cho PT.
  10. Nghiệp vụ kết thúc.


* **5.2 Luồng rẽ nhánh (nếu có)**

  * **5.2.1 Chỉ tra cứu lịch dạy**
    * Tại bước 2, nếu PT chỉ xem lịch ngày/tuần thì hệ thống chỉ đọc dữ liệu và không mở giao dịch ghi; luồng kết thúc sau khi trả danh sách lịch.
  * **5.2.2 Bổ sung chỉ số sau khi buổi đã hoàn thành**
    * Nếu buổi tập đã ở trạng thái "Đã hoàn thành" và thuộc PT đang thao tác, hệ thống cho phép thêm chỉ số thể hình hoặc cập nhật ghi chú tiến độ mà không trừ thêm số buổi PT còn lại.

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E6-01 | PT truy cập hoặc xác nhận lịch không thuộc mình (BR6-01) | Từ chối, không ghi dữ liệu | "Bạn không có quyền xử lý buổi tập này" |
| E6-02 | Buổi tập không ở trạng thái "Đã đặt" khi xác nhận hoàn thành (BR6-02) | ROLLBACK | "Buổi tập không thể xác nhận hoàn thành" |
| E6-03 | Gói PT không còn buổi khả dụng hoặc trừ buổi làm số buổi âm (BR6-03) | ROLLBACK | "Gói PT không còn buổi khả dụng" |
| E6-04 | Ghi chú/chỉ số thể hình không gắn với buổi đã hoàn thành hoặc sai học viên (BR6-04, BR6-05) | ROLLBACK nếu đang trong giao dịch; không ghi tiến độ/chỉ số | "Dữ liệu tiến độ không hợp lệ" |
| E6-05 | Lỗi đồng thời hoặc lỗi ghi khi cập nhật lịch, gói hoặc chi tiết buổi tập | ROLLBACK | "Hệ thống chưa ghi nhận được buổi tập, vui lòng thử lại" |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**
  * `LICH_HEN_PT` được chuyển sang trạng thái "Đã hoàn thành"; `DANG_KY_GOI` giảm 1 ở số buổi PT còn lại; `CHI_TIET_BUOI_TAP` có thêm hoặc được cập nhật một dòng tiến độ; `CHI_SO_THE_HINH` có thêm dòng nếu PT nhập chỉ số.
* **7.2 Thất bại**
  * Không thay đổi trạng thái lịch, không trừ số buổi PT và không ghi chi tiết buổi tập/chỉ số thể hình.
* **7.3 Bảng không được thay đổi**
  * `HUAN_LUYEN_VIEN`, `HOI_VIEN`, `CA_DAY` chỉ đọc trong nghiệp vụ này.

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | Đọc | Xác định PT đang thao tác và trạng thái làm việc |
| LICH\_HEN\_PT | Đọc/Ghi | Tra cứu lịch dạy, chuyển trạng thái buổi tập sang hoàn thành |
| CA\_DAY | Đọc | Hiển thị khung giờ ca cố định |
| HOI\_VIEN | Đọc | Hiển thị học viên của lịch hẹn |
| DANG\_KY\_GOI | Đọc/Ghi | Kiểm tra và trừ số buổi PT còn lại |
| CHI\_TIET\_BUOI\_TAP | Đọc/Ghi | Ghi nhận hoàn thành, nội dung buổi tập và ghi chú tiến độ |
| CHI\_SO\_THE\_HINH | Đọc/Ghi | Ghi hoặc cập nhật chỉ số thể hình của học viên |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số lượt xác nhận hoàn thành mỗi ngày | bằng số ca PT mỗi ngày | khoảng 1.540 |
| Số lượt tra cứu lịch dạy mỗi ngày | 384 PT x 3 lượt | khoảng 1.150 |
| Số lượt đo chỉ số thể hình mỗi ngày | 4.320 / 7 | khoảng 617 |
| Số thao tác KB6 trong 17h-20h | (1.540 xác nhận + 1.150 tra cứu + 617 đo chỉ số) x 65% | khoảng 2.150 |

* **8.3 Thời gian phản hồi mục tiêu**
  * Tra cứu lịch ngày/tuần dưới 1 giây; giao dịch xác nhận hoàn thành và ghi tiến độ dưới 500 ms trong điều kiện dữ liệu mô phỏng của Giai đoạn 2.

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HUAN\_LUYEN\_VIEN | MaHLV (PK, FK tới NHAN\_SU), TrangThai, MaCNHienTai |
| LICH\_HEN\_PT | MaLichPT (PK), MaHV, MaHLV, MaDangKy, MaCa, NgayTap, MaCN, TrangThai |
| CA\_DAY | MaCa (PK), GioBatDau, GioKetThuc, ThoiLuongPhut |
| CHI\_TIET\_BUOI\_TAP | MaBuoiTap (PK), MaLichPT, MaHV, MaHLV, ThoiDiemHoanThanh, GhiChuTienDo, NoiDungTap |
| CHI\_SO\_THE\_HINH | MaChiSo (PK), MaHV, MaHLV, MaBuoiTap/MaLichPT, NgayDo, CanNang, TyLeMo, KhoiLuongCo, GhiChu |
| HOI\_VIEN | MaHV (PK), HoTen, TrangThai |
| DANG\_KY\_GOI | MaDangKy (PK), MaHV, MaGoi, SoBuoiPTConLai, NgayBatDau, NgayHetHan, TrangThai |

*Các thực thể trên là gợi ý từ kế hoạch; thêm hoặc bớt theo thực tế. Thực thể dùng chung chỉ tham chiếu, không tự thêm thuộc tính (mục 6.2 của kế hoạch).*

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC6-01 PT chỉ xử lý buổi của chính mình** (từ BR6-01)
  * **Loại:** Liên quan hệ
  * **Nội dung:** `LICH_HEN_PT.MaHLV` phải trùng với HLV/PT của tài khoản thao tác khi xác nhận hoặc cập nhật tiến độ.
  * **Cách xử lý dự kiến:** Stored procedure kiểm tra quyền theo tài khoản đăng nhập.
* **RC6-02 Chuyển trạng thái buổi tập hợp lệ** (từ BR6-02, BR6-04)
  * **Loại:** Miền giá trị và liên bộ
  * **Nội dung:** Chỉ cho phép chuyển từ "Đã đặt" sang "Đã hoàn thành"; mỗi `MaLichPT` có tối đa một dòng `CHI_TIET_BUOI_TAP`.
  * **Cách xử lý dự kiến:** CHECK trạng thái, UNIQUE trên `CHI_TIET_BUOI_TAP.MaLichPT`, stored procedure cập nhật trạng thái.
* **RC6-03 Số buổi PT còn lại không âm** (từ BR6-03)
  * **Loại:** Liên thuộc tính
  * **Nội dung:** Sau khi xác nhận hoàn thành, `DANG_KY_GOI.SoBuoiPTConLai` không được nhỏ hơn 0.
  * **Cách xử lý dự kiến:** CHECK kết hợp stored procedure/triggers để trừ buổi trong cùng giao dịch.
* **RC6-04 Chỉ số thể hình thuộc đúng học viên của buổi tập** (từ BR6-05)
  * **Loại:** Tham chiếu và liên quan hệ
  * **Nội dung:** `CHI_SO_THE_HINH.MaHV` phải trùng với hội viên của `LICH_HEN_PT`/`CHI_TIET_BUOI_TAP` được tham chiếu.
  * **Cách xử lý dự kiến:** FK và trigger/stored procedure kiểm tra liên bảng.

#### 11\. Ghi chú định hướng Giai đoạn 2

* Ưu tiên chỉ mục theo `(MaHLV, NgayTap, MaCa, TrangThai)` cho truy vấn lịch ngày/tuần của PT.
* Giao dịch xác nhận hoàn thành cần khóa đúng dòng `LICH_HEN_PT` và `DANG_KY_GOI` để tránh trừ buổi hai lần khi thao tác lặp.
* Chỉ mục theo `(MaHV, NgayDo)` cho `CHI_SO_THE_HINH` để tra cứu diễn biến chỉ số theo thời gian.
* Chỉ số sẽ đo ở Giai đoạn 2: logical reads của truy vấn lịch tuần, thời gian commit khi xác nhận hoàn thành, số lỗi cạnh tranh khi hai thao tác cùng xử lý một lịch hẹn.

---

### Kịch Bản 7: Hội viên tra cứu lịch sử tập luyện, đánh giá PT và kiểm tra số buổi còn lại

*Người phụ trách: Huy | Người review: Vỹ* 

#### 1\. Tên nghiệp vụ và mô tả ngắn


#### 2\. Tác nhân (Actors)


#### 3. Tiền điều kiện (Pre-conditions)

* **3.1 Tài khoản đã xác thực:**
  * Hội viên đã đăng nhập thành công vào ứng dụng di động FitLife Hub (hệ thống có `MaHV` hợp lệ từ phiên làm việc).
* **3.2 Buổi tập đủ điều kiện đánh giá:**
  * Đối với thao tác đánh giá PT: Buổi tập phải có trạng thái đã hoàn thành (tồn tại bản ghi trong `CHI_TIET_BUOI_TAP`) và chưa từng có bản ghi đánh giá trước đó trong `DANH_GIA_PT`.

#### 4. Quy tắc nghiệp vụ (Business Rules)

* **BR7-01**
  * Hội viên chỉ được phép tra cứu lịch sử check-in, thông tin gói tập, lịch tập PT và chỉ số InBody thuộc về chính hồ sơ của mình.
* **BR7-02**
  * Mỗi đánh giá thuộc về đúng một buổi tập đã hoàn thành, do đúng PT hướng dẫn buổi tập đó và do đúng hội viên tham gia buổi tập thực hiện.
* **BR7-03**
  * Mỗi buổi tập đã hoàn thành chỉ được đánh giá tối đa một lần.


#### 5. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính (Tra cứu thông tin cá nhân):**
  1. Hội viên mở màn hình hoạt động cá nhân trên ứng dụng di động.
  2. SELECT `DANG_KY_GOI` WHERE `MaHV = :MaHV` AND `TrangThai = 'Đang hoạt động'`: lấy danh sách gói tập còn hạn, ngày hết hạn và số buổi PT còn lại (`SoBuoiConLai`).
  3. SELECT `LICH_SU_CHECKIN` WHERE `MaHV = :MaHV` ORDER BY `GioVao DESC`: lấy lịch sử các lần check-in cổng.
  4. SELECT `LICH_HEN_PT` kết hợp `CHI_TIET_BUOI_TAP` WHERE `MaHV = :MaHV` ORDER BY `NgayTap DESC`: lấy danh sách lịch hẹn PT, ca tập, tên HLV và trạng thái buổi tập.
  5. SELECT `CHI_SO_THE_HINH` WHERE `MaHV = :MaHV` ORDER BY `NgayDo DESC`: lấy lịch sử các lần đo InBody (cân nặng, tỷ lệ mỡ, khối lượng cơ).
  6. Hệ thống hiển thị toàn bộ thông tin tra cứu tổng hợp cho hội viên.
  7. Nghiệp vụ tra cứu kết thúc.

* **5.2 Luồng rẽ nhánh (Hội viên đánh giá buổi tập PT):**
  * **5.2.1 Gửi đánh giá buổi tập hoàn thành:**
    * 5.2.1.1. Từ danh sách buổi tập đã hoàn thành, hội viên chọn buổi tập chưa đánh giá, nhập số sao (1-5), nhập nhận xét (tùy chọn) và bấm "Gửi đánh giá".
    * 5.2.1.2. SELECT `CHI_TIET_BUOI_TAP` kết hợp `LICH_HEN_PT` WHERE `MaBuoiTap = :MaBuoiTap` AND `MaHV = :MaHV`: kiểm tra buổi tập thuộc về chính hội viên và có trạng thái đã hoàn thành (BR7-02; nếu vi phạm báo lỗi E7-01).
    * SELECT `DANH_GIA_PT` WHERE `MaBuoiTap = :MaBuoiTap`: kiểm tra buổi tập chưa từng được đánh giá trước đó (BR7-03; nếu vi phạm báo lỗi E7-02).
    * 5.2.1.3. Kiểm tra số sao nằm trong khoảng 1 đến 5 (theo miền giá trị RC7-02; nếu vi phạm báo lỗi E7-03).
    * 5.2.1.4. INSERT INTO `DANH_GIA_PT` (`MaBuoiTap`, `SoSao`, `NhanXet`, `NgayDanhGia`).
    * 5.2.1.5. COMMIT giao dịch. Hệ thống thông báo đánh giá thành công. (Trạng thái đã đánh giá được suy ra từ sự tồn tại của bản ghi trong `DANH_GIA_PT`, không cập nhật bảng `CHI_TIET_BUOI_TAP`).
    * 5.2.1.6. Kết thúc nhánh đánh giá.

#### 6. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E7-01 | Buổi tập chưa hoàn thành hoặc không thuộc về hội viên (BR7-02) | Từ chối yêu cầu, không ghi dữ liệu | "Buổi tập chưa hoàn thành hoặc thông tin không hợp lệ" |
| E7-02 | Buổi tập đã được đánh giá trước đó (BR7-03) | Từ chối yêu cầu | "Buổi tập này đã được đánh giá trước đó" |
| E7-03 | Điểm số sao không nằm trong khoảng 1 đến 5 (RC7-02) | Từ chối yêu cầu | "Vui lòng chọn mức đánh giá từ 1 đến 5 sao" |
| E7-04 | Lỗi hệ thống khi ghi bản ghi `DANH_GIA_PT` | ROLLBACK giao dịch | "Hệ thống tạm thời gián đoạn, vui lòng thử lại sau" |

#### 7. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * Đối với tác vụ tra cứu: Toàn bộ thông tin lịch sử được hiển thị; không có bảng nào bị thay đổi.
  * Đối với tác vụ đánh giá: Bảng `DANH_GIA_PT` có thêm đúng một bản ghi mới gắn với `MaBuoiTap`.
* **7.2 Thất bại**  
  * Không bảng nào bị thay đổi dữ liệu; giao dịch được ROLLBACK nếu có lỗi.
* **7.3 Bảng không được thay đổi**  
  * `HOI_VIEN`, `LICH_SU_CHECKIN`, `DANG_KY_GOI`, `LICH_HEN_PT`, `CHI_TIET_BUOI_TAP`, `CHI_SO_THE_HINH`, `NHAN_SU`, `CA_DAY` (chỉ đọc trong nghiệp vụ này).

#### 8. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOI_VIEN | Đọc | Xác định thông tin hội viên qua phiên đăng nhập (chỉ tham chiếu) |
| LICH_SU_CHECKIN | Đọc | Lấy lịch sử vào phòng tập theo thời gian giảm dần |
| DANG_KY_GOI | Đọc | Lấy hạn gói tập và số buổi PT 1-1 còn lại khả dụng |
| LICH_HEN_PT | Đọc | Lấy danh sách lịch hẹn PT và trạng thái lịch hẹn (chỉ tham chiếu) |
| CHI_TIET_BUOI_TAP | Đọc | Lấy thông tin buổi tập đã hoàn thành để hiển thị và kiểm tra điều kiện đánh giá (chỉ tham chiếu) |
| NHAN_SU | Đọc | Lấy họ tên huấn luyện viên (HLV) của buổi tập để hiển thị (chỉ tham chiếu) |
| CA_DAY | Đọc | Lấy thông tin khung giờ ca tập PT để hiển thị (chỉ tham chiếu) |
| DANH_GIA_PT | Đọc, Ghi | Đọc kiểm tra chưa từng đánh giá; ghi nhận bản ghi đánh giá mới của hội viên |
| CHI_SO_THE_HINH | Đọc | Lấy lịch sử các lần đo chỉ số InBody của hội viên theo ngày đo (chỉ tham chiếu) |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số hội viên mở ứng dụng mỗi ngày | 20% x 36.000 | 7.200 |
| Số lượt tra cứu mỗi ngày (toàn hệ thống) | 7.200 hội viên x 1 đến 2 lượt | 7.200 đến 14.400 |
| Số lượt tra cứu mỗi ngày (mỗi chi nhánh) | (7.200 đến 14.400) / 12 chi nhánh | 600 đến 1.200 |
| Số lượt tra cứu trong khung 17h-20h | (7.200 đến 14.400) x 65% | 4.680 đến 9.360 |
| Số lượt tra cứu mỗi giây trong cao điểm | (4.680 đến 9.360) / 10.800 giây | khoảng 0,43 đến 0,87 |
| Số lượt đánh giá PT mỗi ngày | 40% x 1.540 ca hoàn thành | khoảng 620 |
| Số lượt đánh giá tối đa mỗi ngày | bằng số ca PT hoàn thành mỗi ngày | khoảng 1.540 |
| Số lượt đánh giá mỗi năm | 620 x 365 | khoảng 226.000 |
| Số dòng check-in của một hội viên mỗi tháng | 18.000 x 30 / 36.000 | khoảng 15 |
| Số lịch hẹn PT của một hội viên có gói PT mỗi tháng | 1.540 x 30 / 4.320 | khoảng 11 |

* **8.3 Thời gian phản hồi mục tiêu**  
  * Dưới 200 ms cho tác vụ tra cứu tổng hợp có phân trang trên ứng dụng di động; dưới 100 ms cho giao dịch ghi nhận đánh giá PT.

#### 9. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOI_VIEN | MaHV (PK), HoTen, SoDienThoai |
| LICH_SU_CHECKIN | MaCheckIn (PK), MaHV (FK), MaCN (FK), MaThietBi (FK), GioVao |
| DANG_KY_GOI | MaDK (PK), MaHV (FK), MaGoi (FK), NgayBatDau, NgayHetHan, SoBuoiConLai, TrangThai |
| LICH_HEN_PT | MaLichHen (PK), MaHV (FK), MaHLV (FK), NgayTap, MaCa (FK), TrangThai |
| CHI_TIET_BUOI_TAP | MaBuoiTap (PK), MaLichHen (FK), MaHLV (FK), GioBatDauThucTe, GioKetThucThucTe, GhiChuTienDo |
| DANH_GIA_PT | MaDanhGia (PK), MaBuoiTap (FK, Unique), SoSao, NhanXet, NgayDanhGia |
| CHI_SO_THE_HINH | MaChiSo (PK), MaHV (FK), NgayDo, CanNang, TyLeMo, KhoiLuongCo, MaHLV (FK) |

#### 10. Ràng buộc ngữ nghĩa phát sinh

* **RC7-01 Đánh giá duy nhất cho mỗi buổi tập**
  * **Loại:** Khóa và liên bộ
  * **Nội dung:** Mỗi buổi tập đã hoàn thành chỉ nhận tối đa một bản ghi đánh giá (`MaBuoiTap` là duy nhất trong `DANH_GIA_PT`).
  * **Cách xử lý dự kiến:** Khai báo chỉ mục duy nhất (UNIQUE constraint / Unique Index) trên cột `MaBuoiTap`.
* **RC7-02 Miền giá trị điểm đánh giá**
  * **Loại:** Miền giá trị
  * **Nội dung:** Điểm số sao (`SoSao`) phải là số nguyên từ 1 đến 5.
  * **Cách xử lý dự kiến:** Khai báo CHECK constraint (`CHECK (SoSao BETWEEN 1 AND 5)`).
* **RC7-03 Đánh giá đúng buổi tập của hội viên**
  * **Loại:** Liên quan hệ
  * **Nội dung:** Hội viên chỉ được tạo đánh giá cho buổi tập mà chính hội viên đó tham gia (`HOI_VIEN.MaHV` khớp với `LICH_HEN_PT.MaHV` của buổi tập tương ứng).
  * **Cách xử lý dự kiến:** Stored procedure kiểm tra tính hợp lệ trước khi INSERT hoặc dùng Trigger.

#### 11. Ghi chú định hướng Giai đoạn 2

* Đánh chỉ mục kết hợp (Composite Index) theo `(MaHV, GioVao DESC)` trên `LICH_SU_CHECKIN` và `(MaHV, NgayTap DESC)` trên `LICH_HEN_PT` để tối ưu hóa truy vấn xem lịch sử cá nhân trên ứng dụng.
* Sử dụng cơ chế phân trang (Pagination với `OFFSET ... FETCH NEXT`) cho các danh sách lịch sử dài nhằm hạn chế tải dữ liệu dư thừa về máy khách.
* Tạo chỉ mục duy nhất (Unique Index) trên `DANH_GIA_PT(MaBuoiTap)` để ngăn chặn triệt để tình huống người dùng bấm gửi liên tiếp nhiều lần gây trùng lặp bản ghi.
* Chỉ số đo lường: Số trang đọc logic (logical reads) khi quét lịch sử hội viên và thời gian phản hồi giao dịch ghi nhận đánh giá.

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

*Mã chức năng: CN01 | Người phụ trách: Vũ Việt Huy | Người review: Trần Thái Vỹ* 

#### 1\. Mô tả

* **Tên chức năng:** Đăng ký hội viên mới và cấp thẻ, mã QR  
* **Mô tả:** Lễ tân đăng ký thông tin hội viên mới tại quầy và cấp thẻ, mã QR sau khi hội viên hoàn tất thanh toán gói dịch vụ đầu tiên.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Lễ tân  
* **Tác nhân phụ / hệ thống:** Hội viên

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN01-01:**  
  * Mỗi lễ tân có thể đăng ký 0 hoặc nhiều hội viên mới.
  * Mỗi hội viên được đăng ký bởi đúng một lễ tân.
* **BR-CN01-02:**  
  * Thẻ hoặc mã QR chỉ được kích hoạt và cấp cho hội viên sau khi có ít nhất một đăng ký gói đã thanh toán thành công (khớp chính sách nền 1.5.1.2).
  * Tại một thời điểm, mỗi hội viên có tối đa một thẻ ở trạng thái hoạt động.
  * Mỗi thẻ thuộc về đúng một hội viên.
* **BR-CN01-03:**  
  * Mỗi hội viên được cấp một mã định danh duy nhất dùng chung cho cả thẻ vật lý và mã QR trên ứng dụng di động.
  * Mỗi mã định danh (thẻ/QR) là duy nhất trên toàn hệ thống.
* **BR-CN01-04:**  
  * Mỗi hội viên được đăng ký tại đúng một chi nhánh.
* **BR-CN01-05:**  
  * CCCD và SĐT của mỗi hội viên là bắt buộc và không trùng với hội viên khác.
  * Email là trường thông tin tùy chọn; nếu hội viên có cung cấp Email thì Email không được trùng với hội viên khác.

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| HOI\_VIEN | Huy | Đọc, Ghi | Đọc để kiểm tra CCCD, SĐT, Email (nếu có) chưa tồn tại; ghi hồ sơ hội viên mới |
| DANG\_KY\_GOI | Huy | Đọc | Xác minh hội viên đã có đăng ký gói đã thanh toán thành công trước khi cấp thẻ |
| THE\_HOI\_VIEN | Huy | Ghi | Ghi thẻ và mã QR cấp cho hội viên mới sau khi thanh toán gói |
| CHI\_NHANH | Mỹ | Đọc | Xác định chi nhánh nơi hội viên đăng ký |
| NHAN\_SU | Mỹ | Đọc | Xác định lễ tân thực hiện đăng ký |

#### 5\. Tần suất

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số hội viên mới đăng ký mỗi ngày (toàn hệ thống) | khoảng 30% x 150 đến 200 giao dịch đăng ký và gia hạn mỗi ngày | khoảng 50 |
| Số hội viên mới đăng ký mỗi ngày (mỗi chi nhánh) | 50 / 12 chi nhánh | khoảng 4 |
| Số thẻ và mã QR cấp mỗi ngày | mỗi hội viên mới được cấp 1 thẻ, 1 mã QR | khoảng 50 |
| Số hội viên mới mỗi năm | 50 x 365 | khoảng 18.250 |

---

### Chức Năng 02: Bán và gia hạn gói dịch vụ tại quầy, gồm vé Spa lẻ

*Mã chức năng: CN02 | Người phụ trách: Vũ Việt Huy | Người review: Trần Thái Vỹ* 

#### 1\. Mô tả

* **Tên chức năng:** Bán và gia hạn gói dịch vụ tại quầy, gồm vé Spa lẻ  
* **Mô tả:** Lễ tân bán gói mới hoặc gia hạn gói cho hội viên (gói Trọn gói, gói PT 1-1) và bán vé Spa lẻ.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Lễ tân  
* **Tác nhân phụ / hệ thống:** Hội viên

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN02-01:**  
  * Mỗi lễ tân có thể thực hiện 0 hoặc nhiều giao dịch bán hoặc gia hạn gói.
  * Mỗi giao dịch bán hoặc gia hạn gói do đúng một lễ tân thực hiện.
* **BR-CN02-02:**  
  * Mỗi giao dịch bán hoặc gia hạn gói thuộc về đúng một hội viên.
  * Mỗi hội viên có thể có 0 hoặc nhiều giao dịch.
* **BR-CN02-03:**  
  * Mỗi giao dịch bán gói tạo đúng một hóa đơn, thuộc chi nhánh của lễ tân thực hiện.
  * Vé Spa lẻ có hóa đơn riêng, không gộp với gói khác và không tạo đăng ký gói.
* **BR-CN02-04:**  
  * Mỗi gói dịch vụ thuộc đúng một loại: Gói Trọn gói (1, 3, 6, 12 tháng), Gói PT 1-1 (12, 24, 36 buổi) và Vé Spa lẻ (1 lượt); có thời hạn/định mức và đơn giá xác định theo gói.
* **BR-CN02-05:**  
  * Chỉ gói loại PT 1-1 có số buổi riêng; số buổi được ghi vào đăng ký tại thời điểm mua.
* **BR-CN02-06:**  
  * Mỗi vé Spa lẻ tạo hóa đơn riêng.
* **BR-CN02-06:**  
  * Mỗi lần gia hạn tạo một đăng ký gói mới, không sửa đăng ký cũ.
* **BR-CN02-08:**  
  * Mỗi gói có trạng thái đang hoạt động, hết hạn, hủy.


*Gợi ý (đề xuất, nhóm xác nhận): Gói có thời hạn theo loại gói; gói PT kèm số buổi; vé Spa lẻ tạo hóa đơn riêng; mỗi giao dịch bán gói tạo một hóa đơn; quy tắc ngày bắt đầu, ngày hết hạn và trạng thái gói ghi ở mục này.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOI\_VIEN | Đọc | Xác định hội viên mua hoặc gia hạn gói |
| GOI\_DICH\_VU | Đọc | Lấy loại gói, giá, thời hạn và số buổi PT của gói được bán |
| DANG\_KY\_GOI | Đọc, Ghi | Đọc đăng ký hiện có để xử lý gia hạn; ghi đăng ký mới (không áp dụng cho vé Spa lẻ) |
| HOA\_DON | Ghi | Tạo hóa đơn cho mỗi giao dịch, gồm hóa đơn vé Spa lẻ (chỉ tham chiếu) |
| CHI\_TIET\_HOA\_DON | Ghi | Ghi dòng chi tiết gói với đơn giá tại thời điểm bán (chỉ tham chiếu) |
| NHAN\_SU | Đọc | Xác định lễ tân thực hiện giao dịch (chỉ tham chiếu) |

#### 5\. Tần suất

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Giao dịch đăng ký mới và gia hạn gói hội viên mỗi ngày (toàn hệ thống) | 150 đến 200 (trong đó tại quầy khoảng 110 đến 160; trực tuyến khoảng 40) | 150 đến 200 |
| Giao dịch gia hạn trực tuyến mỗi ngày (CN03) | 30% x 70% x (150 đến 200) | khoảng 40 |
| Giao dịch bán gói PT mỗi ngày (tại quầy) | 30 đến 50 | 30 đến 50 |
| Giao dịch vé Spa lẻ mỗi ngày (tại quầy) | 180 đến 240 | 180 đến 240 |
| Tổng giao dịch CN02 tại quầy mỗi ngày | (110 đến 160) gói hội viên + (30 đến 50) gói PT + (180 đến 240) vé Spa lẻ | 320 đến 450 |
| Giao dịch CN02 mỗi chi nhánh mỗi ngày | (320 đến 450) / 12 chi nhánh | khoảng 27 đến 38 |
| Số hóa đơn tạo ra mỗi ngày | mỗi giao dịch một hóa đơn, bằng số giao dịch | 320 đến 450 |
| Số hóa đơn trong khung 17h-20h | (320 đến 450) x 65% (tỷ lệ của hóa đơn, mục 3.4 KB3) | khoảng 208 đến 293 |

---

### Chức Năng 03: Hội viên gia hạn gói trực tuyến

*Mã chức năng: CN03 | Người phụ trách: Huy | Người review: Vỹ* 

#### 1\. Mô tả

* **Tên chức năng:** Hội viên gia hạn gói trực tuyến  
* **Mô tả:** Hội viên gia hạn gói tập trên ứng dụng; thanh toán trực tuyến tạo hóa đơn do Quyên lập (liên quan KB3).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN03-01:**  
  * Mỗi hội viên có thể thực hiện 0 hoặc nhiều lần gia hạn gói trực tuyến.
  * Mỗi lần gia hạn gói trực tuyến thuộc về đúng một hội viên.
* **BR-CN03-02:**  
  * Mỗi giao dịch gia hạn trực tuyến thành công tạo đúng một hóa đơn thanh toán trực tuyến.
  * Mỗi hóa đơn trực tuyến thuộc về đúng một hội viên và không có nhân viên xử lý.
* **BR-CN03-03:**  
  * Mỗi lần gia hạn tạo đúng một đăng ký gói mới, không cập nhật đè lên đăng ký gói cũ.
  * Mỗi lần gia hạn chỉ áp dụng cho đúng một gói dịch vụ (gói Trọn gói hoặc gói PT 1-1; không áp dụng cho vé Spa lẻ).
* **BR-CN03-04:**  
  * Đối với gói Trọn gói: Nếu gói cũ còn hiệu lực tại thời điểm gia hạn, ngày bắt đầu của đăng ký mới bằng ngày hết hạn của gói cũ cộng thêm 1 ngày; nếu gói cũ đã hết hạn, ngày bắt đầu bằng ngày thanh toán thành công. Ngày hết hạn của đăng ký mới bằng ngày bắt đầu cộng với số tháng quy định của gói (1, 3, 6 hoặc 12 tháng).
  * Đối với gói PT 1-1: Hiệu lực tính theo số buổi tập (12, 24, 36 buổi) và không áp dụng thời hạn theo tháng; gói hết hiệu lực khi số buổi còn lại bằng 0.
* **BR-CN03-05:**  
  * Hội viên chỉ được gia hạn trực tuyến khi thẻ hội viên đang ở trạng thái hoạt động.
  * Đăng ký gói mới chỉ có hiệu lực sau khi giao dịch thanh toán trực tuyến tạo hóa đơn thành công.
* **BR-CN03-06:**  
  * Đối với gói PT 1-1, số buổi tập mới được ghi nhận độc lập vào đăng ký mới theo định mức của gói tại thời điểm mua, không áp dụng thời hạn theo tháng.

#### 4. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOI_VIEN | Đọc | Xác định thông tin hội viên thực hiện giao dịch gia hạn trực tuyến qua tài khoản ứng dụng |
| THE_HOI_VIEN | Đọc | Kiểm tra thẻ hội viên đang ở trạng thái hoạt động (không bị khóa) trước khi cho phép gia hạn |
| GOI_DICH_VU | Đọc | Lấy thông tin gói dịch vụ (thời hạn, đơn giá niêm yết, quyền lợi) để tính tiền thanh toán và thời hạn gia hạn |
| DANG_KY_GOI | Đọc, Ghi | Đọc gói hiện tại để tính ngày bắt đầu mới (nối tiếp ngày hết hạn cũ nếu gói còn hạn); ghi nhận bản ghi đăng ký gói mới sau khi thanh toán thành công |
| HOA_DON | Ghi | Tạo hóa đơn thanh toán trực tuyến cho giao dịch gia hạn (chỉ tham chiếu) |
| CHI_TIET_HOA_DON | Ghi | Ghi nhận dòng chi tiết hóa đơn tương ứng với gói được gia hạn kèm đơn giá tại thời điểm giao dịch (chỉ tham chiếu) |

#### 5\. Tần suất

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số giao dịch gia hạn trực tuyến mỗi ngày | 30% x 70% x (150 đến 200) = 32 đến 42 | khoảng 40 |
| Số giao dịch gia hạn trực tuyến mỗi chi nhánh mỗi ngày | 40 / 12 chi nhánh | khoảng 3,3 |
| Số hóa đơn tạo ra mỗi ngày | mỗi giao dịch một hóa đơn | khoảng 40 |
| Số dòng ghi vào DANG_KY_GOI mỗi ngày | mỗi lần gia hạn tạo một đăng ký mới | khoảng 40 |
| Số hóa đơn trong khung 17h-20h | 40 x 65% | khoảng 26 (khoảng 8,7 mỗi giờ) |

---

### Chức Năng 04: Danh sách hội viên check-in trong ngày theo khung giờ

*Mã chức năng: CN04 | Người phụ trách: Huy | Người review: Vỹ* 

#### 1\. Mô tả

* **Tên chức năng:** Danh sách hội viên check-in trong ngày theo khung giờ  
* **Mô tả:** Quản lý chi nhánh xem danh sách hội viên đã check-in trong ngày, lọc theo khung giờ.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN04-01:**  
  * Mỗi quản lý chi nhánh chỉ được phép tra cứu dữ liệu check-in thuộc chi nhánh mình phụ trách.
  * Mỗi lượt check-in gắn liền với đúng một chi nhánh và đúng một thiết bị cổng tại chi nhánh đó.
* **BR-CN04-02:**  
  * Một hội viên có thể có 0 hoặc nhiều lượt check-in trong ngày tại một chi nhánh.
  * Mỗi lượt check-in thuộc về đúng một hội viên xác định.
* **BR-CN04-03:**  
  * Danh sách chỉ bao gồm các lượt check-in có ngày vào trùng khớp với ngày được tra cứu.
  * Lượt check-in hợp lệ trong khung giờ phải có giờ vào nằm trong khoảng thời gian từ giờ bắt đầu đến giờ kết thúc được chỉ định.
* **BR-CN04-04:**  
  * Thao tác tra cứu danh sách check-in là tác vụ chỉ đọc dữ liệu, không làm thay đổi trạng thái hay phát sinh dữ liệu.

*Gợi ý (đề xuất, nhóm xác nhận): Quản lý chỉ xem dữ liệu của chi nhánh mình quản lý.*

#### 4. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| LICH_SU_CHECKIN | Đọc | Quét và lọc các lượt check-in theo ngày được tra cứu (mặc định là ngày hiện tại hoặc ngày do quản lý chọn), mã chi nhánh và khoảng thời gian khung giờ được chỉ định (GioVao) |
| HOI_VIEN | Đọc | Lấy thông tin cá nhân của hội viên (MaHV, HoTen, SĐT) tương ứng với từng lượt check-in để hiển thị danh sách |
| CHI_NHANH | Đọc | Xác định chi nhánh của Quản lý đang đăng nhập nhằm giới hạn phạm vi dữ liệu (chỉ xem chi nhánh mình quản lý - chỉ tham chiếu) |
| THIET_BI | Đọc | Xác định tên cổng/vị trí cửa quét mã QR nơi hội viên thực hiện check-in (chỉ tham chiếu) |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt truy vấn mỗi ngày (trần, dùng chung nhóm ad-hoc) | mục 3.2 | tối đa 40 đến 60 |
| Số dòng kết quả cho một chi nhánh trong một ngày | 18.000 / 12 chi nhánh | khoảng 1.500 |
| Số dòng kết quả cho khung 17h-20h của một chi nhánh | 11.700 / 12 chi nhánh | khoảng 975 |
| Số dòng kết quả cho một giờ cao điểm của một chi nhánh | 3.900 / 12 chi nhánh | khoảng 325 |
| Số dòng log toàn hệ thống mỗi tháng | 18.000 x 30 (mục 3.4) | khoảng 540.000 |

---

### Chức Năng 05: Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại

*Mã chức năng: CN05 | Người phụ trách: Huy | Người review: Vỹ* 

#### 1\. Mô tả

* **Tên chức năng:** Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại  
* **Mô tả:** Quản lý chi nhánh xem danh sách hội viên có gói sắp hết hạn hoặc đã lâu không check-in.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN05-01:**  
  * Quản lý chi nhánh chỉ được thống kê danh sách hội viên đăng ký cơ sở tại chi nhánh mình quản lý.
* **BR-CN05-02:**  
  * Mỗi hội viên có thể có nhiều đăng ký gói dịch vụ và nhiều lượt check-in theo thời gian.
  * Mỗi đăng ký gói và mỗi lượt check-in thuộc về đúng một hội viên.
* **BR-CN05-03:**  
  * Một gói tập được xác định là "sắp hết hạn" khi thỏa mãn đồng thời:
    * Trạng thái đăng ký gói đang ở trạng thái hoạt động.
    * Ngày hết hạn của gói nằm trong khoảng 7 ngày tới tính từ ngày truy vấn.
    * Gói dịch vụ thuộc loại có thời hạn (Trọn gói hoặc PT 1-1; không áp dụng cho vé Spa lẻ).
* **BR-CN05-04:**  
  * Một hội viên được xác định là "lâu ngày chưa quay lại" khi có ít nhất một gói tập còn hiệu lực tại thời điểm truy vấn VÀ thỏa mãn một trong hai trường hợp:
    * Trường hợp 1: Đã từng check-in và khoảng thời gian từ lượt check-in gần nhất đến ngày hiện tại từ 30 ngày trở lên.
    * Trường hợp 2: Gói tập đã kích hoạt trên 30 ngày nhưng chưa có bất kỳ lượt check-in nào trong hệ thống.
* **BR-CN05-05**  
  * Chức năng thống kê là tác vụ chỉ đọc dữ liệu (Read-only), không làm thay đổi trạng thái gói hay dữ liệu hồ sơ của hội viên.

*Gợi ý (đề xuất, nhóm xác nhận): Ngưỡng "sắp hết hạn" và "lâu ngày chưa quay lại" (số ngày) do nhóm quy định và ghi ở mục này.*

#### 4. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| DANG_KY_GOI | Đọc | Lọc các đăng ký gói có ngày hết hạn nằm trong khoảng cảnh báo (ví dụ: trong 7 ngày tới) hoặc kiểm tra trạng thái gói còn hiệu lực |
| LICH_SU_CHECKIN | Đọc | Quét mốc thời gian check-in gần nhất (`MAX(GioVao)`) của từng hội viên để tìm những người không có lượt check-in quá số ngày quy định (ví dụ: quá 30 ngày) |
| HOI_VIEN | Đọc | Lấy thông tin liên hệ của hội viên (MaHV, HoTen, SĐT, Email) thuộc chi nhánh phụ trách để phục vụ liên hệ và chăm sóc khách hàng |
| GOI_DICH_VU | Đọc | Lấy thông tin tên gói dịch vụ và loại gói mà hội viên đang tham gia để hiển thị chi tiết trên danh sách (chỉ tham chiếu) |
| CHI_NHANH | Đọc | Xác định chi nhánh phụ trách của Quản lý chi nhánh để giới hạn danh sách hội viên cần thống kê (chỉ tham chiếu) |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt truy vấn ad-hoc mỗi ngày (trần, dùng chung) | mục 3.2 | tối đa 40 đến 60 |
| Số lần chạy trong báo cáo vận hành toàn chuỗi | 1 lần mỗi ngày, lúc 00:00 | 1 |
| Số hội viên phải xét mỗi lần chạy (toàn hệ thống) | mục 3.2 | 36.000 |
| Số hội viên phải xét mỗi lần chạy (mỗi chi nhánh) | 36.000 / 12 chi nhánh | khoảng 3.000 |
| Số hội viên hết hạn gói mỗi ngày | 36.000 / 180 ngày vòng đời gói | khoảng 200 |
| Số hội viên sắp hết hạn trong 7 ngày tới (toàn hệ thống) | 200 x 7 | khoảng 1.400 |
| Số hội viên sắp hết hạn trong 7 ngày tới (mỗi chi nhánh) | 1.400 / 12 chi nhánh | khoảng 117 |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày; có thể chạy trong báo cáo vận hành toàn chuỗi 1 lần mỗi ngày (mục 3.2).*

---

### Chức Năng 06: Đặt và hủy lịch hẹn Spa

*Mã chức năng: CN06 | Người phụ trách: Huy | Người review: Vỹ* 

#### 1\. Mô tả

* **Tên chức năng:** Đặt và hủy lịch hẹn Spa  
* **Mô tả:** Hội viên đặt hoặc hủy lịch hẹn Spa theo ca; ràng buộc chống trùng lịch cùng loại với Overbooking PT.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Kỹ thuật viên Spa

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN06-01:**  
  * Mỗi kỹ thuật viên Spa có thể đảm nhận 0 hoặc nhiều lịch hẹn Spa.
  * Mỗi lịch hẹn Spa do đúng một kỹ thuật viên Spa đảm nhận.
* **BR-CN06-02:**  
  * Trong một ngày và một ca, mỗi kỹ thuật viên Spa chỉ nhận tối đa một lịch hẹn chưa hủy.
  * Lịch hẹn có trạng thái Đã đặt, Đã hoàn thành hoặc Hủy; lịch hẹn chưa hủy là lịch hẹn ở trạng thái Đã đặt hoặc Đã hoàn thành.
* **BR-CN06-03:**  
  * Mỗi hội viên có thể đặt 0 hoặc nhiều lịch hẹn Spa.
  * Mỗi lịch hẹn Spa do đúng một hội viên đặt.
* **BR-CN06-04:**  
  * Mỗi lịch hẹn Spa gắn với đúng một hóa đơn vé Spa lẻ.
  * Mỗi vé Spa lẻ dùng cho tối đa một lịch hẹn chưa hủy.
* **BR-CN06-05:**  
  * Mỗi lịch hẹn Spa diễn ra trong đúng một ca tại chi nhánh nơi kỹ thuật viên làm việc.
* **BR-CN06-06:**  
  * Hội viên chỉ được hủy lịch hẹn trước giờ hẹn tối thiểu 2 giờ.

*Gợi ý (đề xuất, nhóm xác nhận): Một kỹ thuật viên Spa trong một ngày và một ca chỉ nhận tối đa một lịch hẹn chưa hủy; dùng chung khung giờ CA\_DAY với lịch PT; mỗi lịch hẹn Spa gắn với một hóa đơn vé Spa lẻ hợp lệ của hội viên.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| LICH\_HEN\_SPA | Đọc, Ghi | Đọc để kiểm tra kỹ thuật viên còn trống ở ngày và ca được chọn; ghi lịch hẹn mới; cập nhật trạng thái thành Hủy khi hủy lịch |
| KY\_THUAT\_VIEN | Đọc | Xác định kỹ thuật viên và chi nhánh làm việc |
| CA\_DAY | Đọc | Lấy khung giờ của ca (chỉ tham chiếu) |
| HOI\_VIEN | Đọc | Xác định hội viên đặt lịch |
| HOA\_DON | Đọc | Kiểm tra hóa đơn vé Spa lẻ chưa được dùng cho lịch hẹn chưa hủy (chỉ tham chiếu) |
| CHI\_NHANH | Đọc | Xác định chi nhánh nơi diễn ra lịch hẹn (chỉ tham chiếu) |

#### 5\. Tần suất

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số lịch hẹn Spa mỗi ngày (toàn hệ thống) | 180 đến 240 | 180 đến 240 |
| Số lịch hẹn Spa mỗi chi nhánh mỗi ngày | (180 đến 240) / 12 chi nhánh | khoảng 15 đến 20 |
| Số lịch hẹn mỗi kỹ thuật viên mỗi ngày | 210 / 48 kỹ thuật viên | khoảng 4 đến 5 |
| Số lượt hủy lịch Spa mỗi ngày | 10% x lịch hẹn mỗi ngày | khoảng 20 đến 24 |
| Số dòng LICH\_HEN\_SPA mỗi năm | 210 x 365 | khoảng 80.000 |

---

### Chức Năng 07: Lễ tân tra cứu nhanh tình trạng gói của hội viên tại quầy

*Mã chức năng: CN07 | Người phụ trách: Huy | Người review: Vỹ* 

#### 1\. Mô tả

* **Tên chức năng:** Lễ tân tra cứu nhanh tình trạng gói của hội viên tại quầy  
* **Mô tả:** Lễ tân tra cứu nhanh gói còn hiệu lực, ngày hết hạn và trạng thái thẻ của hội viên.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Lễ tân  
* **Tác nhân phụ / hệ thống:** Hội viên

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN07-01:**  
  * Lễ tân tại mọi chi nhánh đều được phép tra cứu thông tin hội viên và tình trạng gói trên toàn chuỗi hệ thống.
* **BR-CN07-02:**  
  * Mỗi lần tra cứu chi tiết tình trạng gói bắt buộc dựa trên một thông tin định danh duy nhất của hội viên: Mã thẻ/Mã QR, Số điện thoại, CCCD hoặc Mã hội viên.
  * Trường hợp tìm kiếm theo Họ tên: hệ thống chỉ hiển thị danh sách kết quả sơ bộ (Họ tên, SĐT che một phần, MaHV); lễ tân bắt buộc phải chọn đúng một hội viên cụ thể từ danh sách để tiến hành tra cứu chi tiết.
* **BR-CN07-03:**  
  * Chức năng tra cứu nhanh tại quầy là tác vụ chỉ đọc dữ liệu, không làm thay đổi trạng thái thẻ, không chỉnh sửa thời hạn gói hay thông tin cá nhân của hội viên.

#### 4. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOI_VIEN | Đọc | Tra cứu hồ sơ hội viên theo MaHV, SĐT, CCCD (định danh trực tiếp) hoặc theo Họ tên (tìm kiếm sơ bộ theo danh sách để chọn một hội viên xác định); hiển thị thông tin định danh cá nhân |
| DANG_KY_GOI | Đọc | Kiểm tra danh sách các gói dịch vụ đã đăng ký, trạng thái (đang hoạt động / hết hạn / hủy), ngày bắt đầu, ngày hết hạn và số buổi PT còn lại (nếu có) |
| THE_HOI_VIEN | Đọc | Kiểm tra mã thẻ, mã QR tương ứng và trạng thái thẻ (hoạt động hay đang bị khóa) để hỗ trợ xử lý sự cố tại cổng check-in |
| GOI_DICH_VU | Đọc | Lấy thông tin tên gói, loại gói dịch vụ (Trọn gói, PT 1-1, Vé Spa lẻ) và quyền lợi gói để lễ tân tư vấn/giải đáp cho hội viên (chỉ tham chiếu) |

#### 5\. Tần suất

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số lượt tra cứu tại quầy mỗi ngày (toàn hệ thống) | mục 3.3 | khoảng 300 |
| Số lượt tra cứu tại quầy mỗi chi nhánh mỗi ngày | 300 / 12 chi nhánh | khoảng 25 |
| Tỷ lệ so với số lượt check-in mỗi ngày | 300 / 18.000 | khoảng 1,7% |
| Số thao tác ghi | chức năng chỉ đọc | 0 |

*Gợi ý (từ Bảng giả định chung): Khoảng 300 lượt mỗi ngày, khoảng 25 lượt mỗi chi nhánh (mục 3.3).*

---

### Chức Năng 08: Quản lý xem hiệu suất làm việc của HLV

*Mã chức năng: CN08 | Người phụ trách: Vỹ | Người review: Huy | Nguồn: Đề bài (mục 4 của đề, cấp chi nhánh) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Quản lý xem hiệu suất làm việc của HLV  
* **Mô tả:** Quản lý chi nhánh xem hiệu suất làm việc của từng HLV, gồm số buổi dạy đã hoàn thành và điểm đánh giá trung bình từ các đánh giá hợp lệ.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** PT

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN08-01**
  * Quản lý chi nhánh chỉ xem hiệu suất của HLV thuộc chi nhánh mình quản lý trong khoảng thời gian được chọn.
* **BR-CN08-02**
  * Số buổi dạy lấy từ các buổi PT đã hoàn thành; lịch đã hủy hoặc chưa diễn ra không được tính vào hiệu suất.

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | Đọc | Xác định danh sách HLV/PT thuộc phạm vi quản lý |
| NHAN\_SU | Đọc | Lấy thông tin nhân sự và trạng thái làm việc của HLV |
| LICH\_HEN\_PT | Đọc | Lọc lịch hẹn theo HLV, chi nhánh và thời gian |
| CHI\_TIET\_BUOI\_TAP | Đọc | Đếm số buổi đã hoàn thành của từng HLV |
| DANH\_GIA\_PT | Đọc | Tính điểm đánh giá trung bình của từng HLV |
| CHI\_NHANH | Đọc | Xác định phạm vi chi nhánh của quản lý |

#### 5\. Tần suất

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số lượt xem hiệu suất HLV mỗi ngày | Gộp vào nhóm truy vấn ad-hoc của quản lý toàn hệ thống | 40 đến 60 |
| Số buổi dạy làm dữ liệu hiệu suất tháng | 1.540 ca PT mỗi ngày x 30 ngày | khoảng 46.200 |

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

* **BR-CN09-01**
  * Mỗi PT chỉ được xem số buổi dạy, điểm đánh giá và hoa hồng tạm tính của chính mình.
* **BR-CN09-02**
  * Số buổi dạy và điểm đánh giá lấy từ các buổi PT đã hoàn thành trong tháng được chọn; lịch hủy hoặc chưa hoàn thành không được tính.
* **BR-CN09-03**
  * Hoa hồng tạm tính được tính theo chính sách còn hiệu lực tại chi nhánh nơi PT làm việc khi buổi tập diễn ra.
* **BR-CN09-04**
  * Kết quả chỉ phục vụ PT theo dõi trong tháng, chưa phải số chốt lương/hoa hồng cuối tháng và không ghi dữ liệu thanh toán.

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | Đọc | Xác định PT đang đăng nhập |
| LICH\_HEN\_PT | Đọc | Lọc buổi dạy theo PT, ngày tập và chi nhánh phát sinh |
| CHI\_TIET\_BUOI\_TAP | Đọc | Đếm buổi đã hoàn thành trong tháng |
| DANH\_GIA\_PT | Đọc | Tính điểm đánh giá trung bình của PT |
| LICH\_SU\_DIEU\_CHUYEN | Đọc | Xác định chi nhánh của PT tại thời điểm từng buổi tập |
| CHINH\_SACH\_HOA\_HONG | Đọc | Lấy đơn giá/tỷ lệ hoa hồng hiệu lực theo chi nhánh và thời điểm |
| CHI\_NHANH | Đọc | Tham chiếu chi nhánh khi hiển thị hoặc đối soát hoa hồng |

#### 5\. Tần suất

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số lượt PT xem hiệu suất/hoa hồng mỗi ngày | 384 PT x 1 lượt mỗi tuần / 7 ngày | khoảng 55 |
| Số buổi dạy trong tháng dùng để tính tạm | 1.540 ca PT mỗi ngày x 30 ngày | khoảng 46.200 |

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

* **BR-CN10-01**
  * Mỗi PT chỉ được xem danh sách học viên đang do mình phụ trách.
* **BR-CN10-02**
  * Danh sách chỉ bao gồm hội viên có gói PT còn hiệu lực và còn số buổi PT khả dụng.
* **BR-CN10-03**
  * Số buổi PT còn lại được hiển thị theo gói PT hiện hành; gói hết hạn, đã hủy hoặc đã dùng hết buổi không thuộc danh sách chính.

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | Đọc | Xác định PT đang đăng nhập |
| LICH\_HEN\_PT | Đọc | Xác định học viên từng/đang tập với PT |
| DANG\_KY\_GOI | Đọc | Kiểm tra gói PT còn hiệu lực và số buổi còn lại |
| HOI\_VIEN | Đọc | Hiển thị thông tin học viên |
| CHI\_TIET\_BUOI\_TAP | Đọc | Tham chiếu buổi hoàn thành gần nhất hoặc tiến độ gần nhất nếu cần hiển thị |

#### 5\. Tần suất

| Chỉ số | Công thức | Giá trị |
| :---- | :---- | :---- |
| Số lượt PT xem danh sách học viên mỗi ngày | 384 PT x 2 lượt mỗi ngày | khoảng 770 |
| Số PT phát sinh truy vấn | 384 PT | 384 |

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
