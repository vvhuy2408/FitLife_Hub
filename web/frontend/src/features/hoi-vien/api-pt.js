// Vỹ phụ trách KB2 — Đặt/Hủy lịch PT trong trang Hội viên.
// Mặc định giữ demo mock; đặt VITE_PT_USE_MOCK=false để gọi SQL qua API PT.
export const USE_MOCK = import.meta.env.VITE_PT_USE_MOCK !== 'false'
export const BASE_URL = '/api'

import { MOCK_LICH_HEN_PT, MOCK_CA_TRONG, MOCK_DANG_KY } from '../../mock'
import { requestPt } from '../pt/client'

export async function getPtSession() {
  if (USE_MOCK) return { success: true, data: { role: 'HoiVien', maHV: 6 } }
  return requestPt('/session')
}

export async function getDangKyPT() {
  if (USE_MOCK) return { success: true, data: MOCK_DANG_KY.filter(g => g.SoBuoiConLai != null) }
  return requestPt('/dang-ky')
}

// Danh tính người gọi lấy từ token đã xác thực, không truyền maHV lên API.
export async function getLichHenPT(_maHV, tuNgay, denNgay) {
  if (USE_MOCK) return { success: true, data: MOCK_LICH_HEN_PT }
  const query = new URLSearchParams({ tuNgay, denNgay })
  return requestPt(`/lich-hen?${query}`)
}

export async function getCaTrong(ngayTap, maDK) {
  if (USE_MOCK) return { success: true, data: MOCK_CA_TRONG.map(ca => ({ ...ca, MaCN: 1, NgayTap: ngayTap })) }
  const query = new URLSearchParams({ ngayTap, maDK })
  return requestPt(`/ca-trong?${query}`)
}

export async function datLichHen(payload) {
  if (USE_MOCK) return { success: true, data: { MaLichHen: Date.now() } }
  return requestPt('/lich-hen', { method: 'POST', body: payload })
}

export async function huyLichHen(maLichHen, _ghiChu) {
  if (USE_MOCK) return { success: true }
  return requestPt(`/lich-hen/${maLichHen}/huy`, { method: 'POST', body: {} })
}
