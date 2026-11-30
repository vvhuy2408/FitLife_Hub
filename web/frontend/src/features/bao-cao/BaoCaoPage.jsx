import React, { useState, useEffect } from 'react'
import {
  BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Cell, PieChart, Pie
} from 'recharts'
import {
  TrendingUp, Users, DollarSign, Building2,
  AlertTriangle, Trophy, ArrowRightLeft, Package,
  Award, Wrench, ShieldCheck, RefreshCw, CheckCircle2, Clock
} from 'lucide-react'
import { useApp } from '../../context/AppContext'
import StatCard from '../../components/StatCard'
import Modal from '../../components/Modal'
import HuyConnection from '../HuyConnection'
import { useHuySession } from '../huy-session'
import {
  USE_MOCK,
  baoCaoLapDayDoanhThu, baoCao12ChiNhanh6Thang,
  dieuChuyenNhanSu, baoCaoHoaHongThang,
  thongKeBanChayCN14, thongKePhanBoHangCN16,
  danhSachNhanSuVaLichSuCN18, danhSachThietBiVaBaoTriCN19,
  capNhatTrangThaiThietBi, traCuuChinhSachHoaHong,
  lapChinhSachHoaHong, pheDuyetChinhSachHoaHong, chayJobTongHopKB5
} from './api'
import { QuanLyHieuSuatHlvTab } from '../pt/PtExtensionTabs'
import { BaoCaoTonKhoTab } from '../ban-goi/RetailInventoryTabs'

const SUB_TABS = [
  'Lấp đầy & Doanh thu (KB5)',
  'So sánh 12 Chi nhánh (KB8)',
  'Điều chuyển & Hoa hồng (KB4)',
  'Top Bán chạy (CN14)',
  'Hạng Hội viên (CN16)',
  'Nhân sự & Lịch sử (CN18)',
  'Thiết bị & Bảo trì (CN19)',
  'Chính sách Hoa hồng',
  'Job 01:00 & Đối soát',
  'Hiệu suất HLV (CN08)',
  'Tồn kho CN (CN15)',
]

function formatVND(n) {
  if (!n) return '0 đ'
  if (n >= 1e9) return (n / 1e9).toFixed(1) + ' tỷ'
  if (n >= 1e6) return (n / 1e6).toFixed(0) + ' triệu đ'
  return new Intl.NumberFormat('vi-VN').format(n) + ' đ'
}

const CONG_SUAT_COLOR = {
  'Thấp': 'bg-blue-100 text-blue-700',
  'Bình thường': 'bg-emerald-100 text-emerald-700',
  'Đông đúc': 'bg-amber-100 text-amber-700',
  'Quá tải': 'bg-red-100 text-red-700',
}

const PIE_COLORS = ['#94A3B8', '#F59E0B', '#3B82F6', '#8B5CF6', '#10B981']

export default function BaoCaoPage() {
  const { currentAccount } = useApp()
  const session = useHuySession()
  const connected = session?.account.id === currentAccount.id &&
    ['GiamDoc', 'QuanLy'].includes(session.account.role)
  return (
    <div className="flex flex-col gap-4">
      <HuyConnection sessionPath="/bao-cao/session" useMock={USE_MOCK} />
      {(USE_MOCK || connected) && <BaoCaoContent key={session?.generation ?? currentAccount.id} />}
    </div>
  )
}

function BaoCaoContent() {
  const { addToast, setApiLatency, currentAccount, commonAuth } = useApp()
  const isQuanLy = currentAccount?.role === 'QuanLy'
  const isGiamDoc = currentAccount?.role === 'GiamDoc'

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
  const [dcForm, setDcForm] = useState({ MaNV: '', MaCN_Moi: '', NgayBatDau_Moi: '' })
  const [dcResult, setDcResult] = useState(null)
  const [dcLoading, setDcLoading] = useState(false)
  const [conflictModal, setConflictModal] = useState(false)

  const [hhFilter, setHhFilter] = useState({ Thang: 10, Nam: 2026, MaCN: isQuanLy ? currentAccount.MaCN : '' })
  const [hhData, setHhData] = useState(null)
  const [hhLoading, setHhLoading] = useState(false)

  // CN14
  const [cn14Filter, setCn14Filter] = useState({
    MaCN: isQuanLy ? currentAccount.MaCN : '',
    TuNgay: '2026-10-01', DenNgay: '2026-10-31',
    TopGoi: 5, TopSanPham: 10
  })
  const [cn14Data, setCn14Data] = useState(null)
  const [cn14Loading, setCn14Loading] = useState(false)

  // CN16
  const [cn16Filter, setCn16Filter] = useState({
    MaCN: isQuanLy ? currentAccount.MaCN : ''
  })
  const [cn16Data, setCn16Data] = useState(null)
  const [cn16Loading, setCn16Loading] = useState(false)

  // CN18
  const [cn18Filter, setCn18Filter] = useState({
    MaCN: isQuanLy ? currentAccount.MaCN : 1,
    CheDoXem: 'TatCa'
  })
  const [cn18Data, setCn18Data] = useState(null)
  const [cn18Loading, setCn18Loading] = useState(false)

  // CN19
  const [cn19Filter, setCn19Filter] = useState({
    MaCN: isQuanLy ? currentAccount.MaCN : 1,
    Loai: '', TrangThai: ''
  })
  const [cn19Data, setCn19Data] = useState(null)
  const [cn19Loading, setCn19Loading] = useState(false)
  const [tbModal, setTbModal] = useState(false)
  const [selThietBi, setSelThietBi] = useState(null)
  const [tbForm, setTbForm] = useState({ TrangThaiMoi: 'DangHoatDong', NgayBaoTriGanNhat: '', HanBaoTriTiepTheo: '' })

  // Chính sách hoa hồng
  const [csFilter, setCsFilter] = useState({
    MaCN: isQuanLy ? currentAccount.MaCN : '',
    LoaiGoi: '', TrangThai: ''
  })
  const [csData, setCsData] = useState([])
  const [csLoading, setCsLoading] = useState(false)
  const [csForm, setCsForm] = useState({
    MaCN: isQuanLy ? currentAccount.MaCN : '',
    LoaiGoi: 'GoiPT', DonGia: '', TyLeHoaHong: 10,
    NgayHieuLuc: '2026-11-01', NgayHetHieuLuc: '', BanHanhNgay: false
  })

  // Job 01:00
  const [jobDate, setJobDate] = useState({ TuNgay: '2026-10-14', DenNgay: '2026-10-14' })
  const [jobResult, setJobResult] = useState(null)
  const [jobLoading, setJobLoading] = useState(false)

  // Tự động điều hướng & khóa đúng chi nhánh khi đổi sang role Quản lý chi nhánh
  useEffect(() => {
    if (isQuanLy && currentAccount?.MaCN) {
      const branchId = currentAccount.MaCN
      setKb5Filter(f => ({ ...f, MaCN: branchId }))
      setHhFilter(f => ({ ...f, MaCN: branchId }))
      setCn14Filter(f => ({ ...f, MaCN: branchId }))
      setCn16Filter(f => ({ ...f, MaCN: branchId }))
      setCn18Filter(f => ({ ...f, MaCN: branchId }))
      setCn19Filter(f => ({ ...f, MaCN: branchId }))
      setCsFilter(f => ({ ...f, MaCN: branchId }))
      setCsForm(f => ({ ...f, MaCN: branchId, BanHanhNgay: false }))
      // Xóa kết quả cũ để tránh hiển thị nhầm dữ liệu chi nhánh khác / toàn chuỗi
      setKb5Data(null)
      setHhData(null)
      setCn14Data(null)
      setCn16Data(null)
      setCn18Data(null)
      setCn19Data(null)
      setCsData([])
      // Nếu đang đứng ở tab So sánh 12 Chi nhánh (toàn chuỗi), chuyển về tab báo cáo chi nhánh
      setSubTab(prev => (prev === 1 ? 0 : prev))
    }
  }, [isQuanLy, currentAccount?.MaCN])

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

  async function loadCN14() {
    setCn14Loading(true)
    const t0 = Date.now()
    const r = await thongKeBanChayCN14({
      ...cn14Filter,
      MaCN: isQuanLy ? currentAccount.MaCN : cn14Filter.MaCN,
    })
    setApiLatency(Date.now() - t0)
    setCn14Loading(false)
    if (r.success) setCn14Data(r)
    else addToast({ type: 'error', message: r.message || 'Lỗi tải thống kê bán chạy', code: r.code })
  }

  async function loadCN16() {
    setCn16Loading(true)
    const t0 = Date.now()
    const r = await thongKePhanBoHangCN16({
      ...cn16Filter,
      MaCN: isQuanLy ? currentAccount.MaCN : cn16Filter.MaCN,
    })
    setApiLatency(Date.now() - t0)
    setCn16Loading(false)
    if (r.success) setCn16Data(r)
    else addToast({ type: 'error', message: r.message || 'Lỗi tải phân bổ hạng', code: r.code })
  }

  async function loadCN18() {
    setCn18Loading(true)
    const t0 = Date.now()
    const r = await danhSachNhanSuVaLichSuCN18({
      ...cn18Filter,
      MaCN: isQuanLy ? currentAccount.MaCN : cn18Filter.MaCN,
    })
    setApiLatency(Date.now() - t0)
    setCn18Loading(false)
    if (r.success) setCn18Data(r)
    else addToast({ type: 'error', message: r.message || 'Lỗi tải nhân sự chi nhánh', code: r.code })
  }

  async function loadCN19() {
    setCn19Loading(true)
    const t0 = Date.now()
    const r = await danhSachThietBiVaBaoTriCN19({
      ...cn19Filter,
      MaCN: isQuanLy ? currentAccount.MaCN : cn19Filter.MaCN,
    })
    setApiLatency(Date.now() - t0)
    setCn19Loading(false)
    if (r.success) setCn19Data(r)
    else addToast({ type: 'error', message: r.message || 'Lỗi tải thiết bị phòng tập', code: r.code })
  }

  async function handleCapNhatThietBi() {
    if (!selThietBi) return
    const r = await capNhatTrangThaiThietBi({
      MaThietBi: selThietBi.MaThietBi,
      TrangThaiMoi: tbForm.TrangThaiMoi,
      NgayBaoTriGanNhat: tbForm.NgayBaoTriGanNhat || null,
      HanBaoTriTiepTheo: tbForm.HanBaoTriTiepTheo || null,
    })
    if (r.success) {
      addToast({ type: 'success', message: 'Cập nhật tình trạng thiết bị thành công.' })
      setTbModal(false)
      loadCN19()
    } else {
      addToast({ type: 'error', message: r.message || 'Lỗi cập nhật thiết bị', code: r.code })
    }
  }

  async function loadChinhSachHoaHong() {
    setCsLoading(true)
    const t0 = Date.now()
    const r = await traCuuChinhSachHoaHong({
      ...csFilter,
      MaCN: isQuanLy ? currentAccount.MaCN : csFilter.MaCN,
    })
    setApiLatency(Date.now() - t0)
    setCsLoading(false)
    if (r.success) setCsData(r.data || [])
    else addToast({ type: 'error', message: r.message || 'Lỗi tra cứu chính sách', code: r.code })
  }

  async function handleLapChinhSach() {
    const r = await lapChinhSachHoaHong({
      MaCN: csForm.MaCN ? parseInt(csForm.MaCN) : null,
      LoaiGoi: csForm.LoaiGoi,
      DonGia: csForm.DonGia ? parseFloat(csForm.DonGia) : null,
      TyLeHoaHong: csForm.TyLeHoaHong ? parseFloat(csForm.TyLeHoaHong) : null,
      NgayHieuLuc: csForm.NgayHieuLuc,
      NgayHetHieuLuc: csForm.NgayHetHieuLuc || null,
      BanHanhNgay: isGiamDoc && csForm.BanHanhNgay
    })
    if (r.success) {
      addToast({ type: 'success', message: 'Tạo chính sách hoa hồng thành công.' })
      loadChinhSachHoaHong()
    } else {
      addToast({ type: 'error', message: r.message || 'Lỗi tạo chính sách', code: r.code })
    }
  }

  async function handleDuyetChinhSach(MaChinhSach, HanhDong) {
    const r = await pheDuyetChinhSachHoaHong({
      MaChinhSach,
      HanhDong
    })
    if (r.success) {
      addToast({ type: 'success', message: `Xử lý ${HanhDong} chính sách thành công.` })
      loadChinhSachHoaHong()
    } else {
      addToast({ type: 'error', message: r.message || 'Lỗi xử lý chính sách', code: r.code })
    }
  }

  async function handleChayJob() {
    setJobLoading(true)
    const t0 = Date.now()
    const r = await chayJobTongHopKB5(jobDate)
    setApiLatency(Date.now() - t0)
    setJobLoading(false)
    if (r.success) {
      setJobResult(r.data)
      addToast({ type: 'success', title: 'Hoàn tất tổng hợp KB5', message: r.data.TrangThai })
    } else {
      addToast({ type: 'error', message: r.message || 'Lỗi kích hoạt tổng hợp KB5' })
    }
  }

  return (
    <div className="flex flex-col gap-4">
      {/* Sub-tabs */}
      <div className="flex flex-wrap gap-1 bg-white p-1 rounded-xl shadow-sm border border-slate-200">
        {SUB_TABS.slice(0, commonAuth ? 10 : SUB_TABS.length).map((t, i) => (isGiamDoc || (i !== 1 && i !== 8)) && (
          <button key={i} onClick={() => setSubTab(i)}
            className={`tab-btn flex-1 text-xs py-2 px-3 rounded-lg font-medium transition-all ${subTab === i ? 'active shadow-sm' : ''}`}>
            {t}
          </button>
        ))}
      </div>

      {/* ══ KB5: Lấp đầy & Doanh thu ══ */}
      {subTab === 0 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4">
            <div className="flex flex-wrap gap-3 items-end">
              <div>
                <label className="label">Chi nhánh</label>
                <select className="input-field w-44" value={kb5Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setKb5Filter(f => ({ ...f, MaCN: parseInt(e.target.value) }))}>
                  {Array.from({ length: 12 }, (_, i) => (
                    <option key={i + 1} value={i + 1}>Chi nhánh {i + 1}</option>
                  ))}
                </select>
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
              <button className="btn-primary px-6" onClick={loadKB5} disabled={kb5Loading}>
                {kb5Loading ? 'Đang tải...' : 'Xem báo cáo'}
              </button>
            </div>
          </div>
          {kb5Data && (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div className="card p-4">
                <h3 className="font-semibold text-slate-800 mb-2">Chỉ số Lấp đầy</h3>
                <div className="p-3 bg-slate-50 rounded-lg">
                  <div className="text-sm">Tỷ lệ ước tính: <strong>{kb5Data.kpiLapDay?.TyLeLapDayUocTinhPhanTram}%</strong></div>
                  <div className="text-sm">Khách đang tập: <strong>{kb5Data.kpiLapDay?.SoKhachDangTapUocTinh}</strong> / {kb5Data.kpiLapDay?.SucChuaToiDa}</div>
                  <div className={`mt-2 inline-block px-2 py-0.5 rounded text-xs ${CONG_SUAT_COLOR[kb5Data.kpiLapDay?.TrangThaiCongSuat] || 'bg-slate-200'}`}>
                    Trạng thái: {kb5Data.kpiLapDay?.TrangThaiCongSuat}
                  </div>
                </div>
              </div>
              <div className="card p-4">
                <h3 className="font-semibold text-slate-800 mb-2">Chỉ số Doanh thu</h3>
                <div className="p-3 bg-slate-50 rounded-lg">
                  <div className="text-sm">Tổng hóa đơn: <strong>{kb5Data.kpiDoanhThu?.TongSoHoaDon}</strong></div>
                  <div className="text-sm text-accent font-bold mt-1">Tổng doanh thu: {formatVND(kb5Data.kpiDoanhThu?.TongDoanhThu)}</div>
                </div>
              </div>
            </div>
          )}
        </div>
      )}

      {/* ══ KB8: So sánh 12 Chi nhánh ══ */}
      {subTab === 1 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4 flex gap-3 items-end">
            <div>
              <label className="label">Ngày chốt 6 tháng</label>
              <input type="date" className="input-field w-40" value={ngayChot} onChange={e => setNgayChot(e.target.value)} />
            </div>
            <button className="btn-primary px-6" onClick={loadKB8} disabled={kb8Loading}>
              {kb8Loading ? 'Đang tải...' : 'So sánh 12 CN'}
            </button>
          </div>
          {kb8Data && (
            <div className="card p-4">
              <h3 className="font-semibold mb-3">Doanh thu 12 Chi nhánh</h3>
              <div className="overflow-x-auto">
                <table className="w-full text-xs">
                  <thead><tr className="border-b"><th className="text-left py-2">Chi nhánh</th><th>Hóa đơn</th><th>Doanh thu</th><th>Tỷ trọng</th></tr></thead>
                  <tbody>
                    {kb8Data.chiNhanh.map((c, i) => (
                      <tr key={i} className="border-b hover:bg-slate-50">
                        <td className="py-2 font-medium">{c.TenCN}</td>
                        <td className="text-center">{c.SoHoaDon}</td>
                        <td className="text-right font-bold text-accent">{formatVND(c.TongDoanhThu)}</td>
                        <td className="text-center">{c.TyTrongDoanhThuPhanTram ?? c.TyTrong}%</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}
        </div>
      )}

      {/* ══ KB4: Điều chuyển & Hoa hồng ══ */}
      {subTab === 2 && (
        <div className="flex flex-col gap-4">
          {isGiamDoc && <div className="card p-4">
            <h3 className="font-semibold text-slate-800 mb-3">Điều chuyển nhân sự / PT</h3>
            <div className="grid grid-cols-1 md:grid-cols-4 gap-3 items-end">
              <div>
                <label className="label">Mã nhân sự</label>
                <input type="number" className="input-field w-full" placeholder="Ví dụ: 77704"
                  value={dcForm.MaNV} onChange={e => setDcForm(f => ({ ...f, MaNV: e.target.value }))} />
              </div>
              <div>
                <label className="label">Chi nhánh tiếp nhận mới</label>
                <select className="input-field w-full" value={dcForm.MaCN_Moi}
                  onChange={e => setDcForm(f => ({ ...f, MaCN_Moi: e.target.value }))}>
                  <option value="">Chọn CN...</option>
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>Chi nhánh {i + 1}</option>)}
                </select>
              </div>
              <div>
                <label className="label">Ngày bắt đầu</label>
                <input type="date" className="input-field w-full" value={dcForm.NgayBatDau_Moi}
                  onChange={e => setDcForm(f => ({ ...f, NgayBatDau_Moi: e.target.value }))} />
              </div>
              <button className="btn-primary" onClick={handleDieuChuyen} disabled={dcLoading}>
                {dcLoading ? 'Đang duyệt...' : 'Thực hiện điều chuyển'}
              </button>
            </div>
            {dcResult && (
              <div className="mt-3 p-3 bg-emerald-50 text-emerald-800 rounded-lg text-xs">
                <strong>Thành công:</strong> {dcResult.ThongBao} (Từ {dcResult.TenCN_Cu} sang {dcResult.TenCN_Moi})
              </div>
            )}
          </div>}
          <div className="card p-4">
            <div className="flex gap-3 items-end mb-3">
              <div>
                <label className="label">Tháng</label>
                <input type="number" className="input-field w-20" min={1} max={12} value={hhFilter.Thang}
                  onChange={e => setHhFilter(f => ({ ...f, Thang: parseInt(e.target.value) }))} />
              </div>
              <div>
                <label className="label">Năm</label>
                <input type="number" className="input-field w-24" value={hhFilter.Nam}
                  onChange={e => setHhFilter(f => ({ ...f, Nam: parseInt(e.target.value) }))} />
              </div>
              <button className="btn-primary px-4" onClick={loadHoaHong} disabled={hhLoading}>
                {hhLoading ? '...' : 'Xem hoa hồng tháng'}
              </button>
            </div>
            {hhData && (
              <table className="w-full text-xs">
                <thead><tr className="border-b"><th className="text-left py-2">HLV</th><th>Chi nhánh</th><th>Số buổi</th><th>Tổng hoa hồng</th></tr></thead>
                <tbody>
                  {hhData.tongHop.map((h, i) => (
                    <tr key={i} className="border-b">
                      <td className="py-2 font-medium">{h.HoTenPT}</td>
                      <td>{h.TenChiNhanh}</td>
                      <td className="text-center">{h.SoBuoiHoanThanh}</td>
                      <td className="text-right text-accent font-bold">{formatVND(h.TongHoaHong)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </div>
      )}

      {/* ══ CN14: Top Bán chạy ══ */}
      {subTab === 3 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4">
            <h3 className="font-semibold text-slate-800 mb-3 flex items-center gap-2">
              <Trophy className="w-5 h-5 text-amber-500" />
              CN14: Thống kê Gói & Sản phẩm bán chạy nhất tại Chi nhánh
            </h3>
            <div className="flex flex-wrap gap-3 items-end">
              <div>
                <label className="label">Chi nhánh</label>
                <select className="input-field w-40" value={cn14Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setCn14Filter(f => ({ ...f, MaCN: e.target.value }))}>
                  {isGiamDoc && <option value="">Toàn hệ thống</option>}
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>Chi nhánh {i + 1}</option>)}
                </select>
              </div>
              <div>
                <label className="label">Từ ngày</label>
                <input type="date" className="input-field w-36" value={cn14Filter.TuNgay}
                  onChange={e => setCn14Filter(f => ({ ...f, TuNgay: e.target.value }))} />
              </div>
              <div>
                <label className="label">Đến ngày</label>
                <input type="date" className="input-field w-36" value={cn14Filter.DenNgay}
                  onChange={e => setCn14Filter(f => ({ ...f, DenNgay: e.target.value }))} />
              </div>
              <button className="btn-primary px-6" onClick={loadCN14} disabled={cn14Loading}>
                {cn14Loading ? 'Đang quét...' : 'Xem Top bán chạy'}
              </button>
            </div>
          </div>

          {cn14Data && (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {/* Top Gói */}
              <div className="card p-4">
                <h4 className="font-semibold text-slate-800 mb-2 flex items-center gap-2">
                  <Package className="w-4 h-4 text-primary" /> Top Gói Dịch Vụ
                </h4>
                <table className="w-full text-xs">
                  <thead><tr className="border-b text-slate-500"><th className="py-2 text-left">Hạng</th><th>Tên gói</th><th>Đã bán</th><th>Doanh thu thuần</th></tr></thead>
                  <tbody>
                    {cn14Data.topGoi.map(g => (
                      <tr key={g.XepHang} className="border-b hover:bg-slate-50">
                        <td className="py-2 font-bold text-center text-primary">#{g.XepHang}</td>
                        <td className="font-medium text-slate-800">{g.TenGoi}</td>
                        <td className="text-center font-bold">{g.TongSoLuongBan}</td>
                        <td className="text-right text-accent font-semibold">{formatVND(g.TongDoanhThuThuan)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              {/* Top Sản phẩm */}
              <div className="card p-4">
                <h4 className="font-semibold text-slate-800 mb-2 flex items-center gap-2">
                  <Package className="w-4 h-4 text-emerald-600" /> Top Sản Phẩm Bán Lẻ
                </h4>
                <table className="w-full text-xs">
                  <thead><tr className="border-b text-slate-500"><th className="py-2 text-left">Hạng</th><th>Sản phẩm</th><th>Đã bán</th><th>Doanh thu thuần</th></tr></thead>
                  <tbody>
                    {cn14Data.topSanPham.map(p => (
                      <tr key={p.XepHang} className="border-b hover:bg-slate-50">
                        <td className="py-2 font-bold text-center text-emerald-600">#{p.XepHang}</td>
                        <td className="font-medium text-slate-800">{p.TenSP}</td>
                        <td className="text-center font-bold">{p.TongSoLuongBan}</td>
                        <td className="text-right text-accent font-semibold">{formatVND(p.TongDoanhThuThuan)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}
        </div>
      )}

      {/* ══ CN16: Hạng Hội viên ══ */}
      {subTab === 4 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4">
            <h3 className="font-semibold text-slate-800 mb-3 flex items-center gap-2">
              <Award className="w-5 h-5 text-purple-600" />
              CN16: Thống kê Tỷ lệ Phân bổ Hạng Hội viên (Loyalty)
            </h3>
            <div className="flex gap-3 items-end">
              <div>
                <label className="label">Chi nhánh</label>
                <select className="input-field w-44" value={cn16Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setCn16Filter(f => ({ ...f, MaCN: e.target.value }))}>
                  {isGiamDoc && <option value="">Toàn hệ thống (12 chi nhánh)</option>}
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>Chi nhánh {i + 1}</option>)}
                </select>
              </div>
              <button className="btn-primary px-6" onClick={loadCN16} disabled={cn16Loading}>
                {cn16Loading ? 'Đang đếm...' : 'Xem phân bổ hạng'}
              </button>
            </div>
          </div>

          {cn16Data && (
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div className="card p-4 col-span-1 flex flex-col justify-center items-center">
                <h4 className="font-semibold text-slate-700 mb-2">Tỷ lệ theo Hạng</h4>
                <div className="w-full h-48">
                  <ResponsiveContainer width="100%" height="100%">
                    <PieChart>
                      <Pie data={cn16Data.phanBoHang} dataKey="SoLuongHoiVien" nameKey="TenHang" cx="50%" cy="50%" outerRadius={60} label={({ TenHang, TyLePhanTram }) => `${TenHang}: ${TyLePhanTram}%`}>
                        {cn16Data.phanBoHang.map((_, i) => <Cell key={i} fill={PIE_COLORS[i % PIE_COLORS.length]} />)}
                      </Pie>
                      <Tooltip />
                    </PieChart>
                  </ResponsiveContainer>
                </div>
                <div className="text-center mt-2 text-xs text-slate-500">
                  Tổng hội viên Loyalty: <strong>{cn16Data.tongQuan?.TongSoHoiVienLoyalty}</strong>
                </div>
              </div>

              <div className="card p-4 col-span-2">
                <h4 className="font-semibold text-slate-800 mb-3">Chi tiết Tiêu chí & Hạng Hội viên</h4>
                <table className="w-full text-xs">
                  <thead><tr className="border-b text-slate-500"><th className="py-2 text-left">Hạng</th><th>Mức chi tiêu</th><th>Tích điểm</th><th>Ưu đãi</th><th>Số lượng</th><th>Tỷ lệ</th></tr></thead>
                  <tbody>
                    {cn16Data.phanBoHang.map((h, i) => (
                      <tr key={i} className="border-b hover:bg-slate-50">
                        <td className="py-2 font-bold text-slate-800 flex items-center gap-1.5">
                          <span className="w-2.5 h-2.5 rounded-full inline-block" style={{ backgroundColor: PIE_COLORS[i % PIE_COLORS.length] }}></span>
                          {h.TenHang}
                        </td>
                        <td>{formatVND(h.ChiTieuTu)} - {h.ChiTieuDen > 1e8 ? 'trở lên' : formatVND(h.ChiTieuDen)}</td>
                        <td className="text-center">x{h.HeSoTichDiem}</td>
                        <td className="text-center">Giảm {h.UuDaiGiamGia}%</td>
                        <td className="text-center font-bold">{h.SoLuongHoiVien}</td>
                        <td className="text-right font-semibold text-primary">{h.TyLePhanTram}%</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}
        </div>
      )}

      {/* ══ CN18: Nhân sự & Lịch sử Điều chuyển ══ */}
      {subTab === 5 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4">
            <h3 className="font-semibold text-slate-800 mb-3 flex items-center gap-2">
              <Users className="w-5 h-5 text-blue-600" />
              CN18: Danh sách Nhân sự Chi nhánh & Lịch sử Điều chuyển
            </h3>
            <div className="flex flex-wrap gap-3 items-end">
              <div>
                <label className="label">Chi nhánh</label>
                <select className="input-field w-44" value={cn18Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setCn18Filter(f => ({ ...f, MaCN: e.target.value ? parseInt(e.target.value) : '' }))}>
                  {isGiamDoc && <option value="">Toàn chuỗi</option>}
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>Chi nhánh {i + 1}</option>)}
                </select>
              </div>
              <div>
                <label className="label">Chế độ xem</label>
                <select className="input-field w-36" value={cn18Filter.CheDoXem}
                  onChange={e => setCn18Filter(f => ({ ...f, CheDoXem: e.target.value }))}>
                  <option value="TatCa">Tất cả</option>
                  <option value="HienTai">Đang làm việc</option>
                  <option value="LichSu">Lịch sử điều chuyển</option>
                </select>
              </div>
              <button className="btn-primary px-6" onClick={loadCN18} disabled={cn18Loading}>
                {cn18Loading ? 'Đang tra cứu...' : 'Tra cứu nhân sự'}
              </button>
            </div>
          </div>

          {cn18Data && (
            <div className="flex flex-col gap-4">
              {/* Danh sách hiện tại */}
              {(cn18Filter.CheDoXem === 'TatCa' || cn18Filter.CheDoXem === 'HienTai') && (
                <div className="card p-4">
                  <h4 className="font-semibold text-slate-800 mb-2">Nhân sự Đang Công Tác</h4>
                  <table className="w-full text-xs">
                    <thead><tr className="border-b text-slate-500"><th className="py-2 text-left">Mã NV</th><th>Họ tên</th><th>Chức vụ</th><th>SĐT</th><th>Chi nhánh hiện tại</th><th>Công tác từ</th><th>Số ngày</th></tr></thead>
                    <tbody>
                      {cn18Data.nhanSuHienTai.map(ns => (
                        <tr key={ns.MaNV} className="border-b hover:bg-slate-50">
                          <td className="py-2 font-mono">{ns.MaNV}</td>
                          <td className="font-semibold text-slate-800">{ns.HoTen}</td>
                          <td><span className="px-2 py-0.5 bg-blue-50 text-blue-700 rounded text-xs">{ns.ChucVu}</span></td>
                          <td>{ns.Sdt}</td>
                          <td>{ns.TenChiNhanhHienTai}</td>
                          <td>{ns.NgayBatDauTaiCNHienTai}</td>
                          <td className="text-center font-medium">{ns.SoNgayCongTacTaiCN} ngày</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}

              {/* Lịch sử điều chuyển */}
              {(cn18Filter.CheDoXem === 'TatCa' || cn18Filter.CheDoXem === 'LichSu') && (
                <div className="card p-4">
                  <h4 className="font-semibold text-slate-800 mb-2">Lịch sử Biến động Điều chuyển (BR-CN18-02)</h4>
                  <table className="w-full text-xs">
                    <thead><tr className="border-b text-slate-500"><th className="py-2 text-left">Nhân viên</th><th>Chi nhánh</th><th>Bắt đầu</th><th>Kết thúc</th><th>Giai đoạn</th><th>Người duyệt</th></tr></thead>
                    <tbody>
                      {cn18Data.lichSuDieuChuyen.map((ls, idx) => (
                        <tr key={idx} className="border-b hover:bg-slate-50">
                          <td className="py-2 font-medium">{ls.HoTenNV} ({ls.ChucVu})</td>
                          <td>{ls.TenChiNhanh}</td>
                          <td>{ls.NgayBatDau}</td>
                          <td>{ls.NgayKetThuc || <span className="text-emerald-600 font-bold">Hiện tại</span>}</td>
                          <td><span className={`px-2 py-0.5 rounded text-xs ${ls.LaBanGhiDangMo ? 'bg-emerald-100 text-emerald-800' : 'bg-slate-100 text-slate-600'}`}>{ls.TrangThaiGiaiDoan}</span></td>
                          <td className="text-slate-500">{ls.HoTenNguoiDuyet}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          )}
        </div>
      )}

      {/* ══ CN19: Thiết bị & Bảo trì ══ */}
      {subTab === 6 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4">
            <h3 className="font-semibold text-slate-800 mb-3 flex items-center gap-2">
              <Wrench className="w-5 h-5 text-amber-600" />
              CN19: Quản lý Thiết bị Phòng tập & Lịch Bảo trì
            </h3>
            <div className="flex flex-wrap gap-3 items-end">
              <div>
                <label className="label">Chi nhánh</label>
                <select className="input-field w-44" value={cn19Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setCn19Filter(f => ({ ...f, MaCN: e.target.value ? parseInt(e.target.value) : '' }))}>
                  {isGiamDoc && <option value="">Toàn chuỗi</option>}
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>Chi nhánh {i + 1}</option>)}
                </select>
              </div>
              <div>
                <label className="label">Loại thiết bị</label>
                <select className="input-field w-36" value={cn19Filter.Loai}
                  onChange={e => setCn19Filter(f => ({ ...f, Loai: e.target.value }))}>
                  <option value="">Tất cả</option>
                  <option value="MayTap">Máy tập</option>
                  <option value="ThietBiCong">Cổng check-in</option>
                  <option value="Khac">Khác</option>
                </select>
              </div>
              <div>
                <label className="label">Trạng thái</label>
                <select className="input-field w-36" value={cn19Filter.TrangThai}
                  onChange={e => setCn19Filter(f => ({ ...f, TrangThai: e.target.value }))}>
                  <option value="">Tất cả</option>
                  <option value="DangHoatDong">Đang hoạt động</option>
                  <option value="BaoTri">Đang bảo trì</option>
                  <option value="Hong">Bị hỏng</option>
                </select>
              </div>
              <button className="btn-primary px-6" onClick={loadCN19} disabled={cn19Loading}>
                {cn19Loading ? 'Đang tải...' : 'Xem danh sách thiết bị'}
              </button>
            </div>
          </div>

          {cn19Data && (
            <div className="card p-4">
              <div className="flex justify-between items-center mb-3">
                <h4 className="font-semibold text-slate-800">Danh mục Thiết bị</h4>
                <div className="text-xs text-slate-500">
                  Tổng: <strong>{cn19Data.tongQuan?.TongSoThietBi}</strong> | Hỏng: <strong className="text-red-600">{cn19Data.tongQuan?.SoThietBiBiHong}</strong> | Quá hạn: <strong className="text-amber-600">{cn19Data.tongQuan?.SoThietBiQuaHanBaoTri}</strong>
                </div>
              </div>
              <table className="w-full text-xs">
                <thead><tr className="border-b text-slate-500"><th className="py-2 text-left">Mã</th><th>Tên thiết bị</th><th>Loại</th><th>Chi nhánh</th><th>Trạng thái</th><th>Bảo trì gần nhất</th><th>Hạn bảo trì</th><th>Cảnh báo</th><th>Hành động</th></tr></thead>
                <tbody>
                  {cn19Data.danhSachThietBi.map(tb => (
                    <tr key={tb.MaThietBi} className="border-b hover:bg-slate-50">
                      <td className="py-2 font-mono">{tb.MaThietBi}</td>
                      <td className="font-semibold text-slate-800">{tb.TenThietBi}</td>
                      <td>{tb.LoaiThietBi}</td>
                      <td>{tb.TenChiNhanh}</td>
                      <td>
                        <span className={`px-2 py-0.5 rounded text-xs font-semibold ${tb.TrangThaiHoatDong === 'DangHoatDong' ? 'bg-emerald-100 text-emerald-800' : tb.TrangThaiHoatDong === 'BaoTri' ? 'bg-amber-100 text-amber-800' : 'bg-red-100 text-red-800'}`}>
                          {tb.TrangThaiHoatDong}
                        </span>
                      </td>
                      <td>{tb.NgayBaoTriGanNhat || '-'}</td>
                      <td>{tb.HanBaoTriTiepTheo || '-'}</td>
                      <td>
                        <span className={`text-xs ${tb.MucDoUuTienBaoTri > 1 ? 'text-red-600 font-bold' : tb.MucDoUuTienBaoTri === 1 ? 'text-amber-600 font-semibold' : 'text-slate-500'}`}>
                          {tb.CanhBaoBaoTri}
                        </span>
                      </td>
                      <td>
                        <button className="text-primary hover:underline font-medium"
                          onClick={() => {
                            setSelThietBi(tb)
                            setTbForm({
                              TrangThaiMoi: tb.TrangThaiHoatDong,
                              NgayBaoTriGanNhat: tb.NgayBaoTriGanNhat || '',
                              HanBaoTriTiepTheo: tb.HanBaoTriTiepTheo || ''
                            })
                            setTbModal(true)
                          }}>
                          Sửa
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      )}

      {/* ══ Quản lý Chính sách Hoa hồng ══ */}
      {subTab === 7 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4">
            <h3 className="font-semibold text-slate-800 mb-3 flex items-center gap-2">
              <ShieldCheck className="w-5 h-5 text-emerald-600" />
              Quản lý Chính sách Hoa hồng PT (Kỳ hiệu lực & Phân quyền)
            </h3>
            {/* Lập chính sách mới */}
            <div className="p-3 bg-slate-50 rounded-xl mb-4 border border-slate-200">
              <h4 className="font-medium text-xs text-slate-700 uppercase mb-2">Lập / Đề xuất khung chính sách mới</h4>
              <div className="grid grid-cols-1 md:grid-cols-5 gap-3 items-end">
                <div>
                  <label className="label">Phạm vi Chi nhánh</label>
                  <select className="input-field w-full" value={csForm.MaCN} disabled={isQuanLy}
                    onChange={e => setCsForm(f => ({ ...f, MaCN: e.target.value }))}>
                    {isGiamDoc && <option value="">Toàn chuỗi (12 CN)</option>}
                    {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>Chi nhánh {i + 1}</option>)}
                  </select>
                </div>
                <div>
                  <label className="label">Loại gói áp dụng</label>
                  <input type="text" className="input-field w-full" value={csForm.LoaiGoi}
                    onChange={e => setCsForm(f => ({ ...f, LoaiGoi: e.target.value }))} />
                </div>
                <div>
                  <label className="label">Tỷ lệ hoa hồng (%)</label>
                  <input type="number" className="input-field w-full" min={1} max={100} value={csForm.TyLeHoaHong}
                    onChange={e => setCsForm(f => ({ ...f, TyLeHoaHong: e.target.value }))} />
                </div>
                <div>
                  <label className="label">Ngày hiệu lực</label>
                  <input type="date" className="input-field w-full" value={csForm.NgayHieuLuc}
                    onChange={e => setCsForm(f => ({ ...f, NgayHieuLuc: e.target.value }))} />
                </div>
                <div>
                  <label className="label">Ngày hết hiệu lực</label>
                  <input type="date" className="input-field w-full" value={csForm.NgayHetHieuLuc}
                    onChange={e => setCsForm(f => ({ ...f, NgayHetHieuLuc: e.target.value }))} />
                </div>
              </div>
              <div className="flex justify-between items-center mt-3 pt-2 border-t border-slate-200">
                {isGiamDoc ? (
                  <label className="flex items-center gap-2 text-xs text-slate-700 cursor-pointer">
                    <input type="checkbox" checked={csForm.BanHanhNgay}
                      onChange={e => setCsForm(f => ({ ...f, BanHanhNgay: e.target.checked }))} />
                    <span>Ban hành chính thức ngay (TrangThai = 'HieuLuc')</span>
                  </label>
                ) : <span className="text-xs text-slate-500">Đề xuất sẽ được gửi đến Ban Giám đốc phê duyệt.</span>}
                <button className="btn-primary text-xs px-4" onClick={handleLapChinhSach}>
                  {isGiamDoc && csForm.BanHanhNgay ? 'Ban hành chính sách' : 'Gửi đề xuất chính sách'}
                </button>
              </div>
            </div>

            {/* Tra cứu danh sách chính sách */}
            <div className="flex gap-3 items-end mb-3">
              <button className="btn-secondary text-xs px-4" onClick={loadChinhSachHoaHong} disabled={csLoading}>
                {csLoading ? 'Đang tải...' : 'Tải danh sách chính sách'}
              </button>
            </div>

            {csData.length > 0 && (
              <table className="w-full text-xs">
                <thead><tr className="border-b text-slate-500"><th className="py-2 text-left">Mã</th><th>Chi nhánh</th><th>Loại gói</th><th>Hình thức</th><th>Hiệu lực từ</th><th>Đến ngày</th><th>Tình trạng</th><th>Trạng thái</th>{isGiamDoc && <th>Xử lý</th>}</tr></thead>
                <tbody>
                  {csData.map(cs => (
                    <tr key={cs.MaChinhSach} className="border-b hover:bg-slate-50">
                      <td className="py-2 font-mono">{cs.MaChinhSach}</td>
                      <td className="font-medium">{cs.TenChiNhanh}</td>
                      <td>{cs.LoaiGoi}</td>
                      <td>{cs.HinhThucHoaHong}</td>
                      <td>{cs.NgayHieuLuc}</td>
                      <td>{cs.NgayHetHieuLuc || 'Vô thời hạn'}</td>
                      <td><span className={`px-2 py-0.5 rounded text-xs ${cs.TrangThai === 'HieuLuc' ? 'bg-emerald-100 text-emerald-800' : cs.TrangThai === 'ChoDuyet' ? 'bg-amber-100 text-amber-800' : 'bg-slate-100 text-slate-600'}`}>{cs.TinhTrangHieuLucKhaoSat}</span></td>
                      <td className="font-semibold">{cs.TrangThai}</td>
                      {isGiamDoc && (
                        <td className="flex gap-2 py-1">
                          {cs.TrangThai === 'ChoDuyet' && (
                            <button className="px-2 py-0.5 bg-emerald-600 text-white rounded text-xs hover:bg-emerald-700"
                              onClick={() => handleDuyetChinhSach(cs.MaChinhSach, 'PheDuyet')}>
                              Duyệt
                            </button>
                          )}
                          {cs.TrangThai === 'HieuLuc' && (
                            <button className="px-2 py-0.5 bg-slate-600 text-white rounded text-xs hover:bg-slate-700"
                              onClick={() => handleDuyetChinhSach(cs.MaChinhSach, 'NgungHieuLuc')}>
                              Đóng
                            </button>
                          )}
                        </td>
                      )}
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </div>
      )}

      {/* ══ Job 01:00 & Đối soát tổng hợp ══ */}
      {subTab === 8 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4">
            <h3 className="font-semibold text-slate-800 mb-2 flex items-center gap-2">
              <Clock className="w-5 h-5 text-primary" />
              Tác vụ Tự động: Job Tổng hợp Doanh thu Ngày & Check-in Giờ (01:00 VN)
            </h3>
            <p className="text-xs text-slate-600 mb-4">
              Theo đặc tả, hệ thống vận hành một tác vụ nền lúc <strong>01:00 giờ Việt Nam (UTC+7)</strong> mỗi đêm gọi <code>sp_CapNhatBangTongHopKB5</code> để làm mới dữ liệu hôm trước từ bảng nguồn <code>HOA_DON</code> và <code>LICH_SU_CHECKIN</code> sang bảng tổng hợp <code>TONG_HOP_DOANH_THU_NGAY</code> và <code>TONG_HOP_CHECKIN_GIO</code>.
            </p>

            <div className="flex flex-wrap gap-3 items-end p-3 bg-slate-50 rounded-xl mb-3">
              <div>
                <label className="label">Từ ngày (VN)</label>
                <input type="date" className="input-field w-36" value={jobDate.TuNgay}
                  onChange={e => setJobDate(f => ({ ...f, TuNgay: e.target.value }))} />
              </div>
              <div>
                <label className="label">Đến ngày (VN)</label>
                <input type="date" className="input-field w-36" value={jobDate.DenNgay}
                  onChange={e => setJobDate(f => ({ ...f, DenNgay: e.target.value }))} />
              </div>
              <button className="btn-primary px-6 flex items-center gap-2" onClick={handleChayJob} disabled={jobLoading}>
                <RefreshCw className={`w-4 h-4 ${jobLoading ? 'animate-spin' : ''}`} />
                {jobLoading ? 'Đang thực thi MERGE...' : 'Kích hoạt làm mới (Thủ công / Job)'}
              </button>
            </div>

            {jobResult && (
              <div className="p-4 bg-emerald-50 border border-emerald-200 rounded-xl text-xs text-emerald-900">
                <div className="flex items-center gap-2 font-bold mb-2">
                  <CheckCircle2 className="w-4 h-4 text-emerald-600" />
                  {jobResult.TrangThai}
                </div>
                <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mt-2">
                  <div>Kỳ tổng hợp: <strong>{jobResult.TuNgay} → {jobResult.DenNgay}</strong></div>
                  <div>Dòng doanh thu đồng bộ: <strong>{jobResult.SoBanGhiDoanhThuDongBo}</strong></div>
                  <div>Dòng check-in đồng bộ: <strong>{jobResult.SoBanGhiCheckInDongBo}</strong></div>
                  <div>Thời gian UTC: <strong>{new Date(jobResult.ThoiGianThucThiUTC).toLocaleTimeString()}</strong></div>
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* ══ CN08: Hiệu suất làm việc của HLV ══ */}
      {subTab === 9 && <QuanLyHieuSuatHlvTab />}

      {/* ══ CN15: Báo cáo tồn kho chi nhánh ══ */}
      {subTab === 10 && <BaoCaoTonKhoTab />}

      {/* Modal Cập nhật Thiết bị (CN19) */}
      <Modal open={tbModal} onClose={() => setTbModal(false)} title="Cập nhật Tình trạng Thiết bị (CN19)">
        {selThietBi && (
          <div className="flex flex-col gap-3">
            <div className="p-2 bg-slate-50 rounded text-xs">
              <div>Mã TB: <strong>{selThietBi.MaThietBi}</strong> — Tên: <strong>{selThietBi.TenThietBi}</strong></div>
              <div>Chi nhánh: <strong>{selThietBi.TenChiNhanh}</strong> — Loại: <strong>{selThietBi.LoaiThietBi}</strong></div>
            </div>
            <div>
              <label className="label">Trạng thái mới</label>
              <select className="input-field w-full" value={tbForm.TrangThaiMoi}
                onChange={e => setTbForm(f => ({ ...f, TrangThaiMoi: e.target.value }))}>
                <option value="DangHoatDong">Đang hoạt động</option>
                <option value="BaoTri">Đang bảo trì</option>
                <option value="Hong">Bị hỏng</option>
              </select>
            </div>
            <div>
              <label className="label">Ngày bảo trì gần nhất</label>
              <input type="date" className="input-field w-full" value={tbForm.NgayBaoTriGanNhat}
                onChange={e => setTbForm(f => ({ ...f, NgayBaoTriGanNhat: e.target.value }))} />
            </div>
            <div>
              <label className="label">Hạn bảo trì tiếp theo</label>
              <input type="date" className="input-field w-full" value={tbForm.HanBaoTriTiepTheo}
                onChange={e => setTbForm(f => ({ ...f, HanBaoTriTiepTheo: e.target.value }))} />
            </div>
            <div className="flex gap-2 mt-3">
              <button className="btn-secondary flex-1" onClick={() => setTbModal(false)}>Hủy</button>
              <button className="btn-primary flex-1" onClick={handleCapNhatThietBi}>Lưu cập nhật</button>
            </div>
          </div>
        )}
      </Modal>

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
        </div>
        <div className="flex gap-2 mt-4">
          <button className="btn-secondary flex-1" onClick={() => setConflictModal(false)}>Đóng</button>
        </div>
      </Modal>
    </div>
  )
}
