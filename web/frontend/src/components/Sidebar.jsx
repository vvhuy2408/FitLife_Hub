import React from 'react'
import {
  ShoppingCart, ShoppingBag, QrCode, Users, Dumbbell,
  BarChart3, ChevronRight
} from 'lucide-react'
import { useApp } from '../context/AppContext'

const NAV_ITEMS = [
  {
    id: 'check-in',
    label: 'Kiểm Soát Cổng (KB1)',
    icon: QrCode,
    roles: ['LeTan', 'QuanLy', 'GiamDoc'],
    desc: 'Huy',
  },
  {
    id: 'hoi-vien',
    label: 'Hội Viên (KB2 & KB7)',
    icon: Users,
    roles: ['HoiVien', 'LeTan', 'QuanLy', 'GiamDoc'],
    desc: 'Huy & Vỹ',
  },
  {
    id: 'ban-goi',
    label: 'Bán Gói Dịch Vụ (KB3)',
    icon: ShoppingCart,
    roles: ['LeTan', 'QuanLy', 'GiamDoc'],
    desc: 'Quyên',
  },
  {
    id: 'ban-le',
    label: 'Bán Lẻ Sản Phẩm (CN11)',
    icon: ShoppingBag,
    roles: ['NhanVienBanHang'],
    desc: 'Quyên',
  },
  {
    id: 'pt',
    label: 'Lịch Dạy PT (KB6)',
    icon: Dumbbell,
    roles: ['PT', 'QuanLy', 'GiamDoc'],
    desc: 'Vỹ',
  },
  {
    id: 'bao-cao',
    label: 'Báo Cáo & Phân Tích (KB4,5,8)',
    icon: BarChart3,
    roles: ['QuanLy', 'GiamDoc'],
    desc: 'Mỹ',
  },
]

export default function Sidebar() {
  const { activePage, setActivePage, currentAccount } = useApp()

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
        {NAV_ITEMS.map(item => {
          const Icon = item.icon
          const isActive = activePage === item.id
          const isAllowed = item.roles.includes(currentAccount.role)

          return (
            <button
              key={item.id}
              onClick={() => setActivePage(item.id)}
              className={`w-full flex items-center gap-3 px-3 py-2.5 rounded-lg mb-1 text-left transition-all group
                ${isActive
                  ? 'bg-accent text-white'
                  : isAllowed
                    ? 'text-slate-300 hover:bg-white/10 hover:text-white'
                    : 'text-slate-600 hover:bg-white/5 hover:text-slate-400'
                }`}
            >
              <Icon className={`w-4 h-4 shrink-0 ${isActive ? 'text-white' : ''}`} />
              <div className="flex-1 min-w-0">
                <div className="text-sm font-medium truncate">{item.label}</div>
                <div className={`text-xs truncate ${isActive ? 'text-emerald-100' : 'text-slate-500'}`}>
                  {item.desc} {!isAllowed && '(demo)'}
                </div>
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
