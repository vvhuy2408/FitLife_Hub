import DateInput from '../../components/DateInput'
import React, { useEffect, useRef, useState } from 'react'
import { UserPlus, Search, CreditCard } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import { useApp } from '../../context/AppContext'
import TokenConnection from '../TokenConnection'
import { useAuthSession } from '../auth-session'
import { dangKyHoiVien, timHoSoThe, quanLyThe } from './registration-api'
import CardQr from './CardQr'

const EMPTY_FORM = { HoTen: '', SDT: '', CCCD: '', NgaySinh: '', GioiTinh: 'Nam', Email: '' }
const uncertain = e => e.uncertain || ['SQL_UNAVAILABLE', 'INTERNAL_ERROR', 'INVALID_RESPONSE'].includes(e.code)

export default function DangKyHoiVienTab() {
  const { currentAccount, addToast, setActivePage } = useApp()
  const session = useAuthSession()
  const canOperate = session?.account.id === currentAccount.id && currentAccount.role === 'LeTan'
  const [form, setForm] = useState(EMPTY_FORM)
  const [lookupKind, setLookupKind] = useState('SDT')
  const [lookupValue, setLookupValue] = useState('')
  const [profile, setProfile] = useState(null)
  const [profileOwner, setProfileOwner] = useState(null)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [pendingRegistration, setPendingRegistration] = useState(null)
  const [cardNeedsReload, setCardNeedsReload] = useState(false)
  const lock = useRef(false), revision = useRef(0), context = useRef(null)
  const dataKey = `${currentAccount.id}-${session?.generation ?? 0}`
  context.current = dataKey
  useEffect(() => {
    setProfile(null); setProfileOwner(null); setForm(EMPTY_FORM); setError('')
    setPendingRegistration(null); setCardNeedsReload(false); setLookupValue('')
    return () => { context.current = null; ++revision.current }
  }, [dataKey])
  const visibleProfile = canOperate && profileOwner === dataKey ? profile : null
  const hasActiveCard = visibleProfile?.The.some(t => t.TrangThai === 'DangHoatDong')
  const update = e => setForm(prev => ({ ...prev, [e.target.name]: e.target.value }))

  async function loadProfile(lookup, owner, seq) {
    const r = await timHoSoThe(lookup)
    if (context.current === owner && seq === revision.current) {
      setProfile(r.data); setProfileOwner(owner); setCardNeedsReload(false)
    }
    return r.data
  }
  async function search(lookup, recovering = false) {
    if (!canOperate || lock.current) return
    lock.current = true; setBusy(true); setError(''); setProfile(null)
    const owner = dataKey, seq = ++revision.current
    try {
      await loadProfile(lookup, owner, seq)
      if (context.current === owner && recovering) setPendingRegistration(null)
    } catch (e) {
      if (context.current === owner) {
        setError(e.message)
        if (recovering && e.code === 'MEMBER_NOT_FOUND') {
          setPendingRegistration(null)
          setError('Chưa tìm thấy hồ sơ theo SĐT vừa gửi. Kiểm tra lại SĐT/CCCD trước khi tạo lại.')
        }
      }
    } finally { lock.current = false; setBusy(false) }
  }
  async function register(e) {
    e.preventDefault()
    if (!canOperate || lock.current || pendingRegistration) return
    lock.current = true; setBusy(true); setError(''); setProfile(null)
    const owner = dataKey, seq = ++revision.current, submitted = { ...form, SDT: form.SDT.trim(), CCCD: form.CCCD.trim() }
    let committed = false
    try {
      const r = await dangKyHoiVien(submitted)
      committed = true
      if (context.current !== owner) return
      setForm(EMPTY_FORM); setLookupKind('maHV'); setLookupValue(String(r.data.MaHV))
      addToast({ type: 'success', message: 'Đã tạo hồ sơ hội viên. Thanh toán gói trước khi cấp thẻ.' })
      await loadProfile({ maHV: r.data.MaHV }, owner, seq)
    } catch (e) {
      if (context.current === owner) {
        if (committed || uncertain(e)) {
          setPendingRegistration({ SDT: submitted.SDT })
          setError(committed ? 'Hồ sơ đã được tạo nhưng chưa tải được chi tiết. Bấm kiểm tra hồ sơ vừa gửi.' : 'Chưa xác định được kết quả tạo hồ sơ. Bấm kiểm tra hồ sơ vừa gửi trước khi tạo lại.')
        } else setError(e.message)
      }
    } finally { lock.current = false; setBusy(false) }
  }
  async function changeCard(thaoTac, maThe) {
    if (!visibleProfile || lock.current || cardNeedsReload) return
    lock.current = true; setBusy(true); setError('')
    const owner = dataKey, seq = ++revision.current, maHV = visibleProfile.MaHV
    let committed = false
    try {
      await quanLyThe(maHV, { thaoTac, ...(maThe ? { maThe } : {}) }); committed = true
      if (context.current !== owner) return
      setCardNeedsReload(true)
      addToast({ type: 'success', message: thaoTac === 'CAP' ? 'Đã cấp thẻ mới.' : thaoTac === 'KHOA' ? 'Đã khóa thẻ.' : 'Đã mở khóa thẻ.' })
      await loadProfile({ maHV }, owner, seq)
    } catch (e) {
      if (context.current === owner) {
        setCardNeedsReload(true)
        setError(committed ? 'Đã cập nhật thẻ nhưng chưa tải được danh sách. Hãy tải lại hồ sơ.' : `${e.message} Hãy tải lại hồ sơ trước khi thao tác tiếp.`)
      }
    } finally { lock.current = false; setBusy(false) }
  }

  return (
    <div className="space-y-4">
      <TokenConnection />
      {!canOperate && <p className="text-sm text-slate-500">Kết nối bằng tài khoản lễ tân để đăng ký hội viên và quản lý thẻ.</p>}
      {error && <p role="alert" className="text-sm text-red-600 bg-red-50 border border-red-200 rounded-xl p-3">{error}</p>}
      {canOperate && <>
        {pendingRegistration && <button className="btn-secondary" disabled={busy} onClick={() => search(pendingRegistration, true)}>Kiểm tra hồ sơ vừa gửi</button>}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <form onSubmit={register} className="card p-5 space-y-4" aria-label="Đăng ký hội viên">
            <h3 className="font-bold text-sm text-slate-800 flex items-center gap-2"><UserPlus className="w-4 h-4 text-accent" /> Đăng ký hội viên mới</h3>
            <fieldset disabled={busy || !!pendingRegistration} className="space-y-3">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                {[['HoTen', 'Họ tên', 'text', 100], ['SDT', 'Số điện thoại', 'tel', 15], ['CCCD', 'CCCD', 'text', 20], ['NgaySinh', 'Ngày sinh', 'date']].map(([name, label, type, max]) => (
                  <label key={name} className="block"><span className="label">{label} *</span>{type === 'date' ? <DateInput className="input-field w-full" name={name} aria-label={label} required value={form[name]} onChange={update} /> : <input className="input-field" name={name} type={type} maxLength={max} required value={form[name]} onChange={update} />}</label>
                ))}
                <label className="block"><span className="label">Giới tính</span><select className="input-field" name="GioiTinh" value={form.GioiTinh} onChange={update}><option value="Nam">Nam</option><option value="Nu">Nữ</option><option value="Khac">Khác</option></select></label>
                <label className="block"><span className="label">Email</span><input className="input-field" name="Email" type="email" maxLength={100} value={form.Email} onChange={update} /></label>
              </div>
              <div className="rounded-lg border border-slate-200 bg-slate-50 p-3 text-sm text-slate-600">Chi nhánh đăng ký: <b>{session.account.TenCN}</b><br />Lễ tân: {session.account.name}</div>
              <button type="submit" className="btn-primary w-full">{busy ? 'Đang xử lý...' : 'Tạo hồ sơ hội viên'}</button>
            </fieldset>
          </form>

          <div className="card p-5 space-y-4">
            <h3 className="font-bold text-sm text-slate-800 flex items-center gap-2"><CreditCard className="w-4 h-4 text-accent" /> Cấp và quản lý thẻ</h3>
            <form aria-label="Tìm hồ sơ quản lý thẻ" onSubmit={e => { e.preventDefault(); search({ [lookupKind]: lookupValue.trim() }) }} className="flex flex-wrap gap-2">
              <label className="flex-1 min-w-32"><span className="label">Tìm theo</span><select className="input-field" value={lookupKind} disabled={busy} onChange={e => { setLookupKind(e.target.value); setLookupValue('') }}><option value="SDT">Số điện thoại</option><option value="CCCD">CCCD</option><option value="maHV">Mã hội viên</option></select></label>
              <label className="flex-1 min-w-32"><span className="label">Thông tin tra cứu</span><input className="input-field" aria-label="Thông tin tra cứu" required maxLength={lookupKind === 'SDT' ? 15 : 20} value={lookupValue} disabled={busy} onChange={e => setLookupValue(e.target.value)} /></label>
              <button className="btn-secondary self-end flex items-center gap-2" disabled={busy}><Search className="w-4 h-4" /> Tìm</button>
            </form>
            {!visibleProfile ? <p className="text-sm text-slate-400 py-8 text-center">Tạo hoặc tìm hồ sơ hội viên để cấp và quản lý thẻ.</p> : <>
              <div className="rounded-xl border border-slate-200 bg-slate-50 p-4 space-y-1 text-sm">
                <div className="font-bold text-slate-800">{visibleProfile.HoTen}</div>
                <div>Mã hội viên: {visibleProfile.MaHV} · SĐT: {visibleProfile.SDT}</div>
                <div>Chi nhánh: {visibleProfile.TenCN}</div>
                <div>Hạng: {visibleProfile.TenHang || '—'} · Điểm: {visibleProfile.DiemHienTai ?? 0}</div>
                <span className={`badge ${visibleProfile.DaMuaGoi ? 'bg-emerald-100 text-emerald-700' : 'bg-amber-100 text-amber-700'}`}>{visibleProfile.DaMuaGoi ? 'Đã thanh toán gói' : 'Chưa thanh toán gói'}</span>
              </div>
              {!visibleProfile.DaMuaGoi && <div className="text-sm text-slate-500 space-y-2"><p>Thanh toán ít nhất một gói trước khi cấp hoặc mở thẻ. Tại màn bán gói, tìm hội viên bằng SĐT ở trên.</p><button className="btn-secondary" onClick={() => setActivePage('ban-goi')}>Đến màn bán gói</button></div>}
              <div className="flex flex-wrap gap-2">
                <button className="btn-primary" disabled={busy || cardNeedsReload || !visibleProfile.DaMuaGoi || hasActiveCard} onClick={() => changeCard('CAP')}>{visibleProfile.The.length ? 'Cấp thẻ mới' : 'Cấp thẻ'}</button>
                <RefreshButton label="Tải lại hồ sơ" disabled={busy} onClick={() => search({ maHV: visibleProfile.MaHV })} />
              </div>
              {hasActiveCard && <p className="text-xs text-slate-500">Muốn cấp lại thẻ, hãy khóa thẻ đang hoạt động trước.</p>}
              {!visibleProfile.The.length && <p className="text-sm text-slate-400">Hội viên chưa có thẻ.</p>}
              <div className="space-y-3">{visibleProfile.The.map(card => (
                <div key={card.MaThe} className="rounded-xl border border-slate-200 p-3 space-y-2 text-sm">
                  <div className="flex justify-between items-center"><span className="font-semibold">Thẻ #{card.MaThe}</span><span className={`badge ${card.TrangThai === 'DangHoatDong' ? 'bg-emerald-100 text-emerald-700' : 'bg-red-100 text-red-700'}`}>{card.TrangThai === 'DangHoatDong' ? 'Đang hoạt động' : 'Đã khóa'}</span></div>
                  {card.TrangThai === 'DangHoatDong' && <CardQr card={card} />}
                  <div><div className="text-xs text-slate-500 mb-1">Mã dùng để check-in</div><div className="font-mono text-xs break-all bg-slate-50 rounded-lg p-2 select-all">{card.MaQR}</div></div>
                  {card.TrangThai === 'DangHoatDong' ? <button className="btn-danger text-xs" disabled={busy || cardNeedsReload} onClick={() => changeCard('KHOA', card.MaThe)}>Khóa thẻ #{card.MaThe}</button>
                    : <button className="btn-secondary text-xs" disabled={busy || cardNeedsReload || !visibleProfile.DaMuaGoi || hasActiveCard} onClick={() => changeCard('MO_KHOA', card.MaThe)}>Mở khóa thẻ #{card.MaThe}</button>}
                </div>
              ))}</div>
            </>}
          </div>
        </div>
      </>}
    </div>
  )
}
