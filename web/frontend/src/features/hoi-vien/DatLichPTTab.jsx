import DateInput from '../../components/DateInput'
import CompactList from '../../components/CompactList'
import { displayLabel } from '../../utils/displayLabel'
import React, { useState, useEffect, useRef } from 'react'
import { Calendar, Search } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import { useApp } from '../../context/AppContext'
import { useAuthSession } from '../auth-session'
import { USE_MOCK, getPtSession, getDangKyPT, getLichHenPT, getCaTrong, getHoSoPT, datLichHen, huyLichHen } from './api-pt'
import { formatDate } from '../../utils/formatDate'

const TRANG_THAI_COLOR = {
  DaDat: 'bg-blue-100 text-blue-700',
  DaHuy: 'bg-slate-100 text-slate-500',
  HoanThanh: 'bg-emerald-100 text-emerald-700',
}

const EMPTY_PACKAGES = []
const dateOnly = value => value ? String(value).slice(0, 10) : ''
const searchName = value => String(value ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase().trim()

export default function DatLichPTTab(props) {
  const { currentAccount, commonAuth } = useApp()
  const login = useAuthSession()
  const owner = `${props.maHV}-${currentAccount?.id}-${commonAuth ? login?.generation : ''}`
  return <BookingWorkspace key={owner} {...props} />
}

// Khi nối API, danh tính và đăng ký lấy từ máy chủ; props chỉ phục vụ mock.
function BookingWorkspace({ maHV, dsGoi = EMPTY_PACKAGES }) {
  const { addToast } = useApp()
  const [lichHen, setLichHen] = useState([])
  const [caTrong, setCaTrong] = useState([])
  const [dangKy, setDangKy] = useState([])
  const [session, setSession] = useState(null)
  const [error, setError] = useState('')
  const [refresh, setRefresh] = useState(0)
  const [loading, setLoading] = useState(true)
  const [profiles, setProfiles] = useState([]), [profilesFor, setProfilesFor] = useState('')
  const [profileError, setProfileError] = useState(''), [profileLoading, setProfileLoading] = useState(false)
  const [profileQuery, setProfileQuery] = useState(''), [profilesExpanded, setProfilesExpanded] = useState(false)
  const [slotsFor, setSlotsFor] = useState(''), [slotError, setSlotError] = useState(''), [slotLoading, setSlotLoading] = useState(false)
  const mounted = useRef(false), writing = useRef(false)

  // Form đặt lịch
  const [ngayTap, setNgayTap] = useState(new Date().toLocaleDateString('sv-SE', { timeZone: 'Asia/Ho_Chi_Minh' }))
  const [selCa, setSelCa] = useState(null)
  const [selDK, setSelDK] = useState('')
  const [datingLoading, setDatingLoading] = useState(false)

  const goiPT = USE_MOCK ? dangKy.filter(g => g.TenGoi?.includes('PT')) : dangKy
  const selectedPackage = goiPT.find(g => g.MaDK === Number(selDK))
  const selectionKey = selectedPackage && ngayTap ? `${selectedPackage.MaDK}-${selectedPackage.MaCN}-${ngayTap}` : ''
  const visibleSlots = slotsFor === selectionKey ? caTrong : []
  const visibleProfiles = profilesFor === selectionKey ? profiles : []
  const matchedProfiles = visibleProfiles.filter(profile => searchName(profile.HoTen).includes(searchName(profileQuery)))
  const displayedProfiles = profilesExpanded ? matchedProfiles : matchedProfiles.slice(0, 4)

  useEffect(() => { setProfileQuery(''); setProfilesExpanded(false) }, [selectionKey])

  useEffect(() => {
    mounted.current = true
    return () => { mounted.current = false }
  }, [])

  useEffect(() => {
    let active = true
    setSession(null)
    setDangKy([])
    if (!USE_MOCK) {
      getPtSession().then(r => {
        if (!active) return
        if (r.success && r.data?.role === 'HoiVien') setSession(r.data)
        else { setError(r.message || 'Cần đăng nhập bằng tài khoản hội viên.'); setLoading(false) }
      }).catch(() => { if (active) { setError('Không tải được phiên hội viên.'); setLoading(false) } })
    }
    return () => { active = false }
  }, [maHV])

  useEffect(() => {
    let active = true
    if (!USE_MOCK && !session) return
    setLoading(true); setLichHen([])
    Promise.all([
      USE_MOCK ? Promise.resolve({ success: true, data: dsGoi }) : getDangKyPT(),
      ngayTap ? getLichHenPT(session?.maHV || maHV, ngayTap, ngayTap) : Promise.resolve({ success: true, data: [] }),
    ]).then(([goi, lich]) => {
      if (!active) return
      setDangKy(goi.data || [])
      setLichHen(lich.data || [])
      if (!goi.success || !lich.success) setError(goi.message || lich.message)
    }).catch(() => { if (active) setError('Không tải được gói và lịch PT. Hãy thử tải lại.') })
      .finally(() => { if (active) setLoading(false) })
    return () => { active = false }
  }, [session, maHV, dsGoi, ngayTap, refresh])

  useEffect(() => {
    let active = true
    setCaTrong([])
    setSelCa(null)
    setSlotsFor(''); setSlotError(''); setSlotLoading(false)
    if (selectionKey && (USE_MOCK || session)) {
      setSlotLoading(true)
      getCaTrong(ngayTap, Number(selDK)).then(r => {
        if (!active) return
        setCaTrong(r.success ? r.data || [] : []); setSlotsFor(selectionKey)
        if (!r.success) setSlotError(r.message || 'Không tải được ca trống.')
      }).catch(() => { if (active) setSlotError('Không tải được ca trống.') })
        .finally(() => { if (active) setSlotLoading(false) })
    }
    return () => { active = false }
  }, [ngayTap, selDK, selectionKey, session, refresh])

  useEffect(() => {
    const abort = new AbortController()
    setProfiles([]); setProfilesFor(''); setProfileError(''); setProfileLoading(false)
    if (!selectionKey || (!USE_MOCK && !session)) return () => abort.abort()
    setProfileLoading(true)
    getHoSoPT(selectedPackage.MaCN, ngayTap, { signal: abort.signal }).then(r => {
      if (abort.signal.aborted) return
      setProfilesFor(selectionKey)
      if (!r.success) { setProfileError(r.message || 'Không tải được hồ sơ PT.'); return }
      setProfiles((r.data || []).filter(p => p.MaCN === selectedPackage.MaCN && dateOnly(p.NgayTap) === ngayTap))
    }).catch(() => { if (!abort.signal.aborted) setProfileError('Không tải được hồ sơ PT.') })
      .finally(() => { if (!abort.signal.aborted) setProfileLoading(false) })
    return () => abort.abort()
  }, [selectionKey, selectedPackage?.MaCN, ngayTap, session, refresh])

  async function handleDatLich() {
    if (writing.current || !selectedPackage || !selCa || slotsFor !== selectionKey) {
      addToast({ type: 'warning', message: 'Vui lòng chọn gói PT và ca trống.' })
      return
    }
    setError('')
    writing.current = true
    setDatingLoading(true)
    let r
    try { r = await datLichHen({ maDK: Number(selDK), ngayTap, maHLV: selCa.MaHLV, maCa: selCa.MaCa, maCN: selectedPackage.MaCN }) }
    catch { r = { success: false, message: 'Không xác định được kết quả đặt lịch. Hãy tải lại lịch trước khi thử tiếp.' } }
    finally { writing.current = false; if (mounted.current) setDatingLoading(false) }
    if (!mounted.current) return
    setRefresh(n => n + 1)
    if (r.success) {
      addToast({ type: 'success', title: 'Đặt lịch thành công', message: `Lịch tập ngày ${formatDate(ngayTap)} đã được xác nhận.` })
    } else {
      setError(r.message || 'Không đặt được lịch. Hãy tải lại lịch trước khi thử tiếp.')
      addToast({ type: 'error', title: 'Lỗi đặt lịch', message: r.message || 'Có lỗi xảy ra.', code: r.code })
    }
  }

  async function handleHuyLich(maLichHen) {
    if (writing.current) return
    writing.current = true
    setDatingLoading(true)
    let r
    try { r = await huyLichHen(maLichHen) }
    catch { r = { success: false, message: 'Không xác định được kết quả hủy. Hãy tải lại lịch để kiểm tra.' } }
    finally { writing.current = false; if (mounted.current) setDatingLoading(false) }
    if (!mounted.current) return
    setRefresh(n => n + 1)
    if (r.success) {
      setLichHen(prev => prev.map(l => l.MaLichHen === maLichHen ? { ...l, TrangThai: 'DaHuy' } : l))
      addToast({ type: 'info', message: 'Đã hủy lịch hẹn thành công.' })
    } else {
      setError(r.message)
      addToast({ type: 'error', message: r.message, code: r.code })
    }
  }

  return (
    <section data-testid="pt-booking" className="bg-white p-4 rounded-xl">
      <div className="flex flex-wrap items-center justify-between gap-3 mb-2">
        <h2 className="font-bold text-slate-800">Đặt lịch PT</h2>
        <RefreshButton data-testid="booking-reload" label="Tải lại gói và lịch PT" loading={loading} disabled={datingLoading || (!USE_MOCK && !session)}
          onClick={() => { setError(''); setRefresh(n => n + 1) }} />
      </div>
      {error && <p role="alert" className="text-red-700 text-sm mb-3">{error}</p>}
      {loading && <p role="status" className="text-sm text-slate-500 mb-3">Đang tải gói và lịch PT...</p>}
      <div className="flex flex-col lg:flex-row gap-6">
      <div className="flex-1">
        <h3 className="font-bold text-slate-700 mb-4 flex items-center gap-2">
          <Calendar className="w-4 h-4 text-accent" /> Đặt lịch PT mới
        </h3>
        <div className="space-y-3 mb-5">
          <div>
            <label className="label">Chọn gói PT</label>
            <select data-testid="booking-package" aria-label="Chọn gói PT" disabled={datingLoading || loading} className="input-field" value={selDK} onChange={e => { setSelDK(e.target.value); setSelCa(null); setError('') }}>
              <option value="">— Chọn gói PT —</option>
              {goiPT.map(g => (
                <option key={g.MaDK} value={g.MaDK}>{g.TenGoi} (Có thể đặt: {g.SoBuoiKhaDung ?? Math.max(0, g.SoBuoiConLai - (g.SoLichDaDat ?? g.SoBuoiDaDat ?? 0))} buổi)</option>
              ))}
            </select>
            {!loading && !goiPT.length && <p className="text-sm text-slate-500 mt-2">Bạn chưa có gói PT có thể đặt lịch.</p>}
          </div>
          <div>
            <label className="label">Ngày tập</label>
            <DateInput data-testid="booking-date" aria-label="Ngày tập"  disabled={datingLoading} className="input-field" value={ngayTap}
              onChange={e => { setNgayTap(e.target.value); setSelCa(null); setError('') }} />
          </div>
        </div>
        <div data-testid="booking-profiles" className="mb-5 space-y-2">
          <h4 className="text-xs font-bold text-slate-500 uppercase tracking-wide">Huấn luyện viên</h4>
          {selectedPackage && <p className="text-sm text-slate-600">{selectedPackage.TenCN || `Chi nhánh #${selectedPackage.MaCN}`} · {formatDate(ngayTap)}</p>}
          {!selectionKey && <p className="text-sm text-slate-500">Chọn gói PT và ngày tập để xem hồ sơ huấn luyện viên.</p>}
          {profileLoading && <p role="status" className="text-sm text-slate-500">Đang tải hồ sơ PT...</p>}
          {profileError && <p role="alert" className="text-sm text-red-700">{profileError}</p>}
          {visibleProfiles.length > 0 && <label className="relative block">
            <Search aria-hidden="true" className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400" />
            <input data-testid="profile-search" aria-label="Tìm PT theo tên" type="search" className="input-field pl-9" placeholder="Tìm tên huấn luyện viên..." value={profileQuery}
              onChange={event => { setProfileQuery(event.target.value); setProfilesExpanded(false) }} />
          </label>}
          {selectionKey && profilesFor === selectionKey && !profileLoading && !profileError && !visibleProfiles.length && <p className="text-sm text-slate-500">Không có PT phù hợp tại chi nhánh/ngày đã chọn.</p>}
          {visibleProfiles.length > 0 && !matchedProfiles.length && <p className="text-sm text-slate-500">Không tìm thấy huấn luyện viên theo tên này.</p>}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
            {displayedProfiles.map(profile => <article data-testid={`profile-${profile.MaHLV}`} key={profile.MaHLV} className="rounded-lg border border-slate-200 px-3 py-2">
              <h5 className="font-semibold text-sm text-slate-800">{profile.HoTen}</h5>
              <p className="text-xs text-slate-500 mt-0.5">{profile.HangHLV || 'PT'}{profile.TrangThai && profile.TrangThai !== 'DangLamViec' ? ` · ${displayLabel(profile.TrangThai)}` : ''}</p>
            </article>)}
          </div>
          {matchedProfiles.length > 4 && <button type="button" data-testid="profiles-expand" className="text-xs font-semibold text-accent py-1" onClick={() => setProfilesExpanded(value => !value)}>{profilesExpanded ? 'Thu gọn' : 'Xem thêm'}</button>}
        </div>
        <h4 className="text-xs font-bold text-slate-500 uppercase tracking-wide mb-2">Chọn PT & Ca trống</h4>
        {slotLoading && <p role="status" className="text-sm text-slate-500">Đang tải ca trống...</p>}
        {slotError && <p role="alert" className="text-sm text-red-700">{slotError}</p>}
        {selectionKey && slotsFor === selectionKey && !slotLoading && !slotError && !visibleSlots.length && <p className="text-sm text-slate-500">Không có ca trống. Bạn vẫn có thể xem hồ sơ PT ở trên.</p>}
        <div className="space-y-2">
          {visibleSlots.map((ca, i) => (
            <label key={i}
              className={`flex items-center gap-3 p-3 rounded-xl border cursor-pointer transition-colors
                ${selCa?.MaHLV === ca.MaHLV && selCa?.MaCa === ca.MaCa
                  ? 'border-accent bg-accent-light' : 'border-slate-200 hover:border-accent/40'}`}
            >
              <input data-testid={`booking-slot-${ca.MaHLV}-${ca.MaCa}`} type="radio" name="ca" disabled={datingLoading || slotLoading} checked={selCa?.MaHLV === ca.MaHLV && selCa?.MaCa === ca.MaCa}
                onChange={() => setSelCa(ca)} className="accent-accent" />
              <div>
                <div className="font-semibold text-sm text-slate-800">{ca.HoTen}</div>
                <div className="text-xs text-slate-500">{ca.TenCa} · {ca.GioBatDau} — {ca.GioKetThuc}</div>
              </div>
              {ca.ConTrong && <span className="ml-auto badge bg-emerald-100 text-emerald-700">Còn trống</span>}
            </label>
          ))}
        </div>
        <button data-testid="booking-submit" className="btn-primary w-full mt-4" onClick={handleDatLich} disabled={datingLoading || loading || !selectedPackage || !selCa || slotsFor !== selectionKey}>
          {datingLoading ? 'Đang đặt...' : 'Xác nhận đặt lịch'}
        </button>
      </div>

      <div className="flex-1">
        <h3 className="font-bold text-slate-700 mb-4">Lịch hẹn của tôi</h3>
        {!loading && !lichHen.length && <p className="text-sm text-slate-500">Chưa có lịch hẹn trong ngày đã chọn.</p>}
        <div className="space-y-3">
          <CompactList items={lichHen} label="Tìm lịch PT đã đặt" placeholder="Ngày tập, huấn luyện viên hoặc trạng thái...">{visibleRows => <>{visibleRows.map(l => (
            <div data-testid={`booking-${l.MaLichHen}`} key={l.MaLichHen} className="border border-slate-200 rounded-xl p-4">
              <div className="flex items-start justify-between">
                <div>
                  <div className="font-semibold text-slate-800 text-sm">{formatDate(l.NgayTap)}</div>
                  <div className="text-xs text-slate-500">{l.HoTenHLV || l.TenHLV} · {l.TenCa} ({l.GioBatDau}—{l.GioKetThuc})</div>
                </div>
                <span className={`badge text-xs ${TRANG_THAI_COLOR[l.TrangThai]}`}>{displayLabel(l.TrangThai)}</span>
              </div>
              {l.TrangThai === 'DaDat' && (
                <div className="mt-2 flex items-center gap-2">
                  <button className="btn-danger text-xs py-1 px-3" disabled={datingLoading} onClick={() => handleHuyLich(l.MaLichHen)}>
                    Hủy lịch
                  </button>
                  <span className="text-xs text-slate-400">Quy tắc hủy: trước 2 giờ (56104)</span>
                </div>
              )}
            </div>
          ))}</>}</CompactList>
        </div>
      </div>
      </div>
    </section>
  )
}
