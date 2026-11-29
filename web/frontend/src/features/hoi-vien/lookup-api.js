import { huyRequest } from '../huy-session'

export const timTheoTen = (hoTen, options) => huyRequest(`/hoi-vien/tim-ten?${new URLSearchParams({ hoTen })}`, options)
export const traCuuHoiVien = (lookup, options) => huyRequest(`/hoi-vien/tra-cuu?${new URLSearchParams(lookup)}`, options)
