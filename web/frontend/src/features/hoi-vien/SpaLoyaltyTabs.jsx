import React, { useState } from 'react'
import { Sparkles, Award, Gift, Calendar, XCircle } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import {
  MOCK_SPA_KTV, MOCK_SPA_HOA_DON_CHO, MOCK_SPA_LICH_HEN,
  MOCK_LOYALTY_DETAIL
} from '../../mock'

const CA_SPA = [
  { MaCa: 1, TenCa: 'Buổi sáng (09:00 - 10:00)' },
  { MaCa: 2, TenCa: 'Buổi trưa (11:00 - 12:00)' },
  { MaCa: 3, TenCa: 'Buổi chiều (14:00 - 15:00)' },
  { MaCa: 4, TenCa: 'Buổi tối (18:00 - 19:00)' },
]

function formatVND(n) {
  return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n || 0)
}

/** CN06 — Đặt và hủy lịch hẹn Spa theo vé Spa lẻ đã thanh toán */
export function DatLichSpaTab() {
  const { addToast } = useApp()
  const [hoaDons, setHoaDons] = useState(MOCK_SPA_HOA_DON_CHO)
  const [lichHens, setLichHens] = useState(MOCK_SPA_LICH_HEN)
  const [maHD, setMaHD] = useState(MOCK_SPA_HOA_DON_CHO[0]?.MaHD || '')
  const [ngayHen, setNgayHen] = useState('2026-11-30')
  const [maCa, setMaCa] = useState(3)
  const [maKTV, setMaKTV] = useState(MOCK_SPA_KTV[0].MaKTV)

  function handleDatLich(e) {
    e.preventDefault()
    if (!maHD) {
      addToast({ type: 'warning', message: 'Cần có hóa đơn vé Spa lẻ chưa sử dụng (BR-CN06-04).' })
      return
    }
    const ktv = MOCK_SPA_KTV.find(k => k.MaKTV === Number(maKTV))
    const ca = CA_SPA.find(c => c.MaCa === Number(maCa))
    const trung = lichHens.some(l => l.TrangThai === 'DaDat' && l.MaKTV === Number(maKTV) && l.NgayHen === ngayHen && l.TenCa === ca.TenCa)
    if (trung) {
      addToast({ type: 'error', message: 'Kỹ thuật viên đã có lịch trong ca này (BR-CN06-02).' })
      return
    }
    const newItem = {
      MaLichSpa: Date.now(), MaHD: Number(maHD), MaKTV: ktv.MaKTV,
      TenKTV: ktv.HoTen, TenCN: ktv.TenCN, NgayHen: ngayHen, TenCa: ca.TenCa, TrangThai: 'DaDat'
    }
    setLichHens(prev => [newItem, ...prev])
    const remaining = hoaDons.filter(h => h.MaHD !== Number(maHD))
    setHoaDons(remaining)
    setMaHD(remaining[0]?.MaHD || '')
    addToast({ type: 'success', message: `Đã đặt lịch Spa với ${ktv.HoTen} ngày ${ngayHen}.` })
  }

  function handleHuy(lich) {
    setLichHens(prev => prev.map(l => l.MaLichSpa === lich.MaLichSpa ? { ...l, TrangThai: 'Huy' } : l))
    setHoaDons(prev => [...prev, { MaHD: lich.MaHD, NgayLap: lich.NgayHen, TenDichVu: 'Vé Spa Lẻ (Đã hoàn lại)', ThanhTien: 150000, TrangThaiSuDung: 'ChuaDatLich' }])
    addToast({ type: 'success', message: `Đã hủy lịch Spa #${lich.MaLichSpa} và giải phóng hóa đơn #${lich.MaHD}.` })
  }

  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <form onSubmit={handleDatLich} className="space-y-3 border border-slate-200 rounded-xl p-4">
        <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
          <Sparkles className="w-4 h-4 text-accent" /> CN06: Đặt lịch hẹn Spa (theo vé đã thanh toán)
        </h3>
        <div>
          <label className="label">Hóa đơn vé Spa lẻ khả dụng</label>
          <select className="input-field" value={maHD} onChange={e => setMaHD(e.target.value)}>
            {hoaDons.length === 0 && <option value="">Không còn vé Spa lẻ chưa dùng</option>}
            {hoaDons.map(h => (
              <option key={h.MaHD} value={h.MaHD}>HĐ #{h.MaHD} · {h.TenDichVu} ({h.NgayLap})</option>
            ))}
          </select>
        </div>
        <div className="grid grid-cols-2 gap-3">
          <div>
            <label className="label">Ngày hẹn</label>
            <input type="date" className="input-field" value={ngayHen} onChange={e => setNgayHen(e.target.value)} />
          </div>
          <div>
            <label className="label">Ca Spa (60 phút)</label>
            <select className="input-field" value={maCa} onChange={e => setMaCa(e.target.value)}>
              {CA_SPA.map(c => <option key={c.MaCa} value={c.MaCa}>{c.TenCa}</option>)}
            </select>
          </div>
        </div>
        <div>
          <label className="label">Kỹ thuật viên Spa</label>
          <select className="input-field" value={maKTV} onChange={e => setMaKTV(e.target.value)}>
            {MOCK_SPA_KTV.map(k => (
              <option key={k.MaKTV} value={k.MaKTV}>{k.HoTen} — {k.ChuyenMon}</option>
            ))}
          </select>
        </div>
        <button type="submit" className="btn-primary w-full" disabled={!maHD}>Đặt lịch Spa</button>
      </form>

      <div className="space-y-2">
        <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
          <Calendar className="w-4 h-4 text-accent" /> Lịch hẹn Spa của bạn
        </h3>
        {lichHens.map(l => (
          <div key={l.MaLichSpa} className="p-3 rounded-xl border border-slate-200 flex items-center justify-between text-sm">
            <div>
              <div className="font-semibold text-slate-800">{l.NgayHen} · {l.TenCa}</div>
              <div className="text-xs text-slate-500">KTV: {l.TenKTV} · HĐ #{l.MaHD}</div>
            </div>
            <div className="flex items-center gap-2">
              <span className={`badge ${l.TrangThai === 'DaDat' ? 'bg-blue-100 text-blue-700' : l.TrangThai === 'DaHoanThanh' ? 'bg-emerald-100 text-emerald-700' : 'bg-slate-100 text-slate-500'}`}>
                {l.TrangThai}
              </span>
              {l.TrangThai === 'DaDat' && (
                <button onClick={() => handleHuy(l)} className="text-xs text-red-600 hover:underline flex items-center gap-1">
                  <XCircle className="w-3.5 h-3.5" /> Hủy
                </button>
              )}
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}

/** CN12 & CN13 — Hội viên tra cứu Loyalty, hạng, chi tiêu & Đổi điểm lấy Voucher */
export function LoyaltyVaDoiVoucherTab() {
  const { addToast } = useApp()
  const [tk, setTk] = useState(MOCK_LOYALTY_DETAIL.taiKhoan)
  const [lichSuDiem, setLichSuDiem] = useState(MOCK_LOYALTY_DETAIL.lichSuTichDiem)
  const [vouchersDaDoi, setVouchersDaDoi] = useState([])

  function handleDoiVoucher(uuDai) {
    if (tk.DiemHienTai < uuDai.DiemCanDoi) {
      addToast({ type: 'error', message: `Không đủ điểm (cần ${uuDai.DiemCanDoi} điểm, hiện có ${tk.DiemHienTai}).` })
      return
    }
    const code = `FLH-${uuDai.MaUuDai}-${Math.random().toString(36).slice(2, 7).toUpperCase()}`
    setTk(prev => ({ ...prev, DiemHienTai: prev.DiemHienTai - uuDai.DiemCanDoi }))
    setLichSuDiem(prev => [{
      MaLSTichDiem: Date.now(), NgayPhatSinh: new Date().toISOString().slice(0, 10),
      LoaiBienDong: 'DoiVoucher', SoDiemBienDong: -uuDai.DiemCanDoi, MoTa: `Đổi ${uuDai.TenUuDai} (${code})`
    }, ...prev])
    setVouchersDaDoi(prev => [{ code, ...uuDai }, ...prev])
    addToast({ type: 'success', title: 'Đổi voucher thành công', message: `Mã voucher của bạn: ${code}` })
  }

  return (
    <div className="space-y-6">
      {/* CN12: Thẻ tổng quan Loyalty */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-3">
        <div className="p-4 rounded-xl bg-amber-50 border border-amber-200">
          <div className="text-xs text-amber-700 font-semibold flex items-center gap-1"><Award className="w-3.5 h-3.5" /> Hạng hiện tại</div>
          <div className="text-xl font-black text-amber-900 mt-1">{tk.HangHienTai} (x{tk.HeSoTichDiem})</div>
        </div>
        <div className="p-4 rounded-xl bg-blue-50 border border-blue-200">
          <div className="text-xs text-blue-700 font-semibold">Điểm tích lũy hiện tại</div>
          <div className="text-xl font-black text-blue-900 mt-1">{tk.DiemHienTai.toLocaleString('vi-VN')} điểm</div>
        </div>
        <div className="p-4 rounded-xl bg-emerald-50 border border-emerald-200">
          <div className="text-xs text-emerald-700 font-semibold">Chi tiêu 12 tháng</div>
          <div className="text-xl font-black text-emerald-900 mt-1">{formatVND(tk.TongChiTieu12Thang)}</div>
        </div>
        <div className="p-4 rounded-xl bg-purple-50 border border-purple-200">
          <div className="text-xs text-purple-700 font-semibold">Lên hạng {tk.HangKeTiep}</div>
          <div className="text-base font-bold text-purple-900 mt-1">Thiếu {formatVND(tk.ConThieuLenHang)}</div>
        </div>
      </div>

      {/* CN13: Đổi điểm lấy voucher */}
      <div>
        <h3 className="font-bold text-slate-800 text-sm mb-3 flex items-center gap-2">
          <Gift className="w-4 h-4 text-accent" /> CN13: Đổi điểm lấy Voucher ưu đãi
        </h3>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
          {MOCK_LOYALTY_DETAIL.uuDaiDoiDiem.map(u => (
            <div key={u.MaUuDai} className="p-4 rounded-xl border border-slate-200 flex flex-col justify-between gap-3">
              <div>
                <div className="font-semibold text-sm text-slate-800">{u.TenUuDai}</div>
                <div className="text-xs text-slate-500 mt-1">Hạn dùng: {u.HanDungNgay} ngày · Dùng 1 lần</div>
              </div>
              <div className="flex items-center justify-between">
                <span className="font-bold text-accent text-sm">{u.DiemCanDoi} điểm</span>
                <button onClick={() => handleDoiVoucher(u)} className="btn-primary text-xs px-3 py-1.5"
                  disabled={tk.DiemHienTai < u.DiemCanDoi}>
                  Đổi ngay
                </button>
              </div>
            </div>
          ))}
        </div>
        {vouchersDaDoi.length > 0 && (
          <div className="mt-3 p-3 rounded-lg bg-emerald-50 border border-emerald-200 text-xs space-y-1">
            <div className="font-bold text-emerald-800">Voucher vừa đổi:</div>
            {vouchersDaDoi.map(v => (
              <div key={v.code}>• <span className="font-mono font-bold">{v.code}</span> — {v.TenUuDai}</div>
            ))}
          </div>
        )}
      </div>

      {/* CN12: Lịch sử tích điểm & chi tiêu */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <div>
          <h4 className="font-bold text-slate-700 text-xs uppercase mb-2">Lịch sử tích / đổi điểm</h4>
          <table className="w-full text-xs">
            <thead><tr className="text-slate-500 border-b"><th className="text-left pb-1">Ngày</th><th className="text-left pb-1">Nội dung</th><th className="text-right pb-1">Điểm</th></tr></thead>
            <tbody>
              {lichSuDiem.map(l => (
                <tr key={l.MaLSTichDiem} className="border-b border-slate-50">
                  <td className="py-2">{l.NgayPhatSinh}</td>
                  <td className="py-2">{l.MoTa}</td>
                  <td className={`py-2 text-right font-bold ${l.SoDiemBienDong >= 0 ? 'text-emerald-600' : 'text-red-600'}`}>
                    {l.SoDiemBienDong >= 0 ? `+${l.SoDiemBienDong}` : l.SoDiemBienDong}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <div>
          <h4 className="font-bold text-slate-700 text-xs uppercase mb-2">Lịch sử chi tiêu & Lên hạng</h4>
          <table className="w-full text-xs mb-3">
            <thead><tr className="text-slate-500 border-b"><th className="text-left pb-1">HĐ</th><th className="text-left pb-1">Ngày</th><th className="text-right pb-1">Số tiền</th></tr></thead>
            <tbody>
              {MOCK_LOYALTY_DETAIL.lichSuChiTieu.map(hd => (
                <tr key={hd.MaHD} className="border-b border-slate-50">
                  <td className="py-2 font-mono">#{hd.MaHD}</td>
                  <td className="py-2">{hd.NgayLap} ({hd.KenhBan})</td>
                  <td className="py-2 text-right font-semibold">{formatVND(hd.ThanhTien)}</td>
                </tr>
              ))}
            </tbody>
          </table>
          {MOCK_LOYALTY_DETAIL.lichSuHang.map((h, i) => (
            <div key={i} className="text-xs text-slate-600 bg-slate-50 p-2 rounded">
              {h.NgayThayDoi}: <b>{h.HangCu} → {h.HangMoi}</b> ({h.LyDo})
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}
