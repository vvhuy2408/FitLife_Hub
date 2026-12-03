import React from 'react'
import { CheckCircle, XCircle, AlertTriangle, Info, X } from 'lucide-react'
import { useApp } from '../context/AppContext'

const ICONS = {
  success: <CheckCircle className="w-5 h-5 text-emerald-500" />,
  error:   <XCircle className="w-5 h-5 text-red-500" />,
  warning: <AlertTriangle className="w-5 h-5 text-amber-500" />,
  info:    <Info className="w-5 h-5 text-blue-500" />,
}

const BG = {
  success: 'bg-emerald-50 border-emerald-200',
  error:   'bg-red-50 border-red-200',
  warning: 'bg-amber-50 border-amber-200',
  info:    'bg-blue-50 border-blue-200',
}

export default function ToastContainer() {
  const { toasts, removeToast } = useApp()

  if (!toasts.length) return null

  return (
    <div className="fixed top-4 right-4 z-50 flex flex-col gap-2 w-96 max-w-full">
      {toasts.map(toast => (
        <div key={toast.id}
          role={toast.type === 'error' || toast.type === 'warning' ? 'alert' : 'status'} aria-atomic="true"
          className={`flex items-start gap-3 p-4 rounded-xl border shadow-lg ${BG[toast.type] || BG.info}`}
        >
          <div className="mt-0.5 shrink-0">{ICONS[toast.type] || ICONS.info}</div>
          <div className="flex-1 min-w-0">
            {toast.title && <p className="text-sm font-semibold text-slate-800">{toast.title}</p>}
            <p className="text-sm text-slate-600">{toast.message}</p>
            {toast.code && (
              <p className="text-xs text-slate-400 mt-1 font-mono">Mã lỗi: {toast.code}</p>
            )}
          </div>
          <button type="button" aria-label="Đóng thông báo" onClick={() => removeToast(toast.id)}
            className="shrink-0 text-slate-400 hover:text-slate-700 transition-colors">
            <X className="w-4 h-4" />
          </button>
        </div>
      ))}
    </div>
  )
}
