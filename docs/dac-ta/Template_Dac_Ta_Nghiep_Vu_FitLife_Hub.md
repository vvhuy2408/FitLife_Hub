# FitLife Hub

# Hệ Thống Quản Lý Chuỗi Phòng Tập

# Đặc Tả Nghiệp Vụ (Use-Case Specifications)

**Version:** 0.1

*Trước khi điền, đọc Phụ lục A và B. KB1 đã được điền sẵn làm bản mẫu (nháp, Huy rà soát). Mục 1.6 cho biết mỗi task Tuần 1 điền vào đâu: kịch bản (mục 2), chức năng mở rộng (mục 3\) hoặc chính sách nền (mục 1.5). KB2 đến KB8 và CN01 đến CN19 đã có sẵn tiêu đề, mô tả, tác nhân, gợi ý và công thức tần suất; các thành viên điền tiếp phần còn lại.*

## Lịch sử thay đổi

| Ngày | Phiên bản | Mô tả | Tác giả |
| :---- | :---- | :---- | :---- |
| \[dd/mm/yy\] | 0.1 | Khởi tạo template | \[Tên thành viên\] |

## Mục lục

- [Lịch sử thay đổi](#lịch-sử-thay-đổi)  
- [1\. Tổng quan](#1-tổng-quan)  
  - [1.1 Phạm vi và các quyết định đã chốt](#11-phạm-vi-và-các-quyết-định-đã-chốt)  
  - [1.2 Sơ đồ nghiệp vụ tổng quan](#12-sơ-đồ-nghiệp-vụ-tổng-quan)  
  - [1.3 Bảng phân công 8 kịch bản](#13-bảng-phân-công-8-kịch-bản)  
  - [1.4 Tham số cốt lõi của Bảng giả định chung](#14-tham-số-cốt-lõi-của-bảng-giả-định-chung)  
  - [1.5 Mô tả quy trình và chính sách nền theo phân hệ](#15-mô-tả-quy-trình-và-chính-sách-nền-theo-phân-hệ)  
  - [1.6 Bảng đối chiếu task Tuần 1 với vị trí trong file](#16-bảng-đối-chiếu-task-tuần-1-với-vị-trí-trong-file)  
  - [1.7 Độ phủ yêu cầu truy vấn của đề](#17-độ-phủ-yêu-cầu-truy-vấn-của-đề)  
- [2\. Đặc tả nghiệp vụ trọng điểm (8 kịch bản)](#2-đặc-tả-nghiệp-vụ-trọng-điểm-8-kịch-bản)  
  - [KB1: Check-in bằng mã QR tại cổng giờ cao điểm](#kb1-check-in-bằng-mã-qr-tại-cổng-giờ-cao-điểm)  
  - [KB2: Đặt lịch hẹn PT 1-1 và chống xung đột lịch (Overbooking)](#kb2-đặt-lịch-hẹn-pt-1-1-và-chống-xung-đột-lịch-overbooking)  
  - [KB3: Thanh toán hóa đơn, cập nhật điểm Loyalty và xét hạng hội viên](#kb3-thanh-toán-hóa-đơn-cập-nhật-điểm-loyalty-và-xét-hạng-hội-viên)  
  - [KB4: Điều chuyển PT giữa chi nhánh và tính hoa hồng theo mốc thời gian](#kb4-điều-chuyển-pt-giữa-chi-nhánh-và-tính-hoa-hồng-theo-mốc-thời-gian)  
  - [KB5: Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh](#kb5-báo-cáo-tỷ-lệ-lấp-đầy-theo-khung-giờ-và-doanh-thu-chi-nhánh)  
  - [KB6: PT tra cứu lịch dạy, xác nhận hoàn thành buổi tập và cập nhật tiến độ học viên](#kb6-pt-tra-cứu-lịch-dạy-xác-nhận-hoàn-thành-buổi-tập-và-cập-nhật-tiến-độ-học-viên)  
  - [KB7: Hội viên tra cứu lịch sử tập luyện, đánh giá PT và kiểm tra số buổi còn lại](#kb7-hội-viên-tra-cứu-lịch-sử-tập-luyện-đánh-giá-pt-và-kiểm-tra-số-buổi-còn-lại)  
  - [KB8: Báo cáo so sánh doanh thu 12 chi nhánh và gói dịch vụ doanh thu cao nhất 6 tháng](#kb8-báo-cáo-so-sánh-doanh-thu-12-chi-nhánh-và-gói-dịch-vụ-doanh-thu-cao-nhất-6-tháng)  
- [3\. Đặc tả chức năng mở rộng (bản rút gọn)](#3-đặc-tả-chức-năng-mở-rộng-bản-rút-gọn)  
  - [3.0 Bảng phân công chức năng mở rộng](#30-bảng-phân-công-chức-năng-mở-rộng)  
  - [CN01: Đăng ký hội viên mới và cấp thẻ, mã QR](#cn01-đăng-ký-hội-viên-mới-và-cấp-thẻ-mã-qr)  
  - [CN02: Bán và gia hạn gói dịch vụ tại quầy, gồm vé Spa lẻ](#cn02-bán-và-gia-hạn-gói-dịch-vụ-tại-quầy-gồm-vé-spa-lẻ)  
  - [CN03: Hội viên gia hạn gói trực tuyến](#cn03-hội-viên-gia-hạn-gói-trực-tuyến)  
  - [CN04: Danh sách hội viên check-in trong ngày theo khung giờ](#cn04-danh-sách-hội-viên-check-in-trong-ngày-theo-khung-giờ)  
  - [CN05: Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại](#cn05-thống-kê-hội-viên-sắp-hết-hạn-hoặc-lâu-ngày-chưa-quay-lại)  
  - [CN06: Đặt và hủy lịch hẹn Spa](#cn06-đặt-và-hủy-lịch-hẹn-spa)  
  - [CN07: Lễ tân tra cứu nhanh tình trạng gói của hội viên tại quầy](#cn07-lễ-tân-tra-cứu-nhanh-tình-trạng-gói-của-hội-viên-tại-quầy)  
  - [CN08: Quản lý xem hiệu suất làm việc của HLV](#cn08-quản-lý-xem-hiệu-suất-làm-việc-của-hlv)  
  - [CN09: PT xem hiệu suất cá nhân và hoa hồng tạm tính theo tháng](#cn09-pt-xem-hiệu-suất-cá-nhân-và-hoa-hồng-tạm-tính-theo-tháng)  
  - [CN10: PT xem danh sách học viên đang phụ trách và số buổi còn lại](#cn10-pt-xem-danh-sách-học-viên-đang-phụ-trách-và-số-buổi-còn-lại)  
  - [CN11: Lập hóa đơn bán lẻ và tra cứu tồn kho](#cn11-lập-hóa-đơn-bán-lẻ-và-tra-cứu-tồn-kho)  
  - [CN12: Hội viên tra cứu điểm Loyalty, hạng và lịch sử chi tiêu](#cn12-hội-viên-tra-cứu-điểm-loyalty-hạng-và-lịch-sử-chi-tiêu)  
  - [CN13: Hội viên đổi điểm lấy voucher](#cn13-hội-viên-đổi-điểm-lấy-voucher)  
  - [CN14: Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh](#cn14-thống-kê-gói-và-sản-phẩm-bán-chạy-nhất-tại-chi-nhánh)  
  - [CN15: Báo cáo tồn kho thực phẩm bổ sung và phụ kiện](#cn15-báo-cáo-tồn-kho-thực-phẩm-bổ-sung-và-phụ-kiện)  
  - [CN16: Thống kê tỷ lệ phân bổ hạng hội viên](#cn16-thống-kê-tỷ-lệ-phân-bổ-hạng-hội-viên)  
  - [CN17: Nhập kho và điều chỉnh tồn kho](#cn17-nhập-kho-và-điều-chỉnh-tồn-kho)  
  - [CN18: Danh sách nhân sự chi nhánh và lịch sử điều chuyển](#cn18-danh-sách-nhân-sự-chi-nhánh-và-lịch-sử-điều-chuyển)  
  - [CN19: Danh sách thiết bị phòng tập và tình trạng](#cn19-danh-sách-thiết-bị-phòng-tập-và-tình-trạng)  
- [Phụ lục A: Quy ước và danh sách chuẩn](#phụ-lục-a-quy-ước-và-danh-sách-chuẩn)  
- [Phụ lục B: Hướng dẫn điền](#phụ-lục-b-hướng-dẫn-điền)

---

## 1\. Tổng quan

*Tác giả: Huy | Người review: Vỹ, Quyên, Mỹ*

### 1.1 Phạm vi và các quyết định đã chốt

* Hệ thống quản lý chuỗi phòng tập FitLife Hub: 12 chi nhánh, đa dịch vụ (Gym, Yoga, GroupX, PT 1-1, Spa/Sauna, sản phẩm phụ trợ).  
* Hệ quản trị CSDL cho Giai đoạn 2: Microsoft SQL Server.  
* Hạng hội viên (Silver, Gold, Platinum) tính theo tổng chi tiêu 12 tháng gần nhất (cuộn theo thời gian). Điểm Loyalty: 1 điểm \= 1.000 VNĐ.  
* Spa có lịch hẹn riêng, quản lý theo kỹ thuật viên Spa; vé Spa lẻ là một loại gói và tạo hóa đơn riêng. GroupX là một loại gói, không đặt lịch theo buổi.  
* Vai trò: Hội viên, PT, Lễ tân, Nhân viên bán hàng, Kỹ thuật viên Spa, Quản lý chi nhánh, Giám đốc (Ban giám đốc).  
* Công cụ quản lý tiến độ: Jira.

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

### 1.3 Bảng phân công 8 kịch bản

| Kịch bản | Mã nghiệp vụ | Tên | Người phụ trách | Người review | Bài toán |
| :---- | :---- | :---- | :---- | :---- | :---- |
| KB1 | NV-01 | Check-in bằng mã QR tại cổng giờ cao điểm | Huy | Vỹ | Bài toán 1 |
| KB2 | NV-01 | Đặt lịch hẹn PT 1-1 và chống xung đột lịch (Overbooking) | Vỹ | Huy | Bài toán 2 |
| KB3 | NV-01 | Thanh toán hóa đơn, cập nhật điểm Loyalty và xét hạng hội viên | Quyên | Mỹ | Bài toán 4 |
| KB4 | NV-01 | Điều chuyển PT giữa chi nhánh và tính hoa hồng theo mốc thời gian | Mỹ | Quyên | Bài toán 5 |
| KB5 | NV-02 | Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh | Mỹ | Quyên | Bài toán 3 |
| KB6 | NV-02 | PT tra cứu lịch dạy, xác nhận hoàn thành buổi tập và cập nhật tiến độ học viên | Vỹ | Huy | Mở rộng PT |
| KB7 | NV-02 | Hội viên tra cứu lịch sử tập luyện, đánh giá PT và kiểm tra số buổi còn lại | Huy | Vỹ | Mở rộng Hội viên |
| KB8 | NV-03 | Báo cáo so sánh doanh thu 12 chi nhánh và gói dịch vụ doanh thu cao nhất 6 tháng | Mỹ | Quyên | Mở rộng Ban giám đốc |

Cặp review cố định: Huy và Vỹ; Quyên và Mỹ.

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

Mục này chứa các nội dung nền không phải kịch bản hay chức năng riêng lẻ: quy trình tổng quát, chính sách và quy định dùng chung. Mỗi chủ đề viết theo mẫu bên dưới; các quy tắc cụ thể sau đó được trích thành quy tắc BR trong các KB và CN liên quan.

Mẫu cho mỗi chủ đề:

* **Mô tả:** \[quy trình hoặc chính sách\]  
* **Quy tắc / chính sách:** \[các quy định, ngưỡng, số liệu\]  
* **Thực thể liên quan:** \[...\]  
* **Được dùng bởi:** \[KB hoặc CN\]

#### 1.5.1.1 \[Huy\] Danh mục dịch vụ và loại gói

* **Mô tả:** \[Gym, Yoga, GroupX (loại gói, không đặt lịch theo buổi), PT 1-1, Spa/Sauna, vé Spa lẻ; thời hạn và giá của từng loại gói.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** GOI\_DICH\_VU, DANG\_KY\_GOI  
* **Được dùng bởi:** CN02, CN03, KB7

#### 1.5.1.2 \[Huy\] Quy trình đăng ký hội viên, cấp thẻ và mã QR, theo dõi thời hạn

* **Mô tả:** \[Luồng tổng quát từ đăng ký đến cấp thẻ, quy định về thời hạn và trạng thái gói.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** HOI\_VIEN, THE\_HOI\_VIEN, DANG\_KY\_GOI  
* **Được dùng bởi:** CN01, CN02, KB1

#### 1.5.1.3 \[Huy\] Quản lý thông tin kỹ thuật viên Spa

* **Mô tả:** \[Thông tin kỹ thuật viên (chuyên môn, chi nhánh làm việc); kỹ thuật viên là thực thể con của NHAN\_SU.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** KY\_THUAT\_VIEN, NHAN\_SU  
* **Được dùng bởi:** CN06

#### 1.5.2.1 \[Vỹ\] Quản lý thông tin HLV

* **Mô tả:** \[Chuyên môn, chứng chỉ, chi nhánh làm việc của HLV; HLV là thực thể con của NHAN\_SU.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** HUAN\_LUYEN\_VIEN, CHUYEN\_MON, NHAN\_SU  
* **Được dùng bởi:** KB2, KB6, CN08, CN09

#### 1.5.2.2 \[Vỹ\] Quy định đặt, hủy lịch PT và khung giờ ca

* **Mô tả:** \[Khung giờ ca cố định (CA\_DAY), điều kiện hủy trước tối thiểu 2 giờ, số buổi PT khả dụng trong gói.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** CA\_DAY, LICH\_HEN\_PT, DANG\_KY\_GOI  
* **Được dùng bởi:** KB2, KB6

#### 1.5.3.1 \[Quyên\] Quản lý kho hàng bán lẻ theo chi nhánh

* **Mô tả:** \[Danh mục sản phẩm, mã SP, danh mục, tồn kho theo từng chi nhánh.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** SAN\_PHAM, DANH\_MUC\_SP, TON\_KHO  
* **Được dùng bởi:** CN11, CN15, CN17

#### 1.5.3.2 \[Quyên\] Quy trình xuất hóa đơn và phương thức thanh toán

* **Mô tả:** \[Hóa đơn cho dịch vụ và sản phẩm; thanh toán bằng Tiền mặt, Thẻ, VNPay; vai trò Lễ tân và Nhân viên bán hàng khi lập hóa đơn.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** HOA\_DON, CHI\_TIET\_HOA\_DON  
* **Được dùng bởi:** KB3, CN02, CN11

#### 1.5.3.3 \[Quyên\] Chính sách Loyalty và quy tắc xét hạng

* **Mô tả:** \[1 điểm bằng 1.000 VNĐ; hạng Silver, Gold, Platinum theo tổng chi tiêu 12 tháng gần nhất (cuộn); ngưỡng từng hạng; quy tắc đổi voucher.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** TAI\_KHOAN\_LOYALTY, HANG\_HOI\_VIEN, LICH\_SU\_TICH\_DIEM, UU\_DAI\_VOUCHER  
* **Được dùng bởi:** KB3, CN12, CN13, CN16

#### 1.5.4.1 \[Mỹ\] Cơ cấu 12 chi nhánh và phân quyền nhân sự

* **Mô tả:** \[Mã chi nhánh, địa chỉ, điện thoại, giờ mở và đóng cửa, dịch vụ và tiện ích có tại chi nhánh; phân quyền Lễ tân, Nhân viên bán hàng, Kỹ thuật viên Spa, Quản lý, Giám đốc.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** CHI\_NHANH, DICH\_VU\_CHI\_NHANH, NHAN\_SU, CHUC\_VU  
* **Được dùng bởi:** KB4, KB5, KB8, CN18

#### 1.5.4.2 \[Mỹ\] Chính sách hoa hồng PT

* **Mô tả:** \[Đơn giá hoặc tỷ lệ hoa hồng theo buổi dạy, cách áp dụng theo chi nhánh tại thời điểm tập.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** CHINH\_SACH\_HOA\_HONG  
* **Được dùng bởi:** KB4, CN09

#### 1.5.4.3 \[Mỹ\] Quản lý thiết bị phòng tập

* **Mô tả:** \[Danh mục thiết bị theo chi nhánh, loại thiết bị (gồm thiết bị cổng) và tình trạng.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** THIET\_BI  
* **Được dùng bởi:** KB1, CN19

### 1.6 Bảng đối chiếu task Tuần 1 với vị trí trong file

Mỗi task "Viết đặc tả..." ở Tuần 1 thuộc một trong ba loại: Kịch bản (A) điền vào mục 2; Chức năng (B) điền vào mục 3 (bản rút gọn); Nền (C) điền vào mục 1.5.

| Thành viên | Task Tuần 1 | Loại | Điền vào |
| :---- | :---- | :---- | :---- |
| Huy | Soạn Bảng giả định chung | Nền | Mục 1.4 của file này (nguồn đầy đủ: mục 3 của kế hoạch) |
| Huy | Soạn Bảng độ phủ yêu cầu của đề | Nền | Mục 1.7 |
| Huy | Đặc tả đăng ký hội viên mới, cấp thẻ và mã QR | Chức năng (B) | CN01 |
| Huy | Đặc tả mua gói (Gym, Yoga, GroupX, PT 1-1, Spa), vé Spa lẻ (hóa đơn do Quyên lập), theo dõi thời hạn | Chức năng (B) và nền (C) | CN02 (bán, gia hạn, vé Spa lẻ, quy tắc thời hạn); danh mục dịch vụ và loại gói ở mục 1.5 |
| Huy | Đặc tả đặt, hủy lịch hẹn Spa | Chức năng (B) | CN06 |
| Huy | Đặc tả quản lý thông tin kỹ thuật viên Spa | Nền (C) | Mục 1.5 (Huy) |
| Huy | Đặc tả quét thẻ hoặc QR tại cổng; mô tả chi tiết Kịch bản 1 | Kịch bản (A) | KB1 |
| Huy | Mô tả chi tiết Kịch bản 7 (phía Hội viên); xem hạn gói còn lại, tra cứu nhật ký ra/vào | Kịch bản (A) | KB7 |
| Huy | Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại | Chức năng (B) | CN05 |
| Vỹ | Đặc tả quản lý thông tin HLV (chuyên môn, chứng chỉ, chi nhánh làm việc) | Nền (C) | Mục 1.5 (Vỹ) |
| Vỹ | Đặc tả đặt lịch hẹn 1-1; mô tả chi tiết Kịch bản 2; hội viên đặt, hủy lịch PT | Kịch bản (A) | KB2 |
| Vỹ | Mô tả chi tiết Kịch bản 6; PT xem ca dạy, ghi nhận hoàn thành, cập nhật chỉ số cơ thể | Kịch bản (A) | KB6 |
| Vỹ | PT xem hiệu suất (số buổi dạy, điểm đánh giá) | Chức năng (B) | CN09 (PT xem), CN08 (quản lý xem) |
| Vỹ | Hội viên chấm sao cho PT | Kịch bản (A) | KB7 |
| Quyên | Đặc tả quản lý kho hàng bán lẻ theo chi nhánh | Nền (C) và chức năng (B) | Mục 1.5 (Quyên); CN15 (báo cáo tồn kho), CN17 (nhập kho) |
| Quyên | Đặc tả xuất hóa đơn cho dịch vụ và sản phẩm, phương thức thanh toán | Kịch bản (A) và chức năng (B) | KB3 (gói, dịch vụ); CN11 (bán lẻ sản phẩm); quy trình thanh toán ở mục 1.5 (Quyên) |
| Quyên | Đặc tả chính sách Loyalty và quy tắc xét hạng | Nền (C) | Mục 1.5 (Quyên); trích quy tắc vào KB3 |
| Quyên | Mô tả chi tiết Kịch bản 3 | Kịch bản (A) | KB3 |
| Quyên | Hội viên tra cứu điểm, lịch sử chi tiêu; đổi điểm lấy voucher | Chức năng (B) | CN12, CN13 |
| Quyên | Thống kê sản phẩm và gói bán chạy, tồn kho, tỷ lệ phân bổ hạng | Chức năng (B) | CN14, CN15, CN16 |
| Mỹ | Đặc tả cơ cấu 12 chi nhánh và phân quyền nhân sự | Nền (C) | Mục 1.5 (Mỹ) |
| Mỹ | Đặc tả điều chuyển nhân sự và PT giữa chi nhánh; mô tả chi tiết Kịch bản 4 | Kịch bản (A) | KB4 |
| Mỹ | Đặc tả chính sách hoa hồng PT | Nền (C) | Mục 1.5 (Mỹ); trích quy tắc vào KB4 |
| Mỹ | Mô tả chi tiết Kịch bản 5 | Kịch bản (A) | KB5 |
| Mỹ | Mô tả chi tiết Kịch bản 8 | Kịch bản (A) | KB8 |
| Mỹ | Quản lý thiết bị phòng tập, gồm thiết bị cổng | Nền (C) và chức năng (B) | Mục 1.5 (Mỹ); CN19 |

### 1.7 Độ phủ yêu cầu truy vấn của đề

Mỗi yêu cầu của đề có vị trí và người phụ trách tương ứng (chi tiết nguồn ở mục 5.5 của kế hoạch).  
Cấp chi nhánh (mục 4 của đề):

* Doanh thu theo ngày, tháng, quý, năm: KB5 (Mỹ).  
* Danh sách hội viên check-in trong ngày theo khung giờ: CN04 (Huy).  
* Gói tập và sản phẩm bán chạy nhất tại chi nhánh: CN14 (Quyên).  
* Báo cáo tồn kho thực phẩm bổ sung và phụ kiện: CN15 (Quyên).  
* Tra cứu lịch sử tập luyện và lịch hẹn PT của một hội viên: KB7 (Huy và Vỹ).  
* Hiệu suất làm việc của HLV: CN08 (Vỹ).  
* Hội viên sắp hết hạn gói hoặc lâu ngày chưa quay lại: CN05 (Huy).

Cấp công ty và Ban giám đốc (mục 4 của đề):

* Doanh thu toàn hệ thống và so sánh giữa các chi nhánh: KB8 (Mỹ).  
* Gói dịch vụ mang lại doanh thu cao nhất trong 6 tháng gần nhất: KB8 (Mỹ).  
* Tỷ lệ phân bổ hạng hội viên: CN16 (Quyên).  
* Quản lý nhân sự toàn hệ thống (điều chuyển, tính hoa hồng): KB4 (Mỹ) và mục 1.5 (Mỹ).

Bổ sung từ mô tả 5 vấn đề của đề: tỷ lệ lấp đầy phòng tập theo khung giờ (KB5, Mỹ); tính hoa hồng PT theo chi nhánh tại thời điểm tập (KB4, Mỹ).

---

## 2\. Đặc tả nghiệp vụ trọng điểm (8 kịch bản)

### KB1: Check-in bằng mã QR tại cổng giờ cao điểm

*Mã nghiệp vụ: NV-Huy-01 | Người phụ trách: Huy | Người review: Vỹ  | Task Jira: \[mã task\]*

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

| Thực thể | Thuộc tính then chốt | Chủ sở hữu |
| :---- | :---- | :---- |
| HOI\_VIEN | MaHV (PK), HoTen | Huy |
| THE\_HOI\_VIEN | MaThe (PK), MaQR, MaHV (FK), TrangThai | Huy |
| DANG\_KY\_GOI | MaDK (PK), MaHV (FK), MaGoi (FK), NgayBatDau, NgayHetHan, TrangThai | Huy |
| LICH\_SU\_CHECKIN | MaCheckIn (PK), MaHV (FK), MaCN (FK), MaThietBi (FK), GioVao, GioRa | Huy |
| THIET\_BI | MaThietBi (PK), MaCN (FK), Loai | Mỹ |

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

### KB2: Đặt lịch hẹn PT 1-1 và chống xung đột lịch (Overbooking)

*Mã nghiệp vụ: NV-Vỹ-01 | Người phụ trách: Vỹ | Người review: Huy  | Task Jira: \[mã task\]*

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

| Thực thể | Thuộc tính then chốt | Chủ sở hữu |
| :---- | :---- | :---- |
| HOI\_VIEN | \[MaXX (PK), ...\] | Huy |
| DANG\_KY\_GOI | \[MaXX (PK), ...\] | Huy |
| HUAN\_LUYEN\_VIEN | \[MaXX (PK), ...\] | Vỹ |
| CA\_DAY | \[MaXX (PK), ...\] | Vỹ |
| LICH\_HEN\_PT | \[MaXX (PK), ...\] | Vỹ |
| CHI\_NHANH | \[MaXX (PK), ...\] | Mỹ |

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

### KB3: Thanh toán hóa đơn, cập nhật điểm Loyalty và xét hạng hội viên

*Mã nghiệp vụ: NV-Quyên-01 | Người phụ trách: Quyên | Người review: Mỹ  | Task Jira: \[mã task\]* 

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Thanh toán hóa đơn, cập nhật điểm Loyalty và xét hạng hội viên  
* **Mô tả:** Hội viên thanh toán gia hạn gói hoặc mua sản phẩm tại quầy. Hệ thống in hóa đơn, cập nhật điểm Loyalty và xét hạng mà không làm trễ giao dịch (Bài toán 4).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Lễ tân, Nhân viên bán hàng (lập hóa đơn)

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 \[Tên điều kiện\]**  
  * \[Điều kiện dữ liệu phải đúng trước khi bắt đầu, viết sao cho kiểm tra được\]  
* **3.2 \[Tên điều kiện\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Hội viên có tài khoản Loyalty; hóa đơn xác định được nhân viên lập và chi nhánh.*

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR3-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc, nêu rõ ngưỡng, điều kiện, ngoại lệ nếu có\]  
* **BR3-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): 1 điểm \= 1.000 VNĐ; hạng Silver, Gold, Platinum theo tổng chi tiêu 12 tháng gần nhất (cuộn); phương thức thanh toán gồm Tiền mặt, Thẻ, VNPay; đơn giá lưu theo giá tại thời điểm bán; điểm không âm.*

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. \[Tác nhân thực hiện hành động hoặc hệ thống nhận yêu cầu.\]  
  2. \[SELECT `[BANG]`: điều kiện lọc, các cột lấy ra.\]  
  3. \[Kiểm tra quy tắc BR3-xx.\]  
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
| E3-01 | \[Mô tả, trích BR3-xx\] | \[ROLLBACK / Từ chối, không ghi dữ liệu\] | \[Nội dung thông báo\] |
| E3-02 | \[...\] | \[...\] | \[...\] |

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
| Số hóa đơn mỗi ngày | 980 đến 1.240, giá trị tính toán 1.100 (mục 3.2) | 1.100 |
| Số hóa đơn trong 17h-20h | 1.100 x 65% (mục 3.4) | khoảng 715 (640 đến 810\) |
| Số hóa đơn mỗi giây (trung bình) | 715 / 10.800 giây | khoảng 0,07 |
| \[Số lần trong giờ cao điểm\] | \[công thức\] | \[số\] |

* **8.3 Thời gian phản hồi mục tiêu**  
  * \[Ví dụ: dưới 50 ms mỗi lượt xác thực\]

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt | Chủ sở hữu |
| :---- | :---- | :---- |
| HOA\_DON | \[MaXX (PK), ...\] | Quyên |
| CHI\_TIET\_HOA\_DON | \[MaXX (PK), ...\] | Quyên |
| TAI\_KHOAN\_LOYALTY | \[MaXX (PK), ...\] | Quyên |
| HANG\_HOI\_VIEN | \[MaXX (PK), ...\] | Quyên |
| LICH\_SU\_TICH\_DIEM | \[MaXX (PK), ...\] | Quyên |
| LICH\_SU\_THAY\_DOI\_HANG | \[MaXX (PK), ...\] | Quyên |
| HOI\_VIEN | \[MaXX (PK), ...\] | Huy |
| NHAN\_SU | \[MaXX (PK), ...\] | Mỹ |
| CHI\_NHANH | \[MaXX (PK), ...\] | Mỹ |

*Các thực thể trên là gợi ý từ kế hoạch; thêm hoặc bớt theo thực tế. Thực thể dùng chung chỉ tham chiếu, không tự thêm thuộc tính (mục 6.2 của kế hoạch).*

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC3-01 \[Tên ràng buộc\]** (từ BR3-xx)  
  * **Loại:** \[Miền giá trị / Khóa và liên bộ / Tham chiếu / Liên thuộc tính / Liên quan hệ\]  
  * **Nội dung:** \[...\]  
  * **Cách xử lý dự kiến:** \[Khai báo (CHECK, UNIQUE, FK) / Trigger / Stored procedure\]  
* **RC3-02 \[Tên ràng buộc\]**  
  * \[...\]

#### 11\. Ghi chú định hướng Giai đoạn 2

* \[Chỉ ghi hướng giải quyết, chưa cam kết kỹ thuật cụ thể.\]  
* \[Chỉ số sẽ đo: ví dụ số trang đọc, thời gian xử lý mỗi giao dịch.\]

*Gợi ý (đề xuất, nhóm xác nhận): Bài toán 4: không tính lại hạng bằng cách quét toàn bộ hóa đơn 12 tháng trong giao dịch in hóa đơn; đánh giá bảng chi tiêu theo tháng của hội viên; đo thời gian xử lý mỗi hóa đơn (không đo thông lượng).*

---

### KB4: Điều chuyển PT giữa chi nhánh và tính hoa hồng theo mốc thời gian

*Mã nghiệp vụ: NV-Mỹ-01 | Người phụ trách: Mỹ | Người review: Quyên  | Task Jira: \[mã task\]* 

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

| Thực thể | Thuộc tính then chốt | Chủ sở hữu |
| :---- | :---- | :---- |
| NHAN\_SU | \[MaXX (PK), ...\] | Mỹ |
| LICH\_SU\_DIEU\_CHUYEN | \[MaXX (PK), ...\] | Mỹ |
| CHI\_NHANH | \[MaXX (PK), ...\] | Mỹ |
| CHINH\_SACH\_HOA\_HONG | \[MaXX (PK), ...\] | Mỹ |
| HUAN\_LUYEN\_VIEN | \[MaXX (PK), ...\] | Vỹ |
| LICH\_HEN\_PT | \[MaXX (PK), ...\] | Vỹ |
| CHI\_TIET\_BUOI\_TAP | \[MaXX (PK), ...\] | Vỹ |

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

### KB5: Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh

*Mã nghiệp vụ: NV-Mỹ-02 | Người phụ trách: Mỹ | Người review: Quyên  | Task Jira: \[mã task\]* 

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

| Thực thể | Thuộc tính then chốt | Chủ sở hữu |
| :---- | :---- | :---- |
| LICH\_SU\_CHECKIN | \[MaXX (PK), ...\] | Huy |
| HOA\_DON | \[MaXX (PK), ...\] | Quyên |
| CHI\_NHANH | \[MaXX (PK), ...\] | Mỹ |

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

### KB6: PT tra cứu lịch dạy, xác nhận hoàn thành buổi tập và cập nhật tiến độ học viên

*Mã nghiệp vụ: NV-Vỹ-02 | Người phụ trách: Vỹ | Người review: Huy | Task Jira: \[mã task\]*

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

| Thực thể | Thuộc tính then chốt | Chủ sở hữu |
| :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | \[MaXX (PK), ...\] | Vỹ |
| LICH\_HEN\_PT | \[MaXX (PK), ...\] | Vỹ |
| CHI\_TIET\_BUOI\_TAP | \[MaXX (PK), ...\] | Vỹ |
| CHI\_SO\_THE\_HINH | \[MaXX (PK), ...\] | Vỹ |
| HOI\_VIEN | \[MaXX (PK), ...\] | Huy |
| DANG\_KY\_GOI | \[MaXX (PK), ...\] | Huy |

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

### KB7: Hội viên tra cứu lịch sử tập luyện, đánh giá PT và kiểm tra số buổi còn lại

*Mã nghiệp vụ: NV-Huy-02 | Người phụ trách: Huy | Người review: Vỹ | Task Jira: \[mã task\]* 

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

| Thực thể | Thuộc tính then chốt | Chủ sở hữu |
| :---- | :---- | :---- |
| HOI\_VIEN | \[MaXX (PK), ...\] | Huy |
| LICH\_SU\_CHECKIN | \[MaXX (PK), ...\] | Huy |
| DANG\_KY\_GOI | \[MaXX (PK), ...\] | Huy |
| LICH\_HEN\_PT | \[MaXX (PK), ...\] | Vỹ |
| CHI\_TIET\_BUOI\_TAP | \[MaXX (PK), ...\] | Vỹ |
| DANH\_GIA\_PT | \[MaXX (PK), ...\] | Vỹ |
| CHI\_SO\_THE\_HINH | \[MaXX (PK), ...\] | Vỹ |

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

### KB8: Báo cáo so sánh doanh thu 12 chi nhánh và gói dịch vụ doanh thu cao nhất 6 tháng

*Mã nghiệp vụ: NV-Mỹ-03 | Người phụ trách: Mỹ | Người review: Quyên | Task Jira: \[mã task\]*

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

| Thực thể | Thuộc tính then chốt | Chủ sở hữu |
| :---- | :---- | :---- |
| HOA\_DON | \[MaXX (PK), ...\] | Quyên |
| CHI\_TIET\_HOA\_DON | \[MaXX (PK), ...\] | Quyên |
| GOI\_DICH\_VU | \[MaXX (PK), ...\] | Huy |
| CHI\_NHANH | \[MaXX (PK), ...\] | Mỹ |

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

## 3\. Đặc tả chức năng mở rộng (bản rút gọn)

Dùng cho các chức năng ở mục 5.5 của kế hoạch không phải là 8 kịch bản trọng điểm. Mỗi chức năng một khối rút gọn gồm: mô tả, tác nhân, quy tắc nghiệp vụ chính, bảng dữ liệu tác động và tần suất. Các chức năng "Nếu còn thời gian" chỉ làm khi các chức năng "Ưu tiên cao" đã xong; có thể bỏ khỏi báo cáo nếu bị trễ.

### 3.0 Bảng phân công chức năng mở rộng

| Mã | Tên chức năng | Người phụ trách | Người review | Ưu tiên | Nguồn |
| :---- | :---- | :---- | :---- | :---- | :---- |
| CN01 | Đăng ký hội viên mới và cấp thẻ, mã QR | Huy | Vỹ | Ưu tiên cao | Nhóm bổ sung (mục 5.5, Phần B) |
| CN02 | Bán và gia hạn gói dịch vụ tại quầy, gồm vé Spa lẻ | Huy | Vỹ | Ưu tiên cao | Nhóm bổ sung (mục 5.5, Phần B) |
| CN03 | Hội viên gia hạn gói trực tuyến | Huy | Vỹ | Ưu tiên cao | Nhóm bổ sung (mục 5.5, Phần B) |
| CN04 | Danh sách hội viên check-in trong ngày theo khung giờ | Huy | Vỹ | Ưu tiên cao | Đề bài (mục 4 của đề, cấp chi nhánh) |
| CN05 | Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại | Huy | Vỹ | Ưu tiên cao | Đề bài (mục 4 của đề, cấp chi nhánh) |
| CN06 | Đặt và hủy lịch hẹn Spa | Huy | Vỹ | Nếu còn thời gian | Nhóm bổ sung (mục 5.5, Phần B) |
| CN07 | Lễ tân tra cứu nhanh tình trạng gói của hội viên tại quầy | Huy | Vỹ | Nếu còn thời gian | Nhóm bổ sung (mục 5.5, Phần B) |
| CN08 | Quản lý xem hiệu suất làm việc của HLV | Vỹ | Huy | Ưu tiên cao | Đề bài (mục 4 của đề, cấp chi nhánh) |
| CN09 | PT xem hiệu suất cá nhân và hoa hồng tạm tính theo tháng | Vỹ | Huy | Ưu tiên cao | Nhóm bổ sung (mục 5.5, Phần B); phối hợp Mỹ |
| CN10 | PT xem danh sách học viên đang phụ trách và số buổi còn lại | Vỹ | Huy | Nếu còn thời gian | Nhóm bổ sung (mục 5.5, Phần B) |
| CN11 | Lập hóa đơn bán lẻ và tra cứu tồn kho | Quyên | Mỹ | Ưu tiên cao | Nhóm bổ sung (mục 5.5, Phần B) |
| CN12 | Hội viên tra cứu điểm Loyalty, hạng và lịch sử chi tiêu | Quyên | Mỹ | Ưu tiên cao | Nhóm bổ sung (mục 5.5, Phần B) |
| CN13 | Hội viên đổi điểm lấy voucher | Quyên | Mỹ | Ưu tiên cao | Nhóm bổ sung (mục 5.5, Phần B) |
| CN14 | Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh | Quyên | Mỹ | Ưu tiên cao | Đề bài (mục 4 của đề, cấp chi nhánh) |
| CN15 | Báo cáo tồn kho thực phẩm bổ sung và phụ kiện | Quyên | Mỹ | Ưu tiên cao | Đề bài (mục 4 của đề, cấp chi nhánh) |
| CN16 | Thống kê tỷ lệ phân bổ hạng hội viên | Quyên | Mỹ | Ưu tiên cao | Đề bài (mục 4 của đề, cấp công ty) |
| CN17 | Nhập kho và điều chỉnh tồn kho | Quyên | Mỹ | Nếu còn thời gian | Nhóm bổ sung (mục 5.5, Phần B) |
| CN18 | Danh sách nhân sự chi nhánh và lịch sử điều chuyển | Mỹ | Quyên | Nếu còn thời gian | Nhóm bổ sung (mục 5.5, Phần B) |
| CN19 | Danh sách thiết bị phòng tập và tình trạng | Mỹ | Quyên | Nếu còn thời gian | Nhóm bổ sung (mục 5.5, Phần B) |

### 3.0.1 Mẫu khối trống (copy khi cần thêm chức năng)

Phần nằm giữa hai dòng đánh dấu bên dưới là mẫu; xóa các dòng đánh dấu khi dùng.

### CNxx: \[Tên chức năng\]

*Mã chức năng: CNxx | Người phụ trách: \[TV?\] | Người review: \[TV?\]  | Task Jira: \[mã task\]*

#### 1\. Mô tả

* **Tên chức năng:** \[Một câu ngắn, bắt đầu bằng động từ\]  
* **Mô tả:** \[1 đến 2 câu\]

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** \[Chọn từ danh sách chuẩn\]  
* **Tác nhân phụ / hệ thống:** \[Chọn từ danh sách chuẩn, hoặc "Không có"\]

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CNxx-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| \[THUC\_THE\] | \[TV?\] | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

---

### CN01: Đăng ký hội viên mới và cấp thẻ, mã QR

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

### CN02: Bán và gia hạn gói dịch vụ tại quầy, gồm vé Spa lẻ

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| GOI\_DICH\_VU | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| HOA\_DON | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_HOA\_DON | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| NHAN\_SU | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Đăng ký và gia hạn gói 150 đến 200 giao dịch mỗi ngày, gói PT 30 đến 50, vé Spa lẻ 180 đến 240 (mục 3.2).*

---

### CN03: Hội viên gia hạn gói trực tuyến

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| GOI\_DICH\_VU | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| HOA\_DON | Quyên | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Khoảng 40 giao dịch mỗi ngày, bằng 30% số giao dịch gia hạn (mục 3.3).*

---

### CN04: Danh sách hội viên check-in trong ngày theo khung giờ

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| LICH\_SU\_CHECKIN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2); dữ liệu log khoảng 540.000 dòng mỗi tháng (mục 3.4).*

---

### CN05: Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| DANG\_KY\_GOI | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_CHECKIN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày; có thể chạy trong báo cáo vận hành toàn chuỗi 1 lần mỗi ngày (mục 3.2).*

---

### CN06: Đặt và hủy lịch hẹn Spa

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| LICH\_HEN\_SPA | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| KY\_THUAT\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| CA\_DAY | Vỹ | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): 180 đến 240 lịch hẹn mỗi ngày; khoảng 20 đến 24 lượt hủy mỗi ngày (mục 3.2, 3.3).*

---

### CN07: Lễ tân tra cứu nhanh tình trạng gói của hội viên tại quầy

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| THE\_HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Khoảng 300 lượt mỗi ngày, khoảng 25 lượt mỗi chi nhánh (mục 3.3).*

---

### CN08: Quản lý xem hiệu suất làm việc của HLV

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | Vỹ | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_BUOI\_TAP | Vỹ | \[Đọc / Ghi\] | \[mục đích\] |
| DANH\_GIA\_PT | Vỹ | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2); dữ liệu khoảng 46.200 buổi dạy mỗi tháng (mục 3.4).*

---

### CN09: PT xem hiệu suất cá nhân và hoa hồng tạm tính theo tháng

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | Vỹ | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_BUOI\_TAP | Vỹ | \[Đọc / Ghi\] | \[mục đích\] |
| DANH\_GIA\_PT | Vỹ | \[Đọc / Ghi\] | \[mục đích\] |
| CHINH\_SACH\_HOA\_HONG | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_DIEU\_CHUYEN | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Mỗi PT 1 lượt mỗi tuần, khoảng 55 lượt mỗi ngày (mục 3.3).*

---

### CN10: PT xem danh sách học viên đang phụ trách và số buổi còn lại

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| LICH\_HEN\_PT | Vỹ | \[Đọc / Ghi\] | \[mục đích\] |
| HUAN\_LUYEN\_VIEN | Vỹ | \[Đọc / Ghi\] | \[mục đích\] |
| DANG\_KY\_GOI | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Mỗi PT 2 lượt mỗi ngày, khoảng 770 lượt mỗi ngày (mục 3.3).*

---

### CN11: Lập hóa đơn bán lẻ và tra cứu tồn kho

*Mã chức năng: CN11 | Người phụ trách: Quyên | Người review: Mỹ |  Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Lập hóa đơn bán lẻ và tra cứu tồn kho  
* **Mô tả:** Nhân viên bán hàng tra cứu tồn kho và lập hóa đơn bán lẻ sản phẩm phụ trợ (nước khoáng, whey, phụ kiện) tại chi nhánh.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Nhân viên bán hàng  
* **Tác nhân phụ / hệ thống:** Hội viên

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN11-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN11-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Không bán vượt tồn kho; bán làm giảm tồn kho của chi nhánh; đơn giá lưu theo giá tại thời điểm bán; thanh toán bằng Tiền mặt, Thẻ hoặc VNPay.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| HOA\_DON | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_HOA\_DON | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| SAN\_PHAM | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| DANH\_MUC\_SP | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| TON\_KHO | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| NHAN\_SU | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Bán lẻ 600 đến 750 giao dịch mỗi ngày; tra cứu tồn kho khoảng 1.000 lượt mỗi ngày (mục 3.2, 3.3).*

---

### CN12: Hội viên tra cứu điểm Loyalty, hạng và lịch sử chi tiêu

*Mã chức năng: CN12 | Người phụ trách: Quyên | Người review: Mỹ |  Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Hội viên tra cứu điểm Loyalty, hạng và lịch sử chi tiêu  
* **Mô tả:** Hội viên xem điểm tích lũy hiện tại, hạng hiện tại và lịch sử chi tiêu, tích điểm của mình (liên quan KB3).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN12-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN12-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Hội viên chỉ xem dữ liệu của chính mình; hiển thị điểm hiện tại, hạng hiện tại và lịch sử biến động.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| TAI\_KHOAN\_LOYALTY | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| HANG\_HOI\_VIEN | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_TICH\_DIEM | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| HOA\_DON | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Nằm trong tổng lượt tra cứu của hội viên 7.200 đến 14.400 lượt mỗi ngày (mục 3.3, 3.4).*

---

### CN13: Hội viên đổi điểm lấy voucher

*Mã chức năng: CN13 | Người phụ trách: Quyên | Người review: Mỹ |  Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Hội viên đổi điểm lấy voucher  
* **Mô tả:** Hội viên dùng điểm tích lũy để đổi voucher ưu đãi.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Hội viên  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN13-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN13-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Chỉ đổi khi đủ điểm; đổi thành công thì trừ điểm và ghi lịch sử; 1 điểm bằng 1.000 VNĐ chi tiêu khi tích điểm.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| UU\_DAI\_VOUCHER | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| TAI\_KHOAN\_LOYALTY | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_TICH\_DIEM | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | Huy | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Khoảng 40 lượt mỗi ngày (mục 3.3).*

---

### CN14: Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh

*Mã chức năng: CN14 | Người phụ trách: Quyên | Người review: Mỹ | Nguồn: Đề bài (mục 4 của đề, cấp chi nhánh) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh  
* **Mô tả:** Quản lý chi nhánh xem gói tập và sản phẩm bán chạy nhất tại chi nhánh trong một kỳ.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN14-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN14-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Tiêu chí "bán chạy" (theo số lượng hay doanh thu) và độ dài kỳ do nhóm quy định và ghi ở mục này.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| HOA\_DON | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_HOA\_DON | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| SAN\_PHAM | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| GOI\_DICH\_VU | Huy | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2).*

---

### CN15: Báo cáo tồn kho thực phẩm bổ sung và phụ kiện

*Mã chức năng: CN15 | Người phụ trách: Quyên | Người review: Mỹ | Nguồn: Đề bài (mục 4 của đề, cấp chi nhánh) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Báo cáo tồn kho thực phẩm bổ sung và phụ kiện  
* **Mô tả:** Quản lý chi nhánh xem tồn kho theo từng sản phẩm tại chi nhánh.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN15-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN15-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Tồn kho theo cặp (chi nhánh, sản phẩm); số lượng tồn không âm.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| TON\_KHO | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| SAN\_PHAM | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| DANH\_MUC\_SP | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2).*

---

### CN16: Thống kê tỷ lệ phân bổ hạng hội viên

*Mã chức năng: CN16 | Người phụ trách: Quyên | Người review: Mỹ | Nguồn: Đề bài (mục 4 của đề, cấp công ty) | Ưu tiên: Ưu tiên cao | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Thống kê tỷ lệ phân bổ hạng hội viên  
* **Mô tả:** Ban giám đốc xem số lượng và tỷ lệ hội viên theo từng hạng Silver, Gold, Platinum.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Giám đốc  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN16-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN16-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Thống kê theo hạng hiện tại của hội viên.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| TAI\_KHOAN\_LOYALTY | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| HANG\_HOI\_VIEN | Quyên | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc và báo cáo toàn chuỗi mỗi ngày (mục 3.2).*

---

### CN17: Nhập kho và điều chỉnh tồn kho

*Mã chức năng: CN17 | Người phụ trách: Quyên | Người review: Mỹ | Nguồn: Nhóm bổ sung (mục 5.5, Phần B) | Ưu tiên: Nếu còn thời gian | Task Jira: \[mã task\]* 

#### 1\. Mô tả

* **Tên chức năng:** Nhập kho và điều chỉnh tồn kho  
* **Mô tả:** Nhân viên bán hàng ghi phiếu nhập kho và điều chỉnh tồn kho của sản phẩm tại chi nhánh.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Nhân viên bán hàng  
* **Tác nhân phụ / hệ thống:** Không có

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN17-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN17-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Nhập làm tăng tồn kho; điều chỉnh có lý do và người thực hiện; tồn kho không âm.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| TON\_KHO | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| SAN\_PHAM | Quyên | \[Đọc / Ghi\] | \[mục đích\] |
| NHAN\_SU | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): 12 phiếu mỗi ngày (mỗi chi nhánh một phiếu), mỗi phiếu khoảng 10 dòng sản phẩm (mục 3.3).*

---

### CN18: Danh sách nhân sự chi nhánh và lịch sử điều chuyển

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| NHAN\_SU | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_DIEU\_CHUYEN | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |
| CHUC\_VU | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2).*

---

### CN19: Danh sách thiết bị phòng tập và tình trạng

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

| Thực thể / Bảng | Chủ sở hữu | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- | :---- |
| THIET\_BI | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | Mỹ | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2).*

---

## Phụ lục A: Quy ước và danh sách chuẩn

### A1. Quy ước đặt mã

* Mã nghiệp vụ của kịch bản: `NV-[nn]` (ghi ở dòng in nghiêng đầu mỗi đặc tả KB).  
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
* Trạng thái tài liệu: Nháp, Đã review, Đã chốt.

## Phụ lục B: Hướng dẫn điền

* Chọn đúng loại trước khi viết: kịch bản trọng điểm dùng mục 2, chức năng mở rộng dùng mục 3, chính sách và quy trình nền dùng mục 1.5. Xem mục 1.6.  
* Điền thay cho mọi chỗ trong dấu `[ ]`. Dòng "Gợi ý (đề xuất, nhóm xác nhận)" chỉ là gợi ý từ kế hoạch; dùng xong thì xóa dòng đó hoặc chuyển nội dung thành mục chính thức.  
* Không bỏ mục nào. Mục nào chưa có nội dung thì ghi "Không có" kèm lý do ngắn.  
* Mục 3 viết dạng "X phải tồn tại hoặc phải ở trạng thái Y", không viết thao tác của người dùng.  
* Mục 4: mỗi quy tắc một ý, có mã để mục 5, 6, 10 trích dẫn.  
* Mục 5: mỗi bước ghi rõ thao tác (SELECT, INSERT, UPDATE), bảng liên quan và điều kiện; luồng chính kết thúc bằng COMMIT. Nhánh rẽ là tình huống hợp lệ nhưng khác luồng chính; tình huống vi phạm quy tắc đưa vào mục 6\.  
* Mục 6: mọi điểm có thể làm giao dịch thất bại đều có một dòng, ghi rõ có ROLLBACK hay không.  
* Mục 8.2: ghi công thức và tham chiếu mục của Bảng giả định chung, không ghi số trần.  
* Mục 9: đầu vào cho ERD ở Tuần 2\. Mục 10: đầu vào cho danh mục ràng buộc ở Tuần 2 và Tuần 3\. Mục 11: chỉ ghi hướng, chưa cam kết kỹ thuật.  
* Sau khi điền xong: đổi Trạng thái sang "In review" khi người review đã nhận xét trên task Jira, và sang "Done" khi nhóm thống nhất.