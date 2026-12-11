import CompactList from '../../components/CompactList'
import { formatDate } from '../../utils/formatDate'
import React, { useEffect, useRef, useState } from 'react'
import { Search, CreditCard } from 'lucide-react'
import RefreshButton from '../../components/RefreshButton'
import { useApp } from '../../context/AppContext'
import TokenConnection from '../TokenConnection'
import { useAuthSession } from '../auth-session'
import { timTheoTen, traCuuHoiVien } from './lookup-api'

const KINDS = { SDT: 'Số điện thoại', CCCD: 'CCCD', maHV: 'Mã hội viên', maThe: 'Mã thẻ', MaQR: 'Mã QR', hoTen: 'Họ tên' }
const EFFECT = { ConHieuLuc: 'Còn hiệu lực', ChuaBatDau: 'Chưa bắt đầu', HetHan: 'Hết hạn', HetBuoi: 'Hết buổi', KhongHieuLuc: 'Không còn hiệu lực' }
const CONTRACT = { DangHoatDong: 'Đang hoạt động', HetHan: 'Hết hạn', DaHuy: 'Đã hủy' }
const day = formatDate

export default function TraCuuNhanhGoiTab() {
  const { currentAccount } = useApp()
  const session = useAuthSession()
  const canRead = session?.account.id === currentAccount.id && currentAccount.role === 'LeTan'
  const owner = `${currentAccount.id}-${session?.generation ?? 0}`
  const [kind, setKind] = useState('SDT'), [value, setValue] = useState('')
  const [profile, setProfile] = useState(null), [matches, setMatches] = useState([])
  const [more, setMore] = useState(false), [searched, setSearched] = useState(false)
  const [dataOwner, setDataOwner] = useState(null), [lastLookup, setLastLookup] = useState(null)
  const [loading, setLoading] = useState(false), [error, setError] = useState('')
  const controller = useRef(null), sequence = useRef(0), context = useRef(owner)
  context.current = owner
  function clear() {
    controller.current?.abort(); ++sequence.current
    setProfile(null); setMatches([]); setMore(false); setSearched(false)
    setLastLookup(null); setLoading(false); setError('')
  }
  useEffect(() => {
    clear(); setValue('')
    return () => { controller.current?.abort(); ++sequence.current }
  }, [owner])

  async function search(lookup, byName = false, keepMatches = false) {
    if (!canRead) return
    controller.current?.abort()
    const pending = new AbortController(), seq = ++sequence.current, activeOwner = owner
    controller.current = pending
    setLoading(true); setError(''); setProfile(null); setLastLookup(null)
    if (!keepMatches) { setMatches([]); setMore(false); setSearched(false) }
    try {
      const r = byName ? await timTheoTen(lookup.hoTen, { signal: pending.signal }) : await traCuuHoiVien(lookup, { signal: pending.signal })
      if (pending.signal.aborted || context.current !== activeOwner || seq !== sequence.current) return
      setDataOwner(activeOwner); setSearched(true)
      if (byName) { setMatches(r.data.KetQua); setMore(r.data.ConKetQua) }
      else { setProfile(r.data); setLastLookup(lookup) }
    } catch (e) {
      if (!pending.signal.aborted && context.current === activeOwner && seq === sequence.current) setError(e.message)
    } finally {
      if (context.current === activeOwner && seq === sequence.current) setLoading(false)
    }
  }
  const visible = canRead && dataOwner === owner
  const selected = visible ? profile : null
  const choices = visible && matches.length ? matches : selected ? [{ ...selected, SDTAn: selected.SDT }] : []

  return (
    <div className="space-y-4">
      <TokenConnection />
      {!canRead ? <p className="text-sm text-slate-500">Kết nối bằng tài khoản lễ tân để tra cứu hội viên và tình trạng gói tại quầy.</p> : <>
        <form className="card p-4 flex flex-wrap items-end gap-3" aria-label="Tra cứu hội viên" onSubmit={e => {
          e.preventDefault(); search({ [kind]: kind === 'MaQR' ? value : value.trim() }, kind === 'hoTen')
        }}>
          <label className="block min-w-40"><span className="label">Tìm theo</span><select aria-label="Tìm theo" className="input-field" value={kind} onChange={e => { clear(); setKind(e.target.value); setValue('') }}>
            {Object.entries(KINDS).map(([key, label]) => <option key={key} value={key}>{label}</option>)}
          </select></label>
          <label className="block flex-1 min-w-48"><span className="label">{KINDS[kind]}</span><input className="input-field" aria-label="Giá trị tra cứu" required minLength={kind === 'hoTen' ? 2 : 1}
            maxLength={kind === 'MaQR' ? 255 : kind === 'SDT' ? 15 : kind === 'hoTen' ? 100 : 20} value={value}
            placeholder={`Nhập ${KINDS[kind].toLowerCase()}...`} onChange={e => { clear(); setValue(e.target.value) }} /></label>
          <button className="btn-primary flex items-center gap-2" disabled={loading}><Search className="w-4 h-4" /> {loading ? 'Đang tra cứu...' : 'Tra cứu nhanh'}</button>
        </form>
        <p className="text-xs text-slate-500">Nhập số điện thoại, CCCD hoặc tên để tìm hội viên. Chọn hội viên trong danh sách để xem thông tin thẻ và gói dịch vụ.</p>
        {error && <p role="alert" className="text-sm text-red-600 bg-red-50 border border-red-200 rounded-xl p-3">{error}</p>}
        {loading && <p role="status" className="text-sm text-slate-500">Đang tải dữ liệu hội viên...</p>}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
          <div className="card p-4 space-y-2">
            <h3 className="text-xs font-bold uppercase text-slate-500">Hội viên tìm thấy ({choices.length})</h3>
            {more && visible && <p className="text-xs text-amber-700">Chỉ hiển thị 50 kết quả đầu. Nhập họ tên cụ thể hơn để thu hẹp danh sách.</p>}
            {choices.map(hv => <button key={hv.MaHV} onClick={() => search({ maHV: hv.MaHV }, false, true)}
              className={`w-full text-left p-3 rounded-lg border transition ${selected?.MaHV === hv.MaHV ? 'border-accent bg-accent-light' : 'border-slate-200 hover:bg-slate-50'}`}>
              <div className="font-semibold text-sm text-slate-800">{hv.HoTen}</div><div className="text-xs text-slate-500">Mã HV: {hv.MaHV} · SĐT: {hv.SDTAn}</div><div className="text-xs text-slate-500">{hv.TenCN}</div>
            </button>)}
            {!choices.length && <p className="text-sm text-slate-400 py-4">{visible && searched ? 'Không tìm thấy hội viên.' : 'Nhập thông tin để tìm hội viên.'}</p>}
          </div>
          <div className="lg:col-span-2 card p-5 min-w-0">
            {!selected ? <p className="text-sm text-slate-400 text-center py-8">{matches.length && visible ? 'Chọn hội viên bên trái để xem chi tiết thẻ và gói.' : 'Thông tin thẻ và gói sẽ hiển thị tại đây.'}</p> : <div className="space-y-5">
              <div className="flex flex-wrap items-start justify-between gap-3 border-b border-slate-100 pb-3">
                <div><h3 className="font-bold text-slate-800 text-base">{selected.HoTen}</h3><p className="text-xs text-slate-500 mt-1">Mã HV: {selected.MaHV} · SĐT: {selected.SDT}</p><p className="text-xs text-slate-500">Cơ sở gốc: {selected.TenCN} · Hạng: {selected.TenHang || '—'}</p></div>
                <RefreshButton label="Tải lại thông tin" loading={loading} onClick={() => search(lastLookup, false, true)} />
              </div>
              <div className="space-y-2"><h4 className="text-xs font-bold uppercase text-slate-500 flex items-center gap-1"><CreditCard className="w-4 h-4" /> Thẻ hội viên</h4>
                {!selected.The.length && <p className="text-sm text-slate-500">Hội viên chưa được cấp thẻ.</p>}
                {selected.The.map(card => <div key={card.MaThe} className={`rounded-lg border p-3 text-sm space-y-1 ${card.MaThe === selected.MaTheTraCuu ? 'border-accent bg-accent-light' : 'border-slate-200 bg-slate-50'}`}>
                  <div className="flex flex-wrap justify-between gap-2"><span className="font-semibold">Thẻ #{card.MaThe}{card.MaThe === selected.MaTheTraCuu ? ' · Thẻ đang tra cứu' : ''}</span><span className={`badge ${card.TrangThai === 'DangHoatDong' ? 'bg-emerald-100 text-emerald-700' : 'bg-red-100 text-red-700'}`}>{card.TrangThai === 'DangHoatDong' ? 'Đang hoạt động' : 'Đã khóa'}</span></div>
                  <div className="font-mono text-xs break-all text-slate-500">QR: {card.MaQR}</div>
                </div>)}
              </div>
              <div><h4 className="text-xs font-bold uppercase text-slate-500 mb-3">Gói dịch vụ đã đăng ký</h4>
                {!selected.DangKy.length ? <p className="text-sm text-slate-500">Hội viên chưa đăng ký gói dịch vụ.</p> : <CompactList items={selected.DangKy} label="Tìm gói của hội viên" placeholder="Tên gói dịch vụ...">{visibleRows => (<div className="overflow-x-auto"><table className="w-full text-sm">
                  <thead><tr className="text-xs text-slate-500 border-b border-slate-100">{['Tên gói / Phạm vi', 'Thời hạn', 'Buổi PT', 'Tình trạng sử dụng'].map(label => <th key={label} className="text-left pb-2 pr-3 font-semibold">{label}</th>)}</tr></thead>
                  <tbody>{visibleRows.map(g => <tr key={g.MaDK} className="border-b border-slate-50">
                    <td className="py-3 pr-3"><div className="font-medium">{g.TenGoi}</div><div className="text-xs text-slate-500">{g.LoaiGoi === 'TronGoi' ? 'Toàn chuỗi' : g.TenCN}</div></td>
                    <td className="py-3 pr-3 text-xs whitespace-nowrap">{day(g.NgayBatDau)}<br />{g.LoaiGoi === 'GoiPT' ? 'Theo số buổi' : `đến ${day(g.NgayHetHan)}`}</td>
                    <td className="py-3 pr-3 text-xs">{g.LoaiGoi === 'GoiPT' ? <><div>Còn: {g.SoBuoiConLai}</div><div>Đã đặt: {g.SoBuoiDaDat}</div><div className="font-semibold text-accent">Khả dụng: {g.SoBuoiKhaDung}</div></> : '—'}</td>
                    <td className="py-3"><span className={`badge ${g.TinhTrangSuDung === 'ConHieuLuc' ? 'bg-emerald-100 text-emerald-700' : 'bg-slate-100 text-slate-500'}`}>{EFFECT[g.TinhTrangSuDung] || 'Chưa xác định'}</span><div className="text-xs text-slate-500 mt-1">Hợp đồng: {CONTRACT[g.TrangThai] || g.TrangThai}</div></td>
                  </tr>)}</tbody>
                </table></div>)}</CompactList>}
              </div>
              <p className="text-xs text-slate-500">Thông tin tại thời điểm tra cứu. Quyền vào cổng còn phụ thuộc thẻ, gói và chi nhánh tại lúc check-in.</p>
            </div>}
          </div>
        </div>
      </>}
    </div>
  )
}
