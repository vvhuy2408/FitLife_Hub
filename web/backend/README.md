# Backend chung FitLife Hub

Web dùng hai thư mục `web/frontend/` và `web/backend/`. Server Node.js chung phục vụ các API PT/InBody, check-in, hội viên, bán gói, bán lẻ, báo cáo và nhân sự dưới tiền tố `/api`.

Xem [hướng dẫn đăng nhập chung](docs/dang-nhap-demo.md) để chạy demo qua cookie, cấp tài khoản từ seed và xem phạm vi kiểm thử. Các hướng dẫn dán token bên dưới dành cho chế độ tương thích `VITE_AUTH_MODE=token`.

## Cấu trúc và phần phụ trách

- `src/app.mjs`, `src/server.mjs`: ghép router và khởi động server chung.
- `src/db/database.mjs`: kết nối SQL Server và pool dùng chung.
- `src/modules/auth/`, `src/middleware/auth.mjs`: xác thực phiên trình duyệt và token Bearer. Hồ sơ và công tác hiện tại được đối chiếu qua `src/db/session-repository.mjs`.
- `src/scripts/create-demo-account.mjs`: tạo danh tính thử local.
- `src/modules/pt/`: đặt/hủy, hồ sơ PT, lịch dạy, hoàn thành/sửa tiến độ, InBody, hiệu suất CN08/CN09, học viên CN10 và mục tiêu CN20 của Vỹ; có script quyền dịch vụ.
- `src/modules/check-in/`, `src/modules/hoi-vien/`: check-in, gói đang sở hữu, lịch sử và đánh giá của Huy; xem [hợp đồng và ca thử Huy](docs/huy.md).
- `src/modules/ban-goi/`: bán gói tại quầy và gia hạn Online của Quyên (`/api/ban-goi`); xem [hướng dẫn Quyên](docs/quyen.md).
- `src/modules/bao-cao/`: báo cáo và nhân sự của Mỹ. Xem phần quyền báo cáo bên dưới.
- `src/config/`, `src/utils/`: vị trí cấu hình và tiện ích dùng chung khi cần.
- `test/`: bộ kiểm thử API, HTTP/SQL và UI; không chứa token hoặc cấu hình thật.

Nguồn nghiệp vụ: [báo cáo đang làm](../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md), [đặc tả](../../docs/dac-ta/Dac_Ta_Nghiep_Vu_FitLife_Hub.md) và [SQL Task 6/7 PT](../../sql/04-procedure-function/huong-dan-task7-pt.md). Module Vỹ nối các luồng PT, InBody, hiệu suất, học viên và mục tiêu vào API chung. API lịch sử/đánh giá thuộc Huy; tab CN08 của Vỹ được nhúng trong trang báo cáo chung.

## Quyền báo cáo và nhân sự

Tạo token từ thư mục backend bằng `npm run account -- GiamDoc <MaNV>` hoặc `npm run account -- QuanLy <MaNV> <MaCN>` với mã đang công tác trong CSDL. Khởi động lại backend sau khi tạo token, chọn Báo Cáo & Phân Tích từ vai trò demo tương ứng rồi kết nối bằng token.

`/api/bao-cao` và các đường dẫn nhân sự cũ xác thực qua phiên hoặc token và đối chiếu công tác hiện tại. Quản lý chi nhánh xem và thao tác trong chi nhánh mình phụ trách. Giám đốc có thêm quyền so sánh toàn chuỗi, duyệt điều chuyển, duyệt chính sách hoa hồng và chạy thủ công job tổng hợp toàn chuỗi. Chạy `npm run test:my` trong từng thư mục frontend và backend để kiểm tra luồng kết nối và quyền API với dữ liệu giả.

## Luồng để Mỹ nối giao diện

| Luồng / vai trò | Thứ tự gọi và dữ liệu cần dùng | Kết quả, lỗi cần hiển thị |
| :--- | :--- | :--- |
| Đặt lịch / Hội viên | Lấy đăng ký của mình → chọn `MaDK`, ngày → lấy ca trống → chọn PT/ca → đặt → tải lại đăng ký và lịch hẹn | Đặt thành công có `MaLichHen`, trạng thái `DaDat`; số buổi còn lại giữ nguyên, số buổi khả dụng giảm do giữ chỗ. Trùng ca trả 409 (`56011`/`56013`): báo lỗi và tải lại ca trống. |
| Hủy lịch / Hội viên | Lấy lịch hẹn của mình → chọn lịch `DaDat` → hủy → tải lại lịch và số buổi khả dụng | Lịch `DaHuy`, giải phóng giữ chỗ, số buổi còn lại giữ nguyên. Hủy trước giờ bắt đầu ít nhất hai giờ; quá hạn trả 409 (`56104`), sai chủ trả 403. |
| Hoàn thành / PT | Chọn ngày → lấy lịch dạy của mình → chọn lịch `DaDat` → nhập nội dung/tiến độ tùy chọn → xác nhận → giữ `MaBuoiTap` và tải lại lịch | Lịch `HoanThanh`; SQL tạo một chi tiết, trừ đúng một buổi và ghi một khoản hoa hồng trong cùng giao dịch. Gọi lại trả 409 (`58004`); PT khác trả 403 (`58003`). |
| Thêm/sửa InBody / PT | Chọn buổi đã hoàn thành → lấy các lần đo → thêm bằng POST hoặc chọn đúng `MaInBody` để sửa bằng PUT → tải lại lần đo | Hiển thị BMI do SQL trả. Giữ mã đo sau POST để lần sửa tiếp theo dùng PUT. Số buổi/hoa hồng giữ nguyên. Sai PT/hội viên trả 403; dữ liệu ngoài miền trả 400. |

Sau lỗi mạng/timeout, đọc lại lịch hoặc lần đo để xác định lệnh trước đã ghi hay chưa; không tự gửi lại lệnh ghi. Mỗi người chỉ thao tác trong phạm vi danh tính đã xác thực. Chưa có quy tắc giờ sớm nhất được hoàn thành trong SQL hiện hành, nên API không tự thêm điều kiện giờ này.

## Hợp đồng API

Tiền tố `/api/pt`. Thành công trả `{ "data": ... }`; lỗi trả `{ "error": { "code": "56011", "message": "…" } }`. Kết quả giữ tên cột SQL như `MaLichHen`, `SoBuoiConLai`. Mảng được trả cho các GET danh sách, một dòng cho thao tác ghi.

| Method và đường dẫn | Vai trò | Query/body | Đầu ra chính |
| :--- | :--- | :--- | :--- |
| `GET /session` | Hội viên/PT/Quản lý/Giám đốc | Không | Danh tính đã xác thực: `role`, `maHV` hoặc `maHLV`, hoặc `maNV`/`maCN` |
| `GET /ho-so` | Hội viên | `maCN`, `ngayTap` | Hồ sơ PT công tác đúng chi nhánh/ngày: tên, hạng, trạng thái, chi nhánh; không quản lý chuyên môn/chứng chỉ |
| `PUT /buoi-tap/:maBuoiTap/tien-do` | PT | `{noiDungTap?,ghiChuTienDo?}` | Sửa buổi đã hoàn thành của mình; không trừ buổi/ghi hoa hồng lần nữa |
| `GET /hieu-suat` | PT | `nam`, `thang`, `ngayBaoCao?` | `{tongHop,theoChiNhanh}`; hiệu suất/hoa hồng tháng, KPI 90 ngày riêng; chưa đánh giá trả `null` |
| `GET /hoc-vien` | PT | `ngayXem?` | Học viên có gói còn buổi khả dụng, đúng quan hệ PT; kèm tiến độ gần nhất |
| `GET /hieu-suat-chi-nhanh` | Quản lý/Giám đốc | `maCN`, `nam`, `thang`, `ngayBaoCao?` | CN08; quản lý chỉ xem chi nhánh trong principal, SQL kiểm lại người xem |
| `GET /muc-tieu` | Hội viên | Không | `{mucTieu,inBodyGanNhat}` của chính mình |
| `POST /muc-tieu` | Hội viên | Body mục tiêu bên dưới | 201; tạo trạng thái `DangThucHien` |
| `PUT /muc-tieu/:maMucTieu` | Hội viên | Body mục tiêu bên dưới | Cập nhật mục tiêu của mình; không tự suy trạng thái từ InBody |
| `GET /dang-ky` | Hội viên | Không | Đăng ký PT đang hoạt động, còn buổi; `MaDK`, `TenGoi`, `MaCN`, `TenCN`, `NgayBatDau`, `SoBuoiConLai`, `SoBuoiDaDat`, `SoBuoiKhaDung` |
| `GET /lich-hen` | Hội viên | `tuNgay`, `denNgay` | Lịch của mình trong khoảng tối đa 93 ngày, gồm ngày/giờ/PT/trạng thái |
| `GET /ca-trong` | Hội viên | `maDK`, `ngayTap` | PT/ca trống tại chi nhánh suy từ đăng ký đúng chủ: `MaHLV`, `HoTen`, `MaCa`, `TenCa`, `GioBatDau`, `GioKetThuc` |
| `POST /lich-hen` | Hội viên | `{maDK,maHLV,maCN,ngayTap,maCa}` | 201; dòng đặt lịch và `MaLichHen` |
| `POST /lich-hen/:maLichHen/huy` | Hội viên | `{}` | 200; dòng kết quả hủy |
| `GET /lich-day` | PT | `ngayTap` | Lịch của mình, gồm `MaHV`, `MaBuoiTap`, trạng thái, nội dung, số buổi còn lại |
| `POST /lich-hen/:maLichHen/hoan-thanh` | PT | `{noiDungTap?,ghiChuTienDo?}` | 200; mã buổi, trạng thái, số buổi còn lại, hoa hồng |
| `GET /buoi-tap/:maBuoiTap/inbody` | PT | Không | Các lần đo của đúng buổi mình phụ trách đã hoàn thành |
| `POST /buoi-tap/:maBuoiTap/inbody` | PT | Body InBody bên dưới | 201; `MaInBody`, `BMI`, `ThaoTac` |
| `PUT /buoi-tap/:maBuoiTap/inbody/:maInBody` | PT | Cùng body InBody | 200; sửa đúng lần đo |

Body InBody minh họa; thay mã bằng dữ liệu thật:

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

ID trong JSON là số nguyên dương thuộc `INT`; ngày có dạng `YYYY-MM-DD` hợp lệ. Chỉ số nhận số hoặc chuỗi thập phân dấu chấm, dương, tối đa `999.99`, không quá hai chữ số thập phân. Nội dung/tiến độ tối đa 500 đơn vị UTF-16; ghi chú InBody tối đa 255, tương ứng `NVARCHAR`. Không gửi BMI; văn bản tùy chọn nhận `null`.

HTTP 400: đầu vào sai; 401: chưa xác thực; 403: sai quyền/chủ thể; 404: không tìm thấy; 409: xung đột trạng thái/điều kiện nghiệp vụ; 503: kết nối/timeout. Giữ `error.code` để đối chiếu ca thử và hiển thị `error.message` tiếng Việt; không hiện raw exception hoặc câu SQL.

Body mục tiêu: `{loaiMucTieu,canNangMucTieu:null|number,hanHoanThanh:null|"YYYY-MM-DD",trangThai}`. Loại là `Giảm mỡ`, `Tăng cơ` hoặc `Giữ dáng`; cân nặng nếu có phải dương, tối đa 999,99 và hai chữ số thập phân. Trạng thái sửa là `DangThucHien`, `DatDuoc` hoặc `Huy`; tạo mới chỉ nhận `DangThucHien`. Không gửi `maHV`/`maHLV`/`maNguoiXem` để tự nhận danh tính. Mục tiêu không tồn tại và mục tiêu của người khác cùng trả 404.

Giao diện đăng nhập chung mở thêm CN09/CN10 ở trang PT, CN20 ở trang Hội viên và CN08 ở trang Báo cáo. CN08/CN09/CN10 gọi API thật; lỗi API không thay bằng dữ liệu mẫu. Kỳ tháng dùng ngày tập; KPI dùng cửa sổ ngày báo cáo trừ 89 đến ngày báo cáo. Hoa hồng đọc số đã ghi, chưa phải bảng chốt lương.

## Ghép module vào backend chung

[Router](src/modules/pt/router.mjs) xuất `createPtRouter({repository,authenticate})`. Middleware của web chung xác thực session/token rồi gắn `req.principal={role:'HoiVien',maHV}`, `{role:'PT',maHLV}`, `{role:'QuanLy',maNV,maCN}` hoặc `{role:'GiamDoc',maNV}`. Không lấy mã người gọi/vai trò từ body, query hoặc header tự khai. Riêng `maHLV` khi đặt là PT được chọn; `maHV` của InBody là học viên được đo, được SP kiểm tra lại.

Mỹ dùng pool chung hoặc [connectDatabase()](src/db/database.mjs), tạo repository bằng cùng driver module rồi mount sau JSON parser:

```js
import express from 'express';
import { createPtRouter } from './src/modules/pt/router.mjs';
import { createSqlPtRepository } from './src/modules/pt/repository.mjs';

app.use('/api/pt', express.json({ limit: '16kb' }), createPtRouter({
  repository: createSqlPtRepository(pool, sql),
  authenticate: authenticateSession
}));
```

`app`, `pool`, `sql`, `authenticateSession` do backend chung cung cấp; đường import tùy nơi ghép file. Node kiểm tra danh tính/vai trò/kiểu dữ liệu, SP kiểm tra quyền sở hữu và giao dịch. Shared SQL login là tài khoản dịch vụ, không dùng ánh xạ SID Task 7 để thay danh tính nhiều người dùng. Web gọi cùng origin hoặc qua proxy của khung chung; API này không tự bật CORS.

## Chạy backend chung trên local

Cần Node.js 22.12 trở lên, SQL Server 2022 và CSDL nhỏ đã có schema/FK, seed, [bộ SP/trigger PT](../../sql/04-procedure-function/cai-task7-pt.sql). Windows Authentication cần ODBC Driver 17 for SQL Server và gói tùy chọn `msnodesqlv8`.

```powershell
# Từ gốc repo
Set-Location web/backend
npm ci
Copy-Item .env.example .env
```

Điền `.env` theo CSDL thật. Mẫu dùng Windows Authentication tại `.\MSSQL2022`; trust chứng chỉ chỉ dùng cho máy local có chứng chỉ tự ký. SQL login dùng `MSSQL_DRIVER=tedious`, trusted connection `false`, `MSSQL_USER`/`MSSQL_PASSWORD`; nếu dùng `MSSQL_PORT` thì đặt server là host, không kèm instance. `MSSQL_PORT` chưa áp dụng nhánh Windows Authentication.

DBA cấp user dịch vụ vào [role service PT](src/modules/pt/quyen-service-pt.sql): SELECT chín bảng và EXECUTE 13 SP (gồm bảy SP bổ sung), không cấp DML trực tiếp. Mã hội viên/PT phải lấy từ seed Quyên bàn giao. Để thử module PT, tạo token bằng các lệnh sau sau khi thay mã ví dụ:

```powershell
npm run account -- HoiVien 101
npm run account -- PT 201
npm run server
```

Script ghi hash vào `.local/identities.json`, token vào file `.local/token-…txt` riêng và chỉ in đường dẫn. Gửi token ở header `Authorization: Bearer <token>` bằng công cụ thử HTTP. Không đưa token lên URL hoặc Git. File `.local/` và `.env` được bỏ qua; token chỉ dùng thử local, không tự hết hạn. Xóa dòng hash và khởi động lại backend để thu hồi. Khi ghép đăng nhập chung, thay middleware token demo bằng xác thực chung. Cấu hình mới dùng `DEMO_IDENTITIES_FILE`; tên biến cũ `PT_DEMO_IDENTITIES_FILE` vẫn được hỗ trợ. Backend bind `http://127.0.0.1:3000`, module PT dùng `/api/pt`; frontend chạy bằng Vite.

## Kiểm thử và trạng thái

```powershell
# Từ web/backend
npm test
# Từ gốc repo, thử HTTP với SQL trong CSDL GUID riêng
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-task8-pt.ps1
```

Kết quả lịch sử ngày 23/11/2026: `npm test` khi đó giữ 23 ca backend/xác thực PT và thêm 16 ca API/client/ghép module Huy. Các ca PT gồm: phạm vi hội viên/PT, giả mạo ID, kiểu/ngày/độ dài/độ chính xác, mã lỗi và bind InBody. [Runner SQL](../../scripts/test-task8-pt.ps1) dựng CSDL GUID từ Final.sql, cài SP/trigger thật, nạp fixture, gọi HTTP rồi tự xóa đúng CSDL đó. [Log chạy lại ngày 23/11/2026](test/ket-qua-tich-hop.txt) có 16 ca con đạt (17 khi tính ca tổng): tranh ca một 201/một 409; hoàn thành 12→11 buổi, một chi tiết/một hoa hồng 8.333đ; thêm/sửa InBody không trừ thêm buổi hoặc tạo thêm hoa hồng. Phần cuối log ghi riêng kết quả bốn bước UI.
Ngày 24/11/2026, chạy lại `npm test` đạt 23/23 ca backend/xác thực: phạm vi hội viên/PT, giả mạo ID, kiểu/ngày/độ dài/độ chính xác, mã lỗi và bind InBody. [Runner SQL](../../scripts/test-task8-pt.ps1) dựng CSDL GUID từ Final.sql, cài SP/trigger thật, nạp fixture, gọi HTTP rồi tự xóa đúng CSDL đó. [Log chạy lại ngày 24/11/2026](test/ket-qua-tich-hop.txt) có 16 ca con đạt (17 khi tính ca tổng): tranh ca một 201/một 409; hoàn thành 12→11 buổi, một chi tiết/một hoa hồng 8.333đ; thêm/sửa InBody không trừ thêm buổi hoặc tạo thêm hoa hồng. Phần cuối log ghi riêng kết quả bốn bước UI và ca chuyển ngày/chọn lại lịch để kiểm tra xóa bản nháp nội dung, tiến độ. Đã sửa màn PT xóa hai trường này khi đổi lịch, tránh ghi nhầm bản nháp sang buổi khác.

Các kết quả ngày 23–24/11 trên dùng fixture/token riêng. Ngày **29/11/2026**, [runner seed chung và cookie](../../scripts/test-task8-pt-seed-chung.ps1) đã chạy form React hiện tại → `createApp`/các repository/pool chung → SQL Server 2022 Express `16.0.1220.3`, compatibility 160: **14/14 ca**, **31 truy vấn đối soát**, **5 ảnh**. Đã kiểm đặt/hủy, lịch dạy/hoàn thành, thêm/sửa InBody, quyền/sai chủ/gọi lặp và hai phiên cookie tranh ca; CSDL GUID, API/Vite/Edge/pool/cache đã dọn. Xem [kết quả và cách chạy lại](../../docs/bao-cao/images/task8-vy/2026-11-29/xac-nhan-final/ket-qua-thu.md).

Ngày **30/11/2026**, đã nối đủ sáu nhóm web PT còn thiếu: hồ sơ, sửa tiến độ, CN08/09/10/20. Backend `npm test` đạt **121/121**, riêng PT **31/31**; frontend đạt **35/35** hồi quy Huy/PT và **15/15** mục tiêu/hồ sơ/hiệu suất/tiến độ/báo cáo. `npm run build` đạt, còn cảnh báo bundle lớn hơn 500 kB của app chung. [Lượt tích hợp mới](../../docs/bao-cao/images/task8-vy/2026-11-30/bo-sung-pt/manifest.json) đạt **21/21 ca, 75 truy vấn, 11 ảnh**; [đối soát gốc](../../docs/bao-cao/images/task8-vy/2026-11-30/bo-sung-pt/doi-soat-sql.json) giữ hash 31 nguồn/11 ảnh, sáu tài khoản thử chỉ tồn tại trong bộ nhớ. Đã xác nhận đổi tháng/năm/ngày báo cáo thực sự đổi truy vấn, tháng và KPI 90 ngày độc lập, mục tiêu nullable/đạt/hủy và quyền chéo bị chặn. Sửa tiến độ, InBody và mục tiêu không thay số buổi/hoa hồng. [Cleanup](../../docs/bao-cao/images/task8-vy/2026-11-30/bo-sung-pt/cleanup.json) xác nhận CSDL GUID đã xóa; không sửa CSDL có sẵn. CN10 lấy danh sách và tiến độ bằng hai lượt đọc, không cam kết snapshot chung khi có giao dịch đồng thời.

Chạy lại toàn bộ phần Vỹ từ gốc repo; dùng thư mục mới để giữ nguyên minh chứng:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-task8-pt-seed-chung.ps1 -ServerInstance .\MSSQL2022 -EvidenceDirectory docs/bao-cao/images/task8-vy/chay-lai-pt
```

Bộ HTTP dùng Windows user đủ quyền; role service ở lượt fixture kiểm tra metadata bằng user WITHOUT LOGIN, chưa thử HTTP qua SQL service login ít quyền thật. Lượt mới xác nhận phần Vỹ trong app chung, chưa nghiệm thu đầy đủ năm vai trò. Không dùng thời gian kiểm thử làm benchmark Task 9.

## Chạy lại và chụp ảnh sau đối soát SQL

Cài dependencies ở cả `web/backend` và `web/frontend` bằng `npm ci`. Cần Microsoft Edge local (hoặc đặt `PT_BROWSER_PATH` trỏ tới trình duyệt Chromium tương thích). `playwright-core` chỉ điều khiển trình duyệt đã cài, không tải thêm bộ trình duyệt.

```powershell
# Từ gốc repository
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-task8-pt.ps1 -CaptureUi
```

Runner dựng CSDL GUID riêng từ schema/SP/trigger hiện tại, chạy 16 ca HTTP, rồi mở React và thao tác đặt lịch → PT hoàn thành → thêm/sửa InBody. Token chỉ giữ trong bộ nhớ và sessionStorage của profile thử. Mỗi ảnh được chụp **sau** truy vấn SQL xác nhận trạng thái, số buổi, số chi tiết, hoa hồng và số đo; không sửa dữ liệu để tạo ảnh. Ngày thử UI kế tiếp ngày fixture HTTP để tránh trùng ca; bộ đếm trước UI đọc trực tiếp từ SQL.

Khi đạt cả bốn bước, lưu `01-dat-lich.png`, `02-hoan-thanh.png`, `03-inbody.png`, `04-sua-inbody.png`, `ket-qua-thu.md` và `doi-soat-sql.json` trong `docs/bao-cao/images/task8-vy/YYYY-MM-DD/`. JSON giữ câu truy vấn, tham số, dữ liệu trả về, mốc kiểm tra/chụp và SHA-256 của ảnh/mã nguồn. Log tổng tại [ket-qua-tich-hop.txt](test/ket-qua-tich-hop.txt). Sau chạy, tự đóng API/Vite/trình duyệt và xóa CSDL, profile, cache và ảnh trung gian do lượt đó tạo.

Ảnh của runner fixture được cắt đúng vùng PT/đặt lịch để loại các vùng còn mock trong khung token cũ. Xem [kết quả và chú thích ảnh ngày 23/11/2026](../../docs/bao-cao/images/task8-vy/2026-11-23/ket-qua-thu.md). Ảnh seed chung/cookie ngày 29/11 dùng runner riêng nêu trên và giữ đầy đủ phiên đăng nhập của app hiện tại; hai loại minh chứng không thay thế nhau.

## Phần Huy trên cùng backend

Xem [hướng dẫn Huy](docs/huy.md) để chạy check-in, lịch sử/đánh giá, tạo demo riêng hoặc cấu hình seed nhóm. `src/server.mjs` tạo cả repository Huy/PT bằng cùng pool SQL; API dùng chung cổng 3000 và định dạng `{data}` / `{error:{code,message}}`. User SQL dịch vụ cần các quyền tương ứng của module sẽ chạy; chưa thử HTTP qua login ít quyền thật.

`npm run test:sql:huy` tạo/xóa CSDL GUID độc lập cho Huy; `npm run demo:setup:huy` tạo CSDL demo được giữ để thử giao diện, chỉ chạy khi chưa có cấu hình local. Không cần chạy lại setup nếu đã chuyển cấu hình từ backend Huy cũ.

Để kiểm tra tương thích PT trên SQL Server mới hơn 2022, runner có `-AllowNewerServer`; mặc định vẫn yêu cầu 2022. Kết quả của lượt ghép Huy ở [log SQL 2025 riêng](test/huy/ket-qua-pt-sql2025.txt), không thay thế log và ảnh gốc của Vỹ.
Ảnh cắt đúng vùng PT/đặt lịch để loại các vùng còn mock trong khung chung. Kết quả này dùng fixture tổng hợp trên SQL Server local; chưa xác nhận seed chung hoặc demo toàn hệ thống. Xem [kết quả và chú thích ảnh ngày 24/11/2026](../../docs/bao-cao/images/task8-vy/2026-11-24/ket-qua-thu.md). Lượt UI này hoàn thành thêm một buổi sau bộ HTTP: số buổi 11→10, hoa hồng 8.334đ do làm tròn lũy kế; hai lần thêm/sửa InBody giữ nguyên các số này.
