import { apiRequest, USE_API_MOCK } from '../auth-session'
import { MOCK_DANG_KY, MOCK_CHECK_IN_LOG, MOCK_BUOI_TAP, MOCK_INBODY } from '../../mock'
export const USE_MOCK = USE_API_MOCK
const params = (tuNgay, denNgay) => new URLSearchParams({ tuNgay, denNgay })
function mockRegistrations() {
  const today = new Date(Date.now() + 7 * 3600000).toISOString().slice(0, 10)
  return MOCK_DANG_KY.map(row => {
    const isPt = row.SoBuoiConLai != null
    let TinhTrangSuDung = 'ConHieuLuc'
    if (row.TrangThai !== 'DangHoatDong') TinhTrangSuDung = 'KhongHieuLuc'
    else if (row.NgayBatDau > today) TinhTrangSuDung = 'ChuaBatDau'
    else if (isPt && row.SoBuoiConLai === 0) TinhTrangSuDung = 'HetBuoi'
    else if (!isPt && row.NgayHetHan < today) TinhTrangSuDung = 'HetHan'
    return { ...row, LoaiGoi: isPt ? 'GoiPT' : 'TronGoi', TinhTrangSuDung,
      NgayHetHan: isPt ? null : row.NgayHetHan,
      SoBuoiKhaDung: isPt ? row.SoBuoiConLai - row.SoBuoiDaDat : null }
  })
}
export async function getDangKyGoi(maHV, options) {
  return USE_MOCK ? { success: true, data: mockRegistrations() } : apiRequest(`/hoi-vien/${maHV}/dang-ky`, options)
}
export async function getLichSuCheckIn(maHV, tuNgay, denNgay, options) {
  return USE_MOCK ? { success: true, data: MOCK_CHECK_IN_LOG.filter(row => row.MaHV === maHV) }
    : apiRequest(`/hoi-vien/${maHV}/check-in?${params(tuNgay, denNgay)}`, options)
}
export async function getBuoiTap(maHV, tuNgay, denNgay, options) {
  return USE_MOCK ? { success: true, data: MOCK_BUOI_TAP }
    : apiRequest(`/hoi-vien/${maHV}/buoi-tap?${params(tuNgay, denNgay)}`, options)
}
export async function getInBody(maHV, tuNgay, denNgay, options) {
  if (USE_MOCK) return { success: true, data: MOCK_INBODY }
  const result = await apiRequest(`/hoi-vien/${maHV}/inbody?${params(tuNgay, denNgay)}`, options)
  return { ...result, data: result.data.map(row => ({ ...row, TyLeMoPBF: row.TyLeMo_PBF, KhoiLuongCoSMM: row.KhoiLuongCo_SMM })) }
}
export async function guiDanhGia(maBuoiTap, payload, options) {
  return USE_MOCK ? { success: true, data: payload }
    : apiRequest(`/buoi-tap/${maBuoiTap}/danh-gia`, { ...options, method: 'POST', body: payload })
}
