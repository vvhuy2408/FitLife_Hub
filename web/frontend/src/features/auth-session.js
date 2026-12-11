import { useSyncExternalStore } from 'react'
import { createApiClient } from './api-client.mjs'
import { USE_COMMON_AUTH } from './auth-mode'
// Tương thích cấu hình token của các bản demo cũ.
const mockMode = import.meta.env.VITE_API_USE_MOCK ?? import.meta.env.VITE_HUY_USE_MOCK
const baseUrl = (import.meta.env.VITE_API_URL ?? import.meta.env.VITE_HUY_API_URL) || '/api'
export const USE_API_MOCK = !USE_COMMON_AUTH && mockMode === 'true'
let session = null
let generation = 0
const listeners = new Set()
const publish = value => { session = value; listeners.forEach(fn => fn()) }
const clientRequest = createApiClient({ baseUrl: USE_COMMON_AUTH ? '/api' : baseUrl,
  getToken: () => session?.token || '' })
export async function apiRequest(path, options) {
  const activeSession = session
  try { return await clientRequest(path, options) }
  catch (error) {
    if (error.status === 401 && error.code === 'UNAUTHENTICATED' &&
        activeSession?.browser && activeSession === session) publish(null)
    throw error
  }
}
export function useAuthSession() {
  return useSyncExternalStore(fn => { listeners.add(fn); return () => listeners.delete(fn) }, () => session)
}
export function disconnectToken() { publish(null) }

const ROLE_LABELS = {
  HoiVien: 'Hội viên', LeTan: 'Lễ tân', PT: 'Huấn luyện viên PT', QuanLy: 'Quản lý chi nhánh',
  GiamDoc: 'Giám đốc', NhanVienBanHang: 'Nhân viên bán hàng', ThietBi: 'Cổng kiểm soát',
}
function toAccount(data) {
  return { ...data, id: `api-${data.role}-${data.MaHV || data.MaNV || data.MaThietBi}`,
    name: data.HoTen, label: ROLE_LABELS[data.role] ?? data.role }
}

export async function restoreLogin(signal) {
  try {
    const { data } = await clientRequest('/auth/me', { signal })
    if (!signal.aborted) publish({ browser: true, account: toAccount(data), generation: ++generation })
  } catch (error) {
    if (error.status !== 401) throw error
  }
}

export async function login(username, password) {
  const { data } = await clientRequest('/auth/login', { method: 'POST', body: { username, password } })
  publish({ browser: true, account: toAccount(data), generation: ++generation })
}

export async function logout() {
  await clientRequest('/auth/logout', { method: 'POST' })
  publish(null)
}

export async function connectToken(token, sessionPath = '/identity/session') {
  const { data } = await apiRequest(sessionPath, { token })
  const account = toAccount(data)
  publish({ token, account, generation: ++generation })
  return account
}
