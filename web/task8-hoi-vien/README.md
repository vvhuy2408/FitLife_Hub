# Task 8 — Huy: API check-in, lịch sử và đánh giá hội viên

Phần Huy theo [Task mức vật lí, mục Task 8](https://docs.google.com/document/d/1h3XpW390-X94S38uXVKm8uXky6ogvPOZkra0vC9Hn1M/edit): viết API Node.js, nối màn check-in và lịch sử/đánh giá vào frontend chung của Mỹ. Dùng lại `sp_KiemTraCheckIn`, các truy vấn KB7 của Huy và `sp_GuiDanhGiaPT` của Vỹ. Không đổi SQL nghiệp vụ, backend PT, màn bán gói hoặc báo cáo của thành viên khác.

## Chạy bản demo riêng đã chuẩn bị

Cần Node.js >=22.12, SQL Server local, Windows Authentication và ODBC Driver 17. Các lệnh dưới chạy từ gốc repository.

```powershell
cd web/task8-hoi-vien
npm ci
# Chỉ chạy lần đầu khi chưa có .env hoặc dữ liệu .local.
npm run demo:setup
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
- Cài `sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql` và `sp-gui-danh-gia-pt.sql` trong đúng CSDL. API lịch sử dùng truy vấn có tham số trong `server/repository.mjs`, dựa trên bốn file `sql/06-benchmark/kb7-*.sql`.
- Nếu thử bán gói, cài lần lượt `sp-tao-dang-ky-goi-hoi-vien.sql`, `sp-thanh-toan-chung-hoa-don.sql`, `sp-thanh-toan-goi-hoa-don.sql`. `sp_LapHoaDonGoi` của Quyên gọi `sp_TaoDangKyGoi` trong cùng giao dịch. API Huy **không** tạo đăng ký thêm lần nữa sau thanh toán.
- Cấp token với mã thực từ seed: `npm run account -- HoiVien <MaHV>`, `npm run account -- LeTan <MaNV> <MaCN>`, `npm run account -- QuanLy <MaNV> <MaCN>`, hoặc `npm run account -- ThietBi <MaThietBi>`. Script chỉ tạo credential local, không tạo hồ sơ người dùng trong SQL. Khởi động lại API sau khi cấp hoặc thu hồi token.
- SQL login: dùng `MSSQL_DRIVER=tedious`, `MSSQL_TRUSTED_CONNECTION=false`, cấu hình `MSSQL_USER` và `MSSQL_PASSWORD` trong `.env`. Không đưa mật khẩu/token vào biến `VITE_*` hoặc Git. Windows Authentication dùng `msnodesqlv8` như mẫu.

`server/quyen-service.sql` chuẩn bị role chỉ SELECT 13 bảng và EXECUTE hai SP, không cấp DML trực tiếp. DBA gán user dịch vụ khi triển khai. Lượt chạy local hiện dùng quyền Windows của người chạy; chưa xác nhận HTTP qua SQL service login ít quyền thật.

Đã kiểm tra quyền role bằng user thử `WITHOUT LOGIN` trong CSDL kiểm thử: có SELECT/EXECUTE cần thiết, không có INSERT trực tiếp vào log. Kiểm tra metadata này không thay cho chạy HTTP bằng login dịch vụ thật.

## Hợp đồng API để Mỹ ghép backend chung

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

Router có bộ lọc đường dẫn trước xác thực, nhường API của Quyên/Vỹ/Mỹ cho router tương ứng:

```js
import { createHuyRouter } from './task8-hoi-vien/server/app.mjs';
import { createSqlRepository } from './task8-hoi-vien/server/repository.mjs';

app.use('/api', express.json({ limit: '8kb' }), createHuyRouter({
  repository: createSqlRepository(pool, sql),
  authenticate: authenticateSession,
}));
```

Backend chung cung cấp `pool`, driver `sql` và middleware `authenticateSession`. Middleware gắn `req.principal={role:'HoiVien',maHV}`, `{role:'LeTan'|'QuanLy',maNV,maCN}` hoặc `{role:'ThietBi',maThietBi}` từ credential đã xác thực. API xác nhận hồ sơ/công tác/thiết bị trong CSDL, giới hạn đúng chủ và chi nhánh. Không lấy danh tính từ body/query. Token demo không tự hết hạn, chỉ dành cho bản chạy local; khi ghép đăng nhập chung, thay middleware token demo.

## File frontend thuộc Huy

- `src/features/check-in/CheckInPage.jsx`, `api.js`: danh sách cổng thật, check-in, nhật ký, bắt lỗi và chặn gửi trùng khi đang chờ.
- `src/features/hoi-vien/HoiVienPage.jsx`, `api.js`: đăng ký gói, lọc lịch sử, đánh giá, hiển thị InBody và làm mới sau ghi. Đổi danh tính sẽ ẩn dữ liệu cũ; hủy request đọc cũ.
- `src/features/HuyConnection.jsx`, `huy-session.js`, `huy-client.mjs`: kết nối token local, cấu hình riêng phần Huy, chuẩn hóa phản hồi/lỗi và timeout, không tự retry lệnh ghi.
- Giữ nguyên `DatLichPTTab.jsx`, `api-pt.js`, `features/pt` và backend `task8-pt`. Khi Vỹ còn dùng mock, trang cha cấp gói minh họa cho tab PT để bạn ấy làm độc lập. Khi Vỹ tắt mock, dùng đăng ký thật từ Huy; hai props `maHV`/`dsGoi` không đổi.

## Kiểm thử và giới hạn

```powershell
# web/task8-hoi-vien
npm test
npm run test:sql
# web/frontend
npm run test:huy
npm run build
```

`test:sql` tự tạo CSDL `FitLife_Task8_Huy_Test_<GUID>` rồi xóa đúng CSDL đó trong `finally`; không sử dụng CSDL trong `.env`. Có thể truyền cấu hình SQL bằng biến môi trường của tiến trình. Fixture là dữ liệu tổng hợp, không phải seed dùng chung đã được nhóm nghiệm thu.

Kết quả ngày 23/11/2026 lưu tại [API/client](test/ket-qua-api.txt), [tích hợp SQL](test/ket-qua-sql.txt), [tương tác React](test/ket-qua-react.txt). Máy chạy SQL Server 2025 `17.0.1155.3`, compatibility 160; không gọi đây là kết quả SQL Server 2022. Build còn cảnh báo bundle lớn có sẵn. Đã kiểm tra frontend/proxy trả HTTP 200 với token local. Chưa kiểm tra hiển thị/tương tác bằng trình duyệt thật, CSDL/seed nhóm, SQL service login thật hoặc reviewer Vỹ xác nhận.

## Nhật ký AI ngày 23/11/2026

| Công việc/Mục đích | Đầu vào Prompt | Đầu ra | Đánh giá và điều chỉnh |
| --- | --- | --- | --- |
| Nối phần Huy của Task 8 vào frontend Mỹ | Huy yêu cầu viết/nối API theo ảnh phân công và tài liệu Task mức vật lí; giữ phần PT cho Vỹ | API check-in/lịch sử/đánh giá, adapter frontend, token local, demo riêng và các bộ kiểm thử | Đã chạy 14 kiểm tra API/client, 2 kiểm tra tương tác React và 8 nhóm kiểm thử HTTP/SQL (Node đếm cả ca tổng thành 9); build đạt. Kiểm thử phát hiện và đã sửa lỗi import runtime, timeout và cách nhường router cho module khác. Chưa có xác nhận của Huy/Vỹ hoặc nghiệm thu bản nhóm. |
