# Task 08 — Vỹ: lịch PT, hoàn thành buổi và InBody

Phần triển khai riêng của Vỹ, theo mục **Task 8** trong `Task mức vật lí.docx` ở thư mục cha. React → API Node.js → SQL Server 2022. Mô-đun dùng lại thủ tục Task 6/7; không sửa thủ tục hoặc schema của nhóm. Chưa ghép vào khung web chung do Mỹ phụ trách.

## Phạm vi và đầu ra

| Người sử dụng | Màn hình và thao tác | Kết quả cần đối chiếu |
| :--- | :--- | :--- |
| Hội viên | Chọn đăng ký PT, ngày, PT/ca trống; đặt và hủy lịch của mình | Đặt/hủy giữ nguyên `SoBuoiConLai`; đặt thành công giữ một chỗ; ca đã có người đặt trả HTTP 409 |
| PT | Xem lịch dạy theo ngày; hoàn thành buổi do mình phụ trách | Lịch `HoanThanh`, một chi tiết buổi, trừ đúng một buổi, một khoản hoa hồng trong giao dịch SQL |
| PT | Xem, thêm và sửa InBody của buổi hoàn thành | BMI từ SQL; sửa đúng `MaInBody`; không trừ thêm buổi hoặc ghi thêm hoa hồng |

API đánh giá và lịch sử hội viên do Huy phụ trách. Bán gói, voucher và hóa đơn thuộc Quyên; khung web và báo cáo thuộc Mỹ. Các truy vấn hỗ trợ chọn gói/ca và danh sách lịch trong mô-đun này chỉ phục vụ màn PT của Vỹ.

Nguồn đối chiếu: [báo cáo đang làm](../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md), [đặc tả](../../docs/dac-ta/Dac_Ta_Nghiep_Vu_FitLife_Hub.md), [bàn giao Task 7 PT](../../sql/04-procedure-function/huong-dan-task7-pt.md). Word còn phần cũ về chứng chỉ PT; theo `BR-PT07` hiện hành đã bỏ yêu cầu này. Không dùng tên cột cũ của đặc tả để thay tên trong SQL thật.

## Cài và chạy local

1. Dùng Node.js **22.12 trở lên** (đã kiểm tra bằng 24.22.2), SQL Server 2022 và npm. Nếu Windows Authentication, cần ODBC Driver 17 for SQL Server cùng gói tùy chọn `msnodesqlv8`.
2. Quyên cung cấp CSDL demo nhỏ đã cài schema/FK, seed và [bộ thủ tục Task 7 PT](../../sql/04-procedure-function/cai-task7-pt.sql). Không chạy phần `CREATE DATABASE FitLifeHubDB` trong `Final.sql` đè lên CSDL có dữ liệu. Bộ thử tự động bên dưới tự dựng CSDL riêng.
3. Từ gốc repo:

```powershell
Set-Location web/task8-pt
npm ci
Copy-Item .env.example .env
```

Điền `.env` theo máy và CSDL demo thật. Mẫu dùng `.\MSSQL2022`, Windows Authentication, ODBC 17. `MSSQL_TRUST_SERVER_CERTIFICATE=true` phục vụ chứng chỉ tự ký ở máy local; môi trường có chứng chỉ hợp lệ dùng `false`. SQL login cũng được hỗ trợ: `MSSQL_DRIVER=tedious`, `MSSQL_TRUSTED_CONNECTION=false`, `MSSQL_USER`, `MSSQL_PASSWORD`. Với SQL login/`tedious`, khi dùng cổng TCP thì đặt `MSSQL_SERVER` là host và `MSSQL_PORT`, không kèm tên instance; `MSSQL_PORT` chưa áp dụng nhánh Windows Authentication.

DBA cấp user API vào role trong [quyen-service-pt.sql](server/quyen-service-pt.sql). Role chỉ được gọi sáu SP và đọc chín bảng cần cho màn hình, không cấp DML trực tiếp. Không thêm người dùng web vào role này và không dùng `db_owner` làm cấu hình bàn giao.

4. Lấy `MaHV` và `MaHLV` thật từ seed nhỏ. Tạo mã truy cập cho từng tài khoản demo, ví dụ nếu các mã đã bàn giao là 101 và 201:

```powershell
npm run account -- HoiVien 101
npm run account -- PT 201
```

Đây là ví dụ lệnh, không bảo đảm hai mã trên tồn tại. Script ghi **hash** vào `.local/identities.json`, ghi token vào file `.local/token-…txt` riêng và chỉ in đường dẫn. Mở file tương ứng, dán token vào màn demo. `.local/`, `.env` và `node_modules/` đã được bỏ qua bởi Git. Tạo tài khoản thử không tạo hồ sơ SQL và không tự xác nhận mã seed hợp lệ. Token chỉ dùng local, không hết hạn tự động; bỏ dòng hash và khởi động lại API để thu hồi. Đóng tab/đổi tài khoản xóa token khỏi bộ nhớ trình duyệt.

5. Mở hai terminal tại `web/task8-pt`:

```powershell
# Terminal 1
npm run server
```

```powershell
# Terminal 2
npm run dev
```

Mở `http://127.0.0.1:5173`. API chỉ bind `127.0.0.1:3008`; Vite chuyển tiếp `/api/pt` tới API, không bật CORS. Nếu đổi cổng API, chỉnh cả `.env` và `vite.config.mjs`. `npm run build` tạo `dist/`; lệnh này chỉ đóng gói React, không tự cấu hình hosting cho Node/SQL Server.

## Bàn giao API cho Mỹ

Tất cả đường dẫn dưới đây bắt đầu bằng `/api/pt`. Thành công trả `{ "data": ... }`; lỗi trả `{ "error": { "code": "56011", "message": "…" } }`. Tên cột trong kết quả giữ kiểu `MaLichHen`, `SoBuoiConLai` của SQL; tên trường request dùng bảng dưới. Không nhận `maHV` người gọi hoặc `maHLV` người gọi từ client. Riêng `maHLV` khi đặt là PT được chọn, `maHV` trong InBody là học viên được đo; SQL kiểm tra lại liên kết.

| Method và đường dẫn | Vai trò | Tham số/body | Kết quả |
| :--- | :--- | :--- | :--- |
| `GET /session` | Hai vai trò | Không | `{role,maHV}` hoặc `{role,maHLV}` đã xác thực |
| `GET /dang-ky` | Hội viên | Không | Mảng đăng ký PT đang hoạt động, còn buổi; có `TenGoi`, `TenCN`, `NgayBatDau`, `SoBuoiConLai`, `SoBuoiDaDat`, `SoBuoiKhaDung` |
| `GET /lich-hen` | Hội viên | Query `tuNgay`, `denNgay` | Mảng lịch của chính hội viên trong khoảng tối đa 93 ngày |
| `GET /ca-trong` | Hội viên | Query `maDK`, `ngayTap` | Kiểm tra chủ đăng ký, suy chi nhánh rồi trả PT/ca trống từ `sp_TraCuuLichTrongPT` |
| `POST /lich-hen` | Hội viên | `{maDK,maHLV,maCN,ngayTap,maCa}` | HTTP 201; dòng đặt lịch của `sp_DatLichHenPT` |
| `POST /lich-hen/:maLichHen/huy` | Hội viên | `{}` | HTTP 200; dòng kết quả hủy |
| `GET /lich-day` | PT | Query `ngayTap` | Mảng lịch đúng PT, kèm `MaHV`, `MaBuoiTap`, trạng thái, nội dung, số buổi còn lại |
| `POST /lich-hen/:maLichHen/hoan-thanh` | PT | `{noiDungTap?,ghiChuTienDo?}` | Dòng hoàn thành: mã buổi, trạng thái, số buổi, khoản hoa hồng từ SQL |
| `GET /buoi-tap/:maBuoiTap/inbody` | PT | Không | Mảng lần đo của đúng buổi mình phụ trách đã hoàn thành |
| `POST /buoi-tap/:maBuoiTap/inbody` | PT | Body InBody bên dưới | HTTP 201; `MaInBody`, `BMI`, `ThaoTac` |
| `PUT /buoi-tap/:maBuoiTap/inbody/:maInBody` | PT | Cùng body InBody | HTTP 200; sửa đúng mã đo, không tạo lần đo mới |

Body InBody:

```json
{
  "maHV": 101,
  "ngayDo": "2026-11-19",
  "chieuCao": "170.00",
  "canNang": "68.00",
  "tyLeMoPBF": "18.50",
  "khoiLuongCoSMM": "30.00",
  "ghiChu": null
}
```

ID trong JSON phải là số nguyên dương thuộc `INT`. Ngày là `YYYY-MM-DD` hợp lệ. Chỉ số nhận số hoặc chuỗi thập phân dấu chấm, dương, tối đa `999.99`, không quá hai chữ số thập phân. API không tự làm tròn hoặc cắt dữ liệu. Nội dung/tiến độ tối đa 500 đơn vị UTF-16; ghi chú InBody tối đa 255, tương ứng `NVARCHAR` trong SQL. Không nhận BMI. `null` ở văn bản tùy chọn được truyền đúng vào SP.

HTTP 400 là đầu vào sai, 401 chưa xác thực, 403 sai quyền/chủ thể, 404 không tìm thấy, 409 xung đột trạng thái/ca/điều kiện nghiệp vụ, 503 lỗi kết nối/timeout. Giữ `error.code` để ghép ca demo và hiển thị thông báo tiếng Việt; không hiện câu SQL, thông tin kết nối hoặc raw exception. Các mã nghiệp vụ giữ dải Task 6/7. Không tự gửi lại lệnh ghi khi lỗi mạng/timeout: tải lại lịch/lần đo để xác định lệnh trước có thành công không.

### Ghép vào khung chung

Backend xuất `createPtRouter({repository,authenticate})` trong [router.mjs](server/pt/router.mjs). `authenticate` của web chung phải kiểm tra session/token rồi gắn `req.principal={role:'HoiVien',maHV}` hoặc `{role:'PT',maHLV}`. Không dùng một middleware chỉ đọc ID/role do client tự khai. Có thể truyền middleware này vào `createApp`, hoặc mount router vào Express chung sau JSON parser. Kết nối SQL lấy từ `connectDatabase()` hoặc pool chung, rồi gọi `createSqlPtRepository(pool,sql)` bằng cùng driver module.

```jsx
import { PtModule } from './client/PtModule.jsx';
import { createPtApi } from './client/api.js';
import './client/styles.css';

// principal lấy từ session đã xác thực. verifiedFetch là fetch của khung chung.
const api = createPtApi({ fetchImpl: verifiedFetch });
<PtModule embedded api={api} principal={principal} />;
```

Giữ `api` ổn định giữa các render, tạo lại khi đổi credential; thành phần cũng reset dữ liệu khi đổi ID chủ thể. `embedded` bỏ điều hướng của demo để dùng khung Mỹ. `demo.css` và `App.jsx` chỉ cần cho bản độc lập.

Shared SQL login của API là tài khoản dịch vụ. Không dùng `pt_api.sp_DanhTinh` theo SID Task 7 cho nhiều người trên cùng một login: web phải xác thực danh tính ở lớp Node, SP kiểm tra quyền sở hữu đối tượng. Token demo là bộ nối thử riêng cho mô-đun Vỹ; nhóm cần thay bằng cơ chế xác thực chung khi tích hợp năm vai trò.

## Kiểm thử và tiêu chí bàn giao

```powershell
# Từ web/task8-pt
npm test
npm run build
# Từ gốc repo; cần quyền tạo/xóa CSDL thử của chính lượt chạy
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-task8-pt.ps1
```

`npm test` kiểm tra HTTP client, xác thực, role, giả mạo ID, ngày/kiểu/độ dài/độ chính xác, lỗi SQL và bind InBody. [Runner SQL](../../scripts/test-task8-pt.ps1) dựng CSDL GUID từ `Final.sql`, cài thủ tục/trigger thật, nạp fixture riêng, gọi HTTP với hai hội viên/hai PT rồi đối soát DB. Runner tự xóa đúng CSDL đó kể cả khi ca thử thất bại, không nạp/sửa CSDL chung. [Mã ca tích hợp](test/sql-integration.test.mjs) và [log thực](test/ket-qua-tich-hop.txt) được giữ để chạy lại. Token sinh trong bộ nhớ và không ghi log.

Kết quả ngày **19/11/2026**: 29/29 kiểm tra API/client/xác thực đạt; 16/16 ca con HTTP + SQL thật đạt (Node đếm thêm ca tổng thành 17). SQL Server `16.0.1220.3`, compatibility `160`, ODBC 17. Hai HTTP tranh cùng PT/ngày/ca cho đúng một 201 và một 409. Sau hoàn thành, số buổi từ 12 còn 11, một chi tiết và một hoa hồng 8.333đ theo giá bán 1 triệu/12 buổi; thêm/sửa InBody cho BMI 22,49 → 23,53, số buổi vẫn 11, vẫn một hoa hồng và một bản đo. Đây là kiểm thử nghiệp vụ, thời gian trong log không phải benchmark Task 9.

Role service đã được kiểm tra quyền metadata bằng user `WITHOUT LOGIN`: có SELECT/EXECUTE cần thiết, không INSERT InBody, UPDATE đăng ký hoặc đọc bảng ánh xạ SID. Giới hạn: bộ HTTP dùng Windows user đủ quyền để dựng fixture, nên chưa chứng minh SQL service login của nhóm đã được cấp quyền đúng. Chưa kiểm tra thao tác UI bằng trình duyệt, ghép khung Mỹ, seed nhỏ chung, đăng nhập chung, hoặc xác nhận demo đủ năm vai trò. SQL chưa quy định giờ sớm nhất được hoàn thành nên API không tự thêm điều kiện giờ. Không khẳng định toàn Task 08 của cả nhóm đã hoàn thành.

Các thư viện được khóa bởi `package-lock.json`. Máy hiện tại chặn Rollup native qua Application Control; package dùng bản WASM Node chính thức qua npm alias để build, không thay cấu hình bảo vệ Windows. Tài liệu kỹ thuật tham khảo: [node-mssql](https://tediousjs.github.io/node-mssql/), [Express 5](https://expressjs.com/en/5x/api/), [Rollup WASM](https://rollupjs.org/migration/#general-changes).
