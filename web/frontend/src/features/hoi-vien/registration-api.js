import { huyRequest } from '../huy-session'

export const dangKyHoiVien = (body, options) => huyRequest('/hoi-vien', { ...options, method: 'POST', body })
export const timHoSoThe = (lookup, options) => huyRequest(`/hoi-vien?${new URLSearchParams(lookup)}`, options)
export const quanLyThe = (maHV, body, options) => huyRequest(`/hoi-vien/${maHV}/the`, { ...options, method: 'POST', body })
