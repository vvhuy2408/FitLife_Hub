import React, { useState } from 'react'
import { useApp } from '../context/AppContext'
import { connectHuy, disconnectHuy, useHuySession, USE_HUY_MOCK } from './huy-session'
export default function HuyConnection({ sessionPath = '/huy/session', useMock = USE_HUY_MOCK }) {
  const { currentAccount, setCurrentAccount, addToast, commonAuth } = useApp()
  const session = useHuySession()
  const [token, setToken] = useState('')
  const [loading, setLoading] = useState(false)
  const connected = session?.account.id === currentAccount.id
  async function connect(event) {
    event.preventDefault(); setLoading(true)
    try { const account = await connectHuy(token.trim(), sessionPath); setCurrentAccount(account); setToken('') }
    catch (e) { addToast({ type: 'error', message: e.message, code: e.code }) }
    finally { setLoading(false) }
  }
  if (commonAuth) return null
  if (useMock) return <div className="card p-3 text-sm text-amber-700">Đang xem dữ liệu minh họa.</div>
  return <div className="card p-4">
    {connected ? <div className="flex items-center justify-between gap-3 text-sm">
      <span>Đã kết nối: <strong>{session.account.name}</strong> · {session.account.label} · {session.account.TenCN}</span>
      <button className="btn-secondary" onClick={disconnectHuy}>Ngắt kết nối</button>
    </div> : <form onSubmit={connect} className="flex flex-wrap items-end gap-3">
      <div className="flex-1 min-w-48"><label className="label" htmlFor="huy-token">Token tài khoản demo</label>
        <input id="huy-token" type="password" autoComplete="off" className="input-field" value={token}
          onChange={e => setToken(e.target.value)} placeholder="Nhập token đã được cấp" disabled={loading} /></div>
      <button type="submit" className="btn-primary" disabled={loading || !token.trim()}>{loading ? 'Đang kết nối...' : 'Kết nối dữ liệu thật'}</button>
    </form>}
  </div>
}
