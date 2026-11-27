import { useSyncExternalStore } from 'react'
import { createHuyClient } from './huy-client.mjs'
import { USE_COMMON_AUTH } from './auth-mode'
export const USE_HUY_MOCK = !USE_COMMON_AUTH && import.meta.env.VITE_HUY_USE_MOCK === 'true'
let session = null
let generation = 0
const listeners = new Set()
const publish = value => { session = value; listeners.forEach(fn => fn()) }
const apiRequest = createHuyClient({ baseUrl: USE_COMMON_AUTH ? '/api' : import.meta.env.VITE_HUY_API_URL || '/api',
  getToken: () => session?.token || '' })
export async function huyRequest(path, options) {
  const activeSession = session
  try { return await apiRequest(path, options) }
  catch (error) {
    if (error.status === 401 && error.code === 'UNAUTHENTICATED' &&
        activeSession?.browser && activeSession === session) publish(null)
    throw error
  }
}
export function useHuySession() {
  return useSyncExternalStore(fn => { listeners.add(fn); return () => listeners.delete(fn) }, () => session)
}
export function disconnectHuy() { publish(null) }

const ROLE_LABELS = {
  HoiVien: 'Hội viên', LeTan: 'Lễ tân', PT: 'Huấn luyện viên PT', QuanLy: 'Quản lý chi nhánh',
  GiamDoc: 'Giám đốc', NhanVienBanHang: 'Nhân viên bán hàng', ThietBi: 'Cổng kiểm soát',
}
function toAccount(data) {
  return { ...data, id: `huy-api-${data.role}-${data.MaHV || data.MaNV || data.MaThietBi}`,
    name: data.HoTen, label: ROLE_LABELS[data.role] ?? data.role }
}

export async function restoreLogin(signal) {
  try {
    const { data } = await apiRequest('/auth/me', { signal })
    if (!signal.aborted) publish({ browser: true, account: toAccount(data), generation: ++generation })
  } catch (error) {
    if (error.status !== 401) throw error
  }
}

export async function login(username, password) {
  const { data } = await apiRequest('/auth/login', { method: 'POST', body: { username, password } })
  publish({ browser: true, account: toAccount(data), generation: ++generation })
}

export async function logout() {
  await apiRequest('/auth/logout', { method: 'POST' })
  publish(null)
}

export async function connectHuy(token, sessionPath = '/huy/session') {
  const { data } = await huyRequest(sessionPath, { token })
  const account = toAccount(data)
  publish({ token, account, generation: ++generation })
  return account
}
