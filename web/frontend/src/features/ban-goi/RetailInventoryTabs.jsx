import DateInput from '../../components/DateInput'
import CompactList from '../../components/CompactList'
import { formatDateTime } from '../../utils/formatDate'
import React, { useState, useEffect, useMemo } from 'react'
import { ShoppingBag, Boxes, ClipboardPlus, AlertTriangle, Plus, Trash2, CheckCircle, Search } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { MOCK_HV_DANH_SACH } from '../../mock'
import HuyConnection from '../HuyConnection'
import { useHuySession } from '../huy-session'
import { traCuuTonKho, lapPhieuKho, baoCaoTonKho, traCuuPhieuKho } from '../ban-le/api'

function formatVND(n) {
  return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n || 0)
}

/** CN11 — Lập hóa đơn bán lẻ & Tra cứu tồn kho chi nhánh */
export function BanLeVaTonKhoTab({ tonKho, setTonKho }) {
  const { addToast, currentAccount } = useApp()
  const [danhMuc, setDanhMuc] = useState('Tất cả')
  const [khachHang, setKhachHang] = useState('') // '' = Khách vãng lai
  const [gioHang, setGioHang] = useState([])
  const [hoaDonMoi, setHoaDonMoi] = useState(null)

  const dsLoc = tonKho.filter(sp => danhMuc === 'Tất cả' || sp.TenDanhMuc === danhMuc)

  function themVaoGio(sp) {
    if (sp.SoLuongTon <= 0) {
      addToast({ type: 'error', message: `${sp.TenSP} đã hết hàng tại chi nhánh.` })
      return
    }
    setGioHang(prev => {
      const ex = prev.find(x => x.MaSP === sp.MaSP)
      if (ex) {
        if (ex.SoLuong >= sp.SoLuongTon) {
          addToast({ type: 'warning', message: 'Vượt quá số lượng tồn kho hiện tại.' })
          return prev
        }
        return prev.map(x => x.MaSP === sp.MaSP ? { ...x, SoLuong: x.SoLuong + 1 } : x)
      }
      return [...prev, { ...sp, SoLuong: 1 }]
    })
  }

  function handleLapHoaDon() {
    if (gioHang.length === 0) {
      addToast({ type: 'warning', message: 'Vui lòng chọn ít nhất 1 sản phẩm.' })
      return
    }
    const tongTien = gioHang.reduce((s, x) => s + x.GiaBan * x.SoLuong, 0)
    // Trừ tồn kho demo (BR-CN11-03)
    setTonKho(prev => prev.map(sp => {
      const item = gioHang.find(x => x.MaSP === sp.MaSP)
      return item ? { ...sp, SoLuongTon: Math.max(0, sp.SoLuongTon - item.SoLuong) } : sp
    }))
    setHoaDonMoi({
      MaHD: Math.floor(10000 + Math.random() * 90000),
      KhachHang: khachHang ? MOCK_HV_DANH_SACH.find(h => h.MaHV === Number(khachHang))?.HoTen : 'Khách vãng lai',
      TongTien: tongTien,
      SoMatHang: gioHang.length,
    })
    setGioHang([])
    addToast({ type: 'success', title: 'Lập hóa đơn bán lẻ thành công', message: `Đã trừ tồn kho tại ${currentAccount.TenCN}.` })
  }

  const tongTien = gioHang.reduce((s, x) => s + x.GiaBan * x.SoLuong, 0)

  return (
    <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
      <div className="lg:col-span-2 card p-5 space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
            <ShoppingBag className="w-4 h-4 text-accent" /> Sản phẩm & Tồn kho ({currentAccount.TenCN})
          </h3>
          <div className="flex gap-1">
            {['Tất cả', 'Thực phẩm bổ sung', 'Phụ kiện tập luyện'].map(dm => (
              <button key={dm} onClick={() => setDanhMuc(dm)}
                className={`tab-btn text-xs py-1 px-2.5 ${danhMuc === dm ? 'active' : ''}`}>{dm}</button>
            ))}
          </div>
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
          {dsLoc.map(sp => (
            <div key={sp.MaSP} className="p-3 rounded-xl border border-slate-200 flex justify-between items-center">
              <div>
                <div className="font-semibold text-sm text-slate-800">{sp.TenSP}</div>
                <div className="text-xs text-slate-500">{sp.TenDanhMuc} · Tồn: <b className={sp.SoLuongTon <= sp.MucCanhBao ? 'text-red-600' : 'text-emerald-600'}>{sp.SoLuongTon} {sp.DonVi}</b></div>
                <div className="text-sm font-bold text-accent mt-1">{formatVND(sp.GiaBan)}</div>
              </div>
              <button onClick={() => themVaoGio(sp)} className="btn-primary text-xs px-3 py-1.5" disabled={sp.SoLuongTon <= 0}>
                + Thêm
              </button>
            </div>
          ))}
        </div>
      </div>

      <div className="card p-5 space-y-4">
        <h3 className="font-bold text-slate-800 text-sm">Hóa đơn bán lẻ</h3>
        <div>
          <label className="label">Đối tượng mua</label>
          <select className="input-field" value={khachHang} onChange={e => setKhachHang(e.target.value)}>
            <option value="">Khách vãng lai (không tích điểm)</option>
            {MOCK_HV_DANH_SACH.map(hv => <option key={hv.MaHV} value={hv.MaHV}>{hv.HoTen} ({hv.SDT})</option>)}
          </select>
        </div>
        <div className="space-y-2 max-h-56 overflow-y-auto">
          {gioHang.length === 0 ? (
            <p className="text-xs text-slate-400 text-center py-6">Chưa có sản phẩm nào trong giỏ.</p>
          ) : gioHang.map(item => (
            <div key={item.MaSP} className="flex justify-between items-center text-xs p-2 bg-slate-50 rounded">
              <div>
                <div className="font-semibold">{item.TenSP}</div>
                <div className="text-slate-500">{item.SoLuong} x {formatVND(item.GiaBan)}</div>
              </div>
              <button onClick={() => setGioHang(g => g.filter(x => x.MaSP !== item.MaSP))} className="text-red-500">
                <Trash2 className="w-3.5 h-3.5" />
              </button>
            </div>
          ))}
        </div>
        <div className="border-t pt-3 flex justify-between font-bold text-sm">
          <span>Tổng cộng</span>
          <span className="text-accent">{formatVND(tongTien)}</span>
        </div>
        <button onClick={handleLapHoaDon} className="btn-primary w-full" disabled={gioHang.length === 0}>
          Thanh toán & Trừ tồn kho
        </button>
        {hoaDonMoi && (
          <div className="p-3 rounded-lg bg-emerald-50 border border-emerald-200 text-xs text-emerald-800">
            <div className="font-bold flex items-center gap-1"><CheckCircle className="w-3.5 h-3.5" /> Đã xuất HĐ #{hoaDonMoi.MaHD}</div>
            <div>Khách: {hoaDonMoi.KhachHang} · Tổng: {formatVND(hoaDonMoi.TongTien)}</div>
          </div>
        )}
      </div>
    </div>
  )
}


// ── CN17 — Lập phiếu nhập kho / điều chỉnh tồn kho (Quyên) ──
// Nối API POST /api/ban-le/phieu-kho → sp_LapPhieuKho. Chi nhánh và người lập lấy từ phiên đăng nhập.
// Sau khi ghi phiếu thì tải lại tồn từ sp_TraCuuTonKho; lỗi SQL (59612 thiếu lý do, 59622 tồn âm...) hiện nguyên văn đã dịch.
const LOAI_PHIEU_LABEL = { Nhap: 'Nhập kho', DieuChinh: 'Điều chỉnh' }

// 59622 trả "MaSP 5 còn 2, giảm 4": đổi mã sang tên sản phẩm cho người lập phiếu đọc.
export function moTaLoiKho(message, tenTheoMa) {
  return String(message || '').replace(/MaSP (\d+)/g, (m, ma) => tenTheoMa[ma] || `Sản phẩm #${ma}`)
}

// Ngày theo máy người dùng dạng YYYY-MM-DD (ô <DateInput >).
function ngayISO(d) {
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}
// 'YYYY-MM-DD HH:mm' (giờ Việt Nam từ SQL) → 'DD/MM/YYYY HH:mm'.
function hienNgayGio(s) {
  return formatDateTime(s, '')
}
// Bộ lọc trống: chỉ tra cứu khi người dùng bấm "Tra cứu" (ngày trống thì SQL lấy 30 ngày gần nhất).
function locMacDinh() {
  return { tuNgay: '', denNgay: '', loaiPhieu: '', maPhieu: '' }
}
const PHIEU_MOI_TRANG = 5

export function NhapDieuChinhKhoTab() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const session = useHuySession()
  const connected = session?.account.id === currentAccount.id
  const account = session?.account
  const isNV = connected && account?.role === 'NhanVienBanHang'
  const dataKey = `${currentAccount.id}-${session?.generation ?? 0}`

  const [tonKho, setTonKho] = useState([])
  const [taiTon, setTaiTon] = useState(false)
  const [loaiPhieu, setLoaiPhieu] = useState('Nhap')
  const [lyDo, setLyDo] = useState('')
  const [dongPhieu, setDongPhieu] = useState([])   // [{ MaSP, SoLuong: chuỗi trong ô nhập }]
  const [vuaGhi, setVuaGhi] = useState(null)        // phiếu vừa ghi, kèm tồn trước/sau do sp_LapPhieuKho trả
  const [locPhieu, setLocPhieu] = useState(locMacDinh)
  const [dsPhieu, setDsPhieu] = useState(null)      // kết quả sp_TraCuuPhieuKho; null = chưa tra cứu
  const [trang, setTrang] = useState(1)
  const [taiPhieu, setTaiPhieu] = useState(false)
  const [moPhieu, setMoPhieu] = useState(null)      // MaPhieu đang mở chi tiết
  const [loi, setLoi] = useState(null)              // { code, message } lỗi gần nhất từ API
  const [dangGhi, setDangGhi] = useState(false)

  async function taiTonKho(options) {
    setTaiTon(true)
    const t0 = Date.now()
    try {
      const r = await traCuuTonKho({}, options)
      setApiLatency?.(Date.now() - t0)
      const ds = r.data || []
      setTonKho(ds)
      return ds
    } finally { setTaiTon(false) }
  }

  async function taiDsPhieu(loc = locPhieu, options) {
    setTaiPhieu(true)
    try {
      const r = await traCuuPhieuKho(loc, options)
      setDsPhieu(r.data || [])
      setTrang(1)
    } catch (e) {
      if (options?.signal?.aborted) return
      setDsPhieu(null)
      addToast({ type: 'error', title: 'Không tra cứu được phiếu kho', message: e.message, code: e.code })
    } finally { setTaiPhieu(false) }
  }

  useEffect(() => {
    const controller = new AbortController()
    const loc = locMacDinh()
    setTonKho([]); setDongPhieu([]); setVuaGhi(null); setDsPhieu(null); setTrang(1); setMoPhieu(null); setLocPhieu(loc)
    setLoi(null); setLyDo(''); setLoaiPhieu('Nhap')
    if (!isNV) return () => controller.abort()
    taiTonKho({ signal: controller.signal })
      .then(ds => { if (ds.length) setDongPhieu([{ MaSP: ds[0].MaSP, SoLuong: '' }]) })
      .catch(e => { if (!controller.signal.aborted) addToast({ type: 'error', title: 'Không tải được tồn kho', message: e.message, code: e.code }) })
    return () => controller.abort()
  }, [dataKey, isNV])

  const tonTheoMa = useMemo(() => Object.fromEntries(tonKho.map(sp => [sp.MaSP, Number(sp.SoLuongTon) || 0])), [tonKho])
  const tenTheoMa = useMemo(() => Object.fromEntries(tonKho.map(sp => [sp.MaSP, sp.TenSP])), [tonKho])

  function themDong() {
    const chon = new Set(dongPhieu.map(d => Number(d.MaSP)))
    const conLai = tonKho.find(sp => !chon.has(sp.MaSP))
    if (!conLai) {
      addToast({ type: 'warning', message: 'Mỗi sản phẩm chỉ xuất hiện 1 dòng trong phiếu.' })
      return
    }
    setDongPhieu(prev => [...prev, { MaSP: conLai.MaSP, SoLuong: '' }])
  }
  const suaDong = (idx, patch) => setDongPhieu(prev => prev.map((x, i) => i === idx ? { ...x, ...patch } : x))

  async function handleLuuPhieu(e) {
    e.preventDefault()
    if (dangGhi) return
    setLoi(null)
    const payload = {
      loaiPhieu,
      ...(lyDo.trim() ? { lyDo: lyDo.trim() } : {}),
      danhSach: dongPhieu.map(d => ({ maSP: Number(d.MaSP), soLuong: d.SoLuong === '' ? NaN : Number(d.SoLuong) })),
    }
    if (payload.danhSach.some(d => !Number.isInteger(d.soLuong))) {
      setLoi({ code: 'VALIDATION', message: 'Nhập số lượng nguyên cho mọi dòng.' })
      return
    }
    setDangGhi(true)
    try {
      const r = await lapPhieuKho(payload)
      const phieu = r.data
      setVuaGhi(phieu)
      if (dsPhieu !== null) taiDsPhieu()   // đã tra cứu thì làm mới kết quả theo bộ lọc hiện tại
      addToast({ type: 'success', message: `Đã ghi phiếu ${LOAI_PHIEU_LABEL[loaiPhieu].toLowerCase()} #${phieu.MaPhieu}.` })
      setLyDo('')
      const ds = await taiTonKho().catch(() => null)
      setDongPhieu([{ MaSP: (ds || tonKho)[0]?.MaSP, SoLuong: '' }])
    } catch (err) {
      const message = moTaLoiKho(err.message, tenTheoMa)
      setLoi({ code: err.code, message })
      addToast({ type: 'error', title: 'Không ghi được phiếu kho', message, code: err.code })
      if (['59619', '59622', '59623'].includes(String(err.code))) taiTonKho().catch(() => {})
    } finally { setDangGhi(false) }
  }

  if (!isNV) {
    return (
      <div className="flex flex-col gap-4 max-w-2xl">
        <HuyConnection />
        {connected && <div className="card p-4 text-sm text-amber-700">Chức năng này dành cho nhân viên bán hàng.</div>}
      </div>
    )
  }

  return (
    <div className="flex flex-col gap-4">
      <HuyConnection />
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <form onSubmit={handleLuuPhieu} className="card p-5 space-y-4">
          <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
            <ClipboardPlus className="w-4 h-4 text-accent" /> Lập phiếu nhập kho / điều chỉnh tồn kho
          </h3>
          <p className="text-xs text-slate-500">Chi nhánh: <b>{account?.TenCN}</b> · Người lập: <b>{account?.HoTen || account?.name}</b></p>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="label" htmlFor="stock-kind">Loại phiếu</label>
              <select id="stock-kind" className="input-field" value={loaiPhieu} onChange={e => { setLoaiPhieu(e.target.value); setLoi(null) }}>
                <option value="Nhap">Nhập kho (+)</option>
                <option value="DieuChinh">Điều chỉnh (+/-)</option>
              </select>
            </div>
            <div>
              <label className="label" htmlFor="stock-reason">Lý do {loaiPhieu === 'DieuChinh' ? '*' : ''}</label>
              <input id="stock-reason" className="input-field" maxLength={255} placeholder="Nhập lô mới / Kiểm kê..." value={lyDo} onChange={e => setLyDo(e.target.value)} />
            </div>
          </div>

          <div className="space-y-2">
            <div className="flex justify-between items-center">
              <span className="label mb-0">Chi tiết sản phẩm {loaiPhieu === 'DieuChinh' && <span className="text-slate-400 font-normal">(số âm = giảm tồn)</span>}</span>
              <button type="button" onClick={themDong} className="text-xs text-accent font-semibold flex items-center gap-1">
                <Plus className="w-3.5 h-3.5" /> Thêm dòng
              </button>
            </div>
            {taiTon && !tonKho.length && <p className="text-xs text-slate-400">Đang tải tồn kho...</p>}
            {dongPhieu.map((d, idx) => {
              const ton = tonTheoMa[d.MaSP] ?? 0
              const sl = Number(d.SoLuong)
              const tonSau = d.SoLuong === '' || !Number.isFinite(sl) ? null : ton + sl
              return (
                <div key={idx} className="flex gap-2 items-center">
                  <select className="input-field flex-1" aria-label={`Sản phẩm dòng ${idx + 1}`} value={d.MaSP}
                    onChange={e => suaDong(idx, { MaSP: Number(e.target.value) })}>
                    {tonKho.map(sp => <option key={sp.MaSP} value={sp.MaSP}>{sp.TenSP} (Tồn: {sp.SoLuongTon})</option>)}
                  </select>
                  <input type="number" step="1" className="input-field w-24" aria-label={`Số lượng dòng ${idx + 1}`}
                    placeholder={loaiPhieu === 'Nhap' ? 'SL' : '±SL'} value={d.SoLuong}
                    onChange={e => suaDong(idx, { SoLuong: e.target.value })} />
                  <span className={`text-xs w-16 text-right ${tonSau !== null && tonSau < 0 ? 'text-red-600 font-bold' : 'text-slate-500'}`}>
                    {tonSau === null ? '' : `→ ${tonSau}`}
                  </span>
                  {dongPhieu.length > 1 && (
                    <button type="button" aria-label={`Xóa dòng ${idx + 1}`} onClick={() => setDongPhieu(prev => prev.filter((_, i) => i !== idx))} className="text-red-500">
                      <Trash2 className="w-4 h-4" />
                    </button>
                  )}
                </div>
              )
            })}
          </div>
          {loi && (
            <div role="alert" className="text-xs text-red-700 bg-red-50 border border-red-200 rounded p-2 flex gap-2">
              <AlertTriangle className="w-4 h-4 shrink-0" />
              <span>{/^\d+$/.test(String(loi.code)) && <b>[{loi.code}] </b>}{loi.message}</span>
            </div>
          )}
          <button type="submit" className="btn-primary w-full" disabled={dangGhi || !dongPhieu.length}>
            {dangGhi ? 'Đang ghi phiếu...' : 'Xác nhận ghi phiếu kho'}
          </button>
        </form>

        <div className="card p-5 space-y-4">
          {vuaGhi && (
            <div className="border border-emerald-200 bg-emerald-50 rounded p-3">
              <div className="flex justify-between text-xs">
                <span className="font-bold text-emerald-800">Phiếu vừa ghi #{vuaGhi.MaPhieu}</span>
                <span className={`badge ${vuaGhi.LoaiPhieu === 'Nhap' ? 'bg-emerald-100 text-emerald-700' : 'bg-amber-100 text-amber-700'}`}>{LOAI_PHIEU_LABEL[vuaGhi.LoaiPhieu]}</span>
              </div>
              <table className="w-full text-xs mt-1">
                <thead><tr className="text-slate-500"><th className="text-left">Sản phẩm</th><th className="text-right">SL</th><th className="text-right">Tồn trước</th><th className="text-right">Tồn sau</th></tr></thead>
                <tbody>
                  {(vuaGhi.ChiTiet || []).map(c => (
                    <tr key={c.MaSP}>
                      <td>{c.TenSP}</td>
                      <td className="text-right">{c.SoLuong > 0 ? `+${c.SoLuong}` : c.SoLuong}</td>
                      <td className="text-right">{c.TonTruoc}</td>
                      <td className="text-right font-bold">{c.TonSau}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}

          <form onSubmit={e => { e.preventDefault(); setMoPhieu(null); taiDsPhieu() }} className="space-y-2">
            <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
              <Search className="w-4 h-4 text-accent" /> Tra cứu phiếu kho
            </h3>
            <div className="grid grid-cols-2 gap-2">
              <label><span className="label">Từ ngày</span><DateInput className="input-field w-full" aria-label="Từ ngày" value={locPhieu.tuNgay}
                onChange={e => setLocPhieu(l => ({ ...l, tuNgay: e.target.value }))} /></label>
              <label><span className="label">Đến ngày</span><DateInput className="input-field w-full" aria-label="Đến ngày" value={locPhieu.denNgay}
                onChange={e => setLocPhieu(l => ({ ...l, denNgay: e.target.value }))} /></label>
              <label><span className="label">Loại phiếu</span><select className="input-field" aria-label="Lọc loại phiếu" value={locPhieu.loaiPhieu}
                onChange={e => setLocPhieu(l => ({ ...l, loaiPhieu: e.target.value }))}>
                <option value="">Mọi loại phiếu</option>
                <option value="Nhap">Nhập kho</option>
                <option value="DieuChinh">Điều chỉnh</option>
              </select></label>
              <label><span className="label">Mã phiếu</span><input type="number" min="1" className="input-field" aria-label="Mã phiếu" placeholder="Mã phiếu" value={locPhieu.maPhieu}
                onChange={e => setLocPhieu(l => ({ ...l, maPhieu: e.target.value }))} /></label>
            </div>
            <button type="submit" className="btn-secondary w-full text-sm" disabled={taiPhieu}>{taiPhieu ? 'Đang tra cứu...' : 'Tra cứu'}</button>
          </form>

          {dsPhieu === null ? (
            <p className="text-xs text-slate-400">Chọn khoảng ngày rồi bấm Tra cứu để xem phiếu kho đã lập.</p>
          ) : (
          <div>
            <p className="text-xs text-slate-500 mb-1">{dsPhieu.length} phiếu{dsPhieu.length >= 200 ? ' (200 phiếu mới nhất, thu hẹp khoảng ngày để xem thêm)' : ''}</p>
            {!taiPhieu && !dsPhieu.length && <p className="text-xs text-slate-400">Không có phiếu kho trong khoảng đã chọn.</p>}
            {dsPhieu.slice((trang - 1) * PHIEU_MOI_TRANG, trang * PHIEU_MOI_TRANG).map(p => (
              <div key={p.MaPhieu} className="border-b border-slate-100 py-2">
                <button type="button" className="w-full text-left" aria-expanded={moPhieu === p.MaPhieu}
                  onClick={() => setMoPhieu(m => m === p.MaPhieu ? null : p.MaPhieu)}>
                  <div className="flex justify-between text-xs">
                    <span className="font-mono font-bold">#{p.MaPhieu}</span>
                    <span className={`badge ${p.LoaiPhieu === 'Nhap' ? 'bg-emerald-100 text-emerald-700' : 'bg-amber-100 text-amber-700'}`}>{LOAI_PHIEU_LABEL[p.LoaiPhieu]}</span>
                  </div>
                  <div className="text-xs text-slate-500">{hienNgayGio(p.NgayLapVN)} · {p.NguoiLap}{p.LyDo ? ` · ${p.LyDo}` : ''}</div>
                  <div className="text-xs text-slate-600">
                    {p.SoDong} sản phẩm{p.TongTang ? ` · tăng ${p.TongTang}` : ''}{p.TongGiam ? ` · giảm ${p.TongGiam}` : ''}
                  </div>
                </button>
                {moPhieu === p.MaPhieu && (
                  <table className="w-full text-xs mt-1">
                    <thead><tr className="text-slate-500"><th className="text-left">Sản phẩm</th><th className="text-right">SL</th></tr></thead>
                    <tbody>
                      {(p.ChiTiet || []).map(c => (
                        <tr key={c.MaSP}><td>{c.TenSP}</td><td className="text-right">{c.SoLuong > 0 ? `+${c.SoLuong}` : c.SoLuong}</td></tr>
                      ))}
                    </tbody>
                  </table>
                )}
              </div>
            ))}
            {dsPhieu.length > PHIEU_MOI_TRANG && (() => {
              const soTrang = Math.ceil(dsPhieu.length / PHIEU_MOI_TRANG)
              return (
                <div className="flex items-center justify-between pt-2 text-xs">
                  <button type="button" className="btn-secondary px-3 py-1" disabled={trang <= 1}
                    onClick={() => { setTrang(t => t - 1); setMoPhieu(null) }}>‹ Trước</button>
                  <span className="text-slate-500">Trang {trang}/{soTrang}</span>
                  <button type="button" className="btn-secondary px-3 py-1" disabled={trang >= soTrang}
                    onClick={() => { setTrang(t => t + 1); setMoPhieu(null) }}>Sau ›</button>
                </div>
              )
            })()}
          </div>
          )}
        </div>
      </div>
    </div>
  )
}

/** CN15 — Báo cáo tồn kho chi nhánh. Nối API GET /api/ton-kho/bao-cao → sp_BaoCaoTonKho.
 *  Quản lý xem chi nhánh mình; giám đốc chọn chi nhánh. Hiển thị trong trang Báo cáo (của Mỹ). */
export function BaoCaoTonKhoTab() {
  const { currentAccount, addToast } = useApp()
  const session = useHuySession()
  const account = session?.account.id === currentAccount.id ? session.account : null
  const isGD = account?.role === 'GiamDoc'
  const coQuyen = isGD || account?.role === 'QuanLy'
  const [maCN, setMaCN] = useState(1)
  const [maDM, setMaDM] = useState('')
  const [nguong, setNguong] = useState('5')   // mặc định 5, khớp nhãn "sắp hết" của màn bán lẻ
  const [dsDanhMuc, setDsDanhMuc] = useState([])
  const [data, setData] = useState(null)
  const [loi, setLoi] = useState(null)
  const [dangTai, setDangTai] = useState(false)

  useEffect(() => {
    if (!coQuyen) return
    const controller = new AbortController()
    setDangTai(true); setLoi(null)
    baoCaoTonKho({ maCN: isGD ? maCN : undefined, maDM: maDM || undefined, nguongSapHet: nguong === '' ? undefined : nguong },
      { signal: controller.signal })
      .then(r => {
        setData(r.data)
        if (!maDM) setDsDanhMuc((r.data?.DanhMuc || []).map(d => ({ MaDM: d.MaDM, TenDM: d.TenDM })))
      })
      .catch(e => {
        if (controller.signal.aborted) return
        setData(null); setLoi({ code: e.code, message: e.message })
        addToast({ type: 'error', title: 'Không tải được báo cáo tồn kho', message: e.message, code: e.code })
      })
      .finally(() => { if (!controller.signal.aborted) setDangTai(false) })
    return () => controller.abort()
  }, [coQuyen, isGD, maCN, maDM, nguong, session?.generation])

  if (!coQuyen) return <div className="card p-5 text-sm text-amber-700">Báo cáo tồn kho dành cho quản lý chi nhánh hoặc giám đốc đã đăng nhập.</div>

  const rows = data?.SanPham || []
  const sapHet = rows.filter(r => r.SapHet).length
  const tenCN = rows[0]?.TenCN || (isGD ? `Chi nhánh ${maCN}` : account?.TenCN)

  return (
    <div className="card p-5 space-y-5 min-w-0" aria-label="Báo cáo tồn kho chi nhánh">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h3 className="font-bold text-slate-800 text-lg flex items-center gap-2">
            <Boxes className="w-5 h-5 text-accent shrink-0" /> Báo cáo tồn kho
          </h3>
          <p className="text-sm text-slate-500 mt-1">{tenCN}</p>
          {sapHet > 0 && (
            <p className="text-xs text-amber-700 mt-1 flex items-center gap-1">
              <AlertTriangle className="w-3.5 h-3.5" /> Có {sapHet} mặt hàng sắp hết cần nhập bổ sung.
            </p>
          )}
        </div>
      </div>
        <div className="flex flex-wrap gap-4 items-start p-4 bg-slate-50 border border-slate-200 rounded-xl">
          {isGD && (
            <label className="block flex-1 min-w-40"><span className="label">Chi nhánh</span><select className="input-field" aria-label="Chi nhánh" value={maCN} onChange={e => { setMaCN(Number(e.target.value)); setMaDM(''); }}>
              {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>Chi nhánh {i + 1}</option>)}
            </select></label>
          )}
          <label className="block flex-1 min-w-48"><span className="label">Danh mục sản phẩm</span><select className="input-field" aria-label="Danh mục" value={maDM} onChange={e => setMaDM(e.target.value)}>
            <option value="">Tất cả danh mục</option>
            {dsDanhMuc.map(d => <option key={d.MaDM} value={d.MaDM}>{d.TenDM}</option>)}
          </select></label>
          <label className="block flex-1 min-w-48"><span className="label">Ngưỡng sắp hết</span><input type="number" min="0" className="input-field" aria-label="Ngưỡng sắp hết" placeholder="Ngưỡng sắp hết"
            value={nguong} onChange={e => setNguong(e.target.value)} /><span className="block text-xs text-slate-500 mt-1.5">Cảnh báo khi tồn kho không quá {nguong || 5} sản phẩm.</span></label>
        </div>
      {loi && <div role="alert" className="text-xs text-red-700 bg-red-50 border border-red-200 rounded p-2">{/^\d+$/.test(String(loi.code)) && <b>[{loi.code}] </b>}{loi.message}</div>}
      {dangTai && <p className="text-xs text-slate-400">Đang tải...</p>}

      {!!data?.DanhMuc?.length && (
        <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-3">
          {data.DanhMuc.map(d => (
            <div key={d.MaDM} className="border border-slate-200 rounded-xl p-4 bg-white space-y-3">
              <div className="font-semibold text-sm text-slate-800">{d.TenDM}</div>
              <div className="flex justify-between gap-3 text-xs text-slate-500"><span>{d.SoSanPham} mặt hàng</span><span>Tồn: <b className="text-slate-700 tabular-nums">{d.TongSoLuongTon}</b></span></div>
              <div className="border-t border-slate-100 pt-3"><span className="block text-xs text-slate-500 mb-1">Giá trị theo giá bán</span><span className="text-lg font-bold text-slate-800 tabular-nums">{formatVND(d.TongGiaTriTheoGiaBan)}</span></div>
              {d.SoSanPhamHetHang > 0 && <div className="text-red-600">{d.SoSanPhamHetHang} hết hàng</div>}
            </div>
          ))}
        </div>
      )}

      <CompactList items={rows} label="Tìm sản phẩm tồn kho" placeholder="Tên sản phẩm hoặc danh mục...">{visibleRows => (<div className="overflow-x-auto rounded-xl border border-slate-200">
      <table className="w-full min-w-[640px] text-sm">
        <thead><tr className="text-xs text-slate-500 border-b">
          <th className="text-left pb-2 w-52">Sản phẩm</th>
          <th className="text-right pb-2">Đơn giá</th>
          <th className="text-right pb-2">Tồn kho</th>
          <th className="text-right pb-2">Giá trị tồn</th>
          <th className="text-center pb-2">Tình trạng</th>
        </tr></thead>
        <tbody>
          {visibleRows.map(sp => (
            <tr key={sp.MaSP} className="border-b border-slate-50 hover:bg-slate-50 align-middle">
              <td className="py-2 font-semibold text-slate-800">{sp.TenSP}<span className="block mt-1 text-xs font-normal text-slate-500">{sp.TenDM}</span></td>
              <td className="py-2 text-right whitespace-nowrap tabular-nums">{formatVND(sp.GiaBan)}</td>
              <td className="py-2 text-right font-bold tabular-nums">{sp.SoLuongTon}</td>
              <td className="py-2 text-right whitespace-nowrap tabular-nums">{formatVND(sp.GiaTriTonTheoGiaBan)}</td>
              <td className="py-2 text-center">
                <span className={`badge whitespace-nowrap ${Number(sp.SoLuongTon) <= 0 ? 'bg-red-100 text-red-700' : sp.SapHet ? 'bg-amber-100 text-amber-700' : 'bg-emerald-100 text-emerald-700'}`}>
                  {Number(sp.SoLuongTon) <= 0 ? 'Hết hàng' : sp.SapHet ? 'Sắp hết' : 'Đủ hàng'}
                </span>
              </td>
            </tr>
          ))}
          {!dangTai && data && !rows.length && <tr><td colSpan={5} className="py-3 text-center text-xs text-slate-400">Không có sản phẩm.</td></tr>}
        </tbody>
      </table>
      </div>)}</CompactList>
    </div>
  )
}
