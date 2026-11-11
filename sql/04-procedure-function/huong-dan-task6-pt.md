# Task 6 — Vỹ: đặt và hủy lịch PT

Phiên bản `task6-pt-v2`, ngày 11/11/2026. Phạm vi theo mục **2. Vỹ — Ưu tiên đặt lịch PT** trong `Task mức vật lí.docx`: triển khai đặt lịch trước, sau đó hủy lịch. Bản v2 bổ sung hai điều kiện theo review Huy do Vỹ chuyển: ca chưa bắt đầu và chi nhánh đang hoạt động. Hoàn thành buổi, InBody, đánh giá và hoa hồng thuộc bước tiếp theo.

## Cài đặt và dữ liệu cần nhận

Chọn CSDL thử của FitLife Hub trên SQL Server 2022, compatibility level 160. Schema/FK cần được cài bằng [Final.sql](../01-schema/Final.sql) hoặc các script bảng/FK tương ứng của nhóm. Không chạy lại Final.sql trên CSDL đã có dữ liệu. Giữ hai unique filtered index `UQ_LICH_HEN_PT_HLV_NgayTap_MaCa` và `UQ_LICH_HEN_PT_HV_NgayTap_MaCa`; đây là ràng buộc chống trùng bắt buộc.

Chạy hai file sau trong CSDL đã chọn. `CREATE OR ALTER` cho phép cập nhật thủ tục, không tự nạp hoặc reset dữ liệu:

1. [sp-dat-lich-hen-pt.sql](sp-dat-lich-hen-pt.sql).
2. [sp-huy-lich-hen-pt.sql](sp-huy-lich-hen-pt.sql).

Dữ liệu thử có thể chuẩn bị bằng [Task 5 phần PT](../../data-gen/task5-pt.md): nhận mã nhân sự/chức vụ/công tác từ Mỹ, mã hội viên/đăng ký PT từ Huy, rồi nạp PT/ca/lịch của Vỹ. Chưa có mã thật thì giữ các mã ở ví dụ dưới là `NULL` và điền từ kết quả bàn giao. Mã trong CSDL kiểm thử tự động chỉ thuộc lượt thử đó.

Điểm gọi tin cậy phải xác thực hội viên và lấy `MaHV` tương ứng trước khi gọi. Hai thủ tục kiểm tra chủ đăng ký/chủ lịch theo mã này; tham số `MaHV` tự nó chưa chứng minh danh tính. Quyền `EXECUTE`, hạn chế ghi trực tiếp và ánh xạ tài khoản vào hội viên cần ghép với cơ chế phân quyền của nhóm.

## Đặt lịch — KB2

```sql
DECLARE @MaHV INT = NULL, @MaDK INT = NULL, @MaHLV INT = NULL;
DECLARE @MaCN INT = NULL, @MaCa INT = NULL, @NgayTap DATE = NULL;
DECLARE @MaLichHen INT;

EXEC dbo.sp_DatLichHenPT
    @MaHV = @MaHV, @MaDK = @MaDK, @MaHLV = @MaHLV,
    @MaCN = @MaCN, @NgayTap = @NgayTap, @MaCa = @MaCa,
    @MaLichHen = @MaLichHen OUTPUT;
```

Thủ tục triển khai BR-PT01–04, BR-PT06, RB-REL-02–03 và chống trùng theo RB-TUP-01/10. Đăng ký phải thuộc hội viên, là `GoiPT`, đang `DangHoatDong`, đúng chi nhánh và đã bắt đầu vào ngày tập. PT phải đang làm việc, có chức vụ `PT` và đúng một khoảng công tác hợp lệ tại ngày tập, thuộc chi nhánh được chọn. Việc xác định công tác dùng lịch sử, không dựa riêng vào `NHAN_SU.MaCN_HienTai`.

Ca phải được khai báo, dài 60 phút trong 06:00–21:00, nằm trong giờ mở cửa chi nhánh và không chồng ca khác; hai ca tiếp giáp được phép. Chi nhánh phải có `TrangThai = HoatDong`; `NgungHoatDong` hoặc trạng thái khác bị từ chối. Kiểm tra ca áp dụng BR-PT02, RB-ATT-05 và RB-TUP-11 tại đường đặt lịch. Thủ tục không nhận giờ tự nhập để tạo ca mới.

Ngay trước INSERT, sau các bước có thể chờ khóa, thủ tục ghép `NgayTap` với `CA_DAY.GioBatDau` và so với giờ hệ thống theo UTC+7. Chỉ được đặt khi thời điểm bắt đầu ca **lớn hơn** giờ hiện tại. Ca ngày trước, ca đã bắt đầu trong hôm nay và đúng mốc bắt đầu đều bị từ chối. So sánh giữ đủ phần lẻ giây (`DATETIME2(7)`), không nhận giờ hiện tại từ phía gọi. Trạng thái chi nhánh được đọc dưới `HOLDLOCK` cùng giờ mở cửa và giữ tới commit.

Trong một transaction, thủ tục khóa dòng `DANG_KY_GOI` bằng `UPDLOCK, HOLDLOCK`, đếm tất cả lịch `DaDat` của đăng ký rồi yêu cầu `SoBuoiConLai > số lịch đang giữ chỗ`. Việc đếm bao gồm mọi ngày/PT. Sau đó thêm một lịch `DaDat`, giữ nguyên `SoBuoiConLai`. Hai yêu cầu cùng đăng ký phải lần lượt qua khóa này kể cả khi chọn hai ca khác nhau. Hai chỉ mục duy nhất tiếp tục bảo vệ PT/hội viên khi các đăng ký khác nhau tranh cùng ca.

Sau commit, kết quả trả một dòng gồm `MaLichHen`, sáu mã/ngày đầu vào, `TrangThai`, `SoBuoiConLai` và `SoLichDangGiuCho`. `MaLichHen OUTPUT` là mã vừa tạo. Lỗi SQL được trả lại sau rollback; bên gọi không được xem việc thiếu phản hồi là bằng chứng giao dịch chưa commit để gửi lại tùy ý.

| Mã lỗi | Điều kiện bị từ chối |
| --- | --- |
| `56000` | Thiếu một trong sáu đầu vào |
| `56002` | Không có đăng ký |
| `56003` | Sai chủ đăng ký |
| `56004` | Sai loại gói hoặc mẫu quyền lợi PT không hợp lệ |
| `56005` | Sai chi nhánh đăng ký |
| `56006` | Đăng ký không hoạt động hoặc chưa bắt đầu vào ngày tập |
| `56007` | Hết buổi khả dụng, kể cả còn buổi nhưng đã giữ chỗ hết |
| `56008` | PT không hợp lệ, nghỉ việc, sai chức vụ hoặc chưa vào làm |
| `56009` | Công tác tại ngày tập bị thiếu, chồng khoảng hoặc sai chi nhánh |
| `56010` | Ca thiếu, sai thời lượng/khung giờ hoặc chồng ca khác |
| `56011` | PT đã có lịch chưa hủy cùng ngày/ca |
| `56012` | Hội viên đã có lịch chưa hủy cùng ngày/ca |
| `56013` | Vi phạm duy nhất khi ghi; thường do yêu cầu khác vừa giữ cùng ca |
| `56014` | Ca ngoài giờ mở cửa chi nhánh |
| `56015` | Ca đã bắt đầu hoặc đã qua, kể cả đúng mốc bắt đầu |
| `56016` | Chi nhánh không tồn tại hoặc không ở trạng thái `HoatDong` |

`HoanThanh` vẫn chiếm ca. Chỉ `DaHuy` giải phóng ca. Thủ tục xét ngày bắt đầu đăng ký so với ngày tập và chỉ nhận ca chưa bắt đầu; không thêm điều kiện hạn tháng cho gói PT hoặc giới hạn tối đa số ngày được đặt trước.

## Hủy lịch

```sql
DECLARE @MaHV INT = NULL, @MaLichHen INT = NULL;
EXEC dbo.sp_HuyLichHenPT @MaHV = @MaHV, @MaLichHen = @MaLichHen;
```

Thủ tục triển khai BR-PT05–06 và RB-REL-15: đúng hội viên của lịch, lịch còn `DaDat`, hủy trước giờ bắt đầu ít nhất hai giờ. Đúng mốc hai giờ vẫn được chấp nhận. Hủy không đòi đăng ký còn hiệu lực/còn buổi và không cộng hoặc trừ số buổi.

Thủ tục dò mã đăng ký, khóa đăng ký trước rồi khóa/đọc lại lịch để cùng thứ tự với đặt lịch. Sau khi chờ khóa và kiểm tra dữ liệu, thủ tục lấy giờ hệ thống `SYSUTCDATETIME()` với đầy đủ phần lẻ giây để so hạn hủy. `NgayTap` và giờ ca là giờ Việt Nam; thời điểm hủy mới được lưu vào `ThoiDiemHuy` theo **UTC**, cắt phần lẻ tới giây để khớp `DATETIME2(0)`. Đây là quy ước của bản triển khai này; cần đối chiếu các dòng hủy cũ khi tích hợp, vì từ điển của cột chưa ghi rõ múi giờ.

Sau commit, trả `MaLichHen`, `TrangThai = DaHuy`, `ThoiDiemHuyUTC`. Gọi lại lịch đã hủy bị từ chối và giữ nguyên thời điểm hủy trước đó.

| Mã lỗi | Điều kiện bị từ chối |
| --- | --- |
| `56100` | Thiếu hội viên hoặc mã lịch |
| `56101` | Không tìm thấy lịch |
| `56102` | Hội viên không sở hữu lịch |
| `56103` | Lịch đã hủy/hoàn thành hoặc không còn `DaDat` |
| `56104` | Muộn hơn hạn hủy hai giờ |
| `56105` | Đăng ký/ca/liên kết dữ liệu không hợp lệ; lịch `DaDat` đã có chi tiết buổi tập |
| `56106` | Mã đăng ký của lịch đổi trong lúc chờ khóa; cần đọc lại dữ liệu |

## Giao dịch và tích hợp

Cả hai thủ tục phải được gọi ngoài transaction của bên gọi. Nếu đang có transaction, thủ tục báo lỗi `50000` trước khi thay đổi dữ liệu; không tự rollback transaction của bên gọi. Mỗi lần gọi hợp lệ tự quản lý commit/rollback, không để transaction mở khi kết thúc.

Các đường sửa lịch/hoàn thành buổi triển khai sau cần khóa cùng `MaDK` trước khi sửa lịch hoặc bộ đếm. Các nguồn kiểm tra PT/công tác/ca/giờ chi nhánh được giữ khóa đọc tới hết giao dịch. Chưa có trigger bảo vệ thay đổi danh mục ca hoặc công tác ngoài đường nghiệp vụ: danh mục ca có thể chứa lỗi từ lệnh ghi trực tiếp, và đường đặt sẽ từ chối ca được chọn bị chồng. Việc sửa công tác sau khi đã đặt lịch còn cần phần bảo vệ lịch bị ảnh hưởng của Mỹ theo RB-REL-03.

Các điều kiện kiểu dữ liệu/FK/unique index vẫn do schema bảo vệ. Hai thủ tục không tạo chỉ mục tăng tốc, partition hoặc thay schema của thành viên khác. Chưa triển khai xác nhận hoàn thành, InBody hoặc hoa hồng; khi làm bước đó phải ghép toàn bộ cập nhật trong cùng transaction.

## Kiểm thử và bàn giao

[test-task6-pt.ps1](../../scripts/test-task6-pt.ps1) tạo CSDL GUID riêng từ DDL thực trong Final.sql, cài hai thủ tục và nạp dữ liệu tổng hợp. Script kiểm tra kết quả mong đợi với kết quả thực tế và đối soát dữ liệu sau lời gọi; cuối cùng chỉ xóa CSDL của chính lượt thử.

```powershell
.\scripts\test-task6-pt.ps1 -ServerInstance '.\SQLEXPRESS'
```

Bộ thử gồm các ca Task 6 bắt buộc, các điều kiện ca/công tác/trạng thái và hủy lịch, rollback khi lỗi ghi, cùng các ca hai phiên tranh buổi cuối/trùng PT/trùng hội viên. Bản v2 bổ sung đặt ca ngày hôm trước, chi nhánh `NgungHoatDong` và các biên thời điểm bắt đầu ca. Các ca biên dùng đồng hồ cố định bằng cách thay duy nhất biểu thức lấy giờ trong bản thủ tục nạp vào CSDL cô lập, rồi khôi phục thủ tục nguồn; chữ ký thủ tục thật không cho bên gọi truyền giờ hệ thống.

Ngày 11/11/2026, bản v2 đã chạy đạt **51/51 kiểm tra** trên SQL Server 2022 Express `16.0.1220.3`, compatibility level 160. Giữ 46 kiểm tra của v1 và thêm 5 kiểm tra: đặt ngày hôm trước bị từ chối `56015`, chi nhánh `NgungHoatDong` bị từ chối `56016`, đúng giờ bắt đầu/sau 100 ns bị từ chối và trước 100 ns được đặt. Các ca từ chối giữ nguyên dữ liệu, không tạo giữ chỗ hoặc đổi bộ đếm.

Ba ca đồng thời vẫn đạt: một thành công/một từ chối, đúng một lịch và số buổi nguyên vẹn. Bộ thử dùng một kết nối thứ ba giữ khóa đăng ký rồi giải phóng để tạo điều kiện chờ có kiểm soát; ghi mốc UTC quanh mỗi EXEC và quan sát `LCK_M_U` qua DMV, bao gồm chuỗi chờ gián tiếp giữa hai phiên. CSDL GUID đã được xóa sau chạy.

Đây là kiểm thử nghiệp vụ trên dữ liệu tổng hợp nhỏ, chưa thay thế số đo KB2 của Task 3. Chưa cài vào CSDL chung, chưa dùng mã Task 5 của nhóm, chưa kiểm tra quyền tại điểm gọi thật hoặc đo hiệu năng. Đã nhận hai ý review Huy qua người dùng; bản sửa chưa được Huy xác nhận lại. Muốn chạy phần quan sát chờ, tài khoản kiểm thử cần quyền đọc DMV của SQL Server.

Để ghép với [bộ chuẩn bị Task 3 phần Vỹ](../06-benchmark/huong-dan-task3-pt.md), dùng chữ ký `sp_DatLichHenPT` ở trên cho KB2 và chụp trạng thái trước/sau. Các khung Task 3 vẫn dừng mặc định; cần điền mã thật và gắn đúng lời gọi trước khi chạy đo. Phần KB6 vẫn chờ thủ tục của bước tiếp theo.
