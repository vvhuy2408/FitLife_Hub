import { huyRequest, USE_HUY_MOCK } from '../huy-session'
import { MOCK_DANG_KY, MOCK_CHECK_IN_LOG, MOCK_BUOI_TAP, MOCK_INBODY } from '../../mock'
export const USE_MOCK = USE_HUY_MOCK
const params = (tuNgay, denNgay) => new URLSearchParams({ tuNgay, denNgay })
export async function getDangKyGoi(maHV, options) {
  return USE_MOCK ? { success: true, data: MOCK_DANG_KY } : huyRequest(`/hoi-vien/${maHV}/dang-ky`, options)
}
export async function getLichSuCheckIn(maHV, tuNgay, denNgay, options) {
  return USE_MOCK ? { success: true, data: MOCK_CHECK_IN_LOG.filter(row => row.MaHV === maHV) }
    : huyRequest(`/hoi-vien/${maHV}/check-in?${params(tuNgay, denNgay)}`, options)
}
export async function getBuoiTap(maHV, tuNgay, denNgay, options) {
  return USE_MOCK ? { success: true, data: MOCK_BUOI_TAP }
    : huyRequest(`/hoi-vien/${maHV}/buoi-tap?${params(tuNgay, denNgay)}`, options)
}
export async function getInBody(maHV, tuNgay, denNgay, options) {
  if (USE_MOCK) return { success: true, data: MOCK_INBODY }
  const result = await huyRequest(`/hoi-vien/${maHV}/inbody?${params(tuNgay, denNgay)}`, options)
  return { ...result, data: result.data.map(row => ({ ...row, TyLeMoPBF: row.TyLeMo_PBF, KhoiLuongCoSMM: row.KhoiLuongCo_SMM })) }
}
export async function guiDanhGia(maBuoiTap, payload, options) {
  return USE_MOCK ? { success: true, data: payload }
    : huyRequest(`/buoi-tap/${maBuoiTap}/danh-gia`, { ...options, method: 'POST', body: payload })
}
