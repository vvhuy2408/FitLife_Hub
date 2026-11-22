// ================================================================
// FILE: src/features/pt/api.js
// Phụ trách: Vỹ (KB6 — Lịch dạy, Hoàn thành buổi tập, InBody)
// ================================================================
export const USE_MOCK = true
export const BASE_URL = '/api'

import { MOCK_LICH_HEN_PT, MOCK_INBODY } from '../../mock'

const delay = (ms = 350) => new Promise(r => setTimeout(r, ms))

export async function getLichDayPT(maHLV, ngayTap) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_LICH_HEN_PT.filter(l => !ngayTap || l.NgayTap === ngayTap) }
  const res = await fetch(`${BASE_URL}/pt/lich-day?maHLV=${maHLV}&ngayTap=${ngayTap}`)
  return res.json()
}

export async function hoanThanhBuoiTap(maLichHen, payload) {
  await delay(500)
  if (USE_MOCK) return { success: true, data: { MaBuoiTap: Date.now() } }
  const res = await fetch(`${BASE_URL}/pt/lich-hen/${maLichHen}/hoan-thanh`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  })
  return res.json()
}

export async function getInBodyBuoiTap(maBuoiTap) {
  await delay()
  if (USE_MOCK) return { success: true, data: MOCK_INBODY }
  const res = await fetch(`${BASE_URL}/pt/buoi-tap/${maBuoiTap}/inbody`)
  return res.json()
}

export async function themInBody(maBuoiTap, payload) {
  await delay(400)
  if (USE_MOCK) return { success: true, data: { MaInBody: Date.now(), BMI: (payload.canNang / ((payload.chieuCao/100)**2)).toFixed(1) } }
  const res = await fetch(`${BASE_URL}/pt/buoi-tap/${maBuoiTap}/inbody`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  })
  return res.json()
}

export async function capNhatInBody(maInBody, payload) {
  await delay(400)
  if (USE_MOCK) return { success: true }
  const res = await fetch(`${BASE_URL}/pt/inbody/${maInBody}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  })
  return res.json()
}
