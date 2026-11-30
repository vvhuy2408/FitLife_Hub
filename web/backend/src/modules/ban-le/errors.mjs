import { ApiError } from '../../utils/api-errors.mjs';
import { sqlErrorNumber, toBanGoiError } from '../ban-goi/errors.mjs';

// Lỗi riêng của bán lẻ (591xx, 596xx); voucher, người lập, hội viên dùng chung bảng mã của bán gói.
const businessErrors = {
  59003: [403, 'Tài khoản không phải nhân viên bán hàng đang làm việc nên không được lập hóa đơn bán lẻ.'],
  59004: [403, 'Nhân viên bán hàng không công tác tại chi nhánh này hôm nay.'],
  59101: [400, 'Phương thức thanh toán phải là Tiền mặt, Thẻ hoặc VNPay.'],
  59102: [400, 'Hãy chọn ít nhất một sản phẩm.'],
  59103: [400, 'Mỗi dòng phải có sản phẩm và số lượng lớn hơn 0.'],
  59104: [404, 'Chi nhánh không tồn tại.'],
  59105: [404, 'Hội viên không tồn tại.'],
  59106: [409, 'Có sản phẩm không tồn tại. Hãy tải lại danh sách sản phẩm.'],
  59108: [409, 'Số dòng tồn kho được trừ không khớp. Hóa đơn đã được hủy, hãy thử lại.'],
  59601: [404, 'Chi nhánh không tồn tại.'],
  59602: [403, 'Chỉ nhân viên bán hàng đang công tác tại chi nhánh mới xem được tồn kho của chi nhánh đó.'],
  59603: [404, 'Danh mục sản phẩm không tồn tại.'],
  // CN17 phiếu kho
  59611: [400, 'Loại phiếu phải là Nhập kho hoặc Điều chỉnh.'],
  59612: [400, 'Phiếu điều chỉnh bắt buộc ghi lý do.'],
  59613: [400, 'Phiếu kho phải có ít nhất một dòng sản phẩm.'],
  59614: [400, 'Mỗi dòng phiếu phải có sản phẩm và số lượng.'],
  59615: [400, 'Số lượng nhập kho phải lớn hơn 0.'],
  59616: [400, 'Số lượng điều chỉnh phải khác 0.'],
  59617: [400, 'Mỗi sản phẩm chỉ xuất hiện một dòng trong một phiếu.'],
  59618: [404, 'Chi nhánh không tồn tại.'],
  59619: [409, 'Có sản phẩm không tồn tại. Hãy tải lại danh sách sản phẩm.'],
  59620: [403, 'Chỉ nhân viên bán hàng đã vào làm được lập phiếu kho.'],
  59621: [403, 'Nhân viên không công tác tại chi nhánh này hôm nay nên không lập được phiếu kho.'],
  59623: [409, 'Số dòng tồn kho được cập nhật không khớp. Phiếu đã được hủy, hãy thử lại.'],
  59631: [400, 'Khoảng ngày không hợp lệ: từ ngày không được sau đến ngày, tối đa 366 ngày.'],
  59632: [400, 'Loại phiếu phải là Nhập kho hoặc Điều chỉnh.'],
  59633: [403, 'Chỉ nhân viên bán hàng đang công tác tại chi nhánh mới xem được phiếu kho của chi nhánh đó.'],
  59634: [404, 'Chi nhánh không tồn tại.'],
  // CN15 báo cáo tồn kho
  59801: [400, 'Ngưỡng sắp hết phải không âm.'],
  59802: [404, 'Chi nhánh không tồn tại.'],
  59803: [403, 'Chỉ quản lý chi nhánh hoặc giám đốc được xem báo cáo tồn kho.'],
  59804: [403, 'Quản lý chỉ xem tồn kho của chi nhánh mình đang công tác.'],
  59805: [404, 'Danh mục sản phẩm không tồn tại.'],
};

export function toBanLeError(error) {
  if (error instanceof ApiError) return error;
  const number = sqlErrorNumber(error);
  // 59107: giữ chi tiết từ SQL (MaSP, cần, còn) để màn hình đổi mã sang tên sản phẩm.
  if (number === 59107) {
    const raw = String(error.message || '').replace(/\s*\(RB-REL-06\)/, '');
    const detail = /^Không đủ tồn kho: MaSP \d+ cần \d+, còn \d+(; MaSP \d+ cần \d+, còn \d+)*$/.test(raw) ? raw : 'Không đủ tồn kho.';
    return new ApiError(409, 59107, detail.replace(/\.$/, '') + '. Hãy giảm số lượng hoặc tải lại tồn kho.');
  }
  // 59622: giữ chi tiết sản phẩm nào bị âm tồn để màn hình đổi mã sang tên.
  if (number === 59622) {
    const raw = String(error.message || '').replace(/\s*\(RB-DOM-09\)/, '');
    const detail = /^Điều chỉnh làm tồn kho âm: MaSP \d+ còn \d+, giảm \d+(; MaSP \d+ còn \d+, giảm \d+)*$/.test(raw) ? raw : 'Điều chỉnh làm tồn kho âm.';
    return new ApiError(409, 59622, detail + '. Phiếu không được ghi.');
  }
  const known = businessErrors[number];
  return known ? new ApiError(known[0], number, known[1]) : toBanGoiError(error);
}
