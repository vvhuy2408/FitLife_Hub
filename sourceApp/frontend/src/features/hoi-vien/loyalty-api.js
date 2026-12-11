// API Loyalty và hóa đơn của hội viên (Quyên, CN12–CN13). Luôn dùng API thật bằng phiên đăng nhập;
// backend lấy MaHV từ phiên nên client không gửi mã hội viên cho các route /loyalty.
import { apiRequest } from '../auth-session'

/** sp_TraCuuLoyaltyHoiVien: TongQuan, ChiTieuThang, LichSuDiem, HoaDon, LichSuHang */
export const getLoyaltyCuaToi = (options, soDong = 50) => apiRequest(`/loyalty/cua-toi?soDong=${soDong}`, options)
/** sp_DanhSachUuDaiDoiDuoc */
export const getUuDaiDoiDuoc = options => apiRequest('/loyalty/uu-dai', options)
/** sp_VoucherDungDuoc: voucher đã đổi, còn hạn, chưa dùng */
export const getVoucherCuaToi = options => apiRequest('/loyalty/voucher', options)
/** sp_DoiDiemLayVoucher */
export const doiVoucher = maUuDai => apiRequest('/loyalty/doi-voucher', { method: 'POST', body: { maUuDai } })

/** sp_TraCuuHoaDonCuaToi: phân trang và lọc trong SQL. loc = { trang, kenhBan, tuNgay, denNgay, tuKhoa } */
export const getHoaDonCuaToi = (loc, options) => {
  const q = new URLSearchParams({ trang: String(loc.trang || 1), soDong: String(loc.soDong || 10) })
  for (const k of ['kenhBan', 'tuNgay', 'denNgay', 'tuKhoa']) if (loc[k]) q.set(k, loc[k])
  return apiRequest(`/loyalty/hoa-don?${q}`, options)
}
/** sp_XemHoaDon: chỉ hóa đơn của chính hội viên */
export const xemHoaDonCuaToi = (maHD, options) => apiRequest(`/ban-goi/hoa-don/${maHD}`, options)

export const money = value => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Number(value) || 0)
export const points = value => `${(Number(value) || 0).toLocaleString('vi-VN')} điểm`
export const NHAN_KENH = { TaiQuay: 'Tại quầy', Online: 'Trực tuyến' }
export const NHAN_PHUONG_THUC = { TienMat: 'Tiền mặt', The: 'Thẻ / ATM', VNPay: 'VNPay' }
