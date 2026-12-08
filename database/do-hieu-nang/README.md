# Đo và kiểm tra thiết kế vật lý

Các file trong thư mục này dùng trên CSDL thử hoặc bản sao dành riêng cho thí nghiệm. Không chạy toàn thư mục theo thứ tự tên file. Các bước tạo/bỏ index và phân vùng không nằm trong thời gian truy vấn được đo.

## Bộ đo truy vấn chỉ đọc

Sau khi cài bộ SQL, chạy tại `database/` trong PowerShell:

```powershell
.\do-hieu-nang\do-truy-van.ps1 -ServerInstance '.\MSSQL2022' -TenCsdl 'FitLife_BanGiao' -TruyVan 'goi-hoi-vien.sql' -ThamSo @{MaHV=1} -SoLuot 5
```

Thay ID bằng mã thực sự có trong CSDL thử. Với lịch sử có khoảng ngày, ví dụ:

```powershell
.\do-hieu-nang\do-truy-van.ps1 -TenCsdl 'FitLife_BanGiao' -TruyVan 'lich-su-check-in.sql' -ThamSo @{MaHV=1;TuNgayVN=[datetime]'2026-11-01';DenNgayVN=[datetime]'2026-12-01'}
```

Runner đọc đúng file trong `truy-van/`, thay các tham số khai báo, làm nóng một lượt rồi đo các lượt tiếp theo. Mỗi lượt phải có cùng kết quả trước khi tổng hợp trung vị. Log `STATISTICS IO/TIME` và JSON nằm trong thư mục kết quả mới, mặc định ở `do-hieu-nang/ket-qua/`.

`ClientMedianMs` là thời gian phía client gồm thực thi và nhận kết quả, chưa phải độ trễ toàn API hoặc tải nhiều người dùng. Truy vấn `xac-thuc-check-in.sql` chỉ kiểm tra quyền vào bằng SELECT, không phải toàn giao dịch ghi check-in. Các file có tham số NULL cần được cấp giá trị phù hợp qua `-ThamSo`.

## So sánh A/B

- `chi-muc-lich-tap-pt.sql`: kiểm tra, thêm gói index B hoặc khôi phục A cho lịch PT. Mặc định `KIEM_TRA`; khi thay đổi phải điền `@HanhDong` và `@XacNhanCSDL` trong bản sao file.
- `chi-muc-bao-cao.sql`: các gói index, phân vùng và columnstore của báo cáo. Chọn một gói và đọc điều kiện khôi phục trước khi dùng; không áp dụng `ALL` chỉ để cài demo.
- `so-sanh-bao-cao-hoa-hong.sql`, `so-sanh-lap-day-doanh-thu.sql`, `so-sanh-doanh-thu-sau-thang.sql`: mã tình huống có cả truy vấn và thay đổi thiết kế vật lý. Các mốc ngày phải phù hợp bộ dữ liệu. Nhãn A trong một file không tự chứng minh DB đang ở trạng thái chưa tối ưu; phải ghi nhận index ban đầu.
- `truy-van/chi-tieu-hoi-vien-a.sql` và `chi-tieu-hoi-vien-b.sql`: hai cách tính chi tiêu 12 tháng; giữ cùng ngày chốt và hội viên để so kết quả, rồi mới so số đo.
- `phan-vung-hoa-don.sql`: phương án phân vùng tháng; không thuộc chuỗi cài chính. Dùng bản sao riêng vì file thay đổi PK/index và dựng lại khóa ngoại.

Các file SQL có biến `TenCsdl` chạy bằng `sqlcmd -v "TenCsdl=FitLife_BanGiao"`, hoặc bật SQLCMD Mode trong SSMS. Sau khi thay đổi cấu trúc, chạy `DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS` và kiểm tra FK/CHECK/trigger vẫn bật, tin cậy; dùng bản sao mới để về nền ban đầu khi cần.

## Hai phiên tranh cùng ca PT

Sau khi cài 01–06 và chạy file 07 trên CSDL thử mới:

```powershell
.\do-hieu-nang\kiem-tra-tranh-ca-pt.ps1 -ServerInstance '.\MSSQL2022' -TenCsdl 'FitLife_BanGiao'
```

Runner mở hai kết nối thật gửi yêu cầu đặt cùng ca. Kỳ vọng đúng một lịch được tạo, yêu cầu còn lại bị quy tắc nghiệp vụ từ chối. Lịch thắng được hủy sau thử; không xóa lịch có sẵn hoặc reset IDENTITY. Đây là ca kiểm tra đồng thời, không phải phép đo tải cao.

## Kết quả kiểm tra mã bàn giao

Ngày 08/12/2026 đã chạy thử bộ đo chỉ đọc, ca hai phiên, phương án phân vùng tháng và các file so sánh trên bản sao nhỏ. Việc chạy được script không chứng minh phương án đó nhanh hơn trên dữ liệu lớn. Kết quả A/B lịch sử trong báo cáo của nhóm giữ nguyên phạm vi và môi trường đã ghi; lượt kiểm tra đóng gói này không thay thế các kết quả đó.
