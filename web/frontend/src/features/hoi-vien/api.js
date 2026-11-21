// ================================================================
// FILE: src/features/hoi-vien/api.js
// Phụ trách: Huy (KB7 — Gói tập, lịch sử check-in, buổi tập, đánh giá và xem InBody)
// ================================================================
export const USE_MOCK = true
export const BASE_URL = '/api'

import { MOCK_DANG_KY, MOCK_CHECK_IN_LOG, MOCK_BUOI_TAP, MOCK_INBODY } from '../../mock'

const delay = (ms = 350) => new Promise(r => setTimeout(r, ms))

// KB7 — Huy
export async function getDangKyGoi(maHV) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_DANG_KY }
  const res = await fetch(`${BASE_URL}/hoi-vien/${maHV}/dang-ky`)
  return res.json()
}

export async function getLichSuCheckIn(maHV, tuNgay, denNgay) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_CHECK_IN_LOG }
  const res = await fetch(`${BASE_URL}/hoi-vien/${maHV}/check-in?tuNgay=${tuNgay}&denNgay=${denNgay}`)
  return res.json()
}

export async function getBuoiTap(maHV) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_BUOI_TAP }
  const res = await fetch(`${BASE_URL}/hoi-vien/${maHV}/buoi-tap`)
  return res.json()
}

export async function guiDanhGia(maBuoiTap, payload) {
  await delay(400)
  if (USE_MOCK) return { success: true }
  const res = await fetch(`${BASE_URL}/buoi-tap/${maBuoiTap}/danh-gia`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  })
  return res.json()
}

export async function getInBody(maHV) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_INBODY }
  const res = await fetch(`${BASE_URL}/hoi-vien/${maHV}/inbody`)
  return res.json()
}
