// ================================================================
// FILE: src/features/pt/api.js
// Phụ trách: Vỹ (KB6 — Lịch dạy, Hoàn thành buổi tập, InBody)
// ================================================================
export { USE_PT_MOCK as USE_MOCK } from '../auth-mode'
import { USE_PT_MOCK as USE_MOCK } from '../auth-mode'
export const BASE_URL = '/api'

import { MOCK_LICH_HEN_PT, MOCK_INBODY } from '../../mock'
import { requestPt } from './client'

export async function getPtSession() {
  if (USE_MOCK) return { success: true, data: { role: 'PT', maHLV: 77704 } }
  return requestPt('/session')
}

// Mã PT lấy từ token ở máy chủ; giữ tham số cũ để component gọi tương thích.
export async function getLichDayPT(_maHLV, ngayTap) {
  if (USE_MOCK) return { success: true, data: MOCK_LICH_HEN_PT.filter(l => !ngayTap || l.NgayTap === ngayTap) }
  const query = new URLSearchParams({ ngayTap })
  return requestPt(`/lich-day?${query}`)
}

export async function hoanThanhBuoiTap(maLichHen, payload) {
  if (USE_MOCK) return { success: true, data: { MaBuoiTap: Date.now() } }
  return requestPt(`/lich-hen/${maLichHen}/hoan-thanh`, { method: 'POST', body: payload })
}

export async function getInBodyBuoiTap(maBuoiTap) {
  if (USE_MOCK) return { success: true, data: MOCK_INBODY.map(ib => ({
    ...ib,
    TyLeMo_PBF: ib.TyLeMo_PBF ?? ib.TyLeMoPBF,
    KhoiLuongCo_SMM: ib.KhoiLuongCo_SMM ?? ib.KhoiLuongCoSMM,
  })) }
  return requestPt(`/buoi-tap/${maBuoiTap}/inbody`)
}

export async function themInBody(maBuoiTap, payload) {
  if (USE_MOCK) return { success: true, data: {
    MaInBody: Date.now(), BMI: Number((Number(payload.canNang) / ((Number(payload.chieuCao) / 100) ** 2)).toFixed(2)),
  } }
  return requestPt(`/buoi-tap/${maBuoiTap}/inbody`, { method: 'POST', body: payload })
}

export async function capNhatInBody(maInBody, payload, maBuoiTap) {
  if (USE_MOCK) return { success: true, data: { MaInBody: maInBody } }
  return requestPt(`/buoi-tap/${maBuoiTap}/inbody/${maInBody}`, { method: 'PUT', body: payload })
}
