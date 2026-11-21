// Vỹ phụ trách KB2 — Đặt/Hủy lịch PT trong trang Hội viên.
// Cấu hình riêng để Huy và Vỹ nối API mà không phải sửa cùng file.
export const USE_MOCK = true
export const BASE_URL = '/api'

import { MOCK_LICH_HEN_PT, MOCK_CA_TRONG } from '../../mock'

const delay = (ms = 350) => new Promise(r => setTimeout(r, ms))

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
