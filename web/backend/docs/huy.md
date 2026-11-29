# Task 8 — Huy: API check-in, lịch sử và đánh giá hội viên

## CN04/CN05 — Check-in theo giờ và hội viên cần chăm sóc (28/11/2026)

- Đăng nhập **quản lý chi nhánh → Kiểm Soát Cổng → DS Check-in & Cảnh báo (CN04, CN05)**. Chỉ quản lý đang công tác hợp lệ được đọc. Chi nhánh lấy từ phiên, không nhận mã chi nhánh/vai trò/nhân sự từ query. Lễ tân tiếp tục dùng CN01/CN07 và quét cổng; tab CN04/CN05 không hiện cho lễ tân trong chế độ đăng nhập chung.
- CN04 chọn ngày Việt Nam và khung giờ nguyên `[từ,đến)`, mặc định 0–24. Gồm giờ đầu, không gồm giờ cuối; không chọn qua đêm. Có biểu đồ số lượt theo giờ, tổng lượt, số hội viên khác nhau trong cả khung giờ, tên/mã cổng và giờ vào VN. Giữ các lượt lặp của cùng hội viên. Đây là **lượt vào, không phải số khách đang có mặt** vì không có check-out.
- CN05 lấy ngày hiện tại từ SQL Server theo UTC+7. Nhóm sắp hết: Trọn gói đang hiệu lực còn 0–7 ngày; PT đang hiệu lực còn 1–3 buổi (số buổi còn lại, không trừ giữ chỗ). Nhóm vắng lâu: đã từng đến và lần cuối từ 30 ngày trước; chưa từng đến thì đăng ký đang hiệu lực đã bắt đầu **trên 30 ngày**. Lần vào cuối xét toàn chuỗi. Không lấy gói chưa bắt đầu, hủy, hết hạn/hết buổi hoặc vé Spa.
- Giữ quy ước SP Task 7 hiện tại: **Trọn gói theo chi nhánh hồ sơ; PT theo chi nhánh gói PT**. Một hội viên có thể xuất hiện ở cả hai cơ sở cho hai loại dịch vụ khác nhau. Huy hỏi đề xuất thực tế trong lúc triển khai; đề xuất là giữ trách nhiệm theo từng dịch vụ, đã ghi rõ trên UI. Quy ước này khác `BR-CN05-01` trong đặc tả cũ (mọi gói theo chi nhánh hồ sơ); chưa tự sửa đặc tả/báo cáo hoặc ghi là nhóm đã phê duyệt thay đổi nghiệp vụ.
- CN05 hiển thị một dòng/đăng ký; thống kê riêng số đăng ký và số hội viên khác nhau ở từng nhóm, không cộng hai nhóm thành số hội viên duy nhất. CN04 và mỗi nhóm CN05 phân trang riêng 50 dòng; số tổng/biểu đồ tính trên toàn bộ kết quả. Phân trang thực hiện tại lớp API sau khi SP đọc kết quả, chưa phải tối ưu truy vấn phân trang SQL hoặc kết quả đo hiệu năng trên dữ liệu lớn.
- Đọc CN04/CN05 độc lập; lỗi một phần không biến thành danh sách rỗng thành công hoặc che phần còn lại. Đổi bộ lọc/phiên hủy request cũ, bỏ phản hồi muộn và ẩn dữ liệu thuộc phạm vi cũ. Nút **Tải lại danh sách** tải lại cả hai phần. Các chức năng này chỉ đọc; không gửi tin nhắn hoặc sửa hồ sơ/gói.

API trong backend chung, module `check-in`:

- `GET /api/check-in/theo-gio?ngay=YYYY-MM-DD&tuGio=0&denGio=24&trang=1` gọi `dbo.sp_DanhSachCheckInTheoGio`, trả `DanhSach`, `TongHopGio`, `TongLuot`, `TongHoiVien`, `Trang`, `TongTrang` và các bộ lọc đã áp dụng.
- `GET /api/check-in/can-cham-soc?trangSapHet=1&trangVang=1` dùng `dbo.sp_HoiVienCanChamSoc`, bổ sung tên gói/ngày bắt đầu/chi nhánh và số ngày vắng. Trả ngày SQL hiện tại cùng hai nhóm `SapHet`/`Vang`; mỗi nhóm có `DanhSach`, `TongHoiVien`, `TongDangKy`, `Trang`, `TongTrang`.

Chuẩn bị CSDL demo đang dùng: cài `sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql` sau schema `Final.sql`. Nếu dùng login dịch vụ ít quyền, cài `src/modules/hoi-vien/quyen-service-huy.sql` rồi `src/modules/check-in/quyen-service-reports.sql`, gán user dịch vụ vào `fitlife_huy_api` (quyền SELECT/EXECUTE cần thiết, không ghi trực tiếp bảng). Cần nhân sự `QuanLy` và công tác hiện tại đúng chi nhánh. Tạo tài khoản bằng `npm run login-account -- <ten-dang-nhap> NhanSu <MaNV>` theo [hướng dẫn đăng nhập chung](dang-nhap-demo.md); không tự tạo tài khoản/mật khẩu dùng chung trong Git. `demo:setup:huy` đã bổ sung cài SP đọc cho CSDL demo mới; chưa chạy lại setup này và chưa thêm quản lý vào seed nhỏ của setup. Runner tự kiểm thử bên dưới tự chuẩn bị quản lý trong CSDL GUID riêng.

```powershell
# web/backend
npm test
npm run test:sql:cn04-cn05
npm run test:browser:cn04-cn05
# web/frontend
npm run test:huy
npm run build
```

Kết quả 28/11/2026: backend 108/108, React Huy/PT 35/35 (CN04/CN05 6 ca), HTTP/SQL CN04/CN05 8/8 (7 nhóm), Edge + seed Task 5 chung 1/1. Hồi quy SQL CN01/CN07/CN06/CN03 32/32; build và diff check đạt, còn cảnh báo bundle >500 kB. Browser dùng bản seed trong CSDL GUID và thêm fixture quản lý/hội viên/gói/lượt vào, kiểm UI lọc `[17,20)`/`[20,24)`, biểu đồ, phân trang 50 dòng, tiêu chí CN05 và dữ liệu check-in không đổi. Ảnh/JSON: `web/backend/.local/cn04-cn05-shared-seed/` (ignored). SQL thực tế 2025 `17.0.1155.3`, compatibility 160; chưa native 2022, chưa HTTP bằng login SQL dịch vụ ít quyền thật, chưa benchmark. Quyền role kiểm metadata bằng user `WITHOUT LOGIN`. Không sửa CSDL nhóm hoặc `.env` của máy; không thay các SP nghiệp vụ hiện có, job/báo cáo chuỗi của Mỹ.

## CN03 — Hội viên gia hạn gói trực tuyến (28/11/2026)

- Đăng nhập tài khoản **hội viên → Gia hạn gói (CN03)**. Chọn đăng ký đã bắt đầu, chưa hủy; chọn một gói Trọn gói/PT cùng loại, voucher đã đổi (nếu có), VNPay hoặc Thẻ. Không gia hạn vé Spa, không thu tiền mặt online. Giữ kiểu card/form/nút và màu hiện có.
- **Thanh toán mô phỏng**, chưa tích hợp ngân hàng/VNPay thật. Giao diện và hộp xác nhận ghi rõ không chuyển tiền thật. Xác nhận tạo hóa đơn, đăng ký và Loyalty trong CSDL demo bằng transaction hiện có của Quyên/Huy; không có gateway callback hay chứng cứ thu tiền thật.
- Dùng lại các API `/api/ban-goi`: danh mục gói; `hoi-vien/:maHV/gia-han`, `voucher`, `hoa-don?soDong=50`; POST `hoa-don`; GET `hoa-don/:maHD`. Không thêm backend riêng hoặc sửa SQL nghiệp vụ. Body ghi chỉ có `phuongThucTT`, `maDKGiaHan`, `danhSachGoi: [{maGoi,soLuong:1}]` và `maDoi` tùy chọn. Danh tính, chi nhánh, giá và ngày hiệu lực do server xác định.
- Cần thẻ đang hoạt động. Trọn gói còn hạn nối sau cả chuỗi đã mua; gói hết hạn bắt đầu ngày thanh toán VN. PT tạo đăng ký riêng, giữ chi nhánh PT cũ và số buổi cũ. Kết quả hiển thị mã hóa đơn, tiền/điểm thực tế, mã/ngày/số buổi đăng ký mới; tải lại các thẻ gói ở đầu trang.
- Không tự retry POST. Nếu đã nhận MaHD nhưng chưa đọc được chi tiết, chỉ **Đọc lại hóa đơn**. Khi mất phản hồi/500/kết quả không hợp lệ, chặn ghi tiếp, giữ cờ đối chiếu theo hội viên trong bộ nhớ và `sessionStorage` (nếu trình duyệt cho phép), kể cả đổi tab hoặc tải lại trang. Tải lại hóa đơn, mở hóa đơn online phù hợp rồi xác nhận **Đã đối chiếu, kết thúc lượt này**. Không thấy hoặc chưa chắc đúng giao dịch thì liên hệ lễ tân. Đây là phục hồi thủ công cho demo; API hiện chưa có idempotency key để bảo đảm chống trùng trên mọi thiết bị/phiên.
- API danh sách chỉ trả tối đa 50 hóa đơn gần nhất. Không thấy giao dịch trong danh sách không chứng minh giao dịch chưa ghi. Phản hồi cũ khi đổi phiên không được hiển thị cho hội viên mới.

Chuẩn bị trên CSDL demo: schema `Final.sql`; theo thứ tự `sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql`, `sp-thanh-toan-chung-hoa-don.sql`, `sp-thanh-toan-goi-hoa-don.sql`, `task7-tra-cuu-ban-goi.sql`. Cần danh mục gói, hồ sơ/Loyalty, đăng ký cũ và thẻ hoạt động. `demo:setup:huy` đã có các SP này. Nếu dùng SQL login dịch vụ ít quyền, cần quyền của phân hệ bán gói trong `task7-quyen-hoa-don.sql` (role `flh_api`, cùng các phụ thuộc nêu trong file), ngoài quyền Huy/auth hiện có; không cấp ghi trực tiếp bảng.

Lặp lại kiểm thử từ thư mục tương ứng:

```powershell
# web/frontend
npm run test:huy
npm run build
# web/backend — SQL Server local; mỗi runner chỉ tạo/xóa CSDL GUID riêng
npm test
npm run test:sql:cn03
npm run test:browser:cn03
```

Kết quả 28/11/2026: backend 102/102; React Huy/PT/CN01/CN07/CN06/CN03 29/29 (CN03 8 ca); HTTP/SQL CN03 8/8 (7 nhóm); Edge headless + seed Task 5 chung 1/1; build đạt, còn cảnh báo bundle >500 kB. SQL thực tế 2025 `17.0.1155.3`, compatibility 160; chưa native SQL Server 2022 hoặc HTTP bằng login SQL dịch vụ ít quyền thật. Browser thêm hai hồ sơ riêng vào bản seed trong CSDL GUID, mua gói/cấp thẻ qua API thật rồi thao tác UI gia hạn Trọn gói/PT, chủ động làm mất phản hồi sau commit, tải lại trang và đối chiếu hóa đơn mà không gửi lại POST. Ảnh/JSON nằm trong `web/backend/.local/cn03-shared-seed/` (không commit). Không sửa CSDL nhóm hay `.env` đang dùng.
## SCRUM-92 cập nhật ngày 28/11/2026

Đã kiểm thử code 3fbb171 trên Edge, API chung và SQL Server 2022 Developer 16.0.1000.6, compatibility 160. Nhãn kết quả quét, nhật ký cổng và lịch sử hội viên hiển thị “Giờ vào (UTC+7)”.

- Đạt 11/11 ca, gồm bán gói rồi check-in, gói hết hạn, PT giữ nguyên 11 buổi, lịch sử đúng chủ, đánh giá hợp lệ/lặp/sai chủ và lịch chưa hoàn thành.
- Backend 34/34, frontend 21/21, build thành công với cảnh báo bundle lớn.
- [Báo cáo, SQL và ảnh](../../../docs/bao-cao/scrum-92-huy/2026-11-28/ket-qua.md) và [lệnh chạy lại từ đúng thư mục/commit](../../../docs/bao-cao/scrum-92-huy/2026-11-28/chay-lai.md).
- [Lượt 27/11 trên SQL Server 2025](../../../docs/bao-cao/scrum-92-huy/ket-qua-scrum-92.md) được giữ theo môi trường và phạm vi đã chạy.

Các mục ghi ngày bên dưới phản ánh cấu hình và kết quả ở thời điểm của từng lượt.



## CN06 — Hội viên đặt, đổi và hủy lịch Spa (28/11/2026)

- Trên nhánh `feat/huy-phan-he-web`, hội viên vào **Hội Viên → Đặt & Hủy lịch Spa (CN06)**. Tab dùng dữ liệu thật, giữ kiểu form/nút/card của web. Lễ tân bán vé bằng màn bán gói hiện có; CN06 chỉ dành cho hội viên xử lý lịch của chính mình.
- Chọn vé đã thanh toán, dịch vụ massage, ngày và cặp ca/KTV còn trống. Chi nhánh lấy từ vé, không do client khai; mã hội viên lấy từ phiên. Ca chỉ gồm KTV đang làm việc, có chuyên môn, đúng một kỳ công tác tại chi nhánh vào ngày hẹn, trong giờ mở cửa, chưa có lịch chồng giờ. Danh sách ca là thông tin tại lúc đọc; SP vẫn kiểm tra lại dưới khóa khi ghi.
- Đổi lịch giữ mã lịch, vé và chi nhánh, cho phép đổi ngày/ca/KTV/dịch vụ. Đổi hoặc hủy phải còn ít nhất 2 giờ trước ca cũ. Hủy hợp lệ chuyển `DaHuy`, giữ lịch sử và giải phóng vé/ca; vé của lịch đã hoàn thành không được dùng lại. Không có chức năng tự đánh dấu hoàn thành trong CN06.
- Xem lịch theo khoảng ngày gồm cả hai ngày, tối đa 366 ngày; ngày/ca theo giờ Việt Nam. Nếu đặt/đổi sang ngày ngoài bộ lọc, giao diện chuyển bộ lọc sang ngày vừa lưu để xem được kết quả.
- Chặn gửi trùng, không tự retry lệnh ghi. Khi mất phản hồi hoặc có xung đột vé/ca, chặn ghi tiếp và yêu cầu **Tải lại vé và lịch**. Nếu ngày vừa gửi nằm ngoài khoảng lịch đang xem, nút tải lại chuyển sang ngày đó để tìm được kết quả đã lưu; không gửi lại thao tác ghi. Đổi đầu vào/hội viên hủy request đọc cũ và ẩn dữ liệu của phiên trước. Lịch quá hạn hoặc đã hủy/hoàn thành không có nút đổi/hủy.

API dùng backend chung, module `src/modules/spa` được mount qua router hội viên và cùng middleware xác thực:

- `GET /api/spa/dich-vu`: danh mục Spa và ngày hiện tại theo SQL Server/giờ Việt Nam.
- `GET /api/spa/ve`: chỉ vé Spa tại quầy của chính hội viên; kèm trạng thái chưa đặt/đang đặt/đã hoàn thành.
- `GET /api/spa/lich?tuNgay=...&denNgay=...`: lịch riêng, tên dịch vụ/KTV/chi nhánh và cờ còn hạn đổi/hủy.
- `GET /api/spa/ca-trong?maHD=...&maChuyenMon=...&ngayHen=...`: tra ca theo vé; thêm `maLichSpa` khi sửa đúng lịch đang giữ vé đó.
- `POST /api/spa/lich`: `{maHD,maKTV,maChuyenMon,ngayHen,maCa}`. `PUT /api/spa/lich/:id` cùng body để đổi lịch. Cả hai dùng `dbo.sp_DatLichHenSpa` hiện có.
- `POST /api/spa/lich/:id/huy` với body `{}` gọi `dbo.sp_HuyLichHenSpa`. API giữ mã lỗi `562xx`; tranh khóa/unique trả 409, lỗi mạng/SQL không giả thành một lịch bị từ chối theo nghiệp vụ.

Để chạy trên CSDL nhóm/demo đang dùng: cần schema từ `Final.sql`, danh mục `data-gen/danh-muc-dich-vu-spa.sql`, mặt hàng `GOI_DICH_VU.LoaiGoi=VeSpaLe`, hồ sơ `KY_THUAT_VIEN`, phân công `KTV_CHUYEN_MON`, công tác và ca thực tế. Cài `sp-dat-lich-hen-spa.sql`, `sp-huy-lich-hen-spa.sql` và `sql/05-trigger/trg-giu-phan-cong-lich-spa.sql` nếu chưa cài. Với role dịch vụ `fitlife_huy_api`, DBA chạy thêm `src/modules/spa/quyen-service-spa.sql` sau `quyen-service-huy.sql`; chỉ cấp SELECT/EXECUTE, không cấp DML trực tiếp. Không chạy lại `Final.sql` trên CSDL đang dùng. `demo:setup:huy` được bổ sung SP/danh mục/trigger cho CSDL demo mới; không tự phân công KTV cho CSDL nhóm.

Kiểm thử từ `web/backend`: `npm run test:cn06`, `npm run test:sql:cn06`, `npm run test:browser:cn06`. Browser runner dùng Edge headless, cổng 5191, bộ seed chung Task 5 trong CSDL GUID riêng; bổ sung hồ sơ, vé, KTV/chuyên môn fixture CN06 vì seed chung chưa đủ dữ liệu Spa. Mua vé trong fixture qua API bán gói thật, sau đó đặt/đổi/hủy/dùng lại vé qua UI và đối chiếu SQL. Ảnh/JSON tại `.local/cn06-shared-seed/`. Không sửa CSDL nhóm đang dùng; CSDL thử được xóa khi kết thúc.

Lượt 28/11/2026: backend chung 102/102, React Huy/PT/CN01/CN07/CN06 20/20, HTTP/SQL CN06 9 nhóm (Node đếm 10/10), Edge + seed chung bổ sung Spa 1/1; hồi quy SQL CN01 8/8, CN07 6/6. Build đạt, còn cảnh báo bundle lớn. SQL thực tế 2025 `17.0.1155.3`, compatibility 160; chưa kiểm SQL Server 2022 hay HTTP bằng login dịch vụ ít quyền thật. Role Spa mới kiểm metadata bằng user `WITHOUT LOGIN`; chưa chạy lại lệnh setup demo mới trên máy, không dùng kết quả này thay nghiệm thu toàn hệ thống.

Review trước merge ngày 28/11/2026 đã tái hiện và sửa lỗi tải lại sau mất phản hồi khi ngày hẹn ngoài bộ lọc. Kiểm thử sau sửa: backend 102/102, frontend 21/21 (có ca mới lọc lịch đúng theo ngày), SQL CN01 8/8, CN07 6/6, CN06 10/10, Edge với seed chung cho cả ba luồng đạt và build đạt. Môi trường SQL/giới hạn vẫn như trên; không sửa CSDL nhóm đang dùng.

## CN07 — Lễ tân tra cứu hội viên, thẻ và gói (28/11/2026)

- Nhánh web dùng chung cho phân hệ Huy là `feat/huy-phan-he-web`, đã đổi tên từ `feat/huy-cn01-web` và giữ commit CN01. Thư mục worktree trên máy vẫn là `FitLife_Hub-cn01`; không tạo thêm nhánh cho CN07.
- Lễ tân vào **Kiểm Soát Cổng → Tra cứu nhanh gói (CN07)**. Chọn một loại thông tin: SĐT, CCCD, mã hội viên, mã thẻ, QR hoặc họ tên. Các định danh được đối chiếu chính xác; họ tên chỉ trả danh sách sơ bộ tối đa 50 kết quả, có che SĐT, rồi chọn hội viên bằng mã để xem chi tiết. Tên chứa `%`, `_`, `[]` được tìm theo ký tự thật, không biến thành wildcard.
- Lễ tân được tra toàn chuỗi theo BR-MBR07. API chỉ nhận vai trò lễ tân đã xác thực; không nhận chi nhánh/người gọi từ form. Hội viên, quản lý và thiết bị không được dùng CN07. Màn hình chỉ đọc, không cấp/khóa thẻ, thanh toán hoặc ghi log check-in.
- Chi tiết hiển thị đúng hồ sơ, tất cả thẻ và tất cả đăng ký của hội viên được chọn. Khi tìm bằng thẻ/QR, đánh dấu đúng thẻ đang tra cứu, kể cả thẻ cũ bị khóa trong khi đã có thẻ mới. Hiển thị riêng trạng thái hợp đồng và hiệu lực sử dụng; phân biệt gói chưa bắt đầu/hết hạn/hết buổi, PT còn/đã đặt/khả dụng và phạm vi Trọn gói toàn chuỗi/PT tại chi nhánh.
- Khi tìm mới, đổi đầu vào, lỗi tải hoặc đổi tài khoản, chi tiết cũ được ẩn. Hủy request cũ và kiểm tra thứ tự phản hồi để dữ liệu trả chậm không ghi đè hội viên mới. Không tự tải toàn bộ danh sách hội viên lúc mở tab. Giữ màu, card, form, nút và bảng theo thiết kế web hiện có.

API CN07 trên backend chung:

- `GET /api/hoi-vien/tim-ten?hoTen=...`: 2–100 ký tự, trả `{data:{KetQua:[{MaHV,HoTen,SDTAn,TenCN}],ConKetQua}}`. Không tự trả chi tiết thẻ/gói khi chỉ có một người khớp tên.
- `GET /api/hoi-vien/tra-cuu?maHV=...`: nhận đúng một trong `maHV`, `SDT`, `CCCD`, `maThe`, `MaQR`; trả `{data:{...hoSo,The,MaTheTraCuu,DangKy}}`. Không tìm thấy trả 404; dữ liệu sai/đa định danh trả 400; sai vai trò trả 403.
- Truy vấn SELECT có tham số, dùng lại truy vấn hồ sơ/thẻ và `getRegistrations` của Huy cho hiệu lực/số buổi. CN07 không thay đổi schema, SQL nghiệp vụ hoặc cần thêm SP. CSDL có schema và login dịch vụ đã cấp quyền theo `quyen-service-huy.sql` + `quyen-service-cn01.sql` là đủ cho phần đọc này.

Kiểm thử tại `web/backend`: `npm run test:cn07`, `npm run test:sql:cn07`, `npm run test:browser:cn07`. Browser runner dùng Edge headless, cổng 5190, nạp `nap-task5-chung.ps1` vào CSDL GUID riêng và thêm fixture CN07 trước thao tác UI; ảnh/JSON lưu tại `.local/cn07-shared-seed/`. Cần cài dependency cả frontend/backend, SQL local và Windows Authentication. Không dùng `.env` hay sửa CSDL nhóm đang sử dụng; CSDL GUID được xóa khi chạy xong.

Lượt 28/11/2026: backend chung 96/96, React Huy/PT/CN01/CN07 15/15, HTTP/SQL CN07 5 nhóm (Node đếm 6/6), Edge + seed chung 1/1, build đạt. Đã kiểm hồi quy HTTP/SQL CN01 8/8. Các ca SQL kiểm cả hồ sơ ở chi nhánh khác, số buổi đã giữ chỗ, tìm tên trùng, QR/thẻ khóa, hiệu lực ngày và đối chiếu dữ liệu không thay đổi sau tra cứu. SQL thực tế 2025 `17.0.1155.3`, compatibility 160; chưa phải kết quả SQL Server 2022 hoặc HTTP bằng login dịch vụ ít quyền thật. Chưa đo hiệu năng CN07; build còn cảnh báo bundle lớn.

## CN01 — Đăng ký hội viên và quản lý thẻ (27/11/2026)

- Lễ tân vào **Kiểm Soát Cổng → Đăng ký HV & Thẻ QR (CN01)**. Tab hiện trong chế độ đăng nhập chung và chế độ token. Giao diện dùng lại `card`, `input-field`, `btn-primary`, màu và bố cục hiện có.
- Tạo hồ sơ trước; SQL tạo cùng tài khoản Loyalty Silver 0 điểm trong một transaction. Chưa tạo thẻ ở bước này. Sau đó sang màn bán gói, tìm theo SĐT và thanh toán; quay lại CN01, tìm hồ sơ rồi cấp thẻ. Thẻ hiển thị ảnh QR tạo tại máy, cùng mã để nhập vào màn check-in; chưa có QR động hoặc camera quét thật.
- Tra cứu chính xác bằng một mã hội viên/SĐT/CCCD để quản lý thẻ. Khóa/mở thẻ theo mã thẻ thuộc đúng hội viên. Cấp lại: khóa thẻ đang hoạt động, rồi cấp thẻ mới; giữ lịch sử và thẻ cũ. SQL vẫn kiểm tra tối đa một thẻ hoạt động.
- Mã nhân viên/chi nhánh tạo hồ sơ lấy từ phiên đã xác thực, không nhận từ form. Chỉ lễ tân sử dụng API CN01; hội viên và quản lý bị từ chối. SQL kiểm tra tuổi đủ 16, định danh duy nhất và đăng ký gói đã thanh toán trước cấp/mở thẻ.
- Khi mất phản hồi ghi, giao diện chặn gửi lại và yêu cầu tra cứu hồ sơ/tải lại thẻ. Không tự retry. Đây là đăng ký hồ sơ nghiệp vụ, chưa tự cấp tài khoản đăng nhập cho hội viên mới.

API mới dùng backend chung:

| Method và đường dẫn | Nội dung |
| --- | --- |
| `POST /api/hoi-vien` | Body `{HoTen,SDT,CCCD,NgaySinh,GioiTinh,Email?}`; trả `{data:{MaHV}}` |
| `GET /api/hoi-vien?maHV=...` | Hoặc duy nhất `SDT=...`/`CCCD=...`; trả hồ sơ, Loyalty, `DaMuaGoi`, danh sách `The` |
| `POST /api/hoi-vien/:maHV/the` | `{thaoTac:'CAP'}` hoặc `{thaoTac:'KHOA'|'MO_KHOA',maThe}` |

CSDL đang dùng cần cài `sql/04-procedure-function/task7-hoi-vien-the.sql` sau schema/danh mục có sẵn. Nếu đã cài Task 7 của Huy thì không cần tạo lại chức năng SQL. Với login dịch vụ dùng role `fitlife_huy_api`, DBA chạy thêm `src/modules/hoi-vien/quyen-service-cn01.sql` sau `quyen-service-huy.sql`. Script này chỉ cấp SELECT/EXECUTE cần thiết, không cấp ghi trực tiếp vào bảng. Không chạy `Final.sql` vào CSDL đang sử dụng. `demo:setup:huy` đã bổ sung SP CN01 và hạng Silver cho CSDL demo mới; không ghi đè `.env` hiện có.

Kiểm thử từ `web/backend`: `npm run test:cn01`, `npm run test:sql:cn01`, `npm run test:browser:cn01`. Hai lệnh sau dựng/xóa CSDL GUID riêng bằng Windows Authentication, mặc định `localhost`; không dùng `.env` của CSDL nhóm. Browser runner dùng Edge headless, cổng 5189 và dependency của frontend, lưu ảnh/JSON tại `.local/cn01/`. Thanh toán trong browser runner gọi API thật; không gọi đây là kiểm thử giao diện bán gói. Frontend: `npm run test:huy` và `npm run build`.

Lượt kiểm ngày 27/11/2026: backend chung 90/90, React Huy/PT/CN01 10/10, HTTP/SQL CN01 7 nhóm (Node đếm 8/8), Edge headless 1/1, build đạt và `git diff --check` đạt. Đã chạy thêm browser runner trên một CSDL GUID mới nạp bằng `scripts/nap-task5-chung.ps1` của nhóm: đăng nhập lễ tân 49, tạo hồ sơ, thanh toán qua API, cấp/khóa/mở/cấp lại và check-in đều đạt. Đây là bộ seed chung trong CSDL thử riêng, không phải sửa CSDL nhóm đang dùng hoặc nghiệm thu toàn web.

Để lặp lại với seed chung, tại `web/backend` trong PowerShell đặt `$env:CN01_SHARED_SEED='true'`, chạy `npm run test:browser:cn01`, rồi `Remove-Item Env:CN01_SHARED_SEED`. Ảnh/JSON của chế độ này nằm tại `.local/cn01-shared-seed/`; mặc định vẫn dùng fixture nhỏ. Runner seed chung cần PowerShell và Windows Authentication.

SQL thực tế là Server 2025 `17.0.1155.3`, compatibility 160; chưa kiểm SQL Server 2022 hoặc HTTP với login dịch vụ ít quyền thật. Role dịch vụ mới kiểm tra quyền bằng user `WITHOUT LOGIN`. CSDL thử được xóa sau chạy. Build còn cảnh báo bundle lớn có sẵn.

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
| `GET /api/hoi-vien/:maHV/dang-ky` | Hội viên chỉ xem đăng ký của mình; trả trạng thái hợp đồng, hiệu lực sử dụng theo ngày Việt Nam và số buổi đã đặt/khả dụng |
| `GET /api/hoi-vien/:maHV/check-in?tuNgay=...&denNgay=...` | Lịch sử của mình theo ngày Việt Nam |
| `GET /api/hoi-vien/:maHV/buoi-tap?tuNgay=...&denNgay=...` | Buổi đã hoàn thành, giữ buổi chưa đánh giá |
| `GET /api/hoi-vien/:maHV/inbody?tuNgay=...&denNgay=...` | Mỗi lần đo là một dòng; không gộp các lần đo cùng buổi |
| `POST /api/buoi-tap/:maBuoiTap/danh-gia` | Hội viên, body `{soSao:1..5,nhanXet?:string|null}`; nhận xét tối đa 500 ký tự |

Khoảng ngày API **gồm cả hai ngày**, tối đa 366 ngày. Với check-in, query đổi biên ngày Việt Nam sang UTC rồi dùng khoảng nửa mở, tránh bỏ sót cuối ngày. Đây là cách nhận tham số của màn UI; các script benchmark KB7 gốc vẫn giữ quy ước `[TuNgay,DenNgay)`.

API đăng ký giữ nguyên `TrangThai` của hợp đồng và trả thêm `TinhTrangSuDung`: `ConHieuLuc`, `ChuaBatDau`, `HetHan`, `HetBuoi` hoặc `KhongHieuLuc`. Gói Trọn gói có hiệu lực đến hết ngày `NgayHetHan` theo giờ Việt Nam. Gói PT còn hiệu lực khi đã tới ngày bắt đầu và còn buổi, với điều kiện hợp đồng đang hoạt động. `SoBuoiKhaDung` là số buổi còn lại sau khi trừ lịch đã giữ chỗ, dùng để biết còn đặt được hay không.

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

## Sửa nhật ký và kiểm thử check-in ngày 24/11/2026

- `CheckInPage.jsx` gắn phiên bản cho lần tải nhật ký. Khi quét thành công, phiên bản đổi để phản hồi GET gửi trước đó không ghi đè dòng mới. Lần tải lại do người dùng yêu cầu sau đó vẫn được nhận. Kết quả quét cũng kiểm tra lại tài khoản và cổng đang chọn.
- `npm run test:huy` tại `web/frontend` đạt 6/6, gồm hai ca phản hồi chậm (tải ban đầu và bấm tải lại), ca từ chối đúng thông báo, cùng các ca hồi quy Huy/PT trước đó. [Log React](../test/huy/ket-qua-react.txt).
- `npm run test:web:huy` tại `web/backend` thao tác trên component Check-in thật bằng React TestRenderer, gửi HTTP đến backend chung và đối chiếu SQL Server thật. Đây là kiểm thử trang React/API/SQL tự động, **không phải chạy trình duyệt**.
- Ba ca SQL/web đạt: Trọn gói vừa chuẩn bị bằng SP thanh toán được vào và thêm đúng một log; Trọn gói hết hạn bị từ chối, hiện đúng thông báo và không thêm log; PT hợp lệ thêm một log, số buổi giữ 10. Ca hết hạn cố ý giữ cờ `DangHoatDong` để xác nhận SQL xét ngày hết hạn, không chỉ nhìn cờ trạng thái. Có giữ phản hồi nhật ký cũ tới sau quét thành công để kiểm tra lỗi ghi đè trên HTTP/SQL thật.
- [Kết quả console](../test/huy/ket-qua-web-sql.txt) và [dữ liệu đối chiếu](../test/huy/ket-qua-web-sql.json) lưu ngày giờ, môi trường, hash nguồn/fixture, `MaHD`, `MaDK`, `MaCheckIn`, nội dung hiển thị và dữ liệu trước/sau từng ca. CSDL GUID được xóa sau chạy. SQL Server thực tế là 2025 `17.0.1155.3`, compatibility 160; chưa có kết quả 2022 cho phần Huy.
- Chưa thử luồng bán gói trên giao diện; chờ Quyên nối API. Gói mới trong ca thử được chuẩn bị bằng SP thật ở fixture. Không dùng kết quả này làm minh chứng seed chung hoặc hoàn thành mốc cũ.
- Đã thử mở Edge để kiểm tra trực tiếp, nhưng Computer Use dừng vì không xác định được URL trình duyệt Windows đủ chắc chắn để áp dụng chính sách. Chưa có ảnh hay kết quả thao tác trực tiếp trong trình duyệt của lượt này. Không dùng kết quả React TestRenderer thay cho bằng chứng trình duyệt.

Để người chạy tự kiểm tra bằng trình duyệt, từ `web/backend` dùng `npm run demo:web-checkin` trong terminal tương tác. Script dựng fixture riêng và web tại `http://127.0.0.1:5176`, ghi token local vào `.local/web-test-token.txt`. Kết nối tại màn Check-in, chọn cổng A, thử `TASK8-A`, `TASK8-EXPIRED`, `TASK8-B`. Không thử màn bán gói vì vẫn chờ API Quyên. Trong terminal, nhập `{"action":"snapshot","label":"sau-ca-thu"}` để lưu SQL hiện tại vào `.local/browser-evidence.json`; tự ghi rõ thao tác/ảnh tương ứng khi review. Kết thúc bằng `{"action":"close"}` để đóng server và xóa đúng CSDL fixture. File local này chưa phải kết quả đã được agent kiểm tra trong trình duyệt.

### Sửa điều kiện ngày hết hạn — 25/11/2026

Test so sánh `NgayHetHan` với ngày hiện tại theo UTC+7, dùng giờ `SYSUTCDATETIME()` từ SQL Server; đã bỏ điều kiện phải hết hạn hơn 24 giờ. Gói có ngày hết hạn là hôm qua được xem là hết hạn ngay từ 00:00 ngày hôm nay tại Việt Nam. Gói hết hạn hôm nay vẫn chưa bị coi là hết hạn trong ngày đó, đúng với SP check-in.

`npm run test:web:huy` đạt 2/2 bài kiểm thử: hồi quy ngày tại 00:00, trước 07:00, tại 07:00, cuối ngày và chuyển năm; cùng bài trang React/HTTP/SQL gồm ba ca check-in trước đó. Log/JSON đối chiếu được cập nhật bằng lượt chạy 25/11 trên SQL Server 2025 compatibility 160; CSDL thử được xóa sau chạy.

| Công việc/Mục đích | Đầu vào Prompt | Đầu ra | Đánh giá và điều chỉnh |
| --- | --- | --- | --- |
| Sửa lỗi nhật ký và kiểm thử check-in riêng phần Huy | Huy yêu cầu sửa phản hồi nhật ký cũ ghi đè, bổ sung kiểm thử web; chờ Quyên nối bán gói | Kiểm soát phiên bản phản hồi, hồi quy React và trang React → HTTP → SQL, fixture Trọn gói hết hạn/PT, log và JSON đối chiếu | 6 ca React và 3 ca trang/API/SQL đạt, build đạt. Chưa có ảnh trình duyệt vì Computer Use bị dừng; chưa kiểm chứng UI bán gói, seed nhóm hoặc SQL Server 2022. |
