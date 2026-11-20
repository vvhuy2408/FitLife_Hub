# Task 7 — Chức năng bổ sung và quyền của Huy

Phiên bản `task7-hoi-vien-v1`, ngày 20/11/2026. Phạm vi thẻ Jira: CN01, CN04–CN07 và phối hợp gia hạn CN03. Nguồn: [Task mức vật lí](https://docs.google.com/document/d/1h3XpW390-X94S38uXVKm8uXky6ogvPOZkra0vC9Hn1M/edit), phần Huy 23–29/11; BR/RB lấy theo [báo cáo](../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md), không lấy hướng dẫn cũ về chuyên môn HLV làm thiết kế hiện hành.

## Phần đã triển khai

- CN01: [đăng ký hội viên và quản lý thẻ](task7-hoi-vien-the.sql). Hồ sơ bắt buộc, đủ 16 tuổi, SĐT/CCCD/email duy nhất; đúng lễ tân và công tác tại chi nhánh hoạt động. Hồ sơ và Loyalty Silver 0 điểm được ghi trong một transaction. Chưa có đăng ký gói đã thanh toán thì không cấp/mở thẻ. Khóa thẻ không xóa lịch sử; muốn cấp lại thì khóa thẻ cũ trước. Chỉ tối đa một thẻ hoạt động.
- CN03: dùng lại [thanh toán gói của Quyên](sp-thanh-toan-goi-hoa-don.sql) gọi [tạo đăng ký của Huy](sp-tao-dang-ky-goi-hoi-vien.sql), không viết thêm luồng thanh toán riêng. Thẻ khóa bị từ chối gia hạn Online, cả hóa đơn/đăng ký/Loyalty rollback. Gia hạn thành công tạo đăng ký mới, giữ gói cũ; Trọn gói nối sau ngày hết hạn, PT ghi số buổi mới riêng.
- CN04: `dbo.sp_DanhSachCheckInTheoGio` trả danh sách chi tiết và tổng theo giờ. Khoảng giờ VN `[TuGio,DenGio)`, cho phép `DenGio=24`; chuyển sang UTC trước khi lọc `GioVao`. Số lượt và số hội viên riêng biệt không phải số người đang hiện diện vì hệ thống không có check-out.
- CN05: `dbo.sp_HoiVienCanChamSoc` trả một dòng/đăng ký đang có hiệu lực, cờ `SapHet` và `LauNgayChuaQuayLai`. Trọn gói sắp hết trong `[hôm nay,hôm nay+7]`; PT còn 1–3 buổi. Đã từng đến thì từ 30 ngày không check-in; chưa từng đến thì gói đang hiệu lực đã bắt đầu trên 30 ngày. Lần check-in cuối lấy toàn chuỗi để tránh gọi nhầm người vừa tập ở chi nhánh khác. Trọn gói chăm sóc theo chi nhánh hồ sơ; PT theo chi nhánh đăng ký. Đây là cách xác định phạm vi của v1 cần nhóm giữ thống nhất khi ghép báo cáo.
- CN06: dùng lại đặt/đổi/hủy Spa và trigger bảo vệ phân công hiện có. Thêm tra ca trống theo dịch vụ/ngày/chi nhánh và lịch riêng hội viên. Danh sách ca là thông tin tại thời điểm đọc; thủ tục đặt vẫn kiểm tra lại trong transaction. Đổi lịch truyền `@MaLichSpa` hiện tại vào chính thủ tục đặt. Vé đã hoàn thành vẫn không được dùng lại; hủy đúng hạn giải phóng vé.
- CN07: `dbo.sp_TraCuuTinhTrangGoi` nhận đúng một MaHV/SĐT/CCCD/QR, trả hồ sơ/thẻ và tất cả đăng ký, trạng thái hiệu lực và số buổi PT khả dụng sau giữ chỗ. Lễ tân tra toàn chuỗi theo BR-MBR07. Tìm tên sơ bộ dùng lại `dbo.sp_TimHoiVienBanGoi` của Quyên qua lớp gọi đã phân quyền; role mới không được cấp thủ tục tìm tên này tự động.
- KB7: `dbo.sp_XemLichSuHoiVien` trả bốn result set theo thứ tự check-in, buổi PT/đánh giá, InBody, đăng ký gói. Giữ một dòng/buổi, tách InBody để không nhân dòng. Ba nhánh lịch sử có lọc `[TuNgayVN,DenNgayVN)`; đăng ký là snapshot toàn bộ tại trạng thái hiện tại.

QR ở tầng SQL là định danh duy nhất `NEWID()` cho thẻ. Cơ chế QR động/token và xác thực thiết bị ở ứng dụng cần lớp API; SQL không tự sinh token động. Hệ thống không có bảng danh tính ứng dụng: bộ quyền SQL dưới đây yêu cầu ánh xạ user riêng.

## Thứ tự cài cho Quyên

Trên CSDL thử đã có `Final.sql`, danh mục Silver, hội viên/gói, nhân sự/công tác, cổng, KTV/ca và chuyên môn Spa:

```powershell
# Từ thư mục gốc repo; thay CSDL_Thu bằng tên thật.
sqlcmd -S localhost -E -C -d CSDL_Thu -I -b -f 65001 `
  -i sql/04-procedure-function/cai-task7-hoi-vien.sql
```

[Bộ cài](cai-task7-hoi-vien.sql) gọi lại phần Huy/Quyên hiện có trước, rồi cài ba file mới theo thứ tự: [hội viên/thẻ](task7-hoi-vien-the.sql), [tra cứu](task7-tra-cuu-hoi-vien.sql), [quyền](task7-quyen-hoi-vien.sql). Dùng `CREATE OR ALTER`, không tự tạo CSDL, login, SQL user, job hoặc ánh xạ danh tính thật. Không nạp fixture thử vào CSDL nhóm.

## Quyền và cách gọi

`hv_api` thuộc dbo, dùng ownership chain khi gọi SP nội bộ. `dbo.HV_DANH_TINH_SQL` ánh xạ SID của database user đang gọi vào hội viên, nhân viên hoặc cổng. Helper lấy danh tính bằng `USER_ID()` và không được cấp quyền gọi trực tiếp. Không dùng `EXECUTE AS OWNER`, không lấy MaHV/MaNV/cổng do client tự khai làm danh tính.

- `flh_task7_hoi_vien`: xem gói/lịch sử/lịch Spa của chính mình, tìm ca trống, đặt/đổi/hủy Spa. Dùng cùng tên role với bộ PT để hai bộ quyền ghép được; DBA ánh xạ cả hai bảng danh tính nếu dùng cả `pt_api` và `hv_api`.
- `flh_task7_le_tan`: tạo hồ sơ, quản lý thẻ, tra cứu định danh toàn chuỗi. Chức vụ thực phải là LeTan; chi nhánh tạo hồ sơ lấy từ đúng một nơi công tác hiện hành, client không được chọn chi nhánh/người lập khác.
- `flh_task7_quan_ly_hoi_vien`: CN04/CN05. Quản lý chỉ xem chi nhánh đang công tác; giám đốc có thể chọn chi nhánh ở CN04 hoặc toàn chuỗi ở CN05. Chức vụ và công tác kiểm lại ở mỗi lần gọi.
- `flh_task7_cong`: chỉ `hv_api.sp_CheckIn @MaQR`; cổng lấy từ mapping SQL, không nhận MaThietBi ở điểm gọi.
- Các role bị từ chối SELECT/DML trực tiếp bảng nghiệp vụ/danh tính và EXECUTE các SP dbo liên quan. Không cấp cả schema, không cấp db_owner/sysadmin để chứng minh quyền. Tránh ghép thêm role có quyền rộng ngoài phạm vi đã kiểm thử.

Ví dụ DBA ánh xạ một SQL user đã được tạo cho hội viên, thay tên/mã thật:

```sql
INSERT dbo.HV_DANH_TINH_SQL(PrincipalSid,Loai,MaHV)
SELECT sid,'HoiVien',123 FROM sys.database_principals WHERE name=N'login_hoi_vien_da_tao';
ALTER ROLE flh_task7_hoi_vien ADD MEMBER login_hoi_vien_da_tao;
```

Ví dụ gọi bằng đúng user đã ánh xạ:

```sql
-- Hội viên: không nhận MaHV của người khác.
EXEC hv_api.sp_XemGoiCuaToi;
EXEC hv_api.sp_XemLichSuHoiVien @TuNgayVN='20261101',@DenNgayVN='20261201';
EXEC hv_api.sp_TraCuuCaSpa @MaCN=1,@MaChuyenMon=1,@NgayHen='20261125';
DECLARE @Lich INT;
EXEC hv_api.sp_DatLichHenSpa @MaHD=123,@MaKTV=37,@MaChuyenMon=1,
 @NgayHen='20261125',@MaCa=1,@MaLichSpa=@Lich OUTPUT;
EXEC hv_api.sp_HuyLichHenSpa @MaLichSpa=@Lich;

-- Lễ tân: khai báo biến OUTPUT khi cần lấy mã hội viên/thẻ.
DECLARE @HV INT;
EXEC hv_api.sp_DangKyHoiVien N'Nguyễn Văn A','0981234567','079123456789',
 '20000101',N'Nam',NULL,@HV OUTPUT;
EXEC hv_api.sp_QuanLyTheHoiVien @MaHV=@HV,@ThaoTac='CAP'; -- chỉ sau khi đã mua gói
EXEC hv_api.sp_TraCuuTinhTrangGoi @SDT='0981234567';

-- Quản lý: chi nhánh mặc định lấy từ danh tính, đầu cuối giờ bị loại.
EXEC hv_api.sp_DanhSachCheckInTheoGio @NgayVN='20261120',@TuGio=17,@DenGio=20;
EXEC hv_api.sp_HoiVienCanChamSoc;
```

Các mã mẫu trong ví dụ minh họa chữ ký; lấy mã thật từ fixture/seed của lần nạp trước khi chạy. Một SQL user không tự chuyển giữa vai trò hội viên/lễ tân/quản lý trong cùng ví dụ.

Với API dùng login SQL chung, không dùng một SID để đại diện cho nhiều hội viên. Backend phải xác thực và lấy định danh từ phiên tin cậy trước khi gọi dbo, hoặc dùng cơ chế SQL user riêng; chưa triển khai lớp xác thực web trong task này. SP thanh toán của Quyên vẫn do dịch vụ thanh toán tin cậy gọi sau khi xác nhận thanh toán; role hội viên không được gọi thẳng `dbo.sp_LapHoaDonGoi`, không cung cấp tham số ngày/giá/thanh toán giả qua wrapper mới.

## Job và điểm ghép

Tài liệu giao job Loyalty 00:00 cho Quyên và job tổng hợp 01:00 cho Mỹ. Phần Huy không thêm lịch Agent riêng hoặc tự đổi trạng thái gói hàng loạt; hiệu lực được tính từ ngày/số buổi khi đọc/check-in. Mỹ có thể gọi `dbo.sp_HoiVienCanChamSoc` trong bước báo cáo với tài khoản job tin cậy đã được DBA cấp EXECUTE. Truy vấn này không lưu số liệu tổng hợp và không tự gửi thông báo cho hội viên.

CN03 giữ hợp đồng `dbo.sp_TaoDangKyGoi @MaHD,@MaDKGiaHan,@SoDangKyTao OUTPUT` gọi trong transaction thanh toán. Core thanh toán và rollback Loyalty thuộc Quyên. Lịch sử dương tính PT/InBody/đánh giá vẫn do bộ Task 7 Vỹ cung cấp; không tạo bản triển khai thay thế trong phạm vi này.

## Mã lỗi và ca thử

- `59300–59304`: đầu vào hồ sơ, tuổi, lễ tân/công tác, thiếu Silver, trùng định danh.
- `59310–59314`: thao tác thẻ, không có hội viên, sai chủ thẻ, chưa mua gói, đã có thẻ hoạt động.
- `59320–59323`: định danh tra cứu không duy nhất, khoảng giờ/ngày hoặc tham số ca Spa sai.
- `59400–59406`: chủ schema, thiếu mapping, sai chức vụ/công tác/cổng hoặc sai phạm vi chi nhánh.
- Lỗi FK/UNIQUE vẫn có thể trả 547/2601/2627; lỗi Spa giữ `562xx`, tạo đăng ký `526xx`, thanh toán `570xx/572xx` của nguồn gốc. API cần giữ các nhóm lỗi này thay vì tự nhận mọi lỗi là 500.

Chạy từ PowerShell với quyền tạo CSDL thử và xem DMV để quan sát chờ khóa:

```powershell
.\scripts\test-task7-hoi-vien-bo-sung.ps1 -ServerInstance localhost
```

Runner dựng CSDL `FitLife_Task7_Huy_<GUID>` từ seed Task 5 và [seed bổ sung](../../data-gen/task7-hoi-vien-bo-sung.sql), giữ CSDL/minh chứng trong `../_artifacts/task7-huy-<GUID>/`. Kiểm lỗi tạo Loyalty có rollback hồ sơ, unique/tuổi, cấp/khóa/mở thẻ, gia hạn Online và invoice rollback, SQL user ít quyền, scope hội viên/chi nhánh, các biên CN04/CN05, Spa sai chủ và dùng lại vé. Hai ca đồng thời tranh ca/tranh vé có blocker, hai request chờ khóa qua DMV, một thành công/một từ chối và thời gian UTC riêng. [Fixture CN05](../../scripts/task7-hoi-vien-cham-soc-fixture.sql) chỉ tạo lịch sử để thử ranh giới, không phải nguồn dữ liệu nhóm.

## Trạng thái bàn giao

Ngày 20/11/2026, bộ bổ sung đạt **49/49** trên SQL Server 2025 Standard Developer `17.0.1155.3`, compatibility 160. CSDL giữ lại `FitLife_Task7_Huy_487495ed505f457290cfb29f79767533`. [Tổng kết](../../../_artifacts/task7-huy-487495ed505f457290cfb29f79767533/tong-ket.json), [transcript](../../../_artifacts/task7-huy-487495ed505f457290cfb29f79767533/ket-qua.txt), [mã mẫu](../../../_artifacts/task7-huy-487495ed505f457290cfb29f79767533/ma-mau.json), [tranh ca](../../../_artifacts/task7-huy-487495ed505f457290cfb29f79767533/tranh-cung-ca.json), [tranh vé](../../../_artifacts/task7-huy-487495ed505f457290cfb29f79767533/tranh-cung-ve.json). Hai ca đều quan sát được hai request chờ khóa và có đúng một lịch thực tế sau khi hoàn tất.

Đã chạy lại bộ hồi quy cũ `test-task6-hoi-vien.ps1`, đạt **53/53**, CSDL hồi quy đã được script tự dọn. [Log hồi quy](../../../_artifacts/task7-huy-hoi-quy-task6.txt). Bộ cài SQLCMD chạy lại hai lần thành công trên CSDL thử, giữ nguyên 6 mapping danh tính. Chưa xác nhận trên engine SQL Server 2022 native; compatibility 160 không thay thế kiểm thử engine đó.

Lượt phát triển đầu dừng vì seed Task 5 chưa có gói vé Spa và hồ sơ KTV; đã bổ sung chúng trong fixture riêng rồi dựng CSDL mới chạy đạt. Giữ các CSDL phát triển để chẩn đoán. Các đường dẫn `_artifacts` là minh chứng local ngoài Git: khi bàn giao cần gửi kèm thư mục minh chứng hoặc để Quyên chạy lại runner.

Chưa có xác nhận review của Vỹ hoặc tích hợp CSDL nhóm của Quyên. Chưa kiểm thử web, payment gateway, login SQL thật, job Agent hoặc đo hiệu năng. SQL user `WITHOUT LOGIN` và `EXECUTE AS USER` trong runner chứng minh quyền ở cấp CSDL, không chứng minh xác thực API. Giữ toàn bộ 67 RB/90 BR của nhóm là phạm vi rà tích hợp, không suy ra đã đạt từ các ca kiểm phần Huy.
