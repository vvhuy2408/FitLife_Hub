import React, { useEffect, useRef, useState } from 'react'
import { useApp } from '../../context/AppContext'
import { useHuySession } from '../huy-session'
import { getPtSession, getMucTieuTapLuyen, taoMucTieuTapLuyen, capNhatMucTieuTapLuyen } from '../hoi-vien/api-pt'

const EMPTY_FORM = { loaiMucTieu: 'Giảm mỡ', canNangMucTieu: '', hanHoanThanh: '', trangThai: 'DangThucHien' }
const STATUS = { DangThucHien: 'Đang thực hiện', DatDuoc: 'Đạt được', Huy: 'Đã hủy' }
const dateOnly = value => value ? String(value).slice(0, 10) : ''
const metric = value => value == null ? '—' : Number(value).toLocaleString('vi-VN', { maximumFractionDigits: 2 })

export default function MucTieuTapLuyenTab({ accountKey }) {
  const { currentAccount, commonAuth } = useApp()
  const login = useHuySession()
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
  const ready = !!session && fresh && !loading && !saving
  return <section data-testid="pt-goals" className="space-y-5">
    <div className="flex flex-wrap items-center justify-between gap-3">
      <h3 className="font-bold text-slate-800">Mục tiêu tập luyện của tôi</h3>
      <div className="flex gap-2">
        <button data-testid="goal-new" className="btn-secondary" disabled={!ready} onClick={startNew}>Tạo mục tiêu mới</button>
        <button data-testid="goals-reload" className="btn-secondary" disabled={!session || loading || saving}
          onClick={() => { startNew(); setReload(n => n + 1) }}>Tải lại mục tiêu</button>
      </div>
    </div>
    {loading && <p role="status" className="text-sm text-slate-500">Đang tải mục tiêu...</p>}
    {error && <p role="alert" className="text-sm text-red-700">{error}</p>}
    <div className="grid grid-cols-1 xl:grid-cols-2 gap-5">
      <form aria-label="Mục tiêu tập luyện" onSubmit={save} className="border border-slate-200 rounded-xl p-4">
        <h4 className="font-semibold mb-3">{editing == null ? 'Tạo mục tiêu' : `Chỉnh sửa mục tiêu #${editing}`}</h4>
        <fieldset disabled={!ready} className="space-y-3">
          <label className="block"><span className="label">Loại mục tiêu</span>
            <select data-testid="goal-type" aria-label="Loại mục tiêu" className="input-field" value={form.loaiMucTieu}
              onChange={e => setForm(f => ({ ...f, loaiMucTieu: e.target.value }))}>
              {['Giảm mỡ', 'Tăng cơ', 'Giữ dáng'].map(type => <option key={type}>{type}</option>)}
            </select>
          </label>
          <label className="block"><span className="label">Cân nặng mục tiêu (kg, tùy chọn)</span>
            <input data-testid="goal-weight" aria-label="Cân nặng mục tiêu" type="number" min="0.01" max="999.99" step="0.01" className="input-field"
              value={form.canNangMucTieu} onChange={e => setForm(f => ({ ...f, canNangMucTieu: e.target.value }))} />
          </label>
          <label className="block"><span className="label">Hạn hoàn thành (tùy chọn)</span>
            <input data-testid="goal-deadline" aria-label="Hạn hoàn thành" type="date" className="input-field" value={form.hanHoanThanh}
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
      <div data-testid="goals-inbody" className="border border-slate-200 rounded-xl p-4">
        <h4 className="font-semibold mb-3">InBody gần nhất để đối chiếu</h4>
        {fresh && !latest && <p className="text-sm text-slate-500">Chưa có chỉ số InBody. Bạn vẫn có thể đặt mục tiêu.</p>}
        {latest && <dl className="grid grid-cols-2 gap-2 text-sm">
          <dt>Ngày đo</dt><dd>{dateOnly(latest.NgayDo)}</dd>
          <dt>Cân nặng</dt><dd>{metric(latest.CanNang)} kg</dd>
          <dt>Chiều cao</dt><dd>{metric(latest.ChieuCao)} cm</dd>
          <dt>Mỡ cơ thể</dt><dd>{metric(latest.TyLeMo_PBF)}%</dd>
          <dt>Khối lượng cơ</dt><dd>{metric(latest.KhoiLuongCo_SMM)} kg</dd>
          <dt>BMI</dt><dd>{metric(latest.BMI)}</dd>
        </dl>}
      </div>
    </div>
    {fresh && <div className="space-y-3">
      {!data.mucTieu.length && <p className="text-sm text-slate-500">Chưa có mục tiêu tập luyện.</p>}
      {data.mucTieu.map(goal => <article data-testid={`goal-${goal.MaMucTieu}`} key={goal.MaMucTieu} className="border border-slate-200 rounded-xl p-4">
        <div className="flex justify-between gap-3"><h4 className="font-semibold">{goal.LoaiMucTieu}</h4><span className="badge bg-slate-100 text-slate-700">{STATUS[goal.TrangThai] ?? goal.TrangThai}</span></div>
        <p className="text-sm text-slate-600 mt-2">Cân nặng mục tiêu: {goal.CanNangMucTieu == null ? 'Chưa đặt' : `${metric(goal.CanNangMucTieu)} kg`} · Hạn hoàn thành: {dateOnly(goal.HanHoanThanh) || 'Chưa đặt'}</p>
        {latest?.CanNang != null && goal.CanNangMucTieu != null && <p className="text-sm text-slate-500 mt-1">Cân nặng gần nhất so với mục tiêu: {metric(Number(latest.CanNang) - Number(goal.CanNangMucTieu))} kg. Trạng thái do bạn cập nhật.</p>}
        <button data-testid={`goal-edit-${goal.MaMucTieu}`} className="btn-secondary text-sm mt-3" disabled={!ready} onClick={() => edit(goal)}>Chỉnh sửa mục tiêu #{goal.MaMucTieu}</button>
      </article>)}
    </div>}
  </section>
}
