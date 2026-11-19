import React, { useMemo, useState } from 'react';
import { createPtApi } from './api.js';
import { PtModule } from './PtModule.jsx';

/** Local demonstration harness. The shared application can embed PtModule directly. */
export default function App() {
  const [credential, setCredential] = useState('');
  const [session, setSession] = useState(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const api = useMemo(() => createPtApi({ token: session?.token }), [session?.token]);

  async function signIn(event) {
    event.preventDefault();
    setBusy(true); setError('');
    try {
      const token = credential.trim();
      const principal = await createPtApi({ token }).get('/session');
      setSession({ token, principal }); setCredential('');
    } catch (failure) { setError(failure.message); }
    finally { setBusy(false); }
  }

  if (session) return <PtModule api={api} principal={session.principal} onSignOut={() => setSession(null)} />;

  return <div className="flh-pt flh-login-page">
    <div className="flh-login-story">
      <a className="flh-brand" href="/" aria-label="FitLife Hub"><span className="flh-brand-mark">F<span>H</span></span><span>FITLIFE <strong>HUB</strong></span></a>
      <div className="flh-login-copy"><span className="flh-eyebrow">TẬP LUYỆN CÙNG HUẤN LUYỆN VIÊN</span>
        <h1>Mỗi buổi tập.<br /><em>Một bước tiến.</em></h1>
        <p>Chọn lịch phù hợp, theo dõi từng buổi tập và lưu lại những thay đổi của cơ thể.</p>
        <div className="flh-story-line"><span>Đặt lịch</span><i /><span>Tập luyện</span><i /><span>Theo dõi</span></div>
      </div><span className="flh-login-foot">FITLIFE HUB · PERSONAL TRAINING</span>
    </div>
    <main className="flh-login-panel"><div className="flh-login-form-wrap">
      <span className="flh-kicker">KHÔNG GIAN TẬP LUYỆN</span><h2>Chào mừng trở lại</h2>
      <p className="flh-muted">Dùng mã truy cập của tài khoản thử được nhóm cung cấp.</p>
      <form onSubmit={signIn} className="flh-form">
        <label htmlFor="demo-token">Mã truy cập demo</label>
        <input id="demo-token" name="token" type="password" autoComplete="off" value={credential} onChange={e => setCredential(e.target.value)} required disabled={busy} autoFocus />
        {error && <div className="flh-alert flh-alert-error" role="alert">{error}</div>}
        <button className="flh-button flh-button-primary flh-button-wide" disabled={busy || !credential.trim()}>{busy ? 'Đang xác thực…' : 'Vào không gian tập luyện'}</button>
      </form><p className="flh-login-note">Quyền hội viên hoặc PT được xác định theo tài khoản của bạn.</p>
    </div></main>
  </div>;
}
