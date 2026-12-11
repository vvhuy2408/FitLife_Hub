# FitLife Hub

Ứng dụng quản lý chuỗi phòng tập, SQL Server 2022, Node.js và React.

## Cấu trúc bản nộp

- `Scripts/`: SQL tạo CSDL, dữ liệu mẫu, thủ tục/hàm, trigger, index, quyền và job; có bộ sinh dữ liệu lớn, thí nghiệm thiết kế vật lý và hướng dẫn chạy.
- `sourceApp/backend/`: API Express, xác thực, các phân hệ, cấu hình mẫu và test API.
- `sourceApp/frontend/`: giao diện React/Vite, thành phần dùng chung và test giao diện.
- [Báo cáo trên Google Docs](https://docs.google.com/document/d/1bPWLsONYwe0qMdXa33MbTFnOMJoFtUPo70aGj4rZJpk/edit): nguồn soạn thảo báo cáo.
- [Tài liệu và video trên Drive](https://drive.google.com/drive/folders/1aG-_WhTIzQZmFCdc1a_9gHLsPD8yg3V6): lưu ngoài repo mã nguồn.

Theo yêu cầu nộp bài, phải xuất báo cáo thành cả `.docx` và `.pdf`, kèm video demo. Nếu nộp qua Drive, chèn link ngay sau mục lục trong báo cáo; nộp riêng gói script nén có tên `MaNhom_BaocaoCK.zip` hoặc `.rar`, thay `MaNhom` bằng mã nhóm thật. Google Docs là bản soạn thảo, chưa thay thế hai file xuất cần nộp.

PR #80 có cập nhật báo cáo Markdown; bản đó vẫn đọc được trong [lịch sử tại commit đã merge](https://github.com/vvhuy2408/FitLife_Hub/blob/1387905dc13c1d79338b07364671d534da6e1c28/docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md). Cần đối chiếu phần mới với Google Docs trước khi xuất báo cáo cuối.

## Cài CSDL

Cần SQL Server 2022 và `sqlcmd`. Từ gốc repo, dùng Windows Authentication:

```powershell
.\Scripts\cai-dat.ps1 -ServerInstance '.\MSSQL2022' -TenCsdl 'FitLife_BanGiao'
```

CSDL phải có tên mới; bộ cài từ chối ghi đè. Thêm `-BoQuaJob` khi dùng Express hoặc không cài Agent job. Thêm `-ChayThu` để chạy KB1–KB8 trên seed mới; bước này có ghi dữ liệu. Các phương án A/B/phân vùng trong `Scripts/do-hieu-nang/` cần chạy riêng trên bản sao thử, không áp dụng toàn bộ khi cài web.

Xem [hướng dẫn SQL](Scripts/HUONG_DAN.md), [dữ liệu lớn](Scripts/du-lieu-lon/README.md) và [đo hiệu năng](Scripts/do-hieu-nang/README.md).

## Chạy ứng dụng

Tại `sourceApp/backend/`: cài thư viện bằng `npm ci`, tạo `.env` từ `.env.example`, điền server và CSDL vừa cài. Tạo tài khoản bằng `npm run login-account -- ten-dang-nhap HoiVien MA_HOI_VIEN`, thay mã bằng ID có thật; script chỉ hiển thị mật khẩu ngẫu nhiên một lần. Sau đó chạy `npm run server`.

Tại `sourceApp/frontend/`: chạy `npm ci` rồi `npm run dev -- --host 127.0.0.1`. Mở `http://127.0.0.1:5173`. Xem [backend](sourceApp/backend/README.md) và [frontend](sourceApp/frontend/README.md) để cấu hình và kiểm tra.

Không đưa `.env`, `.local/`, mật khẩu, token, backup CSDL, thư viện đã cài hoặc bản build vào Git. Gói demo lớn chứa dữ liệu/tài khoản được bàn giao riêng trên Drive; script `Scripts/khoi-phuc-demo.ps1` dùng với chính gói demo đó qua `-ThuMucGoi`.

## Kiểm thử

- `sourceApp/backend/`: `npm test` chạy API/unit test, không cần SQL Server.
- `sourceApp/frontend/`: `npm test` và `npm run build`.
- `sourceApp/backend/`: `npm run test:sql` kiểm tra bộ SQL nộp trên CSDL GUID mới, chạy nghiệp vụ mẫu, kiểm tra quyền và tự dọn đúng CSDL/job của lượt thử; cần Windows, SQL Server và `sqlcmd`.

Nguồn phát triển tách nhỏ, báo cáo Markdown, kết quả đo, ảnh/plan và runner lịch sử đã được lưu riêng trước khi dọn main. Các kiểm thử trình duyệt/SQL chuyên biệt của giai đoạn phát triển nằm trong bản lưu trữ; bản nộp giữ test ứng dụng và kiểm tra bộ cài SQL hiện hành.
