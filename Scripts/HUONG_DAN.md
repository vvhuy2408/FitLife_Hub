# Bộ SQL bàn giao FitLife Hub

Bộ script gộp cho bốn phân hệ của nhóm, dùng SQL Server 2022. Chạy sáu file cài đặt theo số thứ tự; file 07 dùng để chạy mẫu nghiệp vụ sau khi cài.

## Các file chính

- `01-tao-csdl-va-du-lieu-mau.sql`: tạo CSDL mới, bảng, khóa, ràng buộc và bộ dữ liệu nhỏ chung. File dừng nếu tên CSDL đã tồn tại.
- `02-tao-thu-tuc-va-ham.sql`: tạo thủ tục, hàm và kiểu bảng dùng làm tham số nghiệp vụ.
- `03-tao-trigger.sql`: tạo trigger kiểm tra ràng buộc nghiệp vụ.
- `04-tao-chi-muc.sql`: tạo bộ chỉ mục của bản bàn giao; các phương án A/B khác nằm trong `do-hieu-nang/`.
- `05-phan-quyen.sql`: tạo role, bảng ánh xạ danh tính và các điểm gọi theo vai trò; cấp quyền dịch vụ backend. Không tạo login, mật khẩu hoặc tài khoản web.
- `06-tao-cong-viec-tu-dong.sql`: tạo hai job xét hạng Loyalty và tổng hợp báo cáo. Job lấy tên CSDL đang cài; không gắn cứng vào DB demo của nhóm. SQL Express bỏ qua bước Agent.
- `07-chay-thu-nghiep-vu.sql`: chuẩn bị lịch sử PT/InBody, mua gói mẫu rồi chạy KB1–KB8. File có ghi dữ liệu, chạy một lần trên seed mới; không chạy tự động như một bước cài.

## Cài bằng PowerShell và sqlcmd

Có thể chạy `./cai-dat.ps1 -ServerInstance ".\MSSQL2022" -TenCsdl "FitLife_BanGiao"` ngay tại `Scripts/`. Script dừng khi lỗi hoặc CSDL đã tồn tại. `-BoQuaJob` bỏ cài Agent job; `-ChayThu` chạy thêm file 07 trên seed mới.


Cần SQL Server 2022, `sqlcmd` trong PATH và tài khoản Windows có quyền tạo CSDL. Tạo job cần quyền phù hợp trong `msdb`. Mở PowerShell ngay tại thư mục `database/`:

```powershell
$ServerInstance = '.\MSSQL2022'
$TenCsdl = 'FitLife_BanGiao'

foreach ($f in Get-ChildItem -File '0[1-6]-*.sql' | Sort-Object Name) {
    sqlcmd -S $ServerInstance -E -C -I -f 65001 -b -d master -v "TenCsdl=$TenCsdl" -i $f.FullName
    if ($LASTEXITCODE -ne 0) { throw "Dừng tại $($f.Name)" }
}
```

Thay server bằng instance trên máy nhận. Tên CSDL bắt đầu bằng `FitLife_`, chỉ dùng chữ không dấu, số và dấu `_`. Nếu tên đã có, chọn tên mới; bộ cài không tự xóa dữ liệu cũ.

Mỗi file đã chọn đúng CSDL bằng biến `TenCsdl`. Không cần sửa hàng loạt lệnh `USE`. Dùng SSMS thì bật **Query → SQLCMD Mode**, thêm `:setvar TenCsdl "FitLife_BanGiao"` ở đầu cửa sổ và chạy lần lượt từng file; chỉ chạy lệnh khai báo biến này trong cửa sổ của bản sao thử.

## Chạy mẫu nghiệp vụ

Sau khi sáu file cài xong, tại `database/` chạy:

```powershell
sqlcmd -S $ServerInstance -E -C -I -f 65001 -b -d master -v "TenCsdl=$TenCsdl" -i .\07-chay-thu-nghiep-vu.sql
if ($LASTEXITCODE -ne 0) { throw 'Lượt chạy mẫu chưa đạt' }
```

Kết quả phải có `PASS KB1` đến `PASS KB8`. Đây là chạy mẫu và kiểm tra một số điều kiện, không thay thế toàn bộ bộ kiểm thử của nhóm. Riêng KB4 trong file này gọi báo cáo hoa hồng; KB8 gọi báo cáo sáu tháng, chưa bao phủ mọi trường hợp điều chuyển hoặc báo cáo trống.

Bộ nhỏ giữ lịch sử mẫu ngày 12/11/2026. Các thao tác mua gói, check-in và đặt lịch mới dùng ngày Việt Nam tại lúc chạy. Các ID được lấy từ chính dữ liệu mẫu, không lấy mã của DB lớn.

## Dữ liệu lớn và đo hiệu năng

- [du-lieu-lon/README.md](du-lieu-lon/README.md): sinh và ghép dữ liệu bốn phân hệ. Có quy mô nhỏ để kiểm tra trước khi chọn quy mô lớn.
- [do-hieu-nang/README.md](do-hieu-nang/README.md): truy vấn tham chiếu, bộ đo chỉ đọc, kiểm tra hai phiên đặt trùng ca và các phương án A/B/phân vùng.
- Bộ dữ liệu nhỏ trong file 01 phục vụ kiểm tra cài đặt và nghiệp vụ, không thay bản sao lưu dữ liệu demo lớn. Dữ liệu lớn và kết quả đo được sinh ra ngoài source, không đưa vào Git.

## Kết nối source web

Source web ở `sourceApp/frontend/` và `sourceApp/backend/` của repo, hoặc trong [thư mục Source web trên Drive](https://drive.google.com/drive/folders/1cMYowRLkNHojEhmTOnPuEoYz6dlXsI8o). Chỉnh `MSSQL_SERVER` và `MSSQL_DATABASE` trong `.env` backend theo CSDL vừa cài, rồi tạo tài khoản theo [hướng dẫn đăng nhập](https://github.com/vvhuy2408/FitLife_Hub/blob/main/sourceApp/backend/docs/dang-nhap-demo.md).

Bản SQL này không mang theo mật khẩu hoặc bộ tài khoản của demo. Muốn chạy đúng dữ liệu demo lớn đã bàn giao, dùng hướng dẫn và backup trong gói `FitLife-Demo.zip` riêng của nhóm. Xem [hướng dẫn demo](https://github.com/vvhuy2408/FitLife_Hub/blob/main/README.md).

Các tên bảng, thủ tục, role và chỉ mục nghiệp vụ giữ tương thích với source hiện tại; tên file và thư mục bàn giao đã được chuẩn hóa theo chức năng.

## Kiểm tra bản bàn giao ngày 08/12/2026

- Cài từ CSDL mới bằng sáu file gộp trên SQL Server 2022 Developer 16.0.1220.3, compatibility 160: đạt.
- Có 43 bảng, 111 thủ tục, 2 hàm bảng và 12 trigger; file mẫu chạy qua KB1–KB8.
- Biên dịch lại 125 module SQL, kiểm tra quyền hội viên chỉ xem đúng danh tính đã ánh xạ, DBCC CHECKDB/CHECKCONSTRAINTS và trạng thái FK/CHECK/trigger: đạt. Bộ cài từ chối khi tên CSDL đã tồn tại.
- Bộ sinh tích hợp quy mô nhỏ đạt 50/50 đối soát. Bộ sinh PT riêng đạt 17 phép đối soát, kiểm tra hoàn nguyên khi lỗi và từ chối nạp lại.
- Kiểm tra hai phiên đặt cùng ca: một phiên thành công, một phiên bị từ chối; lịch tạo thử đã được hủy.
- Phân vùng hóa đơn theo tháng chạy được trên bản sao thử: 38 phân vùng, giữ 46 hóa đơn của seed và các khóa ngoại tin cậy.
- Công cụ đo chỉ đọc đã chạy thử, kết quả các lượt trùng nhau. Đây là kiểm tra công cụ; không dùng thời gian trên bộ nhỏ làm số liệu hiệu năng mới của báo cáo.
- Hai job được tạo đúng CSDL đích; nội dung bước chạy được gọi trực tiếp trên CSDL thử và đạt. Agent trên máy kiểm tra đang tắt; chưa kiểm chứng lượt chạy qua Agent hoặc theo lịch. Máy chủ và Agent phải chạy thì lịch mới hoạt động.

Các nguồn và kiểm tra phát triển cũ đã được lưu ngoài repo; lịch sử Git vẫn giữ các phiên bản trước. Bộ này được gộp từ nguồn của nhóm; không thay đổi quy tắc nghiệp vụ hoặc kết luận rằng mọi phương án tối ưu đều nên áp dụng cùng lúc.

## Cập nhật bản nộp

Bộ này đã nhận SQL báo cáo hoa hồng, điều chuyển và CN18/chuyên môn KTV Spa của PR #80. Dùng `kiem-tra-cai-dat.ps1` để chạy 01–07 trên CSDL GUID mới, kiểm tra quyền rồi dọn CSDL/job của lượt thử. Không đưa kết quả đo, ảnh/plan hoặc báo cáo Markdown vào thư mục Scripts.
