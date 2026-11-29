import React, { useEffect, useRef, useState } from 'react'
import { Clock, AlertTriangle, RefreshCw } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { useHuySession } from '../huy-session'
import { getAttendance, getFollowUp } from './reports-api'

const today = () => new Date(Date.now() + 7 * 3600000).toISOString().slice(0, 10)
const hourLabel = h => `${String(h).padStart(2, '0')}:00`
function useReport(load, filters, owner, enabled) {
  const [reload, setReload] = useState(0), [result, setResult] = useState(null), version = useRef(0)
  const key = `${owner}-${JSON.stringify(filters)}-${reload}`
  useEffect(() => {
    const abort = new AbortController(), current = ++version.current
    setResult(null)
    if (!enabled) return () => abort.abort()
    load(filters, { signal: abort.signal }).then(r => {
      if (!abort.signal.aborted && version.current === current) setResult({ key, data: r.data })
    }).catch(e => {
      if (!abort.signal.aborted && version.current === current) setResult({ key, error: e.message })
    })
    return () => abort.abort()
  }, [key, enabled])
  const visible = enabled && result?.key === key
  return { data: visible ? result.data : null, error: visible ? result.error : '', loading: enabled && !visible, refresh: () => setReload(n => n + 1) }
}
function Pages({ value, label, loading, onChange }) {
  if (!value || value.TongTrang <= 1) return null
  return <div className="flex flex-wrap justify-between items-center gap-2 text-xs mt-3">
    <span>Trang {value.Trang}/{value.TongTrang} · tối đa 50 dòng/trang</span>
    <div className="flex gap-2"><button type="button" className="btn-secondary text-xs" aria-label={`${label}: trang trước`} disabled={loading || value.Trang <= 1} onClick={() => onChange(value.Trang - 1)}>Trước</button><button type="button" className="btn-secondary text-xs" aria-label={`${label}: trang sau`} disabled={loading || value.Trang >= value.TongTrang} onClick={() => onChange(value.Trang + 1)}>Sau</button></div>
  </div>
}

export default function CheckInReportsTab() {
  const { currentAccount } = useApp(), session = useHuySession()
  const canRead = currentAccount.role === 'QuanLy' && session?.account.id === currentAccount.id
  const owner = `${currentAccount.id}-${session?.generation ?? 0}`
  const [filters, setFilters] = useState(() => ({ ngay: today(), tuGio: '0', denGio: '24', trang: '1' }))
  const [draft, setDraft] = useState(filters), [pages, setPages] = useState({ trangSapHet: '1', trangVang: '1' })
  const attendance = useReport(getAttendance, filters, owner, canRead), care = useReport(getFollowUp, pages, owner, canRead)
  const a = attendance.data, c = care.data
  useEffect(() => { const initial = { ngay: today(), tuGio: '0', denGio: '24', trang: '1' }; setFilters(initial); setDraft(initial); setPages({ trangSapHet: '1', trangVang: '1' }) }, [owner])

  if (!canRead) return <p className="text-sm text-slate-500">Đăng nhập bằng tài khoản quản lý chi nhánh để xem danh sách check-in và hội viên cần chăm sóc.</p>
  return <div className="space-y-6">
    <div className="flex flex-wrap justify-between items-center gap-3">
      <p className="text-sm text-slate-600">Phạm vi: <strong>{currentAccount.TenCN || `Chi nhánh #${currentAccount.MaCN}`}</strong> · Ngày và giờ Việt Nam (UTC+7).</p>
      <button className="btn-secondary flex gap-2 items-center" onClick={() => { attendance.refresh(); care.refresh() }} disabled={attendance.loading || care.loading}><RefreshCw className="w-4 h-4" /> Tải lại danh sách</button>
    </div>
    <section className="card p-5 space-y-4" aria-label="CN04 danh sách check-in">
      <h3 className="text-sm font-bold text-slate-800 flex items-center gap-2"><Clock className="w-4 h-4 text-accent" /> CN04: Check-in theo ngày và khung giờ</h3>
      <form className="flex flex-wrap items-end gap-3" aria-label="Lọc check-in theo giờ" onSubmit={e => { e.preventDefault(); if (Number(draft.tuGio) >= Number(draft.denGio)) return; setFilters({ ...draft, trang: '1' }); attendance.refresh() }}>
        <label><span className="label">Ngày check-in</span><input aria-label="Ngày check-in" type="date" className="input-field" required value={draft.ngay} onChange={e => setDraft(p => ({ ...p, ngay: e.target.value }))} /></label>
        <label><span className="label">Từ giờ (gồm)</span><select aria-label="Check-in từ giờ" className="input-field" value={draft.tuGio} onChange={e => setDraft(p => ({ ...p, tuGio: e.target.value }))}>{Array.from({ length: 24 }, (_, h) => <option key={h} value={h}>{hourLabel(h)}</option>)}</select></label>
        <label><span className="label">Đến giờ (không gồm)</span><select aria-label="Check-in đến giờ" className="input-field" value={draft.denGio} onChange={e => setDraft(p => ({ ...p, denGio: e.target.value }))}>{Array.from({ length: 24 }, (_, i) => i + 1).map(h => <option key={h} value={h}>{hourLabel(h)}</option>)}</select></label>
        <button className="btn-primary" disabled={Number(draft.tuGio) >= Number(draft.denGio)}>Xem check-in</button>
      </form>
      {Number(draft.tuGio) >= Number(draft.denGio) && <p role="alert" className="text-sm text-red-600">Giờ bắt đầu phải nhỏ hơn giờ kết thúc.</p>}
      <p className="text-xs text-slate-500">Khung giờ lấy từ đầu giờ, gồm giờ bắt đầu và không gồm giờ kết thúc; 24:00 là cuối ngày. Thống kê lượt vào, không phải số người đang có mặt vì không ghi nhận check-out.</p>
      {attendance.loading && <p role="status" className="text-sm text-slate-500">Đang tải check-in...</p>}
      {attendance.error && <p role="alert" className="text-sm text-red-600">CN04: {attendance.error}</p>}
      {a && <>
        <p className="text-sm text-slate-700">Ngày {a.NgayVN} · {hourLabel(a.TuGio)}–{hourLabel(a.DenGio)} · <strong>{a.TongLuot} lượt vào</strong> · <strong>{a.TongHoiVien} hội viên khác nhau</strong></p>
        <div className="overflow-x-auto">
          <div role="img" aria-label="Phân bố lượt check-in theo giờ" className="flex items-end gap-2 h-32 border-b border-slate-200 pb-1" style={{ minWidth: a.TongHopGio.length > 12 ? 600 : undefined }}>
            {a.TongHopGio.map(h => <div key={h.GioVN} className="flex-1 h-full min-w-5 flex flex-col justify-end items-center gap-1 text-xs text-slate-500" title={`${hourLabel(h.GioVN)}: ${h.SoLuot} lượt, ${h.SoHoiVien} hội viên`}>
              <span>{h.SoLuot}</span><div className="bg-accent rounded-t w-full max-w-10" style={{ height: `${Number(h.SoLuot) / Math.max(1, ...a.TongHopGio.map(g => Number(g.SoLuot))) * 75}px`, minHeight: Number(h.SoLuot) ? 3 : 0 }} /><span>{String(h.GioVN).padStart(2, '0')}h</span>
            </div>)}
          </div>
        </div>
        {!a.DanhSach.length ? <p className="text-sm text-slate-500">Không có lượt check-in trong ngày/khung giờ này.</p> : <div className="overflow-x-auto"><table className="w-full text-sm">
          <thead><tr className="text-xs text-slate-500 border-b">{['Mã lượt', 'Hội viên', 'Cổng quét', 'Giờ vào (Việt Nam)'].map(label => <th key={label} className="text-left pb-2 pr-3">{label}</th>)}</tr></thead>
          <tbody>{a.DanhSach.map(l => <tr key={l.MaCheckIn} className="border-b border-slate-50"><td className="py-2 pr-3 text-xs font-mono">#{l.MaCheckIn}</td><td className="py-2 pr-3"><span className="font-medium">{l.HoTen}</span><span className="text-xs text-slate-500"> · #{l.MaHV}</span></td><td className="py-2 pr-3 text-xs">{l.TenThietBi} · #{l.MaThietBi}</td><td className="py-2 text-xs font-mono whitespace-nowrap">{l.GioVaoVN}</td></tr>)}</tbody>
        </table></div>}
        <Pages value={a} label="Check-in" loading={attendance.loading} onChange={n => setFilters(p => ({ ...p, trang: String(n) }))} />
      </>}
    </section>
    <section className="space-y-3" aria-label="CN05 hội viên cần chăm sóc">
      <h3 className="text-sm font-bold text-slate-800">CN05: Hội viên cần chăm sóc {c ? `· Ngày ${c.NgayVN}` : ''}</h3>
      <p className="text-xs text-slate-500">Trọn gói theo chi nhánh hồ sơ; PT theo chi nhánh đăng ký gói PT. Lần check-in cuối tính toàn chuỗi. Một hội viên có thể có nhiều đăng ký và xuất hiện ở cả hai nhóm.</p>
      {care.loading && <p role="status" className="text-sm text-slate-500">Đang tải danh sách chăm sóc...</p>}
      {care.error && <p role="alert" className="text-sm text-red-600">CN05: {care.error}</p>}
      {c && <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        {[['SapHet', 'Sắp hết gói', 'trangSapHet', 'bg-amber-50 border-amber-200', 'text-amber-500'], ['Vang', 'Lâu ngày chưa quay lại', 'trangVang', 'bg-red-50 border-red-200', 'text-red-500']].map(([key, label, pageKey, color, iconColor]) => {
          const group = c[key]
          return <div key={key} className="card p-5 min-w-0">
            <h4 className="text-sm font-bold text-slate-800 flex items-center gap-2"><AlertTriangle className={`w-4 h-4 ${iconColor}`} />{label}</h4>
            <p className="text-xs text-slate-500 mt-2 mb-3">{group.TongHoiVien} hội viên · {group.TongDangKy} đăng ký · {key === 'SapHet' ? 'Trọn gói: 0–7 ngày; PT: còn 1–3 buổi.' : 'Đã từng đến: từ 30 ngày; chưa từng đến: gói đã bắt đầu trên 30 ngày.'}</p>
            {!group.DanhSach.length && <p className="text-sm text-slate-500">Không có đăng ký cần chăm sóc trong nhóm này.</p>}
            <div className="space-y-2">{group.DanhSach.map(d => <article key={d.MaDK} className={`p-3 rounded-xl border text-xs space-y-1 break-words ${color}`}>
              <p className="font-bold text-slate-800">{d.HoTen} · #{d.MaHV}</p><p>{d.SDT} · Đăng ký #{d.MaDK}</p><p>{d.TenGoi}</p>
              <p>{d.LoaiGoi === 'GoiPT' ? `Còn ${d.SoBuoiConLai} buổi · Chi nhánh PT #${d.MaCN_PT}` : `Hạn: ${d.NgayHetHan} · Chi nhánh hồ sơ #${d.MaCNHoSo}`}</p>
              {key === 'Vang' && <p>Lần vào cuối: {d.LanCuoiVN || 'Chưa từng check-in'} · {d.SoNgayVang} ngày {d.LanCuoiVN ? 'chưa quay lại' : 'từ khi gói bắt đầu'}</p>}
            </article>)}</div>
            <Pages value={group} label={label} loading={care.loading} onChange={n => setPages(p => ({ ...p, [pageKey]: String(n) }))} />
          </div>
        })}
      </div>}
    </section>
  </div>
}
