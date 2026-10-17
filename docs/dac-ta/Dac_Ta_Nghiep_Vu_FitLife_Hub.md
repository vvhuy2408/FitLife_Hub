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

* **Mô tả:** \[Danh mục sản phẩm, mã SP, danh mục, tồn kho theo từng chi nhánh.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** SAN\_PHAM, DANH\_MUC\_SP, TON\_KHO

#### 1.5.3.2 \[Quyên\] Quy trình xuất hóa đơn và phương thức thanh toán

* **Mô tả:** \[Hóa đơn cho dịch vụ và sản phẩm; thanh toán bằng Tiền mặt, Thẻ, VNPay; vai trò Lễ tân và Nhân viên bán hàng khi lập hóa đơn.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** HOA\_DON, CHI\_TIET\_HOA\_DON

#### 1.5.3.3 \[Quyên\] Chính sách Loyalty và quy tắc xét hạng

* **Mô tả:** \[1 điểm bằng 1.000 VNĐ; hạng Silver, Gold, Platinum theo tổng chi tiêu 12 tháng gần nhất (cuộn); ngưỡng từng hạng; quy tắc đổi voucher.\]  
* **Quy tắc / chính sách:** \[...\]  
* **Thực thể liên quan:** TAI\_KHOAN\_LOYALTY, HANG\_HOI\_VIEN, LICH\_SU\_TICH\_DIEM, UU\_DAI\_VOUCHER

#### 1.5.4.1 \[Mỹ\] Cơ cấu 12 chi nhánh và phân quyền nhân sự

* **Mô tả:** Quản lý thông tin định danh và thông số vận hành của 12 chi nhánh thuộc chuỗi FitLife Hub (bao gồm mã chi nhánh, tên chi nhánh, địa chỉ, điện thoại, giờ mở và đóng cửa, sức chứa tối đa thiết kế khoảng 600 người/chi nhánh theo Bảng giả định chung, danh mục dịch vụ và tiện ích có tại chi nhánh). Quy định cơ chế phân quyền và phạm vi truy cập dữ liệu chi tiết cho 6 vai trò nhân sự gồm lễ tân, nhân viên bán hàng, kỹ thuật viên Spa, huấn luyện viên cá nhân (PT), quản lý chi nhánh và ban giám đốc.
* **Quy tắc / chính sách:** 
  - **Cơ cấu quản lý thông tin 12 chi nhánh:**
    - Mỗi chi nhánh được định danh bằng MaCN duy nhất, lưu trữ đầy đủ thông tin (TenCN, DiaChi, Sdt), khung giờ vận hành cố định (GioMoCua, GioDongCua) và sức chứa tối đa (SucChua, quy chuẩn khoảng 600 người/chi nhánh theo Bảng giả định chung) làm căn cứ phục vụ giám sát và tính toán tỷ lệ lấp đầy phòng tập.
    - **Cấu hình dịch vụ & tiện ích:** Mỗi chi nhánh được thiết lập danh mục dịch vụ/tiện ích hiện có trong bảng DICH_VU_CHI_NHANH (ví dụ: Khu Gym, Phòng Yoga, Phòng GroupX, Khu Spa, Cửa hàng F&B) để phục vụ việc tra cứu của hội viên và làm căn cứ kiểm tra ràng buộc khi hội viên đặt lịch hẹn.
  - **Chính sách phân quyền nhân sự theo vai trò:**
    - Lễ tân: Đăng ký hội viên mới, bán/gia hạn gói tập tại quầy, phát hành thẻ/mã QR, tra cứu trạng thái gói tập và hỗ trợ xác thực hội viên ra/vào quầy.
    - Nhân viên bán hàng: Lập hóa đơn bán lẻ thực phẩm bổ sung/phụ kiện (Whey, nước uống, thảm,...), tra cứu tồn kho sản phẩm theo chi nhánh, lập phiếu nhập kho và kiểm kê tồn kho.
    - Kỹ thuật viên Spa: Xem lịch hẹn Spa được phân công, xác nhận hoàn thành ca trị liệu. Một kỹ thuật viên trong một ca chỉ nhận tối đa 01 lịch hẹn Spa chưa bị hủy.
    - Huấn luyện viên cá nhân (PT): Xem lịch dạy theo tuần, xác nhận hoàn thành ca dạy, cập nhật chỉ số InBody và nhật ký tiến độ của học viên (KB6); xem danh sách học viên đang phụ trách và số buổi PT còn lại trong gói của từng học viên (CN10); xem hiệu suất cá nhân (số ca dạy hoàn thành, điểm đánh giá trung bình từ hội viên) và xem hoa hồng tạm tính theo tháng dựa trên các buổi dạy thực tế (CN09).
    - Quản lý chi nhánh: Xem báo cáo doanh thu đóng ca tại chi nhánh, giám sát tỷ lệ lấp đầy phòng tập giờ cao điểm (KB5); quản lý danh sách nhân sự tại chi nhánh và tra cứu lịch sử điều chuyển công tác (CN18); quản lý danh sách thiết bị phòng tập cùng tình trạng hoạt động (CN19); xem báo cáo hiệu suất làm việc của các HLV/PT thuộc chi nhánh (CN08); đề xuất khung hoa hồng và theo dõi kết quả truy vấn tổng hợp hoa hồng PT phát sinh tại chi nhánh do mình phụ trách (kết quả truy vấn kết xuất từ dữ liệu buổi tập hoàn thành).
    - Ban giám đốc: Truy cập toàn bộ báo cáo doanh thu của 12 chi nhánh, so sánh hiệu quả kinh doanh giữa các chi nhánh, xem thống kê doanh thu các gói dịch vụ; thẩm định và phê duyệt các khung chính sách hoa hồng do từng chi nhánh đề xuất để ban hành áp dụng chính thức trên toàn hệ thống; phê duyệt quyết định điều chuyển nhân sự toàn chuỗi.
  - **Quy tắc công tác và điều chuyển:** Mỗi nhân sự (NHAN\_SU) thuộc về một chức vụ chính (CHUC\_VU). Việc thay đổi địa điểm công tác giữa các chi nhánh phải được ghi nhận vào bảng lịch sử điều chuyển (LICH\_SU\_DIEU\_CHUYEN) theo khoảng thời gian [NgayBatDau, NgayKetThuc] để tính toán hoa hồng chuẩn xác.
* **Thực thể liên quan:** CHI\_NHANH, DICH\_VU\_CHI\_NHANH, NHAN\_SU, CHUC\_VU, LICH\_SU\_DIEU\_CHUYEN, KY\_THUAT\_VIEN, HUAN\_LUYEN\_VIEN, THIET\_BI.

#### 1.5.4.2 \[Mỹ\] Chính sách hoa hồng PT

* **Mô tả:** Quy định đơn giá cố định (VNĐ/buổi) hoặc tỉ lệ phần trăm (%) hoa hồng trích thưởng cho Huấn luyện viên cá nhân (PT) trên mỗi buổi dạy hoàn thành, được áp dụng động dựa theo chi nhánh mà PT công tác tại chính thời điểm buổi tập diễn ra. Khung hoa hồng do ban quản lý từng chi nhánh đề xuất dựa trên đặc thù chi phí vận hành tại địa bàn, sau đó bắt buộc phải được Ban Giám đốc thẩm định và phê duyệt trước khi chính thức áp dụng trong toàn hệ thống.
* **Quy tắc / chính sách:** 
  - **Quy trình đề xuất và phê duyệt khung hoa hồng:** Ban Quản lý mỗi chi nhánh chủ động lập đề xuất khung hoa hồng riêng theo đơn giá cố định (VNĐ/buổi) hoặc tỉ lệ phần trăm (%) tương ứng với từng loại hình gói tập trong bảng CHINH\_SACH\_HOA\_HONG. Khung hoa hồng đề xuất này chỉ chính thức có hiệu lực áp dụng sau khi được Ban Giám đốc phê duyệt toàn hệ thống, nhằm đảm bảo tính linh hoạt phù hợp với thực tế của từng chi nhánh nhưng vẫn nằm trong sự kiểm soát ngân sách tập trung của chuỗi FitLife Hub.
  - **Điều kiện ghi nhận hoa hồng:** Hoa hồng chỉ được tính đối với những buổi dạy có trạng thái xác nhận hoàn thành (TrangThai = 'DaHoanThanh') trong CHI\_TIET\_BUOI\_TAP. Các ca bị hủy hoặc chưa diễn ra/chưa hoàn thành không được ghi nhận hoa hồng.
  - **Tổng hợp và chốt sổ định kỳ:** Vào ngày đầu tiên của tháng tiếp theo, hệ thống tự động chạy tác vụ gom nhóm để tính tổng hoa hồng tháng cho PT bằng tổng tiền hoa hồng của tất cả các buổi dạy hoàn thành trong tháng đó.
  - **Xác định chi nhánh tính hoa hồng (Giải quyết Bài toán 5):** Chi nhánh áp dụng để tính hoa hồng cho một buổi dạy được truy xuất từ lịch sử điều chuyển (LICH\_SU\_DIEU\_CHUYEN) của PT tại thời điểm dạy (NgayTap nằm trong khoảng [NgayBatDau, NgayKetThuc]). Không dùng mức hoa hồng ở chi nhánh quản lý lúc chốt sổ cuối tháng để tính luôn cho các buổi tập đã thực hiện ở chi nhánh cũ trước đó.
* **Thực thể liên quan:** CHINH\_SACH\_HOA\_HONG, CHI\_NHANH, CHI\_TIET\_BUOI\_TAP, HUAN\_LUYEN\_VIEN, LICH\_SU\_DIEU\_CHUYEN.

#### 1.5.4.3 \[Mỹ\] Quản lý thiết bị phòng tập

* **Mô tả:** Hệ thống quản lý danh mục thiết bị của toàn bộ các chi nhánh trong chuỗi phòng tập FitLife Hub, bao gồm cả thiết bị chuyên dụng tại cổng kiểm soát (cửa quay/máy quét QR) phục vụ cho kịch bản check-in và các thiết bị tập luyện thông thường tại phòng tập. Mỗi thiết bị được phân loại theo nhóm, gắn cố định với một chi nhánh cụ thể và theo dõi chặt chẽ tình trạng hoạt động thực tế.
* **Quy tắc / chính sách:**
  * Mỗi thiết bị (THIET\_BI) thuộc về đúng một chi nhánh (CHI\_NHANH) cố định (không áp dụng nghiệp vụ điều chuyển thiết bị giữa các chi nhánh).
  * Phân loại thiết bị bao gồm các loại thông dụng (như máy chạy bộ, tạ, máy tập nhóm) và đặc thù là thiết bị cổng (ThietBiCong). Thiết bị cổng có liên kết trực tiếp với nghiệp vụ quét mã QR xác thực hội viên ra/vào phòng tập (phối hợp chặt chẽ với phân hệ Check-in của Huy trong KB1).
  * Tình trạng thiết bị phải luôn được theo dõi và cập nhật chính xác (ví dụ: Đang hoạt động, Đang bảo trì, Hỏng cần thay thế). Khi thiết bị cổng gặp sự cố hỏng hóc, hệ thống cần kích hoạt quy trình xử lý ngoại lệ cho cổng kiểm soát ra vào (cần trao đổi và thống nhất với Huy để bổ sung thuộc tính TrangThai vào thực thể THIET\_BI trong KB1, đồng thời bổ sung nhánh/ngoại lệ xử lý khi cổng hỏng tại quầy check-in).
* **Thực thể liên quan:** THIET\_BI, CHI\_NHANH, LICH\_SU\_CHECKIN.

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

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOA\_DON | \[MaXX (PK), ...\] |
| CHI\_TIET\_HOA\_DON | \[MaXX (PK), ...\] |
| TAI\_KHOAN\_LOYALTY | \[MaXX (PK), ...\] |
| HANG\_HOI\_VIEN | \[MaXX (PK), ...\] |
| LICH\_SU\_TICH\_DIEM | \[MaXX (PK), ...\] |
| LICH\_SU\_THAY\_DOI\_HANG | \[MaXX (PK), ...\] |
| HOI\_VIEN | \[MaXX (PK), ...\] |
| NHAN\_SU | \[MaXX (PK), ...\] |
| CHI\_NHANH | \[MaXX (PK), ...\] |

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

### Kịch Bản 4: Điều chuyển PT giữa chi nhánh và tính hoa hồng theo mốc thời gian

*Người phụ trách: Châu Phụng Mỹ | Người review: Ngô Tuyết Quyên* 

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Điều chuyển PT giữa chi nhánh và tính hoa hồng theo mốc thời gian.
* **Mô tả:** Ban quản lý thực hiện điều chuyển Huấn luyện viên cá nhân (PT) giữa các chi nhánh trong tháng. Vào cuối tháng, hệ thống tự động tổng kết số buổi dạy hoàn thành để tính toán và chi trả hoa hồng chính xác theo đúng chi nhánh mà PT công tác tại thời điểm diễn ra buổi tập (giải quyết Bài toán 5).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Giám đốc.  
* **Tác nhân phụ / hệ thống:** Quản lý chi nhánh, PT (Huấn luyện viên cá nhân).

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 PT có bản ghi lịch sử công tác đang mở**  
  * Huấn luyện viên (HUAN\_LUYEN\_VIEN) phải tồn tại trong hệ thống và đang có ít nhất một bản ghi lịch sử điều chuyển công tác hợp lệ (thuộc bảng LICH\_SU\_DIEU\_CHUYEN).
* **3.2 Chi nhánh nhận điều chuyển tồn tại**  
  * Chi nhánh tiếp nhận PT mới phải có bản ghi đang hoạt động trong bảng CHI\_NHANH.
* **3.3 Chính sách hoa hồng của chi nhánh đã được thiết lập và phê duyệt**  
  * Chi nhánh diễn ra buổi tập phải cấu hình đầy đủ đơn giá hoặc tỉ lệ phần trăm hoa hồng tương ứng trong bảng CHINH\_SACH\_HOA\_HONG và đã được Ban Giám đốc phê duyệt trước thời điểm diễn ra buổi tập.
* **3.4 Dữ liệu buổi tập trong kỳ đã được ghi nhận**  
  * Hệ thống có dữ liệu các ca dạy hoàn thành (`TrangThai = 'DaHoanThanh'`) của PT trong tháng cần chốt sổ thù lao hoa hồng.

#### 4\. Quy tắc nghiệp vụ (Business Rules)
* **BR4-01 \[Quy tắc điều chuyển nhân sự và PT\]**  
  * Một nhân sự (trong đó Huấn luyện viên cá nhân - PT là tập con chuyên biệt hóa kế thừa từ NHAN\_SU, dùng chung khóa định danh MaNV) có thể có nhiều bản ghi lịch sử điều chuyển công tác (LICH\_SU\_DIEU\_CHUYEN) qua các thời kỳ. Mỗi bản ghi lịch sử điều chuyển thuộc về đúng một nhân sự/PT duy nhất. Tại mọi thời điểm, mỗi nhân sự/PT chỉ có tối đa một bản ghi điều chuyển đang mở (NgayKetThuc IS NULL) đại diện cho chi nhánh công tác hiện tại.
* **BR4-02 \[Quy tắc địa điểm điều chuyển chi nhánh\]**  
  * Mỗi bản ghi lịch sử điều chuyển (LICH\_SU\_DIEU\_CHUYEN) ghi nhận việc nhân sự/PT được điều chuyển đến làm việc tại đúng một chi nhánh (CHI\_NHANH). Một chi nhánh tiếp nhận nhiều lượt điều chuyển nhân sự đến làm việc.
* **BR4-03 \[Quy tắc mốc thời gian công tác hợp lệ và không chồng lấn\]**  
  * Trong mỗi bản ghi lịch sử điều chuyển, nếu tồn tại NgayKetThuc thì NgayKetThuc phải lớn hơn hoặc bằng NgayBatDau (NgayKetThuc >= NgayBatDau). Các khoảng thời gian điều chuyển [NgayBatDau, NgayKetThuc] của cùng một nhân sự/PT tuyệt đối không được phép chồng lấn lên nhau.
* **BR4-04 \[Quy tắc chính sách hoa hồng theo chi nhánh do Ban Giám đốc phê duyệt\]**  
  * Mỗi chi nhánh lập khung chính sách hoa hồng riêng (CHINH\_SACH\_HOA\_HONG) theo từng loại gói tập, sau đó phải được Ban Giám đốc phê duyệt trước khi có hiệu lực áp dụng. Một chi nhánh có thể có nhiều mức chính sách hoa hồng khác nhau theo từng gói tập.
* **BR4-05 \[Quy tắc điều kiện ghi nhận hoa hồng buổi dạy\]**  
  * Hoa hồng chỉ được tính đối với những buổi dạy có trạng thái xác nhận đã hoàn thành (TrangThai = 'DaHoanThanh') trong CHI\_TIET\_BUOI\_TAP. Mỗi buổi tập diễn ra tại địa điểm thuộc đúng một chi nhánh (MaCN) và do đúng một PT phụ trách (MaNV). Các buổi tập bị hủy hoặc chưa diễn ra/chưa hoàn thành không được tính hoa hồng.
* **BR4-06 \[Quy tắc áp dụng hoa hồng theo mốc thời gian điều chuyển (Giải quyết Bài toán 5)\]**  
  * Khi chốt sổ tính hoa hồng cho từng buổi dạy của PT, mức hoa hồng được áp dụng theo đúng chính sách của chi nhánh nơi PT đang thực tế công tác tại thời điểm diễn ra buổi tập (dựa vào NgayTap nằm trong khoảng [NgayBatDau, COALESCE(NgayKetThuc, GETDATE())] của LICH\_SU\_DIEU\_CHUYEN). Tuyệt đối không lấy mức hoa hồng ở chi nhánh quản lý hiện tại (cuối tháng) để áp dụng cho toàn bộ các buổi dạy đã diễn ra ở chi nhánh cũ trong quá khứ.

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. Ban giám đốc hoặc người có thẩm quyền lập quyết định điều chuyển PT sang chi nhánh mới, nhập thông tin: mã PT (MaNV), chi nhánh tiếp nhận mới (MaCN_Moi) và ngày bắt đầu công tác mới (NgayBatDau_Moi).
  2. SELECT `LICH_SU_DIEU_CHUYEN`: Tìm bản ghi điều chuyển công tác đang mở hiện tại của PT (`MaNV = 'manv' AND NgayKetThuc IS NULL`).
  3. Kiểm tra BR4-01, BR4-03: Kiểm tra tính hợp lệ của mốc thời gian (NgayBatDau_Moi >= NgayBatDau cũ, không bị chồng lấn khoảng thời gian với các quyết định công tác khác).
  4. UPDATE `LICH_SU_DIEU_CHUYEN`: Cập nhật ngày kết thúc của bản ghi công tác cũ (`SET NgayKetThuc = DATEADD(day, -1, NgayBatDau_Moi)` hoặc ngày bàn giao công tác).
  5. INSERT `LICH_SU_DIEU_CHUYEN`: Tạo bản ghi điều chuyển mới (`MaDieuChuyen`, `MaNV = 'manv'`, `MaCN = MaCN_Moi`, `NgayBatDau = NgayBatDau_Moi`, `NgayKetThuc = NULL`).
  6. COMMIT giao dịch. Hệ thống thông báo ghi nhận quyết định điều chuyển thành công.
  7. Nghiệp vụ kết thúc.

* **5.2 Luồng rẽ nhánh (nếu có)** 
  * **5.2.1 Luồng tổng kết và tính hoa hồng PT định kỳ theo mốc thời gian (Giải quyết Bài toán 5)**  
    * **2. Hệ thống phát hiện PT thực hiện các buổi dạy trong tháng nhưng có lịch sử điều chuyển giữa các chi nhánh khác nhau.**  
      * 2.1 Hệ thống tự động kích hoạt tác vụ chốt sổ hoa hồng định kỳ vào ngày đầu tiên của tháng tiếp theo (lúc 00:00).
      * 2.2 SELECT `HUAN_LUYEN_VIEN`, `CHI_TIET_BUOI_TAP`: Quét danh sách PT và lấy toàn bộ các buổi dạy có trạng thái hoàn thành (`TrangThai = 'DaHoanThanh'`) diễn ra trong tháng cần chốt sổ (BR4-05).
      * 2.3 Đối với mỗi buổi dạy của PT, hệ thống thực hiện phép nối thời gian (JOIN) giữa `CHI_TIET_BUOI_TAP` và `LICH_SU_DIEU_CHUYEN` theo điều kiện: `NgayTap BETWEEN NgayBatDau AND COALESCE(NgayKetThuc, GETDATE())` để xác định chính xác chi nhánh công tác hợp lệ của PT tại thời điểm buổi tập diễn ra (BR4-06).
      * 2.4 Hệ thống ánh xạ chi nhánh công tác (`MaCN`) và loại gói với `CHINH_SACH_HOA_HONG` (đã được Ban Giám đốc phê duyệt) để tra cứu đơn giá hoặc tỉ lệ phần trăm hoa hồng tương ứng (BR4-04).
      * 2.5 Hệ thống tính tổng tiền hoa hồng trong tháng của từng PT bằng cách cộng dồn thù lao của tất cả các buổi dạy hoàn thành theo đúng chính sách đơn giá của từng chi nhánh mà PT đã thực tế công tác trong kỳ.
      * 2.6 Hệ thống kết xuất kết quả truy vấn tổng hợp hoa hồng PT (kết quả truy vấn, không lưu thành bảng riêng, phân tách rõ ràng theo từng chi nhánh công tác trong tháng) và COMMIT giao dịch chốt sổ kỳ hoa hồng.
      * 2.7 Nghiệp vụ kết thúc.

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E4-01 | Khoảng thời gian điều chuyển bị chồng lấn (NgayBatDau / NgayKetThuc xung đột với bản ghi khác của cùng 1 PT) (BR4-01, BR4-03) | ROLLBACK giao dịch, từ chối cập nhật | "Khoảng thời gian công tác bị chồng lấn với quyết định điều chuyển khác" |
| E4-02 | Ngày kết thúc nhỏ hơn ngày bắt đầu (NgayKetThuc < NgayBatDau) (BR4-03) | ROLLBACK giao dịch, từ chối | "Ngày kết thúc điều chuyển không được nhỏ hơn ngày bắt đầu" |
| E4-03 | Buổi tập phát sinh tại mốc thời gian không tìm thấy bản ghi lịch sử công tác hợp lệ của PT (BR4-01, BR4-06) | ROLLBACK, ghi log lỗi hệ thống | "Không tìm thấy thông tin chi nhánh công tác của PT tại thời điểm tập" |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * Khi điều chuyển: Bản ghi công tác cũ được đóng lại và bản ghi điều chuyển mới được tạo lập hợp lệ trong `LICH_SU_DIEU_CHUYEN`.
  * Khi chốt sổ hoa hồng: Hệ thống ghi nhận chính xác tổng số tiền hoa hồng tháng của PT được phân bổ rạch ròi theo đúng các chi nhánh mà PT đã thực tế giảng dạy trong từng giai đoạn.
* **7.2 Thất bại**  
  * Không có dữ liệu điều chuyển hoặc tính toán hoa hồng nào được ghi nhận; các bảng liên quan được đưa về trạng thái trước khi thực thi (ROLLBACK).
* **7.3 Bảng không được thay đổi**  
  * Các bảng liên quan trong luồng gồm `CHI\_NHANH`, `CHINH\_SACH\_HOA\_HONG`, `HUAN\_LUYEN\_VIEN`, `CHI\_TIET\_BUOI\_TAP` (chỉ đọc dữ liệu buổi tập hoàn thành, không chỉnh sửa thuộc tính buổi tập) ở trạng thái chỉ đọc.

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HUAN\_LUYEN\_VIEN | Đọc | Lấy danh sách PT cần điều chuyển hoặc tổng kết hoa hồng cuối tháng. |
| CHI\_TIET\_BUOI\_TAP | Đọc | Lấy dữ liệu toàn bộ các buổi dạy có trạng thái hoàn thành (TrangThai = 'DaHoanThanh') và địa điểm (MaCN) trong tháng để tính thù lao. |
| LICH\_SU\_DIEU\_CHUYEN | Đọc/Ghi | Ghi (UPDATE/INSERT) mốc điều chuyển mới khi PT chuyển chi nhánh; Đọc để tra cứu chi nhánh công tác hợp lệ tại thời điểm diễn ra buổi tập (NgayTap). |
| CHINH\_SACH\_HOA\_HONG | Đọc | Tra cứu đơn giá cố định hoặc tỷ lệ phần trăm hoa hồng đã được phê duyệt áp dụng theo chi nhánh tại thời điểm tập. |
| CHI_NHANH | Đọc | Lấy thông tin định danh chi nhánh tiếp nhận điều chuyển và tham gia tính toán hoa hồng. |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lượt điều chuyển mỗi tháng | 1% đến 2% x 384 PT | 4 đến 8 |
| Số buổi dạy cần tính hoa hồng cuối tháng | 1.540 ca mỗi ngày x 30  | khoảng 46.200 |
| Số PT cần tính hoa hồng | Tổng số PT toàn hệ thống | 384 |
| Số lượt truy vấn trong giờ cao điểm | Tác vụ chốt sổ tự động chạy lúc 00:00, không rơi vào giờ cao điểm | 0 (không đáng kể) |

* **8.3 Thời gian phản hồi mục tiêu**  
  * Đối với thao tác ghi nhận quyết định điều chuyển nhân sự đơn lẻ: xử lý dưới 50 ms.
  * Đối với tác vụ chạy chốt sổ tự động cuối tháng (quét và gom nhóm ~46.200 buổi dạy của 384 PT): hoàn thành dưới 5 giây.

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| NHAN\_SU | MaNV (PK), HoTen, Sdt, MaChucVu (FK) |
| LICH\_SU\_DIEU\_CHUYEN | MaDieuChuyen (PK), MaNV (FK), MaCN (FK), NgayBatDau, NgayKetThuc |
| CHI\_NHANH | MaCN (PK), TenCN, DiaChi, SucChua |
| CHINH\_SACH\_HOA\_HONG | MaChinhSach (PK), MaCN (FK), LoaiGoi, DonGia, TyLeHoaHong, TrangThai |
| HUAN\_LUYEN\_VIEN | MaNV (PK, FK), TrinhDo, ChungChi |
| LICH\_HEN\_PT | MaLichHen (PK), MaHV (FK), MaNV (FK), MaCa (FK), NgayGio |
| CHI\_TIET\_BUOI\_TAP | MaBuoiTap (PK), MaLichHen (FK), MaNV (FK), MaCN (FK), NgayTap, TrangThai |

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC4-01 Ràng buộc không chồng lấn khoảng thời gian công tác** (từ BR4-01, BR4-03)  
  * **Loại:** Liên quan hệ / Liên thuộc tính.
  * **Nội dung:** Đối với cùng một nhân sự (hoặc PT), các khoảng thời gian công tác (từ NgayBatDau đến NgayKetThuc) trong bảng LICH\_SU\_DIEU\_CHUYEN tuyệt đối không được phép chồng lấn lên nhau. Tại mọi thời điểm, mỗi nhân sự chỉ được phép có tối đa một bản ghi lịch sử điều chuyển đang mở (có NgayKetThuc là NULL) đại diện cho chi nhánh công tác hiện tại.
  * **Cách xử lý dự kiến:** 
    1. Sử dụng Filtered Unique Index (WHERE NgayKetThuc IS NULL) để ràng buộc duy nhất cho bản ghi đang mở ở mức vật lý.
    2. Sử dụng Stored Procedure (sp_DieuChuyenNhanSu) để kiểm soát toàn vẹn khoảng thời gian lịch sử (đóng mốc cũ, mở mốc mới) trong cùng một giao dịch an toàn, đảm bảo tính mở rộng cho ứng dụng ở Giai đoạn 2.
* **RC4-02 Ràng buộc tính hợp lệ của mốc thời gian điều chuyển** (từ BR4-03)
  * **Loại:** Miền giá trị / Liên thuộc tính
  * **Nội dung:** Trong mỗi bản ghi lịch sử điều chuyển, nếu tồn tại NgayKetThuc, bắt buộc giá trị của NgayKetThuc phải lớn hơn hoặc bằng NgayBatDau (NgayKetThuc >= NgayBatDau).
  * **Cách xử lý dự kiến:** Khai báo bằng ràng buộc CHECK trực tiếp trên bảng LICH_SU_DIEU_CHUYEN (CHECK (NgayKetThuc IS NULL OR NgayKetThuc >= NgayBatDau)).
* **RC4-03 Ràng buộc trạng thái buổi tập ghi nhận hoa hồng** (từ BR4-05)
  * **Loại:** Miền giá trị
  * **Nội dung:** Thuộc tính TrangThai của CHI\_TIET\_BUOI\_TAP phải mang giá trị 'DaHoanThanh' mới được hệ thống tính thù lao hoa hồng cho PT.
  * **Cách xử lý dự kiến:** Khai báo ràng buộc CHECK trên CHI\_TIET\_BUOI\_TAP hoặc lọc điều kiện WHERE TrangThai = 'DaHoanThanh' trong Stored Procedure tính hoa hồng.

#### 11\. Ghi chú định hướng Giai đoạn 2

* Xử lý Bài toán 5: Thực hiện truy vấn nối khoảng thời gian (JOIN với điều kiện NgayTap BETWEEN NgayBatDau AND COALESCE(NgayKetThuc, GETDATE())) giữa bảng buổi tập và lịch sử điều chuyển để tính hoa hồng chuẩn xác.
* Do SQL Server không hỗ trợ ràng buộc loại trừ khoảng thời gian chồng lấn (exclusion constraint), giải pháp bắt buộc là sử dụng Filtered Unique Index (WHERE NgayKetThuc IS NULL) cho các bản ghi đang mở, kết hợp với Trigger hoặc Stored Procedure kèm cơ chế khóa (Locking/Isolation Level) để kiểm soát khi Insert/Update.
* Chỉ số sẽ đo: Số trang đọc (logical reads) khi quét bảng buổi tập (~46.200 dòng/tháng) và thời gian thực thi (execution time) trước và sau khi tối ưu bằng Composite Index trên bộ cột thời gian và mã nhân viên.


---

### Kịch Bản 5: Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh

*Người phụ trách: Châu Phụng Mỹ | Người review: NGô Tuyết Quyên* 

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Báo cáo tỷ lệ lấp đầy theo khung giờ và doanh thu chi nhánh.
* **Mô tả:** Quản lý chi nhánh kết xuất báo cáo tỷ lệ lấp đầy phòng tập theo khung giờ và doanh thu chi nhánh trong tháng trên bảng log lớn (Bài toán 3).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh.
* **Tác nhân phụ / hệ thống:** Không có.

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 Dữ liệu báo cáo hợp lệ**  
  * Hệ thống có dữ liệu check-in (LICH\_SU\_CHECKIN) và dữ liệu hóa đơn (HOA\_DON) của chi nhánh trong kỳ cần báo cáo.    
* **3.2 Sức chứa chi nhánh đã khai báo**  
  * Sức chứa tối đa của chi nhánh đã được thiết lập sẵn trong hệ thống để làm cơ sở tính toán.   

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR5-01 Tính tỷ lệ lấp đầy theo khung giờ**  
  * Tỷ lệ lấp đầy của một khung giờ được tính bằng số lượng người có mặt cùng lúc trong khung giờ đó chia cho sức chứa tối đa của chi nhánh.   
* **BR5-02 Tính doanh thu**  
  * Doanh thu theo ngày, tháng, quý, năm được tính tổng dựa trên các hóa đơn phát sinh tại chi nhánh đó.

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. Quản lý chi nhánh gửi yêu cầu kết xuất báo cáo (tỷ lệ lấp đầy theo khung giờ hoặc doanh thu) trên hệ thống. 
  2. SELECT LICH\_SU\_CHECKIN, HOA\_DON: Truy vấn dữ liệu, lọc theo chi nhánh (MaCN) và khoảng thời gian (giờ, ngày, tháng, quý, năm) cho đồng nhất với các tiêu chí báo cáo.   
  3. Hệ thống kiểm tra quy tắc tính toán tỷ lệ lấp đầy (BR5-01) và gom nhóm tính tổng doanh thu (BR5-02).   
  4. Hệ thống tổng hợp số liệu và trả kết quả báo cáo hiển thị cho tác nhân.
  5. Nghiệp vụ kết thúc.

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E5-01 | Thiếu cấu hình sức chứa chi nhánh (vi phạm BR5-01) | Không tính được tỷ lệ lấp đầy, bỏ qua tính toán tỷ lệ | "Chưa cấu hình sức chứa tối đa cho chi nhánh. Không thể tính tỷ lệ lấp đầy." |
| E5-02 | Không tìm thấy dữ liệu hóa đơn/check-in trong khoảng thời gian tra cứu | Trả về báo cáo rỗng | "Không có dữ liệu trong khoảng thời gian được chọn." |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * Hệ thống kết xuất và hiển thị dữ liệu báo cáo thành công mà không gây nghẽn các giao dịch check-in.   
* **7.2 Thất bại**  
  * Không có bảng nào bị thay đổi.   
* **7.3 Bảng không được thay đổi**  
  * Tất cả các bảng trong nghiệp vụ này chỉ được Đọc (LICH\_SU\_CHECKIN, HOA\_DON, CHI\_NHANH).   

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| LICH\_SU\_CHECKIN| Đọc | Tính số lượt người có mặt cùng lúc theo khung giờ. |
| HOA\_DON | Đọc | Lấy dữ liệu gom nhóm tính tổng doanh thu. |
| CHI\_NHANH | Đọc | Lấy thông tin sức chứa tối đa để làm mẫu số. |   

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số báo cáo đóng ca mỗi ngày | 2 lần x 12 chi nhánh | 24 |
| Số truy vấn ad-hoc mỗi ngày | Cấp quản lý rà soát tức thời trên toàn hệ thống | 40 đến 60 |
| Số dòng log phải quét mỗi tháng | 18.000 lượt x 30 | khoảng 540.000 |
| Số người có mặt cùng lúc tại cao điểm (mỗi chi nhánh) | 325 lượt mỗi giờ x 1,5 giờ ở lại | khoảng 490 trên sức chứa 600 |
| Số lần truy vấn trong giờ cao điểm | Nhu cầu giám sát lấp đầy liên tục trong khung giờ từ 17h-20h | Khoảng 15-20 lượt ad-hoc trên toàn chuỗi |

* **8.3 Thời gian phản hồi mục tiêu**  
  * Thời gian phản hồi mục tiêu sau khi áp dụng tối ưu (phân vùng/bảng tổng hợp): Dưới 3 đến 5 giây đối với các truy vấn báo cáo ad-hoc (thay vì trên 1 phút khi quét toàn bộ bảng log hơn 540.000 dòng chưa tối ưu), nhằm giải phóng giao dịch tức thì và giảm thiểu tối đa nguy cơ tranh chấp khóa với các tác vụ check-in đang diễn ra tại cổng.

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| LICH\_SU\_CHECKIN | MaCheckIn (PK), MaHV (FK), MaCN (FK), GioVao, GioRa |
| HOA\_DON | MaHD (PK), NgayLap, MaHV (FK, rỗng được), MaNV (FK, rỗng khi trực tuyến), MaCN (FK), KenhBan, PhuongThucTT, TongTien, ThanhTien, GiamGia, MaDoi (FK, rỗng được, duy nhất khi khác rỗng) |
| CHI\_NHANH | MaCN (PK), SucChua |

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC5-01 Ràng buộc sức chứa hợp lệ** (từ BR5-01)
  * **Loại:** Miền giá trị / Liên thuộc tính. 
  * **Nội dung:** Sức chứa (SucChua) của chi nhánh phải lớn hơn 0 để phép chia tính tỷ lệ lấp đầy không bị lỗi.
  * **Cách xử lý dự kiến:** Khai báo CHECK trực tiếp trên bảng CHI_NHANH (> 0).
* **RC5-02 Ràng buộc báo cáo theo chi nhánh**  
  * **Loại:** Liên quan hệ.
  * **Nội dung:** Khi tổng hợp doanh thu và check-in, chỉ lấy các bản ghi có tham chiếu (MaCN) trùng khớp với chi nhánh mà người quản lý đang được phân quyền báo cáo.
  * **Cách xử lý dự kiến:** Xử lý bằng Stored Procedure và View báo cáo.

#### 11\. Ghi chú định hướng Giai đoạn 2

* Giải quyết Bài toán 3: Thực hiện phân vùng bảng LICH_SU_CHECKIN theo tháng để xử lý bài toán dữ liệu tăng hơn 300.000 dòng/tháng.
* Xây dựng bảng tổng hợp chuyên biệt (doanh thu theo ngày/chi nhánh, lượt check-in theo khung giờ/chi nhánh) hoặc sử dụng View/Trigger để tăng tốc truy vấn.
* Cần kiểm chứng tranh chấp khóa giữa tác vụ ghi dữ liệu check-in tại cổng và tác vụ chạy báo cáo đọc khối lượng lớn.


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

*Người phụ trách: Châu Phụng Mỹ | Người review: Ngô Tuyết Quyên*

#### 1\. Tên nghiệp vụ và mô tả ngắn

* **Tên nghiệp vụ:** Báo cáo so sánh doanh thu 12 chi nhánh và gói dịch vụ doanh thu cao nhất 6 tháng.
* **Mô tả:** Ban giám đốc chạy báo cáo so sánh doanh thu giữa 12 chi nhánh và thống kê gói dịch vụ có doanh thu cao nhất trong 6 tháng gần nhất. 

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Giám đốc.
* **Tác nhân phụ / hệ thống:** Không có.

#### 3\. Tiền điều kiện (Pre-conditions)

* **3.1 Tồn tại dữ liệu hóa đơn**  
  * Hệ thống có dữ liệu hóa đơn (HOA\_DON) và chi tiết hóa đơn (CHI\_TIET\_HOA\_DON) của 12 chi nhánh trong 6 tháng gần nhất.
* **3.2 Dữ liệu chi nhánh và gói dịch vụ hợp lệ**  
  * Các chi nhánh (CHI\_NHANH) và gói dịch vụ (GOI\_DICH\_VU) đã được khai báo và tồn tại trên hệ thống.

#### 4\. Quy tắc nghiệp vụ (Business Rules)

* **BR8-01 Tính doanh thu theo chi nhánh**  
  * Doanh thu của từng chi nhánh được tính dựa trên tổng giá trị các hóa đơn đã thanh toán thành công thuộc chi nhánh đó trong vòng 6 tháng gần nhất. 
* **BR8-02 Tiêu chí xếp hạng gói dịch vụ cao nhất**  
  * Gói dịch vụ có doanh thu cao nhất được xác định bằng cách tính tổng thành tiền của từng loại gói dịch vụ dựa trên chi tiết hóa đơn trên toàn hệ thống 12 chi nhánh trong cùng kỳ báo cáo 6 tháng.

#### 5\. Luồng thao tác dữ liệu chính (Main Data Flow)

* **5.1 Luồng chính**  
    
  1. Giám đốc yêu cầu kết xuất báo cáo so sánh doanh thu 12 chi nhánh và gói dịch vụ 6 tháng gần nhất.
  2. SELECT HOA\_DON, CHI\_TIET\_HOA\_DON, CHI\_NHANH, GOI\_DICH\_VU: Hệ thống truy vấn dữ liệu hóa đơn, lọc trong khoảng thời gian 6 tháng gần nhất và kết nối (JOIN) với bảng chi nhánh, gói dịch vụ.  
  3. Kiểm tra quy tắc BR8-01, BR8-02: Gom nhóm (GROUP BY) và tính tổng (SUM) doanh thu theo từng chi nhánh; đối với thống kê gói dịch vụ, hệ thống lọc các dòng chi tiết có `MaGoi IS NOT NULL` (bỏ qua các dòng mua sản phẩm bán lẻ có `MaSP IS NOT NULL`) để tính tổng thành tiền theo từng gói dịch vụ.
  4. Sắp xếp kết quả so sánh doanh thu chi nhánh và xác định gói dịch vụ có tổng doanh thu cao nhất toàn chuỗi trong 6 tháng.
  5. Hệ thống trả kết quả hiển thị báo cáo cho Giám đốc.
  6. Nghiệp vụ kết thúc.

#### 6\. Luồng ngoại lệ (Exception Flow)

| Mã lỗi | Điều kiện vi phạm (quy tắc) | Hành động | Thông báo cho tác nhân |
| :---- | :---- | :---- | :---- |
| E8-01 | Không có dữ liệu hóa đơn trong kỳ báo cáo (vi phạm BR8-01) | Trả về báo cáo rỗng, không tính toán | "Không có dữ liệu hóa đơn trong 6 tháng gần nhất để thống kê." |
| E8-02 | Chi tiết hóa đơn có cả mã gói (MaGoi) và mã sản phẩm (MaSP) đều rỗng (NULL) | Bỏ qua dòng dữ liệu bất thường và ghi log hệ thống để kiểm tra toàn vẹn | (Thông báo log hệ thống) "Dữ liệu chi tiết hóa đơn không hợp lệ (thiếu cả mã gói lẫn mã sản phẩm)." |

#### 7\. Hậu điều kiện (Post-conditions)

* **7.1 Thành công**  
  * Hệ thống kết xuất và hiển thị dữ liệu báo cáo so sánh doanh thu và gói dịch vụ thành công.
* **7.2 Thất bại**  
  * Không có thay đổi nào đối với cơ sở dữ liệu.
* **7.3 Bảng không được thay đổi**  
  * Các bảng HOA\_DON, CHI\_TIET\_HOA\_DON, GOI\_DICH\_VU, CHI\_NHANH, SAN\_PHAM giữ nguyên trạng thái chỉ đọc.

#### 8\. Thông số kỹ thuật và tần suất truy vấn

* **8.1 Bảng dữ liệu tác động**

| Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOA\_DON (Bảng nguồn thuộc về Quyên) | Đọc | Lấy dữ liệu gom nhóm tính tổng doanh thu theo chi nhánh và khoảng thời gian. |
| CHI\_TIET\_HOA\_DON (Bảng nguồn thuộc Quyên) | Đọc | Lấy dữ liệu các dòng bán gói (MaGoi IS NOT NULL) gom nhóm tính doanh thu theo từng gói dịch vụ. |
| CHI\_NHANH | Đọc | Lấy thông tin định danh 12 chi nhánh để so sánh. |
| GOI\_DICH\_VU (Bảng nguồn thuộc về Quyên) | Đọc | Lấy thông tin danh mục gói dịch vụ. |
| SAN\_PHAM (Bảng nguồn thuộc về Quyên) | Đọc | Lấy thông tin danh mục sản phẩm. |

* **8.2 Tần suất thực thi**

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số báo cáo toàn chuỗi mỗi ngày | chạy tự động lúc 00:00 | 1 |
| Số báo cáo nặng đầu tháng | 5 đến 10 lượt kết xuất báo cáo ad-hoc của Ban giám đốc vào thời điểm đầu tháng | 5 đến 10 |
| Số hóa đơn phải quét cho báo cáo 6 tháng | 1.100 x 180 ngày | khoảng 198.000 |
| Số lần trong giờ cao điểm | Báo cáo tự động chạy lúc 00:00 | 0 (không đáng kể) |

* **8.3 Thời gian phản hồi mục tiêu**  
  * Hoàn thành dưới 10 giây đối với các tác vụ chạy báo cáo tự động lúc 00:00 hoặc kết xuất báo cáo nặng.

#### 9\. Thực thể và thuộc tính liên quan (sơ bộ)

| Thực thể | Thuộc tính then chốt |
| :---- | :---- |
| HOA\_DON | MaHD (PK), NgayLap, MaHV (FK, rỗng được), MaNV (FK, rỗng khi trực tuyến), MaCN (FK), KenhBan, PhuongThucTT, TongTien, ThanhTien, GiamGia, MaDoi (FK, rỗng được, duy nhất khi khác rỗng) |
| CHI\_TIET\_HOA\_DON | MaCTHD (PK), MaHD (FK), MaGoi (FK, rỗng được), MaSP (FK, rỗng được), SoLuong, DonGia |
| GOI\_DICH\_VU | MaGoi (PK), TenGoi, GiaTien, LoaiGoi |
| CHI\_NHANH | MaCN (PK), TenCN, DiaChi |
| SAN\_PHAM | MaSP (PK), TenSP, MaDM (FK), GiaBan |

#### 10\. Ràng buộc ngữ nghĩa phát sinh

* **RC8-01 Ràng buộc kỳ báo cáo hợp lệ** (từ BR8-01)
  * **Loại:** Liên quan hệ. 
  * **Nội dung:** Chỉ tính tổng doanh thu từ các hóa đơn có ngày lập (NgayLap) nằm trong khoảng 6 tháng tính lùi từ thời điểm chạy báo cáo.
  * **Cách xử lý dự kiến:** Áp dụng bộ lọc WHERE xử lý trực tiếp trong Stored procedure.
* **RC8-02 Ràng buộc dữ liệu doanh thu**  
  * **Loại:** Miền giá trị.
  * **Nội dung:** Giá trị tổng tiền (TongTien) của hóa đơn không được phép âm (TongTien >= 0). Đồng thời, giá trị giảm giá (GiamGia) không được phép âm và không được lớn hơn tổng giá trị hàng hóa/gói dịch vụ trước giảm giá.
  * **Cách xử lý dự kiến:** Khai báo bằng ràng buộc CHECK (TongTien >= 0 AND GiamGia >= 0) trực tiếp trên bảng HOA_DON, kết hợp kiểm soát logic tính toán bằng Trigger hoặc Stored Procedure khi tạo hóa đơn.

#### 11\. Ghi chú định hướng Giai đoạn 2

* Báo cáo 6 tháng yêu cầu quét khối lượng dữ liệu rất lớn (khoảng 198.000 dòng HOA\_DON và số dòng CHI\_TIET\_HOA\_DON tương ứng), do đó cần tính toán phương án phân vùng bảng hóa đơn theo tháng.
* Cân nhắc tạo các bảng tổng hợp hoặc View chốt doanh thu theo ngày/chi nhánh để tránh việc phải quét toàn bộ dữ liệu lịch sử mỗi lần Ban giám đốc chạy báo cáo ad-hoc.
* Tác vụ này nên được lập lịch chạy ngoài giờ cao điểm; chỉ số sẽ cần đo lường ở giai đoạn 2 là số trang đọc (logical reads) và thời gian thực thi (execution time) trước và sau khi tối ưu.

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

* **BR-CN11-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN11-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Không bán vượt tồn kho; bán làm giảm tồn kho của chi nhánh; đơn giá lưu theo giá tại thời điểm bán; thanh toán bằng Tiền mặt, Thẻ hoặc VNPay.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOA\_DON | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_HOA\_DON | \[Đọc / Ghi\] | \[mục đích\] |
| SAN\_PHAM | \[Đọc / Ghi\] | \[mục đích\] |
| DANH\_MUC\_SP | \[Đọc / Ghi\] | \[mục đích\] |
| TON\_KHO | \[Đọc / Ghi\] | \[mục đích\] |
| NHAN\_SU | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Bán lẻ 600 đến 750 giao dịch mỗi ngày; tra cứu tồn kho khoảng 1.000 lượt mỗi ngày (mục 3.2, 3.3).*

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

* **BR-CN12-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN12-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Hội viên chỉ xem dữ liệu của chính mình; hiển thị điểm hiện tại, hạng hiện tại và lịch sử biến động.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| TAI\_KHOAN\_LOYALTY | \[Đọc / Ghi\] | \[mục đích\] |
| HANG\_HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_TICH\_DIEM | \[Đọc / Ghi\] | \[mục đích\] |
| HOA\_DON | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Nằm trong tổng lượt tra cứu của hội viên 7.200 đến 14.400 lượt mỗi ngày (mục 3.3, 3.4).*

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

* **BR-CN13-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN13-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Chỉ đổi khi đủ điểm; đổi thành công thì trừ điểm và ghi lịch sử; 1 điểm bằng 1.000 VNĐ chi tiêu khi tích điểm.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| UU\_DAI\_VOUCHER | \[Đọc / Ghi\] | \[mục đích\] |
| TAI\_KHOAN\_LOYALTY | \[Đọc / Ghi\] | \[mục đích\] |
| LICH\_SU\_TICH\_DIEM | \[Đọc / Ghi\] | \[mục đích\] |
| HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Khoảng 40 lượt mỗi ngày (mục 3.3).*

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

* **BR-CN14-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN14-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Tiêu chí "bán chạy" (theo số lượng hay doanh thu) và độ dài kỳ do nhóm quy định và ghi ở mục này.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| HOA\_DON | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_TIET\_HOA\_DON | \[Đọc / Ghi\] | \[mục đích\] |
| SAN\_PHAM | \[Đọc / Ghi\] | \[mục đích\] |
| GOI\_DICH\_VU | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2).*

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

* **BR-CN15-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN15-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Tồn kho theo cặp (chi nhánh, sản phẩm); số lượng tồn không âm.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| TON\_KHO | \[Đọc / Ghi\] | \[mục đích\] |
| SAN\_PHAM | \[Đọc / Ghi\] | \[mục đích\] |
| DANH\_MUC\_SP | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc 40 đến 60 lượt mỗi ngày (mục 3.2).*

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

* **BR-CN16-01 \[Tên quy tắc\]**  
  * \[Nội dung quy tắc\]  
* **BR-CN16-02 \[Tên quy tắc\]**  
  * \[...\]

*Gợi ý (đề xuất, nhóm xác nhận): Thống kê theo hạng hiện tại của hội viên.*

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| TAI\_KHOAN\_LOYALTY | \[Đọc / Ghi\] | \[mục đích\] |
| HANG\_HOI\_VIEN | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): Gộp vào nhóm truy vấn ad-hoc và báo cáo toàn chuỗi mỗi ngày (mục 3.2).*

---

### Chức Năng 17: Nhập kho và điều chỉnh tồn kho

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

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| TON\_KHO | \[Đọc / Ghi\] | \[mục đích\] |
| SAN\_PHAM | \[Đọc / Ghi\] | \[mục đích\] |
| NHAN\_SU | \[Đọc / Ghi\] | \[mục đích\] |
| CHI\_NHANH | \[Đọc / Ghi\] | \[mục đích\] |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| \[Số lần mỗi ngày\] | \[công thức\] | \[số\] |

*Gợi ý (từ Bảng giả định chung): 12 phiếu mỗi ngày (mỗi chi nhánh một phiếu), mỗi phiếu khoảng 10 dòng sản phẩm (mục 3.3).*

---

### Chức Năng 18: Danh sách nhân sự chi nhánh và lịch sử điều chuyển

*Mã chức năng: CN18 | Người phụ trách: Châu Phụng Mỹ | Người review: Ngô Tuyết Quyên* 

#### 1\. Mô tả

* **Tên chức năng:** Danh sách nhân sự chi nhánh và lịch sử điều chuyển.
* **Mô tả:** Quản lý chi nhánh xem danh sách toàn bộ nhân sự hiện đang làm việc tại chi nhánh của mình, đồng thời tra cứu chi tiết lịch sử biến động điều chuyển công tác (bao gồm nhân sự mới chuyển đến và nhân sự cũ từng làm việc tại chi nhánh đã chuyển đi nơi khác) qua các mốc giai đoạn thời gian (liên quan KB4).

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh.
* **Tác nhân phụ / hệ thống:** Không có.

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN18-01 Quy định phân quyền phạm vi dữ liệu theo chi nhánh**  
  * Một chi nhánh (CHI\_NHANH) quản lý nhiều nhân sự (NHAN\_SU). Quản lý chi nhánh chỉ được phép tra cứu và xem danh sách nhân sự đã hoặc đang có lịch sử điều chuyển làm việc tại chi nhánh do mình phụ trách.
* **BR-CN18-02 Quy tắc hiển thị bản ghi mở và giai đoạn công tác**  
  *Một nhân sự (NHAN\_SU) có thể có nhiều bản ghi lịch sử điều chuyển (LICH\_SU\_DIEU\_CHUYEN). Mỗi bản ghi ghi nhận chi nhánh làm việc theo một giai đoạn (ngày bắt đầu, ngày kết thúc). Bản ghi đang mở có ngày kết thúc để trống (NULL).

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| NHAN\_SU | Đọc | Lấy thông tin định danh và hồ sơ nhân sự (Mã NV, Họ tên, SĐT, Chức vụ,...) của các nhân sự đang làm việc hoặc từng làm việc tại chi nhánh rồi chuyển đi. |
| LICH\_SU\_DIEU\_CHUYEN | Đọc | Truy vấn các mốc thời gian (NgayBatDau, NgayKetThuc) và chi nhánh làm việc để lọc ra nhân sự hiện tại (NgayKetThuc IS NULL) và các lượt điều chuyển đến/đi gắn với MaCN của chi nhánh. |
| CHI\_NHANH | Đọc | Lấy thông tin định danh và tên chi nhánh (chi nhánh hiện tại, chi nhánh chuyển đến, chi nhánh chuyển đi) phục vụ việc lọc theo quyền của quản lý và hiển thị trực quan luồng điều chuyển. |
| CHUC\_VU | Đọc | Phân loại chức vụ của nhân sự tại chi nhánh (như PT, Lễ tân, Quản lý, Kỹ thuật viên Spa...). |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lần tra cứu mỗi ngày | Gộp chung vào nhóm truy vấn ad-hoc của toàn hệ thống | 40 đến 60 lượt |


---

### Chức Năng 19: Danh sách thiết bị phòng tập và tình trạng

*Mã chức năng: CN19 | Người phụ trách: Châu Phụng Mỹ | Người review: Ngô Tuyết Quyên* 

#### 1\. Mô tả

* **Tên chức năng:** Danh sách thiết bị phòng tập và tình trạng.
* **Mô tả:** Quản lý chi nhánh xem danh sách toàn bộ thiết bị đang được lắp đặt tại chi nhánh của mình (bao gồm cả các thiết bị cổng kiểm soát ra vào) kèm theo tình trạng hoạt động hiện tại của từng thiết bị.

#### 2\. Tác nhân (Actors)

* **Tác nhân chính:** Quản lý chi nhánh.
* **Tác nhân phụ / hệ thống:** Không có.

#### 3\. Quy tắc nghiệp vụ chính

* **BR-CN19-01 Quy định phân quyền phạm vi truy cập thiết bị theo chi nhánh**  
  * Quản lý chi nhánh chỉ được phép tra cứu và xem danh sách thiết bị thuộc đúng chi nhánh do mình phụ trách, không được phép truy cập danh mục thiết bị của các chi nhánh khác trong hệ thống.
* **BR-CN19-02 Quy tắc quan hệ chi nhánh – thiết bị phòng tập**  
  * Một chi nhánh (CHI\_NHANH) sở hữu và quản lý nhiều thiết bị (THIET\_BI). Mỗi thiết bị thuộc về đúng một chi nhánh cố định và không áp dụng nghiệp vụ điều chuyển thiết bị giữa các chi nhánh.
* **BR-CN19-03 Quy tắc phân loại và theo dõi tình trạng thiết bị**  
  * Thiết bị (THIET\_BI) được phân loại rõ ràng (bao gồm thiết bị tập luyện thông thường và thiết bị cổng dùng cho check-in) và phải luôn được lưu trữ, cập nhật trạng thái hoạt động chính xác (DangHoatDong, BaoTri, Hong) nhằm hỗ trợ giám sát kỹ thuật (cần thống nhất với Huy để bổ sung thuộc tính TrangThai vào thực thể THIET\_BI trong thiết kế chung).

#### 4\. Bảng dữ liệu tác động và thực thể liên quan

| Thực thể / Bảng | Đọc / Ghi | Mục đích |
| :---- | :---- | :---- |
| THIET\_BI | Đọc | Lấy thông tin chi tiết thiết bị (Mã thiết bị, Tên thiết bị, Loại thiết bị, Trạng thái hoạt động). |
| CHI\_NHANH | Đọc | Lọc danh sách thiết bị theo đúng mã chi nhánh (MaCN) do quản lý phụ trách. |

#### 5\. Tần suất

| Chỉ số | Công thức (tham chiếu Bảng giả định chung) | Giá trị |
| :---- | :---- | :---- |
| Số lần tra cứu mỗi ngày | Gộp chung vào nhóm truy vấn ad-hoc của toàn hệ thống | 40 đến 60 lượt |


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