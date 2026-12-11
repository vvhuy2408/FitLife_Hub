import React, { useEffect, useRef, useState } from 'react'
import { Calendar } from 'lucide-react'

export function dateText(value) {
  const match = /^(\d{4})-(\d{2})-(\d{2})/.exec(value || '')
  return match ? `${match[3]}/${match[2]}/${match[1]}` : ''
}

export function parseDateText(text) {
  const match = /^(\d{2})\/(\d{2})\/(\d{4})$/.exec(text)
  if (!match || Number(match[3]) < 1) return ''
  const iso = `${match[3]}-${match[2]}-${match[1]}`
  const date = new Date(`${iso}T00:00:00Z`)
  return Number.isFinite(date.getTime()) && date.toISOString().slice(0, 10) === iso ? iso : ''
}

// Giữ giá trị ISO cho API; phần nhập và phần đọc luôn dùng ngày/tháng/năm.
export default function DateInput({ value = '', onChange, className = 'input-field', min, max, disabled, ...props }) {
  const [draft, setDraft] = useState(() => dateText(value))
  const emitted = useRef(value)
  const picker = useRef(null)
  const textInput = useRef(null)
  useEffect(() => {
    if (value !== emitted.current) { emitted.current = value; setDraft(dateText(value)) }
  }, [value])
  const parsed = parseDateText(draft)
  const invalid = Boolean(draft && (!parsed || (min && parsed < min) || (max && parsed > max)))
  useEffect(() => {
    textInput.current?.setCustomValidity(invalid ? 'Nhập ngày hợp lệ theo dd/mm/yyyy và trong khoảng cho phép.' : '')
  }, [invalid])
  const sizing = className.split(/\s+/).filter(name => /^(?:.*:)?(?:w-|min-w-|max-w-|flex-)/.test(name)).join(' ')
  function change(text, iso, target) {
    setDraft(text)
    const valid = !text || (iso && (!min || iso >= min) && (!max || iso <= max))
    ;(target || textInput.current)?.setCustomValidity?.(valid ? '' : 'Nhập ngày hợp lệ theo dd/mm/yyyy và trong khoảng cho phép.')
    emitted.current = valid ? iso : ''
    onChange?.({ target: { value: emitted.current, name: props.name } })
  }
  return <span className={`relative inline-block align-bottom min-w-0 max-w-full ${sizing}`}>
    <input {...props} ref={textInput} type="text" inputMode="numeric" autoComplete="off" placeholder="dd/mm/yyyy" maxLength={10}
      pattern="[0-9]{2}/[0-9]{2}/[0-9]{4}" title="Ngày/tháng/năm (dd/mm/yyyy)" aria-invalid={invalid || undefined}
      className={`${className} pr-10`} disabled={disabled} value={draft}
      onChange={event => { const raw = event.target.value; const text = /^\d{4}-\d{2}-\d{2}$/.test(raw) ? dateText(raw) : raw; change(text, parseDateText(text), event.target) }} />
    <button type="button" aria-label={`Mở lịch: ${props['aria-label'] || 'chọn ngày'}`} disabled={disabled}
      className="absolute right-1 top-1 h-8 w-8 grid place-items-center rounded text-slate-500 hover:bg-slate-100"
      onClick={() => { try { picker.current?.showPicker() } catch { picker.current?.focus() } }}><Calendar aria-hidden="true" size={16} /></button>
    <input ref={picker} type="date" tabIndex={-1} aria-hidden="true" className="absolute right-0 top-full h-px w-px opacity-0 pointer-events-none"
      value={value} min={min} max={max} disabled={disabled}
      onChange={event => change(dateText(event.target.value), event.target.value)} />
    {invalid && <span role="alert" className="block text-xs text-red-700 mt-1">Nhập ngày hợp lệ theo dd/mm/yyyy.</span>}
  </span>
}
