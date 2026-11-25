// ================================================================
// FILE: src/features/ban-goi/api.js
// Phụ trách: Quyên (KB3 — Bán gói dịch vụ, Hóa đơn, Voucher)
// ================================================================
// Đổi USE_MOCK = false và cấu hình BASE_URL để nối backend thực
export const USE_MOCK = true
export const BASE_URL = '/api'

import {
  MOCK_HOI_VIEN, MOCK_GOI_DICH_VU, MOCK_VOUCHER, MOCK_DANG_KY
} from '../../mock'

// Giả lập độ trễ API
const delay = (ms = 350) => new Promise(r => setTimeout(r, ms))

/** sp_TimHoiVienBanGoi — Tìm hội viên theo SĐT / CCCD / Họ tên */
export async function timHoiVien(query) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_HOI_VIEN }
  const res = await fetch(`${BASE_URL}/hoi-vien/tim-kiem?q=${encodeURIComponent(query)}`)
  return res.json()
}

/** sp_DanhSachGoiBan — Lấy danh sách gói bán theo loại */
export async function danhSachGoiBan(loaiGoi = null) {
  await delay()
  if (USE_MOCK) {
    const data = loaiGoi
      ? MOCK_GOI_DICH_VU.filter(g => g.LoaiGoi === loaiGoi)
      : MOCK_GOI_DICH_VU
    return { success: true, data }
  }
  const params = loaiGoi ? `?loaiGoi=${loaiGoi}` : ''
  const res = await fetch(`${BASE_URL}/goi-dich-vu${params}`)
  return res.json()
}

/** sp_DangKyCoTheGiaHan — Danh sách gói hội viên có thể gia hạn */
export async function danhSachGiaHan(maHV) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_DANG_KY.filter(d => d.TrangThai === 'DangHoatDong') }
  const res = await fetch(`${BASE_URL}/hoi-vien/${maHV}/goi-gia-han`)
  return res.json()
}

/** sp_VoucherDungDuoc — Danh sách voucher hợp lệ cho hội viên */
export async function voucherDungDuoc(maHV, tongTien) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_VOUCHER }
  const res = await fetch(`${BASE_URL}/voucher?maHV=${maHV}&tongTien=${tongTien}`)
  return res.json()
}

/** sp_LapHoaDonGoi — Lập hóa đơn thanh toán */
export async function lapHoaDon(payload) {
  await delay(600)
  if (USE_MOCK) {
    return {
      success: true,
      data: {
        MaHD: 47,
        NgayLapVN: new Date().toLocaleDateString('vi-VN'),
        ChiTiet: payload.goiChon.map((g, i) => ({
          TenHang: g.TenGoi, SoLuong: g.SoLuong,
          DonGia: g.GiaTien, ThanhTienDong: g.GiaTien * g.SoLuong,
        })),
        DangKyMoi: [{ MaDK: 8, TenGoi: payload.goiChon[0]?.TenGoi, NgayBatDau: new Date().toISOString().split('T')[0], NgayHetHan: '', SoBuoiTong: null }],
        DiemCong: 120,
        ThanhTien: payload.thanhTien,
      }
    }
  }
  const res = await fetch(`${BASE_URL}/hoa-don/goi`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  })
  return res.json()
}

/** sp_XemHoaDon — Xem chi tiết hóa đơn */
export async function xemHoaDon(maHD) {
  await delay()
  if (USE_MOCK) return { success: true, data: null }
  const res = await fetch(`${BASE_URL}/hoa-don/${maHD}`)
  return res.json()
}
