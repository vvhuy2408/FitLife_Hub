import { ApiError } from '../../utils/api-errors.mjs';

// Lỗi nghiệp vụ CN12/CN13 (task7-kho-loyalty.sql). Lỗi khác để errorHandler chung trả 500, không lộ câu SQL.
const businessErrors = {
  59501: [404, 'Hội viên không tồn tại.'],
  59502: [409, 'Bạn chưa có tài khoản Loyalty. Hãy liên hệ lễ tân.'],
  59503: [404, 'Ưu đãi không tồn tại. Hãy tải lại danh sách.'],
  59504: [409, 'Ưu đãi không còn mở đổi. Hãy tải lại danh sách.'],
  // 59505: câu SQL có số điểm cần và đang có nên giữ nguyên.
  59505: [409, null],
  59506: [400, 'Hãy chọn ưu đãi cần đổi.'],
  59414: [400, 'Số hóa đơn mỗi trang phải từ 1 đến 50.'],
  59415: [400, 'Số trang phải từ 1 trở lên.'],
  59416: [400, 'Kênh bán phải là Tại quầy hoặc Trực tuyến.'],
  59417: [400, 'Từ ngày không được lớn hơn đến ngày.'],
  59701: [404, 'Hội viên không tồn tại.'],
  59702: [409, 'Bạn chưa có tài khoản Loyalty. Hãy liên hệ lễ tân.'],
  59703: [400, 'Số dòng lịch sử phải từ 1 đến 500.'],
};

export function toLoyaltyError(error) {
  if (error instanceof ApiError) return error;
  const number = error?.number ?? error?.originalError?.info?.number ?? error?.originalError?.number;
  const known = businessErrors[number];
  if (!known) return error;
  return new ApiError(known[0], number, known[1] ?? (error?.originalError?.info?.message || error?.message));
}
