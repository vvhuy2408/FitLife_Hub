import React, { createContext, useContext, useState } from 'react'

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
  'ban-goi': 'Bán Gói Dịch Vụ (KB3)',
  'ban-le': 'Bán Lẻ Sản Phẩm (CN11)',
  'check-in': 'Kiểm Soát Cổng Check-in (KB1)',
  'hoi-vien': 'Hồ Sơ & Dịch Vụ Hội Viên (KB2 & KB7)',
  'pt': 'Lịch Dạy & Chỉ Số PT (KB6)',
  'bao-cao': 'Báo Cáo & Phân Tích (KB4, KB5, KB8)',
}

const AppContext = createContext(null)

export function AppProvider({ children }) {
  const [currentAccount, setCurrentAccount] = useState(DEMO_ACCOUNTS[0])
  const [activePage, setActivePage] = useState('ban-goi')
  const [toasts, setToasts] = useState([])
  const [apiLatency, setApiLatency] = useState(18)

  function addToast(toast) {
    const id = Date.now()
    setToasts(prev => [...prev, { id, ...toast }])
    setTimeout(() => setToasts(prev => prev.filter(t => t.id !== id)), 5000)
  }

  function removeToast(id) {
    setToasts(prev => prev.filter(t => t.id !== id))
  }

  return (
    <AppContext.Provider value={{
      currentAccount,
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
