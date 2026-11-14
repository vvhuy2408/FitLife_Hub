# Task 1 — Script tạo bảng của Huy

Ngày thực hiện: 06/11/2026. Người kiểm tra chéo theo phân công: Vỹ; chưa có kết quả review của Vỹ.

Xem [hướng dẫn cài và thử lịch Spa](../04-procedure-function/huong-dan-lich-spa.md) để nạp danh mục và kiểm tra phân công KTV.

## 1. File bàn giao

- [tables-hoi-vien.sql](tables-hoi-vien.sql): tạo 9 bảng, 9 PK, 3 UNIQUE constraint, 12 CHECK, 8 DEFAULT và 4 unique filtered index bảo đảm nghiệp vụ.
- [foreign-keys-hoi-vien.sql](foreign-keys-hoi-vien.sql): bổ sung 19 FK, kiểm tra cả dữ liệu đã có bằng `WITH CHECK`.
- [test-schema-hoi-vien.ps1](../../scripts/test-schema-hoi-vien.ps1): tự tạo CSDL kiểm tra riêng, chạy thử cấu trúc/ràng buộc rồi xóa đúng CSDL vừa tạo.

Chín bảng gồm `HOI_VIEN`, `THE_HOI_VIEN`, `GOI_DICH_VU`, `DANG_KY_GOI`, `LICH_SU_CHECKIN`, `KY_THUAT_VIEN`, `CHUYEN_MON`, `KTV_CHUYEN_MON`, `LICH_HEN_SPA`.

Nguồn thiết kế: [báo cáo chung, mục 3.4, 4.1.1 và 4.2](../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md), [quy ước triển khai](../../docs/quan-ly/ke-hoach/quy-uoc-trien-khai-giai-doan-2.md) và [Task mức vật lí trên Drive](https://docs.google.com/document/d/1h3XpW390-X94S38uXVKm8uXky6ogvPOZkra0vC9Hn1M), đọc lại ngày 06/11/2026.

## 2. Thứ tự chạy để ghép bài

1. Trong SSMS, chọn CSDL thử mới do nhóm chuẩn bị. Script từ chối chạy trong các CSDL hệ thống.
2. Chạy `tables-hoi-vien.sql`. File này chưa cần bảng của thành viên khác.
3. Chạy đủ file tạo bảng của Mỹ, Quyên và Vỹ.
4. Chạy `foreign-keys-hoi-vien.sql`, rồi các file FK còn lại theo hướng dẫn ghép của Quyên.

- Mỹ cung cấp `CHI_NHANH(MaCN)`, `NHAN_SU(MaNV)`, `THIET_BI(MaThietBi)`.
- Quyên cung cấp `HOA_DON(MaHD)`.
- Vỹ cung cấp `CA_DAY(MaCa)`. Danh mục `CHUYEN_MON` thuộc Spa.
- Các cột đích trên phải là `INT`, có PK/UNIQUE phù hợp. Khi thiếu bảng, file FK báo lỗi trước khi thêm bất kỳ FK nào.
- Mỗi file dùng một transaction; lỗi thực thi trong transaction sẽ rollback phần của file đó. Không chạy bên trong transaction đang mở.
- Đây là script tạo mới một lần. Nếu chạy lại, script báo lỗi để tránh che giấu khác biệt cấu trúc; không tự xóa hoặc sửa bảng đang có.
- FK dùng hành vi `NO ACTION` mặc định: không tự xóa/sửa dây chuyền dữ liệu lịch sử.

## 3. Cấu trúc đã bảo đảm gì?

- Hội viên có PK tự tăng, SĐT/CCCD duy nhất, giới tính hợp lệ và đủ 16 tuổi tại ngày đăng ký theo UTC+7. Mốc đăng ký được lưu UTC; kiểm tra tuổi không phụ thuộc ngày chạy script.
- Email có thể NULL ở nhiều hội viên; email có giá trị phải duy nhất. Không dùng UNIQUE constraint thông thường cho email tùy chọn.
- Mã QR duy nhất và mỗi hội viên có tối đa một thẻ `DangHoatDong`; được giữ nhiều thẻ `Khoa` trong lịch sử.
- Gói Trọn gói có thời hạn 1/3/6/12 tháng, PT có 12/24/36 buổi; các cột không áp dụng phải NULL. Giá gói phải dương.
- Đăng ký có đúng một trong hai mẫu quyền lợi: có ngày hết hạn và không có chi nhánh/số buổi; hoặc có chi nhánh/số buổi và không có ngày hết hạn. Số buổi còn lại nằm trong `[0, SoBuoiTong]`; ngày hết hạn không trước ngày bắt đầu.
- `KTV_CHUYEN_MON` có PK ghép `(MaKTV, MaChuyenMon)`. `MaKTV` không tự tăng vì dùng chung mã nhân sự.
- `KY_THUAT_VIEN.TrangThai` chỉ nhận `DangLamViec` hoặc `DaNghiViec`, mặc định `DangLamViec` theo `RB-DOM-22`; thống nhất miền với HLV trong báo cáo.
- Spa chỉ dùng trạng thái `DaDat`, `DaHoanThanh`, `DaHuy`. Lịch hủy phải có `ThoiDiemHuy`; lịch chưa hủy để NULL.
- KTV không có hai lịch chưa hủy cùng ngày/ca. Mỗi hóa đơn có tối đa một lịch Spa chưa hủy; `DaHoanThanh` vẫn chiếm ca/vé, chỉ `DaHuy` mới giải phóng.
- Bốn unique filtered index là ràng buộc của cấu trúc ban đầu, phải giữ trong cả hai bản đo trước/sau tối ưu. [Tài liệu Microsoft về filtered index](https://learn.microsoft.com/en-us/sql/relational-databases/indexes/create-filtered-indexes) giải thích cơ chế lọc các dòng được lập chỉ mục.

## 4. Quy tắc còn cần procedure, trigger hoặc phân quyền

Các quy tắc dưới đây chưa được bảo đảm đầy đủ bằng hai file DDL. Đây là danh sách chuyển tiếp, không phải kết quả đã triển khai.

- `BR-MBR02`: xác nhận nhân sự tiếp nhận có vai trò lễ tân; FK hiện chỉ kiểm tra nhân sự tồn tại.
- `BR-MBR04`: chỉ kích hoạt/cấp thẻ sau khi đã thanh toán ít nhất một đăng ký gói. Unique index chỉ bảo đảm tối đa một thẻ hoạt động.
- `BR-CHK01–04`, `BR-MBR05`, `RB-REL-01`: xác thực QR/thẻ hoạt động, gói đúng loại/còn hiệu lực, ngày bắt đầu và chi nhánh PT trước khi mở cổng/ghi log; lấy chi nhánh từ thiết bị cổng hợp lệ. Ghi đúng một log cho lượt mở cổng thành công; không giới hạn số lần vào/ngày, không có check-out và không trừ buổi PT khi check-in.
- `RB-REL-17`, `BR-PKG01/03/07`: đối chiếu mẫu đăng ký với loại gói thực tế; vé Spa không tạo đăng ký. Chốt `NgayHetHan` bằng thời hạn gói và `SoBuoiTong`/`SoBuoiConLai` bằng định mức PT tại lúc mua. Các cột này được lưu, không phải computed column vì cần dữ liệu bảng khác hoặc lịch sử.
- `BR-PKG03/04/07`: gia hạn tạo đăng ký mới, không sửa quyền lợi đăng ký cũ; không đổi loại/thời hạn/định mức mã gói đã dùng. Cập nhật trạng thái hết hiệu lực theo loại gói; không dùng hạn theo tháng cho PT.
- `BR-PKG05`, `BR-BILL05/08`: gia hạn online yêu cầu thẻ hoạt động, hóa đơn hợp lệ và đúng một đăng ký. Tạo đăng ký cùng giao dịch thanh toán; hội viên phải khớp hóa đơn và số đăng ký phải khớp số đơn vị gói bán. Phối hợp Quyên; không đặt UNIQUE riêng trên `DANG_KY_GOI.MaHD` vì hóa đơn tại quầy có thể tạo nhiều đăng ký.
- `BR-PT06`, `RB-REL-10`: Vỹ và Huy phối hợp giảm đúng một buổi khi hoàn thành lần đầu, trong cùng transaction với lịch/chi tiết buổi và phần hoa hồng liên quan. Đặt/hủy lịch không thay đổi bộ đếm; CHECK không chứng minh bộ đếm khớp lịch sử.
- `BR-SPA02/03`, `RB-REL-04`: khi nhận lịch, KTV phải đang `DangLamViec`, công tác đúng chi nhánh vào ngày hẹn và ca có độ dài 60 phút; bảo vệ cả đường sửa lịch sử công tác/ca. Trước khi chuyển sang `DaNghiViec`, phải xử lý các lịch sắp tới còn `DaDat`; không tự xóa lịch hoặc quyền lợi vé. CHECK chỉ bảo đảm miền trạng thái, chưa kiểm tra điều kiện nhận lịch/chuyển trạng thái; cần procedure/trigger và khóa phù hợp. Trạng thái hiện tại không phủ nhận lịch sử đã phát sinh.
- `BR-SPA01/04`, `RB-REL-05(a)`: vé đã thanh toán trước, hóa đơn riêng chỉ có vé Spa, đúng hội viên/chi nhánh; bảo vệ sửa/xóa hóa đơn, dòng vé và loại gói liên quan. Unique index mới bảo đảm phần không dùng trùng vé.
- `BR-SPA05`, `RB-REL-16`: kiểm tra hủy trước giờ bắt đầu ca ít nhất hai giờ bằng `CA_DAY.GioBatDau`, quy đổi UTC+7 và ghi thời điểm hệ thống. CHECK về `ThoiDiemHuy` chỉ bảo đảm mẫu NULL, không kiểm tra mốc hai giờ hoặc đường chuyển trạng thái.
- Các tác vụ tra cứu/thông báo (`BR-MBR06/07`, `BR-CHK05`, `BR-PKG06`, `BR-SPA07`) và phân quyền theo người gọi vẫn cần truy vấn/procedure/API. DDL không bảo đảm quyền truy cập, gửi thông báo hay mục tiêu phản hồi 50 ms.

## 5. Điểm cần giữ rõ khi review

- Huy yêu cầu thống nhất miền công tác HLV/KTV là `DangLamViec` và `DaNghiViec` ngày 06/11/2026. Script KTV đã thêm CHECK; script HLV do Vỹ thực hiện, không nằm trong lần sửa này. Hai bảng vẫn giữ riêng, không chuyển trạng thái sang bảng `NHAN_SU`.
- Báo cáo có định mức 4 KTV/chi nhánh. Việc bắt buộc đủ đúng bốn người ở mọi thời điểm vẫn là điểm mở của tài liệu Task; chưa triển khai trigger đếm người.
- Thứ tự gia hạn khi hội viên có nhiều đăng ký Trọn gói đồng thời cần nhóm chốt khi viết procedure. DDL không tự chọn đăng ký nối tiếp.
- `LICH_SU_CHECKIN` hiện giữ PK đơn `MaCheckIn` theo thiết kế. Partition theo tháng và cách tổ chức PK/index khi partition cần xử lý riêng ở `sql/03-partition/`, chưa được xem là đã triển khai.
- Bộ tám bảng không có computed column theo mục 4.2. Không đổi các giá trị chốt khi mua hoặc bộ đếm PT thành computed column.

## 6. Kiểm tra đã thực hiện

- Cả hai file SQL qua bộ phân tích `TSql160Parser` của Microsoft ScriptDom, không có lỗi cú pháp SQL Server 2022.
- Đã chạy script trên CSDL thử riêng bằng SQL Server `17.0.1145.4` (SQL Server 2025 Standard Developer), compatibility level `160`.
- Bộ kiểm thử schema tạo được 9 bảng; xác nhận 19 FK và 12 CHECK đều bật, được tin cậy; có 4 unique filtered index.
- Đạt 63 ca dữ liệu: trường hợp hợp lệ/bị từ chối, tuổi tại sinh nhật/UTC+7/năm nhuận, trùng định danh, mẫu NULL, thẻ thay thế, số buổi PT, trạng thái Spa, hủy/đặt lại, từng FK tham chiếu mã không tồn tại và bốn ca trạng thái KTV (mặc định, chấp nhận `DaNghiViec`, từ chối giá trị ngoài miền, từ chối NULL).
- Đã thử lỗi thiếu bảng phụ thuộc và chạy lại file; không có FK cài dở khi thiếu bảng, không để transaction mở sau các lần chạy lại.
- CSDL thử được xóa sau kiểm tra. Các bảng ngoài phần Huy chỉ là bảng giả có PK để thử FK, chưa phải SQL của thành viên khác.
- Chưa thử trực tiếp trên engine SQL Server 2022, chưa ghép bộ SQL thật cả nhóm, chưa chạy procedure/trigger, tranh chấp đồng thời hoặc đo hiệu năng. Compatibility level 160 không thay thế kiểm thử trên engine 2022.

Chạy lại kiểm tra bằng PowerShell ở thư mục gốc repository; cần tài khoản Windows có quyền tạo/xóa CSDL thử:

```powershell
./scripts/test-schema-hoi-vien.ps1 -ServerInstance localhost
```

Bước tiếp theo: Vỹ review hai file DDL với báo cáo, rồi Quyên ghép cùng file tạo bảng/FK thật của ba thành viên còn lại.
