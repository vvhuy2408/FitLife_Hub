import React, { useState, useEffect, useRef, useMemo } from 'react'
import { Search, ShoppingCart, Tag, CreditCard, CheckCircle, User, FileText, AlertTriangle, RefreshCw } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import HuyConnection from '../HuyConnection'
import { useHuySession } from '../huy-session'
import { timHoiVien, danhSachGoiBan, voucherDungDuoc, lapHoaDon, danhSachGiaHan, xemHoaDon, hoaDonCuaHoiVien, USE_MOCK } from './api'

// Màn bán gói tại quầy (Quyên, KB3). Nối API /api/ban-goi → sp_LapHoaDonGoi.
// Chi nhánh và lễ tân lập hóa đơn lấy từ token đã kết nối, không nhập trên form.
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

function formatVND(n) {
  return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Number(n) || 0)
}

export default function BanGoiPage() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const session = useHuySession()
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

  async function handleSearch() {
    const q = searchQ.trim()
    if (q.length < 2) { addToast({ type: 'warning', message: 'Nhập ít nhất 2 ký tự để tìm hội viên.' }); return }
    setLoading(true)
    const t0 = Date.now()
    try {
      const r = await timHoiVien(q)
      setApiLatency(Date.now() - t0)
      const ds = r.data || []
      setKetQuaTim(ds)
      if (ds.length === 1) await chonHoiVien(ds[0])
      else {
        hvHienTai.current = null
        setHoiVien(null); setGoiChon([]); setVouChon(null); setVouchers([]); setDsGiaHan([]); setDsHoaDon([])
      }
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
  // - Mua mới: sp_TaoDangKyGoi bắt đầu từ hôm nay kể cả khi còn Trọn gói, nên cảnh báo dùng Gia hạn.
  const batDauDuKien = !coTronChon ? null
    : tab === 'GiaHan' ? (!dkChon ? null : dkChon.ConHieuLuc ? ngayKeTiep(dkChon.NgayHetHan) : 'HOM_NAY')
    : tab === 'MuaMoi' ? (tronDen ? 'NEN_GIA_HAN' : 'HOM_NAY') : null
  // Gia hạn và vé Spa: đúng 1 gói, số lượng 1 (52608, 59215).
  const motGoi = tab !== 'MuaMoi'

  function toggleGoiChon(goi) {
    setGoiChon(prev => {
      if (prev.find(g => g.MaGoi === goi.MaGoi)) return prev.filter(g => g.MaGoi !== goi.MaGoi)
      return motGoi ? [{ ...goi, SoLuong: 1 }] : [...prev, { ...goi, SoLuong: 1 }]
    })
  }

  function changeSoLuong(maGoi, delta) {
    setGoiChon(prev => prev.map(g => g.MaGoi === maGoi ? { ...g, SoLuong: Math.min(100, Math.max(1, g.SoLuong + delta)) } : g))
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

  async function handleThanhToan() {
    if (paid.current) return
    if (!hoiVien || goiChon.length === 0) {
      addToast({ type: 'warning', title: 'Chưa đủ thông tin', message: 'Chọn hội viên và ít nhất một gói.' }); return
    }
    if (tab === 'GiaHan' && !maDKGiaHan) {
      addToast({ type: 'warning', title: 'Chưa chọn đăng ký', message: 'Chọn đăng ký cần gia hạn.' }); return
    }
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
      setHoaDon(r.data); setGoiChon([]); setVouChon(null); setMaDKGiaHan(null)
      addToast({ type: r.data.CanhBao ? 'warning' : 'success', title: 'Thanh toán thành công',
        message: r.data.CanhBao || `Hóa đơn #${r.data.MaHD}, tạo ${r.data.SoDangKyTao ?? 0} đăng ký, +${r.data.DiemCong ?? 0} điểm.` })
      taiDuLieuHoiVien(hoiVien).catch(() => {})
      taiHoaDonHoiVien(hoiVien)
    } catch (e) {
      if (e.uncertain) {
        addToast({ type: 'warning', title: 'Chưa rõ kết quả thanh toán', code: e.code,
          message: 'Không nhận được phản hồi. Xem mục "Hóa đơn gần đây" (bấm Tải lại) trước khi thanh toán lại.' })
        taiHoaDonHoiVien(hoiVien)
      }
      else showError(e, 'Không lập được hóa đơn')
      if (VOUCHER_ERRORS.includes(e.code)) {
        setVouChon(null)
        voucherDungDuoc(hoiVien.MaHV).then(v => setVouchers(v.data || [])).catch(() => {})
      }
    } finally { paid.current = false; setPaying(false) }
  }

  async function moHoaDon(maHD) {
    try {
      const r = await xemHoaDon(maHD)
      if (r.data) setHoaDon(r.data)
    } catch (e) { showError(e, 'Không xem được hóa đơn') }
  }

  async function handleTraHoaDon(event) {
    event.preventDefault()
    if (!/^[1-9]\d{0,9}$/.test(maHDTra.trim())) { addToast({ type: 'warning', message: 'Mã hóa đơn phải là số nguyên dương.' }); return }
    await moHoaDon(Number(maHDTra.trim()))
  }

  if (!isLeTan) {
    return (
      <div className="flex flex-col gap-4 max-w-2xl">
        <HuyConnection />
        {connected && (
          <div className="card p-4 text-sm text-amber-700">
            Màn bán gói chỉ dành cho lễ tân. Hãy kết nối bằng token lễ tân đang công tác tại chi nhánh.
          </div>
        )}
      </div>
    )
  }

  return (
    <div className="flex flex-col gap-4 h-full">
      <HuyConnection />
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

          {ketQuaTim.length > 1 && (
            <div className="mt-3 border border-slate-200 rounded-xl overflow-hidden">
              {ketQuaTim.map(hv => (
                <button key={hv.MaHV} onClick={() => chonHoiVien(hv)}
                  className={`w-full text-left px-3 py-2 text-sm border-b border-slate-100 last:border-b-0 hover:bg-slate-50
                    ${hoiVien?.MaHV === hv.MaHV ? 'bg-accent-light' : ''}`}>
                  <span className="font-semibold">{hv.HoTen}</span> · {hv.SDT} · {hv.ChiNhanhDangKy}
                  <span className="text-xs text-slate-400 font-mono ml-2">MaHV {hv.MaHV}</span>
                </button>
              ))}
            </div>
          )}

          {hoiVien && (
            <div className="mt-3 p-4 rounded-xl bg-accent-light border border-accent/30">
              <div className="flex items-start justify-between">
                <div>
                  <div className="font-bold text-slate-800 text-base">{hoiVien.HoTen}</div>
                  <div className="text-sm text-slate-600">SĐT: {hoiVien.SDT} · Chi nhánh đăng ký: {hoiVien.ChiNhanhDangKy}</div>
                  <div className="flex gap-2 mt-2 flex-wrap">
                    <span className="badge bg-yellow-100 text-yellow-700">Hạng {hoiVien.TenHang || '—'}</span>
                    <span className="badge bg-blue-100 text-blue-700">{hoiVien.DiemHienTai ?? 0} điểm</span>
                    <span className={`badge ${hoiVien.CoTheHoatDong ? 'bg-emerald-100 text-emerald-700' : 'bg-red-100 text-red-700'}`}>
                      {hoiVien.CoTheHoatDong ? 'Thẻ đang hoạt động' : 'Không có thẻ hoạt động'}
                    </span>
                  </div>
                </div>
                <div className="text-xs text-slate-400 font-mono">MaHV: {hoiVien.MaHV}</div>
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
              <label className="label">Chọn đăng ký cần gia hạn</label>
              {!hoiVien && <div className="text-sm text-slate-500">Chọn hội viên trước.</div>}
              {hoiVien && nhomGiaHan.length === 0 && <div className="text-sm text-slate-500">Hội viên chưa có Trọn gói/PT để gia hạn.</div>}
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
                            ? <>Từ {dk.NgayBatDau}{dk.ChuaBatDau ? ' (chưa bắt đầu)' : ''} · <span className="font-semibold text-emerald-700">Hết hạn {dk.NgayHetHan}</span> · Còn hiệu lực</>
                            : <>Từ {dk.NgayBatDau} · Hết hạn {dk.NgayHetHan} · Hết hiệu lực</>)
                          : <>Từ {dk.NgayBatDau} · Còn {dk.SoBuoiConLai ?? 0}/{dk.SoBuoiTong ?? '—'} buổi · {dk.ConHieuLuc ? 'Còn hiệu lực' : 'Hết hiệu lực'}</>}
                      </div>
                    </div>
                    <span className="text-xs font-mono text-slate-400">MaDK: {dk.MaDKHienThi}</span>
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
          {motGoi && <div className="text-xs text-slate-500 mb-2">{tab === 'GiaHan' ? 'Gia hạn: chọn đúng 1 gói cùng loại với đăng ký.' : 'Mỗi vé Spa lẻ lập một hóa đơn riêng.'}</div>}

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
                      goi.LoaiGoi === 'GoiPT' ? 'bg-orange-100 text-orange-700' :
                      'bg-purple-100 text-purple-700'}`}
                    >
                      {LOAI_GOI_LABEL[goi.LoaiGoi] || goi.LoaiGoi}
                    </span>
                  </div>
                  <div className="text-xs text-slate-500 mb-1">
                    {goi.ThoiHanThang ? `${goi.ThoiHanThang} tháng` : ''}
                    {goi.SoBuoiPT ? ` · ${goi.SoBuoiPT} buổi PT` : ''}
                    <span className="font-mono text-slate-400 ml-1">· MaGoi {goi.MaGoi}</span>
                  </div>
                  <div className="text-accent font-bold text-base">{formatVND(goi.GiaTien)}</div>
                  {sel && !motGoi && (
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

          {/* Thông tin phiên: lấy từ token, không cho sửa */}
          <div className="text-xs text-slate-500 space-y-1">
            <div>Kênh: <span className="font-semibold text-slate-700">Tại quầy</span></div>
            <div>Chi nhánh: <span className="font-semibold text-slate-700">MaCN {account?.MaCN} — {account?.TenCN}</span></div>
            <div>Lễ tân: <span className="font-semibold text-slate-700">MaNV {account?.MaNV} — {account?.HoTen || account?.name}</span></div>
          </div>

          {goiChon.length > 0 && (
            <div className="border border-slate-200 rounded-xl overflow-hidden">
              {goiChon.map(g => (
                <div key={g.MaGoi} className="flex items-center justify-between px-3 py-2.5 border-b border-slate-100 last:border-b-0">
                  <div className="text-sm text-slate-700 flex-1 truncate">{g.TenGoi} × {g.SoLuong}</div>
                  <div className="text-sm font-semibold text-slate-800 ml-2">{formatVND(Number(g.GiaTien) * g.SoLuong)}</div>
                </div>
              ))}
            </div>
          )}

          <div>
            <label className="label flex items-center gap-1">
              <Tag className="w-3 h-3" /> Áp dụng voucher
              {hoiVien && <span className="font-normal text-slate-400">({vouchers.length} dùng được)</span>}
            </label>
            <select className="input-field"
              value={vouChon?.MaDoi || ''}
              onChange={e => setVouChon(vouchers.find(v => v.MaDoi === Number(e.target.value)) || null)}
              disabled={!hoiVien}
            >
              <option value="">— Không dùng voucher —</option>
              {vouchers.map(v => (
                <option key={v.MaDoi} value={v.MaDoi}>
                  {v.TenUuDai} (−{formatVND(v.GiaTriGiam)}, HH: {v.HanSuDung})
                </option>
              ))}
            </select>
            {hoiVien && vouchers.length === 0 && (
              <div className="text-xs text-slate-500 mt-1">Hội viên chưa có voucher còn hạn và chưa dùng.</div>
            )}
            {vouChon && (
              <div className="text-xs text-slate-500 mt-1">Hạn dùng {vouChon.HanSuDung} · MaDoi {vouChon.MaDoi} · mỗi voucher chỉ dùng cho một hóa đơn.</div>
            )}
            {voucherVuotTien && (
              <div className="text-xs text-amber-700 bg-amber-50 border border-amber-200 rounded-lg px-3 py-2 mt-2 flex gap-1.5">
                <AlertTriangle className="w-3.5 h-3.5 shrink-0 mt-0.5" />
                <span>Voucher {formatVND(vouChon.GiaTriGiam)} lớn hơn tiền hàng: chỉ giảm {formatVND(tongTien)}, phần dư không hoàn lại và voucher không dùng lại được.</span>
              </div>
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
                ? 'Trọn gói mới bắt đầu từ hôm nay.'
                : batDauDuKien === 'NEN_GIA_HAN'
                ? <span className="text-amber-700">Hội viên còn Trọn gói đến {tronDen}. Mua mới sẽ bắt đầu từ hôm nay và trùng thời gian với gói cũ; hãy dùng tab <span className="font-semibold">Gia hạn</span> để nối tiếp.</span>
                : <>Hội viên còn Trọn gói đến {dkChon?.NgayHetHan}. Trọn gói mới dự kiến bắt đầu từ <span className="font-semibold">{batDauDuKien}</span>.</>}
            </div>
          )}

          <div className="bg-slate-50 rounded-xl p-4 space-y-1.5 text-sm">
            <div className="flex justify-between text-slate-600"><span>Tổng tiền</span><span>{formatVND(tongTien)}</span></div>
            <div className="flex justify-between text-red-500"><span>Giảm giá</span><span>−{formatVND(giamGia)}</span></div>
            <div className="flex justify-between font-bold text-slate-800 text-base border-t border-slate-200 pt-2">
              <span>Khách phải trả (tạm tính)</span><span className="text-accent">{formatVND(thanhTien)}</span>
            </div>
          </div>

          <button
            className="btn-primary w-full py-3 text-base"
            onClick={handleThanhToan}
            disabled={paying || !hoiVien || goiChon.length === 0 || (tab === 'GiaHan' && !maDKGiaHan)}
          >
            {paying ? 'Đang xử lý...' : 'Thanh toán'}
          </button>

          <form onSubmit={handleTraHoaDon} className="flex gap-2">
            <input className="input-field flex-1" placeholder="Xem lại hóa đơn theo mã" value={maHDTra}
              onChange={e => setMaHDTra(e.target.value)} />
            <button type="submit" className="btn-secondary flex items-center gap-1"><FileText className="w-4 h-4" />Xem</button>
          </form>
        </div>

        {hoaDon && (
          <div className="card p-5 border-accent">
            <div className="flex items-center gap-2 mb-3">
              <CheckCircle className="w-5 h-5 text-accent" />
              <h3 className="font-bold text-slate-800">Hóa đơn #{hoaDon.MaHD}</h3>
              <span className="text-xs text-slate-400 ml-auto">{hoaDon.NgayLapVN}</span>
            </div>
            {hoaDon.CanhBao && <div className="text-xs text-amber-700 mb-2">{hoaDon.CanhBao}</div>}
            {hoaDon.HoiVien && (
              <div className="text-xs text-slate-500 mb-2">
                {hoaDon.HoiVien} · {hoaDon.TenCN} · Lập bởi {hoaDon.NguoiLap || '—'} · {PT_METHOD_LABEL[hoaDon.PhuongThucTT] || hoaDon.PhuongThucTT}
              </div>
            )}
            {hoaDon.ChiTiet && (
              <table className="w-full text-xs mb-3">
                <thead><tr className="text-slate-500 border-b border-slate-100">
                  <th className="text-left pb-1">Hàng hóa</th>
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
                <div className="flex justify-between"><span>Tổng tiền</span><span>{formatVND(hoaDon.TongTien)}</span></div>
                <div className="flex justify-between text-red-500"><span>Giảm giá</span><span>−{formatVND(hoaDon.GiamGia)}</span></div>
                {hoaDon.MaDoi != null && (
                  <div className="text-slate-500">
                    Voucher: {hoaDon.TenVoucher || 'Lượt đổi'} · MaDoi {hoaDon.MaDoi}
                    {hoaDon.GiaTriVoucher != null && <> · giá trị {formatVND(hoaDon.GiaTriVoucher)}</>}
                    {hoaDon.GiaTriVoucher != null && Number(hoaDon.GiaTriVoucher) > Number(hoaDon.GiamGia) && <> (chỉ giảm bằng tiền hàng)</>}
                  </div>
                )}
              </div>
            )}
            <div className="flex justify-between font-bold text-slate-800 mb-2">
              <span>Thành tiền</span><span className="text-accent">{formatVND(hoaDon.ThanhTien)}</span>
            </div>
            <div className="text-xs text-emerald-600 font-semibold mb-2">+{hoaDon.DiemCong ?? 0} điểm tích lũy (hạng được xét lúc 00:00)</div>
            {hoaDon.DangKyMoi?.length > 0 && (
              <div className="border-t border-slate-100 pt-2">
                <div className="text-xs font-semibold text-slate-600 mb-1">Đăng ký gói tạo ra (dùng để check-in)</div>
                {hoaDon.DangKyMoi.map(dk => (
                  <div key={dk.MaDK} className="text-xs text-slate-600">
                    <span className="font-mono">MaDK {dk.MaDK}</span> · {dk.TenGoi} · từ {dk.NgayBatDau}
                    {dk.NgayHetHan ? ` đến ${dk.NgayHetHan}` : ''}{dk.SoBuoiTong ? ` · ${dk.SoBuoiTong} buổi` : ''}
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
              <h3 className="text-sm font-bold text-slate-700">Hóa đơn gần đây tại chi nhánh</h3>
              <button type="button" className="ml-auto text-xs text-accent flex items-center gap-1 disabled:opacity-50"
                onClick={() => taiHoaDonHoiVien(hoiVien)} disabled={taiHoaDon}>
                <RefreshCw className="w-3 h-3" />{taiHoaDon ? 'Đang tải...' : 'Tải lại'}
              </button>
            </div>
            {dsHoaDon.length === 0
              ? <div className="text-xs text-slate-500">{taiHoaDon ? 'Đang tải hóa đơn...' : 'Hội viên chưa có hóa đơn tại chi nhánh này.'}</div>
              : (
                <table className="w-full text-xs">
                  <thead><tr className="text-slate-500 border-b border-slate-100">
                    <th className="text-left pb-1">Mã HĐ</th>
                    <th className="text-left pb-1">Ngày lập</th>
                    <th className="text-right pb-1">Thành tiền</th>
                    <th className="text-left pb-1 pl-2">Voucher</th>
                    <th />
                  </tr></thead>
                  <tbody>
                    {dsHoaDon.map(hd => (
                      <tr key={hd.MaHD} className={`border-b border-slate-50 ${hoaDon?.MaHD === hd.MaHD ? 'bg-accent-light' : ''}`}>
                        <td className="py-1 font-mono">#{hd.MaHD}</td>
                        <td>{hd.NgayLapVN}</td>
                        <td className="text-right font-semibold">{formatVND(hd.ThanhTien)}</td>
                        <td className="pl-2 truncate max-w-[8rem]">{hd.MaDoi != null ? (hd.TenVoucher || `MaDoi ${hd.MaDoi}`) : '—'}</td>
                        <td className="text-right">
                          <button type="button" className="text-accent hover:underline" onClick={() => moHoaDon(hd.MaHD)}>Mở</button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              )}
          </div>
        )}
      </div>
      </div>
    </div>
  )
}
