import DateInput from '../../components/DateInput'
import CompactList from '../../components/CompactList'
import React, { useState, useEffect, useRef } from 'react'
import { Calendar, CheckCircle, Activity, Dumbbell, Plus, Edit } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { USE_MOCK, getPtSession, getLichDayPT, getNgayDayGanNhat, hoanThanhBuoiTap, getInBodyBuoiTap, themInBody, capNhatInBody, capNhatTienDoBuoiTap } from './api'
import { PtHieuSuatHoaHongTab, PtHocVienPhuTrachTab } from './PtExtensionTabs'
import { useAuthSession } from '../auth-session'
import { formatDate } from '../../utils/formatDate'

const PT_SUB_TABS = [
  'Lịch dạy & InBody',
  'Hiệu suất & Hoa hồng tạm tính',
  'Học viên phụ trách',
]

const TRANG_THAI_COLOR = {
  DaDat: 'bg-blue-100 text-blue-700',
  HoanThanh: 'bg-emerald-100 text-emerald-700',
  DaHuy: 'bg-slate-100 text-slate-600',
}
const TRANG_THAI_LABEL = { DaDat: 'Đã đặt', HoanThanh: 'Hoàn thành', DaHuy: 'Đã hủy' }
function lessonTime(lesson) {
  const start = String(lesson.GioBatDau ?? '').slice(0, 5)
  const end = String(lesson.GioKetThuc ?? '').slice(0, 5)
  return start && end ? `${start}–${end}` : start || end || String(lesson.TenCa ?? '').replace(/^ca\b\s*:?\s*/i, '') || '—'
}

export default function PtPage() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const sharedSession = useAuthSession()
  const ownerKey = `${currentAccount.id}:${sharedSession?.generation ?? 0}`
  const ownerRef = useRef(ownerKey)
  ownerRef.current = ownerKey
  const maHLV = currentAccount.MaHLV || 77704
  const [session, setSession] = useState(null)
  const [error, setError] = useState('')

  const [ngayTap, setNgayTap] = useState(new Date().toLocaleDateString('sv-SE', { timeZone: 'Asia/Ho_Chi_Minh' }))
  const [lichDayDs, setLichDayDs] = useState([])
  const [selLich, setSelLich] = useState(null)

  // Hoàn thành
  const [noiDungTap, setNoiDungTap] = useState('')
  const [ghiChuTienDo, setGhiChuTienDo] = useState('')
  const [hoanThanhLoading, setHoanThanhLoading] = useState(false)
  const [editingProgress, setEditingProgress] = useState(false)
  const [progressDraft, setProgressDraft] = useState({ noiDungTap: '', ghiChuTienDo: '' })
  const [progressLoading, setProgressLoading] = useState(false)

  // InBody
  const [inBodyList, setInBodyList] = useState([])
  const [inBodyForm, setInBodyForm] = useState({ ngayDo: '', chieuCao: '', canNang: '', tyLeMoPBF: '', khoiLuongCoSMM: '', ghiChu: '' })
  const [editingInBody, setEditingInBody] = useState(null)
  const [inBodyLoading, setInBodyLoading] = useState(false)
  const [subTab, setSubTab] = useState(0)
  const [visited, setVisited] = useState([0])
  const [scheduleLoading, setScheduleLoading] = useState(false)
  const [nearestLoading, setNearestLoading] = useState(false)
  const [scheduleNotice, setScheduleNotice] = useState('')
  const nearestRequest = useRef(0)
  const currentDay = () => new Date().toLocaleDateString('sv-SE', { timeZone: 'Asia/Ho_Chi_Minh' })
  const shiftDay = offset => {
    const day = new Date(`${ngayTap || currentDay()}T00:00:00Z`)
    day.setUTCDate(day.getUTCDate() + offset)
    setNgayTap(day.toISOString().slice(0, 10))
  }
  async function nearestDay() {
    const request = ++nearestRequest.current, expectedOwner = ownerKey
    setNearestLoading(true); setScheduleNotice('')
    const result = await getNgayDayGanNhat(currentDay())
    if (ownerRef.current !== expectedOwner || request !== nearestRequest.current) return
    setNearestLoading(false)
    if (!result.success) setScheduleNotice(result.message || 'Không tải được lịch sắp tới. Hãy thử lại.')
    else if (result.data?.NgayTap) { setNgayTap(result.data.NgayTap); if (result.data.NgayTap === ngayTap) setScheduleNotice('Ngày đang xem có lịch đã đặt sắp tới.') }
    else setScheduleNotice('Chưa có lịch đã đặt từ hôm nay trở đi.')
  }

  useEffect(() => {
    let active = true
    setSession(null)
    setError('')
    setSubTab(0); setVisited([0]); nearestRequest.current++; setNearestLoading(false); setScheduleNotice('')
    setLichDayDs([])
    setSelLich(null)
    setHoanThanhLoading(false)
    setInBodyLoading(false)
    setProgressLoading(false)
    getPtSession().then(r => {
      if (!active) return
      if (r.success && r.data.role === 'PT') setSession(r.data)
      else setError(r.message || 'Cần đăng nhập bằng tài khoản PT.')
    })
    return () => { active = false }
  }, [maHLV, ownerKey])

  useEffect(() => {
    let active = true
    setSelLich(null)
    setLichDayDs([])
    setScheduleNotice(''); setError('')
    if (!session || !ngayTap) { setScheduleLoading(false); return }
    setScheduleLoading(true)
    const t0 = Date.now()
    getLichDayPT(session.maHLV, ngayTap).then(r => {
      if (!active) return
      setLichDayDs(r.data || [])
      setScheduleLoading(false)
      setApiLatency(Date.now() - t0)
      if (!r.success) setError(r.message)
    })
    return () => { active = false }
  }, [ngayTap, session])

  useEffect(() => {
    // Bản nháp chỉ thuộc lịch đang chọn; tránh ghi nội dung sang buổi khác.
    setNoiDungTap('')
    setGhiChuTienDo('')
    setEditingProgress(false)
    setProgressDraft({ noiDungTap: '', ghiChuTienDo: '' })
  }, [selLich?.MaLichHen, ownerKey])

  useEffect(() => {
    let active = true
    setEditingInBody(null)
    setInBodyForm({ ngayDo: '', chieuCao: '', canNang: '', tyLeMoPBF: '', khoiLuongCoSMM: '', ghiChu: '' })
    setInBodyList([])
    if (selLich?.TrangThai === 'HoanThanh' && selLich.MaBuoiTap) {
      getInBodyBuoiTap(selLich.MaBuoiTap).then(r => {
        if (!active) return
        setInBodyList(r.data || [])
        if (!r.success) setError(r.message)
      })
    }
    return () => { active = false }
  }, [selLich])

  async function reloadSchedule(maLichHen, expectedOwner = ownerKey) {
    const r = await getLichDayPT(session.maHLV, ngayTap)
    if (ownerRef.current !== expectedOwner) return
    setLichDayDs(r.data || [])
    setSelLich((r.data || []).find(l => l.MaLichHen === maLichHen) || null)
    if (!r.success) setError(r.message)
  }

  async function handleHoanThanh() {
    if (!selLich || selLich.TrangThai !== 'DaDat') return
    const expectedOwner = ownerKey
    setError('')
    setHoanThanhLoading(true)
    const r = await hoanThanhBuoiTap(selLich.MaLichHen, { noiDungTap, ghiChuTienDo })
    if (ownerRef.current !== expectedOwner) return
    if (r.success) {
      addToast({ type: 'success', title: 'Hoàn thành buổi tập', message: `Đã xác nhận buổi tập của ${selLich.HoTenHoiVien || 'học viên'}.` })
    } else {
      setError(r.message)
      addToast({ type: 'error', message: r.message, code: r.code })
    }
    if (USE_MOCK && r.success) {
      const completed = { ...selLich, TrangThai: 'HoanThanh', MaBuoiTap: r.data.MaBuoiTap,
        SoBuoiConLai: selLich.SoBuoiConLai - 1, NoiDungTap: noiDungTap, GhiChuTienDo: ghiChuTienDo }
      setLichDayDs(prev => prev.map(l => l.MaLichHen === completed.MaLichHen ? completed : l))
      setSelLich(completed)
    } else {
      // Đọc lại cả sau timeout để xác định lệnh trước đã ghi hay chưa.
      await reloadSchedule(selLich.MaLichHen, expectedOwner)
    }
    if (ownerRef.current === expectedOwner) setHoanThanhLoading(false)
  }

  async function handleThemInBody() {
    if (!selLich?.MaBuoiTap) return
    if (!inBodyForm.ngayDo) { setError('Nhập ngày đo hợp lệ theo dd/mm/yyyy.'); return }
    const expectedOwner = ownerKey
    setError('')
    setInBodyLoading(true)
    const payload = { ...inBodyForm, maHV: selLich.MaHV, ghiChu: inBodyForm.ghiChu || null }
    const r = editingInBody
      ? await capNhatInBody(editingInBody.MaInBody, payload, selLich.MaBuoiTap)
      : await themInBody(selLich.MaBuoiTap, payload)
    if (ownerRef.current !== expectedOwner) return
    if (r.success) {
      addToast({ type: 'success', message: editingInBody ? 'Đã cập nhật chỉ số InBody.' : 'Đã thêm chỉ số InBody.' })
      setEditingInBody(null)
      setInBodyForm({ ngayDo: '', chieuCao: '', canNang: '', tyLeMoPBF: '', khoiLuongCoSMM: '', ghiChu: '' })
    } else {
      setError(r.message)
      addToast({ type: 'error', message: r.message, code: r.code })
    }
    const saved = await getInBodyBuoiTap(selLich.MaBuoiTap)
    if (ownerRef.current !== expectedOwner) return
    setInBodyList(saved.data || [])
    if (!saved.success) setError(saved.message)
    setInBodyLoading(false)
  }

  async function handleSaveProgress() {
    if (selLich?.TrangThai !== 'HoanThanh' || !selLich.MaBuoiTap || progressLoading) return
    const expectedOwner = ownerKey
    setError('')
    setProgressLoading(true)
    const result = await capNhatTienDoBuoiTap(selLich.MaBuoiTap, progressDraft)
    if (ownerRef.current !== expectedOwner) return
    if (result.success) {
      if (USE_MOCK) {
        const updated = { ...selLich, NoiDungTap: progressDraft.noiDungTap, GhiChuTienDo: progressDraft.ghiChuTienDo }
        setSelLich(updated)
        setLichDayDs(previous => previous.map(row => row.MaLichHen === updated.MaLichHen ? updated : row))
      } else await reloadSchedule(selLich.MaLichHen, expectedOwner)
      if (ownerRef.current !== expectedOwner) return
      setEditingProgress(false)
      addToast({ type: 'success', message: 'Đã cập nhật nội dung và tiến độ buổi tập.' })
    } else {
      setError(result.message)
      addToast({ type: 'error', message: result.message, code: result.code })
      // Kể cả lỗi mạng, tải lại để xác định dữ liệu đã được lưu hay chưa.
      if (!USE_MOCK) await reloadSchedule(selLich.MaLichHen, expectedOwner)
    }
    if (ownerRef.current === expectedOwner) setProgressLoading(false)
  }

  const isHoanThanh = selLich?.TrangThai === 'HoanThanh'
  const trainerName = session?.HoTen || session?.hoTen || ((USE_MOCK || Number(session?.maHLV) === Number(currentAccount.MaHLV)) ? currentAccount.HoTen || currentAccount.name : null)

  return (
    <section data-testid="pt-workspace" className="card p-5 sm:p-6 min-w-0">
      <div className="space-y-5 border-b border-slate-100 pb-5 mb-6">
        <div className="flex items-center gap-3"><span className="p-3 rounded-xl bg-emerald-50 text-emerald-700"><Dumbbell aria-hidden="true" className="w-5 h-5" /></span>
          <div className="min-w-0"><h2 className="font-bold text-lg text-slate-800">Lịch dạy và InBody</h2><p data-testid="pt-trainer-name" className="text-sm text-slate-500 mt-0.5">{trainerName || 'Huấn luyện viên'}</p></div>
        </div>
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-1 bg-slate-50 p-1 rounded-xl" aria-label="Chức năng PT">
          {PT_SUB_TABS.map((t, i) => (
            <button data-testid={`pt-subtab-${i}`} key={i} disabled={hoanThanhLoading || inBodyLoading || progressLoading} aria-pressed={subTab === i} onClick={() => { setSubTab(i); setVisited(previous => previous.includes(i) ? previous : [...previous, i]) }}
              className={`tab-btn text-xs py-2.5 px-3 leading-snug ${subTab === i ? 'active shadow-sm' : ''}`}>
              {t}
            </button>
          ))}
        </div>
      </div>
      {USE_MOCK && <p className="text-sm text-amber-800 mb-3">Đang xem dữ liệu minh họa.</p>}
      {visited.includes(1) && <div hidden={subTab !== 1}><PtHieuSuatHoaHongTab key={ownerKey} maHLV={session?.maHLV || maHLV} /></div>}
      {visited.includes(2) && <div hidden={subTab !== 2}><PtHocVienPhuTrachTab key={ownerKey} maHLV={session?.maHLV || maHLV} /></div>}
      <div hidden={subTab !== 0}>
      {error && <p role="alert" className="text-red-700 text-sm mb-3">{error}</p>}
      <div className="grid grid-cols-1 xl:grid-cols-2 gap-6">
      {/* ── Cột trái ── */}
      <div className="min-w-0 flex flex-col gap-4">
        <div className="card p-5">
          <h2 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <Calendar className="w-4 h-4 text-accent" /> Lịch dạy của tôi
          </h2>
          <div className="mb-4">
            <label className="label" htmlFor="pt-teaching-date">Chọn ngày</label>
            <DateInput id="pt-teaching-date" data-testid="pt-date" aria-label="Ngày dạy"  disabled={hoanThanhLoading || inBodyLoading || progressLoading || nearestLoading} className="input-field" value={ngayTap} onChange={e => setNgayTap(e.target.value)} />
          </div>
          <div className="flex flex-wrap gap-2 mb-3">
            <button type="button" className="btn-secondary" disabled={hoanThanhLoading || inBodyLoading || progressLoading || nearestLoading} onClick={() => shiftDay(-1)}>Ngày trước</button>
            <button type="button" className="btn-secondary" disabled={hoanThanhLoading || inBodyLoading || progressLoading || nearestLoading} onClick={() => setNgayTap(currentDay())}>Hôm nay</button>
            <button type="button" className="btn-secondary" disabled={hoanThanhLoading || inBodyLoading || progressLoading || nearestLoading} onClick={() => shiftDay(1)}>Ngày sau</button>
            <button type="button" className="btn-secondary" disabled={!session || hoanThanhLoading || inBodyLoading || progressLoading || nearestLoading} onClick={nearestDay}>{nearestLoading ? 'Đang tìm lịch…' : 'Lịch sắp tới'}</button>
          </div>
          {scheduleNotice && <p role="status" className="text-sm text-slate-600 mb-3">{scheduleNotice}</p>}
          <div className="space-y-2" aria-busy={scheduleLoading}>
            {scheduleLoading ? <p role="status" className="text-sm text-slate-500 py-4">Đang tải lịch dạy…</p> : lichDayDs.length === 0 ? (
              <p className="text-sm text-slate-400 text-center py-4">Không có lịch dạy ngày này.</p>
            ) : lichDayDs.map(l => (
              <button data-testid={`pt-lesson-${l.MaLichHen}`} key={l.MaLichHen} disabled={hoanThanhLoading || inBodyLoading || progressLoading}
                onClick={() => setSelLich(l)}
                className={`w-full text-left p-4 rounded-xl border-2 transition-all
                  ${selLich?.MaLichHen === l.MaLichHen ? 'border-accent bg-accent-light' : 'border-slate-200 hover:border-accent/40'}`}
              >
                <div className="flex items-start justify-between gap-3">
                  <div className="min-w-0">
                    <div className="font-semibold text-slate-800 text-sm">{l.HoTenHoiVien || l.TenHoiVien || 'Hội viên'}</div>
                    <div className="text-sm text-slate-600 mt-1">Ca: {lessonTime(l)}</div>
                  </div>
                  <span className={`badge text-xs shrink-0 ${TRANG_THAI_COLOR[l.TrangThai] || 'bg-slate-100 text-slate-600'}`}>{TRANG_THAI_LABEL[l.TrangThai] || l.TrangThai}</span>
                </div>
                {l.SoBuoiConLai != null && <p className="text-xs text-slate-500 mt-2">Còn {l.SoBuoiConLai} buổi</p>}
              </button>
            ))}
          </div>
        </div>
      </div>

      {/* ── Cột phải ── */}
      <div className="min-w-0 flex flex-col gap-4">
        {/* Hoàn thành buổi tập */}
        <div className={`card p-5 ${!selLich || selLich.TrangThai !== 'DaDat' ? 'opacity-60' : ''}`}>
          <h2 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <CheckCircle className="w-4 h-4 text-accent" /> Xác nhận hoàn thành buổi tập
          </h2>
          {selLich?.TrangThai === 'HoanThanh' ? (
            <div className="text-sm text-emerald-600 font-medium">
              <p>Buổi tập này đã hoàn thành.</p>
              <p className="text-slate-600 text-xs mt-2">Nội dung: {selLich.NoiDungTap || '—'}</p>
              <p className="text-slate-600 text-xs mt-1">Tiến độ: {selLich.GhiChuTienDo || '—'}</p>
              {!editingProgress ? <button data-testid="progress-edit" className="btn-secondary mt-3" disabled={inBodyLoading} onClick={() => {
                setProgressDraft({ noiDungTap: selLich.NoiDungTap || '', ghiChuTienDo: selLich.GhiChuTienDo || '' })
                setEditingProgress(true)
              }}>Sửa nội dung và tiến độ</button> : <div className="space-y-3 mt-3">
                <label className="block"><span className="label">Nội dung buổi tập đã hoàn thành</span><textarea data-testid="progress-content" aria-label="Nội dung buổi tập đã hoàn thành" maxLength={500} className="input-field" rows={2} disabled={progressLoading}
                  value={progressDraft.noiDungTap} onChange={event => setProgressDraft(previous => ({ ...previous, noiDungTap: event.target.value }))} /></label>
                <label className="block"><span className="label">Tiến độ buổi tập đã hoàn thành</span><textarea data-testid="progress-note" aria-label="Tiến độ buổi tập đã hoàn thành" maxLength={500} className="input-field" rows={2} disabled={progressLoading}
                  value={progressDraft.ghiChuTienDo} onChange={event => setProgressDraft(previous => ({ ...previous, ghiChuTienDo: event.target.value }))} /></label>
                <p className="text-xs text-slate-500">Cập nhật ghi chép không xác nhận hoàn thành lại và không trừ thêm buổi.</p>
                <div className="flex gap-2"><button data-testid="progress-save" className="btn-primary" disabled={progressLoading} onClick={handleSaveProgress}>{progressLoading ? 'Đang lưu…' : 'Lưu nội dung và tiến độ'}</button>
                  <button className="btn-secondary" disabled={progressLoading} onClick={() => setEditingProgress(false)}>Hủy chỉnh sửa</button></div>
              </div>}
            </div>
          ) : (
            <>
              <div className="space-y-3 mb-4">
                <div>
                  <label className="label">Nội dung tập</label>
                  <textarea data-testid="complete-content" aria-label="Nội dung tập" className="input-field" rows={2} maxLength={500}
                    value={noiDungTap} onChange={e => setNoiDungTap(e.target.value)}
                    placeholder="Mô tả nội dung buổi tập hôm nay..." disabled={!selLich} />
                </div>
                <div>
                  <label className="label">Ghi chú tiến độ</label>
                  <textarea data-testid="complete-progress" aria-label="Ghi chú tiến độ" className="input-field" rows={2} maxLength={500}
                    value={ghiChuTienDo} onChange={e => setGhiChuTienDo(e.target.value)}
                    placeholder="Ghi chú về tiến độ, mục tiêu, cải thiện..." disabled={!selLich} />
                </div>
              </div>
              <button data-testid="complete-submit" className="btn-primary w-full"
                onClick={handleHoanThanh}
                disabled={hoanThanhLoading || !selLich || selLich.TrangThai !== 'DaDat'}
              >
                {hoanThanhLoading ? 'Đang xử lý...' : 'Xác nhận hoàn thành buổi tập'}
              </button>
            </>
          )}
        </div>

        {/* Quản lý InBody */}
        <div className={`card p-5 ${!isHoanThanh ? 'opacity-60' : ''}`}>
          <h2 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <Activity className="w-4 h-4 text-accent" /> Quản lý chỉ số InBody
          </h2>
          {!isHoanThanh && <p className="text-xs text-slate-400 mb-3">Chọn một buổi đã hoàn thành để quản lý InBody.</p>}

          {/* Form nhập */}
          <div className="grid grid-cols-2 gap-3 mb-4">
            {[
              ['Ngày đo', 'ngayDo', 'date'],
              ['Chiều cao (cm)', 'chieuCao', 'number'],
              ['Cân nặng (kg)', 'canNang', 'number'],
              ['Tỷ lệ mỡ (%)', 'tyLeMoPBF', 'number'],
              ['Khối lượng cơ (kg)', 'khoiLuongCoSMM', 'number'],
            ].map(([lbl, key, type]) => (
              <div key={key}>
                <label className="label">{lbl}</label>
                {type === 'date' ? <DateInput data-testid={`inbody-${key}`} aria-label={lbl} required className="input-field w-full" disabled={!isHoanThanh || inBodyLoading || progressLoading}
                  value={inBodyForm[key]} onChange={e => setInBodyForm(f => ({ ...f, [key]: e.target.value }))} /> : <input data-testid={`inbody-${key}`} aria-label={lbl} type={type} step="0.01" className="input-field" disabled={!isHoanThanh || inBodyLoading || progressLoading}
                  value={inBodyForm[key]} onChange={e => setInBodyForm(f => ({ ...f, [key]: e.target.value }))} />}
              </div>
            ))}
            <div>
              <label className="label">BMI dự kiến</label>
              <div className="input-field bg-slate-50 text-slate-500">
                {inBodyForm.chieuCao && inBodyForm.canNang
                  ? (parseFloat(inBodyForm.canNang) / ((parseFloat(inBodyForm.chieuCao)/100)**2)).toFixed(2)
                  : '—'}
              </div>
            </div>
          </div>
          <div className="mb-4">
            <label className="label">Ghi chú</label>
            <input data-testid="inbody-ghiChu" aria-label="Ghi chú InBody" maxLength={255} className="input-field" value={inBodyForm.ghiChu} disabled={!isHoanThanh || inBodyLoading || progressLoading}
              onChange={e => setInBodyForm(f => ({ ...f, ghiChu: e.target.value }))} placeholder="Ghi chú thêm..." />
          </div>
          <div className="flex gap-2">
            <button data-testid="inbody-submit" className="btn-primary flex items-center gap-2 flex-1"
              onClick={handleThemInBody} disabled={!isHoanThanh || inBodyLoading || progressLoading}>
              <Plus className="w-4 h-4" />
              {editingInBody ? 'Cập nhật lần đo' : 'Thêm lần đo'}
            </button>
            {editingInBody && (
              <button className="btn-secondary" disabled={inBodyLoading || progressLoading} onClick={() => { setEditingInBody(null); setInBodyForm({ ngayDo: '', chieuCao: '', canNang: '', tyLeMoPBF: '', khoiLuongCoSMM: '', ghiChu: '' }) }}>
                Hủy
              </button>
            )}
          </div>

          {/* Bảng InBody */}
          {inBodyList.length > 0 && (
            <CompactList items={inBodyList} label="Tìm lịch sử InBody của PT" placeholder="Ngày đo hoặc chỉ số...">{visibleRows => (<div className="mt-4 overflow-x-auto">
              <table className="w-full text-xs">
                <thead><tr className="text-slate-500 border-b border-slate-100">
                  {['Lần đo','Ngày đo','Cao (cm)','Nặng (kg)','Mỡ (%)','Cơ (kg)','BMI',''].map(h => (
                    <th key={h} className="text-left pb-2 font-semibold">{h}</th>
                  ))}
                </tr></thead>
                <tbody>
                  {visibleRows.map(ib => (
                    <tr data-testid={`inbody-row-${ib.MaInBody}`} key={ib.MaInBody} className="border-b border-slate-50">
                      <td className="py-2 font-mono">{ib.MaInBody}</td>
                      <td className="whitespace-nowrap">{formatDate(ib.NgayDo)}</td>
                      <td>{ib.ChieuCao}</td>
                      <td>{ib.CanNang}</td>
                      <td>{ib.TyLeMo_PBF}%</td>
                      <td>{ib.KhoiLuongCo_SMM}</td>
                      <td><span className="badge bg-blue-100 text-blue-700">{ib.BMI}</span></td>
                      <td>
                        <button data-testid={`inbody-edit-${ib.MaInBody}`} aria-label={`Sửa lần đo ${ib.MaInBody}`} disabled={inBodyLoading || progressLoading} className="text-accent hover:text-emerald-700" onClick={() => {
                          setEditingInBody(ib)
                          setInBodyForm({
                            ngayDo: ib.NgayDo, chieuCao: ib.ChieuCao, canNang: ib.CanNang,
                            tyLeMoPBF: ib.TyLeMo_PBF, khoiLuongCoSMM: ib.KhoiLuongCo_SMM, ghiChu: ib.GhiChu || '',
                          })
                        }}>
                          <Edit className="w-3.5 h-3.5" />
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>)}</CompactList>
          )}
        </div>
      </div>
      </div>
      </div>
    </section>
  )
}
