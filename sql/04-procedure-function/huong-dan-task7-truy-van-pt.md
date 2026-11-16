# Task 7 — Truy vấn PT và mục tiêu tập luyện của Vỹ

Phiên bản `task7-truy-van-pt-v2`, cập nhật ngày 15/11/2026 theo review CN10 của Huy do người dùng chuyển. Nguồn là báo cáo hiện hành, mục 1.8, BR-PT07, BR-SES01–02, BR-REV05–06 và BR-GOAL01–04; đối chiếu CN08, CN09, CN10, CN20 trong đặc tả. Dùng SQL Server 2022 và tên/cột thật trong `Final.sql`.

## Cài đặt và quyền gọi

Chọn CSDL thử đã có schema/FK từ [Final.sql](../01-schema/Final.sql), sau đó chạy [task7-truy-van-pt.sql](task7-truy-van-pt.sql) và [task7-muc-tieu-pt.sql](task7-muc-tieu-pt.sql). Có thể cài lại bằng `CREATE OR ALTER`; các file không tạo hoặc xóa dữ liệu nghiệp vụ.

`MaHLV`, `MaHV`, `MaNguoiXem` phải được gắn với danh tính đã xác thực bằng lớp quyền/điểm gọi tin cậy của bộ Task 7. Không cho ứng dụng nhận tùy ý mã chủ thể từ người dùng rồi chuyển xuống SQL. Kiểm tra chủ thể trong thủ tục chỉ đối chiếu dữ liệu với mã đã nhận. Cấp `EXECUTE` cho các điểm gọi phù hợp, không cấp `SELECT` trực tiếp trên `fn_Task7HieuSuatPT` hay bảng nghiệp vụ cho các vai trò PT/hội viên. Tên các chức vụ `QuanLy`, `GiamDoc`, `PT` có căn cứ từ seed chi nhánh hiện có; không cố định số `MaChucVu`.

## Điểm gọi và đầu ra

| Thủ tục | Tham số | Kết quả |
| :--- | :--- | :--- |
| `sp_XemLichDayPT` | `@MaHLV`, `@NgayTap` | Một dòng/lịch của PT trong ngày, gồm hội viên, đăng ký, chi nhánh, ca, trạng thái, buổi còn lại và chi tiết tiến độ nếu có. Có cả lịch hủy để xem lịch sử. Ngày trống trả tập rỗng. |
| `sp_XemHieuSuatCaNhanPT` | `@MaHLV`, `@Nam`, `@Thang`, `@NgayBaoCao = NULL` | Tập 1: số buổi, số đánh giá, điểm tháng, KPI 90 ngày, hoa hồng tháng và số buổi thiếu hoa hồng hợp lệ. Tập 2: số buổi và hoa hồng tháng theo chi nhánh diễn ra buổi. |
| `sp_XemHieuSuatPTChiNhanh` | `@MaNguoiXem`, `@MaCN`, `@Nam`, `@Thang`, `@NgayBaoCao = NULL` | Cùng các chỉ số hiệu suất nhưng chỉ từ buổi tại `MaCN`. Người xem phải là `QuanLy` có `MaCN_HienTai` đúng chi nhánh, hoặc `GiamDoc`. Có PT hiện tại của chi nhánh và PT đã chuyển đi nhưng có số liệu trong kỳ. |
| `sp_XemHocVienPT` | `@MaHLV`, `@NgayXem = NULL` | Một dòng/đăng ký PT đang hoạt động, đã bắt đầu, còn buổi khả dụng; cùng đăng ký và hội viên phải có lịch `DaDat` của chính PT từ ngày xem trở đi hoặc ít nhất một lịch `HoanThanh` với PT đó. Trả cả `SoBuoiConLai`, số lịch giữ chỗ và `SoBuoiKhaDung`. |
| `sp_TraCuuHoSoPT` | `@MaCN`, `@NgayTap` | Hồ sơ công khai gồm mã, họ tên, hạng, trạng thái, chi nhánh, ngày; PT đang làm việc, đúng chức vụ và có đúng một kỳ công tác tại ngày tra cứu. Không trả CCCD, SĐT, lương hoặc chuyên môn/chứng chỉ. |
| `sp_TraCuuLichTrongPT` | `@MaHV`, `@MaCN`, `@NgayTap`, `@MaHLV = NULL` | Các cặp PT/ca tương lai tại chi nhánh hoạt động, đúng công tác/giờ mở cửa, ca không chồng danh mục, không vướng lịch chưa hủy của PT hoặc hội viên. |
| `sp_LuuMucTieuTapLuyen` | `@MaHV`, `@LoaiMucTieu`, `@CanNangMucTieu = NULL`, `@HanHoanThanh = NULL`, `@TrangThai = N'DangThucHien'`, `@MaMucTieu = NULL OUTPUT` | Mã NULL tạo mục tiêu mới; mã có sẵn cập nhật toàn bộ các trường tùy chọn của mục tiêu đúng hội viên. Trả mã qua OUTPUT và một dòng mục tiêu sau ghi. |
| `sp_XemMucTieuTapLuyen` | `@MaHV` | Tập 1: các mục tiêu của hội viên. Tập 2: tối đa một lần đo InBody gần nhất, đúng hội viên/PT của buổi hoàn thành. |

Với `sp_LuuMucTieuTapLuyen`, NULL ở cân nặng/hạn nghĩa là xóa thông tin tùy chọn hiện tại khi cập nhật. Mục tiêu mới bắt buộc `DangThucHien`; mục tiêu đã có nhận `DangThucHien`, `DatDuoc` hoặc `Huy`. Thủ tục không đổi chủ mục tiêu, không suy kết quả đạt từ InBody và không trừ buổi/ghi hoa hồng. Thủ tục ghi quản lý transaction riêng, từ chối transaction đang mở của bên gọi.

## Cách tính và các giới hạn cần review

- Chỉ tính hiệu suất khi đồng thời có lịch `HoanThanh` và chi tiết buổi. Tháng lọc theo `LICH_HEN_PT.NgayTap`; KPI lọc ngày tập từ ngày báo cáo trừ 89 đến ngày báo cáo, bao gồm hai đầu. Đánh giá gửi sau tháng vẫn thuộc tháng của ngày tập. Không có đánh giá thì điểm là NULL, số đánh giá bằng 0.
- Hoa hồng tháng cộng khoản đã ghi trong `HOA_HONG_BUOI_TAP`, liên kết đúng buổi/PT/chi nhánh. Không tính lại từ giá hiện tại hoặc `CHINH_SACH_HOA_HONG`. Nếu thiếu khoản hợp lệ, cột `SoBuoiThieuHoaHongThang`/`SoBuoiThieuHoaHong` tăng để người đọc biết tổng chưa đủ; tổng 0 không khẳng định các buổi đã được hạch toán đầy đủ. Các báo cáo là chỉ đọc, chưa chốt lương.
- Theo review Huy ngày 15/11, CN10 xác định quan hệ qua lịch của đúng `MaDK`, `MaHV`, `MaHLV`: có `DaDat` từ ngày xem hoặc đã `HoanThanh` ít nhất một buổi. Chỉ có lịch `DaHuy` thì không đủ điều kiện. Hội viên từng tập với PT vẫn xuất hiện khi chưa đặt lịch tiếp, nếu chính đăng ký đó còn hiệu lực và còn buổi khả dụng. Lịch thuộc đăng ký khác không tạo quyền xem cho đăng ký đang xét. Schema không có bảng phân công PT thường trực; truy vấn áp dụng đúng quan hệ lịch này.
- `SoBuoiKhaDung = SoBuoiConLai − COUNT(lịch DaDat của toàn đăng ký)`, kể cả lịch với PT khác và lịch quá ngày chưa xử lý. Chỉ trả khi giá trị lớn hơn 0, theo BR-SES02. `@NgayXem` chỉ lọc ngày bắt đầu/quan hệ lịch, các bộ đếm vẫn là dữ liệu hiện tại; đây không phải ảnh chụp lịch sử ở ngày xem.
- Các truy vấn phục vụ tra cứu, không giữ chỗ. Kết quả ca trống có thể thay đổi trước khi đặt; `sp_DatLichHenPT` kiểm tra lại quyền lợi, công tác, trạng thái và tranh chấp trong transaction. Tra cứu ca trống chưa chứng minh hội viên có gói đủ điều kiện để đặt.
- Báo cáo có hai tập kết quả là hai câu SELECT. Với mức cô lập mặc định, giao dịch khác có thể ghi giữa hai tập. Khi đối soát một lượt đo cần dùng bộ dữ liệu tĩnh hoặc môi trường cô lập; chưa cấu hình snapshot isolation cho CSDL chung.
- Theo cập nhật ngày 13/11/2026 của báo cáo, không triển khai quản lý chuyên môn/chứng chỉ HLV dù Word Task 7 còn nhắc. `Final.sql` sau merge đã bỏ `HLV_CHUYEN_MON`, chuyển `CHUYEN_MON` cho Spa; các truy vấn PT không phụ thuộc hai bảng này. Nếu CSDL cũ còn bảng chứng chỉ thì không tự xóa. Bản đặc tả CN09 còn nói tra chính sách theo hiệu lực; truy vấn ở đây theo BR-REV06 và RB-REL-14 mới hơn, dùng khoản hoa hồng đã ghi.

Các tham số ngày mặc định lấy ngày Việt Nam bằng `SYSUTCDATETIME()+7`. `NgayTap`, `NgayDo`, hạn mục tiêu là ngày nghiệp vụ Việt Nam; không tự chuyển múi giờ lần nữa. Cho phép tháng 1–12 và năm 1–9999; ngày báo cáo sớm hơn 31/03/0001 bị từ chối vì không đủ miền lưu cửa sổ 90 ngày.

## Mã lỗi

Sau merge Task 6, mã lỗi riêng Task 7 Vỹ chuyển từ `57xxx` sang `58xxx`; bảng dưới là mã hiện hành. Tên/tham số/tập kết quả SP giữ nguyên.

| Mã | Ý nghĩa |
| :--- | :--- |
| `58300` | Thiếu PT/ngày xem lịch. |
| `58301` | Không có hồ sơ PT. |
| `58302` | Năm/tháng không hợp lệ. |
| `58303` | Ngày báo cáo không đủ miền DATE để tính 90 ngày. |
| `58304` | Người xem không có quyền quản lý chi nhánh yêu cầu. |
| `58305` | Chi nhánh không tồn tại; tra cứu hồ sơ/ca còn yêu cầu chi nhánh hoạt động. |
| `58306` | Thiếu đầu vào tra cứu hồ sơ/ca. |
| `58307` | Hội viên tra cứu lịch không tồn tại. |
| `58400` | Hội viên/loại mục tiêu/cân nặng/trạng thái không hợp lệ. |
| `58401` | Tạo mới với trạng thái khác `DangThucHien`. |
| `58402` | Hội viên không tồn tại. |
| `58403` | Mục tiêu không tồn tại hoặc sai chủ. |

Lỗi transaction đang mở dùng `RAISERROR` mức 16 như thủ tục Task 6; không rollback giao dịch của bên gọi. Lỗi chuyển đổi/độ dài/kiểu dữ liệu phát sinh trước phần thân thủ tục có thể là mã SQL Server, cần lớp API xử lý cùng lỗi SQL.

## Lệnh mẫu và ca đối soát

Điền mã thật từ seed thử; các biến NULL dưới đây là chỗ điền, không phải mã dữ liệu đã được bàn giao.

```sql
DECLARE @PT INT = NULL, @HV INT = NULL, @CN INT = NULL, @QuanLy INT = NULL;
DECLARE @Ngay DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
IF @PT IS NULL OR @HV IS NULL OR @CN IS NULL OR @QuanLy IS NULL
    THROW 58306, N'Điền mã thật từ seed thử trước khi chạy ví dụ.', 1;
EXEC dbo.sp_XemLichDayPT @MaHLV = @PT, @NgayTap = @Ngay;
EXEC dbo.sp_XemHocVienPT @MaHLV = @PT, @NgayXem = @Ngay;
DECLARE @Nam INT = YEAR(@Ngay), @Thang INT = MONTH(@Ngay);
EXEC dbo.sp_XemHieuSuatCaNhanPT @MaHLV = @PT, @Nam = @Nam, @Thang = @Thang, @NgayBaoCao = @Ngay;
EXEC dbo.sp_XemHieuSuatPTChiNhanh @MaNguoiXem = @QuanLy, @MaCN = @CN,
    @Nam = @Nam, @Thang = @Thang, @NgayBaoCao = @Ngay;
DECLARE @MaMucTieu INT = NULL;
EXEC dbo.sp_LuuMucTieuTapLuyen @MaHV = @HV, @LoaiMucTieu = N'Giữ dáng',
    @CanNangMucTieu = 65, @MaMucTieu = @MaMucTieu OUTPUT;
EXEC dbo.sp_LuuMucTieuTapLuyen @MaHV = @HV, @LoaiMucTieu = N'Giữ dáng',
    @CanNangMucTieu = 65, @TrangThai = N'DatDuoc', @MaMucTieu = @MaMucTieu OUTPUT;
EXEC dbo.sp_XemMucTieuTapLuyen @MaHV = @HV;
```

Kiểm tra khi tích hợp: lịch ngày có dữ liệu/ngày trống; PT và hội viên khác nhau; quản lý khác chi nhánh; tháng có buổi hoàn thành, buổi hủy và đánh giá ở biên d−89/d−90; PT chuyển chi nhánh; buổi thiếu hoa hồng hợp lệ; đăng ký còn buổi nhưng đã giữ chỗ hết; mục tiêu không có cân nặng/hạn, cập nhật và hủy, sai chủ và sai miền. Kiểm thử quyền thật cần SQL USER/role đã gắn đúng danh tính; gọi SP bằng dbo với mã lọc không chứng minh quyền của người dùng.

Kết quả kiểm tra thực tế của bộ Task 7 được ghi trong hướng dẫn bàn giao chung sau lượt chạy. Tài liệu này mô tả hợp đồng và điều kiện đối soát, không tự xác nhận đã chạy trên seed chung hoặc đã được nhóm review.
