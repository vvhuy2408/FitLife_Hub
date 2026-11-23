export class ApiError extends Error {
  constructor(status, code, message) { super(message); this.status = status; this.code = String(code); }
}
const ratingErrors = {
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
    else if (error.type === 'entity.parse.failed') result = new ApiError(400, 'INVALID_JSON', 'Dữ liệu JSON không hợp lệ.');
    else if (error.type === 'entity.too.large') result = new ApiError(413, 'PAYLOAD_TOO_LARGE', 'Yêu cầu quá lớn.');
    else if (['ETIMEOUT', 'ESOCKET', 'ECONNCLOSED', 'ENOTOPEN', 'ELOGIN', 'ECONNREFUSED'].includes(error.code))
      result = new ApiError(503, 'SQL_UNAVAILABLE', 'Không nhận được kết quả từ SQL Server. Hãy kiểm tra lại dữ liệu trước khi gửi lại thao tác.');
    else result = new ApiError(500, 'INTERNAL_ERROR', 'Không xử lý được yêu cầu. Hãy kiểm tra lại dữ liệu trước khi gửi lại thao tác.');
  }
  res.status(result.status).json({ error: { code: result.code, message: result.message } });
}
