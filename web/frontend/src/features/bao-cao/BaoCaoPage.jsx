import DateInput from '../../components/DateInput'
import CompactList from '../../components/CompactList'
import { formatDate } from '../../utils/formatDate'
import { displayLabel } from '../../utils/displayLabel'
import React, { useState, useEffect, useRef } from 'react'
import {
  BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Cell, PieChart, Pie
} from 'recharts'
import {
  TrendingUp, Users, DollarSign, Building2,
  AlertTriangle, Trophy, ArrowRightLeft, Package,
  Award, Wrench, ShieldCheck, RefreshCw, CheckCircle2, Clock, Pencil
} from 'lucide-react'
import { useApp } from '../../context/AppContext'
import StatCard from '../../components/StatCard'
import Modal from '../../components/Modal'
import TokenConnection from '../TokenConnection'
import { useAuthSession } from '../auth-session'
import {
  USE_MOCK, getChiNhanhBaoCao, getDanhSachNhanSu,
  baoCaoLapDayDoanhThu, baoCao12ChiNhanh6Thang,
  dieuChuyenNhanSu, baoCaoHoaHongThang,
  thongKeBanChayCN14, thongKePhanBoHangCN16,
  danhSachNhanSuVaLichSuCN18, traCuuChuyenMonKtvSpa, capNhatChuyenMonKtvSpa,
  danhSachThietBiVaBaoTriCN19,
  capNhatTrangThaiThietBi, traCuuChinhSachHoaHong,
  lapChinhSachHoaHong, pheDuyetChinhSachHoaHong, chayJobTongHopKB5
} from './api'
import { QuanLyHieuSuatHlvTab } from '../pt/PtExtensionTabs'
import { BaoCaoTonKhoTab } from '../ban-goi/RetailInventoryTabs'

const SUB_TABS = [
  'Lấp đầy & Doanh thu',
  'So sánh 12 Chi nhánh',
  'Điều chuyển & Hoa hồng',
  'Top Bán chạy',
  'Hạng Hội viên',
  'Nhân sự & Lịch sử',
  'Thiết bị & Bảo trì',
  'Chính sách Hoa hồng',
  'Tổng hợp báo cáo',
  'Hiệu suất HLV',
  'Tồn kho CN',
]

function formatVND(n) {
  if (!n) return '0 đ'
  if (n >= 1e9) return (n / 1e9).toFixed(1) + ' tỷ'
  if (n >= 1e6) return (n / 1e6).toFixed(0) + ' triệu đ'
  return new Intl.NumberFormat('vi-VN').format(n) + ' đ'
}

const exactMoney = value => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND', maximumFractionDigits: 0 }).format(Number(value) || 0)
const numberLabel = value => new Intl.NumberFormat('vi-VN', { maximumFractionDigits: 2 }).format(Number(value) || 0)

const POLICY_SITUATIONS = {
  'Đang chờ Giám đốc duyệt': 'Đang chờ duyệt', ChoDuyet: 'Đang chờ duyệt',
  'Đang có hiệu lực áp dụng': 'Đang áp dụng', HieuLuc: 'Đang áp dụng',
  'Chưa đến ngày hiệu lực': 'Chưa áp dụng',
  'Đã hết hiệu lực': 'Ngừng áp dụng', HetHieuLuc: 'Ngừng áp dụng',
  'Đã bị từ chối': 'Đã từ chối', TuChoi: 'Đã từ chối',
}
const policySituation = row => POLICY_SITUATIONS[row.TinhTrangHieuLucKhaoSat || row.TrangThai] ?? displayLabel(row.TinhTrangHieuLucKhaoSat || row.TrangThai)

const CONG_SUAT_COLOR = {
  'Thấp': 'bg-blue-100 text-blue-700',
  'Bình thường': 'bg-emerald-100 text-emerald-700',
  'Đông đúc': 'bg-amber-100 text-amber-700',
  'Quá tải': 'bg-red-100 text-red-700',
}

const PIE_COLORS = ['#94A3B8', '#F59E0B', '#3B82F6', '#8B5CF6', '#10B981']

function singleBranchName(rows, field) {
  const name = rows?.[0]?.[field]
  return name && rows.every(row => row[field] === name) ? name : ''
}

export default function BaoCaoPage() {
  const { currentAccount } = useApp()
  const session = useAuthSession()
  const connected = session?.account.id === currentAccount.id &&
    ['GiamDoc', 'QuanLy'].includes(session.account.role)
  return (
    <div className="flex flex-col gap-4">
      <TokenConnection sessionPath="/bao-cao/session" useMock={USE_MOCK} />
      {(USE_MOCK || connected) && <BaoCaoContent key={session?.generation ?? currentAccount.id} />}
    </div>
  )
}

function BaoCaoContent() {
  const { addToast, setApiLatency, currentAccount } = useApp()
  const isQuanLy = currentAccount?.role === 'QuanLy'
  const isGiamDoc = currentAccount?.role === 'GiamDoc'

  const [subTab, setSubTab] = useState(0)
  const [branches, setBranches] = useState([])
  const [staff, setStaff] = useState([])
  const [staffQuery, setStaffQuery] = useState('')
  const [staffLoading, setStaffLoading] = useState(false)
  const [staffReload, setStaffReload] = useState(0)
  const [staffError, setStaffError] = useState('')
  const [pendingAction, setPendingAction] = useState(null)
  const [actionLoading, setActionLoading] = useState(false)
  const [actionRecovery, setActionRecovery] = useState(null)
  const [recoveryLoading, setRecoveryLoading] = useState(false)
  const actionBusy = useRef(false)
  const [actionFeedback, setActionFeedback] = useState(null)
  const [kb5Error, setKb5Error] = useState('')
  useEffect(() => {
    let active = true
    getChiNhanhBaoCao().then(r => { if (active && r.success) setBranches(r.data || []) })
    return () => { active = false }
  }, [])
  useEffect(() => {
    if (!isGiamDoc || subTab !== 2) return
    let active = true
    setStaffLoading(true); setStaffError('')
    getDanhSachNhanSu().then(r => {
      if (!active) return
      if (r.success) setStaff(r.data || [])
      else setStaffError(r.message || 'Không tải được nhân sự. Hãy mở lại mục này để thử lại.')
      setStaffLoading(false)
    })
    return () => { active = false }
  }, [subTab, isGiamDoc, staffReload])
  const branchName = id => branches.find(row => Number(row.MaCN) === Number(id))?.TenCN || (Number(id) === Number(currentAccount.MaCN) ? currentAccount.TenCN : '') || `Chi nhánh ${id}`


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
  const selectedStaff = staff.find(row => String(row.MaNV) === String(dcForm.MaNV))
  const normalized = value => String(value || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase()
  const staffMatches = staff.filter(row => normalized(staffQuery).trim().split(/\s+/).every(term => normalized(row.HoTen + ' ' + (row.Sdt || row.SDT || '')).includes(term)))
  const [dcResult, setDcResult] = useState(null)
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
  const [ktvModal, setKtvModal] = useState(false)
  const [selKtv, setSelKtv] = useState(null)
  const [ktvSpecLoading, setKtvSpecLoading] = useState(false)
  const [ktvSpecData, setKtvSpecData] = useState(null)
  const [ktvSpecFeedback, setKtvSpecFeedback] = useState(null)
  const [ktvSpecSaving, setKtvSpecSaving] = useState(false)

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
  const [csLoaded, setCsLoaded] = useState(false)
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
      setKtvModal(false)
      setSelKtv(null)
      setKtvSpecData(null)
      setKtvSpecFeedback(null)
      setCn19Data(null)
      setCsData([])
      // Nếu đang đứng ở tab So sánh 12 Chi nhánh (toàn chuỗi), chuyển về tab báo cáo chi nhánh
      setSubTab(prev => (prev === 1 ? 0 : prev))
    }
  }, [isQuanLy, currentAccount?.MaCN])

  async function loadKB5() {
    if (!kb5Filter.TuNgay || !kb5Filter.DenNgay || kb5Filter.TuNgay > kb5Filter.DenNgay) {
      setKb5Error('Chọn khoảng ngày hợp lệ: ngày bắt đầu không được sau ngày kết thúc.'); return
    }
    setKb5Loading(true); setKb5Error(''); setKb5Data(null)
    const filter = { ...kb5Filter }
    const t0 = Date.now()
    const r = await baoCaoLapDayDoanhThu(filter)
    setApiLatency(Date.now() - t0)
    setKb5Loading(false)
    if (r.success) setKb5Data({ ...r, appliedFilter: filter })
    else setKb5Error(r.message || 'Không tải được báo cáo. Hãy thử lại.')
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

  function handleDieuChuyen() {
    if (actionRecovery) return
    setActionFeedback(null)
    if (!selectedStaff || !dcForm.MaCN_Moi || !dcForm.NgayBatDau_Moi) {
      setActionFeedback({ type: 'error', message: 'Chọn nhân sự, chi nhánh tiếp nhận và ngày bắt đầu hợp lệ.' }); return
    }
    if (Number(selectedStaff.MaChiNhanhHienTai ?? selectedStaff.MaCN_HienTai ?? selectedStaff.MaCN) === Number(dcForm.MaCN_Moi)) {
      setActionFeedback({ type: 'error', message: 'Chi nhánh tiếp nhận phải khác chi nhánh hiện tại.' }); return
    }
    setPendingAction({ kind: 'transfer', title: 'Xác nhận điều chuyển', payload: { ...dcForm }, person: selectedStaff })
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

  async function openKtvChuyenMon(ns) {
    setSelKtv(ns)
    setKtvModal(true)
    setKtvSpecFeedback(null)
    setKtvSpecData(null)
    setKtvSpecLoading(true)
    const r = await traCuuChuyenMonKtvSpa(ns.MaNV)
    setKtvSpecLoading(false)
    if (r.success) setKtvSpecData(r)
    else setKtvSpecFeedback({ type: 'error', code: r.code, message: r.message || 'Không tải được chuyên môn KTV Spa.' })
  }

  async function handleCapNhatChuyenMon(cm, hanhDong) {
    if (!selKtv || ktvSpecSaving) return
    setKtvSpecSaving(true)
    setKtvSpecFeedback(null)
    const r = await capNhatChuyenMonKtvSpa({
      MaKTV: selKtv.MaNV,
      MaChuyenMon: cm.MaChuyenMon,
      HanhDong: hanhDong,
    })
    if (!r.success) {
      setKtvSpecSaving(false)
      const msg = r.message || 'Không thể cập nhật chuyên môn KTV Spa.'
      setKtvSpecFeedback({ type: 'error', code: r.code, message: msg })
      addToast({ type: 'error', message: msg, code: r.code })
      return
    }
    const refreshed = await traCuuChuyenMonKtvSpa(selKtv.MaNV)
    setKtvSpecSaving(false)
    if (refreshed.success) setKtvSpecData(refreshed)
    const okMsg = r.data?.ThongBao || (hanhDong === 'Them' ? 'Đã gán chuyên môn Spa thành công.' : 'Đã gỡ chuyên môn Spa.')
    setKtvSpecFeedback({ type: 'success', message: okMsg })
    addToast({ type: 'success', message: okMsg })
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
    if (r.success) { setCsData(r.data || []); setCsLoaded(true) }
    else addToast({ type: 'error', message: r.message || 'Lỗi tra cứu chính sách', code: r.code })
  }

  function handleLapChinhSach() {
    if (actionRecovery) return
    setActionFeedback(null)
    if (!csForm.NgayHieuLuc || !Number.isFinite(Number(csForm.TyLeHoaHong)) || Number(csForm.TyLeHoaHong) <= 0 || Number(csForm.TyLeHoaHong) > 100 || (csForm.NgayHetHieuLuc && csForm.NgayHetHieuLuc < csForm.NgayHieuLuc)) {
      setActionFeedback({ type: 'error', message: 'Kiểm tra tỷ lệ hoa hồng (trên 0 đến 100%) và khoảng ngày hiệu lực.' }); return
    }
    setPendingAction({ kind: 'create-policy', title: csForm.BanHanhNgay ? 'Xác nhận ban hành chính sách' : 'Xác nhận gửi đề xuất', payload: {
      MaCN: csForm.MaCN ? Number(csForm.MaCN) : null, LoaiGoi: csForm.LoaiGoi,
      DonGia: csForm.DonGia ? Number(csForm.DonGia) : null, TyLeHoaHong: Number(csForm.TyLeHoaHong),
      NgayHieuLuc: csForm.NgayHieuLuc, NgayHetHieuLuc: csForm.NgayHetHieuLuc || null, BanHanhNgay: isGiamDoc && csForm.BanHanhNgay,
    } })
  }

  function handleDuyetChinhSach(MaChinhSach, HanhDong) {
    if (actionRecovery) return
    setActionFeedback(null)
    setPendingAction({ kind: 'policy', title: HanhDong === 'PheDuyet' ? 'Xác nhận duyệt chính sách' : 'Xác nhận ngừng áp dụng chính sách',
      payload: { MaChinhSach, HanhDong }, policy: csData.find(row => row.MaChinhSach === MaChinhSach) })
  }

  async function confirmAction() {
    if (!pendingAction || actionBusy.current || actionRecovery) return
    actionBusy.current = true; setActionLoading(true); setActionFeedback(null)
    const action = pendingAction
    try {
      const r = action.kind === 'transfer' ? await dieuChuyenNhanSu({ ...action.payload, MaNV: Number(action.payload.MaNV), MaCN_Moi: Number(action.payload.MaCN_Moi) })
        : action.kind === 'create-policy' ? await lapChinhSachHoaHong(action.payload) : await pheDuyetChinhSachHoaHong(action.payload)
      if (!r.success) {
        setActionFeedback({ type: 'error', message: r.message || 'Chưa xác nhận được kết quả. Tải lại danh sách trước khi thử lại.' })
        if (r.uncertain || ['NETWORK_ERROR', 'INVALID_RESPONSE', 'INTERNAL_ERROR', 'SQL_UNAVAILABLE'].includes(r.code)) {
          setActionRecovery(action.kind); setPendingAction(null)
        }
        if (r.code === '54007') { setPendingAction(null); setConflictModal(true) }
        return
      }
      const message = action.kind === 'transfer' ? 'Đã điều chuyển nhân sự.' : action.kind === 'create-policy'
        ? (action.payload.BanHanhNgay ? 'Đã ban hành chính sách.' : 'Đã gửi đề xuất chính sách.')
        : action.payload.HanhDong === 'PheDuyet' ? 'Đã duyệt chính sách.' : 'Đã ngừng áp dụng chính sách.'
      if (action.kind === 'transfer') { setDcResult(r.data); setStaff([]); setStaffReload(value => value + 1); setDcForm({ MaNV: '', MaCN_Moi: '', NgayBatDau_Moi: '' }); setStaffQuery('') }
      else await loadChinhSachHoaHong()
      setActionFeedback({ type: 'success', message }); addToast({ type: 'success', message }); setPendingAction(null)
    } catch (error) {
      setActionRecovery(action.kind); setPendingAction(null)
      setActionFeedback({ type: 'error', message: error.message || 'Chưa nhận được kết quả. Kiểm tra danh sách trước khi gửi lại.' })
    } finally { actionBusy.current = false; setActionLoading(false) }
  }

  async function reviewActionResult() {
    if (recoveryLoading) return
    setRecoveryLoading(true)
    const result = actionRecovery === 'transfer' ? await getDanhSachNhanSu()
      : await traCuuChinhSachHoaHong({ ...csFilter, MaCN: isQuanLy ? currentAccount.MaCN : csFilter.MaCN })
    setRecoveryLoading(false)
    if (!result.success) {
      setActionFeedback({ type: 'error', message: result.message || 'Chưa tải lại được dữ liệu. Tiếp tục giữ khóa gửi lại.' }); return
    }
    if (actionRecovery === 'transfer') {
      setStaff(result.data || []); setSubTab(2)
      setActionFeedback({ type: 'success', message: 'Đã tải lại nhân sự. Kiểm tra chi nhánh hiện tại và lịch sử trước khi quyết định gửi lại.' })
    } else {
      setCsData(result.data || []); setCsLoaded(true); setSubTab(7)
      setActionFeedback({ type: 'success', message: 'Đã tải lại chính sách. Kiểm tra danh sách và tình trạng trước khi quyết định gửi lại.' })
    }
    setActionRecovery(null)
  }

  async function handleChayJob() {
    setJobLoading(true)
    const t0 = Date.now()
    const r = await chayJobTongHopKB5(jobDate)
    setApiLatency(Date.now() - t0)
    setJobLoading(false)
    if (r.success) {
      setJobResult(r.data)
      addToast({ type: 'success', title: 'Hoàn tất tổng hợp báo cáo', message: 'Báo cáo doanh thu và check-in đã được cập nhật.' })
    } else {
      addToast({ type: 'error', message: r.message || 'Lỗi kích hoạt tổng hợp báo cáo' })
    }
  }

  const staffBranch = singleBranchName(cn18Data?.nhanSuHienTai, 'TenChiNhanhHienTai')
  const commissionBranch = singleBranchName(hhData?.tongHop, 'TenChiNhanh')
  const equipmentBranch = singleBranchName(cn19Data?.danhSachThietBi, 'TenChiNhanh')

  return (
    <div className="flex flex-col gap-4">
      <Modal open={Boolean(pendingAction)} title={pendingAction?.title || 'Xác nhận'} onClose={() => { if (!actionBusy.current) setPendingAction(null) }} busy={actionLoading}>
        {pendingAction && <div className="space-y-4 text-sm">
          {pendingAction.kind === 'transfer' ? <dl className="space-y-2"><div><dt>Nhân sự</dt><dd className="font-semibold">{pendingAction.person.HoTen} · {pendingAction.person.Sdt}</dd></div><div><dt>Chi nhánh hiện tại</dt><dd>{pendingAction.person.TenChiNhanhHienTai || pendingAction.person.TenCN_HienTai}</dd></div><div><dt>Chi nhánh tiếp nhận</dt><dd>{branchName(pendingAction.payload.MaCN_Moi)}</dd></div><div><dt>Bắt đầu</dt><dd>{formatDate(pendingAction.payload.NgayBatDau_Moi)}</dd></div></dl>
            : <dl className="space-y-2"><div><dt>Phạm vi</dt><dd className="font-semibold">{pendingAction.policy?.TenChiNhanh || (pendingAction.payload.MaCN ? branchName(pendingAction.payload.MaCN) : 'Toàn chuỗi')}</dd></div><div><dt>Loại gói</dt><dd>{displayLabel(pendingAction.policy?.LoaiGoi || pendingAction.payload.LoaiGoi)}</dd></div><div><dt>Hoa hồng</dt><dd>{pendingAction.policy?.HinhThucHoaHong || `${pendingAction.payload.TyLeHoaHong}%`}</dd></div><div><dt>Hiệu lực từ</dt><dd>{formatDate(pendingAction.policy?.NgayHieuLuc || pendingAction.payload.NgayHieuLuc)}</dd></div><div><dt>Đến ngày</dt><dd>{formatDate(pendingAction.policy?.NgayHetHieuLuc || pendingAction.payload.NgayHetHieuLuc, 'Vô thời hạn')}</dd></div></dl>}
          <p>Kiểm tra thông tin trước khi xác nhận. Thao tác này sẽ lưu thay đổi.</p>
          {actionFeedback && <p role="alert" className="rounded bg-red-50 text-red-700 p-3">{actionFeedback.message}</p>}
          <div className="flex gap-3"><button type="button" className="btn-secondary" disabled={actionLoading} onClick={() => setPendingAction(null)}>Quay lại</button><button type="button" className="btn-primary" disabled={actionLoading} onClick={confirmAction}>{actionLoading ? 'Đang xử lý…' : pendingAction.title}</button></div>
        </div>}
      </Modal>
      {/* Sub-tabs */}
      <div className="section-tabs bg-white rounded-xl shadow-sm border border-slate-200" aria-label="Nhóm báo cáo">
        {SUB_TABS.map((t, i) => (isGiamDoc || (i !== 1 && i !== 8)) && (
          <button type="button" key={i} aria-pressed={subTab === i} onClick={() => setSubTab(i)}
            className={`tab-btn flex-1 text-xs py-2 px-3 rounded-lg font-medium transition-all ${subTab === i ? 'active shadow-sm' : ''}`}>
            {isQuanLy && i === 2 ? 'Hoa hồng tháng' : t}
          </button>
        ))}
      </div>

      <p className="text-xs text-slate-500 xl:hidden">Cuộn ngang thanh chức năng để xem thêm mục.</p>
      {actionRecovery && <div role="alert" className="rounded-lg bg-amber-50 p-3 text-sm text-amber-900"><p>Chưa xác định được kết quả lần gửi trước. Các thao tác chính sách và điều chuyển tạm khóa để tránh gửi trùng.</p><button type="button" className="btn-secondary mt-2" disabled={recoveryLoading} onClick={reviewActionResult}>{recoveryLoading ? 'Đang kiểm tra…' : 'Tải lại dữ liệu để kiểm tra'}</button></div>}
      {actionFeedback && !pendingAction && <p role={actionFeedback.type === 'error' ? 'alert' : 'status'} className={`rounded-lg p-3 text-sm ${actionFeedback.type === 'error' ? 'bg-red-50 text-red-700' : 'bg-emerald-50 text-emerald-800'}`}>{actionFeedback.message}</p>}
      {/* ══ KB5: Lấp đầy & Doanh thu ══ */}
      {subTab === 0 && (
        <div className="flex flex-col gap-4">
          <div className="card p-4">
            <div className="flex flex-wrap gap-3 items-end">
              <div>
                <label className="label" htmlFor="report-field-1">Chi nhánh</label>
                <select id="report-field-1" className="input-field w-44" value={kb5Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setKb5Filter(f => ({ ...f, MaCN: parseInt(e.target.value) }))}>
                  {Array.from({ length: 12 }, (_, i) => (
                    <option key={i + 1} value={i + 1}>{branchName(i + 1)}</option>
                  ))}
                </select>
              </div>
              <div>
                <label className="label" htmlFor="report-field-2">Từ ngày</label>
                <DateInput id="report-field-2" aria-label="Từ ngày"  className="input-field w-36" value={kb5Filter.TuNgay}
                  onChange={e => setKb5Filter(f => ({ ...f, TuNgay: e.target.value }))} />
              </div>
              <div>
                <label className="label" htmlFor="report-field-3">Đến ngày</label>
                <DateInput id="report-field-3" aria-label="Đến ngày"  className="input-field w-36" value={kb5Filter.DenNgay}
                  onChange={e => setKb5Filter(f => ({ ...f, DenNgay: e.target.value }))} />
              </div>
              <button className="btn-primary px-6" onClick={loadKB5} disabled={kb5Loading}>
                {kb5Loading ? 'Đang tải...' : 'Xem báo cáo'}
              </button>
            </div>
          </div>
          {kb5Error && <p role="alert" className="card p-4 text-sm text-red-700">{kb5Error}</p>}
          {kb5Data && <p className="text-sm text-slate-600">Kết quả: {branchName(kb5Data.appliedFilter.MaCN)} · {formatDate(kb5Data.appliedFilter.TuNgay)} – {formatDate(kb5Data.appliedFilter.DenNgay)}</p>}
          {kb5Data && !kb5Data.kpiLapDay && !kb5Data.kpiDoanhThu && <p role="status" className="card p-4 text-sm text-slate-600">Không có dữ liệu trong khoảng đã chọn. Hãy chọn khoảng thời gian khác.</p>}
          {kb5Data && (kb5Data.kpiLapDay || kb5Data.kpiDoanhThu) && (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div className="card p-4">
                <h3 className="font-semibold text-slate-800 mb-2">Chỉ số Lấp đầy</h3>
                <div className="p-3 bg-slate-50 rounded-lg">
                  {kb5Data.kpiLapDay ? <>
                  <div className="text-sm">Tỷ lệ ước tính: <strong>{kb5Data.kpiLapDay?.TyLeLapDayUocTinhPhanTram}%</strong></div>
                  <div className="text-sm">Khách đang tập: <strong>{kb5Data.kpiLapDay?.SoKhachDangTapUocTinh}</strong> / {kb5Data.kpiLapDay?.SucChuaToiDa}</div>
                  <div className={`mt-2 inline-block px-2 py-0.5 rounded text-xs ${CONG_SUAT_COLOR[kb5Data.kpiLapDay?.TrangThaiCongSuat] || 'bg-slate-200'}`}>
                    Trạng thái: {kb5Data.kpiLapDay?.TrangThaiCongSuat}
                  </div>
                  <p className="text-xs text-slate-500 mt-2">Ước tính theo lượt vào trong 90 phút; không phải số người được đếm trực tiếp. Mốc khảo sát: {kb5Data.kpiLapDay.MocKhaoSatVN ? formatDate(kb5Data.kpiLapDay.MocKhaoSatVN) + ' ' + String(kb5Data.kpiLapDay.MocKhaoSatVN).slice(11, 16) : 'thời điểm xem báo cáo'}.</p>
                  </> : <p className="text-sm">Chưa có chỉ số lấp đầy tại mốc khảo sát.</p>}
                </div>
              </div>
              <div className="card p-4">
                <h3 className="font-semibold text-slate-800 mb-2">Chỉ số Doanh thu</h3>
                <div className="p-3 bg-slate-50 rounded-lg">
                  {kb5Data.kpiDoanhThu ? <>
                  <div className="text-sm">Tổng hóa đơn: <strong>{kb5Data.kpiDoanhThu?.TongSoHoaDon}</strong></div>
                  <div className="text-sm text-accent font-bold mt-1">Tổng doanh thu: {exactMoney(kb5Data.kpiDoanhThu?.TongDoanhThu)}</div>
                  <p className="text-xs text-slate-500 mt-2">Tổng toàn bộ khoảng ngày trong kết quả.</p>
                  </> : <p className="text-sm">Không có dữ liệu doanh thu trong khoảng đã chọn.</p>}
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
              <label className="label" htmlFor="report-field-4">Ngày chốt 6 tháng</label>
              <DateInput id="report-field-4" aria-label="Ngày chốt 6 tháng"  className="input-field w-40" value={ngayChot} onChange={e => setNgayChot(e.target.value)} />
            </div>
            <button className="btn-primary px-6" onClick={loadKB8} disabled={kb8Loading}>
              {kb8Loading ? 'Đang tải...' : 'So sánh 12 CN'}
            </button>
          </div>
          {kb8Data && (
            <div className="card p-4 min-w-0" aria-label="Doanh thu chi nhánh">
              <h3 className="font-semibold text-slate-800 mb-3">Doanh thu 12 Chi nhánh</h3>
              <CompactList items={kb8Data.chiNhanh} label="Tìm chi nhánh doanh thu" placeholder="Tên chi nhánh...">{visibleRows => (<div className="overflow-x-auto rounded-xl border border-slate-200">
                <table className="w-full table-fixed min-w-[560px] text-sm">
                  <colgroup><col className="w-[42%]" /><col className="w-[14%]" /><col className="w-[28%]" /><col className="w-[16%]" /></colgroup>
                  <thead><tr className="text-xs text-slate-500"><th className="text-left">Chi nhánh</th><th className="text-right whitespace-nowrap">Hóa đơn</th><th className="text-right">Doanh thu</th><th className="text-right whitespace-nowrap">Tỷ trọng</th></tr></thead>
                  <tbody>
                    {visibleRows.map((c, i) => (
                      <tr key={i} className="border-b hover:bg-slate-50">
                        <td className="py-2 font-medium">{c.TenCN}</td>
                        <td className="text-right tabular-nums whitespace-nowrap">{numberLabel(c.SoHoaDon)}</td>
                        <td className="text-right font-semibold text-accent tabular-nums whitespace-nowrap text-[13px]">{exactMoney(c.TongDoanhThu)}</td>
                        <td className="text-right tabular-nums whitespace-nowrap text-xs"><span>{numberLabel(c.TyTrongDoanhThuPhanTram ?? c.TyTrong)}%</span><div className="h-1 rounded-full bg-slate-100 mt-2" aria-hidden="true"><div className="h-full rounded-full bg-accent" style={{ width: `${Math.min(100, Math.max(0, Number(c.TyTrongDoanhThuPhanTram ?? c.TyTrong) || 0))}%` }} /></div></td>
                      </tr>
                    ))}
                  </tbody>
                  <tfoot><tr className="font-semibold bg-slate-50 text-sm"><td>Tổng toàn bộ</td><td className="text-right tabular-nums whitespace-nowrap">{numberLabel(kb8Data.chiNhanh.reduce((sum, c) => sum + Number(c.SoHoaDon || 0), 0))}</td><td className="text-right tabular-nums whitespace-nowrap text-[13px]">{exactMoney(kb8Data.chiNhanh.reduce((sum, c) => sum + Number(c.TongDoanhThu || 0), 0))}</td><td /></tr></tfoot>
                </table>
              </div>)}</CompactList>
            </div>
          )}
        </div>
      )}

      {/* ══ KB4: Điều chuyển & Hoa hồng ══ */}
      {subTab === 2 && (
        <div className="flex flex-col gap-4">
          {isGiamDoc && <div className="card p-4">
            <h3 className="font-semibold text-slate-800 mb-3">Điều chuyển nhân sự / PT</h3>
            <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-3 items-end">
              <div>
                <label className="label" htmlFor="transfer-staff">Tìm nhân sự</label>
                <input id="transfer-staff" type="search" className="input-field w-full" placeholder="Họ tên hoặc SĐT" value={staffQuery}
                  onChange={e => { setStaffQuery(e.target.value); setDcForm(f => ({ ...f, MaNV: '' })) }} />
                {staffLoading && <p role="status" className="text-xs">Đang tải nhân sự…</p>}
                {staffError && <p role="alert" className="text-xs text-red-700">{staffError}</p>}
                {staffQuery && !selectedStaff && <div className="max-h-52 overflow-y-auto rounded border border-slate-200 mt-2">
                  {staffMatches.map(row => <button type="button" key={row.MaNV} className="block w-full text-left p-2 text-sm hover:bg-emerald-50 border-b" onClick={() => { setDcForm(f => ({ ...f, MaNV: String(row.MaNV) })); setStaffQuery(row.HoTen) }}>{row.HoTen} · {row.Sdt}<span className="block text-xs text-slate-500">{displayLabel(row.ChucVu)} · {row.TenChiNhanhHienTai || row.TenCN_HienTai}</span></button>)}
                  {!staffLoading && !staffMatches.length && <p className="p-2 text-xs text-slate-500">Thử tên hoặc số điện thoại khác nếu chưa thấy người cần tìm.</p>}
                </div>}
                {selectedStaff && <p className="text-xs text-emerald-800 mt-2">Đã chọn: {selectedStaff.HoTen} · {selectedStaff.Sdt} · {selectedStaff.TenChiNhanhHienTai || selectedStaff.TenCN_HienTai}</p>}
              </div>
              <div>
                <label className="label" htmlFor="report-field-5">Chi nhánh tiếp nhận mới</label>
                <select id="report-field-5" className="input-field w-full" value={dcForm.MaCN_Moi}
                  onChange={e => setDcForm(f => ({ ...f, MaCN_Moi: e.target.value }))}>
                  <option value="">Chọn CN...</option>
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>{branchName(i + 1)}</option>)}
                </select>
              </div>
              <div>
                <label className="label" htmlFor="report-field-6">Ngày bắt đầu</label>
                <DateInput id="report-field-6" aria-label="Ngày bắt đầu"  className="input-field w-full" value={dcForm.NgayBatDau_Moi}
                  onChange={e => setDcForm(f => ({ ...f, NgayBatDau_Moi: e.target.value }))} />
              </div>
              <button className="btn-primary" onClick={handleDieuChuyen} disabled={actionLoading || staffLoading || Boolean(actionRecovery)}>
                {actionLoading ? 'Đang xử lý…' : 'Thực hiện điều chuyển'}
              </button>
            </div>
            {dcResult && (
              <div className="mt-3 p-3 bg-emerald-50 text-emerald-800 rounded-lg text-xs">
                <strong>Thành công:</strong> {dcResult.ThongBao} (Từ {dcResult.TenCN_Cu} sang {dcResult.TenCN_Moi})
              </div>
            )}
          </div>}
          <div className="card p-4 w-full min-w-0" aria-label="Hoa hồng tháng">
            <div className="flex flex-wrap gap-3 items-end mb-4">
              <div>
                <label className="label" htmlFor="report-field-7">Tháng</label>
                <input id="report-field-7" type="number" className="input-field w-20" min={1} max={12} value={hhFilter.Thang}
                  onChange={e => setHhFilter(f => ({ ...f, Thang: parseInt(e.target.value) }))} />
              </div>
              <div>
                <label className="label" htmlFor="report-field-8">Năm</label>
                <input id="report-field-8" type="number" className="input-field w-24" value={hhFilter.Nam}
                  onChange={e => setHhFilter(f => ({ ...f, Nam: parseInt(e.target.value) }))} />
              </div>
              <button className="btn-primary px-4" onClick={loadHoaHong} disabled={hhLoading}>
                {hhLoading ? '...' : 'Xem hoa hồng tháng'}
              </button>
            </div>
            {commissionBranch && <p className="text-sm text-slate-500 mb-3">{commissionBranch}</p>}
            {hhData && (
              <CompactList items={hhData.tongHop} label="Tìm hoa hồng" placeholder="Tên huấn luyện viên hoặc chi nhánh..." alwaysSearch>{visibleRows => (<div className="overflow-x-auto rounded-xl border border-slate-200">
              <table className="w-full table-fixed min-w-[540px] text-sm">
                <colgroup><col className={commissionBranch ? 'w-[52%]' : 'w-[30%]'} />{!commissionBranch && <col className="w-[36%]" />}<col className={commissionBranch ? 'w-[18%]' : 'w-[12%]'} /><col className={commissionBranch ? 'w-[30%]' : 'w-[22%]'} /></colgroup>
                <thead><tr className="border-b text-xs text-slate-500"><th className="text-left">Huấn luyện viên</th>{!commissionBranch && <th className="text-left">Chi nhánh</th>}<th className="text-center whitespace-nowrap">Số buổi</th><th className="text-right whitespace-nowrap">Tổng hoa hồng</th></tr></thead>
                <tbody>
                  {visibleRows.map((h, i) => (
                    <tr key={i} className="border-b">
                      <td className="py-2 font-medium">{h.HoTenPT}</td>
                      {!commissionBranch && <td className="text-slate-600">{h.TenChiNhanh}</td>}
                      <td className="text-center tabular-nums">{h.SoBuoiHoanThanh}</td>
                      <td className="text-right text-accent font-bold tabular-nums whitespace-nowrap text-[13px]">{exactMoney(h.TongHoaHong)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
              </div>)}</CompactList>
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
              Thống kê Gói & Sản phẩm bán chạy nhất tại Chi nhánh
            </h3>
            <div className="flex flex-wrap gap-3 items-end">
              <div>
                <label className="label" htmlFor="report-field-9">Chi nhánh</label>
                <select id="report-field-9" className="input-field w-40" value={cn14Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setCn14Filter(f => ({ ...f, MaCN: e.target.value }))}>
                  {isGiamDoc && <option value="">Toàn hệ thống</option>}
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>{branchName(i + 1)}</option>)}
                </select>
              </div>
              <div>
                <label className="label" htmlFor="report-field-10">Từ ngày</label>
                <DateInput id="report-field-10" aria-label="Từ ngày"  className="input-field w-36" value={cn14Filter.TuNgay}
                  onChange={e => setCn14Filter(f => ({ ...f, TuNgay: e.target.value }))} />
              </div>
              <div>
                <label className="label" htmlFor="report-field-11">Đến ngày</label>
                <DateInput id="report-field-11" aria-label="Đến ngày"  className="input-field w-36" value={cn14Filter.DenNgay}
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
                <CompactList items={cn14Data.topSanPham} label="Tìm sản phẩm bán chạy" placeholder="Tên sản phẩm...">{visibleRows => (<table className="w-full text-xs">
                  <thead><tr className="border-b text-slate-500"><th className="py-2 text-left">Hạng</th><th>Sản phẩm</th><th>Đã bán</th><th>Doanh thu thuần</th></tr></thead>
                  <tbody>
                    {visibleRows.map(p => (
                      <tr key={p.XepHang} className="border-b hover:bg-slate-50">
                        <td className="py-2 font-bold text-center text-emerald-600">#{p.XepHang}</td>
                        <td className="font-medium text-slate-800">{p.TenSP}</td>
                        <td className="text-center font-bold">{p.TongSoLuongBan}</td>
                        <td className="text-right text-accent font-semibold">{formatVND(p.TongDoanhThuThuan)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>)}</CompactList>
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
              Thống kê Tỷ lệ Phân bổ Hạng Hội viên (Loyalty)
            </h3>
            <div className="flex gap-3 items-end">
              <div>
                <label className="label" htmlFor="report-field-12">Chi nhánh</label>
                <select id="report-field-12" className="input-field w-44" value={cn16Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setCn16Filter(f => ({ ...f, MaCN: e.target.value }))}>
                  {isGiamDoc && <option value="">Toàn hệ thống</option>}
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>{branchName(i + 1)}</option>)}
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
              Danh sách Nhân sự Chi nhánh & Lịch sử Điều chuyển
            </h3>
            <div className="flex flex-wrap gap-3 items-end">
              <div>
                <label className="label" htmlFor="report-field-13">Chi nhánh</label>
                <select id="report-field-13" className="input-field w-44" value={cn18Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setCn18Filter(f => ({ ...f, MaCN: e.target.value ? parseInt(e.target.value) : '' }))}>
                  {isGiamDoc && <option value="">Toàn chuỗi</option>}
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>{branchName(i + 1)}</option>)}
                </select>
              </div>
              <div>
                <label className="label" htmlFor="report-field-14">Chế độ xem</label>
                <select id="report-field-14" className="input-field w-36" value={cn18Filter.CheDoXem}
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
                <div className="card p-4 w-full max-w-5xl">
                  <h4 className="font-semibold text-slate-800 mb-2">Nhân sự Đang Công Tác</h4>
                  {staffBranch && <p className="text-sm text-slate-500 mb-3">{staffBranch}</p>}
                  <CompactList items={cn18Data.nhanSuHienTai} label="Tìm nhân sự" placeholder="Tên, chức vụ, số điện thoại hoặc chi nhánh..." alwaysSearch>{visibleRows => (<div className="overflow-x-auto rounded-xl border border-slate-200">
                  <table className={`w-full table-fixed text-[13px] text-left ${staffBranch ? 'min-w-[540px]' : 'min-w-[740px]'}`}>
                    <colgroup><col className={staffBranch ? 'w-[30%]' : 'w-[24%]'} /><col className={staffBranch ? 'w-[26%]' : 'w-[20%]'} /><col className={staffBranch ? 'w-[23%]' : 'w-[17%]'} />{!staffBranch && <col className="w-[24%]" />}<col className={staffBranch ? 'w-[21%]' : 'w-[15%]'} /></colgroup>
                    <thead><tr className="text-xs text-slate-500"><th>Họ tên</th><th>Chức vụ</th><th className="whitespace-nowrap">Số điện thoại</th>{!staffBranch && <th>Chi nhánh hiện tại</th>}<th className="whitespace-nowrap">Công tác từ</th></tr></thead>
                    <tbody>
                      {visibleRows.map(ns => (
                        <tr key={ns.MaNV} className="align-top hover:bg-slate-50">
                          <td className="font-semibold text-slate-800">{ns.HoTen}</td>
                          <td>
                            <span className="inline-flex rounded-lg bg-blue-50 text-blue-700 px-2 py-1 text-[11px] font-medium leading-5">{displayLabel(ns.ChucVu)}</span>
                            {ns.ChucVu === 'KTV_Spa' && (
                              <button type="button" className="mt-1.5 inline-flex items-center rounded-md border border-emerald-200 bg-emerald-50 px-2 py-0.5 text-[11px] font-semibold text-emerald-700 hover:bg-emerald-100"
                                onClick={() => openKtvChuyenMon(ns)}>
                                Cập nhật chuyên môn Spa
                              </button>
                            )}
                          </td>
                          <td className="whitespace-nowrap tabular-nums">{ns.Sdt}</td>
                          {!staffBranch && <td className="text-slate-600">{ns.TenChiNhanhHienTai}</td>}
                          <td className="whitespace-nowrap tabular-nums">{formatDate(ns.NgayBatDauTaiCNHienTai)}<span className="block text-xs text-slate-500 mt-1">{ns.SoNgayCongTacTaiCN} ngày</span></td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                  </div>)}</CompactList>
                </div>
              )}

              {/* Lịch sử điều chuyển */}
              {(cn18Filter.CheDoXem === 'TatCa' || cn18Filter.CheDoXem === 'LichSu') && (
                <div className="card p-4">
                  <h4 className="font-semibold text-slate-800 mb-2">Lịch sử Biến động Điều chuyển</h4>
                  <CompactList items={cn18Data.lichSuDieuChuyen} label="Tìm lịch sử điều chuyển" placeholder="Tên nhân viên, chi nhánh hoặc người duyệt..." alwaysSearch>{visibleRows => (<div className="overflow-x-auto rounded-xl border border-slate-200">
                  <table className="w-full min-w-[820px] text-sm text-left">
                    <thead><tr className="border-b text-slate-500"><th className="py-2 text-left">Nhân viên</th><th>Chi nhánh</th><th>Bắt đầu</th><th>Kết thúc</th><th>Giai đoạn</th><th>Người duyệt</th></tr></thead>
                    <tbody>
                      {visibleRows.map((ls, idx) => (
                        <tr key={idx} className="align-top hover:bg-slate-50">
                          <td className="min-w-40 font-semibold">{ls.HoTenNV}<span className="block text-xs font-normal text-slate-500 mt-1">{displayLabel(ls.ChucVu)}</span></td>
                          <td>{ls.TenChiNhanh}</td>
                          <td className="whitespace-nowrap tabular-nums">{formatDate(ls.NgayBatDau)}</td>
                          <td className="whitespace-nowrap tabular-nums">{ls.NgayKetThuc ? formatDate(ls.NgayKetThuc) : <span className="text-emerald-600 font-bold">Hiện tại</span>}</td>
                          <td><span className={`px-2 py-0.5 rounded text-xs ${ls.LaBanGhiDangMo ? 'bg-emerald-100 text-emerald-800' : 'bg-slate-100 text-slate-600'}`}>{displayLabel(ls.TrangThaiGiaiDoan)}</span></td>
                          <td className="text-slate-500">{ls.HoTenNguoiDuyet}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                  </div>)}</CompactList>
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
              Quản lý Thiết bị Phòng tập & Lịch Bảo trì
            </h3>
            <div className="flex flex-wrap gap-3 items-end">
              <div>
                <label className="label" htmlFor="report-field-15">Chi nhánh</label>
                <select id="report-field-15" className="input-field w-44" value={cn19Filter.MaCN} disabled={isQuanLy}
                  onChange={e => setCn19Filter(f => ({ ...f, MaCN: e.target.value ? parseInt(e.target.value) : '' }))}>
                  {isGiamDoc && <option value="">Toàn chuỗi</option>}
                  {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>{branchName(i + 1)}</option>)}
                </select>
              </div>
              <div>
                <label className="label" htmlFor="report-field-16">Loại thiết bị</label>
                <select id="report-field-16" className="input-field w-36" value={cn19Filter.Loai}
                  onChange={e => setCn19Filter(f => ({ ...f, Loai: e.target.value }))}>
                  <option value="">Tất cả</option>
                  <option value="MayTap">Máy tập</option>
                  <option value="ThietBiCong">Cổng check-in</option>
                  <option value="Khac">Khác</option>
                </select>
              </div>
              <div>
                <label className="label" htmlFor="report-field-17">Trạng thái</label>
                <select id="report-field-17" className="input-field w-36" value={cn19Filter.TrangThai}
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
            <div className="card p-4 w-full min-w-0" aria-label="Danh mục thiết bị">
              <div className="flex flex-wrap gap-2 justify-between items-center mb-3">
                <h4 className="font-semibold text-slate-800">Danh mục Thiết bị</h4>
                <div className="text-xs text-slate-500">
                  Tổng: <strong>{cn19Data.tongQuan?.TongSoThietBi}</strong> | Hỏng: <strong className="text-red-600">{cn19Data.tongQuan?.SoThietBiBiHong}</strong> | Quá hạn: <strong className="text-amber-600">{cn19Data.tongQuan?.SoThietBiQuaHanBaoTri}</strong>
                </div>
              </div>
              {equipmentBranch && <p className="text-sm text-slate-500 mb-3">{equipmentBranch}</p>}
              <CompactList items={cn19Data.danhSachThietBi} label="Tìm thiết bị" placeholder="Tên thiết bị hoặc chi nhánh...">{visibleRows => (<div className="overflow-x-auto rounded-xl border border-slate-200">
              <table className="w-full table-fixed text-sm text-left min-w-[560px]">
                <colgroup><col className="w-[26%]" /><col className="w-[23%]" /><col className="w-[18%]" /><col className="w-[20%]" /><col className="w-[13%]" /></colgroup>
                <thead><tr className="border-b text-xs text-slate-500"><th>Thiết bị</th><th className="whitespace-nowrap">Trạng thái</th><th>Bảo trì</th><th>Ghi chú</th><th className="text-center">Thao tác</th></tr></thead>
                <tbody>
                  {visibleRows.map(tb => (
                    <tr key={tb.MaThietBi} className="border-b hover:bg-slate-50 align-top">
                      <td className="font-semibold text-slate-800 leading-5">{tb.TenThietBi}<span className="block text-xs font-normal text-slate-500 mt-1">{displayLabel(tb.LoaiThietBi)}</span>{!equipmentBranch && <span className="block text-xs font-normal text-slate-500 mt-1">{tb.TenChiNhanh}</span>}</td>
                      <td>
                        <span className={`inline-flex whitespace-nowrap px-2 py-1 rounded-lg text-xs font-semibold ${tb.TrangThaiHoatDong === 'DangHoatDong' ? 'bg-emerald-100 text-emerald-800' : tb.TrangThaiHoatDong === 'BaoTri' ? 'bg-amber-100 text-amber-800' : 'bg-red-100 text-red-800'}`}>
                          {displayLabel(tb.TrangThaiHoatDong)}
                        </span>
                      </td>
                      <td className="text-xs space-y-2">
                        <div><span className="block text-slate-500">Gần nhất</span><span className="whitespace-nowrap tabular-nums">{formatDate(tb.NgayBaoTriGanNhat)}</span></div>
                        <div><span className="block text-slate-500">Tiếp theo</span><span className="whitespace-nowrap tabular-nums">{formatDate(tb.HanBaoTriTiepTheo)}</span></div>
                      </td>
                      <td className={`text-xs leading-5 ${tb.MucDoUuTienBaoTri > 1 ? 'text-red-600 font-medium' : tb.MucDoUuTienBaoTri === 1 ? 'text-amber-600 font-medium' : 'text-slate-500'}`}>{tb.CanhBaoBaoTri || '—'}</td>
                      <td className="text-center">
                        <button type="button" aria-label={`Cập nhật ${tb.TenThietBi || 'thiết bị'}`} title="Cập nhật thiết bị"
                          className="inline-flex items-center justify-center w-8 h-8 rounded-lg text-primary bg-emerald-50 hover:bg-emerald-100"
                          onClick={() => {
                            setSelThietBi(tb)
                            setTbForm({
                              TrangThaiMoi: tb.TrangThaiHoatDong,
                              NgayBaoTriGanNhat: tb.NgayBaoTriGanNhat || '',
                              HanBaoTriTiepTheo: tb.HanBaoTriTiepTheo || ''
                            })
                            setTbModal(true)
                          }}>
                          <Pencil aria-hidden="true" className="w-4 h-4" />
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
              </div>)}</CompactList>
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
            <form className="p-3 bg-slate-50 rounded-xl mb-4 border border-slate-200" onSubmit={event => { event.preventDefault(); handleLapChinhSach() }}>
              <h4 className="font-medium text-xs text-slate-700 uppercase mb-2">Lập / Đề xuất khung chính sách mới</h4>
              <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-5 gap-3 items-end">
                <div>
                  <label className="label" htmlFor="report-field-18">Phạm vi Chi nhánh</label>
                  <select id="report-field-18" className="input-field w-full" value={csForm.MaCN} disabled={isQuanLy}
                    onChange={e => setCsForm(f => ({ ...f, MaCN: e.target.value }))}>
                    {isGiamDoc && <option value="">Toàn chuỗi (12 CN)</option>}
                    {Array.from({ length: 12 }, (_, i) => <option key={i + 1} value={i + 1}>{branchName(i + 1)}</option>)}
                  </select>
                </div>
                <div>
                  <label className="label" htmlFor="report-field-19">Loại gói áp dụng</label>
                  <select id="report-field-19" className="input-field w-full" value={csForm.LoaiGoi}
                    onChange={e => setCsForm(f => ({ ...f, LoaiGoi: e.target.value }))}>
                    {Array.from(new Set(['GoiPT', 'GoiPT_VIP', ...csData.map(c => c.LoaiGoi)])).map(value => <option key={value} value={value}>{displayLabel(value)}</option>)}
                  </select>
                </div>
                <div>
                  <label className="label" htmlFor="report-field-20">Tỷ lệ hoa hồng (%)</label>
                  <input id="report-field-20" type="number" className="input-field w-full" min="0.01" step="0.01" max={100} required value={csForm.TyLeHoaHong}
                    onChange={e => setCsForm(f => ({ ...f, TyLeHoaHong: e.target.value }))} />
                </div>
                <div>
                  <label className="label" htmlFor="report-field-21">Ngày hiệu lực</label>
                  <DateInput id="report-field-21" aria-label="Ngày hiệu lực" required className="input-field w-full" value={csForm.NgayHieuLuc}
                    onChange={e => setCsForm(f => ({ ...f, NgayHieuLuc: e.target.value }))} />
                </div>
                <div>
                  <label className="label" htmlFor="report-field-22">Ngày hết hiệu lực</label>
                  <DateInput id="report-field-22" aria-label="Ngày hết hiệu lực"  className="input-field w-full" value={csForm.NgayHetHieuLuc}
                    onChange={e => setCsForm(f => ({ ...f, NgayHetHieuLuc: e.target.value }))} />
                </div>
              </div>
              <div className="flex justify-between items-center mt-3 pt-2 border-t border-slate-200">
                {isGiamDoc ? (
                  <label className="flex items-center gap-2 text-xs text-slate-700 cursor-pointer">
                    <input type="checkbox" checked={csForm.BanHanhNgay}
                      onChange={e => setCsForm(f => ({ ...f, BanHanhNgay: e.target.checked }))} />
                    <span>Ban hành chính thức ngay</span>
                  </label>
                ) : <span className="text-xs text-slate-500">Đề xuất sẽ được gửi đến Ban Giám đốc phê duyệt.</span>}
                <button type="submit" className="btn-primary text-xs px-4" disabled={actionLoading || Boolean(actionRecovery)}>
                  {isGiamDoc && csForm.BanHanhNgay ? 'Ban hành chính sách' : 'Gửi đề xuất chính sách'}
                </button>
              </div>
            </form>

            {/* Tra cứu danh sách chính sách */}
            <div className="flex gap-3 items-end mb-3">
              <button className="btn-secondary text-xs px-4" onClick={loadChinhSachHoaHong} disabled={csLoading}>
                {csLoading ? 'Đang tải...' : 'Tải danh sách chính sách'}
              </button>
            </div>

            {csLoaded && !csLoading && !csData.length && <p role="status" className="text-sm text-slate-500">Chưa có chính sách trong phạm vi đang xem.</p>}
            {csData.length > 0 && (
              <CompactList items={csData} searchText={row => [row.MaChinhSach, row.TenChiNhanh, displayLabel(row.LoaiGoi), policySituation(row), row.HinhThucHoaHong, row.NgayHieuLuc, row.NgayHetHieuLuc].join(' ')} label="Tìm chính sách hoa hồng" placeholder="Chi nhánh, loại gói hoặc tình trạng...">{visibleRows => (<div className="overflow-x-auto rounded-xl border border-slate-200" aria-label="Danh sách chính sách hoa hồng">
              <table className="w-full min-w-[960px] table-fixed text-xs">
                <colgroup><col className="w-[5%]" /><col className="w-[19%]" /><col className="w-[15%]" /><col className="w-[13%]" /><col className="w-[11%]" /><col className="w-[11%]" /><col className="w-[16%]" />{isGiamDoc && <col className="w-[10%]" />}</colgroup>
                <thead><tr className="border-b text-slate-500 text-left"><th>Mã</th><th>Chi nhánh</th><th>Loại gói</th><th>Hình thức</th><th>Hiệu lực từ</th><th>Đến ngày</th><th>Tình trạng</th>{isGiamDoc && <th className="text-center sticky right-0 z-10 bg-slate-50">Xử lý</th>}</tr></thead>
                <tbody>
                  {visibleRows.map(cs => (
                    <tr key={cs.MaChinhSach} className="border-b hover:bg-slate-50">
                      <td className="py-2 font-mono">{cs.MaChinhSach}</td>
                      <td className="font-medium">{cs.TenChiNhanh}</td>
                      <td>{displayLabel(cs.LoaiGoi)}</td>
                      <td>{cs.HinhThucHoaHong}</td>
                      <td className="whitespace-nowrap tabular-nums">{formatDate(cs.NgayHieuLuc)}</td>
                      <td className="whitespace-nowrap tabular-nums">{formatDate(cs.NgayHetHieuLuc, 'Vô thời hạn')}</td>
                      <td><span className={`inline-flex whitespace-nowrap px-2 py-1 rounded-lg leading-5 ${cs.TrangThai === 'HieuLuc' ? 'bg-emerald-100 text-emerald-800' : cs.TrangThai === 'ChoDuyet' ? 'bg-amber-100 text-amber-800' : 'bg-slate-100 text-slate-600'}`}>{policySituation(cs)}</span></td>
                      {isGiamDoc && (
                        <td className="align-middle text-center sticky right-0 bg-white">
                          <div className="flex items-center justify-center gap-2">
                          {cs.TrangThai === 'ChoDuyet' && (
                            <button type="button" className="inline-flex items-center justify-center min-w-16 h-8 px-3 bg-emerald-600 text-white rounded-lg text-xs whitespace-nowrap hover:bg-emerald-700"
                              disabled={actionLoading || Boolean(actionRecovery)} onClick={() => handleDuyetChinhSach(cs.MaChinhSach, 'PheDuyet')}>
                              Duyệt
                            </button>
                          )}
                          {cs.TrangThai === 'HieuLuc' && (
                            <button type="button" className="inline-flex items-center justify-center min-w-16 h-8 px-3 bg-slate-600 text-white rounded-lg text-xs whitespace-nowrap hover:bg-slate-700"
                              disabled={actionLoading || Boolean(actionRecovery)} onClick={() => handleDuyetChinhSach(cs.MaChinhSach, 'NgungHieuLuc')}>
                              Đóng
                            </button>
                          )}
                          </div>
                        </td>
                      )}
                    </tr>
                  ))}
                </tbody>
              </table>
              </div>)}</CompactList>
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
              Cập nhật dữ liệu báo cáo
            </h3>
            <p className="text-xs text-slate-600 mb-4">
              Chọn khoảng thời gian cần tổng hợp để cập nhật báo cáo doanh thu và lượt check-in.
            </p>

            <div className="flex flex-wrap gap-3 items-end p-3 bg-slate-50 rounded-xl mb-3">
              <div>
                <label className="label" htmlFor="report-field-23">Từ ngày</label>
                <DateInput id="report-field-23" aria-label="Từ ngày"  className="input-field w-36" value={jobDate.TuNgay}
                  onChange={e => setJobDate(f => ({ ...f, TuNgay: e.target.value }))} />
              </div>
              <div>
                <label className="label" htmlFor="report-field-24">Đến ngày</label>
                <DateInput id="report-field-24" aria-label="Đến ngày"  className="input-field w-36" value={jobDate.DenNgay}
                  onChange={e => setJobDate(f => ({ ...f, DenNgay: e.target.value }))} />
              </div>
              <button className="btn-primary px-6 flex items-center gap-2" onClick={handleChayJob} disabled={jobLoading}>
                <RefreshCw className={`w-4 h-4 ${jobLoading ? 'animate-spin' : ''}`} />
                {jobLoading ? 'Đang cập nhật...' : 'Cập nhật báo cáo'}
              </button>
            </div>

            {jobResult && (
              <div className="p-4 bg-emerald-50 border border-emerald-200 rounded-xl text-xs text-emerald-900">
                <div className="flex items-center gap-2 font-bold mb-2">
                  <CheckCircle2 className="w-4 h-4 text-emerald-600" />
                  Đã cập nhật báo cáo thành công.
                </div>
                <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mt-2">
                  <div>Kỳ tổng hợp: <strong>{formatDate(jobResult.TuNgay)} → {formatDate(jobResult.DenNgay)}</strong></div>
                  <div>Dòng doanh thu đồng bộ: <strong>{jobResult.SoBanGhiDoanhThuDongBo}</strong></div>
                  <div>Dòng check-in đồng bộ: <strong>{jobResult.SoBanGhiCheckInDongBo}</strong></div>
                  <div>Thời gian thực hiện: <strong>{new Date(jobResult.ThoiGianThucThiUTC).toLocaleString('vi-VN', { timeZone: 'Asia/Ho_Chi_Minh' })}</strong></div>
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* ══ CN08: Hiệu suất làm việc của HLV ══ */}
      {subTab === 9 && <QuanLyHieuSuatHlvTab branches={branches} />}

      {/* ══ CN15: Báo cáo tồn kho chi nhánh ══ */}
      {subTab === 10 && <BaoCaoTonKhoTab />}

      {/* Modal Cập nhật Chuyên môn KTV Spa & Bảo vệ lịch đã đặt (CN18) */}
      <Modal open={ktvModal} onClose={() => setKtvModal(false)} title="Chuyên môn KTV Spa & Bảo vệ lịch đã đặt">
        {selKtv && (
          <div className="flex flex-col gap-3">
            <div className="p-3 bg-slate-50 rounded-xl text-xs text-slate-700">
              <div>KTV: <strong>{selKtv.HoTen}</strong> (Mã <strong>{selKtv.MaNV}</strong>)</div>
              <div className="mt-1">Chi nhánh: <strong>{ktvSpecData?.ktv?.TenChiNhanhHienTai || selKtv.TenChiNhanhHienTai}</strong>{ktvSpecData?.ktv?.TrangThaiLamViec ? <> — Trạng thái: <strong>{displayLabel(ktvSpecData.ktv.TrangThaiLamViec)}</strong></> : null}</div>
            </div>
            <div className="p-3 bg-amber-50 border border-amber-200 rounded-xl text-xs text-amber-900">
              <strong>Điều kiện bảo vệ lịch đã đặt (BR-SPA07 · mã 56213):</strong> Chỉ được gỡ chuyên môn khi KTV không còn lịch hẹn Spa ở trạng thái <strong>Đã đặt</strong> sắp tới cần dịch vụ đó.
            </div>
            {ktvSpecFeedback && (
              <div role={ktvSpecFeedback.type === 'error' ? 'alert' : 'status'}
                className={`p-3 rounded-xl text-xs border ${ktvSpecFeedback.type === 'error' ? 'bg-red-50 border-red-200 text-red-800' : 'bg-emerald-50 border-emerald-200 text-emerald-800'}`}>
                {ktvSpecFeedback.code && <code className="mr-1.5 bg-white/80 px-1.5 py-0.5 rounded font-semibold">{ktvSpecFeedback.code}</code>}
                <span>{ktvSpecFeedback.message}</span>
              </div>
            )}
            {ktvSpecLoading && <p role="status" className="text-xs text-slate-500">Đang tải danh mục chuyên môn và lịch bảo vệ…</p>}
            {!ktvSpecLoading && ktvSpecData && (
              <>
                <div className="flex flex-col gap-2">
                  {(ktvSpecData.chuyenMon || []).map(cm => {
                    const assigned = cm.DaGanChoKTV === true || cm.DaGanChoKTV === 1 || cm.DaGanChoKTV === '1'
                    const protectedCount = Number(cm.SoLichSapToi || 0)
                    return (
                      <div key={cm.MaChuyenMon} className="flex items-center justify-between gap-3 p-3 rounded-xl border border-slate-200 bg-white">
                        <div className="min-w-0">
                          <div className="text-xs font-semibold text-slate-800">{cm.TenChuyenMon}</div>
                          <div className="flex flex-wrap gap-1.5 mt-1">
                            <span className={`px-2 py-0.5 rounded text-[11px] font-medium ${assigned ? 'bg-emerald-100 text-emerald-800' : 'bg-slate-100 text-slate-600'}`}>
                              {assigned ? 'Đang phụ trách' : 'Chưa phân công'}
                            </span>
                            <span className={`px-2 py-0.5 rounded text-[11px] font-medium ${protectedCount > 0 ? 'bg-amber-100 text-amber-800' : 'bg-slate-50 text-slate-500'}`}>
                              {protectedCount > 0 ? `Đang bảo vệ ${protectedCount} lịch đã đặt sắp tới` : 'Sạch lịch sắp tới'}
                            </span>
                          </div>
                        </div>
                        <button type="button" disabled={ktvSpecSaving}
                          onClick={() => handleCapNhatChuyenMon(cm, assigned ? 'Go' : 'Them')}
                          className={`shrink-0 h-8 px-3 rounded-lg text-xs font-medium whitespace-nowrap ${assigned ? 'bg-red-50 text-red-700 border border-red-200 hover:bg-red-100' : 'bg-emerald-600 text-white hover:bg-emerald-700'}`}>
                          {assigned ? 'Gỡ chuyên môn' : 'Gán chuyên môn'}
                        </button>
                      </div>
                    )
                  })}
                </div>
                {(ktvSpecData.lichBaoVe || []).length > 0 && (
                  <div className="p-3 bg-slate-50 border border-slate-200 rounded-xl text-xs">
                    <div className="font-semibold text-slate-700 mb-1.5">Lịch Spa đã đặt sắp tới đang bảo vệ ({ktvSpecData.lichBaoVe.length}):</div>
                    <ul className="flex flex-col gap-1 text-slate-600">
                      {ktvSpecData.lichBaoVe.map(lich => (
                        <li key={lich.MaLichSpa}>
                          #{lich.MaLichSpa} · {formatDate(lich.NgayHen)} · {lich.TenCa} ({lich.GioBatDau}–{lich.GioKetThuc}) · <strong>{lich.TenChuyenMon}</strong>
                        </li>
                      ))}
                    </ul>
                  </div>
                )}
              </>
            )}
            <div className="flex gap-2 mt-2">
              <button type="button" className="btn-secondary flex-1" onClick={() => setKtvModal(false)}>Đóng</button>
            </div>
          </div>
        )}
      </Modal>

      {/* Modal Cập nhật Thiết bị (CN19) */}
      <Modal open={tbModal} onClose={() => setTbModal(false)} title="Cập nhật Tình trạng Thiết bị">
        {selThietBi && (
          <div className="flex flex-col gap-3">
            <div className="p-2 bg-slate-50 rounded text-xs">
              <div>Mã TB: <strong>{selThietBi.MaThietBi}</strong> — Tên: <strong>{selThietBi.TenThietBi}</strong></div>
              <div>Chi nhánh: <strong>{selThietBi.TenChiNhanh}</strong> — Loại: <strong>{displayLabel(selThietBi.LoaiThietBi)}</strong></div>
            </div>
            <div>
              <label className="label" htmlFor="report-field-25">Trạng thái mới</label>
              <select id="report-field-25" className="input-field w-full" value={tbForm.TrangThaiMoi}
                onChange={e => setTbForm(f => ({ ...f, TrangThaiMoi: e.target.value }))}>
                <option value="DangHoatDong">Đang hoạt động</option>
                <option value="BaoTri">Đang bảo trì</option>
                <option value="Hong">Bị hỏng</option>
              </select>
            </div>
            <div>
              <label className="label" htmlFor="report-field-26">Ngày bảo trì gần nhất</label>
              <DateInput id="report-field-26" aria-label="Ngày bảo trì gần nhất"  className="input-field w-full" value={tbForm.NgayBaoTriGanNhat}
                onChange={e => setTbForm(f => ({ ...f, NgayBaoTriGanNhat: e.target.value }))} />
            </div>
            <div>
              <label className="label" htmlFor="report-field-27">Hạn bảo trì tiếp theo</label>
              <DateInput id="report-field-27" aria-label="Hạn bảo trì tiếp theo"  className="input-field w-full" value={tbForm.HanBaoTriTiepTheo}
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
      <Modal open={conflictModal} onClose={() => setConflictModal(false)} title="Xung đột lịch PT">
        <div className="flex gap-3 items-start mb-4">
          <AlertTriangle className="w-6 h-6 text-amber-500 shrink-0 mt-0.5" />
          <div>
            <p className="font-semibold text-slate-800 mb-2">Không thể thực hiện điều chuyển</p>
            <p className="text-sm text-slate-600">
              Nhân sự này đang có lịch PT <strong>đã đặt</strong> tại chi nhánh cũ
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
