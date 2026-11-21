import React, { useState, useEffect } from 'react'
import { Calendar } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { getLichHenPT, getCaTrong, datLichHen, huyLichHen } from './api-pt'

const TRANG_THAI_COLOR = {
  DaDat: 'bg-blue-100 text-blue-700',
  DaHuy: 'bg-slate-100 text-slate-500',
  HoanThanh: 'bg-emerald-100 text-emerald-700',
}

// Vỹ phụ trách KB2. maHV và dsGoi được trang Hội viên truyền vào.
export default function DatLichPTTab({ maHV, dsGoi }) {
  const { addToast } = useApp()
  const [lichHen, setLichHen] = useState([])
  const [caTrong, setCaTrong] = useState([])

  // Form đặt lịch
  const [ngayTap, setNgayTap] = useState(new Date().toISOString().split('T')[0])
  const [selCa, setSelCa] = useState(null)
  const [selDK, setSelDK] = useState('')
  const [datingLoading, setDatingLoading] = useState(false)

  useEffect(() => {
    getLichHenPT(maHV, '2026-11-01', '2026-12-31')
      .then(r => setLichHen(r.data || []))
  }, [maHV])

  useEffect(() => {
    if (ngayTap) getCaTrong(ngayTap).then(r => setCaTrong(r.data || []))
  }, [ngayTap])

  async function handleDatLich() {
    if (!selDK || !selCa) {
      addToast({ type: 'warning', message: 'Vui lòng chọn gói PT và ca trống.' })
      return
    }
    setDatingLoading(true)
    const r = await datLichHen({ maDK: selDK, ngayTap, MaHLV: selCa.MaHLV, MaCa: selCa.MaCa })
    setDatingLoading(false)
    if (r.success) {
      addToast({ type: 'success', title: 'Đặt lịch thành công', message: `Lịch tập ngày ${ngayTap} đã được xác nhận.` })
    } else {
      addToast({ type: 'error', title: 'Lỗi đặt lịch', message: r.message || 'Có lỗi xảy ra.', code: r.code })
    }
  }

  async function handleHuyLich(maLichHen) {
    const r = await huyLichHen(maLichHen, 'Hủy từ ứng dụng')
    if (r.success) {
      setLichHen(prev => prev.map(l => l.MaLichHen === maLichHen ? { ...l, TrangThai: 'DaHuy' } : l))
      addToast({ type: 'info', message: 'Đã hủy lịch hẹn thành công.' })
    } else {
      addToast({ type: 'error', message: r.message, code: r.code })
    }
  }

  const goiPT = dsGoi.filter(g => g.TenGoi?.includes('PT'))

  return (
    <div className="flex gap-6">
      <div className="flex-1">
        <h3 className="font-bold text-slate-700 mb-4 flex items-center gap-2">
          <Calendar className="w-4 h-4 text-accent" /> Đặt lịch PT mới
        </h3>
        <div className="space-y-3 mb-5">
          <div>
            <label className="label">Chọn gói PT</label>
            <select className="input-field" value={selDK} onChange={e => setSelDK(e.target.value)}>
              <option value="">— Chọn gói PT —</option>
              {goiPT.map(g => (
                <option key={g.MaDK} value={g.MaDK}>{g.TenGoi} (Còn {g.SoBuoiConLai} buổi)</option>
              ))}
            </select>
          </div>
          <div>
            <label className="label">Ngày tập</label>
            <input type="date" className="input-field" value={ngayTap}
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
              <input type="radio" name="ca" checked={selCa?.MaHLV === ca.MaHLV && selCa?.MaCa === ca.MaCa}
                onChange={() => setSelCa(ca)} className="accent-accent" />
              <div>
                <div className="font-semibold text-sm text-slate-800">{ca.HoTen}</div>
                <div className="text-xs text-slate-500">{ca.TenCa} · {ca.GioBatDau} — {ca.GioKetThuc}</div>
              </div>
              {ca.ConTrong && <span className="ml-auto badge bg-emerald-100 text-emerald-700">Còn trống</span>}
            </label>
          ))}
        </div>
        <button className="btn-primary w-full mt-4" onClick={handleDatLich} disabled={datingLoading}>
          {datingLoading ? 'Đang đặt...' : 'Xác nhận đặt lịch'}
        </button>
      </div>

      <div className="flex-1">
        <h3 className="font-bold text-slate-700 mb-4">Lịch hẹn của tôi</h3>
        <div className="space-y-3">
          {lichHen.map(l => (
            <div key={l.MaLichHen} className="border border-slate-200 rounded-xl p-4">
              <div className="flex items-start justify-between">
                <div>
                  <div className="font-semibold text-slate-800 text-sm">{l.NgayTap}</div>
                  <div className="text-xs text-slate-500">{l.TenHLV} · {l.TenCa} ({l.GioBatDau}—{l.GioKetThuc})</div>
                </div>
                <span className={`badge text-xs ${TRANG_THAI_COLOR[l.TrangThai]}`}>{l.TrangThai}</span>
              </div>
              {l.TrangThai === 'DaDat' && (
                <div className="mt-2 flex items-center gap-2">
                  <button className="btn-danger text-xs py-1 px-3" onClick={() => handleHuyLich(l.MaLichHen)}>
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
  )
}
