import React from 'react'
import {
  ShoppingCart, ShoppingBag, ClipboardPlus, QrCode, Users, Dumbbell,
  BarChart3, ChevronRight, KeyRound
} from 'lucide-react'
import { useApp } from '../context/AppContext'

const NAV_ITEMS = [
  {
    id: 'check-in',
    label: 'Kiểm Soát Cổng (KB1)',
    icon: QrCode,
    desc: 'Huy',
  },
  {
    id: 'hoi-vien',
    label: 'Hội Viên (KB2 & KB7)',
    icon: Users,
    desc: 'Huy & Vỹ',
  },
  {
    id: 'ban-goi',
    label: 'Bán Gói Dịch Vụ (KB3)',
    icon: ShoppingCart,
    desc: 'Quyên',
  },
  {
    id: 'ban-le',
    label: 'Bán Lẻ Sản Phẩm (CN11)',
    icon: ShoppingBag,
    desc: 'Quyên',
  },
  {
    id: 'phieu-kho',
    label: 'Phiếu Kho (CN17)',
    icon: ClipboardPlus,
    desc: 'Dữ liệu mẫu',
  },
  {
    id: 'pt',
    label: 'Lịch Dạy PT (KB6)',
    icon: Dumbbell,
    desc: 'Vỹ',
  },
  {
    id: 'bao-cao',
    label: 'Báo Cáo & Phân Tích (KB4,5,8)',
    icon: BarChart3,
    desc: 'Mỹ',
  },
  {
    id: 'tai-khoan-nhan-vien',
    label: 'Tài khoản nhân viên',
    icon: KeyRound,
  },
]

export default function Sidebar() {
  const { activePage, setActivePage, currentAccount, allowedPages } = useApp()
  const visibleItems = NAV_ITEMS.filter(item => allowedPages.includes(item.id))

  return (
    <aside className="w-64 bg-sidebar flex flex-col shrink-0 overflow-hidden">
      {/* Logo */}
      <div className="flex items-center gap-3 px-5 py-5 border-b border-white/10">
        <div className="w-9 h-9 bg-accent rounded-lg flex items-center justify-center shrink-0">
          <Dumbbell className="w-5 h-5 text-white" />
        </div>
        <div>
          <div className="text-white font-bold text-base leading-tight">FitLife Hub</div>
          <div className="text-slate-400 text-xs">Chuỗi 12 Chi Nhánh</div>
        </div>
      </div>

      {/* Nav */}
      <nav className="flex-1 py-4 px-3 overflow-y-auto">
        <div className="text-slate-500 text-xs font-semibold uppercase tracking-widest px-2 mb-2">
          Chức năng
        </div>
        {visibleItems.map(item => {
          const Icon = item.icon
          const isActive = activePage === item.id

          return (
            <button
              key={item.id}
              onClick={() => setActivePage(item.id)}
              className={`w-full flex items-center gap-3 px-3 py-2.5 rounded-lg mb-1 text-left transition-all group
                ${isActive
                  ? 'bg-accent text-white'
                  : 'text-slate-300 hover:bg-white/10 hover:text-white'
                }`}
            >
              <Icon className={`w-4 h-4 shrink-0 ${isActive ? 'text-white' : ''}`} />
              <div className="flex-1 min-w-0">
                <div className="text-sm font-medium truncate">{item.label}</div>
                {item.desc && <div className={`text-xs truncate ${isActive ? 'text-emerald-100' : 'text-slate-500'}`}>
                  {item.desc}
                </div>}
              </div>
              {isActive && <ChevronRight className="w-4 h-4 shrink-0" />}
            </button>
          )
        })}
      </nav>

      {/* Current account info */}
      <div className="px-4 py-4 border-t border-white/10">
        <div className="text-xs text-slate-400 mb-1">Phiên đăng nhập</div>
        <div className="text-sm text-white font-semibold truncate">{currentAccount.name}</div>
        <div className="text-xs text-slate-400">{currentAccount.label}</div>
      </div>
    </aside>
  )
}
