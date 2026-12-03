import React from 'react'
import { RefreshCw } from 'lucide-react'

export default function RefreshButton({ label = 'Tải lại', loading = false, disabled = false, className = '', type = 'button', ...props }) {
  return <button {...props} type={type} aria-label={label} title={label} aria-busy={loading} disabled={disabled || loading}
    className={`btn-secondary h-10 w-10 p-0 inline-flex items-center justify-center shrink-0 ${className}`}>
    <RefreshCw aria-hidden="true" className={`w-4 h-4 ${loading ? 'animate-spin' : ''}`} />
  </button>
}
