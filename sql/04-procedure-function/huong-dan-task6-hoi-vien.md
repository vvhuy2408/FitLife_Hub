# Task 6 — Check-in và đăng ký gói

Cài [Final.sql](../01-schema/Final.sql) trên CSDL thử, rồi chạy ba file dưới đây. Dùng SQL Server 2022 trở lên và compatibility level 160 trở lên cho `GENERATE_SERIES`.

## Check-in tại cổng

[sp-kiem-tra-check-in-hoi-vien.sql](sp-kiem-tra-check-in-hoi-vien.sql) triển khai BR-CHK01–04, BR-MBR05 và RB-REL-01. Bên gọi phải xác thực thiết bị, lấy mã cổng tương ứng và gọi thủ tục ngoài transaction của bên gọi.

```sql
EXEC dbo.sp_KiemTraCheckIn @MaQR = 'T5-HUY-PT_A', @MaThietBi = 1;
```

Thủ tục đọc và giữ khóa trên cổng, thẻ và các đăng ký có thể cấp quyền. Sau các lượt chờ khóa, thủ tục lấy giờ UTC của SQL Server, dùng ngày UTC+7 để xét hiệu lực rồi lưu cùng mốc UTC vào log. Mã QR được so khớp nguyên vẹn. Thiết bị phải là cổng đang hoạt động. Trọn gói còn hạn dùng được ở toàn chuỗi. PT cần còn buổi và cùng chi nhánh với cổng. Khóa đọc giữ đến khi hoàn tất giao dịch. Số buổi PT giữ nguyên. [Cách SQL Server giữ khóa với HOLDLOCK](https://learn.microsoft.com/en-us/sql/t-sql/queries/hints-transact-sql-table)

| Mã kết quả | Ý nghĩa |
| --- | --- |
| `OK` | `DuocVao = 1` sau commit, trả `MaCheckIn`, `MaHV`, `MaCN`, `MaThietBi`, `GioVaoUTC` |
| `DAU_VAO_KHONG_HOP_LE` | Thiếu mã thiết bị hoặc QR rỗng/vượt 255 byte |
| `CONG_KHONG_HOP_LE` | Thiết bị không tồn tại, sai loại hoặc không hoạt động |
| `THE_KHONG_HOP_LE` | QR không khớp với thẻ đang hoạt động |
| `GOI_KHONG_DU_DIEU_KIEN` | Không có đăng ký cấp quyền tại ngày và chi nhánh quét |

Các trường hợp từ chối trả `DuocVao = 0` và không thêm log. Lỗi SQL được trả lại sau rollback. Cổng chỉ mở khi nhận `DuocVao = 1`. Mỗi lần gọi thành công được tính là một lượt quét độc lập. Nếu mất phản hồi sau commit, cần cơ chế nhận diện yêu cầu ở bên gọi trước khi tự động gửi lại.

## Điểm gọi của thanh toán

[sp-tao-dang-ky-goi-hoi-vien.sql](sp-tao-dang-ky-goi-hoi-vien.sql) triển khai phần quyền lợi của BR-PKG01–05, BR-BILL08, RB-REL-17, RB-ATT-01 và RB-ATT-16. Quyên gọi sau khi ghi đầu và chi tiết hóa đơn đã xác nhận thanh toán, trong cùng transaction. Bên thanh toán xác thực người gọi, xử lý tiền, voucher và Loyalty, rồi quyết định commit hoặc rollback. Nếu nhận lỗi, rollback toàn bộ giao dịch thanh toán.

```sql
-- Trong transaction do thủ tục thanh toán quản lý.
DECLARE @SoDangKyTao INT;
EXEC dbo.sp_TaoDangKyGoi
    @MaHD = @MaHDMoi,
    @MaDKGiaHan = @MaDKCu, -- NULL khi mua mới tại quầy.
    @SoDangKyTao = @SoDangKyTao OUTPUT;
```

- Mỗi đơn vị Trọn gói hoặc PT tạo một đăng ký mới. Hóa đơn vé Spa và bán lẻ hợp lệ trả 0. Hóa đơn đã có đăng ký bị từ chối khi gọi lại.
- Khi mua mới tại quầy, lấy ngày thanh toán theo UTC+7 làm ngày bắt đầu. Trọn gói chốt hạn theo số tháng và có quyền toàn chuỗi. PT chốt số buổi và dùng chi nhánh của hóa đơn.
- Khi gia hạn, truyền mã đăng ký cũ của chính hội viên, cùng loại gói. Trọn gói còn hiệu lực nối tiếp sau hết hạn, tính cả các kỳ đã xếp liền sau gói cũ. Nếu gói cũ hết hiệu lực thì bắt đầu từ ngày thanh toán. PT tạo số buổi mới và giữ chi nhánh của đăng ký được gia hạn. Đây là quy ước tích hợp cho ca hóa đơn online thuộc chi nhánh hồ sơ nhưng quyền tập PT ở chi nhánh khác.
- Gia hạn online cần thẻ hoạt động và đúng chi nhánh hồ sơ trên hóa đơn. Hóa đơn gia hạn chỉ nhận một đơn vị gói. Mọi gia hạn giữ nguyên dòng cũ.
- [trg-giu-quyen-loi-goi-hoi-vien.sql](../05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql) thực thi BR-PKG07 khi cập nhật danh mục. Mã đã có đăng ký giữ nguyên loại, số tháng và định mức buổi. Đơn giá hiện tại vẫn được sửa, còn giá đã bán nằm trong chi tiết hóa đơn.

## Kiểm thử đã chạy

Từ thư mục repo, chạy `./scripts/test-task6-hoi-vien.ps1 -ServerInstance localhost`. [Script thử](../../scripts/test-task6-hoi-vien.ps1) tạo một CSDL riêng từ Final.sql, thêm dữ liệu tổng hợp nhỏ, in kết quả từng phép thử rồi xóa CSDL thử.

Ngày 11/11/2026, **52 kiểm tra đạt** trên SQL Server 2025 ở compatibility level 160. Bộ thử dùng hai kết nối SQL để mô phỏng lượt check-in chờ khóa qua nửa đêm bằng đồng hồ trong CSDL thử. Khi Trọn gói vừa hết hạn, thủ tục từ chối và số log giữ nguyên. Hai kỳ gia hạn được kiểm tra theo đúng mã hóa đơn, với ngày bắt đầu mỗi kỳ bằng ngày hết hạn kỳ trước cộng một ngày.

Còn chờ chạy các thủ tục trên bộ dữ liệu chung Task 5, nối thủ tục thanh toán của Quyên và review với Vỹ. Cần kiểm tra phân quyền ở điểm gọi thật, tải đồng thời và mục tiêu 50 ms khi đo KB1 FULL. Các kết quả trên là kiểm thử nghiệp vụ với dữ liệu nhỏ.
