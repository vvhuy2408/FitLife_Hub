# TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN - ĐHQG TP.HCM
## KHOA CÔNG NGHỆ THÔNG TIN - BỘ MÔN HỆ THỐNG THÔNG TIN

---

# BÁO CÁO ĐỒ ÁN MÔN HỌC: CƠ SỞ DỮ LIỆU NÂNG CAO
## ĐỀ TÀI: HỆ THỐNG QUẢN LÝ VẬN HÀNH VÀ CHĂM SÓC KHÁCH HÀNG CHUỖI PHÒNG TẬP FITLIFE HUB

---

### THÔNG TIN NHÓM VÀ HỌC PHẦN
- **Môn học:** Cơ sở dữ liệu Nâng cao (Advanced Databases)
- **Học kỳ / Năm học:** Học kỳ 1 – Năm học 2026 - 2027
- **Lớp học phần:** 23CLC01
- **Nhóm thực hiện:** Nhóm [Điền số nhóm]
- **Giảng viên hướng dẫn:** Hồ Thị Hoàng Vy

### DANH SÁCH THÀNH VIÊN NHÓM
| STT | Họ và Tên | MSSV | Email sinh viên | Vai trò / Phân hệ phụ trách chính |
| :--: | :--- | :---: | :--- | :--- |
| 1 | Vũ Việt Huy | [MSSV 1] | [Email 1] | Nhóm trưởng - Phân hệ Hội viên, Gói tập, Check-in & Spa (KB1, KB7) |
| 2 | Trần Thái Vỹ | [MSSV 2] | [Email 2] | Thành viên - Phân hệ Huấn luyện viên (PT), Lịch tập & InBody (KB2, KB6) |
| 3 | [Tên TV3 - Quyên] | [MSSV 3] | [Email 3] | Thành viên - Phân hệ Hóa đơn, Bán lẻ & Loyalty (KB3) |
| 4 | [Tên TV4 - Mỹ] | [MSSV 4] | [Email 4] | Thành viên - Phân hệ Cơ cấu chi nhánh, Nhân sự & Báo cáo (KB4, KB5, KB8) |

---

### BẢNG PHÂN CÔNG CÔNG VIỆC VÀ ĐÁNH GIÁ MỨC ĐỘ HOÀN THÀNH

#### Giai đoạn 1: Thiết kế mức Quan niệm và Mức Logic (Tỉ lệ điểm: 30%)
| STT | Thành viên | Nhiệm vụ phân công cụ thể | Kết quả / Sản phẩm bàn giao | Tỉ lệ hoàn thành (%) | Đánh giá |
| :--: | :--- | :--- | :--- | :---: | :---: |
| 1 | Vũ Việt Huy | Soạn bảng giả định chung, BR Hội viên & Spa; Thiết kế ERD Hội viên; Chuẩn hóa | Bảng giả định, Quy tắc BR-MBR/CHK/PKG/SPA, ERD Hội viên | 100% | Hoàn thành tốt |
| 2 | Trần Thái Vỹ | Đặc tả BR Huấn luyện viên PT, InBody & Đánh giá; Thiết kế ERD Lịch tập PT | Quy tắc BR-PT/SES/INB/REV, ERD PT, Chuẩn hóa BCNF | 100% | Hoàn thành tốt |
| 3 | [Tên TV3 - Quyên] | Đặc tả BR Hóa đơn, Bán lẻ kho & Loyalty; Thiết kế ERD Kho & Hóa đơn | Quy tắc BR-BILL/INV/LOY, ERD Hóa đơn, Chuẩn hóa BCNF | 100% | Hoàn thành tốt |
| 4 | [Tên TV4 - Mỹ] | Đặc tả BR Chi nhánh, Nhân sự & Báo cáo; Ghép tổng quan ERD và Lược đồ Logic | Quy tắc BR-ORG/STAFF/REP, ERD Tổng thể, Lược đồ quan hệ | 100% | Hoàn thành tốt |

#### Giai đoạn 2: Thiết kế Biểu diễn Vật lý và Tối ưu hóa Truy vấn (Tỉ lệ điểm: 40%)
| STT | Thành viên | Kịch bản / Module tối ưu phụ trách | Kỹ thuật tối ưu đề xuất & áp dụng | Tỉ lệ hoàn thành (%) | Đánh giá |
| :--: | :--- | :--- | :--- | :---: | :---: |
| 1 | Vũ Việt Huy | KB1 (Nghẽn Check-in QR), KB7 (Lịch sử & Đánh giá PT) | Non-clustered Index, Covering Index, Partitioning log | 100% | Hoàn thành tốt |
| 2 | Trần Thái Vỹ | KB2 (Xung đột PT - Overbooking), KB6 (Lịch dạy & InBody) | Filtered Unique Index, Transaction Isolation, UPDLOCK | 100% | Hoàn thành tốt |
| 3 | [Tên TV3 - Quyên] | KB3 (Thanh toán & Xét duyệt hạng Loyalty quá tải) | Thiết kế lại cấu trúc bảng điểm, Trigger / Stored Procedure | 100% | Hoàn thành tốt |
| 4 | [Tên TV4 - Mỹ] | KB4 (Lịch sử điều chuyển & Hoa hồng), KB5, KB8 (Báo cáo) | SCD Type 2, Partitioning theo tháng, Columnstore Index | 100% | Hoàn thành tốt |

#### Giai đoạn 3: Thiết kế Website Demo và Báo cáo tổng kết (Tỉ lệ điểm: 30%)
| STT | Thành viên | Màn hình / Phân hệ chức năng Website | Công nghệ / Mã nguồn đóng góp | Tỉ lệ hoàn thành (%) | Đánh giá |
| :--: | :--- | :--- | :--- | :---: | :---: |
| 1 | Vũ Việt Huy | Portal Khách hàng / Hội viên (Check-in QR, Gia hạn, Lịch sử) | Frontend UI, API Hội viên, Kiểm thử tích hợp | 100% | Hoàn thành tốt |
| 2 | Trần Thái Vỹ | Portal Huấn luyện viên PT & KTV Spa (Xem ca dạy, Nhập InBody) | Frontend UI, API PT/KTV, Kiểm thử tích hợp | 100% | Hoàn thành tốt |
| 3 | [Tên TV3 - Quyên] | Phân hệ Lễ tân & POS Bán lẻ (Bán gói, Quét mã vạch bán Whey, Loyalty) | Frontend UI, API Bán lẻ & Kho, Kiểm thử | 100% | Hoàn thành tốt |
| 4 | [Tên TV4 - Mỹ] | Admin Dashboard Quản lý & Giám đốc (Chart báo cáo, Giám sát Occupancy) | Dashboard Analytics, API Quản lý, Triển khai | 100% | Hoàn thành tốt |

---

# MỤC LỤC
- [A. YÊU CẦU CỦA BÀI TẬP](#a-yêu-cầu-của-bài-tập)
  - [1. Thiết kế mức quan niệm và mức logic](#1-thiết-kế-mức-quan-niệm-và-mức-logic)
  - [2. Thiết kế vật lý](#2-thiết-kế-vật-lý)
  - [3. Thiết kế website](#3-thiết-kế-website)
  - [4. Một số lưu ý quan trọng](#4-một-số-lưu-ý-quan-trọng)
- [B. LƯU Ý VÀ TÀI NGUYÊN DỰ ÁN](#b-lưu-ý-và-tài-nguyên-dự-án)
  - [1. Bảng quy ước ký hiệu viết tắt](#1-bảng-quy-ước-ký-hiệu-viết-tắt)
  - [2. Liên kết tài nguyên dự án](#2-liên-kết-tài-nguyên-dự-án)
- [C. THỰC HIỆN](#c-thực-hiện)
  - [1. Chi tiết hoá yêu cầu](#1-chi-tiết-hoá-yêu-cầu)
    - [1.1. Khái quát hệ thống và phạm vi ứng dụng](#11-khái-quát-hệ-thống-và-phạm-vi-ứng-dụng)
    - [1.2. Phân hệ Cơ cấu tổ chức & Chi nhánh](#12-phân-hệ-cơ-cấu-tổ-chức--chi-nhánh)
    - [1.3. Phân hệ Quản lý Kho hàng & Sản phẩm bán lẻ](#13-phân-hệ-quản-lý-kho-hàng--sản-phẩm-bán-lẻ)
    - [1.4. Phân hệ Quản lý Nhân sự & Huấn luyện viên](#14-phân-hệ-quản-lý-nhân-sự--huấn-luyện-viên)
    - [1.5. Phân hệ Hội viên & Chính sách Khách hàng thân thiết (Loyalty)](#15-phân-hệ-hội-viên--chính-sách-khách-hàng-thân-thiết-loyalty)
    - [1.6. Phân hệ Gói dịch vụ, Lịch tập PT 1-1 & Dịch vụ Spa](#16-phân-hệ-gói-dịch-vụ-lịch-tập-pt-1-1--dịch-vụ-spa)
    - [1.7. Phân hệ Hóa đơn, Thanh toán, Voucher & Đánh giá dịch vụ](#17-phân-hệ-hóa-đơn-thanh-toán-voucher--đánh-giá-dịch-vụ)
    - [1.8. Phân quyền và Vai trò người dùng trong hệ thống](#18-phân-quyền-và-vai-trò-người-dùng-trong-hệ-thống)
  - [2. Thiết kế mức Quan niệm](#2-thiết-kế-mức-quan-niệm)
    - [2.1. Quy tắc nghiệp vụ (Business Rules)](#21-quy-tắc-nghiệp-vụ-business-rules)
      - [2.1.1. Phân hệ Hội viên, Gói dịch vụ, Check-in & Spa (Huy)](#211-phân-hệ-hội-viên-gói-dịch-vụ-check-in--spa-huy)
        - [2.1.1.1. Quy tắc Hội viên và Thẻ tập (BR-MBR)](#2111-quy-tắc-hội-viên-và-thẻ-tập-br-mbr)
        - [2.1.1.2. Quy tắc Kiểm soát Check-in cổng (BR-CHK)](#2112-quy-tắc-kiểm-soát-check-in-cổng-br-chk)
        - [2.1.1.3. Quy tắc Gói dịch vụ và Đăng ký tập (BR-PKG)](#2113-quy-tắc-gói-dịch-vụ-và-đăng-ký-tập-br-pkg)
        - [2.1.1.4. Quy tắc Dịch vụ Spa & Kỹ thuật viên (BR-SPA)](#2114-quy-tắc-dịch-vụ-spa--kỹ-thuật-viên-br-spa)
      - [2.1.2. Phân hệ Huấn luyện viên PT, Lịch tập & InBody (Vỹ)](#212-phân-hệ-huấn-luyện-viên-pt-lịch-tập--inbody-vỹ)
        - [2.1.2.1. Quy tắc Lịch hẹn PT 1-1 & Chống Overbooking (BR-PT)](#2121-quy-tắc-lịch-hẹn-pt-1-1--chống-overbooking-br-pt)
        - [2.1.2.2. Quy tắc Hoàn thành buổi tập và Giáo án (BR-SES)](#2122-quy-tắc-hoàn-thành-buổi-tập-và-giáo-án-br-ses)
        - [2.1.2.3. Quy tắc Chỉ số InBody & Đánh giá HLV (BR-INB / BR-REV)](#2123-quy-tắc-chỉ-số-inbody--đánh-giá-hlv-br-inb--br-rev)
        - [2.1.2.4. Quy tắc Mục tiêu tập luyện (BR-GOAL)](#2124-quy-tắc-mục-tiêu-tập-luyện-br-goal)
      - [2.1.3. Phân hệ Hóa đơn, Bán lẻ & Loyalty (Quyên)](#213-phân-hệ-hóa-đơn-bán-lẻ--loyalty-quyên)
        - [2.1.3.1. Quy tắc Lập hóa đơn và Thanh toán (BR-BILL)](#2131-quy-tắc-lập-hóa-đơn-và-thanh-toán-br-bill)
        - [2.1.3.2. Quy tắc Quản lý Kho và Hạn dùng FEFO (BR-INV)](#2132-quy-tắc-quản-lý-kho-và-hạn-dùng-fefo-br-inv)
        - [2.1.3.3. Quy tắc Khách hàng thân thiết Loyalty & Voucher (BR-LOY)](#2133-quy-tắc-khách-hàng-thân-thiết-loyalty--voucher-br-loy)
      - [2.1.4. Phân hệ Cơ cấu chi nhánh, Nhân sự & Báo cáo (Mỹ)](#214-phân-hệ-cơ-cấu-chi-nhánh-nhân-sự--báo-cáo-mỹ)
        - [2.1.4.1. Quy tắc Chi nhánh và Thiết bị phòng tập (BR-ORG)](#2141-quy-tắc-chi-nhánh-và-thiết-bị-phòng-tập-br-org)
        - [2.1.4.2. Quy tắc Nhân sự, Ca trực & Điều chuyển công tác (BR-STAFF)](#2142-quy-tắc-nhân-sự-ca-trực--điều-chuyển-công-tác-br-staff)
        - [2.1.4.3. Quy tắc Giám sát Lấp đầy & Báo cáo định kỳ (BR-REP)](#2143-quy-tắc-giám-sát-lấp-đầy--báo-cáo-định-kỳ-br-rep)
    - [2.2. Mô hình Thực thể - Mối quan hệ (Conceptual ERD)](#22-mô-hình-thực-thể---mối-quan-hệ-conceptual-erd)
    - [2.3. Danh mục thực thể và thuộc tính theo phân hệ](#23-danh-mục-thực-thể-và-thuộc-tính-theo-phân-hệ)
    - [2.4. Mối quan hệ giữa các thực thể (Relationships)](#24-mối-quan-hệ-giữa-các-thực-thể-relationships)
    - [2.5. Phân tích chức năng và tần suất giao dịch (Transactions & Operations)](#25-phân-tích-chức-năng-và-tần-suất-giao-dịch-transactions--operations)
      - [2.5.1. Tầng I: Các cấp Tác nghiệp & Giao dịch hàng ngày (OLTP)](#251-tầng-i-các-cấp-tác-nghiệp--giao-dịch-hàng-ngày-oltp)
        - [2.5.1.1. Cấp Hội viên / Khách hàng (Huy)](#2511-cấp-hội-viên--khách-hàng-huy)
        - [2.5.1.2. Cấp Huấn luyện viên PT & Kỹ thuật viên Spa (Vỹ)](#2512-cấp-huấn-luyện-viên-pt--kỹ-thuật-viên-spa-vỹ)
        - [2.5.1.3. Cấp Nghiệp vụ tại quầy: Lễ tân & Bán lẻ (Quyên)](#2513-cấp-nghiệp-vụ-tại-quầy-lễ-tân--bán-lẻ-quyên)
      - [2.5.2. Tầng II: Các cấp Quản lý & Thống kê - Báo cáo](#252-tầng-ii-các-cấp-quản-lý--thống-kê---báo-cáo)
        - [2.5.2.1. Cấp Chi nhánh (Quản lý Chi nhánh)](#2521-cấp-chi-nhánh-quản-lý-chi-nhánh)
        - [2.5.2.2. Cấp Công ty / Ban Giám đốc (Ban Giám đốc)](#2522-cấp-công-ty--ban-giám-đốc-ban-giám-đốc)
  - [3. Thiết kế mức Logic](#3-thiết-kế-mức-logic)
    - [3.1. Lược đồ quan hệ (Relational Schema)](#31-lược-đồ-quan-hệ-relational-schema)
    - [3.2. Phụ thuộc hàm & Đánh giá dạng chuẩn (Normalization)](#32-phụ-thuộc-hàm--đánh-giá-dạng-chuẩn-normalization)
      - [3.2.1. Phân hệ 1: Hội viên, Gói tập, Check-in & Spa (Huy)](#321-phân-hệ-1-hội-viên-gói-tập-check-in--spa-huy)
      - [3.2.2. Phân hệ 2: Huấn luyện viên PT, Lịch tập & InBody (Vỹ)](#322-phân-hệ-2-huấn-luyện-viên-pt-lịch-tập--inbody-vỹ)
      - [3.2.3. Phân hệ 3: Hóa đơn, Bán lẻ, Kho & Loyalty (Quyên)](#323-phân-hệ-3-hóa-đơn-bán-lẻ-kho--loyalty-quyên)
      - [3.2.4. Phân hệ 4: Cơ cấu chi nhánh & Nhân sự (Mỹ)](#324-phân-hệ-4-cơ-cấu-chi-nhánh--nhân-sự-mỹ)
      - [3.2.5. Đánh giá tổng kết các dạng chuẩn toàn hệ thống](#325-đánh-giá-tổng-kết-các-dạng-chuẩn-toàn-hệ-thống)
    - [3.3. Nhật ký các quyết định phi chuẩn hóa (Denormalization Log)](#33-nhật-ký-các-quyết-định-phi-chuẩn-hóa-denormalization-log)
    - [3.4. Danh mục ràng buộc toàn vẹn hệ thống (Integrity Constraints)](#34-danh-mục-ràng-buộc-toàn-vẹn-hệ-thống-integrity-constraints)
    - [3.5. Bảng khóa ngoại liên phân hệ (Cross-Module Foreign Keys)](#35-bảng-khóa-ngoại-liên-phân-hệ-cross-module-foreign-keys)
    - [3.6. Ma trận truy vấn x Bảng dữ liệu (CRUD / Access Matrix)](#36-ma-trận-truy-vấn-x-bảng-dữ-liệu-crud--access-matrix)
  - [4. Thiết kế cơ sở dữ liệu](#4-thiết-kế-cơ-sở-dữ-liệu)
    - [4.1. Bảng từ điển dữ liệu (Data Dictionary / Schema Tables)](#41-bảng-từ-điển-dữ-liệu-data-dictionary--schema-tables)
    - [4.2. Danh mục các thuộc tính suy diễn (Derived Attributes)](#42-danh-mục-các-thuộc-tính-suy-diễn-derived-attributes)
  - [5. Thiết kế biểu diễn vật lý (Tối ưu hóa và Thực nghiệm)](#5-thiết-kế-biểu-diễn-vật-lý-tối-ưu-hóa-và-thực-nghiệm)
    - [5.0. Môi trường thực nghiệm và Kích thước dữ liệu giả lập](#50-môi-trường-thực-nghiệm-và-kích-thước-dữ-liệu-giả-lập)
    - [5.1. Phân hệ Hội viên & Khách hàng (Huy)](#51-phân-hệ-hội-viên--khách-hàng-huy)
      - [5.1.1. Kịch bản KB1: Check-in bằng mã QR giờ cao điểm](#511-kịch-bản-kb1-check-in-bằng-mã-qr-giờ-cao-điểm)
      - [5.1.2. Kịch bản KB2: Hội viên đặt lịch tập 1-1 với PT & Xử lý Overbooking](#512-kịch-bản-kb2-hội-viên-đặt-lịch-tập-1-1-với-pt--xử-lý-overbooking)
      - [5.1.3. Kịch bản KB7: Tra cứu lịch sử tập luyện và Đánh giá huấn luyện viên](#513-kịch-bản-kb7-tra-cứu-lịch-sử-tập-luyện-và-đánh-giá-huấn-luyện-viên)
    - [5.2. Phân hệ Huấn luyện viên & Vận hành phòng tập (Vỹ)](#52-phân-hệ-huấn-luyện-viên--vận-hành-phòng-tập-vỹ)
      - [5.2.1. Kịch bản KB6: Huấn luyện viên xem lịch dạy trong ngày và Cập nhật chỉ số InBody](#521-kịch-bản-kb6-huấn-luyện-viên-xem-lịch-dạy-trong-ngày-và-cập-nhật-chỉ-số-inbody)
      - [5.2.2. Kịch bản KB4: Điều chuyển nhân sự/PT giữa các chi nhánh và Tính toán hoa hồng](#522-kịch-bản-kb4-điều-chuyển-nhân-sựpt-giữa-các-chi-nhánh-và-tính-toán-hoa-hồng)
    - [5.3. Phân hệ Lễ tân & Bán lẻ (Quyên)](#53-phân-hệ-lễ-tân--bán-lẻ-quyên)
      - [5.3.1. Kịch bản KB3: Thanh toán gói tập, Áp dụng Voucher và Nâng hạng Loyalty](#531-kịch-bản-kb3-thanh-toán-gói-tập-áp-dụng-voucher-và-nâng-hạng-loyalty)
    - [5.4. Phân hệ Quản lý Chi nhánh & Ban Giám đốc (Mỹ)](#54-phân-hệ-quản-lý-chi-nhánh--ban-giám-đốc-mỹ)
      - [5.4.1. Kịch bản KB5: Giám sát tỷ lệ lấp đầy phòng tập và Doanh thu theo thời gian thực](#541-kịch-bản-kb5-giám-sát-tỷ-lệ-lấp-đầy-phòng-tập-và-doanh-thu-theo-thời-gian-thực)
      - [5.4.2. Kịch bản KB8: Báo cáo phân tích so sánh hiệu quả kinh doanh 12 chi nhánh qua 6 tháng](#542-kịch-bản-kb8-báo-cáo-phân-tích-so-sánh-hiệu-quả-kinh-doanh-12-chi-nhánh-qua-6-tháng)
  - [6. Thiết kế Website](#6-thiết-kế-website)
    - [6.1. Phân hệ Khách hàng / Hội viên (Portal / Mobile Web)](#61-phân-hệ-khách-hàng--hội-viên-portal--mobile-web)
    - [6.2. Phân hệ Nhân viên & Huấn luyện viên](#62-phân-hệ-nhân-viên--huấn-luyện-viên)
    - [6.3. Phân hệ Quản lý & Ban Giám đốc (Admin Dashboard)](#63-phân-hệ-quản-lý--ban-giám-đốc-admin-dashboard)
    - [6.4. Kiến trúc hệ thống và Hướng dẫn triển khai](#64-kiến-trúc-hệ-thống-và-hướng-dẫn-triển-khai)

---

# A. YÊU CẦU CỦA BÀI TẬP

## 1. Thiết kế mức quan niệm và mức logic
- Khảo sát và phân tích hiện trạng quy trình vận hành thực tế của chuỗi phòng gym cao cấp.
- Thiết lập tài liệu đặc tả yêu cầu nghiệp vụ rõ ràng, bao gồm các giả định hệ thống, quy tắc nghiệp vụ, các kịch bản tương tác và các chức năng phân hệ.
- Xây dựng mô hình quan niệm dữ liệu (ERD) thể hiện đầy đủ các thực thể, thuộc tính và mối kết hợp.
- Chuyển đổi mô hình ERD sang mô hình quan hệ (Relational Model), chuẩn hóa dữ liệu tối thiểu đạt dạng chuẩn 3NF hoặc BCNF.

## 2. Thiết kế vật lý
- Lựa chọn hệ quản trị cơ sở dữ liệu quan hệ (HQT CSDL SQL Server).
- Thiết kế biểu diễn vật lý cho các cấu trúc bảng dữ liệu, ràng buộc khóa chính, khóa ngoại, kiểm tra miền giá trị (`CHECK`), giá trị mặc định (`DEFAULT`).
- Khởi tạo dữ liệu giả lập đủ lớn (Scale kiểm thử: 12 chi nhánh, ~36.000 hội viên, hàng trăm nghìn dòng check-in và hóa đơn).
- Xác định và giải quyết các vấn đề hiệu năng truy vấn cho ít nhất 8 kịch bản nghiệp vụ trọng điểm (KB1 đến KB8).
- Áp dụng các giải pháp tối ưu: Chỉ mục (Clustered, Non-clustered, Covering Index, Filtered Index), Phân vùng dữ liệu (Partitioning), Phi chuẩn hóa (Denormalization), Giao dịch an toàn (Transaction Isolation Levels), Thủ tục lưu trữ (Stored Procedures).
- Đo lường và đánh giá định lượng hiệu quả trước và sau khi tối ưu dựa trên Execution Plan, Thời gian CPU, Thời gian thực thi và Chỉ số Đọc logic (Logical Reads).

## 3. Thiết kế website
- Xây dựng ứng dụng web demo minh họa hoạt động của hệ thống, kết nối trực tiếp đến cơ sở dữ liệu đã thiết kế và tối ưu.
- Đảm bảo đầy đủ giao diện và luồng thao tác cho các nhóm người dùng: Hội viên, Huấn luyện viên PT, Lễ tân/Bán lẻ, Quản lý chi nhánh và Ban Giám đốc.

## 4. Một số lưu ý quan trọng
- Báo cáo phải thể hiện rõ dấu ấn cá nhân và phần đóng góp cụ thể của từng thành viên trong nhóm.
- Tất cả số liệu đo lường thực nghiệm tối ưu vật lý phải có hình ảnh chụp Execution Plan minh chứng thực tế trên SQL Server.
- Mã nguồn CSDL và Website phải được đồng bộ trên kho lưu trữ mã nguồn của nhóm.

---

# B. LƯU Ý VÀ TÀI NGUYÊN DỰ ÁN

## 1. Bảng quy ước ký hiệu viết tắt
| Ký hiệu | Ý nghĩa đầy đủ | Diễn giải / Ví dụ |
| :--- | :--- | :--- |
| **PK** | Primary Key | Khóa chính của bảng |
| **FK** | Foreign Key | Khóa ngoại tham chiếu đến bảng khác |
| **UK** | Unique Key | Ràng buộc duy nhất trên cột hoặc nhóm cột |
| **NN** | Not Null | Thuộc tính bắt buộc phải có giá trị |
| **DER** | Derived Attribute | Thuộc tính suy diễn (tính toán từ các thuộc tính khác) |
| **BR** | Business Rule | Quy tắc nghiệp vụ hệ thống |
| **KB** | Kịch bản nghiệp vụ | Kịch bản kiểm thử và tối ưu vật lý (KB1 - KB8) |
| **CN** | Chức năng mở rộng | Chức năng nghiệp vụ hệ thống (CN01 - CN19) |

## 2. Liên kết tài nguyên dự án
- **GitHub Repository (Source code & DB Scripts):** `[Điền URL GitHub Repository của nhóm]`
- **Google Drive (Tài liệu, Video Demo, Backup DB .bak):** `[Điền URL Google Drive của nhóm]`
- **Figma Design / UI Prototype:** `[Điền URL Figma nếu có]`
- **Website Live Demo URL:** `[Điền URL Website nếu đã deploy]`

---

# C. THỰC HIỆN

## 1. Chi tiết hoá yêu cầu

### 1.1. Khái quát hệ thống và phạm vi ứng dụng
Hệ thống FitLife Hub là nền tảng quản lý vận hành và chăm sóc khách hàng cho chuỗi 12 phòng tập thể hình cao cấp tại TP.HCM và Hà Nội. Hệ thống tích hợp đa dạng các dịch vụ: Gym, Yoga, GroupX, Huấn luyện viên cá nhân (PT 1-1), Dịch vụ Spa/Sauna trị liệu và quầy bán lẻ thực phẩm bổ sung, phụ kiện tập luyện. Quy mô phục vụ hơn 36.000 hội viên hoạt động thường xuyên, phát sinh hàng chục nghìn lượt tương tác và giao dịch mỗi ngày.

### 1.2. Phân hệ Cơ cấu tổ chức & Chi nhánh
Toàn chuỗi gồm 12 cơ sở đặt tại các vị trí đắc địa. Mỗi chi nhánh có diện tích sàn lớn ($\ge 300\text{ m}^2$), sức chứa đồng thời tối đa khoảng 600 người, bao gồm các phòng chức năng chuyên biệt: Phòng Gym Free Weights, Phòng Cardio, Yoga Studio, Phòng Spa trị liệu và khu vực Locker. Máy móc, thiết bị tập luyện và cổng kiểm soát check-in được gắn trực tiếp với từng chi nhánh và có chu kỳ bảo trì kỹ thuật định kỳ.

### 1.3. Phân hệ Quản lý Kho hàng & Sản phẩm bán lẻ
Mỗi chi nhánh sở hữu một kho hàng riêng biệt để quản lý thực phẩm bổ sung (Whey protein, BCAA, thanh năng lượng) và phụ kiện tập luyện (bình nước, găng tay, thảm tập). Hàng hóa thực phẩm bắt buộc quản lý theo Lô sản xuất (`MaLo`) và Hạn sử dụng (`NgayHetHan`), áp dụng nghiêm ngặt nguyên tắc xuất kho FEFO (First Expired, First Out) và không cho phép tồn kho âm.

### 1.4. Phân hệ Quản lý Nhân sự & Huấn luyện viên
Cơ cấu nhân sự gồm 5 chức danh chính: Ban Giám đốc, Quản lý chi nhánh, Huấn luyện viên cá nhân (PT), Lễ tân/Thu ngân và Nhân viên bán hàng. Nhân viên được phân bổ làm việc theo ca tại chi nhánh cố định nhưng có thể được điều chuyển công tác giữa các chi nhánh. Hệ thống lưu vết lịch sử công tác theo mốc thời gian để tính lương cơ bản và hạch toán chính xác hoa hồng giảng dạy PT theo từng cơ sở.

### 1.5. Phân hệ Hội viên & Chính sách Khách hàng thân thiết (Loyalty)
Khách hàng đăng ký hội viên từ 16 tuổi trở lên được cấp hồ sơ và mã định danh duy nhất (thẻ vật lý hoặc mã QR Dynamic trên app). Thẻ gồm 2 hạng truy cập: Classic (1 chi nhánh gốc) và Royal (toàn chuỗi). Chương trình Loyalty tích điểm tự động theo tỷ lệ 100.000 VNĐ = 1 điểm = 1.000 VNĐ quy đổi. Hệ thống phân chia 3 hạng thẻ hội viên: **Silver, Gold, Platinum** dựa trên tổng chi tiêu tích lũy trong vòng 12 tháng gần nhất (Rolling Window).

### 1.6. Phân hệ Gói dịch vụ, Lịch tập PT 1-1 & Dịch vụ Spa
Hệ thống cung cấp 4 nhóm dịch vụ: Gói Trọn gói (Gym, Yoga, GroupX, Sauna theo 1, 3, 6, 12 tháng), Gói PT 1-1 (theo số buổi), Vé Spa lẻ và Gói dịch vụ Spa phục hồi cơ. Lịch hẹn PT yêu cầu đặt trước tối thiểu 2 giờ, hủy trước 2 giờ và chống Overbooking tuyệt đối (1 HLV tại 1 ca chỉ kèm 1 học viên). Lịch Spa được quản lý theo kỹ thuật viên (1 KTV/ca chỉ phục vụ 1 khách).

### 1.7. Phân hệ Hóa đơn, Thanh toán, Voucher & Đánh giá dịch vụ
Mọi giao dịch mua gói hoặc sản phẩm đều lập hóa đơn thanh toán đa kênh (Tiền mặt, Thẻ POS, VNPay). Khách hàng có thể áp dụng Voucher giảm giá hoặc trừ điểm Loyalty tích lũy. Hệ thống cho phép hoàn tiền trong vòng 3 ngày đối với gói chưa kích hoạt. Sau mỗi buổi tập hoàn thành, ứng dụng tự động gửi thông báo mời hội viên chấm điểm 1-5 sao và nhận xét chất lượng huấn luyện của PT.

### 1.8. Phân quyền và Vai trò người dùng trong hệ thống
| Vai trò người dùng | Nhóm tác nhân | Phạm vi dữ liệu và Quyền hạn chính |
| :--- | :---: | :--- |
| **Ban Giám đốc** | `Director` | Toàn quyền xem báo cáo BI, so sánh 12 chi nhánh, phê duyệt điều chuyển và cấu hình chính sách toàn chuỗi |
| **Quản lý Chi nhánh** | `Branch Manager` | Quản lý vận hành nội bộ chi nhánh, duyệt ca trực, giám sát lấp đầy real-time, xem báo cáo doanh thu cơ sở |
| **Lễ tân / Thu ngân** | `Receptionist` | Quét QR check-in cổng, lập hóa đơn bán gói/sản phẩm, xử lý gia hạn, đóng băng thẻ, tiếp nhận khiếu nại |
| **Huấn luyện viên / KTV** | `PT / Spa Staff` | Xem lịch dạy cá nhân, xác nhận hoàn thành ca, nhập chỉ số sinh trắc InBody, theo dõi hoa hồng tháng |
| **Hội viên / Khách hàng** | `Customer` | Mở QR check-in, tự đặt/hủy lịch PT 1-1 & Spa, theo dõi biểu đồ InBody, đổi điểm voucher, đánh giá dịch vụ |

---

## 2. Thiết kế mức Quan niệm

### 2.1. Quy tắc nghiệp vụ (Business Rules)

#### 2.1.1. Phân hệ Hội viên, Gói dịch vụ, Check-in & Spa (Huy)

##### 2.1.1.1. Quy tắc Hội viên và Thẻ tập (BR-MBR)
> [!NOTE]
> **Nguồn trích xuất từ file đặc tả:**
> - **Chính sách nền:** Mục **1.5.1.2** (Quy trình đăng ký hội viên, cấp thẻ và mã QR, theo dõi thời hạn).
> - **Kịch bản:** **KB1** (`BR1-02`: Thẻ bị khóa không được check-in).
> - **Chức năng:** **CN01** (`BR-CN01-01` đến `BR-CN01-05`: Đăng ký mới, chi nhánh cơ sở, mã định danh duy nhất, tối đa 1 thẻ hoạt động), **CN03** (`BR-CN03-05`: Thẻ hoạt động mới được gia hạn), **CN05** (`BR-CN05-04`: Tiêu chí hội viên lâu ngày chưa quay lại), **CN07** (`BR-CN07-01` đến `BR-CN07-03`: Tra cứu nhanh tình trạng thẻ/gói tại quầy).

- **BR-MBR01:** Khách hàng đăng ký hội viên mới phải đủ từ 16 tuổi trở lên. Thông tin Họ tên, Ngày sinh, Số điện thoại (SĐT) và Căn cước công dân (CCCD) là bắt buộc. SĐT và CCCD phải là duy nhất trên toàn hệ thống (không được trùng giữa các hội viên). Email là trường tùy chọn; nếu có cung cấp thì Email cũng không được trùng với hội viên khác.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.2; Quy tắc chức năng `BR-CN01-05`)*
- **BR-MBR02:** Mỗi hội viên khi tạo mới được liên kết với đúng một chi nhánh cơ sở ban đầu. Mỗi hội viên được đăng ký bởi đúng một lễ tân tại quầy; một lễ tân có thể thực hiện đăng ký cho 0 hoặc nhiều hội viên mới.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN01-01`, `BR-CN01-04`)*
- **BR-MBR03:** Mỗi hội viên được cấp đúng một mã định danh duy nhất trên toàn hệ thống dùng chung cho cả thẻ vật lý và mã QR động trên ứng dụng di động; mỗi mã định danh gắn liền với đúng một hội viên xác định.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.2; Quy tắc chức năng `BR-CN01-03`)*
- **BR-MBR04:** Thẻ hoặc mã QR chỉ được hệ thống kích hoạt và bàn giao cho hội viên sau khi hội viên hoàn tất thanh toán thành công ít nhất một đăng ký gói dịch vụ. Tại một thời điểm, mỗi hội viên chỉ có tối đa một thẻ ở trạng thái hoạt động; mỗi thẻ thuộc về đúng một hội viên.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.2; Quy tắc chức năng `BR-CN01-02`)*
- **BR-MBR05:** Trạng thái của thẻ hội viên (`THE_HOI_VIEN`) chỉ nhận một trong hai giá trị hợp lệ: `hoạt động` hoặc `khóa`. Thẻ ở trạng thái `khóa` bị hệ thống từ chối mọi quyền quét mã check-in qua cổng kiểm soát và không được phép thực hiện gia hạn gói trực tuyến qua ứng dụng di động.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.2; Kịch bản KB1 quy tắc `BR1-02`; Chức năng CN03 quy tắc `BR-CN03-05`)*
- **BR-MBR06:** Một hội viên đang có gói tập còn hiệu lực bị hệ thống xếp vào diện "lâu ngày chưa quay lại" phục vụ chăm sóc khách hàng khi thỏa mãn một trong hai điều kiện: (1) Đã từng check-in và khoảng cách từ lần check-in gần nhất (`MAX(GioVao)`) đến ngày hiện tại từ 30 ngày trở lên; HOẶC (2) Gói tập đã kích hoạt trên 30 ngày nhưng chưa phát sinh bất kỳ lượt check-in nào trong hệ thống.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN05-04`)*
- **BR-MBR07:** Lễ tân tại bất kỳ chi nhánh nào cũng có quyền tra cứu thông tin hội viên và tình trạng gói trên phạm vi toàn chuỗi hệ thống. Tra cứu chi tiết bắt buộc dựa trên một thông tin định danh duy nhất (Mã thẻ/QR, SĐT, CCCD hoặc Mã hội viên). Tìm kiếm theo họ tên chỉ trả về danh sách kết quả sơ bộ để lễ tân chọn. Thao tác tra cứu là tác vụ chỉ đọc dữ liệu (Read-only).  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN07-01`, `BR-CN07-02`, `BR-CN07-03`)*

##### 2.1.1.2. Quy tắc Kiểm soát Check-in cổng (BR-CHK)
> [!NOTE]
> **Nguồn trích xuất từ file đặc tả:**
> - **Chính sách nền:** Mục **1.1** (Tổng quan: Cổng chỉ ghi nhận 1 chiều, thời gian lưu lại 1,5h), Mục **1.5.1.1** (Phạm vi gói Trọn gói vs PT 1-1), Mục **1.5.1.2** (Trạng thái thẻ).
> - **Kịch bản:** **KB1** (Toàn bộ `BR1-01` đến `BR1-06`: Điều kiện mở cổng, 1 vào = 1 log, gắn thiết bị cổng, thời gian phản hồi < 50ms).
> - **Chức năng:** **CN04** (`BR-CN04-01` đến `BR-CN04-04`: Giám sát check-in theo khung giờ, lọc theo ngày và chi nhánh phụ trách).

- **BR-CHK01:** Cổng kiểm soát tự động chỉ mở cửa cho hội viên khi thẻ hội viên đang ở trạng thái `hoạt động` (không bị khóa) VÀ thỏa mãn ít nhất một trong hai điều kiện về hiệu lực gói tập tại thời điểm quét:  
  - (a) Đang có đăng ký gói **Trọn gói** còn hiệu lực — áp dụng phạm vi toàn chuỗi, được quyền vào bất kỳ chi nhánh nào trong 12 chi nhánh.  
  - (b) Đang có đăng ký gói **PT 1-1** còn hiệu lực (số buổi còn lại `SoBuoiPTConLai > 0`) tại **đúng chi nhánh cơ sở** nơi đặt thiết bị cổng quét.  
  *(Nguồn trích xuất: Kịch bản KB1 quy tắc `BR1-01`, `BR1-02`; Chính sách nền mục 1.5.1.1, 1.5.1.2)*
- **BR-CHK02:** Mỗi lượt quét thẻ/QR mở cổng thành công tạo đúng một bản ghi lịch sử trong thực thể `LICH_SU_CHECKIN`. Mỗi lượt check-in thuộc về đúng một hội viên, diễn ra tại đúng một chi nhánh và thông qua đúng một thiết bị cổng quét xác định.  
  *(Nguồn trích xuất: Kịch bản KB1 quy tắc `BR1-03`, `BR1-04`; Quy tắc chức năng `BR-CN04-01`)*
- **BR-CHK03:** Một hội viên có thể có nhiều lượt check-in theo thời gian. Hệ thống không giới hạn số lượt check-in tối đa của mỗi hội viên trong một ngày tại mỗi chi nhánh.  
  *(Nguồn trích xuất: Kịch bản KB1 quy tắc `BR1-05`, `BR1-06`; Quy tắc chức năng `BR-CN04-02`)*
- **BR-CHK04:** Cổng kiểm soát và hệ thống chỉ ghi nhận lượt vào (`GioVao`), tuyệt đối không ghi nhận lượt ra (không có dữ liệu check-out). Toàn bộ giao dịch xác thực gói và ghi log check-in phải hoàn tất trong thời gian phản hồi dưới 50 ms nhằm bảo đảm thông lượng giờ cao điểm (17h–20h).  
  *(Nguồn trích xuất: Mục 1.1 Tổng quan; Kịch bản KB1 mục 1 & mục 8)*
- **BR-CHK05:** Quản lý chi nhánh chỉ được quyền tra cứu dữ liệu check-in của các thiết bị cổng thuộc chi nhánh mình trực tiếp phụ trách. Dữ liệu lọc theo ngày chỉ định và khoảng thời gian khung giờ (từ giờ bắt đầu đến giờ kết thúc); thao tác tra cứu là chỉ đọc (Read-only).  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN04-01`, `BR-CN04-03`, `BR-CN04-04`)*

##### 2.1.1.3. Quy tắc Gói dịch vụ và Đăng ký tập (BR-PKG)
> [!NOTE]
> **Nguồn trích xuất từ file đặc tả:**
> - **Chính sách nền:** Mục **1.5.1.1** (Danh mục dịch vụ và loại gói: Trọn gói 1, 3, 6, 12 tháng; PT 1-1 12, 24, 36 buổi; Vé Spa lẻ 1 lượt; Quy tắc ngày bắt đầu khi gia hạn).
> - **Chức năng:** **CN02** (`BR-CN02-01` đến `BR-CN02-08`: Bán và gia hạn gói tại quầy, vé Spa lẻ tạo HĐ riêng, trạng thái gói), **CN03** (`BR-CN03-01` đến `BR-CN03-06`: Gia hạn trực tuyến, quy tắc tính ngày gia hạn), **CN05** (`BR-CN05-03`: Tiêu chí cảnh báo gói sắp hết).

- **BR-PKG01:** Hệ thống cung cấp 3 nhóm gói dịch vụ chính:  
  - (1) **Gói Trọn gói:** Thời hạn cố định 1, 3, 6 hoặc 12 tháng; phạm vi áp dụng toàn hệ thống (12 chi nhánh); bao gồm quyền tập Gym, Yoga, GroupX (không cần đặt lịch trước) và Sauna không giới hạn số lần; gói không bao gồm buổi tập kèm PT 1-1 và không bao gồm dịch vụ Spa có KTV.  
  - (2) **Gói PT 1-1:** Định mức theo số buổi (12, 24 hoặc 36 buổi); phạm vi áp dụng tại đúng 1 chi nhánh đăng ký; không giới hạn ngày hết hạn theo tháng (`NgayHetHan = NULL`).  
  - (3) **Vé Spa lẻ:** Định mức 1 lượt sử dụng; phạm vi tại 1 chi nhánh; bán nội bộ cho hội viên; mỗi lần bán tạo một hóa đơn riêng và không tạo bản ghi đăng ký gói.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN02-04`, `BR-CN02-05`)*
- **BR-PKG02:** Một hội viên có thể sở hữu nhiều đăng ký gói dịch vụ đồng thời tại cùng một thời điểm (ví dụ: vừa có gói Trọn gói 12 tháng, vừa có gói PT 1-1 36 buổi). Trạng thái của một đăng ký gói (`DANG_KY_GOI`) chỉ nhận một trong 3 giá trị hợp lệ: `đang hoạt động`, `hết hạn`, hoặc `hủy`.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1, 1.5.1.2; Quy tắc chức năng `BR-CN02-08`)*
- **BR-PKG03:** Mỗi lần gia hạn gói dịch vụ (tại quầy hoặc trực tuyến) đều tạo ra một bản ghi đăng ký mới trong `DANG_KY_GOI`, tuyệt đối không chỉnh sửa hay ghi đè lên bản ghi đăng ký cũ. Đối với gói Trọn gói:  
  - Nếu gói cũ còn hiệu lực tại thời điểm gia hạn: `NgayBatDau` của gói mới = `NgayHetHan` của gói cũ + 1 ngày (nối tiếp liên tục).  
  - Nếu gói cũ đã hết hạn: `NgayBatDau` = Ngày thanh toán thành công.  
  - `NgayHetHan` mới = `NgayBatDau` + Số tháng của gói (1, 3, 6 hoặc 12 tháng).  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN02-07`, `BR-CN03-03`, `BR-CN03-04`)*
- **BR-PKG04:** Gói PT 1-1 không có ngày hết hạn cố định (`NgayHetHan` có giá trị `NULL`). Gói PT 1-1 chỉ hết hiệu lực và chuyển sang trạng thái `hết hạn` khi số buổi tập còn lại bằng 0 (`SoBuoiPTConLai = 0`). Khi hội viên mua thêm gói PT, số buổi mới được ghi nhận độc lập vào đăng ký mới theo định mức gói mua, không cộng dồn sửa đổi đăng ký cũ.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN03-04`, `BR-CN03-06`)*
- **BR-PKG05:** Hội viên chỉ được phép thực hiện gia hạn gói trực tuyến qua ứng dụng di động khi thẻ hội viên đang ở trạng thái `hoạt động`. Giao dịch gia hạn trực tuyến thành công tự động tạo một hóa đơn thanh toán trực tuyến không có nhân viên xử lý; đăng ký gói mới chỉ có hiệu lực sau khi hóa đơn được xác nhận thanh toán thành công. Mỗi giao dịch gia hạn chỉ áp dụng cho đúng một gói (Trọn gói hoặc PT 1-1; không áp dụng cho vé Spa lẻ).  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN03-01`, `BR-CN03-02`, `BR-CN03-03`, `BR-CN03-05`)*
- **BR-PKG06:** Hệ thống nhận diện gói tập sắp hết để phục vụ thông báo và thống kê chăm sóc khách hàng dựa theo từng loại gói:  
  - Gói Trọn gói: Đang ở trạng thái `đang hoạt động` VÀ `NgayHetHan` nằm trong khoảng 7 ngày tới tính từ ngày truy vấn.  
  - Gói PT 1-1: Đang ở trạng thái `đang hoạt động` VÀ số buổi tập còn lại `SoBuoiPTConLai <= 3` buổi.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN05-03`)*

##### 2.1.1.4. Quy tắc Dịch vụ Spa & Kỹ thuật viên (BR-SPA)
> [!NOTE]
> **Nguồn trích xuất từ file đặc tả:**
> - **Chính sách nền:** Mục **1.1** (Tổng quan dịch vụ Spa), Mục **1.5.1.1** (Vé Spa lẻ), Mục **1.5.1.3** (Quản lý KTV Spa: 48 KTV, 4 KTV/CN, thực thể con của Nhân sự).
> - **Chức năng:** **CN06** (`BR-CN06-01` đến `BR-CN06-06`: Quy tắc đặt/hủy Spa, Luồng thanh toán trước qua hóa đơn, kiểm tra KTV trống, hủy trước 2h, giải phóng vé khi hủy).

- **BR-SPA01:** Dịch vụ Spa tại FitLife Hub chỉ được cung cấp dưới hình thức Vé Spa lẻ (định mức 1 lượt sử dụng); hệ thống không áp dụng hình thức gói Spa dài hạn theo tháng. Mỗi lần bán vé Spa lẻ tạo đúng một hóa đơn thanh toán riêng biệt tại quầy, không gộp chung với gói tập hay hàng hóa khác và không tạo bản ghi trong bảng `DANG_KY_GOI`.  
  *(Nguồn trích xuất: Mục 1.1 Tổng quan; Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN02-03`, `BR-CN02-06`)*
- **BR-SPA02:** Kỹ thuật viên (KTV) Spa là một chức danh chuyên môn thuộc thực thể Nhân sự; kế thừa các thông tin định danh và lịch sử điều chuyển từ hồ sơ nhân sự. Mỗi chi nhánh có định mức 4 KTV Spa (toàn hệ thống 48 KTV). KTV chỉ được tiếp nhận lịch hẹn Spa tại chi nhánh mà mình đang công tác hợp lệ vào ngày hẹn đó.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.3; Bảng giả định chung mục 1.4)*
- **BR-SPA03:** Mỗi lịch hẹn Spa do đúng một KTV đảm nhận và diễn ra trong đúng một ca 60 phút (dùng chung danh mục khung giờ `CA_DAY` với lịch tập PT). Trong cùng một ngày và một ca làm việc, mỗi KTV Spa chỉ nhận tối đa một lịch hẹn chưa hủy (lịch hẹn ở trạng thái `Đã đặt` hoặc `Đã hoàn thành`). Hệ thống chặn tuyệt đối việc xếp lịch trùng ca cho KTV.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.3; Quy tắc chức năng `BR-CN06-01`, `BR-CN06-02`, `BR-CN06-05`)*
- **BR-SPA04:** Hệ thống áp dụng quy trình thanh toán trước: Hội viên bắt buộc phải mua vé Spa lẻ tại quầy để có mã hóa đơn hợp lệ (`HOA_DON`), sau đó mới dùng mã hóa đơn này để đặt lịch hẹn Spa (`LICH_HEN_SPA`). Mỗi lịch hẹn Spa gắn với đúng một hóa đơn vé Spa lẻ (`MaHD` bắt buộc có giá trị, không được NULL). Tại một thời điểm, mỗi hóa đơn vé Spa lẻ chỉ được sử dụng cho tối đa một lịch hẹn chưa hủy.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN06-04`)*
- **BR-SPA05:** Hội viên chỉ được phép hủy lịch hẹn Spa trước giờ bắt đầu của ca hẹn tối thiểu 2 giờ. Khi lịch hẹn được hủy hợp lệ, trạng thái lịch hẹn chuyển sang `Hủy`, đồng thời hóa đơn vé Spa lẻ liên kết được hệ thống tự động giải phóng (trở về trạng thái chưa dùng) để hội viên có thể đặt lại vào ca hẹn khác.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN06-04`, `BR-CN06-06`)*
- **BR-SPA06:** Dịch vụ Spa chỉ bán và phục vụ nội bộ cho hội viên đã có tài khoản/hồ sơ trong hệ thống (gắn với `MaHV`). Một hội viên có thể đặt 0 hoặc nhiều lịch hẹn Spa theo thời gian; mỗi lịch hẹn Spa thuộc về đúng một hội viên xác định.  
- **BR-SPA07:** Mỗi Kỹ thuật viên Spa có thể đảm nhận một hoặc nhiều chuyên môn dịch vụ Spa như Massage Thụy Điển, Massage đá nóng, Xông hơi thảo dược hoặc Trị liệu cơ khớp. Khi hội viên đặt lịch hẹn Spa trên ứng dụng, hệ thống cho phép xem danh sách chuyên môn của từng Kỹ thuật viên để hội viên lựa chọn người phục vụ phù hợp.
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN06-03`)*

---

#### 2.1.2. Phân hệ Huấn luyện viên PT, Lịch tập & InBody (Vỹ)

##### 2.1.2.1. Quy tắc Lịch hẹn PT 1-1 & Chống Overbooking (BR-PT)
- **BR-PT01:** Hội viên chỉ được phép đặt lịch tập PT 1-1 khi gói tập PT còn hiệu lực và số buổi tập còn lại phải lớn hơn 0 (`SoBuoiConLai > 0`).
- **BR-PT02:** Khung giờ ca dạy PT được chia cố định theo các slot 60 phút, nằm trong khung giờ mở cửa của phòng tập từ 06:00 đến 21:00 hàng ngày.
- **BR-PT03:** Một huấn luyện viên cá nhân (PT) tại một ca dạy chỉ được tiếp nhận tối đa đúng 1 hội viên (Quy tắc chống Overbooking tuyệt đối cho HLV).
- **BR-PT04:** Một hội viên không được phép đặt 2 lịch hẹn PT trùng khung giờ hoặc giao thoa thời gian trong cùng một ngày.
- **BR-PT05:** Hội viên được quyền hủy lịch hẹn trước tối thiểu 2 giờ mà không bị trừ buổi tập. Nếu hủy trễ (< 2 giờ) hoặc vắng mặt không báo trước (No-show), hệ thống tự động trừ 1 buổi tập vào gói.
- **BR-PT07:** Mỗi Huấn luyện viên PT có thể phụ trách một hoặc nhiều chuyên môn huấn luyện như Tăng cơ - Giảm mỡ, Boxing, Yoga, Pilates hoặc Phục hồi chức năng. Với mỗi chuyên môn, hệ thống bắt buộc lưu trữ thông tin Chứng chỉ hành nghề và Ngày cấp hợp lệ do các tổ chức thể thao uy tín cấp. Khi hội viên đặt lịch tập 1-1 trên ứng dụng di động, hệ thống cho phép tra cứu hồ sơ và lọc danh sách Huấn luyện viên theo chuyên môn mong muốn.

##### 2.1.2.2. Quy tắc Hoàn thành buổi tập và Giáo án (BR-SES)
- **BR-SES01:** PT có quyền tra cứu danh sách lịch dạy cá nhân trong ngày theo thời gian thực trên ứng dụng di động.
- **BR-SES02:** Sau khi kết thúc ca huấn luyện, PT thực hiện bấm nút "Xác nhận hoàn thành buổi tập" trên ứng dụng để ghi nhận vào hệ thống.
- **BR-SES03:** Khi buổi tập được xác nhận hoàn thành, hệ thống tự động giảm số buổi tập còn lại của học viên đi 1 (`SoBuoiConLai = SoBuoiConLai - 1`).
- **BR-SES04:** Bản ghi buổi tập hoàn thành là căn cứ pháp lý duy nhất để đối chiếu và tính toán tiền hoa hồng giảng dạy cho PT vào cuối tháng.

##### 2.1.2.3. Quy tắc Chỉ số InBody & Đánh giá HLV (BR-INB / BR-REV)
- **BR-INB01:** Mỗi lần đo InBody ghi nhận đầy đủ các chỉ số sinh trắc học bắt buộc: Chiều cao, Cân nặng, Tỷ lệ mỡ (PBF), Khối lượng cơ xương (SMM), Chỉ số khối cơ thể (BMI) và Ngày giờ đo; bản ghi phải gắn với đúng buổi PT đã hoàn thành và đúng hội viên của buổi đó.
- **BR-INB02:** Chỉ Huấn luyện viên phụ trách hoặc nhân viên y tế tại chi nhánh mới có quyền nhập và cập nhật kết quả đo chỉ số InBody vào hồ sơ hội viên. Việc bổ sung chỉ số sau buổi hoàn thành không trừ thêm buổi PT.
- **BR-REV01:** Sau mỗi ca tập PT hoàn thành, ứng dụng tự động kích hoạt thông báo mời hội viên chấm điểm từ 1 đến 5 sao và để lại nhận xét bằng văn bản cho HLV.
- **BR-REV02:** Điểm đánh giá trung bình của HLV được tính trên toàn bộ các lượt đánh giá hợp lệ trong 90 ngày gần nhất và là tiêu chí bắt buộc để xét thưởng KPI tháng.

##### 2.1.2.4. Quy tắc Mục tiêu tập luyện (BR-GOAL)
- **BR-GOAL01:** Mỗi mục tiêu tập luyện thuộc về đúng một hội viên; một hội viên có thể chưa có hoặc có nhiều mục tiêu. Hội viên chỉ được xem, tạo và cập nhật mục tiêu thuộc hồ sơ của mình.
- **BR-GOAL02:** Loại mục tiêu phải là một trong các giá trị `Giảm mỡ`, `Tăng cơ` hoặc `Giữ dáng`. Cân nặng mục tiêu và hạn hoàn thành là thông tin tùy chọn; nếu có cân nặng mục tiêu thì giá trị phải lớn hơn 0.
- **BR-GOAL03:** Mục tiêu mới có trạng thái `DangThucHien`; trạng thái chỉ nhận một trong các giá trị `DangThucHien`, `DatDuoc` hoặc `Huy`. Hội viên chủ động cập nhật trạng thái; hệ thống không tự đánh dấu đạt chỉ dựa trên một lần đo InBody.
- **BR-GOAL04:** Hội viên có thể đối chiếu mục tiêu với các chỉ số InBody đã ghi nhận để theo dõi tiến độ. Việc xem mục tiêu và chỉ số không làm thay đổi số buổi PT còn lại.

---

#### 2.1.3. Phân hệ Hóa đơn, Bán lẻ & Loyalty (Quyên)

##### 2.1.3.1. Quy tắc Lập hóa đơn và Thanh toán (BR-BILL)
- **BR-BILL01:** Mọi giao dịch phát sinh mua gói tập hoặc sản phẩm bán lẻ đều tạo đúng một Hóa đơn với mã số tự sinh duy nhất trên toàn chuỗi.
- **BR-BILL02:** Hóa đơn có thể gắn với mã hội viên (nếu có tài khoản) hoặc để trống thông tin hội viên (khách vãng lai mua nước uống/phụ kiện tại quầy).
- **BR-BILL03:** Tổng tiền thanh toán của hóa đơn được tính theo công thức:
  $$\text{TongThanhToan} = \sum (\text{SoLuong} \times \text{DonGia}) - \text{TienGiamVoucher} - \text{TienGiamDiemLoyalty}$$
- **BR-BILL04:** Chấp nhận các hình thức thanh toán hợp lệ: Tiền mặt, VNPay (quét mã QR) và Thẻ quẹt qua máy POS ngân hàng. Giao dịch chỉ được ghi nhận thành công khi trạng thái thanh toán là `DaThanhToan`.
- **BR-BILL05:** Chính sách hoàn tiền chỉ áp dụng cho gói tập chưa kích hoạt và yêu cầu hoàn được lập trong vòng 3 ngày kể từ thời điểm thanh toán.

##### 2.1.3.2. Quy tắc Quản lý Kho và Hạn dùng FEFO (BR-INV)
- **BR-INV01:** Mỗi chi nhánh có một kho hàng độc lập, chịu trách nhiệm quản lý số lượng tồn kho của các mặt hàng thực phẩm bổ sung và phụ kiện tại cơ sở.
- **BR-INV02:** Sản phẩm thực phẩm bổ sung bắt buộc phải quản lý theo Lô sản xuất (`MaLo`) và Hạn sử dụng (`NgayHetHan`).
- **BR-INV03:** Bắt buộc áp dụng nguyên tắc xuất kho FEFO (First Expired, First Out - Lô hàng có hạn dùng gần nhất sẽ được ưu tiên xuất trước).
- **BR-INV04:** Tuyệt đối không cho phép số lượng tồn kho của bất kỳ sản phẩm nào bị âm (`SoLuongTon >= 0`) sau khi xuất bán hoặc điều chuyển kho.
- **BR-INV05:** Hệ thống tự động phát cảnh báo khi số lượng tồn kho giảm xuống dưới ngưỡng an toàn hoặc sản phẩm có hạn dùng còn dưới 30 ngày.

##### 2.1.3.3. Quy tắc Khách hàng thân thiết Loyalty & Voucher (BR-LOY)
- **BR-LOY01:** Tỷ lệ tích lũy điểm Loyalty: Mỗi 100.000 VNĐ thanh toán thành công được cộng 1 điểm Loyalty (1 điểm tương đương 1.000 VNĐ giá trị quy đổi).
- **BR-LOY02:** Phân loại 3 hạng thẻ hội viên thân thiết dựa trên Tổng chi tiêu tích lũy trong 12 tháng gần nhất (Rolling Window 12 tháng):
  - **Silver:** Chi tiêu dưới 15.000.000 VNĐ (Tỷ lệ tích điểm: $1.0\times$).
  - **Gold:** Chi tiêu từ 15.000.000 VNĐ đến dưới 35.000.000 VNĐ (Tỷ lệ tích điểm: $1.2\times$).
  - **Platinum:** Chi tiêu từ 35.000.000 VNĐ trở lên (Tỷ lệ tích điểm: $1.5\times$, miễn phí tủ locker VIP).
- **BR-LOY03:** Cơ chế tính toán điểm và xét duyệt nâng/hạ hạng hội viên được thực hiện bất đồng bộ hoặc tách biệt khỏi quy trình in hóa đơn để tránh gây trễ giao dịch thanh toán tại quầy.
- **BR-LOY04:** Hội viên được quyền dùng điểm tích lũy để đổi lấy các Voucher giảm giá dịch vụ hoặc mua hàng; điểm đã đổi voucher sẽ bị trừ khỏi quỹ điểm khả dụng.
- **BR-LOY05:** Mỗi hóa đơn thanh toán chỉ được phép áp dụng tối đa một mã Voucher giảm giá hợp lệ và còn hạn sử dụng.

---

#### 2.1.4. Phân hệ Cơ cấu chi nhánh, Nhân sự & Báo cáo (Mỹ)

##### 2.1.4.1. Quy tắc Chi nhánh và Thiết bị phòng tập (BR-ORG)
- **BR-ORG01:** Mỗi chi nhánh có một mã định danh duy nhất, tên chi nhánh, địa chỉ, số hotline, giờ mở cửa (06:00) và giờ đóng cửa (22:00).
- **BR-ORG02:** Mỗi chi nhánh được thiết kế với sức chứa tối đa đồng thời là 600 người (làm căn cứ tính tỷ lệ lấp đầy phòng tập theo thời gian thực).
- **BR-ORG03:** Mỗi thiết bị máy tập và cổng kiểm soát check-in được quản lý với mã thiết bị duy nhất, gắn với một phòng chức năng cụ thể tại chi nhánh.
- **BR-ORG04:** Thiết bị có các trạng thái: `HoatDong`, `DangBaoTri`, `HuHong`. Mọi máy tập đều có hạn bảo trì kỹ thuật định kỳ tối thiểu 3 tháng một lần.

##### 2.1.4.2. Quy tắc Nhân sự, Ca trực & Điều chuyển công tác (BR-STAFF)
- **BR-STAFF01:** Cơ cấu nhân sự toàn hệ thống bao gồm: Ban Giám đốc, Quản lý chi nhánh, Huấn luyện viên PT, Lễ tân/Thu ngân và Nhân viên bán hàng.
- **BR-STAFF02:** Tại một thời điểm, mỗi nhân viên chỉ trực thuộc biên chế của một chi nhánh chính và có một mức lương cơ bản theo chức danh.
- **BR-STAFF03:** Khi nhân sự (đặc biệt là PT) được điều chuyển công tác giữa các cơ sở, hệ thống ghi nhận vào bảng lịch sử điều chuyển kèm ngày bắt đầu và ngày kết thúc hiệu lực (Mô hình SCD Type 2).
- **BR-STAFF04:** Tiền hoa hồng giảng dạy của PT được tính toán chính xác dựa trên địa điểm chi nhánh nơi diễn ra buổi tập thực tế tại thời điểm đó, bảo đảm không bị sai lệch khi PT chuyển chi nhánh trong tháng.

##### 2.1.4.3. Quy tắc Giám sát Lấp đầy & Báo cáo định kỳ (BR-REP)
- **BR-REP01:** Tỷ lệ lấp đầy phòng tập (Occupancy) được tính toán theo thời gian thực dựa trên tỷ lệ giữa số lượng khách đang có mặt trong phòng tập (đã check-in nhưng chưa check-out) chia cho sức chứa tối đa 600 người.
- **BR-REP02:** Báo cáo đóng ca và doanh thu chi nhánh được chạy định kỳ 2 lần mỗi ngày (cuối ca sáng và cuối ca tối) cho từng chi nhánh cơ sở.
- **BR-REP03:** Báo cáo vận hành tổng hợp toàn chuỗi được kích hoạt tự động chạy vào lúc 00:00 hàng ngày.
- **BR-REP04:** Báo cáo phân tích doanh thu 12 chi nhánh qua 6 tháng gần nhất được tối ưu hóa bằng kỹ thuật phân vùng bảng hóa đơn (Table Partitioning) theo tháng để tăng tốc độ truy vấn.

---

### 2.2. Mô hình Thực thể - Mối quan hệ (Conceptual ERD)
```
+-----------------------------------------------------------------------------------+
|               [ CHÈN HÌNH ẢNH SƠ ĐỒ ERD MỨC QUAN NIỆM TẠI ĐÂY ]                   |
|                       (Link ảnh: docs/bao-cao/images/erd_conceptual.png)           |
+-----------------------------------------------------------------------------------+
```
*Mô tả tóm tắt 4 vùng thực thể:*
- **Vùng 1 (Hội viên & Check-in):** Thực thể `HOI_VIEN`, `THE_HOI_VIEN`, `DANG_KY_GOI`, `GOI_DICH_VU`, `LICH_SU_CHECKIN`, `LICH_HEN_SPA`, `KY_THUAT_VIEN`.
- **Vùng 2 (PT & Lịch tập):** Thực thể `LICH_HEN_PT`, `CHI_TIET_BUOI_TAP`, `DANH_GIA_PT`, `CHI_SO_THE_HINH`, `MUC_TIEU_TAP_LUYEN`.
- **Vùng 3 (Hóa đơn & Kho Loyalty):** Thực thể `HOA_DON`, `CHI_TIET_HOA_DON`, `SAN_PHAM`, `LO_HANG`, `TON_KHO`, `HANG_HOI_VIEN`, `TAI_KHOAN_LOYALTY`, `VOUCHER`.
- **Vùng 4 (Cơ cấu & Nhân sự):** Thực thể `CHI_NHANH`, `PHONG_TAP`, `THIET_BI`, `NHAN_SU`, `CHUC_VU`, `LICH_SU_DIEU_CHUYEN`.

---

### 2.3. Danh mục thực thể và thuộc tính theo phân hệ

#### 2.3.1. Phân hệ Hội viên, Gói tập, Check-in & Spa (Huy)
- **`HOI_VIEN`** (`MaHV` [PK], `HoTen`, `SDT` [UK], `Email` [UK], `CCCD` [UK], `GioiTinh`, `NgaySinh`, `NgayDangKy`, `MaHang` [FK], `TrangThai`)
- **`THE_HOI_VIEN`** (`MaThe` [PK], `MaHV` [FK], `LoaiThe`, `MaCN_Goc` [FK], `NgayKichHoat`, `NgayHetHan`, `TrangThai`, `MaQR`)
- **`DANG_KY_GOI`** (`MaDK` [PK], `MaHV` [FK], `MaGoi` [FK], `MaHD` [FK], `MaCN` [FK], `NgayDangKy`, `NgayBatDau`, `NgayHetHan`, `SoBuoiTong`, `SoBuoiConLai` [DER], `TrangThai`)
- **`GOI_DICH_VU`** (`MaGoi` [PK], `TenGoi`, `LoaiGoi`, `ThoiHanThang`, `SoBuoiPT`, `GiaTien`, `TrangThai`)
- **`LICH_SU_CHECKIN`** (`MaCheckIn` [PK], `MaHV` [FK], `MaCN` [FK], `MaThietBi` [FK], `GioVao`, `HopLe`)
- **`LICH_HEN_SPA`** (`MaLichSpa` [PK], `MaHV` [FK], `MaKTV` [FK], `MaCN` [FK], `NgayHen`, `GioBatDau`, `GioKetThuc`, `TrangThai`)
- **`KY_THUAT_VIEN`** (`MaKTV` [PK, FK], `ChungChi`, `TrangThai`)

#### 2.3.2. Phân hệ Huấn luyện viên (PT), Lịch tập & InBody (Vỹ)
- **`LICH_HEN_PT`** (`MaLichHen` [PK], `MaDK` [FK], `MaHV` [FK], `MaHLV` [FK], `MaCN` [FK], `NgayTap`, `KhungGioBatDau`, `KhungGioKetThuc`, `TrangThai`)
- **`CHI_TIET_BUOI_TAP`** (`MaBuoiTap` [PK], `MaLichHen` [FK], `GioBatDauThucTe`, `GioKetThucThucTe`, `GhiChuGiaoAn`)
- **`CHI_SO_THE_HINH`** (`MaInBody` [PK], `MaHV` [FK], `MaPT_Do` [FK], `MaBuoiTap` [FK, NOT NULL], `NgayDo`, `ChieuCao`, `CanNang`, `TyLeMo_PBF`, `KhoiLuongCo_SMM`, `BMI`)
- **`DANH_GIA_PT`** (`MaDanhGia` [PK], `MaBuoiTap` [FK], `MaHV` [FK], `MaHLV` [FK], `SoSao`, `NhanXet`, `NgayDanhGia`)
- **`MUC_TIEU_TAP_LUYEN`** (`MaMucTieu` [PK], `MaHV` [FK], `LoaiMucTieu`, `CanNangMucTieu`, `HanHoanThanh`, `TrangThai`)

#### 2.3.3. Phân hệ Hóa đơn, Bán lẻ & Loyalty (Quyên)
- **`HOA_DON`** (`MaHD` [PK], `MaHV` [FK], `MaNV` [FK], `MaCN` [FK], `NgayLap`, `TongTienGoc`, `GiamGiaVoucher`, `GiamGiaDiem`, `TongThanhToan` [DER], `HinhThucTT`, `TrangThai`)
- **`CHI_TIET_HOA_DON`** (`MaChiTiet` [PK], `MaHD` [FK], `LoaiItem`, `MaItemRef`, `SoLuong`, `DonGia`, `ThanhTien` [DER])
- **`SAN_PHAM`** (`MaSP` [PK], `TenSP`, `LoaiSP`, `DonViTinh`, `GiaBan`, `TrangThai`)
- **`LO_HANG`** (`MaLo` [PK], `MaSP` [FK], `SoLo`, `NgaySanXuat`, `HanSuDung`, `GiaNhap`, `SoLuongNhap`)
- **`TON_KHO`** (`MaCN` [PK, FK], `MaLo` [PK, FK], `SoLuongTon`)
- **`HANG_HOI_VIEN`** (`MaHang` [PK], `TenHang`, `ChiTieuToiThieu12Thang`, `HeSoTichDiem`, `UuDai`)
- **`TAI_KHOAN_LOYALTY`** (`MaHV` [PK, FK], `DiemHienTai` [DER], `TongChiTieu12Thang` [DER])
- **`LICH_SU_TICH_DIEM`** (`MaLSTichDiem` [PK], `MaHV` [FK], `MaHD` [FK], `SoDiemBienDong`, `LoaiBienDong`, `NgayPhatSinh`)
- **`VOUCHER`** (`MaVoucher` [PK], `CodeVoucher` [UK], `GiaTriGiam`, `GiaTriDonToiThieu`, `NgayHetHan`, `TrangThai`)

#### 2.3.4. Phân hệ Cơ cấu chi nhánh, Nhân sự & Báo cáo (Mỹ)
- **`CHI_NHANH`** (`MaCN` [PK], `TenCN`, `DiaChi`, `SoDienThoai` [UK], `DienTich`, `GioMoCua`, `GioDongCua`, `SucChuaToiDa`)
- **`PHONG_TAP`** (`MaPhong` [PK], `MaCN` [FK], `TenPhong`, `LoaiPhong`, `Tang`)
- **`THIET_BI`** (`MaThietBi` [PK], `MaCN` [FK], `TenThietBi`, `LoaiThietBi`, `NgayBaoTriGanNhat`, `HanBaoTriTiepTheo`, `TrangThai`)
- **`NHAN_SU`** (`MaNV` [PK], `HoTen`, `SDT` [UK], `Email` [UK], `CCCD` [UK], `MaChucVu` [FK], `MaCN_HienTai` [FK], `LuongCoBan`, `TrangThai`)
- **`CHUC_VU`** (`MaChucVu` [PK], `TenChucVu`, `HeSoLuong`)
- **`LICH_SU_DIEU_CHUYEN`** (`MaDieuChuyen` [PK], `MaNV` [FK], `MaCN_Cu` [FK], `MaCN_Moi` [FK], `NgayHieuLuc`, `NgayKetThuc`, `NguoiDuyet`)

---

### 2.4. Mối quan hệ giữa các thực thể (Relationships)
| STT | Thực thể 1 | Động từ quan hệ | Thực thể 2 | Bản số | Ý nghĩa nghiệp vụ | Thuộc tính quan hệ |
| :--: | :--- | :---: | :--- | :---: | :--- | :--- |
| 1 | `CHI_NHANH` | Có | `PHONG_TAP` | 1 - N | Chi nhánh gồm nhiều phòng tập chức năng | - |
| 2 | `CHI_NHANH` | Trang bị | `THIET_BI` | 1 - N | Chi nhánh quản lý các máy tập và thiết bị cổng | - |
| 3 | `CHI_NHANH` | Biên chế | `NHAN_SU` | 1 - N | Nhân viên làm việc tại một chi nhánh chính | `NgayBatDauLam` |
| 4 | `HOI_VIEN` | Sở hữu | `THE_HOI_VIEN` | 1 - N | Hội viên sở hữu mã định danh (thẻ/QR) | - |
| 5 | `THE_HOI_VIEN`| Quét vào | `LICH_SU_CHECKIN`| 1 - N | Mỗi lượt vào cổng hợp lệ tạo một bản ghi check-in | - |
| 6 | `HOI_VIEN` | Đăng ký | `DANG_KY_GOI` | 1 - N | Hội viên mua và kích hoạt các gói dịch vụ | - |
| 7 | `DANG_KY_GOI` | Phát sinh | `LICH_HEN_PT` | 1 - N | Gói PT 1-1 cho phép đặt lịch học với huấn luyện viên | - |
| 8 | `NHAN_SU` (PT)| Huấn luyện | `LICH_HEN_PT` | 1 - N | HLV đảm nhận các ca tập cá nhân | - |
| 9 | `HOI_VIEN` | Đo chỉ số | `CHI_SO_THE_HINH`| 1 - N | Ghi nhận các mốc lịch sử đo InBody của hội viên | - |
| 10 | `HOI_VIEN` | Thanh toán | `HOA_DON` | 1 - N | Hội viên thanh toán tiền mua gói hoặc mua lẻ F&B | - |
| 11 | `HOA_DON` | Bao gồm | `CHI_TIET_HOA_DON`| 1 - N | Một hóa đơn có nhiều dòng chi tiết sản phẩm/gói | - |
| 12 | `SAN_PHAM` | Đóng theo | `LO_HANG` | 1 - N | Sản phẩm quản lý theo từng lô sản xuất và hạn dùng | - |
| 13 | `CHI_NHANH` | Tồn trữ | `TON_KHO` | 1 - N | Ghi nhận số lượng tồn kho từng lô hàng tại chi nhánh | `SoLuongTon` |
| 14 | `NHAN_SU` | Ghi nhận | `LICH_SU_DIEU_CHUYEN`| 1 - N | Lưu lịch sử công tác theo mốc thời gian để tính hoa hồng | `NgayHieuLuc` |
| 15 | `CHI_TIET_BUOI_TAP` | Ghi nhận lần đo | `CHI_SO_THE_HINH` | 1 - 0..N | Mỗi bản ghi InBody phải thuộc một buổi tập đã hoàn thành; một buổi có thể chưa có hoặc có bản ghi đo | `MaBuoiTap` |
| 16 | `HOI_VIEN` | Đề ra | `MUC_TIEU_TAP_LUYEN` | 1 - N | Hội viên có thể tạo nhiều mục tiêu tập luyện; mỗi mục tiêu thuộc về đúng một hội viên | - |

---

### 2.5. Phân tích chức năng và tần suất giao dịch (Transactions & Operations)

#### 2.5.1. Tầng I: Các cấp Tác nghiệp & Giao dịch hàng ngày (OLTP)

##### 2.5.1.1. Cấp Hội viên / Khách hàng (Huy)
| Mã | Tên chức năng / Nghiệp vụ | Bảng dữ liệu tác động | Loại thao tác | Tần suất ước tính (Toàn chuỗi) | Mô tả phân tích nghiệp vụ |
| :---: | :--- | :--- | :---: | :--- | :--- |
| **KB01** | Check-in bằng mã QR tại cổng kiểm soát | `THE_HOI_VIEN` (R), `THIET_BI` (R), `DANG_KY_GOI` (R), `LICH_SU_CHECKIN` (W) | Ghi nhanh / OLTP | **18.000 lượt/ngày** (~1.500/ngày/CN). Cao điểm 17h-20h: 3-5,4 lượt/giây | Quét QR tại cổng, kiểm tra hiệu lực gói tập và ghi nhận giờ vào; yêu cầu xác thực cực nhanh (< 50ms). |
| **KB02** | Đặt lịch tập 1-1 với PT & Chống Overbooking | `LICH_HEN_PT` (R/W), `DANG_KY_GOI` (R), `NHAN_SU` (R), `HUAN_LUYEN_VIEN` (R), `HLV_CHUYEN_MON` (R), `CHUYEN_MON` (R) | Ghi đồng thời / Concurrency | **~1.540 lượt đặt/ngày**, tập trung cao điểm buổi tối | Hội viên tra cứu hồ sơ HLV, lọc theo chuyên môn và chứng chỉ; kiểm tra HLV còn trống ca và hội viên còn buổi; kích hoạt cơ chế khóa để ngăn 2 người đặt trùng lịch. |
| **KB07** | Tra cứu lịch sử tập, InBody, đánh giá PT và kiểm tra số buổi | `LICH_SU_CHECKIN` (R), `CHI_TIET_BUOI_TAP` (R), `CHI_SO_THE_HINH` (R), `DANH_GIA_PT` (W) | Đọc nhiều / Read Heavy | **~7.200 - 14.400 lượt tra cứu/ngày**; ~620 lượt đánh giá/ngày | Hội viên xem lịch sử buổi tập và InBody, số buổi PT còn lại trong gói và chấm điểm 1-5 sao kèm nhận xét cho HLV. |
| **CN20** | Hội viên thiết lập và theo dõi mục tiêu tập luyện | `MUC_TIEU_TAP_LUYEN` (R/W), `CHI_SO_THE_HINH` (R), `HOI_VIEN` (R) | Đọc/Ghi / OLTP | Tra cứu thuộc khoảng **~7.200 - 14.400 lượt mở ứng dụng/ngày**; số lượt tạo/cập nhật chưa có giả định riêng | Theo BR-GOAL01–04, hội viên tạo, cập nhật hoặc hủy mục tiêu của mình, xem trạng thái và đối chiếu với lần đo InBody gần nhất để theo dõi tiến độ. |
| **CN03** | Hội viên gia hạn gói trực tuyến | `DANG_KY_GOI` (W), `HOA_DON` (W), `TAI_KHOAN_LOYALTY` (R/W) | Giao dịch / Transaction | **~40 giao dịch/ngày** | Hội viên mua tiếp gói tập qua ứng dụng di động, thanh toán trực tuyến và tự động cộng điểm tích lũy. |
| **CN06** | Đặt và hủy lịch hẹn Spa | `LICH_HEN_SPA` (R/W), `KY_THUAT_VIEN` (R), `KTV_CHUYEN_MON` (R), `CHUYEN_MON` (R), `CA_DAY` (R), `HOA_DON` (R) | Ghi / Update | **~180 - 240 lịch/ngày**; ~20-24 lượt hủy/ngày | Đặt giường và chọn KTV Spa theo ca trực, hiển thị chuyên môn trị liệu của từng KTV; kiểm tra hóa đơn vé Spa lẻ chưa sử dụng; ràng buộc 1 KTV chỉ nhận tối đa 1 khách/ca; cho phép hủy trước tối thiểu 2 giờ. |
| **CN12** | Hội viên tra cứu điểm Loyalty, hạng và chi tiêu | `TAI_KHOAN_LOYALTY` (R), `LICH_SU_TICH_DIEM` (R), `HANG_HOI_VIEN` (R) | Đọc / Read | **~7.200 lượt/ngày** (khoảng 20% hội viên mở app) | Hiển thị hạng thẻ hiện tại (Silver/Gold/Platinum), tổng chi tiêu trong 12 tháng qua và số điểm có thể đổi. |
| **CN13** | Hội viên đổi điểm lấy voucher ưu đãi | `TAI_KHOAN_LOYALTY` (W), `VOUCHER` (W) | Giao dịch / Transaction | **~40 lượt đổi/ngày** | Trừ điểm Loyalty tích lũy của hội viên và sinh mã Voucher giảm giá áp dụng cho lần thanh toán tiếp theo. |

##### 2.5.1.2. Cấp Huấn luyện viên PT & Kỹ thuật viên Spa (Vỹ)
| Mã | Tên chức năng / Nghiệp vụ | Bảng dữ liệu tác động | Loại thao tác | Tần suất ước tính | Mô tả phân tích nghiệp vụ |
| :---: | :--- | :--- | :---: | :--- | :--- |
| **KB06** | HLV xem lịch dạy & Cập nhật chỉ số InBody | `LICH_HEN_PT` (R), `CHI_TIET_BUOI_TAP` (W), `CHI_SO_THE_HINH` (W) | Đọc & Ghi / OLTP | Tra cứu: **~1.150 lượt/ngày**; Nhập InBody: **~617 lượt/ngày** | HLV tra cứu danh sách học viên trong ngày, bấm xác nhận hoàn thành ca dạy và nhập kết quả đo chỉ số cơ/mỡ. |
| **CN09** | PT xem hiệu suất cá nhân và hoa hồng tạm tính | `CHI_TIET_BUOI_TAP` (R), `LICH_SU_DIEU_CHUYEN` (R), `NHAN_SU` (R) | Đọc tổng hợp / Aggregation | **~55 lượt/ngày** (mỗi PT xem ~1 lần/tuần) | Thống kê số buổi đã dạy trong tháng tại từng chi nhánh và tính hoa hồng tạm tính dựa trên chính sách chiết khấu. |
| **CN10** | PT xem danh sách học viên phụ trách & số buổi còn lại | `DANG_KY_GOI` (R), `HOI_VIEN` (R), `LICH_HEN_PT` (R) | Đọc / Read | **~770 lượt/ngày** (mỗi PT xem ~2 lần/ngày) | HLV theo dõi tiến độ của từng học viên được phân công, phát hiện học viên sắp hết hạn gói để nhắc nhở. |

##### 2.5.1.3. Cấp Nghiệp vụ tại quầy: Lễ tân & Bán lẻ (Quyên)
| Mã | Tên chức năng / Nghiệp vụ | Bảng dữ liệu tác động | Loại thao tác | Tần suất ước tính | Mô tả phân tích nghiệp vụ |
| :---: | :--- | :--- | :---: | :--- | :--- |
| **KB03** | Bán gói tập, áp dụng Voucher và nâng hạng Loyalty | `HOA_DON` (W), `DANG_KY_GOI` (W), `TAI_KHOAN_LOYALTY` (W), `VOUCHER` (W) | Giao dịch / Transaction | **~150 - 200 hóa đơn/ngày** toàn hệ thống | Lập hóa đơn tại quầy, trừ mã voucher, tự động tính điểm tích lũy và cập nhật hạng mà không làm đơ máy in. |
| **CN01** | Đăng ký hội viên mới và cấp thẻ, mã QR | `HOI_VIEN` (W), `THE_HOI_VIEN` (W) | Ghi / Insert | **~50 hội viên mới/ngày** (~4 HV/ngày/CN) | Tiếp nhận hồ sơ khách mới, nhập CCCD, chụp ảnh, sinh mã QR duy nhất và gắn chi nhánh đăng ký ban đầu. |
| **CN02** | Bán và gia hạn gói tại quầy (gồm vé Spa lẻ) | `HOA_DON` (W), `CHI_TIET_HOA_DON` (W), `DANG_KY_GOI` (W) | Giao dịch / Transaction | **~180 - 240 vé Spa lẻ/ngày**; ~110-150 gói tập/ngày | Xử lý thanh toán các gói tập trực tiếp tại quầy hoặc xuất vé lẻ dịch vụ Spa/xông hơi. |
| **CN07** | Lễ tân tra cứu nhanh tình trạng gói tại quầy | `THE_HOI_VIEN` (R), `DANG_KY_GOI` (R) | Đọc tức thời / Index Seek | **~300 lượt/ngày** (~25 lượt/ngày/CN) | Hỗ trợ tìm kiếm theo SĐT hoặc CCCD khi khách quên mang điện thoại/thẻ để kiểm tra quyền vào cửa. |
| **CN11** | Lập hóa đơn bán lẻ sản phẩm và tra cứu tồn kho | `HOA_DON` (W), `CHI_TIET_HOA_DON` (W), `TON_KHO` (R/W) | Giao dịch / Transaction | Tra tồn kho: **~1.000 lượt/ngày**; Bán lẻ: **~600 - 750 HĐ/ngày** | Quét mã vạch bán nước suối, Whey protein, găng tay tại quầy POS; tự động trừ số lượng tồn kho của chi nhánh. |

---

#### 2.5.2. Tầng II: Các cấp Quản lý & Thống kê - Báo cáo

##### 2.5.2.1. Cấp Chi nhánh (Quản lý Chi nhánh)
| Mã | Tên chức năng / Báo cáo thống kê | Nguồn yêu cầu Đề bài PDF | Bảng dữ liệu tác động | Tần suất ước tính | Mô tả nghiệp vụ báo cáo |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **KB05** | Giám sát tỷ lệ lấp đầy & Doanh thu chi nhánh hôm nay | *Vấn đề 3 PDF* | `LICH_SU_CHECKIN` (R), `HOA_DON` (R) | **40 - 60 lượt/ngày** (Ad-hoc real-time) | Đếm số khách check-in chưa check-out trên sức chứa 600 người và tổng tiền thực thu từ đầu ca đến giờ. |
| **CN04** | Danh sách hội viên check-in trong ngày theo khung giờ | **Ý 2 Cấp CN** | `LICH_SU_CHECKIN` (R), `HOI_VIEN` (R) | **24 lượt/ngày** (Đóng ca sáng/tối) | Biểu đồ cột phân bố lượng khách theo các khung giờ (sáng, trưa, cao điểm chiều tối) tại chi nhánh. |
| **CN14** | Thống kê gói tập / sản phẩm bán chạy nhất chi nhánh | **Ý 3 Cấp CN** | `CHI_TIET_HOA_DON` (R), `SAN_PHAM` (R), `GOI_DICH_VU` (R) | Định kỳ cuối tuần / cuối tháng | Bảng xếp hạng Top 5 gói tập và Top 10 sản phẩm F&B có doanh thu và sản lượng bán cao nhất cơ sở. |
| **CN15** | Báo cáo tồn kho thực phẩm bổ sung và phụ kiện | **Ý 4 Cấp CN** | `TON_KHO` (R), `SAN_PHAM` (R), `LO_HANG` (R) | Hàng ngày / Đầu ca sáng | Báo cáo chi tiết số lượng tồn theo lô, hạn sử dụng; tự động lọc ra các sản phẩm sắp hết hạn (< 30 ngày). |
| **CN17** | Nhập kho và điều chỉnh tồn kho chi nhánh | *Phân hệ Kho* | `PHIEU_NHAP` (W), `TON_KHO` (W), `LO_HANG` (W) | **12 phiếu/ngày** (1 phiếu/ngày/CN) | Tiếp nhận lô hàng mới từ nhà cung cấp hoặc điều chỉnh số lượng sau các đợt kiểm kê định kỳ. |
| **CN08** | Quản lý xem hiệu suất làm việc của HLV | **Ý 6 Cấp CN** | `CHI_TIET_BUOI_TAP` (R), `DANH_GIA_PT` (R) | 1 - 2 lần/tuần | Đánh giá tổng số buổi dạy hoàn thành và điểm số hài lòng trung bình (1-5 sao) của từng HLV trong cơ sở. |
| **CN05** | Thống kê hội viên sắp hết hạn hoặc lâu ngày chưa quay lại | **Ý 7 Cấp CN** | `DANG_KY_GOI` (R), `LICH_SU_CHECKIN` (R), `HOI_VIEN` (R) | Hàng tuần / Đầu tháng | Lọc danh sách hội viên còn hạn dưới 7 ngày hoặc không đi tập > 14 ngày để bộ phận CSKH gọi điện chăm sóc. |
| **KB04** | Quản lý điều chuyển nhân sự và lịch sử công tác | *Vấn đề 5 PDF* | `LICH_SU_DIEU_CHUYEN` (W), `NHAN_SU` (W) | **4 - 8 lượt/tháng** toàn chuỗi | Tạo quyết định điều chuyển PT/nhân viên từ chi nhánh này sang chi nhánh khác, ghi nhận mốc thời gian hiệu lực. |
| **CN18** | Danh sách nhân sự chi nhánh và ca làm việc | *Phân hệ Nhân sự* | `NHAN_SU` (R), `LICH_SU_DIEU_CHUYEN` (R), `CHI_NHANH` (R), `CHUC_VU` (R), `CHUYEN_MON` (R), `HLV_CHUYEN_MON` (R/W), `KTV_CHUYEN_MON` (R/W) | Khi có biến động nhân sự | Quản lý danh sách HLV, kỹ thuật viên, lễ tân đang biên chế tại chi nhánh, lịch sử điều chuyển công tác; theo dõi và cập nhật chuyên môn, chứng chỉ hành nghề của đội ngũ HLV và KTV. |
| **CN19** | Danh sách thiết bị phòng tập và tình trạng bảo trì | *Phân hệ Thiết bị* | `THIET_BI` (R/W), `PHONG_TAP` (R) | Định kỳ hàng tháng | Theo dõi danh mục máy chạy bộ, giàn tạ; cập nhật trạng thái hư hỏng và lịch bảo dưỡng kỹ thuật. |

##### 2.5.2.2. Cấp Công ty / Ban Giám đốc (Ban Giám đốc)
| Mã | Tên chức năng / Báo cáo phân tích toàn chuỗi | Nguồn yêu cầu Đề bài PDF | Bảng dữ liệu tác động | Tần suất ước tính | Mô tả nghiệp vụ báo cáo |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **KB08** | Báo cáo so sánh doanh thu 12 chi nhánh & gói cao nhất 6 tháng | **Ý 1 & 2 Cấp Cty** | `HOA_DON` (R), `CHI_TIET_HOA_DON` (R), `CHI_NHANH` (R) | **5 - 10 lượt đầu tháng**; 1 lượt/ngày lúc 00:00 | Truy vấn nặng quét dữ liệu 6 tháng (~200.000 HĐ) để so sánh tăng trưởng doanh thu 12 cơ sở và tìm gói sinh lời nhất. |
| **CN16** | Thống kê tỷ lệ phân bổ hạng hội viên toàn chuỗi | **Ý 3 Cấp Cty** | `HOI_VIEN` (R), `HANG_HOI_VIEN` (R) | Đầu mỗi tháng | Biểu đồ tròn tỷ lệ phần trăm hội viên hạng Silver, Gold, Platinum trên tổng số 36.000 khách hàng toàn hệ thống. |
| **SYS01**| Quản lý nhân sự toàn hệ thống & Chốt hoa hồng tháng | **Ý 4 Cấp Cty** | `NHAN_SU` (R), `CHI_TIET_BUOI_TAP` (R), `LICH_SU_DIEU_CHUYEN` (R) | Ngày 01 hàng tháng | Tổng hợp khối lượng buổi dạy của 384 PT trên 12 chi nhánh, đối chiếu lịch sử điều chuyển để chốt bảng lương và hoa hồng. |
| **SYS02**| Giám sát tỷ lệ lấp đầy toàn hệ thống 12 chi nhánh | *Điều hành chuỗi* | `LICH_SU_CHECKIN` (R), `CHI_NHANH` (R) | Real-time (mỗi 10 phút) | Dashboard hiển thị mức độ quá tải/trống của 12 phòng tập trên bản đồ số để điều phối voucher kích cầu. |

---

## 3. Thiết kế mức Logic

### 3.1. Lược đồ quan hệ (Relational Schema)
```text
CHI_NHANH (MaCN, TenCN, DiaChi, SoDienThoai, DienTich, GioMoCua, GioDongCua, SucChuaToiDa)
PHONG_TAP (MaPhong, MaCN*, TenPhong, LoaiPhong, Tang)
THIET_BI (MaThietBi, MaCN*, TenThietBi, LoaiThietBi, NgayBaoTriGanNhat, HanBaoTriTiepTheo, TrangThai)
CHUC_VU (MaChucVu, TenChucVu, HeSoLuong)
NHAN_SU (MaNV, HoTen, SDT, Email, CCCD, MaChucVu*, MaCN_HienTai*, LuongCoBan, TrangThai)
LICH_SU_DIEU_CHUYEN (MaDieuChuyen, MaNV*, MaCN_Cu*, MaCN_Moi*, NgayHieuLuc, NgayKetThuc, NguoiDuyet)
HANG_HOI_VIEN (MaHang, TenHang, ChiTieuToiThieu12Thang, HeSoTichDiem, UuDai)
HOI_VIEN (MaHV, HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaHang*, TrangThai)
THE_HOI_VIEN (MaThe, MaHV*, LoaiThe, MaCN_Goc*, NgayKichHoat, NgayHetHan, TrangThai, MaQR)
LICH_SU_CHECKIN (MaCheckIn, MaHV*, MaCN*, MaThietBi*, GioVao, HopLe)
GOI_DICH_VU (MaGoi, TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien, TrangThai)
HOA_DON (MaHD, MaHV*, MaNV*, MaCN*, NgayLap, TongTienGoc, GiamGiaVoucher, GiamGiaDiem, HinhThucTT, TrangThai)
CHI_TIET_HOA_DON (MaChiTiet, MaHD*, LoaiItem, MaItemRef, SoLuong, DonGia)
DANG_KY_GOI (MaDK, MaHV*, MaGoi*, MaHD*, MaCN*, NgayDangKy, NgayBatDau, NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai)
LICH_HEN_PT (MaLichHen, MaDK*, MaHV*, MaHLV*, MaCN*, NgayTap, KhungGioBatDau, KhungGioKetThuc, TrangThai)
CHI_TIET_BUOI_TAP (MaBuoiTap, MaLichHen*, GioBatDauThucTe, GioKetThucThucTe, GhiChuGiaoAn)
CHI_SO_THE_HINH (MaInBody, MaHV*, MaPT_Do*, MaBuoiTap* [NOT NULL], NgayDo, ChieuCao, CanNang, TyLeMo_PBF, KhoiLuongCo_SMM, BMI)
DANH_GIA_PT (MaDanhGia, MaBuoiTap*, MaHV*, MaHLV*, SoSao, NhanXet, NgayDanhGia)
MUC_TIEU_TAP_LUYEN (MaMucTieu, MaHV*, LoaiMucTieu, CanNangMucTieu, HanHoanThanh, TrangThai)
SAN_PHAM (MaSP, TenSP, LoaiSP, DonViTinh, GiaBan, TrangThai)
LO_HANG (MaLo, MaSP*, SoLo, NgaySanXuat, HanSuDung, GiaNhap, SoLuongNhap)
TON_KHO (MaCN*, MaLo*, SoLuongTon)
TAI_KHOAN_LOYALTY (MaHV*, DiemHienTai, TongChiTieu12Thang)
LICH_SU_TICH_DIEM (MaLSTichDiem, MaHV*, MaHD*, SoDiemBienDong, LoaiBienDong, NgayPhatSinh)
VOUCHER (MaVoucher, CodeVoucher, GiaTriGiam, GiaTriDonToiThieu, NgayHetHan, TrangThai)
LICH_HEN_SPA (MaLichSpa, MaHV*, MaKTV*, MaCN*, NgayHen, GioBatDau, GioKetThuc, TrangThai)
KY_THUAT_VIEN (MaKTV*, ChungChi, TrangThai)
```

### 3.2. Phụ thuộc hàm & Đánh giá dạng chuẩn (Normalization)

> [!TIP]
> **HƯỚNG DẪN THỰC HIỆN MỤC 3.2:**
> - Mục này được chia thành 4 phân hệ tương ứng với sự phân công phụ trách của 4 thành viên (tổng cộng 37 bảng quan hệ đã xác định ở Mục 3.1).
> - Mỗi thành viên chịu trách nhiệm:
>   1. Xác định tập **Phụ thuộc hàm (Functional Dependencies - FDs)** không tầm thường trên từng bảng của phân hệ mình.
>   2. Xác định Khóa chính (Primary Key - PK) và Khóa ứng viên (Candidate Keys).
>   3. Đánh giá và chứng minh từng bảng thỏa mãn các dạng chuẩn: **1NF, 2NF, 3NF và BCNF** (Boyce-Codd Normal Form).

#### 3.2.1. Phân hệ 1: Hội viên, Gói tập, Check-in & Spa (Huy)
*Phụ trách 8 bảng: `HOI_VIEN`, `THE_HOI_VIEN`, `GOI_DICH_VU`, `DANG_KY_GOI`, `LICH_SU_CHECKIN`, `KY_THUAT_VIEN`, `KTV_CHUYEN_MON`, `LICH_HEN_SPA`.*

1. **Bảng `HOI_VIEN`:**
   - **Khóa chính:** `MaHV`. Khóa ứng viên: `CCCD`, `SDT`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaHV} \rightarrow \text{HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV}$
     + $F_2: \text{CCCD} \rightarrow \text{MaHV, HoTen, SDT, Email, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV}$
     + $F_3: \text{SDT} \rightarrow \text{MaHV, HoTen, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy, MaCN, MaNV}$
   - **Đánh giá dạng chuẩn:**
     + *1NF:* Tất cả thuộc tính đều mang giá trị nguyên tố, không có thuộc tính lặp hoặc đa trị.
     + *2NF:* Khóa chính là khóa đơn (`MaHV`), không tồn tại phụ thuộc hàm từng phần vào một phần của khóa.
     + *3NF:* Mọi thuộc tính không khóa đều phụ thuộc trực tiếp vào khóa chính, không có bắc cầu qua thuộc tính không khóa khác.
     + *BCNF:* Mọi vế trái của các phụ thuộc hàm không tầm thường ($	ext{MaHV}$, $	ext{CCCD}$, $	ext{SDT}$) đều là siêu khóa (Superkey). $\rightarrow$ Đạt BCNF.

2. **Bảng `THE_HOI_VIEN`:**
   - **Khóa chính:** `MaThe`. Khóa ứng viên: `MaQR`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaThe} \rightarrow \text{MaHV, MaQR, NgayKichHoat, TrangThai}$
     + $F_2: \text{MaQR} \rightarrow \text{MaThe, MaHV, NgayKichHoat, TrangThai}$
   - **Đánh giá dạng chuẩn:** Khóa đơn, các vế trái đều là siêu khóa $\rightarrow$ Đạt BCNF.

3. **Bảng `GOI_DICH_VU`:**
   - **Khóa chính:** `MaGoi`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaGoi} \rightarrow \text{TenGoi, LoaiGoi, ThoiHanThang, SoBuoiPT, GiaTien}$
   - **Đánh giá dạng chuẩn:** Khóa đơn, không có phụ thuộc bắc cầu $\rightarrow$ Đạt BCNF.

4. **Bảng `DANG_KY_GOI`:**
   - **Khóa chính:** `MaDK`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaDK} \rightarrow \text{MaHV, MaGoi, MaHD, MaCN, NgayDangKy, NgayBatDau, NgayHetHan, SoBuoiTong, SoBuoiConLai, TrangThai}$
   - **Đánh giá dạng chuẩn:** Khóa đơn, vế trái là siêu khóa $\rightarrow$ Đạt BCNF.

5. **Bảng `LICH_SU_CHECKIN`:**
   - **Khóa chính:** `MaCheckIn`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaCheckIn} \rightarrow \text{MaHV, MaCN, MaThietBi, GioVao}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF (Lưu ý: thuộc tính `MaCN` được lưu trực tiếp để phục vụ phân vùng dữ liệu và tối ưu truy vấn thời gian thực theo quyết định phi chuẩn hóa ở Mục 3.3).

6. **Bảng `KY_THUAT_VIEN`:**
   - **Khóa chính:** `MaKTV` (kế thừa từ `NHAN_SU(MaNV)`).
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaKTV} \rightarrow \text{TrangThai}$
   - **Đánh giá dạng chuẩn:** Khóa đơn, vế trái là siêu khóa $\rightarrow$ Đạt BCNF.

7. **Bảng `KTV_CHUYEN_MON`:**
   - **Khóa chính:** `(MaKTV, MaChuyenMon)`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaKTV, MaChuyenMon} \rightarrow \text{MaKTV, MaChuyenMon}$ (tầm thường).
   - **Đánh giá dạng chuẩn:** Bảng quan hệ N-N chỉ gồm 2 khóa ngoại tạo thành khóa chính phức hợp $\rightarrow$ Đạt BCNF.

8. **Bảng `LICH_HEN_SPA`:**
   - **Khóa chính:** `MaLichSpa`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaLichSpa} \rightarrow \text{MaHV, MaKTV, MaCN, MaCa, MaHD, NgayHen, TrangThai}$
   - **Đánh giá dạng chuẩn:** Khóa đơn, vế trái là siêu khóa $\rightarrow$ Đạt BCNF.

---

#### 3.2.2. Phân hệ 2: Huấn luyện viên PT, Lịch tập & InBody (Vỹ)
*Phụ trách 9 bảng: `CHUYEN_MON`, `HUAN_LUYEN_VIEN`, `HLV_CHUYEN_MON`, `CA_DAY`, `LICH_HEN_PT`, `CHI_TIET_BUOI_TAP`, `CHI_SO_THE_HINH`, `DANH_GIA_PT`, `MUC_TIEU_TAP_LUYEN`.*

9. **Bảng `CHUYEN_MON`:**
   - **Khóa chính:** `MaChuyenMon`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaChuyenMon} \rightarrow \text{TenChuyenMon, LoaiChuyenMon}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

10. **Bảng `HUAN_LUYEN_VIEN`:**
   - **Khóa chính:** `MaHLV` (kế thừa từ `NHAN_SU(MaNV)`).
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaHLV} \rightarrow \text{HangHLV, TrangThai}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

11. **Bảng `HLV_CHUYEN_MON`:**
   - **Khóa chính:** `(MaHLV, MaChuyenMon)`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaHLV, MaChuyenMon} \rightarrow \text{ChungChi, NgayCap}$
   - **Đánh giá dạng chuẩn:** Khóa phức hợp, thuộc tính không khóa phụ thuộc đầy đủ vào toàn bộ khóa, không bắc cầu $\rightarrow$ Đạt BCNF.

12. **Bảng `CA_DAY`:**
   - **Khóa chính:** `MaCa`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaCa} \rightarrow \text{TenCa, GioBatDau, GioKetThuc}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

13. **Bảng `LICH_HEN_PT`:**
   - **Khóa chính:** `MaLichHen`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaLichHen} \rightarrow \text{MaHV, MaHLV, MaDK, MaCa, MaCN, NgayTap, TrangThai, ThoiDiemHuy}$
   - **Đánh giá dạng chuẩn:** Khóa đơn, vế trái là siêu khóa $\rightarrow$ Đạt BCNF.

14. **Bảng `CHI_TIET_BUOI_TAP`:**
   - **Khóa chính:** `MaBuoiTap`. Khóa ứng viên: `MaLichHen`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaBuoiTap} \rightarrow \text{MaLichHen, ThoiDiemHoanThanh, NoiDungTap, GhiChuTienDo}$
     + $F_2: \text{MaLichHen} \rightarrow \text{MaBuoiTap, ThoiDiemHoanThanh, NoiDungTap, GhiChuTienDo}$
   - **Đánh giá dạng chuẩn:** Cả 2 vế trái đều là siêu khóa $\rightarrow$ Đạt BCNF.

15. **Bảng `CHI_SO_THE_HINH`:**
   - **Khóa chính:** `MaInBody`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaInBody} \rightarrow \text{MaHV, MaHLV, MaBuoiTap, NgayDo, ChieuCao, CanNang, TyLeMo_PBF, KhoiLuongCo_SMM, BMI, GhiChu}$
   - **Đánh giá dạng chuẩn:** Khóa đơn, vế trái là siêu khóa $\rightarrow$ Đạt BCNF.

16. **Bảng `DANH_GIA_PT`:**
   - **Khóa chính:** `MaDanhGia`. Khóa ứng viên: `MaBuoiTap`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaDanhGia} \rightarrow \text{MaBuoiTap, SoSao, NhanXet, NgayDanhGia}$
     + $F_2: \text{MaBuoiTap} \rightarrow \text{MaDanhGia, SoSao, NhanXet, NgayDanhGia}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

17. **Bảng `MUC_TIEU_TAP_LUYEN`:**
   - **Khóa chính:** `MaMucTieu`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaMucTieu} \rightarrow \text{MaHV, LoaiMucTieu, CanNangMucTieu, HanHoanThanh, TrangThai}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

---

#### 3.2.3. Phân hệ 3: Hóa đơn, Bán lẻ, Kho & Loyalty (Quyên)
*Phụ trách 13 bảng: `DANH_MUC_SP`, `SAN_PHAM`, `TON_KHO`, `PHIEU_KHO`, `CHI_TIET_PHIEU_KHO`, `HANG_HOI_VIEN`, `TAI_KHOAN_LOYALTY`, `UU_DAI_VOUCHER`, `DOI_VOUCHER`, `HOA_DON`, `CHI_TIET_HOA_DON`, `LICH_SU_TICH_DIEM`, `LICH_SU_THAY_DOI_HANG`.*

18. **Bảng `DANH_MUC_SP`:**
   - **Khóa chính:** `MaDM`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaDM} \rightarrow \text{TenDM}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

19. **Bảng `SAN_PHAM`:**
   - **Khóa chính:** `MaSP`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaSP} \rightarrow \text{TenSP, MaDM, GiaBan}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

20. **Bảng `TON_KHO`:**
   - **Khóa chính:** `(MaCN, MaSP)`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaCN, MaSP} \rightarrow \text{SoLuongTon}$
   - **Đánh giá dạng chuẩn:** Khóa phức hợp, thuộc tính không khóa phụ thuộc hàm đầy đủ vào khóa chính $\rightarrow$ Đạt BCNF.

21. **Bảng `PHIEU_KHO`:**
   - **Khóa chính:** `MaPhieu`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaPhieu} \rightarrow \text{MaCN, MaNV, LoaiPhieu, NgayLap, LyDo}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

22. **Bảng `CHI_TIET_PHIEU_KHO`:**
   - **Khóa chính:** `(MaPhieu, MaSP)`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaPhieu, MaSP} \rightarrow \text{SoLuong}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

23. **Bảng `HANG_HOI_VIEN`:**
   - **Khóa chính:** `MaHang`. Khóa ứng viên: `TenHang`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaHang} \rightarrow \text{TenHang, ChiTieuTu, ChiTieuDen}$
     + $F_2: \text{TenHang} \rightarrow \text{MaHang, ChiTieuTu, ChiTieuDen}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

24. **Bảng `TAI_KHOAN_LOYALTY`:**
   - **Khóa chính:** `MaTK`. Khóa ứng viên: `MaHV`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaTK} \rightarrow \text{MaHV, MaHang, DiemHienTai, TongChiTieu12Thang}$
     + $F_2: \text{MaHV} \rightarrow \text{MaTK, MaHang, DiemHienTai, TongChiTieu12Thang}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

25. **Bảng `UU_DAI_VOUCHER`:**
   - **Khóa chính:** `MaUuDai`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaUuDai} \rightarrow \text{TenUuDai, DiemCanDoi, GiaTriGiam, SoNgayHieuLuc, TrangThai}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

26. **Bảng `DOI_VOUCHER`:**
   - **Khóa chính:** `MaDoi`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaDoi} \rightarrow \text{MaTK, MaUuDai, NgayDoi, HanSuDung}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

27. **Bảng `HOA_DON`:**
   - **Khóa chính:** `MaHD`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaHD} \rightarrow \text{NgayLap, MaHV, MaNV, MaCN, KenhBan, PhuongThucTT, TongTien, GiamGia, ThanhTien, MaDoi}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF (Lưu ý: `TongTien` và `ThanhTien` là các thuộc tính lưu trữ có chủ đích theo quyết định phi chuẩn hóa để tăng tốc báo cáo doanh thu chuỗi).

28. **Bảng `CHI_TIET_HOA_DON`:**
   - **Khóa chính:** `MaCTHD`. Khóa ứng viên logic: `(MaHD, MaGoi, MaSP)`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaCTHD} \rightarrow \text{MaHD, MaGoi, MaSP, SoLuong, DonGia}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

29. **Bảng `LICH_SU_TICH_DIEM`:**
   - **Khóa chính:** `MaLSTD`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaLSTD} \rightarrow \text{MaTK, LoaiBienDong, SoDiem, MaHD, MaDoi, ThoiGian}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

30. **Bảng `LICH_SU_THAY_DOI_HANG`:**
   - **Khóa chính:** `MaLSH`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaLSH} \rightarrow \text{MaTK, MaHangCu, MaHangMoi, NgayDoiHang, MaHD}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

---

#### 3.2.4. Phân hệ 4: Cơ cấu chi nhánh & Nhân sự (Mỹ)
*Phụ trách 7 bảng: `CHUC_VU`, `CHI_NHANH`, `DICH_VU_CHI_NHANH`, `THIET_BI`, `NHAN_SU`, `LICH_SU_DIEU_CHUYEN`, `CHINH_SACH_HOA_HONG`.*

31. **Bảng `CHUC_VU`:**
   - **Khóa chính:** `MaChucVu`. Khóa ứng viên: `TenCV`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaChucVu} \rightarrow \text{TenCV, HeSoLuong}$
     + $F_2: \text{TenCV} \rightarrow \text{MaChucVu, HeSoLuong}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

32. **Bảng `CHI_NHANH`:**
   - **Khóa chính:** `MaCN`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaCN} \rightarrow \text{TenCN, DiaChi, Sdt, GioMoCua, GioDongCua, SucChua, TrangThai}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

33. **Bảng `DICH_VU_CHI_NHANH`:**
   - **Khóa chính:** `MaDVCN`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaDVCN} \rightarrow \text{MaCN, TenDichVu, TrangThai}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

34. **Bảng `THIET_BI`:**
   - **Khóa chính:** `MaThietBi`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaThietBi} \rightarrow \text{MaCN, TenThietBi, Loai, TrangThai, NgayBaoTriGanNhat, HanBaoTriTiepTheo}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

35. **Bảng `NHAN_SU`:**
   - **Khóa chính:** `MaNV`. Khóa ứng viên: `CCCD`, `Sdt`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaNV} \rightarrow \text{HoTen, Sdt, Email, CCCD, MaChucVu, MaCN\_HienTai, LuongCoBan, NgayVaoLam}$
     + $F_2: \text{CCCD} \rightarrow \text{MaNV, HoTen, Sdt, Email, MaChucVu, MaCN\_HienTai, LuongCoBan, NgayVaoLam}$
     + $F_3: \text{Sdt} \rightarrow \text{MaNV, HoTen, Email, CCCD, MaChucVu, MaCN\_HienTai, LuongCoBan, NgayVaoLam}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF (Lưu ý: `MaCN_HienTai` là trường phi chuẩn hóa có kiểm soát để truy xuất tức thời cơ sở làm việc mà không cần truy vấn bảng điều chuyển).

36. **Bảng `LICH_SU_DIEU_CHUYEN`:**
   - **Khóa chính:** `MaDieuChuyen`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaDieuChuyen} \rightarrow \text{MaNV, MaCN, NgayBatDau, NgayKetThuc, MaNV_Duyet}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

37. **Bảng `CHINH_SACH_HOA_HONG`:**
   - **Khóa chính:** `MaChinhSach`.
   - **Tập phụ thuộc hàm:**
     + $F_1: \text{MaChinhSach} \rightarrow \text{MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, MaNV_Duyet, TrangThai}$
   - **Đánh giá dạng chuẩn:** Đạt BCNF.

---

#### 3.2.5. Đánh giá tổng kết các dạng chuẩn toàn hệ thống
- **Đạt 1NF:** Tất cả các thuộc tính trong toàn bộ 37 quan hệ đều có giá trị nguyên tố (Atomic), không chứa thuộc tính đa trị (Multivalued) hay lặp nhóm (Repeating group).
- **Đạt 2NF:** Tất cả các quan hệ đều đạt 1NF và mọi thuộc tính không khóa đều phụ thuộc hàm đầy đủ vào khóa chính; các bảng có khóa chính phức hợp (`TON_KHO`, `CHI_TIET_PHIEU_KHO`, `HLV_CHUYEN_MON`, `KTV_CHUYEN_MON`) không có thuộc tính nào phụ thuộc vào tập con thực sự của khóa.
- **Đạt 3NF:** Tất cả các quan hệ đạt 2NF và không tồn tại phụ thuộc hàm bắc cầu giữa các thuộc tính không khóa qua một thuộc tính không khóa khác. Toàn bộ các thông tin danh mục (`CHUC_VU`, `CHI_NHANH`, `HANG_HOI_VIEN`, `DANH_MUC_SP`) đã được chuẩn hóa tách thành các bảng độc lập.
- **Đạt BCNF:** Với mọi phụ thuộc hàm $X \rightarrow Y$ không tầm thường tồn tại trên 37 bảng, vế trái $X$ đều là siêu khóa (Superkey). Hệ thống không tồn tại dị thường thêm, xóa hay sửa ở mức quan hệ chuẩn.

---

### 3.3. Nhật ký các quyết định phi chuẩn hóa (Denormalization Log)

> [!NOTE]
> **HƯỚNG DẪN ĐIỀN MỤC 3.3:**
> - Mục này trình bày các quyết định phi chuẩn hóa có chủ đích (chấp nhận dư thừa dữ liệu có kiểm soát hoặc bổ sung bảng tổng hợp/materialized summary) để tối ưu hiệu năng cho các nút thắt cổ chai thuộc 5 bài toán thực tế (Bài toán 1 đến Bài toán 5).
> - Mỗi thành viên rà soát phân hệ phụ trách và điền vào bảng mẫu theo các tiêu chí: nội dung phi chuẩn hóa, lý do gắn với bài toán, chi phí đánh đổi và cơ chế duy trì nhất quán.
> - Cột *Cơ chế duy trì tính nhất quán* nêu rõ giải pháp kỹ thuật dự kiến áp dụng ở Giai đoạn 2 (Trigger, Stored Procedure, Transaction Locking, hoặc Job/Tác vụ nền định kỳ).

*Bảng tổng hợp chi tiết các quyết định phi chuẩn hóa có chủ đích nhằm giải quyết triệt để 5 bài toán nút thắt cổ chai của hệ thống FitLife Hub:*

| STT | Bảng / Thuộc tính phi chuẩn hóa | Phân hệ | Lý do kỹ thuật & Lợi ích truy vấn | Chi phí đánh đổi & Rủi ro dư thừa | Cơ chế duy trì tính nhất quán | Tiêu chí đo lường hiệu quả |
| :--: | :--- | :---: | :--- | :--- | :--- | :--- |
| **1** | Bảng `CHI_TIEU_THANG_HOI_VIEN` `(MaHV, Thang, Nam, TongChiTieu)` | Hóa đơn & Loyalty | Giảm phạm vi tính tổng chi tiêu 12 tháng cuộn từ quét hàng trăm hóa đơn lẻ xuống chỉ quét **tối đa 12 dòng** nhỏ của hội viên đó. | Tốn dung lượng lưu trữ bảng phụ trợ (~432.000 dòng/năm cho 36k HV); thêm thao tác ghi khi lập HĐ. | **Trigger** trên `HOA_DON` cộng dồn vào tháng tương ứng; **Job định kỳ hàng tháng** dọn dẹp tháng ngoài cửa sổ 12 tháng. | Thời gian in HĐ giảm từ > 500ms xuống **< 50ms**; Logical reads giảm từ hàng nghìn xuống **< 5 trang**. |
| **2** | Cột `MaCN_HienTai` trong bảng `NHAN_SU` | Cơ cấu & Nhân sự | Truy xuất tức thời chi nhánh làm việc hiện tại của PT/nhân viên mà không cần phép `JOIN` với `LICH_SU_DIEU_CHUYEN` có lọc `NgayKetThuc IS NULL`. | Dư thừa dữ liệu với bản ghi mở trong bảng điều chuyển; nguy cơ lệch nếu cập nhật một phía. | Thủ tục điều chuyển `sp_DieuChuyenNhanSu` cập nhật đồng thời cả 2 bảng trong cùng **Transaction**; Trigger chặn sửa trực tiếp. | Giảm chi phí đọc khi phân quyền tại quầy và app di động của PT xuống **< 20ms**. |
| **3** | Cột `MaCN` trong bảng `LICH_SU_CHECKIN` | Hội viên & Check-in | Cho phép phân vùng (Partitioning) bảng log khổng lồ (~1,6 triệu dòng) theo Chi nhánh và Tháng; Báo cáo lấp đầy (KB5) quét trực tiếp theo `MaCN` không cần `JOIN THIET_BI`. | Vi phạm 3NF (phụ thuộc bắc cầu qua `MaThietBi`). Tốn thêm 4 bytes/dòng (~6,4 MB cho 1,6 triệu dòng). | Thiết bị cổng đọc cấu hình phần cứng và tự động nạp `MaCN` cố định lúc thực thi lệnh `INSERT` log. | Tốc độ xác thực vào cổng đạt **< 50ms**; Báo cáo tỷ lệ lấp đầy đạt **< 100ms**. |
| **4** | Cột `SoBuoiConLai` trong bảng `DANG_KY_GOI` | Hội viên & PT | Kiểm tra số buổi PT khả dụng tức thời lúc quét QR cổng và lúc đặt lịch hẹn mà không cần `COUNT(*)` từ `CHI_TIET_BUOI_TAP`. | Dư thừa thuộc tính suy diễn; nguy cơ mất đồng bộ nếu có giao dịch hủy/đổi lịch đồng thời. | Trừ 1 buổi qua **Stored Procedure** có khóa `UPDLOCK` khi hoàn thành ca; cộng lại 1 buổi khi hủy lịch hợp lệ trước 2 giờ. | Giảm chi phí kiểm tra điều kiện đặt lịch từ `Index Scan` xuống `Index Seek` **< 30ms**. |
| **5** | Cột `TongTien`, `ThanhTien` trong bảng `HOA_DON` | Hóa đơn & Bán lẻ | Báo cáo doanh thu theo chi nhánh, đóng ca và so sánh toàn chuỗi không cần `SUM()` quét qua hàng triệu dòng `CHI_TIET_HOA_DON`. | Dư thừa dữ liệu giữa bảng cha và bảng con chi tiết. | `ThanhTien` trên chi tiết là **Computed Column**; `TongTien` trên hóa đơn cập nhật qua Trigger sau khi ghi nhận các dòng chi tiết. | Báo cáo doanh thu đóng ca chi nhánh chạy tức thời **< 50ms**. |
| **6** | Bảng tổng hợp `TONG_HOP_DOANH_THU_NGAY` và `TONG_HOP_CHECKIN_GIO` | Nhân sự & Báo cáo | Pre-aggregation dữ liệu doanh thu ngày và lượt khách theo khung giờ để phục vụ Dashboard giám đốc (KB8, KB5) tức thời. | Bảng dữ liệu dẫn xuất, tốn tài nguyên chạy batch job định kỳ. | **SQL Server Agent Job** kích hoạt tự động lúc 00:00 hàng ngày (hoặc lúc đóng ca) để tổng hợp dữ liệu. | Thời gian hiển thị Dashboard phân tích 12 chi nhánh từ 15-30 giây giảm xuống **< 200ms**. |

---

### 3.4. Danh mục ràng buộc toàn vẹn hệ thống (Integrity Constraints)

> [!NOTE]
> **HƯỚNG DẪN THAM KHẢO MỤC 3.4:**
> - Toàn bộ các Quy tắc nghiệp vụ (Business Rules - Chương 2) và các ràng buộc vận hành chuỗi phòng tập FitLife Hub được chuyển hóa thành danh mục ràng buộc CSDL ở mức logic.
> - Phân loại theo 4 nhóm chuẩn học thuật của Khoa Hệ thống Thông tin - Trường ĐH Khoa học Tự nhiên:
>   1. **Ràng buộc miền giá trị (Domain Constraints):** Điều kiện hợp lệ trên từng thuộc tính đơn lẻ (CHECK, DEFAULT).
>   2. **Ràng buộc liên thuộc tính trong cùng một bảng (Inter-attribute Constraints):** Mối quan hệ so sánh giữa các cột trong cùng 1 bộ/dòng dữ liệu (CHECK đa thuộc tính).
>   3. **Ràng buộc liên bộ trong cùng một bảng (Inter-tuple Constraints):** Ràng buộc giữa nhiều dòng trong cùng một bảng (Filtered Unique Index, Trigger).
>   4. **Ràng buộc liên quan hệ (Inter-relational Constraints):** Ràng buộc toàn vẹn dữ liệu phụ thuộc qua lại giữa nhiều bảng khác nhau (Trigger, Stored Procedure).
> - Bảng danh mục dưới đây liệt kê đầy đủ **55 ràng buộc toàn vẹn** hệ thống. Phía sau bảng là phần đặc tả chi tiết mẫu theo chuẩn học thuật (Bối cảnh, Biểu thức vị từ logic, Bảng tầm ảnh hưởng, Cài đặt mức vật lý trên SQL Server) theo phong cách của GVHD TS. Nguyễn Trần Minh Thư & ThS. Hồ Thị Hoàng Vy.

*Bảng tổng hợp danh mục 55 ràng buộc toàn vẹn hệ thống FitLife Hub:*

| Mã RB | Tên ràng buộc toàn vẹn | Bảng dữ liệu tác động | Loại ràng buộc | Phân hệ |
| :---: | :--- | :--- | :---: | :--- |
| `RB-DOM-01` | Độ tuổi đăng ký hội viên từ 16 tuổi trở lên | `HOI_VIEN` | Miền giá trị | Hội viên & Dịch vụ |
| `RB-DOM-02` | Giới tính hội viên hợp lệ ('Nam', 'Nu', 'Khac') | `HOI_VIEN` | Miền giá trị | Hội viên & Dịch vụ |
| `RB-DOM-03` | Trạng thái thẻ hội viên hợp lệ ('ChuaKichHoat', 'DangHoatDong', 'Khoa', 'HetHan') | `THE_HOI_VIEN` | Miền giá trị | Hội viên & Dịch vụ |
| `RB-DOM-04` | Đơn giá gói dịch vụ và giá bán sản phẩm phải lớn hơn 0 | `GOI_DICH_VU`, `SAN_PHAM` | Miền giá trị | Hội viên & Dịch vụ, Hóa đơn & Bán lẻ |
| `RB-DOM-05` | Thời hạn (tháng) và số buổi PT của gói không âm ($\ge 0$) | `GOI_DICH_VU` | Miền giá trị | Hội viên & Dịch vụ |
| `RB-DOM-06` | Thang điểm đánh giá chất lượng HLV là số nguyên từ 1 đến 5 sao | `DANH_GIA_PT` | Miền giá trị | PT & Lịch tập |
| `RB-DOM-07` | Phương thức thanh toán hóa đơn hợp lệ ('TienMat', 'The', 'VNPay') | `HOA_DON` | Miền giá trị | Hóa đơn & Bán lẻ |
| `RB-DOM-08` | Kênh bán hóa đơn hợp lệ ('TaiQuay', 'Online') | `HOA_DON` | Miền giá trị | Hóa đơn & Bán lẻ |
| `RB-DOM-09` | Số lượng tồn kho sản phẩm không âm ($\ge 0$) | `TON_KHO` | Miền giá trị | Hóa đơn & Bán lẻ |
| `RB-DOM-10` | Số lượng mua sản phẩm và xuất/nhập kho phải lớn hơn 0 | `CHI_TIET_HOA_DON`, `CHI_TIET_PHIEU_KHO` | Miền giá trị | Hóa đơn & Bán lẻ |
| `RB-DOM-11` | Loại phiếu kho hợp lệ ('Nhap', 'DieuChinh') | `PHIEU_KHO` | Miền giá trị | Hóa đơn & Bán lẻ |
| `RB-DOM-12` | Trạng thái vận hành của thiết bị ('DangHoatDong', 'BaoTri', 'Hong') | `THIET_BI` | Miền giá trị | Chi nhánh & Nhân sự |
| `RB-DOM-13` | Sức chứa tối đa của chi nhánh phải lớn hơn 0 | `CHI_NHANH` | Miền giá trị | Chi nhánh & Nhân sự |
| `RB-DOM-14` | Lương cơ bản của nhân sự phải lớn hơn 0 | `NHAN_SU` | Miền giá trị | Chi nhánh & Nhân sự |
| `RB-DOM-15` | Các chỉ số sinh trắc học InBody (Chiều cao, Cân nặng, PBF, SMM, BMI) phải dương | `CHI_SO_THE_HINH` | Miền giá trị | PT & Lịch tập |
| `RB-DOM-16` | Trạng thái lịch hẹn PT và Spa hợp lệ ('DaDat', 'DaHoanThanh', 'DaHuy') | `LICH_HEN_PT`, `LICH_HEN_SPA` | Miền giá trị | PT & Lịch tập, Hội viên & Dịch vụ |
| `RB-DOM-17` | Trạng thái đăng ký gói hợp lệ ('DangHoatDong', 'HetHan', 'DaHuy') | `DANG_KY_GOI` | Miền giá trị | Hội viên & Dịch vụ |
| `RB-ATT-01` | Ngày hết hạn gói tập phải sau hoặc bằng ngày bắt đầu hiệu lực | `DANG_KY_GOI` | Liên thuộc tính | Hội viên & Dịch vụ |
| `RB-ATT-02` | Số tiền giảm giá không âm và không vượt quá tổng tiền hóa đơn | `HOA_DON` | Liên thuộc tính | Hóa đơn & Bán lẻ |
| `RB-ATT-03` | Thành tiền hóa đơn phải bằng Tổng tiền trừ đi Giảm giá | `HOA_DON` | Liên thuộc tính | Hóa đơn & Bán lẻ |
| `RB-ATT-04` | Giờ mở cửa cơ sở phải diễn ra trước giờ đóng cửa chi nhánh | `CHI_NHANH` | Liên thuộc tính | Chi nhánh & Nhân sự |
| `RB-ATT-05` | Giờ bắt đầu ca tập phải diễn ra trước giờ kết thúc ca tập | `CA_DAY` | Liên thuộc tính | PT & Lịch tập |
| `RB-ATT-06` | Thời gian kết thúc điều chuyển nhân sự phải sau hoặc bằng ngày bắt đầu | `LICH_SU_DIEU_CHUYEN` | Liên thuộc tính | Chi nhánh & Nhân sự |
| `RB-ATT-07` | Thời gian hết hiệu lực của chính sách hoa hồng phải sau ngày có hiệu lực | `CHINH_SACH_HOA_HONG` | Liên thuộc tính | Chi nhánh & Nhân sự |
| `RB-ATT-08` | Dòng chi tiết hóa đơn phân định rõ hoặc bán gói dịch vụ, hoặc bán lẻ sản phẩm | `CHI_TIET_HOA_DON` | Liên thuộc tính | Hóa đơn & Bán lẻ |
| `RB-ATT-09` | Phiếu kho loại Điều chỉnh bắt buộc phải ghi nhận lý do điều chỉnh | `PHIEU_KHO` | Liên thuộc tính | Hóa đơn & Bán lẻ |
| `RB-ATT-10` | Hạn hủy lịch hẹn PT tối thiểu trước giờ bắt đầu ca tập 2 giờ | `LICH_HEN_PT` | Liên thuộc tính | PT & Lịch tập |
| `RB-ATT-11` | Hạn hủy lịch hẹn Spa tối thiểu trước giờ bắt đầu ca dịch vụ 2 giờ | `LICH_HEN_SPA` | Liên thuộc tính | Hội viên & Dịch vụ |
| `RB-ATT-12` | Ngưỡng chi tiêu trần của hạng hội viên phải lớn hơn ngưỡng sàn | `HANG_HOI_VIEN` | Liên thuộc tính | Hóa đơn & Bán lẻ |
| `RB-ATT-13` | Hóa đơn trực tuyến không có nhân viên lập, hóa đơn tại quầy bắt buộc có nhân viên | `HOA_DON` | Liên thuộc tính | Hóa đơn & Bán lẻ |
| `RB-TUP-01` | Chống Overbooking lịch PT (Mỗi HLV trong cùng 1 ngày và ca chỉ nhận tối đa 1 lịch chưa hủy) | `LICH_HEN_PT` | Liên bộ | PT & Lịch tập |
| `RB-TUP-02` | Chống Overbooking lịch Spa (Mỗi KTV trong cùng 1 ngày và ca chỉ nhận tối đa 1 lịch chưa hủy) | `LICH_HEN_SPA` | Liên bộ | Hội viên & Dịch vụ |
| `RB-TUP-03` | Duy nhất một cơ sở công tác hiện tại cho mỗi nhân sự (NgayKetThuc IS NULL) | `LICH_SU_DIEU_CHUYEN` | Liên bộ | Chi nhánh & Nhân sự |
| `RB-TUP-04` | Không chồng lấn thời gian điều chuyển công tác của cùng một nhân viên | `LICH_SU_DIEU_CHUYEN` | Liên bộ | Chi nhánh & Nhân sự |
| `RB-TUP-05` | Mỗi hội viên tại một thời điểm chỉ có tối đa một thẻ ở trạng thái hoạt động | `THE_HOI_VIEN` | Liên bộ | Hội viên & Dịch vụ |
| `RB-TUP-06` | Mỗi buổi tập đã hoàn thành chỉ được gửi đánh giá chất lượng HLV tối đa một lần | `DANH_GIA_PT` | Liên bộ | PT & Lịch tập |
| `RB-TUP-07` | Chính sách hoa hồng không chồng lấn thời gian hiệu lực theo chi nhánh và loại gói | `CHINH_SACH_HOA_HONG` | Liên bộ | Chi nhánh & Nhân sự |
| `RB-TUP-08` | Mỗi sản phẩm chỉ xuất hiện tối đa một dòng trong cùng một phiếu kho | `CHI_TIET_PHIEU_KHO` | Liên bộ | Hóa đơn & Bán lẻ |
| `RB-TUP-09` | Mỗi cặp (Chi nhánh, Sản phẩm) chỉ tồn tại tối đa một dòng quản lý tồn kho | `TON_KHO` | Liên bộ | Hóa đơn & Bán lẻ |
| `RB-TUP-10` | Chống spam lịch (Một hội viên trong cùng 1 ngày và ca chỉ nhận tối đa 1 lịch PT chưa hủy) | `LICH_HEN_PT` | Liên bộ | PT & Lịch tập |
| `RB-TUP-11` | Khung giờ các ca tập trong ngày không được chồng lấn nhau | `CA_DAY` | Liên bộ | PT & Lịch tập |
| `RB-REL-01` | Điều kiện xác thực mở cổng Check-in tự động (Thẻ hoạt động và gói còn hạn/buổi) | `LICH_SU_CHECKIN`, `THE_HOI_VIEN`, `DANG_KY_GOI` | Liên quan hệ | Hội viên & Dịch vụ |
| `RB-REL-02` | Điều kiện đặt lịch hẹn PT 1-1 (Gói PT còn hạn và số buổi còn lại khả dụng) | `LICH_HEN_PT`, `DANG_KY_GOI` | Liên quan hệ | PT & Lịch tập |
| `RB-REL-03` | HLV chỉ được nhận lịch dạy tại chi nhánh mà mình đang công tác vào ngày tập | `LICH_HEN_PT`, `LICH_SU_DIEU_CHUYEN` | Liên quan hệ | PT & Lịch tập, Chi nhánh & Nhân sự |
| `RB-REL-04` | KTV Spa chỉ được nhận lịch hẹn tại chi nhánh mà mình đang công tác vào ngày hẹn | `LICH_HEN_SPA`, `LICH_SU_DIEU_CHUYEN` | Liên quan hệ | Hội viên & Dịch vụ, Chi nhánh & Nhân sự |
| `RB-REL-05` | Liên kết hóa đơn vé Spa lẻ (Thanh toán trước và chống tái sử dụng vé đang mở) | `LICH_HEN_SPA`, `HOA_DON`, `CHI_TIET_HOA_DON` | Liên quan hệ | Hội viên & Dịch vụ, Hóa đơn & Bán lẻ |
| `RB-REL-06` | Kiểm soát Tồn kho khi lập hóa đơn bán lẻ sản phẩm (Số lượng bán $\le$ Tồn kho) | `CHI_TIET_HOA_DON`, `HOA_DON`, `TON_KHO` | Liên quan hệ | Hóa đơn & Bán lẻ |
| `RB-REL-07` | Điều kiện điểm tích lũy khi đổi quà Voucher Loyalty (DiemHienTai >= DiemCanDoi) | `DOI_VOUCHER`, `TAI_KHOAN_LOYALTY`, `UU_DAI_VOUCHER` | Liên quan hệ | Hóa đơn & Bán lẻ |
| `RB-REL-08` | Điều kiện áp dụng Voucher trên hóa đơn (Đúng chủ sở hữu, còn hạn, chưa dùng) | `HOA_DON`, `DOI_VOUCHER`, `UU_DAI_VOUCHER` | Liên quan hệ | Hóa đơn & Bán lẻ |
| `RB-REL-09` | Điều kiện ghi nhận InBody và Đánh giá sao (Chỉ áp dụng cho ca tập đã hoàn thành) | `CHI_SO_THE_HINH`, `DANH_GIA_PT`, `CHI_TIET_BUOI_TAP` | Liên quan hệ | PT & Lịch tập |
| `RB-REL-10` | Trừ số buổi PT khả dụng khi ca tập được xác nhận hoàn thành | `CHI_TIET_BUOI_TAP`, `LICH_HEN_PT`, `DANG_KY_GOI` | Liên quan hệ | PT & Lịch tập, Hội viên & Dịch vụ |
| `RB-REL-11` | Phân loại hóa đơn (Hóa đơn mua Gói hoặc Spa bắt buộc phải có thông tin Hội viên) | `HOA_DON`, `CHI_TIET_HOA_DON` | Liên quan hệ | Hóa đơn & Bán lẻ, Hội viên & Dịch vụ |
| `RB-REL-12` | Nhân viên lập hóa đơn tại quầy phải đang công tác tại chi nhánh phát sinh hóa đơn | `HOA_DON`, `LICH_SU_DIEU_CHUYEN` | Liên quan hệ | Hóa đơn & Bán lẻ, Chi nhánh & Nhân sự |
| `RB-REL-13` | Nhân viên lập phiếu kho phải đang công tác tại chi nhánh quản lý kho tương ứng | `PHIEU_KHO`, `LICH_SU_DIEU_CHUYEN` | Liên quan hệ | Hóa đơn & Bán lẻ, Chi nhánh & Nhân sự |
| `RB-REL-14` | Tính hoa hồng PT theo chính sách có hiệu lực tại cơ sở dạy vào ngày diễn ra ca tập | `HOA_HONG_BUOI_TAP`, `LICH_HEN_PT`, `CHINH_SACH_HOA_HONG` | Liên quan hệ | Chi nhánh & Nhân sự, PT & Lịch tập |

---

#### 3.4.1. Đặc tả chi tiết 25 ràng buộc toàn vẹn trọng yếu (Chuẩn học thuật KHTN)

> [!NOTE]
> **HƯỚNG DẪN ÁP DỤNG MỤC 3.4.1:**
> - Toàn bộ 25 ràng buộc thuộc 2 nhóm phức tạp (**11 Ràng buộc liên bộ** và **14 Ràng buộc liên quan hệ**) được đặc tả chi tiết dưới đây theo chuẩn học thuật của Khoa HTTT - ĐH Khoa học Tự nhiên (tham chiếu từ báo cáo mẫu `N03.pdf` của TS. Nguyễn Trần Minh Thư & ThS. Hồ Thị Hoàng Vy).
> - Mỗi ràng buộc bao gồm đầy đủ 5 thành phần: **Nội dung**, **Bối cảnh**, **Biểu thức vị từ logic toán học** ($orall, \exists, \wedge, ee, \longrightarrow$), **Bảng tầm ảnh hưởng** (Thêm, Xóa, Sửa từng thuộc tính), và **Hướng xử lý mức vật lý trên SQL Server** (`Filtered Unique Index`, `Trigger`, `Stored Procedure`).
> - Khi nộp Báo cáo chính thức (`Bao_Cao_Template_FitLife_Hub.md`), từng thành viên có thể copy các ràng buộc thuộc phân hệ của mình để đưa vào báo cáo cá nhân.

---

### A. 11 RÀNG BUỘC LIÊN BỘ (INTER-TUPLE CONSTRAINTS)

##### 1. Ràng buộc chống Overbooking lịch tập PT (`RB-TUP-01`)
- **Nội dung:** Đối với mỗi Huấn luyện viên, tại cùng một ngày tập và một ca tập chỉ tồn tại tối đa một lịch hẹn chưa hủy (lịch hẹn ở trạng thái `DaDat` hoặc `DaHoanThanh`).
- **Bối cảnh:** `LICH_HEN_PT`
- **Biểu thức vị từ logic:**
  $$\forall lh_1, lh_2 \in \text{LICH\_HEN\_PT} \Big( (lh_1.\text{MaHLV} = lh_2.\text{MaHLV} \;\wedge\; lh_1.\text{NgayTap} = lh_2.\text{NgayTap} \;\wedge\; lh_1.\text{MaCa} = lh_2.\text{MaCa} \;\wedge\; lh_1.\text{TrangThai} \neq \text{'DaHuy'} \;\wedge\; lh_2.\text{TrangThai} \neq \text{'DaHuy'}) \longrightarrow lh_1.\text{MaLich} = lh_2.\text{MaLich} \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_HEN_PT` | $+$ | $-$ | $+$ (`MaHLV`, `NgayTap`, `MaCa`, `TrangThai`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Sử dụng chỉ mục lọc duy nhất (`Filtered Unique Index`):
  ```sql
  CREATE UNIQUE NONCLUSTERED INDEX UQ_PT_NoOverbooking 
  ON LICH_HEN_PT (MaHLV, NgayTap, MaCa) 
  WHERE TrangThai <> 'DaHuy';
  ```

---

##### 2. Ràng buộc chống Overbooking lịch hẹn Spa (`RB-TUP-02`)
- **Nội dung:** Đối với mỗi Kỹ thuật viên Spa, tại cùng một ngày hẹn và một ca làm việc chỉ tồn tại tối đa một lịch hẹn chưa hủy (`TrangThai <> 'DaHuy'`).
- **Bối cảnh:** `LICH_HEN_SPA`
- **Biểu thức vị từ logic:**
  $$\forall sh_1, sh_2 \in \text{LICH\_HEN\_SPA} \Big( (sh_1.\text{MaKTV} = sh_2.\text{MaKTV} \;\wedge\; sh_1.\text{NgayHen} = sh_2.\text{NgayHen} \;\wedge\; sh_1.\text{MaCa} = sh_2.\text{MaCa} \;\wedge\; sh_1.\text{TrangThai} \neq \text{'DaHuy'} \;\wedge\; sh_2.\text{TrangThai} \neq \text{'DaHuy'}) \longrightarrow sh_1.\text{MaLichSpa} = sh_2.\text{MaLichSpa} \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_HEN_SPA` | $+$ | $-$ | $+$ (`MaKTV`, `NgayHen`, `MaCa`, `TrangThai`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Sử dụng chỉ mục lọc duy nhất (`Filtered Unique Index`):
  ```sql
  CREATE UNIQUE NONCLUSTERED INDEX UQ_SPA_NoOverbooking 
  ON LICH_HEN_SPA (MaKTV, NgayHen, MaCa) 
  WHERE TrangThai <> 'DaHuy';
  ```

---

##### 3. Ràng buộc duy nhất một cơ sở công tác hiện tại cho mỗi nhân sự (`RB-TUP-03`)
- **Nội dung:** Tại mọi thời điểm, mỗi nhân sự chỉ có tối đa một bản ghi điều chuyển đang mở (`NgayKetThuc IS NULL`), đại diện cho chi nhánh công tác hiện tại.
- **Bối cảnh:** `LICH_SU_DIEU_CHUYEN`
- **Biểu thức vị từ logic:**
  $$\forall dc_1, dc_2 \in \text{LICH\_SU\_DIEU\_CHUYEN} \Big( (dc_1.\text{MaNV} = dc_2.\text{MaNV} \;\wedge\; dc_1.\text{NgayKetThuc} \text{ IS NULL} \;\wedge\; dc_2.\text{NgayKetThuc} \text{ IS NULL}) \longrightarrow dc_1.\text{MaLSDC} = dc_2.\text{MaLSDC} \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_SU_DIEU_CHUYEN` | $+$ | $-$ | $+$ (`MaNV`, `NgayKetThuc`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Sử dụng chỉ mục lọc duy nhất (`Filtered Unique Index`):
  ```sql
  CREATE UNIQUE NONCLUSTERED INDEX UQ_Staff_ActiveBranch 
  ON LICH_SU_DIEU_CHUYEN (MaNV) 
  WHERE NgayKetThuc IS NULL;
  ```

---

##### 4. Ràng buộc không chồng lấn thời gian điều chuyển công tác (`RB-TUP-04`)
- **Nội dung:** Các khoảng thời gian công tác $[\text{NgayBatDau}, \text{NgayKetThuc}]$ của cùng một nhân viên tuyệt đối không được giao nhau.
- **Bối cảnh:** `LICH_SU_DIEU_CHUYEN`
- **Biểu thức vị từ logic:**
  $$\forall dc_1, dc_2 \in \text{LICH\_SU\_DIEU\_CHUYEN} \Big( (dc_1.\text{MaNV} = dc_2.\text{MaNV} \;\wedge\; dc_1.\text{MaLSDC} \neq dc_2.\text{MaLSDC}) \longrightarrow (dc_1.\text{NgayKetThuc} < dc_2.\text{NgayBatDau} \;\vee\; dc_2.\text{NgayKetThuc} < dc_1.\text{NgayBatDau}) \Big)$$
  *(Quy ước: nếu $\text{NgayKetThuc}$ mang giá trị $\text{NULL}$ thì xem như $+\infty$)*
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_SU_DIEU_CHUYEN` | $+$ | $-$ | $+$ (`MaNV`, `NgayBatDau`, `NgayKetThuc`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Cài đặt Trigger kiểm tra chống chồng lấn thời gian:
  ```sql
  CREATE TRIGGER trg_CheckOverlap_DieuChuyen
  ON LICH_SU_DIEU_CHUYEN
  AFTER INSERT, UPDATE
  AS
  BEGIN
      SET NOCOUNT ON;
      IF EXISTS (
          SELECT 1 
          FROM LICH_SU_DIEU_CHUYEN a
          JOIN inserted i ON a.MaNV = i.MaNV AND a.MaLSDC <> i.MaLSDC
          WHERE (i.NgayBatDau <= ISNULL(a.NgayKetThuc, '9999-12-31'))
            AND (ISNULL(i.NgayKetThuc, '9999-12-31') >= a.NgayBatDau)
      )
      BEGIN
          RAISERROR(N'Khoảng thời gian điều chuyển của nhân sự bị chồng lấn!', 16, 1);
          ROLLBACK TRANSACTION;
      END
  END;
  ```

---

##### 5. Ràng buộc duy nhất một thẻ hoạt động cho mỗi hội viên (`RB-TUP-05`)
- **Nội dung:** Tại một thời điểm, mỗi hội viên chỉ có tối đa một thẻ ở trạng thái `DangHoatDong`.
- **Bối cảnh:** `THE_HOI_VIEN`
- **Biểu thức vị từ logic:**
  $$\forall thv_1, thv_2 \in \text{THE\_HOI\_VIEN} \Big( (thv_1.\text{MaHV} = thv_2.\text{MaHV} \;\wedge\; thv_1.\text{TrangThai} = \text{'DangHoatDong'} \;\wedge\; thv_2.\text{TrangThai} = \text{'DangHoatDong'}) \longrightarrow thv_1.\text{MaThe} = thv_2.\text{MaThe} \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `THE_HOI_VIEN` | $+$ | $-$ | $+$ (`MaHV`, `TrangThai`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  ```sql
  CREATE UNIQUE NONCLUSTERED INDEX UQ_Member_ActiveCard 
  ON THE_HOI_VIEN (MaHV) 
  WHERE TrangThai = 'DangHoatDong';
  ```

---

##### 6. Ràng buộc mỗi buổi tập hoàn thành chỉ đánh giá sao tối đa 1 lần (`RB-TUP-06`)
- **Nội dung:** Mỗi buổi tập đã hoàn thành (`MaBuoiTap`) chỉ được ghi nhận tối đa một bản ghi đánh giá chất lượng HLV từ hội viên.
- **Bối cảnh:** `DANH_GIA_PT`
- **Biểu thức vị từ logic:**
  $$\forall dg_1, dg_2 \in \text{DANH\_GIA\_PT} \Big( dg_1.\text{MaBuoiTap} = dg_2.\text{MaBuoiTap} \longrightarrow dg_1.\text{MaDG} = dg_2.\text{MaDG} \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `DANH_GIA_PT` | $+$ | $-$ | $+$ (`MaBuoiTap`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  ```sql
  CREATE UNIQUE NONCLUSTERED INDEX UQ_DanhGia_BuoiTap 
  ON DANH_GIA_PT (MaBuoiTap);
  ```

---

##### 7. Ràng buộc chính sách hoa hồng không chồng lấn hiệu lực (`RB-TUP-07`)
- **Nội dung:** Tại cùng một chi nhánh và với cùng một loại gói tập, các khoảng thời gian hiệu lực $[\text{NgayHieuLuc}, \text{NgayHetHieuLuc}]$ của chính sách hoa hồng không được phép giao nhau.
- **Bối cảnh:** `CHINH_SACH_HOA_HONG`
- **Biểu thức vị từ logic:**
  $$\forall cs_1, cs_2 \in \text{CHINH\_SACH\_HOA\_HONG} \Big( (cs_1.\text{MaCN} = cs_2.\text{MaCN} \;\wedge\; cs_1.\text{LoaiGoi} = cs_2.\text{LoaiGoi} \;\wedge\; cs_1.\text{MaCS} \neq cs_2.\text{MaCS}) \longrightarrow (cs_1.\text{NgayHetHieuLuc} < cs_2.\text{NgayHieuLuc} \;\vee\; cs_2.\text{NgayHetHieuLuc} < cs_1.\text{NgayHieuLuc}) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `CHINH_SACH_HOA_HONG` | $+$ | $-$ | $+$ (`MaCN`, `LoaiGoi`, `NgayHieuLuc`, `NgayHetHieuLuc`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Cài đặt qua Trigger `trg_CheckOverlap_ChinhSachHoaHong` trên `CHINH_SACH_HOA_HONG`.

---

##### 8. Ràng buộc không trùng sản phẩm trong cùng một phiếu kho (`RB-TUP-08`)
- **Nội dung:** Trong một phiếu kho, mỗi mặt hàng sản phẩm chỉ được xuất hiện tối đa một dòng chi tiết.
- **Bối cảnh:** `CHI_TIET_PHIEU_KHO`
- **Biểu thức vị từ logic:**
  $$\forall ctk_1, ctk_2 \in \text{CHI\_TIET\_PHIEU\_KHO} \Big( (ctk_1.\text{MaPhieuKho} = ctk_2.\text{MaPhieuKho} \;\wedge\; ctk_1.\text{MaSP} = ctk_2.\text{MaSP}) \longrightarrow ctk_1 = ctk_2 \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `CHI_TIET_PHIEU_KHO` | $+$ | $-$ | $+$ (`MaPhieuKho`, `MaSP`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Khai báo Khóa chính phức hợp:
  ```sql
  ALTER TABLE CHI_TIET_PHIEU_KHO 
  ADD CONSTRAINT PK_ChiTietPhieuKho PRIMARY KEY (MaPhieuKho, MaSP);
  ```

---

##### 9. Ràng buộc duy nhất một dòng tồn kho cho mỗi cặp (Chi nhánh, Sản phẩm) (`RB-TUP-09`)
- **Nội dung:** Mỗi chi nhánh chỉ có tối đa một bản ghi quản lý số lượng tồn cho một sản phẩm xác định.
- **Bối cảnh:** `TON_KHO`
- **Biểu thức vị từ logic:**
  $$\forall tk_1, tk_2 \in \text{TON\_KHO} \Big( (tk_1.\text{MaCN} = tk_2.\text{MaCN} \;\wedge\; tk_1.\text{MaSP} = tk_2.\text{MaSP}) \longrightarrow tk_1 = tk_2 \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `TON_KHO` | $+$ | $-$ | $+$ (`MaCN`, `MaSP`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Khai báo Khóa chính phức hợp:
  ```sql
  ALTER TABLE TON_KHO 
  ADD CONSTRAINT PK_TonKho PRIMARY KEY (MaCN, MaSP);
  ```

---

##### 10. Ràng buộc chống đặt trùng ca PT của hội viên (`RB-TUP-10`)
- **Nội dung:** Trong cùng một ngày và cùng một ca tập, một hội viên chỉ được có tối đa một lịch hẹn PT chưa hủy (chống việc một hội viên spam đặt cùng lúc nhiều HLV khác nhau trong cùng 1 khung giờ).
- **Bối cảnh:** `LICH_HEN_PT`
- **Biểu thức vị từ logic:**
  $$\forall lh_1, lh_2 \in \text{LICH\_HEN\_PT} \Big( (lh_1.\text{MaHV} = lh_2.\text{MaHV} \;\wedge\; lh_1.\text{NgayTap} = lh_2.\text{NgayTap} \;\wedge\; lh_1.\text{MaCa} = lh_2.\text{MaCa} \;\wedge\; lh_1.\text{TrangThai} \neq \text{'DaHuy'} \;\wedge\; lh_2.\text{TrangThai} \neq \text{'DaHuy'}) \longrightarrow lh_1.\text{MaLich} = lh_2.\text{MaLich} \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_HEN_PT` | $+$ | $-$ | $+$ (`MaHV`, `NgayTap`, `MaCa`, `TrangThai`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  ```sql
  CREATE UNIQUE NONCLUSTERED INDEX UQ_HV_NoOverbooking 
  ON LICH_HEN_PT (MaHV, NgayTap, MaCa) 
  WHERE TrangThai <> 'DaHuy';
  ```

---

##### 11. Ràng buộc khung giờ các ca tập không chồng lấn (`RB-TUP-11`)
- **Nội dung:** Trong danh mục ca tập (`CA_DAY`), các khoảng thời gian $[\text{GioBatDau}, \text{GioKetThuc}]$ của các ca không được giao nhau.
- **Bối cảnh:** `CA_DAY`
- **Biểu thức vị từ logic:**
  $$\forall c_1, c_2 \in \text{CA\_DAY} \Big( c_1.\text{MaCa} \neq c_2.\text{MaCa} \longrightarrow (c_1.\text{GioKetThuc} \le c_2.\text{GioBatDau} \;\vee\; c_2.\text{GioKetThuc} \le c_1.\text{GioBatDau}) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `CA_DAY` | $+$ | $-$ | $+$ (`GioBatDau`, `GioKetThuc`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Cài đặt Trigger kiểm tra `trg_CheckOverlap_CaDay` trên bảng `CA_DAY`.

---

### B. 14 RÀNG BUỘC LIÊN QUAN HỆ (INTER-RELATIONAL CONSTRAINTS)

##### 12. Ràng buộc điều kiện xác thực mở cổng Check-in tự động (`RB-REL-01`)
- **Nội dung:** Hội viên chỉ được mở cổng check-in qua thiết bị quét mã khi thẻ ở trạng thái `DangHoatDong` VÀ hội viên sở hữu ít nhất một gói Trọn gói còn hạn sử dụng HOẶC gói PT tại chi nhánh đó còn số buổi khả dụng $> 0$.
- **Bối cảnh:** `LICH_SU_CHECKIN`, `THE_HOI_VIEN`, `DANG_KY_GOI`
- **Biểu thức vị từ logic:**
  $$\forall ci \in \text{LICH\_SU\_CHECKIN}, \exists thv \in \text{THE\_HOI\_VIEN} \Big( thv.\text{MaThe} = ci.\text{MaThe} \;\wedge\; thv.\text{TrangThai} = \text{'DangHoatDong'} \;\wedge\; \exists dk \in \text{DANG\_KY\_GOI} (dk.\text{MaHV} = thv.\text{MaHV} \;\wedge\; dk.\text{NgayHetHan} \ge \text{CAST}(ci.\text{ThoiGianVao AS DATE}) \;\wedge\; (dk.\text{LoaiGoi} = \text{'TronGoi'} \;\vee\; (dk.\text{LoaiGoi} = \text{'PT'} \;\wedge\; dk.\text{SoBuoiConLai} > 0 \;\wedge\; dk.\text{MaCN} = ci.\text{MaCN}))) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_SU_CHECKIN` | $+$ | $-$ | $-$ |
| `THE_HOI_VIEN` | $-$ | $-$ | $+$ (`TrangThai`) |
| `DANG_KY_GOI` | $-$ | $+$ | $+$ (`NgayHetHan`, `SoBuoiConLai`, `TrangThai`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Cài đặt trong Stored Procedure kiểm tra phân luồng cổng tự động `sp_KiemTraCheckIn` (tối ưu hóa dưới 50ms) kết hợp kiểm tra khóa ngoại logic.

---

##### 13. Ràng buộc điều kiện đặt lịch hẹn PT 1-1 (`RB-REL-02`)
- **Nội dung:** Hội viên chỉ được đặt lịch khi có gói PT tương ứng còn hiệu lực và số buổi PT còn lại lớn hơn số lịch hẹn của chính gói đó đang ở trạng thái `DaDat`.
- **Bối cảnh:** `LICH_HEN_PT`, `DANG_KY_GOI`
- **Biểu thức vị từ logic:**
  $$\forall lh \in \text{LICH\_HEN\_PT} \Big( lh.\text{TrangThai} = \text{'DaDat'} \longrightarrow \exists dk \in \text{DANG\_KY\_GOI} \big( dk.\text{MaDK} = lh.\text{MaDK} \;\wedge\; dk.\text{NgayHetHan} \ge lh.\text{NgayTap} \;\wedge\; dk.\text{SoBuoiConLai} \ge \text{COUNT}(\{lh' \in \text{LICH\_HEN\_PT} \mid lh'.\text{MaDK} = dk.\text{MaDK} \;\wedge\; lh'.\text{TrangThai} = \text{'DaDat'}\}) \big) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_HEN_PT` | $+$ | $-$ | $+$ (`MaDK`, `NgayTap`, `TrangThai`) |
| `DANG_KY_GOI` | $-$ | $+$ | $+$ (`NgayHetHan`, `SoBuoiConLai`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Xử lý kiểm tra số buổi khả dụng trong Stored Procedure `sp_DatLichHenPT` sử dụng mức cô lập giao dịch và khóa dòng `WITH (UPDLOCK, HOLDLOCK)`.

---

##### 14. Ràng buộc HLV PT phải đang công tác tại chi nhánh vào ngày tập (`RB-REL-03`)
- **Nội dung:** Huấn luyện viên chỉ được tiếp nhận lịch hẹn PT tại chi nhánh mà mình đang công tác hợp lệ vào đúng ngày diễn ra ca tập.
- **Bối cảnh:** `LICH_HEN_PT`, `LICH_SU_DIEU_CHUYEN`
- **Biểu thức vị từ logic:**
  $$\forall lh \in \text{LICH\_HEN\_PT} \Big( \exists dc \in \text{LICH\_SU\_DIEU\_CHUYEN} \big( dc.\text{MaNV} = lh.\text{MaHLV} \;\wedge\; dc.\text{MaCN} = lh.\text{MaCN} \;\wedge\; dc.\text{NgayBatDau} \le lh.\text{NgayTap} \;\wedge\; (dc.\text{NgayKetThuc} \text{ IS NULL} \;\vee\; dc.\text{NgayKetThuc} \ge lh.\text{NgayTap}) \big) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_HEN_PT` | $+$ | $-$ | $+$ (`MaHLV`, `MaCN`, `NgayTap`) |
| `LICH_SU_DIEU_CHUYEN` | $-$ | $+$ | $+$ (`MaNV`, `MaCN`, `NgayBatDau`, `NgayKetThuc`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Trigger `trg_Check_PT_ChiNhanh` trên `LICH_HEN_PT` và `LICH_SU_DIEU_CHUYEN`.

---

##### 15. Ràng buộc KTV Spa phải đang công tác tại chi nhánh vào ngày hẹn (`RB-REL-04`)
- **Nội dung:** Kỹ thuật viên Spa chỉ được tiếp nhận lịch hẹn Spa tại chi nhánh mà mình đang công tác hợp lệ vào đúng ngày hẹn dịch vụ.
- **Bối cảnh:** `LICH_HEN_SPA`, `LICH_SU_DIEU_CHUYEN`
- **Biểu thức vị từ logic:**
  $$\forall sh \in \text{LICH\_HEN\_SPA} \Big( \exists dc \in \text{LICH\_SU\_DIEU\_CHUYEN} \big( dc.\text{MaNV} = sh.\text{MaKTV} \;\wedge\; dc.\text{MaCN} = sh.\text{MaCN} \;\wedge\; dc.\text{NgayBatDau} \le sh.\text{NgayHen} \;\wedge\; (dc.\text{NgayKetThuc} \text{ IS NULL} \;\vee\; dc.\text{NgayKetThuc} \ge sh.\text{NgayHen}) \big) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_HEN_SPA` | $+$ | $-$ | $+$ (`MaKTV`, `MaCN`, `NgayHen`) |
| `LICH_SU_DIEU_CHUYEN` | $-$ | $+$ | $+$ (`MaNV`, `MaCN`, `NgayBatDau`, `NgayKetThuc`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Trigger `trg_Check_KTV_ChiNhanh` trên `LICH_HEN_SPA`.

---

##### 16. Ràng buộc liên kết hóa đơn vé Spa lẻ - Thanh toán trước và Chống dùng lại (`RB-REL-05`)
- **Nội dung:** Mỗi lịch hẹn Spa bắt buộc phải liên kết với một hóa đơn hợp lệ có dòng mua vé Spa lẻ đã thanh toán thuộc chính hội viên đó; tại một thời điểm mỗi hóa đơn vé Spa lẻ chỉ được dùng cho tối đa 1 lịch hẹn chưa hủy.
- **Bối cảnh:** `LICH_HEN_SPA`, `HOA_DON`, `CHI_TIET_HOA_DON`, `GOI_DICH_VU`
- **Biểu thức vị từ logic:**
  $$\forall sh \in \text{LICH\_HEN\_SPA} \Big( \exists hd \in \text{HOA\_DON}, \exists ct \in \text{CHI\_TIET\_HOA\_DON}, \exists gdv \in \text{GOI\_DICH\_VU} \big( hd.\text{MaHD} = sh.\text{MaHD} \;\wedge\; hd.\text{MaHV} = sh.\text{MaHV} \;\wedge\; ct.\text{MaHD} = hd.\text{MaHD} \;\wedge\; ct.\text{MaGoi} = gdv.\text{MaGoi} \;\wedge\; gdv.\text{LoaiGoi} = \text{'Spa'} \big) \;\wedge\; \forall sh_2 \in \text{LICH\_HEN\_SPA} \big( (sh_2.\text{MaHD} = sh.\text{MaHD} \;\wedge\; sh_2.\text{TrangThai} \neq \text{'DaHuy'} \;\wedge\; sh.\text{TrangThai} \neq \text{'DaHuy'}) \longrightarrow sh_2.\text{MaLichSpa} = sh.\text{MaLichSpa} \big) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `LICH_HEN_SPA` | $+$ | $-$ | $+$ (`MaHD`, `MaHV`, `TrangThai`) |
| `HOA_DON` | $-$ | $+$ | $+$ (`MaHD`, `MaHV`) |
| `CHI_TIET_HOA_DON` | $-$ | $+$ | $+$ (`MaHD`, `MaGoi`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Cài đặt trong Trigger `trg_Check_HoaDon_Spa` kết hợp Stored Procedure `sp_DatLichHenSpa`.

---

##### 17. Ràng buộc kiểm soát Tồn kho khả dụng khi lập hóa đơn bán lẻ (`RB-REL-06`)
- **Nội dung:** Khi lập hóa đơn có dòng bán sản phẩm tại một chi nhánh, số lượng sản phẩm bán ra không được vượt quá số lượng tồn kho thực tế của mặt hàng đó tại chi nhánh tương ứng.
- **Bối cảnh:** `HOA_DON`, `CHI_TIET_HOA_DON`, `TON_KHO`
- **Biểu thức vị từ logic:**
  $$\forall ct \in \text{CHI\_TIET\_HOA\_DON} \Big( ct.\text{MaSP} \neq \text{NULL} \longrightarrow \exists hd \in \text{HOA\_DON}, \exists tk \in \text{TON\_KHO} \big( hd.\text{MaHD} = ct.\text{MaHD} \;\wedge\; tk.\text{MaCN} = hd.\text{MaCN} \;\wedge\; tk.\text{MaSP} = ct.\text{MaSP} \;\wedge\; ct.\text{SoLuong} \le tk.\text{SoLuongTon} \big) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `CHI_TIET_HOA_DON` | $+$ | $-$ | $+$ (`SoLuong`, `MaSP`) |
| `HOA_DON` | $-$ | $-$ | $+$ (`MaCN`) |
| `TON_KHO` | $-$ | $+$ | $+$ (`SoLuongTon`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Cài đặt trong Trigger `trg_Check_TruTonKho` trên `CHI_TIET_HOA_DON` hoặc thực hiện kiểm soát qua Transaction ACID trong Stored Procedure bán hàng tại quầy `sp_LapHoaDonBanLe`.

---

##### 18. Ràng buộc điều kiện điểm tích lũy khi đổi quà Voucher Loyalty (`RB-REL-07`)
- **Nội dung:** Tài khoản Loyalty của hội viên phải có số điểm hiện tại lớn hơn hoặc bằng số điểm yêu cầu đổi (`DiemCanDoi`) của Voucher ưu đãi.
- **Bối cảnh:** `DOI_VOUCHER`, `TAI_KHOAN_LOYALTY`, `UU_DAI_VOUCHER`
- **Biểu thức vị từ logic:**
  $$\forall dv \in \text{DOI\_VOUCHER}, \exists tk \in \text{TAI\_KHOAN\_LOYALTY}, \exists ud \in \text{UU\_DAI\_VOUCHER} \Big( tk.\text{MaHV} = dv.\text{MaHV} \;\wedge\; ud.\text{MaUuDai} = dv.\text{MaUuDai} \longrightarrow tk.\text{DiemHienTai} \ge ud.\text{DiemCanDoi} \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `DOI_VOUCHER` | $+$ | $-$ | $-$ |
| `TAI_KHOAN_LOYALTY` | $-$ | $-$ | $+$ (`DiemHienTai`) |
| `UU_DAI_VOUCHER` | $-$ | $-$ | $+$ (`DiemCanDoi`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Xử lý kiểm tra và trừ điểm trong Transaction của Stored Procedure `sp_DoiVoucherLoyalty`.

---

##### 19. Ràng buộc áp dụng Voucher Loyalty trên hóa đơn (`RB-REL-08`)
- **Nội dung:** Voucher áp dụng trên hóa đơn phải thuộc về chính hội viên của hóa đơn đó, ngày lập hóa đơn phải nằm trong hạn sử dụng của voucher, và mỗi voucher chỉ được dùng tối đa một lần (không trùng lặp giữa các hóa đơn).
- **Bối cảnh:** `HOA_DON`, `DOI_VOUCHER`
- **Biểu thức vị từ logic:**
  $$\forall hd \in \text{HOA\_DON} \Big( hd.\text{MaVoucher} \neq \text{NULL} \longrightarrow \exists dv \in \text{DOI\_VOUCHER} \big( dv.\text{MaVoucher} = hd.\text{MaVoucher} \;\wedge\; dv.\text{MaHV} = hd.\text{MaHV} \;\wedge\; \text{CAST}(hd.\text{NgayLap AS DATE}) \le dv.\text{HanSuDung} \;\wedge\; \forall hd_2 \in \text{HOA\_DON} (hd_2.\text{MaVoucher} = hd.\text{MaVoucher} \rightarrow hd_2.\text{MaHD} = hd.\text{MaHD}) \big) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `HOA_DON` | $+$ | $-$ | $+$ (`MaHV`, `MaVoucher`, `NgayLap`) |
| `DOI_VOUCHER` | $-$ | $+$ | $+$ (`MaHV`, `HanSuDung`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Chống tái sử dụng voucher qua `Filtered Unique Index` trên `HOA_DON(MaVoucher) WHERE MaVoucher IS NOT NULL` kết hợp Trigger kiểm tra sở hữu hội viên và thời hạn voucher.

---

##### 20. Ràng buộc điều kiện ghi nhận InBody và Đánh giá sao PT (`RB-REL-09`)
- **Nội dung:** Chỉ buổi PT đã hoàn thành mới được gắn với kết quả đo InBody hoặc đánh giá; mỗi bản ghi InBody bắt buộc có `MaBuoiTap` và thuộc đúng hội viên của buổi đó.
- **Bối cảnh:** `CHI_SO_THE_HINH`, `DANH_GIA_PT`, `CHI_TIET_BUOI_TAP`, `LICH_HEN_PT`
- **Biểu thức vị từ logic:**
  $$\forall inb \in \text{CHI\_SO\_THE\_HINH}, \exists ctbt \in \text{CHI\_TIET\_BUOI\_TAP}, \exists lh \in \text{LICH\_HEN\_PT} \big( inb.\text{MaBuoiTap} = ctbt.\text{MaBuoiTap} \;\wedge\; ctbt.\text{MaLichHen} = lh.\text{MaLichHen} \;\wedge\; lh.\text{MaHV} = inb.\text{MaHV} \;\wedge\; lh.\text{TrangThai} = \text{'DaHoanThanh'} \big) \;\wedge\; (\forall dg \in \text{DANH\_GIA\_PT} (\exists ctbt' \in \text{CHI\_TIET\_BUOI\_TAP} (ctbt'.\text{MaBuoiTap} = dg.\text{MaBuoiTap})))$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `CHI_TIET_BUOI_TAP` | $+$ | $-$ | $-$ |
| `CHI_SO_THE_HINH` | $+$ | $-$ | $+$ (`MaBuoiTap`) |
| `DANH_GIA_PT` | $+$ | $-$ | $+$ (`MaBuoiTap`) |
| `LICH_HEN_PT` | $-$ | $-$ | $+$ (`TrangThai`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Khai báo `MaBuoiTap` là `NOT NULL` và tạo khóa ngoại tới `CHI_TIET_BUOI_TAP`; dùng trigger hoặc stored procedure để kiểm tra buổi đã hoàn thành và `MaHV` khớp với hội viên của buổi tập.

---

##### 21. Ràng buộc giảm trừ số buổi PT khi hoàn thành ca tập (`RB-REL-10`)
- **Nội dung:** Khi một buổi tập PT được xác nhận hoàn thành (chuyển trạng thái lịch hẹn sang `DaHoanThanh` và tạo chi tiết buổi tập), số buổi còn lại trong gói dịch vụ tương ứng (`DANG_KY_GOI.SoBuoiConLai`) tự động giảm đi 1 và không được phép âm.
- **Bối cảnh:** `CHI_TIET_BUOI_TAP`, `LICH_HEN_PT`, `DANG_KY_GOI`
- **Biểu thức vị từ logic:**
  $$\forall ct \in \text{CHI\_TIET\_BUOI\_TAP}, \exists lh \in \text{LICH\_HEN\_PT}, \exists dk \in \text{DANG\_KY\_GOI} \Big( lh.\text{MaLich} = ct.\text{MaLich} \;\wedge\; lh.\text{TrangThai} = \text{'DaHoanThanh'} \;\wedge\; dk.\text{MaDK} = lh.\text{MaDK} \;\wedge\; dk.\text{SoBuoiConLai} \ge 0 \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `CHI_TIET_BUOI_TAP` | $+$ | $-$ | $-$ |
| `LICH_HEN_PT` | $-$ | $-$ | $+$ (`TrangThai`) |
| `DANG_KY_GOI` | $-$ | $-$ | $+$ (`SoBuoiConLai`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Cài đặt qua Trigger `AFTER INSERT` trên `CHI_TIET_BUOI_TAP` tự động cập nhật giảm `SoBuoiConLai` của bảng `DANG_KY_GOI`, hoặc xử lý trong thủ tục nghiệp vụ `sp_XacNhanHoanThanhBuoiTap` có Transaction bảo đảm tính toàn vẹn.

---

##### 22. Ràng buộc phân loại hóa đơn mua Gói / Spa bắt buộc có Mã hội viên (`RB-REL-11`)
- **Nội dung:** Nếu hóa đơn có ít nhất một dòng chi tiết là Gói dịch vụ hoặc Vé Spa (`MaGoi IS NOT NULL`) thì bắt buộc `HOA_DON.MaHV IS NOT NULL`; chỉ hóa đơn bán lẻ sản phẩm mới cho phép khách vãng lai (`MaHV IS NULL`).
- **Bối cảnh:** `HOA_DON`, `CHI_TIET_HOA_DON`
- **Biểu thức vị từ logic:**
  $$\forall hd \in \text{HOA\_DON} \Big( \exists ct \in \text{CHI\_TIET\_HOA\_DON} (ct.\text{MaHD} = hd.\text{MaHD} \;\wedge\; ct.\text{MaGoi} \neq \text{NULL}) \longrightarrow hd.\text{MaHV} \neq \text{NULL} \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `HOA_DON` | $+$ | $-$ | $+$ (`MaHV`) |
| `CHI_TIET_HOA_DON` | $+$ | $-$ | $+$ (`MaGoi`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Trigger `trg_Check_HoaDon_HoiVien` trên `CHI_TIET_HOA_DON` và `HOA_DON`.

---

##### 23. Ràng buộc nhân viên lập hóa đơn tại quầy phải thuộc chi nhánh (`RB-REL-12`)
- **Nội dung:** Nhân sự lập hóa đơn tại quầy (`HOA_DON.MaNV`) phải đang có bản ghi điều chuyển công tác hợp lệ tại chính chi nhánh phát sinh hóa đơn (`HOA_DON.MaCN`) vào thời điểm lập `NgayLap`.
- **Bối cảnh:** `HOA_DON`, `LICH_SU_DIEU_CHUYEN`
- **Biểu thức vị từ logic:**
  $$\forall hd \in \text{HOA\_DON} \Big( (hd.\text{KenhBan} = \text{'TaiQuay'} \;\wedge\; hd.\text{MaNV} \neq \text{NULL}) \longrightarrow \exists dc \in \text{LICH\_SU\_DIEU\_CHUYEN} \big( dc.\text{MaNV} = hd.\text{MaNV} \;\wedge\; dc.\text{MaCN} = hd.\text{MaCN} \;\wedge\; dc.\text{NgayBatDau} \le \text{CAST}(hd.\text{NgayLap AS DATE}) \;\wedge\; (dc.\text{NgayKetThuc} \text{ IS NULL} \;\vee\; dc.\text{NgayKetThuc} \ge \text{CAST}(hd.\text{NgayLap AS DATE})) \big) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `HOA_DON` | $+$ | $-$ | $+$ (`MaNV`, `MaCN`, `NgayLap`, `KenhBan`) |
| `LICH_SU_DIEU_CHUYEN` | $-$ | $+$ | $+$ (`MaNV`, `MaCN`, `NgayBatDau`, `NgayKetThuc`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Trigger `trg_Check_NhanVien_LapHoaDon` trên `HOA_DON`.

---

##### 24. Ràng buộc nhân viên lập phiếu kho phải thuộc chi nhánh (`RB-REL-13`)
- **Nội dung:** Nhân viên bán hàng lập phiếu kho (`PHIEU_KHO.MaNV`) phải đang làm việc tại chi nhánh của phiếu kho (`PHIEU_KHO.MaCN`) vào ngày lập.
- **Bối cảnh:** `PHIEU_KHO`, `LICH_SU_DIEU_CHUYEN`
- **Biểu thức vị từ logic:**
  $$\forall pk \in \text{PHIEU\_KHO} \Big( \exists dc \in \text{LICH\_SU\_DIEU\_CHUYEN} \big( dc.\text{MaNV} = pk.\text{MaNV} \;\wedge\; dc.\text{MaCN} = pk.\text{MaCN} \;\wedge\; dc.\text{NgayBatDau} \le \text{CAST}(pk.\text{NgayLap AS DATE}) \;\wedge\; (dc.\text{NgayKetThuc} \text{ IS NULL} \;\vee\; dc.\text{NgayKetThuc} \ge \text{CAST}(pk.\text{NgayLap AS DATE})) \big) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `PHIEU_KHO` | $+$ | $-$ | $+$ (`MaNV`, `MaCN`, `NgayLap`) |
| `LICH_SU_DIEU_CHUYEN` | $-$ | $+$ | $+$ (`MaNV`, `MaCN`, `NgayBatDau`, `NgayKetThuc`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Trigger `trg_Check_NhanVien_PhieuKho` trên `PHIEU_KHO`.

---

##### 25. Ràng buộc tính hoa hồng PT theo chính sách tại cơ sở nơi buổi tập diễn ra (`RB-REL-14`)
- **Nội dung:** Mức hoa hồng ghi nhận cho mỗi buổi tập của PT phải được áp dụng theo chính sách hoa hồng có hiệu lực tại chi nhánh nơi buổi tập diễn ra vào đúng ngày dạy `NgayTap` (không căn cứ vào chi nhánh quản lý nhân sự tại thời điểm chốt sổ cuối tháng).
- **Bối cảnh:** `HOA_HONG_BUOI_TAP`, `LICH_HEN_PT`, `CHINH_SACH_HOA_HONG`
- **Biểu thức vị từ logic:**
  $$\forall hh \in \text{HOA\_HONG\_BUOI\_TAP}, \exists lh \in \text{LICH\_HEN\_PT}, \exists cs \in \text{CHINH\_SACH\_HOA\_HONG} \Big( lh.\text{MaLich} = hh.\text{MaLich} \;\wedge\; cs.\text{MaCN} = lh.\text{MaCN} \;\wedge\; cs.\text{NgayHieuLuc} \le lh.\text{NgayTap} \;\wedge\; (cs.\text{NgayHetHieuLuc} \text{ IS NULL} \;\vee\; cs.\text{NgayHetHieuLuc} \ge lh.\text{NgayTap}) \Big)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa |
| :--- | :---: | :---: | :--- |
| `HOA_HONG_BUOI_TAP` | $+$ | $-$ | $+$ (`MaLich`, `SoTienHoaHong`) |
| `LICH_HEN_PT` | $-$ | $-$ | $+$ (`MaCN`, `NgayTap`) |
| `CHINH_SACH_HOA_HONG` | $-$ | $+$ | $+$ (`MaCN`, `NgayHieuLuc`, `NgayHetHieuLuc`, `MucHoaHong`) |

- **Hướng xử lý mức vật lý (SQL Server):**
  Xử lý trong Stored Procedure tính toán hoa hồng `sp_TinhHoaHongBuoiTap`.

---

### 3.5. Bảng khóa ngoại liên phân hệ (Cross-Module Foreign Keys)
*Bảng danh mục các ràng buộc toàn vẹn tham chiếu vượt ranh giới giữa các phân hệ nghiệp vụ:*

| STT | Bảng nguồn (Chứa FK) | Cột khóa ngoại (FK) | Kiểu dữ liệu | Bảng đích (Chứa PK) | Cột khóa chính (PK) | Phân hệ nguồn | Phân hệ đích |
| :--: | :--- | :--- | :---: | :--- | :---: | :--- | :--- |
| **1** | `LICH_HEN_PT` | `MaDK` | `INT` | `DANG_KY_GOI` | `MaDK` | PT & Lịch tập | Hội viên & Gói |
| **2** | `LICH_HEN_SPA` | `MaCa` | `INT` | `CA_DAY` | `MaCa` | Spa & Dịch vụ | PT & Lịch tập |
| **3** | `HOI_VIEN` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Hội viên | Chi nhánh |
| **4** | `HOI_VIEN` | `MaNV` | `INT` | `NHAN_SU` | `MaNV` | Hội viên | Nhân sự |
| **5** | `THE_HOI_VIEN` | `MaCN_Goc` | `INT` | `CHI_NHANH` | `MaCN` | Hội viên | Chi nhánh |
| **6** | `LICH_SU_CHECKIN` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Check-in | Chi nhánh |
| **7** | `LICH_SU_CHECKIN` | `MaThietBi` | `INT` | `THIET_BI` | `MaThietBi` | Check-in | Chi nhánh / Thiết bị |
| **8** | `KY_THUAT_VIEN` | `MaKTV` | `INT` | `NHAN_SU` | `MaNV` | Spa (Chuyên biệt) | Nhân sự (Bảng cha) |
| **9** | `LICH_HEN_SPA` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Spa | Chi nhánh |
| **10** | `HUAN_LUYEN_VIEN` | `MaHLV` | `INT` | `NHAN_SU` | `MaNV` | PT (Chuyên biệt) | Nhân sự (Bảng cha) |
| **11** | `LICH_HEN_PT` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | PT & Lịch tập | Chi nhánh |
| **12** | `HOA_DON` | `MaHV` | `INT` | `HOI_VIEN` | `MaHV` | Hóa đơn | Hội viên |
| **13** | `HOA_DON` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Hóa đơn | Chi nhánh |
| **14** | `HOA_DON` | `MaNV` | `INT` | `NHAN_SU` | `MaNV` | Hóa đơn | Nhân sự |
| **15** | `CHI_TIET_HOA_DON` | `MaGoi` | `INT` | `GOI_DICH_VU` | `MaGoi` | Hóa đơn | Gói dịch vụ |
| **16** | `DANG_KY_GOI` | `MaHD` | `INT` | `HOA_DON` | `MaHD` | Gói dịch vụ | Hóa đơn |
| **17** | `TON_KHO` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Bán lẻ & Kho | Chi nhánh |
| **18** | `PHIEU_KHO` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Bán lẻ & Kho | Chi nhánh |
| **19** | `PHIEU_KHO` | `MaNV` | `INT` | `NHAN_SU` | `MaNV` | Bán lẻ & Kho | Nhân sự |
| **20** | `TAI_KHOAN_LOYALTY` | `MaHV` | `INT` | `HOI_VIEN` | `MaHV` | Loyalty | Hội viên |
| **21** | `CHI_TIEU_THANG_HOI_VIEN` | `MaHV` | `INT` | `HOI_VIEN` | `MaHV` | Loyalty (Phi chuẩn) | Hội viên |
| **22** | `KTV_CHUYEN_MON` | `MaChuyenMon` | `INT` | `CHUYEN_MON` | `MaChuyenMon` | Spa & Dịch vụ | PT & Lịch tập |

---

### 3.6. Ma trận truy vấn x Bảng dữ liệu (CRUD / Access Matrix)
*Ma trận ánh xạ giữa 8 kịch bản trọng điểm (KB1 đến KB8) cùng các chức năng chính với các bảng dữ liệu trong hệ thống (Ký hiệu: **C** = Create, **R** = Read, **U** = Update, **D** = Delete):*

| Mã KB / Chức năng | Tên tác vụ nghiệp vụ | Tần suất thực thi (Bảng giả định) | Thời gian mục tiêu | HOI_VIEN | THE_HV | DK_GOI | CHECKIN | THIET_BI | LICH_PT | CT_BUOI | INBODY | DANHGIA | HOA_DON | CT_HD | TON_KHO | LOYALTY | DIEU_CHUYEN | NHAN_SU |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **KB1** | Quét QR check-in vào cổng | 18.000 lượt/ngày (1,08-5,4/s) | < 50ms | | R | R | **C** | R | | | | | | | | | | |
| **KB2** | Đặt lịch PT chống Overbooking | ~1.540 lượt/ngày (đỉnh tối) | < 100ms | R | | R/U | | | **C** | | | | | | | | | R |
| **KB3** | Lập HĐ, trừ Voucher, tính Loyalty | 1.100 HĐ/ngày (~0,07 HĐ/s) | < 100ms | R | | C | | | | | | | **C** | **C** | U | **U** | | R |
| **KB4** | Điều chuyển PT & tính hoa hồng | 4-8 lượt điều chuyển; chốt tháng | < 2s | | | | | | | R | | | | | | | **C/U/R** | R |
| **KB5** | Báo cáo tỷ lệ lấp đầy & doanh thu | 24 lần đóng ca + 40-60 ad-hoc | < 200ms | | | | **R** | | | | | | **R** | R | | | | |
| **KB6** | PT xem lịch dạy & xác nhận ca | 1.150 tra cứu + 1.540 xác nhận | < 100ms | R | | U | | | R/U | **C** | **C** | | | | | | | R |
| **KB7** | HV xem lịch sử, chấm sao PT | 7.200 - 14.400 tra cứu; 620 sao | < 150ms | R | | R | **R** | | R | R | R | **C** | | | | R | | R |
| **KB8** | Báo cáo doanh thu chuỗi 6 tháng | 1 lần/ngày + 5-10 lượt đầu tháng | < 1s | | | R | | | | | | | | **R** | **R** | | | | |
| **CN06** | Đặt / hủy lịch hẹn Spa | 180-240 lịch/ngày; 20-24 hủy | < 100ms | R | | R | | | | | | | R | | | | | R |
| **CN11** | Bán lẻ F&B và trừ tồn kho quầy | 600-750 HĐ/ngày; 1.000 tra kho | < 100ms | R | | | | | | | | | **C** | **C** | **R/U** | U | | R |

---

## 4. Thiết kế cơ sở dữ liệu

### 4.1. Bảng từ điển dữ liệu (Data Dictionary / Schema Tables)
[Bảng cấu trúc chi tiết các cột của hệ thống CSDL SQL Server...]

### 4.2. Danh mục các thuộc tính suy diễn (Derived Attributes)
| STT | Thuộc tính suy diễn | Thuộc về thực thể | Kiểu dữ liệu | Công thức / Thuật toán tính toán | Cơ chế duy trì & Cập nhật dữ liệu |
| :--: | :--- | :--- | :--- | :--- | :--- |
| 1 | `ThanhTien` | `CHI_TIET_HOA_DON` | `DECIMAL(18,2)` | `SoLuong * DonGia` | **Computed Column** trong SQL Server |
| 2 | `TongThanhToan` | `HOA_DON` | `DECIMAL(18,2)` | $\sum(\text{ThanhTien}) - \text{GiamVoucher} - \text{GiamDiem}$ | Cập nhật tự động qua **Trigger** sau khi sửa dòng chi tiết |
| 3 | `SoBuoiConLai` | `DANG_KY_GOI` | `INT` | `SoBuoiTong - COUNT(BuoiTapThanhCong)` | Giảm 1 qua **Transaction/Stored Proc** khi hoàn thành tập |
| 4 | `DiemHienTai` | `TAI_KHOAN_LOYALTY`| `INT` | $\sum(\text{DiemCong}) - \sum(\text{DiemTruDoiVoucher})$ | Cập nhật qua **Trigger** trên bảng `LICH_SU_TICH_DIEM` |
| 5 | `TongChiTieu12Thang`| `TAI_KHOAN_LOYALTY`| `DECIMAL(18,2)` | $\sum(\text{TongThanhToan})$ các HĐ thành công trong 365 ngày qua | Cập nhật qua **Job chạy định kỳ hàng đêm** hoặc View |
| 6 | `TenHang` | `HOI_VIEN` | `VARCHAR(20)` | Dựa trên khoảng giá trị của `TongChiTieu12Thang` | Cập nhật qua **Job định kỳ ngày 1 hàng tháng** |
| 7 | `TyLeLapDay` | `CHI_NHANH` | `DECIMAL(5,2)` | $(\text{KhachDangTap} / 600) \times 100\%$ | Tính toán theo thời gian thực qua **View/In-Memory Cache** |

---

## 5. Thiết kế biểu diễn vật lý (Tối ưu hóa và Thực nghiệm)

### 5.0. Môi trường thực nghiệm và Kích thước dữ liệu giả lập
- **Hệ quản trị CSDL:** Microsoft SQL Server 2022 (Developer Edition)
- **Cấu hình phần cứng thử nghiệm:** CPU Intel Core i7 / AMD Ryzen 7, 16GB RAM, NVMe SSD.
- **Kích thước dữ liệu mô phỏng:** 12 Chi nhánh, 36.000 Hội viên, ~1.600.000 dòng Check-in, ~600.000 dòng Lịch PT, ~800.000 Hóa đơn và ~1.300.000 dòng Chi tiết Hóa đơn.
- **Công cụ đo lường:** `SET STATISTICS IO ON;`, `SET STATISTICS TIME ON;`, Graphical Execution Plan.

---

### 5.1. Phân hệ Hội viên & Khách hàng *(Thực hiện: Huy)*

#### 5.1.1. Kịch bản KB1: Check-in bằng mã QR giờ cao điểm
##### a) Đặt vấn đề và Phân tích tải truy vấn (Kèm bảng tần suất chi tiết)
- **Tình huống:** Vào các khung giờ cao điểm (17:30 - 19:30), hàng trăm hội viên đồng loạt quét mã QR tại các cửa kiểm soát của 12 chi nhánh. Hệ thống cần xác thực nhanh quyền vào cửa dưới 50ms.
- **Bảng phân tích tần suất chi tiết (Mục 8.2 KB1 Đặc tả):**
| Chỉ số đo lường | Công thức tính toán | Giá trị |
| :--- | :--- | :---: |
| Số lượt check-in mỗi ngày (toàn hệ thống) | $36.000\text{ hội viên} \times 3,5\text{ buổi/tuần} / 7$ | **18.000** lượt/ngày |
| Số lượt check-in mỗi ngày (mỗi chi nhánh) | $18.000 / 12\text{ chi nhánh}$ | **1.500** lượt/ngày |
| Số lượt trong khung cao điểm 17h - 20h | $18.000 \times 65\%$ | **11.700** lượt (3 giờ) |
| Số lượt mỗi giờ trong khung cao điểm | $11.700 / 3\text{ giờ}$ | **3.900** lượt/giờ |
| Số lượt mỗi giờ cao điểm tại 1 chi nhánh | $3.900 / 12\text{ chi nhánh}$ | **325** lượt/giờ |
| Số lượt mỗi giây (trung bình cao điểm) | $11.700 / 10.800\text{ giây}$ | **~1,08** lượt/giây |
| Số lượt mỗi giây (đỉnh dồn - Burst load) | $1,08 \times \text{hệ số đỉnh (3 - 5)}$ | **3 đến 5,4** lượt/giây |

- **Câu truy vấn SQL ban đầu:**
```sql
SELECT t.MaThe, t.TrangThai, t.LoaiThe, t.MaCN_Goc, t.NgayHetHan, h.HoTen
FROM THE_HOI_VIEN t
JOIN HOI_VIEN h ON t.MaHV = h.MaHV
WHERE t.MaQR = @InputQRCode
  AND t.TrangThai = 'DangHoatDong'
  AND t.NgayHetHan >= SYSUTCDATETIME();
```
##### b) Phân tích Execution Plan & Xác định điểm nghẽn
Ghi nhận thao tác `Clustered Index Scan` trên bảng `THE_HOI_VIEN` khi không có chỉ mục cho `MaQR`, dẫn đến đọc hàng nghìn trang dữ liệu (Logical Reads cao).
##### c) Đề xuất giải pháp tối ưu
Tạo **Covering Index** duy nhất trên cột `MaQR` kèm các cột `INCLUDE` (`TrangThai`, `LoaiThe`, `MaCN_Goc`, `NgayHetHan`, `MaHV`) để chuyển hoàn toàn thành `Index Seek`.
##### d) Thực nghiệm đối chứng và Đánh giá kết quả
*(Bảng đo lường Logical Reads, CPU Time và Elapsed Time trước vs sau khi tối ưu)*

---

#### 5.1.2. Kịch bản KB2: Hội viên đặt lịch tập 1-1 với PT & Xử lý Overbooking
##### a) Đặt vấn đề và Phân tích tải truy vấn (Kèm bảng tần suất chi tiết)
- **Tình huống:** Nhiều hội viên cùng đặt lịch với một PT trong cùng một ca tập. Nếu không có cơ chế khóa và chỉ mục chống trùng lịch, hệ thống bị Overbooking.
- **Bảng phân tích tần suất chi tiết (Mục 8.2 KB2 Đặc tả):**
| Chỉ số đo lường | Công thức tính toán | Giá trị |
| :--- | :--- | :---: |
| Tổng số ca PT toàn hệ thống mỗi ngày | $4.320\text{ HV có PT} \times 2,5\text{ buổi/tuần} / 7$ | **~1.540** ca/ngày |
| Số ca PT mỗi chi nhánh mỗi ngày | $1.540 / 12\text{ chi nhánh}$ | **~128** ca/ngày |
| Số lượt hủy lịch hẹn PT mỗi ngày | $1.540 \times 10\%$ | **~150** lượt/ngày |
##### b) Phân tích Execution Plan & Xác định điểm nghẽn
Chưa thu Actual Execution Plan trên bộ dữ liệu lớn. Kiểm tra trống bằng SELECT riêng lẻ không bảo đảm chống trùng khi có nhiều yêu cầu; phải kiểm tra kết quả đồng thời và trạng thái cuối. Các tần suất ở bảng trên là giả định tải, không phải số đo thực nghiệm.
##### c) Đề xuất giải pháp tối ưu
Giữ hai unique filtered index theo `(MaHLV,NgayTap,MaCa)` và `(MaHV,NgayTap,MaCa)`, lọc `TrangThai <> N'DaHuy'`, ở cả A/B để bảo đảm toàn vẹn. Thủ tục đặt khóa dòng `DANG_KY_GOI` bằng `UPDLOCK,HOLDLOCK`, đếm toàn bộ lịch `DaDat` của đăng ký rồi mới thêm lịch. Đặt/hủy không trừ buổi. Phương án B thêm index đếm giữ chỗ theo `MaDK`; chưa kết luận hiệu quả trước khi đo. Xem [script A/B](../../sql/02-index/task7-pt-ab.sql) và [quy trình đo/khôi phục](../../sql/06-benchmark/huong-dan-task7-ab-pt.md).
##### d) Thực nghiệm đối chứng và Đánh giá kết quả
Ngày 14/11/2026 đã thử hai phiên tranh cùng PT/ngày/ca và hai ca tranh buổi khả dụng cuối của một đăng ký trên SQL Server 2022 Express 16.0.1220.3, compatibility 160, CSDL GUID cô lập từ Final.sql. DMV ghi nhận hai phiên chờ khóa; mỗi phép có đúng một thành công và một từ chối, chỉ một lịch được giữ, số buổi không giảm. Chưa thử 50 luồng hoặc đo latency/logical reads. [Log Task 7](../../sql/06-benchmark/ket-qua-task7-pt.txt) chứa đầu ra, DMV và các mốc UTC; đây chưa phải kết quả trên seed chung.

---

#### 5.1.3. Kịch bản KB7: Tra cứu lịch sử tập luyện và Đánh giá huấn luyện viên
##### a) Đặt vấn đề và Phân tích tải truy vấn (Kèm bảng tần suất chi tiết)
- **Bảng phân tích tần suất chi tiết (Mục 8.2 KB7 Đặc tả):**
| Chỉ số đo lường | Công thức tính toán | Giá trị |
| :--- | :--- | :---: |
| Số lượt hội viên tra cứu lịch sử mỗi ngày | $7.200\text{ hội viên mở app} \times (1 - 2)\text{ lượt}$ | **7.200 - 14.400** lượt/ngày |
| Số lượt đánh giá PT sau buổi tập mỗi ngày | $1.540\text{ ca hoàn thành} \times 40\%$ | **~620** đánh giá/ngày |
##### b) Phân tích Execution Plan & Xác định điểm nghẽn
Phép nối nhiều bảng lớn (`LICH_HEN_PT`, `CHI_TIET_BUOI_TAP`, `DANH_GIA_PT`) gây `Hash Match` và `Sort` tốn bộ nhớ.
##### c) Đề xuất giải pháp tối ưu
Tạo Composite Index sắp xếp theo ngày giảm dần (`NgayTap DESC`).
##### d) Thực nghiệm đối chứng và Đánh giá kết quả

---

### 5.2. Phân hệ Huấn luyện viên & Vận hành phòng tập *(Thực hiện: Vỹ)*

#### 5.2.1. Kịch bản KB6: Huấn luyện viên xem lịch dạy trong ngày và Cập nhật chỉ số InBody

**Bản đề xuất cập nhật phần Vỹ theo Task 7, ngày 14/11/2026.** Nội dung dưới đây phản ánh SQL và kiểm thử cô lập đã thực hiện; chưa được Vỹ/Huy xác nhận hoặc đưa vào báo cáo chính. [Bàn giao đầy đủ](../../sql/04-procedure-function/huong-dan-task7-pt.md) có danh sách file, thứ tự cài, tham số, quyền gọi và giới hạn.

| Phần triển khai | Hành vi và bằng chứng |
| :--- | :--- |
| Hoàn thành/tiến độ buổi | `sp_HoanThanhBuoiPT` khóa MaDK trước lịch, kiểm đúng PT và `DaDat`; đổi lịch, tạo chi tiết, trừ 1 và ghi hoa hồng cùng transaction. Khi còn 0 buổi, đăng ký sang `HetHan`. `sp_CapNhatTienDoBuoiPT` chỉ sửa nội dung/ghi chú, không trừ thêm buổi. |
| Hoa hồng | Lấy đúng một dòng giá lúc bán trước voucher và chính sách hợp lệ theo chi nhánh/ngày tập. Phân bổ 10% bằng `C(k)-C(k-1)` làm tròn lũy kế; thử đủ 12 buổi gói 1 triệu được tổng 100.000đ. Không tính lại khoản lịch sử theo giá hiện tại. |
| InBody/đánh giá | `sp_LuuInBody` thêm/sửa đúng mã đo, PT/HV/buổi hoàn thành, tính BMI; bổ sung không trừ buổi/ghi hoa hồng. `sp_GuiDanhGiaPT` đúng hội viên và buổi, sao 1–5, tối đa một lần. |
| Truy vấn/mục tiêu | Lịch dạy theo PT/ngày; CN08/09 tính tháng và KPI d−89..d, chưa có đánh giá trả NULL; CN10 theo review Huy 15/11 giữ đăng ký hợp lệ còn buổi khả dụng, cùng đăng ký/hội viên có lịch `DaDat` với PT từ ngày xem hoặc đã `HoanThanh` với PT; CN20 tạo/sửa/xem mục tiêu của mình, đối chiếu InBody gần nhất. |
| Quyền/ràng buộc | `pt_api` lấy danh tính từ SID database user đã ánh xạ, 3 role giới hạn hội viên/PT/chi nhánh. Không cấp gọi trực tiếp SP dbo hoặc đọc/ghi bảng cho các role này. CHECK trạng thái HLV và 6 trigger bổ sung bảo vệ lịch sử, buổi, InBody/đánh giá, HLV nghỉ và ca dạy. |

Theo báo cáo/BR-PT07 ngày 13/11, đã bỏ quản lý chuyên môn/chứng chỉ PT dù Word còn giao phần này. `Final.sql` sau merge Task 6 đã bỏ `HLV_CHUYEN_MON`, chuyển `CHUYEN_MON` sang phần Spa của Huy. Task 7 không tự xóa bảng nếu CSDL cũ còn giữ. Với CN10, review Huy do người dùng chuyển ngày 15/11 yêu cầu tính cả học viên đã hoàn thành buổi với PT trong cùng đăng ký, chưa đặt lịch tiếp nhưng còn hiệu lực/còn buổi khả dụng; chỉ có lịch hủy không đủ điều kiện. Các đường sửa công tác/chính sách/giá nguồn/quyền lợi dùng chung còn cần ghép với Mỹ/Quyên/Huy.

Rà sau merge `455e59b`: hoàn thành buổi không buộc chi nhánh hóa đơn trùng chi nhánh tập, vì gia hạn PT giữ quyền tại chi nhánh cũ trong khi hóa đơn online thuộc chi nhánh hồ sơ. Nguồn giá vẫn đúng hội viên/hóa đơn/gói; lịch, công tác, chính sách và khoản hoa hồng vẫn đúng chi nhánh buổi. Mã lỗi riêng Task 7 Vỹ đổi từ `57xxx` sang `58xxx` để tránh trùng Task 6 của Mỹ/Quyên; không đổi tên/tham số SP hoặc mã lỗi của hai bạn.

##### a) Đặt vấn đề và Phân tích tải truy vấn (Kèm bảng tần suất chi tiết)
- **Bảng phân tích tần suất chi tiết (Mục 8.2 KB6 Đặc tả):**
| Chỉ số đo lường | Công thức tính toán | Giá trị |
| :--- | :--- | :---: |
| Số lượt PT xem lịch dạy trên app | $384\text{ PT} \times 3\text{ lượt/ngày}$ | **~1.150** lượt/ngày |
| Số lượt xác nhận hoàn thành buổi tập | Bằng tổng số ca PT thành công | **~1.540** lượt/ngày |
| Số lượt đo và nhập InBody mỗi ngày | $4.320\text{ HV} / 7\text{ ngày}$ | **~617** lượt/ngày |
##### b) Phân tích Execution Plan & Xác định điểm nghẽn
Chưa thu Actual Execution Plan nên chưa xác nhận có `Key Lookup` hoặc điểm nghẽn trên InBody. Bảng tần suất là giả định thiết kế; phép thử dữ liệu nhỏ chỉ kiểm tra tính đúng và quyền truy cập.
##### c) Đề xuất giải pháp tối ưu
Chuẩn bị index B trên `(MaHLV,NgayTap,MaCa,MaLichHen)` kèm các cột lịch cần trả; đo riêng SELECT xem lịch, giữ cùng dữ liệu/tham số và đối soát trước đo. Không đặt bộ lọc “hôm nay” phụ thuộc đồng hồ trong filtered index. Chưa chọn index tối ưu InBody hoặc kết luận B nhanh hơn.
##### d) Thực nghiệm đối chứng và Đánh giá kết quả

Bộ [test-task7-pt.ps1](../../scripts/test-task7-pt.ps1) chạy lại ngày 15/11/2026 đạt 74/74 bước kiểm tra trên CSDL GUID riêng sau sửa CN10, trong đó có ba bước gọi [17 assertion truy vấn](../../scripts/test-task7-truy-van-pt.sql), [8 assertion thanh toán/PT](../../scripts/test-task7-tich-hop-pt.sql) và [9 assertion Spa](../../scripts/test-task7-tuong-thich-spa.sql). Ba ca Huy nêu đạt đúng Bình hiện, Chi hiện, Dũng không hiện; kiểm tra thêm không lan quan hệ sang đăng ký khác hoặc sai PT/hội viên, đăng ký hủy/hết khả dụng. Có ca thành công/từ chối, rollback do lỗi ghi hoa hồng, gọi lại hoàn thành/đánh giá, sửa InBody, quyền SQL ít quyền, đồng thời hoàn thành cùng lịch, đối soát A/B nhỏ và cài lại bằng SQLCMD. Các luồng gia hạn online khác chi nhánh, giá trước voucher/không theo giá danh mục mới, nhiều đơn vị tạo đăng ký độc lập và ca Spa có MaChuyenMon vẫn đạt. Bộ Task 6 nguyên nguồn có kết quả 51/51 ngày 14/11, không chạy lại riêng trong lượt sửa truy vấn này. [Log Task 7](../../sql/06-benchmark/ket-qua-task7-pt.txt), [log hồi quy](../../sql/06-benchmark/ket-qua-task7-hoi-quy-task6-pt.txt). Đã xóa CSDL thử Task 7; chưa nạp seed chung, đo hiệu năng hoặc thu Actual Execution Plan.

##### Nhật ký AI — Task 7 phần Vỹ

Ngày sử dụng: 14/11/2026. Công cụ: Codex trong workspace FitLife Hub. Đây là bản ghi do AI chuẩn bị từ phiên làm việc, chưa phải đánh giá hoặc xác nhận của Vỹ.

| Tác vụ / Mục đích | Prompt Input | Output | Đánh giá và Điều chỉnh |
| :--- | :--- | :--- | :--- |
| Thực hiện Task 7 phần PT/Lịch tập/InBody, chuẩn bị SQL và kiểm thử. | “Đọc file này mà làm task 7 phần của tôi là Vỹ. nhớ liệt kê những phần bạn làm.” Tệp được chỉ định: `Task mức vật lí.docx` tại thư mục cha. | Bộ cài SQLCMD; SP hoàn thành/tiến độ, InBody, đánh giá, truy vấn và mục tiêu; quyền, trigger, index A/B, bộ thử và [bàn giao](../../sql/04-procedure-function/huong-dan-task7-pt.md). | AI đối chiếu báo cáo với DDL và Word, không triển khai chứng chỉ PT đã bị bỏ. Sửa đóng đăng ký khi hết buổi và guard transaction A/B. Sửa kỳ vọng bộ thử khi FK547 chạy trước AFTER trigger. Kết quả thực: 70 kiểm tra Task 7, 10 assertion truy vấn và 51 kiểm tra Task 6 đạt trên SQL Server 2022 cô lập; có log dẫn ở trên. Chưa có đánh giá cá nhân của Vỹ, review Huy hoặc kết quả seed chung; không ghi thành đóng góp tự làm/xác nhận của thành viên. |
| Rà tương thích Task 7 Vỹ sau merge Task 6 của các thành viên. | “nhánh main vừa có chút thay đổi khi được merge thêm task 6 từ những phần của người khác. bạn kiểm tra task 7 của tôi là Vỹ và điều chỉnh lại nếu có” | Sửa điều kiện chi nhánh hóa đơn khi hoàn thành PT; chuyển mã lỗi riêng sang 58xxx; bổ sung hai bộ thử tích hợp, cập nhật hướng dẫn và log thật. | AI đối chiếu merge `b26eba8..455e59b`, báo cáo và quy ước gia hạn của Huy. Bản trước vẫn đạt 70 ca cũ nhưng thiếu luồng gia hạn khác chi nhánh. Bản sửa đạt 74 bước, với 8 assertion thanh toán/PT và 9 assertion Spa mới. Chưa có review/xác nhận của Vỹ/Huy hoặc kết quả seed chung. Điểm gọi dùng mã lỗi cũ cần cập nhật ánh xạ. |
| Sửa CN10 theo review Huy được chuyển ngày 15/11/2026. | Người dùng chuyển review giữ gói PT còn hiệu lực/còn khả dụng, cùng đăng ký có lịch sắp tới hoặc đã hoàn thành với PT; yêu cầu kiểm Bình hiện, Chi hiện, Dũng không hiện, rồi “hãy check lại”. | Sửa `sp_XemHocVienPT`, bổ sung bộ truy vấn 17 assertion và log kỳ vọng/thực tế ba ca; cập nhật hướng dẫn hiện hành. | AI đối chiếu điều kiện cũ chỉ nhận DaDat, thêm nhánh HoanThanh cùng MaDK/MaHV/PT; giữ công thức khả dụng và điều kiện hiệu lực. Cả ba ca đạt; 74 bước Task 7 đạt trên SQL Server 2022 cô lập. Lượt thử đầu dừng do fixture dùng Nữ trong khi CHECK hội viên nhận Nu; đã sửa dữ liệu thử đúng schema. Chưa có xác nhận lại của Huy cho bản sửa hoặc kết quả trên CSDL chung. |
| Sửa dữ liệu voucher để tương thích schema mới của Quyên. | “mở scripts/test-task7-tich-hop-pt.sql dòng 63. Ở lệnh INSERT dbo.DOI_VOUCHER, thêm GiaTriGiam vào cuối danh sách cột và thêm 100000 vào cuối VALUES. main đã bắt buộc cột này, còn voucher trong ca thử giảm 100.000đ. Sửa xong chạy lại scripts/test-task7-pt.ps1 để kiểm tra.” | Thêm đúng cột/giá trị vào fixture và chạy lại bộ thử trong bản sao với hai phụ thuộc mới từ origin/main 83f6b90; lưu log nguồn thử. | 74/74 bước đạt trên CSDL GUID riêng, gồm ca voucher và CN10. Schema/helper local còn cũ nên đã ghép nguồn main trong bản sao, không sửa SQL của Quyên hoặc ghi đè các thay đổi CN10. Chưa phải kết quả trên seed chung hoặc khẳng định chạy trực tiếp với schema local cũ thành công. |

---

#### 5.2.2. Kịch bản KB4: Điều chuyển nhân sự/PT giữa các chi nhánh và Tính toán hoa hồng
##### a) Đặt vấn đề và Phân tích tải truy vấn (Kèm bảng tần suất chi tiết)
- **Bảng phân tích tần suất chi tiết (Mục 8.2 KB4 Đặc tả):**
| Chỉ số đo lường | Công thức tính toán | Giá trị |
| :--- | :--- | :---: |
| Số lượt điều chuyển PT giữa các chi nhánh | $384\text{ PT} \times (1\% - 2\%)$ | **4 - 8** lượt/tháng |
| Số ca dạy cần đối chiếu tính hoa hồng cuối tháng | $1.540\text{ ca/ngày} \times 30\text{ ngày}$ | **~46.200** ca/tháng |
##### b) Phân tích Execution Plan & Xác định điểm nghẽn
Phép nối theo khoảng thời gian (`NgayTap BETWEEN NgayHieuLuc AND NgayKetThuc`) giữa bảng ca dạy lớn và bảng điều chuyển gây chi phí CPU cao.
##### c) Đề xuất giải pháp tối ưu
Áp dụng mô hình SCD Type 2 có đánh chỉ mục trên `(MaNV, NgayHieuLuc, NgayKetThuc)` kết hợp Stored Procedure tính toán định kỳ.
##### d) Thực nghiệm đối chứng và Đánh giá kết quả

---

### 5.3. Phân hệ Lễ tân & Bán lẻ *(Thực hiện: Quyên)*

#### 5.3.1. Kịch bản KB3: Thanh toán gói tập, Áp dụng Voucher và Nâng hạng Loyalty
##### a) Đặt vấn đề và Phân tích tải truy vấn (Kèm bảng tần suất chi tiết)
- **Bảng phân tích tần suất chi tiết (Mục 8.2 KB3 Đặc tả):**
| Chỉ số đo lường | Công thức tính toán | Giá trị |
| :--- | :--- | :---: |
| Tổng số hóa đơn phát sinh mỗi ngày | HĐ gói + HĐ PT + HĐ bán lẻ + HĐ Spa | **980 - 1.240** (TB: 1.100) HĐ/ngày |
| Số hóa đơn giờ cao điểm 17h - 20h | $1.100 \times 65\%$ | **~715** HĐ (3 giờ) |
| Tần suất hóa đơn giờ cao điểm | $715 / 10.800\text{ giây}$ | **~0,07** HĐ/giây |
| Số lần kích hoạt xét duyệt điểm và hạng | Mỗi hóa đơn có hội viên kích hoạt 1 lần | **~990 - 1.045** lần/ngày |
##### b) Phân tích Execution Plan & Xác định điểm nghẽn
Truy vấn tính lại tổng tiền 12 tháng của hội viên ngay trong giao dịch in hóa đơn làm khóa hàng lan truyền và gây trễ quầy thanh toán (Bài toán 4).
##### c) Đề xuất giải pháp tối ưu
Tách bảng `TAI_KHOAN_LOYALTY` lưu sẵn `TongChiTieu12Thang` và `DiemHienTai`, cập nhật điểm tức thời qua Trigger gọn nhẹ và chuyển việc xét duyệt hạ hạng sang Job chạy đêm.
##### d) Thực nghiệm đối chứng và Đánh giá kết quả

---

### 5.4. Phân hệ Quản lý Chi nhánh & Ban Giám đốc *(Thực hiện: Mỹ)*

#### 5.4.1. Kịch bản KB5: Giám sát tỷ lệ lấp đầy phòng tập và Doanh thu theo thời gian thực
##### a) Đặt vấn đề và Phân tích tải truy vấn (Kèm bảng tần suất chi tiết)
- **Bảng phân tích tần suất chi tiết (Mục 8.2 KB5 Đặc tả):**
| Chỉ số đo lường | Công thức tính toán | Giá trị |
| :--- | :--- | :---: |
| Báo cáo đóng ca và doanh thu chi nhánh | 2 lần/ngày $\times$ 12 chi nhánh | **24** lượt/ngày |
| Báo cáo tức thời (Ad-hoc) từ cấp quản lý | Theo dõi doanh thu & occupancy real-time | **40 - 60** lượt/ngày toàn chuỗi |
| Số dòng log check-in cần quét mỗi tháng | $18.000\text{ lượt/ngày} \times 30\text{ ngày}$ | **~540.000** dòng/tháng |
| Tỷ lệ lấp đầy cao điểm tại 1 chi nhánh | $325\text{ khách/giờ} \times 1,5\text{h} / 600\text{ chỗ}$ | **~80%** sức chứa |
##### b) Phân tích Execution Plan & Xác định điểm nghẽn
Bảng log check-in tăng 540.000 dòng/tháng gây `Table Scan` nặng khi đếm số khách đang tập trong ngày (Bài toán 3).
##### c) Đề xuất giải pháp tối ưu
Tạo **Filtered Index** chỉ trên các lượt check-in hôm nay chưa rời đi kết hợp View tổng hợp.
##### d) Thực nghiệm đối chứng và Đánh giá kết quả

---

#### 5.4.2. Kịch bản KB8: Báo cáo phân tích so sánh hiệu quả kinh doanh 12 chi nhánh qua 6 tháng
##### a) Đặt vấn đề và Phân tích tải truy vấn (Kèm bảng tần suất chi tiết)
- **Bảng phân tích tần suất chi tiết (Mục 8.2 KB8 Đặc tả):**
| Chỉ số đo lường | Công thức tính toán | Giá trị |
| :--- | :--- | :---: |
| Báo cáo tổng hợp vận hành toàn chuỗi | Chạy tự động hàng ngày lúc 00:00 | **1** lượt/ngày |
| Báo cáo tài chính, KPI và hoa hồng đầu tháng | Chạy ngày đầu tiên của tháng | **5 - 10** báo cáo nặng |
| Số dòng hóa đơn cần quét trong 6 tháng | $1.100\text{ HĐ/ngày} \times 180\text{ ngày}$ | **~198.000** hóa đơn |
##### b) Phân tích Execution Plan & Xác định điểm nghẽn
Quét toàn bộ bảng hóa đơn và chi tiết hóa đơn khổng lồ, gây tràn `tempdb` khi `Hash Match` và `Sort`.
##### c) Đề xuất giải pháp tối ưu
Áp dụng **Table Partitioning** theo tháng trên cột `NgayLap` của bảng `HOA_DON` kết hợp **Clustered Columnstore Index** phục vụ phân tích OLAP.
##### d) Thực nghiệm đối chứng và Đánh giá kết quả

---

## 6. Thiết kế Website

### 6.1. Phân hệ Khách hàng / Hội viên (Portal / Mobile Web)
- Giao diện thẻ tập QR Dynamic, màn hình Đặt lịch PT 1-1 chống Overbooking, biểu đồ InBody và màn hình đổi điểm lấy voucher.

### 6.2. Phân hệ Nhân viên & Huấn luyện viên
- Giao diện Lễ tân quét QR check-in cổng kiểm soát, màn hình POS Bán lẻ trừ tồn kho tức thời, Portal Huấn luyện viên xem ca dạy và nhập kết quả InBody.

#### Task 08 — Phần Vỹ: luồng và API bàn giao Mỹ

Nội dung AI hỗ trợ phần Vỹ, cập nhật ngày 23/11/2026 để chọn đưa vào báo cáo, chưa phải xác nhận của nhóm. Ngày 19/11, phần Vỹ được thu gọn thành luồng/API bàn giao Mỹ. Theo yêu cầu chạy lại local và chụp ảnh ngày 23/11, đã nối tab đặt/hủy PT và màn PT trong frontend chung với [API thật](../../web/backend/README.md). Theo chỉ dẫn mới của Vỹ, web chỉ dùng `web/frontend` và `web/backend`; module PT chuyển vào `web/backend/src/modules/pt/`, dùng server chung cổng 3000. Phần này gồm đặt/hủy lịch của hội viên, xem lịch dạy của PT, hoàn thành buổi và thêm/sửa InBody. API lịch sử/đánh giá, hóa đơn và báo cáo thuộc phần của các thành viên khác.

API xác thực danh tính tại máy chủ, kiểm tra vai trò và kiểu dữ liệu trước khi gọi SP hoặc truy vấn có tham số; SP kiểm tra quyền sở hữu đối tượng khi đặt/hủy, hoàn thành và lưu InBody. Các truy vấn hỗ trợ lọc theo chủ thể đã xác thực. Mã người gọi không lấy từ body/query. Bộ thử local có token ánh xạ sang hội viên/PT ở máy chủ; khi Mỹ tích hợp, thay middleware bằng cơ chế xác thực chung. Không dùng một SID SQL chung để đại diện nhiều người qua wrapper Task 7.

Các thủ tục Task 6/7 tiếp tục xử lý giao dịch: đặt/hủy không trừ buổi; hoàn thành đổi trạng thái, tạo chi tiết, trừ một buổi và ghi hoa hồng; InBody tính BMI tại SQL và không trừ thêm buổi. Hợp đồng API mô tả phản hồi ca trùng, lỗi quyền và dữ liệu sau giao dịch để Mỹ hiển thị. Không tự gửi lại lệnh ghi khi kết quả chưa rõ; sửa lần đo dùng đúng mã `MaInBody`.

[Log chạy lại HTTP + SQL ngày 23/11](../../web/backend/test/ket-qua-tich-hop.txt) có 16 ca con đạt trên SQL Server `16.0.1220.3`, compatibility `160`, CSDL GUID riêng (Node đếm thêm ca tổng thành 17). Hai yêu cầu tranh cùng ca cho một 201 và một 409; hoàn thành đưa số buổi 12 xuống 11, tạo một chi tiết và hoa hồng 8.333đ theo giá bán; thêm/sửa InBody giữ số buổi, hoa hồng và một bản đo, BMI 22,49 → 23,53. `npm test` đạt 23/23 kiểm tra API/xác thực; frontend build đạt, có cảnh báo kích thước bundle hơn 500 kB.

[Bốn ảnh và kết quả UI](images/task8-vy/2026-11-23/ket-qua-thu.md) ghi luồng React → API → SQL. Trước mỗi ảnh, runner truy vấn SQL kiểm tra dữ liệu; [JSON đối soát](images/task8-vy/2026-11-23/doi-soat-sql.json) giữ câu truy vấn, tham số, dữ liệu và SHA-256. Ngày tập UI tách khỏi ngày fixture HTTP, bộ đếm ban đầu đọc từ SQL nên có thể là 11 hoặc 12 buổi tùy hội viên thắng ca tranh đồng thời. Không dùng thời gian trong log làm số đo Task 9. Đã đóng dịch vụ và xóa CSDL/profile/cache/ảnh tạm. Kết quả chỉ áp dụng phần UI của Vỹ trên fixture tổng hợp local; chưa xác nhận seed chung, đăng nhập chung, SQL service login ít quyền hoặc demo đủ năm vai trò.

| Tác vụ / Mục đích | Kiến thức truyền cho AI (Prompt Input) | Kết quả nhận được (Output) | Đánh giá và Điều chỉnh |
| :--- | :--- | :--- | :--- |
| Hỗ trợ Task 08 phần Vỹ: chuẩn bị luồng và API PT/InBody cho Mỹ | Người dùng xác nhận là Vỹ; yêu cầu mới chỉ chuẩn bị luồng cho Mỹ code web, bỏ UI; đối chiếu Word Task 8, báo cáo/đặc tả và SQL Task 6/7 hiện hành | Luồng thao tác, hợp đồng API, Express router, repository gọi SQL có tham số, token thử local và bộ kiểm thử HTTP/SQL; bỏ mã UI cùng thư viện frontend | Đã điều chỉnh phạm vi theo lời người dùng, giữ BR-PT/SES/INB và các phụ thuộc giá/công tác/chính sách. Giữ bằng chứng SQL của lượt thử trước; cần phân biệt với kết quả chạy lại sau thu gọn. Vỹ và reviewer chưa cung cấp đánh giá/xác nhận; chưa tích hợp bản chung. |
| Chạy lại local và chụp ảnh phần Vỹ ngày 23/11/2026 | Người dùng yêu cầu chạy đặt lịch, PT hoàn thành, nhập InBody; lưu ảnh/kết quả sau xác minh SQL thật và dọn file không cần | Nối hai vùng UI của Vỹ với API; runner kiểm tra SQL trước chụp, lưu bốn ảnh, JSON truy vấn/kết quả và log; kiểm tra thêm sửa cùng lần đo | Đã chạy qua React/API/SQL trên fixture cô lập; sửa lệch payload, đường dẫn, tên cột, danh tính và tải lại số buổi từ SQL. Các lỗi môi trường dependency/Tailwind đã được xử lý trước lượt đạt. Chưa có đánh giá của Vỹ/reviewer hoặc xác nhận tích hợp bản chung. |
| Chuyển phần Vỹ vào backend chung và chạy lại local ngày 23/11/2026 | Người dùng yêu cầu chỉ dùng hai thư mục frontend/backend, xóa thư mục PT riêng, chạy lại đặt lịch → hoàn thành → InBody, lưu ảnh sau kiểm SQL và dọn file tạm | Di chuyển API, kết nối SQL, xác thực demo, kiểm thử và hướng dẫn vào backend chung; frontend dùng một proxy `/api`; cập nhật runner và bằng chứng | Giữ nghiệp vụ/SP hiện hành, không triển khai phần của thành viên khác. Kết quả và trạng thái dọn được ghi trong log/JSON của lượt chạy mới; chưa có review của Vỹ/nhóm hoặc xác nhận seed chung. |

### 6.3. Phân hệ Quản lý & Ban Giám đốc (Admin Dashboard)
- Dashboard hiển thị tỷ lệ lấp đầy trực tiếp của 12 chi nhánh trên bản đồ số, biểu đồ so sánh doanh thu và quản lý quyết định điều chuyển nhân sự.

### 6.4. Kiến trúc hệ thống và Hướng dẫn triển khai
- Mô hình kiến trúc Frontend (React), Backend API (ASP.NET Core / Node.js) và CSDL SQL Server 2022.
- Hướng dẫn cài đặt CSDL và khởi chạy ứng dụng.

---

# KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN

### 1. Kết quả đạt được
- Xây dựng hoàn chỉnh hệ thống quy tắc nghiệp vụ chặt chẽ cho chuỗi 12 phòng tập FitLife Hub.
- Chuẩn hóa CSDL đạt chuẩn BCNF và giải quyết triệt để 5 vấn đề tắc nghẽn vật lý lớn của đề bài.
- Xây dựng ứng dụng web demo kết nối trực tiếp với CSDL đã tối ưu hóa.

### 2. Hạn chế và Hướng phát triển trong tương lai
- Áp dụng Redis Caching cho mã QR động và triển khai Always On Availability Groups phân tách tải đọc báo cáo.

---
*Báo cáo được hoàn thành bởi Nhóm sinh viên lớp 23CLC01 - Trường ĐH Khoa học Tự nhiên, ĐHQG-HCM.*
