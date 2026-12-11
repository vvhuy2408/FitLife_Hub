import CompactList from '../../components/CompactList'
import React, { useState, useEffect, useRef } from 'react'
import RefreshButton from '../../components/RefreshButton'
import { QrCode, CheckCircle, XCircle, Camera, Zap, Clock } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { checkIn, getCheckInLog, getThietBi, USE_MOCK } from './api'
import TokenConnection from '../TokenConnection'
import { useAuthSession } from '../auth-session'
import CheckInReportsTab from './CheckInReportsTab'
import TraCuuNhanhGoiTab from '../hoi-vien/TraCuuNhanhGoiTab'
import DangKyHoiVienTab from '../hoi-vien/DangKyHoiVienTab'

const CHECKIN_SUB_TABS = [
  'Quét QR vào cổng',
  'Đăng ký HV & Thẻ QR',
  'Tra cứu nhanh gói',
  'DS Check-in & Cảnh báo',
]

const MA_KET_QUA_MSG = {
  DAU_VAO_KHONG_HOP_LE: 'Thiếu hoặc sai dữ liệu quét.',
  CONG_KHONG_HOP_LE:    'Cổng không hợp lệ hoặc đang ngừng hoạt động.',
  THE_KHONG_HOP_LE:     'Mã thẻ không hợp lệ hoặc thẻ đã bị khóa.',
  GOI_KHONG_DU_DIEU_KIEN: 'Hội viên chưa có gói đủ điều kiện để vào cổng. Vé Spa lẻ không cấp quyền check-in.',
}

const TEST_QR = [
  { label: 'QR Hợp lệ',    value: 'T5-HUY-TRON_HOP_LE', color: 'bg-emerald-100 text-emerald-700' },
  { label: 'Gói hết hạn',  value: 'T5-HUY-TRON_HET_HAN',   color: 'bg-amber-100 text-amber-700' },
  { label: 'Thẻ bị khóa',  value: 'T5-HUY-THE_KHOA',       color: 'bg-red-100 text-red-700' },
]

export default function CheckInPage() {
  const { addToast, setApiLatency, currentAccount, commonAuth } = useApp()
  const session = useAuthSession()
  const connected = USE_MOCK || session?.account.id === currentAccount.id
  const canOperate = connected && (USE_MOCK || ['LeTan', 'QuanLy', 'ThietBi'].includes(currentAccount.role))
  const dataKey = `${currentAccount.id}-${session?.generation ?? 0}`
  const [dataOwner, setDataOwner] = useState(null)
  const [logOwner, setLogOwner] = useState(null)
  const [devices, setDevices] = useState([])
  const [reload, setReload] = useState(0)
  const busy = useRef(false)
  // Mỗi lần tải/ghi thành công tạo một phiên bản mới của nhật ký.
  // GET gửi trước lần ghi không được thay thế dòng vừa quét.
  const logRevision = useRef(0)
  const context = useRef(null)
  const [maThietBi, setMaThietBi] = useState(null)
  context.current = { session, account: currentAccount.id, gate: maThietBi }
  const [maQR, setMaQR] = useState('')
  const [result, setResult] = useState(null)
  const [loading, setLoading] = useState(false)
  const [logs, setLogs] = useState([])
  const [subTab, setSubTab] = useState(0)
  const tabIndices = !commonAuth ? [0, 1, 2, 3] : currentAccount.role === 'QuanLy' ? [0, 3] : [0, 1, 2]
  useEffect(() => { setSubTab(0) }, [currentAccount.id])

  useEffect(() => {
    const controller = new AbortController()
    setDevices([]); setMaThietBi(null); setLogs([]); setResult(null)
    if (canOperate) getThietBi({ signal: controller.signal }).then(r => {
      if (!controller.signal.aborted) { setDevices(r.data); setDataOwner(dataKey); setMaThietBi(r.data[0]?.MaThietBi ?? null) }
    }).catch(e => { if (!controller.signal.aborted) addToast({ type: 'error', message: e.message, code: e.code }) })
    return () => controller.abort()
  }, [canOperate, session, currentAccount.id])

  useEffect(() => {
    const controller = new AbortController()
    const revision = ++logRevision.current
    setLogs([]); setResult(null)
    if (canOperate && maThietBi) getCheckInLog(maThietBi, { signal: controller.signal }).then(r => {
      if (!controller.signal.aborted && revision === logRevision.current) { setLogs(r.data); setLogOwner(`${dataKey}-${maThietBi}`) }
    }).catch(e => { if (!controller.signal.aborted && revision === logRevision.current) addToast({ type: 'error', message: e.message, code: e.code }) })
    return () => controller.abort()
  }, [canOperate, session, currentAccount.id, maThietBi, reload])

  async function handleCheckIn(qr = maQR) {
    if (!canOperate || !maThietBi || busy.current) return
    if (!qr.trim()) { addToast({ type: 'warning', message: 'Vui lòng nhập mã QR.' }); return }
    busy.current = true; setLoading(true); setResult(null)
    const owner = context.current, t0 = Date.now()
    try {
      const r = await checkIn({ MaQR: qr, MaThietBi: maThietBi })
      if (context.current.session !== owner.session || context.current.account !== owner.account || context.current.gate !== owner.gate) return
      setApiLatency(Date.now() - t0); setResult(r); setLogOwner(`${dataKey}-${maThietBi}`)
      if (r.DuocVao) {
        ++logRevision.current
        setLogs(prev => [{ ...r, MaKetQua: 'OK' }, ...prev.filter(row => row.MaCheckIn !== r.MaCheckIn)].slice(0, 20))
      }
    } catch (e) {
      if (context.current.session === owner.session && context.current.account === owner.account)
        addToast({ type: 'error', title: 'Chưa nhận được kết quả check-in', message: e.message, code: e.code })
    } finally { busy.current = false; setLoading(false) }
  }

  return (
    <div className="flex flex-col gap-4">
      {(!commonAuth || ['LeTan', 'QuanLy'].includes(currentAccount.role)) && <div className="flex flex-wrap gap-1 bg-white p-1 rounded-xl shadow-sm border border-slate-200">
        {tabIndices.map(i => (
          <button key={i} onClick={() => setSubTab(i)}
            className={`tab-btn flex-1 text-xs py-2 px-3 ${subTab === i ? 'active shadow-sm' : ''}`}>
            {CHECKIN_SUB_TABS[i]}
          </button>
        ))}
      </div>}

      {subTab === 1 && <DangKyHoiVienTab />}
      {subTab === 2 && <TraCuuNhanhGoiTab />}
      {subTab === 3 && <CheckInReportsTab />}

      {subTab === 0 && (
        <>
      <TokenConnection />
      {!canOperate && <p className="text-sm text-slate-500">Kết nối bằng tài khoản lễ tân, quản lý chi nhánh hoặc cổng để thực hiện check-in.</p>}
      <div className="flex gap-6">
      {/* ── Cột trái ── */}
      <div className="flex-[45] flex flex-col gap-4">
        <div className="card p-5">
          <label className="label">Chọn cổng kiểm soát</label>
          <select className="input-field mb-4"
            value={maThietBi ?? ''} disabled={!canOperate || loading} onChange={e => setMaThietBi(parseInt(e.target.value))}>
            {!devices.length && <option value="">Chưa có cổng</option>}
            {(canOperate && dataOwner === dataKey ? devices : []).map(t => <option key={t.MaThietBi} value={t.MaThietBi}>{t.TenThietBi}</option>)}
          </select>

          {/* Camera giả lập */}
          <div className="bg-slate-900 rounded-xl aspect-square flex flex-col items-center justify-center mb-4 relative overflow-hidden">
            <div className="absolute inset-4 border-2 border-accent/50 rounded-xl" />
            <div className="absolute top-6 left-6 w-6 h-6 border-t-2 border-l-2 border-accent rounded-tl" />
            <div className="absolute top-6 right-6 w-6 h-6 border-t-2 border-r-2 border-accent rounded-tr" />
            <div className="absolute bottom-6 left-6 w-6 h-6 border-b-2 border-l-2 border-accent rounded-bl" />
            <div className="absolute bottom-6 right-6 w-6 h-6 border-b-2 border-r-2 border-accent rounded-br" />
            <Camera className="w-16 h-16 text-slate-600 mb-2" />
            <p className="text-slate-500 text-sm">Camera giả lập</p>
            <p className="text-slate-600 text-xs mt-1">Dùng ô nhập tay bên dưới</p>
          </div>

          <label className="label">Nhập mã QR thủ công</label>
          <div className="flex gap-2 mb-3">
            <input className="input-field flex-1 font-mono text-sm"
              placeholder="Nhập hoặc quét mã QR"
              value={maQR} onChange={e => setMaQR(e.target.value)}
              onKeyDown={e => e.key === 'Enter' && handleCheckIn()}
            />
            <button className="btn-primary px-5 flex items-center gap-2" aria-label="Quét mã QR"
              onClick={() => handleCheckIn()} disabled={loading || !canOperate || !maThietBi}>
              <QrCode className="w-4 h-4" />
              {loading ? '...' : 'Quét'}
            </button>
          </div>

          <div className="flex gap-2 flex-wrap">
            {USE_MOCK && TEST_QR.map(t => (
              <button key={t.value}
                className={`badge cursor-pointer hover:opacity-80 transition ${t.color}`}
                onClick={() => { setMaQR(t.value); handleCheckIn(t.value) }}
              >
                {t.label}
              </button>
            ))}
          </div>
        </div>
      </div>

      {/* ── Cột phải ── */}
      <div className="flex-[55] flex flex-col gap-4">
        {/* Banner kết quả */}
        {canOperate && dataOwner === dataKey && result ? (
          <div className={`card p-6 border-2 ${result.DuocVao ? 'border-emerald-400 bg-emerald-50' : 'border-red-400 bg-red-50'}`}>
            <div className="flex items-center gap-4">
              {result.DuocVao
                ? <CheckCircle className="w-14 h-14 text-emerald-500 shrink-0" />
                : <XCircle className="w-14 h-14 text-red-500 shrink-0" />
              }
              <div>
                <div className={`text-2xl font-black tracking-wide ${result.DuocVao ? 'text-emerald-700' : 'text-red-700'}`}>
                  {result.DuocVao ? 'ĐƯỢC PHÉP VÀO (OK)' : 'TỪ CHỐI VÀO CỔNG'}
                </div>
                {!result.DuocVao && (
                  <div className="mt-1">
                    <span className="font-mono text-sm font-bold text-red-600">{result.MaKetQua}</span>
                    <p className="text-sm text-red-600 mt-0.5">{MA_KET_QUA_MSG[result.MaKetQua] || 'Lỗi không xác định.'}</p>
                  </div>
                )}
              </div>
            </div>
            {result.DuocVao && (
              <div className="grid grid-cols-3 gap-3 mt-4 text-sm">
                {[
                  ['MaCheckIn', result.MaCheckIn],
                  ['MaHV', result.MaHV],
                  ['MaCN', result.MaCN],
                  ['MaThietBi', result.MaThietBi],
                  ['Giờ vào', result.GioVaoUTC ? new Date(result.GioVaoUTC).toLocaleTimeString('vi-VN', { timeZone: 'Asia/Ho_Chi_Minh' }) : '—'],
                ].map(([k, v]) => (
                  <div key={k} className="bg-white rounded-lg p-3 border border-emerald-200">
                    <div className="text-xs text-slate-400 mb-0.5">{k}</div>
                    <div className="font-bold text-slate-800 font-mono">{v}</div>
                  </div>
                ))}
              </div>
            )}
          </div>
        ) : (
          <div className="card p-10 flex flex-col items-center justify-center text-slate-400">
            <Zap className="w-16 h-16 mb-3 text-slate-300" />
            <p className="text-lg font-semibold">Chờ quét mã QR...</p>
            <p className="text-sm mt-1">Kết quả kiểm soát sẽ hiện tại đây</p>
          </div>
        )}

        {/* Nhật ký */}
        <div className="card p-5">
          <RefreshButton label="Tải lại nhật ký" className="mb-3" onClick={() => setReload(n => n + 1)} loading={loading} disabled={!canOperate || !maThietBi} />
          <h3 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <Clock className="w-4 h-4 text-accent" /> 20 lượt check-in gần nhất tại cổng
          </h3>
          <CompactList items={canOperate && logOwner === `${dataKey}-${maThietBi}` ? logs : []} label="Tìm nhật ký check-in" placeholder="Mã hội viên hoặc giờ vào...">{visibleRows => (<div className="overflow-x-auto">
            <table className="w-full text-xs">
              <thead><tr className="text-slate-500 border-b border-slate-100">
                {['Mã lượt','Mã hội viên','Mã cổng','Giờ vào','Kết quả'].map(h => (
                  <th key={h} className="text-left pb-2 font-semibold">{h}</th>
                ))}
              </tr></thead>
              <tbody>
                {visibleRows.map((l, i) => (
                  <tr key={i} className="border-b border-slate-50 hover:bg-slate-50">
                    <td className="py-2 font-mono">{l.MaCheckIn}</td>
                    <td>{l.MaHV}</td>
                    <td>{l.MaThietBi}</td>
                    <td>{l.GioVaoUTC ? new Date(l.GioVaoUTC).toLocaleTimeString('vi-VN', { timeZone: 'Asia/Ho_Chi_Minh' }) : '—'}</td>
                    <td>
                      <span className={`badge ${l.MaKetQua === 'OK' ? 'bg-emerald-100 text-emerald-700' : 'bg-red-100 text-red-700'}`}>
                        {l.MaKetQua}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>)}</CompactList>
        </div>
      </div>
      </div>
        </>
      )}
    </div>
  )
}
