import React from 'react'
import {
  ShoppingCart, ShoppingBag, ClipboardPlus, QrCode, Users, Dumbbell,
  BarChart3, KeyRound
} from 'lucide-react'
import { useApp } from '../context/AppContext'
import { AccountControls } from './Header'

const NAV_ITEMS = [
  {
    id: 'check-in',
    label: 'Kiểm Soát Cổng',
    icon: QrCode,
  },
  {
    id: 'hoi-vien',
    label: 'Hội Viên',
    icon: Users,
  },
  {
    id: 'ban-goi',
    label: 'Bán Gói Dịch Vụ',
    icon: ShoppingCart,
  },
  {
    id: 'ban-le',
    label: 'Bán Lẻ Sản Phẩm',
    icon: ShoppingBag,
  },
  {
    id: 'phieu-kho',
    label: 'Phiếu Kho',
    icon: ClipboardPlus,
  },
  {
    id: 'pt',
    label: 'Lịch Dạy PT',
    icon: Dumbbell,
  },
  {
    id: 'bao-cao',
    label: 'Báo Cáo & Phân Tích',
    icon: BarChart3,
  },
  {
    id: 'tai-khoan-nhan-vien',
    label: 'Tài khoản nhân viên',
    icon: KeyRound,
  },
]

export default function TopNavigation() {
  const { activePage, setActivePage, allowedPages } = useApp()
  const visibleItems = NAV_ITEMS.filter(item => allowedPages.includes(item.id))

  return (
    <header data-testid="top-navigation" className="bg-sidebar text-white flex flex-wrap items-center gap-x-4 gap-y-2 px-4 py-3 md:px-6 shrink-0 relative z-20">
      <a href="#main-content" className="sr-only focus:not-sr-only focus:absolute focus:left-4 focus:top-2 focus:z-50 focus:bg-white focus:text-slate-900 focus:px-4 focus:py-2 focus:rounded-lg">
        Đến nội dung chính
      </a>
      <div className="flex items-center gap-2.5 shrink-0" aria-label="FitLife Hub">
        <div className="w-8 h-8 bg-accent rounded-lg flex items-center justify-center shrink-0">
          <Dumbbell aria-hidden="true" className="w-5 h-5 text-white" />
        </div>
        <span className="font-bold text-base whitespace-nowrap">FitLife Hub</span>
      </div>

      <nav aria-label="Chức năng chính" className="order-3 basis-full min-w-0 flex items-center gap-1 overflow-x-auto p-1 -m-1 md:order-none md:basis-auto md:flex-1">
        {visibleItems.map(item => {
          const Icon = item.icon
          const isActive = activePage === item.id

          return (
            <button
              key={item.id}
              type="button"
              aria-current={isActive ? 'page' : undefined}
              onClick={() => setActivePage(item.id)}
              className={`shrink-0 flex items-center gap-2 px-3 py-2 rounded-lg text-sm font-medium whitespace-nowrap transition-colors focus-visible:outline-white
                ${isActive
                  ? 'bg-accent text-white'
                  : 'text-slate-300 hover:bg-white/10 hover:text-white'
                }`}
            >
              <Icon aria-hidden="true" className="w-4 h-4 shrink-0" />
              <span>{item.label}</span>
            </button>
          )
        })}
      </nav>

      <div className="ml-auto shrink-0">
        <AccountControls />
      </div>
    </header>
  )
}
