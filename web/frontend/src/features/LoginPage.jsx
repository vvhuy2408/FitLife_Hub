import React, { useState } from 'react'
import { Dumbbell } from 'lucide-react'
import { login } from './auth-session'
import ForgotPasswordForm from './auth/ForgotPasswordForm'

export default function LoginPage() {
  const [username, setUsername] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')
  const [pending, setPending] = useState(false)
  const [recovering, setRecovering] = useState(false)
  const [notice, setNotice] = useState('')

  async function submit(event) {
    event.preventDefault()
    setPending(true)
    setError('')
    try { await login(username, password) }
    catch (e) {
      setError(e.uncertain ? 'Chưa nhận được phản hồi đăng nhập. Tải lại trang để kiểm tra phiên.' : e.message)
      setPassword('')
    } finally { setPending(false) }
  }

  return (
    <main className="min-h-screen grid place-items-center bg-bg-main px-4 py-10">
      <section className="card w-full max-w-sm p-7">
        <div className="mb-5 flex items-center gap-3 font-bold text-slate-700">
          <span className="rounded-lg bg-accent p-2 text-white"><Dumbbell size={20} /></span>
          FitLife Hub
        </div>
        {recovering ? <ForgotPasswordForm initialUsername={username} onBack={changedUsername => {
          setRecovering(false)
          if (changedUsername) {
            setUsername(changedUsername)
            setNotice('Đã đặt lại mật khẩu. Hãy đăng nhập bằng mật khẩu mới.')
          }
        }} /> : <>
        <h1 className="mb-5 text-xl font-bold text-slate-900">Đăng nhập</h1>
        {notice && <p role="status" className="mb-4 text-sm text-emerald-700">{notice}</p>}
        <form className="flex flex-col gap-4" onSubmit={submit}>
          <div>
            <label className="label" htmlFor="login-username">Tên đăng nhập</label>
            <input id="login-username" className="input-field" autoComplete="username" required maxLength={64}
              value={username} onChange={e => setUsername(e.target.value)} disabled={pending} />
          </div>
          <div>
            <label className="label" htmlFor="login-password">Mật khẩu</label>
            <input id="login-password" className="input-field" type="password" autoComplete="current-password" required maxLength={128}
              value={password} onChange={e => setPassword(e.target.value)} disabled={pending} />
          </div>
          {error && <p role="alert" className="text-sm text-red-700">{error}</p>}
          <button type="submit" className="btn-primary w-full justify-center" disabled={pending}>
            {pending ? 'Đang đăng nhập…' : 'Đăng nhập'}
          </button>
        </form>
        <button type="button" className="mt-4 text-sm font-semibold text-emerald-700 hover:underline" disabled={pending}
          onClick={() => { setPassword(''); setError(''); setNotice(''); setRecovering(true) }}>Quên mật khẩu?</button>
        </>}
      </section>
    </main>
  )
}
