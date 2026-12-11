import { formatDateTime } from '../../utils/formatDate'
import React, { useState, useEffect, useRef, useMemo } from 'react'
import { Search, ShoppingBag, Package, Tag, CreditCard, CheckCircle, User, FileText, Trash2, AlertTriangle, X } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import TokenConnection from '../TokenConnection'
import { useAuthSession } from '../auth-session'
import { traCuuTonKho, timHoiVien, voucherDungDuoc, lapHoaDonBanLe, xemHoaDon } from './api'
import XacNhanThanhToan from '../thanh-toan/XacNhanThanhToan'

// Màn bán lẻ sản phẩm tại quầy (CN11). Nối API /api/ban-le → sp_TraCuuTonKho, sp_LapHoaDonBanLe.
// Chi nhánh và người lập lấy từ token nhân viên bán hàng, không nhập trên form (BR-BILL02).
// Giao diện chỉ hiện thông tin người bán cần; mã kỹ thuật (MaSP, MaHV, MaDoi...) chỉ dùng khi gọi API.
const PT_METHODS = ['TienMat', 'The', 'VNPay']
const PT_METHOD_LABEL = { TienMat: 'Tiền mặt', The: 'Thẻ / ATM', VNPay: 'VNPay' }
const VOUCHER_ERRORS = ['59011', '59012', '59013', '59014', '59015', '59016', '2601']
const SAP_HET = 5

// Bỏ dấu tiếng Việt để "ca phe" khớp "Cà phê" (giống sp_TraCuuTonKho dùng collation CI_AI).
export function boDau(s) {
  return String(s || '').normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D').toLowerCase().trim()
}

function formatVND(n) {
  return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Number(n) || 0)
}

// 'YYYY-MM-DD' hoặc 'YYYY-MM-DD HH:mm' → 'DD/MM/YYYY' (giữ phần giờ nếu có).
export function ngayVN(s) {
  return formatDateTime(s, '')
}

function stockBadge(ton) {
  if (ton <= 0) return { cls: 'bg-red-100 text-red-700', text: 'Hết hàng' }
  if (ton <= SAP_HET) return { cls: 'bg-amber-100 text-amber-700', text: `Còn ${ton}` }
  return { cls: 'bg-emerald-100 text-emerald-700', text: `Còn ${ton}` }
}

// Lỗi 59107 trả "MaSP 6 cần 5, còn 3": đổi mã sang tên sản phẩm cho người bán đọc.
export function moTaThieuTon(message, tenTheoMa) {
  return String(message || '')
    .replace(/MaSP (\d+)/g, (m, ma) => tenTheoMa[ma] || 'Sản phẩm')
    .replace(/ Hãy giảm số lượng hoặc tải lại tồn kho\.$/, '')
}

export default function BanLePage() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const session = useAuthSession()
  const connected = session?.account.id === currentAccount.id
  const account = session?.account
  const isNV = connected && account?.role === 'NhanVienBanHang'
  const dataKey = `${currentAccount.id}-${session?.generation ?? 0}`

  const [dsSP, setDsSP] = useState([])
  const [dsDanhMuc, setDsDanhMuc] = useState([])
  const [tuKhoaSP, setTuKhoaSP] = useState('')
  const [maDM, setMaDM] = useState(null)
  const [taiSP, setTaiSP] = useState(false)
  const [gio, setGio] = useState([])   // [{ MaSP, TenSP, GiaBan, SoLuong }]

  const [khach, setKhach] = useState('KhachLe')
  const [searchHV, setSearchHV] = useState('')
  const [ketQuaTim, setKetQuaTim] = useState([])
  const [hoiVien, setHoiVien] = useState(null)
  const [vouchers, setVouchers] = useState([])
  const [vouChon, setVouChon] = useState(null)
  const [ptTT, setPtTT] = useState('TienMat')

  const [hoaDon, setHoaDon] = useState(null)
  const [paying, setPaying] = useState(false)
  const [maHDTra, setMaHDTra] = useState('')
  const paid = useRef(false)
  const hvHienTai = useRef(null)
  const [moXacNhan, setMoXacNhan] = useState(false)
  const [thuTien, setThuTien] = useState(null)

  function showError(e, title) {
    addToast({ type: 'error', title, message: e.message, code: e.code })
  }

  // Tải toàn bộ sản phẩm và tồn của chi nhánh (danh mục nhỏ); lọc theo từ khóa làm ngay trên màn hình.
  async function taiSanPham(options) {
    setTaiSP(true)
    const t0 = Date.now()
    try {
      const r = await traCuuTonKho({}, options)
      setApiLatency(Date.now() - t0)
      const ds = r.data || []
      setDsSP(ds)
      const dm = new Map(ds.map(sp => [sp.MaDM, sp.TenDM]))
      setDsDanhMuc([...dm].map(([MaDM, TenDM]) => ({ MaDM, TenDM })))
      return ds
    } finally { setTaiSP(false) }
  }

  // Đổi tài khoản/token: xóa dữ liệu phiên trước rồi tải tồn kho chi nhánh.
  useEffect(() => {
    const controller = new AbortController()
    setDsSP([]); setDsDanhMuc([]); setGio([]); setMaDM(null); setTuKhoaSP('')
    setKhach('KhachLe'); setKetQuaTim([]); setHoiVien(null); setVouchers([]); setVouChon(null)
    setHoaDon(null); setThuTien(null); hvHienTai.current = null
    if (!isNV) return () => controller.abort()
    taiSanPham({ signal: controller.signal })
      .catch(e => { if (!controller.signal.aborted) showError(e, 'Không tải được danh sách sản phẩm') })
    return () => controller.abort()
  }, [dataKey, isNV])

  const tonTheoMa = useMemo(() => Object.fromEntries(dsSP.map(sp => [sp.MaSP, Number(sp.SoLuongTon)])), [dsSP])
  const tenTheoMa = useMemo(() => Object.fromEntries([...dsSP, ...gio].map(sp => [sp.MaSP, sp.TenSP])), [dsSP, gio])
  const tuKhoaLoc = boDau(tuKhoaSP)
  const spHienThi = dsSP.filter(sp => (maDM === null || sp.MaDM === maDM) && (!tuKhoaLoc || boDau(sp.TenSP).includes(tuKhoaLoc)))

  // Không cho số lượng trong giỏ vượt tồn hiện có của chi nhánh.
  function themVaoGio(sp) {
    const ton = Number(sp.SoLuongTon)
    if (ton <= 0) return
    const dangCo = gio.find(g => g.MaSP === sp.MaSP)?.SoLuong || 0
    if (dangCo >= ton) {
      addToast({ type: 'warning', title: 'Đã đủ số lượng tồn', message: `${sp.TenSP} chỉ còn ${ton} sản phẩm.` }); return
    }
    setGio(prev => dangCo
      ? prev.map(g => g.MaSP === sp.MaSP ? { ...g, SoLuong: g.SoLuong + 1 } : g)
      : [...prev, { MaSP: sp.MaSP, TenSP: sp.TenSP, GiaBan: sp.GiaBan, SoLuong: 1 }])
  }
  function doiSoLuong(maSP, delta) {
    const ton = tonTheoMa[maSP] ?? 1000
    setGio(prev => prev.map(g => g.MaSP === maSP ? { ...g, SoLuong: Math.min(ton, 1000, Math.max(1, g.SoLuong + delta)) } : g))
  }
  function boKhoiGio(maSP) { setGio(prev => prev.filter(g => g.MaSP !== maSP)) }

  function chonKhach(loai) {
    setKhach(loai)
    if (loai === 'KhachLe') { hvHienTai.current = null; setHoiVien(null); setKetQuaTim([]); setVouchers([]); setVouChon(null) }
  }

  async function chonHoiVien(hv) {
    hvHienTai.current = hv.MaHV
    setHoiVien(hv); setVouChon(null); setVouchers([])
    try {
      const v = await voucherDungDuoc(hv.MaHV)
      if (hvHienTai.current === hv.MaHV) setVouchers(v.data || [])
    } catch (e) { if (hvHienTai.current === hv.MaHV) showError(e, 'Không tải được voucher') }
  }

  // Bỏ chọn hội viên, giữ danh sách kết quả tìm.
  function boChonHoiVien() {
    hvHienTai.current = null; setHoiVien(null); setVouchers([]); setVouChon(null)
  }

  // Xóa ô tìm: về trạng thái ban đầu.
  function xoaTimHV() {
    setSearchHV(''); setKetQuaTim([]); boChonHoiVien()
  }

  // Bấm một dòng kết quả: chọn hội viên; bấm lại dòng đang chọn: bỏ chọn.
  function bamKetQua(hv) {
    if (hoiVien?.MaHV === hv.MaHV) boChonHoiVien()
    else chonHoiVien(hv)
  }

  async function handleTimHV() {
    const q = searchHV.trim()
    if (q.length === 0) { xoaTimHV(); return }
    if (q.length < 2) { addToast({ type: 'warning', message: 'Nhập số điện thoại hoặc họ tên hội viên.' }); return }
    try {
      const r = await timHoiVien(q)
      const ds = r.data || []
      setKetQuaTim(ds); boChonHoiVien()
      if (!ds.length) addToast({ type: 'warning', title: 'Không tìm thấy hội viên', message: 'Kiểm tra lại số điện thoại hoặc họ tên.' })
    } catch (e) { showError(e, 'Không tìm được hội viên') }
  }

  const tongTien = gio.reduce((s, g) => s + Number(g.GiaBan) * g.SoLuong, 0)
  // Tạm tính để hiển thị; số chính thức lấy từ hóa đơn sau khi lưu.
  const giamGia = hoiVien && vouChon ? Math.min(Number(vouChon.GiaTriGiam), tongTien) : 0
  const thanhTien = Math.max(0, tongTien - giamGia)
  const voucherVuotTien = !!(hoiVien && vouChon) && gio.length > 0 && Number(vouChon.GiaTriGiam) > tongTien

  // Bước 1: kiểm tra giỏ rồi mở cửa sổ xác nhận thu tiền; chưa gọi API.
  function moBuocThanhToan() {
    if (paid.current || !gio.length) return
    if (khach === 'HoiVien' && !hoiVien) {
      addToast({ type: 'warning', title: 'Chưa chọn hội viên', message: 'Tìm hội viên hoặc chuyển sang khách lẻ.' }); return
    }
    setMoXacNhan(true)
  }

  // Bước 2: đã xác nhận thu tiền → lập hóa đơn (SQL chỉ ghi khi thanh toán thành công).
  async function handleThanhToan(thongTinThu = {}) {
    if (paid.current) return
    paid.current = true; setPaying(true)
    const t0 = Date.now()
    const payload = {
      maHV: hoiVien?.MaHV ?? null,
      phuongThucTT: ptTT,
      danhSachSP: gio.map(g => ({ maSP: g.MaSP, soLuong: g.SoLuong })),
      maDoi: hoiVien && vouChon ? vouChon.MaDoi : null,
    }
    try {
      const r = await lapHoaDonBanLe(payload)
      setApiLatency(Date.now() - t0)
      setHoaDon(r.data); setThuTien(thongTinThu); setGio([]); setVouChon(null)
      addToast({ type: r.data.CanhBao ? 'warning' : 'success', title: 'Thanh toán thành công',
        message: r.data.CanhBao || `Đã lập hóa đơn #${r.data.MaHD}.` })
      taiSanPham().catch(() => {})
      if (hoiVien) voucherDungDuoc(hoiVien.MaHV).then(v => { if (hvHienTai.current === hoiVien.MaHV) setVouchers(v.data || []) }).catch(() => {})
    } catch (e) {
      if (e.uncertain) addToast({ type: 'warning', title: 'Chưa rõ kết quả thanh toán', code: e.code,
        message: 'Mất kết nối khi lập hóa đơn. Tra cứu hóa đơn trước khi thanh toán lại.' })
      else if (e.code === '59107') {
        addToast({ type: 'error', title: 'Không đủ hàng', code: e.code, message: moTaThieuTon(e.message, tenTheoMa) })
        taiSanPham().catch(() => {})
      } else showError(e, 'Không lập được hóa đơn')
      if (VOUCHER_ERRORS.includes(e.code) && hoiVien) {
        setVouChon(null)
        voucherDungDuoc(hoiVien.MaHV).then(v => setVouchers(v.data || [])).catch(() => {})
      }
    } finally { paid.current = false; setPaying(false); setMoXacNhan(false) }
  }

  async function handleTraHoaDon(event) {
    event.preventDefault()
    if (!/^[1-9]\d{0,9}$/.test(maHDTra.trim())) { addToast({ type: 'warning', message: 'Nhập số hóa đơn hợp lệ.' }); return }
    try {
      const r = await xemHoaDon(Number(maHDTra.trim()))
      if (r.data) { setHoaDon(r.data); setThuTien(null) }
    } catch (e) { showError(e, 'Không tìm thấy hóa đơn') }
  }

  if (!isNV) {
    return (
      <div className="flex flex-col gap-4 max-w-2xl">
        <TokenConnection />
        {connected && <div className="card p-4 text-sm text-amber-700">Chức năng này dành cho nhân viên bán hàng.</div>}
      </div>
    )
  }

  return (
    <div className="flex flex-col gap-4 h-full">
      <TokenConnection />
      <div className="flex gap-6 flex-1 min-h-0">
      {/* ── Cột trái ── */}
      <div className="flex-[65] flex flex-col gap-4 min-w-0 overflow-y-auto">
        <div className="card p-5">
          <h2 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <User className="w-4 h-4 text-accent" /> Khách hàng
          </h2>
          <div className="inline-flex bg-slate-100 rounded-lg p-1">
            {[['KhachLe', 'Khách lẻ'], ['HoiVien', 'Hội viên']].map(([k, l]) => (
              <button key={k} onClick={() => chonKhach(k)}
                className={`px-4 py-1.5 rounded-md text-sm font-medium ${khach === k ? 'bg-white shadow-sm text-slate-800' : 'text-slate-500'}`}>{l}</button>
            ))}
          </div>
          {khach === 'HoiVien' && (
            <>
              <div className="flex gap-2 mt-3">
                <div className="relative flex-1">
                  <input className="input-field w-full pr-9" placeholder="Số điện thoại hoặc họ tên" value={searchHV}
                    onChange={e => setSearchHV(e.target.value)} onKeyDown={e => e.key === 'Enter' && handleTimHV()} />
                  {(searchHV || ketQuaTim.length > 0) && (
                    <button type="button" aria-label="Xóa tìm kiếm" title="Xóa tìm kiếm" onClick={xoaTimHV}
                      className="absolute right-2 top-1/2 -translate-y-1/2 p-1 rounded-full text-slate-400 hover:text-slate-600 hover:bg-slate-100">
                      <X className="w-4 h-4" />
                    </button>
                  )}
                </div>
                <button aria-label="Tìm hội viên" className="btn-primary flex items-center gap-2 px-5" onClick={handleTimHV}><Search className="w-4 h-4" />Tìm</button>
              </div>
              {ketQuaTim.length > 0 && (
                <div className="mt-3 border border-slate-200 rounded-xl overflow-hidden">
                  {ketQuaTim.map(hv => {
                    const dangChon = hoiVien?.MaHV === hv.MaHV
                    return (
                      <button key={hv.MaHV} type="button" onClick={() => bamKetQua(hv)} aria-pressed={dangChon}
                        title={dangChon ? 'Bấm lần nữa để bỏ chọn' : 'Bấm để chọn hội viên'}
                        className={`w-full text-left px-3 py-2 text-sm border-b border-slate-100 last:border-b-0 flex items-center justify-between gap-2
                          ${dangChon ? 'bg-accent-light' : 'hover:bg-slate-50'}`}>
                        <span><span className="font-semibold">{hv.HoTen}</span> <span className="text-slate-500">· {hv.SDT}{hv.ChiNhanhDangKy ? ` · ${hv.ChiNhanhDangKy}` : ''}</span></span>
                        {dangChon && <CheckCircle className="w-4 h-4 text-accent shrink-0" />}
                      </button>
                    )
                  })}
                </div>
              )}
              {hoiVien && (
                <div className="mt-3 p-4 rounded-xl bg-accent-light border border-accent/30 flex items-center justify-between gap-3">
                  <div>
                    <div className="font-bold text-slate-800">{hoiVien.HoTen}</div>
                    <div className="text-sm text-slate-600">{hoiVien.SDT}{hoiVien.ChiNhanhDangKy ? ` · ${hoiVien.ChiNhanhDangKy}` : ''}</div>
                  </div>
                  <div className="flex gap-2">
                    <span className="badge bg-yellow-100 text-yellow-700">Hạng {hoiVien.TenHang || '—'}</span>
                    <span className="badge bg-blue-100 text-blue-700">{Number(hoiVien.DiemHienTai ?? 0).toLocaleString('vi-VN')} điểm</span>
                  </div>
                </div>
              )}
            </>
          )}
        </div>

        <div className="card p-5">
          <h2 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <Package className="w-4 h-4 text-accent" /> Sản phẩm
          </h2>
          <div className="flex gap-2">
            <input className="input-field flex-1" placeholder="Tìm sản phẩm..." maxLength={100}
              value={tuKhoaSP} aria-label="Tìm sản phẩm" onKeyDown={e => { if (e.key === 'Enter') taiSanPham().catch(err => showError(err, 'Không tải được danh sách sản phẩm')) }} onChange={e => setTuKhoaSP(e.target.value)} />
            <button aria-label="Tìm sản phẩm" className="btn-primary flex items-center gap-2 px-5" disabled={taiSP}
              onClick={() => taiSanPham().catch(err => showError(err, 'Không tải được danh sách sản phẩm'))}>
              <Search className="w-4 h-4" />Tìm
            </button>
          </div>
          <div className="flex gap-1 mt-3 flex-wrap">
            <button className={`tab-btn text-xs ${maDM === null ? 'active' : ''}`} onClick={() => setMaDM(null)}>Tất cả</button>
            {dsDanhMuc.map(dm => (
              <button key={dm.MaDM} className={`tab-btn text-xs ${maDM === dm.MaDM ? 'active' : ''}`} onClick={() => setMaDM(dm.MaDM)}>{dm.TenDM}</button>
            ))}
          </div>
          {!taiSP && spHienThi.length === 0 && <div className="text-sm text-slate-500 mt-4">Không tìm thấy sản phẩm.</div>}
          <div className="product-grid mt-4">
            {spHienThi.map(sp => {
              const ton = Number(sp.SoLuongTon), b = stockBadge(ton), sel = gio.some(g => g.MaSP === sp.MaSP)
              return (
                <button type="button" key={sp.MaSP} aria-label={`Thêm ${sp.TenSP} vào đơn`} aria-pressed={sel} disabled={ton <= 0} onClick={() => themVaoGio(sp)}
                  className={`text-left min-w-0 p-3.5 rounded-xl border-2 transition-all
                    ${ton <= 0 ? 'opacity-50 bg-slate-50 border-slate-200 cursor-not-allowed'
                      : sel ? 'border-accent bg-accent-light cursor-pointer' : 'border-slate-200 hover:border-accent/50 bg-white cursor-pointer'}`}>
                  <div className="text-sm font-bold text-slate-800 leading-tight">{sp.TenSP}</div>
                  <div className="text-xs text-slate-500 mt-1">{sp.TenDM}</div>
                  <div className="flex flex-wrap gap-2 items-center justify-between mt-2">
                    <span className="text-accent font-bold">{formatVND(sp.GiaBan)}</span>
                    <span className={`badge ${b.cls}`}>{b.text}</span>
                  </div>
                </button>
              )
            })}
          </div>
        </div>
      </div>

      {/* ── Cột phải ── */}
      <div className="flex-[35] flex flex-col gap-4 min-w-0 overflow-y-auto">
        <div className="card p-5 flex flex-col gap-4">
          <div>
            <h2 className="text-sm font-bold text-slate-700 flex items-center gap-2">
              <ShoppingBag className="w-4 h-4 text-accent" /> Đơn hàng
            </h2>
            <div className="text-xs text-slate-500 mt-1">{account?.TenCN} · Thu ngân: {account?.HoTen || account?.name}</div>
          </div>

          {gio.length === 0
            ? <div className="text-sm text-slate-400 text-center p-6 border border-dashed border-slate-300 rounded-xl">Chưa có sản phẩm</div>
            : (
              <div className="border border-slate-200 rounded-xl overflow-hidden">
                {gio.map(g => {
                  const ton = tonTheoMa[g.MaSP]
                  const toiDa = ton !== undefined && g.SoLuong >= ton
                  return (
                    <div key={g.MaSP} className="px-3 py-2.5 border-b border-slate-100 last:border-b-0">
                      <div className="flex items-start gap-2">
                        <div className="flex-1 min-w-0 text-sm text-slate-700 leading-snug">{g.TenSP}</div>
                        <button aria-label="Bỏ khỏi giỏ" className="text-slate-400 hover:text-red-500 shrink-0" onClick={() => boKhoiGio(g.MaSP)}><Trash2 className="w-4 h-4" /></button>
                      </div>
                      {ton !== undefined && g.SoLuong > ton && (
                        <div className="text-xs text-amber-700 flex items-center gap-1 mt-0.5"><AlertTriangle className="w-3 h-3" />Chỉ còn {ton} sản phẩm</div>
                      )}
                      <div className="flex items-center justify-between mt-1.5">
                        <div className="flex items-center gap-1.5">
                          <button aria-label="Giảm" className="w-6 h-6 rounded-full bg-slate-200 hover:bg-slate-300 font-bold text-sm disabled:opacity-40"
                            disabled={g.SoLuong <= 1} onClick={() => doiSoLuong(g.MaSP, -1)}>−</button>
                          <span className="w-6 text-center font-bold text-sm">{g.SoLuong}</span>
                          <button aria-label="Tăng" title={toiDa ? `Chỉ còn ${ton} sản phẩm` : undefined}
                            className="w-6 h-6 rounded-full bg-accent text-white hover:bg-emerald-600 font-bold text-sm disabled:opacity-40 disabled:cursor-not-allowed"
                            disabled={toiDa} onClick={() => doiSoLuong(g.MaSP, 1)}>+</button>
                          <span className="text-xs text-slate-400 ml-1">× {formatVND(g.GiaBan)}</span>
                        </div>
                        <div className="text-sm font-semibold">{formatVND(Number(g.GiaBan) * g.SoLuong)}</div>
                      </div>
                    </div>
                  )
                })}
              </div>
            )}

          <div>
            <label className="label flex items-center gap-1"><Tag className="w-3 h-3" /> Voucher</label>
            <select className="input-field" value={vouChon?.MaDoi || ''} disabled={!hoiVien}
              onChange={e => setVouChon(vouchers.find(v => v.MaDoi === Number(e.target.value)) || null)}>
              <option value="">{!hoiVien ? 'Chỉ áp dụng cho hội viên' : vouchers.length ? 'Không dùng voucher' : 'Hội viên chưa có voucher'}</option>
              {vouchers.map(v => <option key={v.MaDoi} value={v.MaDoi}>{v.TenUuDai} · HSD {ngayVN(v.HanSuDung)}</option>)}
            </select>
            {voucherVuotTien && (
              <div className="text-xs text-amber-700 mt-1.5">Giá trị voucher lớn hơn đơn hàng, chỉ giảm {formatVND(tongTien)}.</div>
            )}
          </div>

          <div>
            <label className="label flex items-center gap-1"><CreditCard className="w-3 h-3" /> Phương thức thanh toán</label>
            <div className="flex gap-2">
              {PT_METHODS.map(m => (
                <button key={m} onClick={() => setPtTT(m)}
                  className={`flex-1 py-2 rounded-lg text-sm font-medium border transition-colors ${ptTT === m ? 'bg-accent text-white border-accent' : 'border-slate-300 text-slate-600 hover:border-accent/50'}`}>
                  {PT_METHOD_LABEL[m]}
                </button>
              ))}
            </div>
          </div>

          <div className="bg-slate-50 rounded-xl p-4 space-y-1.5 text-sm">
            <div className="flex justify-between text-slate-600"><span>Tạm tính</span><span>{formatVND(tongTien)}</span></div>
            <div className="flex justify-between text-red-500"><span>Giảm giá</span><span>−{formatVND(giamGia)}</span></div>
            <div className="flex justify-between font-bold text-slate-800 text-base border-t border-slate-200 pt-2">
              <span>Khách phải trả</span><span className="text-accent">{formatVND(thanhTien)}</span>
            </div>
          </div>

          <button className="btn-primary w-full py-3 text-base" onClick={moBuocThanhToan} disabled={paying || gio.length === 0}>
            {paying ? 'Đang xử lý...' : 'Thanh toán'}
          </button>

          <form onSubmit={handleTraHoaDon} className="flex gap-2">
            <input className="input-field flex-1" placeholder="Số hóa đơn" value={maHDTra} onChange={e => setMaHDTra(e.target.value)} />
            <button type="submit" className="btn-secondary flex items-center gap-1"><FileText className="w-4 h-4" />Tra cứu</button>
          </form>
        </div>

        {hoaDon && (
          <div className="card p-5 border-accent">
            <div className="flex items-center gap-2 mb-1">
              <CheckCircle className="w-5 h-5 text-accent" />
              <h3 className="font-bold text-slate-800">Hóa đơn #{hoaDon.MaHD}</h3>
              <span className="text-xs text-slate-400 ml-auto">{ngayVN(hoaDon.NgayLapVN)}</span>
            </div>
            {hoaDon.CanhBao && <div className="text-xs text-amber-700 mb-2">{hoaDon.CanhBao}</div>}
            {hoaDon.TenCN && (
              <div className="text-xs text-slate-500 mb-3">
                Khách: {hoaDon.HoiVien || 'Khách lẻ'} · Thu ngân: {hoaDon.NguoiLap || '—'} · {PT_METHOD_LABEL[hoaDon.PhuongThucTT] || hoaDon.PhuongThucTT}
              </div>
            )}
            {hoaDon.ChiTiet && (
              <table className="w-full text-xs mb-3">
                <thead><tr className="text-slate-500 border-b border-slate-100">
                  <th className="text-left pb-1">Sản phẩm</th><th className="text-right pb-1">SL</th>
                  <th className="text-right pb-1">Đơn giá</th><th className="text-right pb-1">Thành tiền</th>
                </tr></thead>
                <tbody>
                  {hoaDon.ChiTiet.map((d, i) => (
                    <tr key={i} className="border-b border-slate-50">
                      <td className="py-1">{d.TenHang}</td><td className="text-right">{d.SoLuong}</td>
                      <td className="text-right">{formatVND(d.DonGia)}</td><td className="text-right font-semibold">{formatVND(d.ThanhTienDong)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
            {hoaDon.TongTien !== undefined && (
              <div className="text-xs space-y-1 mb-2">
                <div className="flex justify-between"><span>Tạm tính</span><span>{formatVND(hoaDon.TongTien)}</span></div>
                <div className="flex justify-between text-red-500">
                  <span>Giảm giá{hoaDon.MaDoi != null && hoaDon.TenVoucher ? ` (${hoaDon.TenVoucher})` : ''}</span>
                  <span>−{formatVND(hoaDon.GiamGia)}</span>
                </div>
              </div>
            )}
            <div className="flex justify-between font-bold text-slate-800 border-t border-slate-100 pt-2 mb-2">
              <span>Tổng thanh toán</span><span className="text-accent">{formatVND(hoaDon.ThanhTien)}</span>
            </div>
            {thuTien?.khachDua > 0 && (
              <div className="text-xs text-slate-600 space-y-1 mb-2">
                <div className="flex justify-between"><span>Tiền khách đưa</span><span>{formatVND(thuTien.khachDua)}</span></div>
                <div className="flex justify-between"><span>Tiền thối</span><span>{formatVND(thuTien.tienThoi)}</span></div>
              </div>
            )}
            {hoaDon.MaHV != null && (
              <div className="text-xs text-emerald-600 font-semibold">Điểm tích lũy: +{Number(hoaDon.DiemCong ?? 0).toLocaleString('vi-VN')}</div>
            )}
          </div>
        )}
      </div>
      </div>
      <XacNhanThanhToan open={moXacNhan} soTien={thanhTien} phuongThuc={ptTT} dangXuLy={paying}
        onHuy={() => setMoXacNhan(false)} onXacNhan={handleThanhToan} />
    </div>
  )
}
