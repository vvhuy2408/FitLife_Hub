import React, { useState } from 'react'
import { Award, Users, Star, DollarSign } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { MOCK_PT_HIEU_SUAT, MOCK_PT_HOC_VIEN } from '../../mock'

function formatVND(n) {
  return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n || 0)
}

/** CN09 — PT xem hiệu suất cá nhân và hoa hồng tạm tính theo tháng */
export function PtHieuSuatHoaHongTab({ maHLV }) {
  const [thang, setThang] = useState(11)
  const [nam, setNam] = useState(2026)
  const info = MOCK_PT_HIEU_SUAT.find(p => p.MaHLV === maHLV) || MOCK_PT_HIEU_SUAT[0]

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
          <Award className="w-4 h-4 text-accent" /> CN09: Hiệu suất cá nhân & Hoa hồng tạm tính ({info.HoTen})
        </h3>
        <div className="flex gap-2">
          <select className="input-field w-28" value={thang} onChange={e => setThang(Number(e.target.value))}>
            {Array.from({ length: 12 }, (_, i) => i + 1).map(m => <option key={m} value={m}>Tháng {m}</option>)}
          </select>
          <input type="number" className="input-field w-24" value={nam} onChange={e => setNam(Number(e.target.value))} />
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="p-4 rounded-xl bg-emerald-50 border border-emerald-200">
          <div className="text-xs font-semibold text-emerald-700">Buổi dạy hoàn thành (T{thang}/{nam})</div>
          <div className="text-2xl font-black text-emerald-900 mt-1">{info.SoBuoiHoanThanh} buổi</div>
        </div>
        <div className="p-4 rounded-xl bg-amber-50 border border-amber-200">
          <div className="text-xs font-semibold text-amber-700 flex items-center gap-1"><Star className="w-3.5 h-3.5" /> Điểm đánh giá trung bình</div>
          <div className="text-2xl font-black text-amber-900 mt-1">{info.DiemDanhGiaTB} / 5.0 <span className="text-xs font-normal">({info.SoLuotDanhGia} lượt)</span></div>
        </div>
        <div className="p-4 rounded-xl bg-blue-50 border border-blue-200">
          <div className="text-xs font-semibold text-blue-700 flex items-center gap-1"><DollarSign className="w-3.5 h-3.5" /> Hoa hồng tạm tính</div>
          <div className="text-2xl font-black text-blue-900 mt-1">{formatVND(info.HoaHongTamTinh)}</div>
        </div>
      </div>
      <p className="text-xs text-slate-500">
        Lưu ý (BR-CN09-03/04): Số liệu tính tạm theo chính sách hiệu lực tại chi nhánh công tác của từng buổi tập hoàn thành; chưa phải bảng chốt lương cuối tháng.
      </p>
    </div>
  )
}

/** CN10 — PT xem danh sách học viên đang phụ trách và số buổi còn lại */
export function PtHocVienPhuTrachTab() {
  return (
    <div className="space-y-3">
      <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
        <Users className="w-4 h-4 text-accent" /> CN10: Học viên đang phụ trách (gói PT còn hiệu lực)
      </h3>
      <table className="w-full text-sm">
        <thead><tr className="text-xs text-slate-500 border-b">
          <th className="text-left pb-2">MaHV</th>
          <th className="text-left pb-2">Học viên</th>
          <th className="text-left pb-2">SĐT</th>
          <th className="text-left pb-2">Gói PT</th>
          <th className="text-right pb-2">Buổi còn / Tổng</th>
          <th className="text-left pb-2 pl-4">Hết hạn</th>
          <th className="text-left pb-2">Buổi gần nhất</th>
        </tr></thead>
        <tbody>
          {MOCK_PT_HOC_VIEN.map(hv => (
            <tr key={hv.MaHV} className="border-b border-slate-50 hover:bg-slate-50">
              <td className="py-2 font-mono text-xs">{hv.MaHV}</td>
              <td className="py-2 font-semibold text-slate-800">{hv.HoTen}</td>
              <td className="py-2 text-xs text-slate-500">{hv.SDT}</td>
              <td className="py-2 text-xs">{hv.TenGoi}</td>
              <td className="py-2 text-right font-bold text-accent">{hv.SoBuoiConLai} / {hv.SoBuoiTong}</td>
              <td className="py-2 text-xs pl-4">{hv.NgayHetHan}</td>
              <td className="py-2 text-xs text-slate-500">{hv.BuoiGanNhat}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

/** CN08 — Quản lý chi nhánh xem hiệu suất làm việc của HLV */
export function QuanLyHieuSuatHlvTab() {
  const { currentAccount } = useApp()
  const isQuanLy = currentAccount?.role === 'QuanLy'
  const [maCN, setMaCN] = useState(isQuanLy ? currentAccount.MaCN : '')
  const rows = MOCK_PT_HIEU_SUAT.filter(r => !maCN || r.MaCN === Number(maCN))

  return (
    <div className="card p-5 space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
          <Award className="w-4 h-4 text-accent" /> CN08: Quản lý xem hiệu suất làm việc của HLV
        </h3>
        <select className="input-field w-44" value={isQuanLy ? currentAccount.MaCN : maCN} disabled={isQuanLy}
          onChange={e => setMaCN(e.target.value)}>
          <option value="">Tất cả chi nhánh</option>
          {Array.from({ length: 12 }, (_, i) => i + 1).map(n => <option key={n} value={n}>Chi nhánh {n}</option>)}
        </select>
      </div>
      <table className="w-full text-sm">
        <thead><tr className="text-xs text-slate-500 border-b">
          <th className="text-left pb-2">MaHLV</th>
          <th className="text-left pb-2">Họ tên HLV</th>
          <th className="text-left pb-2">Chi nhánh</th>
          <th className="text-right pb-2">Buổi hoàn thành</th>
          <th className="text-right pb-2">Điểm đánh giá TB</th>
          <th className="text-right pb-2">Số lượt đánh giá</th>
        </tr></thead>
        <tbody>
          {rows.map(r => (
            <tr key={r.MaHLV} className="border-b border-slate-50 hover:bg-slate-50">
              <td className="py-2 font-mono text-xs">{r.MaHLV}</td>
              <td className="py-2 font-semibold">{r.HoTen}</td>
              <td className="py-2 text-xs text-slate-500">{r.TenCN}</td>
              <td className="py-2 text-right font-bold">{r.SoBuoiHoanThanh}</td>
              <td className="py-2 text-right"><span className="badge bg-amber-100 text-amber-800">{r.DiemDanhGiaTB} ★</span></td>
              <td className="py-2 text-right text-xs text-slate-500">{r.SoLuotDanhGia}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}
