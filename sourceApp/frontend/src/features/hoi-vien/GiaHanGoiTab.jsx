import CompactList from '../../components/CompactList'
import React, { useEffect, useRef, useState } from 'react'
import { CreditCard } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import Modal from '../../components/Modal'
import { useApp } from '../../context/AppContext'
import { useAuthSession } from '../auth-session'
import { getRenewalData, getRenewalInvoice, renewPackage } from './renewal-api'
import { formatDate } from '../../utils/formatDate'

const money = value => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Number(value) || 0)
const pendingMembers = new Set()
function pending(maHV, value) {
  const key = `fitlife-cn03-pending-${maHV}`
  if (value !== undefined) {
    if (value) pendingMembers.add(maHV); else pendingMembers.delete(maHV)
    try { if (value) sessionStorage.setItem(key, '1'); else sessionStorage.removeItem(key) } catch { /* Chế độ riêng tư vẫn giữ chặn trong bộ nhớ. */ }
  }
  try { return pendingMembers.has(maHV) || sessionStorage.getItem(key) === '1' } catch { return pendingMembers.has(maHV) }
}

export default function GiaHanGoiTab({ onRenewed }) {
  const { currentAccount } = useApp(), session = useAuthSession()
  const maHV = currentAccount.MaHV
  const canRead = currentAccount.role === 'HoiVien' && session?.account.id === currentAccount.id
  const owner = `${currentAccount.id}-${session?.generation ?? 0}`
  const context = useRef(owner), writing = useRef(false), reading = useRef(0), invoiceVersion = useRef(0)
  context.current = owner
  const [snapshot, setSnapshot] = useState(null), [reload, setReload] = useState(0)
  const [loading, setLoading] = useState(false), [busy, setBusy] = useState(false), [fresh, setFresh] = useState(false)
  const [error, setError] = useState(''), [invoiceError, setInvoiceError] = useState(''), [invoiceLoading, setInvoiceLoading] = useState(false)
  const [maDK, setMaDK] = useState(''), [maGoi, setMaGoi] = useState(''), [maDoi, setMaDoi] = useState(''), [method, setMethod] = useState('VNPay')
  const [confirm, setConfirm] = useState(false), [accepted, setAccepted] = useState(false)
  const [receipt, setReceipt] = useState(null), [uncertain, setUncertain] = useState(false)
  const visible = canRead && snapshot?.owner === owner
  const registrations = visible ? snapshot.registrations.filter(d => !d.ChuaBatDau && d.TrangThai !== 'DaHuy') : []
  const registration = registrations.find(d => String(d.MaDK) === maDK)
  const packages = visible ? snapshot.packages.filter(g => g.LoaiGoi === registration?.LoaiGoi && ['TronGoi', 'GoiPT'].includes(g.LoaiGoi)) : []
  const selected = packages.find(g => String(g.MaGoi) === maGoi)
  const voucher = visible ? snapshot.vouchers.find(v => String(v.MaDoi) === maDoi) : null
  const total = Math.max(0, Number(selected?.GiaTien || 0) - Number(voucher?.GiaTriGiam || 0))
  const ready = visible && fresh && !loading && !busy && !invoiceLoading && !uncertain && !receipt

  useEffect(() => {
    context.current = owner
    setSnapshot(null); setReceipt(null); setMaDK(''); setMaGoi(''); setMaDoi(''); setConfirm(false); setAccepted(false)
    setError(''); setInvoiceError(''); setInvoiceLoading(false); setFresh(false); setBusy(writing.current)
    setUncertain(canRead && pending(maHV)); ++invoiceVersion.current
    return () => { context.current = null; ++reading.current; ++invoiceVersion.current }
  }, [owner, canRead, maHV])
  useEffect(() => {
    const abort = new AbortController(), version = ++reading.current
    if (!canRead || !maHV) return () => abort.abort()
    setLoading(true); setFresh(false)
    getRenewalData(maHV, { signal: abort.signal }).then(data => {
      if (abort.signal.aborted || version !== reading.current || context.current !== owner) return
      setSnapshot({ ...data, owner }); setFresh(true); setError('')
      setMaDK(''); setMaGoi(''); setMaDoi('')
    }).catch(e => {
      if (!abort.signal.aborted && version === reading.current && context.current === owner) setError(e.message)
    }).finally(() => { if (!abort.signal.aborted && version === reading.current && context.current === owner) setLoading(false) })
    return () => abort.abort()
  }, [owner, canRead, maHV, reload])

  async function viewInvoice(id) {
    if (writing.current) return
    const version = ++invoiceVersion.current, activeOwner = owner
    setInvoiceLoading(true); setInvoiceError('')
    try {
      const r = await getRenewalInvoice(id)
      if (context.current === activeOwner && version === invoiceVersion.current) setReceipt(r.data)
    } catch (e) {
      if (context.current === activeOwner && version === invoiceVersion.current) setInvoiceError(e.message)
    } finally { if (context.current === activeOwner && version === invoiceVersion.current) setInvoiceLoading(false) }
  }
  async function pay() {
    if (!ready || !selected || !registration || !accepted || !confirm || writing.current) return
    const activeOwner = owner
    const body = { phuongThucTT: method, maDKGiaHan: registration.MaDK, danhSachGoi: [{ maGoi: selected.MaGoi, soLuong: 1 }], ...(maDoi ? { maDoi: Number(maDoi) } : {}) }
    writing.current = true; pending(maHV, true); setBusy(true); setError(''); ++invoiceVersion.current
    try {
      const r = await renewPackage(body)
      if (!Number.isInteger(r.data?.MaHD) || r.data.MaHD < 1) throw Object.assign(new Error('Chưa nhận được mã hóa đơn. Hãy đối chiếu lịch sử, không thanh toán lại.'), { code: 'INVALID_RESPONSE' })
      // 201 có MaHD là đã commit, kể cả khi backend chưa đọc lại được chi tiết.
      pending(maHV, false)
      if (context.current !== activeOwner) return
      setReceipt(r.data); setConfirm(false); setAccepted(false); setUncertain(false); setFresh(false)
      setReload(n => n + 1); onRenewed?.()
    } catch (e) {
      const unknown = e.uncertain || !e.status || e.status >= 500 || e.code === 'INVALID_RESPONSE'
      pending(maHV, unknown)
      if (context.current !== activeOwner) return
      setUncertain(unknown); setConfirm(false); setAccepted(false); setFresh(false)
      setError(e.message)
    } finally {
      writing.current = false
      if (context.current !== null) setBusy(false)
    }
  }
  function refresh() { if (!writing.current) { setConfirm(false); setAccepted(false); setReload(n => n + 1) } }

  if (!canRead) return <p className="text-sm text-slate-500">Đăng nhập bằng tài khoản hội viên để gia hạn gói của mình.</p>
  return <div className="space-y-4">
    <div className="flex flex-wrap justify-between items-center gap-3">
      <h3 className="font-bold text-slate-800 flex items-center gap-2"><CreditCard className="w-4 h-4 text-accent" /> Gia hạn gói trực tuyến</h3>
      <RefreshButton label="Tải lại gói và hóa đơn" loading={loading} disabled={busy} onClick={refresh} />
    </div>
    <p className="text-sm text-amber-800 bg-amber-50 rounded-xl p-3">Thanh toán thử, không trừ tiền thật. Xác nhận để lưu hóa đơn và gói gia hạn.</p>
    <p className="text-sm text-slate-500">Thẻ hội viên cần còn hoạt động. Mỗi lần gia hạn một gói cùng loại; lịch sử cũ được giữ lại.</p>
    {error && <p role="alert" className="text-sm text-red-600">{error}</p>}
    {uncertain && <p role="alert" className="text-sm text-amber-800 bg-amber-50 rounded-xl p-3">Chưa xác định kết quả lần gia hạn trước. Không thanh toán lại. Tải lại hóa đơn, mở hóa đơn để đối chiếu; nếu chưa rõ, liên hệ lễ tân.</p>}
    {loading && <p role="status" className="text-sm text-slate-500">Đang tải gói, voucher và hóa đơn...</p>}
    {!fresh && !loading && !busy && !uncertain && <p className="text-sm text-amber-700">Tải lại gói và hóa đơn trước khi tiếp tục.</p>}
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <form aria-label="Gia hạn gói" className="border border-slate-200 rounded-xl p-4 space-y-3" onSubmit={e => { e.preventDefault(); if (ready && selected) { setAccepted(false); setConfirm(true) } }}>
        <fieldset disabled={!ready} className="space-y-3">
          <label className="block"><span className="label">Đăng ký muốn gia hạn</span><select aria-label="Đăng ký muốn gia hạn" className="input-field" required value={maDK} onChange={e => { setMaDK(e.target.value); setMaGoi(''); setMaDoi('') }}>
            <option value="">Chọn đăng ký đã bắt đầu</option>
            {registrations.map(d => <option key={d.MaDK} value={d.MaDK}>{d.TenGoi}{d.NgayBatDau ? ` · Bắt đầu ${formatDate(d.NgayBatDau)}` : ''} · {d.ConHieuLuc ? 'Còn hiệu lực' : 'Đã hết hạn / hết buổi'}</option>)}
          </select></label>
          {visible && !registrations.length && <p className="text-sm text-slate-500">Chưa có đăng ký phù hợp. Liên hệ lễ tân để mua gói đầu tiên.</p>}
          <label className="block"><span className="label">Gói gia hạn</span><select aria-label="Gói gia hạn" className="input-field" required value={maGoi} onChange={e => setMaGoi(e.target.value)}>
            <option value="">Chọn gói cùng loại</option>
            {packages.map(g => <option key={g.MaGoi} value={g.MaGoi}>{g.TenGoi} · {g.LoaiGoi === 'GoiPT' ? `${g.SoBuoiPT} buổi` : `${g.ThoiHanThang} tháng`} · {money(g.GiaTien)}</option>)}
          </select></label>
          {registration && <p className="text-xs text-slate-500">{registration.LoaiGoi === 'GoiPT' ? 'Tạo đăng ký PT riêng, giữ chi nhánh của đăng ký cũ; không cộng vào số buổi cũ.' : 'Gói còn hiệu lực được nối tiếp sau chuỗi gói đã mua. Gói hết hạn bắt đầu từ ngày thanh toán (giờ Việt Nam).'} Ngày và số buổi chính thức xem trên hóa đơn sau xác nhận.</p>}
          <label className="block"><span className="label">Voucher đã đổi</span><select aria-label="Voucher gia hạn" className="input-field" value={maDoi} onChange={e => setMaDoi(e.target.value)}>
            <option value="">Không dùng voucher</option>
            {visible && snapshot.vouchers.map(v => <option key={v.MaDoi} value={v.MaDoi}>{v.TenUuDai} · giảm {money(v.GiaTriGiam)} · đến {formatDate(v.HanSuDung)}</option>)}
          </select></label>
          <label className="block"><span className="label">Phương thức thanh toán</span><select aria-label="Phương thức gia hạn" className="input-field" value={method} onChange={e => setMethod(e.target.value)}>
            <option value="VNPay">VNPay (mô phỏng)</option><option value="The">Thẻ / ATM (mô phỏng)</option>
          </select></label>
          <div className="bg-slate-50 rounded-xl p-3 text-sm flex justify-between"><span>Tạm tính</span><strong className="text-accent">{money(total)}</strong></div>
          <p className="text-xs text-slate-500">Tổng tiền và thời hạn gói được chốt khi xác nhận, rồi ghi trên hóa đơn.</p>
          <button className="btn-primary w-full" disabled={!ready || !selected} type="submit">{busy ? 'Đang gia hạn...' : 'Tiếp tục gia hạn'}</button>
        </fieldset>
      </form>
      <div className="space-y-3 min-w-0">
        {receipt && <section aria-label="Kết quả gia hạn" className="border border-emerald-200 bg-emerald-50 rounded-xl p-4 space-y-2 text-sm">
          <h4 className="font-bold text-emerald-800">Chi tiết hóa đơn</h4>
          {receipt.ThanhTien != null && <p>Đã ghi nhận: <strong>{money(receipt.ThanhTien)}</strong> · Điểm cộng: {receipt.DiemCong ?? 0}</p>}
          {receipt.PhuongThucTT && <p>{receipt.KenhBan === 'Online' ? 'Trực tuyến' : 'Tại quầy'} · {receipt.PhuongThucTT === 'VNPay' ? 'VNPay' : receipt.PhuongThucTT === 'The' ? 'Thẻ / ATM' : 'Tiền mặt'}{receipt.TenVoucher ? ` · ${receipt.TenVoucher}` : ''}</p>}
          {receipt.CanhBao && <p>{receipt.CanhBao}</p>}
          {receipt.DangKyMoi?.map(d => <p key={d.MaDK}>Gói vừa gia hạn: {d.TenGoi} · {formatDate(d.NgayBatDau)} → {formatDate(d.NgayHetHan, `${d.SoBuoiTong} buổi PT`)}</p>)}
          <RefreshButton label="Tải lại hóa đơn" loading={invoiceLoading} disabled={busy} onClick={() => viewInvoice(receipt.MaHD)} />
          {uncertain ? <><p>Chỉ xác nhận đối chiếu nếu hóa đơn này đúng lần gia hạn vừa thực hiện.</p><button type="button" className="btn-secondary" disabled={busy || invoiceLoading || receipt.KenhBan !== 'Online' || !receipt.DangKyMoi?.length} onClick={() => { pending(maHV, false); setUncertain(false); refresh(); onRenewed?.() }}>Đã đối chiếu, kết thúc lượt này</button></>
            : <button type="button" className="btn-secondary" disabled={busy || loading || !fresh} onClick={() => { setReceipt(null); setMaDK(''); setMaGoi(''); setMaDoi('') }}>Gia hạn gói khác</button>}
        </section>}
        {invoiceError && <p role="alert" className="text-sm text-red-600">{invoiceError}</p>}
        {invoiceLoading && <p role="status" className="text-sm text-slate-500">Đang đọc hóa đơn...</p>}
        <h4 className="font-bold text-sm text-slate-800">Hóa đơn gần đây của bạn</h4>
        {visible && !snapshot.invoices.length && <p className="text-sm text-slate-500">Chưa có hóa đơn.</p>}
        {visible && <CompactList items={snapshot.invoices} label="Tìm lịch sử gia hạn" placeholder="Thông tin hóa đơn hoặc chi nhánh...">{visibleRows => <>{visibleRows.map(h => <div key={h.MaHD} data-testid={`renewal-invoice-${h.MaHD}`} className="flex flex-wrap items-center justify-between gap-2 border border-slate-100 rounded-xl p-3 text-sm">
          <div><p className="font-semibold">{h.KenhBan === 'Online' ? 'Thanh toán trực tuyến' : 'Thanh toán tại quầy'} · {money(h.ThanhTien)}</p><p className="text-xs text-slate-500">{formatDate(h.NgayLapVN)} {h.NgayLapVN?.slice(11, 16)} · {h.TenCN}</p></div>
          <button type="button" className="btn-secondary text-xs" disabled={busy || invoiceLoading} onClick={() => viewInvoice(h.MaHD)}>Xem hóa đơn</button>
        </div>)}</>}</CompactList>}
      </div>
    </div>
    <Modal busy={busy} open={confirm && canRead} title="Xác nhận gia hạn demo" onClose={() => { if (!writing.current) setConfirm(false) }}>
      <div className="space-y-4 text-sm">
        <p>{selected?.TenGoi} · {method === 'VNPay' ? 'VNPay' : 'Thẻ / ATM'} · Tạm tính <strong>{money(total)}</strong></p>
        <p>Đây là thanh toán mô phỏng, không thu tiền thật. Xác nhận sẽ ghi hóa đơn và tạo một đăng ký mới.</p>
        <label className="flex gap-2 items-start"><input type="checkbox" checked={accepted} disabled={busy} onChange={e => setAccepted(e.target.checked)} />Tôi đồng ý thực hiện gia hạn trên CSDL demo.</label>
        <div className="flex gap-2"><button type="button" className="btn-secondary flex-1" disabled={busy} onClick={() => setConfirm(false)}>Quay lại</button><button type="button" className="btn-primary flex-1" disabled={busy || !accepted || !ready} onClick={pay}>{busy ? 'Đang ghi nhận...' : 'Xác nhận gia hạn demo'}</button></div>
      </div>
    </Modal>
  </div>
}
