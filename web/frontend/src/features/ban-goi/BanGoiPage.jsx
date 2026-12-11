import CompactList from '../../components/CompactList'
import { formatDateTime } from '../../utils/formatDate'
import React, { useState, useEffect, useRef, useMemo } from 'react'
import { Search, ShoppingCart, Tag, CreditCard, CheckCircle, User, FileText, X, Trash2 } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import { useApp } from '../../context/AppContext'
import TokenConnection from '../TokenConnection'
import { useAuthSession } from '../auth-session'
import { timHoiVien, danhSachGoiBan, voucherDungDuoc, lapHoaDon, danhSachGiaHan, xemHoaDon, hoaDonCuaHoiVien, USE_MOCK } from './api'
import XacNhanThanhToan from '../thanh-toan/XacNhanThanhToan'

// Màn bán gói tại quầy (KB3). Nối API /api/ban-goi → sp_LapHoaDonGoi.
// Chi nhánh và lễ tân lập hóa đơn lấy từ token đã kết nối, không nhập trên form.
// Giao diện chỉ hiện thông tin lễ tân cần; mã kỹ thuật (MaHV, MaGoi, MaDK, MaDoi) chỉ dùng khi gọi API.
const LOAI_GOI_FILTER = ['TatCa', 'TronGoi', 'GoiPT']
const LOAI_GOI_LABEL = { TatCa: 'Tất cả', TronGoi: 'Trọn gói', GoiPT: 'PT', VeSpaLe: 'Vé Spa lẻ' }
const PT_METHODS = ['TienMat', 'The', 'VNPay']
const PT_METHOD_LABEL = { TienMat: 'Tiền mặt', The: 'Thẻ / ATM', VNPay: 'VNPay' }
const TRANSACTION_TABS = ['MuaMoi', 'GiaHan', 'VeSpaLe']
const TRANSACTION_LABEL = { MuaMoi: 'Mua mới', GiaHan: 'Gia hạn', VeSpaLe: 'Vé Spa lẻ' }
// Lỗi voucher: bỏ chọn và tải lại danh sách (huong-dan-task7-ban-goi.md mục 6).
const VOUCHER_ERRORS = ['59012', '59013', '59014', '59015', '59016', '2601']

// 'YYYY-MM-DD' + 1 ngày, tính theo UTC để không lệch múi giờ.
function ngayKeTiep(ngay) {
  if (!ngay) return null
  const d = new Date(ngay + 'T00:00:00Z')
  d.setUTCDate(d.getUTCDate() + 1)
  return d.toISOString().slice(0, 10)
}

// Trọn gói: chỉ hiện MỘT dòng.
// - Còn gói hiệu lực: hiện gói có NgayHetHan xa nhất (gói mua gần nhất, có thể chưa bắt đầu),
//   vì các Trọn gói nối tiếp nhau nên đó là ngày cuối khách còn được tập. Khi gia hạn, gửi MaDK
//   đã bắt đầu có hạn xa nhất (sp_TaoDangKyGoi chỉ nhận đăng ký đã bắt đầu, tự nối tiếp chuỗi).
// - Không còn gói hiệu lực: hiện gói đã hết hạn gần nhất để gia hạn.
// Gói PT: từng dòng (mỗi gói có số buổi riêng); PT hết buổi ẩn nếu còn PT cùng chi nhánh.
export function gopDangKyGiaHan(ds) {
  const xa = arr => arr.reduce((a, b) => (b.NgayHetHan > a.NgayHetHan ? b : a))
  const tronTatCa = ds.filter(d => d.LoaiGoi === 'TronGoi')
  const tron = tronTatCa.filter(d => d.ConHieuLuc)
  const nhom = []
  if (tron.length) {
    const hienThi = xa(tron)
    const daBatDau = tron.filter(d => !d.ChuaBatDau)
    const guiDi = daBatDau.length ? xa(daBatDau) : hienThi
    nhom.push({ ...hienThi, MaDK: guiDi.MaDK, MaDKHienThi: hienThi.MaDK })
  } else if (tronTatCa.length) {
    const hetHan = xa(tronTatCa)
    nhom.push({ ...hetHan, MaDKHienThi: hetHan.MaDK })
  }
  const ptConHieuLuc = new Set(ds.filter(d => d.LoaiGoi === 'GoiPT' && d.ConHieuLuc).map(d => d.MaCN_PT))
  for (const d of ds) {
    if (d.LoaiGoi !== 'GoiPT') continue
    if (!d.ConHieuLuc && ptConHieuLuc.has(d.MaCN_PT)) continue
    nhom.push({ ...d, MaDKHienThi: d.MaDK })
  }
  return nhom
}

// 'YYYY-MM-DD' hoặc 'YYYY-MM-DD HH:mm' → 'DD/MM/YYYY' (giữ phần giờ nếu có).
export function ngayVN(s) {
  return formatDateTime(s, '')
}

function formatVND(n) {
  return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Number(n) || 0)
}

export default function BanGoiPage() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const session = useAuthSession()
  const connected = USE_MOCK || session?.account.id === currentAccount.id
  const account = USE_MOCK ? currentAccount : session?.account
  const isLeTan = connected && account?.role === 'LeTan'
  const dataKey = `${currentAccount.id}-${session?.generation ?? 0}`

  const [searchQ, setSearchQ] = useState('')
  const [ketQuaTim, setKetQuaTim] = useState([])
  const [hoiVien, setHoiVien] = useState(null)
  const [loading, setLoading] = useState(false)

  const [tab, setTab] = useState('MuaMoi')
  const [loaiFilter, setLoaiFilter] = useState('TatCa')

  const [dsGoi, setDsGoi] = useState([])
  const [dsGiaHan, setDsGiaHan] = useState([])
  const [goiChon, setGoiChon] = useState([])  // [{...goi, SoLuong}]
  const [maDKGiaHan, setMaDKGiaHan] = useState(null)

  const [vouchers, setVouchers] = useState([])
  const [vouChon, setVouChon] = useState(null)
  const [ptTT, setPtTT] = useState('TienMat')

  const [hoaDon, setHoaDon] = useState(null)
  const [paying, setPaying] = useState(false)
  const [maHDTra, setMaHDTra] = useState('')
  const [dsHoaDon, setDsHoaDon] = useState([])
  const [taiHoaDon, setTaiHoaDon] = useState(false)
  // Hội viên đang chọn: bỏ kết quả trả về muộn của hội viên trước, tránh áp voucher sai chủ (59013).
  const hvHienTai = useRef(null)
  const paid = useRef(false)
  const [moXacNhan, setMoXacNhan] = useState(false)
  const [thuTien, setThuTien] = useState(null)

  function showError(e, title) {
    addToast({ type: 'error', title, message: e.message, code: e.code })
  }

  // Đổi tài khoản/token: xóa toàn bộ dữ liệu của phiên trước rồi tải lại danh mục gói.
  useEffect(() => {
    const controller = new AbortController()
    setKetQuaTim([]); setHoiVien(null); setGoiChon([]); setVouChon(null); setVouchers([])
    setDsGiaHan([]); setMaDKGiaHan(null); setHoaDon(null); setDsGoi([]); setDsHoaDon([])
    hvHienTai.current = null
    if (!isLeTan) return () => controller.abort()
    const t0 = Date.now()
    danhSachGoiBan({ signal: controller.signal }).then(r => {
      if (controller.signal.aborted) return
      setDsGoi(r.data || []); setApiLatency(Date.now() - t0)
    }).catch(e => { if (!controller.signal.aborted) showError(e, 'Không tải được danh sách gói') })
    return () => controller.abort()
  }, [dataKey, isLeTan])

  async function taiDuLieuHoiVien(hv) {
    const [v, gh] = await Promise.all([voucherDungDuoc(hv.MaHV), danhSachGiaHan(hv.MaHV)])
    if (hvHienTai.current !== hv.MaHV) return
    setVouchers(v.data || []); setDsGiaHan(gh.data || [])
  }

  // Hóa đơn gần đây tại chi nhánh (sp_HoaDonCuaHoiVien). Tải riêng: lỗi ở đây không chặn bán gói.
  async function taiHoaDonHoiVien(hv) {
    setTaiHoaDon(true)
    try {
      const r = await hoaDonCuaHoiVien(hv.MaHV)
      if (hvHienTai.current === hv.MaHV) setDsHoaDon(r.data || [])
    } catch (e) {
      if (hvHienTai.current === hv.MaHV) { setDsHoaDon([]); showError(e, 'Không tải được hóa đơn của hội viên') }
    } finally { setTaiHoaDon(false) }
  }

  async function chonHoiVien(hv) {
    hvHienTai.current = hv.MaHV
    setHoiVien(hv); setHoaDon(null); setGoiChon([]); setVouChon(null); setMaDKGiaHan(null)
    setVouchers([]); setDsGiaHan([]); setDsHoaDon([])
    await Promise.all([
      taiDuLieuHoiVien(hv).catch(e => showError(e, 'Không tải được voucher/gói gia hạn')),
      taiHoaDonHoiVien(hv),
    ])
  }

  // Bỏ chọn hội viên: xóa toàn bộ dữ liệu gắn với hội viên đang chọn, giữ danh sách kết quả tìm.
  function boChonHoiVien() {
    hvHienTai.current = null
    setHoiVien(null); setHoaDon(null); setGoiChon([]); setVouChon(null); setMaDKGiaHan(null)
    setVouchers([]); setDsGiaHan([]); setDsHoaDon([])
  }

  // Xóa ô tìm: về trạng thái ban đầu (không kết quả, không hội viên).
  function xoaTimKiem() {
    setSearchQ(''); setKetQuaTim([]); boChonHoiVien()
  }

  // Bấm một dòng kết quả: chọn hội viên; bấm lại dòng đang chọn: bỏ chọn.
  function bamKetQua(hv) {
    if (hoiVien?.MaHV === hv.MaHV) boChonHoiVien()
    else chonHoiVien(hv)
  }

  async function handleSearch() {
    const q = searchQ.trim()
    if (q.length === 0) { xoaTimKiem(); return }
    if (q.length < 2) { addToast({ type: 'warning', message: 'Nhập ít nhất 2 ký tự để tìm hội viên.' }); return }
    setLoading(true)
    const t0 = Date.now()
    try {
      const r = await timHoiVien(q)
      setApiLatency(Date.now() - t0)
      const ds = r.data || []
      setKetQuaTim(ds)
      boChonHoiVien()
      if (!ds.length) addToast({ type: 'warning', title: 'Không tìm thấy', message: 'Không có hội viên khớp với thông tin tìm kiếm.' })
    } catch (e) { showError(e, 'Lỗi tìm hội viên') }
    finally { setLoading(false) }
  }

  function doiTab(t) {
    setTab(t); setGoiChon([]); setMaDKGiaHan(null)
  }

  const nhomGiaHan = useMemo(() => gopDangKyGiaHan(dsGiaHan), [dsGiaHan])
  const dkChon = nhomGiaHan.find(d => d.MaDK === maDKGiaHan) || null
  // Ngày cuối chuỗi Trọn gói đang hiệu lực (gồm gói đã mua trước chưa bắt đầu).
  const tronDen = nhomGiaHan.find(d => d.LoaiGoi === 'TronGoi' && d.ConHieuLuc)?.NgayHetHan || null
  const coTronChon = goiChon.some(g => g.LoaiGoi === 'TronGoi')
  // Ngày bắt đầu dự kiến của Trọn gói mới (ngày chính thức lấy từ hóa đơn):
  // - Gia hạn gói còn hiệu lực: nối tiếp sau ngày hết hạn xa nhất (sp_TaoDangKyGoi, BR-PKG03).
  // - Mua mới: chỉ khi hội viên không còn Trọn gói; còn hạn thì chặn và yêu cầu Gia hạn
  //   (API gọi sp_KiemTraMuaMoiTronGoi, lỗi 59412).
  const chanTronGoi = tab === 'MuaMoi' && !!tronDen
  const batDauDuKien = !coTronChon ? null
    : tab === 'GiaHan' ? (!dkChon ? null : dkChon.ConHieuLuc ? ngayKeTiep(dkChon.NgayHetHan) : 'HOM_NAY')
    : tab === 'MuaMoi' ? (tronDen ? 'NEN_GIA_HAN' : 'HOM_NAY') : null
  // Gia hạn và vé Spa: đúng 1 gói, số lượng 1 (52608, 59215).
  const motGoi = tab !== 'MuaMoi'

  function toggleGoiChon(goi) {
    const daChon = goiChon.some(g => g.MaGoi === goi.MaGoi)
    if (!daChon && chanTronGoi && goi.LoaiGoi === 'TronGoi') {
      addToast({ type: 'warning', title: 'Hội viên còn Trọn gói', message: `Gói hiện tại còn hạn đến ${ngayVN(tronDen)}. Chọn Gia hạn để gói mới nối tiếp.` })
      return
    }
    setGoiChon(prev => {
      if (prev.find(g => g.MaGoi === goi.MaGoi)) return prev.filter(g => g.MaGoi !== goi.MaGoi)
      if (motGoi) return [{ ...goi, SoLuong: 1 }]
      // Mua mới: mỗi hóa đơn tối đa một Trọn gói (59413); chọn Trọn gói khác thì thay gói cũ.
      const giu = goi.LoaiGoi === 'TronGoi' ? prev.filter(g => g.LoaiGoi !== 'TronGoi') : prev
      return [...giu, { ...goi, SoLuong: 1 }]
    })
  }

  function boGoi(maGoi) { setGoiChon(prev => prev.filter(g => g.MaGoi !== maGoi)) }

  function changeSoLuong(maGoi, delta) {
    setGoiChon(prev => prev.map(g => g.MaGoi === maGoi && g.LoaiGoi !== 'TronGoi'
      ? { ...g, SoLuong: Math.min(100, Math.max(1, g.SoLuong + delta)) } : g))
  }

  const tongTien = goiChon.reduce((s, g) => s + Number(g.GiaTien) * g.SoLuong, 0)
  // Tạm tính để hiển thị; số chính thức lấy từ hóa đơn sau khi lưu.
  const giamGia = vouChon ? Math.min(Number(vouChon.GiaTriGiam), tongTien) : 0
  const thanhTien = Math.max(0, tongTien - giamGia)
  // Voucher lớn hơn tiền hàng: SQL chỉ giảm bằng tổng tiền (sp_KiemTraVoucherHoaDon), voucher vẫn tính là đã dùng.
  const voucherVuotTien = !!vouChon && goiChon.length > 0 && Number(vouChon.GiaTriGiam) > tongTien

  const goiHienThi = dsGoi.filter(g => {
    if (tab === 'VeSpaLe') return g.LoaiGoi === 'VeSpaLe'
    if (tab === 'GiaHan') return dkChon ? g.LoaiGoi === dkChon.LoaiGoi : false
    if (loaiFilter === 'TatCa') return g.LoaiGoi !== 'VeSpaLe'
    return g.LoaiGoi === loaiFilter
  })

  // Bước 1: kiểm tra giỏ rồi mở cửa sổ xác nhận thu tiền; chưa gọi API.
  function moBuocThanhToan() {
    if (paid.current) return
    if (!hoiVien || goiChon.length === 0) {
      addToast({ type: 'warning', title: 'Chưa đủ thông tin', message: 'Chọn hội viên và ít nhất một gói.' }); return
    }
    if (tab === 'GiaHan' && !maDKGiaHan) {
      addToast({ type: 'warning', title: 'Chưa chọn đăng ký', message: 'Chọn đăng ký cần gia hạn.' }); return
    }
    if (chanTronGoi && coTronChon) {
      addToast({ type: 'warning', title: 'Hội viên còn Trọn gói', message: `Gói hiện tại còn hạn đến ${ngayVN(tronDen)}. Chọn Gia hạn để gói mới nối tiếp.` }); return
    }
    setMoXacNhan(true)
  }

  // Bước 2: nhân viên đã xác nhận thu tiền → lập hóa đơn (SQL chỉ ghi khi thanh toán thành công).
  async function handleThanhToan(thongTinThu = {}) {
    if (paid.current) return
    paid.current = true; setPaying(true)
    const t0 = Date.now()
    const payload = {
      maHV: hoiVien.MaHV,
      phuongThucTT: ptTT,
      danhSachGoi: goiChon.map(g => ({ maGoi: g.MaGoi, soLuong: g.SoLuong })),
      maDoi: vouChon?.MaDoi ?? null,
      maDKGiaHan: tab === 'GiaHan' ? maDKGiaHan : null,
    }
    try {
      const r = await lapHoaDon(payload, Object.fromEntries(dsGoi.map(g => [g.MaGoi, g])))
      setApiLatency(Date.now() - t0)
      setHoaDon(r.data); setThuTien(thongTinThu); setGoiChon([]); setVouChon(null); setMaDKGiaHan(null)
      addToast({ type: r.data.CanhBao ? 'warning' : 'success', title: 'Thanh toán thành công',
        message: r.data.CanhBao || `Đã lập hóa đơn #${r.data.MaHD}.` })
      taiDuLieuHoiVien(hoiVien).catch(() => {})
      taiHoaDonHoiVien(hoiVien)
    } catch (e) {
      if (e.uncertain) {
        addToast({ type: 'warning', title: 'Chưa rõ kết quả thanh toán', code: e.code,
          message: 'Mất kết nối khi lập hóa đơn. Kiểm tra mục Hóa đơn gần đây trước khi thanh toán lại.' })
        taiHoaDonHoiVien(hoiVien)
      }
      else showError(e, 'Không lập được hóa đơn')
      if (VOUCHER_ERRORS.includes(e.code)) {
        setVouChon(null)
        voucherDungDuoc(hoiVien.MaHV).then(v => setVouchers(v.data || [])).catch(() => {})
      }
    } finally { paid.current = false; setPaying(false); setMoXacNhan(false) }
  }

  async function moHoaDon(maHD) {
    try {
      const r = await xemHoaDon(maHD)
      if (r.data) { setHoaDon(r.data); setThuTien(null) }
    } catch (e) { showError(e, 'Không tìm thấy hóa đơn') }
  }

  async function handleTraHoaDon(event) {
    event.preventDefault()
    if (!/^[1-9]\d{0,9}$/.test(maHDTra.trim())) { addToast({ type: 'warning', message: 'Nhập số hóa đơn hợp lệ.' }); return }
    await moHoaDon(Number(maHDTra.trim()))
  }

  if (!isLeTan) {
    return (
      <div className="flex flex-col gap-4 max-w-2xl">
        <TokenConnection />
        {connected && (
          <div className="card p-4 text-sm text-amber-700">
            Chức năng này dành cho lễ tân.
          </div>
        )}
      </div>
    )
  }

  return (
    <div className="flex flex-col gap-4 h-full">
      <TokenConnection />
      <div className="flex gap-6 flex-1 min-h-0">
      {/* ── Cột trái ── */}
      <div className="flex-[65] flex flex-col gap-4 min-w-0 overflow-y-auto">

        {/* 1. Tìm hội viên */}
        <div className="card p-5">
          <h2 className="text-sm font-bold text-slate-700 mb-3 flex items-center gap-2">
            <User className="w-4 h-4 text-accent" /> Hội viên
          </h2>
          <div className="flex gap-2">
            <div className="relative flex-1">
              <input
                className="input-field w-full pr-9"
                placeholder="Số điện thoại, CCCD hoặc họ tên"
                value={searchQ}
                onChange={e => setSearchQ(e.target.value)}
                onKeyDown={e => e.key === 'Enter' && handleSearch()}
              />
              {(searchQ || ketQuaTim.length > 0) && (
                <button type="button" aria-label="Xóa tìm kiếm" title="Xóa tìm kiếm" onClick={xoaTimKiem}
                  className="absolute right-2 top-1/2 -translate-y-1/2 p-1 rounded-full text-slate-400 hover:text-slate-600 hover:bg-slate-100">
                  <X className="w-4 h-4" />
                </button>
              )}
            </div>
            <button className="btn-primary flex items-center gap-2 px-5" onClick={handleSearch} disabled={loading}>
              <Search className="w-4 h-4" />
              {loading ? 'Tìm...' : 'Tìm'}
            </button>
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
                    <span><span className="font-semibold">{hv.HoTen}</span> <span className="text-slate-500">· {hv.SDT} · {hv.ChiNhanhDangKy}</span></span>
                    {dangChon && <CheckCircle className="w-4 h-4 text-accent shrink-0" />}
                  </button>
                )
              })}
            </div>
          )}

          {hoiVien && (
            <div className="mt-3 p-4 rounded-xl bg-accent-light border border-accent/30">
              <div className="flex items-start justify-between">
                <div>
                  <div className="font-bold text-slate-800 text-base">{hoiVien.HoTen}</div>
                  <div className="text-sm text-slate-600">{hoiVien.SDT} · {hoiVien.ChiNhanhDangKy}</div>
                  <div className="flex gap-2 mt-2 flex-wrap">
                    <span className="badge bg-yellow-100 text-yellow-700">Hạng {hoiVien.TenHang || '—'}</span>
                    <span className="badge bg-blue-100 text-blue-700">{Number(hoiVien.DiemHienTai ?? 0).toLocaleString('vi-VN')} điểm</span>
                    <span className={`badge ${hoiVien.CoTheHoatDong ? 'bg-emerald-100 text-emerald-700' : 'bg-red-100 text-red-700'}`}>
                      {hoiVien.CoTheHoatDong ? 'Thẻ đang hoạt động' : 'Chưa có thẻ hoạt động'}
                    </span>
                  </div>
                </div>
              </div>
            </div>
          )}
        </div>

        {/* 2. Loại giao dịch */}
        <div className="card p-5">
          <div className="mb-4">
            <label className="label">Loại giao dịch</label>
            <div className="flex gap-1">
              {TRANSACTION_TABS.map(t => (
                <button key={t} onClick={() => doiTab(t)} className={`tab-btn ${tab === t ? 'active' : ''}`}>
                  {TRANSACTION_LABEL[t]}
                </button>
              ))}
            </div>
          </div>

          {/* Chọn đăng ký cần gia hạn */}
          {tab === 'GiaHan' && (
            <div className="mb-4">
              <label className="label">Gói cần gia hạn</label>
              {!hoiVien && <div className="text-sm text-slate-500">Chọn hội viên trước.</div>}
              {hoiVien && nhomGiaHan.length === 0 && <div className="text-sm text-slate-500">Hội viên chưa có gói để gia hạn.</div>}
              <div className="flex flex-col gap-2">
                {nhomGiaHan.map(dk => (
                  <label key={dk.MaDK}
                    className={`flex items-center gap-3 p-3 rounded-xl border cursor-pointer transition-colors
                      ${maDKGiaHan === dk.MaDK ? 'border-accent bg-accent-light' : 'border-slate-200 hover:border-accent/50'}`}
                  >
                    <input type="radio" name="dkGiaHan" value={dk.MaDK}
                      checked={maDKGiaHan === dk.MaDK}
                      onChange={() => { setMaDKGiaHan(dk.MaDK); setGoiChon([]) }} className="accent-accent" />
                    <div className="flex-1">
                      <div className="font-semibold text-sm text-slate-800">{dk.TenGoi} <span className="text-xs text-slate-500">({LOAI_GOI_LABEL[dk.LoaiGoi] || dk.LoaiGoi})</span></div>
                      <div className="text-xs text-slate-500">
                        {dk.LoaiGoi === 'TronGoi'
                          ? (dk.ConHieuLuc
                            ? <span className="font-semibold text-emerald-700">Còn hạn đến {ngayVN(dk.NgayHetHan)}</span>
                            : <>Đã hết hạn {ngayVN(dk.NgayHetHan)}</>)
                          : <>Còn {dk.SoBuoiConLai ?? 0}/{dk.SoBuoiTong ?? '—'} buổi · {dk.ConHieuLuc ? 'Còn hiệu lực' : 'Hết hiệu lực'}</>}
                      </div>
                    </div>
                  </label>
                ))}
              </div>
            </div>
          )}

          {/* Bộ lọc loại gói */}
          {tab === 'MuaMoi' && (
            <div className="flex gap-1 mb-3 flex-wrap">
              {LOAI_GOI_FILTER.map(f => (
                <button key={f} onClick={() => setLoaiFilter(f)} className={`tab-btn text-xs ${loaiFilter === f ? 'active' : ''}`}>
                  {LOAI_GOI_LABEL[f]}
                </button>
              ))}
            </div>
          )}

          {/* Lưới gói */}
          <div className="grid grid-cols-2 gap-3">
            {goiHienThi.map(goi => {
              const sel = goiChon.find(g => g.MaGoi === goi.MaGoi)
              const khoa = !sel && chanTronGoi && goi.LoaiGoi === 'TronGoi'
              return (
                <div key={goi.MaGoi}
                  className={`rounded-xl border-2 transition-all
                    ${khoa ? 'border-slate-200 bg-slate-50 opacity-50 cursor-not-allowed'
                      : sel ? 'border-accent bg-accent-light cursor-pointer' : 'border-slate-200 hover:border-accent/50 bg-white cursor-pointer'}`}
                >
                  <button type="button" onClick={() => toggleGoiChon(goi)} disabled={khoa} aria-pressed={Boolean(sel)} aria-label={`Chọn ${goi.TenGoi}`} className="w-full text-left p-4 rounded-xl">
                  <div className="flex flex-wrap gap-2 justify-between items-start mb-2">
                    <div className="text-sm font-bold text-slate-800 leading-tight">{goi.TenGoi}</div>
                    <span className={`badge text-xs ${
                      goi.LoaiGoi === 'TronGoi' ? 'bg-blue-100 text-blue-700' :
                      goi.LoaiGoi === 'GoiPT' ? 'bg-orange-100 text-orange-700' :
                      'bg-purple-100 text-purple-700'}`}
                    >
                      {LOAI_GOI_LABEL[goi.LoaiGoi] || goi.LoaiGoi}
                    </span>
                  </div>
                  <div className="text-xs text-slate-500 mb-1">
                    {goi.ThoiHanThang ? `${goi.ThoiHanThang} tháng` : ''}
                    {goi.SoBuoiPT ? `${goi.SoBuoiPT} buổi PT` : ''}
                    {goi.LoaiGoi === 'VeSpaLe' ? '1 lượt' : ''}
                  </div>
                  <div className="text-accent font-bold text-base">{formatVND(goi.GiaTien)}</div>
                  </button>
                  {sel && !motGoi && goi.LoaiGoi !== 'TronGoi' && (
                    <div className="flex items-center gap-2 px-4 pb-4">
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
          <div>
            <h2 className="text-sm font-bold text-slate-700 flex items-center gap-2">
              <ShoppingCart className="w-4 h-4 text-accent" /> Đơn hàng
            </h2>
            <div className="text-xs text-slate-500 mt-1">{account?.TenCN} · Lễ tân: {account?.HoTen || account?.name}</div>
          </div>

          {goiChon.length === 0
            ? <div className="text-sm text-slate-400 text-center p-6 border border-dashed border-slate-300 rounded-xl">Chưa có gói nào</div>
            : (
              <div className="border border-slate-200 rounded-xl overflow-hidden">
                {goiChon.map(g => {
                  // Trọn gói, gia hạn và vé Spa chỉ bán số lượng 1 (59413, 52608, 59215).
                  const doiDuocSL = !motGoi && g.LoaiGoi !== 'TronGoi'
                  return (
                    <div key={g.MaGoi} className="p-3 space-y-3 border-b border-slate-200 last:border-b-0">
                      <div className="flex items-start gap-2">
                        <div className="flex-1 min-w-0 text-sm font-semibold text-slate-800 leading-snug break-words">{g.TenGoi}</div>
                        <button aria-label={`Bỏ ${g.TenGoi} khỏi đơn`} className="p-1 -mt-1 -mr-1 rounded text-slate-400 hover:text-red-500 hover:bg-red-50 shrink-0" onClick={() => boGoi(g.MaGoi)}><Trash2 className="w-4 h-4" /></button>
                      </div>
                      <div className="flex flex-wrap items-center justify-between gap-x-3 gap-y-2 text-xs text-slate-500">
                        <div className="flex items-center gap-1.5 shrink-0">
                          <span>Số lượng</span>
                          {doiDuocSL ? (<>
                            <button aria-label="Giảm" className="w-6 h-6 rounded-full bg-slate-200 hover:bg-slate-300 font-bold text-sm disabled:opacity-40"
                              disabled={g.SoLuong <= 1} onClick={() => changeSoLuong(g.MaGoi, -1)}>−</button>
                            <span className="w-6 text-center font-bold text-sm">{g.SoLuong}</span>
                            <button aria-label="Tăng" className="w-6 h-6 rounded-full bg-accent text-white hover:bg-emerald-600 font-bold text-sm disabled:opacity-40 disabled:cursor-not-allowed"
                              disabled={g.SoLuong >= 100} onClick={() => changeSoLuong(g.MaGoi, 1)}>+</button>
                          </>) : (
                            <span className="w-6 text-center font-bold text-sm" title="Trọn gói, gia hạn và vé Spa chỉ bán số lượng 1">{g.SoLuong}</span>
                          )}
                        </div>
                        <span className="whitespace-nowrap tabular-nums">Đơn giá {formatVND(g.GiaTien)}</span>
                      </div>
                      <div className="flex flex-wrap items-baseline justify-between gap-x-2 gap-y-1 pt-2 border-t border-slate-100">
                        <span className="text-xs text-slate-500">Thành tiền</span>
                        <span className="ml-auto text-base font-bold text-slate-800 whitespace-nowrap tabular-nums">{formatVND(Number(g.GiaTien) * g.SoLuong)}</span>
                      </div>
                    </div>
                  )
                })}
              </div>
            )}

          <div>
            <label className="label flex items-center gap-1"><Tag className="w-3 h-3" /> Voucher</label>
            <select className="input-field"
              value={vouChon?.MaDoi || ''}
              onChange={e => setVouChon(vouchers.find(v => v.MaDoi === Number(e.target.value)) || null)}
              disabled={!hoiVien}
            >
              <option value="">{!hoiVien ? 'Chọn hội viên trước' : vouchers.length ? 'Không dùng voucher' : 'Hội viên chưa có voucher'}</option>
              {vouchers.map(v => (
                <option key={v.MaDoi} value={v.MaDoi}>{v.TenUuDai} · HSD {ngayVN(v.HanSuDung)}</option>
              ))}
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
                  className={`flex-1 py-2 rounded-lg text-sm font-medium border transition-colors
                    ${ptTT === m ? 'bg-accent text-white border-accent' : 'border-slate-300 text-slate-600 hover:border-accent/50'}`}
                >
                  {PT_METHOD_LABEL[m]}
                </button>
              ))}
            </div>
          </div>

          {batDauDuKien && (
            <div className="text-xs text-slate-600 bg-emerald-50 border border-emerald-200 rounded-lg px-3 py-2">
              {batDauDuKien === 'HOM_NAY'
                ? 'Gói mới bắt đầu từ hôm nay.'
                : batDauDuKien === 'NEN_GIA_HAN'
                ? <span className="text-amber-700">Hội viên còn Trọn gói đến {ngayVN(tronDen)}, không mua mới được. Chọn <span className="font-semibold">Gia hạn</span> để gói mới nối tiếp.</span>
                : <>Gói mới bắt đầu từ <span className="font-semibold">{ngayVN(batDauDuKien)}</span>, nối tiếp gói hiện tại.</>}
            </div>
          )}

          <div className="bg-slate-50 rounded-xl p-4 space-y-1.5 text-sm">
            <div className="flex justify-between text-slate-600"><span>Tạm tính</span><span>{formatVND(tongTien)}</span></div>
            <div className="flex justify-between text-red-500"><span>Giảm giá</span><span>−{formatVND(giamGia)}</span></div>
            <div className="flex justify-between font-bold text-slate-800 text-base border-t border-slate-200 pt-2">
              <span>Khách phải trả</span><span className="text-accent">{formatVND(thanhTien)}</span>
            </div>
          </div>

          <button
            className="btn-primary w-full py-3 text-base"
            onClick={moBuocThanhToan}
            disabled={paying || !hoiVien || goiChon.length === 0 || (tab === 'GiaHan' && !maDKGiaHan) || (chanTronGoi && coTronChon)}
          >
            {paying ? 'Đang xử lý...' : 'Thanh toán'}
          </button>

          <form onSubmit={handleTraHoaDon} className="flex gap-2">
            <input className="input-field flex-1" placeholder="Số hóa đơn" value={maHDTra}
              onChange={e => setMaHDTra(e.target.value)} />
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
            {hoaDon.HoiVien && (
              <div className="text-xs text-slate-500 mb-3">
                Hội viên: {hoaDon.HoiVien} · Lễ tân: {hoaDon.NguoiLap || '—'} · {PT_METHOD_LABEL[hoaDon.PhuongThucTT] || hoaDon.PhuongThucTT}
              </div>
            )}
            {hoaDon.ChiTiet && (
              <table className="w-full text-xs mb-3">
                <thead><tr className="text-slate-500 border-b border-slate-100">
                  <th className="text-left pb-1">Gói dịch vụ</th>
                  <th className="text-right pb-1">SL</th>
                  <th className="text-right pb-1">Thành tiền</th>
                </tr></thead>
                <tbody>
                  {hoaDon.ChiTiet.map((d, i) => (
                    <tr key={i} className="border-b border-slate-50">
                      <td className="py-1">{d.TenHang}</td>
                      <td className="text-right">{d.SoLuong}</td>
                      <td className="text-right font-semibold">{formatVND(d.ThanhTienDong)}</td>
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
            {hoaDon.DiemCong != null && (
              <div className="text-xs text-emerald-600 font-semibold mb-2">Điểm tích lũy: +{Number(hoaDon.DiemCong).toLocaleString('vi-VN')}</div>
            )}
            {hoaDon.DangKyMoi?.length > 0 && (
              <div className="border-t border-slate-100 pt-2">
                <div className="text-xs font-semibold text-slate-600 mb-1">Gói đã kích hoạt</div>
                {hoaDon.DangKyMoi.map(dk => (
                  <div key={dk.MaDK} className="text-xs text-slate-600">
                    {dk.TenGoi}: {ngayVN(dk.NgayBatDau)}{dk.NgayHetHan ? ` – ${ngayVN(dk.NgayHetHan)}` : ''}{dk.SoBuoiTong ? ` · ${dk.SoBuoiTong} buổi` : ''}
                  </div>
                ))}
              </div>
            )}
          </div>
        )}

        {hoiVien && (
          <div className="card p-5">
            <div className="flex items-center gap-2 mb-3">
              <FileText className="w-4 h-4 text-accent" />
              <h3 className="text-sm font-bold text-slate-700">Hóa đơn gần đây</h3>
              <RefreshButton className="ml-auto" onClick={() => taiHoaDonHoiVien(hoiVien)} loading={taiHoaDon} />
            </div>
            {dsHoaDon.length === 0
              ? <div className="text-xs text-slate-500">{taiHoaDon ? 'Đang tải...' : 'Chưa có hóa đơn.'}</div>
              : (
                <CompactList items={dsHoaDon} label="Tìm hóa đơn gần đây" placeholder="Thông tin hóa đơn...">{visibleRows => (<table className="w-full text-xs">
                  <thead><tr className="text-slate-500 border-b border-slate-100">
                    <th className="text-left pb-1">Số HĐ</th>
                    <th className="text-left pb-1">Ngày lập</th>
                    <th className="text-right pb-1">Thành tiền</th>
                    <th className="text-left pb-1 pl-2">Voucher</th>
                    <th />
                  </tr></thead>
                  <tbody>
                    {visibleRows.map(hd => (
                      <tr key={hd.MaHD} className={`border-b border-slate-50 ${hoaDon?.MaHD === hd.MaHD ? 'bg-accent-light' : ''}`}>
                        <td className="py-1 font-mono">#{hd.MaHD}</td>
                        <td>{ngayVN(hd.NgayLapVN)}</td>
                        <td className="text-right font-semibold">{formatVND(hd.ThanhTien)}</td>
                        <td className="pl-2 truncate max-w-[8rem]">{hd.MaDoi != null ? (hd.TenVoucher || 'Có') : '—'}</td>
                        <td className="text-right">
                          <button type="button" className="text-accent hover:underline" onClick={() => moHoaDon(hd.MaHD)}>Mở</button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>)}</CompactList>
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
