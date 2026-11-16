# Demo Task 7 — Check-in và lịch sử của Huy

## Chạy toàn bộ demo

Từ gốc repo `FitLife_Hub`, chạy bằng PowerShell có quyền kết nối và tạo CSDL trên SQL Server local:

```powershell
./scripts/test-task7-demo.ps1 -ServerInstance localhost -PtSourceRoot ../FitLife_Hub-task7-tich-hop
```

- `PtSourceRoot` là repo/worktree đang chứa ba thủ tục `sp_HoanThanhBuoiPT`, `sp_LuuInBody`, `sp_GuiDanhGiaPT` và `sql/05-trigger/task7-bao-ve-pt.sql` của Vỹ. Khi các file đã có trong repo hiện tại, truyền `-PtSourceRoot .`.
- Mỗi lượt tạo CSDL mới `FitLife_Task7_Demo_<GUID>`. Loader từ chối tên đã tồn tại. Runner giữ CSDL để kiểm tra lại, không nạp vào CSDL nhóm.
- Seed dùng nguyên bộ nạp chung `nap-task5-chung.ps1`. Ngày lịch PT chọn là hôm qua theo ngày Việt Nam trên SQL Server để có dữ liệu lịch sử; thêm lịch quá khứ của hội viên đối chứng chỉ là chuẩn bị fixture.
- Hoàn thành buổi, lưu InBody và gửi đánh giá đều gọi thủ tục thật. Không INSERT trực tiếp chi tiết buổi, InBody hoặc đánh giá để giả lập kết quả thành công.
- Bốn file `sql/06-benchmark/kb7-*.sql` được đọc và chạy trực tiếp. Runner chỉ gắn tham số hội viên/ngày bằng SQL parameters; khoảng ngày demo bao gồm dữ liệu mới. Các mốc benchmark cố định trong file gốc giữ nguyên.
- Runner lưu transcript, môi trường, SHA-256 nguồn SQL/seed, manifest mã thật, từng bảng kết quả JSON và tổng kết tại thư mục `_artifacts/task7-demo-<GUID>` bên cạnh repo. Có thể chọn nơi lưu bằng `-OutputDirectory`.
- Cả lượt thất bại cũng giữ CSDL/thư mục minh chứng để chẩn đoán. Sửa lỗi rồi chạy lượt mới; không chạy lại từng script ghi trên CSDL đã dùng.

## Các ca đối soát

- KB1 trước/sau mua: gói hết hạn bị từ chối, không ghi log; hóa đơn mua mô phỏng tạo đúng một đăng ký có hiệu lực; quét lại tạo đúng một log đúng hội viên/chi nhánh/cổng. Lịch sử hiển thị log vừa tạo và cả đăng ký cũ/mới.
- KB1 dùng PT: hội viên chỉ có một đăng ký PT, đã bắt đầu, còn buổi và đúng chi nhánh. Phản hồi phải `OK`, log tăng đúng một và khớp mã/thời gian trả về. `SoBuoiConLai` trước/sau bằng nhau.
- PT/đánh giá: A và B mỗi người có một buổi hoàn thành riêng; truy vấn giữ cả buổi chưa đánh giá với `DaDanhGia=0`, thông tin đánh giá NULL, không lẫn chủ lịch.
- InBody: A có một lần đo, B có hai lần đo cùng một buổi; giữ đúng các mã lần đo, cân nặng, BMI và thứ tự. Hai lần đo không làm nhân dòng lịch sử PT.
- Gói: sau hoàn thành buổi, mỗi đăng ký PT còn 11 buổi; check-in trước đó vẫn giữ 12. Hội viên có gói nhưng chưa tập vẫn nhận danh sách đăng ký của mình.
- Rỗng: hội viên tồn tại nhưng chưa có gói/check-in/PT/InBody trả 0 dòng ở cả bốn nhánh. Hội viên có gói mà chưa tập chỉ rỗng ở ba nhánh lịch sử phát sinh.
- Ngày: bản ghi PT/InBody đúng ngày cận dưới được lấy, đúng cận trên bị loại; cửa sổ check-in theo ngày Việt Nam lấy log hôm nay. Mốc cũ kết thúc 01/11 loại dữ liệu PT/InBody mới của demo khi ngày tập từ 01/11 trở đi.
- Đánh giá: xem B chưa đánh giá → A gửi đánh giá buổi B bị từ chối `58204`, dữ liệu giữ nguyên → B gửi 5 sao và nhận xét → xem B vẫn đúng một buổi, `DaDanhGia=1`, đúng thông tin → A chỉ thấy buổi riêng chưa đánh giá → B gửi lặp bị từ chối `58206`, dữ liệu giữ nguyên.
- Các SELECT không đổi dữ liệu nghiệp vụ. Gửi đánh giá không đổi chi tiết buổi, đăng ký/số buổi, hoa hồng, InBody hoặc log check-in. Kết thúc demo không còn transaction mở.

## Phạm vi và giới hạn

- Đây là kiểm thử tích hợp SQL trên seed nhóm và fixture bổ sung trong CSDL thử riêng. Chưa kiểm tra trên CSDL nhóm đang sử dụng.
- Mã hội viên trong runner do người kiểm thử truyền để đối soát bộ lọc và điều kiện đúng chủ của thủ tục. Chưa kiểm tra xác thực API, chống giả mạo `MaHV` ở ứng dụng hoặc hiển thị trình duyệt.
- Thao tác mua gói của KB1 vẫn mô phỏng đầu/chi tiết hóa đơn rồi gọi `sp_TaoDangKyGoi`; chưa phải kiểm thử đầu cuối luồng thanh toán của Quyên.
- Không dùng kết quả này làm bằng chứng hiệu năng. Môi trường/phiên bản engine thực tế nằm trong `moi-truong.json`, compatibility trong `tong-ket.json`.

## Kết quả chạy ngày 16/11/2026

- Lượt cuối đạt 32/32 kiểm tra trên SQL Server 2025 Standard Developer 17.0.1155.3, compatibility 160. Chưa xác nhận trên engine SQL Server 2022.
- CSDL giữ lại: `FitLife_Task7_Demo_9518dcd09c4643bb896f200b5350b8ea`. Hội viên A/B/rỗng lần lượt 1/2/15. Đăng ký PT A/B là 5/6; buổi A/B là 1/2.
- PT/InBody ngày 15/11/2026; cửa sổ demo `[15/11/2026,17/11/2026)`. Cửa sổ check-in sau mua và quét PT hôm nay là `[16/11/2026,17/11/2026)`.
- Tổng kết JSON và transcript nằm trên máy chạy tại `_artifacts/task7-demo-9518dcd09c4643bb896f200b5350b8ea/`, cùng các bảng kết quả trước/sau, manifest và nguồn SHA-256; thư mục này nằm ngoài repo.
