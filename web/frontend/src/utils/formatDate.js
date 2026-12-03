export function formatDate(value, fallback = '—') {
  if (!value) return fallback
  const date = String(value).slice(0, 10)
  const iso = /^(\d{4})-(\d{2})-(\d{2})$/.exec(date)
  return iso ? `${iso[3]}/${iso[2]}/${iso[1]}` : date
}

// API fields ending in VN already contain Vietnam wall time; do not shift them again.
export function formatDateTime(value, fallback = '—') {
  if (!value) return fallback
  const time = String(value).match(/[T ](\d{2}:\d{2})/)
  return `${formatDate(value, fallback)}${time ? ` ${time[1]}` : ''}`
}
