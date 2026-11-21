// ================================================================
// FILE: src/features/check-in/api.js
// Phụ trách: Huy (KB1 — Cổng kiểm soát Check-in QR)
// ================================================================
export const USE_MOCK = true
export const BASE_URL = '/api'

import { MOCK_CHECK_IN_LOG } from '../../mock'

const delay = (ms = 500) => new Promise(r => setTimeout(r, ms))

/** POST /api/check-in — sp_KiemTraCheckIn */
export async function checkIn({ MaQR, MaThietBi }) {
  await delay()
  if (USE_MOCK) {
    // Giả lập các kịch bản
    if (MaQR.includes('HET_HAN')) {
      return { DuocVao: false, MaKetQua: 'GOI_KHONG_DU_DIEU_KIEN', MaCheckIn: null, MaHV: null, MaCN: null, MaThietBi, GioVaoUTC: null }
    }
    if (MaQR.includes('KHOA')) {
      return { DuocVao: false, MaKetQua: 'THE_KHONG_HOP_LE', MaCheckIn: null, MaHV: null, MaCN: null, MaThietBi, GioVaoUTC: null }
    }
    return {
      DuocVao: true, MaKetQua: 'OK',
      MaCheckIn: String(Date.now()).slice(-6),
      MaHV: 6, MaCN: 1, MaThietBi,
      GioVaoUTC: new Date().toISOString(),
    }
  }
  const res = await fetch(`${BASE_URL}/check-in`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ MaQR, MaThietBi }),
  })
  return res.json()
}

/** GET /api/check-in/log — Nhật ký gần đây */
export async function getCheckInLog(MaThietBi) {
  await delay(200)
  if (USE_MOCK) return { success: true, data: MOCK_CHECK_IN_LOG }
  const res = await fetch(`${BASE_URL}/check-in/log?MaThietBi=${MaThietBi}`)
  return res.json()
}
