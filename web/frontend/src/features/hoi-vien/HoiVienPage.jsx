import React, { useState, useEffect } from 'react'
import { Clock, Dumbbell, Activity, Star } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import Modal from '../../components/Modal'
import DatLichPTTab from './DatLichPTTab'
import {
  getDangKyGoi, getLichSuCheckIn,
  getBuoiTap, guiDanhGia, getInBody,
} from './api'

const TABS = ['Đặt & Hủy lịch PT', 'Lịch sử Check-in', 'Buổi tập, Đánh giá & InBody']

export default function HoiVienPage() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const maHV = currentAccount.MaHV || 6

  const [dsGoi, setDsGoi] = useState([])
  const [activeTab, setActiveTab] = useState(0)
  const [checkInLog, setCheckInLog] = useState([])
  const [buoiTap, setBuoiTap] = useState([])
  const [inBody, setInBody] = useState([])

  // Modal đánh giá
  const [danhGiaModal, setDanhGiaModal] = useState(null)
  const [soSao, setSoSao] = useState(5)
  const [nhanXet, setNhanXet] = useState('')

  useEffect(() => {
    const t0 = Date.now()
    Promise.all([
      getDangKyGoi(maHV),
      getLichSuCheckIn(maHV, '2026-10-01', '2026-12-31'),
      getBuoiTap(maHV),
      getInBody(maHV),
    ]).then(([goi, ci, bt, ib]) => {
      setDsGoi(goi.data || [])
      setCheckInLog(ci.data || [])
      setBuoiTap(bt.data || [])
      setInBody(ib.data || [])
      setApiLatency(Date.now() - t0)
    })
  }, [maHV])

  async function handleGuiDanhGia() {
    if (!danhGiaModal) return
    const r = await guiDanhGia(danhGiaModal.MaBuoiTap, { soSao, nhanXet })
    if (r.success) {
      setBuoiTap(prev => prev.map(b => b.MaBuoiTap === danhGiaModal.MaBuoiTap ? { ...b, DaDanhGia: 1 } : b))
      addToast({ type: 'success', message: 'Đã gửi đánh giá thành công. Cảm ơn bạn!' })
      setDanhGiaModal(null)
    }
  }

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
          {/* Giữ tab PT được mount để không mất lựa chọn khi chuyển tab. */}
          <div hidden={activeTab !== 0}>
            <DatLichPTTab maHV={maHV} dsGoi={dsGoi} />
          </div>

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
