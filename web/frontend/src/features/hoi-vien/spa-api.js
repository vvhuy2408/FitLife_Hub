import { huyRequest } from '../huy-session'

export const getSpaServices = options => huyRequest('/spa/dich-vu', options)
export const getSpaTickets = options => huyRequest('/spa/ve', options)
export const getSpaAppointments = (range, options) => huyRequest(`/spa/lich?${new URLSearchParams(range)}`, options)
export const getSpaSlots = (query, options) => huyRequest(`/spa/ca-trong?${new URLSearchParams(query)}`, options)
export const saveSpaAppointment = (body, id) => huyRequest(id ? `/spa/lich/${id}` : '/spa/lich', { method: id ? 'PUT' : 'POST', body })
export const cancelSpaAppointment = id => huyRequest(`/spa/lich/${id}/huy`, { method: 'POST', body: {} })
