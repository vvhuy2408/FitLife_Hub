import DateInput from '../../components/DateInput'
import CompactList from '../../components/CompactList'
import React, { useEffect, useState } from 'react'
import RefreshButton from '../../components/RefreshButton'
import { Award, Users, CalendarCheck, Star, Wallet, ChevronDown, ChevronUp } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { useAuthSession } from '../auth-session'
import { USE_MOCK, getHieuSuatPT, getHocVienPT, getHieuSuatPTChiNhanh } from './api'
import { formatDate } from '../../utils/formatDate'

const today = () => new Date().toLocaleDateString('sv-SE', { timeZone: 'Asia/Ho_Chi_Minh' })
const initialFilters = () => ({ nam: today().slice(0, 4), thang: String(Number(today().slice(5, 7))), ngayBaoCao: today() })
const money = value => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Number(value ?? 0))
const score = value => value === null || value === undefined ? 'Chưa có đánh giá' : `${Number(value).toLocaleString('vi-VN', { maximumFractionDigits: 2 })} / 5`

function useOwnerKey() {
  const { currentAccount } = useApp()
  const session = useAuthSession()
  return `${currentAccount?.id ?? ''}:${session?.generation ?? 0}`
}

// Kết quả thuộc đúng bộ lọc/danh tính; bỏ phản hồi đến muộn của lượt trước.
function usePtQuery(load, key) {
  const [result, setResult] = useState({ key: null, loading: true, data: null, error: '' })
  useEffect(() => {
    let active = true
    setResult({ key, loading: true, data: null, error: '' })
    Promise.resolve().then(load).then(response => {
      if (!active) return
      setResult({ key, loading: false, data: response.success ? response.data : null,
        error: response.success ? '' : response.message || 'Không tải được dữ liệu. Hãy thử lại.' })
    }).catch(() => { if (active) setResult({ key, loading: false, data: null, error: 'Không tải được dữ liệu. Hãy thử lại.' }) })
    return () => { active = false }
  }, [key])
  return result.key === key ? result : { loading: true, data: null, error: '' }
}

function Feedback({ loading, error }) {
  return <>
    {USE_MOCK && <p className="text-sm text-amber-800">Dữ liệu minh họa; chưa phản ánh tài khoản hoặc tháng đang chọn.</p>}
    {loading && <p role="status" className="text-sm text-slate-500">Đang tải dữ liệu…</p>}
    {error && <p role="alert" className="text-sm text-red-700">{error}</p>}
  </>
}

function PerformanceFilters({ filters, setFilters, prefix, onReload, loading }) {
  return <div className="flex flex-wrap items-end gap-3 rounded-xl border border-slate-200 bg-slate-50 p-4">
    <label className="flex-1 min-w-28"><span className="label">Tháng</span><select aria-label="Tháng báo cáo" data-testid={`${prefix}-month`} className="input-field" value={filters.thang}
      onChange={event => setFilters(previous => ({ ...previous, thang: event.target.value }))}>
      {Array.from({ length: 12 }, (_, index) => index + 1).map(month => <option key={month} value={month}>Tháng {month}</option>)}
    </select></label>
    <label className="flex-1 min-w-28"><span className="label">Năm</span><input aria-label="Năm báo cáo" data-testid={`${prefix}-year`} type="number" min="1" max="9999" className="input-field" value={filters.nam}
      onChange={event => setFilters(previous => ({ ...previous, nam: event.target.value }))} /></label>
    <label className="flex-[1.7] min-w-44"><span className="label">Ngày chốt đánh giá</span><DateInput aria-label="Ngày chốt đánh giá 90 ngày" data-testid={`${prefix}-date`}  min="0001-03-31" className="input-field min-w-0" value={filters.ngayBaoCao}
      onChange={event => setFilters(previous => ({ ...previous, ngayBaoCao: event.target.value }))} /></label>
    <RefreshButton data-testid={`${prefix}-apply`} loading={loading} onClick={onReload} />
  </div>
}

function PerformanceCard({ icon: Icon, tone, label, value, children }) {
  return <div className="rounded-xl border border-slate-200 bg-white p-5 flex flex-col shadow-sm">
    <div className="flex items-start justify-between gap-3 mb-3"><p className="text-sm font-medium text-slate-500">{label}</p><span className={`rounded-lg p-2 shrink-0 ${tone}`}><Icon aria-hidden="true" className="w-4 h-4" /></span></div>
    <p className="text-2xl font-bold text-slate-900 tabular-nums break-words">{value}</p>
    <div className="text-xs text-slate-500 mt-3 leading-relaxed">{children}</div>
  </div>
}

export function PtHieuSuatHoaHongTab({ maHLV }) {
  const owner = useOwnerKey()
  const [filters, setFilters] = useState(initialFilters)
  const [reload, setReload] = useState(0)
  const result = usePtQuery(() => getHieuSuatPT(filters), JSON.stringify([owner, maHLV, filters, reload]))
  const info = result.data?.tongHop
  const branches = result.data?.theoChiNhanh ?? []
  return <div className="space-y-4">
    <h3 className="font-bold text-slate-800 flex items-center gap-2"><Award className="w-4 h-4 text-accent" /> Hiệu suất cá nhân và hoa hồng tạm tính</h3>
    <PerformanceFilters filters={filters} setFilters={setFilters} prefix="performance" onReload={() => setReload(value => value + 1)} loading={result.loading} />
    <Feedback loading={result.loading} error={result.error} />
    {!result.loading && !result.error && !info && <p className="text-sm text-slate-500">Chưa có dữ liệu hiệu suất.</p>}
    {info && <div data-testid="performance-summary" className="space-y-4">
      <p className="text-sm text-slate-600"><span className="font-semibold text-slate-800">{info.HoTen}</span> · Tháng {filters.thang}/{filters.nam}</p>
      <div className="grid grid-cols-1 sm:grid-cols-2 2xl:grid-cols-4 gap-4">
        <PerformanceCard icon={CalendarCheck} tone="bg-emerald-50 text-emerald-700" label="Buổi tập hoàn thành" value={`${info.SoBuoiHoanThanhThang} buổi`}>Trong tháng {filters.thang}/{filters.nam}</PerformanceCard>
        <PerformanceCard icon={Star} tone="bg-amber-50 text-amber-700" label="Đánh giá trong tháng" value={score(info.DiemTrungBinhThang)}>{info.SoDanhGiaThang} lượt đánh giá</PerformanceCard>
        <PerformanceCard icon={Award} tone="bg-violet-50 text-violet-700" label="Đánh giá 90 ngày" value={score(info.DiemKPI90Ngay)}>
          <p>{info.SoDanhGia90Ngay} lượt đánh giá</p>
          <p>{info.DauKPI ? `${formatDate(info.DauKPI)} – ` : 'Đến '}{formatDate(info.NgayBaoCao || filters.ngayBaoCao)}</p>
        </PerformanceCard>
        <PerformanceCard icon={Wallet} tone="bg-sky-50 text-sky-700" label="Hoa hồng tạm tính" value={money(info.TongHoaHongThang)}>Trong tháng {filters.thang}/{filters.nam}</PerformanceCard>
      </div>
      {Number(info.SoBuoiThieuHoaHongThang) > 0 && <p role="alert" className="text-sm text-amber-800">Có {info.SoBuoiThieuHoaHongThang} buổi đã hoàn thành nhưng chưa ghi nhận hoa hồng. Cần kiểm tra trước khi chốt tháng.</p>}
      {branches.length > 0 ? <CompactList items={branches} label="Tìm hoa hồng theo chi nhánh" placeholder="Tên chi nhánh...">{visibleRows => (<div className="overflow-x-auto rounded-xl border border-slate-200"><table className="w-full text-sm"><thead className="bg-slate-50 text-xs text-slate-500"><tr className="text-left border-b border-slate-200"><th className="p-3 font-semibold">Chi nhánh</th><th className="p-3 font-semibold text-right">Buổi hoàn thành</th><th className="p-3 font-semibold text-right">Hoa hồng</th><th className="p-3 font-semibold text-right">Buổi chưa ghi nhận hoa hồng</th></tr></thead>
        <tbody className="divide-y divide-slate-100">{visibleRows.map(branch => <tr key={branch.MaCN} className="hover:bg-slate-50/70"><td className="p-3 font-medium">{branch.TenCN}</td><td className="p-3 text-right tabular-nums">{branch.SoBuoiHoanThanh}</td><td className="p-3 text-right tabular-nums whitespace-nowrap">{money(branch.TongHoaHong)}</td><td className="p-3 text-right tabular-nums">{branch.SoBuoiThieuHoaHong}</td></tr>)}</tbody></table></div>)}</CompactList>
        : <p className="text-sm text-slate-500">Chưa có buổi hoàn thành tại chi nhánh trong tháng này.</p>}
    </div>}
  </div>
}

export function PtHocVienPhuTrachTab({ maHLV }) {
  const owner = useOwnerKey()
  const [ngayXem, setNgayXem] = useState(today)
  const [reload, setReload] = useState(0)
  const [expandedStudent, setExpandedStudent] = useState(null)
  const result = usePtQuery(() => getHocVienPT(ngayXem), JSON.stringify([owner, maHLV, ngayXem, reload]))
  const students = result.data ?? []
  useEffect(() => { setExpandedStudent(null) }, [owner, maHLV, ngayXem])
  return <div className="space-y-4">
    <h3 className="font-bold text-slate-800 flex items-center gap-2"><Users className="w-4 h-4 text-accent" /> Học viên đang phụ trách</h3>
    <div className="flex flex-wrap items-end gap-3 rounded-xl border border-slate-200 bg-slate-50 p-4"><label><span className="label">Ngày xem</span><DateInput data-testid="students-date" aria-label="Ngày xem học viên"  className="input-field" value={ngayXem} onChange={event => setNgayXem(event.target.value)} /></label>
      <RefreshButton data-testid="students-apply" loading={result.loading} onClick={() => setReload(value => value + 1)} /></div>
    <Feedback loading={result.loading} error={result.error} />
    {!result.loading && !result.error && !students.length && <p className="text-sm text-slate-500">Chưa có học viên với đăng ký PT còn khả dụng tại ngày đã chọn.</p>}
    {students.length > 0 && <CompactList items={students} label="Tìm học viên phụ trách" placeholder="Tên học viên hoặc gói PT...">{visibleRows => (<div className="overflow-x-auto rounded-xl border border-slate-200"><table className="w-full min-w-[32rem] table-fixed text-sm">
      <thead className="bg-slate-50 text-xs text-slate-500"><tr className="text-left border-b border-slate-200"><th className="w-[38%] px-4 py-3 font-semibold">Học viên / gói PT</th><th className="w-[37%] px-3 py-3 font-semibold text-center">Số buổi</th><th className="w-1/4 px-3 py-3 font-semibold">Buổi gần nhất</th></tr></thead>
      <tbody className="divide-y divide-slate-100">{visibleRows.map(student => <React.Fragment key={student.MaDK}>
        <tr data-testid={`student-${student.MaDK}`} className="align-top hover:bg-slate-50/70">
          <td className="px-4 py-4"><p className="font-semibold text-slate-800 break-words">{student.HoTenHoiVien}</p><p className="text-xs text-slate-500 mt-1 leading-relaxed">{student.TenGoi}</p></td>
          <td className="px-3 py-4"><div className="grid grid-cols-2 gap-0 divide-x divide-slate-200 text-center tabular-nums">
            <div className="py-1"><p className="text-[10px] text-slate-500 whitespace-nowrap mb-1">Đã đặt</p><p className="font-semibold">{student.SoLichDaDat}</p></div>
            <div className="rounded-lg bg-emerald-50 py-1"><p className="text-[10px] text-emerald-700 whitespace-nowrap mb-1">Còn lại</p><p className="font-bold text-emerald-700">{student.SoBuoiConLai}</p></div>
          </div></td>
          <td className="px-3 py-4"><p className={student.NgayTapGanNhat ? 'whitespace-nowrap tabular-nums text-slate-700' : 'text-xs text-slate-400'}>{formatDate(student.NgayTapGanNhat, 'Chưa có buổi tập')}</p>
            <button type="button" data-testid={`student-expand-${student.MaDK}`} aria-expanded={expandedStudent === student.MaDK} aria-controls={`student-details-${student.MaDK}`} aria-label={`${expandedStudent === student.MaDK ? 'Thu gọn' : 'Xem'} chi tiết học viên ${student.HoTenHoiVien}`}
              className="inline-flex items-center gap-1 text-xs font-semibold text-accent mt-2" onClick={() => setExpandedStudent(previous => previous === student.MaDK ? null : student.MaDK)}>{expandedStudent === student.MaDK ? 'Thu gọn' : 'Chi tiết'}{expandedStudent === student.MaDK ? <ChevronUp aria-hidden="true" className="w-3 h-3" /> : <ChevronDown aria-hidden="true" className="w-3 h-3" />}</button>
          </td>
        </tr>
        {expandedStudent === student.MaDK && <tr id={`student-details-${student.MaDK}`} data-testid={`student-details-${student.MaDK}`}><td colSpan={3} className="p-4 bg-slate-50/80">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4 text-sm"><div><p className="text-xs font-semibold text-slate-500 mb-1">Nội dung buổi gần nhất</p><p className="text-slate-700 whitespace-pre-wrap leading-relaxed">{student.NoiDungTapGanNhat || '—'}</p></div><div><p className="text-xs font-semibold text-slate-500 mb-1">Tiến độ gần nhất</p><p className="text-slate-700 whitespace-pre-wrap leading-relaxed">{student.GhiChuTienDoGanNhat || '—'}</p></div></div>
        </td></tr>}
      </React.Fragment>)}</tbody></table></div>)}</CompactList>}
  </div>
}

export function QuanLyHieuSuatHlvTab({ branches = [] }) {
  const { currentAccount } = useApp()
  const owner = useOwnerKey()
  const isManager = currentAccount?.role === 'QuanLy'
  const [selectedBranch, setSelectedBranch] = useState('1')
  const [filters, setFilters] = useState(initialFilters)
  const [reload, setReload] = useState(0)
  useEffect(() => { setSelectedBranch('1') }, [owner])
  const maCN = isManager ? currentAccount.MaCN : selectedBranch
  const result = usePtQuery(() => getHieuSuatPTChiNhanh({ ...filters, maCN }), JSON.stringify([owner, maCN, filters, reload]))
  const rows = result.data ?? []
  return <div className="card p-5 space-y-4">
    <h3 className="font-bold text-slate-800 flex items-center gap-2"><Award className="w-4 h-4 text-accent" /> Hiệu suất làm việc của huấn luyện viên</h3>
    <label className="block"><span className="label">Chi nhánh</span><select data-testid="manager-performance-branch" aria-label="Chi nhánh hiệu suất PT" className="input-field w-52" value={maCN || ''} disabled={isManager} onChange={event => setSelectedBranch(event.target.value)}>
      {Array.from({ length: 12 }, (_, index) => index + 1).map(branch => <option key={branch} value={branch}>{branches.find(row => Number(row.MaCN) === branch)?.TenCN || (Number(currentAccount.MaCN) === branch ? currentAccount.TenCN : '') || `Chi nhánh ${branch}`}</option>)}
    </select></label>
    <PerformanceFilters filters={filters} setFilters={setFilters} prefix="manager-performance" onReload={() => setReload(value => value + 1)} loading={result.loading} />
    <Feedback loading={result.loading} error={result.error} />
    {!result.loading && !result.error && !rows.length && <p className="text-sm text-slate-500">Chưa có huấn luyện viên trong phạm vi báo cáo.</p>}
    {rows.length > 0 && <CompactList items={rows} label="Tìm hiệu suất huấn luyện viên" placeholder="Tên huấn luyện viên...">{visibleRows => (<div className="overflow-x-auto"><table data-testid="manager-performance-table" className="w-full text-sm"><thead><tr className="text-left border-b"><th>Huấn luyện viên</th><th>Buổi trong tháng</th><th>Đánh giá tháng</th><th>Đánh giá 90 ngày<span className="block text-xs font-normal text-slate-500 mt-1">Tính đến {formatDate(rows[0]?.NgayBaoCao || filters.ngayBaoCao)}</span></th><th>Hoa hồng tháng</th><th title="Buổi đã hoàn thành nhưng chưa có khoản hoa hồng tương ứng">Buổi chưa ghi nhận hoa hồng</th></tr></thead>
      <tbody>{visibleRows.map(row => <tr key={row.MaHLV} className="border-b"><td className="py-3 font-semibold">{row.HoTen}</td><td>{row.SoBuoiHoanThanhThang}</td>
        <td>{score(row.DiemTrungBinhThang)}<span className="block text-xs text-slate-500">{row.SoDanhGiaThang} lượt đánh giá</span></td><td>{score(row.DiemKPI90Ngay)}<span className="block text-xs text-slate-500">{row.SoDanhGia90Ngay} lượt đánh giá</span></td><td>{money(row.TongHoaHongThang)}</td><td className="tabular-nums">{row.SoBuoiThieuHoaHongThang} buổi</td></tr>)}</tbody></table></div>)}</CompactList>}
    {rows.length > 0 && <p className="text-xs text-slate-500">Buổi chưa ghi nhận hoa hồng là buổi đã hoàn thành nhưng chưa có khoản hoa hồng tương ứng.</p>}
  </div>
}
