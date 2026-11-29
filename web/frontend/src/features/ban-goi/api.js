// ================================================================
// FILE: src/features/ban-goi/api.js
// Phụ trách: Quyên (KB3 — Bán gói dịch vụ, Hóa đơn, Voucher)
// ================================================================
// Gọi API thật /api/ban-goi của backend chung bằng token đã kết nối (dùng chung phiên với
// màn check-in). Đặt VITE_HUY_USE_MOCK=true trong .env để xem dữ liệu minh họa.
// Thành công trả { success: true, data }; lỗi ném Error có .code, .status (và .uncertain khi
// chưa biết lệnh ghi đã chạy hay chưa).
import { huyRequest, USE_HUY_MOCK } from '../huy-session'
import { MOCK_HOI_VIEN, MOCK_GOI_DICH_VU, MOCK_VOUCHER, MOCK_DANG_KY } from '../../mock'

export const USE_MOCK = USE_HUY_MOCK

const delay = (ms = 300) => new Promise(r => setTimeout(r, ms))
// Dữ liệu minh họa được đổi sang đúng tên cột SQL để màn hình chỉ xử lý một dạng dữ liệu.
const mockLoai = { PT: 'GoiPT' }
const MOCK_GOI = MOCK_GOI_DICH_VU.filter(g => g.LoaiGoi !== 'Spa').map(g => ({ ...g, LoaiGoi: mockLoai[g.LoaiGoi] || g.LoaiGoi }))
const MOCK_HV = { MaHV: MOCK_HOI_VIEN.MaHV, HoTen: MOCK_HOI_VIEN.HoTen, SDT: MOCK_HOI_VIEN.SDT, CCCD: MOCK_HOI_VIEN.CCCD,
  MaCN: MOCK_HOI_VIEN.MaCN, ChiNhanhDangKy: MOCK_HOI_VIEN.TenCN, CoTheHoatDong: 1, TenHang: MOCK_HOI_VIEN.Hang, DiemHienTai: MOCK_HOI_VIEN.Diem }

/** sp_TimHoiVienBanGoi — SĐT/CCCD đúng hoặc một phần họ tên, tối đa 20 dòng */
export async function timHoiVien(tuKhoa, options) {
  if (USE_MOCK) { await delay(); return { success: true, data: [MOCK_HV] } }
  return huyRequest(`/ban-goi/hoi-vien?tuKhoa=${encodeURIComponent(tuKhoa)}`, options)
}

/** sp_DanhSachGoiBan — TronGoi, GoiPT, VeSpaLe */
export async function danhSachGoiBan(options) {
  if (USE_MOCK) { await delay(); return { success: true, data: MOCK_GOI } }
  return huyRequest('/ban-goi/goi', options)
}

/** sp_DangKyCoTheGiaHan — đăng ký Trọn gói/PT đã bắt đầu, chưa hủy */
export async function danhSachGiaHan(maHV, options) {
  if (USE_MOCK) {
    await delay()
    return { success: true, data: MOCK_DANG_KY.map(d => ({ ...d, LoaiGoi: 'TronGoi', ConHieuLuc: d.TrangThai === 'DangHoatDong' ? 1 : 0 })) }
  }
  return huyRequest(`/ban-goi/hoi-vien/${maHV}/gia-han`, options)
}

/** sp_VoucherDungDuoc — voucher đã đổi, còn hạn, chưa dùng */
export async function voucherDungDuoc(maHV, options) {
  if (USE_MOCK) { await delay(); return { success: true, data: MOCK_VOUCHER } }
  return huyRequest(`/ban-goi/hoi-vien/${maHV}/voucher`, options)
}

/**
 * sp_LapHoaDonGoi rồi sp_XemHoaDon.
 * payload = { maHV, phuongThucTT, danhSachGoi: [{ maGoi, soLuong }], maDoi, maDKGiaHan }
 * Chi nhánh và người lập do backend lấy từ token lễ tân, không gửi từ form.
 */
export async function lapHoaDon(payload, goiTheoMa = {}) {
  if (USE_MOCK) {
    await delay(500)
    const chiTiet = payload.danhSachGoi.map(d => {
      const g = goiTheoMa[d.maGoi] || {}
      return { TenHang: g.TenGoi, SoLuong: d.soLuong, DonGia: g.GiaTien, ThanhTienDong: (g.GiaTien || 0) * d.soLuong }
    })
    const tong = chiTiet.reduce((s, d) => s + d.ThanhTienDong, 0)
    return { success: true, data: { MaHD: 47, NgayLapVN: new Date().toLocaleString('vi-VN'), TongTien: tong, GiamGia: 0, ThanhTien: tong,
      DiemCong: Math.floor(tong / 1000), ChiTiet: chiTiet, DangKyMoi: [], SoDangKyTao: 0 } }
  }
  return huyRequest('/ban-goi/hoa-don', { method: 'POST', body: payload })
}

/** sp_HoaDonCuaHoiVien — hóa đơn gần đây của hội viên tại chi nhánh lễ tân (SCRUM-90) */
export async function hoaDonCuaHoiVien(maHV, options) {
  if (USE_MOCK) { await delay(); return { success: true, data: [] } }
  return huyRequest(`/ban-goi/hoi-vien/${maHV}/hoa-don`, options)
}

/** sp_XemHoaDon — xem lại hóa đơn thuộc chi nhánh của lễ tân */
export async function xemHoaDon(maHD, options) {
  if (USE_MOCK) { await delay(); return { success: true, data: null } }
  return huyRequest(`/ban-goi/hoa-don/${maHD}`, options)
}
