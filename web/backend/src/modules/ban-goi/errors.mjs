import { ApiError } from '../../utils/api-errors.mjs';

// Lỗi nghiệp vụ của sp_LapHoaDonGoi, sp_TaoDangKyGoi (Huy) và 5 thủ tục tra cứu bán gói.
// Chỉ công bố mã đã biết; lỗi khác để errorHandler chung trả 500/503, không lộ câu SQL.
const businessErrors = {
  59001: [403, 'Hóa đơn tại quầy phải có lễ tân lập.'],
  59003: [403, 'Tài khoản không phải lễ tân đang làm việc nên không được lập hóa đơn gói.'],
  59004: [403, 'Lễ tân không công tác tại chi nhánh này hôm nay.'],
  59011: [400, 'Khách vãng lai không được dùng voucher.'],
  59012: [409, 'Voucher không tồn tại. Hãy tải lại danh sách voucher.'],
  59013: [409, 'Voucher không thuộc hội viên này. Hãy tải lại danh sách voucher.'],
  59014: [409, 'Voucher chưa tới thời điểm được dùng.'],
  59015: [409, 'Voucher đã hết hạn sử dụng. Hãy tải lại danh sách voucher.'],
  59016: [409, 'Voucher đã được dùng cho hóa đơn khác. Hãy tải lại danh sách voucher.'],
  59022: [409, 'Hội viên chưa có tài khoản Loyalty nên chưa lập được hóa đơn.'],
  59201: [400, 'Phương thức thanh toán phải là Tiền mặt, Thẻ hoặc VNPay.'],
  59202: [400, 'Kênh bán không hợp lệ.'],
  59203: [400, 'Hóa đơn gói phải gắn hội viên.'],
  59204: [400, 'Hãy chọn ít nhất một gói.'],
  59205: [400, 'Mỗi gói phải có số lượng lớn hơn 0.'],
  59206: [400, 'Hóa đơn Online không có nhân viên lập.'],
  59207: [400, 'Gia hạn Online chỉ thanh toán bằng Thẻ hoặc VNPay.'],
  59208: [403, 'Hóa đơn tại quầy phải có lễ tân lập.'],
  59209: [403, 'Hóa đơn tại quầy phải có chi nhánh.'],
  59210: [404, 'Hội viên không tồn tại.'],
  59211: [409, 'Hóa đơn Online phải thuộc chi nhánh đăng ký của hội viên.'],
  59212: [404, 'Chi nhánh không tồn tại.'],
  59213: [404, 'Có gói không tồn tại. Hãy tải lại danh sách gói.'],
  59214: [400, 'Không gộp vé Spa lẻ với gói tập trong cùng hóa đơn.'],
  59215: [400, 'Mỗi vé Spa lẻ lập một hóa đơn riêng, số lượng 1.'],
  59216: [409, 'Số đăng ký tạo ra không khớp số gói đã bán. Hóa đơn đã được hủy.'],
  52602: [400, 'Mỗi gói chỉ xuất hiện một lần trong hóa đơn.'],
  52603: [400, 'Vé Spa lẻ sai loại, số lượng hoặc kênh bán.'],
  52604: [400, 'Hóa đơn gói phải thuộc một hội viên.'],
  52605: [409, 'Hóa đơn đã có đăng ký. Không tạo trùng.'],
  52606: [400, 'Gia hạn Online cần chọn đăng ký cũ và thuộc chi nhánh của hội viên.'],
  52607: [409, 'Hội viên chưa có thẻ đang hoạt động. Hãy liên hệ quầy lễ tân.'],
  52608: [400, 'Mỗi hóa đơn gia hạn chỉ gồm một gói, số lượng 1.'],
  52609: [409, 'Đăng ký gia hạn phải đúng hội viên, cùng loại gói, đã bắt đầu và chưa hủy.'],
  52610: [409, 'Hội viên còn Trọn gói khác đang hiệu lực. Hãy chọn đăng ký còn hiệu lực đó để gia hạn.'],
  59401: [400, 'Nhập ít nhất 2 ký tự để tìm hội viên.'],
  59402: [404, 'Hóa đơn không tồn tại.'],
  59411: [400, 'Số hóa đơn cần xem phải từ 1 đến 50.'],
  // 59412: lời nhắn SQL có ngày hết hạn Trọn gói hiện tại nên giữ nguyên câu của SQL.
  59412: [409, null],
  59413: [400, 'Mỗi hóa đơn mua mới chỉ gồm một Trọn gói, số lượng 1.'],
  // Hai yêu cầu dùng cùng voucher cùng lúc: unique index UQ_HOA_DON_MaDoi chặn yêu cầu sau.
  2601: [409, 'Voucher vừa được dùng cho hóa đơn khác. Hãy tải lại danh sách voucher.'],
  2627: [409, 'Dữ liệu vừa được ghi bởi yêu cầu khác. Hãy tải lại rồi thử lại.'],
};

export function sqlErrorNumber(error) {
  return error?.number ?? error?.originalError?.info?.number ?? error?.originalError?.number;
}

export function toBanGoiError(error) {
  if (error instanceof ApiError) return error;
  const number = sqlErrorNumber(error);
  const known = businessErrors[number];
  if (!known) return error;
  const message = known[1] ?? (error?.originalError?.info?.message || error?.message);
  return new ApiError(known[0], number, message);
}
