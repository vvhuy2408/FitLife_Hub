# Task 8 — Huy: API check-in, lịch sử và đánh giá hội viên

Phần Huy theo [Task mức vật lí, mục Task 8](https://docs.google.com/document/d/1h3XpW390-X94S38uXVKm8uXky6ogvPOZkra0vC9Hn1M/edit): viết API Node.js, nối màn check-in và lịch sử/đánh giá vào frontend chung của Mỹ. Dùng lại `sp_KiemTraCheckIn`, các truy vấn KB7 của Huy và `sp_GuiDanhGiaPT` của Vỹ. Không đổi SQL nghiệp vụ PT, màn bán gói hoặc báo cáo của thành viên khác; phần khung backend/xác thực được ghép chung và có kiểm thử hồi quy PT.

## Chạy bản demo riêng đã chuẩn bị

Cần Node.js >=22.12, SQL Server local, Windows Authentication và ODBC Driver 17. Phần Huy đã chuyển vào backend chung theo main a86d371. Các lệnh dưới chạy từ gốc repository.

```powershell
cd web/backend
npm ci
# Chỉ chạy lần đầu khi chưa có .env hoặc dữ liệu .local.
npm run demo:setup:huy
npm run server
```

`demo:setup` dựng một CSDL mới tên `FitLife_Task8_Huy_Demo_<GUID>`, compatibility 160, từ `Final.sql` và seed nhỏ tổng hợp. Script không sửa CSDL chung. `.env` và `.local/` không được đưa lên Git; không ghi đè cấu hình đã có. CSDL demo được giữ lại để thử UI, khác CSDL kiểm thử tự xóa.

Mở terminal thứ hai:

```powershell
cd web/frontend
npm ci
npm run dev -- --host 127.0.0.1
```

Mở `http://127.0.0.1:5173`. Frontend dùng proxy `/api` tới `localhost:3000`, khớp cổng mặc định của API Huy. Phần Huy mặc định dùng API thật; muốn xem mock thì đặt `VITE_HUY_USE_MOCK=true` trong cấu hình Vite riêng rồi khởi động lại. Các module khác giữ cấu hình mock riêng.

## Thử từ giao diện

- Vào màn Check-in, mở `.local/demo-token-LeTan-1.txt`, dán token vào ô kết nối. Tên tài khoản/chi nhánh lấy từ API sau xác thực; không lấy từ lựa chọn vai trò demo. Token chỉ giữ trong bộ nhớ trang.
- Chọn cổng A. QR `TASK8-B` được vào; `TASK8-A` chưa có gói đủ điều kiện; `TASK8-LOCKED` có thẻ khóa. Chọn cổng hỏng để thử `CONG_KHONG_HOP_LE`. Chỉ ca được vào mới thêm log, check-in không trừ buổi PT.
- Vào màn Hội viên, ngắt kết nối cũ rồi dùng `.local/demo-token-HoiVien-1.txt`. Xem gói, lịch sử check-in, buổi đã hoàn thành và hai lần đo InBody. Chọn khoảng ngày gồm hôm qua/hôm nay, gửi đánh giá rồi xem lại số sao.
- Hội viên 2 có dữ liệu khác; hội viên 3 ban đầu không có lịch sử. Token tương ứng nằm trong `.local/`. Đổi tài khoản demo không tạo ra quyền truy cập dữ liệu thật; kết nối bằng token của tài khoản muốn thử.
- Khi lỗi mạng/timeout ở lệnh ghi, dùng “Tải lại nhật ký” hoặc “Tải lịch sử” để xác định trạng thái trước khi gửi lại. Client không tự retry. API lỗi kỹ thuật không được hiển thị thành một ca thẻ/gói bị từ chối.
- Camera vẫn là khung minh họa, thao tác quét dùng ô nhập QR; chưa tích hợp camera phần cứng.

Màn bán gói hiện vẫn do Quyên nối API. Kiểm thử tích hợp ở đây gọi **thủ tục thanh toán thật** rồi check-in qua HTTP/client frontend, chưa phải kiểm thử toàn bộ màn bán gói của Quyên trong trình duyệt.

## Dùng CSDL nhóm thay cho demo riêng

- Dùng `.env.example` để cấu hình CSDL có schema/FK từ `Final.sql` và seed nhỏ đã được nhóm bàn giao. Không chạy `Final.sql` nguyên bản vào một CSDL đang sử dụng vì phần đầu có lệnh tạo/đổi CSDL.
- Cài `sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql` và `sp-gui-danh-gia-pt.sql` trong đúng CSDL. API lịch sử dùng truy vấn có tham số trong `src/modules/hoi-vien/repository.mjs`, dựa trên bốn file `sql/06-benchmark/kb7-*.sql`.
- Nếu thử bán gói, cài lần lượt `sp-tao-dang-ky-goi-hoi-vien.sql`, `sp-thanh-toan-chung-hoa-don.sql`, `sp-thanh-toan-goi-hoa-don.sql`. `sp_LapHoaDonGoi` của Quyên gọi `sp_TaoDangKyGoi` trong cùng giao dịch. API Huy **không** tạo đăng ký thêm lần nữa sau thanh toán.
- Cấp token với mã thực từ seed: `npm run account -- HoiVien <MaHV>`, `npm run account -- LeTan <MaNV> <MaCN>`, `npm run account -- QuanLy <MaNV> <MaCN>`, hoặc `npm run account -- ThietBi <MaThietBi>`. Script chỉ tạo credential local, không tạo hồ sơ người dùng trong SQL. Khởi động lại API sau khi cấp hoặc thu hồi token.
- SQL login: dùng `MSSQL_DRIVER=tedious`, `MSSQL_TRUSTED_CONNECTION=false`, cấu hình `MSSQL_USER` và `MSSQL_PASSWORD` trong `.env`. Không đưa mật khẩu/token vào biến `VITE_*` hoặc Git. Windows Authentication dùng `msnodesqlv8` như mẫu.

`src/modules/hoi-vien/quyen-service-huy.sql` chuẩn bị role chỉ SELECT 13 bảng và EXECUTE hai SP, không cấp DML trực tiếp. DBA gán user dịch vụ khi triển khai. Lượt chạy local hiện dùng quyền Windows của người chạy; chưa xác nhận HTTP qua SQL service login ít quyền thật.

Đã kiểm tra quyền role bằng user thử `WITHOUT LOGIN` trong CSDL kiểm thử: có SELECT/EXECUTE cần thiết, không có INSERT trực tiếp vào log. Kiểm tra metadata này không thay cho chạy HTTP bằng login dịch vụ thật.

## Hợp đồng API trên backend chung

Thành công: `{ "data": ... }`. Lỗi HTTP 400/401/403/404/409/413/500/503: `{ "error": { "code": "...", "message": "..." } }`. Tên cột SQL được giữ nguyên; `MaCheckIn` là chuỗi BIGINT, ngày thuần `YYYY-MM-DD`, thời điểm lưu UTC có `Z`.

| Method và đường dẫn | Vai trò và dữ liệu |
| --- | --- |
| `GET /api/huy/session` | Danh tính do server xác thực, tên và chi nhánh |
| `GET /api/check-in/thiet-bi` | Lễ tân/quản lý: cổng thuộc chi nhánh; token thiết bị: đúng một cổng |
| `POST /api/check-in` | Body `{MaQR,MaThietBi}`; không nhận mã hội viên/chi nhánh tự khai |
| `GET /api/check-in/log?MaThietBi=...` | 20 log mới nhất tại cổng được cấp quyền |
| `GET /api/hoi-vien/:maHV/dang-ky` | Hội viên chỉ xem đăng ký của mình; đủ cả Trọn gói/PT, có số buổi đã đặt/khả dụng |
| `GET /api/hoi-vien/:maHV/check-in?tuNgay=...&denNgay=...` | Lịch sử của mình theo ngày Việt Nam |
| `GET /api/hoi-vien/:maHV/buoi-tap?tuNgay=...&denNgay=...` | Buổi đã hoàn thành, giữ buổi chưa đánh giá |
| `GET /api/hoi-vien/:maHV/inbody?tuNgay=...&denNgay=...` | Mỗi lần đo là một dòng; không gộp các lần đo cùng buổi |
| `POST /api/buoi-tap/:maBuoiTap/danh-gia` | Hội viên, body `{soSao:1..5,nhanXet?:string|null}`; nhận xét tối đa 500 ký tự |

Khoảng ngày API **gồm cả hai ngày**, tối đa 366 ngày. Với check-in, query đổi biên ngày Việt Nam sang UTC rồi dùng khoảng nửa mở, tránh bỏ sót cuối ngày. Đây là cách nhận tham số của màn UI; các script benchmark KB7 gốc vẫn giữ quy ước `[TuNgay,DenNgay)`.

Check-in bị từ chối theo nghiệp vụ vẫn trả HTTP 200, `data.DuocVao=false` và một trong `DAU_VAO_KHONG_HOP_LE`, `CONG_KHONG_HOP_LE`, `THE_KHONG_HOP_LE`, `GOI_KHONG_DU_DIEU_KIEN`. Frontend phân biệt kết quả này với lỗi mạng/SQL. Giữ nguyên mã `58202/58204/58205/58206` khi đánh giá không tồn tại/sai chủ/chưa hoàn thành/đã đánh giá.

`src/app.mjs` đã mount `/api/check-in` từ `src/modules/check-in/router.mjs`, cùng các route hội viên/đánh giá từ `src/modules/hoi-vien/router.mjs`. Chúng dùng chung `src/db/database.mjs`, `src/db/session-repository.mjs` và `src/middleware/auth.mjs` với module PT. Không cần khởi động server riêng hoặc mount router Huy thủ công.

Ứng dụng có thể cung cấp middleware xác thực thật qua tham số `authenticate` của `createApp`. Danh tính demo dùng một file chung `DEMO_IDENTITIES_FILE=.local/identities.json`; vẫn đọc được cấu hình cũ `PT_DEMO_IDENTITIES_FILE` hoặc `HUY_IDENTITIES_FILE` khi chưa đổi tên. Lệnh `npm run account` giữ cách tạo HoiVien/PT của Vỹ, bổ sung LeTan/QuanLy/ThietBi cho Huy.

Backend chung cung cấp `pool`, driver `sql` và middleware `authenticateSession`. Middleware gắn `req.principal={role:'HoiVien',maHV}`, `{role:'LeTan'|'QuanLy',maNV,maCN}` hoặc `{role:'ThietBi',maThietBi}` từ credential đã xác thực. API xác nhận hồ sơ/công tác/thiết bị trong CSDL, giới hạn đúng chủ và chi nhánh. Không lấy danh tính từ body/query. Token demo không tự hết hạn, chỉ dành cho bản chạy local; khi ghép đăng nhập chung, thay middleware token demo.

## File frontend thuộc Huy

- `src/features/check-in/CheckInPage.jsx`, `api.js`: danh sách cổng thật, check-in, nhật ký, bắt lỗi và chặn gửi trùng khi đang chờ.
- `src/features/hoi-vien/HoiVienPage.jsx`, `api.js`: đăng ký gói, lọc lịch sử, đánh giá, hiển thị InBody và làm mới sau ghi. Đổi danh tính sẽ ẩn dữ liệu cũ; hủy request đọc cũ.
- `src/features/HuyConnection.jsx`, `huy-session.js`, `huy-client.mjs`: kết nối token local, cấu hình riêng phần Huy, chuẩn hóa phản hồi/lỗi và timeout, không tự retry lệnh ghi.
- Giữ nguyên logic mới của `DatLichPTTab.jsx`, `api-pt.js`, `features/pt` và `src/modules/pt` từ main. Khi Vỹ còn dùng mock, trang cha cấp gói minh họa cho tab PT để bạn ấy làm độc lập. Khi Vỹ tắt mock, tab tự đọc đăng ký và phiên từ API PT, độc lập với phiên Huy; hai props `maHV`/`dsGoi` chỉ phục vụ mock.

## Kiểm thử và giới hạn

```powershell
# web/backend
npm test
npm run test:sql:huy
# web/frontend
npm run test:huy
npm run build
```

`test:sql:huy` tự tạo CSDL `FitLife_Task8_Huy_Test_<GUID>` rồi xóa đúng CSDL đó trong `finally`; không sử dụng CSDL trong `.env`. Có thể truyền cấu hình SQL bằng biến môi trường của tiến trình. Fixture là dữ liệu tổng hợp, không phải seed dùng chung đã được nhóm nghiệm thu.

Kết quả ngày 23/11/2026 lưu tại [API/client](../test/huy/ket-qua-api.txt), [tích hợp SQL](../test/huy/ket-qua-sql.txt), [tương tác React](../test/huy/ket-qua-react.txt). Máy chạy SQL Server 2025 `17.0.1155.3`, compatibility 160; không gọi đây là kết quả SQL Server 2022. Build còn cảnh báo bundle lớn có sẵn. Đã kiểm tra frontend/proxy trả HTTP 200 với token local. Chưa kiểm tra hiển thị/tương tác bằng trình duyệt thật, CSDL/seed nhóm, SQL service login thật hoặc reviewer Vỹ xác nhận.

## Nhật ký AI ngày 23/11/2026

| Công việc/Mục đích | Đầu vào Prompt | Đầu ra | Đánh giá và điều chỉnh |
| --- | --- | --- | --- |
| Nối phần Huy của Task 8 vào frontend Mỹ | Huy yêu cầu viết/nối API theo ảnh phân công và tài liệu Task mức vật lí; giữ phần PT cho Vỹ | API check-in/lịch sử/đánh giá, adapter frontend, token local, demo riêng và các bộ kiểm thử | Kết quả trước ghép main: 14 kiểm tra API/client, 2 kiểm tra tương tác React và 8 nhóm HTTP/SQL (Node đếm 9); xem log mới và mục cập nhật dưới để phân biệt lượt tích hợp. Kiểm thử phát hiện và đã sửa lỗi import runtime, timeout và cách nhường router cho module khác. Chưa có xác nhận của Huy/Vỹ hoặc nghiệm thu bản nhóm. |

## Cập nhật sau ghép main ngày 23/11/2026

- Nhánh làm việc là `task-08/huy`, đã ghép `origin/main` tại `a86d371`. Backend riêng cũ đã bỏ; code Huy chuyển vào `src/modules/check-in` và `src/modules/hoi-vien`. Cấu hình/token demo cũ trên máy đã chuyển sang `web/backend/.env` và `.local`, không đưa vào Git.
- Giữ nguyên truy vấn/SP Huy và hợp đồng HTTP. Middleware xác thực chung hỗ trợ cả HoiVien/PT và LeTan/QuanLy/ThietBi. Hai module Huy/PT chạy cùng một app và pool; đã thử cùng token hội viên qua cả `/api/pt` và `/api/hoi-vien`.
- `npm test` chạy cả 23 ca PT cũ và 16 ca API/client/ghép module Huy. `npm run test:huy` trong frontend kiểm tra thêm tab PT thật hoạt động khi Huy chưa đăng nhập, ngoài hai ca tương tác Huy.
- Bộ PT HTTP/SQL mặc định vẫn yêu cầu SQL Server 2022. Trên máy chỉ có SQL Server 2025, chạy `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-task8-pt.ps1 -ServerInstance localhost -AllowNewerServer -LogPath web/backend/test/huy/ket-qua-pt-sql2025.txt` từ gốc repo. Tùy chọn mới chỉ cho phép bản mới hơn 2022; không đổi các assertion nghiệp vụ và không ghi đè log/ảnh SQL Server 2022 đã có của Vỹ.
- [Kết quả hồi quy PT trên SQL 2025](../test/huy/ket-qua-pt-sql2025.txt) giữ riêng với bằng chứng gốc của Vỹ. Lượt kiểm này không chạy/chụp lại trình duyệt hoặc ảnh báo cáo.
- Màn bán gói của Quyên và báo cáo Mỹ vẫn theo trạng thái được main bàn giao; chưa coi đây là nghiệm thu toàn hệ thống hoặc seed chung.

Kết quả lượt ghép main: backend 39/39, tương tác React 3/3, HTTP/SQL Huy 8 nhóm (Node đếm 9/9), HTTP/SQL PT 16 ca (Node đếm 17/17), build đạt. Các lượt SQL dùng SQL Server 2025 compatibility 160.
