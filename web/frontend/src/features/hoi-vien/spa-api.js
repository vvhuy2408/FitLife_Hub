import { apiRequest } from '../auth-session'

export const getSpaServices = options => apiRequest('/spa/dich-vu', options)
export const getSpaTickets = options => apiRequest('/spa/ve', options)
export const getSpaAppointments = (range, options) => apiRequest(`/spa/lich?${new URLSearchParams(range)}`, options)
export const getSpaSlots = (query, options) => apiRequest(`/spa/ca-trong?${new URLSearchParams(query)}`, options)
export const saveSpaAppointment = (body, id) => apiRequest(id ? `/spa/lich/${id}` : '/spa/lich', { method: id ? 'PUT' : 'POST', body })
export const cancelSpaAppointment = id => apiRequest(`/spa/lich/${id}/huy`, { method: 'POST', body: {} })
