import React, { useState } from 'react'
import { ShoppingBag, Boxes, ClipboardPlus, AlertTriangle, Plus, Trash2, CheckCircle } from 'lucide-react'
import { useApp } from '../../context/AppContext'
import { MOCK_SAN_PHAM_TON_KHO, MOCK_PHIEU_KHO, MOCK_HV_DANH_SACH } from '../../mock'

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
      addToast({ type: 'warning', message: 'Vui lòng chọn ít nhất 1 sản phẩm (BR-CN11-01).' })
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
            <ShoppingBag className="w-4 h-4 text-accent" /> CN11: Sản phẩm & Tồn kho ({currentAccount.TenCN})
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
          <label className="label">Đối tượng mua (BR-CN11-02)</label>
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

/** CN17 — Nhập kho và điều chỉnh tồn kho */
export function NhapDieuChinhKhoTab() {
  const { addToast, currentAccount } = useApp()
  const [tonKho, setTonKho] = useState(MOCK_SAN_PHAM_TON_KHO)
  const [loaiPhieu, setLoaiPhieu] = useState('NhapKho')
  const [lyDo, setLyDo] = useState('')
  const [dongPhieu, setDongPhieu] = useState([{ MaSP: tonKho[0]?.MaSP || 101, SoLuong: 10 }])
  const [lichSu, setLichSu] = useState(MOCK_PHIEU_KHO)

  function themDong() {
    const chon = new Set(dongPhieu.map(d => Number(d.MaSP)))
    const conLai = tonKho.find(sp => !chon.has(sp.MaSP))
    if (!conLai) {
      addToast({ type: 'warning', message: 'Mỗi sản phẩm chỉ xuất hiện 1 dòng trong phiếu (BR-CN17-02).' })
      return
    }
    setDongPhieu(prev => [...prev, { MaSP: conLai.MaSP, SoLuong: 5 }])
  }

  function handleLuuPhieu(e) {
    e.preventDefault()
    if (loaiPhieu === 'DieuChinh' && !lyDo.trim()) {
      addToast({ type: 'error', message: 'Phiếu điều chỉnh bắt buộc phải ghi lý do (BR-CN17-01).' })
      return
    }
    const maSet = new Set(dongPhieu.map(d => Number(d.MaSP)))
    if (maSet.size !== dongPhieu.length) {
      addToast({ type: 'error', message: 'Không được lặp cùng 1 sản phẩm trên nhiều dòng phiếu (BR-CN17-02).' })
      return
    }
    setTonKho(prev => prev.map(sp => {
      const dong = dongPhieu.find(d => Number(d.MaSP) === sp.MaSP)
      if (!dong) return sp
      return { ...sp, SoLuongTon: Math.max(0, sp.SoLuongTon + Number(dong.SoLuong)) }
    }))
    setLichSu(prev => [{
      MaPhieu: Date.now().toString().slice(-4), LoaiPhieu: loaiPhieu, MaCN: currentAccount.MaCN || 1,
      NgayLap: new Date().toISOString().replace('T', ' ').slice(0, 16),
      NguoiLap: currentAccount.name, LyDo: lyDo || 'Nhập kho định kỳ', SoDong: dongPhieu.length,
    }, ...prev])
    setLyDo('')
    addToast({ type: 'success', message: `Đã lưu phiếu ${loaiPhieu === 'NhapKho' ? 'Nhập kho' : 'Điều chỉnh'} thành công.` })
  }

  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <form onSubmit={handleLuuPhieu} className="card p-5 space-y-4">
        <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
          <ClipboardPlus className="w-4 h-4 text-accent" /> CN17: Lập phiếu nhập kho / điều chỉnh tồn kho
        </h3>
        <p className="text-xs text-amber-700">Dữ liệu mẫu. Phiếu chỉ được lưu trong phiên mở màn hình này.</p>
        <div className="grid grid-cols-2 gap-3">
          <div>
            <label className="label">Loại phiếu</label>
            <select className="input-field" value={loaiPhieu} onChange={e => setLoaiPhieu(e.target.value)}>
              <option value="NhapKho">Nhập kho (+)</option>
              <option value="DieuChinh">Điều chỉnh (+/-)</option>
            </select>
          </div>
          <div>
            <label className="label">Lý do {loaiPhieu === 'DieuChinh' ? '*' : '(tùy chọn)'}</label>
            <input className="input-field" placeholder="Nhập lô mới / Kiểm kê..." value={lyDo} onChange={e => setLyDo(e.target.value)} />
          </div>
        </div>

        <div className="space-y-2">
          <div className="flex justify-between items-center">
            <span className="label mb-0">Chi tiết sản phẩm</span>
            <button type="button" onClick={themDong} className="text-xs text-accent font-semibold flex items-center gap-1">
              <Plus className="w-3.5 h-3.5" /> Thêm dòng
            </button>
          </div>
          {dongPhieu.map((d, idx) => (
            <div key={idx} className="flex gap-2 items-center">
              <select className="input-field flex-1" value={d.MaSP}
                onChange={e => setDongPhieu(prev => prev.map((x, i) => i === idx ? { ...x, MaSP: Number(e.target.value) } : x))}>
                {tonKho.map(sp => <option key={sp.MaSP} value={sp.MaSP}>{sp.TenSP} (Tồn: {sp.SoLuongTon})</option>)}
              </select>
              <input type="number" className="input-field w-24" value={d.SoLuong}
                onChange={e => setDongPhieu(prev => prev.map((x, i) => i === idx ? { ...x, SoLuong: Number(e.target.value) } : x))} />
              {dongPhieu.length > 1 && (
                <button type="button" onClick={() => setDongPhieu(prev => prev.filter((_, i) => i !== idx))} className="text-red-500">
                  <Trash2 className="w-4 h-4" />
                </button>
              )}
            </div>
          ))}
        </div>
        <button type="submit" className="btn-primary w-full">Xác nhận ghi phiếu kho</button>
      </form>

      <div className="card p-5">
        <h3 className="font-bold text-slate-800 text-sm mb-3">Lịch sử phiếu kho gần đây</h3>
        <table className="w-full text-xs">
          <thead><tr className="text-slate-500 border-b">
            <th className="text-left pb-2">Mã</th><th className="text-left pb-2">Loại</th><th className="text-left pb-2">Lý do</th><th className="text-right pb-2">Số dòng</th>
          </tr></thead>
          <tbody>
            {lichSu.map(p => (
              <tr key={p.MaPhieu} className="border-b border-slate-50">
                <td className="py-2 font-mono">#{p.MaPhieu}</td>
                <td className="py-2"><span className={`badge ${p.LoaiPhieu === 'NhapKho' ? 'bg-emerald-100 text-emerald-700' : 'bg-amber-100 text-amber-700'}`}>{p.LoaiPhieu}</span></td>
                <td className="py-2">{p.LyDo}<div className="text-slate-400">{p.NgayLap} · {p.NguoiLap}</div></td>
                <td className="py-2 text-right font-bold">{p.SoDong}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}

/** CN15 — Quản lý chi nhánh xem báo cáo tồn kho thực phẩm bổ sung & phụ kiện */
export function BaoCaoTonKhoTab() {
  const { currentAccount } = useApp()
  const [danhMuc, setDanhMuc] = useState('Tất cả')
  const rows = MOCK_SAN_PHAM_TON_KHO.filter(sp => danhMuc === 'Tất cả' || sp.TenDanhMuc === danhMuc)
  const sapHet = rows.filter(r => r.SoLuongTon <= r.MucCanhBao).length

  return (
    <div className="card p-5 space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h3 className="font-bold text-slate-800 text-sm flex items-center gap-2">
            <Boxes className="w-4 h-4 text-accent" /> CN15: Báo cáo tồn kho TP bổ sung & Phụ kiện ({currentAccount.TenCN})
          </h3>
          {sapHet > 0 && (
            <p className="text-xs text-amber-700 mt-1 flex items-center gap-1">
              <AlertTriangle className="w-3.5 h-3.5" /> Có {sapHet} mặt hàng dưới mức cảnh báo cần nhập bổ sung.
            </p>
          )}
        </div>
        <select className="input-field w-48" value={danhMuc} onChange={e => setDanhMuc(e.target.value)}>
          <option value="Tất cả">Tất cả danh mục</option>
          <option value="Thực phẩm bổ sung">Thực phẩm bổ sung</option>
          <option value="Phụ kiện tập luyện">Phụ kiện tập luyện</option>
        </select>
      </div>
      <table className="w-full text-sm">
        <thead><tr className="text-xs text-slate-500 border-b">
          <th className="text-left pb-2">MaSP</th>
          <th className="text-left pb-2">Tên sản phẩm</th>
          <th className="text-left pb-2">Danh mục</th>
          <th className="text-right pb-2">Đơn giá</th>
          <th className="text-right pb-2">Tồn kho</th>
          <th className="text-right pb-2">Cảnh báo</th>
        </tr></thead>
        <tbody>
          {rows.map(sp => (
            <tr key={sp.MaSP} className="border-b border-slate-50 hover:bg-slate-50">
              <td className="py-2 font-mono text-xs">{sp.MaSP}</td>
              <td className="py-2 font-semibold">{sp.TenSP}</td>
              <td className="py-2 text-xs text-slate-500">{sp.TenDanhMuc}</td>
              <td className="py-2 text-right">{formatVND(sp.GiaBan)}</td>
              <td className="py-2 text-right font-bold">{sp.SoLuongTon} {sp.DonVi}</td>
              <td className="py-2 text-right">
                <span className={`badge ${sp.SoLuongTon <= sp.MucCanhBao ? 'bg-red-100 text-red-700' : 'bg-emerald-100 text-emerald-700'}`}>
                  {sp.SoLuongTon <= sp.MucCanhBao ? 'Sắp hết' : 'Đủ hàng'}
                </span>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}
