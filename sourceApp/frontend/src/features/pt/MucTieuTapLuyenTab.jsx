import DateInput from '../../components/DateInput'
import CompactList from '../../components/CompactList'
import React, { useEffect, useRef, useState } from 'react'
import { Activity, Calendar, Pencil, Plus, Target } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import { useApp } from '../../context/AppContext'
import { useAuthSession } from '../auth-session'
import { getPtSession, getMucTieuTapLuyen, taoMucTieuTapLuyen, capNhatMucTieuTapLuyen } from '../hoi-vien/api-pt'
import { formatDate } from '../../utils/formatDate'

const EMPTY_FORM = { loaiMucTieu: 'Giảm mỡ', canNangMucTieu: '', hanHoanThanh: '', trangThai: 'DangThucHien' }
const STATUS = { DangThucHien: 'Đang thực hiện', DatDuoc: 'Đạt được', Huy: 'Đã hủy' }
const GOAL_STYLE = {
  DangThucHien: { card: 'border-emerald-200 border-l-emerald-500 bg-emerald-50/60', badge: 'bg-emerald-100 text-emerald-800' },
  DatDuoc: { card: 'border-sky-200 border-l-sky-500 bg-sky-50/60', badge: 'bg-sky-100 text-sky-800' },
  Huy: { card: 'border-slate-200 border-l-slate-400 bg-slate-50', badge: 'bg-slate-200 text-slate-700' },
}
const dateOnly = value => value ? String(value).slice(0, 10) : ''
const metric = value => value == null ? '—' : Number(value).toLocaleString('vi-VN', { maximumFractionDigits: 2 })
const GOAL_TYPES = ['Giảm mỡ', 'Tăng cơ', 'Giữ dáng']
function weightGuidance(current, target) {
  const difference = Math.round((Number(target) - Number(current)) * 100) / 100
  if (difference === 0) return 'Cân nặng hiện tại đã bằng cân nặng mục tiêu.'
  return `Cần ${difference > 0 ? 'tăng' : 'giảm'} ${metric(Math.abs(difference))} kg để đạt cân nặng mục tiêu.`
}

export default function MucTieuTapLuyenTab({ accountKey }) {
  const { currentAccount, commonAuth } = useApp()
  const login = useAuthSession()
  const owner = accountKey ?? `${currentAccount?.id}-${currentAccount?.MaHV}-${commonAuth ? login?.generation : ''}`
  return <GoalWorkspace key={owner} />
}

function GoalWorkspace() {
  const { addToast } = useApp()
  const [session, setSession] = useState(null), [data, setData] = useState(null)
  const [form, setForm] = useState({ ...EMPTY_FORM }), [editing, setEditing] = useState(null)
  const [error, setError] = useState(''), [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false), [reload, setReload] = useState(0), [fresh, setFresh] = useState(false)
  const mounted = useRef(false), writing = useRef(false)
  useEffect(() => {
    mounted.current = true
    return () => { mounted.current = false }
  }, [])
  useEffect(() => {
    let active = true
    getPtSession().then(r => {
      if (!active) return
      if (r.success && r.data?.role === 'HoiVien') setSession(r.data)
      else { setError(r.message || 'Đăng nhập bằng tài khoản hội viên để quản lý mục tiêu.'); setLoading(false) }
    }).catch(() => { if (active) { setError('Không tải được phiên hội viên.'); setLoading(false) } })
    return () => { active = false }
  }, [])
  useEffect(() => {
    const abort = new AbortController()
    if (!session) return () => abort.abort()
    setLoading(true); setFresh(false); setError('')
    getMucTieuTapLuyen({ signal: abort.signal }).then(r => {
      if (abort.signal.aborted) return
      if (!r.success || !Array.isArray(r.data?.mucTieu)) {
        setData(null); setError(r.message || 'Không tải được mục tiêu. Hãy thử tải lại.'); return
      }
      setData(r.data); setFresh(true)
    }).catch(() => { if (!abort.signal.aborted) { setData(null); setError('Không tải được mục tiêu. Hãy thử tải lại.') } })
      .finally(() => { if (!abort.signal.aborted) setLoading(false) })
    return () => abort.abort()
  }, [session, reload])

  function startNew() { setEditing(null); setForm({ ...EMPTY_FORM }); setError('') }
  function edit(goal) {
    if (writing.current || !fresh) return
    setEditing(goal.MaMucTieu)
    setForm({ loaiMucTieu: goal.LoaiMucTieu, canNangMucTieu: goal.CanNangMucTieu == null ? '' : String(goal.CanNangMucTieu),
      hanHoanThanh: dateOnly(goal.HanHoanThanh), trangThai: goal.TrangThai })
    setError('')
  }
  async function save(event) {
    event.preventDefault()
    if (!session || !fresh || loading || writing.current) return
    if (!GOAL_TYPES.includes(form.loaiMucTieu)) { setError('Vui lòng chọn loại mục tiêu.'); return }
    const weight = form.canNangMucTieu.trim() === '' ? null : Number(form.canNangMucTieu)
    if (weight !== null && (!Number.isFinite(weight) || weight <= 0 || weight > 999.99 || Math.abs(weight * 100 - Math.round(weight * 100)) > 1e-7)) {
      setError('Cân nặng mục tiêu phải lớn hơn 0, tối đa 999,99 kg và có tối đa hai chữ số thập phân.'); return
    }
    const body = { ...form, canNangMucTieu: weight, hanHoanThanh: form.hanHoanThanh || null,
      trangThai: editing == null ? 'DangThucHien' : form.trangThai }
    writing.current = true; setSaving(true); setError('')
    try {
      const result = editing == null ? await taoMucTieuTapLuyen(body) : await capNhatMucTieuTapLuyen(editing, body)
      if (!mounted.current) return
      if (!result.success || !Number.isInteger(result.data?.MaMucTieu) || result.data.MaMucTieu <= 0) {
        setFresh(false)
        setError(`${result.message || 'Chưa xác định được kết quả lưu mục tiêu.'} Tải lại mục tiêu để kiểm tra trước khi lưu tiếp.`)
        return
      }
      addToast({ type: 'success', message: editing == null ? 'Đã tạo mục tiêu tập luyện.' : 'Đã cập nhật mục tiêu tập luyện.' })
      startNew(); setReload(n => n + 1)
    } catch {
      if (mounted.current) { setFresh(false); setError('Chưa xác định được kết quả lưu. Tải lại mục tiêu để kiểm tra trước khi lưu tiếp.') }
    } finally {
      writing.current = false
      if (mounted.current) setSaving(false)
    }
  }
  const latest = fresh ? data?.inBodyGanNhat : null
  const activeTypes = [...new Set((fresh ? data?.mucTieu ?? [] : []).filter(g => g.TrangThai === 'DangThucHien').map(g => g.LoaiMucTieu))]
  const focusType = editing != null ? form.loaiMucTieu : activeTypes.length === 1 ? activeTypes[0] : null
  const inBodyMetrics = [
    { key: 'fat', label: 'Mỡ cơ thể', value: latest?.TyLeMo_PBF, unit: '%' },
    { key: 'muscle', label: 'Khối lượng cơ', value: latest?.KhoiLuongCo_SMM, unit: 'kg' },
    { key: 'weight', label: 'Cân nặng', value: latest?.CanNang, unit: 'kg' },
    { key: 'height', label: 'Chiều cao', value: latest?.ChieuCao, unit: 'cm' },
    { key: 'bmi', label: 'BMI', value: latest?.BMI, unit: '' },
  ]
  const primaryMetric = inBodyMetrics.find(m => m.key === (focusType === 'Tăng cơ' ? 'muscle' : 'fat') && m.value != null)
    ?? inBodyMetrics.find(m => ['fat', 'muscle'].includes(m.key) && m.value != null) ?? inBodyMetrics[0]
  const metricValue = item => item.value == null ? '—' : `${metric(item.value)}${item.unit === '%' ? '%' : item.unit ? ` ${item.unit}` : ''}`
  const ready = !!session && fresh && !loading && !saving
  return <section data-testid="pt-goals" className="space-y-5">
    <div className="flex flex-wrap items-center gap-3">
      <h3 className="font-bold text-slate-800 flex-1 min-w-48">Mục tiêu tập luyện của tôi</h3>
      <div className="flex items-center gap-2 ml-auto">
        <button data-testid="goal-new" className="btn-primary inline-flex items-center gap-2 text-sm" disabled={!ready} onClick={startNew}><Plus aria-hidden="true" className="w-4 h-4" />Tạo mục tiêu mới</button>
        <RefreshButton data-testid="goals-reload" label="Tải lại mục tiêu" loading={loading} disabled={!session || saving}
          onClick={() => { startNew(); setReload(n => n + 1) }} />
      </div>
    </div>
    {loading && <p role="status" className="text-sm text-slate-500">Đang tải mục tiêu...</p>}
    {error && <p role="alert" className="text-sm text-red-700">{error}</p>}
    <div className="grid grid-cols-1 xl:grid-cols-2 gap-5">
      <form aria-label="Mục tiêu tập luyện" onSubmit={save} className="border border-slate-200 rounded-xl p-4">
        <h4 className="font-semibold mb-3">{editing == null ? 'Tạo mục tiêu' : 'Chỉnh sửa mục tiêu'}</h4>
        <fieldset disabled={!ready} className="space-y-3">
          <label className="block"><span className="label">Loại mục tiêu</span>
            <select data-testid="goal-type" aria-label="Loại mục tiêu" required className="input-field" value={form.loaiMucTieu}
              onChange={e => setForm(f => ({ ...f, loaiMucTieu: e.target.value }))}>
              {GOAL_TYPES.map(type => <option key={type}>{type}</option>)}
            </select>
          </label>
          <label className="block"><span className="label">Cân nặng mục tiêu (kg)</span>
            <input data-testid="goal-weight" aria-label="Cân nặng mục tiêu" type="number" min="0.01" max="999.99" step="0.01" className="input-field"
              value={form.canNangMucTieu} onChange={e => setForm(f => ({ ...f, canNangMucTieu: e.target.value }))} />
          </label>
          <label className="block"><span className="label">Hạn hoàn thành</span>
            <DateInput data-testid="goal-deadline" aria-label="Hạn hoàn thành"  className="input-field" value={form.hanHoanThanh}
              onChange={e => setForm(f => ({ ...f, hanHoanThanh: e.target.value }))} />
          </label>
          <label className="block"><span className="label">Trạng thái</span>
            <select data-testid="goal-status" aria-label="Trạng thái mục tiêu" className="input-field" disabled={!ready || editing == null}
              value={form.trangThai} onChange={e => setForm(f => ({ ...f, trangThai: e.target.value }))}>
              {Object.entries(STATUS).map(([value, label]) => <option key={value} value={value}>{label}</option>)}
            </select>
          </label>
          <p className="text-xs text-slate-500">Mục tiêu mới bắt đầu ở trạng thái đang thực hiện. Bạn chủ động đánh dấu đạt được hoặc hủy khi chỉnh sửa.</p>
          <button data-testid="goal-submit" type="submit" className="btn-primary" disabled={!ready}>{saving ? 'Đang lưu...' : 'Lưu mục tiêu'}</button>
        </fieldset>
      </form>
      <div data-testid="goals-inbody" className="rounded-2xl border border-emerald-200 bg-gradient-to-br from-emerald-50 via-white to-sky-50 p-5 shadow-sm">
        <div className="flex items-center gap-3 mb-4">
          <div className="rounded-xl bg-emerald-100 p-2.5 text-emerald-700"><Activity className="w-5 h-5" aria-hidden="true" /></div>
          <div><h4 className="font-bold text-slate-800">InBody gần nhất</h4><p className="text-xs text-slate-500 mt-0.5">Đối chiếu với mục tiêu của bạn</p></div>
        </div>
        {fresh && !latest && <p className="text-sm text-slate-500">Chưa có chỉ số InBody. Bạn vẫn có thể đặt mục tiêu.</p>}
        {latest && <dl className="grid grid-cols-2 gap-3 text-sm">
          <div className="col-span-2 flex flex-wrap items-center justify-between gap-2 border-b border-emerald-100 pb-3 text-emerald-800"><dt>Ngày đo</dt><dd className="font-semibold">{formatDate(latest.NgayDo)}</dd></div>
          <div data-testid="inbody-primary" className="col-span-2 rounded-xl bg-white/90 border border-emerald-100 p-4"><dt className="text-xs font-semibold text-emerald-700">{primaryMetric.label}</dt><dd className="font-bold text-3xl text-emerald-800 mt-1 tabular-nums">{metricValue(primaryMetric)}</dd></div>
          {inBodyMetrics.filter(m => m.key !== primaryMetric.key).map(item => <div key={item.key} className="rounded-xl border border-slate-100 bg-white/80 p-3"><dt className="text-xs text-slate-500">{item.label}</dt><dd className="font-bold text-slate-800 mt-1 tabular-nums">{metricValue(item)}</dd></div>)}
        </dl>}
      </div>
    </div>
    {fresh && <div className="space-y-3">
      {!data.mucTieu.length && <p className="text-sm text-slate-500">Chưa có mục tiêu tập luyện.</p>}
      <CompactList items={data.mucTieu} label="Tìm mục tiêu tập luyện" placeholder="Loại mục tiêu hoặc ngày hoàn thành...">{visibleRows => <>{visibleRows.map(goal => <article data-testid={`goal-${goal.MaMucTieu}`} key={goal.MaMucTieu} className={`border border-l-4 rounded-2xl p-5 shadow-sm ${GOAL_STYLE[goal.TrangThai]?.card ?? GOAL_STYLE.Huy.card}`}>
        <div className="flex items-center justify-between gap-3 mb-4"><h4 className="font-bold text-lg text-slate-800 flex items-center gap-2"><Target aria-hidden="true" className="w-5 h-5 shrink-0" />{goal.LoaiMucTieu}</h4><span className={`badge shrink-0 ${GOAL_STYLE[goal.TrangThai]?.badge ?? GOAL_STYLE.Huy.badge}`}>{STATUS[goal.TrangThai] ?? goal.TrangThai}</span></div>
        <dl className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <div className="rounded-xl bg-white/80 border border-white p-3"><dt className="text-xs text-slate-500 mb-1">Cân nặng mục tiêu</dt><dd className="font-bold text-2xl text-slate-800 tabular-nums">{goal.CanNangMucTieu == null ? 'Chưa đặt' : `${metric(goal.CanNangMucTieu)} kg`}</dd></div>
          <div className="rounded-xl bg-white/80 border border-white p-3"><dt className="text-xs text-slate-500 mb-2">Hạn hoàn thành</dt><dd className="font-semibold text-slate-700 flex items-center gap-2"><Calendar aria-hidden="true" className="w-4 h-4" />{formatDate(goal.HanHoanThanh, 'Chưa đặt')}</dd></div>
        </dl>
        {latest?.CanNang != null && goal.CanNangMucTieu != null && <p className="text-sm font-medium text-slate-700 bg-white/70 rounded-lg px-3 py-2 mt-3">{weightGuidance(latest.CanNang, goal.CanNangMucTieu)}</p>}
        <button data-testid={`goal-edit-${goal.MaMucTieu}`} className="btn-secondary inline-flex items-center gap-2 text-sm mt-4" disabled={!ready} onClick={() => edit(goal)}><Pencil aria-hidden="true" className="w-3.5 h-3.5" />Chỉnh sửa mục tiêu</button>
      </article>)}</>}</CompactList>
    </div>}
  </section>
}
