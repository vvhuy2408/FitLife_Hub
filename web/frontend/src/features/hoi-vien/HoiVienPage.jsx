import React, { useState, useEffect } from 'react'
import { Calendar, Clock, Dumbbell, Activity, Star } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import Modal from '../../components/Modal'
import {
  getDangKyGoi, getLichSuCheckIn, getLichHenPT,
  getCaTrong, datLichHen, huyLichHen,
  getBuoiTap, guiDanhGia, getInBody,
} from './api'

const TABS = ['Đặt & Hủy lịch PT', 'Lịch sử Check-in', 'Buổi tập, Đánh giá & InBody']
const TRANG_THAI_COLOR = {
  DaDat: 'bg-blue-100 text-blue-700',
  DaHuy: 'bg-slate-100 text-slate-500',
  HoanThanh: 'bg-emerald-100 text-emerald-700',
}

export default function HoiVienPage() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const maHV = currentAccount.MaHV || 6

  const [dsGoi, setDsGoi] = useState([])
  const [activeTab, setActiveTab] = useState(0)
  const [lichHen, setLichHen] = useState([])
  const [checkInLog, setCheckInLog] = useState([])
  const [buoiTap, setBuoiTap] = useState([])
  const [inBody, setInBody] = useState([])
  const [caTrong, setCaTrong] = useState([])

  // Form đặt lịch
  const [ngayTap, setNgayTap] = useState(new Date().toISOString().split('T')[0])
  const [selCa, setSelCa] = useState(null)
  const [selDK, setSelDK] = useState('')
  const [datingLoading, setDatingLoading] = useState(false)

  // Modal đánh giá
  const [danhGiaModal, setDanhGiaModal] = useState(null)
  const [soSao, setSoSao] = useState(5)
  const [nhanXet, setNhanXet] = useState('')

  useEffect(() => {
    const t0 = Date.now()
    Promise.all([
      getDangKyGoi(maHV),
      getLichHenPT(maHV, '2026-11-01', '2026-12-31'),
      getLichSuCheckIn(maHV, '2026-10-01', '2026-12-31'),
      getBuoiTap(maHV),
      getInBody(maHV),
    ]).then(([goi, lh, ci, bt, ib]) => {
      setDsGoi(goi.data || [])
      setLichHen(lh.data || [])
      setCheckInLog(ci.data || [])
      setBuoiTap(bt.data || [])
      setInBody(ib.data || [])
      setApiLatency(Date.now() - t0)
    })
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

  async function handleGuiDanhGia() {
    if (!danhGiaModal) return
    const r = await guiDanhGia(danhGiaModal.MaBuoiTap, { soSao, nhanXet })
    if (r.success) {
      setBuoiTap(prev => prev.map(b => b.MaBuoiTap === danhGiaModal.MaBuoiTap ? { ...b, DaDanhGia: 1 } : b))
      addToast({ type: 'success', message: 'Đã gửi đánh giá thành công. Cảm ơn bạn!' })
      setDanhGiaModal(null)
    }
  }

  const goiPT = dsGoi.filter(g => g.TenGoi?.includes('PT'))

  return (
    <div className="flex flex-col gap-6">
      {/* Thẻ gói tập */}
      <div>
        <h2 className="text-sm font-bold text-slate-700 mb-3">Gói dịch vụ đang sở hữu</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {dsGoi.map(dk => (
            <div key={dk.MaDK} className="card p-4">
              <div className="flex items-start justify-between mb-2">
                <div className="font-bold text-slate-800 text-sm leading-tight">{dk.TenGoi}</div>
                <span className={`badge text-xs ${dk.TrangThai === 'DangHoatDong' ? 'bg-emerald-100 text-emerald-700' : 'bg-slate-100 text-slate-500'}`}>
                  {dk.TrangThai === 'DangHoatDong' ? 'Đang hoạt động' : dk.TrangThai}
                </span>
              </div>
              <div className="text-xs text-slate-500 space-y-1">
                <div>Chi nhánh: <span className="font-medium text-slate-700">{dk.TenCN}</span></div>
                <div>Hiệu lực: <span className="font-medium">{dk.NgayBatDau} → {dk.NgayHetHan}</span></div>
                {dk.SoBuoiConLai != null && (
                  <div>Còn <span className="text-accent font-bold text-sm">{dk.SoBuoiConLai}</span> buổi / Đã đặt {dk.SoBuoiDaDat}</div>
                )}
              </div>
              <div className="text-xs text-slate-400 mt-2 font-mono">MaDK: {dk.MaDK}</div>
            </div>
          ))}
        </div>
      </div>

      {/* Tabs */}
      <div className="card overflow-hidden">
        <div className="flex gap-1 p-2 border-b border-slate-100">
          {TABS.map((t, i) => (
            <button key={i} onClick={() => setActiveTab(i)}
              className={`tab-btn flex-1 ${activeTab === i ? 'active' : ''}`}>{t}</button>
          ))}
        </div>

        <div className="p-5">
          {/* Tab 1: Đặt & Hủy lịch PT */}
          {activeTab === 0 && (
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
          )}

          {/* Tab 2: Lịch sử check-in */}
          {activeTab === 1 && (
            <div>
              <h3 className="font-bold text-slate-700 mb-4 flex items-center gap-2">
                <Clock className="w-4 h-4 text-accent" /> Lịch sử Check-in
              </h3>
              <table className="w-full text-sm">
                <thead><tr className="text-slate-500 border-b border-slate-100 text-xs">
                  {['MaCheckIn','Tên Chi Nhánh','MaThietBi','Giờ vào'].map(h => (
                    <th key={h} className="text-left pb-2 font-semibold">{h}</th>
                  ))}
                </tr></thead>
                <tbody>
                  {checkInLog.map((l, i) => (
                    <tr key={i} className="border-b border-slate-50 hover:bg-slate-50">
                      <td className="py-2 font-mono text-xs">{l.MaCheckIn}</td>
                      <td className="text-xs">FitLife Quận 1</td>
                      <td className="text-xs">{l.MaThietBi}</td>
                      <td className="text-xs">{l.GioVaoUTC ? new Date(l.GioVaoUTC).toLocaleString('vi-VN') : '—'}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}

          {/* Tab 3: Buổi tập & InBody */}
          {activeTab === 2 && (
            <div className="space-y-6">
              <div>
                <h3 className="font-bold text-slate-700 mb-3 flex items-center gap-2">
                  <Dumbbell className="w-4 h-4 text-accent" /> Buổi tập hoàn thành
                </h3>
                <div className="space-y-3">
                  {buoiTap.map(b => (
                    <div key={b.MaBuoiTap} className="border border-slate-200 rounded-xl p-4">
                      <div className="flex items-start justify-between mb-2">
                        <div>
                          <div className="font-semibold text-sm text-slate-800">{b.NgayTap} · {b.TenHLV}</div>
                          <div className="text-xs text-slate-500">{b.NoiDungTap}</div>
                        </div>
                        <div className="flex items-center gap-2">
                          {b.DaDanhGia
                            ? <span className="badge bg-emerald-100 text-emerald-700 text-xs">Đã đánh giá</span>
                            : (
                              <button onClick={() => setDanhGiaModal(b)}
                                className="flex items-center gap-1 text-xs text-amber-600 hover:text-amber-700 font-semibold">
                                <Star className="w-3 h-3" /> Gửi đánh giá
                              </button>
                            )
                          }
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              <div>
                <h3 className="font-bold text-slate-700 mb-3 flex items-center gap-2">
                  <Activity className="w-4 h-4 text-accent" /> Lịch sử đo InBody
                </h3>
                <div className="overflow-x-auto">
                  <table className="w-full text-sm">
                    <thead><tr className="text-xs text-slate-500 border-b border-slate-100">
                      {['Ngày đo','Chiều cao (cm)','Cân nặng (kg)','Mỡ cơ thể (%)','Cơ bắp (kg)','BMI'].map(h => (
                        <th key={h} className="text-left pb-2 font-semibold">{h}</th>
                      ))}
                    </tr></thead>
                    <tbody>
                      {inBody.map(ib => (
                        <tr key={ib.MaInBody} className="border-b border-slate-50 hover:bg-slate-50 text-sm">
                          <td className="py-2">{ib.NgayDo}</td>
                          <td>{ib.ChieuCao}</td>
                          <td>{ib.CanNang}</td>
                          <td>{ib.TyLeMoPBF}%</td>
                          <td>{ib.KhoiLuongCoSMM}</td>
                          <td><span className="badge bg-blue-100 text-blue-700">{ib.BMI}</span></td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Modal đánh giá */}
      <Modal open={!!danhGiaModal} onClose={() => setDanhGiaModal(null)} title="Đánh giá buổi tập">
        <div className="space-y-4">
          <div>
            <label className="label">Số sao</label>
            <div className="flex gap-2">
              {[1,2,3,4,5].map(s => (
                <button key={s} onClick={() => setSoSao(s)}>
                  <Star className={`w-8 h-8 transition-colors ${s <= soSao ? 'text-amber-400 fill-amber-400' : 'text-slate-300'}`} />
                </button>
              ))}
            </div>
          </div>
          <div>
            <label className="label">Nhận xét</label>
            <textarea className="input-field" rows={3} value={nhanXet}
              onChange={e => setNhanXet(e.target.value)} placeholder="Nhập nhận xét về buổi tập..." />
          </div>
          <button className="btn-primary w-full" onClick={handleGuiDanhGia}>Gửi đánh giá</button>
        </div>
      </Modal>
    </div>
  )
}
