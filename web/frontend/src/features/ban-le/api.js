// ================================================================
// FILE: src/features/ban-le/api.js
// Phụ trách: Quyên (CN11 — Bán lẻ sản phẩm tại quầy)
// ================================================================
// Gọi API thật /api/ban-le bằng token nhân viên bán hàng (dùng chung ô kết nối với các màn khác).
// Thành công trả { success: true, data }; lỗi ném Error có .code, .status (.uncertain khi chưa rõ lệnh ghi).
import { huyRequest } from '../huy-session'

/** sp_TraCuuTonKho — sản phẩm và tồn của chi nhánh nhân viên đang công tác */
export function traCuuTonKho({ tuKhoa } = {}, options) {
  const q = tuKhoa ? `?tuKhoa=${encodeURIComponent(tuKhoa)}` : ''
  return huyRequest(`/ban-le/san-pham${q}`, options)
}

/** sp_TimHoiVienBanGoi — SĐT/CCCD đúng hoặc một phần họ tên */
export function timHoiVien(tuKhoa, options) {
  return huyRequest(`/ban-le/hoi-vien?tuKhoa=${encodeURIComponent(tuKhoa)}`, options)
}

/** sp_VoucherDungDuoc — voucher đã đổi, còn hạn, chưa dùng */
export function voucherDungDuoc(maHV, options) {
  return huyRequest(`/ban-le/hoi-vien/${maHV}/voucher`, options)
}

/**
 * sp_LapHoaDonBanLe rồi sp_XemHoaDon.
 * payload = { maHV|null, phuongThucTT, danhSachSP: [{ maSP, soLuong }], maDoi|null }
 * Chi nhánh và người lập do backend lấy từ token, không gửi từ form.
 */
export function lapHoaDonBanLe(payload) {
  return huyRequest('/ban-le/hoa-don', { method: 'POST', body: payload })
}

/** sp_XemHoaDon — hóa đơn thuộc chi nhánh của nhân viên */
export function xemHoaDon(maHD, options) {
  return huyRequest(`/ban-le/hoa-don/${maHD}`, options)
}
