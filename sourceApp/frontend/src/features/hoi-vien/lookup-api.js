import { apiRequest } from '../auth-session'

export const timTheoTen = (hoTen, options) => apiRequest(`/hoi-vien/tim-ten?${new URLSearchParams({ hoTen })}`, options)
export const traCuuHoiVien = (lookup, options) => apiRequest(`/hoi-vien/tra-cuu?${new URLSearchParams(lookup)}`, options)
