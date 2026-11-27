import React, { useState, useEffect } from 'react'
import { Search, ShoppingCart, Tag, CreditCard, CheckCircle, User, ChevronDown } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { timHoiVien, danhSachGoiBan, voucherDungDuoc, lapHoaDon, danhSachGiaHan } from './api'
import { MOCK_SAN_PHAM_TON_KHO } from '../../mock'
import { BanLeVaTonKhoTab, NhapDieuChinhKhoTab } from './RetailInventoryTabs'

const BAN_GOI_SUB_TABS = [
  'Bán gói & Vé Spa (KB3, CN02, CN03)',
  'Bán lẻ & Tồn kho (CN11)',
  'Nhập & Điều chỉnh kho (CN17)',
]

const LOAI_GOI_FILTER = ['Tất cả', 'TronGoi', 'PT', 'Spa', 'VeSpaLe']
const LOAI_GOI_LABEL = { TronGoi: 'Trọn Gói', PT: 'PT', Spa: 'Spa', VeSpaLe: 'Vé Spa Lẻ' }
const PT_METHODS = ['TienMat', 'The', 'VNPay']
const PT_METHOD_LABEL = { TienMat: 'Tiền mặt', The: 'Thẻ / ATM', VNPay: 'VNPay' }
const TRANSACTION_TABS = ['MuaMoi', 'GiaHan', 'VeSpaLe']
const TRANSACTION_LABEL = { MuaMoi: 'Mua mới', GiaHan: 'Gia hạn', VeSpaLe: 'Vé Spa lẻ' }

function formatVND(n) {
  return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n || 0)
}

export default function BanGoiPage() {
  const { addToast, setApiLatency } = useApp()
  const [searchQ, setSearchQ] = useState('')
  const [hoiVien, setHoiVien] = useState(null)
  const [loading, setLoading] = useState(false)

  const [kenh, setKenh] = useState('TaiQuay')
  const [tab, setTab] = useState('MuaMoi')
  const [loaiFilter, setLoaiFilter] = useState('Tất cả')

  const [dsGoi, setDsGoi] = useState([])
  const [dsGiaHan, setDsGiaHan] = useState([])
  const [goiChon, setGoiChon] = useState([])  // [{...goi, SoLuong}]
  const [maDKGiaHan, setMaDKGiaHan] = useState(null)

  const [vouchers, setVouchers] = useState([])
  const [vouChon, setVouChon] = useState(null)
  const [ptTT, setPtTT] = useState('TienMat')

  const [hoaDon, setHoaDon] = useState(null)
  const [paying, setPaying] = useState(false)
  const [mainTab, setMainTab] = useState(0)
  const [tonKho, setTonKho] = useState(MOCK_SAN_PHAM_TON_KHO)

  // Load danh sách gói
  useEffect(() => {
    const t0 = Date.now()
    danhSachGoiBan().then(r => {
      setDsGoi(r.data || [])
      setApiLatency(Date.now() - t0)
    })
  }, [])

  async function handleSearch() {
    if (!searchQ.trim()) return
    setLoading(true)
    const t0 = Date.now()
    const r = await timHoiVien(searchQ)
    setApiLatency(Date.now() - t0)
    setLoading(false)
    if (r.success) {
      setHoiVien(r.data)
      setHoaDon(null)
      setGoiChon([])
      // Load voucher và gói gia hạn
      const [v, gh] = await Promise.all([
        voucherDungDuoc(r.data.MaHV, 0),
        danhSachGiaHan(r.data.MaHV),
      ])
      setVouchers(v.data || [])
      setDsGiaHan(gh.data || [])
    } else {
      addToast({ type: 'error', title: 'Không tìm thấy', message: 'Không có hội viên khớp với thông tin tìm kiếm.', code: 'HV-404' })
    }
  }

  function toggleGoiChon(goi) {
    setGoiChon(prev => {
      const ex = prev.find(g => g.MaGoi === goi.MaGoi)
      if (ex) return prev.filter(g => g.MaGoi !== goi.MaGoi)
      return [...prev, { ...goi, SoLuong: 1 }]
    })
  }

  function changeSoLuong(maGoi, delta) {
    setGoiChon(prev => prev.map(g => g.MaGoi === maGoi
      ? { ...g, SoLuong: Math.max(1, g.SoLuong + delta) }
      : g))
  }

  const tongTien = goiChon.reduce((s, g) => s + g.GiaTien * g.SoLuong, 0)
  const giamGia = vouChon ? vouChon.GiaTriGiam : 0
  const thanhTien = Math.max(0, tongTien - giamGia)

  async function handleThanhToan() {
    if (!hoiVien || goiChon.length === 0) {
      addToast({ type: 'warning', title: 'Chưa đủ thông tin', message: 'Vui lòng chọn hội viên và ít nhất một gói dịch vụ.' })
      return
    }
    setPaying(true)
    const t0 = Date.now()
    const r = await lapHoaDon({
      MaHV: hoiVien.MaHV, MaCN: hoiVien.MaCN, MaNV: 49,
      KenhBan: kenh, PhuongThucTT: ptTT,
      goiChon, MaDoi: vouChon?.MaDoi || null,
      tongTien, giamGia, thanhTien,
    })
    setApiLatency(Date.now() - t0)
    setPaying(false)
    if (r.success) {
      setHoaDon(r.data)
      setGoiChon([])
      setVouChon(null)
      addToast({ type: 'success', title: 'Thanh toán thành công', message: `Hóa đơn #${r.data.MaHD} đã được tạo. +${r.data.DiemCong} điểm tích lũy.` })
    } else {
      addToast({ type: 'error', title: 'Lỗi thanh toán', message: r.message || 'Có lỗi xảy ra.', code: r.code })
    }
  }

  const goiHienThi = dsGoi.filter(g => {
    if (tab === 'VeSpaLe') return g.LoaiGoi === 'VeSpaLe'
    if (tab === 'GiaHan') return true
    if (loaiFilter === 'Tất cả') return g.LoaiGoi !== 'VeSpaLe'
    return g.LoaiGoi === loaiFilter
  })

  return (
    <div className="flex flex-col gap-4 h-full">
      <div className="flex flex-wrap gap-1 bg-white p-1 rounded-xl shadow-sm border border-slate-200 shrink-0">
        {BAN_GOI_SUB_TABS.map((t, i) => (
          <button key={i} onClick={() => setMainTab(i)}
            className={`tab-btn flex-1 text-xs py-2 px-3 ${mainTab === i ? 'active shadow-sm' : ''}`}>
            {t}
          </button>
        ))}
      </div>

      {mainTab === 1 && <BanLeVaTonKhoTab tonKho={tonKho} setTonKho={setTonKho} />}
      {mainTab === 2 && <NhapDieuChinhKhoTab tonKho={tonKho} setTonKho={setTonKho} />}

      {mainTab === 0 && (
        <div className="flex gap-6 flex-1 min-h-0">
      {/* ── Cột trái ── */}
      <div className="flex-[65] flex flex-col gap-4 min-w-0 overflow-y-auto">

        {/* 1. Tìm hội viên */}
        <div className="card p-5">
          <h2 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <User className="w-4 h-4 text-accent" /> Tìm hội viên
          </h2>
          <div className="flex gap-2">
            <input
              className="input-field flex-1"
              placeholder="Nhập SĐT, CCCD hoặc họ tên hội viên..."
              value={searchQ}
              onChange={e => setSearchQ(e.target.value)}
              onKeyDown={e => e.key === 'Enter' && handleSearch()}
            />
            <button className="btn-primary flex items-center gap-2 px-5" onClick={handleSearch} disabled={loading}>
              <Search className="w-4 h-4" />
              {loading ? 'Tìm...' : 'Tìm'}
            </button>
          </div>

          {hoiVien && (
            <div className="mt-3 p-4 rounded-xl bg-accent-light border border-accent/30">
              <div className="flex items-start justify-between">
                <div>
                  <div className="font-bold text-slate-800 text-base">{hoiVien.HoTen}</div>
                  <div className="text-sm text-slate-600">SĐT: {hoiVien.SDT} · Chi nhánh: {hoiVien.TenCN}</div>
                  <div className="flex gap-2 mt-2 flex-wrap">
                    <span className="badge bg-yellow-100 text-yellow-700">Hạng {hoiVien.Hang}</span>
                    <span className="badge bg-blue-100 text-blue-700">{hoiVien.Diem} điểm</span>
                    <span className={`badge ${hoiVien.TrangThaiThe === 'DangHoatDong' ? 'bg-emerald-100 text-emerald-700' : 'bg-red-100 text-red-700'}`}>
                      {hoiVien.TrangThaiThe === 'DangHoatDong' ? 'Đang hoạt động' : 'Không có thẻ'}
                    </span>
                  </div>
                </div>
                <div className="text-xs text-slate-400 font-mono">MaHV: {hoiVien.MaHV}</div>
              </div>
            </div>
          )}
        </div>

        {/* 2. Kênh & Loại giao dịch */}
        <div className="card p-5">
          <div className="flex flex-wrap gap-4 items-center mb-4">
            <div>
              <label className="label">Kênh bán</label>
              <div className="flex rounded-lg border border-slate-300 overflow-hidden text-sm">
                {['TaiQuay','Online'].map(k => (
                  <button key={k}
                    onClick={() => { setKenh(k); if (k === 'Online') { setTab('GiaHan'); setPtTT('The') } }}
                    className={`px-4 py-2 font-medium transition-colors ${kenh === k ? 'bg-accent text-white' : 'bg-white text-slate-600 hover:bg-slate-50'}`}
                  >
                    {k === 'TaiQuay' ? 'Tại quầy' : 'Hội viên tự gia hạn (Online)'}
                  </button>
                ))}
              </div>
            </div>
            <div>
              <label className="label">Loại giao dịch</label>
              <div className="flex gap-1">
                {TRANSACTION_TABS.map(t => (
                  <button key={t}
                    disabled={kenh === 'Online' && t !== 'GiaHan'}
                    onClick={() => setTab(t)}
                    className={`tab-btn ${tab === t ? 'active' : ''} disabled:opacity-40`}
                  >
                    {TRANSACTION_LABEL[t]}
                  </button>
                ))}
              </div>
            </div>
          </div>

          {/* Chọn gói gia hạn */}
          {tab === 'GiaHan' && dsGiaHan.length > 0 && (
            <div className="mb-4">
              <label className="label">Chọn gói gia hạn</label>
              <div className="flex flex-col gap-2">
                {dsGiaHan.map(dk => (
                  <label key={dk.MaDK}
                    className={`flex items-center gap-3 p-3 rounded-xl border cursor-pointer transition-colors
                      ${maDKGiaHan === dk.MaDK ? 'border-accent bg-accent-light' : 'border-slate-200 hover:border-accent/50'}`}
                  >
                    <input type="radio" name="dkGiaHan" value={dk.MaDK}
                      checked={maDKGiaHan === dk.MaDK}
                      onChange={() => setMaDKGiaHan(dk.MaDK)} className="accent-accent" />
                    <div className="flex-1">
                      <div className="font-semibold text-sm text-slate-800">{dk.TenGoi}</div>
                      <div className="text-xs text-slate-500">
                        HH: {dk.NgayHetHan} · Còn {dk.SoBuoiConLai ?? '—'} buổi
                      </div>
                    </div>
                    <span className="text-xs font-mono text-slate-400">MaDK: {dk.MaDK}</span>
                  </label>
                ))}
              </div>
            </div>
          )}

          {/* Bộ lọc loại gói */}
          {tab === 'MuaMoi' && (
            <div className="flex gap-1 mb-3 flex-wrap">
              {LOAI_GOI_FILTER.map(f => (
                <button key={f} onClick={() => setLoaiFilter(f)}
                  className={`tab-btn text-xs ${loaiFilter === f ? 'active' : ''}`}
                >
                  {f === 'Tất cả' ? 'Tất cả' : LOAI_GOI_LABEL[f] || f}
                </button>
              ))}
            </div>
          )}

          {/* Lưới gói */}
          <div className="grid grid-cols-2 gap-3">
            {goiHienThi.map(goi => {
              const sel = goiChon.find(g => g.MaGoi === goi.MaGoi)
              return (
                <div key={goi.MaGoi}
                  onClick={() => toggleGoiChon(goi)}
                  className={`p-4 rounded-xl border-2 cursor-pointer transition-all
                    ${sel ? 'border-accent bg-accent-light' : 'border-slate-200 hover:border-accent/50 bg-white'}`}
                >
                  <div className="flex justify-between items-start mb-2">
                    <div className="text-sm font-bold text-slate-800 leading-tight">{goi.TenGoi}</div>
                    <span className={`badge text-xs ${
                      goi.LoaiGoi === 'TronGoi' ? 'bg-blue-100 text-blue-700' :
                      goi.LoaiGoi === 'PT' ? 'bg-orange-100 text-orange-700' :
                      'bg-purple-100 text-purple-700'}`}
                    >
                      {LOAI_GOI_LABEL[goi.LoaiGoi] || goi.LoaiGoi}
                    </span>
                  </div>
                  <div className="text-xs text-slate-500 mb-1">
                    {goi.ThoiHanThang ? `${goi.ThoiHanThang} tháng` : ''}
                    {goi.SoBuoiPT ? ` · ${goi.SoBuoiPT} buổi PT` : ''}
                  </div>
                  <div className="text-accent font-bold text-base">{formatVND(goi.GiaTien)}</div>
                  {sel && (
                    <div className="flex items-center gap-2 mt-2" onClick={e => e.stopPropagation()}>
                      <button className="w-7 h-7 rounded-full bg-slate-200 hover:bg-slate-300 font-bold"
                        onClick={() => changeSoLuong(goi.MaGoi, -1)}>−</button>
                      <span className="font-bold text-slate-800 w-5 text-center">{sel.SoLuong}</span>
                      <button className="w-7 h-7 rounded-full bg-accent text-white hover:bg-emerald-600 font-bold"
                        onClick={() => changeSoLuong(goi.MaGoi, 1)}>+</button>
                    </div>
                  )}
                </div>
              )
            })}
          </div>
        </div>
      </div>

      {/* ── Cột phải ── */}
      <div className="flex-[35] flex flex-col gap-4 min-w-0 overflow-y-auto">
        <div className="card p-5 flex flex-col gap-4">
          <h2 className="text-sm font-bold text-slate-700 flex items-center gap-2">
            <ShoppingCart className="w-4 h-4 text-accent" /> Thanh toán & Hóa đơn
          </h2>

          {/* Phiên thông tin */}
          <div className="text-xs text-slate-500 space-y-1">
            <div>Kênh: <span className="font-semibold text-slate-700">{kenh === 'TaiQuay' ? 'Tại quầy' : 'Online'}</span></div>
            <div>Chi nhánh: <span className="font-semibold text-slate-700">MaCN 1 — FitLife Quận 1</span></div>
            <div>Nhân viên: <span className="font-semibold text-slate-700">MaNV 49 — Nguyễn Thị Lan</span></div>
          </div>

          {/* Giỏ hàng */}
          {goiChon.length > 0 && (
            <div className="border border-slate-200 rounded-xl overflow-hidden">
              {goiChon.map(g => (
                <div key={g.MaGoi} className="flex items-center justify-between px-3 py-2.5 border-b border-slate-100 last:border-b-0">
                  <div className="text-sm text-slate-700 flex-1 truncate">{g.TenGoi} × {g.SoLuong}</div>
                  <div className="text-sm font-semibold text-slate-800 ml-2">{formatVND(g.GiaTien * g.SoLuong)}</div>
                </div>
              ))}
            </div>
          )}

          {/* Voucher */}
          <div>
            <label className="label flex items-center gap-1"><Tag className="w-3 h-3" /> Áp dụng Voucher</label>
            <select className="input-field"
              value={vouChon?.MaDoi || ''}
              onChange={e => setVouChon(vouchers.find(v => v.MaDoi === parseInt(e.target.value)) || null)}
            >
              <option value="">— Không dùng voucher —</option>
              {vouchers.map(v => (
                <option key={v.MaDoi} value={v.MaDoi}>
                  {v.TenUuDai} (−{formatVND(v.GiaTriGiam)}, HH: {v.HanSuDung})
                </option>
              ))}
            </select>
          </div>

          {/* PTTT */}
          <div>
            <label className="label flex items-center gap-1"><CreditCard className="w-3 h-3" /> Phương thức thanh toán</label>
            <div className="flex gap-2">
              {PT_METHODS.filter(m => kenh === 'TaiQuay' || m !== 'TienMat').map(m => (
                <button key={m} onClick={() => setPtTT(m)}
                  className={`flex-1 py-2 rounded-lg text-sm font-medium border transition-colors
                    ${ptTT === m ? 'bg-accent text-white border-accent' : 'border-slate-300 text-slate-600 hover:border-accent/50'}`}
                >
                  {PT_METHOD_LABEL[m]}
                </button>
              ))}
            </div>
          </div>

          {/* Tạm tính */}
          <div className="bg-slate-50 rounded-xl p-4 space-y-1.5 text-sm">
            <div className="flex justify-between text-slate-600"><span>Tổng tiền</span><span>{formatVND(tongTien)}</span></div>
            <div className="flex justify-between text-red-500"><span>Giảm giá</span><span>−{formatVND(giamGia)}</span></div>
            <div className="flex justify-between font-bold text-slate-800 text-base border-t border-slate-200 pt-2">
              <span>Khách phải trả</span><span className="text-accent">{formatVND(thanhTien)}</span>
            </div>
          </div>

          <button
            className="btn-primary w-full py-3 text-base"
            onClick={handleThanhToan}
            disabled={paying || !hoiVien || goiChon.length === 0}
          >
            {paying ? 'Đang xử lý...' : 'Thanh toán'}
          </button>
        </div>

        {/* Khung hóa đơn kết quả */}
        {hoaDon && (
          <div className="card p-5 border-accent">
            <div className="flex items-center gap-2 mb-3">
              <CheckCircle className="w-5 h-5 text-accent" />
              <h3 className="font-bold text-slate-800">Hóa đơn #{hoaDon.MaHD}</h3>
              <span className="text-xs text-slate-400 ml-auto">{hoaDon.NgayLapVN}</span>
            </div>
            <table className="w-full text-xs mb-3">
              <thead><tr className="text-slate-500 border-b border-slate-100">
                <th className="text-left pb-1">Hàng hóa</th>
                <th className="text-right pb-1">SL</th>
                <th className="text-right pb-1">Thành tiền</th>
              </tr></thead>
              <tbody>
                {hoaDon.ChiTiet?.map((d, i) => (
                  <tr key={i} className="border-b border-slate-50">
                    <td className="py-1">{d.TenHang}</td>
                    <td className="text-right">{d.SoLuong}</td>
                    <td className="text-right font-semibold">{formatVND(d.ThanhTienDong)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
            <div className="flex justify-between font-bold text-slate-800 mb-2">
              <span>Thành tiền</span><span className="text-accent">{formatVND(hoaDon.ThanhTien)}</span>
            </div>
            <div className="text-xs text-emerald-600 font-semibold">+{hoaDon.DiemCong} điểm tích lũy</div>
          </div>
        )}
      </div>
        </div>
      )}
    </div>
  )
}
