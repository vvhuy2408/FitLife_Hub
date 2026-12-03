import React from 'react'
import { useApp } from '../context/AppContext'
import TopNavigation from './TopNavigation'
import Header from './Header'
import BanGoiPage from '../features/ban-goi/BanGoiPage'
import BanLePage from '../features/ban-le/BanLePage'
import { NhapDieuChinhKhoTab } from '../features/ban-goi/RetailInventoryTabs'
import CheckInPage from '../features/check-in/CheckInPage'
import HoiVienPage from '../features/hoi-vien/HoiVienPage'
import PtPage from '../features/pt/PtPage'
import BaoCaoPage from '../features/bao-cao/BaoCaoPage'
import StaffAccountsPage from '../features/auth/StaffAccountsPage'

const PAGE_COMPONENTS = {
  'ban-goi':  BanGoiPage,
  'ban-le':   BanLePage,
  'phieu-kho': NhapDieuChinhKhoTab,
  'check-in': CheckInPage,
  'hoi-vien': HoiVienPage,
  'pt':       PtPage,
  'bao-cao':  BaoCaoPage,
  'tai-khoan-nhan-vien': StaffAccountsPage,
}

export default function Layout() {
  const { activePage } = useApp()
  const PageComponent = PAGE_COMPONENTS[activePage] || HoiVienPage

  return (
    <div className="flex flex-col h-screen overflow-hidden bg-bg-main">
      <TopNavigation />
      <div className="flex-1 min-h-0 min-w-0 flex flex-col overflow-hidden">
        <Header />
        <main id="main-content" tabIndex={-1} className="flex-1 min-h-0 min-w-0 overflow-y-auto p-4 md:p-6">
          <PageComponent />
        </main>
      </div>
    </div>
  )
}
