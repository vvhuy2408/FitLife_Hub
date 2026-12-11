import DateInput from '../../components/DateInput'
import CompactList from '../../components/CompactList'
import { formatDate } from '../../utils/formatDate'
import React, { useEffect, useRef, useState } from 'react'
import { Sparkles, Calendar, Search } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import { useApp } from '../../context/AppContext'
import { useAuthSession } from '../auth-session'
import { getSpaServices, getSpaTickets, getSpaAppointments, getSpaSlots, saveSpaAppointment, cancelSpaAppointment } from './spa-api'

const day = offset => new Date(Date.now() + offset * 86400000 + 7 * 3600000).toISOString().slice(0, 10)
const formatDay = formatDate
const STATUS = { DaDat: 'Đã đặt', DaHuy: 'Đã hủy', DaHoanThanh: 'Đã hoàn thành' }

export default function DatLichSpaTab() {
  const { currentAccount, addToast } = useApp()
  const session = useAuthSession()
  const canRead = currentAccount.role === 'HoiVien' && session?.account.id === currentAccount.id
  const owner = `${currentAccount.id}-${session?.generation ?? 0}`
  const context = useRef(owner), reading = useRef(0), slotsVersion = useRef(0), writing = useRef(false)
  const recoveryDate = useRef(null)
  context.current = owner
  const [range, setRange] = useState({ tuNgay: day(-30), denNgay: day(90) })
  const [draftRange, setDraftRange] = useState(range)
  const [reload, setReload] = useState(0), [snapshot, setSnapshot] = useState(null)
  const [loading, setLoading] = useState(false), [busy, setBusy] = useState(false), [needsReload, setNeedsReload] = useState(true)
  const [error, setError] = useState(''), [slotsError, setSlotsError] = useState('')
  const [maHD, setMaHD] = useState(''), [maChuyenMon, setMaChuyenMon] = useState(''), [ngayHen, setNgayHen] = useState(day(1))
  const [editing, setEditing] = useState(null), [slots, setSlots] = useState([]), [selectedSlot, setSelectedSlot] = useState('')
  const [slotsLoading, setSlotsLoading] = useState(false)
  const visible = canRead && snapshot?.owner === owner
  const tickets = visible ? snapshot.tickets.filter(t => t.TrangThaiSuDung === 'ChuaDatLich' || t.MaLichSpa === editing?.MaLichSpa) : []
  const ready = visible && !loading && !busy && !needsReload
  const slot = slots.find(s => `${s.MaKTV}-${s.MaCa}` === selectedSlot)

  useEffect(() => {
    context.current = owner
    recoveryDate.current = null
    setBusy(writing.current)
    setSnapshot(null); setEditing(null); setMaHD(''); setMaChuyenMon(''); setNgayHen(day(1)); setError(''); setNeedsReload(true)
    return () => { ++reading.current; ++slotsVersion.current; context.current = null }
  }, [owner])
  useEffect(() => {
    const abort = new AbortController(), version = ++reading.current
    if (!canRead) return () => abort.abort()
    setLoading(true)
    Promise.all([getSpaServices({ signal: abort.signal }), getSpaTickets({ signal: abort.signal }), getSpaAppointments(range, { signal: abort.signal })])
      .then(([services, receipts, appointments]) => {
        if (abort.signal.aborted || version !== reading.current || context.current !== owner) return
        setSnapshot({ owner, services: services.data, tickets: receipts.data, appointments: appointments.data })
        setError('')
        setNeedsReload(false)
        setMaHD(previous => receipts.data.some(t => String(t.MaHD) === previous && (t.TrangThaiSuDung === 'ChuaDatLich' || t.MaLichSpa === editing?.MaLichSpa))
          ? previous : String(receipts.data.find(t => t.TrangThaiSuDung === 'ChuaDatLich')?.MaHD ?? ''))
        setMaChuyenMon(previous => services.data.DichVu.some(s => String(s.MaChuyenMon) === previous) ? previous : String(services.data.DichVu[0]?.MaChuyenMon ?? ''))
      }).catch(e => {
        if (!abort.signal.aborted && version === reading.current && context.current === owner) { setNeedsReload(true); setError(e.message) }
      }).finally(() => { if (!abort.signal.aborted && version === reading.current && context.current === owner) setLoading(false) })
    return () => abort.abort()
  }, [canRead, owner, range, reload])
  useEffect(() => {
    const abort = new AbortController(), version = ++slotsVersion.current
    setSlots([]); setSelectedSlot(''); setSlotsError(''); setSlotsLoading(false)
    if (!ready || !maHD || !maChuyenMon || !ngayHen) return () => abort.abort()
    setSlotsLoading(true)
    getSpaSlots({ maHD, maChuyenMon, ngayHen, ...(editing ? { maLichSpa: editing.MaLichSpa } : {}) }, { signal: abort.signal })
      .then(r => {
        if (!abort.signal.aborted && version === slotsVersion.current && context.current === owner) setSlots(r.data)
      }).catch(e => {
        if (!abort.signal.aborted && version === slotsVersion.current && context.current === owner) setSlotsError(e.message)
      }).finally(() => { if (!abort.signal.aborted && version === slotsVersion.current && context.current === owner) setSlotsLoading(false) })
    return () => abort.abort()
  }, [ready, owner, maHD, maChuyenMon, ngayHen, editing, reload])

  async function mutate(action, message, focusDate) {
    if (!ready || writing.current) return
    writing.current = true; setBusy(true); setNeedsReload(true); setError('')
    recoveryDate.current = focusDate || null
    ++reading.current; ++slotsVersion.current
    const activeOwner = owner
    try {
      await action()
      if (context.current !== activeOwner) return
      if (focusDate && (focusDate < range.tuNgay || focusDate > range.denNgay)) {
        const next = { tuNgay: focusDate, denNgay: focusDate }; setRange(next); setDraftRange(next)
      }
      recoveryDate.current = null
      addToast({ type: 'success', message }); setEditing(null); setReload(n => n + 1)
    } catch (e) {
      if (context.current === activeOwner) setError(`${e.message} Hãy tải lại vé và lịch trước khi thao tác tiếp.`)
    } finally {
      writing.current = false
      if (context.current !== null) setBusy(false)
    }
  }
  function edit(appointment) {
    if (!ready) return
    setSelectedSlot(''); setEditing(appointment); setMaHD(String(appointment.MaHD)); setMaChuyenMon(String(appointment.MaChuyenMon)); setNgayHen(appointment.NgayHen)
  }
  function refresh() {
    if (busy) return
    const attemptedDate = recoveryDate.current
    if (needsReload && attemptedDate && (attemptedDate < range.tuNgay || attemptedDate > range.denNgay)) {
      const next = { tuNgay: attemptedDate, denNgay: attemptedDate }; setRange(next); setDraftRange(next)
    }
    recoveryDate.current = null
    setError(''); setEditing(null); setReload(n => n + 1)
  }

  if (!canRead) return <p className="text-sm text-slate-500">Đăng nhập bằng tài khoản hội viên để xem và đặt lịch Spa của mình.</p>
  return <div className="space-y-4">
    <div className="flex flex-wrap justify-between items-center gap-3">
      <h3 className="font-bold text-slate-800 flex items-center gap-2"><Sparkles className="w-4 h-4 text-accent" /> Đặt lịch Spa</h3>
      <RefreshButton label="Tải lại vé và lịch" loading={loading} disabled={busy} onClick={refresh} />
    </div>
    <p className="text-sm text-slate-500">Mua vé Spa lẻ tại quầy trước khi đặt. Vé dùng tại chi nhánh bán vé; đổi hoặc hủy lịch trước giờ bắt đầu ít nhất 2 giờ.</p>
    {error && <p role="alert" className="text-sm text-red-600 bg-red-50 border border-red-200 rounded-xl p-3">{error}</p>}
    {needsReload && !loading && !busy && <p className="text-sm text-amber-700">Tải lại vé và lịch để kiểm tra trạng thái trước khi đặt, đổi hoặc hủy.</p>}
    {loading && <p role="status" className="text-sm text-slate-500">Đang tải vé và lịch Spa...</p>}
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <form className="space-y-3 border border-slate-200 rounded-xl p-4" aria-label="Đặt lịch Spa" onSubmit={e => {
        e.preventDefault(); if (!slot || slotsLoading || !tickets.some(t => String(t.MaHD) === maHD)) return
        mutate(() => saveSpaAppointment({ maHD: Number(maHD), maChuyenMon: Number(maChuyenMon), ngayHen, maKTV: slot.MaKTV, maCa: slot.MaCa }, editing?.MaLichSpa), editing ? 'Đã đổi lịch Spa.' : 'Đã đặt lịch Spa.', ngayHen)
      }}>
        <h4 className="font-bold text-sm text-slate-800">{editing ? 'Đổi lịch Spa' : 'Chọn vé và ca hẹn'}</h4>
        <fieldset disabled={!ready} className="space-y-3">
          <label className="block"><span className="label">Vé Spa đã thanh toán</span><select aria-label="Vé Spa đã thanh toán" className="input-field" value={maHD} disabled={!ready || !!editing} onChange={e => { setSelectedSlot(''); setMaHD(e.target.value) }}>
            {!tickets.length && <option value="">Không có vé Spa khả dụng</option>}
            {tickets.map(t => <option key={t.MaHD} value={t.MaHD}>HĐ #{t.MaHD} · {t.TenCN}</option>)}
          </select></label>
          <label className="block"><span className="label">Dịch vụ massage</span><select aria-label="Dịch vụ massage" className="input-field" value={maChuyenMon} onChange={e => { setSelectedSlot(''); setMaChuyenMon(e.target.value) }}>
            {!visible || !snapshot.services.DichVu.length ? <option value="">Chưa có dịch vụ Spa</option> : snapshot.services.DichVu.map(s => <option key={s.MaChuyenMon} value={s.MaChuyenMon}>{s.TenChuyenMon}</option>)}
          </select></label>
          <label className="block"><span className="label">Ngày hẹn</span><DateInput aria-label="Ngày hẹn Spa"  className="input-field" value={ngayHen} min={visible ? snapshot.services.NgayVN : undefined} required onChange={e => { setSelectedSlot(''); setNgayHen(e.target.value) }} /></label>
          <label className="block"><span className="label">Ca trống và kỹ thuật viên</span><select aria-label="Ca trống và kỹ thuật viên" className="input-field" value={selectedSlot} disabled={!ready || slotsLoading} required onChange={e => setSelectedSlot(e.target.value)}>
            <option value="">{slotsLoading ? 'Đang tìm ca trống...' : 'Chọn ca và kỹ thuật viên'}</option>
            {slots.map(s => <option key={`${s.MaKTV}-${s.MaCa}`} value={`${s.MaKTV}-${s.MaCa}`}>{s.GioBatDau}–{s.GioKetThuc} · {s.TenKTV}</option>)}
          </select></label>
          {slotsError && <p role="alert" className="text-sm text-red-600">{slotsError}</p>}
          {ready && maHD && maChuyenMon && !slotsLoading && !slotsError && !slots.length && <p className="text-sm text-slate-500">Không còn ca phù hợp. Chọn ngày hoặc dịch vụ khác.</p>}
          {!tickets.length && visible && <p className="text-sm text-slate-500">Bạn chưa có vé Spa chưa sử dụng. Mua vé tại quầy, hoặc hủy lịch hợp lệ để dùng lại vé.</p>}
          <button className="btn-primary w-full" type="submit" disabled={!ready || slotsLoading || !slot || !maHD}>{busy ? 'Đang lưu...' : editing ? 'Lưu thay đổi lịch Spa' : 'Đặt lịch Spa'}</button>
        </fieldset>
        {editing && <button type="button" className="btn-secondary w-full" disabled={busy} onClick={() => { setEditing(null); setSelectedSlot(''); setMaHD(String(snapshot.tickets.find(t => t.TrangThaiSuDung === 'ChuaDatLich')?.MaHD ?? '')) }}>Dừng đổi lịch</button>}
      </form>
      <div className="space-y-3 min-w-0">
        <h4 className="font-bold text-sm text-slate-800 flex items-center gap-2"><Calendar className="w-4 h-4 text-accent" /> Lịch hẹn Spa của bạn</h4>
        <form className="flex flex-wrap gap-2 items-end" aria-label="Lọc lịch Spa" onSubmit={e => { e.preventDefault(); if (busy) return; recoveryDate.current = null; setEditing(null); setRange({ ...draftRange }) }}>
          <label className="block flex-1 min-w-32"><span className="label">Từ ngày</span><DateInput aria-label="Spa từ ngày" className="input-field"  required disabled={busy} value={draftRange.tuNgay} onChange={e => setDraftRange(p => ({ ...p, tuNgay: e.target.value }))} /></label>
          <label className="block flex-1 min-w-32"><span className="label">Đến ngày</span><DateInput aria-label="Spa đến ngày" className="input-field"  required disabled={busy} value={draftRange.denNgay} onChange={e => setDraftRange(p => ({ ...p, denNgay: e.target.value }))} /></label>
          <button type="submit" aria-label="Xem lịch" title="Tìm lịch Spa" className="btn-secondary h-10 w-10 p-0 inline-flex items-center justify-center shrink-0" disabled={busy || loading}><Search aria-hidden="true" className="w-4 h-4" /></button>
        </form>
        {visible && !snapshot.appointments.length && <p className="text-sm text-slate-500 py-4">Không có lịch Spa trong khoảng ngày đã chọn.</p>}
        {visible && <CompactList items={snapshot.appointments} label="Tìm lịch Spa" placeholder="Ngày hẹn, dịch vụ hoặc kỹ thuật viên...">{visibleRows => <>{visibleRows.map(l => <div key={l.MaLichSpa} data-testid={`spa-appointment-${l.MaLichSpa}`} className="rounded-xl border border-slate-200 p-4 space-y-2 text-sm">
          <div className="flex flex-wrap justify-between gap-2"><b>{formatDay(l.NgayHen)} · {l.GioBatDau}–{l.GioKetThuc}</b><span className={`badge ${l.TrangThai === 'DaDat' ? 'bg-blue-100 text-blue-700' : l.TrangThai === 'DaHoanThanh' ? 'bg-emerald-100 text-emerald-700' : 'bg-slate-100 text-slate-500'}`}>{STATUS[l.TrangThai] || l.TrangThai}</span></div>
          <div>{l.TenChuyenMon}</div><div className="text-xs text-slate-500">KTV: {l.TenKTV} · {l.TenCN}</div><div className="text-xs text-slate-500">Vé HĐ #{l.MaHD}</div>
          {l.CoTheDoiHuy && <div className="flex flex-wrap gap-2"><button className="btn-secondary text-xs" disabled={!ready} onClick={() => edit(l)}>Đổi lịch</button><button className="btn-danger text-xs" disabled={!ready} onClick={() => mutate(() => cancelSpaAppointment(l.MaLichSpa), 'Đã hủy lịch Spa và giải phóng vé.')}>Hủy lịch</button></div>}
          {l.TrangThai === 'DaDat' && !l.CoTheDoiHuy && <p className="text-xs text-amber-700">Đã quá hạn đổi/hủy trước ca 2 giờ.</p>}
        </div>)}</>}</CompactList>}
      </div>
    </div>
  </div>
}
