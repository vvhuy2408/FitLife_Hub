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

/**
 * sp_LapPhieuKho — CN17 lập phiếu nhập/điều chỉnh kho.
 * payload = { loaiPhieu: 'Nhap'|'DieuChinh', lyDo?, danhSach: [{ maSP, soLuong }] }
 * Chi nhánh và người lập do backend lấy từ phiên đăng nhập.
 */
export function lapPhieuKho(payload) {
  return huyRequest('/ban-le/phieu-kho', { method: 'POST', body: payload })
}

/** sp_TraCuuPhieuKho — phiếu kho chi nhánh đang công tác; lọc ngày (YYYY-MM-DD), loại, mã phiếu. */
export function traCuuPhieuKho({ tuNgay, denNgay, loaiPhieu, maPhieu } = {}, options) {
  const q = new URLSearchParams()
  for (const [k, v] of Object.entries({ tuNgay, denNgay, loaiPhieu, maPhieu })) if (v !== undefined && v !== null && v !== '') q.set(k, v)
  const s = q.toString()
  return huyRequest(`/ban-le/phieu-kho${s ? '?' + s : ''}`, options)
}

/** sp_BaoCaoTonKho — CN15; maCN chỉ giám đốc gửi, quản lý dùng chi nhánh của phiên. */
export function baoCaoTonKho({ maCN, maDM, nguongSapHet } = {}, options) {
  const q = new URLSearchParams()
  if (maCN !== undefined) q.set('maCN', maCN)
  if (maDM !== undefined) q.set('maDM', maDM)
  if (nguongSapHet !== undefined) q.set('nguongSapHet', nguongSapHet)
  const s = q.toString()
  return huyRequest(`/ton-kho/bao-cao${s ? '?' + s : ''}`, options)
}
