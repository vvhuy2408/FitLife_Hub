# Bàn giao context đồ án FitLife Hub

## Cập nhật ngày 23/11/2026 — Task 9 Vỹ: sinh dữ liệu KB2/KB6, chưa đo A/B

- Nguồn: người dùng xác nhận mình là Vỹ, chỉ yêu cầu sinh lịch PT, buổi tập và InBody theo kỳ đo, bàn giao script/số dòng/mã mẫu cho Quyên. Đã đọc `Task mức vật lí.docx` ở thư mục cha, báo cáo KB2/KB6, kế hoạch và SQL thực; không mở rộng sang benchmark, web, đánh giá/mục tiêu hoặc cập nhật báo cáo chính/Drive/Jira. Working tree đầu phiên sạch; không đổi nhánh, commit/push.
- Bàn giao tại [data-gen/task9-pt/README.md](data-gen/task9-pt/README.md), runner [scripts/tao-task9-pt.ps1](scripts/tao-task9-pt.ps1). `sinh-pt.sql` nhận ánh xạ mã nền, sinh theo tập trong một transaction, giữ constraints/trigger và hai unique filtered index. Hoàn thành có đúng một chi tiết + khoản hoa hồng, trừ đúng số buổi; giá trước voucher và làm tròn lũy kế theo SP. InBody chọn buổi đầu của hội viên trong từng kỳ 7 ngày tính từ TuNgay, không theo từng đăng ký/buổi; BMI tính lại. Không thêm hóa đơn/công tác/chính sách vào bộ chung.
- `fixture-nen.sql` chỉ dựng nền giả lập trong CSDL GUID trống để kiểm chứng; không thay thế seed của Huy/Quyên/Mỹ. Bộ lớn dùng 12 CN, 384 PT, 4.320 hội viên có PT và 47.520 đăng ký độc lập 12 buổi; hóa đơn fixture giá 1.000.001đ khác giá danh mục để kiểm nguồn hoa hồng. Nền này chưa có Loyalty/check-in, không dùng làm bằng chứng tích hợp toàn hệ thống.
- Kết quả thật trên SQL Server 2022 Express `16.0.1220.3`, compatibility `160`: [bộ nhỏ](data-gen/task9-pt/ket-qua-thu-nho.json) 652 lịch/560 buổi/192 InBody đạt 17/17 đối soát và ca lỗi InBody hoàn nguyên cả lịch/buổi/hoa hồng/số dư; CSDL nhỏ đã xóa. [Bộ lớn](data-gen/task9-pt/ket-qua-bo-lon.json) kỳ 23/11/2025–22/11/2026 đạt 17/17: 562.100 hoàn thành + 54.750 hủy + 384 chờ = 617.234 lịch; 562.100 chi tiết và hoa hồng, 226.180 InBody. Gọi lại ở cả hai quy mô bị từ chối, không đổi bốn số dòng và số dư. Số liệu là dữ liệu sinh/đối soát, không phải đo hiệu năng. Lượt lớn ban đầu dừng riêng session thử để sửa bước giá nguồn quét lặp; đã xóa đúng CSDL của lượt đó, kết quả bàn giao thuộc lượt chạy đạt sau sửa.
- Giữ bộ lớn tại `.\MSSQL2022`, CSDL `FitLife_Task9_PT_Test_1a99acaa402f445e8c40b6cdf36e0d55`; JSON lưu hash, tham số, số dòng, mã mẫu và tổng theo tháng/CN. Ví dụ lịch/buổi/InBody hoàn thành 1/1/1 của HV1/PT1; lịch chờ 616851 của HV501/PT117/DK5511; tham số ca trống HV884/PT116/DK9724/CN4/ca 3 ngày 25/11/2026. Mã chỉ thuộc CSDL GUID này. CSV ánh xạ nguồn và JSON phân bố chi tiết nằm trong `data-gen/output/task9-pt/bolon/` bị Git bỏ qua.
- Theo yêu cầu dọn file sau hoàn tất: đã xóa 6 file đầu ra tạm/trùng lặp (4 file lượt nhỏ, bản JSON và log bộ lớn); xác nhận hash hai bản JSON trùng bản bàn giao trước khi xóa. Giữ 7 file cần thiết gồm runner, 3 SQL, README và 2 JSON bằng chứng; cập nhật README để phản ánh trạng thái sau dọn.
- Giới hạn ghép: cần mã nền lớn thật của Quyên/Mỹ/Huy; seed Task 5 hiện có chỉ nhỏ. V1 cố định PT/ca/CN theo HV, chưa bao phủ điều chuyển giữa kỳ KB4. `Ghep` không reset/xóa CSDL, từ chối nguồn đã có lịch/InBody trong kỳ; cần kiểm trạng thái nếu lỗi sau commit/xuất file. Chưa có bằng chứng Quyên nhận/ghép hoặc reviewer xác nhận. Bước tiếp theo phù hợp là Quyên dùng ánh xạ của CSDL đích chạy chế độ Ghep theo README khi ghép bộ chung; đây là hướng dẫn bàn giao, không tự giao thêm việc.

## Cập nhật ngày 22/11/2026 — Task 7 phần Quyên (SCRUM-82): chức năng bổ sung, quyền và job

- Nguồn: Quyên yêu cầu làm SCRUM-82 (CN02, CN03, CN11–CN13, CN15, CN17, CN21, job Loyalty 00:00, quyền dùng chung) trước phần web Task 8. Nhánh `task-07/quyen`; không commit, không đổi nhánh, không sửa file của thành viên khác.
- Thêm [task7-kho-loyalty.sql](sql/04-procedure-function/task7-kho-loyalty.sql): `sp_TraCuuTonKho` (CN11), `sp_LapPhieuKho` + kiểu `DS_DONG_PHIEU_KHO` (CN17), `sp_BaoCaoTonKho` (CN15), `sp_TraCuuLoyaltyHoiVien` (CN12), `sp_DanhSachUuDaiDoiDuoc`, `sp_DoiDiemLayVoucher` (CN13), hàm `fn_CongTacNhanSu`. CN02/CN03/bán lẻ/xét hạng dùng lại thủ tục đã có.
- Thêm [task7-quyen-hoa-don.sql](sql/04-procedure-function/task7-quyen-hoa-don.sql): schema `hd_api` (16 thủ tục bọc lấy danh tính từ database user qua `DANH_TINH_SQL`), 6 role `flh_*`, role `flh_api` cho login dịch vụ web, DENY đọc/ghi bảng dbo. Thêm [job-xet-hang-loyalty.sql](sql/07-job/job-xet-hang-loyalty.sql) (thư mục mới `sql/07-job`); bản Express chỉ in hướng dẫn.
- Thêm [hướng dẫn bàn giao](sql/04-procedure-function/huong-dan-task7-hoa-don.md) và [bộ kiểm thử](scripts/test-task7-hoa-don.ps1) 76 kiểm tra trên CSDL GUID cô lập.
- Thêm so khớp tên sản phẩm không phân biệt hoa/thường và dấu ở `sp_TraCuuTonKho`. 
- Thêm SET QUOTED_IDENTIFIER ON ở đầu 7 file SQL.
- Quyên chốt 22/11: giám đốc xem CN15 mọi chi nhánh; CN12 giữ chi tiêu 12 tháng tính đến lúc xem, web thêm ghi chú hạng cập nhật 00:00.
- Quyên chốt 22/11: chuyển mã lỗi của mình từ 57xxx sang 59xxx (Mỹ dùng 57000–57006 trước); job dùng 5997x để tránh 59950–59959 trong bộ thử của Vỹ. Đã đổi trong các thủ tục thanh toán Task 6, xét hạng, tra cứu bán gói, Task 7 mới, KB3 benchmark và hướng dẫn. Còn mở: 58001 của Mỹ trùng `sp_HoanThanhBuoiPT` của Vỹ; gộp bảng ánh xạ/role với phần PT của Vỹ ở đợt 27–29/11.

## Cập nhật ngày 21/11/2026 — Khởi tạo Frontend React + Vite + Tailwind CSS (web/frontend/)

- Nguồn: Huy yêu cầu dựng khung UI hoàn chỉnh để 4 thành viên tự nối API vào mà không đụng code nhau.
- Đã tạo toàn bộ 27 file tại `web/frontend/`: cấu hình Vite/Tailwind, 5 module feature, 5 file `api.js` chờ sẵn, mock data chung, layout dùng chung, toast chuẩn hóa và README hướng dẫn.
- Mặc định `USE_MOCK = true` trong mỗi `api.js` — UI chạy demo ngay không cần backend. Đổi `USE_MOCK = false` để nối SP thực.
- Vị trí `api.js` theo thành viên: Quyên → `ban-goi/api.js`, Huy → `check-in/api.js`, Huy & Vỹ → `hoi-vien/api.js`, Vỹ → `pt/api.js`, Mỹ → `bao-cao/api.js`.
- Màn hình KB5 dùng Recharts `BarChart` biểu đồ 24 khung giờ lấp đầy; cột màu xanh/vàng/đỏ theo ngưỡng công suất. Modal cảnh báo `54007` (RB-REL-03) khi điều chuyển PT bị xung đột lịch.
- Giới hạn: chưa có `npm install` thực tế trong repo (Node.js không trong sandbox); thành viên cần chạy `npm install` lần đầu. Không commit, không push; working tree giữ nguyên.
- Bước tiếp theo: thành viên `cd web/frontend && npm install && npm run dev`, kiểm tra giao diện, rồi đổi `USE_MOCK = false` và điền `BASE_URL` backend.

## Cập nhật ngày 19/11/2026 — Task 08 phần Vỹ: luồng và API bàn giao Mỹ

- Nguồn hiện hành: người dùng chốt trực tiếp Task 08 chỉ chuẩn bị luồng để Mỹ code web, không tạo UI. Đã bỏ phần React, Vite, cấu hình/build frontend và cập nhật hướng dẫn theo phạm vi mới; giữ API, kiểm thử và hợp đồng dữ liệu PT/InBody. Phân công Word và các kết quả lượt trước không thay thế chỉ dẫn mới này.
- [Bàn giao Task 08 Vỹ](web/task8-pt/README.md) mô tả luồng đặt/hủy PT, xem lịch dạy, hoàn thành buổi và thêm/sửa InBody để Mỹ triển khai giao diện. API dùng lại SP Task 6/7, giữ tên cột/mã lỗi, SQL có tham số và lấy danh tính từ middleware máy chủ. SP giữ quyền sở hữu đối tượng, số buổi, hoa hồng và BMI; không tự retry lệnh ghi khi kết quả chưa rõ.
- Giữ bộ chạy API local, token thử do máy chủ cấu hình, `.env.example`, SQL login/Windows Authentication và [role service](web/task8-pt/server/quyen-service-pt.sql) chỉ SELECT chín bảng/EXECUTE sáu SP. Mỹ cần ghép xác thực chung và mã seed Quyên bàn giao. Không tạo login/user thật hoặc sửa schema/SP của các thành viên.
- Bằng chứng HTTP + SQL trước khi thu gọn: [log ngày 19/11](web/task8-pt/test/ket-qua-tich-hop.txt) đạt 16/16 ca con (Node đếm cả ca tổng thành 17), SQL Server 2022 `16.0.1220.3`, compatibility `160`, ODBC 17. Ca trống/lịch hẹn đúng chủ; hai HTTP tranh ca cho một 201/một 409; hoàn thành 12→11 buổi, một chi tiết và hoa hồng 8.333đ; lặp bị từ chối; thêm/sửa InBody giữ 11 buổi, một hoa hồng/một lần đo. Role service đã kiểm metadata bằng user WITHOUT LOGIN. CSDL GUID của mỗi lượt đã được xóa, không nạp/sửa CSDL chung. Đây không phải benchmark Task 9.
- Sau bỏ frontend, `npm test` đạt 23/23 ca API/xác thực; `npm ls` chỉ còn Express, mssql và msnodesqlv8. Con số 29 và build React thuộc phiên bản UI trước đã bỏ, không dùng làm kết quả hiện hành. Không chạy lại SQL vì logic API và SQL không đổi; [runner SQL](scripts/test-task8-pt.ps1) cùng log được giữ để chạy lại khi cần.
- Chỉ cập nhật liên kết README, đúng tiểu mục Task 08 và nhật ký AI bốn cột trong [Tham_Khao.md](docs/bao-cao/Tham_Khao.md); không điền báo cáo chính hoặc cập nhật Drive/Jira. Phần hiện hành chưa có bằng chứng tích hợp giao diện Mỹ, seed chung, SQL service login thật hoặc xác nhận của reviewer. Bước tiếp theo là Mỹ dùng hợp đồng API/luồng đã bàn giao để code web và phối hợp chạy trên bản chung.

## Cập nhật ngày 15/11/2026 — Bổ sung giá trị giảm đã chốt cho voucher trong ca thử PT

- Nguồn: người dùng yêu cầu sửa INSERT DOI_VOUCHER tại scripts/test-task7-tich-hop-pt.sql, thêm GiaTriGiam ở cuối danh sách cột và 100000 ở cuối VALUES, rồi chạy lại bộ Task 7. Đã sửa đúng dòng này; giữ nguyên 8 file đang thay đổi từ lượt CN10, không merge/đổi nhánh hoặc sửa SQL của Quyên.
- Nhánh làm việc còn Final.sql/helper voucher cũ; origin/main tại 83f6b90 đã có GiaTriGiam DECIMAL(18,0) NOT NULL/CHECK >0 và thủ tục đọc giá đã chốt từ DOI_VOUCHER. Để thử đúng schema mới mà không ghi đè working tree, đã sao chép scripts/sql sang thư mục tạm được bỏ qua bởi Git, thay riêng Final.sql và sp-thanh-toan-chung-hoa-don.sql bằng nội dung origin/main, đối chiếu Git blob rồi chạy nguyên test-task7-pt.ps1 trong bản sao đó.
- Kết quả thực: 74/74 bước đạt trên SQL Server 2022 Express 16.0.1220.3, compatibility 160; gồm 17 assertion truy vấn (Bình/Chi hiện, Dũng không hiện), 8 thanh toán/PT và 9 Spa. Voucher giảm 100.000đ vẫn cho hóa đơn thực trả 900.000đ và hoa hồng theo giá gói trước voucher. Log Task 7 ghi nguồn phụ thuộc ở đầu. Đã xóa CSDL GUID thử; không nạp CSDL chung. Đây là kết quả ghép với schema origin/main trong bản sao, không khẳng định lệnh chạy trực tiếp trên schema local cũ sẽ thành công; cần đồng bộ các phụ thuộc mới khi tích hợp nhánh.

## Cập nhật ngày 15/11/2026 — Sửa CN10 theo review Huy: giữ học viên đã tập với PT

- Nguồn: người dùng chuyển review Huy yêu cầu giữ gói PT còn hiệu lực/còn buổi khả dụng; trong cùng đăng ký, học viên hiện nếu có lịch sắp tới với PT hoặc đã hoàn thành ít nhất một buổi với PT đó. Ba ca được yêu cầu: Bình có lịch sắp tới với An → hiện; Chi đã tập với An, chưa đặt tiếp → hiện; Dũng chỉ có lịch hủy với An → không hiện. Đầu phiên `task-07/vy`, HEAD `dc7d68b`, working tree sạch; không đổi nhánh, commit/push hoặc sửa phần khác.
- `sp_XemHocVienPT` trước đây chỉ nhận DaDat/NgayTap >= NgayXem, nên loại Chi. Đã thêm nhánh HoanThanh trong cùng EXISTS theo MaDK, MaHV và MaHLV; giữ gói GoiPT/DangHoatDong/đã bắt đầu/không hạn tháng và SoBuoiConLai > COUNT(toàn bộ DaDat của đăng ký). Không thay tham số, tập kết quả, mã lỗi hoặc công thức buổi khả dụng. Review này xác định riêng CN10, không suy ra Huy đã duyệt toàn Task 7.
- Bộ SQL truy vấn tăng từ 10 lên 17 assertion: cập nhật kỳ vọng đăng ký đã hoàn thành vẫn hiện, ba ca Bình/Chi/Dũng, không lan quan hệ sang đăng ký khác, sai PT/sai hội viên, đăng ký hủy và hết khả dụng. Runner in rõ kỳ vọng/thực tế ba ca và tổng assertion; fixture truy vấn rollback. Đã cập nhật hướng dẫn tổng `task7-pt-v3`, hướng dẫn truy vấn và đúng khu vực CN10/nhật ký AI trong Tham_Khao.md; không điền báo cáo chính.
- Kết quả thực ngày 15/11: Task 7 đạt 74/74 bước trên SQL Server 2022 Express 16.0.1220.3, compatibility 160, CSDL GUID cô lập; gồm 17 assertion truy vấn, 8 thanh toán/PT và 9 Spa. Log xác nhận Bình=True, Chi=True, Dũng=False. Đã xóa đúng CSDL thử; lượt đầu dừng do fixture Chi dùng giá trị Nữ không thuộc CHECK HOI_VIEN (Nam/Nu/Khac), đã sửa riêng fixture thành Nu rồi chạy đạt. Không sửa schema hoặc trộn lỗi fixture thành lỗi nghiệp vụ.
- [Log Task 7 hiện hành](sql/06-benchmark/ket-qua-task7-pt.txt) và [hướng dẫn v3](sql/04-procedure-function/huong-dan-task7-pt.md) lưu kết quả/cách dùng. Không chạy lại riêng bộ Task 6 51 ca vì không sửa đường đặt/hủy; kết quả ngày 14/11 giữ làm lịch sử. Chưa nạp CSDL chung hoặc nhận Huy xác nhận lại bản sửa; có thể gửi lại đúng SQL và ba ca đã đối soát để review.

## Cập nhật ngày 14/11/2026 — Rà Task 7 Vỹ sau merge Task 6 Huy/Quyên/Mỹ

- Nguồn: người dùng báo main vừa nhận Task 6 từ các thành viên và yêu cầu kiểm tra/điều chỉnh Task 7 Vỹ. Đầu phiên `task-07/vy`, HEAD `455e59b` đã merge main local `4613b42`, working tree sạch. Đối chiếu với commit Task 7 `b26eba8`, báo cáo, DDL và thủ tục mới; không đổi nhánh, fetch, merge, commit/push hoặc sửa SQL của Huy/Quyên/Mỹ.
- Phát hiện lỗi thực trong `sp_HoanThanhBuoiPT`: trước đây bắt HOA_DON.MaCN trùng chi nhánh lịch, nhưng `sp_TaoDangKyGoi` giữ MaCN PT cũ khi gia hạn, còn hóa đơn online thuộc chi nhánh hồ sơ. Đã bỏ riêng phép đồng nhất CN hóa đơn; vẫn kiểm đúng hội viên/hóa đơn/gói nguồn, lịch đúng CN đăng ký, công tác/chính sách/hoa hồng theo CN buổi. Ca hóa đơn sai hội viên vẫn bị từ chối. Không đổi công thức hoặc nơi trừ buổi.
- Mã lỗi riêng Task 7 Vỹ chuyển `57xxx` → `58xxx` để không trùng các thủ tục thanh toán/báo cáo mới. Đồng bộ SP/trigger, script A/B, bộ thử và bảng mã hướng dẫn; giữ nguyên tên/tham số SP và mã Task 6 của các thành viên. Điểm gọi/API đang dùng bảng mã cũ cần cập nhật. Các mục v1 phía dưới giữ làm lịch sử.
- `Final.sql` hiện đã bỏ HLV_CHUYEN_MON và chuyển CHUYEN_MON cho Spa; LICH_HEN_SPA có MaChuyenMon NOT NULL/FK. Task 7 không phụ thuộc bảng HLV đã bỏ; trigger CA_DAY vẫn đúng schema. Đã cập nhật mô tả nguồn/seed cũ trong hướng dẫn Task 7/A-B và đúng khu vực KB6, nhật ký AI của Tham_Khao.md, không điền báo cáo chính.
- Bộ thử Task 7 cài thêm các SP/trigger Task 6 thực của Huy/Quyên/Mỹ/Spa trong cùng CSDL GUID. Thêm [8 assertion thanh toán/PT](scripts/test-task7-tich-hop-pt.sql): gia hạn online khác CN, voucher/Loyalty, thay giá danh mục sau bán, giá trước voucher, mua nhiều đơn vị tạo đăng ký độc lập, InBody/đánh giá và gọi báo cáo Mỹ không đổi hoa hồng. Thêm [9 assertion tương thích Spa](scripts/test-task7-tuong-thich-spa.sql): đặt/hủy có MaChuyenMon, phân công, vé đặt lại dịch vụ khác, giữ giờ ca chỉ Spa tham chiếu, dữ liệu PT/số buổi không đổi.
- Kết quả thực: bộ cũ vẫn đạt 70/70 với Final mới nhưng chưa thử luồng khác CN. Bản v2 sau sửa đạt 74/74 bước, gồm ba bộ SQL 10 assertion truy vấn, 8 assertion thanh toán/PT và 9 assertion Spa, trên SQL Server 2022 Express 16.0.1220.3, compatibility 160. Hồi quy Task 6 PT đạt 51/51 với Final mới. Log hiện hành: [Task 7](sql/06-benchmark/ket-qua-task7-pt.txt), [Task 6 PT](sql/06-benchmark/ket-qua-task7-hoi-quy-task6-pt.txt). Đã xóa đúng CSDL GUID của mỗi lượt; không nạp/sửa CSDL chung.
- Kiểm tra tĩnh sau sửa: 11 SQL qua TSql160Parser và PowerShell parse 0 lỗi; UTF-8 nghiêm ngặt 20 file trong phạm vi; 62 liên kết thuộc phần mới/sửa, 14 bảng Markdown, fence, mã BR/RB và git diff --check đạt. Đối soát diff xác nhận 7 SQL ngoài thủ tục hoàn thành chỉ đổi mã lỗi, không đổi hành vi nghiệp vụ. Không sửa khoảng trắng/liên kết cũ ngoài phạm vi.
- Bàn giao hiện hành là [task7-pt-v2](sql/04-procedure-function/huong-dan-task7-pt.md). Các luồng trên đã ghép đối tượng thật trong fixture riêng; chưa xác nhận seed chung, review Huy/Mỹ/Quyên, xác thực API shared login, hiệu năng/Actual Execution Plan hoặc toàn bộ 67 RB/90 BR. Các giới hạn thiết kế CN10/giờ hoàn thành và đường sửa nguồn dùng chung vẫn giữ rõ trong hướng dẫn.

## Cập nhật ngày 14/11/2026 — Task 7 phần Vỹ: nghiệp vụ, truy vấn, quyền và A/B nhỏ

- Nguồn: người dùng xác nhận mình là Vỹ, yêu cầu đọc `Task mức vật lí.docx` ở thư mục cha và làm Task 7, liệt kê phần thực hiện. Đã đọc phân công mới (13–29/11), báo cáo hiện hành, đặc tả, schema và SQL thực. Nhánh đầu phiên `task-07/vy`, working tree sạch; không đổi nhánh, commit/push hoặc sửa phần triển khai của thành viên khác.
- Bàn giao tổng hợp tại [huong-dan-task7-pt.md](sql/04-procedure-function/huong-dan-task7-pt.md), bộ cài SQLCMD [cai-task7-pt.sql](sql/04-procedure-function/cai-task7-pt.sql). Thêm `sp_HoanThanhBuoiPT` và `sp_CapNhatTienDoBuoiPT`: hoàn thành đúng PT, chỉ DaDat, khóa MaDK trước lịch; đổi trạng thái, tạo chi tiết, trừ 1, ghi hoa hồng cùng transaction. Khi số buổi về 0 chuyển đăng ký HetHan. Giá từ đúng một dòng hóa đơn trước voucher; chính sách đúng CN/GoiPT/ngày, HieuLuc, 10%, không đơn giá cố định. Tính chính xác làm tròn lũy kế, không dùng FLOAT hoặc giá niêm yết thay nguồn.
- Thêm `sp_LuuInBody` thêm/sửa đúng mã đo/PT/HV/buổi hoàn thành, tự tính BMI; `sp_GuiDanhGiaPT` đúng hội viên/buổi, sao 1–5, tối đa một lần. Không trừ thêm buổi/ghi thêm hoa hồng khi bổ sung InBody hoặc tiến độ. Thêm 6 SP truy vấn cho lịch dạy, hiệu suất cá nhân/chi nhánh, học viên, hồ sơ/ca trống và 2 SP mục tiêu. Hiệu suất tách tháng/KPI 90 ngày theo NgayTap, điểm chưa có trả NULL, hoa hồng đọc khoản đã ghi và đúng chi nhánh buổi.
- Thêm `task7-quyen-pt.sql`: 14 wrapper `pt_api`, helper nội bộ, 3 role, bảng hỗ trợ ánh xạ SID database user; không nhận mã người gọi từ client. Từ chối trực tiếp bảng và SP dbo cho các role, ownership chain cùng dbo; không tạo login/user thật. Thêm CHECK trạng thái HLV và 6 trigger giữ liên kết lịch/buổi/InBody/đánh giá, chặn cho PT nghỉ khi còn lịch sắp tới, ca chồng và đổi giờ ca đã có lịch. Các trigger không tự trừ buổi hoặc tính hoa hồng.
- Thêm script B hai index hỗ trợ đếm giữ chỗ/lịch dạy, default chỉ kiểm metadata; thêm/bỏ kiểm cấu trúc, dấu sở hữu và giữ unique filtered index gốc. Guard RAISERROR trước XACT_ABORT bảo toàn transaction bên gọi, tắt implicit transactions trước thao tác. Đã đối soát KB2/KB6 trên fixture nhỏ; chưa đo thời gian/reads/plan hoặc kết luận B nhanh hơn.
- Kiểm thử thực ngày 14/11: SQL Server 2022 Express 16.0.1220.3, compatibility 160, CSDL GUID riêng từ Final.sql. [Bộ Task 7](scripts/test-task7-pt.ps1) đạt 70/70, gồm [10 assertion truy vấn](scripts/test-task7-truy-van-pt.sql), quyền với user ít quyền, rollback do lỗi ghi, gọi lại, BMI, mục tiêu, đủ 12 khoản tổng 100.000đ trên gói 1 triệu/12 buổi, A/B và bộ cài SQLCMD. Hai ca KB2 tranh ca/tranh buổi cuối và xác nhận đồng thời có DMV chờ khóa, đúng một thành công/một từ chối; dữ liệu/bộ đếm cuối đúng. [Log Task 7](sql/06-benchmark/ket-qua-task7-pt.txt) và [hồi quy Task 6 51/51](sql/06-benchmark/ket-qua-task7-hoi-quy-task6-pt.txt) đã lưu. Đã xóa các CSDL thử; lượt đầu sửa kỳ vọng bộ thử từ AFTER-trigger sang FK547 khi xóa buổi đã có con, không phải sửa kết quả chạy.
- Điểm lệch nguồn: Word còn yêu cầu chuyên môn/chứng chỉ PT nhưng báo cáo/BR-PT07 ngày 13/11 đã bỏ; Task 7 không dùng hoặc xóa bảng HLV_CHUYEN_MON cũ. Chính sách hoa hồng vẫn cần theo RB-REL-14. CN10 dùng lịch DaDat từ ngày xem để xác định đang phụ trách vì schema thiếu phân công thường trực; cần review cách hiểu. Báo cáo chưa quy định mốc giờ được hoàn thành, SP chưa tự thêm quy tắc giờ này. Mô hình quyền SQL cần user riêng cho từng danh tính; API shared login cần xác thực lớp dịch vụ ở Task 8.
- Đã cập nhật đúng mục KB2/KB6 trong [Tham_Khao.md](docs/bao-cao/Tham_Khao.md) bằng mô tả triển khai, bằng chứng thật và nhật ký AI 4 cột cho phiên này theo yêu cầu chung trong Word. Không chuyển thành đánh giá của Vỹ/Huy hoặc điền báo cáo chính. Hướng dẫn tổng có bảng đối chiếu BR/RB phần Vỹ, chỉ rõ các đường còn cần ghép; chưa thay danh sách tích hợp toàn hệ thống.
- Kiểm tra tĩnh cuối phiên: 9 SQL qua TSql160Parser và PowerShell parse 0 lỗi; UTF-8 nghiêm ngặt 20 file trong phạm vi; 61 liên kết thuộc phần mới/sửa, 14 bảng Markdown, code fence, mã BR/RB và diff check đạt. Không sửa liên kết lỗi đã có ở các mục lịch sử ngoài phạm vi.
- Chưa nạp CSDL chung, cập nhật Word/Google Docs/Jira/báo cáo/sơ đồ Drive, nhận Huy review, hoặc xác nhận đủ toàn bộ 67 RB/90 BR. Các đường sửa công tác/chính sách (Mỹ), nguồn giá/hóa đơn (Quyên), quyền lợi đăng ký/gói (Huy) cần ghép để giữ lịch sử sau giao dịch. Kiểm thử cô lập không thay kết quả tích hợp nhóm hoặc Task 9. Bước tiếp theo phù hợp là Quyên dựng bản chung, Huy/Mỹ đối soát lịch sử/đánh giá/hoa hồng từ MaBuoiTap thật đã bàn giao.

## Cập nhật ngày 11/11/2026 — Sửa Task 6 Vỹ theo review ca đã bắt đầu và chi nhánh ngừng hoạt động

- Nguồn: người dùng chuyển hai ý review của Huy và yêu cầu sửa phần Vỹ: đặt được ca quá khứ gây giữ chỗ mà không hủy được, và đặt được tại chi nhánh NgungHoatDong. Nhánh đầu phiên `task-06/vy`, working tree sạch. Đã sửa đúng thủ tục đặt, bộ thử, hướng dẫn và mục bàn giao này; không đổi nhánh, commit/push, sửa thủ tục hủy hoặc phần của Huy.
- `sp_DatLichHenPT` thêm lỗi 56015 khi thời điểm bắt đầu ca không lớn hơn giờ hệ thống. Ghép ngày/giờ ca Việt Nam, so với SYSUTCDATETIME()+7 bằng DATETIME2(7), lấy giờ sau các bước có thể chờ khóa và ngay trước INSERT; chặn cả ngày trước, ca hôm nay đã bắt đầu và đúng mốc bắt đầu. Thêm 56016 khi trạng thái chi nhánh NULL hoặc khác HoatDong; đọc trạng thái cùng giờ mở cửa dưới HOLDLOCK tới commit. Hai lỗi xảy ra trước khi tạo giữ chỗ, rollback và giữ nguyên số buổi.
- Hướng dẫn nâng `task6-pt-v2`, ghi rõ hai điều kiện theo review người dùng chuyển, bổ sung mã lỗi và bỏ mô tả cũ chưa chặn ngày quá khứ. Bộ thử thêm 5 kiểm tra: ngày hôm trước theo giờ SQL Server Việt Nam, NgungHoatDong, cùng ba mốc trước/đúng/sau giờ bắt đầu ca 100 ns. Biên giờ dùng bản thủ tục trong bộ nhớ với đồng hồ cố định, sau đó khôi phục nguồn; không thêm tham số giờ vào thủ tục thật.
- Đã chạy đạt 51/51 trên SQL Server 2022 Express 16.0.1220.3, compatibility 160, CSDL GUID cô lập từ Final.sql. Các ca từ chối đối soát toàn bộ dữ liệu giữ nguyên và transaction đóng; 46 kiểm tra cũ, gồm ba ca đồng thời có DMV/thời gian UTC, vẫn đạt. Đã xóa đúng CSDL thử sau chạy. SQL qua TSql160Parser, PowerShell parse và diff check đạt; chưa nạp CSDL chung, đo hiệu năng, kiểm tra quyền thật hoặc nhận xác nhận lại của Huy cho bản sửa.

## Cập nhật ngày 11/11/2026 — Task 6 phần Vỹ: đặt và hủy lịch PT

- Nguồn: người dùng xác nhận mình là Vỹ và yêu cầu chỉ viết phần Vỹ của Task 06 theo `Task mức vật lí.docx` ở thư mục cha. Đã đọc lại Word, báo cáo hiện hành, DDL và thủ tục Huy trong working tree. Phạm vi đúng theo Word là ưu tiên đặt lịch rồi làm hủy; hoàn thành buổi/InBody để bước tiếp theo. Đầu phiên ở nhánh `task-06/vy`, working tree sạch; không đổi nhánh, commit hoặc push.
- Đã thêm [sp_DatLichHenPT](sql/04-procedure-function/sp-dat-lich-hen-pt.sql): kiểm tra chủ/loại/trạng thái/ngày bắt đầu/chi nhánh đăng ký, PT đúng chức vụ và công tác tại ngày tập, ca hợp lệ/không chồng/đúng giờ chi nhánh. Khóa dòng đăng ký bằng UPDLOCK/HOLDLOCK trước khi đếm toàn bộ lịch DaDat và ghi lịch; giữ nguyên số buổi. Hai unique filtered index sẵn có tiếp tục chặn trùng PT và hội viên, kể cả hai đăng ký khác nhau tranh ca.
- Đã thêm [sp_HuyLichHenPT](sql/04-procedure-function/sp-huy-lich-hen-pt.sql): đúng chủ lịch, chỉ DaDat, kiểm tra mốc ít nhất hai giờ bằng giờ hệ thống sau chờ khóa; khóa đăng ký trước lịch và đọc lại liên kết. Không đòi đăng ký còn hoạt động/còn buổi, không đổi bộ đếm. Thời điểm hủy mới lưu UTC, ngày/giờ ca theo Việt Nam; cần đối chiếu các mốc hủy cũ vì từ điển chưa ghi rõ múi giờ. Cả hai thủ tục quản lý transaction riêng, từ chối transaction bên gọi mà không rollback thay bên gọi.
- Đã thêm [hướng dẫn Task 6 PT](sql/04-procedure-function/huong-dan-task6-pt.md), [bộ kiểm thử](scripts/test-task6-pt.ps1) và một liên kết ở README gốc. Bộ thử dùng DDL Final.sql thực, dữ liệu tổng hợp và CSDL GUID của chính lượt chạy; không nạp/sửa CSDL chung hoặc mã thật. Ngày 11/11 đã đạt 46/46 trên SQL Server 2022 Express 16.0.1220.3, compatibility 160, gồm kiểm tra đầu vào/thành công/từ chối, dữ liệu sau giao dịch, biên hủy đúng hai giờ/trễ 100 ns, rollback khi lỗi ghi và ba ca đồng thời. DMV xác nhận các phiên chờ khóa (kể cả chuỗi chờ gián tiếp), có thời gian UTC quanh EXEC; đúng một yêu cầu giữ chỗ, bộ đếm nguyên vẹn. Đã xóa đúng các CSDL thử sau mỗi lượt. Hai lượt đầu dừng tại điều kiện quan sát chờ quá chặt của công cụ; đã sửa công cụ nhận diện chuỗi chờ rồi chạy lại đạt, không phải sửa kết quả nghiệp vụ.
- Hai SQL qua TSql160Parser; PowerShell parse, UTF-8, liên kết/bảng Markdown và diff check đã kiểm tra. Chưa nhận Huy review, chưa tích hợp dữ liệu Task 5 chung, cơ chế xác thực/quyền thật hoặc benchmark. MaHV do điểm gọi tin cậy cung cấp không tự chứng minh danh tính. Đường đặt từ chối ca được chọn chồng giờ, chưa có trigger bảo vệ mọi lệnh sửa ca/công tác trực tiếp; phần bảo vệ lịch khi Mỹ sửa công tác và các đường hoàn thành/sửa lịch sau này cần phối hợp cùng quy tắc khóa MaDK. Không sửa script Task 5, khung Task 3, schema, báo cáo hoặc phần thành viên khác.

## Cập nhật ngày 10/11/2026 — Sửa Task 5 Vỹ theo review chức vụ và nguồn giá

- Nguồn: người dùng chuyển review Huy: script nhận nhầm nhân sự lễ tân (ví dụ MaNV 49 tại Bến Nghé) làm PT và chấp nhận nhiều dòng hóa đơn cùng cặp (MaHD, MaGoi). Đã sửa script/hướng dẫn thành `task5-pt-v2`; không sửa hoặc xóa dữ liệu nguồn/CSDL chung, chưa nhận xác nhận lại của Huy.
- `task5-pt-danh-muc.sql` kiểm tra NHAN_SU.MaChucVu qua CHUC_VU.TenCV = N'PT' trước tạo/tái dùng HLV, báo 53215 nếu sai/thiếu chức vụ. Tên PT có căn cứ từ báo cáo và seed Mỹ ở ref đã có; không cố định MaChucVu bằng 3 hoặc xử lý riêng MaNV 49. `task5-pt-lich.sql` kiểm lại chức vụ, báo 54104 kể cả hồ sơ HLV sai đã có từ bản trước.
- Bước lịch yêu cầu COUNT_BIG đúng 1 dòng CHI_TIET_HOA_DON cho từng cặp MaHD/MaGoi của cả DK_A/B, giữ khóa nguồn trong transaction và báo 54118 nếu thiếu/trùng. Không chọn MIN/TOP giá, không sửa hóa đơn hoặc thêm index vào schema của Quyên. Mục đích là giữ nguồn giá xác định cho KB6/hoa hồng.
- Công cụ kiểm tra thêm 6 ca hồi quy cho sai chức vụ trước tạo/sau khi có HLV, nguồn giá 0 dòng/2 dòng khác giá/2 dòng cùng giá; bản chụp kiểm tra thêm nhân sự/chức vụ/hóa đơn/chi tiết để phát hiện sửa nguồn ngoài ý muốn. Đã chạy đạt 18/18 trên SQL Server 2022 Express 16.0.1210.3, compatibility 160, CSDL GUID cô lập đã xóa sau chạy. Hai SQL qua parser TSql160; PowerShell, liên kết/bảng Markdown và git diff --check hợp lệ. Chưa nạp vào CSDL nhóm, chưa thử thủ tục/phân quyền/đồng thời/hiệu năng; các mã thật vẫn để NULL để điền sau.

## Cập nhật ngày 10/11/2026 — Task 5 phần Vỹ: dữ liệu nhỏ để thử đặt PT

- Nguồn: người dùng yêu cầu đọc `Task mức vật lí.docx` và làm phần Vỹ Task 5; sau đó xác nhận chưa có mã nhân sự PT/hội viên/đăng ký, yêu cầu chuẩn bị script để điền sau. Nhánh đầu phiên `sql-06/vy-benchmark`, working tree sạch; không đổi nhánh, commit hoặc push.
- Đã thêm [task5-pt-danh-muc.sql](data-gen/task5-pt-danh-muc.sql): nhận hai mã nhân sự PT, chi nhánh và ngày thử từ Mỹ; thêm/tái dùng 2 HLV, 1 chuyên môn PT, 2 liên kết chứng chỉ mô phỏng và 2 ca 17–18/18–19. Kiểm tra công tác đúng ngày, trạng thái, chứng chỉ, ca trùng/chồng và giờ chi nhánh; không tạo/sửa dữ liệu Mỹ/Huy.
- Đã thêm [task5-pt-lich.sql](data-gen/task5-pt-lich.sql): nhận mã PT/ca và hai hội viên/đăng ký PT của Huy; tạo/tái dùng 1 lịch DaDat của HV_B/DK_B với PT_A tại ca 18, giữ ca 17 trống. Xuất ba bộ tham số cho đặt thành công, trùng PT và trùng hội viên; DK_B phải còn buổi khả dụng sau lịch seed để không lẫn lỗi hết giữ chỗ. Không đổi bộ đếm hoặc thêm buổi hoàn thành/InBody/đánh giá/hoa hồng.
- Script nhận mã NULL mặc định, dừng khi chưa nhận dữ liệu nền. Mỗi file có transaction riêng, rollback khi lỗi; chạy lại không tạo dòng trùng hoặc tự reset lịch đã hủy/hoàn thành. Đã thêm [hướng dẫn Task 5 PT](data-gen/task5-pt.md) và liên kết ở README gốc. Word có nhắc các script Task 5 Huy nhưng chúng chưa có trong working tree này; không tự nhập từ nhánh khác hoặc suy mã thật.
- Đã thêm [test-task5-pt.ps1](scripts/test-task5-pt.ps1). Kết nối trong sandbox báo lỗi SSPI; sau khi được phép chạy công cụ ngoài sandbox, đạt 12 kiểm tra trên SQL Server 2022 Express 16.0.1210.3, compatibility 160, trong CSDL GUID riêng dùng Final.sql và dữ liệu tổng hợp. Đã xóa đúng CSDL thử sau chạy; không tác động CSDL chung. Công cụ từng lỗi dựng chuỗi kết nối trước tạo CSDL, đã sửa và chạy lại đạt.
- Kiểm tra gồm tham số thiếu, rollback khi ca chồng, nạp mới/chạy lại, đúng ca trống/bận và bộ đếm, sai chủ/chi nhánh, lịch ngoại lai, lịch đã hủy/hoàn thành. Hai SQL qua TSql160Parser; PowerShell parse, đường dẫn/bảng Markdown và git diff --check hợp lệ. Đây là kiểm tra seed cô lập, chưa phải tích hợp dữ liệu nhóm, thử thủ tục, phân quyền, đồng thời hoặc benchmark. Chưa nạp vào CSDL nhóm, chưa nhận review Huy; phần buổi hoàn thành/InBody/hoa hồng giữ là tùy chọn khi cần luồng đó.

## Cập nhật ngày 09/11/2026 — Điều chỉnh Task 3 Vỹ theo review Huy

- Nguồn: người dùng chuyển review Huy trong chat và yêu cầu chỉnh phần Vỹ. Đã nâng tài liệu/script lên `task3-pt-v4`, giữ 10 tình huống chính và đúng cấu trúc template. Chưa cập nhật Google Docs/Word hoặc nhận xác nhận lại của Huy.
- KB2-TH05 giữ biến thể hai hội viên tranh một ca và bổ sung cùng hội viên/cùng đăng ký còn 1 buổi khả dụng, hai ca khác nhau không chồng giờ. `kb2-dong-thoi.sql` chọn `TRANH_CA` hoặc `TRANH_BUOI_CUOI`, ánh xạ mã ca theo phiên; dấu thời gian bao sát chỗ gắn EXEC, nhánh lỗi chụp mốc khi vào CATCH. Bản chụp biến thể cùng đăng ký dùng một MaDK, để MaDK2 NULL; đối soát số DaDat trên toàn đăng ký, bộ đếm chưa giảm. Mốc hẹn chưa chứng minh tranh khóa; hướng dẫn yêu cầu minh chứng chờ/chồng lấn khi đánh giá tranh chấp.
- KB6 thêm hoàn thành sai PT (TH02c: PT_B gọi lịch DaDat của PT_A) và hoàn thành lịch đã hủy (TH03b: PT_A gọi lịch DaHuy của mình), mỗi biến thể giữ nguyên lịch/chi tiết/số buổi/hoa hồng. TH05a phân biệt API nhận MaLichHen với điểm gọi chỉ nhận MaBuoiTap: nhánh sau dùng mã buổi thật trỏ lịch DaDat trong bộ lỗi cô lập. Đã đối chiếu FK/UNIQUE hiện tại cho phép dựng bộ này; không tạo dữ liệu hoặc tắt ràng buộc. `kb6-kiem-tra-dau-vao.sql` thêm MaBuoiTapNhap và kiểm tra lịch cha thật; khung gọi hỗ trợ hai dạng định danh InBody.
- Theo kết quả review Huy do người dùng cung cấp, bản trước chỉnh sửa đã thử 4 script chỉ đọc với dữ liệu tổng hợp và 2 khung dừng mặc định trên SQL Server 2025, compatibility level 160. Đây là thông tin từ Huy, không phải lần kiểm tra lại bản v4 của AI và không chứng minh chạy trên engine SQL Server 2022.
- Phần chưa chạy vẫn giữ rõ: thủ tục thật, phân quyền, đồng thời, benchmark và dữ liệu chung. Việc Vỹ thử bộ đo/góp ý sau chạy còn chờ dữ liệu nhỏ. Lần chỉnh sửa này chỉ kiểm tra cú pháp TSql160Parser, cấu trúc/bảng/liên kết, mặc định chặn của khung và `git diff --check`; không chạy SQL, không tạo bộ lỗi, không commit/push. Chỉ sửa tài liệu/script của Vỹ và đoạn liên kết Vỹ trong README bộ đo.

## Cập nhật ngày 09/11/2026 — Viết script chuẩn bị Task 3 phần Vỹ

- Nguồn: người dùng cho biết phần Huy đã xong và yêu cầu tiếp tục viết script Task 3 của Vỹ dựa trên file Word tại thư mục cha. Đầu phiên trên nhánh `sql-06/vy-benchmark`, working tree sạch; không đổi nhánh, commit hoặc push.
- Đã đọc lại phần Vỹ trong file Word, `AGENTS.md`, báo cáo hiện hành, `Final.sql` và bộ đo Huy đang có trong repo. Trạng thái cũ “chưa có bộ đo local” ở mục 08/11 là lịch sử; ngày 09/11 đã có bộ đo, còn thiếu mã dữ liệu nhỏ, thủ tục nghiệp vụ, cơ chế xác thực và cách khôi phục thật để chạy.
- Đã thêm 6 SQL trong `sql/06-benchmark/`: `kb2-kiem-tra-dau-vao.sql`, `kb6-xem-lich.sql`, `kb6-kiem-tra-dau-vao.sql`, `pt-chup-trang-thai.sql`, `pt-goi-nghiep-vu-mau.sql`, `kb2-dong-thoi.sql`. Bốn file đầu chỉ đọc; hai file cuối là khung chờ tích hợp, mặc định chặn thực thi và chưa có EXEC thật. Không tạo thủ tục, dữ liệu, index hoặc cơ chế phân quyền thay task triển khai.
- Đã thêm [hướng dẫn phần Vỹ](sql/06-benchmark/huong-dan-task3-pt.md); cập nhật tài liệu tình huống thành `task3-pt-v3` nhưng giữ 6 mục/6 bảng của template và đủ 10 tình huống chính; thêm liên kết phần Vỹ ở README bộ đo. Phân công, tiến độ và review dùng Google Docs theo quy ước mới; chưa sửa Google Docs, hai file Word, báo cáo hoặc bộ đo SQL của Huy.
- Lưu ý: bản chụp xuất 6 nhóm bảng nghiệp vụ theo tối đa hai đăng ký, không tự so sánh/reset, không phải snapshot nguyên tử khi có ghi khác. Khung đồng thời chờ trước khi bật statistics và không coi mốc hẹn là bằng chứng hai giao dịch đã chồng thời gian. SELECT theo mã PT không chứng minh đã xác thực PT. Các giới hạn này và cách dùng bộ đo Huy được ghi trong hướng dẫn.
- Kiểm tra đã thực hiện: 6/6 SQL qua Microsoft ScriptDom `TSql160Parser` với 0 lỗi; rà token không có lệnh DDL/DML/EXEC thật; kiểm tra cờ chặn mặc định của hai khung, bảng/liên kết Markdown, đúng mã tình huống và `git diff --check`. Đây là kiểm tra cú pháp/tài liệu, chưa chạy SQL trên CSDL, chưa đo A/B, thử đồng thời hoặc được Huy review. Không ghi số liệu/kết quả thực nghiệm giả.

## Cập nhật ngày 08/11/2026 — Task 03 phần Vỹ: chuẩn bị KB2/KB6

- Nguồn: người dùng xác nhận mình là Vỹ, chỉ yêu cầu phần Vỹ của Task 3 trong hai file Word tại thư mục cha: `Task mức vật lí.docx` và `FitLife Hub — Task 3_ Chuẩn bị cách đo và các tình huống kiểm thử.docx`; chuẩn bị KB2/KB6, đầu vào/dữ liệu/kết quả mong đợi và cách gửi Huy review. Yêu cầu tiếp theo: sửa nội dung theo đúng template Task 3 để copy trực tiếp vào Word.
- Đã soạn lại [task3-pt.md](sql/06-benchmark/task3-pt.md), phiên bản `task3-pt-v2`, thành đúng 6 mục/6 bảng của phần Vỹ: 2.1–2.5 rồi 2.7, giữ tiêu đề cột và nhãn dòng của template. Có 5 tình huống chính KB2 và 5 tình huống chính KB6, các biến thể, kế hoạch hai session, yêu cầu khôi phục và góp ý chuẩn bị cho bộ đo; dữ liệu/đầu vào/bước chạy đặt ở cột mô tả, kết quả mong đợi ở cột kết quả để chép đúng ô. Mã dữ liệu là ký hiệu chưa ánh xạ; giá/BMI/số buổi trong ví dụ là đầu ra thiết kế, không phải kết quả chạy.
- Đã đối chiếu báo cáo hiện hành và `sql/01-schema/Final.sql`: giữ `DaDat/HoanThanh/DaHuy`, kiểm tra buổi khả dụng sau khi trừ lịch giữ chỗ của đúng đăng ký; đặt lịch không trừ buổi, hoàn thành lần đầu mới trừ và ghi chi tiết/hoa hồng cùng giao dịch; InBody phải đúng buổi hoàn thành/hội viên/PT phụ trách.
- Tại đầu phiên, `sql/06-benchmark/` của bản local chỉ có `.gitkeep`; các file bộ đo Huy nêu trong Word chưa có ở bản local này. `Final.sql` chưa có thủ tục nghiệp vụ/phân quyền cho KB2/KB6. Chưa nhận mã dữ liệu nhỏ, chữ ký thủ tục/cách reset hoặc bộ đo để chạy; không suy ra trạng thái trên máy Huy từ bản local.
- Chỉ chuẩn bị tài liệu; chưa chạy SQL/đo hiệu năng, chưa gửi Huy hoặc nhận review. Bản v2 giữ rõ các phần còn chờ trong mục 2.7; bỏ phần hướng dẫn chép chéo và lời nhắn ngoài template. Không sửa hai file Word, báo cáo, SQL, dữ liệu hay sơ đồ; không commit/push. Kiểm tra tài liệu gồm cấu trúc template, số tình huống, định danh và `git diff --check`; không phải kiểm thử nghiệp vụ.

## Thông tin bản bàn giao

- Phiên bản: 1.8, cập nhật ngày 03/11/2026, múi giờ Việt Nam (UTC+7). Cập nhật chuẩn hóa ERD mức Quan niệm (EERD) theo Phương án 1 trên Google Drive và local repo; các mục v1.0–v1.7 giữ làm lịch sử và phải kiểm tra lại file thực tế khi tiếp tục.
- Đây là trạng thái đọc từ working tree local, gồm cả nội dung chưa commit, kết hợp chỉ dẫn trực tiếp của Huy trong chat. Đọc [AGENTS.md](AGENTS.md) trước khi tiếp tục.

## Bổ sung ngày 03/11/2026 — Đồng bộ hóa định dạng tất cả các bảng trong báo cáo trên Google Docs

- Nguồn: Theo yêu cầu của Huy ("giúp tui format lại tất cả các bảng thành dạng này trong hình giúp tui, các bảng đang có format ko đồng bộ cho lắm", "thêm cái màu cho dòng đầu cho từng bảng đi, màu xanh da trời sắc trắng" kèm ảnh chụp thuộc tính màu nền ô).
- **Thực thi trên Google Docs qua `gdocs mutate batch`** (Doc ID: `1bPWLsONYwe0qMdXa33MbTFnOMJoFtUPo70aGj4rZJpk`):
  - Đã quét và cập nhật toàn bộ **137 bảng nội dung** (từ Bảng 3 đến Bảng 139) trong báo cáo giai đoạn 1 thông qua lệnh Google Docs API `updateTableCellStyle`.
  - **Quy chuẩn định dạng được chuẩn hóa đồng bộ**:
    - **Đường viền bảng (Table Border)**: Thiết lập độ dày chuẩn **1 điểm** (`1 pt`), nét liền (`SOLID`), màu đen thuần (`#000000`) cho toàn bộ 4 cạnh (`borderTop`, `borderBottom`, `borderLeft`, `borderRight`) của tất cả các ô.
    - **Màu nền hàng tiêu đề (Header Row Background Color)**: Hàng đầu tiên (Row 0) của tất cả các bảng (và cả hàng 1 của Bảng 4 phân công công việc) được đổ màu **"xanh da trời sắc trắng"** chuẩn Google Docs (`#e6f0fa`, rgbColor: `{red: 0.9019608, green: 0.9411765, blue: 0.98039216}`).
    - **Màu nền các hàng dữ liệu (Data Rows Background Color)**: Đặt dạng **"Không có"** (None / Trong suốt / không màu), tạo sự tương phản rõ ràng, sạch sẽ, chuyên nghiệp và chuẩn học thuật.
  - **Bảo toàn giao diện trang bìa & cấu trúc**:
    - Giữ nguyên 2 khối banner tiêu đề 1x1 trên trang bìa (chữ trắng trên nền xanh), không bị đổi màu nền hoặc viền.
    - Cấu trúc mục lục TOC, phân cấp tiêu đề, viền bảng và dữ liệu trong các ô bảng được bảo toàn nguyên vẹn 100%.

## Bổ sung ngày 03/11/2026 — Đã đưa toàn bộ Nhật ký AI của 4 thành viên (Mục 1 và 2) lên Google Docs trên Google Drive

- Nguồn: Theo yêu cầu của Huy ("thêm cả phần của các bạn khác ở mức quan niệm và logic nữa, chữ trong bảng phải là màu đen nhé, sửa lại màu trong mấy cái bảng nhật kí AI của tui lun", "chỉ thêm tiêu đề lượt và bảng chứ đừng thêm mấy thời điểm truy cập đồ nhé").
- **Thực thi trên Google Docs qua `gdocs mutate batch`** (Doc ID: `1bPWLsONYwe0qMdXa33MbTFnOMJoFtUPo70aGj4rZJpk`):
  - **Mức quan niệm (Phụ lục 1)**: Tổng cộng 24 bảng nhật ký:
    - **1.1. Vũ Việt Huy**: 6 lượt (Lượt 1 - Lượt 6), chèn và cập nhật toàn bộ chữ trong bảng thành màu đen thuần (`#000000`).
    - **1.2. Trần Thái Vỹ**: 10 lượt (Lượt 1 - Lượt 10).
    - **1.3. Ngô Tuyết Quyên**: 6 lượt (Lượt 1 - Lượt 6).
    - **1.4. Châu Phụng Mỹ**: 2 lượt (Lượt 1 - Lượt 2).
  - **Mức logic (Phụ lục 2)**: Tổng cộng 24 bảng nhật ký:
    - **2.1. Vũ Việt Huy**: 7 lượt (Lượt 1 - Lượt 7), chèn và cập nhật toàn bộ chữ trong bảng thành màu đen thuần (`#000000`).
    - **2.2. Trần Thái Vỹ**: 12 lượt (Lượt 1 - Lượt 12).
    - **2.3. Ngô Tuyết Quyên**: 3 lượt (Lượt 1 - Lượt 3).
    - **2.4. Châu Phụng Mỹ**: 2 lượt (Lượt 1 - Lượt 2).
  - **Tổng quy mô**: 48 tiêu đề lượt (Paragraph Heading) và 48 bảng 4 cột (`Tác vụ / Mục đích`, `Prompt Input`, `Output`, `Đánh giá và Điều chỉnh`).
  - **Quy chuẩn hiển thị & Định dạng**:
    - Màu chữ trong toàn bộ bảng: Đặt cứng màu đen thuần (`#000000`) cho cả tiêu đề bảng và nội dung từng ô dữ liệu.
    - Không chứa bất kỳ dòng siêu dữ liệu thời điểm truy cập hay công cụ AI nào theo đúng chỉ dẫn.
    - Độ rộng 4 cột khớp lề in portrait 468 pt `[100, 125, 118, 125]` pt.
    - Phông chữ Times New Roman 10.5 pt, viền bảng xám nhạt (`#dadce0`), nền hàng tiêu đề (`#f1f3f4`).
  - **Kiểm tra tính toàn vẹn**: Dump AST kiểm tra đủ 48 bảng và 48 lượt tiêu đề; `toc` xác nhận cấu trúc các mục 3.x, 4.x và toàn bộ báo cáo không bị xô lệch.

## Bổ sung ngày 03/11/2026 — Hoàn thiện Nhật ký sử dụng AI của Huy (Mục 1.1 và 2.1)

- Nguồn: Theo yêu cầu của Huy, cập nhật toàn bộ mục Phụ lục 1.1 (Mức quan niệm, 6 lượt) và 2.1 (Mức logic, 7 lượt) trong báo cáo `docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md`.
- Các prompt được trích xuất từ các phiên làm việc thực tế trong dự án (14/10 đến 29/10/2026), điều chỉnh theo văn phong trao đổi kỹ thuật tự nhiên của Huy, phản ánh quá trình chủ động đặt đề bài, tham vấn phương pháp luận, chuyển đổi ERD sang RDM, chuẩn hóa và xử lý bất nhất đa tầng.
- Định dạng mỗi lượt gồm thời điểm truy cập (UTC+7), công cụ Google Antigravity (Gemini 2.5 Flash / Pro) và bảng 4 cột đúng cấu trúc mẫu của báo cáo. Báo cáo giữ nguyên các phần khác, `git diff --check` đạt.

## Bổ sung ngày 03/11/2026 — Chuẩn hóa Sơ đồ ERD Mức Quan niệm (EERD) theo Phương án 1 trên Google Drive

- Nguồn: Theo yêu cầu của Huy chuẩn hóa các ký hiệu ERD mức Quan niệm chuẩn học thuật (KHTN / HCMUS) trên file erd_fitlife_hub.drawio trong thư mục ERD_and_RDM trên Google Drive.
- **Các nội dung đã thực thi chuẩn hóa**:
  1. **Thực thể con (Subtypes - HUAN_LUYEN_VIEN, KY_THUAT_VIEN)**:
     - Loại bỏ hoàn toàn khóa chính của thực thể cha bên trong thực thể con (xóa <u>MaHLV</u> và <u>MaKTV</u>), chỉ giữ lại các thuộc tính riêng chuyên biệt (HangHLV, TrangThai).
     - Cập nhật nút chuyên biệt hóa chuẩn EERD: Thêm ô tròn chứa chữ d (Disjoint) nằm giữa NHAN_SU và hai thực thể con. Đường nối từ NHAN_SU vào ô tròn là 1 gạch (Partial specialization) kèm nhãn (0,1); từ ô tròn rẽ 2 nhánh xuống HUAN_LUYEN_VIEN và KY_THUAT_VIEN mang ký hiệu tập con $\subset$.
  2. **Thực thể yếu (Weak Entities - CHI_TIET_BUOI_TAP, CHI_TIEU_THANG_HOI_VIEN)**:
     - Chuyển khung hiển thị sang **Hình chữ nhật viền kép (Double Rectangle)** bằng cách bổ sung khung bao kép chuẩn bao ngoài.
     - Định dạng khóa bộ phận (partial key / discriminator) bằng **gạch chân nét đứt (dashed underline)**: Nam, Thang trong CHI_TIEU_THANG_HOI_VIEN và MaBuoiTap trong CHI_TIET_BUOI_TAP.
  3. **Thực thể kết hợp (Associative Entities - TON_KHO, CHI_TIET_PHIEU_KHO, CHI_TIET_HOA_DON, DOI_VOUCHER, LICH_SU_DIEU_CHUYEN, DANG_KY_GOI, HOA_HONG_BUOI_TAP)**:
     - Chuyển style khung hiển thị sang **Hình chữ nhật bo tròn góc rõ rệt** (
ounded=1;arcSize=25;).
     - Loại bỏ toàn bộ các cột khóa chính kỹ thuật / khóa ngoại bên trong thực thể kết hợp (xóa MaCN, MaSP, MaCTHD, MaDoi, MaLSDC, MaDK, MaHoaHong), chỉ giữ lại các thuộc tính mô tả riêng của mối quan hệ (SoLuongTon, SoLuong, DonGia, NgayDoi, HanSuDung...).
  4. **Thực thể thông thường / Thực thể mạnh (Strong Entities - 26 thực thể còn lại)**:
     - Chuẩn hóa sang góc vuông sắc nét (
ounded=0;arcSize=0;) để tạo sự đối lập trực quan rõ ràng, không bị cào bằng giao diện với thực thể kết hợp.
- **Đồng bộ**: Đã cập nhật trực tiếp lên Google Drive (gdrive mutate update 1RoeTcTCn0ANc9vLGgnw2NCEdesqBzvZm) và đồng bộ working copy tại 	hiet-ke/erd/erd_fitlife_hub.drawio. Có bản sao lưu gốc tại scratch/erd_drive_backup_original.drawio.

- Phiên bản: 1.7, cập nhật ngày 02/11/2026, múi giờ Việt Nam (UTC+7). Ưu tiên trạng thái rollback ERD ngày 02/11, cập nhật v1.7 về CRUD và các bổ sung sơ đồ Drive; các mục v1.0–v1.6 giữ làm lịch sử và phải kiểm tra lại file thực tế khi tiếp tục.
- Đây là trạng thái đọc từ working tree local, gồm cả nội dung chưa commit, kết hợp chỉ dẫn trực tiếp của Huy trong chat. Đọc [AGENTS.md](AGENTS.md) trước khi tiếp tục.

- HEAD đầu phiên v1.6: `22c8262`, nhánh `main`, đã commit báo cáo/HANDOFF của v1.5 theo yêu cầu Huy, chưa push. Lần kiểm tra remote trước đó ghi nhận `180bffa`; không kiểm tra lại remote ở phiên chỉ sửa tài liệu này.
- Trọng tâm hiện tại: nhóm đang hoàn thiện báo cáo giai đoạn 1, đặc biệt thiết kế logic và tính nhất quán giữa các mục. Không có bằng chứng trong repo rằng phần cài đặt và thực nghiệm đã hoàn tất.
- Không suy ra tiến độ hiện tại từ đoạn “Resume Context” cuối kế hoạch: đoạn đó còn mô tả công việc khởi đầu tuần 1 và đã cũ so với báo cáo.

## Bổ sung ngày 03/11/2026 — Đồng bộ số trang Mục lục (TOC) và Chân trang (Footer)

- Nguồn: Theo lựa chọn của Huy chốt **Phương án 2** (Trang bìa không tính số, trang Thông tin chi tiết nhóm bắt đầu từ trang 1 $\rightarrow$ phần thân bài mang số chân trang là 7).
- **Thực thi đồng bộ**:
  - Huy đã chèn trường số trang động `PAGE_NUMBER` thành công vào chân trang của Section 2.
  - Đã chạy script tự động lùi toàn bộ 120 số trang trong Mục lục (TOC) đi 1 đơn vị (từ 8 $\rightarrow$ 7, 10 $\rightarrow$ 9, ..., 105 $\rightarrow$ 104) qua Google Docs API.
  - Số trang trong Mục lục hiện tại khớp chính xác tuyệt đối 100% với từng số in hiển thị ở chân trang thực tế (ví dụ: `A. YÊU CẦU CỦA BÀI TẬP` trong Mục lục ghi trang 7, cuộn xuống đúng trang đó chân trang ghi số 7; phụ lục AI cuối cùng ghi trang 104, chân trang ghi đúng 104).
  - Định dạng căn lề lề phải bằng khoảng trắng cố định figure space (`\u2007`), in đậm và link liên kết `headingId` được bảo toàn nguyên vẹn.

## Bổ sung ngày 03/11/2026 — Chuẩn hóa 28 bảng tầm ảnh hưởng (Integrity Constraint Influence Tables) theo chuẩn lý thuyết CSDL KHTN

- Nguồn: Theo yêu cầu của Huy chuẩn hóa toàn bộ các bảng tầm ảnh hưởng trong mục 3.4 (Đặc tả chi tiết 28 ràng buộc toàn vẹn) về đúng khuôn mẫu lý thuyết học thuật CSDL (HCMUS): chỉ gồm các ký hiệu `+`, `-` hoặc `+ (DanhSachThuocTinh)`, loại bỏ triệt để các đoạn văn giải thích nghiệp vụ dài dòng bên trong ô bảng và ở dòng tiêu đề (như trong hình mẫu `TON_KHO` Huy gửi).
- **Rà soát toàn diện 28 bảng**:
  - 21 bảng đã ở dạng chuẩn lý thuyết `+`, `-`, `+ (ThuocTinh)`.
  - Phát hiện 7 bảng còn chứa câu văn giải thích nghiệp vụ (Bảng 1, 9, 16, 17, 18, 19, 28) cùng các dòng tiêu đề mang diễn giải thừa.
- **Thực thi chuẩn hóa trên Google Docs và Markdown**:
  - **Bảng 1 (`RB-REL-01` - Check-in QR cổng tự động)**: Chuyển các câu diễn giải thành `LICH_SU_CHECKIN (+, -, -)`, `THE_HOI_VIEN (-, -, + (MaQR, TrangThai))`, `DANG_KY_GOI (-, -, + (MaHV, MaGoi, MaCN, NgayBatDau, NgayHetHan, SoBuoiConLai, TrangThai))`, `GOI_DICH_VU (-, -, + (LoaiGoi))`, `THIET_BI (-, -, + (MaCN, Loai))`.
  - **Bảng 9 (`RB-REL-02` - Đặt lịch hẹn PT 1-1)**: Chuyển thành `LICH_HEN_PT (+, -, + (MaDK, MaHV, MaCN, NgayTap, TrangThai))`, `DANG_KY_GOI (-, -, + (MaGoi, MaHV, MaCN, NgayBatDau, TrangThai, SoBuoiConLai))`, `GOI_DICH_VU (-, -, + (LoaiGoi))`.
  - **Bảng 16 (`RB-REL-06` - Kiểm soát tồn kho khi lập hóa đơn bán lẻ)**: Chuyển thành `HOA_DON / CHI_TIET_HOA_DON (+, -, + (MaHD, MaSP, SoLuong))`, `TON_KHO (-, -, + (MaCN, MaSP, SoLuongTon))`.
  - **Bảng 17 (`RB-REL-07` - Đổi quà Voucher Loyalty)**: Chuyển thành `DOI_VOUCHER (+, -, + (MaTK, MaUuDai))`, `TAI_KHOAN_LOYALTY (-, -, + (DiemHienTai))`, `UU_DAI_VOUCHER (-, -, + (DiemCanDoi, TrangThai))`.
  - **Bảng 18 (`RB-REL-08` - Áp dụng Voucher Loyalty trên hóa đơn)**: Chuyển thành `HOA_DON (+, -, + (MaVoucher, MaHV, NgayLap, TongTien))`, `DOI_VOUCHER (-, -, + (MaTK, TrangThai, HanSuDung))`, `TAI_KHOAN_LOYALTY (-, -, + (MaHV))`.
  - **Bảng 19 (`RB-REL-11` - Hóa đơn mua gói/spa bắt buộc có MaHV)**: Chuyển thành `HOA_DON (+, -, + (MaHV))`, `CHI_TIET_HOA_DON (+, -, + (MaHD, MaGoi, MaSP, SoLuong))`, `GOI_DICH_VU (-, -, + (MaGoi, LoaiGoi))`.
  - **Bảng 28 (`RB-REL-14` - Tính hoa hồng PT theo chính sách)**: Chuyển thành 8 dòng thuần ký hiệu học thuật: `HOA_HONG_BUOI_TAP (+, -, + (MaBuoiTap, SoTienHoaHong))`, `CHI_TIET_BUOI_TAP (+, -, + (MaLichHen))`, `LICH_HEN_PT (-, -, + (TrangThai, MaDK, MaHV, MaHLV, MaCN, NgayTap))`, `DANG_KY_GOI (-, -, + (MaHD, MaGoi, SoBuoiTong))`, `CHI_TIET_HOA_DON (-, -, + (MaHD, MaGoi, SoLuong, DonGia))`, `GOI_DICH_VU (-, -, + (MaGoi, GiaTien))`, `LICH_SU_DIEU_CHUYEN (-, -, + (MaNV, MaCN, NgayBatDau, NgayKetThuc))`, `CHINH_SACH_HOA_HONG (-, -, + (MaCN, LoaiGoi, TyLeHoaHong, DonGia, NgayHieuLuc, NgayHetHieuLuc))`.
  - **Tiêu đề ràng buộc**: Rút gọn toàn bộ các dòng `• Bảng tầm ảnh hưởng: <văn bản giải thích thừa>` về đúng `• Bảng tầm ảnh hưởng:` chuẩn mực và đồng bộ.
  - **Đồng bộ song song**: Cập nhật cả trên tài liệu trực tiếp Google Docs và file nguồn [Bao_Cao_Template_FitLife_Hub.md](docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md).
- **Kiểm tra trực quan**:
  - Xuất PDF (`check_influence.pdf`) và render ảnh các trang thực tế (Trang 59, 64, 68, 69, 70, 75, 76).
  - Căn giữa các ký hiệu `+`, `-`, căn trái danh sách thuộc tính, cỡ chữ 8.0 - 9.0 pt Times New Roman vừa khít các ô, không bị tràn lề, giữ nguyên 100% bố cục khổ dọc Portrait (tổng 105 trang).

## Bổ sung ngày 03/11/2026 — gộp bảng thống nhất khổ dọc các mục 2.4, 2.5, 3.5 và 4.1 trên Docs

- Nguồn: Theo yêu cầu của Huy gộp các bảng đang bị chia đôi (phần 1/2 và phần 2/2) thành 1 phần duy nhất trên tài liệu [FitLife Hub - Báo cáo giai đoạn 1](https://docs.google.com/document/d/1bPWLsONYwe0qMdXa33MbTFnOMJoFtUPo70aGj4rZJpk).
- **Mục 2.5.1 (Tầng I: Các cấp Tác nghiệp & Giao dịch hàng ngày - OLTP)**:
  - Gộp và hoàn thiện 3 bảng theo từng cấp nghiệp vụ (2.5.1.1 Cấp Hội viên, 2.5.1.2 Cấp PT & KTV, 2.5.1.3 Cấp Quầy lễ tân & Bán lẻ).
  - Cấu trúc 6 cột thống nhất: `Mã` (32 pt) | `Tên chức năng / Nghiệp vụ` (95 pt) | `Bảng dữ liệu tác động` (105 pt) | `Loại thao tác` (52 pt) | `Tần suất ước tính` (74 pt) | `Mô tả phân tích nghiệp vụ` (110 pt) -> Tổng đúng 468 pt.
  - Phục hồi đầy đủ cột `Mô tả phân tích nghiệp vụ` bị thiếu ở Bảng 4 và Bảng 5 từ file thiết kế Markdown gốc (Bảng 5 trước đó ghi nhận thiếu `phần 2/2`). Xóa bỏ hoàn toàn các nhãn `phần 1/2` và `phần 2/2`.
- **Mục 2.5.2 (Tầng II: Các cấp Quản lý & Thống kê - Báo cáo)**:
  - Gộp 2 bảng theo từng cấp (2.5.2.1 Cấp Chi nhánh và 2.5.2.2 Cấp Công ty / Ban Giám đốc).
  - Loại bỏ hoàn toàn cột `Nguồn yêu cầu Đề bài PDF` theo yêu cầu của Huy.
  - Cấu trúc 5 cột thống nhất: `Mã` (32 pt) | `Tên chức năng / Báo cáo` (105 pt) | `Bảng dữ liệu tác động` (105 pt) | `Tần suất ước tính` (80 pt) | `Mô tả nghiệp vụ báo cáo` (146 pt) -> Tổng đúng 468 pt. Xóa bỏ các nhãn `phần 1/2` và `phần 2/2`.
- **Mục 4.1 (Bảng từ điển dữ liệu / Schema Tables)**:
  - Đã gộp toàn bộ 41 thực thể (từ 82 bảng nhỏ bị chia đôi thành 41 bảng 7 cột thống nhất).
  - Cấu trúc 7 cột: `STT | Tên cột | Kiểu dữ liệu | Nullable | Khóa | Ràng buộc / Mặc định | Diễn giải ý nghĩa nghiệp vụ`.
  - Độ rộng các cột: `[24, 78, 68, 48, 30, 105, 115]` pt (tổng đúng 468 pt khớp lề in khổ dọc Letter Portrait).
  - Loại bỏ hoàn toàn dòng chú thích phụ `Bảng X — phần 1/2` và `Bảng X — phần 2/2`, chỉ giữ tiêu đề mục chính trực tiếp trên bảng theo lựa chọn của Huy.
- **Mục 2.4 (Mối quan hệ giữa các thực thể / Relationships)**:
  - Gộp `Bảng 3` từ hai phần (5 cột và 4 cột) thành 1 bảng 7 cột duy nhất với 65 quan hệ nghiệp vụ: `STT | Thực thể 1 | Động từ quan hệ | Thực thể 2 | Bản số (Card.) | Ý nghĩa nghiệp vụ thực tế | Thuộc tính quan hệ`.
  - Độ rộng các cột: `[24, 65, 52, 65, 34, 148, 80]` pt (tổng 468 pt). Xóa bỏ hai tiêu đề `phần 1/2` và `phần 2/2`.
- **Mục 3.5 (Bảng khóa ngoại liên phân hệ / Cross-Module Foreign Keys)**:
  - Gộp `Bảng 39` từ hai phần (5 cột và 5 cột) thành 1 bảng 8 cột duy nhất với 28 khóa ngoại: `STT | Bảng nguồn (Chứa FK) | Cột khóa ngoại (FK) | Kiểu dữ liệu | Bảng đích (Chứa PK) | Cột khóa chính (PK) | Phân hệ nguồn | Phân hệ đích`.
  - Độ rộng các cột: `[22, 68, 52, 42, 68, 52, 82, 82]` pt (tổng 468 pt). Xóa bỏ hai tiêu đề `phần 1/2` và `phần 2/2`.
- **Quy chuẩn định dạng & Kết quả**:
  - Toàn bộ các bảng gộp dùng cỡ chữ 7.5 pt (Arial), padding ô 2.5 pt, hàng tiêu đề in đậm nền xám nhạt (`#F5F5F5`), căn giữa các cột mã/bản số/khóa, in đậm các tên bảng và khóa.
  - Đảm bảo **100% giữ nguyên khổ dọc (Portrait)** trong toàn tài liệu, không dùng khổ ngang (Landscape), không có bảng hoặc chữ nào bị tràn lề.
  - Tổng số trang tài liệu giảm mạnh từ **147 trang xuống còn 105 trang** (tiết kiệm 42 trang phân mảnh). Đã xuất PDF và render ảnh kiểm tra trực quan các trang thực tế đạt yêu cầu.


- Theo yêu cầu Huy trong chat “Trích xuất prompt cho nhật kí AI”, đã thêm đủ 8 nội dung Codex và 5 nội dung Claude đã thống nhất vào phụ lục của [báo cáo Markdown](docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md): 7 nội dung mức quan niệm tại 1.1 và 6 nội dung mức logic tại 2.1, đều thuộc Vũ Việt Huy. Giữ nguyên khung của các thành viên khác và hai mức còn lại.
- Prompt Input dùng bản lược biên/tái dựng đã trao đổi, không khai là nguyên văn; Output tóm tắt, có nguồn chat Codex hoặc [bản lưu Claude](docs/quan-ly/nhat-ky-ai/Prompt_Claude_Cho_Tich_Hop.md). Thời gian/model/nền tảng Claude chưa có thì ghi Không xác định; không dùng ngày cung cấp nội dung làm ngày sử dụng. Hai nội dung logic đầu thuộc cùng chuỗi review ngày 29/10, không đếm thành hai lần truy cập độc lập.
- Đã đổi trạng thái bản lưu Claude sang đã tích hợp để tránh thêm lặp. Các kết quả Claude được ghi theo thông tin Huy cung cấp, chưa đọc lịch sử Claude gốc; không suy ra đã cài đặt hoặc kiểm thử SQL. Chỉ sửa phần nhật ký trong báo cáo, trạng thái bản lưu và ghi chú bàn giao này; chưa đồng bộ Google Docs, không sửa sơ đồ, không commit/push.

## Bổ sung ngày 03/11/2026 — đã nhập Docs mới với Equation native theo từng dòng

- Nguồn: Huy chọn “Nhập thành Docs mới, giữ bản cũ”. Bản kết quả của lượt chuyển Equation là [FitLife Hub - Báo cáo giai đoạn 1 - Equation](https://docs.google.com/document/d/1bPWLsONYwe0qMdXa33MbTFnOMJoFtUPo70aGj4rZJpk), tab `t.0`, trong thư mục báo cáo `1s9yFVqmbcuOKkZFO2HOmtEdj_qFhk6wU`. Bản cũ `1eEU-T0c7RXKVWsBz3dhBmd0ylzTM8A9PZPEplk7FEQM` không bị sửa. Không dùng Computer Use; dùng import/đọc/batch update của Google Drive và API Word chạy ẩn để kiểm tra file nguồn.
- Lượt nhập đầu nhận đủ Equation native nhưng Google Docs dồn các hàng trong `eqArr` thành một dòng, gây tràn lề. Đã báo Huy và được chốt “mỗi dòng một Equation native”. Đã tách tại dấu phẩy/dấu logic, giữ nguyên ký hiệu, chỉ số và thứ tự nội dung; bổ sung ba biểu thức còn ở dạng TeX trong chú thích về `NgayKetThuc`, `NULL`, `+∞`. Bản mới có 470 phần tử Equation native (260 trong thân, 210 trong bảng), 206 cấu trúc chỉ số dưới và 23 cấu trúc chỉ số trên; không có `eqArr` hay ảnh thay Equation. Số đối tượng tăng do tách dòng, không phải thêm quy tắc nghiệp vụ.
- Đã xác minh bằng cả Google Docs API và bản xuất Word: nội dung từng Equation khớp nguồn chuyển đổi; cấu trúc và nội dung đủ 5.461 ô của 137 bảng không có sai khác. Khối xanh dưới bìa được đưa lại về chiều cao tối thiểu 370 pt sau chuyển đổi; bìa vẫn một trang và tên môn một dòng. Giữ font/cỡ đã chốt và chân trang hiện có; không tự chèn số trang tự động, Huy vẫn xử lý phần này như đã chọn trước đó.
- PDF xuất cuối có 147 trang; chỉ trang vật lý 100–107 (mục 3.6) nằm ngang. Không phát hiện chữ thân/công thức tràn khung; bìa dùng khung rộng riêng. Đã cập nhật 120 số trang mục lục theo PDF này, đối chiếu đủ 120 đích liên kết và số trang; đọc lại API không có lỗi. So sánh ảnh trước/sau cập nhật mục lục: chỉ các trang 4–7 thay đổi, các trang còn lại giống nhau ở độ phân giải kiểm tra. Mục lục vẫn là liên kết/số trang cập nhật thủ công theo lựa chọn của Huy.
- Bản nhập thử lỗi nhiều dòng `1b8efuC2iyMQhxw9dyFJXp1fV6GiGmtm0emPtWoKiRQ8` được đổi tên thành `NHÁP KIỂM TRA - FitLife Hub - Equation nhiều dòng (không dùng)`; không dùng bản này làm kết quả. File nhập cuối là `../_artifacts/fitlife-native-equations-2026-11-03/FitLife_Hub_GD1_Equation_Theo_Dong_v2.docx`; bản Word 362 Equation và trạng thái chờ chọn ở ghi chú bên dưới là lịch sử. Kết quả đối chiếu nằm trong `native-docs-audit.json`, `docs-rows-final-qa.json` và thư mục ảnh cùng nơi.
- Không sửa báo cáo Markdown, sơ đồ/SQL hoặc các thay đổi có sẵn; không commit/push. Khi tiếp tục chỉnh báo cáo, phân biệt Docs kết quả mới với bản cũ giữ lại và bản nháp nhập thử; không mặc định ba bản có cùng nội dung hoặc bố cục.

## Bổ sung ngày 03/11/2026 — đã chuyển Equation trong bản Word, đang chờ chọn nhập Docs mới

- Nguồn: Huy yêu cầu tìm cách không dùng Computer Use. Đã xuất chính Docs đang làm (`1eEU-T0c7RXKVWsBz3dhBmd0ylzTM8A9PZPEplk7FEQM`) sang Word và chuyển công thức bằng OOXML/OMML. Không thao tác chuột/bàn phím; dùng API Word chạy ẩn để đọc và xuất PDF kiểm tra. **Docs gốc chưa bị thay đổi trong bước này.**
- Bản Word để Huy xem: `../_artifacts/fitlife-native-equations-2026-11-03/FitLife_Hub_Bao_Cao_GD1_Equation_Hoan_Chinh.docx`. Word xác nhận 362 đối tượng Equation thật, gồm 206 cấu trúc chỉ số dưới và 23 cấu trúc chỉ số trên; không thay bằng ảnh. Chuyển đủ 31 khối công thức và các biểu thức trong 135 đoạn/ô nguồn, không còn công thức nguồn chưa khớp. Sáu đoạn đã rút ngắn trong Docs được giữ nguyên câu chữ hiện tại; chỉ ánh xạ các biểu thức tương ứng từ Markdown.
- Tên bảng/thuộc tính trong Equation dùng Times New Roman với cỡ tương ứng đoạn hiện tại; thân bài cỡ 13, giữ cỡ riêng của bảng/mục lục. Đã xử lý dấu gạch dưới escaped trong LaTeX, xuống dòng biểu thức dài và chuyển dấu kết câu xuống cuối khối công thức. Giữ các phần công thức liên tiếp cùng nhau khi phân trang. Đây là chuyển cách trình bày công thức, không sửa thiết kế/nghiệp vụ.
- Bản xuất Word cuối có 144 trang. Đã cập nhật, đối chiếu lại đủ 120 số trang mục lục và đích liên kết; không đổi cách đánh số đã chốt (bìa không đánh số). So sánh ảnh kết xuất trước/sau cập nhật mục lục: chỉ bốn trang mục lục 4–7 thay đổi; các trang khác giống từng pixel ở độ phân giải kiểm tra. Cấu trúc toàn bộ bảng được giữ nguyên. Các phần ZIP ngoài `word/document.xml` giống từng byte bản xuất gốc, gồm hình, styles và đầu/chân trang.
- Đã sửa sai khác chuyển đổi bìa sang Word: Word cộng thêm 72 pt padding vào chiều cao tối thiểu khối xanh, khiến bìa tràn hai trang; đã bù lại để giữ khối xanh khoảng 370 pt như PDF Docs gốc và bìa còn một trang. Tiêu đề môn giữ cỡ 32/đậm, đổi font trực tiếp về Times New Roman theo lựa chọn một font đã chốt. Bộ kiểm tra title của skill xóa nhầm hai đường viền đầu/chân trang theo mẫu; đã giữ lại nguyên phần đầu/chân trang vì Huy yêu cầu thanh xanh. Không có đường viền Title dư trong thân tài liệu.
- **Chưa xác nhận Equation native trong Google Docs.** Đã hỏi Huy chọn nhập Word thành Docs mới (giữ bản cũ) hay chỉ nhận Word, vì trước đó Huy muốn giữ tài liệu hiện tại và công cụ hiện chưa chèn được Equation vào Docs cũ. Không tự nhập hoặc thay tài liệu khi chưa có lựa chọn. Nếu nhập, cần kiểm tra lại loại phần tử Equation, khả năng chỉnh sửa, bảng và PDF sau chuyển đổi; kết quả Word không chứng minh kết quả Docs. Không tự dùng lại Computer Use.
- Không sửa báo cáo Markdown, sơ đồ/SQL hay các thay đổi có sẵn; không commit/push. Script chuyển đổi, PDF/ảnh kiểm tra và `final-audit.json` nằm cùng thư mục artifact ở trên. Các ghi chú cũ nói bắt buộc dùng UI là giới hạn của hướng sửa trực tiếp Docs; hướng file này đã tạo Equation Word thật nhưng chưa hoàn tất bước Docs.

## Bổ sung ngày 03/11/2026 — đã sửa cỡ chữ nội dung; Equation chuẩn còn chờ thao tác giao diện

- Nguồn: Huy chỉ ra tên bảng/thuộc tính và công thức còn nhỏ hơn chữ xung quanh. Sau khi được hỏi, Huy chọn Times New Roman 13 cho phần nội dung, giữ cỡ riêng của bảng biểu/mục lục và chuyển công thức sang trình soạn thảo Equation chuẩn của Docs có chỉ số dưới/trên.
- Đã hoàn tất phần cỡ chữ trên cùng Docs: sửa các đoạn nội dung và các đoạn chữ nhỏ trong tiêu đề ở thân báo cáo, giữ định dạng đậm/nghiêng và các cỡ tiêu đề lớn hơn. Rà soát 2.008 đoạn chữ (text run), không còn cỡ nhỏ hơn 13 trong phần thân được kiểm tra; không sửa cỡ chữ bảng, mục lục, bìa hay chân trang. Tên bảng và thuộc tính trong câu cũng đã về cỡ 13.
- **Chưa hoàn tất chuyển sang Equation chuẩn.** Khi chuẩn bị thao tác trình duyệt, người dùng dừng Computer Use bằng phím Esc. Đã ngừng mọi thao tác UI trong lượt này; chỉ hoàn tất phần cỡ chữ độc lập qua công cụ Google Docs. Các biểu thức vẫn là chữ hiện có, chưa biến thành Equation; không thay bằng ảnh hoặc tự chuyển sang phương án ký hiệu Unicode thay thế lựa chọn đã chốt. Khi tiếp tục cần dùng giao diện Docs để tạo Equation thật và kiểm tra chỉ số dưới/trên.
- Đã cập nhật 120 số trang mục lục theo phần cỡ chữ mới. Bản xuất cuối của bước này có 146 trang; đối chiếu lại số trang của đủ 120 tiêu đề đạt. Đây là trạng thái sau sửa font, chưa phải bản hoàn tất phần Equation; chuyển Equation có thể làm thay đổi số trang tiếp.
- Báo cáo Markdown không thay đổi, không sửa sơ đồ/SQL, không commit/push. Danh sách các đoạn công thức để tiếp tục, ảnh kiểm tra và kết quả rà soát nằm ngoài repo tại `../_artifacts/fitlife-math-format-2026-11-03/`.

## Bổ sung ngày 02/11/2026 — sửa độ thụt khối nội dung, chân trang và bảng phân công theo mẫu

- Nguồn: Huy phản hồi khối nội dung chưa thụt vào đủ, nhãn chân trang sát thanh xanh và bảng phân công chưa giống ảnh/mẫu. Đã kiểm tra cấu trúc trang, bảng và các hình/chữ định vị riêng của `report_template2.docx` trên Drive; đối chiếu bảng phân công trong ảnh và `Report _Template.docx`.
- Đã tăng độ thụt phần sau bìa: bảng dọc rộng khoảng 482,55 pt, bắt đầu tại khoảng 66,85 pt từ mép trái; đoạn văn thông thường bắt đầu khoảng 72 pt. Giữ thụt cấp tương đối của các tiêu đề/mục lục. Các bảng ngang của riêng 3.6 được thu tương ứng theo khung mới, vẫn giữ B–F thành năm bảng riêng. Không sửa bố cục bìa.
- Chân trang dựng thành hai đoạn riêng: thanh xanh 5,8 pt và nhãn `FITLIFE HUB - ADB.24C03.04` ở bên dưới, không còn dùng đường viền sát ngay trên dòng chữ. Đối chiếu bản xuất: nhãn bắt đầu khoảng x=71 pt, y=703 pt; thanh xanh nằm phía trên và không đè chữ. Việc Huy tự chèn số trang tự động sau vẫn giữ như đã chốt ở lượt trước.
- Đã dựng bảng phân công giai đoạn 1 với hàng tiêu đề gộp và đúng bốn cột: `Công việc thực hiện`, `Người thực hiện`, `Mức độ hoàn thành`, `Đánh giá của nhóm`. `Công việc thực hiện` lấy nguyên văn từ `Nhiệm vụ phân công cụ thể`; bỏ STT và `Kết quả / Sản phẩm bàn giao` theo yêu cầu. Giữ nguyên nhiệm vụ, bốn thành viên, 100% và đánh giá hiện có; đã kiểm tra từng ô sau ghép. Bảng trắng, viền đen, Times New Roman 13, căn và khoảng cách theo mẫu; thông tin nhóm cũng đồng bộ cách trình bày với mẫu.
- Khi được hỏi về hai giai đoạn còn lại, Huy chọn “Bỏ hai bảng giai đoạn 2 và 3 vì đây là báo cáo giai đoạn 1”. Đã xóa các bảng này khỏi phần đầu Docs, không xóa các tiêu đề chương/nội dung khác tương ứng ở thân báo cáo. Phần đầu hiện chỉ còn bảng thông tin nhóm 8×3 và bảng phân công 6×4 (gồm hàng tiêu đề gộp).
- Đã dựng lại độ dài dấu dẫn mục lục theo khung hẹp hơn, giữ đủ 120 liên kết, xử lý dòng dài để số trang không đứng riêng và cập nhật số trang theo bản xuất cuối. Bản kiểm tra cuối có 144 trang; chỉ trang vật lý 98–105 (mục 3.6) nằm ngang. 120 số trang/đích liên kết và 806 ô ma trận CRUD đều kiểm tra đạt, không có sai khác dữ liệu ma trận.
- Chỉ sửa Docs và bổ sung HANDOFF trong repo; báo cáo Markdown, sơ đồ và các thay đổi có sẵn không bị sửa, không commit/push. Dữ liệu trước khi bỏ cột/bảng và kết quả kiểm tra lưu ngoài repo tại `../_artifacts/fitlife-format-review-2026-11-02/` và `../_artifacts/fitlife-format-fix-2026-11-02/`. Các thông số 140 trang, căn giữa tiêu đề thông tin nhóm và bảng phân công còn chia cột ở các ghi chú cũ là lịch sử, đã được lượt này thay thế.

## Bổ sung ngày 02/11/2026 — định dạng Docs và bảng thông tin nhóm theo các lựa chọn đã chốt

- Nguồn: Huy yêu cầu đối chiếu các mẫu báo cáo trong Drive và hỏi trước mọi lựa chọn định dạng. Đã áp dụng các phương án Huy chốt trên cùng Google Tài liệu báo cáo: Times New Roman cho chữ chỉnh sửa được, gồm tên bảng/thuộc tính; giữ cỡ chữ và đậm/nghiêng hiện tại; căn đều đoạn văn, giữ lề trái/phải bằng nhau và cách căn tiêu đề/bảng ngoài phạm vi sửa.
- Chân trang từ sau bìa có thanh xanh và nhãn chính xác `FITLIFE HUB - ADB.24C03.04`. Chưa chèn trường số trang tự động: công cụ điều khiển trình duyệt dừng do không xác minh được URL; sau khi được báo giới hạn này, Huy chọn tự chèn số trang sau và yêu cầu hoàn tất các phần còn lại. Không thay bằng số trang gõ tay.
- Huy đính chính rằng B–F của 3.6 vẫn là năm ma trận riêng, mỗi ma trận chỉ có một bảng liền, không phải gộp hết thành một ma trận. Đã ghép các cột theo từng nhóm: B 22×9, C 11×10, D 17×15, E 23×9, F 6×6; giữ A. Đối chiếu 806 ô sau ghép, không có sai khác; bỏ các bảng phụ trùng và 13 chú thích chia phần. Chỉ mục 3.6 nằm ngang; chương 4 trở lại trang dọc. Sau xác nhận tiếp của Huy, đã dọn 30 đoạn trống dư và giữ tiêu đề B–F đi cùng đầu bảng.
- Phần sau bìa theo phương án Huy chốt từ `Report _Template`: tiêu đề `BẢNG THÔNG TIN CHI TIẾT NHÓM` căn giữa; bảng 8 hàng/3 cột gồm mã nhóm `ADB.24C03.04`, tên `FitLife Hub`, số lượng 4 và danh sách MSSV–Họ tên–Email. Ô giá trị ba hàng đầu gộp hai cột. Giữ chỗ điền email, đưa thông tin học phần xuống dưới, không đổi nội dung các bảng phân công.
- Bản PDF kiểm tra cuối có 140 trang, riêng trang vật lý 94–101 nằm ngang; không còn trang chỉ chứa đầu/chân trang. Đã cập nhật và đối chiếu đủ 120 số trang mục lục liên kết, không có số trang sai hoặc đích liên kết mất. Mục lục này vẫn phải cập nhật thủ công khi chỉnh nội dung/bố cục tiếp.
- Không sửa báo cáo Markdown hay sơ đồ, không commit/push. Bản sao dữ liệu ma trận trước ghép và kết quả kiểm tra nằm ngoài repo tại `../_artifacts/fitlife-format-review-2026-11-02/`. Các bản ghi lịch sử bên dưới về 146 trang và cách chia toàn bộ bảng rộng đã được lựa chọn mới ở lượt này thay thế trong phạm vi tương ứng.

## Bổ sung ngày 02/11/2026 — đưa nội dung báo cáo lên Google Tài liệu đến hết mục 4.1

- Nguồn: Huy yêu cầu chép nội dung báo cáo Markdown từ đầu đến hết mục 4.1 và đối chiếu lại cấu trúc/mục lục trên Docs. Đã cập nhật cùng [Google Tài liệu báo cáo](https://docs.google.com/document/d/1eEU-T0c7RXKVWsBz3dhBmd0ylzTM8A9PZPEplk7FEQM/edit), gồm mục 4.1.5; từ 4.2 trở đi chỉ đồng bộ nhãn tiêu đề theo nguồn, chưa điền nội dung.
- Theo lựa chọn của Huy, giữ trang dọc, chia bảng rộng thành các phần có cột nhận diện lặp lại; công thức chuyển sang ký hiệu toán dạng chữ có thể sửa trực tiếp. Giữ nguyên bìa giai đoạn 1 bằng chữ và bảng chỉnh sửa được.
- Mục lục gồm 120 liên kết đến tiêu đề trong tài liệu, số trang đối chiếu với bản PDF xuất cuối gồm 146 trang. Đây là mục lục liên kết cập nhật thủ công đã được Huy chọn; khi sửa nội dung/bố cục tiếp cần cập nhật lại số trang.
- Đã đối chiếu nội dung đoạn và 5.707 ô của 150 bảng sau khi chia 90 bảng nguồn, không phát hiện sai khác với nội dung chuyển đổi. Kiểm tra đủ 120 đích liên kết, số trang cuối và bìa giữ nguyên. Đây là kiểm tra tài liệu, không phải kiểm thử cài đặt hay SQL.
- Báo cáo Markdown không thay đổi trong tác vụ; SHA-256 nguồn lúc chép và lúc kiểm tra cuối đều là `8b56ff882fe0a2b43e5771b1bc6dd7a3be825421e2c8a7541980903ab5d9e025`. Không sửa sơ đồ, không commit/push; giữ các thay đổi có sẵn trong working tree.

## Bổ sung ngày 02/11/2026 — Giãn khoảng cách thực thể và đường nối vừa phải (Spaced Layout)

- Nguồn: Theo yêu cầu của Huy “hiện tại ERD nó đang hơi bị gần nhau giữa các thực thể nên nhìn hơi rối mắt, giúp tui chỉnh lại các thực thể, relationship, text sao cho thoáng hơn 1 chút (ko quá rộng làm cho cái ERD nó quá to nhé)”.
- Giải pháp: Áp dụng phép co giãn tuyến tính từng đoạn (piecewise-linear monotonic mapping) độc lập trên trục X và trục Y:
  1. **Kích thước thực thể**: Giữ nguyên 100% kích thước ($W, H$), kiểu dáng, màu sắc, font chữ và cổng nối (`exitX/Y`, `entryX/Y`) của toàn bộ 37 thực thể.
  2. **Độ giãn vừa phải**:
     - Chiều rộng: Chỉ tăng nhẹ +11.3% (tổng chiều ngang từ 2958px lên 3293px, +335px), tập trung mở rộng các khe hở hẹp (khe giữa `HOA_HONG_BUOI_TAP` và `CHI_SO_THE_HINH` từ 75px lên 130px; khe giữa `LICH_HEN_SPA` và `HOA_HONG_BUOI_TAP` từ 97px lên 142px; các cột khác đều đạt khoảng cách $\ge 130$px).
     - Chiều dọc: Chỉ tăng nhẹ +9.5% (tổng chiều dọc từ 1410px lên 1545px, +135px), nhân đôi hành lang giao thông giữa Tầng 1 và Tầng 2 từ 57px lên 127px, giúp các tuyến ngang liên phân hệ (`Tiếp nhận`, `Vào cổng`, `Đặt lịch`, `Được ghi nhận`, v.v.) có làn chạy riêng, không bị chen chúc hay chạm mép bảng.
  3. **Đường nối & nhãn**: Toàn bộ điểm uốn (waypoints) trên 38 đường quan hệ và nhãn được biến đổi đồng bộ theo hàm ánh xạ, đảm bảo không có đường nào bị cắt ngang thực thể mới (kiểm tra 0 invalid intersection), duy trì tính trực giao và bố cục gốc.
- Đã cập nhật trực tiếp lên Google Drive (`1RoeTcTCn0ANc9vLGgnw2NCEdesqBzvZm` trong `ERD_and_RDM`) và đồng bộ về file repo [erd_fitlife_hub.drawio](thiet-ke/erd/erd_fitlife_hub.drawio).

## Bổ sung ngày 02/11/2026 — Sửa định tuyến và phân tách nhãn quan hệ trên ERD Drive

- Sau khi kiểm tra phản hồi của Huy về các đường nối và nhãn bị đè/cắt vào thực thể trên ERD:
  1. Đường quan hệ "Tiếp nhận" (`NHAN_SU` -> `HOI_VIEN`): Khắc phục lỗi thiếu thuộc tính `as="points"` làm Draw.io tự động kẻ xuyên qua thực thể `HOA_HONG_BUOI_TAP`. Đã định tuyến chính xác chạy ngang ở $Y = 375$ (cách đỉnh `HOA_HONG_BUOI_TAP` 50px), rẽ đứng tại $X = 2410$ và vào `HOI_VIEN` tại $Y = 470$. Nhãn "Tiếp nhận" đặt tại $X \approx 2329, Y = 375$ ngoài thực thể, thoáng đãng.
  2. Phân tách rõ nhãn "Vào ca" và "Được ghi nhận":
     - "Vào ca" (`CA_DAY` -> `LICH_HEN_SPA`): đường thẳng đứng tại $X = 1576.5$, nhãn đặt tại $Y = 320.6$ ngay giữa hai thực thể.
     - "Được ghi nhận" (`HLV` -> `HOA_HONG_BUOI_TAP`): định tuyến qua khe hở giữa `LICH_HEN_SPA` và `HOA_HONG_BUOI_TAP` tại $X = 1730$, nhãn đặt tại $X = 1730, Y = 424.4$ trước khi nối vào `HOA_HONG_BUOI_TAP`. Hai nhãn cách nhau hơn 150px theo phương ngang và khác biệt cao độ.
  3. Nhãn "Có chuyên môn": Đã thu gọn kích thước, bỏ hiển thị `ChungChi, NgayCap` theo yêu cầu, canh chỉnh lệch nhẹ sang $X \approx 1465$ trong khoảng trống giữa HLV và Hóa đơn, hoàn toàn tách biệt khỏi nhãn "Thanh toán cho" ($X = 1550$).
  4. Đã cập nhật trực tiếp file trên Google Drive (ID: `1RoeTcTCn0ANc9vLGgnw2NCEdesqBzvZm`, folder `ERD_and_RDM`) và đồng bộ chính xác về file repo [erd_fitlife_hub.drawio](thiet-ke/erd/erd_fitlife_hub.drawio).

## Bổ sung ngày 02/11/2026 — đã rollback lần chỉnh bố cục ERD

- Theo yêu cầu “rollback lại đi” của Huy, đã hoàn tác toàn bộ lần giãn bố cục/định tuyến/màu và sửa nhãn vừa thực hiện ngày 02/11. ERD trên Drive ID `1RoeTcTCn0ANc9vLGgnw2NCEdesqBzvZm` được khôi phục đúng bản tải trước chỉnh (`erd_before.drawio`, bản sửa lúc `2026-11-02T12:25:01.483Z`), giữ cả các thay đổi của Huy có trước lượt chỉnh đó; không lùi về bản ngày 01/11.
- Drive xác nhận rollback lúc `2026-11-02T12:37:32.759Z`. Đã tải lại so sánh từng byte với bản trước chỉnh: 106462 byte, SHA-256 `4f30d8ffea4910de04dcf17f3af1aa759d33ed16325b83ca007a0476eae75f93`, 65 quan hệ. Bản bố cục 113336 byte, ảnh và metrics ở `../diagram-layout-2026-11-02/` là bản đã hủy, không dùng làm nguồn chính thức. Báo cáo/RDM và bản trong `thiet-ke/` không thay đổi; không commit/push.

## Cập nhật v1.7 ngày 01/11/2026 — hoàn thiện mục 3.6 theo phạm vi chức năng hiện tại

- Nguồn: sau khi nhận review tính hợp lý/đầy đủ của mục 3.6, Huy yêu cầu “giúp tui sửa đi”. Đã sửa báo cáo trực tiếp và đồng bộ cột bảng tác động của mục 2.5; không sửa đặc tả, Tham_Khao, sơ đồ, SQL hay phần thực nghiệm.
- Theo yêu cầu tiếp theo của Huy, đã rút G thành “Ghi chú đọc ma trận” với bốn ý: thao tác theo nhánh, cập nhật trạng thái/ghi hoa hồng, sử dụng voucher/Loyalty và giới hạn độ phủ. Bỏ diễn giải lặp quy tắc nghiệp vụ, dẫn chiếu mục 2.1/3.4; giữ nguyên toàn bộ ma trận và phần còn lại của báo cáo ở lượt rút gọn này.
- Mục 3.6 có bảng A đủ 8 KB + 21 CN, bốn ma trận B–E theo phân hệ dữ liệu với 39 tên bảng nghiệp vụ xuất hiện đúng một lần trong các tiêu đề cột, bảng F cho hai bảng tổng hợp vật lý và bảng nguồn, cùng ghi chú G về điều kiện/giới hạn. Các ma trận được đọc hợp theo mã chức năng; KB1–KB8 ánh xạ KB01–KB08 của 2.5.
- Đã bổ sung các chức năng thiếu và bảng đọc/ghi có căn cứ: chuyên môn/ca dạy của KB2; `CHI_TIET_BUOI_TAP R/C/U` trong KB6; đánh giá ở CN09; sản phẩm/danh mục/chi nhánh cho các luồng bán hàng, báo cáo và kho; `PHIEU_KHO C`, `CHI_TIET_PHIEU_KHO C` trong CN17; tài khoản Loyalty hạng Silver/0 điểm ở CN01. Cột R/W của 2.5 khớp hợp CRUD của 3.6 cho cả 29 mã; giữ nguyên nguồn yêu cầu đề bài, tần suất và các mô tả ngoài phạm vi sửa.
- Đã ghi rõ các nhánh: gia hạn đọc đăng ký cũ/tạo mới, không ghi đè; chỉ hóa đơn có hội viên mới ghi Loyalty/chi tiêu; nhánh Spa/bán lẻ không tạo đăng ký; online không cần nhân viên lập; thanh toán đọc voucher chứ không cập nhật cột trạng thái không tồn tại; chỉ KB6 ghi hoa hồng, KB4/CN09 tổng hợp bằng đọc. Tách danh sách từng hội viên của CN04 khỏi số lượt tổng hợp giờ; KB5 hiện tại đọc nguồn. Job 01:00 đọc chi nhánh để có dòng 0/đủ 24 giờ, chạy lại thay nguyên kỳ.
- Đã làm rõ tần suất KB3 là tải thanh toán bao gồm các nhánh CN02/CN03/CN11, 0,07 HĐ/s là cao điểm, không cộng chồng các nhóm ad-hoc/giả định mở ứng dụng. Giữ mục tiêu phản hồi hiện có, tách điều chuyển <2s và tổng hợp hoa hồng <5s theo dòng phi chuẩn hóa; chưa có kết quả đo thực nghiệm.
- Giới hạn ghi rõ trong báo cáo: 38/39 bảng có truy cập trực tiếp trong 29 mã; `DICH_VU_CHI_NHANH` chưa có tác vụ trực tiếp tương ứng. Khởi tạo dòng tồn cho cặp chi nhánh–sản phẩm mới và quản trị danh mục/hồ sơ ban đầu chưa có đặc tả tác vụ riêng; không tự gán CRUD hoặc tuyên bố toàn bộ đường ghi CSDL đã đầy đủ. CN17 hiện thể hiện cập nhật các dòng tồn đã có.
- Kiểm tra đạt: 29 mã duy nhất ở A, đủ 39 tiêu đề bảng nghiệp vụ trong B–E, cả 29 mã và quyền đọc/ghi khớp mục 2.5; KB3 bằng hợp thao tác ba nhánh thanh toán. Đối chiếu các ô trọng yếu/điều kiện trên, toàn bộ bảng Markdown đúng số cột, UTF-8/code fence hợp lệ, `git diff --check` đạt; ngoài mục 2.5/3.6 báo cáo giữ nguyên, gồm lược đồ/RB/từ điển/chương 5/phụ lục AI. Chỉ sửa báo cáo và HANDOFF trong repo, không commit/push. Bản trước sửa và kết quả kiểm tra lưu ngoài repo tại `../crud-review-2026-11-01/`.

## Bổ sung ngày 01/11/2026 — đã sửa ERD Drive theo yêu cầu Huy

- Nguồn: sau khi nhận kết quả review ERD/RDM, Huy yêu cầu “giúp tui sửa đi”; đã sửa ERD chính thức và cập nhật cùng file Drive ID `1RoeTcTCn0ANc9vLGgnw2NCEdesqBzvZm`.
- ERD có 37 thực thể/65 quan hệ, hai bảng nối chuyên môn biểu diễn bằng N–N. Đã thêm hoa hồng và ba liên kết, nối lại đích phiếu kho–chi nhánh, buộc InBody thuộc đúng một buổi, thêm thời điểm hủy Spa, thuộc tính chứng chỉ/ngày cấp trên quan hệ chuyên môn HLV, gạch chân khóa `(MaHV, Nam, Thang)` và thống nhất chú giải suy diễn. Hai quan hệ chuyên môn cho phép hồ sơ/danh mục chưa được phân công; đổi nhãn HLV–InBody cho đúng vai trò phụ trách buổi.
- Giữ ERD quan niệm theo 65 quan hệ mục 2.4; chú thích hai liên kết lưu dư chi nhánh–check-in và chi nhánh hiện tại–nhân sự nằm ở RDM. Không sửa báo cáo hay thêm chính sách/bảng/cột mới. Đã đặt thực thể hoa hồng vào khoảng trống, chỉnh đường nối tránh xuyên qua nó và render kiểm tra lại.
- Xác minh đạt: đủ 65 cặp quan hệ kể cả quan hệ lặp theo vai trò, không còn đầu cạnh rời, các thuộc tính quan niệm khớp từ điển. Đã tải lại bản Drive và so sánh từng byte: 107126 byte, SHA-256 `ccf1f70d76815623cefc8a2da6b790f512d42815825993e49cbf444dd85ada21`, thời gian lưu `2026-11-01T14:43:42.063Z`. Báo cáo giữ nguyên; RDM và sơ đồ local `thiet-ke/` không thay đổi ở lượt sửa ERD. Không commit/push, không chạy SQL.
- Bản sao trước/sau, ảnh render và chi tiết kiểm tra nằm trong [kết quả kiểm tra ERD/RDM](../diagram-review-2026-11-01/KET_QUA_KIEM_TRA_ERD_RDM.md). Mục review ngay dưới đây là lịch sử trước khi sửa ERD, không phải danh sách lỗi còn mở hiện tại.

## Bổ sung ngày 01/11/2026 — kiểm tra sơ đồ Drive và định dạng RDM (trước khi sửa ERD)

- Nguồn: Huy yêu cầu kiểm tra ERD/RDM trong Drive folder `ERD_and_RDM` theo báo cáo hiện tại, đồng thời bỏ đường nối FK của RDM và trình bày giống `D:/Huy/hk7/HQT_CSDL/project/3_BC1_RM.drawio`.
- Đã đọc đúng hai sơ đồ Drive. RDM thực tế có 39 bảng/223 cột/69 FK, tiêu đề 37 quan hệ đã cũ; bổ sung `LICH_HEN_SPA.ThoiDiemHuy` theo báo cáo. Bản RDM đã cập nhật trực tiếp lên cùng file Drive ID `1QcKwxSRSurePHQR3NYgr9sAsTkZdJX8q`: 39 bảng/224 cột, PK gạch chân, NULL đánh dấu `?`, đủ 69 FK ghi dưới từng bảng, không có đường nối. Không thêm hai bảng tổng hợp vật lý vào sơ đồ nghiệp vụ.
- Đã render và kiểm tra hình thức, đối chiếu tên/thứ tự cột/PK/NULL/FK với 3.1 và 4.1; tải lại Drive xác nhận trùng từng byte, SHA-256 `e6eca3080e76381f8cc1019ead9fa6ba389059fce22c7595778a439e102bbcff`. Đây là kiểm tra tài liệu/sơ đồ, chưa phải kiểm thử SQL.
- ERD chỉ được review, chưa sửa: thiếu thực thể hoa hồng và ba liên kết; cạnh phiếu kho–chi nhánh bị rời đích; InBody đang cho phép không gắn buổi; thiếu thời điểm hủy Spa; quan hệ chuyên môn HLV thiếu chứng chỉ/ngày cấp và đang bắt buộc tối thiểu một chuyên môn; khóa chi tiêu tháng chưa rõ. Mục 2.4 cũng chưa liệt kê trực tiếp hai FK lưu dư chi nhánh–check-in và chi nhánh hiện tại–nhân sự; cần làm rõ cách lược bớt liên kết suy ra ở mức quan niệm. Không tự coi các đề nghị review là quyết định mới đã chốt.
- Chi tiết và bản sao trước/sau nằm tại [kết quả kiểm tra](../diagram-review-2026-11-01/KET_QUA_KIEM_TRA_ERD_RDM.md). Không sửa báo cáo, ERD Drive hoặc bản sơ đồ trong `thiet-ke/`, không commit/push; giữ các thay đổi có sẵn trong working tree.

## Bổ sung ngày 01/11/2026 — bảng phân công Giai đoạn 1

- Nguồn: Huy yêu cầu điền bảng phân công Giai đoạn 1 trong báo cáo Markdown, không đưa lên Drive; Huy xác nhận cả bốn thành viên hoàn thành 100%, phần đánh giá để nhóm bổ sung.
- Đã điền họ tên, nhiệm vụ và sản phẩm thiết kế theo phân hệ; thể hiện mỗi người tham gia phân tích yêu cầu, thiết kế quan niệm và logic, kèm phần phối hợp và tổng hợp theo kế hoạch. Dùng “đánh giá dạng chuẩn” thay cho yêu cầu mặc định mọi bảng phải đạt BCNF.
- Chỉ cập nhật bảng Giai đoạn 1 và ghi chú của bảng; giữ nguyên các bảng Giai đoạn 2/3. Mức 100% là xác nhận của Huy cho Giai đoạn 1, không suy ra đã cài đặt hoặc kiểm thử SQL, hoàn thành thực nghiệm hay hoàn thành ứng dụng. Các ô nhận xét vẫn là `[Nhóm bổ sung]`.

## Cập nhật v1.6 ngày 01/11/2026 — sửa các mâu thuẫn còn lại theo phê duyệt

- Nguồn: sau khi nhận danh sách rà soát và toàn bộ đề xuất xử lý, Huy yêu cầu “giúp tui sửa hết đi”. Các lựa chọn dưới đây đã được Huy duyệt ở mức tài liệu; không phải giả định còn OPEN hoặc kết quả đã triển khai SQL.
- RB-REL-06 gom lượng bán theo sản phẩm/chi nhánh, kiểm tra tồn trước giao dịch, khóa và trừ đúng một lần trong transaction. RB-REL-07 buộc đúng chủ tài khoản/ưu đãi đang khả dụng và đủ điểm trước giao dịch bằng phép và; trừ điểm/ghi lịch sử/tạo voucher nguyên tử, không xét lịch sử bằng số dư sau khi trừ.
- Quy ước ngày nghiệp vụ UTC+7 được ghi ở phần B; thời điểm vẫn lưu UTC. Voucher dùng được đến hết ngày hạn, hóa đơn không trước lúc đổi; hạn cấp tính từ ngày đổi Việt Nam. Công thức voucher, công tác lập hóa đơn/phiếu kho và thuộc tính suy diễn đã bỏ CAST trực tiếp ngày UTC. NgayVN chỉ là ký hiệu chuyển đổi trong báo cáo, chưa phải hàm SQL cài sẵn.
- Chứng chỉ HLV và ngày cấp thành NOT NULL, chứng chỉ không rỗng; thủ tục nhập kiểm tra ngày cấp không sau ngày nhập theo UTC+7. PT có thể tạo hồ sơ trước, chỉ thêm chuyên môn khi đủ thông tin. BR-INB02 chỉ cho PT phụ trách nhập/cập nhật InBody; tách quyền KTV, không mở vai trò nhân viên y tế. Quan hệ nhân viên–hóa đơn đã phản ánh online không có nhân viên lập.
- Doanh thu theo dòng dùng giá trị thuần sau phân bổ GiamGia theo tỷ trọng SoLuong*DonGia, thứ tự MaCTHD, làm tròn lũy kế: tổng giảm dòng bằng GiamGia, tổng thực thu dòng bằng ThanhTien; T=0 thì D=0 và mọi dòng bằng 0. Là kết quả View/truy vấn, không thêm cột lưu. Xếp hạng doanh thu gói và phân xử đồng lượng bán dùng thuần; hoa hồng vẫn dùng đơn giá trước voucher. BR-REP03/04 và danh mục chức năng/từ điển/thuộc tính suy diễn đã đồng bộ.
- Ma trận KB2 đọc thêm GOI_DICH_VU/lịch sử công tác; KB6 đọc/tạo/cập nhật InBody và đọc/cập nhật đăng ký; KB4 cập nhật NHAN_SU.MaCN_HienTai. Danh mục KB01/KB02/CN03 đã bổ sung các bảng nguồn/ghi có căn cứ. Chưa coi đây là chứng minh đầy đủ mọi chức năng của hệ thống.
- Điểm trung bình tháng và KPI 90 ngày là hai chỉ số riêng, cùng dựa trên NgayTap; KPI tại d dùng d−89 đến d, không có đánh giá trả NULL, không gán 0. Chưa thiết kế công thức thưởng tiền. FD (ChieuCao,CanNang)->BMI được bổ sung; BMI do thủ tục tính từ chính lần đo, làm tròn 2 chữ số, không nhập độc lập; kết luận không đạt 3NF/BCNF giữ nguyên.
- Phạm vi thu gọn: quản lý tiện ích, thiết bị theo chi nhánh, khung ca/lịch PT–Spa; không lưu thiết bị theo từng phòng hoặc phân ca trực toàn bộ nhân viên. Nhân sự Ban Giám đốc gắn một chi nhánh trụ sở trong 12 cơ sở và có lịch sử công tác tương ứng; quyền toàn chuỗi theo chức vụ. Không thêm bảng/cột cho những quyết định này.
- Bổ sung RB-ATT-16 cho mẫu loại gói, miền thời hạn 1/3/6/12 và số buổi PT 12/24/36, cột không áp dụng NULL; CHECK có IS NOT NULL để không lọt UNKNOWN. Vé Spa bắt buộc một dòng và SoLuong=1 qua RB-REL-11/thủ tục đối chiếu loại gói. Danh mục hiện 67 mã (21 DOM, 14 ATT, 15 TUP, 17 REL), 28 đặc tả trọng yếu; giữ 39 bảng nghiệp vụ + 2 phụ trợ và 28 FK liên phân hệ. Mục 4.2 có 19 thuộc tính/kết quả suy diễn.
- Chỉ sửa báo cáo và HANDOFF; không sửa đặc tả/Tham_Khao/sơ đồ, không chạy SQL hoặc lịch tác vụ, không commit/push phiên này. Các khung thực nghiệm/website/AI vẫn là phần chưa hoàn thiện, không tự ghi tiến độ hoặc kết quả giả.
- Kiểm tra v1.6 đạt: 39 lược đồ nghiệp vụ khớp thứ tự cột với từ điển, 41 mục từ điển tổng cộng; 67 mã RB duy nhất, 28 đặc tả trọng yếu; số cột/STT bảng, mục lục, UTF-8 và code fence/khối công thức hợp lệ. Đối chiếu các trường bắt buộc, ô CRUD đã sửa và việc bỏ mô tả cũ; phụ lục AI giữ nguyên. Các ví dụ phân bổ bằng số hữu tỉ gồm tiền hàng 0, giảm 0/toàn bộ, tỷ trọng có phần lẻ đều cho tổng đúng và giá trị dòng không âm; ví dụ 18:30 UTC chuyển thành ngày kế tiếp tại UTC+7 đúng. Git diff --check đạt; không coi đây là kiểm thử SQL, đồng thời hay phân quyền đã triển khai.

## Cập nhật v1.5 ngày 01/11/2026 — chốt giá gói, làm tròn và bảng tổng hợp (lịch sử)

- Nguồn: Huy yêu cầu áp dụng toàn bộ đề xuất làm rõ cuối phiên trước: mỗi mã gói một dòng trong hóa đơn, làm tròn hoa hồng lũy kế, cấu trúc hai bảng tổng hợp và cơ chế chạy lại. Huy đính chính mốc thời gian là **01:00**, không phải 00:10; dùng 01:00 UTC+7 cho tổng hợp, không áp dụng đề xuất 00:30. CN21 vẫn 00:00. Các OPEN về giá nguồn, làm tròn và hai bảng tổng hợp ở v1.4 đã được xử lý ở mức tài liệu.
- BR-BILL05/RB-TUP-15 yêu cầu duy nhất `(MaHD, MaGoi)` trên dòng MaGoi khác NULL. Nhiều đơn vị cùng giá tăng SoLuong, khác giá tách hóa đơn. Không thêm MaCTHD vào DANG_KY_GOI; truy giá qua MaHD/MaGoi của đăng ký tới dòng chi tiết duy nhất, dùng DonGia trước voucher, không dùng giá hiện tại. Vé Spa giữ hóa đơn riêng/không tạo đăng ký. Đã đồng bộ chuẩn hóa, danh mục RB và ghi chú unique filtered index trong từ điển. Danh mục tăng thành 66 mã (21 DOM, 13 ATT, 15 TUP, 17 REL); 28 đặc tả trọng yếu giữ nguyên.
- Hoa hồng: với n tổng buổi, p đơn giá gói lúc mua, C(k)=ROUND(0.10*p*k/n,0), C(0)=0; khoản buổi thứ k là C(k)-C(k-1). Làm tròn gần nhất đến 1 VNĐ, phần lẻ từ 0,5 lên; k là thứ tự xác nhận hoàn thành của từng đăng ký, tính từ bộ đếm trước khi giảm dưới cùng khóa/transaction. Không suy thứ tự bằng NgayTap hoặc timestamp có thể trùng, không tăng k khi xác nhận lặp. Tổng đủ n buổi bằng ROUND(0.10*p,0). Đã thay công thức và xóa OPEN cũ tại BR, chức năng, 3.3, RB-REL-14, ma trận và thuộc tính suy diễn/từ điển.
- Giữ 39 bảng nghiệp vụ ở 3.1. Bổ sung 4.1.5 gồm hai bảng phụ trợ vật lý: TONG_HOP_DOANH_THU_NGAY (MaCN, Ngay, SoHoaDon, DoanhThu, ThoiDiemCapNhat), PK (MaCN, Ngay); TONG_HOP_CHECKIN_GIO (MaCN, Ngay, Gio, SoLuot, ThoiDiemCapNhat), PK (MaCN, Ngay, Gio). Cả hai FK MaCN tới CHI_NHANH, thuộc phần Mỹ. Tổng từ điển là 41 mục (39 nghiệp vụ + 2 phụ trợ), chưa triển khai bảng trong SQL. Không tự đưa hai bảng dẫn xuất vào ERD nghiệp vụ chính thức.
- Tác vụ 01:00 UTC+7 tổng hợp ngày hôm trước theo ngày/giờ Việt Nam, đọc ngày hóa đơn/check-in từ nguồn UTC. Làm mới nguyên kỳ trong transaction cho cả hai bảng, khóa theo kỳ; chạy lại/nạp bù không cộng dồn, lỗi rollback giữ bản hoàn chỉnh cũ. Ghi dòng 0 cho chi nhánh/ngày không có hóa đơn và đủ 24 giờ/chi nhánh/ngày cho check-in. Báo cáo lịch sử 01:00 đợi tác vụ thành công; lỗi phải thể hiện dữ liệu chưa mới, không coi thiếu là 0. Báo cáo hôm nay/lấp đầy tức thời vẫn đọc nguồn. CN21 là tác vụ riêng, báo cáo dùng hạng phải kiểm tra trạng thái CN21.
- Đã đồng bộ dòng 6 mục 3.3, ghi chú lược đồ, mục lục, từ điển 4.1.5, 15 thuộc tính suy diễn, ma trận E và khung KB8. Năm ma trận bổ sung nhau, vẫn là đối soát theo phạm vi chứ chưa tuyên bố mọi chức năng đã đủ. Chỉ báo cáo/HANDOFF được chỉnh; không chạy SQL, không sửa sơ đồ, không commit/push.
- Kiểm tra v1.5 đạt: 39 bảng nghiệp vụ và 2 bảng phụ trợ khớp thứ tự cột với 41 mục từ điển; 66 mã RB duy nhất (21 DOM/13 ATT/15 TUP/17 REL), 28 đặc tả trọng yếu, 28 FK liên phân hệ. STT/số cột bảng, 13 dòng 3.3, 15 thuộc tính suy diễn, mục lục/liên kết local, UTF-8 và khối công thức/code hợp lệ; phụ lục AI giữ nguyên, git diff --check đạt. Đối chiếu công thức làm tròn bằng số hữu tỉ cho các gói 12/24/36 buổi, phần lẻ và trường hợp nửa đồng: các khoản không âm, tổng bằng tổng mục tiêu đã làm tròn; ví dụ 1.000.000đ/12 buổi đạt 100.000đ. Đây là xác minh công thức/tài liệu, chưa phải kiểm thử SQL hoặc tác vụ lịch.

## Cập nhật v1.4 ngày 01/11/2026 — áp dụng các quyết định Huy đã chốt (lịch sử)

- Nguồn: Huy xác nhận trực tiếp trong chat: gộp 3.3 theo đề xuất; PT không kiểm tra hạn tháng; InBody bắt buộc gắn buổi hoàn thành; giới tính lưu không dấu; Loyalty cho phép dòng cộng 0 điểm; KB2 do Vỹ, KB4 do Mỹ; NHAN_SU giữ hai cột mới, bỏ cột lặp và lương DECIMAL(18,0). Các trạng thái chờ chốt tương ứng trong v1.3 đã được thay thế bằng quyết định này.
- Hoa hồng: Huy chốt 10% trên đơn giá một gói tại lúc bán trước voucher, chia tổng số buổi của đăng ký; ghi ngay trong transaction hoàn thành, cuối tháng chỉ tổng hợp. Huy chọn chưa thêm cột và giữ OPEN ánh xạ đăng ký tới đúng dòng giá bán. Không dùng giá niêm yết hiện tại thay cho giá lúc mua. Quy tắc làm tròn VNĐ chưa được chốt, được ghi OPEN riêng.
- Đã gộp mục 3.3 còn 13 dòng duy nhất, bỏ ba dòng mẫu và các dòng trùng, giữ nội dung riêng của Vỹ/Mỹ, gộp SoBuoiConLai vào dòng đăng ký gói. Giữ STT 1–9 của khối nội dung chính để bảo toàn tham chiếu cũ; thêm chi nhánh PT (10), hội viên PT (11), InBody (12), hoa hồng (13). TongTien dùng Stored Procedure như phần Quyên, ThanhTien là computed column; các chỉ tiêu là mục tiêu chưa thực nghiệm.
- Hai bảng TONG_HOP_DOANH_THU_NGAY/TONG_HOP_CHECKIN_GIO giữ là đề xuất vật lý trong dòng 6, chưa thêm vào lược đồ 39 bảng. Chưa chốt 00:00 hay 01:00; còn thiếu cấu trúc cột/khóa và cách duy trì. Không đồng nhất lịch đề xuất này với CN21 đã chốt 00:00 hoặc lịch xuất báo cáo 01:00.
- RB-REL-02 được viết theo trạng thái trước giao dịch, kiểm tra loại GoiPT, đúng hội viên/chi nhánh, trạng thái, ngày bắt đầu và số buổi chưa giữ chỗ; sửa lịch phải loại dòng đang sửa khỏi phép đếm. Không áp kiểm tra còn buổi ngược vào lịch đã hoàn thành. Đã sửa quan hệ InBody bắt buộc gắn buổi và làm rõ MaHLV là PT của buổi, không suy ra người trực tiếp nhập kết quả.
- Hoa hồng đã đồng bộ ở BR-STAFF05/06, BR-REV06, danh mục chức năng KB06/CN09/KB04, quan hệ thực thể, dòng 13 mục 3.3, RB-REL-10/14, từ điển chính sách/hoa hồng, thuộc tính suy diễn, ma trận D và kịch bản KB4. DonGia cố định được giữ là cột NULL không dùng; TyLeHoaHong mặc định/bắt buộc 10 trong chính sách PT hiện tại. Chưa xóa cột hoặc thêm bảng. Giá nguồn và làm tròn còn OPEN nên chưa có đặc tả đủ để triển khai trọn luồng hoàn thành.
- Loyalty giữ một dòng CongDiem cho mỗi hóa đơn hội viên, kể cả FLOOR(ThanhTien/1000)=0; dòng TruDiem vẫn phải >0. Đã đồng bộ BR-LOY02, RB-ATT-15 và từ điển SoDiem. HOI_VIEN/NHAN_SU dùng Nam/Nu/Khac; NHAN_SU còn 11 cột, không lặp, giữ ghi chú Ban Giám đốc chưa chốt.
- Chương 5 tiếp tục nhóm theo vai trò, bỏ người thực hiện ở tiêu đề nhóm và ghi người thực hiện từng KB: Huy KB1/KB7, Vỹ KB2/KB6, Quyên KB3, Mỹ KB4/KB5/KB8; mục lục và bảng phân công giai đoạn 2 đã khớp. Mã bảng/cột, 39 bảng, 65 mã RB và 28 FK liên phân hệ được giữ; phụ lục AI vẫn là khung chưa điền.
- Phạm vi chỉ báo cáo và HANDOFF, giữ các sửa có sẵn từ phiên v1.3. Không sửa đặc tả/Tham_Khao, không sửa sơ đồ Drive/local, không chạy SQL, không commit/push. OPEN khác vẫn còn: Ban Giám đốc gắn chi nhánh, quyền nhân viên y tế trong phân quyền và độ phủ CRUD ngoài các dòng đã đối soát.
- Kiểm tra v1.4 đạt: 39 lược đồ khớp đúng thứ tự cột với 39 mục từ điển; mọi bảng Markdown đúng số cột và STT liên tục; 13 dòng 3.3, 12 thuộc tính suy diễn; 65 mã RB duy nhất, 28 đặc tả chi tiết và 28 FK liên phân hệ khớp từ điển. Mục lục/liên kết local, UTF-8, code fence/khối công thức hợp lệ; phụ lục AI giữ nguyên. Đã đối chiếu tám người thực hiện/kịch bản và các thay đổi đã chốt; git diff --check đạt. Đây là kiểm tra tài liệu, chưa chứng minh SQL, đồng thời, scheduler hoặc hiệu năng.

## Cập nhật v1.3 ngày 01/11/2026 — rà soát lỗi ghép conflict (lịch sử)

- Huy yêu cầu kiểm tra toàn bộ báo cáo, truy lịch sử tác giả/thời điểm của các đoạn mâu thuẫn và sửa lỗi có căn cứ. Sau khi xem đề xuất, Huy yêu cầu giữ nguyên để chốt sau: toàn bộ mục 3.3; công thức RB-REL-02 về hạn gói PT; dòng quan hệ 46 của InBody; toàn bộ bảng từ điển `NHAN_SU`, gồm hai kiểu `LuongCoBan` đang lặp. Không coi các đề xuất bên dưới là đã duyệt.
- Fast-forward theo yêu cầu Huy đưa vào các thay đổi đã có trên GitHub của báo cáo và `Tham_Khao.md`; phần sửa thủ công của phiên chỉ nằm trong báo cáo và HANDOFF. Không commit/push và không sửa sơ đồ.
- Bản main mới có 39 bảng ở mục 3.1, gồm `HOA_HONG_BUOI_TAP`. Đã sửa các tổng số 38 còn sót, bổ sung thực thể này ở 2.3 và từ điển bảng 39 ở 4.1.4. Kiểu dữ liệu/cấu trúc từ điển đối chiếu bản đã ghi trong Git `eea4e82`; `MaBuoiTap` duy nhất theo khóa ứng viên đã có ở 3.2.4. Chưa coi công thức hoa hồng là hoàn chỉnh.
- Đã sửa bảng thành viên lệch cột, 6 liên kết mục lục, quy ước PK ghép, câu đếm nhầm ba khóa ứng viên thành hai, một dòng RB-REL-14 cũ bị lặp và các mã RB trỏ sai trong từ điển. Danh mục còn đúng 65 mã duy nhất (21 DOM, 13 ATT, 14 TUP, 17 REL), 28 đặc tả chi tiết; bảng FK của main mới đã có 28 liên kết liên phân hệ.
- Đã viết đủ tên thuộc tính cho 12 biểu thức `CHECK IN` viết tắt trong từ điển, bỏ tham chiếu cột `Tuoi` không tồn tại, sửa `NgayKetThuc`/`NgayBatDau` và RB-ATT-06, sửa miền trạng thái PT trong RB-REL-14 thành `HoanThanh`, làm rõ ca cho phép tiếp giáp. Không thay đổi chính sách của các điểm Huy đang giữ chờ chốt.
- Đã bỏ gợi ý chỉ mục dựa vào check-out ở 5.4.1; làm rõ tỷ lệ lấp đầy ở 4.2 là kết quả truy vấn ước lượng, không phải cột lưu trong `CHI_NHANH`. Chưa đo hiệu năng hoặc kiểm thử SQL.
- **OPEN — mục 3.3:** Đề xuất 13 dòng riêng biệt: giữ 9 chủ đề của khối dưới, bổ sung `LICH_HEN_PT.MaCN`, `LICH_HEN_PT.MaHV`, hai mã trong InBody và bảng hoa hồng; gộp dòng `SoBuoiConLai` vào dòng đăng ký gói, bỏ mẫu và các dòng trùng. Cần Huy chọn cơ chế `TongTien` (Trigger hay Stored Procedure) và lịch hai bảng tổng hợp (00:00 hay 01:00); hai bảng tổng hợp chưa có cấu trúc. Chưa áp dụng cách gộp hay đánh lại số dòng/tham chiếu.
- **OPEN — PT/InBody:** Công thức hạn PT do `vvhuy2408` thêm ở `2a43f08` ngày 29/10, trong khi chính sách không có hạn theo tháng đã có ở `ee79a92` ngày 24/10 và BR-PKG04 được làm rõ tại `0969b53` ngày 29/10. Dòng quan hệ InBody tùy chọn do `vvhuy2408` thêm ở `641ef07` ngày 27/10; BR-INB01 bắt buộc gắn buổi hoàn thành do `tranthaivy2602` cập nhật ở `129688a` ngày 29/10. Đề xuất cho hai đoạn cũ khớp BR hiện hành, đang chờ Huy chốt.
- **OPEN — NHAN_SU:** Hai khối từ điển lặp nhau; `NgaySinh`/`GioiTinh` và lương `(18,2)` truy về `cpm-201`, commit `8c2f756` ngày 29/10; dòng lương `(18,0)` hiện tại truy về `tranthaivy2602`, commit `6e95eb0` ngày 01/11. Đề xuất giữ hai cột mới, gộp các cột trùng và giữ ghi chú Ban Giám đốc; kiểu lương chờ Huy chọn. Tác giả Git không chứng minh ai soạn câu chữ hoặc có dùng AI.
- **Nguồn bảng hoa hồng/tổng hợp:** `HOA_HONG_BUOI_TAP` được nhắc trong RB ở `2a43f08` (`vvhuy2408`, 29/10), được `cpm-201` thêm lược đồ tại `9adf183` (31/10), đã merge vào main qua PR #18 ngày 01/11. Hai bảng tổng hợp được `cpm-201` đề xuất ở nhánh riêng tại `a0f4c98` (28/10), cũng được `vvhuy2408` đưa vào main tại `00ef4e7` (29/10); không kết luận tác giả sau sao chép nhánh trước chỉ từ thời gian commit.
- **OPEN khác:** RB-REL-14 thiếu công thức kiểm tra số tiền, cơ sở tính tỷ lệ, thời điểm ghi và bảo vệ khi cập nhật dữ liệu nguồn; không có cột `TrangThai` trong bảng chi tiết buổi tập. Mục 3.3 không thể kết luận bảng hoa hồng vi phạm BCNF chỉ vì có dữ liệu suy diễn. Loyalty còn trường hợp hóa đơn cho 0 điểm trái `SoDiem > 0`; mã giới tính có dấu/không dấu chưa khớp; KB2/KB4 có phân công khác nhau giữa đầu báo cáo và chương 5; CRUD còn sơ bộ. Chưa tự chốt các vấn đề này.
- Kiểm tra cuối phiên đạt: UTF-8, số cột bảng, liên kết mục lục/local, code fence và khối công thức đóng đủ; 39 lược đồ và 39 mục từ điển có tập tên cột khớp; 65 mã RB duy nhất, 28 RB chi tiết, 28 FK liên phân hệ khớp từ điển. Xác nhận các phần Huy giữ chờ chốt không đổi so với `180bffa`; chỉ hai bảng 3.3/NHAN_SU còn đánh số lặp có chủ đích chờ quyết định. `git diff --check` đạt; chưa chạy SQL, xuất PDF hay đối chiếu sơ đồ Drive.

## Chỉ dẫn trực tiếp của Huy cần giữ nguyên

- `FitLife_Hub` là repo GitHub chứa tài liệu chính của đồ án.
- Khi thông tin khác nhau giữa báo cáo, đặc tả và kế hoạch, ưu tiên báo cáo đang làm.
- Báo cáo khi thêm phần mới chỉ tạo sườn để thành viên điền. Nội dung AI soạn trước nằm trong `Tham_Khao.md`; Huy có thể chọn và đưa vào báo cáo khi cần.
- Báo cáo khóa trước dùng để tham khảo cấu trúc và cách làm, không phải nguồn nghiệp vụ của FitLife Hub.
- Huy xác nhận thêm ngày 29/10/2026: ERD và lược đồ quan hệ chính thức nằm trên Google Drive. Các file `.drawio` trong repo chỉ là bản đưa vào cho AI check hoặc format khi cần.
- Chưa có URL bản sơ đồ chính thức được cung cấp trong tác vụ này; phần liên kết Drive của báo cáo còn là placeholder. Chưa kiểm tra nội dung Drive hoặc Jira.
- Sau phiên tạo context, Huy đã yêu cầu sửa báo cáo và chốt hai chính sách: đổi thời hạn/định mức của mã gói đã phát sinh đăng ký phải tạo mã mới; vé Spa chỉ dùng tại chi nhánh lập hóa đơn. Chỉ các vấn đề ghi đã sửa trong bản 1.1 là hoàn tất ở mức tài liệu; không suy ra đã cài đặt hoặc kiểm thử SQL.

## Cập nhật v1.3 ngày 06/11/2026 — Task 1 phần Vỹ

- Người dùng xác nhận mình là Vỹ và chỉ yêu cầu Task 1 tạo bảng phần PT, Lịch tập, InBody theo `Task mức vật lí.docx` tại thư mục cha repo. Đã đọc phần quy ước/Task 1 và đối chiếu báo cáo local hiện tại; không triển khai các task dữ liệu, thủ tục, trigger, tối ưu hay ghép CSDL chung.
- Đã tạo [tables-pt.sql](sql/01-schema/tables-pt.sql), [foreign-keys-pt.sql](sql/01-schema/foreign-keys-pt.sql) và [hướng dẫn phần PT](sql/01-schema/huong-dan-pt.md): 9 bảng, 50 cột, 9 PK, 7 IDENTITY, 14 FK, 2 UNIQUE, 2 unique filtered index chống trùng lịch, 15 CHECK và 6 DEFAULT. FK tách riêng theo file task; cần bảng của Huy/Mỹ trước khi thêm FK.
- Giữ tên/kiểu/NULL theo từ điển 4.1.2; BMI là cột lưu, thủ tục tính theo mục 4.2 chưa được viết. Ghi rõ mâu thuẫn `BR-PT07` bắt buộc chứng chỉ nhưng từ điển cho NULL, biểu thức `RB-REL-02` còn dùng ngày hết hạn cho PT, các mã RB dẫn nhầm và quy tắc chưa được DDL bảo đảm. Chưa sửa báo cáo hoặc quyết định thay nhóm.
- Kiểm tra thực tế: chạy DDL trên SQL Server 2022 Express local `16.0.1210.3` trong schema cô lập ở `tempdb`, dùng bốn bảng đích giả lập chỉ có PK INT. Đủ cấu trúc, FK bật/trusted, các DEFAULT và 20 trường hợp vi phạm bị từ chối; kiểm tra lịch hủy đặt lại và nhiều lần đo mỗi buổi. Đã rollback toàn bộ cấu trúc/dữ liệu thử và xác nhận schema không còn tồn tại.
- Đây là kết quả kiểm tra DDL cô lập của AI, chưa phải tích hợp với script thật của nhóm, chưa kiểm thử giao dịch đồng thời/hiệu năng, chưa cài vào CSDL đồ án, chưa được Huy review. Không sửa Drive hoặc đánh dấu Jira; không commit/push.

## Cập nhật v1.2 ngày 29/10/2026

- Theo yêu cầu Huy, sửa sơ bộ mục 3.6: KB2 chỉ đọc đăng ký gói, KB1 đọc thêm GOI_DICH_VU, CN06 có ma trận riêng cho lịch/ca/KTV/hóa đơn vé, thêm dòng CN21 xét hạng đêm.
- Đổi cột viết tắt thành đúng tên bảng; tách ma trận Loyalty để rõ tài khoản, lịch sử điểm, chi tiêu tháng, ngưỡng hạng, lịch sử hạng và voucher. Thanh toán không ghi lịch sử hạng; CN21 chỉ tạo lịch sử khi hạng đổi.
- Sửa dòng KB8 dư một ô làm lệch cột; ánh xạ lại các bảng hóa đơn/chi tiết/gói theo nguồn báo cáo. Không đánh dấu tồn kho hoặc đăng ký gói do lệch cột.
- Mục 3.6 có ba ma trận bổ sung nhau, 11 dòng ở ma trận tổng quan. Là vòng sửa sơ bộ, chưa xác nhận đủ mọi bảng/chức năng; cần review tổng thể khi thiết kế logic/từ điển ổn định. Chưa chốt thời gian hoàn tất batch CN21.
- Chưa triển khai/kiểm thử SQL. Commit trước phiên v1.2 là 646835f, chứa AGENTS, HANDOFF v1.1 và sửa phần Huy; kiểm tra Git để biết trạng thái commit/push hiện tại.

## Cập nhật v1.1 ngày 29/10/2026

- Huy đã chốt BR-PKG07: mã gói đã có đăng ký không đổi thời hạn tháng hoặc số buổi; thay đổi thì tạo mã mới. Tên gói không được tự đặt thành khóa ứng viên.
- Huy đã chốt BR-SPA04: vé Spa chỉ sử dụng tại chi nhánh lập hóa đơn; lịch phải cùng hội viên và chi nhánh hóa đơn. Vì vậy có FD `MaHD -> MaHV, MaCN` trong lịch Spa.
- Báo cáo đã sửa 3.2.1, các dòng liên quan ở 3.3, 3.4.1.1, bảng tổng hợp RB và từ điển 4.1.1/thuộc tính suy diễn 4.2. Mục 3.2.5 vẫn giữ sườn, sửa hướng dẫn để không đòi kết luận mọi bảng đều BCNF.
- RB-REL-01 dùng trạng thái trước giao dịch và QR thực tế được quét, giữ điều kiện PT còn buổi; không kiểm tra ngược log cũ khi khóa thẻ/hết gói. Bảng tầm ảnh hưởng phân biệt điều kiện giao dịch với FK.
- RB-REL-05 giữ một mã với hai điều kiện con, thêm index duy nhất có lọc theo hóa đơn; lịch hoàn thành vẫn chiếm vé, chỉ hủy hợp lệ mới giải phóng. RB-REL-04 bổ sung bảo vệ khi thay lịch sử công tác.
- Giữ nguyên 38 bảng, 55 mã RB và 25 RB chi tiết; chưa thêm cột hay bảng mới. Các sửa công thức/tên cột ở phân hệ khác và sai khác Loyalty chưa thuộc phạm vi hoàn tất.
- Chưa triển khai hoặc kiểm thử database. Chỉ kiểm tra cấu trúc Markdown, phạm vi diff, các định danh và sự nhất quán của nội dung đã sửa.

## Bản đồ nguồn và cách sử dụng

- [Đề bài 2627-CSDLNC-DA.CLC.pdf](docs/bao-cao/template/2627-CSDLNC-DA.CLC.pdf): 4 trang; nguồn yêu cầu chính thức của môn CSC12002, mã đồ án `2627.ADB.02`. Đã đọc nội dung các trang. Bản PDF cùng tên ngoài repo có nội dung nhị phân trùng bản trong repo.
- [Báo cáo đang làm](docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md): nguồn ưu tiên về thiết kế hiện tại; gồm phần A yêu cầu, B quy ước/tài nguyên, C thực hiện từ mục 1 đến 6 và kết luận. Đã đọc các phần nội dung và kiểm tra placeholder, số bảng, diff local.
- [Đặc tả nghiệp vụ](docs/dac-ta/Dac_Ta_Nghiep_Vu_FitLife_Hub.md): bối cảnh, bảng giả định, 8 kịch bản, CN01–CN19, luồng dữ liệu, ngoại lệ và mã quy tắc cũ. Dùng bổ sung chi tiết nhưng cần đối chiếu báo cáo, nhất là Loyalty.
- [Kế hoạch v2](docs/quan-ly/ke-hoach/Ke_Hoach_Do_An_CSDLNC_FitLife_Hub_v2.md): phạm vi dự kiến, giả định tải, phân công 4 thành viên, kế hoạch tuần, mốc freeze, review và yêu cầu nhật ký AI. Không dùng lịch trong kế hoạch làm bằng chứng đã hoàn thành.
- [Tham_Khao.md](docs/bao-cao/Tham_Khao.md): vùng soạn nội dung AI trước khi nhóm chọn sử dụng. Có phân tích mẫu về chuẩn hóa, RBTV và thiết kế vật lý; đồng thời có lược đồ cũ, giả định công nghệ, số liệu máy thử nghiệm và lời kết chưa được chứng minh.
- [Báo cáo khóa trước dạng Markdown](docs/bao-cao/template/23CLC01.ADB.11_Report.docx.md): tham khảo khung A/B/C, cách chia chức năng theo vai trò, trình bày PTH, tối ưu và website. Nội dung là hệ thống chăm sóc thú cưng; có ảnh base64 làm file lớn, không cần đưa nguyên ảnh vào context chat.
- [N03.pdf](docs/quan-ly/ke-hoach/N03.pdf): báo cáo PETCAREX khóa trước, 162 trang; dùng tham khảo cấu trúc và cách trình bày RBTV với bối cảnh, biểu thức và bảng tầm ảnh hưởng. Đã trích xuất văn bản toàn bộ và xem cấu trúc/phần phương pháp liên quan; không kiểm định mọi công thức hay mọi kết quả của báo cáo mẫu.
- [Template đặc tả](docs/dac-ta/Template_Dac_Ta_Nghiep_Vu_FitLife_Hub.md): khung v0.1, hướng dẫn điền, bảng ánh xạ task, danh sách mã và gợi ý ban đầu; không ưu tiên hơn bản đặc tả đã viết.
- [Tài liệu định nghĩa BR](docs/quan-ly/nhat-ky-ai/Dinh_nghia_BR.pdf): một trang ảnh slide; đã xem bằng ảnh vì gần như không trích được chữ. BR cần ngắn, chính xác, không mơ hồ, mô tả chính sách và ràng buộc dữ liệu/quan hệ.
- [README](README.md), [.gitignore](.gitignore), [script sinh sơ đồ](scripts/generate_drawio.py) và các bản `.drawio` local đã được kiểm tra để hiểu tổ chức repo. Script và sơ đồ local không xác nhận thiết kế chính thức trên Drive.
- Thư mục cha còn có tài liệu “Tổng Hợp Kế Hoạch & Kiến Thức Đồ Án CSDL Nâng Cao - FitLife Hub.md”, một bản ERD và thư mục `template báo cáo/`. Đây là tài liệu bổ trợ/phiên bản cũ ngoài repo, không phải nguồn ưu tiên; có chỗ khác kế hoạch v2 như Trello, lựa chọn DBMS và cách đánh số KB8.
- Các bản `N03.pdf` và `23CLC01.ADB.11_Report.docx.md` trong thư mục mẫu ngoài repo trùng bản tương ứng trong repo. Word/PDF mẫu bổ sung đã được xem về cấu trúc; không nhập nghiệp vụ mẫu Pizza/PetCare vào FitLife Hub.

## Bài toán và yêu cầu môn học

- FitLife Hub quản lý chuỗi 12 chi nhánh: Gym, Yoga, GroupX, PT 1-1, Spa/Sauna và bán lẻ sản phẩm phụ trợ.
- Đề bài chia hai giai đoạn: giai đoạn 1 phân tích quy trình, dữ liệu, ràng buộc, chức năng/tần suất, thiết kế quan niệm và logic; giai đoạn 2 thiết kế vật lý, cài đặt mô phỏng và so sánh hiệu quả tối ưu.
- Năm vấn đề bắt buộc: check-in giờ cao điểm dưới 50 ms; chống trùng lịch PT khi đồng thời; log tăng lớn và báo cáo chậm; xét hạng làm chậm thanh toán; truy đúng lịch sử công tác để tính hoa hồng PT.
- Đề yêu cầu mô tả 5–8 kịch bản liên quan. Nhóm hiện tổ chức 8 kịch bản, thêm chức năng Hội viên và PT.
- Thang điểm trong PDF: quan niệm 20%, logic 10%, vật lý 50%, ứng dụng 20%; tất cả thành viên đều tham gia các giai đoạn.
- PDF yêu cầu dữ liệu đủ lớn, ít nhất 70.000 dòng/bảng cho một số bảng cần minh họa, có toàn vẹn FK. Mức 500.000 dòng trong kế hoạch là ghi nhận định hướng bổ sung của nhóm/giảng viên, không phải câu chữ trong PDF và không áp dụng máy móc cho bảng danh mục.
- Cần có script, chỉ mục/phân vùng sử dụng thực tế, hình và giải thích kết quả trước/sau; ứng dụng có xem, tra cứu, thống kê cho Hội viên, PT và quản lý; có công cụ phân công/theo dõi nhóm và đánh giá cá nhân/nhóm.
- Yêu cầu nhật ký AI bốn cột được ghi trong kế hoạch nhóm. Không ghi thành điều khoản của PDF nếu chưa có căn cứ bổ sung.

## Nhóm và phân công

- Nhóm trong báo cáo: `ADB.24C03.04`, lớp `24HTTT03`, học kỳ 1 năm học 2026–2027; giảng viên ghi trong báo cáo là Nguyễn Trần Minh Thư và Hồ Thị Hoàng Vy.
- Vũ Việt Huy — `24127406`: Hội viên, Gói dịch vụ, Check-in, Spa và KTV; bài toán 1; KB1, KB7 theo kế hoạch; chủ biên phần yêu cầu và giả định chung.
- Trần Thái Vỹ — `24127264`: PT, Lịch tập, InBody; bài toán 2; KB2, KB6; chủ biên phần quan niệm theo kế hoạch.
- Ngô Tuyết Quyên — `24127527`: Hóa đơn, Bán lẻ, Kho, Loyalty; bài toán 4; KB3; chủ biên phần logic theo kế hoạch.
- Châu Phụng Mỹ — `24127453`: Chi nhánh, Nhân sự, Báo cáo; bài toán 3 và 5; KB4, KB5, KB8; tổng hợp định hướng vật lý và đánh giá theo kế hoạch.
- Đây là phân công theo phân hệ. Tiêu đề mục 5 của báo cáo đang gom kịch bản theo vai trò màn hình nên KB2 xuất hiện trong 5.1 của Huy, KB4 trong 5.2 của Vỹ; không tự coi đó là quyết định đổi người phụ trách.
- Cặp review: Huy–Vỹ, Quyên–Mỹ; tuần 3 có vòng đọc chéo phi chuẩn hóa. Jira là công cụ theo dõi của nhóm; chưa kiểm chứng board hoặc task thực tế.
- Mốc theo kế hoạch: ERD freeze 22/10/2026, logic freeze 29/10/2026, đóng gói 30/10–05/11, hạn nội bộ tối 04/11, Moodle 23:59 ngày 05/11/2026. Đây là mốc tài liệu, chưa xác minh trực tiếp trên Moodle và chưa chứng minh freeze đã được nhóm duyệt.

## Thiết kế nghiệp vụ hiện tại trong báo cáo

- Gói Trọn gói bao gồm Gym, Yoga, GroupX và Sauna; kỳ hạn 1/3/6/12 tháng, dùng toàn chuỗi. GroupX không bán riêng và không đặt lịch theo buổi.
- Gói PT 1-1 bán theo 12/24/36 buổi tại một chi nhánh; không có thời hạn tháng cố định, hết khi dùng hết buổi. Không tự thêm điều kiện bắt buộc có gói Trọn gói từ mô tả cũ nếu chưa đối chiếu BR hiện tại.
- Mỗi lần gia hạn tạo đăng ký mới, không sửa đè đăng ký cũ. Trọn gói còn hiệu lực thì đăng ký nối tiếp từ ngày hết hạn cũ + 1 ngày; gói hết hiệu lực thì bắt đầu từ ngày thanh toán.
- Cổng chỉ ghi lượt vào; không có check-out. Thẻ hoạt động và có Trọn gói hợp lệ toàn chuỗi hoặc PT hợp lệ đúng chi nhánh mới được vào. Check-in không trừ buổi PT.
- Đặt/hủy lịch PT không đổi số buổi còn lại; chỉ xác nhận hoàn thành mới trừ 1. Điều kiện đặt xét số buổi còn lại so với số lịch `DaDat` của chính đăng ký, trong cùng giao dịch. Mục 3.3 và dòng số buổi ở 4.2 đã sửa cho khớp quy tắc này trong bản 1.1.
- PT và Spa dùng chung `CA_DAY`, ca cố định 60 phút; không cho cùng PT/KTV nhận hai lịch chưa hủy trong cùng ngày, ca. Hủy trước giờ bắt đầu tối thiểu 2 giờ.
- Spa chỉ bán vé lẻ cho hội viên; mỗi vé có hóa đơn riêng, thanh toán trước, không sinh `DANG_KY_GOI`. Một hóa đơn vé gắn tối đa một lịch chưa hủy; hủy hợp lệ giải phóng vé để đặt lại.
- Hội viên đăng ký từ 16 tuổi; CCCD và SĐT bắt buộc, duy nhất; Email tùy chọn nhưng nếu có thì không trùng. Tối đa một thẻ hoạt động tại một thời điểm.
- Hóa đơn gói/Spa phải có hội viên; hóa đơn bán lẻ có thể là khách vãng lai, khi đó không tích điểm. Hóa đơn không trộn gói, vé Spa và sản phẩm. Đơn giá dòng là giá tại thời điểm bán.
- `ThanhTien = TongTien - GiamGia`, là số tiền sau voucher để tính chi tiêu/điểm. Một hóa đơn dùng tối đa một lượt đổi voucher, đúng chủ, còn hạn và chưa dùng.
- Thanh toán tại quầy: Tiền mặt, Thẻ, VNPay. Gia hạn online: Thẻ hoặc VNPay, hóa đơn không có nhân viên lập, doanh thu về chi nhánh đăng ký của hội viên.
- Loyalty theo báo cáo: 1 điểm/1.000 VNĐ; chi tiêu xét hạng là 12 tháng dương lịch gần nhất gồm tháng hiện tại và 11 tháng trước. Cộng điểm và cộng chi tiêu tháng trong giao dịch thanh toán; xét hạng hằng đêm qua CN21, không xét lại hạng ngay mỗi hóa đơn.
- Hạng Silver: dưới 5 triệu; Gold: từ 5 đến dưới 15 triệu; Platinum: từ 15 triệu VNĐ. Job CN21 chạy 00:00 trước CN16 và báo cáo cùng thời điểm, ghi lịch sử khi hạng thay đổi.
- Nhân sự có một chức vụ chính; PT và KTV là thực thể con của `NHAN_SU`, dùng PK đồng thời là FK dưới tên `MaHLV` và `MaKTV`.
- Công tác và hoa hồng phải xét chi nhánh/chính sách tại ngày buổi tập diễn ra; không lấy chi nhánh hiện tại khi chốt tháng áp cho toàn bộ quá khứ. Khoảng công tác không chồng lấn; bản ghi mở có `NgayKetThuc IS NULL`.
- Tồn kho theo `(MaCN, MaSP)`, không âm. BR hiện mô tả phiếu Nhập/Điều chỉnh; cách biểu diễn lượng điều chỉnh và danh mục trạng thái cần thống nhất thêm với từ điển.
- InBody và đánh giá gắn buổi PT đã hoàn thành; mỗi buổi tối đa một đánh giá 1–5 sao. BR-GOAL01–04 và CN20 đã mô tả mục tiêu tập luyện; chưa có giả định riêng về số lượt tạo/cập nhật mục tiêu.
- Occupancy là ước lượng từ lượt vào và thời gian lưu lại trung bình 1,5 giờ, không phải số người hiện diện đo chính xác. Không triển khai logic “khách chưa check-out” khi không có dữ liệu ra.

## Giả định tải cần giữ nhất quán

- Quy mô mô phỏng: 12 chi nhánh, khoảng 36.000 hội viên hoạt động, 3,5 lượt tập/tuần/hội viên; không phải số liệu đã đo từ một doanh nghiệp thật.
- Check-in: `36.000 × 3,5 / 7 = 18.000` lượt/ngày; 65% trong 17:00–20:00 là 11.700 lượt/3 giờ, trung bình khoảng 1,08 lượt/giây toàn chuỗi; hệ số burst 3–5 cho khoảng 3–5,4 lượt/giây.
- Không đồng nhất 11.700 lượt trong 3 giờ với hơn 10.000 yêu cầu đồng thời mà PDF mô tả. Cần giải trình mô hình tải và kiểm thử burst/đồng thời; chưa có kiểm thử như vậy trong repo.
- Hóa đơn theo báo cáo/đặc tả: 960–1.240/ngày, dùng 1.100 để tính; kế hoạch còn có chỗ ghi 980. PT khoảng 1.540 ca/ngày, 384 PT; Spa 180–240 lịch/ngày, 48 KTV.
- Các tần suất khác đã có ở mục 2.5 và mục 5: khoảng 1.150 lượt PT xem lịch/ngày, 617 lượt InBody, 620 đánh giá, 7.200–14.400 lượt hội viên tra cứu; 24 báo cáo đóng ca và 40–60 ad-hoc toàn chuỗi/ngày.
- Những lượt mở app/tra cứu được nhiều chức năng dùng chung không mặc nhiên là các nhóm độc lập để cộng thành tổng tải.
- Mục tiêu dữ liệu từ kế hoạch: check-in khoảng 1,6 triệu; lịch PT 600.000; chi tiết buổi tập 560.000; hóa đơn 800.000 trên 24 tháng; chi tiết hóa đơn khoảng 1,3 triệu; lịch sử điểm khoảng 740.000; Spa khoảng 80.000. Đây là kế hoạch, chưa có dữ liệu sinh ra trong repo.
- Các ngưỡng <50 ms, <100 ms, <200 ms, <1 s và logical reads trong tài liệu là yêu cầu/mục tiêu hoặc ví dụ đề xuất, không phải kết quả thực nghiệm.

## Lược đồ quan hệ hiện được ghi trong mục 3.1

- Tổng cộng 38 bảng được liệt kê, không phải 37. Đây là danh sách văn bản của báo cáo, không xác nhận bản sơ đồ chính thức trên Drive đã đồng bộ.
- Phân hệ Huy — 8 bảng: `HOI_VIEN`, `THE_HOI_VIEN`, `GOI_DICH_VU`, `DANG_KY_GOI`, `LICH_SU_CHECKIN`, `KY_THUAT_VIEN`, `KTV_CHUYEN_MON`, `LICH_HEN_SPA`.
- Phân hệ Vỹ — 9 bảng: `CHUYEN_MON`, `HUAN_LUYEN_VIEN`, `HLV_CHUYEN_MON`, `CA_DAY`, `LICH_HEN_PT`, `CHI_TIET_BUOI_TAP`, `CHI_SO_THE_HINH`, `DANH_GIA_PT`, `MUC_TIEU_TAP_LUYEN`.
- Phân hệ Quyên — 14 bảng: `DANH_MUC_SP`, `SAN_PHAM`, `TON_KHO`, `PHIEU_KHO`, `CHI_TIET_PHIEU_KHO`, `HANG_HOI_VIEN`, `TAI_KHOAN_LOYALTY`, `UU_DAI_VOUCHER`, `DOI_VOUCHER`, `HOA_DON`, `CHI_TIET_HOA_DON`, `LICH_SU_TICH_DIEM`, `LICH_SU_THAY_DOI_HANG`, `CHI_TIEU_THANG_HOI_VIEN`.
- Phân hệ Mỹ — 7 bảng: `CHUC_VU`, `CHI_NHANH`, `DICH_VU_CHI_NHANH`, `THIET_BI`, `NHAN_SU`, `LICH_SU_DIEU_CHUYEN`, `CHINH_SACH_HOA_HONG`.
- Khóa ghép cần đọc đúng: `TON_KHO(MaCN, MaSP)`, `CHI_TIET_PHIEU_KHO(MaPhieu, MaSP)`, `HLV_CHUYEN_MON(MaHLV, MaChuyenMon)`, `KTV_CHUYEN_MON(MaKTV, MaChuyenMon)`, `CHI_TIEU_THANG_HOI_VIEN(MaHV, Nam, Thang)`.
- Dòng quy ước “thuộc tính đầu tiên là PK” trong báo cáo không diễn đạt đủ các khóa ghép; phải đối chiếu phần chuẩn hóa/từ điển, không tự suy ra khóa chỉ gồm cột đầu.
- `HLV_CHUYEN_MON` và `KTV_CHUYEN_MON` triển khai hai quan hệ N–N với danh mục `CHUYEN_MON`. HLV lưu thêm chứng chỉ/ngày cấp; tránh quay lại cách nhét một chuỗi đa trị vào hồ sơ KTV/HLV từ bản cũ.
- `CHI_TIEU_THANG_HOI_VIEN` có PK ba cột; tổng hợp tối đa 12 tháng liên quan cho một lần xét hạng. Không khẳng định toàn bộ lịch sử bảng chỉ có tối đa 12 dòng/hội viên nếu chưa có chính sách lưu trữ.

## Tiến độ thực tế của báo cáo ngày 29/10/2026

- Trang bìa có nhóm, lớp, tên và MSSV; email, bảng phân công/đánh giá, phần trăm hoàn thành và các URL tài nguyên còn placeholder.
- Mục 1.1–1.8: đã có nội dung bối cảnh, phạm vi, các phân hệ và phân quyền.
- Mục 2.1: đã có BR theo phân hệ, gồm BR-GOAL và chính sách xét hạng hằng đêm mới hơn đặc tả.
- Mục 2.2: còn khung chèn ảnh ERD; `docs/bao-cao/images/` chưa có hình báo cáo. Việc này không có nghĩa nhóm chưa có sơ đồ trên Drive.
- Mục 2.3–2.5: đã có danh mục thực thể, 62 dòng quan hệ và bảng chức năng/tần suất; có CN20 mục tiêu và CN21 job xét hạng.
- Mục 3.1: đã ghi 38 quan hệ và có link tới bản `.drawio` local; link này không biến bản local thành bản chính thức.
- Mục 3.2.1 của Huy: đã sửa phân tích 8 bảng theo hai quyết định Huy chốt; `DANG_KY_GOI`, `LICH_SU_CHECKIN`, `LICH_HEN_SPA` được giải trình không đạt 3NF/BCNF theo FD đã xác định. Các bảng còn lại kết luận theo tập FD hiện có; chưa có xác nhận chấm/review của giảng viên.
- Mục 3.2.2, 3.2.3, 3.2.4: còn placeholder PTH và chứng minh lần lượt cho 9, 14 và 7 bảng. Mục 3.2.5 kết luận chung cũng là sườn.
- Mục 3.3: có 7 dòng giải trình; đã sửa dòng check-in, quyền lợi/số buổi đăng ký và thêm dòng giữ hội viên/chi nhánh trong lịch Spa. Cơ chế và chỉ số hiệu năng vẫn là dự kiến cho giai đoạn 2.
- Mục 3.4: danh mục có 55 RBTV: 17 DOM, 13 ATT, 11 TUP, 14 REL; có đặc tả chi tiết 25 RB trọng yếu. Có nội dung toán/SQL cần rà soát tên cột và ngữ nghĩa.
- Mục 3.5: đã có bảng 22 FK liên phân hệ; cần đối soát độ phủ, không coi danh sách là đã đầy đủ mọi FK.
- Mục 3.6: đã sửa sơ bộ ở v1.2, gồm 8 KB cùng CN06/CN11/CN21 và các ma trận Loyalty/Spa; chưa xác nhận đủ toàn bộ bảng/chức năng.
- Mục 4.1: có từ điển cho 37 bảng; thiếu `CHI_TIEU_THANG_HOI_VIEN` so với 38 bảng ở mục 3.1. Phân hệ Quyên vẫn ghi 13 bảng ở tiêu đề phần này.
- Mục 4.2: có 9 dòng; đã sửa quy tắc số buổi, thêm ngày hết hạn và tổng buổi của đăng ký, sửa ký tự LaTeX hỏng. Các dòng Loyalty/tên thuộc tính của phân hệ khác còn cần đối soát.
- Mục 5: đã có bảng phân tích tải cho 8 KB, khung SQL và các mục execution plan/giải pháp/thực nghiệm; chưa có kết quả benchmark, ảnh plan hoặc cấu hình máy thử nghiệm đã xác nhận.
- Mục 6 và kết luận: còn sườn. Chưa thấy mã nguồn website/API, cấu hình triển khai hoặc hướng dẫn chạy đã thực hiện trong repo.

## Trạng thái file và công cụ trong repo

- `sql/01-schema/`, `02-index/`, `03-partition/`, `04-procedure-function/`, `05-trigger/`, `06-benchmark/` chỉ có `.gitkeep`; chưa có script SQL triển khai riêng.
- `data-gen/` chỉ có `.gitkeep`; chưa có bộ sinh dữ liệu. README dự kiến seed cố định; output dữ liệu nằm trong `data-gen/output/` và bị bỏ qua khi commit.
- `docs/quan-ly/ban-ghi-hop/` chưa có biên bản thực tế. `docs/quan-ly/nhat-ky-ai/` có PDF định nghĩa BR, chưa có nhật ký AI bốn cột đã điền.
- `thiet-ke/erd/phan-ra/` và `thiet-ke/logic/chuan-hoa/` mới có `.gitkeep`. Nội dung chuẩn hóa hiện nằm trong báo cáo/tham khảo, không phải các hồ sơ tách riêng đã hoàn thiện.
- README mô tả báo cáo tách mỗi chương một file và script xuất PDF; thực tế hiện dùng một file báo cáo lớn, chưa thấy script xuất báo cáo PDF.
- `scripts/generate_drawio.py` chỉ dùng thư viện chuẩn Python, chứa dữ liệu sơ đồ khai báo sẵn và ghi đè một bản ERD local nếu chạy từ gốc repo. Có định danh/cấu trúc cũ như `MaDangKy`, `ChuyenMon` trong hồ sơ KTV; không dùng script làm nguồn chân lý.
- Có ba bản `.drawio` trong repo: `thiet-ke/erd/erd_fitlife_hub.drawio`, `thiet-ke/erd/FitLife_Hub_ERD.drawio`, `thiet-ke/logic/luoc_do_quan_he_fitlife_hub.drawio`. Chỉ đã đọc cấu trúc XML local; không kết luận chất lượng hình hay độ khớp với Drive.
- `.gitignore` bỏ dữ liệu sinh ra, CSV, backup/database SQL Server, cache Python, cấu hình IDE cá nhân và ảnh tạm. Không commit dữ liệu thử nghiệm hoặc bí mật kết nối.
- Trước khi tạo hai file bàn giao, báo cáo đã modified; PDF đề, Markdown mẫu khóa trước, N03, PDF BR, script sinh sơ đồ và hai sơ đồ mới đã untracked. Các trạng thái này có sẵn, không do tác vụ bàn giao tạo ra; luôn kiểm tra lại bằng `git status`.

## Những điểm cần rà soát, chưa tự sửa

- Loyalty mới so với đặc tả/kế hoạch: mục 1.5, BR-LOY05 và CN21 của báo cáo dùng 12 tháng dương lịch, xét hạng hằng đêm; đặc tả còn dùng cửa sổ cuộn và xét hạng mỗi hóa đơn. Khi viết tiếp, không lấy luồng KB3 cũ làm phương án mới.
- Loyalty còn lệch ngay trong báo cáo: mục 4.2 vẫn ghi 365 ngày, xét hạng khi thanh toán hoặc đầu tháng; mục 5.3 còn câu mỗi hóa đơn kích hoạt xét điểm/hạng. Cần đối chiếu với CN21 và thứ tự job 00:00.
- Đã sửa lỗi cộng lại buổi PT khi hủy tại 3.3 và 4.2; giữ quy tắc chỉ trừ khi hoàn thành và chống xác nhận lặp.
- Đã sửa `DANG_KY_GOI.NgayHetHan` cho NULL đối với PT, bổ sung phân loại gói ở từ điển và sửa RB-REL-01 theo thời điểm giao dịch. RB-REL-02 ở phần Vỹ còn dùng điều kiện ngày hết hạn chung và cần phối hợp rà soát.
- Đã sửa mâu thuẫn BCNF của `LICH_SU_CHECKIN` tại 3.2.1; ghi FD `MaThietBi -> MaCN` và ngoại lệ giữ dữ liệu ở 3.3. Không phục hồi kết luận mọi bảng đều đạt BCNF từ bản tham khảo.
- Đếm bảng và độ phủ: 3.1 có 38; 4.1 có 37, thiếu bảng chi tiêu tháng; tham khảo còn nhắc 37 và có lược đồ cũ chứa `PHONG_TAP`, `LO_HANG`, `VOUCHER`... không phải danh sách hiện tại.
- Tên cột trong RBTV: đã sửa `ci.MaThe`, `ThoiGianVao`, `dk.LoaiGoi` và giá trị loại gói cũ trong phần 3.4.1.1 của Huy. Các phần 3.4.1.2–3.4.1.4 vẫn còn `MaLich`, `MaDG`, `MaLSDC`, `MaPhieuKho`, `MaVoucher` không khớp 3.1. Voucher hiện qua `MaDoi` và tài khoản `MaTK`, không mặc định có `DOI_VOUCHER.MaHV`.
- Bảng ngoài lược đồ: RB-REL-14 nhắc `HOA_HONG_BUOI_TAP`; 3.3 nhắc `TONG_HOP_DOANH_THU_NGAY`, `TONG_HOP_CHECKIN_GIO`; các bảng này chưa có trong danh sách 38 bảng. Cần xác định là hướng vật lý dự kiến, kết quả truy vấn hay bảng cần đặc tả; không tự thêm vào ERD chính thức.
- NULL còn cần rà soát: `HOI_VIEN.MaNV` cho NULL trái với quy tắc đúng một lễ tân; `HOA_DON.MaNV` NOT NULL trái với hóa đơn online không có nhân viên. Email tùy chọn duy nhất đã được ghi hướng unique filtered index tại 3.2.1 và 4.1.1, chưa triển khai SQL.
- Đã thống nhất miền thẻ tại RB-DOM-03/4.1.1 theo BR-MBR05 (DangHoatDong, Khoa), và Spa dùng DaDat/DaHoanThanh/DaHuy. Các công thức của Huy đã dùng GoiPT/VeSpaLe. Các phần PT, phiếu kho và công thức thuộc phân hệ khác vẫn cần rà soát tên/trạng thái.
- InBody: BR-INB và từ điển bắt buộc gắn buổi đã hoàn thành; dòng quan hệ 46 còn cho phép không gắn buổi. Tên người có quyền nhập trong BR cũng cần khớp mô hình phân quyền thực tế.
- Tiền và thuộc tính suy diễn: kế hoạch đề nghị `DECIMAL(18,0)`, từ điển hiện dùng `(18,2)`; 4.2 nhắc `TongThanhToan`, `TenHang` trong tài khoản, `CHI_TIET_HOA_DON.ThanhTien` trong khi lược đồ hiện tại có tên/cấu trúc khác. Không lấy ví dụ computed column làm script đã có.
- Occupancy: mục 5.4.1 còn gợi ý “Filtered Index khách chưa ra” trái với thiết kế chỉ check-in. Báo cáo lấp đầy phải nêu rõ giả định 1,5 giờ và giới hạn ước lượng.
- Ràng buộc và ma trận: hủy trước 2 giờ cần giờ của `CA_DAY`, không chỉ thuộc tính trong một dòng lịch hẹn; kiểm tra số buổi/tồn kho/điểm trước ghi không nên biến thành bất biến so sánh với số dư sau khi trừ. CN20/CN21 và các bảng chuyên môn/chi tiêu tháng cần được đối soát với danh mục RB và CRUD.
- Yêu cầu môn học: phần phân công đầu báo cáo đang ghi tỷ lệ 30%/40%/30% cho ba giai đoạn, khác tỷ lệ 20%/10%/50%/20% trong PDF. Đề gốc ghi 1 điểm/100.000 VNĐ, báo cáo chọn 1 điểm/1.000 VNĐ; đề mô tả có giờ ra, nhóm chọn chỉ giờ vào. Giữ đúng context thiết kế hiện tại nhưng phải ghi nhận đây là khác biệt cần giải trình/xác nhận, không giả định giảng viên đã duyệt.
- Bản tham khảo có cấu hình máy, framework React/ASP.NET Core/Node.js và câu kết đã hoàn tất tối ưu/website. Chưa có bằng chứng triển khai trong repo; không đưa thành kết quả hay stack đã chọn.
- Các số 500.000 dòng, mốc freeze, mức điểm mong muốn và trạng thái đóng góp đến từ kế hoạch; không mặc định thành tiêu chí đã được giảng viên xác nhận hoặc tiến độ đã đạt.

## Cách tiếp tục phù hợp

- Nếu Huy giao viết phần mới: thêm sườn đúng vị trí trong báo cáo, soạn nội dung đề xuất vào `Tham_Khao.md`; ghi rõ nguồn và phần cần nhóm thẩm định.
- Nếu Huy giao rà soát: ưu tiên các mâu thuẫn ảnh hưởng nghiệp vụ và khóa/NULL trước, rồi PTH/dạng chuẩn, độ phủ bảng, FK và CRUD. Trình bày lỗi có dẫn mục và tác động, tránh sửa lan sang mọi tài liệu.
- Các phần còn chờ thành viên điền rõ nhất là 3.2.2–3.2.5, từ điển của bảng chi tiêu tháng và thông tin đánh giá/minh chứng. Giữ công việc của từng người có thể truy vết.
- Nếu cần check/format sơ đồ: làm trên đúng bản local Huy chỉ định và ghi rõ phạm vi; chỉ đối chiếu bản chính thức khi có bản Drive hoặc bản xuất mới nhất.
- Trước khi chuyển sang giai đoạn 2: nhóm cần thống nhất ngữ nghĩa còn lệch, rồi mới chọn/cài đặt DDL, dữ liệu giả lập, cơ chế đồng thời và benchmark. Chưa có lệnh chạy ứng dụng/test để tiếp tục ngay.
- Mọi cập nhật tiến độ trong file này cần dựa vào thay đổi thật hoặc xác nhận của người dùng. Không tự đánh dấu “đã chốt”, “đã test”, “đã nộp”.

## Nhật ký phiên bàn giao

- 29/10/2026 — v1.0: tạo `AGENTS.md` và `HANDOFF.md`; đọc/đối chiếu tài liệu chính, cấu trúc repo, phần mẫu liên quan và diff local; bổ sung chỉ dẫn của Huy về Drive.
- 29/10/2026 — phiên v1.0 chỉ tạo context, không sửa tài liệu nguồn. Phiên v1.1 sửa báo cáo theo yêu cầu Huy và cập nhật HANDOFF; không sửa đặc tả/kế hoạch/Tham_Khao hay sơ đồ Drive/local, không chạy SQL, không commit/push.
- Kiểm tra của phiên v1.0: 20 liên kết local trong hai file đều tồn tại; không có code fence chưa đóng, bullet lồng hoặc khoảng trắng cuối dòng; `git diff --check` không báo lỗi. Đối chiếu SHA-256 xác nhận 33 file nguồn giữ nguyên nội dung; repo chỉ thêm `AGENTS.md` và `HANDOFF.md`.
- Kiểm tra phiên v1.1: chỉ báo cáo và HANDOFF thay đổi so với đầu phiên; giữ nguyên các phần chuẩn hóa, RBTV và từ điển của thành viên khác cùng chương thiết kế vật lý. Đủ 38 bảng, 55 mã RB, 5 RB ở phần Huy, 7 dòng giải trình phi chuẩn hóa và 9 dòng thuộc tính suy diễn; tiêu đề/mục lục giữ nguyên, code fence và khối công thức cân bằng, không còn tab làm hỏng `\\text`. Chưa xuất PDF hoặc chạy kiểm thử SQL.
