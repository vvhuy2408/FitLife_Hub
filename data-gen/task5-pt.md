# Task 5 — Vỹ: dữ liệu nhỏ PT, ca và lịch tập

Phiên bản task5-pt-v2, cập nhật 10/11/2026 theo review Huy do người dùng cung cấp: kiểm tra chức vụ PT và duy nhất dòng giá bán. Phạm vi theo “Task mức vật lí.docx”: nhận mã Mỹ/Huy rồi nạp dữ liệu thuộc phần Vỹ để thử đặt PT. Người dùng xác nhận **chưa có mã dữ liệu nền**, nên các script để tham số NULL và dừng đến khi điền mã thật. Chưa nạp dữ liệu vào CSDL chung.

## 1. Sản phẩm và thứ tự nạp

| Bước | File | Cần có trước | Dữ liệu được thêm |
| :--- | :--- | :--- | :--- |
| 1 | [task5-pt-danh-muc.sql](task5-pt-danh-muc.sql) | Chi nhánh, hai nhân sự PT và lịch sử công tác do Mỹ chuẩn bị; ngày thử đã thống nhất. | Tối đa 2 HUAN_LUYEN_VIEN, 1 CHUYEN_MON, 2 HLV_CHUYEN_MON có chứng chỉ mô phỏng và 2 CA_DAY. |
| 2 | [task5-pt-lich.sql](task5-pt-lich.sql) | Kết quả bước 1; hai hội viên và hai đăng ký GoiPT do Huy chuẩn bị sau hóa đơn Quyên. | Đúng 1 lịch DaDat của HV_B/DK_B với PT_A tại ca 18–19 giờ; ca 17–18 giờ để trống. |

Hai script chạy độc lập, mỗi file có transaction riêng. Bước 1 có thể chạy trước khi Huy có đăng ký. Nếu bước 2 bị từ chối, dữ liệu bước 1 đã nạp vẫn được giữ; không tự xóa danh mục dùng chung. Không chạy script trong transaction đang mở.

Trong Word có tiến độ Huy nhắc các file task5-hoi-vien-goi.sql, task5-dang-ky-the-checkin.sql và các hội viên PT_A/PT_B. Tại lần đọc này các file đó chưa có ở working tree nhánh Vỹ; chưa đối chiếu được mã/phiên bản thực tế. Script Vỹ nhận mã qua tham số, không suy ID từ tên hoặc dùng mã 1/2 của bộ kiểm tra công cụ.

## 2. Mã cần nhận và cách điền

### Bước 1 — Nhận từ Mỹ

Sao chép task5-pt-danh-muc.sql thành bản chạy, chọn đúng CSDL thử đã ghép schema theo [Final.sql](../sql/01-schema/Final.sql), rồi điền bốn biến ở đầu file:

| Biến | Ý nghĩa |
| :--- | :--- |
| MaNVPT_A, MaNVPT_B | Hai MaNV khác nhau do Mỹ chỉ định là nhân sự PT; script dùng chúng làm MaHLV, không tạo NHAN_SU. |
| MaCN | Chi nhánh tổ chức buổi tập. |
| NgayTap | Ngày nghiệp vụ dùng trong cả hai script, đã thống nhất với lịch sử công tác và đăng ký. |

Yêu cầu: hai nhân sự tồn tại, có **chức vụ PT** và đã vào làm vào ngày thử; mỗi người có đúng một khoảng công tác bao phủ ngày đó tại MaCN. Script nối NHAN_SU.MaChucVu với CHUC_VU.MaChucVu và yêu cầu TenCV = N'PT', không cố định mã chức vụ bằng 3. Nhân sự lễ tân/bán hàng vẫn bị từ chối dù có công tác hợp lệ. Không lấy MaCN_HienTai thay cho lịch sử khi thử ngày trong quá khứ. Chi nhánh mở cửa đủ 17–19 giờ. Nhân sự đang là KTV hoặc hồ sơ HLV đã nghỉ không được tự đổi thành HLV đang làm.

Lỗi 53215 dừng bước danh mục khi chức vụ thiếu/sai. Bước lịch cũng kiểm lại chức vụ, báo lỗi 54104 để chặn hồ sơ HLV sai đã tồn tại từ bản cũ. Script không tự đổi chức vụ nhân sự hoặc xóa hồ sơ HLV tạo sai trước đó; những dòng đó cần nhóm kiểm tra riêng.

Script tạo hạng Junior cho HLV mới; hồ sơ đã có được giữ nguyên nếu hạng/trạng thái hợp lệ. Chuyên môn mẫu là “Task 5 - Huấn luyện cá nhân”, loại PT. Chứng chỉ ghi rõ mô phỏng, ngày cấp 01/01/2026; đây là dữ liệu đồ án, không phải xác nhận chứng chỉ thật. Chứng chỉ có sẵn phải không rỗng, ngày cấp không NULL và không sau ngày nhập theo UTC+7; script không sửa đè.

Ca chuẩn là 17:00–18:00 và 18:00–19:00, đúng 60 phút, được tiếp giáp. Nếu đã có đúng một ca cùng cả giờ bắt đầu/kết thúc thì dùng lại mã đó; nếu trùng danh mục hoặc có ca khác chồng giờ thì dừng để nhóm kiểm tra. Không chọn mã tùy ý bằng TOP hoặc chỉ theo tên ca.

Lưu toàn bộ Results, đặc biệt MaHLV_A, MaHLV_B, MaChuyenMon, **MaCa_17, MaCa_18**, MaCN và NgayTap. Hai cột mã ca này sẽ được điền vào biến **MaCa17, MaCa18** của bước 2; khác nhau ở dấu gạch dưới trong nhãn kết quả.

### Bước 2 — Nhận từ Huy

| Biến | Ý nghĩa |
| :--- | :--- |
| MaHLV_A, MaHLV_B, MaCN, NgayTap | Mã và ngày từ bước 1, không tự đổi nhân sự hoặc ngày. |
| MaCa17, MaCa18 | Mã ca thật từ MaCa_17/MaCa_18 ở Results bước 1. |
| MaHV_A, MaDK_A | Hội viên A và đăng ký PT thuộc chính hội viên A. |
| MaHV_B, MaDK_B | Hội viên B khác A và đăng ký PT thuộc chính hội viên B, khác DK_A. |

Nhận kèm MaGoi, MaHD, trạng thái, ngày bắt đầu, tổng buổi và số buổi còn lại để đối soát. Hai đăng ký phải là GoiPT/DangHoatDong, đúng chủ/chi nhánh, đã bắt đầu vào NgayTap, NgayHetHan NULL, có hóa đơn và **đúng một dòng CHI_TIET_HOA_DON cho cặp (MaHD, MaGoi)** của từng đăng ký. Tổng buổi khớp định mức gói; số buổi còn lại khớp tổng trừ số buổi đã hoàn thành.

Lỗi 54118 dừng bước lịch khi nguồn giá có 0 hoặc nhiều hơn 1 dòng, kể cả các dòng trùng cùng đơn giá. Kiểm tra này được thực hiện cho cả DK_A và DK_B trong transaction, trước INSERT lịch; không chọn tùy ý một giá bằng MIN/TOP. Bản ghi thiếu/trùng cần Huy/Quyên đối soát để KB6 xác định được giá bán; script Vỹ không sửa chi tiết hóa đơn hoặc thêm chỉ mục vào schema của Quyên.

DK_A cần còn ít nhất một buổi khả dụng để thử đặt thành công. **DK_B cần vẫn còn ít nhất một buổi khả dụng sau lịch được nạp**, để ca thử trùng hội viên không bị lẫn với hết giữ chỗ. Với đăng ký mới không có lịch khác, DK_B phải còn ít nhất 2 buổi. Bộ Huy PT_A/PT_B 12 buổi có thể dùng khi các điều kiện khác khớp; đây chưa phải xác nhận đã nhận mã.

File dùng INSERT cho lịch chuẩn bị dữ liệu, không gọi thủ tục đặt lịch chưa có. Đây là nạp bộ đầu của Task 5, không phải kiểm thử việc đặt lịch đồng thời hoặc phân quyền. Các ràng buộc liên bảng chưa có trong DDL được script kiểm tra trước ghi.

## 3. Trạng thái sau nạp và ca thử

| Ca / tài nguyên | Trạng thái sau nạp |
| :--- | :--- |
| NgayTap, ca 17–18 | PT_A/PT_B và HV_A/HV_B đều trống. |
| NgayTap, ca 18–19 | Đúng một lịch DaDat của HV_B/DK_B với PT_A; PT_B và HV_A trống. |
| Số buổi | Không đổi. DK_B tăng một lịch giữ chỗ khi thêm mới; không tạo chi tiết buổi, InBody, đánh giá hoặc hoa hồng. |

Bước 2 xuất mã lịch bận, số dòng thêm/tái dùng, số buổi trước/sau, số lịch DaDat và ba bộ tham số:

| Mục tiêu | Đầu vào thử sau nạp | Kết quả mong đợi khi có thủ tục thật |
| :--- | :--- | :--- |
| Đặt thành công | HV_A, DK_A, PT_A, MaCN, NgayTap, MaCa17 | Thêm 1 DaDat, chưa trừ buổi. |
| Trùng PT | HV_A, DK_A, PT_A, MaCN, NgayTap, MaCa18 | Từ chối vì PT_A đã có lịch với HV_B. |
| Trùng hội viên | HV_B, DK_B, PT_B, MaCN, NgayTap, MaCa18 | Từ chối vì HV_B đã có lịch với PT_A; DK_B vẫn còn khả dụng. |

Ba phép thử dùng **cùng bộ đầu**, không mặc định chạy nối tiếp mà không khôi phục: sau khi thử đặt thành công, ca 17 không còn trống. Dùng [kiểm tra đầu vào KB2](../sql/06-benchmark/kb2-kiem-tra-dau-vao.sql) và [chụp trạng thái](../sql/06-benchmark/pt-chup-trang-thai.sql) ngoài phần đo; lệnh gọi thủ tục và cách khôi phục theo [hướng dẫn Task 3](../sql/06-benchmark/huong-dan-task3-pt.md).

Bộ tối thiểu này chưa chuẩn bị mọi biến thể Task 3: hết buổi, tranh buổi cuối, buổi hoàn thành, lịch hủy, InBody hoặc dữ liệu lỗi cô lập. Khi cần các luồng đó phải có bộ đầu riêng và đối soát tương ứng; không sửa bộ đếm để giả tạo lịch sử. Word nhắc PT_HET_BUOI của Huy cần 12 buổi hoàn thành và hoa hồng phối hợp Mỹ; phần tùy chọn đó chưa được triển khai trong phạm vi nạp để thử đặt PT lần này.

## 4. Chạy lại và bảo toàn dữ liệu

- Bước 1 dùng lại hồ sơ, chuyên môn, chứng chỉ và ca đúng điều kiện; không sửa giá trị đã có, không thêm dòng danh mục trùng khi chạy lại.
- Bước 2 dùng lại đúng một lịch có đủ mã và trạng thái DaDat phù hợp bộ thử. Số dòng/khóa giữ nguyên, không trừ số buổi. Lịch đã hủy/hoàn thành không được tự reset về DaDat.
- Nếu ca trống đã có lịch, ca bận đã có lịch khác, dữ liệu nguồn sai hoặc không còn đủ buổi để giữ đúng mục tiêu thử, script dừng và rollback phần nạp của file đó. Không xóa/đổi lịch hoặc quyền lợi của thành viên khác để làm bộ dữ liệu đạt.
- Lưu phiên bản/hash bản chạy và Results; mã tự tăng có thể có khoảng trống sau lỗi/rollback. Không chọn MAX(mã), reseed hoặc coi mã ví dụ là mã thật.

## 5. Kiểm tra công cụ đã thực hiện

- Ngày 10/11/2026, bản v2 sau review Huy: [test-task5-pt.ps1](../scripts/test-task5-pt.ps1) chạy đạt **18 kiểm tra** trên SQL Server 2022 Express 16.0.1210.3, compatibility level 160. Dùng DDL từ Final.sql và dữ liệu tổng hợp trong CSDL GUID riêng; CSDL thử đã được xóa sau lượt chạy.
- Giữ 12 kiểm tra trước: thiếu mã bị chặn; ca chồng gây rollback cả danh mục vừa thêm; nạp danh mục/lịch lần đầu; chạy lại giữ nguyên mã/giá trị; ca 17 trống/ca 18 đúng lịch bận; số buổi không giảm; sai chủ, sai công tác chi nhánh, lịch ngoại lai, lịch đã hủy/hoàn thành đều bị từ chối và không đổi dữ liệu đã có.
- Thêm 6 kiểm tra theo review: lễ tân có công tác hợp lệ không được tạo hồ sơ PT; hồ sơ HLV đã có nhưng chức vụ sai bị chặn khi chạy lại danh mục và khi nạp lịch; nguồn giá 0 dòng, 2 dòng khác giá, 2 dòng cùng giá đều bị chặn trước nạp lịch. Đối soát cả nhân sự, chức vụ, hóa đơn và chi tiết hóa đơn để xác nhận script không tự sửa nguồn sai.
- Hai file SQL qua TSql160Parser cho cú pháp SQL Server 2022; kiểm tra cú pháp PowerShell, bảng/liên kết Markdown và git diff --check. Kiểm tra cô lập không chứng minh dữ liệu thật của nhóm đã liên kết đúng hoặc thủ tục đặt lịch/phân quyền/đồng thời đã hoạt động.

Công cụ kiểm tra chỉ tạo/xóa CSDL có tên GUID riêng cho chính lượt chạy, cần quyền CREATE/DROP DATABASE. Khi cần chạy lại, từ gốc repo dùng:

```powershell
.\scripts\test-task5-pt.ps1 -ServerInstance '.\SQLEXPRESS'
```

Tên instance trên là môi trường đã kiểm tra, không phải CSDL hoặc instance được nhóm mặc định sử dụng. Công cụ thay các mã NULL bằng mã tổng hợp trong bộ nhớ, không sửa script nguồn hoặc nạp dữ liệu vào CSDL nhóm.

## 6. Bàn giao và giới hạn

Vỹ bàn giao script, ngày thử, MaCN, hai mã PT, mã chuyên môn/chứng chỉ, hai mã ca, MaHV/MaDK tham chiếu, mã lịch bận và ba bộ tham số thử. Huy tổng hợp các mã/thứ tự nạp chung; phần hoàn thành/hoa hồng phối hợp Mỹ khi cần. Ngày gửi, nhận xét và xác nhận nhóm chỉ điền theo thực tế.

Chưa có mã thật để nạp vào CSDL chung. Kiểm tra cú pháp hoặc kiểm tra công cụ cô lập không chứng minh đã tích hợp bộ dữ liệu nhóm, đã chạy thủ tục nghiệp vụ hoặc đã đo hiệu năng. Không sửa báo cáo, sơ đồ, dữ liệu Mỹ/Huy/Quyên hoặc thực hiện task thủ tục/tối ưu trong phần việc này.
