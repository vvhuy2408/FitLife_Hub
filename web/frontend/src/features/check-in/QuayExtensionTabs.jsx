import React, { useState } from 'react'
import { Search, Clock, AlertTriangle } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import {
  MOCK_HV_DANH_SACH, MOCK_DANG_KY, MOCK_CHECK_IN_LOG,
  MOCK_HV_SAP_HET_HAN, MOCK_HV_VANG_MAT
} from '../../mock'

/** CN07 — Lễ tân tra cứu nhanh tình trạng gói & thẻ tại quầy (Read-only) */
export function TraCuuNhanhGoiTab() {
  const [q, setQ] = useState('')
  const [matches, setMatches] = useState(MOCK_HV_DANH_SACH)
  const [selected, setSelected] = useState(MOCK_HV_DANH_SACH[0])

  function handleSearch(e) {
    e.preventDefault()
    const kw = q.trim().toLowerCase()
    const list = !kw ? MOCK_HV_DANH_SACH : MOCK_HV_DANH_SACH.filter(hv =>
      hv.HoTen.toLowerCase().includes(kw) || hv.SDT.includes(kw) ||
      hv.CCCD.includes(kw) || hv.MaQR.toLowerCase().includes(kw) || String(hv.MaHV) === kw
    )
    setMatches(list)
    if (list.length === 1) setSelected(list[0])
    else setSelected(null)
  }

  return (
    <div className="space-y-4">
      <form onSubmit={handleSearch} className="card p-4 flex flex-wrap gap-2 items-center">
        <input className="input-field flex-1" placeholder="Nhập SĐT, CCCD, Mã QR, Mã HV hoặc Họ tên..."
          value={q} onChange={e => setQ(e.target.value)} />
        <button type="submit" className="btn-primary flex items-center gap-2">
          <Search className="w-4 h-4" /> Tra cứu nhanh (CN07)
        </button>
      </form>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        <div className="card p-4 space-y-2">
          <div className="text-xs font-bold uppercase text-slate-500">Danh sách khớp ({matches.length})</div>
          {matches.map(hv => (
            <button key={hv.MaHV} onClick={() => setSelected(hv)}
              className={`w-full text-left p-3 rounded-lg border transition ${selected?.MaHV === hv.MaHV ? 'border-accent bg-accent-light' : 'border-slate-200 hover:bg-slate-50'}`}>
              <div className="font-semibold text-sm text-slate-800">{hv.HoTen}</div>
              <div className="text-xs text-slate-500">MaHV: {hv.MaHV} · SĐT: {hv.SDT.slice(0, 4)}***{hv.SDT.slice(-3)}</div>
            </button>
          ))}
        </div>

        <div className="lg:col-span-2 card p-5">
          {!selected ? (
            <p className="text-sm text-slate-400 text-center py-8">Chọn 1 hội viên bên trái để xem chi tiết thẻ và gói tập (BR-CN07-02).</p>
          ) : (
            <div className="space-y-4">
              <div className="flex items-start justify-between border-b pb-3">
                <div>
                  <h4 className="font-bold text-slate-800 text-base">{selected.HoTen}</h4>
                  <p className="text-xs text-slate-500">Cơ sở gốc: {selected.TenCN} · Hạng: {selected.Hang}</p>
                </div>
                <span className={`badge ${selected.TrangThaiThe === 'DangHoatDong' ? 'bg-emerald-100 text-emerald-700' : 'bg-red-100 text-red-700'}`}>
                  Thẻ {selected.MaThe}: {selected.TrangThaiThe === 'DangHoatDong' ? 'Đang hoạt động' : 'Bị khóa'}
                </span>
              </div>
              <div className="text-xs font-mono bg-slate-50 p-2 rounded border">Mã QR: {selected.MaQR}</div>
              <div>
                <div className="text-xs font-bold uppercase text-slate-500 mb-2">Gói dịch vụ đang đăng ký</div>
                <table className="w-full text-sm">
                  <thead><tr className="text-xs text-slate-500 border-b">
                    <th className="text-left pb-2">Tên gói</th>
                    <th className="text-left pb-2">Hiệu lực</th>
                    <th className="text-right pb-2">Buổi PT còn</th>
                    <th className="text-right pb-2">Trạng thái</th>
                  </tr></thead>
                  <tbody>
                    {MOCK_DANG_KY.map(g => (
                      <tr key={g.MaDK} className="border-b border-slate-50">
                        <td className="py-2 font-medium">{g.TenGoi}</td>
                        <td className="py-2 text-xs text-slate-500">{g.NgayBatDau} → {g.NgayHetHan}</td>
                        <td className="py-2 text-right font-semibold">{g.SoBuoiConLai ?? '—'}</td>
                        <td className="py-2 text-right"><span className="badge bg-emerald-100 text-emerald-700">{g.TrangThai}</span></td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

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
