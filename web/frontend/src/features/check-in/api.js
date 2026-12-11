import { apiRequest, USE_API_MOCK } from '../auth-session'
import { MOCK_CHECK_IN_LOG } from '../../mock'
export const USE_MOCK = USE_API_MOCK
export async function getThietBi(options) {
  if (USE_MOCK) return { success: true, data: [{ MaThietBi: 1, TenThietBi: 'Cổng minh họa', MaCN: 1, TrangThai: 'DangHoatDong' }] }
  return apiRequest('/check-in/thiet-bi', options)
}
export async function checkIn({ MaQR, MaThietBi }, options) {
  if (USE_MOCK) return { DuocVao: !MaQR.includes('HET_HAN') && !MaQR.includes('KHOA'),
    MaKetQua: MaQR.includes('HET_HAN') ? 'GOI_KHONG_DU_DIEU_KIEN' : MaQR.includes('KHOA') ? 'THE_KHONG_HOP_LE' : 'OK',
    MaCheckIn: String(Date.now()), MaHV: 6, MaCN: 1, MaThietBi, GioVaoUTC: new Date().toISOString() }
  return (await apiRequest('/check-in', { ...options, method: 'POST', body: { MaQR, MaThietBi } })).data
}
export async function getCheckInLog(MaThietBi, options) {
  if (USE_MOCK) return { success: true, data: MOCK_CHECK_IN_LOG.filter(row => row.MaThietBi === MaThietBi) }
  return apiRequest(`/check-in/log?MaThietBi=${MaThietBi}`, options)
}
