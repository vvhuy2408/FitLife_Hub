import { useSyncExternalStore } from 'react'
import { createHuyClient } from './huy-client.mjs'
export const USE_HUY_MOCK = import.meta.env.VITE_HUY_USE_MOCK === 'true'
let session = null
let generation = 0
const listeners = new Set()
const publish = value => { session = value; listeners.forEach(fn => fn()) }
export const huyRequest = createHuyClient({ baseUrl: import.meta.env.VITE_HUY_API_URL || '/api', getToken: () => session?.token || '' })
export function useHuySession() {
  return useSyncExternalStore(fn => { listeners.add(fn); return () => listeners.delete(fn) }, () => session)
}
export function disconnectHuy() { publish(null) }
export async function connectHuy(token, sessionPath = '/huy/session') {
  const result = await huyRequest(sessionPath, { token })
  const data = result.data
  const account = { ...data, id: `huy-api-${data.role}-${data.MaHV || data.MaNV || data.MaThietBi}`,
    name: data.HoTen, label: data.role === 'HoiVien' ? 'Hội viên' : data.role === 'ThietBi' ? 'Cổng kiểm soát' : data.role }
  publish({ token, account, generation: ++generation })
  return account
}
