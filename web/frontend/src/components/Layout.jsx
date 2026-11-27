import React from 'react'
import { useApp, getAllowedPages } from '../context/AppContext'
import Sidebar from './Sidebar'
import Header from './Header'
import BanGoiPage from '../features/ban-goi/BanGoiPage'
import BanLePage from '../features/ban-le/BanLePage'
import { NhapDieuChinhKhoTab } from '../features/ban-goi/RetailInventoryTabs'
import CheckInPage from '../features/check-in/CheckInPage'
import HoiVienPage from '../features/hoi-vien/HoiVienPage'
import PtPage from '../features/pt/PtPage'
import BaoCaoPage from '../features/bao-cao/BaoCaoPage'

const PAGE_COMPONENTS = {
  'ban-goi':  BanGoiPage,
  'ban-le':   BanLePage,
  'phieu-kho': NhapDieuChinhKhoTab,
  'check-in': CheckInPage,
  'hoi-vien': HoiVienPage,
  'pt':       PtPage,
  'bao-cao':  BaoCaoPage,
}

export default function Layout() {
  const { activePage, currentAccount } = useApp()
  const allowedPages = getAllowedPages(currentAccount.role)
  const resolvedPage = allowedPages.includes(activePage) ? activePage : (allowedPages[0] || 'hoi-vien')
  const PageComponent = PAGE_COMPONENTS[resolvedPage] || HoiVienPage

  return (
    <div className="flex h-screen overflow-hidden bg-bg-main">
      <Sidebar />
      <div className="flex-1 flex flex-col overflow-hidden">
        <Header />
        <main className="flex-1 overflow-y-auto p-6">
          <PageComponent />
        </main>
      </div>
    </div>
  )
}
