import { ApiError as SharedApiError } from '../../utils/api-errors.mjs';

// Chỉ công bố các lỗi nghiệp vụ đã biết; không trả câu SQL/kết nối ra trình duyệt.
export class ApiError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = String(code);
  }
}

const businessErrors = {
  56000: [400, 'Đặt lịch cần đủ thông tin đăng ký, PT, chi nhánh, ngày và ca.'],
  56002: [404, 'Không tìm thấy đăng ký gói.'],
  56003: [403, 'Đăng ký không thuộc hội viên đang đăng nhập.'],
  56004: [409, 'Đăng ký không có quyền lợi gói PT hợp lệ.'],
  56005: [409, 'Chi nhánh tập phải đúng chi nhánh đăng ký PT.'],
  56006: [409, 'Đăng ký chưa hoạt động hoặc chưa bắt đầu vào ngày tập.'],
  56007: [409, 'Gói không còn buổi khả dụng sau các lịch đang giữ chỗ.'],
  56008: [409, 'PT không có hồ sơ làm việc hợp lệ vào ngày tập.'],
  56009: [409, 'PT không công tác đúng chi nhánh vào ngày tập.'],
  56010: [409, 'Ca tập không hợp lệ hoặc chồng giờ với ca khác.'],
  56011: [409, 'PT đã có người đặt trong ngày và ca này. Hãy tải lại ca trống.'],
  56012: [409, 'Bạn đã có lịch chưa hủy trong ngày và ca này.'],
  56013: [409, 'Ca vừa được đặt bởi yêu cầu khác. Hãy tải lại ca trống.'],
  56014: [409, 'Ca tập nằm ngoài giờ hoạt động của chi nhánh.'],
  56015: [409, 'Ca tập đã bắt đầu hoặc đã qua. Hãy chọn ca khác.'],
  56016: [409, 'Chi nhánh đang ngừng hoạt động.'],
  56100: [400, 'Cần mã lịch hẹn hợp lệ.'],
  56101: [404, 'Lịch PT không tồn tại.'],
  56102: [403, 'Bạn chỉ được hủy lịch PT của mình.'],
  56103: [409, 'Chỉ được hủy lịch đang ở trạng thái đã đặt.'],
  56104: [409, 'Chỉ được hủy trước giờ bắt đầu ca ít nhất hai giờ.'],
  56105: [409, 'Dữ liệu lịch cần được đối soát trước khi hủy.'],
  56106: [409, 'Đăng ký của lịch đã thay đổi. Hãy tải lại lịch.'],
  58000: [400, 'Cần mã lịch hẹn hợp lệ để hoàn thành buổi.'],
  58001: [404, 'Lịch PT không tồn tại.'],
  58002: [409, 'Đăng ký nguồn đã thay đổi. Hãy tải lại lịch.'],
  58003: [403, 'PT chỉ được hoàn thành lịch do mình phụ trách.'],
  58004: [409, 'Lịch đã hủy hoặc đã hoàn thành. Không được xác nhận lại.'],
  58005: [409, 'Lịch không khớp đăng ký nguồn. Cần đối soát dữ liệu.'],
  58006: [409, 'Đăng ký PT không còn quyền lợi hợp lệ để hoàn thành.'],
  58007: [409, 'Số lịch giữ chỗ vượt số buổi còn lại. Cần đối soát dữ liệu.'],
  58008: [409, 'Lịch đã có chi tiết buổi tập. Hãy tải lại trạng thái.'],
  58009: [409, 'Kỳ công tác của PT không hợp lệ tại ngày tập.'],
  58010: [409, 'Chưa có đúng một chính sách hoa hồng hợp lệ cho buổi tập.'],
  58011: [409, 'Nguồn giá hóa đơn không hợp lệ để tính hoa hồng.'],
  58012: [409, 'Buổi tập đã được ghi bởi yêu cầu khác. Hãy tải lại lịch.'],
  58030: [400, 'Cần mã buổi tập hợp lệ để sửa tiến độ.'],
  58031: [404, 'Buổi tập không tồn tại.'],
  58032: [409, 'Liên kết buổi tập đã thay đổi. Hãy tải lại lịch.'],
  58033: [403, 'PT chỉ được sửa tiến độ buổi do mình phụ trách.'],
  58034: [409, 'Chỉ được sửa tiến độ sau khi buổi tập đã hoàn thành.'],
  58100: [400, 'Cần đủ mã hội viên, buổi tập, ngày đo và mã lần đo khi sửa.'],
  58101: [400, 'Các chỉ số InBody phải dương và không vượt 999,99.'],
  58102: [400, 'BMI tính từ chiều cao và cân nặng không lưu được. Hãy kiểm tra chỉ số.'],
  58103: [404, 'Buổi tập không tồn tại.'],
  58104: [409, 'Liên kết buổi tập đã thay đổi. Hãy tải lại lịch.'],
  58105: [403, 'Chỉ PT phụ trách buổi tập được thêm hoặc sửa InBody.'],
  58106: [403, 'Hội viên được đo phải đúng hội viên của buổi tập.'],
  58107: [409, 'Chỉ được lưu InBody sau khi buổi tập đã hoàn thành.'],
  58108: [404, 'Bản ghi InBody cần sửa không tồn tại.'],
  58109: [403, 'Không được đổi PT, hội viên hoặc buổi tập của lần đo.'],
  58300: [400, 'Cần ngày tập để xem lịch dạy.'],
  58301: [404, 'Hồ sơ PT không tồn tại.'],
  58302: [400, 'Tháng hoặc năm báo cáo không hợp lệ.'],
  58303: [400, 'Ngày báo cáo không đủ miền ngày cho KPI 90 ngày.'],
  58304: [403, 'Người xem không có quyền quản lý chi nhánh này.'],
  58305: [409, 'Chi nhánh không tồn tại hoặc đang ngừng hoạt động.'],
  58306: [400, 'Cần đủ thông tin để tra cứu ca trống.'],
  58307: [404, 'Hội viên không tồn tại.'],
  58400: [400, 'Loại mục tiêu, cân nặng hoặc trạng thái không hợp lệ.'],
  58401: [400, 'Mục tiêu mới phải ở trạng thái đang thực hiện.'],
  58402: [404, 'Hội viên không tồn tại.'],
  58403: [404, 'Không tìm thấy mục tiêu thuộc hội viên đang đăng nhập.'],
  58600: [409, 'Lịch đã hoàn thành; không được đổi liên kết hoặc trạng thái.'],
  58601: [409, 'Không được đổi liên kết hoặc thời điểm của buổi đã hoàn thành.'],
  58602: [409, 'Chi tiết buổi tập phải thuộc lịch PT đã hoàn thành.'],
  58603: [409, 'InBody không khớp hội viên, PT hoặc buổi đã hoàn thành.'],
  58604: [403, 'Không được chuyển lần đo sang hội viên, PT hoặc buổi khác.'],
};

export function toApiError(error) {
  if (error instanceof ApiError || error instanceof SharedApiError) return error;
  const number = Number(error?.number ?? error?.originalError?.info?.number);
  const known = businessErrors[number];
  if (known) return new ApiError(known[0], number, known[1]);
  if (number === 1205) return new ApiError(409, 'CONCURRENT_CHANGE', 'Có giao dịch đồng thời. Hãy tải lại trạng thái trước khi thao tác tiếp.');
  if (error?.code === 'ETIMEOUT') return new ApiError(503, 'SQL_TIMEOUT', 'Chưa xác định được kết quả thao tác. Hãy tải lại dữ liệu trước khi gửi lại.');
  if (['ESOCKET', 'ECONNCLOSED', 'ENOCONN', 'ELOGIN', 'ECONNREFUSED'].includes(error?.code)) {
    return new ApiError(503, 'SQL_UNAVAILABLE', 'Kết nối SQL Server bị gián đoạn. Hãy tải lại dữ liệu để kiểm tra kết quả trước khi gửi lại.');
  }
  return new ApiError(500, 'INTERNAL_ERROR', 'Không xử lý được yêu cầu. Hãy tải lại dữ liệu và liên hệ người tích hợp.');
}

export function ptErrorHandler(error, _req, res, _next) {
  const safe = toApiError(error);
  res.status(safe.status).json({ error: { code: safe.code, message: safe.message } });
}
