import React, { useState, useEffect } from 'react'
import {
  BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Cell
} from 'recharts'
import {
  TrendingUp, Users, DollarSign, Building2,
  AlertTriangle, Trophy, ArrowRightLeft
} from 'lucide-react'
import { useApp } from '../../context/AppContext'
import StatCard from '../../components/StatCard'
import Modal from '../../components/Modal'
import {
  baoCaoLapDayDoanhThu, baoCao12ChiNhanh6Thang,
  dieuChuyenNhanSu, baoCaoHoaHongThang, getDanhSachNhanSu
} from './api'

const SUB_TABS = ['Lấp đầy & Doanh thu (KB5)', 'So sánh 12 Chi nhánh (KB8)', 'Điều chuyển & Hoa hồng (KB4)']

function formatVND(n) {
  if (!n) return '0 đ'
  if (n >= 1e9) return (n/1e9).toFixed(1) + ' tỷ'
  if (n >= 1e6) return (n/1e6).toFixed(0) + ' triệu đ'
  return new Intl.NumberFormat('vi-VN').format(n) + ' đ'
}

const CONG_SUAT_COLOR = {
  'Thấp': 'bg-blue-100 text-blue-700',
  'Bình thường': 'bg-emerald-100 text-emerald-700',
  'Đông đúc': 'bg-amber-100 text-amber-700',
  'Quá tải': 'bg-red-100 text-red-700',
}

export default function BaoCaoPage() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const isQuanLy = currentAccount.role === 'QuanLy'
  const isGiamDoc = currentAccount.role === 'GiamDoc'

  const [subTab, setSubTab] = useState(0)

  // KB5
  const [kb5Filter, setKb5Filter] = useState({
    MaCN: isQuanLy ? currentAccount.MaCN : 1,
    TuNgay: '2026-11-01', DenNgay: '2026-11-21',
    LoaiKy: 'NGAY', MocThoiGian: '',
  })
  const [kb5Data, setKb5Data] = useState(null)
  const [kb5Loading, setKb5Loading] = useState(false)

  // KB8
  const [ngayChot, setNgayChot] = useState('2026-11-21')
  const [kb8Data, setKb8Data] = useState(null)
  const [kb8Loading, setKb8Loading] = useState(false)

  // KB4
  const [dsDCNhanSu, setDsDCNhanSu] = useState([])
  const [dcForm, setDcForm] = useState({ MaNV: '', MaCN_Moi: '', NgayBatDau_Moi: '' })
  const [dcResult, setDcResult] = useState(null)
  const [dcLoading, setDcLoading] = useState(false)
  const [conflictModal, setConflictModal] = useState(false)

  const [hhFilter, setHhFilter] = useState({ Thang: 10, Nam: 2026, MaCN: isQuanLy ? currentAccount.MaCN : '' })
  const [hhData, setHhData] = useState(null)
  const [hhLoading, setHhLoading] = useState(false)

  useEffect(() => {
    getDanhSachNhanSu().then(r => setDsDCNhanSu(r.data || []))
  }, [])

  async function loadKB5() {
    setKb5Loading(true)
    const t0 = Date.now()
    const r = await baoCaoLapDayDoanhThu(kb5Filter)
    setApiLatency(Date.now() - t0)
    setKb5Loading(false)
    if (r.success) setKb5Data(r)
    else addToast({ type: 'error', message: r.message, code: r.code })
  }

  async function loadKB8() {
    setKb8Loading(true)
    const t0 = Date.now()
    const r = await baoCao12ChiNhanh6Thang({ NgayChot: ngayChot })
    setApiLatency(Date.now() - t0)
    setKb8Loading(false)
    if (r.success) setKb8Data(r)
    else addToast({ type: 'error', message: r.message, code: r.code })
  }

  async function handleDieuChuyen() {
    if (!dcForm.MaNV || !dcForm.MaCN_Moi || !dcForm.NgayBatDau_Moi) {
      addToast({ type: 'warning', message: 'Vui lòng điền đầy đủ thông tin điều chuyển.' })
      return
    }
    setDcLoading(true)
    const r = await dieuChuyenNhanSu({
      MaNV: parseInt(dcForm.MaNV), MaCN_Moi: parseInt(dcForm.MaCN_Moi),
      NgayBatDau_Moi: dcForm.NgayBatDau_Moi, MaNV_Duyet: currentAccount.MaNV,
    })
    setDcLoading(false)
    if (r.success) {
      setDcResult(r.data)
      addToast({ type: 'success', title: 'Điều chuyển thành công', message: r.data.ThongBao })
    } else if (r.code === '54007') {
      setConflictModal(true)
      addToast({ type: 'error', title: 'Xung đột lịch PT (RB-REL-03)', message: r.message, code: r.code })
    } else {
      addToast({ type: 'error', title: 'Lỗi điều chuyển', message: r.message, code: r.code })
    }
  }

  async function loadHoaHong() {
    setHhLoading(true)
    const t0 = Date.now()
    const r = await baoCaoHoaHongThang(hhFilter)
    setApiLatency(Date.now() - t0)
    setHhLoading(false)
    if (r.success) setHhData(r)
    else addToast({ type: 'error', message: r.message, code: r.code })
  }

  const selNhanSu = dsDCNhanSu.find(n => n.MaNV === parseInt(dcForm.MaNV))

  // Bar chart color
  const barColor = (pct) => pct > 80 ? '#EF4444' : pct > 60 ? '#F59E0B' : '#10B981'

  return (
    <div className="flex flex-col gap-4">
      {/* Sub-tabs */}
      <div className="flex gap-1">
        {SUB_TABS.map((t, i) => (
          <button key={i} onClick={() => setSubTab(i)}
            className={`tab-btn flex-1 text-xs ${subTab === i ? 'active' : ''}`}>
            {t}
          </button>
        ))}
      </div>

      {/* ══ KB5: Lấp đầy & Doanh thu ══ */}
      {subTab === 0 && (
        <div className="flex flex-col gap-4">
          {/* Filter */}
          <div className="card p-4">
            <div className="flex flex-wrap gap-3 items-end">
              <div>
                <label className="label">Chi nhánh</label>
                <select className="input-field w-44"
                  value={kb5Filter.MaCN}
                  disabled={isQuanLy}
                  onChange={e => setKb5Filter(f => ({ ...f, MaCN: parseInt(e.target.value) }))}>
                  {Array.from({ length: 12 }, (_, i) => (
                    <option key={i+1} value={i+1}>Chi nhánh {i+1}</option>
                  ))}
                </select>
              </div>
              <div>
                <label className="label">Mốc thời gian thực</label>
                <input type="datetime-local" className="input-field w-52"
                  value={kb5Filter.MocThoiGian}
                  onChange={e => setKb5Filter(f => ({ ...f, MocThoiGian: e.target.value }))} />
              </div>
              <div>
                <label className="label">Từ ngày</label>
                <input type="date" className="input-field w-36" value={kb5Filter.TuNgay}
                  onChange={e => setKb5Filter(f => ({ ...f, TuNgay: e.target.value }))} />
              </div>
              <div>
                <label className="label">Đến ngày</label>
                <input type="date" className="input-field w-36" value={kb5Filter.DenNgay}
                  onChange={e => setKb5Filter(f => ({ ...f, DenNgay: e.target.value }))} />
              </div>
              <div>
                <label className="label">Loại kỳ</label>
                <select className="input-field w-28" value={kb5Filter.LoaiKy}
                  onChange={e => setKb5Filter(f => ({ ...f, LoaiKy: e.target.value }))}>
                  {['NGAY','THANG','QUY','NAM'].map(k => <option key={k}>{k}</option>)}
                </select>
              </div>
              <button className="btn-primary px-6" onClick={loadKB5} disabled={kb5Loading}>
                {kb5Loading ? 'Đang tải...' : 'Xem báo cáo'}
              </button>
            </div>
          </div>

          {kb5Data && (
            <>
              {/* KPI */}
              <div className="grid grid-cols-3 gap-4">
                <div className="card p-5">
                  <div className="label mb-1">Lấp đầy cửa sổ 90 phút</div>
                  <div className="text-2xl font-black text-slate-800">
                    {kb5Data.kpiLapDay.SoKhachDangTapUocTinh}
                    <span className="text-sm text-slate-400 font-normal"> / {kb5Data.kpiLapDay.SucChuaToiDa}</span>
                  </div>
                  <div className="flex items-center gap-2 mt-2">
                    <div className="text-accent font-bold">{kb5Data.kpiLapDay.TyLeLapDayUocTinhPhanTram}%</div>
                    <span className={`badge text-xs ${CONG_SUAT_COLOR[kb5Data.kpiLapDay.TrangThaiCongSuat]}`}>
                      {kb5Data.kpiLapDay.TrangThaiCongSuat}
                    </span>
                  </div>
                </div>
                <StatCard title="Tổng hóa đơn" value={kb5Data.kpiDoanhThu.TongSoHoaDon}
                  icon={Users} color="blue" sub="trong kỳ" />
                <StatCard title="Tổng doanh thu" value={formatVND(kb5Data.kpiDoanhThu.TongDoanhThu)}
                  icon={DollarSign} color="emerald" sub="trong kỳ" />
              </div>

              {/* Biểu đồ 24h */}
              <div className="card p-5">
                <h3 className="font-bold text-slate-700 mb-4">Biểu đồ tỷ lệ lấp đầy 24 khung giờ (ước tính)</h3>
                <ResponsiveContainer width="100%" height={220}>
                  <BarChart data={kb5Data.khungGio} margin={{ top: 0, right: 0, left: 0, bottom: 0 }}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#f1f5f9" />
                    <XAxis dataKey="KhungGioHienThi" tick={{ fontSize: 10 }}
                      interval={3} tickFormatter={v => v.split(':')[0] + 'h'} />
                    <YAxis tick={{ fontSize: 11 }} tickFormatter={v => v + '%'} domain={[0, 25]} />
                    <Tooltip formatter={(v) => [`${v}%`, 'Lấp đầy ước tính']}
                      labelFormatter={l => `Khung giờ ${l}`} />
                    <Bar dataKey="TyLeLapDayUocTinhPhanTram" radius={[3,3,0,0]}>
                      {kb5Data.khungGio.map((entry, i) => (
                        <Cell key={i} fill={barColor(entry.TyLeLapDayUocTinhPhanTram)} />
                      ))}
                    </Bar>
                  </BarChart>
                </ResponsiveContainer>
              </div>

              {/* Bảng doanh thu */}
              <div className="card p-5">
                <h3 className="font-bold text-slate-700 mb-3">Doanh thu chi nhánh theo kỳ</h3>
                <table className="w-full text-sm">
                  <thead><tr className="text-xs text-slate-500 border-b border-slate-100">
                    <th className="text-left pb-2">Kỳ báo cáo</th>
                    <th className="text-right pb-2">Số HĐ</th>
                    <th className="text-right pb-2">Tổng doanh thu</th>
                    <th className="text-right pb-2">TB/HĐ</th>
                  </tr></thead>
                  <tbody>
                    {kb5Data.doanhThu.map((r, i) => (
                      <tr key={i} className="border-b border-slate-50">
                        <td className="py-2">{r.KyBaoCao}</td>
                        <td className="text-right">{r.TongSoHoaDon}</td>
                        <td className="text-right font-semibold text-accent">{formatVND(r.TongDoanhThu)}</td>
                        <td className="text-right text-slate-500">{formatVND(r.DoanhThuTrungBinhMoiHoaDon)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </>
          )}
        </div>
      )}

      {/* ══ KB8: 12 Chi nhánh 6 tháng ══ */}
      {subTab === 1 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4 flex items-end gap-3">
            <div>
              <label className="label">Ngày chốt báo cáo</label>
              <input type="date" className="input-field w-44" value={ngayChot}
                onChange={e => setNgayChot(e.target.value)} />
            </div>
            <button className="btn-primary px-6" onClick={loadKB8} disabled={kb8Loading}>
              {kb8Loading ? 'Đang tải...' : 'Xem báo cáo 6 tháng'}
            </button>
          </div>

          {kb8Data && (
            <div className="flex gap-4">
              {/* Bảng 12 chi nhánh */}
              <div className="card p-5 flex-1">
                <h3 className="font-bold text-slate-700 mb-3 flex items-center gap-2">
                  <Building2 className="w-4 h-4 text-accent" />
                  So sánh 12 chi nhánh · {kb8Data.tuNgay} → {kb8Data.denNgay}
                </h3>
                <table className="w-full text-sm">
                  <thead><tr className="text-xs text-slate-500 border-b border-slate-100">
                    <th className="text-center pb-2 w-10">#</th>
                    <th className="text-left pb-2">Tên chi nhánh</th>
                    <th className="text-right pb-2">Số HĐ</th>
                    <th className="text-right pb-2">Doanh thu</th>
                    <th className="text-right pb-2">Tỷ trọng</th>
                  </tr></thead>
                  <tbody>
                    {kb8Data.chiNhanh.map(cn => (
                      <tr key={cn.MaCN} className="border-b border-slate-50 hover:bg-slate-50">
                        <td className="py-2 text-center">
                          <span className={`inline-flex items-center justify-center w-5 h-5 rounded-full text-xs font-bold
                            ${cn.XepHangDoanhThu === 1 ? 'bg-amber-400 text-white' :
                              cn.XepHangDoanhThu === 2 ? 'bg-slate-400 text-white' :
                              cn.XepHangDoanhThu === 3 ? 'bg-orange-400 text-white' : 'bg-slate-100 text-slate-500'}`}>
                            {cn.XepHangDoanhThu}
                          </span>
                        </td>
                        <td className="text-sm font-medium text-slate-800">{cn.TenCN}</td>
                        <td className="text-right text-slate-600">{cn.SoHoaDon}</td>
                        <td className="text-right font-semibold text-accent">{formatVND(cn.TongDoanhThu)}</td>
                        <td className="text-right text-slate-500">{cn.TyTrong}%</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              {/* Bảng top gói */}
              <div className="card p-5 w-80 shrink-0">
                <h3 className="font-bold text-slate-700 mb-3 flex items-center gap-2">
                  <Trophy className="w-4 h-4 text-amber-500" /> Top Gói Dịch Vụ 6 Tháng
                </h3>
                <div className="space-y-3">
                  {kb8Data.topGoi.map(g => (
                    <div key={g.MaGoi} className="border border-slate-200 rounded-xl p-3">
                      <div className="flex items-start justify-between mb-1.5">
                        <div className="font-semibold text-sm text-slate-800 leading-tight">{g.TenGoi}</div>
                        <div className="flex gap-1 flex-wrap justify-end">
                          {g.TopSoLuong && <span className="badge bg-amber-100 text-amber-700 text-xs">TOP 1 SL</span>}
                          {g.TopDoanhThu && <span className="badge bg-emerald-100 text-emerald-700 text-xs">TOP 1 DT</span>}
                        </div>
                      </div>
                      <div className="flex justify-between text-xs text-slate-500">
                        <span>{g.TongSoLuongBan} lượt bán <span className="text-slate-400">(#{g.XepHangSoLuong})</span></span>
                        <span className="font-semibold text-accent">{formatVND(g.TongDoanhThuGoi)}</span>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}
        </div>
      )}

      {/* ══ KB4: Điều chuyển & Hoa hồng ══ */}
      {subTab === 2 && (
        <div className="flex flex-col gap-4">
          <div className="flex gap-4">
            {/* Form điều chuyển */}
            <div className="card p-5 flex-1">
              <h3 className="font-bold text-slate-700 mb-4 flex items-center gap-2">
                <ArrowRightLeft className="w-4 h-4 text-accent" /> Điều chuyển nhân sự
              </h3>
              <div className="space-y-3 mb-4">
                <div>
                  <label className="label">Chọn nhân viên</label>
                  <select className="input-field"
                    value={dcForm.MaNV} onChange={e => setDcForm(f => ({ ...f, MaNV: e.target.value }))}>
                    <option value="">— Chọn nhân sự —</option>
                    {dsDCNhanSu.map(n => (
                      <option key={n.MaNV} value={n.MaNV}>{n.HoTen} (MaNV: {n.MaNV})</option>
                    ))}
                  </select>
                </div>
                {selNhanSu && (
                  <div className="p-3 bg-slate-50 rounded-xl text-xs text-slate-600 space-y-1">
                    <div>Chi nhánh hiện tại: <span className="font-semibold text-slate-800">{selNhanSu.TenCN_HienTai} (MaCN: {selNhanSu.MaCN_HienTai})</span></div>
                    <div>Bắt đầu kỳ hiện tại: <span className="font-semibold">{selNhanSu.NgayBatDauKyHienTai}</span></div>
                  </div>
                )}
                <div>
                  <label className="label">Chi nhánh mới</label>
                  <select className="input-field"
                    value={dcForm.MaCN_Moi} onChange={e => setDcForm(f => ({ ...f, MaCN_Moi: e.target.value }))}>
                    <option value="">— Chọn chi nhánh —</option>
                    {Array.from({ length: 12 }, (_, i) => i+1)
                      .filter(id => id !== selNhanSu?.MaCN_HienTai)
                      .map(id => <option key={id} value={id}>Chi nhánh {id}</option>)
                    }
                  </select>
                </div>
                <div>
                  <label className="label">Ngày bắt đầu tại cơ sở mới</label>
                  <input type="date" className="input-field" value={dcForm.NgayBatDau_Moi}
                    onChange={e => setDcForm(f => ({ ...f, NgayBatDau_Moi: e.target.value }))} />
                </div>
                <div className="text-xs text-slate-400">
                  Người duyệt: <span className="font-semibold text-slate-600">{currentAccount.name} (MaNV: {currentAccount.MaNV})</span>
                  · Lấy từ phiên đăng nhập
                </div>
              </div>
              <button className="btn-primary w-full" onClick={handleDieuChuyen} disabled={dcLoading}>
                {dcLoading ? 'Đang xử lý...' : 'Xác nhận Điều chuyển'}
              </button>

              {dcResult && (
                <div className="mt-4 p-4 bg-emerald-50 border border-emerald-200 rounded-xl text-sm space-y-1">
                  <div className="font-bold text-emerald-700 mb-2">✓ {dcResult.ThongBao}</div>
                  <div>Nhân viên: <span className="font-semibold">{dcResult.HoTenNhanVien}</span></div>
                  <div>{dcResult.TenCN_Cu} → {dcResult.TenCN_Moi}</div>
                  <div>Ngày bắt đầu mới: <span className="font-semibold">{dcResult.NgayBatDau_Moi}</span></div>
                </div>
              )}
            </div>

            {/* Báo cáo hoa hồng */}
            <div className="card p-5 flex-1">
              <h3 className="font-bold text-slate-700 mb-4 flex items-center gap-2">
                <DollarSign className="w-4 h-4 text-accent" /> Báo cáo hoa hồng PT hằng tháng
              </h3>
              <div className="flex gap-3 mb-4">
                <div>
                  <label className="label">Tháng</label>
                  <input type="number" className="input-field w-20" min={1} max={12}
                    value={hhFilter.Thang} onChange={e => setHhFilter(f => ({ ...f, Thang: parseInt(e.target.value) }))} />
                </div>
                <div>
                  <label className="label">Năm</label>
                  <input type="number" className="input-field w-24"
                    value={hhFilter.Nam} onChange={e => setHhFilter(f => ({ ...f, Nam: parseInt(e.target.value) }))} />
                </div>
                <div>
                  <label className="label">Chi nhánh</label>
                  <select className="input-field w-32" value={hhFilter.MaCN}
                    disabled={isQuanLy}
                    onChange={e => setHhFilter(f => ({ ...f, MaCN: e.target.value }))}>
                    <option value="">Tất cả</option>
                    {Array.from({ length: 12 }, (_, i) => (
                      <option key={i+1} value={i+1}>CN {i+1}</option>
                    ))}
                  </select>
                </div>
                <div className="flex items-end">
                  <button className="btn-primary px-4" onClick={loadHoaHong} disabled={hhLoading}>
                    {hhLoading ? '...' : 'Xem'}
                  </button>
                </div>
              </div>

              {hhData && (
                <>
                  <div className="grid grid-cols-3 gap-2 mb-4">
                    {[
                      ['Tổng buổi tập', hhData.kpi.TongBuoiTapToanHeThong, 'toàn hệ thống'],
                      ['Tổng hoa hồng', formatVND(hhData.kpi.TongHoaHongChiTra), 'chi trả'],
                      ['Số HLV', hhData.kpi.SoHLVDuocChiTra, 'được chi trả'],
                    ].map(([t, v, s]) => (
                      <div key={t} className="bg-slate-50 rounded-xl p-3 text-center">
                        <div className="text-xs text-slate-500 mb-1">{t}</div>
                        <div className="font-bold text-slate-800">{v}</div>
                        <div className="text-xs text-slate-400">{s}</div>
                      </div>
                    ))}
                  </div>
                  <table className="w-full text-xs">
                    <thead><tr className="text-slate-500 border-b border-slate-100">
                      {['HLV','Chi nhánh','Buổi','Hoa hồng','TB/buổi'].map(h => (
                        <th key={h} className="text-left pb-2 font-semibold">{h}</th>
                      ))}
                    </tr></thead>
                    <tbody>
                      {hhData.tongHop.map((h, i) => (
                        <tr key={i} className="border-b border-slate-50 hover:bg-slate-50">
                          <td className="py-2 font-semibold text-slate-800">{h.HoTenPT}</td>
                          <td className="text-slate-500">{h.TenChiNhanh}</td>
                          <td>{h.SoBuoiHoanThanh}</td>
                          <td className="text-accent font-bold">{formatVND(h.TongHoaHong)}</td>
                          <td className="text-slate-500">{formatVND(h.HoaHongTrungBinhBuoi)}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </>
              )}
            </div>
          </div>
        </div>
      )}

      {/* Modal xung đột lịch PT */}
      <Modal open={conflictModal} onClose={() => setConflictModal(false)} title="⚠️ Xung đột lịch PT (RB-REL-03)">
        <div className="flex gap-3 items-start mb-4">
          <AlertTriangle className="w-6 h-6 text-amber-500 shrink-0 mt-0.5" />
          <div>
            <p className="font-semibold text-slate-800 mb-2">Không thể thực hiện điều chuyển</p>
            <p className="text-sm text-slate-600">
              Nhân sự này đang có lịch PT đã đặt (<strong>TrangThai: DaDat</strong>) tại chi nhánh cũ
              trong khoảng thời gian sau ngày điều chuyển.
            </p>
            <p className="text-sm text-slate-600 mt-2">
              Mã lỗi: <code className="bg-red-50 text-red-600 px-1 rounded">54007 [E4-05]</code>
            </p>
          </div>
        </div>
        <div className="bg-amber-50 border border-amber-200 rounded-xl p-4 text-sm text-amber-800">
          <strong>Hướng xử lý:</strong> Hủy hoặc dời lịch PT đang xung đột trước khi thực hiện điều chuyển nhân sự.
          Liên hệ quản lý chi nhánh để sắp xếp lại lịch hẹn hội viên.
        </div>
        <div className="flex gap-2 mt-4">
          <button className="btn-secondary flex-1" onClick={() => setConflictModal(false)}>Đóng</button>
          <button className="btn-primary flex-1" onClick={() => setConflictModal(false)}>Đi đến Lịch PT</button>
        </div>
      </Modal>
    </div>
  )
}
