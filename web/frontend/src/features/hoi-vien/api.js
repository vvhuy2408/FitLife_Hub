// ================================================================
// FILE: src/features/hoi-vien/api.js
// Phụ trách: Huy (KB7 — Lịch sử check-in, Gói tập) & Vỹ (KB2 — Đặt/Hủy lịch PT, InBody)
// ================================================================
export const USE_MOCK = true
export const BASE_URL = '/api'

import { MOCK_DANG_KY, MOCK_CHECK_IN_LOG, MOCK_LICH_HEN_PT, MOCK_BUOI_TAP, MOCK_INBODY, MOCK_CA_TRONG } from '../../mock'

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

// KB2 — Vỹ
export async function getLichHenPT(maHV, tuNgay, denNgay) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_LICH_HEN_PT }
  const res = await fetch(`${BASE_URL}/hoi-vien/${maHV}/lich-hen?tuNgay=${tuNgay}&denNgay=${denNgay}`)
  return res.json()
}

export async function getCaTrong(ngayTap) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_CA_TRONG }
  const res = await fetch(`${BASE_URL}/pt/ca-trong?ngayTap=${ngayTap}`)
  return res.json()
}

export async function datLichHen(payload) {
  await delay(500)
  if (USE_MOCK) return { success: true, data: { MaLichHen: Date.now() } }
  const res = await fetch(`${BASE_URL}/pt/lich-hen`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  })
  return res.json()
}

export async function huyLichHen(maLichHen, ghiChu) {
  await delay(400)
  if (USE_MOCK) return { success: true }
  const res = await fetch(`${BASE_URL}/pt/lich-hen/${maLichHen}/huy`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ ghiChu }),
  })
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
