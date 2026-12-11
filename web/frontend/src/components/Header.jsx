import React, { useState, useRef, useEffect } from 'react'
import { ChevronDown, Database, User } from 'lucide-react'
import { useApp, DEMO_ACCOUNTS, ACTIVE_PAGE_LABELS } from '../context/AppContext'
import { logout } from '../features/auth-session'

const ROLE_COLORS = {
  LeTan:    'bg-blue-100 text-blue-700',
  HoiVien:  'bg-purple-100 text-purple-700',
  PT:       'bg-orange-100 text-orange-700',
  QuanLy:   'bg-teal-100 text-teal-700',
  GiamDoc:  'bg-rose-100 text-rose-700',
  NhanVienBanHang: 'bg-amber-100 text-amber-800',
}

function DemoAccountControls() {
  const { currentAccount, setCurrentAccount } = useApp()
  const [open, setOpen] = useState(false)
  const ref = useRef(null)

  useEffect(() => {
    function handleClick(e) {
      if (ref.current && !ref.current.contains(e.target)) setOpen(false)
    }
    function handleKey(e) {
      if (e.key === 'Escape' && open) {
        setOpen(false)
        ref.current?.querySelector('button')?.focus()
      }
    }
    document.addEventListener('mousedown', handleClick)
    document.addEventListener('keydown', handleKey)
    return () => {
      document.removeEventListener('mousedown', handleClick)
      document.removeEventListener('keydown', handleKey)
    }
  }, [open])

  return (
    <div className="relative" ref={ref} onBlur={e => {
      if (!e.currentTarget.contains(e.relatedTarget)) setOpen(false)
    }}>
      <button
        type="button"
        aria-expanded={open}
        aria-controls="demo-account-options"
        onClick={() => setOpen(o => !o)}
        className="flex items-center gap-2 rounded-lg px-3 py-1.5 hover:bg-white/10 transition-colors focus-visible:outline-white"
      >
        <div className={`badge ${ROLE_COLORS[currentAccount.role]}`}>
          {currentAccount.role}
        </div>
        <div className="text-left hidden lg:block max-w-40">
          <div className="text-xs font-semibold text-white leading-tight truncate" title={currentAccount.name}>{currentAccount.name}</div>
          <div className="text-xs text-slate-300 truncate">{currentAccount.label}</div>
        </div>
        <ChevronDown className={`w-4 h-4 text-slate-400 transition-transform ${open ? 'rotate-180' : ''}`} />
      </button>

      {open && (
        <div id="demo-account-options" className="absolute right-0 top-full mt-2 w-72 max-w-[calc(100vw-2rem)] max-h-[calc(100dvh-6rem)] overflow-y-auto bg-white rounded-xl shadow-xl border border-slate-200 z-50">
          <div className="px-4 py-3 border-b border-slate-100 text-xs font-semibold text-slate-500 uppercase tracking-wide">
            Chuyển đổi vai trò Demo nhanh
          </div>
          {DEMO_ACCOUNTS.map(acc => (
            <button
              key={acc.id}
              type="button"
              aria-pressed={currentAccount.id === acc.id}
              onClick={() => { setCurrentAccount(acc); setOpen(false) }}
              className={`w-full flex items-center gap-3 px-4 py-3 hover:bg-slate-50 transition-colors text-left
                ${currentAccount.id === acc.id ? 'bg-accent-light' : ''}`}
            >
              <div className={`w-8 h-8 rounded-full flex items-center justify-center shrink-0 ${ROLE_COLORS[acc.role]}`}>
                <User className="w-4 h-4" />
              </div>
              <div>
                <div className="text-sm font-semibold text-slate-700">{acc.name}</div>
                <div className="text-xs text-slate-400">
                  {acc.label}
                  {acc.MaNV ? ` · MaNV: ${acc.MaNV}` : ''}
                  {acc.MaHV ? ` · MaHV: ${acc.MaHV}` : ''}
                  {acc.MaCN ? ` · MaCN: ${acc.MaCN}` : ''}
                </div>
              </div>
              {currentAccount.id === acc.id && (
                <span className="ml-auto text-accent text-xs font-bold">✓</span>
              )}
            </button>
          ))}
        </div>
      )}
    </div>
  )
}

function SessionAccountControls() {
  const { currentAccount } = useApp()
  const [pending, setPending] = useState(false)
  const [error, setError] = useState('')

  async function signOut() {
    setPending(true)
    setError('')
    try { await logout() }
    catch { setError('Chưa xác nhận được đăng xuất. Vui lòng thử lại.') }
    finally { setPending(false) }
  }

  return (
    <div className="relative flex items-center gap-3">
      <div className="flex items-center gap-2 min-w-0">
        <div className="hidden lg:flex w-8 h-8 items-center justify-center rounded-full bg-white/10 shrink-0">
          <User aria-hidden="true" className="w-4 h-4" />
        </div>
        <div className="text-right sm:text-left min-w-0">
          <div className="text-sm font-semibold max-w-28 xl:max-w-40 truncate" title={currentAccount.name}>{currentAccount.name}</div>
          <span className={`badge ${ROLE_COLORS[currentAccount.role]}`}>{currentAccount.label}</span>
        </div>
      </div>
      <button type="button" className="rounded-lg border border-white/20 px-3 py-2 text-sm font-medium whitespace-nowrap hover:bg-white/10 transition-colors disabled:opacity-50 focus-visible:outline-white" onClick={signOut} disabled={pending}>
        {pending ? 'Đang đăng xuất…' : 'Đăng xuất'}
      </button>
      {error && <div role="alert" className="absolute right-0 top-full mt-3 w-72 max-w-[calc(100vw-2rem)] rounded-lg border border-red-200 bg-red-50 p-3 text-sm text-red-800 shadow-lg">{error}</div>}
    </div>
  )
}

export function AccountControls() {
  const { commonAuth } = useApp()
  return commonAuth ? <SessionAccountControls /> : <DemoAccountControls />
}

export default function Header() {
  const { activePage, currentAccount, commonAuth, apiLatency } = useApp()
  return (
    <div className="bg-white border-b border-slate-200 px-4 md:px-6 py-3 flex flex-wrap items-center justify-between gap-3 shrink-0">
      <div className="min-w-0">
        <h1 className="text-lg font-bold text-slate-800 leading-tight">{ACTIVE_PAGE_LABELS[activePage] || 'FitLife Hub'}</h1>
        <p className="text-xs text-slate-500 mt-1">{currentAccount.TenCN}</p>
      </div>
      {!commonAuth && (
        <div className="flex items-center gap-1.5 bg-slate-50 border border-slate-200 rounded-lg px-3 py-1.5 text-xs text-slate-600 font-mono">
          <Database aria-hidden="true" className="w-3.5 h-3.5 text-accent" />
          <span>SQL Server 2022</span>
          <span className="text-slate-400">•</span>
          <span className="text-accent font-semibold">Phản hồi API: {apiLatency} ms</span>
        </div>
      )}
    </div>
  )
}
