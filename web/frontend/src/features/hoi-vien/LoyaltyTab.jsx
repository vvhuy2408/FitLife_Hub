import CompactList from '../../components/CompactList'
import React, { useEffect, useMemo, useRef, useState } from 'react'
import { Award, ChevronDown, ChevronUp, Gift, Ticket, TrendingUp } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import Modal from '../../components/Modal'
import { useApp } from '../../context/AppContext'
import { useAuthSession } from '../auth-session'
import { doiVoucher, getLoyaltyCuaToi, getUuDaiDoiDuoc, getVoucherCuaToi, money, points } from './loyalty-api'

const MAU_HANG = { Silver: 'bg-slate-100 text-slate-700 border-slate-200', Gold: 'bg-amber-50 text-amber-800 border-amber-200', Platinum: 'bg-indigo-50 text-indigo-800 border-indigo-200' }
const SO_DONG_DAU = 8
const thang = (nam, t) => `${String(t).padStart(2, '0')}/${nam}`
const thangTuNgay = d => d ? `${d.slice(5, 7)}/${d.slice(0, 4)}` : ''
const ngayVN = d => d ? `${d.slice(8, 10)}/${d.slice(5, 7)}/${d.slice(0, 4)}` : ''
const ngayGioVN = d => d ? `${ngayVN(d)} ${d.slice(11, 16)}` : ''
// 50000 → "50K", 1000000 → "1TR" cho phần mệnh giá trên thẻ voucher.
const menhGia = v => { const n = Number(v) || 0; return n >= 1e6 ? `${+(n / 1e6).toFixed(1)}TR` : n >= 1e3 ? `${+(n / 1e3).toFixed(0)}K` : String(n) }

// Khóa phiên dùng chung: đổi tài khoản hoặc đăng nhập lại thì bỏ dữ liệu cũ.
function useMemberOwner() {
  const { currentAccount } = useApp(), session = useAuthSession()
  const canRead = currentAccount?.role === 'HoiVien' && session?.account.id === currentAccount.id
  return { canRead, owner: `${currentAccount?.id}-${session?.generation ?? 0}` }
}

// Tải song song các nguồn; chỉ nhận kết quả của đúng phiên và lần tải mới nhất.
function useLoyaltyData(loaders, reloadNgoai = 0) {
  const { canRead, owner } = useMemberOwner()
  const context = useRef(owner)
  context.current = owner
  const [snapshot, setSnapshot] = useState(null), [reload, setReload] = useState(0)
  const [loading, setLoading] = useState(false), [error, setError] = useState('')
  useEffect(() => { setSnapshot(null); setError('') }, [owner])
  useEffect(() => {
    if (!canRead) return undefined
    const abort = new AbortController(), options = { signal: abort.signal }
    setLoading(true); setError('')
    Promise.all(Object.values(loaders).map(load => load(options))).then(results => {
      if (abort.signal.aborted || context.current !== owner) return
      setSnapshot({ ...Object.fromEntries(Object.keys(loaders).map((k, i) => [k, results[i].data])), owner })
    }).catch(e => { if (!abort.signal.aborted && context.current === owner) setError(e.message) })
      .finally(() => { if (!abort.signal.aborted && context.current === owner) setLoading(false) })
    return () => abort.abort()
  }, [canRead, owner, reload, reloadNgoai])
  return { canRead, owner, context, data: canRead && snapshot?.owner === owner ? snapshot : null,
    loading, error, reload: () => setReload(n => n + 1) }
}

function TieuDe({ icon: Icon, title, loading, busy, onReload }) {
  return <div className="flex flex-wrap justify-between items-center gap-3">
    <h3 className="font-bold text-slate-800 flex items-center gap-2"><Icon className="w-4 h-4 text-accent" /> {title}</h3>
    <RefreshButton loading={loading} disabled={busy} onClick={onReload} />
  </div>
}

/** Thẻ tóm tắt hạng và điểm đầu trang hội viên (CN12). Lỗi chỉ ẩn thẻ, không chặn trang. */
export function LoyaltyTomTat({ reload = 0, onOpen }) {
  const { canRead, owner } = useMemberOwner()
  const [data, setData] = useState(null)
  useEffect(() => {
    setData(null)
    if (!canRead) return undefined
    const abort = new AbortController()
    getLoyaltyCuaToi({ signal: abort.signal }, 1)
      .then(r => { if (!abort.signal.aborted && r.data?.TongQuan) setData({ ...r.data.TongQuan, owner }) })
      .catch(() => {})
    return () => abort.abort()
  }, [canRead, owner, reload])
  if (!canRead || !data || data.owner !== owner) return null
  return <div className="grid grid-cols-1 md:grid-cols-3 gap-3" aria-label="Tóm tắt Loyalty">
    <div className={`card p-4 border ${MAU_HANG[data.TenHang] ?? ''}`}>
      <div className="text-xs font-semibold flex items-center gap-1"><Award className="w-3.5 h-3.5" /> Hạng thành viên</div>
      <div className="text-xl font-black mt-1">{data.TenHang}</div>
    </div>
    <div className="card p-4">
      <div className="text-xs text-slate-500 font-semibold">Điểm tích lũy</div>
      <div className="text-xl font-black text-accent mt-1">{points(data.DiemHienTai)}</div>
    </div>
    <button type="button" className="card p-4 text-left hover:bg-slate-50" onClick={onOpen}>
      <div className="text-xs text-slate-500 font-semibold">Chi tiêu 12 tháng</div>
      <div className="text-xl font-black text-slate-800 mt-1">{money(data.ChiTieu12Thang)}</div>
      <div className="text-xs text-accent mt-1">Xem chi tiết điểm và hạng →</div>
    </button>
  </div>
}

/** CN12: hạng, điểm, chi tiêu 12 tháng, lịch sử điểm và lịch sử hạng. */
export function DiemLoyaltyTab({ reload = 0, scrollRequest = 0 }) {
  const { canRead, data, loading, error, reload: taiLai } = useLoyaltyData({ tk: getLoyaltyCuaToi }, reload)
  const [moRong, setMoRong] = useState(false)
  const section = useRef(null), scrolledRequest = useRef(0)
  useEffect(() => {
    if (!scrollRequest || scrollRequest === scrolledRequest.current || loading || (!data && !error)) return
    section.current?.scrollIntoView({ behavior: 'smooth', block: 'start' })
    scrolledRequest.current = scrollRequest
  }, [scrollRequest, loading, data, error])
  if (!canRead) return <p className="text-sm text-slate-500">Đăng nhập bằng tài khoản hội viên để xem điểm Loyalty của mình.</p>
  const tq = data?.tk.TongQuan
  const nguongKeTiep = Number(tq?.NguongHangKeTiep || 0)
  const tienDo = tq && tq.HangKeTiep
    ? Math.max(0, Math.min(100, Number(tq.ChiTieu12Thang) / Math.max(1, nguongKeTiep) * 100))
    : 100
  const lichSu = data?.tk.LichSuDiem ?? []
  const hienThi = moRong ? lichSu : lichSu.slice(0, SO_DONG_DAU)

  return <div ref={section} className="space-y-6 scroll-mt-4">
    <TieuDe icon={Award} title="Điểm Loyalty và hạng thành viên" loading={loading} onReload={taiLai} />
    {error && <p role="alert" className="text-sm text-red-600">{error}</p>}
    {loading && !data && <p role="status" className="text-sm text-slate-500">Đang tải điểm...</p>}
    {tq && <>
      <div className="grid grid-cols-1 md:grid-cols-4 gap-3">
        <div className={`p-4 rounded-xl border ${MAU_HANG[tq.TenHang] ?? 'bg-slate-50 border-slate-200'}`}>
          <div className="text-xs font-semibold">Hạng hiện tại</div>
          <div className="text-xl font-black mt-1">{tq.TenHang}</div>
        </div>
        <div className="p-4 rounded-xl bg-blue-50 border border-blue-200">
          <div className="text-xs text-blue-700 font-semibold">Điểm có thể đổi</div>
          <div className="text-xl font-black text-blue-900 mt-1">{points(tq.DiemHienTai)}</div>
        </div>
        <div className="p-4 rounded-xl bg-emerald-50 border border-emerald-200">
          <div className="text-xs text-emerald-700 font-semibold">Chi tiêu {thangTuNgay(tq.TuThang)} – {thangTuNgay(tq.DenThang)}</div>
          <div className="text-xl font-black text-emerald-900 mt-1">{money(tq.ChiTieu12Thang)}</div>
        </div>
        <div className="p-4 rounded-xl bg-purple-50 border border-purple-200">
          <div className="text-xs text-purple-700 font-semibold">{tq.HangKeTiep ? `Lên hạng ${tq.HangKeTiep}` : 'Hạng cao nhất'}</div>
          <div className="text-sm font-bold text-purple-900 mt-1 tabular-nums">{tq.HangKeTiep ? `${money(tq.ChiTieu12Thang)} / ${money(nguongKeTiep)}` : 'Bạn đang ở hạng cao nhất'}</div>
          {tq.HangKeTiep && tienDo >= 100 && <p className="text-xs text-purple-700 mt-1">Đủ điều kiện, cập nhật trong đêm nay</p>}
          <div role="progressbar" aria-label="Tiến độ lên hạng" aria-valuemin={0} aria-valuemax={100} aria-valuenow={tienDo} className="h-1.5 bg-purple-100 rounded-full mt-2 overflow-hidden"><div className="h-full bg-purple-500" style={{ width: `${tienDo}%` }} /></div>
        </div>
      </div>
      <p className="text-xs text-slate-500">Mỗi 1.000đ thanh toán được 1 điểm, cộng ngay khi thanh toán. Hạng xét lại mỗi đêm theo tổng chi tiêu 12 tháng gần nhất.</p>
    </>}

    {data && <div className="grid grid-cols-1 lg:grid-cols-5 gap-6">
      <section className="lg:col-span-3">
        <h4 className="font-bold text-slate-700 text-xs uppercase mb-2">Lịch sử tích / đổi điểm</h4>
        {!lichSu.length ? <p className="text-sm text-slate-500">Chưa có biến động điểm.</p> : <>
          <table className="w-full text-xs">
            <thead><tr className="text-slate-500 border-b"><th className="text-left pb-1">Thời gian</th><th className="text-left pb-1">Nội dung</th><th className="text-right pb-1">Điểm</th></tr></thead>
            <tbody>{hienThi.map(l => <tr key={l.MaLSTD} className="border-b border-slate-50">
              <td className="py-2 whitespace-nowrap pr-3">{ngayGioVN(l.ThoiGianVN)}</td>
              <td className="py-2">{l.LoaiBienDong === 'TruDiem' ? `Đổi ${l.TenUuDai ?? 'voucher'}` : l.MaHD ? `Thanh toán hóa đơn #${l.MaHD}` : 'Cộng điểm'}</td>
              <td className={`py-2 text-right font-bold ${l.DiemBienDong >= 0 ? 'text-emerald-600' : 'text-red-600'}`}>{l.DiemBienDong >= 0 ? `+${l.DiemBienDong}` : l.DiemBienDong}</td>
            </tr>)}</tbody>
          </table>
          {lichSu.length > SO_DONG_DAU && <button className="text-xs text-accent font-semibold mt-2 flex items-center gap-1" onClick={() => setMoRong(v => !v)}>
            {moRong ? <><ChevronUp className="w-3.5 h-3.5" /> Thu gọn</> : <><ChevronDown className="w-3.5 h-3.5" /> Xem thêm</>}
          </button>}
        </>}
      </section>
      <section className="lg:col-span-2 space-y-5">
        <div>
          <h4 className="font-bold text-slate-700 text-xs uppercase mb-2 flex items-center gap-1"><TrendingUp className="w-3.5 h-3.5" /> Chi tiêu theo tháng</h4>
          {!data.tk.ChiTieuThang.length ? <p className="text-sm text-slate-500">Chưa có chi tiêu trong 12 tháng gần nhất.</p> :
          <CompactList items={data.tk.ChiTieuThang} label="Tìm chi tiêu theo tháng">{visibleRows => (<table className="w-full text-xs">
            <tbody>{visibleRows.map(c => <tr key={`${c.Nam}-${c.Thang}`} className="border-b border-slate-50">
              <td className="py-2">{thang(c.Nam, c.Thang)}</td><td className="py-2 text-right font-semibold">{money(c.TongChiTieu)}</td>
            </tr>)}</tbody>
          </table>)}</CompactList>}
        </div>
        <div>
          <h4 className="font-bold text-slate-700 text-xs uppercase mb-2">Lịch sử thay đổi hạng</h4>
          {!data.tk.LichSuHang.length ? <p className="text-sm text-slate-500">Chưa thay đổi hạng.</p> :
            data.tk.LichSuHang.map(h => <div key={h.MaLSH} className="text-xs text-slate-600 bg-slate-50 p-2 rounded mb-1">
              {ngayVN(h.NgayDoiHangVN)}: <b>{h.HangCu} → {h.HangMoi}</b> ({h.ChieuThayDoi === 'LenHang' ? 'lên hạng' : 'xuống hạng'})
            </div>)}
        </div>
      </section>
    </div>}
  </div>
}

// Chỉ gộp voucher cùng ưu đãi và hạn sử dụng để mỗi thẻ có một hạn rõ ràng.
function gopVoucher(list) {
  const nhom = new Map()
  for (const v of list) {
    const key = `${v.TenUuDai}|${v.GiaTriGiam}|${v.HanSuDung}`
    if (!nhom.has(key)) nhom.set(key, { key, TenUuDai: v.TenUuDai, GiaTriGiam: v.GiaTriGiam, ds: [] })
    nhom.get(key).ds.push(v)
  }
  return [...nhom.values()].map(g => {
    return { ...g, soLuong: g.ds.length, hanSuDung: g.ds[0].HanSuDung, maDoi: new Set(g.ds.map(v => v.MaDoi)) }
  }).sort((a, b) => Number(b.GiaTriGiam) - Number(a.GiaTriGiam) || a.hanSuDung.localeCompare(b.hanSuDung))
}

function TheVoucher({ g, moi }) {
  return <div className={`grid grid-cols-[5.5rem_minmax(0,1fr)] min-h-24 rounded-xl border overflow-hidden bg-white ${moi ? 'border-emerald-400 ring-2 ring-emerald-100' : 'border-slate-200'}`}>
    <div className="bg-accent text-white flex flex-col items-center justify-center gap-1 px-2 py-4 text-center border-r-2 border-dashed border-white/70">
      <span className="text-[10px] uppercase tracking-wide opacity-90">Giảm</span>
      <span className="text-xl font-black leading-tight tabular-nums whitespace-nowrap">{menhGia(g.GiaTriGiam)}</span>
    </div>
    <div className="min-w-0 p-4 flex flex-col justify-center gap-2">
      <div className="flex items-start justify-between gap-2">
        <div className="font-semibold text-sm text-slate-800 break-words">{g.TenUuDai}</div>
        {g.soLuong > 1 && <span aria-label={`Số lượng ${g.soLuong}`} className="shrink-0 rounded-full bg-slate-900 text-white text-xs font-bold px-2 py-0.5">×{g.soLuong}</span>}
      </div>
      <div className="flex flex-wrap gap-x-1 text-xs text-slate-500"><span>Hạn sử dụng:</span><time dateTime={g.hanSuDung} className="whitespace-nowrap">{ngayVN(g.hanSuDung)}</time></div>
      {moi && <span className="self-start text-[10px] font-bold text-emerald-700 bg-emerald-50 rounded px-1.5">Mới</span>}
    </div>
  </div>
}

/** CN13: voucher của tôi (gộp theo ưu đãi và hạn) và đổi điểm lấy voucher. */
export function VoucherTab({ onChanged }) {
  const { addToast } = useApp()
  const { canRead, owner, context, data, loading, error, reload } = useLoyaltyData(
    { tk: options => getLoyaltyCuaToi(options, 1), uuDai: getUuDaiDoiDuoc, voucher: getVoucherCuaToi })
  const writing = useRef(false)
  const [chon, setChon] = useState(null), [busy, setBusy] = useState(false), [maDoiMoi, setMaDoiMoi] = useState(null)
  useEffect(() => { setChon(null); setMaDoiMoi(null) }, [owner])
  const nhom = useMemo(() => gopVoucher(data?.voucher ?? []), [data])

  async function xacNhanDoi() {
    if (!chon || writing.current) return
    const activeOwner = owner
    writing.current = true; setBusy(true)
    try {
      const r = await doiVoucher(chon.MaUuDai)
      if (context.current !== activeOwner) return
      setMaDoiMoi(r.data.MaDoi); setChon(null)
      addToast({ type: 'success', title: 'Đổi voucher thành công', message: `${r.data.TenUuDai}, dùng đến hết ${ngayVN(r.data.HanSuDung)}.` })
      reload(); onChanged?.()
    } catch (e) {
      if (context.current !== activeOwner) return
      const unknown = e.uncertain || !e.status || e.status >= 500
      setChon(null)
      addToast({ type: 'error', code: e.code, message: unknown
        ? 'Chưa nhận được kết quả đổi voucher. Tải lại để kiểm tra điểm và voucher trước khi đổi lần nữa.'
        : e.message })
      reload()
    } finally { writing.current = false; setBusy(false) }
  }

  if (!canRead) return <p className="text-sm text-slate-500">Đăng nhập bằng tài khoản hội viên để xem voucher của mình.</p>
  const diem = Number(data?.tk.TongQuan?.DiemHienTai || 0)
  return <div className="space-y-6">
    <TieuDe icon={Ticket} title="Voucher" loading={loading} busy={busy} onReload={reload} />
    {error && <p role="alert" className="text-sm text-red-600">{error}</p>}
    {loading && !data && <p role="status" className="text-sm text-slate-500">Đang tải voucher...</p>}

    {data && <section>
      <div className="flex flex-wrap items-baseline justify-between gap-2 mb-3">
        <h4 className="font-bold text-slate-800 text-sm">Voucher của tôi</h4>
        <span className="text-xs text-slate-500">{data.voucher.length} voucher chưa dùng</span>
      </div>
      {!nhom.length ? <p className="text-sm text-slate-500">Bạn chưa có voucher còn hạn. Đổi điểm ở bên dưới để nhận voucher.</p> :
        <div className="grid grid-cols-1 xl:grid-cols-2 gap-3">
          {nhom.map(g => <TheVoucher key={g.key} g={g} moi={maDoiMoi != null && g.maDoi.has(maDoiMoi)} />)}
        </div>}
      {!!nhom.length && <p className="text-xs text-slate-500 mt-2">Mỗi voucher dùng một lần. Báo lễ tân hoặc chọn khi gia hạn trực tuyến.</p>}
    </section>}

    {data && <section className="border-t border-slate-100 pt-5">
      <div className="flex flex-wrap items-baseline justify-between gap-2 mb-3">
        <h4 className="font-bold text-slate-800 text-sm flex items-center gap-2"><Gift className="w-4 h-4 text-accent" /> Đổi điểm lấy voucher</h4>
        <span className="text-sm">Bạn đang có <strong className="text-accent">{points(diem)}</strong></span>
      </div>
      {!data.uuDai.length ? <p className="text-sm text-slate-500">Hiện chưa có ưu đãi mở đổi.</p> :
        <div className="divide-y divide-slate-100 border border-slate-200 rounded-xl">
          {data.uuDai.map(u => <div key={u.MaUuDai} className="flex items-center gap-4 p-3">
            <div className="w-14 h-14 shrink-0 rounded-lg bg-emerald-50 text-accent flex items-center justify-center font-black">{menhGia(u.GiaTriGiam)}</div>
            <div className="flex-1 min-w-0">
              <div className="font-semibold text-sm text-slate-800">{u.TenUuDai}</div>
              <div className="text-xs text-slate-500">Giảm {money(u.GiaTriGiam)} · Hạn {u.SoNgayHieuLuc} ngày sau khi đổi</div>
            </div>
            <div className="text-right shrink-0">
              <div className="font-bold text-sm text-slate-800">{points(u.DiemCanDoi)}</div>
              {!u.DuDiem && <div className="text-[11px] text-slate-400">Thiếu {points(Number(u.DiemCanDoi) - diem)}</div>}
            </div>
            <button className="btn-primary text-xs px-3 py-1.5 shrink-0" disabled={!u.DuDiem || busy || loading} onClick={() => setChon(u)}>Đổi</button>
          </div>)}
        </div>}
    </section>}

    <Modal open={!!chon} title="Xác nhận đổi điểm" onClose={() => { if (!writing.current) setChon(null) }}>
      {chon && <div className="space-y-4 text-sm">
        <p>Đổi <strong>{points(chon.DiemCanDoi)}</strong> lấy <strong>{chon.TenUuDai}</strong> (giảm {money(chon.GiaTriGiam)}).</p>
        <p>Điểm còn lại sau khi đổi: <strong>{points(diem - Number(chon.DiemCanDoi))}</strong>. Voucher dùng được {chon.SoNgayHieuLuc} ngày, một lần; đổi rồi không hoàn điểm.</p>
        <div className="flex gap-2">
          <button type="button" className="btn-secondary flex-1" disabled={busy} onClick={() => setChon(null)}>Quay lại</button>
          <button type="button" className="btn-primary flex-1" disabled={busy} onClick={xacNhanDoi}>{busy ? 'Đang đổi...' : 'Xác nhận đổi'}</button>
        </div>
      </div>}
    </Modal>
  </div>
}
