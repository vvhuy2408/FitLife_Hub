import React, { createContext, useContext, useState } from 'react'
import { useHuySession } from '../features/huy-session'

// Demo accounts từ seed chung FitLife_Task5_Chung
export const DEMO_ACCOUNTS = [
  {
    id: 'le-tan',
    label: 'Lễ tân CN01',
    name: 'Nguyễn Thị Lan',
    role: 'LeTan',
    MaNV: 49,
    MaCN: 1,
    TenCN: 'FitLife Quận 1',
  },
  {
    id: 'hoi-vien',
    label: 'Hội viên',
    name: 'Trần Minh Hùng',
    role: 'HoiVien',
    MaHV: 6,
    MaCN: 1,
    TenCN: 'FitLife Quận 1',
  },
  {
    id: 'hlv',
    label: 'Huấn luyện viên PT',
    name: 'Võ Văn Thắng',
    role: 'PT',
    MaNV: 77704,
    MaHLV: 77704,
    MaCN: 1,
    TenCN: 'FitLife Quận 1',
  },
  {
    id: 'quan-ly',
    label: 'Quản lý CN01',
    name: 'Lê Văn Quản',
    role: 'QuanLy',
    MaNV: 2,
    MaCN: 1,
    TenCN: 'FitLife Quận 1',
  },
  {
    // Bán lẻ CN11 (Quyên). Mã minh họa; MaNV thật lấy từ token đã kết nối.
    id: 'nv-ban-hang',
    label: 'NV bán hàng CN01',
    name: 'Nhân viên bán hàng',
    role: 'NhanVienBanHang',
    MaNV: 423,
    MaCN: 1,
    TenCN: 'FitLife Quận 1',
  },
  {
    id: 'giam-doc',
    label: 'Giám đốc',
    name: 'Phạm Thị Giám',
    role: 'GiamDoc',
    MaNV: 1,
    MaCN: null,
    TenCN: 'Tất cả chi nhánh',
  },
]

export const ACTIVE_PAGE_LABELS = {
  'ban-goi': 'Bán Gói Dịch Vụ',
  'ban-le': 'Bán Lẻ Sản Phẩm',
  'phieu-kho': 'Nhập và Điều Chỉnh Kho',
  'check-in': 'Kiểm Soát Cổng Check-in',
  'hoi-vien': 'Hồ Sơ & Dịch Vụ Hội Viên',
  'pt': 'Lịch Dạy & Chỉ Số PT',
  'bao-cao': 'Báo Cáo & Phân Tích',
  'tai-khoan-nhan-vien': 'Tài khoản nhân viên',
}

// Danh sách tab được phép hiển thị theo từng role trong CSDL
export const ROLE_ALLOWED_PAGES = {
  HoiVien: ['hoi-vien'],
  PT: ['hoi-vien', 'pt'],
  LeTan: ['check-in', 'hoi-vien', 'ban-goi'],
  QuanLy: ['check-in', 'hoi-vien', 'ban-goi', 'bao-cao'],
  NhanVienBanHang: ['ban-le', 'phieu-kho'],
  GiamDoc: ['bao-cao'],
}

const AUTHENTICATED_PAGES = {
  HoiVien: ['hoi-vien'],
  PT: ['pt'],
  LeTan: ['ban-goi', 'check-in'],
  QuanLy: ['bao-cao', 'check-in'],
  NhanVienBanHang: ['ban-le', 'phieu-kho'],
  GiamDoc: ['bao-cao', 'tai-khoan-nhan-vien'],
}

export function getAllowedPages(role, commonAuth = false) {
  return (commonAuth ? AUTHENTICATED_PAGES : ROLE_ALLOWED_PAGES)[role] || []
}

const AppContext = createContext(null)

export function AppProvider({ children, commonAuth = false }) {
  const [demoAccount, setCurrentAccountState] = useState(DEMO_ACCOUNTS[0])
  const session = useHuySession()
  const currentAccount = commonAuth ? session?.account : demoAccount
  const allowedPages = getAllowedPages(currentAccount?.role, commonAuth)
  const [selectedPage, setActivePage] = useState()
  const activePage = allowedPages.includes(selectedPage) ? selectedPage : allowedPages[0]
  const [toasts, setToasts] = useState([])
  const [apiLatency, setApiLatency] = useState(18)

  function setCurrentAccount(nextAccount) {
    setCurrentAccountState(nextAccount)
    const allowed = getAllowedPages(nextAccount?.role)
    setActivePage(prev => (allowed.includes(prev) ? prev : (allowed[0] || 'hoi-vien')))
  }

  function addToast(toast) {
    const id = `${Date.now()}-${Math.random().toString(36).slice(2)}`
    setToasts(prev => [...prev, { id, ...toast }])
    if (!['error', 'warning'].includes(toast.type)) setTimeout(() => setToasts(prev => prev.filter(t => t.id !== id)), 8000)
  }

  function removeToast(id) {
    setToasts(prev => prev.filter(t => t.id !== id))
  }

  return (
    <AppContext.Provider value={{
      currentAccount,
      commonAuth,
      allowedPages,
      setCurrentAccount,
      activePage,
      setActivePage,
      toasts,
      addToast,
      removeToast,
      apiLatency,
      setApiLatency,
    }}>
      {children}
    </AppContext.Provider>
  )
}

export function useApp() {
  const ctx = useContext(AppContext)
  if (!ctx) throw new Error('useApp must be used within AppProvider')
  return ctx
}
