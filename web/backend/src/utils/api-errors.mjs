export class ApiError extends Error {
  constructor(status, code, message) { super(message); this.status = status; this.code = String(code); }
}
const ratingErrors = {
  59300: [400, 'Thông tin hội viên chưa đầy đủ hoặc không hợp lệ.'],
  59301: [400, 'Hội viên phải đủ 16 tuổi vào ngày đăng ký.'],
  59302: [403, 'Lễ tân cần công tác tại chi nhánh đang hoạt động.'],
  59303: [409, 'Chưa cấu hình hạng Silver. Cần liên hệ quản lý hệ thống.'],
  59304: [409, 'SĐT, CCCD hoặc email đã thuộc hội viên khác. Hãy tra cứu hồ sơ trước khi tạo lại.'],
  59310: [400, 'Thao tác thẻ không hợp lệ.'],
  59311: [404, 'Hội viên không tồn tại.'],
  59312: [404, 'Thẻ không thuộc hội viên này. Hãy tải lại danh sách thẻ.'],
  59313: [409, 'Cần thanh toán ít nhất một gói trước khi cấp hoặc mở khóa thẻ.'],
  59314: [409, 'Hội viên đã có thẻ hoạt động. Khóa thẻ cũ trước khi cấp lại hoặc mở thẻ khác.'],
  58200: [400, 'Cần mã hội viên và buổi tập hợp lệ.'],
  58201: [400, 'Số sao phải từ 1 đến 5.'],
  58202: [404, 'Buổi tập không tồn tại.'],
  58203: [409, 'Liên kết buổi tập đã đổi. Hãy tải lại lịch sử.'],
  58204: [403, 'Bạn chỉ được đánh giá buổi tập của mình.'],
  58205: [409, 'Chỉ được đánh giá buổi đã hoàn thành.'],
  58206: [409, 'Buổi tập đã được đánh giá. Hãy tải lại lịch sử.'],
};
export function errorHandler(error, _req, res, next) {
  if (res.headersSent) return next(error);
  let result = error;
  const number = error.number ?? error.originalError?.info?.number;
  if (!(error instanceof ApiError)) {
    if (ratingErrors[number]) result = new ApiError(ratingErrors[number][0], number, ratingErrors[number][1]);
    else if ([2601, 2627].includes(number)) result = new ApiError(409, number, 'Thông tin hội viên hoặc thẻ đã tồn tại. Hãy tra cứu lại trước khi thao tác.');
    else if (error.type === 'entity.parse.failed') result = new ApiError(400, 'INVALID_JSON', 'Dữ liệu JSON không hợp lệ.');
    else if (error.type === 'entity.too.large') result = new ApiError(413, 'PAYLOAD_TOO_LARGE', 'Yêu cầu quá lớn.');
    else if (['ETIMEOUT', 'ESOCKET', 'ECONNCLOSED', 'ENOTOPEN', 'ELOGIN', 'ECONNREFUSED'].includes(error.code))
      result = new ApiError(503, 'SQL_UNAVAILABLE', 'Không nhận được kết quả từ SQL Server. Hãy kiểm tra lại dữ liệu trước khi gửi lại thao tác.');
    else result = new ApiError(500, 'INTERNAL_ERROR', 'Không xử lý được yêu cầu. Hãy kiểm tra lại dữ liệu trước khi gửi lại thao tác.');
  }
  res.status(result.status).json({ error: { code: result.code, message: result.message } });
}
