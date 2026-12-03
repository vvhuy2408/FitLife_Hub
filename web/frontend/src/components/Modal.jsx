import React, { useEffect, useId, useRef } from 'react'
import { X } from 'lucide-react'

const openDialogs = []
let originalOverflow = ''

export default function Modal({ open, onClose, title, children, size = 'md', busy = false }) {
  const panelRef = useRef(null)
  const titleId = useId()
  const closeRef = useRef(onClose)
  const busyRef = useRef(busy)
  closeRef.current = onClose
  busyRef.current = busy
  useEffect(() => {
    const panel = panelRef.current
    if (!open || !panel) return
    const previousFocus = document.activeElement
    if (!openDialogs.length) originalOverflow = document.body.style.overflow
    openDialogs.push(panel)
    document.body.style.overflow = 'hidden'
    const focusable = () => [...panel.querySelectorAll('button, input, select, textarea, a[href], [tabindex]')]
      .filter(el => !el.disabled && el.tabIndex >= 0 && el.getClientRects().length)
    ;(focusable()[0] || panel).focus()
    function keydown(event) {
      if (openDialogs.at(-1) !== panel) return
      if (event.key === 'Escape') {
        event.preventDefault()
        event.stopPropagation()
        if (!busyRef.current) closeRef.current()
      }
      if (event.key === 'Tab') {
        const targets = focusable()
        const first = targets[0], last = targets.at(-1)
        if (!first) { event.preventDefault(); panel.focus(); return }
        if (!panel.contains(document.activeElement) || (event.shiftKey ? document.activeElement === first : document.activeElement === last)) {
          event.preventDefault()
          ;(event.shiftKey ? last : first).focus()
        }
      }
    }
    document.addEventListener('keydown', keydown, true)
    return () => {
      document.removeEventListener('keydown', keydown, true)
      openDialogs.splice(openDialogs.indexOf(panel), 1)
      if (!openDialogs.length) document.body.style.overflow = originalOverflow
      if (previousFocus?.isConnected) previousFocus.focus()
    }
  }, [open])

  if (!open) return null

  const widths = { sm: 'max-w-sm', md: 'max-w-lg', lg: 'max-w-2xl', xl: 'max-w-4xl' }

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
      <div className="absolute inset-0 bg-black/40 backdrop-blur-sm" onClick={() => { if (!busy) onClose() }} aria-hidden="true" />
      <div ref={panelRef} role="dialog" aria-modal="true" aria-labelledby={titleId} aria-busy={busy} tabIndex={-1} className={`relative bg-white rounded-2xl shadow-2xl w-full ${widths[size]} max-h-[90vh] overflow-y-auto`}>
        <div className="flex items-center justify-between px-6 py-4 border-b border-slate-100">
          <h2 id={titleId} className="text-base font-bold text-slate-800">{title}</h2>
          <button type="button" aria-label="Đóng hộp thoại" disabled={busy} onClick={onClose} className="p-2 rounded-lg hover:bg-slate-100 transition-colors">
            <X className="w-5 h-5 text-slate-500" />
          </button>
        </div>
        <div className="p-6">{children}</div>
      </div>
    </div>
  )
}
