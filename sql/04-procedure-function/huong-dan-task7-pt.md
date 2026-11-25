# Task 7 — Phần Vỹ: PT, buổi tập, InBody, đánh giá và mục tiêu

Ngày thực hiện ban đầu: 14/11/2026; cập nhật kết quả chạy lại ngày 24/11/2026 (giờ Việt Nam). Phiên bản: `task7-pt-v3`, áp dụng review CN10 của Huy sau bản v2 rà merge Task 6 tại `455e59b`. Đã triển khai và kiểm thử lại trên CSDL cô lập bằng mã hiện có trong working tree; review được chuyển trong chat chỉ xác định thay đổi CN10, chưa phải xác nhận lại toàn bộ Task 7 hoặc tích hợp CSDL chung.

## Phạm vi và nguồn

Nguồn phân công là `Task mức vật lí.docx` tại thư mục cha, phần “Task 7 — Hoàn thiện nghiệp vụ CSDL”, mục Vỹ. Quy tắc thiết kế lấy từ [báo cáo hiện hành](../../docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md), nhất là mục 1.8, BR-PT/SES/INB/REV/GOAL, RB-REL-09/10/14 và từ điển dữ liệu; đối chiếu [đặc tả](../../docs/dac-ta/Dac_Ta_Nghiep_Vu_FitLife_Hub.md) và [Final.sql](../01-schema/Final.sql).

Word còn giao hoàn thiện chuyên môn/chứng chỉ PT. Báo cáo ngày 13/11 đã bỏ nghiệp vụ này tại phần mở đầu mục 2 và BR-PT07; mục 2.2–2.4 và 3.1 còn bản thiết kế cũ. Sau merge, `Final.sql` và `tables-pt.sql` đã bỏ `HLV_CHUYEN_MON`; `CHUYEN_MON` thuộc phần Spa của Huy. Bản Task 7 không cần bảng chứng chỉ; nếu CSDL cũ vẫn còn bảng này thì không tự xóa dữ liệu. `CHINH_SACH_HOA_HONG` vẫn được giữ. Đây không phải kết luận đã đồng bộ toàn bộ sơ đồ/tài liệu.

## Điều chỉnh sau merge Task 6

- `sp_HoanThanhBuoiPT` chấp nhận chi nhánh hóa đơn khác chi nhánh tập khi gia hạn PT. `sp_TaoDangKyGoi` giữ chi nhánh đăng ký PT cũ, còn hóa đơn online thuộc chi nhánh hồ sơ hội viên. Nguồn giá vẫn phải đúng hóa đơn/hội viên/gói; lịch, công tác, chính sách và hoa hồng vẫn phải đúng chi nhánh tập.
- Mã lỗi riêng Task 7 Vỹ chuyển từ `57xxx` sang `58xxx` để tránh trùng mã báo cáo/thanh toán mới của Mỹ/Quyên. Tên và tham số SP giữ nguyên. Bảng ánh xạ mã lỗi phía API hoặc bộ thử dùng mã cũ phải được cập nhật; không sửa mã Task 6 của người khác. Các log/mục bàn giao v1 là lịch sử, không dùng làm bảng mã hiện tại.
- Bộ thử cài thêm các thủ tục/trigger Task 6 thực của Huy, Quyên, Mỹ và Spa trong cùng CSDL GUID; kiểm luồng gia hạn khác chi nhánh, nguồn giá trước voucher và tương tác với danh mục ca Spa. Bộ cài PT vẫn chỉ cài phần PT; bộ cài hệ thống do Quyên ghép.

## Những phần đã làm

Review CN10 ngày 15/11: giữ gói PT còn hiệu lực/còn buổi khả dụng. Với cùng đăng ký và hội viên, cần lịch `DaDat` từ ngày xem với PT hoặc ít nhất một lịch `HoanThanh` với PT đó. Kỳ vọng: Bình có lịch sắp tới → hiện; Chi đã tập, chưa đặt tiếp → hiện; Dũng chỉ có lịch hủy → không hiện.

| Phần của Vỹ trong Word | Sản phẩm và hành vi |
| :--- | :--- |
| Rà đặt/hủy, tranh ca và tranh buổi cuối | Dùng lại hai SP Task 6; chạy lại bộ 51 kiểm tra. Bộ Task 7 chạy thêm hai ca đồng thời trên bản có quyền/trigger mới; đặt/hủy giữ nguyên bộ đếm. |
| Lịch dạy KB6 | `sp_XemLichDayPT`: lọc đúng PT/ngày, trả cả buổi và ghi chú, ngày trống trả tập rỗng. |
| Hoàn thành buổi và hoa hồng | `sp_HoanThanhBuoiPT`: đúng PT, chỉ `DaDat`; cùng transaction đổi lịch, tạo chi tiết, trừ 1 và ghi hoa hồng. Hết buổi chuyển đăng ký `HetHan`. `sp_CapNhatTienDoBuoiPT` sửa nội dung/tiến độ sau buổi. |
| InBody | `sp_LuuInBody`: thêm/sửa đúng bản đo, PT, hội viên và buổi hoàn thành; tính lại BMI; không trừ buổi/ghi lại hoa hồng. |
| Đánh giá KB7 | `sp_GuiDanhGiaPT`: đúng hội viên, buổi hoàn thành, 1–5 sao, tối đa một đánh giá mỗi buổi. |
| CN08/CN09 | Hiệu suất tháng, KPI 90 ngày và hoa hồng đã ghi; quản lý đúng chi nhánh, PT xem của mình; chưa có đánh giá trả NULL. |
| CN10 | Đăng ký PT hợp lệ, còn buổi khả dụng, có lịch `DaDat` với PT từ ngày xem hoặc đã `HoanThanh` với PT trong cùng đăng ký; mỗi dòng là một đăng ký. |
| CN20 | Tạo, sửa, xem mục tiêu của chính hội viên; đối chiếu lần InBody hợp lệ gần nhất. |
| Hồ sơ PT/ca trống | Tra cứu PT đang làm việc, công tác đúng chi nhánh/ngày và ca còn trống, không dùng chuyên môn/chứng chỉ. |
| Quyền | Schema `pt_api`, ba role và ánh xạ database user → hội viên/nhân sự; điểm gọi lấy mã người gọi từ SID, không nhận mã này từ client. |
| Ràng buộc | CHECK trạng thái HLV; 6 trigger bảo vệ lịch/buổi/InBody/đánh giá, nghỉ việc khi còn lịch và ca không chồng/không đổi giờ sau khi có lịch. |
| Chuẩn bị A/B KB2/KB6 | Hai index B có kiểm tra cấu trúc/dấu sở hữu, khôi phục A; đối soát đặt lịch/lịch dạy trên seed nhỏ. Chưa đo hiệu năng hoặc chọn B làm bản cuối. |

## Đối chiếu BR/RB phần Vỹ

Bảng này là đầu vào cho danh sách 67 RB/90 BR do Quyên tích hợp. “Ca liên quan” dẫn hành vi đã kiểm tra, không khẳng định đã thử mọi đường DML/biến thể của một quy tắc. Nguồn mã là báo cáo hiện hành, không dùng mã cũ của đặc tả để thay thế.

| Mã | Nơi thực thi | Ca liên quan và trạng thái |
| :--- | :--- | :--- |
| `BR-PT01`, `BR-PT06`, `BR-SES04`, `RB-REL-02`, `RB-REL-10` | `sp_DatLichHenPT`, `sp_HuyLichHenPT`, `sp_HoanThanhBuoiPT`; khóa MaDK; CHECK số buổi trong DDL | Tranh buổi khả dụng cuối; đặt/hủy không trừ; hoàn thành trừ 1; gọi lại không trừ; đủ 12 buổi về 0/HetHan; lỗi ghi rollback. Giữ quyền lợi gói sau các lần sửa nguồn vẫn cần Huy ghép. |
| `BR-PT02`, `RB-ATT-05`, `RB-TUP-11` | CHECK CA_DAY và `trg_Task7_CaDay`; kiểm tra ca/giờ chi nhánh trong đặt | Ca hợp lệ, ca chồng và sửa giờ ca đã được lịch tham chiếu; bộ Task 6 có các ca từ chối ca/giờ. Chưa chạy đồng thời hai lệnh sửa danh mục ca. |
| `BR-PT03`, `RB-TUP-01`, `RB-TUP-10` | Hai unique filtered index gốc và thủ tục đặt | Tranh cùng PT/ngày/ca; bộ Task 6 thử hội viên đặt hai PT cùng ca. Cả A/B giữ hai index. |
| `BR-PT04`, `BR-PT07`, `RB-DOM-22`, phần đọc `RB-REL-03` | Đặt, tra hồ sơ/ca trống, CHECK trạng thái HLV và trigger nghỉ việc | Sai chức vụ/công tác/chi nhánh; hồ sơ đúng ngày; không nghỉ khi còn lịch tương lai. Không triển khai chứng chỉ đã bị bỏ. Bảo vệ công tác sau khi đổi thuộc phần Mỹ. |
| `BR-PT05`, `RB-REL-15` | `sp_HuyLichHenPT` | Hủy đúng hạn/quá hạn và biên đúng 2 giờ, trễ 100 ns trong bộ Task 6; wrapper hủy đúng hạn trên bản Task 7. |
| `BR-SES01`, `BR-SES03`, `BR-SES05` | Lịch dạy, hoàn thành, sửa tiến độ; UNIQUE MaLichHen của chi tiết; trigger lịch/buổi | Lịch trống/có; sai PT; lịch hủy/hoàn thành; sửa tiến độ đúng PT; đồng thời hoàn thành cùng lịch. |
| `BR-SES02` | `sp_XemHocVienPT` | Giữ đăng ký còn hiệu lực/còn khả dụng; theo review Huy 15/11, cùng đăng ký có DaDat từ ngày xem hoặc HoanThanh với PT. Thử riêng Bình/Chi/Dũng, đồng thời kiểm tra không lan quan hệ sang đăng ký khác. |
| `BR-SES06`, `BR-REV05`, `BR-REV06`, `RB-REL-14` | Hoàn thành, TVF/SP hiệu suất và SP chi nhánh | 12 khoản hoa hồng; giá lúc bán; thiếu/trùng/sai chính sách/giá; tháng và KPI d−89..d; PT/chi nhánh; sau điều chuyển, NULL khi chưa đánh giá. Chính sách/công tác/giá sau giao dịch cần Mỹ/Quyên ghép. |
| `BR-INB01`, `BR-INB02`, `RB-DOM-15`, phần InBody `RB-REL-09` | `sp_LuuInBody`, CHECK chỉ số, trigger InBody | Sai PT/HV, chỉ số không dương, BMI vượt miền, thêm/sửa đúng mã, tự tính lại BMI và không trừ/ghi thêm. Trigger từ chối tạo chi tiết dưới lịch DaDat. |
| `BR-REV02`, `BR-REV03`, `BR-REV04`, `RB-DOM-06`, `RB-TUP-06`, phần đánh giá `RB-REL-09` | SP gửi đánh giá, CHECK sao/UNIQUE MaBuoiTap, trigger và wrapper hội viên | Sai hội viên; sao 0/6; gửi thành công/lần hai; suy đã đánh giá từ dòng tồn tại. Core SQL nhận INT; API phải chặn số sao lẻ trước chuyển kiểu. |
| `BR-REV01` | Lịch sử KB7 do Huy phụ trách | Chưa xác nhận phân quyền toàn bộ điểm gọi lịch sử của Huy. Task 7 Vỹ chỉ bàn giao dữ liệu buổi/InBody/đánh giá và giới hạn mục tiêu của mình; cần kiểm thử KB7 trên bản chung. |
| `BR-GOAL01`, `BR-GOAL02`, `BR-GOAL03`, `BR-GOAL04` | Hai SP mục tiêu, CHECK và wrapper hội viên | Tạo mặc định, sai loại/trạng thái ban đầu, không sửa mục tiêu người khác, cập nhật DatDuoc và xem InBody gần nhất; không tự suy mục tiêu đạt. |
| `RB-DOM-16`, `RB-DOM-05`, `RB-DOM-17`, `RB-REL-17` | CHECK gốc và kiểm đầu vào nghiệp vụ PT | Kiểm tra trạng thái/số buổi/loại đăng ký trong đường đặt/hoàn thành; chưa phải bộ thử DML riêng đầy đủ cho mọi CHECK của schema chung. |

## File và thứ tự cài

Làm việc từ gốc repo, trên CSDL thử do nhóm chọn. Quyên phụ trách dựng schema/seed dùng chung; không chạy phần `CREATE DATABASE FitLifeHubDB` của Final.sql lên CSDL đang có dữ liệu.

Sau schema và FK, chạy [cai-task7-pt.sql](cai-task7-pt.sql) ở SQLCMD mode. File này chỉ đọc các file dưới đây, dừng khi lỗi, không chứa seed hoặc index tối ưu B:

1. [sp-dat-lich-hen-pt.sql](sp-dat-lich-hen-pt.sql), [sp-huy-lich-hen-pt.sql](sp-huy-lich-hen-pt.sql): dùng lại Task 6.
2. [sp-hoan-thanh-buoi-pt.sql](sp-hoan-thanh-buoi-pt.sql), [sp-luu-inbody.sql](sp-luu-inbody.sql), [sp-gui-danh-gia-pt.sql](sp-gui-danh-gia-pt.sql).
3. [task7-truy-van-pt.sql](task7-truy-van-pt.sql), [task7-muc-tieu-pt.sql](task7-muc-tieu-pt.sql).
4. [task7-bao-ve-pt.sql](../05-trigger/task7-bao-ve-pt.sql).
5. [task7-quyen-pt.sql](task7-quyen-pt.sql).

Có thể chạy từng file bằng SSMS nếu không dùng SQLCMD mode. Đã thử cài lại các đối tượng Task 7 mà không đổi dữ liệu; bước thêm CHECK sẽ từ chối nếu trạng thái HLV cũ ngoài miền cho phép, không tự sửa dữ liệu đó. Trigger ca chặn các lần ghi mới; cần rà ca chồng đã tồn tại trong seed trước khi tích hợp.

Tham số, tập kết quả, mã lỗi và EXEC mẫu của từng chức năng:

- [Hoàn thành buổi, tiến độ, InBody và đánh giá](huong-dan-task7-nghiep-vu-pt.md).
- [Truy vấn CN08/09/10/20, hồ sơ và lịch trống](huong-dan-task7-truy-van-pt.md).
- [Đặt/hủy và các mã lỗi Task 6](huong-dan-task6-pt.md).
- [A/B, khôi phục dữ liệu và phạm vi đo](../06-benchmark/huong-dan-task7-ab-pt.md).
- [Bản mô tả KB2/KB6 và nhật ký AI để chọn đưa vào báo cáo](../../docs/bao-cao/Tham_Khao.md): đã cập nhật đúng khu vực tương ứng, chưa điền báo cáo chính.

## Dữ liệu nhỏ và luồng bàn giao

Seed chung cần có chi nhánh hoạt động, nhân sự PT đúng chức vụ, hồ sơ HLV và đúng một kỳ công tác tại ngày tập; hội viên, hóa đơn và đăng ký PT đúng chủ; lịch đúng chi nhánh đăng ký, ca hợp lệ. Hóa đơn không bắt buộc cùng chi nhánh tập khi gia hạn giữ quyền PT cũ. Có thể lấy các mã được bàn giao từ [seed Task 5 PT](../../data-gen/task5-pt.md); bản seed sau merge đã bỏ dữ liệu chứng chỉ PT.

Hoàn thành buổi cần đúng một dòng `CHI_TIET_HOA_DON` theo `(MaHD,MaGoi)`, lấy `DonGia` một đơn vị gói trước voucher, và đúng một chính sách theo chi nhánh/`GoiPT`/ngày tập, `HieuLuc`, `TyLeHoaHong=10`, `DonGia IS NULL`. Mỹ chuẩn bị chính sách; Quyên bảo vệ nguồn hóa đơn; Vỹ từ chối thiếu/trùng/sai nguồn, không tạo chính sách thay Mỹ. Gói 1.000.000đ/12 buổi cho các khoản đầu 8.333đ, 8.334đ, 8.333đ, tổng đủ 12 buổi là 100.000đ.

Luồng ghép: đặt → hoàn thành → lưu InBody → gửi đánh giá → xem lại lịch sử/hiệu suất. Mã `MaLichHen`, `MaBuoiTap`, `MaInBody`, `MaDanhGia` lấy từ OUTPUT hoặc dòng kết quả thật; không hard-code mã fixture vào seed chung. Gửi Huy `MaBuoiTap` để thử đánh giá/lịch sử KB7, Mỹ để đối soát hoa hồng theo ngày tập và chi nhánh buổi; Quyên nhận các SQL cùng thứ tự cài. Chưa có bằng chứng đã chạy luồng này trên seed chung hoặc được hai bạn xác nhận.

## Quyền gọi và định danh

`dbo.sp_*` là lớp nghiệp vụ nội bộ cho điểm gọi tin cậy. Người dùng ít quyền gọi `pt_api.sp_*` cùng tên. Wrapper tự cung cấp `MaHLV`, `MaHV` hoặc `MaNguoiXem` của người gọi. Riêng InBody vẫn nhận `MaHV` của người được đo; SP kiểm tra mã này khớp buổi do PT đó phụ trách.

| Role | Quyền được cấp qua `pt_api` |
| :--- | :--- |
| `flh_task7_hoi_vien` | Đặt/hủy PT, xem hồ sơ/ca trống, gửi đánh giá, tạo/sửa/xem mục tiêu của mình |
| `flh_task7_pt` | Xem lịch/học viên/hiệu suất của mình; hoàn thành, sửa tiến độ và InBody đúng buổi mình phụ trách |
| `flh_task7_quan_ly_pt` | Xem hiệu suất chi nhánh; SP kiểm `QuanLy` đúng `MaCN_HienTai` hoặc `GiamDoc` |

DBA tạo database user, ánh xạ `sys.database_principals.sid` vào `dbo.PT_DANH_TINH_SQL`, rồi thêm đúng role. Bảng này chỉ hỗ trợ phân quyền, không thay mô hình tài khoản ứng dụng. Không tự tạo login, mật khẩu hoặc gán mã thật. Mẫu DBA nằm ở cuối [script quyền](task7-quyen-pt.sql).

Các role bị từ chối đọc/ghi trực tiếp bảng nghiệp vụ PT, đăng ký và bảng ánh xạ; bị từ chối gọi SP `dbo` để giả mã chủ thể. Chuỗi quyền cùng chủ sở hữu `dbo` cho phép wrapper gọi SP nội bộ. Không có `EXECUTE AS OWNER` hoặc cấp quyền gọi helper `sp_DanhTinh` trực tiếp. User thiếu ánh xạ nhận `58500`, hồ sơ PT không hợp lệ `58501`, chức vụ quản lý không hợp lệ `58502`; lỗi SQL `229` biểu thị thao tác chưa được cấp quyền.

Kiểm thử dùng user `WITHOUT LOGIN` ít quyền và `EXECUTE AS USER`, không dùng quyền sysadmin/db_owner để kết luận các ca phân quyền đạt. Mô hình này yêu cầu user SQL riêng cho danh tính thử. API dùng một login chung cần tự xác thực và gắn danh tính ở lớp dịch vụ; không thể dùng ánh xạ một SID để đại diện đồng thời nhiều người. Việc viết/nối API thuộc Task 8.

## Kiểm thử và bằng chứng

Ngày 24/11/2026 (giờ Việt Nam), chạy trực tiếp hai runner dưới đây với `Final.sql`, helper thanh toán và các script nghiệp vụ hiện có trong working tree. Bộ Task 7 đạt 74/74; hồi quy Task 6 đạt 51/51. Fixture voucher dùng `DOI_VOUCHER.GiaTriGiam = 100000`, phù hợp schema hiện tại; không cần ghép file từ ref khác. Hai runner dựng và đã xóa đúng hai CSDL GUID của lượt thử, không nạp hoặc sửa CSDL chung. Đây là kiểm thử trên fixture tổng hợp, chưa phải kết quả seed chung, benchmark hoặc review của nhóm.

Chạy từ gốc repo trên máy có SQL Server 2022 và `sqlcmd`, quyền tạo/xóa CSDL thử, tạo user và đọc DMV:

```powershell
.\scripts\test-task7-pt.ps1 -ServerInstance '.\MSSQL2022'
.\scripts\test-task6-pt.ps1 -ServerInstance '.\MSSQL2022'
```

[test-task7-pt.ps1](../../scripts/test-task7-pt.ps1) dựng schema từ Final.sql trong CSDL GUID riêng, nạp dữ liệu tổng hợp, cài toàn bộ lớp PT cùng các đối tượng Task 6 liên quan và tự xóa đúng CSDL đó. Không sửa dữ liệu chung. Ba bộ SQL được gọi từ runner: [17 assertion truy vấn](../../scripts/test-task7-truy-van-pt.sql), [8 assertion tích hợp thanh toán/PT](../../scripts/test-task7-tich-hop-pt.sql) và [9 assertion tương thích Spa](../../scripts/test-task7-tuong-thich-spa.sql). Bộ truy vấn rollback fixture; hai bộ tích hợp giữ fixture riêng tới khi runner xóa CSDL.

Kết quả Task 7 và hồi quy Task 6 chạy lại ngày 24/11/2026 (giờ Việt Nam), SQL Server 2022 Express `16.0.1220.3`, compatibility `160`:

| Nhóm | Kết quả thực tế |
| :--- | :--- |
| Bộ Task 7 | 74/74 kiểm tra tích hợp đạt trên working tree hiện tại, gồm bản v3 sửa CN10; thử quyền bằng user ít quyền, rollback do lỗi ghi hoa hồng, giá nguồn/chính sách, gọi lại, đủ 12 khoản, InBody, đánh giá, mục tiêu, trigger, guard transaction A/B, cài lại, SQLCMD và ba bộ SQL riêng. [Log đầy đủ](../06-benchmark/ket-qua-task7-pt.txt). |
| Truy vấn | 17/17 assertion trong bộ SQL đạt: 10 kiểm tra cũ đã cập nhật CN10 và 7 kiểm tra thêm cho Bình/Chi/Dũng, cùng đăng ký/sai PT/sai hội viên/đăng ký hủy/hết khả dụng. Các phép tính tháng/KPI, NULL, phạm vi chi nhánh, lịch và hồ sơ vẫn đạt. Một bước trong 74 kiểm tra xác nhận bộ này kết thúc thành công; log in riêng kỳ vọng/thực tế của ba ca Huy nêu. |
| Thanh toán/PT | 8/8 assertion: gia hạn online có CN hóa đơn khác CN tập; voucher 100.000đ trên giá gói 1 triệu, thực trả 900.000đ/Loyalty 900 điểm; đổi giá danh mục sau bán nhưng hoa hồng vẫn 8.333đ; mua hai đơn vị tạo hai đăng ký và không nhân hoa hồng theo SoLuong; InBody/đánh giá và gọi báo cáo Mỹ giữ hoa hồng. Đây là luồng liên phân hệ trên fixture, chưa phải seed chung. |
| Spa/ca chung | 9/9 assertion: đặt/hủy có MaChuyenMon, giữ/thu hồi phân công đúng thời điểm, vé chung đặt lại dịch vụ khác; trigger Vỹ chặn đổi giờ ca chỉ Spa tham chiếu; toàn bộ lịch/buổi/InBody/đánh giá/hoa hồng và bộ đếm PT giữ nguyên. |
| Đồng thời | Hai phiên tranh ca, tranh buổi cuối, hoàn thành cùng lịch; DMV xác nhận cả hai chờ khóa trước giải phóng. Mỗi ca một thành công/một từ chối và trạng thái cuối đúng. |
| A/B nhỏ | B thêm/chạy lại/khôi phục index đúng; giữ unique nghiệp vụ; KB2/KB6 cho cùng kết quả. Khi so KB2 bỏ mã IDENTITY mới sinh, giữ các trường nghiệp vụ và đối soát bộ đếm/giữ chỗ. Chưa thu số thời gian/reads/plan. |
| Hồi quy Task 6 | 51/51 đạt trên bản Task 6 nguyên nguồn, gồm hủy đúng/quá hạn và biên 100 ns. [Log](../06-benchmark/ket-qua-task7-hoi-quy-task6-pt.txt). Bản có trigger/quyền mới đã thử đặt/hủy và hai ca tranh chấp trong bộ Task 7. |

Lượt thử đầu Task 7 dừng vì bộ thử kỳ vọng lỗi AFTER trigger khi xóa buổi đã có dữ liệu con. SQL Server thực tế trả FK `547` trước khi chạy trigger. Đã sửa kỳ vọng đúng với cơ chế SQL Server; dữ liệu vẫn giữ nguyên. Các lượt kết thúc đều đã xóa CSDL thử của mình.

Kiểm tra tĩnh: SQL thực thi qua `TSql160Parser`; PowerShell parse, UTF-8, liên kết thuộc phần sửa, bảng Markdown, code fence, mã BR/RB và `git diff --check`. Bộ cài có 9 đường dẫn `:r` hợp lệ và đã được chạy bằng SQLCMD trong CSDL thử. Mã lỗi SP/trigger riêng Task 7 Vỹ nằm ở dải 58xxx, không trùng dải các thủ tục Task 6 cài chung; bộ thử cũng kiểm tra điểm này.

## Giới hạn cần giữ khi tích hợp

- CN10 áp dụng review Huy ngày 15/11: quan hệ qua lịch sắp tới hoặc buổi đã hoàn thành của đúng đăng ký. Đã từng dạy không làm hiện đăng ký khác, đăng ký hết hiệu lực hoặc hết buổi khả dụng. Schema chưa có bảng phân công PT thường trực.
- Báo cáo chưa quy định thời điểm sớm nhất được xác nhận hoàn thành. SP tuân thủ điều kiện chủ PT/trạng thái; chưa tự thêm quy tắc đồng hồ cho hoàn thành. Đặt và hủy vẫn kiểm tra giờ hệ thống như Task 6.
- Bộ đếm/nguồn seed cũ cần đối soát. Kiểm thử fixture không chứng minh mọi đăng ký của nhóm đã có đủ lịch sử để tái tính `SoBuoiConLai`.
- Trigger và quyền bảo vệ các đường PT nêu trên; chưa chứng minh toàn bộ 67 RB/90 BR của hệ thống. Mỹ cần ghép bảo vệ kỳ công tác/chính sách, Quyên nguồn giá/hóa đơn đã dùng, Huy quyền lợi đăng ký/gói. Khóa `HOLDLOCK` của SP giữ nguồn trong giao dịch hiện tại, không ngăn mọi sửa nguồn sau này của tài khoản đặc quyền.
- DBA có thể gọi DML trực tiếp. Trigger không tự làm trọn giao dịch hoàn thành, xác thực người gửi đánh giá hoặc tính BMI thay SP. Ứng dụng phải gọi lớp đã được cấp quyền; không cấp ghi trực tiếp. Thay ca/cho HLV nghỉ đồng thời có thể phát sinh deadlock: retry toàn giao dịch khi gặp `1205`.
- Chưa cập nhật sơ đồ Drive, báo cáo, Word, Google Docs, Jira, CSDL chung hoặc số đo Task 9. Kết quả ở đây không phải review/xác nhận của nhóm. Bước ghép tiếp theo là Quyên dựng bản chung và Huy/Mỹ đối soát các đầu ra đã nêu.
