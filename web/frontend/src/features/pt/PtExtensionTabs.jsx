import React, { useEffect, useState } from 'react'
import { Award, Users } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { useHuySession } from '../huy-session'
import { USE_MOCK, getHieuSuatPT, getHocVienPT, getHieuSuatPTChiNhanh } from './api'

const today = () => new Date().toLocaleDateString('sv-SE', { timeZone: 'Asia/Ho_Chi_Minh' })
const initialFilters = () => ({ nam: today().slice(0, 4), thang: String(Number(today().slice(5, 7))), ngayBaoCao: today() })
const money = value => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Number(value ?? 0))
const score = value => value === null || value === undefined ? 'Chưa có đánh giá' : `${Number(value).toLocaleString('vi-VN', { maximumFractionDigits: 2 })} / 5`

function useOwnerKey() {
  const { currentAccount } = useApp()
  const session = useHuySession()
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
  return <div className="flex flex-wrap items-end gap-3">
    <label><span className="label">Tháng</span><select aria-label="Tháng báo cáo" data-testid={`${prefix}-month`} className="input-field w-28" value={filters.thang}
      onChange={event => setFilters(previous => ({ ...previous, thang: event.target.value }))}>
      {Array.from({ length: 12 }, (_, index) => index + 1).map(month => <option key={month} value={month}>Tháng {month}</option>)}
    </select></label>
    <label><span className="label">Năm</span><input aria-label="Năm báo cáo" data-testid={`${prefix}-year`} type="number" min="1" max="9999" className="input-field w-28" value={filters.nam}
      onChange={event => setFilters(previous => ({ ...previous, nam: event.target.value }))} /></label>
    <label><span className="label">Ngày chốt đánh giá 90 ngày</span><input aria-label="Ngày chốt đánh giá 90 ngày" data-testid={`${prefix}-date`} type="date" min="0001-03-31" className="input-field" value={filters.ngayBaoCao}
      onChange={event => setFilters(previous => ({ ...previous, ngayBaoCao: event.target.value }))} /></label>
    <button data-testid={`${prefix}-apply`} className="btn-secondary" disabled={loading} onClick={onReload}>Tải lại</button>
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
      <p className="text-sm text-slate-600">{info.HoTen} · Tháng {filters.thang}/{filters.nam}</p>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div className="p-4 rounded-xl bg-emerald-50 border border-emerald-200">
          <p className="text-sm text-emerald-800">Buổi hoàn thành trong tháng</p><p className="text-2xl font-bold">{info.SoBuoiHoanThanhThang} buổi</p>
          <p className="text-sm mt-2">Đánh giá trong tháng: <strong>{score(info.DiemTrungBinhThang)}</strong> ({info.SoDanhGiaThang} lượt)</p>
        </div>
        <div className="p-4 rounded-xl bg-amber-50 border border-amber-200">
          <p className="text-sm text-amber-900">Đánh giá 90 ngày đến {info.NgayBaoCao || filters.ngayBaoCao}</p>
          <p className="text-xl font-bold">{score(info.DiemKPI90Ngay)}</p><p className="text-sm">{info.SoDanhGia90Ngay} lượt đánh giá{info.DauKPI ? ` · Từ ${info.DauKPI}` : ''}</p>
        </div>
      </div>
      <div className="p-4 rounded-xl bg-blue-50 border border-blue-200"><p className="text-sm text-blue-800">Hoa hồng tạm tính trong tháng</p><p className="text-2xl font-bold">{money(info.TongHoaHongThang)}</p></div>
      {Number(info.SoBuoiThieuHoaHongThang) > 0 && <p role="alert" className="text-sm text-amber-800">Có {info.SoBuoiThieuHoaHongThang} buổi chưa có khoản hoa hồng. Cần đối soát trước khi chốt tháng.</p>}
      <p className="text-sm text-slate-500">Hoa hồng được cộng theo chi nhánh của buổi tập; đây chưa phải bảng chốt lương.</p>
      {branches.length > 0 ? <div className="overflow-x-auto"><table className="w-full text-sm"><thead><tr className="text-left border-b"><th>Chi nhánh</th><th>Buổi hoàn thành</th><th>Hoa hồng</th><th>Buổi thiếu hoa hồng</th></tr></thead>
        <tbody>{branches.map(branch => <tr key={branch.MaCN} className="border-b"><td className="py-2">{branch.TenCN}</td><td>{branch.SoBuoiHoanThanh}</td><td>{money(branch.TongHoaHong)}</td><td>{branch.SoBuoiThieuHoaHong}</td></tr>)}</tbody></table></div>
        : <p className="text-sm text-slate-500">Chưa có buổi hoàn thành tại chi nhánh trong tháng này.</p>}
    </div>}
  </div>
}

export function PtHocVienPhuTrachTab({ maHLV }) {
  const owner = useOwnerKey()
  const [ngayXem, setNgayXem] = useState(today)
  const [reload, setReload] = useState(0)
  const result = usePtQuery(() => getHocVienPT(ngayXem), JSON.stringify([owner, maHLV, ngayXem, reload]))
  const students = result.data ?? []
  return <div className="space-y-4">
    <h3 className="font-bold text-slate-800 flex items-center gap-2"><Users className="w-4 h-4 text-accent" /> Học viên đang phụ trách</h3>
    <div className="flex flex-wrap items-end gap-3"><label><span className="label">Ngày xem</span><input data-testid="students-date" aria-label="Ngày xem học viên" type="date" className="input-field" value={ngayXem} onChange={event => setNgayXem(event.target.value)} /></label>
      <button data-testid="students-apply" className="btn-secondary" disabled={result.loading} onClick={() => setReload(value => value + 1)}>Tải lại</button></div>
    <Feedback loading={result.loading} error={result.error} />
    {!result.loading && !result.error && !students.length && <p className="text-sm text-slate-500">Chưa có học viên với đăng ký PT còn khả dụng tại ngày đã chọn.</p>}
    {students.length > 0 && <div className="overflow-x-auto"><table className="w-full text-sm"><thead><tr className="text-left border-b"><th>Học viên</th><th>Gói / đăng ký</th><th>Buổi còn / tổng</th><th>Đã giữ chỗ</th><th>Khả dụng</th><th>Buổi gần nhất</th><th>Nội dung và tiến độ gần nhất</th></tr></thead>
      <tbody>{students.map(student => <tr data-testid={`student-${student.MaDK}`} key={student.MaDK} className="border-b align-top">
        <td className="py-3 font-semibold">{student.HoTenHoiVien}<span className="block text-xs text-slate-500">Hội viên #{student.MaHV}</span></td><td className="py-3">{student.TenGoi}<span className="block text-xs text-slate-500">Đăng ký #{student.MaDK}</span></td>
        <td className="py-3">{student.SoBuoiConLai} / {student.SoBuoiTong}</td><td className="py-3">{student.SoLichDaDat}</td><td className="py-3 font-bold text-accent">{student.SoBuoiKhaDung}</td>
        <td className="py-3">{student.NgayTapGanNhat || 'Chưa có buổi hoàn thành'}</td><td className="py-3"><p>{student.NoiDungTapGanNhat || 'Chưa ghi nội dung'}</p><p className="text-slate-500">{student.GhiChuTienDoGanNhat || 'Chưa ghi tiến độ'}</p></td>
      </tr>)}</tbody></table></div>}
  </div>
}

export function QuanLyHieuSuatHlvTab() {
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
      {Array.from({ length: 12 }, (_, index) => index + 1).map(branch => <option key={branch} value={branch}>Chi nhánh {branch}</option>)}
    </select></label>
    <PerformanceFilters filters={filters} setFilters={setFilters} prefix="manager-performance" onReload={() => setReload(value => value + 1)} loading={result.loading} />
    <Feedback loading={result.loading} error={result.error} />
    {!result.loading && !result.error && !rows.length && <p className="text-sm text-slate-500">Chưa có huấn luyện viên trong phạm vi báo cáo.</p>}
    {rows.length > 0 && <div className="overflow-x-auto"><table data-testid="manager-performance-table" className="w-full text-sm"><thead><tr className="text-left border-b"><th>Huấn luyện viên</th><th>Buổi trong tháng</th><th>Đánh giá tháng</th><th>Đánh giá 90 ngày</th><th>Hoa hồng tháng</th><th>Buổi thiếu hoa hồng</th></tr></thead>
      <tbody>{rows.map(row => <tr key={row.MaHLV} className="border-b"><td className="py-3 font-semibold">{row.HoTen}<span className="block text-xs text-slate-500">PT #{row.MaHLV}</span></td><td>{row.SoBuoiHoanThanhThang}</td>
        <td>{score(row.DiemTrungBinhThang)}<span className="block text-xs text-slate-500">{row.SoDanhGiaThang} lượt</span></td><td>{score(row.DiemKPI90Ngay)}<span className="block text-xs text-slate-500">{row.SoDanhGia90Ngay} lượt đến {row.NgayBaoCao || filters.ngayBaoCao}</span></td><td>{money(row.TongHoaHongThang)}</td><td>{row.SoBuoiThieuHoaHongThang}</td></tr>)}</tbody></table></div>}
  </div>
}
