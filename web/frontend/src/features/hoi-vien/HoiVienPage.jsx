import DateInput from '../../components/DateInput'
import CompactList from '../../components/CompactList'
import React, { useState, useEffect, useRef } from 'react'
import { Dumbbell, Activity, Star } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import Modal from '../../components/Modal'
import RefreshButton from '../../components/RefreshButton'
import DatLichPTTab from './DatLichPTTab'
import MucTieuTapLuyenTab from '../pt/MucTieuTapLuyenTab'
import {
  getDangKyGoi,
  getBuoiTap, guiDanhGia, getInBody, USE_MOCK,
} from './api'

import { USE_MOCK as USE_PT_MOCK } from './api-pt'
import { MOCK_DANG_KY } from '../../mock'
import TokenConnection from '../TokenConnection'
import { useAuthSession } from '../auth-session'
import { DiemLoyaltyTab, LoyaltyTomTat, VoucherTab } from './LoyaltyTab'
import HoaDonCuaToiTab from './HoaDonCuaToiTab'
import DatLichSpaTab from './DatLichSpaTab'
import GiaHanGoiTab from './GiaHanGoiTab'
import { formatDate } from '../../utils/formatDate'

const vnDay = value => new Date(value + 7 * 3600000).toISOString().slice(0, 10)
const TABS = [
  'Đặt & Hủy lịch PT',
  'Buổi tập, Đánh giá & InBody',
  'Đặt & Hủy lịch Spa',
  'Gia hạn gói',
  'Điểm Loyalty',
  'Voucher',
  'Hóa đơn của tôi',
  'Mục tiêu tập luyện',
]
const EMPTY_PT_PACKAGES = []
const NHAN_HIEU_LUC = {
  ConHieuLuc: 'Còn hiệu lực',
  ChuaBatDau: 'Chưa bắt đầu',
  HetHan: 'Hết hạn',
  HetBuoi: 'Hết buổi',
  KhongHieuLuc: 'Không còn hiệu lực',
}
const NHAN_HOP_DONG = {
  DangHoatDong: 'Đang hoạt động',
  HetHan: 'Hết hạn',
  DaHuy: 'Đã hủy',
}

export default function HoiVienPage() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const session = useAuthSession()
  const canRead = USE_MOCK || (session?.account.id === currentAccount.id && currentAccount.role === 'HoiVien')
  const maHV = canRead ? currentAccount.MaHV : null
  const dataKey = `${maHV}-${currentAccount.id}-${session?.generation ?? 0}`
  const [range, setRange] = useState({ tuNgay: vnDay(Date.now() - 89 * 86400000), denNgay: vnDay(Date.now()) })
  const [draftRange, setDraftRange] = useState(range)
  const [reload, setReload] = useState(0)
  const [loyaltyReload, setLoyaltyReload] = useState(0)
  const [loadError, setLoadError] = useState('')
  const [loading, setLoading] = useState(false)
  const [loadedFor, setLoadedFor] = useState(null)
  const [ratingLoading, setRatingLoading] = useState(false)
  const ratingBusy = useRef(false)
  const owner = useRef(null)
  owner.current = { maHV, session }

  const [dsGoi, setDsGoi] = useState([])
  const [packageTab, setPackageTab] = useState('active')
  const [activeTab, setActiveTab] = useState(0)
  const serviceRef = useRef(null)
  function openService(index) { setActiveTab(index); serviceRef.current?.scrollIntoView?.({ behavior: 'smooth', block: 'start' }) }
  const [loyaltyOpenRequest, setLoyaltyOpenRequest] = useState(0)
  const [buoiTap, setBuoiTap] = useState([])
  const [inBody, setInBody] = useState([])

  // Modal đánh giá
  const [danhGiaModal, setDanhGiaModal] = useState(null)
  const [soSao, setSoSao] = useState(5)
  const [nhanXet, setNhanXet] = useState('')

  useEffect(() => { setPackageTab('active') }, [dataKey])

  useEffect(() => {
    const controller = new AbortController()
    setDsGoi([]); setBuoiTap([]); setInBody([])
    setDanhGiaModal(null); setLoadedFor(null); setLoadError('')
    if (!canRead || !maHV) return () => controller.abort()
    setLoading(true)
    const t0 = Date.now(), options = { signal: controller.signal }
    Promise.all([
      getDangKyGoi(maHV, options),
      getBuoiTap(maHV, range.tuNgay, range.denNgay, options),
      getInBody(maHV, range.tuNgay, range.denNgay, options),
    ]).then(([goi, bt, ib]) => {
      if (controller.signal.aborted) return
      setDsGoi(goi.data); setBuoiTap(bt.data); setInBody(ib.data)
      setLoadedFor(dataKey); setApiLatency(Date.now() - t0)
    }).catch(e => { if (!controller.signal.aborted) setLoadError(e.message) })
      .finally(() => { if (!controller.signal.aborted) setLoading(false) })
    return () => controller.abort()
  }, [maHV, canRead, session, range, reload, dataKey])

  async function handleGuiDanhGia() {
    if (!danhGiaModal || !canRead || ratingBusy.current) return
    ratingBusy.current = true; setRatingLoading(true)
    const context = owner.current
    try {
      await guiDanhGia(danhGiaModal.MaBuoiTap, { soSao, nhanXet })
      if (owner.current.maHV !== context.maHV || owner.current.session !== context.session) return
      addToast({ type: 'success', message: 'Đã gửi đánh giá thành công.' })
      setDanhGiaModal(null); setReload(n => n + 1)
    } catch (e) {
      if (owner.current.maHV === context.maHV && owner.current.session === context.session) {
        addToast({ type: 'error', message: e.message, code: e.code })
        if (e.code === '58206') { setDanhGiaModal(null); setReload(n => n + 1) }
      }
    } finally { ratingBusy.current = false; setRatingLoading(false) }
  }

  const visible = canRead && loadedFor === dataKey
  const packageGroups = [
    { id: 'active', label: 'Còn hiệu lực', packages: dsGoi.filter(d => d.TinhTrangSuDung === 'ConHieuLuc') },
    { id: 'upcoming', label: 'Sắp bắt đầu', packages: dsGoi.filter(d => d.TinhTrangSuDung === 'ChuaBatDau') },
    { id: 'expired', label: 'Đã hết hiệu lực', packages: dsGoi.filter(d => !['ConHieuLuc', 'ChuaBatDau'].includes(d.TinhTrangSuDung)) },
  ]
  const displayedPackages = packageGroups.find(group => group.id === packageTab).packages

  return (
    <div className="flex flex-col gap-6">
      <TokenConnection />
      <nav aria-label="Dịch vụ hội viên" className="card">        <div className="section-tabs border-b border-slate-100">
          {TABS.map((t, i) => (
            <button type="button" aria-pressed={activeTab === i} key={i} onClick={() => openService(i)}
              className={`tab-btn flex-1 ${activeTab === i ? 'active' : ''}`}>{t}</button>
          ))}
        </div><p className="px-3 pb-2 text-xs text-slate-500 xl:hidden">Cuộn ngang để xem thêm dịch vụ.</p></nav>
      {!canRead && <p className="text-sm text-slate-500">Kết nối bằng tài khoản hội viên để xem lịch sử và gửi đánh giá của mình.</p>}
      {loadError && canRead && <p className="text-sm text-red-600" role="alert">{loadError}</p>}
      <LoyaltyTomTat reload={loyaltyReload} onOpen={() => { setActiveTab(4); setLoyaltyOpenRequest(n => n + 1) }} />
      {visible && <>
      {!dsGoi.length && <p className="text-sm text-slate-500">Chưa có đăng ký gói.</p>}
      {activeTab === 1 && !buoiTap.length && !inBody.length && <p className="text-sm text-slate-500">Không có lịch sử tập luyện trong khoảng ngày đã chọn.</p>}
      {/* Thẻ gói tập */}
      <div>
        <h2 className="text-sm font-bold text-slate-700 mb-3">Gói dịch vụ đang sở hữu</h2>
        <div role="tablist" aria-label="Nhóm gói dịch vụ" className="flex flex-wrap gap-2 mb-4">
          {packageGroups.map(group => <button key={group.id} id={`package-tab-${group.id}`} type="button" role="tab" aria-selected={packageTab === group.id} aria-controls="member-packages" tabIndex={packageTab === group.id ? 0 : -1}
            onKeyDown={event => {
              const index = packageGroups.findIndex(item => item.id === group.id)
              const target = event.key === 'ArrowRight' ? (index + 1) % packageGroups.length : event.key === 'ArrowLeft' ? (index + packageGroups.length - 1) % packageGroups.length : event.key === 'Home' ? 0 : event.key === 'End' ? packageGroups.length - 1 : -1
              if (target >= 0) { event.preventDefault(); setPackageTab(packageGroups[target].id); event.currentTarget.parentElement.querySelectorAll('[role="tab"]')[target]?.focus() }
            }}
            className={`tab-btn ${packageTab === group.id ? 'active' : ''}`} onClick={() => setPackageTab(group.id)}>{group.label} ({group.packages.length})</button>)}
        </div>
        <div id="member-packages" role="tabpanel" aria-labelledby={`package-tab-${packageTab}`}>
        {!displayedPackages.length && <p className="text-sm text-slate-500 py-4">{packageTab === 'active' ? 'Bạn chưa có gói còn hiệu lực.' : packageTab === 'upcoming' ? 'Bạn chưa có gói sắp bắt đầu.' : 'Bạn chưa có gói hết hiệu lực.'}</p>}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {displayedPackages.map(dk => (
            <div key={dk.MaDK} className="card p-4">
              <div className="flex items-start justify-between mb-2">
                <div className="font-bold text-slate-800 text-sm leading-tight">{dk.TenGoi}</div>
                <span className={`badge text-xs ${dk.TinhTrangSuDung === 'ConHieuLuc' ? 'bg-emerald-100 text-emerald-700' : 'bg-slate-100 text-slate-500'}`}>
                  {NHAN_HIEU_LUC[dk.TinhTrangSuDung] ?? 'Chưa xác định hiệu lực'}
                </span>
              </div>
              <div className="text-xs text-slate-500 space-y-1">
                <div>Chi nhánh: <span className="font-medium text-slate-700">{dk.LoaiGoi === 'TronGoi' ? 'Toàn chuỗi' : dk.TenCN}</span></div>
                <div>Trạng thái hợp đồng: <span className="font-medium">{NHAN_HOP_DONG[dk.TrangThai] ?? dk.TrangThai}</span></div>
                <div>Thời hạn: <span className="font-medium">{formatDate(dk.NgayBatDau)} → {formatDate(dk.NgayHetHan, 'Theo số buổi')}</span></div>
                {dk.SoBuoiConLai != null && (
                  <div>Có thể đặt: <span className="text-accent font-bold text-sm">{dk.SoBuoiKhaDung ?? Math.max(0, dk.SoBuoiConLai - (dk.SoBuoiDaDat ?? 0))}</span> buổi</div>
                )}
                {dk.LoaiGoi === 'GoiPT' && dk.TinhTrangSuDung === 'ConHieuLuc' && dk.SoBuoiKhaDung === 0 && (
                  <div className="font-medium text-amber-700">Không còn buổi để đặt</div>
                )}
              </div>
            </div>
          ))}
        </div>
        </div>
      </div>

      </>}

      {/* Tabs */}
      <div ref={serviceRef} className="card overflow-hidden scroll-mt-4" aria-label="Nội dung dịch vụ đang chọn">


        <div className="p-5">
          {/* Giữ tab PT được mount để không mất lựa chọn khi chuyển tab. */}
          <div hidden={activeTab !== 0}>
            {(!USE_PT_MOCK || currentAccount.MaHV)
              ? <DatLichPTTab key={USE_PT_MOCK ? currentAccount.MaHV : `pt-${currentAccount.id}-${session?.generation ?? 0}`} maHV={currentAccount.MaHV} dsGoi={visible ? dsGoi : USE_PT_MOCK ? MOCK_DANG_KY : EMPTY_PT_PACKAGES} />
              : <p className="text-sm text-slate-500">Chọn tài khoản hội viên để đặt lịch PT.</p>}
          </div>

          {/* Buổi tập & InBody */}
          {activeTab === 1 && <div className="mb-5"><h2 className="font-semibold mb-3">Lọc buổi tập và InBody theo ngày</h2>      {canRead && <form className="card p-4 flex flex-wrap items-end gap-3" onSubmit={e => { e.preventDefault(); setRange({ ...draftRange }); setReload(n => n + 1) }}>
        <div><label className="label" htmlFor="member-history-from">Từ ngày</label><DateInput id="member-history-from" aria-label="Lịch sử từ ngày" className="input-field" required value={draftRange.tuNgay} onChange={e => setDraftRange(r => ({ ...r, tuNgay: e.target.value }))} /></div>
        <div><label className="label" htmlFor="member-history-to">Đến ngày</label><DateInput id="member-history-to" aria-label="Lịch sử đến ngày" className="input-field" required value={draftRange.denNgay} onChange={e => setDraftRange(r => ({ ...r, denNgay: e.target.value }))} /></div>
        <RefreshButton type="submit" label="Tải lịch sử" loading={loading} />
      </form>}
</div>}
          {activeTab === 1 && visible && (
            <div className="space-y-6">
              <div>
                <h3 className="font-bold text-slate-700 mb-3 flex items-center gap-2">
                  <Dumbbell className="w-4 h-4 text-accent" /> Buổi tập hoàn thành
                </h3>
                <div className="space-y-3">
                  <CompactList items={buoiTap} label="Tìm buổi tập hoàn thành" placeholder="Tên PT, ngày tập hoặc nội dung...">{visibleRows => <>{visibleRows.map(b => (
                    <div key={b.MaBuoiTap} className="border border-slate-200 rounded-xl p-4">
                      <div className="flex items-start justify-between mb-2">
                        <div>
                          <div className="font-semibold text-sm text-slate-800">{formatDate(b.NgayTap)} · {b.TenHLV}</div>
                          <div className="text-xs text-slate-500 mt-1">Nội dung buổi tập: {b.NoiDungTap}</div>
                        </div>
                        <div className="flex items-center gap-2">
                          {b.DaDanhGia
                            ? <span aria-label={b.SoSao ? `${b.SoSao} trên 5 sao` : 'Chưa có điểm đánh giá'} className="badge bg-amber-50 text-amber-700 text-xs flex items-center gap-1"><Star aria-hidden="true" className="w-3 h-3 fill-current" />{b.SoSao ? `${b.SoSao}/5` : '—'}</span>
                            : (
                              <button onClick={() => { setDanhGiaModal(b); setSoSao(5); setNhanXet('') }}
                                className="flex items-center gap-1 text-xs text-amber-600 hover:text-amber-700 font-semibold">
                                <Star className="w-3 h-3" /> Gửi đánh giá
                              </button>
                            )
                          }
                        </div>
                      </div>
                      {b.DaDanhGia && <div className="border-t border-slate-100 pt-3 mt-3">
                        <p className="text-xs font-semibold text-slate-700 mb-1">Nhận xét của bạn</p>
                        {b.NhanXet?.trim()
                          ? <p className="text-sm text-slate-600 whitespace-pre-wrap">{b.NhanXet}</p>
                          : <p aria-label="Không có nhận xét" className="text-sm text-slate-400">—</p>}
                        {b.NgayDanhGia && <time dateTime={String(b.NgayDanhGia).slice(0, 10)} aria-label={`Ngày gửi ${formatDate(b.NgayDanhGia)}`} className="block text-xs text-slate-400 mt-2">{formatDate(b.NgayDanhGia)}</time>}
                      </div>}
                    </div>
                  ))}</>}</CompactList>
                </div>
              </div>

              <div>
                <h3 className="font-bold text-slate-700 mb-3 flex items-center gap-2">
                  <Activity className="w-4 h-4 text-accent" /> Lịch sử đo InBody
                </h3>
                <CompactList items={inBody} label="Tìm lịch sử InBody" placeholder="Ngày đo hoặc chỉ số...">{visibleRows => (<div className="overflow-x-auto">
                  <table className="w-full text-sm">
                    <thead><tr className="text-xs text-slate-500 border-b border-slate-100">
                      {['Ngày đo','Chiều cao (cm)','Cân nặng (kg)','Mỡ cơ thể (%)','Cơ bắp (kg)','BMI'].map(h => (
                        <th key={h} className="text-left pb-2 font-semibold">{h}</th>
                      ))}
                    </tr></thead>
                    <tbody>
                      {visibleRows.map(ib => (
                        <tr key={ib.MaInBody} className="border-b border-slate-50 hover:bg-slate-50 text-sm">
                          <td className="py-2">{formatDate(ib.NgayDo)}</td>
                          <td>{ib.ChieuCao}</td>
                          <td>{ib.CanNang}</td>
                          <td>{ib.TyLeMoPBF}%</td>
                          <td>{ib.KhoiLuongCoSMM}</td>
                          <td><span className="badge bg-blue-100 text-blue-700">{ib.BMI}</span></td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>)}</CompactList>
              </div>
            </div>
          )}

          {/* Đặt & Hủy lịch Spa (CN06) */}
          {activeTab === 2 && <DatLichSpaTab />}

          {/* Giữ CN03 mount khi đổi tab để không mất trạng thái giao dịch đang xử lý. */}
          <div hidden={activeTab !== 3}><GiaHanGoiTab onRenewed={() => { setReload(n => n + 1); setLoyaltyReload(n => n + 1) }} /></div>

          {/* Điểm Loyalty (CN12) */}
          {activeTab === 4 && <DiemLoyaltyTab reload={loyaltyReload} scrollRequest={loyaltyOpenRequest} />}

          {/* Voucher (CN13) */}
          {activeTab === 5 && <VoucherTab onChanged={() => setLoyaltyReload(n => n + 1)} />}

          {/* Hóa đơn của tôi */}
          {activeTab === 6 && <HoaDonCuaToiTab reload={loyaltyReload} />}

          {/* Mục tiêu tập luyện (CN20) */}
          {activeTab === 7 && <MucTieuTapLuyenTab accountKey={`${currentAccount.id}-${currentAccount.MaHV}-${session?.generation ?? 0}`} />}
        </div>
      </div>

      {/* Modal đánh giá */}
      <Modal open={visible && !!danhGiaModal} onClose={() => setDanhGiaModal(null)} title="Đánh giá buổi tập">
        <div className="space-y-4">
          <div>
            <label className="label">Số sao</label>
            <div className="flex gap-2">
              {[1,2,3,4,5].map(s => (
                <button key={s} onClick={() => setSoSao(s)}>
                  <Star className={`w-8 h-8 transition-colors ${s <= soSao ? 'text-amber-400 fill-amber-400' : 'text-slate-300'}`} />
                </button>
              ))}
            </div>
          </div>
          <div>
            <label className="label">Nhận xét</label>
            <textarea className="input-field" rows={3} maxLength={500} value={nhanXet}
              onChange={e => setNhanXet(e.target.value)} placeholder="Nhập nhận xét về buổi tập..." />
          </div>
          <button className="btn-primary w-full" disabled={ratingLoading} onClick={handleGuiDanhGia}>{ratingLoading ? 'Đang gửi...' : 'Gửi đánh giá'}</button>
        </div>
      </Modal>
    </div>
  )
}
