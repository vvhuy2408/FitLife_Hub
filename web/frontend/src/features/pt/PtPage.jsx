import React, { useState, useEffect } from 'react'
import { Calendar, CheckCircle, Activity, Dumbbell, Plus, Edit } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { getLichDayPT, hoanThanhBuoiTap, getInBodyBuoiTap, themInBody, capNhatInBody } from './api'

const TRANG_THAI_COLOR = {
  DaDat: 'bg-blue-100 text-blue-700',
  HoanThanh: 'bg-emerald-100 text-emerald-700',
}

export default function PtPage() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const maHLV = currentAccount.MaHLV || 77704

  const [ngayTap, setNgayTap] = useState(new Date().toISOString().split('T')[0])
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

  useEffect(() => {
    const t0 = Date.now()
    getLichDayPT(maHLV, ngayTap).then(r => {
      setLichDayDs(r.data || [])
      setApiLatency(Date.now() - t0)
    })
  }, [ngayTap, maHLV])

  useEffect(() => {
    if (selLich?.TrangThai === 'HoanThanh' && selLich.MaBuoiTap) {
      getInBodyBuoiTap(selLich.MaBuoiTap).then(r => setInBodyList(r.data || []))
    } else {
      setInBodyList([])
    }
  }, [selLich])

  async function handleHoanThanh() {
    if (!selLich || selLich.TrangThai !== 'DaDat') return
    setHoanThanhLoading(true)
    const r = await hoanThanhBuoiTap(selLich.MaLichHen, { noiDungTap, ghiChuTienDo })
    setHoanThanhLoading(false)
    if (r.success) {
      addToast({ type: 'success', title: 'Hoàn thành buổi tập', message: `Buổi tập MaLichHen ${selLich.MaLichHen} đã được xác nhận.` })
      setLichDayDs(prev => prev.map(l => l.MaLichHen === selLich.MaLichHen
        ? { ...l, TrangThai: 'HoanThanh', MaBuoiTap: r.data.MaBuoiTap } : l))
      setSelLich(prev => ({ ...prev, TrangThai: 'HoanThanh', MaBuoiTap: r.data.MaBuoiTap }))
    } else {
      addToast({ type: 'error', message: r.message, code: r.code })
    }
  }

  async function handleThemInBody() {
    if (!selLich?.MaBuoiTap) return
    setInBodyLoading(true)
    const bmi = inBodyForm.chieuCao && inBodyForm.canNang
      ? (parseFloat(inBodyForm.canNang) / ((parseFloat(inBodyForm.chieuCao)/100)**2)).toFixed(1)
      : null
    const payload = { ...inBodyForm, bmi }
    const r = editingInBody
      ? await capNhatInBody(editingInBody.MaInBody, payload)
      : await themInBody(selLich.MaBuoiTap, payload)
    setInBodyLoading(false)
    if (r.success) {
      addToast({ type: 'success', message: editingInBody ? 'Đã cập nhật chỉ số InBody.' : 'Đã thêm chỉ số InBody.' })
      setEditingInBody(null)
      setInBodyForm({ ngayDo: '', chieuCao: '', canNang: '', tyLeMoPBF: '', khoiLuongCoSMM: '', ghiChu: '' })
      getInBodyBuoiTap(selLich.MaBuoiTap).then(r2 => setInBodyList(r2.data || []))
    } else {
      addToast({ type: 'error', message: r.message, code: r.code })
    }
  }

  const isHoanThanh = selLich?.TrangThai === 'HoanThanh'

  return (
    <div className="flex gap-6 h-full">
      {/* ── Cột trái ── */}
      <div className="flex-[45] flex flex-col gap-4">
        <div className="card p-5">
          <h2 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <Calendar className="w-4 h-4 text-accent" /> Lịch dạy của tôi
          </h2>
          <div className="mb-4">
            <label className="label">Chọn ngày</label>
            <input type="date" className="input-field" value={ngayTap} onChange={e => setNgayTap(e.target.value)} />
          </div>
          <div className="space-y-2">
            {lichDayDs.length === 0 ? (
              <p className="text-sm text-slate-400 text-center py-4">Không có lịch dạy ngày này.</p>
            ) : lichDayDs.map(l => (
              <button key={l.MaLichHen}
                onClick={() => setSelLich(l)}
                className={`w-full text-left p-4 rounded-xl border-2 transition-all
                  ${selLich?.MaLichHen === l.MaLichHen ? 'border-accent bg-accent-light' : 'border-slate-200 hover:border-accent/40'}`}
              >
                <div className="flex items-start justify-between">
                  <div>
                    <div className="font-semibold text-slate-800 text-sm">HV: {l.MaHV} · {l.GioBatDau} — {l.GioKetThuc}</div>
                    <div className="text-xs text-slate-500">Ca: {l.TenCa} · Còn {l.SoBuoiConLai} buổi</div>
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
            <p className="text-sm text-emerald-600 font-medium">Buổi tập này đã hoàn thành.</p>
          ) : (
            <>
              <div className="space-y-3 mb-4">
                <div>
                  <label className="label">Nội dung tập</label>
                  <textarea className="input-field" rows={2} maxLength={500}
                    value={noiDungTap} onChange={e => setNoiDungTap(e.target.value)}
                    placeholder="Mô tả nội dung buổi tập hôm nay..." disabled={!selLich} />
                </div>
                <div>
                  <label className="label">Ghi chú tiến độ</label>
                  <textarea className="input-field" rows={2} maxLength={500}
                    value={ghiChuTienDo} onChange={e => setGhiChuTienDo(e.target.value)}
                    placeholder="Ghi chú về tiến độ, mục tiêu, cải thiện..." disabled={!selLich} />
                </div>
              </div>
              <button className="btn-primary w-full"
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
                <input type={type} className="input-field" disabled={!isHoanThanh}
                  value={inBodyForm[key]} onChange={e => setInBodyForm(f => ({ ...f, [key]: e.target.value }))} />
              </div>
            ))}
            <div>
              <label className="label">BMI (tự tính)</label>
              <div className="input-field bg-slate-50 text-slate-500">
                {inBodyForm.chieuCao && inBodyForm.canNang
                  ? (parseFloat(inBodyForm.canNang) / ((parseFloat(inBodyForm.chieuCao)/100)**2)).toFixed(1)
                  : '—'}
              </div>
            </div>
          </div>
          <div className="mb-4">
            <label className="label">Ghi chú</label>
            <input className="input-field" value={inBodyForm.ghiChu} disabled={!isHoanThanh}
              onChange={e => setInBodyForm(f => ({ ...f, ghiChu: e.target.value }))} placeholder="Ghi chú thêm..." />
          </div>
          <div className="flex gap-2">
            <button className="btn-primary flex items-center gap-2 flex-1"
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
                    <tr key={ib.MaInBody} className="border-b border-slate-50">
                      <td className="py-2 font-mono">{ib.MaInBody}</td>
                      <td>{ib.NgayDo}</td>
                      <td>{ib.ChieuCao}</td>
                      <td>{ib.CanNang}</td>
                      <td>{ib.TyLeMoPBF}%</td>
                      <td>{ib.KhoiLuongCoSMM}</td>
                      <td><span className="badge bg-blue-100 text-blue-700">{ib.BMI}</span></td>
                      <td>
                        <button className="text-accent hover:text-emerald-700" onClick={() => {
                          setEditingInBody(ib)
                          setInBodyForm({
                            ngayDo: ib.NgayDo, chieuCao: ib.ChieuCao, canNang: ib.CanNang,
                            tyLeMoPBF: ib.TyLeMoPBF, khoiLuongCoSMM: ib.KhoiLuongCoSMM, ghiChu: ib.GhiChu || '',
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
  )
}
