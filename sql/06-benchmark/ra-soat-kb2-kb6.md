# Rà soát sơ bộ KB2/KB6 để Huy review phần Vỹ

Ngày 07/11/2026. Phạm vi: nội dung đề xuất ở mục 2 của [sườn Task 3](https://docs.google.com/document/d/181O7YJMtVcEyHoHdaLj-dUkgFrXYTpSa4t3zQFfEEio/edit), đối chiếu báo cáo hiện hành. Đây là rà soát thiết kế với hỗ trợ AI; chưa phải Vỹ bàn giao bộ chạy thật hoặc xác nhận đã review đạt.

## Nội dung đã có trong sườn

- KB2 đã bao phủ đặt hợp lệ, trùng PT, trùng hội viên, hết buổi khả dụng và hai phiên tranh ca. Sườn phân biệt buổi còn lại với số buổi đã giữ chỗ, không trừ buổi lúc đặt.
- KB6 đã bao phủ xem lịch của chính PT, hoàn thành lần đầu/lặp và InBody đúng/sai điều kiện. Sườn yêu cầu hoàn thành, chi tiết buổi, giảm buổi và hoa hồng cùng transaction.
- Hai session KB2 dùng hai hội viên khác nhau tranh cùng HLV/ngày/ca để tránh nhầm với kiểm tra trùng lịch của một hội viên. Không định sẵn session thắng.

## Nội dung cần Vỹ bổ sung khi bàn giao

- Mỗi ca: dataset, MaHV/MaDK/MaHLV/MaCN/MaCa thật, mốc ngày giờ, câu lệnh gọi thủ tục, mã lỗi/thông báo hoặc output dự kiến, truy vấn đối soát và cách reset. Chưa có dữ liệu thì giữ trạng thái Chưa chạy.
- KB2-TH04: tách hai biến thể, số buổi bằng 0 và số buổi còn lại đã được các lịch DaDat giữ chỗ hết. Khi sửa lịch, phép đếm phải loại chính lịch đang sửa; không dùng điều kiện ngày hết hạn Trọn gói cho PT.
- KB2-TH05: bổ sung lệnh riêng hai session, cách khởi chạy gần đồng thời, trạng thái ca trống trước mỗi lượt, số yêu cầu thành công/từ chối/lỗi/deadlock và truy vấn xác nhận cuối cùng chỉ có một lịch mới. Reset trước mỗi lượt; không kết luận hết tranh chấp chỉ từ một lần chạy.
- KB6-TH01: có dữ liệu của PT khác và người gọi đã xác thực để kiểm tra không lộ lịch; truy vấn trực tiếp bằng quyền quản trị chưa kiểm tra được quyền API.
- KB6-TH02/03: chụp SoBuoiConLai trước/sau, số chi tiết và hoa hồng; hoàn thành lần đầu giảm đúng 1, lặp không giảm thêm. Khi lỗi ghi hoa hồng/thiếu nguồn giá, kiểm tra không có phần lịch/chi tiết/số buổi cập nhật dở. Phối hợp Quyên/Mỹ về dòng gói lúc bán và hoa hồng.
- KB6-TH04/05: tách sai trạng thái buổi, sai hội viên, sai PT và số đo ngoài miền; xác nhận đúng PT của buổi được nhập. BMI phải tính từ số đo của chính lần nhập, làm tròn hai chữ số; không nhận BMI tùy ý từ client. Không tự giới hạn một lần đo mỗi buổi nếu nhóm chưa chốt.

## Cách Huy xác nhận sau khi nhận bài

- Đọc file/lệnh và dữ liệu đầu; chạy lại trong CSDL nhỏ thử; so trạng thái trước/sau và minh chứng, gồm trường hợp thành công/bị từ chối.
- Ghi ngày, phiên bản đã review, nhận xét và phần cần sửa; chỉ ghi Đạt khi bản bàn giao thực tế đáp ứng tiêu chí. Không gửi thông báo hay ký thay người khác từ tài liệu rà soát này.
