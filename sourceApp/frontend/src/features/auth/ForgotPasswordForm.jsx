import React, { useState } from 'react'
import { apiRequest } from '../auth-session'

export default function ForgotPasswordForm({ initialUsername, onBack }) {
  const [username, setUsername] = useState(initialUsername)
  const [email, setEmail] = useState('')
  const [token, setToken] = useState('')
  const [password, setPassword] = useState('')
  const [confirmation, setConfirmation] = useState('')
  const [pending, setPending] = useState(false)
  const [error, setError] = useState('')

  async function submit(event) {
    event.preventDefault()
    setError('')
    if (token && password !== confirmation) {
      setError('Hai mật khẩu chưa khớp.')
      return
    }
    setPending(true)
    try {
      if (token) {
        await apiRequest('/auth/reset-password', { method: 'POST', body: { username, token, password } })
        onBack(username)
      } else {
        const { data } = await apiRequest('/auth/forgot-password', { method: 'POST', body: { username, email } })
        setToken(data.token)
      }
    } catch (err) {
      if (err.code === 'INVALID_RESET' || err.code === 'ACCOUNT_CHANGED') setToken('')
      setError(err.status === 404 ? 'Email giả lập chưa được bật trên máy chủ này.' : err.message)
    } finally {
      setPending(false)
    }
  }

  return (
    <>
      <h1 className="mb-4 text-xl font-bold text-slate-900">{token ? 'Đặt mật khẩu mới' : 'Quên mật khẩu'}</h1>
      {token ? <p className="mb-4 text-sm text-emerald-700" role="status">
        Đã gửi email giả lập đến {email}. Bạn có thể đặt mật khẩu mới ngay.
      </p> : <p className="mb-4 text-sm text-slate-600">Hội viên nhập email đã lưu trong hồ sơ. Nhân viên liên hệ Giám đốc để được cấp lại mật khẩu.</p>}
      <form className="flex flex-col gap-4" onSubmit={submit}>
        {token ? <>
          <div>
            <label className="label" htmlFor="reset-password">Mật khẩu mới</label>
            <input id="reset-password" className="input-field" type="password" autoComplete="new-password" minLength={8}
              maxLength={128} required disabled={pending} value={password} onChange={event => setPassword(event.target.value)} />
          </div>
          <div>
            <label className="label" htmlFor="confirm-password">Nhập lại mật khẩu mới</label>
            <input id="confirm-password" className="input-field" type="password" autoComplete="new-password" minLength={8}
              maxLength={128} required disabled={pending} value={confirmation} onChange={event => setConfirmation(event.target.value)} />
          </div>
        </> : <>
          <div>
            <label className="label" htmlFor="recover-username">Tên đăng nhập</label>
            <input id="recover-username" className="input-field" autoComplete="username" maxLength={64}
              required disabled={pending} value={username} onChange={event => setUsername(event.target.value)} />
          </div>
          <div>
            <label className="label" htmlFor="recover-email">Email hội viên</label>
            <input id="recover-email" className="input-field" type="email" autoComplete="email" maxLength={100}
              required disabled={pending} value={email} onChange={event => setEmail(event.target.value)} />
          </div>
        </>}
        {error && <p role="alert" className="text-sm text-red-700">{error}</p>}
        <button type="submit" className="btn-primary w-full justify-center" disabled={pending}>
          {pending ? 'Đang xử lý…' : token ? 'Lưu mật khẩu mới' : 'Gửi email giả lập'}
        </button>
      </form>
      <button type="button" className="mt-4 text-sm font-semibold text-emerald-700 hover:underline"
        onClick={() => onBack()} disabled={pending}>Quay lại đăng nhập</button>
    </>
  )
}
