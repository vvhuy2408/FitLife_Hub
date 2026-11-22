import React, { useState, useEffect } from 'react'
import { Calendar } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { USE_MOCK, getPtSession, getDangKyPT, getLichHenPT, getCaTrong, datLichHen, huyLichHen } from './api-pt'

const TRANG_THAI_COLOR = {
  DaDat: 'bg-blue-100 text-blue-700',
  DaHuy: 'bg-slate-100 text-slate-500',
  HoanThanh: 'bg-emerald-100 text-emerald-700',
}

// Khi nối API, danh tính và đăng ký lấy từ máy chủ; props chỉ phục vụ mock.
export default function DatLichPTTab({ maHV, dsGoi = [] }) {
  const { addToast } = useApp()
  const [lichHen, setLichHen] = useState([])
  const [caTrong, setCaTrong] = useState([])
  const [dangKy, setDangKy] = useState([])
  const [session, setSession] = useState(null)
  const [error, setError] = useState('')
  const [refresh, setRefresh] = useState(0)

  // Form đặt lịch
  const [ngayTap, setNgayTap] = useState(new Date().toLocaleDateString('sv-SE', { timeZone: 'Asia/Ho_Chi_Minh' }))
  const [selCa, setSelCa] = useState(null)
  const [selDK, setSelDK] = useState('')
  const [datingLoading, setDatingLoading] = useState(false)

  useEffect(() => {
    let active = true
    setSession(null)
    setDangKy([])
    if (!USE_MOCK) {
      getPtSession().then(r => {
        if (!active) return
        if (r.success && r.data.role === 'HoiVien') setSession(r.data)
        else setError(r.message || 'Cần đăng nhập bằng tài khoản hội viên.')
      })
    }
    return () => { active = false }
  }, [maHV])

  useEffect(() => {
    let active = true
    if (!USE_MOCK && !session) return
    Promise.all([
      USE_MOCK ? Promise.resolve({ success: true, data: dsGoi }) : getDangKyPT(),
      getLichHenPT(session?.maHV || maHV, ngayTap, ngayTap),
    ]).then(([goi, lich]) => {
      if (!active) return
      setDangKy(goi.data || [])
      setLichHen(lich.data || [])
      if (!goi.success || !lich.success) setError(goi.message || lich.message)
    })
    return () => { active = false }
  }, [session, maHV, dsGoi, ngayTap, refresh])

  useEffect(() => {
    let active = true
    setCaTrong([])
    setSelCa(null)
    if (ngayTap && selDK && (USE_MOCK || session)) {
      getCaTrong(ngayTap, Number(selDK)).then(r => {
        if (!active) return
        setCaTrong(r.data || [])
        if (!r.success) setError(r.message)
      })
    }
    return () => { active = false }
  }, [ngayTap, selDK, session, refresh])

  async function handleDatLich() {
    if (!selDK || !selCa) {
      addToast({ type: 'warning', message: 'Vui lòng chọn gói PT và ca trống.' })
      return
    }
    setError('')
    setDatingLoading(true)
    const r = await datLichHen({ maDK: Number(selDK), ngayTap, maHLV: selCa.MaHLV, maCa: selCa.MaCa,
      maCN: dangKy.find(g => g.MaDK === Number(selDK))?.MaCN })
    setDatingLoading(false)
    setRefresh(n => n + 1)
    if (r.success) {
      addToast({ type: 'success', title: 'Đặt lịch thành công', message: `Lịch tập ngày ${ngayTap} đã được xác nhận.` })
    } else {
      setError(r.message || 'Không đặt được lịch. Hãy tải lại lịch trước khi thử tiếp.')
      addToast({ type: 'error', title: 'Lỗi đặt lịch', message: r.message || 'Có lỗi xảy ra.', code: r.code })
    }
  }

  async function handleHuyLich(maLichHen) {
    setDatingLoading(true)
    const r = await huyLichHen(maLichHen)
    setDatingLoading(false)
    setRefresh(n => n + 1)
    if (r.success) {
      setLichHen(prev => prev.map(l => l.MaLichHen === maLichHen ? { ...l, TrangThai: 'DaHuy' } : l))
      addToast({ type: 'info', message: 'Đã hủy lịch hẹn thành công.' })
    } else {
      setError(r.message)
      addToast({ type: 'error', message: r.message, code: r.code })
    }
  }

  const goiPT = USE_MOCK ? dangKy.filter(g => g.TenGoi?.includes('PT')) : dangKy

  return (
    <section data-testid="pt-booking" className="bg-white p-4 rounded-xl">
      <h2 className="font-bold text-slate-800 mb-2">Đặt lịch PT · Hội viên #{session?.maHV || (USE_MOCK ? maHV : '—')}</h2>
      {error && <p role="alert" className="text-red-700 text-sm mb-3">{error}</p>}
      <div className="flex gap-6">
      <div className="flex-1">
        <h3 className="font-bold text-slate-700 mb-4 flex items-center gap-2">
          <Calendar className="w-4 h-4 text-accent" /> Đặt lịch PT mới
        </h3>
        <div className="space-y-3 mb-5">
          <div>
            <label className="label">Chọn gói PT</label>
            <select data-testid="booking-package" aria-label="Chọn gói PT" disabled={datingLoading} className="input-field" value={selDK} onChange={e => { setSelDK(e.target.value); setError('') }}>
              <option value="">— Chọn gói PT —</option>
              {goiPT.map(g => (
                <option key={g.MaDK} value={g.MaDK}>{g.TenGoi} (Còn {g.SoBuoiConLai} buổi{g.SoBuoiKhaDung != null ? ` · Khả dụng ${g.SoBuoiKhaDung}` : ''})</option>
              ))}
            </select>
          </div>
          <div>
            <label className="label">Ngày tập</label>
            <input data-testid="booking-date" aria-label="Ngày tập" type="date" disabled={datingLoading} className="input-field" value={ngayTap}
              onChange={e => setNgayTap(e.target.value)} />
          </div>
        </div>
        <h4 className="text-xs font-bold text-slate-500 uppercase tracking-wide mb-2">Chọn PT & Ca trống</h4>
        <div className="space-y-2">
          {caTrong.map((ca, i) => (
            <label key={i}
              className={`flex items-center gap-3 p-3 rounded-xl border cursor-pointer transition-colors
                ${selCa?.MaHLV === ca.MaHLV && selCa?.MaCa === ca.MaCa
                  ? 'border-accent bg-accent-light' : 'border-slate-200 hover:border-accent/40'}`}
            >
              <input data-testid={`booking-slot-${ca.MaHLV}-${ca.MaCa}`} type="radio" name="ca" checked={selCa?.MaHLV === ca.MaHLV && selCa?.MaCa === ca.MaCa}
                onChange={() => setSelCa(ca)} className="accent-accent" />
              <div>
                <div className="font-semibold text-sm text-slate-800">{ca.HoTen}</div>
                <div className="text-xs text-slate-500">{ca.TenCa} · {ca.GioBatDau} — {ca.GioKetThuc}</div>
              </div>
              {ca.ConTrong && <span className="ml-auto badge bg-emerald-100 text-emerald-700">Còn trống</span>}
            </label>
          ))}
        </div>
        <button data-testid="booking-submit" className="btn-primary w-full mt-4" onClick={handleDatLich} disabled={datingLoading || !selDK || !selCa}>
          {datingLoading ? 'Đang đặt...' : 'Xác nhận đặt lịch'}
        </button>
      </div>

      <div className="flex-1">
        <h3 className="font-bold text-slate-700 mb-4">Lịch hẹn của tôi</h3>
        <div className="space-y-3">
          {lichHen.map(l => (
            <div data-testid={`booking-${l.MaLichHen}`} key={l.MaLichHen} className="border border-slate-200 rounded-xl p-4">
              <div className="flex items-start justify-between">
                <div>
                  <div className="font-semibold text-slate-800 text-sm">{l.NgayTap}</div>
                  <div className="text-xs text-slate-500">{l.HoTenHLV || l.TenHLV} · {l.TenCa} ({l.GioBatDau}—{l.GioKetThuc})</div>
                  <div className="text-xs text-slate-500">MaLichHen: {l.MaLichHen} · MaDK: {l.MaDK} · Còn {l.SoBuoiConLai} buổi</div>
                </div>
                <span className={`badge text-xs ${TRANG_THAI_COLOR[l.TrangThai]}`}>{l.TrangThai}</span>
              </div>
              {l.TrangThai === 'DaDat' && (
                <div className="mt-2 flex items-center gap-2">
                  <button className="btn-danger text-xs py-1 px-3" disabled={datingLoading} onClick={() => handleHuyLich(l.MaLichHen)}>
                    Hủy lịch
                  </button>
                  <span className="text-xs text-slate-400">Quy tắc hủy: trước 2 giờ (56104)</span>
                </div>
              )}
            </div>
          ))}
        </div>
      </div>
      </div>
    </section>
  )
}
