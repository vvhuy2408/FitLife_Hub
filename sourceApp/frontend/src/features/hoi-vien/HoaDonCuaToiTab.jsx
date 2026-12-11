import DateInput from '../../components/DateInput'
import { formatDate } from '../../utils/formatDate'
import React, { useEffect, useRef, useState } from 'react'
import { ChevronLeft, ChevronRight, Receipt, Search } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import Modal from '../../components/Modal'
import { useApp } from '../../context/AppContext'
import { useAuthSession } from '../auth-session'
import { getHoaDonCuaToi, money, NHAN_KENH, NHAN_PHUONG_THUC, points, xemHoaDonCuaToi } from './loyalty-api'

const SO_DONG = 10
const ngayGioVN = d => d ? `${d.slice(8, 10)}/${d.slice(5, 7)}/${d.slice(0, 4)} ${d.slice(11, 16)}` : ''

// Dãy số trang gọn: 1 … 4 5 6 … 20
function dayTrang(trang, soTrang) {
  const set = new Set([1, soTrang, trang - 1, trang, trang + 1].filter(n => n >= 1 && n <= soTrang))
  const ds = [...set].sort((a, b) => a - b), kq = []
  ds.forEach((n, i) => { if (i && n - ds[i - 1] > 1) kq.push(`gap-${n}`); kq.push(n) })
  return kq
}

/** Hội viên tra cứu hóa đơn của mình ở mọi chi nhánh, 10 hóa đơn mỗi trang (sp_TraCuuHoaDonCuaToi, sp_XemHoaDon). */
export default function HoaDonCuaToiTab({ reload: reloadNgoai = 0 }) {
  const { currentAccount } = useApp(), session = useAuthSession()
  const canRead = currentAccount?.role === 'HoiVien' && session?.account.id === currentAccount.id
  const owner = `${currentAccount?.id}-${session?.generation ?? 0}`
  const context = useRef(owner), detailVersion = useRef(0)
  context.current = owner
  const [snapshot, setSnapshot] = useState(null), [reload, setReload] = useState(0)
  const [loading, setLoading] = useState(false), [error, setError] = useState('')
  const [trang, setTrang] = useState(1)
  const [kenh, setKenh] = useState(''), [tuKhoaNhap, setTuKhoaNhap] = useState(''), [tuKhoa, setTuKhoa] = useState('')
  const [tuNgay, setTuNgay] = useState(''), [denNgay, setDenNgay] = useState('')
  const [chiTiet, setChiTiet] = useState(null), [detailLoading, setDetailLoading] = useState(false), [detailError, setDetailError] = useState('')
  const visible = canRead && snapshot?.owner === owner
  const ngaySai = tuNgay && denNgay && tuNgay > denNgay

  useEffect(() => { setSnapshot(null); setTrang(1); setChiTiet(null); setDetailError(''); ++detailVersion.current }, [owner])
  // Gõ từ khóa: chờ 400 ms rồi mới tìm, về trang 1.
  useEffect(() => {
    const t = setTimeout(() => { setTuKhoa(tuKhoaNhap.trim()); setTrang(1) }, 400)
    return () => clearTimeout(t)
  }, [tuKhoaNhap])
  useEffect(() => {
    if (!canRead || ngaySai) return undefined
    const abort = new AbortController()
    setLoading(true); setError('')
    getHoaDonCuaToi({ trang, soDong: SO_DONG, kenhBan: kenh, tuNgay, denNgay, tuKhoa }, { signal: abort.signal })
      .then(r => {
        if (abort.signal.aborted || context.current !== owner) return
        // Trang vượt quá (vừa đổi bộ lọc hoặc dữ liệu giảm): lùi về trang cuối.
        if (!r.data.HoaDon.length && r.data.TongSo > 0 && trang > r.data.SoTrang) { setTrang(r.data.SoTrang); return }
        setSnapshot({ ...r.data, owner })
      })
      .catch(e => { if (!abort.signal.aborted && context.current === owner) setError(e.message) })
      .finally(() => { if (!abort.signal.aborted && context.current === owner) setLoading(false) })
    return () => abort.abort()
  }, [canRead, owner, trang, kenh, tuNgay, denNgay, tuKhoa, ngaySai, reload, reloadNgoai])

  async function moHoaDon(maHD) {
    const version = ++detailVersion.current, activeOwner = owner
    setDetailLoading(true); setDetailError(''); setChiTiet({ MaHD: maHD })
    try {
      const r = await xemHoaDonCuaToi(maHD)
      if (context.current === activeOwner && version === detailVersion.current) setChiTiet(r.data)
    } catch (e) {
      if (context.current === activeOwner && version === detailVersion.current) setDetailError(e.message)
    } finally { if (context.current === activeOwner && version === detailVersion.current) setDetailLoading(false) }
  }
  const doiLoc = setter => value => { setter(value); setTrang(1) }

  if (!canRead) return <p className="text-sm text-slate-500">Đăng nhập bằng tài khoản hội viên để tra cứu hóa đơn của mình.</p>
  const rows = visible ? snapshot.HoaDon : []
  const soTrang = visible ? snapshot.SoTrang : 1
  const tu = visible && snapshot.TongSo ? (snapshot.Trang - 1) * SO_DONG + 1 : 0
  const den = visible ? tu + rows.length - (rows.length ? 1 : 0) : 0
  const coLoc = kenh || tuNgay || denNgay || tuKhoa

  return <div className="space-y-4">
    <div className="flex flex-wrap justify-between items-center gap-3">
      <h3 className="font-bold text-slate-800 flex items-center gap-2"><Receipt className="w-4 h-4 text-accent" /> Hóa đơn của tôi</h3>
      <RefreshButton loading={loading} onClick={() => setReload(n => n + 1)} />
    </div>
    <div className="flex flex-wrap items-end gap-3">
      <div className="flex-1 min-w-[180px]"><label className="label">Tìm</label>
        <div className="relative"><Search className="w-4 h-4 absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
          <input aria-label="Tìm hóa đơn" className="input-field pl-9" maxLength={100} placeholder="Số hóa đơn, chi nhánh, voucher" value={tuKhoaNhap} onChange={e => setTuKhoaNhap(e.target.value)} /></div></div>
      <div><label className="label">Kênh</label>
        <select aria-label="Kênh bán" className="input-field" value={kenh} onChange={e => doiLoc(setKenh)(e.target.value)}>
          <option value="">Tất cả</option><option value="TaiQuay">Tại quầy</option><option value="Online">Trực tuyến</option>
        </select></div>
      <div><label className="label" htmlFor="invoice-from">Từ ngày</label><DateInput id="invoice-from" aria-label="Hóa đơn từ ngày"  className="input-field" value={tuNgay} onChange={e => doiLoc(setTuNgay)(e.target.value)} /></div>
      <div><label className="label" htmlFor="invoice-to">Đến ngày</label><DateInput id="invoice-to" aria-label="Hóa đơn đến ngày"  className="input-field" value={denNgay} onChange={e => doiLoc(setDenNgay)(e.target.value)} /></div>
      {coLoc && <button className="btn-secondary" onClick={() => { setKenh(''); setTuNgay(''); setDenNgay(''); setTuKhoaNhap(''); setTuKhoa(''); setTrang(1) }}>Xóa lọc</button>}
    </div>
    {ngaySai && <p role="alert" className="text-sm text-red-600">Từ ngày không được lớn hơn đến ngày.</p>}
    {error && <p role="alert" className="text-sm text-red-600">{error}</p>}
    {loading && !visible && <p role="status" className="text-sm text-slate-500">Đang tải hóa đơn...</p>}
    {visible && <p className="text-xs text-slate-500">{snapshot.TongSo} hóa đơn{coLoc ? ' khớp bộ lọc' : ''} · Tổng thanh toán: <strong>{money(snapshot.TongThanhTien)}</strong></p>}
    {visible && !rows.length && <p className="text-sm text-slate-500">Không có hóa đơn phù hợp.</p>}
    {visible && !!rows.length && <p className="text-xs text-slate-500 xl:hidden">Cuộn ngang bảng để xem đủ số tiền và mở chi tiết hóa đơn.</p>}
    {visible && !!rows.length && <div className={`overflow-x-auto transition-opacity ${loading ? 'opacity-60' : ''}`}><table data-testid="member-invoices-table" className="w-full min-w-[1080px] text-sm">
      <thead><tr className="text-xs text-slate-500 border-b border-slate-100">
        {['Số HĐ', 'Ngày lập', 'Chi nhánh', 'Kênh', 'Thanh toán', 'Tổng tiền', 'Giảm giá', 'Thành tiền', ''].map(h => <th key={h} className="text-left pb-2 font-semibold">{h}</th>)}
      </tr></thead>
      <tbody>{rows.map(h => <tr key={h.MaHD} className="border-b border-slate-50 hover:bg-slate-50">
        <td className="py-2 font-mono text-xs">#{h.MaHD}</td>
        <td className="text-xs whitespace-nowrap">{ngayGioVN(h.NgayLapVN)}</td>
        <td className="text-xs whitespace-nowrap">{h.TenCN}</td>
        <td className="text-xs whitespace-nowrap">{NHAN_KENH[h.KenhBan] ?? h.KenhBan}</td>
        <td className="text-xs whitespace-nowrap">{NHAN_PHUONG_THUC[h.PhuongThucTT] ?? h.PhuongThucTT}</td>
        <td className="text-xs whitespace-nowrap">{money(h.TongTien)}</td>
        <td className="text-xs">{Number(h.GiamGia) ? `−${money(h.GiamGia)}` : '—'}{h.TenVoucher ? <div className="text-slate-400">{h.TenVoucher}</div> : null}</td>
        <td className="text-xs font-semibold whitespace-nowrap">{money(h.ThanhTien)}</td>
        <td><button className="btn-secondary text-xs px-2 py-1" disabled={detailLoading} onClick={() => moHoaDon(h.MaHD)}>Xem</button></td>
      </tr>)}</tbody>
    </table></div>}
    {visible && snapshot.TongSo > 0 && <nav aria-label="Phân trang hóa đơn" className="flex flex-wrap items-center justify-between gap-3 pt-1">
      <span className="text-xs text-slate-500">Hiển thị {tu}–{den} / {snapshot.TongSo} · Trang {snapshot.Trang}/{soTrang}</span>
      {soTrang > 1 && <div className="flex items-center gap-1">
        <button aria-label="Trang trước" className="btn-secondary px-2 py-1" disabled={loading || snapshot.Trang <= 1} onClick={() => setTrang(snapshot.Trang - 1)}><ChevronLeft className="w-4 h-4" /></button>
        {dayTrang(snapshot.Trang, soTrang).map(n => typeof n === 'string'
          ? <span key={n} className="px-1 text-slate-400">…</span>
          : <button key={n} aria-current={n === snapshot.Trang ? 'page' : undefined} disabled={loading}
              className={`min-w-[2rem] px-2 py-1 rounded-lg text-xs font-semibold ${n === snapshot.Trang ? 'bg-accent text-white' : 'bg-slate-100 text-slate-600 hover:bg-slate-200'}`}
              onClick={() => setTrang(n)}>{n}</button>)}
        <button aria-label="Trang sau" className="btn-secondary px-2 py-1" disabled={loading || snapshot.Trang >= soTrang} onClick={() => setTrang(snapshot.Trang + 1)}><ChevronRight className="w-4 h-4" /></button>
      </div>}
    </nav>}

    <Modal open={!!chiTiet} size="lg" title={chiTiet ? `Hóa đơn #${chiTiet.MaHD}` : ''} onClose={() => { ++detailVersion.current; setChiTiet(null); setDetailLoading(false) }}>
      {detailLoading && <p role="status" className="text-sm text-slate-500">Đang đọc hóa đơn...</p>}
      {detailError && <p role="alert" className="text-sm text-red-600">{detailError}</p>}
      {chiTiet?.ChiTiet && <div className="space-y-4 text-sm">
        <div className="grid grid-cols-2 gap-2 text-xs text-slate-600">
          <div>Ngày lập: <strong>{ngayGioVN(chiTiet.NgayLapVN)}</strong></div>
          <div>Chi nhánh: <strong>{chiTiet.TenCN}</strong></div>
          <div>Kênh: <strong>{NHAN_KENH[chiTiet.KenhBan] ?? chiTiet.KenhBan}</strong></div>
          <div>Thanh toán: <strong>{NHAN_PHUONG_THUC[chiTiet.PhuongThucTT] ?? chiTiet.PhuongThucTT}</strong></div>
          {chiTiet.NguoiLap && <div>Người lập: <strong>{chiTiet.NguoiLap}</strong></div>}
        </div>
        <table className="w-full text-xs">
          <thead><tr className="text-slate-500 border-b"><th className="text-left pb-1">Mặt hàng</th><th className="text-right pb-1">SL</th><th className="text-right pb-1">Đơn giá</th><th className="text-right pb-1">Thành tiền</th></tr></thead>
          <tbody>{chiTiet.ChiTiet.map((d, i) => <tr key={d.MaCTHD ?? i} className="border-b border-slate-50">
            <td className="py-2">{d.TenHang}</td><td className="text-right">{d.SoLuong}</td><td className="text-right">{money(d.DonGia)}</td><td className="text-right">{money(d.ThanhTienDong)}</td>
          </tr>)}</tbody>
        </table>
        <div className="bg-slate-50 rounded-xl p-3 space-y-1 text-xs">
          <div className="flex justify-between"><span>Tổng tiền</span><span>{money(chiTiet.TongTien)}</span></div>
          <div className="flex justify-between"><span>Giảm giá{chiTiet.TenVoucher ? ` (${chiTiet.TenVoucher})` : ''}</span><span>−{money(chiTiet.GiamGia)}</span></div>
          {chiTiet.TenVoucher && Number(chiTiet.GiaTriVoucher) > Number(chiTiet.GiamGia) && <div className="text-slate-400">Voucher {money(chiTiet.GiaTriVoucher)} chỉ giảm bằng tiền hàng.</div>}
          <div className="flex justify-between font-bold text-sm"><span>Thành tiền</span><span className="text-accent">{money(chiTiet.ThanhTien)}</span></div>
          <div className="flex justify-between text-emerald-700"><span>Điểm cộng</span><span>+{points(chiTiet.DiemCong)}</span></div>
        </div>
        {!!chiTiet.DangKyMoi?.length && <div className="text-xs space-y-1">
          <div className="font-semibold text-slate-700">Gói đã đăng ký từ hóa đơn</div>
          {chiTiet.DangKyMoi.map(d => <div key={d.MaDK}>• {d.TenGoi}: {formatDate(d.NgayBatDau)} → {formatDate(d.NgayHetHan, `${d.SoBuoiTong} buổi PT`)}</div>)}
        </div>}
      </div>}
    </Modal>
  </div>
}
