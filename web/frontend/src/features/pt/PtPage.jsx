import React, { useState, useEffect } from 'react'
import { Calendar, CheckCircle, Activity, Dumbbell, Plus, Edit } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { USE_MOCK, getPtSession, getLichDayPT, hoanThanhBuoiTap, getInBodyBuoiTap, themInBody, capNhatInBody } from './api'
import { PtHieuSuatHoaHongTab, PtHocVienPhuTrachTab } from './PtExtensionTabs'

const PT_SUB_TABS = [
  'Lịch dạy & InBody (KB6)',
  'Hiệu suất & Hoa hồng tạm tính (CN09)',
  'Học viên phụ trách (CN10)',
]

const TRANG_THAI_COLOR = {
  DaDat: 'bg-blue-100 text-blue-700',
  HoanThanh: 'bg-emerald-100 text-emerald-700',
}

export default function PtPage() {
  const { addToast, setApiLatency, currentAccount, commonAuth } = useApp()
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

  // InBody
  const [inBodyList, setInBodyList] = useState([])
  const [inBodyForm, setInBodyForm] = useState({ ngayDo: '', chieuCao: '', canNang: '', tyLeMoPBF: '', khoiLuongCoSMM: '', ghiChu: '' })
  const [editingInBody, setEditingInBody] = useState(null)
  const [inBodyLoading, setInBodyLoading] = useState(false)
  const [subTab, setSubTab] = useState(0)

  useEffect(() => {
    let active = true
    setSession(null)
    getPtSession().then(r => {
      if (!active) return
      if (r.success && r.data.role === 'PT') setSession(r.data)
      else setError(r.message || 'Cần đăng nhập bằng tài khoản PT.')
    })
    return () => { active = false }
  }, [maHLV])

  useEffect(() => {
    let active = true
    setSelLich(null)
    setLichDayDs([])
    if (!session) return
    const t0 = Date.now()
    getLichDayPT(session.maHLV, ngayTap).then(r => {
      if (!active) return
      setLichDayDs(r.data || [])
      setApiLatency(Date.now() - t0)
      if (!r.success) setError(r.message)
    })
    return () => { active = false }
  }, [ngayTap, session])

  useEffect(() => {
    // Bản nháp chỉ thuộc lịch đang chọn; tránh ghi nội dung sang buổi khác.
    setNoiDungTap('')
    setGhiChuTienDo('')
  }, [selLich?.MaLichHen])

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

  async function reloadSchedule(maLichHen) {
    const r = await getLichDayPT(session.maHLV, ngayTap)
    setLichDayDs(r.data || [])
    setSelLich((r.data || []).find(l => l.MaLichHen === maLichHen) || null)
    if (!r.success) setError(r.message)
  }

  async function handleHoanThanh() {
    if (!selLich || selLich.TrangThai !== 'DaDat') return
    setError('')
    setHoanThanhLoading(true)
    const r = await hoanThanhBuoiTap(selLich.MaLichHen, { noiDungTap, ghiChuTienDo })
    if (r.success) {
      addToast({ type: 'success', title: 'Hoàn thành buổi tập', message: `Buổi tập MaLichHen ${selLich.MaLichHen} đã được xác nhận.` })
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
      await reloadSchedule(selLich.MaLichHen)
    }
    setHoanThanhLoading(false)
  }

  async function handleThemInBody() {
    if (!selLich?.MaBuoiTap) return
    setError('')
    setInBodyLoading(true)
    const payload = { ...inBodyForm, maHV: selLich.MaHV, ghiChu: inBodyForm.ghiChu || null }
    const r = editingInBody
      ? await capNhatInBody(editingInBody.MaInBody, payload, selLich.MaBuoiTap)
      : await themInBody(selLich.MaBuoiTap, payload)
    if (r.success) {
      addToast({ type: 'success', message: editingInBody ? 'Đã cập nhật chỉ số InBody.' : 'Đã thêm chỉ số InBody.' })
      setEditingInBody(null)
      setInBodyForm({ ngayDo: '', chieuCao: '', canNang: '', tyLeMoPBF: '', khoiLuongCoSMM: '', ghiChu: '' })
    } else {
      setError(r.message)
      addToast({ type: 'error', message: r.message, code: r.code })
    }
    const saved = await getInBodyBuoiTap(selLich.MaBuoiTap)
    setInBodyList(saved.data || [])
    if (!saved.success) setError(saved.message)
    setInBodyLoading(false)
  }

  const isHoanThanh = selLich?.TrangThai === 'HoanThanh'

  return (
    <section data-testid="pt-workspace" className="bg-white p-4 rounded-xl">
      <div className="flex flex-wrap items-center justify-between gap-3 mb-3">
        <h2 className="font-bold text-slate-800">Lịch dạy và InBody · PT #{session?.maHLV || (USE_MOCK ? maHLV : '—')}</h2>
        {!commonAuth && <div className="flex gap-1 bg-slate-100 p-1 rounded-xl">
          {PT_SUB_TABS.map((t, i) => (
            <button key={i} onClick={() => setSubTab(i)}
              className={`tab-btn text-xs py-1.5 px-3 ${subTab === i ? 'active shadow-sm' : ''}`}>
              {t}
            </button>
          ))}
        </div>}
      </div>
      {subTab === 1 && <PtHieuSuatHoaHongTab maHLV={session?.maHLV || maHLV} />}
      {subTab === 2 && <PtHocVienPhuTrachTab />}
      {subTab === 0 && (
        <>
      {error && <p role="alert" className="text-red-700 text-sm mb-3">{error}</p>}
      <div className="flex gap-6 h-full">
      {/* ── Cột trái ── */}
      <div className="flex-[45] flex flex-col gap-4">
        <div className="card p-5">
          <h2 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <Calendar className="w-4 h-4 text-accent" /> Lịch dạy của tôi
          </h2>
          <div className="mb-4">
            <label className="label">Chọn ngày</label>
            <input data-testid="pt-date" aria-label="Ngày dạy" type="date" disabled={hoanThanhLoading || inBodyLoading} className="input-field" value={ngayTap} onChange={e => setNgayTap(e.target.value)} />
          </div>
          <div className="space-y-2">
            {lichDayDs.length === 0 ? (
              <p className="text-sm text-slate-400 text-center py-4">Không có lịch dạy ngày này.</p>
            ) : lichDayDs.map(l => (
              <button data-testid={`pt-lesson-${l.MaLichHen}`} key={l.MaLichHen} disabled={hoanThanhLoading || inBodyLoading}
                onClick={() => setSelLich(l)}
                className={`w-full text-left p-4 rounded-xl border-2 transition-all
                  ${selLich?.MaLichHen === l.MaLichHen ? 'border-accent bg-accent-light' : 'border-slate-200 hover:border-accent/40'}`}
              >
                <div className="flex items-start justify-between">
                  <div>
                    <div className="font-semibold text-slate-800 text-sm">HV: {l.MaHV} · {l.GioBatDau} — {l.GioKetThuc}</div>
                    <div className="text-xs text-slate-500">Ca: {l.TenCa} · Còn {l.SoBuoiConLai} buổi</div>
                    <div className="text-xs text-slate-500">MaLichHen: {l.MaLichHen} · MaDK: {l.MaDK}</div>
                  </div>
                  <span className={`badge text-xs ${TRANG_THAI_COLOR[l.TrangThai]}`}>{l.TrangThai}</span>
                </div>
                {l.MaBuoiTap && <div className="text-xs text-slate-400 mt-1 font-mono">MaBuoiTap: {l.MaBuoiTap}</div>}
              </button>
            ))}
          </div>
        </div>
      </div>

      {/* ── Cột phải ── */}
      <div className="flex-[55] flex flex-col gap-4">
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
                <input data-testid={`inbody-${key}`} aria-label={lbl} type={type} step={type === 'number' ? '0.01' : undefined} className="input-field" disabled={!isHoanThanh || inBodyLoading}
                  value={inBodyForm[key]} onChange={e => setInBodyForm(f => ({ ...f, [key]: e.target.value }))} />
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
            <input data-testid="inbody-ghiChu" aria-label="Ghi chú InBody" maxLength={255} className="input-field" value={inBodyForm.ghiChu} disabled={!isHoanThanh || inBodyLoading}
              onChange={e => setInBodyForm(f => ({ ...f, ghiChu: e.target.value }))} placeholder="Ghi chú thêm..." />
          </div>
          <div className="flex gap-2">
            <button data-testid="inbody-submit" className="btn-primary flex items-center gap-2 flex-1"
              onClick={handleThemInBody} disabled={!isHoanThanh || inBodyLoading}>
              <Plus className="w-4 h-4" />
              {editingInBody ? 'Cập nhật lần đo (PUT)' : 'Thêm lần đo (POST)'}
            </button>
            {editingInBody && (
              <button className="btn-secondary" onClick={() => { setEditingInBody(null); setInBodyForm({ ngayDo: '', chieuCao: '', canNang: '', tyLeMoPBF: '', khoiLuongCoSMM: '', ghiChu: '' }) }}>
                Hủy
              </button>
            )}
          </div>

          {/* Bảng InBody */}
          {inBodyList.length > 0 && (
            <div className="mt-4 overflow-x-auto">
              <table className="w-full text-xs">
                <thead><tr className="text-slate-500 border-b border-slate-100">
                  {['MaInBody','Ngày đo','Cao','Nặng','Mỡ%','Cơ','BMI',''].map(h => (
                    <th key={h} className="text-left pb-2 font-semibold">{h}</th>
                  ))}
                </tr></thead>
                <tbody>
                  {inBodyList.map(ib => (
                    <tr data-testid={`inbody-row-${ib.MaInBody}`} key={ib.MaInBody} className="border-b border-slate-50">
                      <td className="py-2 font-mono">{ib.MaInBody}</td>
                      <td>{ib.NgayDo}</td>
                      <td>{ib.ChieuCao}</td>
                      <td>{ib.CanNang}</td>
                      <td>{ib.TyLeMo_PBF}%</td>
                      <td>{ib.KhoiLuongCo_SMM}</td>
                      <td><span className="badge bg-blue-100 text-blue-700">{ib.BMI}</span></td>
                      <td>
                        <button data-testid={`inbody-edit-${ib.MaInBody}`} aria-label={`Sửa lần đo ${ib.MaInBody}`} disabled={inBodyLoading} className="text-accent hover:text-emerald-700" onClick={() => {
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
            </div>
          )}
        </div>
      </div>
      </div>
        </>
      )}
    </section>
  )
}
