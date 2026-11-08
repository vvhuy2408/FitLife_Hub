# Task 1 — Tạo bảng phần Vỹ

Phụ trách: Trần Thái Vỹ — 24127264. Ngày soạn: 06/11/2026 (UTC+7).

Nguồn: phần quy ước và Task 1 trong `Task mức vật lí.docx` do Vỹ cung cấp tại thư mục cha của repo; [báo cáo hiện tại](../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md), mục 3.1, 3.4, 4.1.2 và 4.2. Phạm vi chỉ gồm cấu trúc bảng và khóa ngoại của Vỹ. Chưa đối chiếu sơ đồ chính thức trên Drive hoặc được Huy review.

## File bàn giao và cách chạy

1. Nhóm tạo/chọn CSDL đích trên SQL Server 2022, chọn đúng CSDL trong SSMS. Hai file không tự tạo database hoặc đặt lệnh `USE` vì chưa có tên database được nhóm xác nhận.
2. Chạy [tables-pt.sql](tables-pt.sql) một lần để tạo 9 bảng. File này chưa có FK nên có thể chạy trước bảng của các thành viên khác.
3. Sau khi nhóm chạy đủ file tạo bảng, chạy [foreign-keys-pt.sql](foreign-keys-pt.sql) để thêm 14 FK, gồm cả FK nội bộ và FK liên phân hệ.

Các file dùng schema `dbo`, có `GO`, chạy được bằng SSMS hoặc `sqlcmd`. Nếu dùng thư viện kết nối để thực thi, phải tách batch tại `GO`. Mỗi file có transaction riêng, rollback khi lỗi và báo lại lỗi; không có lệnh xóa hoặc ghi đè bảng. Không chạy lại trên cấu trúc đã có cùng tên.

| Bảng Vỹ tạo | Khóa chính | Khóa duy nhất ngoài PK |
| :--- | :--- | :--- |
| `CHUYEN_MON` | `MaChuyenMon` | Không |
| `HUAN_LUYEN_VIEN` | `MaHLV` (đồng thời FK đến `NHAN_SU.MaNV`) | Không |
| `HLV_CHUYEN_MON` | `(MaHLV, MaChuyenMon)` | Không |
| `CA_DAY` | `MaCa` | Không |
| `LICH_HEN_PT` | `MaLichHen` | `(MaHLV, NgayTap, MaCa)` và `(MaHV, NgayTap, MaCa)` với lịch chưa hủy |
| `CHI_TIET_BUOI_TAP` | `MaBuoiTap` | `MaLichHen` |
| `CHI_SO_THE_HINH` | `MaInBody` | Không; cho phép nhiều lần đo trong một buổi |
| `DANH_GIA_PT` | `MaDanhGia` | `MaBuoiTap` |
| `MUC_TIEU_TAP_LUYEN` | `MaMucTieu` | Không |

Hai chỉ mục duy nhất có lọc của `LICH_HEN_PT` nằm cùng file tạo bảng để thực thi `RB-TUP-01` và `RB-TUP-10`, kể cả khi có yêu cầu đồng thời. Lịch `HoanThanh` vẫn chiếm ca; chỉ `DaHuy` giải phóng ca. Đây là ràng buộc toàn vẹn của cấu trúc gốc. Chưa thêm index phục vụ tối ưu hiệu năng.

| Bảng đích do thành viên khác tạo | Cột đích | Kiểu | Người phụ trách |
| :--- | :--- | :--- | :--- |
| `NHAN_SU` | `MaNV` | `INT`, PK | Mỹ |
| `CHI_NHANH` | `MaCN` | `INT`, PK | Mỹ |
| `HOI_VIEN` | `MaHV` | `INT`, PK | Huy |
| `DANG_KY_GOI` | `MaDK` | `INT`, PK | Huy |

`CHUYEN_MON` và `CA_DAY` do Vỹ tạo để PT và Spa dùng chung. Các FK từ bảng Spa sang hai bảng này thuộc file của Huy. Bảng hoa hồng thuộc phần Mỹ.

## Lựa chọn cấu trúc và điểm cần đối soát

- Giữ đủ 50 cột, kiểu dữ liệu, `IDENTITY` và tính NULL theo từ điển 4.1.2. Không tự đặt tên chuyên môn hoặc tên ca thành UNIQUE.
- `CA_DAY` có CHECK giờ bắt đầu trước giờ kết thúc, ca đúng 3.600 giây và nằm trong 06:00–21:00 theo `BR-PT02`/`RB-ATT-05`. Các CHECK này không bảo đảm hai dòng ca khác nhau không chồng lấn.
- `HangHLV` giới hạn `Junior`, `Senior`, `Master` theo mô tả ở 4.1.2. Báo cáo chưa liệt kê đủ miền `HUAN_LUYEN_VIEN.TrangThai` hoặc `CHUYEN_MON.LoaiChuyenMon`, nên chưa tự thêm CHECK danh sách cho hai cột này.
- `LICH_HEN_PT.ThoiDiemHuy` phải có khi `DaHuy`, phải NULL khi chưa hủy, theo mô tả 4.1.2. CHECK này chỉ kiểm tra hai cột trên một dòng; hạn hủy hai giờ vẫn cần thủ tục đọc `CA_DAY`.
- Năm chỉ số InBody có CHECK dương theo `RB-DOM-15`; chưa tự thêm ngưỡng trên không có trong báo cáo. `BMI` là `DECIMAL(5,2) NOT NULL` thông thường. Theo mục 4.2, thủ tục nhập InBody sẽ tính `CanNang / (ChieuCao / 100)^2` và làm tròn để lưu; DDL hiện chưa bảo đảm công thức này. Phần Vỹ chưa có computed column được nguồn yêu cầu.
- **Chứng chỉ còn mâu thuẫn:** `BR-PT07` ở 2.1.2.1 bắt buộc `ChungChi` và `NgayCap`, nhưng từ điển 4.1.2 cho phép NULL. Script giữ NULL theo từ điển để bàn giao cấu trúc; đây là lựa chọn triển khai tạm, chưa phải quyết định nhóm. Nếu nhóm chọn bắt buộc, cần đổi cả từ điển và hai cột sang NOT NULL.
- **Hiệu lực PT còn lệch trong công thức:** `RB-REL-02` ở 3.4.1.2 còn so `NgayHetHan >= NgayTap`, trong khi PT theo `BR-PKG03`/4.1.1 có `NgayHetHan = NULL`. Không đưa phép so này vào DDL; thủ tục sau này cần kiểm tra đúng loại gói, trạng thái, ngày bắt đầu, số buổi khả dụng và chi nhánh.
- **Mã RB trong từ điển bị dẫn nhầm:** dòng `MaBuoiTap` của InBody/đánh giá dẫn `RB-REL-04`, trong khi quy tắc đúng là `RB-REL-09`; dòng sao dẫn `RB-DOM-02`, trong khi đúng là `RB-DOM-06`. Script dùng nội dung và mã từ danh mục/đặc tả RB; chưa sửa báo cáo trong tác vụ này.

## Quy tắc chưa được bảo đảm bằng cấu trúc bảng

Các mục sau chỉ liệt kê để bàn giao đúng Task 1; chưa viết thủ tục, trigger hoặc phân quyền:

| Quy tắc | Phần cần xử lý sau |
| :--- | :--- |
| `BR-PT01`, `RB-REL-02` — gói PT đúng hội viên/chi nhánh, còn hiệu lực và đủ buổi khả dụng | Thủ tục đặt lịch kiểm tra và ghi trong cùng transaction; FK đơn chỉ bảo đảm mã tồn tại |
| `BR-PT04`, `RB-REL-03` — PT đang công tác đúng chi nhánh tại ngày tập | Đối chiếu `LICH_SU_DIEU_CHUYEN`, phối hợp Mỹ |
| `BR-SES03–06`, `RB-REL-10` — hoàn thành đúng một lần và trừ đúng một buổi | Cùng transaction đổi `DaDat` sang `HoanThanh`, tạo chi tiết và giảm bộ đếm của Huy; UNIQUE chi tiết chỉ ngăn có hai chi tiết cho một lịch |
| `BR-INB01–02`, `RB-REL-09` — InBody đúng buổi hoàn thành, hội viên và PT | Kiểm tra liên bảng và người nhập; tính/lưu BMI theo mục 4.2 |
| `BR-REV01–03`, `BR-SES01`, `BR-GOAL01` — thao tác đúng người, đúng hồ sơ | Xác thực và phân quyền trong ứng dụng/thủ tục; FK/UNIQUE không xác minh người đang đăng nhập |
| `RB-TUP-11` — các ca khác nhau không chồng lấn | Trigger hoặc thủ tục quản lý danh mục ca có kiểm soát đồng thời; chưa tạo trigger trong Task 1 |
| `BR-PT05`, `RB-REL-15` — chỉ hủy trước ca ít nhất hai giờ | Thủ tục hủy đọc `NgayTap` và `CA_DAY.GioBatDau`, khóa lịch trong transaction và ghi `ThoiDiemHuy` |

`NgayTap`, `NgayDo` và giờ ca là ngày/giờ nghiệp vụ Việt Nam. Hai DEFAULT thời điểm hoàn thành và đánh giá dùng UTC theo `SYSUTCDATETIME()` trong từ điển; `DATETIME2` không lưu múi giờ. Báo cáo chưa quy định rõ múi giờ lưu `ThoiDiemHuy`, nhóm cần thống nhất và chuyển đổi đúng khi viết thủ tục hủy.

## Trạng thái kiểm tra

Đã đối chiếu tĩnh với phần Vỹ trong báo cáo: 9 bảng, 50 cột, 9 PK, 7 IDENTITY, 14 FK, 2 UNIQUE thông thường, 2 unique filtered index, 15 CHECK và 6 DEFAULT. Đã có lượt rà soát AI độc lập; chưa thay thế review của Huy.

Ngày 06/11/2026, đã chạy cấu trúc trên SQL Server 2022 Express local, phiên bản `16.0.1210.3`, trong schema duy nhất ở `tempdb`. Khi kiểm tra, chỉ đổi tiền tố `dbo` sang schema cô lập và tách batch `GO`; bốn bảng đích của Huy/Mỹ được mô phỏng tối thiểu bằng cột PK kiểu INT. Đã xác nhận đủ bảng/cột/khóa, mọi FK được bật và trusted, các DEFAULT, dữ liệu Unicode, cho phép nhiều lần đo mỗi buổi, lịch hủy không chiếm ca và đặt lại sau hủy.

Đã kiểm tra 20 thao tác bị từ chối, gồm trùng ca PT/hội viên, kích hoạt lại lịch hủy vào ca bị chiếm, trùng khóa ghép/chi tiết/đánh giá, sai miền sao/trạng thái/số đo/mục tiêu, ca sai thời lượng/giờ hoạt động, thiếu mốc hủy, mã FK không tồn tại và InBody thiếu buổi tập. Toàn bộ cấu trúc và dữ liệu thử đã rollback; schema kiểm tra không còn tồn tại.

Đây là kiểm tra DDL cô lập, chưa phải ghép thật với script các thành viên, chưa kiểm thử giao dịch đặt/hoàn thành/hủy đồng thời hoặc hiệu năng. Chưa cài các bảng vào CSDL đồ án của nhóm. Khi bàn giao, Huy review phần Vỹ và Quyên ghép bộ script theo quy trình trong file task.
