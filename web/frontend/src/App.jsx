import React, { useEffect, useState } from 'react'
import { AppProvider, useApp } from './context/AppContext'
import Layout from './components/Layout'
import ToastContainer from './components/ToastContainer'
import { USE_COMMON_AUTH } from './features/auth-mode'
import { restoreLogin } from './features/auth-session'
import LoginPage from './features/LoginPage'

function AuthGate() {
  const { currentAccount } = useApp()
  const [status, setStatus] = useState('loading')
  const [attempt, setAttempt] = useState(0)

  useEffect(() => {
    const controller = new AbortController()
    restoreLogin(controller.signal)
      .then(() => { if (!controller.signal.aborted) setStatus('ready') })
      .catch(() => { if (!controller.signal.aborted) setStatus('error') })
    return () => controller.abort()
  }, [attempt])

  if (status !== 'ready') {
    return (
      <main className="min-h-screen grid place-items-center bg-bg-main px-4">
        {status === 'loading' ? <p role="status">Đang kiểm tra phiên đăng nhập…</p> : (
          <div className="card p-5">
            <p className="mb-4" role="alert">Chưa kiểm tra được phiên đăng nhập. Hãy kiểm tra backend.</p>
            <button className="btn-primary" onClick={() => { setStatus('loading'); setAttempt(n => n + 1) }}>Thử lại</button>
          </div>
        )}
      </main>
    )
  }
  return currentAccount ? <Layout key={currentAccount.id} /> : <LoginPage />
}

export default function App() {
  return (
    <AppProvider commonAuth={USE_COMMON_AUTH}>
      {USE_COMMON_AUTH ? <AuthGate /> : <Layout />}
      <ToastContainer />
    </AppProvider>
  )
}
