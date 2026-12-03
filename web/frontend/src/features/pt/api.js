// ================================================================
// FILE: src/features/pt/api.js
// Phụ trách: Vỹ (KB6 — Lịch dạy, Hoàn thành buổi tập, InBody)
// ================================================================
export { USE_PT_MOCK as USE_MOCK } from '../auth-mode'
import { USE_PT_MOCK as USE_MOCK } from '../auth-mode'
export const BASE_URL = '/api'

import { MOCK_LICH_HEN_PT, MOCK_INBODY, MOCK_PT_HIEU_SUAT, MOCK_PT_HOC_VIEN } from '../../mock'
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

export async function getNgayDayGanNhat(tuNgay) {
  if (USE_MOCK) return { success: true, data: MOCK_LICH_HEN_PT.filter(row => row.TrangThai === 'DaDat' && row.NgayTap >= tuNgay).sort((a, b) => a.NgayTap.localeCompare(b.NgayTap))[0] ?? null }
  return requestPt(`/lich-day-gan-nhat?${new URLSearchParams({ tuNgay })}`)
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

export async function capNhatTienDoBuoiTap(maBuoiTap, payload) {
  if (USE_MOCK) return { success: true, data: { MaBuoiTap: maBuoiTap, NoiDungTap: payload.noiDungTap, GhiChuTienDo: payload.ghiChuTienDo } }
  return requestPt(`/buoi-tap/${maBuoiTap}/tien-do`, { method: 'PUT', body: payload })
}

const performanceQuery = ({ nam, thang, ngayBaoCao, maCN }) => {
  const query = new URLSearchParams({ nam, thang })
  if (ngayBaoCao) query.set('ngayBaoCao', ngayBaoCao)
  if (maCN) query.set('maCN', maCN)
  return query
}
const mockPerformance = row => ({ MaHLV: row.MaHLV, HoTen: row.HoTen,
  SoBuoiHoanThanhThang: row.SoBuoiHoanThanh, SoDanhGiaThang: row.SoLuotDanhGia,
  DiemTrungBinhThang: row.DiemDanhGiaTB, SoDanhGia90Ngay: 0, DiemKPI90Ngay: null,
  TongHoaHongThang: row.HoaHongTamTinh, SoBuoiThieuHoaHongThang: 0 })

export async function getHieuSuatPT(filters) {
  if (USE_MOCK) return { success: true, data: { tongHop: mockPerformance(MOCK_PT_HIEU_SUAT[0]), theoChiNhanh: [] } }
  return requestPt(`/hieu-suat?${performanceQuery(filters)}`)
}

export async function getHocVienPT(ngayXem) {
  if (USE_MOCK) return { success: true, data: MOCK_PT_HOC_VIEN.map((row, index) => ({
    MaHV: row.MaHV, MaDK: index + 1, HoTenHoiVien: row.HoTen, TenGoi: row.TenGoi,
    SoBuoiTong: row.SoBuoiTong, SoBuoiConLai: row.SoBuoiConLai, SoLichDaDat: 0,
    SoBuoiKhaDung: row.SoBuoiConLai, NgayTapGanNhat: row.BuoiGanNhat,
    NoiDungTapGanNhat: null, GhiChuTienDoGanNhat: null,
  })) }
  const query = new URLSearchParams()
  if (ngayXem) query.set('ngayXem', ngayXem)
  return requestPt(`/hoc-vien?${query}`)
}

export async function getHieuSuatPTChiNhanh(filters) {
  if (USE_MOCK) return { success: true, data: MOCK_PT_HIEU_SUAT.filter(row => row.MaCN === Number(filters.maCN)).map(mockPerformance) }
  return requestPt(`/hieu-suat-chi-nhanh?${performanceQuery(filters)}`)
}
