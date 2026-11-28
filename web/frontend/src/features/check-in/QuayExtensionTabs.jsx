import React, { useState } from 'react'
import { Clock, AlertTriangle } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import {
  MOCK_CHECK_IN_LOG,
  MOCK_HV_SAP_HET_HAN, MOCK_HV_VANG_MAT
} from '../../mock'

/** CN04 & CN05 — DS check-in theo khung giờ & HV sắp hết hạn / vắng mặt */
export function CheckInKhungGioVaCanhBaoTab() {
  const { currentAccount } = useApp()
  const [ngay, setNgay] = useState('2026-11-21')
  const [tuGio, setTuGio] = useState('08:00')
  const [denGio, setDenGio] = useState('20:00')

  const filteredLogs = MOCK_CHECK_IN_LOG.filter(l => {
    const gio = l.GioVaoUTC.slice(11, 16)
    return gio >= tuGio && gio <= denGio
  })

  return (
    <div className="space-y-6">
      {/* CN04 */}
      <div className="card p-5">
        <div className="flex flex-wrap items-end justify-between gap-3 mb-4">
          <h3 className="text-sm font-bold text-slate-800 flex items-center gap-2">
            <Clock className="w-4 h-4 text-accent" /> CN04: Danh sách hội viên check-in theo khung giờ ({currentAccount.TenCN})
          </h3>
          <div className="flex gap-2 items-center text-xs">
            <input type="date" className="input-field w-36" value={ngay} onChange={e => setNgay(e.target.value)} />
            <input type="time" className="input-field w-28" value={tuGio} onChange={e => setTuGio(e.target.value)} />
            <span>→</span>
            <input type="time" className="input-field w-28" value={denGio} onChange={e => setDenGio(e.target.value)} />
          </div>
        </div>
        <table className="w-full text-sm">
          <thead><tr className="text-xs text-slate-500 border-b">
            <th className="text-left pb-2">MaHV</th>
            <th className="text-left pb-2">Hội viên</th>
            <th className="text-left pb-2">Cổng quét</th>
            <th className="text-left pb-2">Giờ vào (UTC)</th>
          </tr></thead>
          <tbody>
            {filteredLogs.map(l => (
              <tr key={l.MaCheckIn} className="border-b border-slate-50">
                <td className="py-2 font-mono text-xs">{l.MaHV}</td>
                <td className="py-2 font-medium">{l.TenHoiVien}</td>
                <td className="py-2 text-xs text-slate-500">Thiết bị #{l.MaThietBi}</td>
                <td className="py-2 font-mono text-xs">{l.GioVaoUTC.replace('T', ' ').slice(0, 19)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* CN05 */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <div className="card p-5">
          <h3 className="text-sm font-bold text-slate-800 mb-3 flex items-center gap-2">
            <AlertTriangle className="w-4 h-4 text-amber-500" /> CN05: Gói sắp hết hạn (≤ 7 ngày / ≤ 3 buổi PT)
          </h3>
          <div className="space-y-2">
            {MOCK_HV_SAP_HET_HAN.map(hv => (
              <div key={hv.MaHV} className="p-3 rounded-lg bg-amber-50 border border-amber-200 text-xs flex justify-between items-center">
                <div>
                  <div className="font-bold text-slate-800">{hv.HoTen} · {hv.SDT}</div>
                  <div className="text-slate-600">{hv.TenGoi} (Hạn: {hv.NgayHetHan})</div>
                </div>
                <span className="badge bg-amber-100 text-amber-800">{hv.LyDo}</span>
              </div>
            ))}
          </div>
        </div>

        <div className="card p-5">
          <h3 className="text-sm font-bold text-slate-800 mb-3 flex items-center gap-2">
            <AlertTriangle className="w-4 h-4 text-red-500" /> CN05: Hội viên lâu ngày chưa quay lại (≥ 30 ngày)
          </h3>
          <div className="space-y-2">
            {MOCK_HV_VANG_MAT.map(hv => (
              <div key={hv.MaHV} className="p-3 rounded-lg bg-red-50 border border-red-200 text-xs flex justify-between items-center">
                <div>
                  <div className="font-bold text-slate-800">{hv.HoTen} · {hv.SDT}</div>
                  <div className="text-slate-600">{hv.TenGoi} · Check-in gần nhất: {hv.CheckInGanNhat || 'Chưa từng'}</div>
                </div>
                <span className="badge bg-red-100 text-red-700">Vắng {hv.SoNgayVang} ngày</span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}
