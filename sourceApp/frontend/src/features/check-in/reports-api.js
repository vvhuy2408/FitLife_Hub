import { apiRequest } from '../auth-session'

export const getAttendance = (filters, options) => apiRequest(`/check-in/theo-gio?${new URLSearchParams(filters)}`, options)
export const getFollowUp = (pages, options) => apiRequest(`/check-in/can-cham-soc?${new URLSearchParams(pages)}`, options)
