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

- **BR-MBR01 (Điều kiện đăng ký và thông tin định danh hội viên):** Khách hàng đăng ký hội viên mới phải đủ từ 16 tuổi trở lên. Thông tin Họ tên, Ngày sinh, Số điện thoại (SĐT) và Căn cước công dân (CCCD) là bắt buộc. SĐT và CCCD phải là duy nhất trên toàn hệ thống (không được trùng giữa các hội viên). Email là trường tùy chọn; nếu có cung cấp thì Email cũng không được trùng với hội viên khác.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.2; Quy tắc chức năng `BR-CN01-05`)*
- **BR-MBR02 (Chi nhánh cơ sở và lễ tân đăng ký):** Mỗi hội viên khi tạo mới được liên kết với đúng một chi nhánh cơ sở ban đầu. Mỗi hội viên được đăng ký bởi đúng một lễ tân tại quầy; một lễ tân có thể thực hiện đăng ký cho 0 hoặc nhiều hội viên mới.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN01-01`, `BR-CN01-04`)*
- **BR-MBR03 (Mã định danh duy nhất dùng chung):** Mỗi hội viên được cấp đúng một mã định danh duy nhất trên toàn hệ thống dùng chung cho cả thẻ vật lý và mã QR động trên ứng dụng di động; mỗi mã định danh gắn liền với đúng một hội viên xác định.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.2; Quy tắc chức năng `BR-CN01-03`)*
- **BR-MBR04 (Điều kiện cấp thẻ và giới hạn kích hoạt):** Thẻ hoặc mã QR chỉ được hệ thống kích hoạt và bàn giao cho hội viên sau khi hội viên hoàn tất thanh toán thành công ít nhất một đăng ký gói dịch vụ. Tại một thời điểm, mỗi hội viên chỉ có tối đa một thẻ ở trạng thái hoạt động; mỗi thẻ thuộc về đúng một hội viên.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.2; Quy tắc chức năng `BR-CN01-02`)*
- **BR-MBR05 (Vòng đời trạng thái thẻ và quyền truy cập):** Trạng thái của thẻ hội viên (`THE_HOI_VIEN`) chỉ nhận một trong hai giá trị hợp lệ: `hoạt động` hoặc `khóa`. Thẻ ở trạng thái `khóa` bị hệ thống từ chối mọi quyền quét mã check-in qua cổng kiểm soát và không được phép thực hiện gia hạn gói trực tuyến qua ứng dụng di động.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.2; Kịch bản KB1 quy tắc `BR1-02`; Chức năng CN03 quy tắc `BR-CN03-05`)*
- **BR-MBR06 (Tiêu chí nhận diện hội viên lâu ngày chưa quay lại):** Một hội viên đang có gói tập còn hiệu lực bị hệ thống xếp vào diện "lâu ngày chưa quay lại" phục vụ chăm sóc khách hàng khi thỏa mãn một trong hai điều kiện: (1) Đã từng check-in và khoảng cách từ lần check-in gần nhất (`MAX(GioVao)`) đến ngày hiện tại từ 30 ngày trở lên; HOẶC (2) Gói tập đã kích hoạt trên 30 ngày nhưng chưa phát sinh bất kỳ lượt check-in nào trong hệ thống.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN05-04`)*
- **BR-MBR07 (Phân quyền và phương thức tra cứu thông tin tại quầy):** Lễ tân tại bất kỳ chi nhánh nào cũng có quyền tra cứu thông tin hội viên và tình trạng gói trên phạm vi toàn chuỗi hệ thống. Tra cứu chi tiết bắt buộc dựa trên một thông tin định danh duy nhất (Mã thẻ/QR, SĐT, CCCD hoặc Mã hội viên). Tìm kiếm theo họ tên chỉ trả về danh sách kết quả sơ bộ để lễ tân chọn. Thao tác tra cứu là tác vụ chỉ đọc dữ liệu (Read-only).  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN07-01`, `BR-CN07-02`, `BR-CN07-03`)*

##### 2.1.1.2. Quy tắc Kiểm soát Check-in cổng (BR-CHK)
> [!NOTE]
> **Nguồn trích xuất từ file đặc tả:**
> - **Chính sách nền:** Mục **1.1** (Tổng quan: Cổng chỉ ghi nhận 1 chiều, thời gian lưu lại 1,5h), Mục **1.5.1.1** (Phạm vi gói Trọn gói vs PT 1-1), Mục **1.5.1.2** (Trạng thái thẻ).
> - **Kịch bản:** **KB1** (Toàn bộ `BR1-01` đến `BR1-06`: Điều kiện mở cổng, 1 vào = 1 log, gắn thiết bị cổng, thời gian phản hồi < 50ms).
> - **Chức năng:** **CN04** (`BR-CN04-01` đến `BR-CN04-04`: Giám sát check-in theo khung giờ, lọc theo ngày và chi nhánh phụ trách).

- **BR-CHK01 (Điều kiện hợp lệ để mở cổng check-in):** Cổng kiểm soát tự động chỉ mở cửa cho hội viên khi thẻ hội viên đang ở trạng thái `hoạt động` (không bị khóa) VÀ thỏa mãn ít nhất một trong hai điều kiện về hiệu lực gói tập tại thời điểm quét:  
  - (a) Đang có đăng ký gói **Trọn gói** còn hiệu lực — áp dụng phạm vi toàn chuỗi, được quyền vào bất kỳ chi nhánh nào trong 12 chi nhánh.  
  - (b) Đang có đăng ký gói **PT 1-1** còn hiệu lực (số buổi còn lại `SoBuoiPTConLai > 0`) tại **đúng chi nhánh cơ sở** nơi đặt thiết bị cổng quét.  
  *(Nguồn trích xuất: Kịch bản KB1 quy tắc `BR1-01`, `BR1-02`; Chính sách nền mục 1.5.1.1, 1.5.1.2)*
- **BR-CHK02 (Tính toàn vẹn của bản ghi Check-in):** Mỗi lượt quét thẻ/QR mở cổng thành công tạo đúng một bản ghi lịch sử trong thực thể `LICH_SU_CHECKIN`. Mỗi lượt check-in thuộc về đúng một hội viên, diễn ra tại đúng một chi nhánh và thông qua đúng một thiết bị cổng quét xác định.  
  *(Nguồn trích xuất: Kịch bản KB1 quy tắc `BR1-03`, `BR1-04`; Quy tắc chức năng `BR-CN04-01`)*
- **BR-CHK03 (Số lượng và giới hạn lượt vào):** Một hội viên có thể có nhiều lượt check-in theo thời gian. Hệ thống không giới hạn số lượt check-in tối đa của mỗi hội viên trong một ngày tại mỗi chi nhánh.  
  *(Nguồn trích xuất: Kịch bản KB1 quy tắc `BR1-05`, `BR1-06`; Quy tắc chức năng `BR-CN04-02`)*
- **BR-CHK04 (Cơ chế ghi nhận một chiều và ràng buộc thời gian thực):** Cổng kiểm soát và hệ thống chỉ ghi nhận lượt vào (`GioVao`), tuyệt đối không ghi nhận lượt ra (không có dữ liệu check-out). Toàn bộ giao dịch xác thực gói và ghi log check-in phải hoàn tất trong thời gian phản hồi dưới 50 ms nhằm bảo đảm thông lượng giờ cao điểm (17h–20h).  
  *(Nguồn trích xuất: Mục 1.1 Tổng quan; Kịch bản KB1 mục 1 & mục 8)*
- **BR-CHK05 (Phân quyền tra cứu lịch sử check-in theo khung giờ):** Quản lý chi nhánh chỉ được quyền tra cứu dữ liệu check-in của các thiết bị cổng thuộc chi nhánh mình trực tiếp phụ trách. Dữ liệu lọc theo ngày chỉ định và khoảng thời gian khung giờ (từ giờ bắt đầu đến giờ kết thúc); thao tác tra cứu là chỉ đọc (Read-only).  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN04-01`, `BR-CN04-03`, `BR-CN04-04`)*

##### 2.1.1.3. Quy tắc Gói dịch vụ và Đăng ký tập (BR-PKG)
> [!NOTE]
> **Nguồn trích xuất từ file đặc tả:**
> - **Chính sách nền:** Mục **1.5.1.1** (Danh mục dịch vụ và loại gói: Trọn gói 1, 3, 6, 12 tháng; PT 1-1 12, 24, 36 buổi; Vé Spa lẻ 1 lượt; Quy tắc ngày bắt đầu khi gia hạn).
> - **Chức năng:** **CN02** (`BR-CN02-01` đến `BR-CN02-08`: Bán và gia hạn gói tại quầy, vé Spa lẻ tạo HĐ riêng, trạng thái gói), **CN03** (`BR-CN03-01` đến `BR-CN03-06`: Gia hạn trực tuyến, quy tắc tính ngày gia hạn), **CN05** (`BR-CN05-03`: Tiêu chí cảnh báo gói sắp hết).

- **BR-PKG01 (Danh mục phân loại và quyền lợi gói dịch vụ):** Hệ thống cung cấp 3 nhóm gói dịch vụ chính:  
  - (1) **Gói Trọn gói:** Thời hạn cố định 1, 3, 6 hoặc 12 tháng; phạm vi áp dụng toàn hệ thống (12 chi nhánh); bao gồm quyền tập Gym, Yoga, GroupX (không cần đặt lịch trước) và Sauna không giới hạn số lần; gói không bao gồm buổi tập kèm PT 1-1 và không bao gồm dịch vụ Spa có KTV.  
  - (2) **Gói PT 1-1:** Định mức theo số buổi (12, 24 hoặc 36 buổi); phạm vi áp dụng tại đúng 1 chi nhánh đăng ký; không giới hạn ngày hết hạn theo tháng (`NgayHetHan = NULL`).  
  - (3) **Vé Spa lẻ:** Định mức 1 lượt sử dụng; phạm vi tại 1 chi nhánh; bán nội bộ cho hội viên; mỗi lần bán tạo một hóa đơn riêng và không tạo bản ghi đăng ký gói.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN02-04`, `BR-CN02-05`)*
- **BR-PKG02 (Đa đăng ký gói và vòng đời trạng thái gói):** Một hội viên có thể sở hữu nhiều đăng ký gói dịch vụ đồng thời tại cùng một thời điểm (ví dụ: vừa có gói Trọn gói 12 tháng, vừa có gói PT 1-1 36 buổi). Trạng thái của một đăng ký gói (`DANG_KY_GOI`) chỉ nhận một trong 3 giá trị hợp lệ: `đang hoạt động`, `hết hạn`, hoặc `hủy`.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1, 1.5.1.2; Quy tắc chức năng `BR-CN02-08`)*
- **BR-PKG03 (Tính bất biến và quy tắc nối tiếp thời hạn khi gia hạn gói Trọn gói):** Mỗi lần gia hạn gói dịch vụ (tại quầy hoặc trực tuyến) đều tạo ra một bản ghi đăng ký mới trong `DANG_KY_GOI`, tuyệt đối không chỉnh sửa hay ghi đè lên bản ghi đăng ký cũ. Đối với gói Trọn gói:  
  - Nếu gói cũ còn hiệu lực tại thời điểm gia hạn: `NgayBatDau` của gói mới = `NgayHetHan` của gói cũ + 1 ngày (nối tiếp liên tục).  
  - Nếu gói cũ đã hết hạn: `NgayBatDau` = Ngày thanh toán thành công.  
  - `NgayHetHan` mới = `NgayBatDau` + Số tháng của gói (1, 3, 6 hoặc 12 tháng).  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN02-07`, `BR-CN03-03`, `BR-CN03-04`)*
- **BR-PKG04 (Quy tắc hiệu lực và số buổi của gói PT 1-1):** Gói PT 1-1 không có ngày hết hạn cố định (`NgayHetHan` có giá trị `NULL`). Gói PT 1-1 chỉ hết hiệu lực và chuyển sang trạng thái `hết hạn` khi số buổi tập còn lại bằng 0 (`SoBuoiPTConLai = 0`). Khi hội viên mua thêm gói PT, số buổi mới được ghi nhận độc lập vào đăng ký mới theo định mức gói mua, không cộng dồn sửa đổi đăng ký cũ.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN03-04`, `BR-CN03-06`)*
- **BR-PKG05 (Quy định thực hiện gia hạn trực tuyến):** Hội viên chỉ được phép thực hiện gia hạn gói trực tuyến qua ứng dụng di động khi thẻ hội viên đang ở trạng thái `hoạt động`. Giao dịch gia hạn trực tuyến thành công tự động tạo một hóa đơn thanh toán trực tuyến không có nhân viên xử lý; đăng ký gói mới chỉ có hiệu lực sau khi hóa đơn được xác nhận thanh toán thành công. Mỗi giao dịch gia hạn chỉ áp dụng cho đúng một gói (Trọn gói hoặc PT 1-1; không áp dụng cho vé Spa lẻ).  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN03-01`, `BR-CN03-02`, `BR-CN03-03`, `BR-CN03-05`)*
- **BR-PKG06 (Tiêu chí cảnh báo gói dịch vụ sắp hết hạn/hết buổi):** Hệ thống nhận diện gói tập sắp hết để phục vụ thông báo và thống kê chăm sóc khách hàng dựa theo từng loại gói:  
  - Gói Trọn gói: Đang ở trạng thái `đang hoạt động` VÀ `NgayHetHan` nằm trong khoảng 7 ngày tới tính từ ngày truy vấn.  
  - Gói PT 1-1: Đang ở trạng thái `đang hoạt động` VÀ số buổi tập còn lại `SoBuoiPTConLai <= 3` buổi.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN05-03`)*

##### 2.1.1.4. Quy tắc Dịch vụ Spa & Kỹ thuật viên (BR-SPA)
> [!NOTE]
> **Nguồn trích xuất từ file đặc tả:**
> - **Chính sách nền:** Mục **1.1** (Tổng quan dịch vụ Spa), Mục **1.5.1.1** (Vé Spa lẻ), Mục **1.5.1.3** (Quản lý KTV Spa: 48 KTV, 4 KTV/CN, thực thể con của Nhân sự).
> - **Chức năng:** **CN06** (`BR-CN06-01` đến `BR-CN06-06`: Quy tắc đặt/hủy Spa, Luồng thanh toán trước qua hóa đơn, kiểm tra KTV trống, hủy trước 2h, giải phóng vé khi hủy).

- **BR-SPA01 (Hình thức cung cấp dịch vụ và hóa đơn vé Spa lẻ):** Dịch vụ Spa tại FitLife Hub chỉ được cung cấp dưới hình thức Vé Spa lẻ (định mức 1 lượt sử dụng); hệ thống không áp dụng hình thức gói Spa dài hạn theo tháng. Mỗi lần bán vé Spa lẻ tạo đúng một hóa đơn thanh toán riêng biệt tại quầy, không gộp chung với gói tập hay hàng hóa khác và không tạo bản ghi trong bảng `DANG_KY_GOI`.  
  *(Nguồn trích xuất: Mục 1.1 Tổng quan; Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN02-03`, `BR-CN02-06`)*
- **BR-SPA02 (Kỹ thuật viên Spa và phân bổ chi nhánh công tác):** Kỹ thuật viên (KTV) Spa là một chức danh chuyên môn thuộc thực thể Nhân sự; kế thừa các thông tin định danh và lịch sử điều chuyển từ hồ sơ nhân sự. Mỗi chi nhánh có định mức 4 KTV Spa (toàn hệ thống 48 KTV). KTV chỉ được tiếp nhận lịch hẹn Spa tại chi nhánh mà mình đang công tác hợp lệ vào ngày hẹn đó.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.3; Bảng giả định chung mục 1.4)*
- **BR-SPA03 (Quy tắc chống trùng lịch Kỹ thuật viên Spa tuyệt đối):** Mỗi lịch hẹn Spa do đúng một KTV đảm nhận và diễn ra trong đúng một ca 60 phút (dùng chung danh mục khung giờ `CA_DAY` với lịch tập PT). Trong cùng một ngày và một ca làm việc, mỗi KTV Spa chỉ nhận tối đa một lịch hẹn chưa hủy (lịch hẹn ở trạng thái `Đã đặt` hoặc `Đã hoàn thành`). Hệ thống chặn tuyệt đối việc xếp lịch trùng ca cho KTV.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.3; Quy tắc chức năng `BR-CN06-01`, `BR-CN06-02`, `BR-CN06-05`)*
- **BR-SPA04 (Cơ chế liên kết Hóa đơn vé Spa lẻ - Luồng thanh toán trước):** Hệ thống áp dụng quy trình thanh toán trước: Hội viên bắt buộc phải mua vé Spa lẻ tại quầy để có mã hóa đơn hợp lệ (`HOA_DON`), sau đó mới dùng mã hóa đơn này để đặt lịch hẹn Spa (`LICH_HEN_SPA`). Mỗi lịch hẹn Spa gắn với đúng một hóa đơn vé Spa lẻ (`MaHD` bắt buộc có giá trị, không được NULL). Tại một thời điểm, mỗi hóa đơn vé Spa lẻ chỉ được sử dụng cho tối đa một lịch hẹn chưa hủy.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN06-04`)*
- **BR-SPA05 (Thời hạn hủy lịch Spa và cơ chế giải phóng vé):** Hội viên chỉ được phép hủy lịch hẹn Spa trước giờ bắt đầu của ca hẹn tối thiểu 2 giờ. Khi lịch hẹn được hủy hợp lệ, trạng thái lịch hẹn chuyển sang `Hủy`, đồng thời hóa đơn vé Spa lẻ liên kết được hệ thống tự động giải phóng (trở về trạng thái chưa dùng) để hội viên có thể đặt lại vào ca hẹn khác.  
  *(Nguồn trích xuất: Quy tắc chức năng `BR-CN06-04`, `BR-CN06-06`)*
- **BR-SPA06 (Khách hàng sử dụng dịch vụ Spa):** Dịch vụ Spa chỉ bán và phục vụ nội bộ cho hội viên đã có tài khoản/hồ sơ trong hệ thống (gắn với `MaHV`). Một hội viên có thể đặt 0 hoặc nhiều lịch hẹn Spa theo thời gian; mỗi lịch hẹn Spa thuộc về đúng một hội viên xác định.  
  *(Nguồn trích xuất: Chính sách nền mục 1.5.1.1; Quy tắc chức năng `BR-CN06-03`)*

---

#### 2.1.2. Phân hệ Huấn luyện viên PT, Lịch tập & InBody (Vỹ)

##### 2.1.2.1. Quy tắc Lịch hẹn PT 1-1 & Chống Overbooking (BR-PT)
- **BR-PT01:** Hội viên chỉ được phép đặt lịch tập PT 1-1 khi gói tập PT còn hiệu lực và số buổi tập còn lại phải lớn hơn 0 (`SoBuoiConLai > 0`).
- **BR-PT02:** Khung giờ ca dạy PT được chia cố định theo các slot 60 phút, nằm trong khung giờ mở cửa của phòng tập từ 06:00 đến 21:00 hàng ngày.
- **BR-PT03:** Một huấn luyện viên cá nhân (PT) tại một ca dạy chỉ được tiếp nhận tối đa đúng 1 hội viên (Quy tắc chống Overbooking tuyệt đối cho HLV).
- **BR-PT04:** Một hội viên không được phép đặt 2 lịch hẹn PT trùng khung giờ hoặc giao thoa thời gian trong cùng một ngày.
- **BR-PT05:** Hội viên được quyền hủy lịch hẹn trước tối thiểu 2 giờ mà không bị trừ buổi tập. Nếu hủy trễ (< 2 giờ) hoặc vắng mặt không báo trước (No-show), hệ thống tự động trừ 1 buổi tập vào gói.

##### 2.1.2.2. Quy tắc Hoàn thành buổi tập và Giáo án (BR-SES)
- **BR-SES01:** PT có quyền tra cứu danh sách lịch dạy cá nhân trong ngày theo thời gian thực trên ứng dụng di động.
- **BR-SES02:** Sau khi kết thúc ca huấn luyện, PT thực hiện bấm nút "Xác nhận hoàn thành buổi tập" trên ứng dụng để ghi nhận vào hệ thống.
- **BR-SES03:** Khi buổi tập được xác nhận hoàn thành, hệ thống tự động giảm số buổi tập còn lại của học viên đi 1 (`SoBuoiConLai = SoBuoiConLai - 1`).
- **BR-SES04:** Bản ghi buổi tập hoàn thành là căn cứ pháp lý duy nhất để đối chiếu và tính toán tiền hoa hồng giảng dạy cho PT vào cuối tháng.

##### 2.1.2.3. Quy tắc Chỉ số InBody & Đánh giá HLV (BR-INB / BR-REV)
- **BR-INB01:** Mỗi lần đo InBody ghi nhận đầy đủ các chỉ số sinh trắc học bắt buộc: Chiều cao, Cân nặng, Tỷ lệ mỡ (PBF), Khối lượng cơ xương (SMM), Chỉ số khối cơ thể (BMI) và Ngày giờ đo.
- **BR-INB02:** Chỉ Huấn luyện viên phụ trách hoặc nhân viên y tế tại chi nhánh mới có quyền nhập và cập nhật kết quả đo chỉ số InBody vào hồ sơ hội viên.
- **BR-REV01:** Sau mỗi ca tập PT hoàn thành, ứng dụng tự động kích hoạt thông báo mời hội viên chấm điểm từ 1 đến 5 sao và để lại nhận xét bằng văn bản cho HLV.
- **BR-REV02:** Điểm đánh giá trung bình của HLV được tính trên toàn bộ các lượt đánh giá hợp lệ trong 90 ngày gần nhất và là tiêu chí bắt buộc để xét thưởng KPI tháng.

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
- **`DANG_KY_GOI`** (`MaDK` [PK], `MaHV` [FK], `MaGoi` [FK], `MaHD` [FK], `NgayDangKy`, `NgayBatDau`, `NgayKetThuc`, `SoBuoiTong`, `SoBuoiConLai` [DER], `TrangThai`)
- **`GOI_DICH_VU`** (`MaGoi` [PK], `TenGoi`, `LoaiGoi`, `ThoiHanThang`, `SoBuoiPT`, `GiaTien`, `TrangThai`)
- **`LICH_SU_CHECKIN`** (`MaCheckIn` [PK], `MaHV` [FK], `MaCN` [FK], `MaThietBi` [FK], `GioVao`, `HopLe`)
- **`LICH_HEN_SPA`** (`MaLichSpa` [PK], `MaHV` [FK], `MaKTV` [FK], `MaCN` [FK], `NgayHen`, `GioBatDau`, `GioKetThuc`, `TrangThai`)
- **`KY_THUAT_VIEN`** (`MaKTV` [PK, FK], `ChungChi`, `TrangThai`)

#### 2.3.2. Phân hệ Huấn luyện viên (PT), Lịch tập & InBody (Vỹ)
- **`LICH_HEN_PT`** (`MaLichHen` [PK], `MaDK` [FK], `MaHV` [FK], `MaHLV` [FK], `MaCN` [FK], `NgayTap`, `KhungGioBatDau`, `KhungGioKetThuc`, `TrangThai`)
- **`CHI_TIET_BUOI_TAP`** (`MaBuoiTap` [PK], `MaLichHen` [FK], `GioBatDauThucTe`, `GioKetThucThucTe`, `GhiChuGiaoAn`)
- **`CHI_SO_THE_HINH`** (`MaInBody` [PK], `MaHV` [FK], `MaPT_Do` [FK], `NgayDo`, `ChieuCao`, `CanNang`, `TyLeMo_PBF`, `KhoiLuongCo_SMM`, `BMI`)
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

---

### 2.5. Phân tích chức năng và tần suất giao dịch (Transactions & Operations)

#### 2.5.1. Tầng I: Các cấp Tác nghiệp & Giao dịch hàng ngày (OLTP)

##### 2.5.1.1. Cấp Hội viên / Khách hàng (Huy)
| Mã | Tên chức năng / Nghiệp vụ | Bảng dữ liệu tác động | Loại thao tác | Tần suất ước tính (Toàn chuỗi) | Mô tả phân tích nghiệp vụ |
| :---: | :--- | :--- | :---: | :--- | :--- |
| **KB01** | Check-in bằng mã QR tại cổng kiểm soát | `THE_HOI_VIEN` (R), `DANG_KY_GOI` (R), `LICH_SU_CHECKIN` (W) | Ghi nhanh / OLTP | **18.000 lượt/ngày** (~1.500/ngày/CN). Cao điểm 17h-20h: 3-5,4 lượt/giây | Quét QR tại cổng, kiểm tra hiệu lực gói tập và ghi nhận giờ vào; yêu cầu xác thực cực nhanh (< 50ms). |
| **KB02** | Đặt lịch tập 1-1 với PT & Chống Overbooking | `LICH_HEN_PT` (R/W), `DANG_KY_GOI` (R), `NHAN_SU` (R) | Ghi đồng thời / Concurrency | **~1.540 lượt đặt/ngày**, tập trung cao điểm buổi tối | Kiểm tra HLV còn trống ca và hội viên còn buổi; kích hoạt cơ chế khóa để ngăn 2 người đặt trùng lịch. |
| **KB07** | Tra cứu lịch sử tập, đánh giá PT và kiểm tra số buổi | `LICH_SU_CHECKIN` (R), `CHI_TIET_BUOI_TAP` (R), `DANH_GIA_PT` (W) | Đọc nhiều / Read Heavy | **~7.200 - 14.400 lượt tra cứu/ngày**; ~620 lượt đánh giá/ngày | Hội viên xem lịch sử các buổi đã tập, số buổi PT còn lại trong gói và chấm điểm 1-5 sao kèm nhận xét cho HLV. |
| **CN03** | Hội viên gia hạn gói trực tuyến | `DANG_KY_GOI` (W), `HOA_DON` (W), `TAI_KHOAN_LOYALTY` (R/W) | Giao dịch / Transaction | **~40 giao dịch/ngày** | Hội viên mua tiếp gói tập qua ứng dụng di động, thanh toán trực tuyến và tự động cộng điểm tích lũy. |
| **CN06** | Đặt và hủy lịch hẹn Spa | `LICH_HEN_SPA` (R/W), `KY_THUAT_VIEN` (R) | Ghi / Update | **~180 - 240 lịch/ngày**; ~20-24 lượt hủy/ngày | Đặt giường và chọn KTV Spa; ràng buộc 1 KTV chỉ nhận tối đa 1 khách/ca; cho phép hủy trước tối thiểu 2 giờ. |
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
| **CN18** | Danh sách nhân sự chi nhánh và ca làm việc | *Phân hệ Nhân sự* | `NHAN_SU` (R), `CHUC_VU` (R) | Khi có biến động nhân sự | Quản lý danh sách HLV, kỹ thuật viên, lễ tân đang biên chế tại chi nhánh và xếp lịch trực ca. |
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
DANG_KY_GOI (MaDK, MaHV*, MaGoi*, MaHD*, NgayDangKy, NgayBatDau, NgayKetThuc, SoBuoiTong, TrangThai)
LICH_HEN_PT (MaLichHen, MaDK*, MaHV*, MaHLV*, MaCN*, NgayTap, KhungGioBatDau, KhungGioKetThuc, TrangThai)
CHI_TIET_BUOI_TAP (MaBuoiTap, MaLichHen*, GioBatDauThucTe, GioKetThucThucTe, GhiChuGiaoAn)
CHI_SO_THE_HINH (MaInBody, MaHV*, MaPT_Do*, NgayDo, ChieuCao, CanNang, TyLeMo_PBF, KhoiLuongCo_SMM, BMI)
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
- **Kiểm tra 1NF:** Tất cả các thuộc tính trong mọi quan hệ đều có giá trị nguyên tố (Atomic), không có thuộc tính đa trị hay thuộc tính lặp. $\rightarrow$ Đạt 1NF.
- **Kiểm tra 2NF:** Tất cả các quan hệ đều có khóa chính đơn hoặc nếu có khóa phức hợp (`TON_KHO`), các thuộc tính không khóa đều phụ thuộc hàm đầy đủ vào toàn bộ khóa chính. $\rightarrow$ Đạt 2NF.
- **Kiểm tra 3NF:** Không tồn tại phụ thuộc bắc cầu giữa các thuộc tính không khóa qua một thuộc tính không khóa khác (Thông tin chức vụ, chi nhánh, hạng hội viên đã được chuẩn hóa tách bảng). $\rightarrow$ Đạt 3NF.
- **Kiểm tra BCNF:** Với mọi phụ thuộc hàm $X \rightarrow Y$ không tầm thường, vế trái $X$ đều là siêu khóa (Superkey). $\rightarrow$ Đạt chuẩn Boyce-Codd (BCNF).

---

### 3.3. Nhật ký các quyết định phi chuẩn hóa (Denormalization Log)
*Bảng tổng hợp chi tiết các quyết định phi chuẩn hóa có chủ đích nhằm giải quyết triệt để 5 bài toán nút thắt cổ chai của hệ thống FitLife Hub:*

| STT | Bảng / Thuộc tính phi chuẩn hóa | Phân hệ / Phụ trách | Bài toán giải quyết | Lý do kỹ thuật & Lợi ích truy vấn | Chi phí đánh đổi & Rủi ro | Cơ chế duy trì tính nhất quán (GĐ2) | Tiêu chí đo lường hiệu quả (GĐ2) |
| :--: | :--- | :---: | :---: | :--- | :--- | :--- | :--- |
| **1** | Bảng `CHI_TIEU_THANG_HOI_VIEN` `(MaHV, Thang, Nam, TongChiTieu)` | Hóa đơn & Loyalty (Quyên) | **Bài toán 4** (Nghẽn in HĐ do tính lại hạng) | Giảm phạm vi tính tổng chi tiêu 12 tháng cuộn từ quét hàng trăm hóa đơn lẻ xuống chỉ quét **tối đa 12 dòng** nhỏ của hội viên đó. | Tốn dung lượng lưu trữ bảng phụ trợ (~432.000 dòng/năm cho 36k HV); thêm thao tác ghi khi lập HĐ. | **Trigger** trên `HOA_DON` cộng dồn vào tháng tương ứng; **Job định kỳ hàng tháng** dọn dẹp tháng ngoài cửa sổ 12 tháng. | Thời gian in HĐ giảm từ > 500ms xuống **< 50ms**; Logical reads giảm từ hàng nghìn xuống **< 5 trang**. |
| **2** | Cột `MaCN_HienTai` trong bảng `NHAN_SU` | Nhân sự (Mỹ) | **Bài toán 5** (Tra cứu nhân sự & hoa hồng) | Truy xuất tức thời chi nhánh làm việc hiện tại của PT/nhân viên mà không cần phép `JOIN` với `LICH_SU_DIEU_CHUYEN` có lọc `NgayKetThuc IS NULL`. | Dư thừa dữ liệu với bản ghi mở trong bảng điều chuyển; nguy cơ lệch nếu cập nhật một phía. | Thủ tục điều chuyển `sp_DieuChuyenNhanSu` cập nhật đồng thời cả 2 bảng trong cùng **Transaction**; Trigger chặn sửa trực tiếp. | Giảm chi phí đọc khi phân quyền tại quầy và app di động của PT xuống **< 20ms**. |
| **3** | Cột `MaCN` trong bảng `LICH_SU_CHECKIN` | Hội viên & Check-in (Huy) | **Bài toán 1 & 3** (Check-in < 50ms & Báo cáo lấp đầy) | Cho phép phân vùng (Partitioning) bảng log khổng lồ (~1,6 triệu dòng) theo Chi nhánh và Tháng; Báo cáo lấp đầy (KB5) quét trực tiếp theo `MaCN` không cần `JOIN THIET_BI`. | Vi phạm 3NF (phụ thuộc bắc cầu qua `MaThietBi`). Tốn thêm 4 bytes/dòng (~6,4 MB cho 1,6 triệu dòng). | Thiết bị cổng đọc cấu hình phần cứng và tự động nạp `MaCN` cố định lúc thực thi lệnh `INSERT` log. | Tốc độ xác thực vào cổng đạt **< 50ms**; Báo cáo tỷ lệ lấp đầy đạt **< 100ms**. |
| **4** | Cột `SoBuoiConLai` trong bảng `DANG_KY_GOI` | Hội viên & PT (Huy - Vỹ) | **Bài toán 1 & 2** (Xác thực cổng & Overbooking) | Kiểm tra số buổi PT khả dụng tức thời lúc quét QR cổng và lúc đặt lịch hẹn mà không cần `COUNT(*)` từ `CHI_TIET_BUOI_TAP`. | Dư thừa thuộc tính suy diễn; nguy cơ mất đồng bộ nếu có giao dịch hủy/đổi lịch đồng thời. | Trừ 1 buổi qua **Stored Procedure** có khóa `UPDLOCK` khi hoàn thành ca; cộng lại 1 buổi khi hủy lịch hợp lệ trước 2 giờ. | Giảm chi phí kiểm tra điều kiện đặt lịch từ `Index Scan` xuống `Index Seek` **< 30ms**. |
| **5** | Cột `TongTien`, `ThanhTien` trong bảng `HOA_DON` | Hóa đơn (Quyên) | **Bài toán 4 & KB8** (Báo cáo doanh thu chuỗi) | Báo cáo doanh thu theo chi nhánh, đóng ca và so sánh toàn chuỗi không cần `SUM()` quét qua hàng triệu dòng `CHI_TIET_HOA_DON`. | Dư thừa dữ liệu giữa bảng cha và bảng con chi tiết. | `ThanhTien` trên chi tiết là **Computed Column**; `TongTien` trên hóa đơn cập nhật qua Trigger sau khi ghi nhận các dòng chi tiết. | Báo cáo doanh thu đóng ca chi nhánh chạy tức thời **< 50ms**. |
| **6** | Bảng tổng hợp `TONG_HOP_DOANH_THU_NGAY` và `TONG_HOP_CHECKIN_GIO` | Báo cáo (Mỹ) | **Bài toán 3** (Bùng nổ log làm chậm báo cáo) | Pre-aggregation dữ liệu doanh thu ngày và lượt khách theo khung giờ để phục vụ Dashboard giám đốc (KB8, KB5) tức thời. | Bảng dữ liệu dẫn xuất, tốn tài nguyên chạy batch job định kỳ. | **SQL Server Agent Job** kích hoạt tự động lúc 00:00 hàng ngày (hoặc lúc đóng ca) để tổng hợp dữ liệu. | Thời gian hiển thị Dashboard phân tích 12 chi nhánh từ 15-30 giây giảm xuống **< 200ms**. |

---

### 3.4. Danh mục ràng buộc toàn vẹn hệ thống (Integrity Constraints)
*Bảng phân loại chi tiết các ràng buộc toàn vẹn từ quy tắc nghiệp vụ sang mô hình CSDL mức logic:*

| Mã RB | Tên ràng buộc | Bảng tác động | Phân loại | Quy tắc gốc (Chương 2) | Biểu thức điều kiện logic / Giải thuật | Hướng xử lý mức vật lý (SQL Server) |
| :---: | :--- | :--- | :---: | :---: | :--- | :--- |
| **RB-DOM-01** | Độ tuổi đăng ký hội viên | `HOI_VIEN` | Miền giá trị | BR-MBR01 | `DATEDIFF(year, NgaySinh, NgayDangKy) >= 16` | `CHECK (DATEDIFF(year, NgaySinh, NgayDangKy) >= 16)` |
| **RB-DOM-02** | Thang điểm đánh giá PT | `DANH_GIA_PT` | Miền giá trị | BR-REV01 | `SoSao BETWEEN 1 AND 5` | `CHECK (SoSao >= 1 AND SoSao <= 5)` |
| **RB-DOM-03** | Phương thức thanh toán | `HOA_DON` | Miền giá trị | BR-BILL02 | `PhuongThucTT IN ('TienMat', 'The', 'VNPay')` | `CHECK (PhuongThucTT IN (N'TienMat', N'The', N'VNPay'))` |
| **RB-DOM-04** | Trạng thái thẻ hội viên | `THE_HOI_VIEN` | Miền giá trị | BR-MBR03 | `TrangThai IN ('ChuaKichHoat', 'DangHoatDong', 'Khoa', 'HetHan')` | `CHECK (TrangThai IN ('ChuaKichHoat', 'DangHoatDong', 'Khoa', 'HetHan'))` |
| **RB-DOM-05** | Số lượng tồn kho không âm | `TON_KHO` | Miền giá trị | BR-INV02 | `SoLuongTon >= 0` | `CHECK (SoLuongTon >= 0)` |
| **RB-DOM-06** | Đơn giá sản phẩm và gói dịch vụ | `SAN_PHAM`, `GOI_DICH_VU` | Miền giá trị | BR-PKG01, BR-INV01 | `GiaTien > 0`, `GiaBan > 0` | `CHECK (GiaTien > 0)`, `CHECK (GiaBan > 0)` |
| **RB-DOM-07** | Trạng thái thiết bị | `THIET_BI` | Miền giá trị | BR-ORG03 | `TrangThai IN ('HoatDong', 'BaoTri', 'Hong')` | `CHECK (TrangThai IN ('HoatDong', 'BaoTri', 'Hong'))` |
| **RB-ATT-01** | Ngày hết hạn sau ngày bắt đầu gói | `DANG_KY_GOI` | Liên thuộc tính | BR-PKG03 | `NgayHetHan >= NgayBatDau` | `CHECK (NgayHetHan >= NgayBatDau)` |
| **RB-ATT-02** | Giảm giá không vượt tổng tiền | `HOA_DON` | Liên thuộc tính | BR-BILL03 | `GiamGia >= 0 AND GiamGia <= TongTien` | `CHECK (GiamGia >= 0 AND GiamGia <= TongTien)` |
| **RB-ATT-03** | Thời gian công tác hợp lệ | `LICH_SU_DIEU_CHUYEN` | Liên thuộc tính | BR-STAFF04 | `NgayKetThuc IS NULL OR NgayKetThuc >= NgayBatDau` | `CHECK (NgayKetThuc IS NULL OR NgayKetThuc >= NgayBatDau)` |
| **RB-ATT-04** | Hạn hủy lịch hẹn PT trước 2 giờ | `LICH_HEN_PT` | Liên thuộc tính | BR-PT03 | `ThoiDiemHuy <= DATEADD(hour, -2, KhungGioBatDau)` | Xử lý trong `sp_HuyLichHenPT` (kiểm tra điều kiện trước khi `UPDATE`) |
| **RB-ATT-05** | Chi tiết hóa đơn phân định rõ mặt hàng | `CHI_TIET_HOA_DON` | Liên thuộc tính | BR-BILL01 | `(MaGoi IS NOT NULL AND MaSP IS NULL) OR (MaGoi IS NULL AND MaSP IS NOT NULL)` | `CHECK ((MaGoi IS NOT NULL AND MaSP IS NULL) OR (MaGoi IS NULL AND MaSP IS NOT NULL))` |
| **RB-TUP-01** | Chống Overbooking lịch PT | `LICH_HEN_PT` | Liên bộ | BR-PT01, BR-PT02 | Đối với mỗi HLV, tại cùng 1 ngày và 1 ca chỉ tồn tại tối đa 1 lịch hẹn có trạng thái chưa hủy. | `CREATE UNIQUE INDEX UQ_PT_NoOverbooking ON LICH_HEN_PT (MaHLV, NgayTap, MaCa) WHERE TrangThai <> 'DaHuy'` |
| **RB-TUP-02** | Chống trùng lịch hẹn Spa | `LICH_HEN_SPA` | Liên bộ | BR-SPA02 | Đối với mỗi KTV Spa, tại cùng 1 ngày và 1 ca chỉ tồn tại tối đa 1 lịch hẹn chưa hủy. | `CREATE UNIQUE INDEX UQ_SPA_NoOverbooking ON LICH_HEN_SPA (MaKTV, NgayHen, MaCa) WHERE TrangThai <> 'DaHuy'` |
| **RB-TUP-03** | Duy nhất bản ghi điều chuyển đang mở | `LICH_SU_DIEU_CHUYEN` | Liên bộ | BR-STAFF03 | Mỗi nhân sự tại mọi thời điểm chỉ có tối đa 1 bản ghi điều chuyển có `NgayKetThuc IS NULL`. | `CREATE UNIQUE INDEX UQ_Staff_ActiveBranch ON LICH_SU_DIEU_CHUYEN (MaNV) WHERE NgayKetThuc IS NULL` |
| **RB-TUP-04** | Không chồng lấn khoảng thời gian công tác | `LICH_SU_DIEU_CHUYEN` | Liên bộ | BR-STAFF04 | Các khoảng `[NgayBatDau, NgayKetThuc]` của cùng 1 nhân sự không được phép giao nhau. | Kiểm soát qua Trigger `trg_CheckOverlap_DieuChuyen` hoặc thủ tục `sp_DieuChuyenNhanSu` |
| **RB-REL-01** | Điều kiện mở cổng check-in | `LICH_SU_CHECKIN`, `THE_HOI_VIEN`, `DANG_KY_GOI` | Liên quan hệ | BR-CHK01 | Thẻ ở trạng thái hoạt động VÀ hội viên có gói Trọn gói còn hạn HOẶC gói PT tại chi nhánh còn buổi (`SoBuoiPTConLai > 0`). | Xử lý trong Stored Procedure xác thực cổng `sp_KiemTraCheckIn` (< 50ms) |
| **RB-REL-02** | Điều kiện đặt lịch hẹn PT | `LICH_HEN_PT`, `DANG_KY_GOI` | Liên quan hệ | BR-PT01 | Hội viên phải có đăng ký gói PT tương ứng còn hiệu lực và `SoBuoiConLai > 0`. | Kiểm tra trong `sp_DatLichHenPT` kết hợp khóa dòng `WITH (UPDLOCK, HOLDLOCK)` |
| **RB-REL-03** | Đổi voucher ưu đãi Loyalty | `DOI_VOUCHER`, `TAI_KHOAN_LOYALTY`, `UU_DAI_VOUCHER` | Liên quan hệ | BR-LOY03 | Tài khoản Loyalty phải có điểm hiện tại `>= DiemCanDoi` của voucher muốn đổi. | Xử lý trong Transaction của Stored Procedure `sp_DoiVoucherLoyalty` |
| **RB-REL-04** | Điều kiện đánh giá và đo InBody | `DANH_GIA_PT`, `CHI_SO_THE_HINH`, `CHI_TIET_BUOI_TAP` | Liên quan hệ | BR-SES02, BR-REV02 | Chỉ các buổi tập đã hoàn thành (tồn tại bản ghi trong `CHI_TIET_BUOI_TAP`) mới được phép nhập chỉ số InBody và gửi đánh giá sao. | Foreign Key tới `CHI_TIET_BUOI_TAP(MaBuoiTap)` kèm kiểm tra trạng thái buổi tập |

---

### 3.5. Bảng khóa ngoại liên phân hệ (Cross-Module Foreign Keys)
*Bảng danh mục các ràng buộc toàn vẹn tham chiếu vượt ranh giới giữa các phân hệ nghiệp vụ:*

| STT | Bảng nguồn (Chứa FK) | Cột khóa ngoại (FK) | Kiểu dữ liệu | Bảng đích (Chứa PK) | Cột khóa chính (PK) | Phân hệ nguồn | Phân hệ đích | Người phụ trách 2 phía | Xác nhận Jira |
| :--: | :--- | :--- | :---: | :--- | :--- | :---: | :---: | :---: | :---: |
| **1** | `LICH_HEN_PT` | `MaDK` | `INT` | `DANG_KY_GOI` | `MaDK` | PT & Lịch tập | Hội viên & Gói | Vỹ $\leftrightarrow$ Huy | Đã xác nhận |
| **2** | `LICH_HEN_SPA` | `MaCa` | `INT` | `CA_DAY` | `MaCa` | Spa & Dịch vụ | PT & Lịch tập | Huy $\leftrightarrow$ Vỹ | Đã xác nhận |
| **3** | `HOI_VIEN` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Hội viên | Chi nhánh | Huy $\leftrightarrow$ Mỹ | Đã xác nhận |
| **4** | `HOI_VIEN` | `MaNV` | `INT` | `NHAN_SU` | `MaNV` | Hội viên | Nhân sự | Huy $\leftrightarrow$ Mỹ | Đã xác nhận |
| **5** | `THE_HOI_VIEN` | `MaCN_Goc` | `INT` | `CHI_NHANH` | `MaCN` | Hội viên | Chi nhánh | Huy $\leftrightarrow$ Mỹ | Đã xác nhận |
| **6** | `LICH_SU_CHECKIN` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Check-in | Chi nhánh | Huy $\leftrightarrow$ Mỹ | Đã xác nhận |
| **7** | `LICH_SU_CHECKIN` | `MaThietBi` | `INT` | `THIET_BI` | `MaThietBi` | Check-in | Chi nhánh / Thiết bị | Huy $\leftrightarrow$ Mỹ | Đã xác nhận |
| **8** | `KY_THUAT_VIEN` | `MaKTV` | `INT` | `NHAN_SU` | `MaNV` | Spa (Chuyên biệt) | Nhân sự (Bảng cha) | Huy $\leftrightarrow$ Mỹ | Đã xác nhận |
| **9** | `LICH_HEN_SPA` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Spa | Chi nhánh | Huy $\leftrightarrow$ Mỹ | Đã xác nhận |
| **10** | `HUAN_LUYEN_VIEN` | `MaHLV` | `INT` | `NHAN_SU` | `MaNV` | PT (Chuyên biệt) | Nhân sự (Bảng cha) | Vỹ $\leftrightarrow$ Mỹ | Đã xác nhận |
| **11** | `LICH_HEN_PT` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | PT & Lịch tập | Chi nhánh | Vỹ $\leftrightarrow$ Mỹ | Đã xác nhận |
| **12** | `HOA_DON` | `MaHV` | `INT` | `HOI_VIEN` | `MaHV` | Hóa đơn | Hội viên | Quyên $\leftrightarrow$ Huy | Đã xác nhận |
| **13** | `HOA_DON` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Hóa đơn | Chi nhánh | Quyên $\leftrightarrow$ Mỹ | Đã xác nhận |
| **14** | `HOA_DON` | `MaNV` | `INT` | `NHAN_SU` | `MaNV` | Hóa đơn | Nhân sự | Quyên $\leftrightarrow$ Mỹ | Đã xác nhận |
| **15** | `CHI_TIET_HOA_DON` | `MaGoi` | `INT` | `GOI_DICH_VU` | `MaGoi` | Hóa đơn | Gói dịch vụ | Quyên $\leftrightarrow$ Huy | Đã xác nhận |
| **16** | `DANG_KY_GOI` | `MaHD` | `INT` | `HOA_DON` | `MaHD` | Gói dịch vụ | Hóa đơn | Huy $\leftrightarrow$ Quyên | Đã xác nhận |
| **17** | `TON_KHO` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Bán lẻ & Kho | Chi nhánh | Quyên $\leftrightarrow$ Mỹ | Đã xác nhận |
| **18** | `PHIEU_KHO` | `MaCN` | `INT` | `CHI_NHANH` | `MaCN` | Bán lẻ & Kho | Chi nhánh | Quyên $\leftrightarrow$ Mỹ | Đã xác nhận |
| **19** | `PHIEU_KHO` | `MaNV` | `INT` | `NHAN_SU` | `MaNV` | Bán lẻ & Kho | Nhân sự | Quyên $\leftrightarrow$ Mỹ | Đã xác nhận |
| **20** | `TAI_KHOAN_LOYALTY` | `MaHV` | `INT` | `HOI_VIEN` | `MaHV` | Loyalty | Hội viên | Quyên $\leftrightarrow$ Huy | Đã xác nhận |
| **21** | `CHI_TIEU_THANG_HOI_VIEN` | `MaHV` | `INT` | `HOI_VIEN` | `MaHV` | Loyalty (Phi chuẩn) | Hội viên | Quyên $\leftrightarrow$ Huy | Đã xác nhận |

---

### 3.6. Ma trận truy vấn x Bảng dữ liệu (CRUD / Access Matrix)
*Ma trận ánh xạ giữa 8 kịch bản trọng điểm (KB1 đến KB8) cùng các chức năng chính với các bảng dữ liệu trong hệ thống (Ký hiệu: **C** = Create, **R** = Read, **U** = Update, **D** = Delete):*

| Mã KB / Chức năng | Tên tác vụ nghiệp vụ | Tần suất thực thi (Bảng giả định) | Thời gian mục tiêu | `HOI_VIEN` | `THE_HV` | `DK_GOI` | `CHECKIN` | `LICH_PT` | `CT_BUOI` | `INBODY` | `DANHGIA` | `HOA_DON` | `CT_HD` | `TON_KHO` | `LOYALTY` | `DIEU_CHUYEN` | `NHAN_SU` |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **KB1** | Quét QR check-in vào cổng | 18.000 lượt/ngày (1,08-5,4/s) | < 50ms | `R` | `R` | `R` | **C** | | | | | | | | | | |
| **KB2** | Đặt lịch PT chống Overbooking | ~1.540 lượt/ngày (đỉnh tối) | < 100ms | `R` | | `R/U` | | **C** | | | | | | | | | `R` |
| **KB3** | Lập HĐ, trừ Voucher, tính Loyalty | 1.100 HĐ/ngày (~0,07 HĐ/s) | < 100ms | `R` | | `C` | | | | | | **C** | **C** | `U` | **U** | | `R` |
| **KB4** | Điều chuyển PT & tính hoa hồng | 4-8 lượt điều chuyển; chốt tháng | < 2s | | | | | | `R` | | | | | | | **C/U/R** | `R` |
| **KB5** | Báo cáo tỷ lệ lấp đầy & doanh thu | 24 lần đóng ca + 40-60 ad-hoc | < 200ms | | | | **R** | | | | | **R** | `R` | | | | |
| **KB6** | PT xem lịch dạy & xác nhận ca | 1.150 tra cứu + 1.540 xác nhận | < 100ms | `R` | | `U` | | `R/U` | **C** | **C** | | | | | | | `R` |
| **KB7** | HV xem lịch sử, chấm sao PT | 7.200 - 14.400 tra cứu; 620 sao | < 150ms | `R` | | `R` | **R** | `R` | `R` | `R` | **C** | | | | `R` | | `R` |
| **KB8** | Báo cáo doanh thu chuỗi 6 tháng | 1 lần/ngày + 5-10 lượt đầu tháng | < 1s | | | `R` | | | | | | **R** | **R** | | | | |
| **CN06** | Đặt / hủy lịch hẹn Spa | 180-240 lịch/ngày; 20-24 hủy | < 100ms | `R` | | `R` | | | | | | `R` | | | | | `R` |
| **CN11** | Bán lẻ F&B và trừ tồn kho quầy | 600-750 HĐ/ngày; 1.000 tra kho | < 100ms | `R` | | | | | | | | **C** | **C** | **R/U** | `U` | | `R` |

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
Xung đột khóa khi kiểm tra `COUNT(*) = 0` đồng thời gây lỗi ghi đè dữ liệu.
##### c) Đề xuất giải pháp tối ưu
Thiết lập **Filtered Unique Index** trên `LICH_HEN_PT (MaHLV, NgayTap, KhungGioBatDau) WHERE TrangThai IN ('DaDat', 'XacNhan')` kết hợp mức cô lập giao dịch `SERIALIZABLE` hoặc gợi ý khóa `WITH (UPDLOCK, HOLDLOCK)`.
##### d) Thực nghiệm đối chứng và Đánh giá kết quả
*(Kết quả chạy Concurrency Test với 50 luồng đồng thời)*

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
##### a) Đặt vấn đề và Phân tích tải truy vấn (Kèm bảng tần suất chi tiết)
- **Bảng phân tích tần suất chi tiết (Mục 8.2 KB6 Đặc tả):**
| Chỉ số đo lường | Công thức tính toán | Giá trị |
| :--- | :--- | :---: |
| Số lượt PT xem lịch dạy trên app | $384\text{ PT} \times 3\text{ lượt/ngày}$ | **~1.150** lượt/ngày |
| Số lượt xác nhận hoàn thành buổi tập | Bằng tổng số ca PT thành công | **~1.540** lượt/ngày |
| Số lượt đo và nhập InBody mỗi ngày | $4.320\text{ HV} / 7\text{ ngày}$ | **~617** lượt/ngày |
##### b) Phân tích Execution Plan & Xác định điểm nghẽn
`Key Lookup` trên bảng `CHI_SO_THE_HINH` khi lấy chỉ số lịch sử đo gần nhất của học viên.
##### c) Đề xuất giải pháp tối ưu
Tạo Filtered Index cho các ca dạy trong ngày và Composite Covering Index cho bảng InBody.
##### d) Thực nghiệm đối chứng và Đánh giá kết quả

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
