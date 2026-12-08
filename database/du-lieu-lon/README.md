# Sinh dữ liệu tích hợp

Chạy tại thư mục `database/` bằng Windows PowerShell 5.1. Runner tự dựng schema, thủ tục và trigger; không chạy file 01 để nạp seed nhỏ vào cùng CSDL trước đó.

## Kiểm tra ở quy mô nhỏ

```powershell
.\du-lieu-lon\tao-du-lieu-lon.ps1 -ServerInstance '.\MSSQL2022' -QuyMo Nho
```

Runner tạo CSDL tên mới dạng `FitLife_DuLieu_Nho_<mã>`, ghép chi nhánh/nhân sự, hội viên/gói, hóa đơn/kho/Loyalty, đăng ký/thẻ/check-in và lịch PT/buổi tập/InBody. Bộ đối soát phải kết thúc bằng `PASS`; không bỏ qua lỗi để tiếp tục đo.

## Tạo bộ lớn

```powershell
.\du-lieu-lon\tao-du-lieu-lon.ps1 -ServerInstance '.\MSSQL2022' -QuyMo Lon
```

Quy mô lớn có 80.000 hồ sơ hội viên, 200.000 đăng ký gói và các dữ liệu tích hợp theo cấu hình của bộ sinh. Cần đủ dung lượng và thời gian; đây là dữ liệu tổng hợp theo mốc lịch sử của thí nghiệm, không tự chuyển toàn bộ gói và lịch sang hiện tại.

Kết quả mặc định nằm tại `database/ket-qua/du-lieu/<tên CSDL>/`. Có thể truyền `-OutputDirectory` để dùng thư mục mới khác. Runner từ chối CSDL đã tồn tại và thư mục đầu ra đã có; không xóa hay nạp đè DB khác.

## Bộ sinh PT riêng

```powershell
.\du-lieu-lon\tao-lich-tap-pt.ps1 -ServerInstance '.\MSSQL2022' -CheDo ThuNho -OutputDirectory '.\ket-qua\thu-pt'
```

Chế độ này tự tạo CSDL GUID, kiểm tra hoàn nguyên, sinh lịch/buổi tập/hoa hồng/InBody và đối soát. CSDL nhỏ do runner tạo được dọn khi hoàn tất; thêm `-GiuCsdlThu` nếu chủ động muốn giữ. Chế độ `Ghep` được runner tích hợp gọi bằng CSV ánh xạ thật, không tự đoán ID.

Các file SQL còn lại là các bước của runner, dùng tham số và bảng cấu hình tạm. Chạy qua runner để bảo đảm đủ đầu vào và đúng thứ tự. `schema-nen.sql` chỉ chứa DDL nền, không có lệnh xóa/tạo CSDL.

## Phạm vi đã kiểm tra

Bản đổi tên đã được chạy ở quy mô nhỏ: tích hợp 50/50 kiểm tra; PT riêng 17 đối soát cùng kiểm tra hoàn nguyên và nạp lại. Chưa sinh lại toàn bộ bộ lớn trong lượt đóng gói ngày 08/12/2026. Các lược đồ/bảng trung gian của bộ sinh được giữ để đối soát, không đổi thành bảng nghiệp vụ web.
