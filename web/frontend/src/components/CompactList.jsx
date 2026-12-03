import React, { useEffect, useState } from 'react'
import { Search, ChevronDown, ChevronUp } from 'lucide-react'
import { displayLabel } from '../utils/displayLabel'

const normalize = value => String(value ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase().replace(/(\d{2})\/(\d{2})\/(\d{4})/g, '$3-$2-$1').trim()
const rowText = row => Object.values(row).filter(value => value !== null && typeof value !== 'object').flatMap(value => [value, displayLabel(value)]).join(' ')

export default function CompactList({ items, label, placeholder = 'Nhập từ khóa để tìm...', searchText = rowText, initialCount = 5, alwaysSearch = false, children }) {
  const [query, setQuery] = useState('')
  const [expanded, setExpanded] = useState(false)
  const [count, setCount] = useState(initialCount)
  useEffect(() => { setQuery(''); setExpanded(false); setCount(initialCount) }, [items, initialCount])
  const terms = normalize(query).split(/\s+/).filter(Boolean)
  const matched = terms.length ? items.filter(item => { const value = normalize(searchText(item)); return terms.every(term => value.includes(term)) }) : items
  const visible = matched.slice(0, expanded ? count : initialCount)
  const canSearch = alwaysSearch || items.length > initialCount || query !== ''
  return <div className="space-y-3 min-w-0">
    {canSearch && <div className="flex flex-wrap items-center justify-between gap-2">
      <label className="block w-full sm:max-w-sm"><span className="sr-only">{label}</span><span className="relative block"><Search aria-hidden="true" className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400" /><input type="search" aria-label={label} className="input-field pl-9" placeholder={placeholder} value={query} onChange={event => { setQuery(event.target.value); setExpanded(false) }} /></span></label>
      <span className="text-xs text-slate-500" role="status">Hiển thị {visible.length}/{matched.length} kết quả</span>
    </div>}
    {children(visible, matched)}
    {query && matched.length === 0 && <p className="text-sm text-slate-500">Không tìm thấy kết quả phù hợp.</p>}
    <div className="flex flex-wrap gap-4">
      {visible.length < matched.length && <button type="button" aria-label={`${label}: Xem thêm`} aria-expanded={expanded} className="inline-flex items-center gap-1 text-sm font-semibold text-accent py-1" onClick={() => { setExpanded(true); setCount(value => Math.min(matched.length, (expanded ? value : initialCount) + 20)) }}><ChevronDown aria-hidden="true" className="w-4 h-4" />{expanded ? 'Xem thêm 20 dòng' : 'Xem thêm'}</button>}
      {expanded && <button type="button" aria-label={`${label}: Thu gọn`} className="inline-flex items-center gap-1 text-sm font-semibold text-accent py-1" onClick={() => { setExpanded(false); setCount(initialCount) }}><ChevronUp aria-hidden="true" className="w-4 h-4" />Thu gọn</button>}
    </div>
  </div>
}
