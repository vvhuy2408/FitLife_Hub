import { apiRequest } from '../auth-session'

export const dangKyHoiVien = (body, options) => apiRequest('/hoi-vien', { ...options, method: 'POST', body })
export const timHoSoThe = (lookup, options) => apiRequest(`/hoi-vien?${new URLSearchParams(lookup)}`, options)
export const quanLyThe = (maHV, body, options) => apiRequest(`/hoi-vien/${maHV}/the`, { ...options, method: 'POST', body })
