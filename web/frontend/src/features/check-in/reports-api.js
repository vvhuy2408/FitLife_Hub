import { huyRequest } from '../huy-session'

export const getAttendance = (filters, options) => huyRequest(`/check-in/theo-gio?${new URLSearchParams(filters)}`, options)
export const getFollowUp = (pages, options) => huyRequest(`/check-in/can-cham-soc?${new URLSearchParams(pages)}`, options)
