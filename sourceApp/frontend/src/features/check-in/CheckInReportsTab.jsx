import DateInput from '../../components/DateInput'
import CompactList from '../../components/CompactList'
import React, { useEffect, useRef, useState } from 'react'
import { Clock, AlertTriangle } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import { useApp } from '../../context/AppContext'
import { useAuthSession } from '../auth-session'
import { getAttendance, getFollowUp } from './reports-api'
import { formatDate, formatDateTime } from '../../utils/formatDate'

const today = () => new Date(Date.now() + 7 * 3600000).toISOString().slice(0, 10)
const FOLLOW_UP_PAGES = { trangSapHet: '1', trangVang: '1' }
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

function CareGroup({ group, groupKey }) {
  const [expanded, setExpanded] = useState(false)
  const [result, setResult] = useState(null)
  const label = groupKey === 'SapHet' ? 'Sắp hết gói' : 'Lâu ngày chưa quay lại'
  const color = groupKey === 'SapHet' ? 'bg-amber-50 border-amber-200' : 'bg-red-50 border-red-200'
  useEffect(() => {
    if (!expanded || group.TongTrang <= 1) return
    const controller = new AbortController()
    setResult(null)
    async function loadAll() {
      const rows = new Map(group.DanhSach.map(row => [row.MaDK, row]))
      for (let page = 2; page <= group.TongTrang; page++) {
        const { data } = await getFollowUp({ trangSapHet: groupKey === 'SapHet' ? String(page) : '1', trangVang: groupKey === 'Vang' ? String(page) : '1' }, { signal: controller.signal })
        if (controller.signal.aborted) return
        data[groupKey].DanhSach.forEach(row => rows.set(row.MaDK, row))
      }
      if (!controller.signal.aborted) setResult({ rows: [...rows.values()] })
    }
    loadAll().catch(error => { if (!controller.signal.aborted) setResult({ error: error.message }) })
    return () => controller.abort()
  }, [expanded, group, groupKey])
  const rows = expanded ? result?.rows ?? group.DanhSach : group.DanhSach.slice(0, 5)
  const loading = expanded && group.TongTrang > 1 && !result
  return <div className="card p-5 min-w-0" aria-label={label}>
    <h4 className="text-sm font-bold text-slate-800 flex items-center gap-2"><AlertTriangle className={`w-4 h-4 ${groupKey === 'SapHet' ? 'text-amber-500' : 'text-red-500'}`} />{label}</h4>
    <p className="text-sm font-semibold text-slate-700 mt-2">{group.TongHoiVien} hội viên · {group.TongDangKy} gói đã đăng ký</p>
    <p className="text-xs text-slate-500 mt-1 mb-3">{groupKey === 'SapHet' ? 'Gói trọn gói hết hạn trong 7 ngày tới hoặc gói PT chỉ còn 1–3 buổi tập.' : 'Hội viên chưa quay lại từ 30 ngày, hoặc gói đã bắt đầu hơn 30 ngày nhưng hội viên chưa đến tập.'}</p>
    {!rows.length && <p className="text-sm text-slate-500">Chưa có hội viên trong nhóm này.</p>}
    <div className="space-y-2">{rows.map(d => <article key={d.MaDK} className={`p-3 rounded-xl border text-xs space-y-1 break-words ${color}`}>
      <p className="font-bold text-slate-800">{d.HoTen}</p><p>{d.SDT}</p><p>{d.TenGoi}</p>
      <p>{d.LoaiGoi === 'GoiPT' ? `Còn ${d.SoBuoiConLai} buổi` : `Hết hạn: ${formatDate(d.NgayHetHan)}`}</p>
      {groupKey === 'Vang' && <p>{d.LanCuoiVN ? `Lần đến gần nhất: ${formatDateTime(d.LanCuoiVN)} · ${d.SoNgayVang} ngày chưa quay lại` : `Chưa đến tập · Gói đã bắt đầu ${d.SoNgayVang} ngày`}</p>}
    </article>)}</div>
    {loading && <p role="status" className="text-xs text-slate-500 mt-3">Đang tải toàn bộ danh sách...</p>}
    {result?.error && expanded && <p role="alert" className="text-sm text-red-600 mt-3">{result.error} Hãy thu gọn rồi mở lại để thử lại.</p>}
    {(group.TongDangKy > 5 || group.DanhSach.length > 5) && <button type="button" className="text-sm font-semibold text-accent mt-3" aria-label={`${label}: ${expanded ? 'Thu gọn' : 'Xem thêm'}`} aria-expanded={expanded} onClick={() => setExpanded(value => !value)}>{expanded ? 'Thu gọn' : 'Xem thêm'}</button>}
  </div>
}

export default function CheckInReportsTab() {
  const { currentAccount } = useApp(), session = useAuthSession()
  const canRead = currentAccount.role === 'QuanLy' && session?.account.id === currentAccount.id
  const owner = `${currentAccount.id}-${session?.generation ?? 0}`
  const [filters, setFilters] = useState(() => ({ ngay: today(), tuGio: '0', denGio: '24', trang: '1' }))
  const [draft, setDraft] = useState(filters)
  const attendance = useReport(getAttendance, filters, owner, canRead), care = useReport(getFollowUp, FOLLOW_UP_PAGES, owner, canRead)
  const a = attendance.data, c = care.data
  useEffect(() => { const initial = { ngay: today(), tuGio: '0', denGio: '24', trang: '1' }; setFilters(initial); setDraft(initial) }, [owner])

  if (!canRead) return <p className="text-sm text-slate-500">Đăng nhập bằng tài khoản quản lý chi nhánh để xem danh sách check-in và hội viên cần chăm sóc.</p>
  return <div className="space-y-6">
    <div className="flex flex-wrap justify-between items-center gap-3">
      <p className="text-sm text-slate-600">Phạm vi: <strong>{currentAccount.TenCN || `Chi nhánh ${currentAccount.MaCN}`}</strong></p>
      <RefreshButton label="Tải lại danh sách" onClick={() => { attendance.refresh(); care.refresh() }} loading={attendance.loading || care.loading} />
    </div>
    <section className="card p-5 space-y-4" aria-label="Danh sách check-in">
      <h3 className="text-sm font-bold text-slate-800 flex items-center gap-2"><Clock className="w-4 h-4 text-accent" /> Check-in theo ngày và khung giờ</h3>
      <form className="flex flex-wrap items-end gap-3" aria-label="Lọc check-in theo giờ" onSubmit={e => { e.preventDefault(); if (Number(draft.tuGio) >= Number(draft.denGio)) return; setFilters({ ...draft, trang: '1' }); attendance.refresh() }}>
        <label><span className="label">Ngày check-in</span><DateInput aria-label="Ngày check-in"  className="input-field" required value={draft.ngay} onChange={e => setDraft(p => ({ ...p, ngay: e.target.value }))} /></label>
        <label><span className="label">Từ giờ (gồm)</span><select aria-label="Check-in từ giờ" className="input-field" value={draft.tuGio} onChange={e => setDraft(p => ({ ...p, tuGio: e.target.value }))}>{Array.from({ length: 24 }, (_, h) => <option key={h} value={h}>{hourLabel(h)}</option>)}</select></label>
        <label><span className="label">Đến giờ (không gồm)</span><select aria-label="Check-in đến giờ" className="input-field" value={draft.denGio} onChange={e => setDraft(p => ({ ...p, denGio: e.target.value }))}>{Array.from({ length: 24 }, (_, i) => i + 1).map(h => <option key={h} value={h}>{hourLabel(h)}</option>)}</select></label>
        <button className="btn-primary" disabled={Number(draft.tuGio) >= Number(draft.denGio)}>Xem check-in</button>
      </form>
      {Number(draft.tuGio) >= Number(draft.denGio) && <p role="alert" className="text-sm text-red-600">Giờ bắt đầu phải nhỏ hơn giờ kết thúc.</p>}
      <p className="text-xs text-slate-500">Khung giờ lấy từ đầu giờ, gồm giờ bắt đầu và không gồm giờ kết thúc; 24:00 là cuối ngày. Thống kê lượt vào, không phải số người đang có mặt vì không ghi nhận check-out.</p>
      {attendance.loading && <p role="status" className="text-sm text-slate-500">Đang tải check-in...</p>}
      {attendance.error && <p role="alert" className="text-sm text-red-600">{attendance.error}</p>}
      {a && <>
        <p className="text-sm text-slate-700">Ngày {formatDate(a.NgayVN)} · {hourLabel(a.TuGio)}–{hourLabel(a.DenGio)} · <strong>{a.TongLuot} lượt vào</strong> · <strong>{a.TongHoiVien} hội viên khác nhau</strong></p>
        <div className="overflow-x-auto">
          <div role="img" aria-label="Phân bố lượt check-in theo giờ" className="flex items-end gap-2 h-32 border-b border-slate-200 pb-1" style={{ minWidth: a.TongHopGio.length > 12 ? 600 : undefined }}>
            {a.TongHopGio.map(h => <div key={h.GioVN} className="flex-1 h-full min-w-5 flex flex-col justify-end items-center gap-1 text-xs text-slate-500" title={`${hourLabel(h.GioVN)}: ${h.SoLuot} lượt, ${h.SoHoiVien} hội viên`}>
              <span>{h.SoLuot}</span><div className="bg-accent rounded-t w-full max-w-10" style={{ height: `${Number(h.SoLuot) / Math.max(1, ...a.TongHopGio.map(g => Number(g.SoLuot))) * 75}px`, minHeight: Number(h.SoLuot) ? 3 : 0 }} /><span>{String(h.GioVN).padStart(2, '0')}h</span>
            </div>)}
          </div>
        </div>
        {!a.DanhSach.length ? <p className="text-sm text-slate-500">Không có lượt check-in trong ngày/khung giờ này.</p> : <CompactList items={a.DanhSach} label="Tìm check-in trong trang" placeholder="Tìm hội viên trong trang hiện tại...">{visibleRows => (<div className="overflow-x-auto"><table className="w-full text-sm">
          <thead><tr className="text-xs text-slate-500 border-b">{['Mã lượt', 'Hội viên', 'Cổng quét', 'Giờ vào (Việt Nam)'].map(label => <th key={label} className="text-left pb-2 pr-3">{label}</th>)}</tr></thead>
          <tbody>{visibleRows.map(l => <tr key={l.MaCheckIn} className="border-b border-slate-50"><td className="py-2 pr-3 text-xs font-mono">#{l.MaCheckIn}</td><td className="py-2 pr-3"><span className="font-medium">{l.HoTen}</span><span className="text-xs text-slate-500"> · #{l.MaHV}</span></td><td className="py-2 pr-3 text-xs">{l.TenThietBi} · #{l.MaThietBi}</td><td className="py-2 text-xs whitespace-nowrap">{formatDateTime(l.GioVaoVN)}</td></tr>)}</tbody>
        </table></div>)}</CompactList>}
        <Pages value={a} label="Check-in" loading={attendance.loading} onChange={n => setFilters(p => ({ ...p, trang: String(n) }))} />
      </>}
    </section>
    <section className="space-y-3" aria-label="Hội viên cần chăm sóc">
      <h3 className="text-sm font-bold text-slate-800">Hội viên cần chăm sóc {c ? `· Ngày ${formatDate(c.NgayVN)}` : ''}</h3>
      <p className="text-xs text-slate-500">Gồm gói trọn gói của hội viên thuộc chi nhánh và gói PT đăng ký tại đây. Lần đến gần nhất được tính trên toàn chuỗi; một hội viên có thể xuất hiện ở cả hai nhóm.</p>
      {care.loading && <p role="status" className="text-sm text-slate-500">Đang tải danh sách chăm sóc...</p>}
      {care.error && <p role="alert" className="text-sm text-red-600">{care.error}</p>}
      {c && <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        {['SapHet', 'Vang'].map(key => <CareGroup key={key} groupKey={key} group={c[key]} />)}
      </div>}
    </section>
  </div>
}
