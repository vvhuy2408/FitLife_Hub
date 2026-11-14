# Task 7 — Vỹ: hoàn thành buổi, InBody và đánh giá

Phiên bản `task7-nghiep-vu-pt-v2`, ngày 14/11/2026, sau merge Task 6 tại `455e59b`. Chủ phần triển khai: Vỹ. Hướng dẫn này mô tả mã SQL, chưa thay cho biên bản review hoặc kết quả tích hợp của nhóm. Nguồn thiết kế là báo cáo hiện hành: BR-PT06, BR-SES01–06, BR-INB01–02, BR-REV02–04, BR-PKG04 và RB-REL-09/10/14; Word giao việc Task 7 là nguồn phạm vi.

## Cài đặt và dữ liệu cần có

Chọn CSDL thử SQL Server 2022, compatibility 160 đã cài schema/FK bằng [Final.sql](../01-schema/Final.sql) hoặc bộ cài tương ứng. Giữ hai unique filtered index chống trùng lịch PT. Cài thủ tục [đặt/hủy Task 6](huong-dan-task6-pt.md), rồi:

1. [sp-hoan-thanh-buoi-pt.sql](sp-hoan-thanh-buoi-pt.sql): `sp_HoanThanhBuoiPT`, `sp_CapNhatTienDoBuoiPT`.
2. [sp-luu-inbody.sql](sp-luu-inbody.sql): `sp_LuuInBody`.
3. [sp-gui-danh-gia-pt.sql](sp-gui-danh-gia-pt.sql): `sp_GuiDanhGiaPT`.

Các file dùng `CREATE OR ALTER`, không tạo dữ liệu nghiệp vụ hoặc xóa dữ liệu cũ. Dùng bộ [quyền Task 7](task7-quyen-pt.sql) và [trigger bảo vệ PT](../05-trigger/task7-bao-ve-pt.sql) theo hướng dẫn bàn giao chung. Thủ tục trong tài liệu này là phần xử lý nghiệp vụ; điểm gọi phải xác thực danh tính và cấp quyền phù hợp trước khi truyền `MaHLV`/`MaHV`. Tự truyền một mã đúng không chứng minh người gọi sở hữu mã đó.

Dữ liệu thử cần có hội viên, PT, ca và đăng ký hợp lệ. Mỹ cung cấp kỳ công tác và đúng một chính sách `GoiPT` cho chi nhánh/ngày tập, `TrangThai = HieuLuc`, `TyLeHoaHong = 10`, `DonGia IS NULL`. Hóa đơn của Quyên phải đúng hội viên và có đúng một dòng theo `(MaHD, MaGoi)`, `SoLuong > 0`. Chi nhánh hóa đơn có thể khác chi nhánh tập khi gia hạn PT giữ quyền tại cơ sở cũ; lịch vẫn phải đúng `DANG_KY_GOI.MaCN`, công tác/chính sách/hoa hồng theo chi nhánh buổi. Giá dùng để tính hoa hồng là `CHI_TIET_HOA_DON.DonGia` một đơn vị gói trước voucher, không nhân `SoLuong`, không lấy giá danh mục mới hoặc tiền sau voucher. Không tự tạo chính sách còn thiếu trong thủ tục hoàn thành.

## Tham số và kết quả

| Thủ tục | Đầu vào | Đầu ra |
| :--- | :--- | :--- |
| `sp_HoanThanhBuoiPT` | `@MaHLV INT`, `@MaLichHen INT`; `@NoiDungTap`, `@GhiChuTienDo NVARCHAR(500)` tùy chọn | `@MaBuoiTap INT OUTPUT`; một dòng chứa mã buổi/lịch/đăng ký, trạng thái lịch, số buổi còn lại, thứ tự hoàn thành, tiền hoa hồng và thời điểm UTC |
| `sp_CapNhatTienDoBuoiPT` | `@MaHLV INT`, `@MaBuoiTap INT`; hai trường nội dung/ghi chú như trên | Một dòng mã buổi/lịch và nội dung sau cập nhật |
| `sp_LuuInBody` | `@MaHLV`, `@MaHV`, `@MaBuoiTap INT`; `@NgayDo DATE`; `@ChieuCao`, `@CanNang`, `@TyLeMo_PBF`, `@KhoiLuongCo_SMM DECIMAL(5,2)`; `@GhiChu NVARCHAR(255)` tùy chọn | `@MaInBody INT INPUT/OUTPUT`; một dòng mã lần đo/buổi/HV/PT, ngày đo, BMI và thao tác `ThemMoi`/`CapNhat` |
| `sp_GuiDanhGiaPT` | `@MaHV`, `@MaBuoiTap`, `@SoSao INT`; `@NhanXet NVARCHAR(500)` tùy chọn | `@MaDanhGia INT OUTPUT`; một dòng mã đánh giá/buổi, sao, nhận xét và thời điểm UTC |

`@MaInBody = NULL` tạo một lần đo mới; truyền mã đã nhận để sửa chính lần đo đó. Một buổi có thể có nhiều lần đo theo schema. Gửi lại yêu cầu thêm với mã NULL sẽ tạo lần đo mới; để sửa hoặc tránh thêm nhầm, điểm gọi phải giữ mã trả về. Không có tham số BMI: thủ tục tính từ chiều cao cm, cân nặng kg và làm tròn hai chữ số thập phân.

Các trường văn bản tùy chọn là toàn bộ giá trị sau cập nhật; truyền NULL sẽ xóa nội dung cũ của trường đó. Điểm gọi phải kiểm tra kiểu và độ dài trước khi gọi SQL: sao là số nguyên 1–5, các chỉ số tối đa hai chữ số thập phân và phù hợp `DECIMAL(5,2)`. SQL có thể chuyển kiểu hoặc cắt chuỗi trước khi vào thân thủ tục; mã lỗi nghiệp vụ không thay được kiểm tra dữ liệu tại API.

## Cách gọi trên dữ liệu thử

Điền mã do bộ seed hoặc kết quả đặt lịch bàn giao. Ví dụ sau dừng khi chưa điền mã, không tự chọn mã trong CSDL:

```sql
DECLARE @MaHLV INT = NULL, @MaHV INT = NULL, @MaLichHen INT = NULL;
DECLARE @MaBuoiTap INT, @MaInBody INT = NULL, @MaDanhGia INT;
DECLARE @NgayDo DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
IF @MaHLV IS NULL OR @MaHV IS NULL OR @MaLichHen IS NULL
    THROW 58990, N'Điền mã PT, hội viên và lịch thử trước khi chạy.', 1;

EXEC dbo.sp_HoanThanhBuoiPT
    @MaHLV = @MaHLV, @MaLichHen = @MaLichHen,
    @NoiDungTap = N'Tập lưng và vai', @GhiChuTienDo = N'Theo dõi kỹ thuật',
    @MaBuoiTap = @MaBuoiTap OUTPUT;

EXEC dbo.sp_LuuInBody
    @MaHLV = @MaHLV, @MaHV = @MaHV, @MaBuoiTap = @MaBuoiTap,
    @NgayDo = @NgayDo, @ChieuCao = 170, @CanNang = 70,
    @TyLeMo_PBF = 20, @KhoiLuongCo_SMM = 30,
    @MaInBody = @MaInBody OUTPUT;

-- Truyền lại cùng mã để sửa lần đo vừa thêm; BMI trở thành 23,88.
EXEC dbo.sp_LuuInBody
    @MaHLV = @MaHLV, @MaHV = @MaHV, @MaBuoiTap = @MaBuoiTap,
    @NgayDo = @NgayDo, @ChieuCao = 170, @CanNang = 69,
    @TyLeMo_PBF = 19, @KhoiLuongCo_SMM = 30,
    @MaInBody = @MaInBody OUTPUT;

EXEC dbo.sp_CapNhatTienDoBuoiPT
    @MaHLV = @MaHLV, @MaBuoiTap = @MaBuoiTap,
    @NoiDungTap = N'Tập lưng và vai', @GhiChuTienDo = N'Đã bổ sung số đo';

-- Ở điểm gọi hội viên đã xác thực; không dùng danh tính PT cho thao tác này.
EXEC dbo.sp_GuiDanhGiaPT
    @MaHV = @MaHV, @MaBuoiTap = @MaBuoiTap, @SoSao = 5,
    @NhanXet = N'Hướng dẫn rõ ràng', @MaDanhGia = @MaDanhGia OUTPUT;
```

Ví dụ chứa cả thao tác PT và hội viên để đối soát bằng tài khoản kiểm thử có quyền; khi ghép API phải gọi từ vai trò tương ứng. Bàn giao `MaBuoiTap` cho Huy thử lịch sử/đánh giá KB7 và Mỹ đối soát hoa hồng. Số BMI và khoản hoa hồng minh họa trong tài liệu là kết quả tính theo thiết kế, không phải số đo hiệu năng hoặc bằng chứng đã chạy trên seed chung.

## Giao dịch, số buổi và hoa hồng

Mỗi thủ tục tự quản lý một transaction. Nếu bên gọi đã có transaction, thủ tục báo lỗi mức 16 bằng `RAISERROR` và không rollback thay bên gọi. Lỗi bên trong transaction được rollback; mã đầu ra tạo mới trở về NULL. Các lỗi hệ thống như deadlock hoặc lỗi trigger được chuyển nguyên lên để điểm gọi ghi nhận và tải lại trạng thái.

Đường hoàn thành khóa dòng `DANG_KY_GOI` bằng `UPDLOCK, HOLDLOCK`, sau đó khóa lịch và đọc lại liên kết. Đặt/hủy và các đường ghi của Task 7 dùng cùng thứ tự này. Lịch phải đúng PT, đang `DaDat`, đúng HV/CN của đăng ký; đăng ký PT hoạt động, đã bắt đầu, còn buổi, không bị giữ chỗ vượt số còn lại. Không cho lịch `DaDat` đã có chi tiết buổi tập đi tiếp. Hai yêu cầu hoàn thành cùng lịch không thể cùng trừ buổi: yêu cầu sau đọc lại trạng thái và bị từ chối.

Trong cùng transaction, thủ tục chuyển lịch `HoanThanh`, thêm một chi tiết, trừ đúng một buổi và ghi một khoản hoa hồng. Khi buổi còn lại về 0, đăng ký chuyển `HetHan` theo BR-PKG04. Nếu bất kỳ bước nào lỗi, cả bốn phần trở về trạng thái trước. Không có trigger trừ buổi thứ hai. Các đường lưu InBody, sửa tiến độ và đánh giá không sửa bộ đếm hoặc hoa hồng.

Hoa hồng dùng `n = SoBuoiTong`, `k = n − SoBuoiConLai_trước + 1`, `p = DonGia` trước voucher. Đặt `C(k) = ROUND(0,10 × p × k / n, 0)` theo cách làm tròn số không âm: từ 0,5 trở lên làm tròn lên. Khoản buổi này bằng `C(k) − C(k−1)`. Mã dùng phép chia nguyên/phần dư trên `DECIMAL(38,0)` để tránh chia số nguyên làm mất lẻ hoặc làm tròn sớm do giảm scale. Ví dụ gói 1.000.000đ/12 buổi cho ba khoản đầu 8.333đ, 8.334đ, 8.333đ; tổng đủ 12 buổi là 100.000đ.

Ngày tập và ngày đo là ngày Việt Nam. `ThoiDiemHoanThanh`, `ThoiGianGhiNhan`, `NgayDanhGia` do các thủ tục này ghi UTC, cắt đến giây. Hoa hồng được gắn với HLV/CN của lịch, tra công tác theo ngày tập; không lấy chi nhánh hiện tại để ghi lại lịch sử. Báo cáo tháng lọc theo `NgayTap` và cộng khoản đã ghi.

## Mã lỗi nghiệp vụ

Bản v2 chuyển các mã Task 7 Vỹ từ `57xxx` sang `58xxx` vì dải cũ trùng Task 6 của Mỹ/Quyên. Ví dụ hoàn thành sai PT từ `57003` thành `58003`, InBody sai PT từ `57105` thành `58105`, đánh giá lặp từ `57206` thành `58206`. Tên/đầu vào SP không đổi; điểm gọi dùng mã số cũ cần cập nhật ánh xạ.

| Mã | Ý nghĩa |
| :--- | :--- |
| `58000` | Thiếu/sai mã PT hoặc lịch |
| `58001–58002` | Lịch/đăng ký không tồn tại hoặc liên kết đổi |
| `58003–58005` | Sai PT, trạng thái lịch không `DaDat`, hoặc sai HV/CN/trạng thái liên kết |
| `58006–58008` | Đăng ký không hợp lệ/hết buổi, giữ chỗ vượt số buổi, hoặc lịch đã có chi tiết bất thường |
| `58009–58011` | Công tác không hợp lệ, chính sách thiếu/trùng/sai, hoặc nguồn hóa đơn/giá thiếu/trùng/sai |
| `58012` | Trùng khóa buổi tập/hoa hồng khi ghi |
| `58030–58034` | Sửa tiến độ: sai đầu vào, buổi thiếu, liên kết đổi, sai PT, hoặc buổi chưa hoàn thành |
| `58100–58102` | InBody: thiếu đầu vào, chỉ số không dương, hoặc BMI sau làm tròn không lưu được trong schema |
| `58103–58104` | InBody: buổi thiếu hoặc liên kết thay đổi |
| `58105–58107` | InBody: sai PT, sai HV, hoặc buổi chưa hoàn thành |
| `58108–58109` | InBody: mã cần sửa không tồn tại hoặc không thuộc đúng PT/HV/buổi |
| `58200–58203` | Đánh giá: sai đầu vào/sao, buổi thiếu hoặc liên kết thay đổi |
| `58204–58206` | Đánh giá: sai hội viên, buổi chưa hoàn thành, hoặc đã đánh giá |

## Giới hạn và điểm cần ghép

- Bộ đếm cũ phải được đối soát trước khi tích hợp. Thủ tục kiểm tra giới hạn số buổi và giữ chỗ, nhưng không khẳng định seed đã chứa đủ toàn bộ lịch sử để chứng minh `SoBuoiConLai = SoBuoiTong − COUNT(buổi hoàn thành)` cho mọi đăng ký.
- Báo cáo hiện quy định điều kiện hoàn thành theo trạng thái `DaDat`, chưa nêu mốc đồng hồ sớm nhất được xác nhận. Bản triển khai này kiểm tra trạng thái và quyền phụ trách; chưa bổ sung quy tắc phải sau giờ bắt đầu/kết thúc ca. Nhóm cần quyết định riêng nếu muốn chặn xác nhận sớm.
- `Final.sql` còn lưu `HOA_HONG_BUOI_TAP.SoTienHoaHong DECIMAL(18,2)` và mặc định `GETDATE()`, trong khi từ điển báo cáo dùng `DECIMAL(18,0)` và UTC. Thủ tục ghi rõ số nguyên VNĐ và thời điểm UTC, không sửa DDL của Mỹ. Phần chính sách trong Final.sql cũng còn rộng hơn báo cáo; thủ tục từ chối chính sách sai, không tự sửa dữ liệu.
- Quyền trực tiếp, trigger bảo vệ liên kết và các đường sửa kỳ công tác/chính sách/giá nguồn cần ghép đồng bộ với Huy, Mỹ và Quyên. Sau khi ghi, không được dùng dữ liệu nguồn mới để tính lại hoặc ghi đè hoa hồng lịch sử. Kiểm thử cô lập không thay cho chạy seed chung hoặc xác nhận review của Huy.
