import CompactList from '../../components/CompactList'
import { formatDate } from '../../utils/formatDate'
import { displayLabel } from '../../utils/displayLabel'
import React, { useState } from 'react'
import { Award, Gift } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import {
  MOCK_LOYALTY_DETAIL
} from '../../mock'

function formatVND(n) {
  return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n || 0)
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
          <Gift className="w-4 h-4 text-accent" /> Đổi điểm lấy Voucher ưu đãi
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
          <CompactList items={lichSuDiem} label="Tìm lịch sử điểm">{visibleRows => (<table className="w-full text-xs">
            <thead><tr className="text-slate-500 border-b"><th className="text-left pb-1">Ngày</th><th className="text-left pb-1">Nội dung</th><th className="text-right pb-1">Điểm</th></tr></thead>
            <tbody>
              {visibleRows.map(l => (
                <tr key={l.MaLSTichDiem} className="border-b border-slate-50">
                  <td className="py-2">{formatDate(l.NgayPhatSinh)}</td>
                  <td className="py-2">{l.MoTa}</td>
                  <td className={`py-2 text-right font-bold ${l.SoDiemBienDong >= 0 ? 'text-emerald-600' : 'text-red-600'}`}>
                    {l.SoDiemBienDong >= 0 ? `+${l.SoDiemBienDong}` : l.SoDiemBienDong}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>)}</CompactList>
        </div>
        <div>
          <h4 className="font-bold text-slate-700 text-xs uppercase mb-2">Lịch sử chi tiêu & Lên hạng</h4>
          <CompactList items={MOCK_LOYALTY_DETAIL.lichSuChiTieu} label="Tìm lịch sử chi tiêu">{visibleRows => (<table className="w-full text-xs mb-3">
            <thead><tr className="text-slate-500 border-b"><th className="text-left pb-1">HĐ</th><th className="text-left pb-1">Ngày</th><th className="text-right pb-1">Số tiền</th></tr></thead>
            <tbody>
              {visibleRows.map(hd => (
                <tr key={hd.MaHD} className="border-b border-slate-50">
                  <td className="py-2 font-mono">#{hd.MaHD}</td>
                  <td className="py-2">{formatDate(hd.NgayLap)} ({displayLabel(hd.KenhBan)})</td>
                  <td className="py-2 text-right font-semibold">{formatVND(hd.ThanhTien)}</td>
                </tr>
              ))}
            </tbody>
          </table>)}</CompactList>
          {MOCK_LOYALTY_DETAIL.lichSuHang.map((h, i) => (
            <div key={i} className="text-xs text-slate-600 bg-slate-50 p-2 rounded">
              {formatDate(h.NgayThayDoi)}: <b>{h.HangCu} → {h.HangMoi}</b> ({h.LyDo})
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}
