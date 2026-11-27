import React, { useState } from 'react'
import { useApp, DEMO_ACCOUNTS, ACTIVE_PAGE_LABELS } from '../context/AppContext'
import Sidebar from './Sidebar'
import Header from './Header'
import BanGoiPage from '../features/ban-goi/BanGoiPage'
import BanLePage from '../features/ban-le/BanLePage'
import CheckInPage from '../features/check-in/CheckInPage'
import HoiVienPage from '../features/hoi-vien/HoiVienPage'
import PtPage from '../features/pt/PtPage'
import BaoCaoPage from '../features/bao-cao/BaoCaoPage'

const PAGE_COMPONENTS = {
  'ban-goi':  BanGoiPage,
  'ban-le':   BanLePage,
  'check-in': CheckInPage,
  'hoi-vien': HoiVienPage,
  'pt':       PtPage,
  'bao-cao':  BaoCaoPage,
}

export default function Layout() {
  const { activePage } = useApp()
  const PageComponent = PAGE_COMPONENTS[activePage] || BanGoiPage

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
