import React, { useState, useEffect } from 'react'
import { QrCode, CheckCircle, XCircle, Camera, Zap, Clock } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { checkIn, getCheckInLog } from './api'

const MA_KET_QUA_MSG = {
  DAU_VAO_KHONG_HOP_LE: 'Thiếu hoặc sai dữ liệu quét.',
  CONG_KHONG_HOP_LE:    'Cổng không hợp lệ hoặc đang ngừng hoạt động.',
  THE_KHONG_HOP_LE:     'Mã thẻ không hợp lệ hoặc thẻ đã bị khóa.',
  GOI_KHONG_DU_DIEU_KIEN: 'Hội viên chưa có gói đủ điều kiện để vào cổng. Vé Spa lẻ không cấp quyền check-in.',
}

const THIET_BI = [
  { MaThietBi: 1, TenThietBi: 'Thiết bị #1 — Cổng chính CN01' },
  { MaThietBi: 2, TenThietBi: 'Thiết bị #2 — Cổng phụ CN01' },
  { MaThietBi: 3, TenThietBi: 'Thiết bị #3 — Lối ra CN01' },
]

const TEST_QR = [
  { label: 'QR Hợp lệ',    value: 'T5-HUY-TRON-HOAT_DONG', color: 'bg-emerald-100 text-emerald-700' },
  { label: 'Gói hết hạn',  value: 'T5-HUY-TRON_HET_HAN',   color: 'bg-amber-100 text-amber-700' },
  { label: 'Thẻ bị khóa',  value: 'T5-HUY-THE_KHOA',       color: 'bg-red-100 text-red-700' },
]

export default function CheckInPage() {
  const { addToast, setApiLatency } = useApp()
  const [maThietBi, setMaThietBi] = useState(1)
  const [maQR, setMaQR] = useState('')
  const [result, setResult] = useState(null)
  const [loading, setLoading] = useState(false)
  const [logs, setLogs] = useState([])

  useEffect(() => {
    getCheckInLog(maThietBi).then(r => setLogs(r.data || []))
  }, [maThietBi])

  async function handleCheckIn(qr = maQR) {
    if (!qr.trim()) {
      addToast({ type: 'warning', title: 'Thiếu mã QR', message: 'Vui lòng nhập hoặc quét mã QR.' })
      return
    }
    setLoading(true)
    const t0 = Date.now()
    const r = await checkIn({ MaQR: qr.trim(), MaThietBi: maThietBi })
    setApiLatency(Date.now() - t0)
    setLoading(false)
    setResult(r)
    if (r.DuocVao) {
      setLogs(prev => [{ MaCheckIn: r.MaCheckIn, MaHV: r.MaHV, MaThietBi: r.MaThietBi, GioVaoUTC: r.GioVaoUTC, MaKetQua: 'OK' }, ...prev.slice(0, 9)])
    }
  }

  return (
    <div className="flex gap-6 h-full">
      {/* ── Cột trái ── */}
      <div className="flex-[45] flex flex-col gap-4">
        <div className="card p-5">
          <label className="label">Chọn cổng kiểm soát</label>
          <select className="input-field mb-4"
            value={maThietBi} onChange={e => setMaThietBi(parseInt(e.target.value))}>
            {THIET_BI.map(t => <option key={t.MaThietBi} value={t.MaThietBi}>{t.TenThietBi}</option>)}
          </select>

          {/* Camera giả lập */}
          <div className="bg-slate-900 rounded-xl aspect-square flex flex-col items-center justify-center mb-4 relative overflow-hidden">
            <div className="absolute inset-4 border-2 border-accent/50 rounded-xl" />
            <div className="absolute top-6 left-6 w-6 h-6 border-t-2 border-l-2 border-accent rounded-tl" />
            <div className="absolute top-6 right-6 w-6 h-6 border-t-2 border-r-2 border-accent rounded-tr" />
            <div className="absolute bottom-6 left-6 w-6 h-6 border-b-2 border-l-2 border-accent rounded-bl" />
            <div className="absolute bottom-6 right-6 w-6 h-6 border-b-2 border-r-2 border-accent rounded-br" />
            <Camera className="w-16 h-16 text-slate-600 mb-2" />
            <p className="text-slate-500 text-sm">Camera giả lập</p>
            <p className="text-slate-600 text-xs mt-1">Dùng ô nhập tay bên dưới</p>
          </div>

          <label className="label">Nhập mã QR thủ công</label>
          <div className="flex gap-2 mb-3">
            <input className="input-field flex-1 font-mono text-sm"
              placeholder="T5-HUY-TRON_HET_HAN"
              value={maQR} onChange={e => setMaQR(e.target.value)}
              onKeyDown={e => e.key === 'Enter' && handleCheckIn()}
            />
            <button className="btn-primary px-5 flex items-center gap-2" onClick={() => handleCheckIn()} disabled={loading}>
              <QrCode className="w-4 h-4" />
              {loading ? '...' : 'Quét'}
            </button>
          </div>

          <div className="flex gap-2 flex-wrap">
            {TEST_QR.map(t => (
              <button key={t.value}
                className={`badge cursor-pointer hover:opacity-80 transition ${t.color}`}
                onClick={() => { setMaQR(t.value); handleCheckIn(t.value) }}
              >
                {t.label}
              </button>
            ))}
          </div>
        </div>
      </div>

      {/* ── Cột phải ── */}
      <div className="flex-[55] flex flex-col gap-4">
        {/* Banner kết quả */}
        {result ? (
          <div className={`card p-6 border-2 ${result.DuocVao ? 'border-emerald-400 bg-emerald-50' : 'border-red-400 bg-red-50'}`}>
            <div className="flex items-center gap-4">
              {result.DuocVao
                ? <CheckCircle className="w-14 h-14 text-emerald-500 shrink-0" />
                : <XCircle className="w-14 h-14 text-red-500 shrink-0" />
              }
              <div>
                <div className={`text-2xl font-black tracking-wide ${result.DuocVao ? 'text-emerald-700' : 'text-red-700'}`}>
                  {result.DuocVao ? 'ĐƯỢC PHÉP VÀO (OK)' : 'TỪ CHỐI VÀO CỔNG'}
                </div>
                {!result.DuocVao && (
                  <div className="mt-1">
                    <span className="font-mono text-sm font-bold text-red-600">{result.MaKetQua}</span>
                    <p className="text-sm text-red-600 mt-0.5">{MA_KET_QUA_MSG[result.MaKetQua] || 'Lỗi không xác định.'}</p>
                  </div>
                )}
              </div>
            </div>
            {result.DuocVao && (
              <div className="grid grid-cols-3 gap-3 mt-4 text-sm">
                {[
                  ['MaCheckIn', result.MaCheckIn],
                  ['MaHV', result.MaHV],
                  ['MaCN', result.MaCN],
                  ['MaThietBi', result.MaThietBi],
                  ['GioVaoUTC', result.GioVaoUTC ? new Date(result.GioVaoUTC).toLocaleTimeString('vi-VN') : '—'],
                ].map(([k, v]) => (
                  <div key={k} className="bg-white rounded-lg p-3 border border-emerald-200">
                    <div className="text-xs text-slate-400 mb-0.5">{k}</div>
                    <div className="font-bold text-slate-800 font-mono">{v}</div>
                  </div>
                ))}
              </div>
            )}
          </div>
        ) : (
          <div className="card p-10 flex flex-col items-center justify-center text-slate-400">
            <Zap className="w-16 h-16 mb-3 text-slate-300" />
            <p className="text-lg font-semibold">Chờ quét mã QR...</p>
            <p className="text-sm mt-1">Kết quả kiểm soát sẽ hiện tại đây</p>
          </div>
        )}

        {/* Nhật ký */}
        <div className="card p-5">
          <h3 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <Clock className="w-4 h-4 text-accent" /> Nhật ký check-in gần đây trong ca
          </h3>
          <div className="overflow-x-auto">
            <table className="w-full text-xs">
              <thead><tr className="text-slate-500 border-b border-slate-100">
                {['MaCheckIn','MaHV','MaThietBi','Giờ vào','Kết quả'].map(h => (
                  <th key={h} className="text-left pb-2 font-semibold">{h}</th>
                ))}
              </tr></thead>
              <tbody>
                {logs.map((l, i) => (
                  <tr key={i} className="border-b border-slate-50 hover:bg-slate-50">
                    <td className="py-2 font-mono">{l.MaCheckIn}</td>
                    <td>{l.MaHV}</td>
                    <td>{l.MaThietBi}</td>
                    <td>{l.GioVaoUTC ? new Date(l.GioVaoUTC).toLocaleTimeString('vi-VN') : '—'}</td>
                    <td>
                      <span className={`badge ${l.MaKetQua === 'OK' ? 'bg-emerald-100 text-emerald-700' : 'bg-red-100 text-red-700'}`}>
                        {l.MaKetQua}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  )
}
