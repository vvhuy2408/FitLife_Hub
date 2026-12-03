import React, { useState, useEffect } from 'react'
import { Banknote, CreditCard, QrCode } from 'lucide-react'
import Modal from '../../components/Modal'

// Bước xác nhận thu tiền trước khi lập hóa đơn (Quyên, dùng cho màn bán gói và bán lẻ).
// Mô hình CSDL hiện có chỉ ghi HOA_DON khi thanh toán đã thành công, nên web phải để
// nhân viên xác nhận đã thu tiền rồi mới gọi API. Thông tin ở bước này (tiền khách đưa,
// xác nhận POS/VNPay) chỉ hiển thị, không lưu vào CSDL vì schema không có cột tương ứng.
const LABEL = { TienMat: 'Tiền mặt', The: 'Thẻ / ATM', VNPay: 'VNPay' }
const MENH_GIA = [50000, 100000, 200000, 500000]

function formatVND(n) {
  return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Number(n) || 0)
}

// Gợi ý tiền khách đưa: đúng số tiền và các mức làm tròn lên theo mệnh giá thường gặp.
export function goiYTienKhachDua(soTien) {
  const tien = Math.max(0, Math.round(Number(soTien) || 0))
  const goiY = new Set([tien])
  for (const m of MENH_GIA) goiY.add(Math.ceil(tien / m) * m)
  return [...goiY].filter(v => v >= tien).sort((a, b) => a - b).slice(0, 4)
}

// Mã QR minh họa (không phải QR VNPay thật): lưới ô vuông sinh từ số tiền.
function QrMinhHoa({ seed }) {
  const n = 21, cells = []
  let x = (Number(seed) || 1) % 2147483647
  for (let r = 0; r < n; r++) for (let c = 0; c < n; c++) {
    const goc = (r < 7 && c < 7) || (r < 7 && c >= n - 7) || (r >= n - 7 && c < 7)
    x = (x * 48271) % 2147483647
    const on = goc ? (r % 6 === 0 || c % 6 === 0 || (r % 6 > 1 && r % 6 < 5 && c % 6 > 1 && c % 6 < 5) || r === n - 1 || c === n - 1) : x % 3 === 0
    if (on) cells.push(<rect key={`${r}-${c}`} x={c} y={r} width="1" height="1" />)
  }
  return <svg viewBox={`-1 -1 ${n + 2} ${n + 2}`} className="w-40 h-40 bg-white" fill="#0f172a">{cells}</svg>
}

export default function XacNhanThanhToan({ open, soTien, phuongThuc, dangXuLy, onHuy, onXacNhan }) {
  const [khachDua, setKhachDua] = useState('')
  const [daXacNhan, setDaXacNhan] = useState(false)
  useEffect(() => { if (open) { setKhachDua(''); setDaXacNhan(false) } }, [open, phuongThuc, soTien])

  const tien = Number(soTien) || 0
  const dua = Number(String(khachDua).replace(/\D/g, '')) || 0
  const duTien = phuongThuc !== 'TienMat' || tien === 0 || dua >= tien
  const hopLe = phuongThuc === 'TienMat' ? duTien : daXacNhan
  const xacNhan = () => {
    if (!hopLe || dangXuLy) return
    onXacNhan(phuongThuc === 'TienMat' ? { khachDua: tien === 0 ? 0 : dua, tienThoi: tien === 0 ? 0 : dua - tien } : {})
  }

  return (
    <Modal busy={dangXuLy} open={open} onClose={dangXuLy ? () => {} : onHuy} title="Xác nhận thanh toán" size="md">
      <div className="flex flex-col gap-4">
        <div className="flex items-center justify-between bg-slate-50 rounded-xl px-4 py-3">
          <div className="text-sm text-slate-600">Khách phải trả · {LABEL[phuongThuc]}</div>
          <div className="text-2xl font-bold text-accent">{formatVND(tien)}</div>
        </div>

        {phuongThuc === 'TienMat' && (
          tien === 0
            ? <div className="text-sm text-slate-600">Không cần thu tiền.</div>
            : <div className="flex flex-col gap-3">
                <div className="flex items-center gap-2 text-sm font-semibold text-slate-700"><Banknote className="w-4 h-4 text-accent" />Tiền khách đưa</div>
                <input className="input-field text-lg" inputMode="numeric" placeholder="Nhập số tiền khách đưa"
                  value={khachDua} onChange={e => setKhachDua(e.target.value.replace(/[^\d.]/g, ''))} />
                <div className="flex gap-2 flex-wrap">
                  {goiYTienKhachDua(tien).map((v, i) => (
                    <button key={v} type="button" className="btn-secondary text-sm" onClick={() => setKhachDua(String(v))}>
                      {i === 0 ? 'Đúng số tiền' : formatVND(v)}
                    </button>
                  ))}
                </div>
                <div className={`flex justify-between text-sm rounded-lg px-3 py-2 ${duTien ? 'bg-emerald-50 text-emerald-800' : 'bg-red-50 text-red-700'}`}>
                  <span>{duTien ? 'Tiền thối' : 'Khách đưa chưa đủ'}</span>
                  <span className="font-bold">{duTien ? formatVND(dua - tien) : `thiếu ${formatVND(tien - dua)}`}</span>
                </div>
              </div>
        )}

        {phuongThuc === 'The' && (
          <div className="flex items-center gap-2 text-sm text-slate-600">
            <CreditCard className="w-4 h-4 text-accent" />Mời khách thanh toán {formatVND(tien)} trên máy POS.
          </div>
        )}

        {phuongThuc === 'VNPay' && (
          <div className="flex gap-4 items-center">
            <QrMinhHoa seed={tien} />
            <div className="text-sm text-slate-600 flex flex-col gap-2">
              <div className="flex items-center gap-2 font-semibold text-slate-700"><QrCode className="w-4 h-4 text-accent" />Quét mã để thanh toán</div>
              <div>Số tiền: <b>{formatVND(tien)}</b></div>
            </div>
          </div>
        )}

        {phuongThuc !== 'TienMat' && (
          <label className="flex items-center gap-2 text-sm font-medium text-slate-700 cursor-pointer">
            <input type="checkbox" className="accent-accent w-4 h-4" checked={daXacNhan} onChange={e => setDaXacNhan(e.target.checked)} />
            {phuongThuc === 'The' ? 'Giao dịch thẻ thành công' : 'Đã nhận tiền qua VNPay'}
          </label>
        )}

        <div className="flex gap-2">
          <button type="button" className="btn-secondary flex-1" onClick={onHuy} disabled={dangXuLy}>Quay lại</button>
          <button type="button" className="btn-primary flex-1" onClick={xacNhan} disabled={!hopLe || dangXuLy}>
            {dangXuLy ? 'Đang lập hóa đơn...' : 'Xác nhận đã thu tiền'}
          </button>
        </div>
      </div>
    </Modal>
  )
}
