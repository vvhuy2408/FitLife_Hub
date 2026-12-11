import CompactList from '../../components/CompactList'
import React, { useEffect, useState } from 'react'
import { apiRequest } from '../auth-session'

const labels = { LeTan: 'Lễ tân', PT: 'PT', QuanLy: 'Quản lý chi nhánh', NhanVienBanHang: 'Nhân viên bán hàng' }

export default function StaffAccountsPage() {
  const [accounts, setAccounts] = useState(null)
  const [selected, setSelected] = useState(null)
  const [issued, setIssued] = useState(null)
  const [error, setError] = useState('')
  const [pending, setPending] = useState(false)

  useEffect(() => {
    const controller = new AbortController()
    apiRequest('/auth/staff-accounts', { signal: controller.signal })
      .then(({ data }) => { if (!controller.signal.aborted) setAccounts(data) })
      .catch(err => { if (!controller.signal.aborted) setError(err.message) })
    return () => controller.abort()
  }, [])

  async function reset() {
    setPending(true)
    setError('')
    try {
      const { data } = await apiRequest(`/auth/staff-accounts/${encodeURIComponent(selected.username)}/reset-password`,
        { method: 'POST' })
      setIssued({ username: selected.username, password: data.password })
      setSelected(null)
    } catch (err) {
      setError(err.uncertain ? 'Chưa xác nhận được kết quả. Vui lòng kiểm tra trước khi cấp lại lần nữa.' : err.message)
    } finally { setPending(false) }
  }

  return (
    <section className="card max-w-4xl space-y-4 p-5">
      {accounts === null && !error && <p role="status">Đang tải tài khoản nhân viên…</p>}
      {accounts?.length === 0 && <p className="text-sm text-slate-600">Chưa có tài khoản nhân viên.</p>}
      <CompactList items={accounts || []} label="Tìm tài khoản nhân viên" placeholder="Tên nhân viên hoặc tài khoản...">{visibleRows => <>{visibleRows.map(account => (
        <div key={account.username} className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 pb-3">
          <div>
            <div className="font-semibold text-slate-800">{account.HoTen}</div>
            <div className="text-sm text-slate-600">{account.username} · {labels[account.role]} · Mã NV {account.MaNV}</div>
          </div>
          <button type="button" className="btn-secondary" aria-label={`Cấp lại mật khẩu cho ${account.username}`}
            disabled={pending} onClick={() => { setIssued(null); setError(''); setSelected(account) }}>Cấp lại mật khẩu</button>
        </div>
      ))}</>}</CompactList>
      {selected && <div className="rounded-lg border border-slate-200 p-4">
        <p className="mb-3 text-sm text-slate-700">Cấp mật khẩu mới cho <strong>{selected.username}</strong>? Mật khẩu cũ và các phiên đang mở của tài khoản sẽ hết hiệu lực.</p>
        <div className="flex gap-2">
          <button type="button" className="btn-primary" disabled={pending} onClick={reset}>{pending ? 'Đang cấp…' : 'Xác nhận cấp lại'}</button>
          <button type="button" className="btn-secondary" disabled={pending} onClick={() => setSelected(null)}>Hủy</button>
        </div>
      </div>}
      {issued && <div role="status" className="rounded-lg bg-emerald-50 p-4 text-sm text-emerald-900">
        <p>Mật khẩu mới của <strong>{issued.username}</strong></p>
        <code className="mt-1 block select-all text-base">{issued.password}</code>
        <button type="button" className="mt-2 font-semibold hover:underline" onClick={() => setIssued(null)}>Ẩn mật khẩu</button>
      </div>}
      {error && <p role="alert" className="text-sm text-red-700">{error}</p>}
    </section>
  )
}
