import { randomBytes } from 'node:crypto';
import { Router, json } from 'express';
import { hashToken } from '../../middleware/auth.mjs';
import { ApiError } from '../../utils/api-errors.mjs';
import { normalizeUsername, validateAccounts, verifyPassword } from './accounts.mjs';
import { mountPasswordRoutes } from './password-routes.mjs';

const cookieName = 'fitlife_session';
const safeMethods = new Set(['GET', 'HEAD', 'OPTIONS']);
const unauthorized = () => new ApiError(401, 'UNAUTHENTICATED', 'Phiên đăng nhập đã hết hoặc bạn chưa đăng nhập.');

function cookieToken(req) {
  const match = /(?:^|;\s*)fitlife_session=([A-Za-z0-9_-]{43})(?:;|$)/.exec(req.get('Cookie') || '');
  return match?.[1];
}

export function createBrowserSession({ accounts, repository, origin = 'http://127.0.0.1:5173',
  ttlMinutes = 120, secure = false, demoMail = false, persistPassword }) {
  const users = validateAccounts(accounts);
  const url = new URL(origin);
  const loopback = ['localhost', '127.0.0.1', '[::1]'].includes(url.hostname);
  if (url.origin !== origin || !/^https?:\/\//.test(origin) ||
      !Number.isInteger(ttlMinutes) || ttlMinutes < 1 || ttlMinutes > 1440 ||
      (secure ? url.protocol !== 'https:' : !loopback) || (demoMail && !loopback)) {
    throw new Error('Cấu hình phiên đăng nhập không hợp lệ.');
  }
  if (!repository?.getLoginIdentity) throw new TypeError('Cần session repository.');
  const ttlMs = ttlMinutes * 60_000;
  const cookieOptions = { httpOnly: true, sameSite: 'strict', secure, path: '/api' };
  const sessions = new Map();
  let passwordChecks = 0;
  const router = Router();
  function checkOrigin(req) {
    if (req.get('Origin') !== origin) throw new ApiError(403, 'ORIGIN_FORBIDDEN', 'Nguồn yêu cầu không được phép.');
  }
  function requireOrigin(req, _res, next) {
    checkOrigin(req);
    next();
  }
  function revoke(req) {
    const token = cookieToken(req);
    if (token) sessions.delete(hashToken(token));
  }
  function revokeUserSessions(username) {
    for (const [key, session] of sessions) {
      if (session.account.username === username) sessions.delete(key);
    }
  }
  async function authenticate(req, _res, next) {
    const token = cookieToken(req);
    if (!token) throw unauthorized();
    const key = hashToken(token);
    const session = sessions.get(key);
    if (!session || session.expires <= Date.now()) {
      sessions.delete(key);
      throw unauthorized();
    }
    if (!safeMethods.has(req.method)) checkOrigin(req);
    const { kind, id } = session.account;
    const identity = await repository.getLoginIdentity(kind, id);
    if (!identity || sessions.get(key) !== session || session.expires <= Date.now()) {
      sessions.delete(key);
      throw unauthorized();
    }
    const { role, MaHV, MaNV, MaHLV, MaCN } = identity;
    req.principal = Object.freeze({ role, maCN: MaCN, ...(MaHV && { maHV: MaHV }),
      ...(MaNV && { maNV: MaNV }), ...(MaHLV && { maHLV: MaHLV }) });
    req.loginIdentity = identity;
    next();
  }
  router.post('/login', requireOrigin, json({ limit: '2kb', strict: true }), async (req, res) => {
    const { username, password } = req.body || {};
    if (typeof username !== 'string' || username.length > 64 || typeof password !== 'string' ||
        password.length < 1 || password.length > 128) {
      throw new ApiError(400, 'VALIDATION', 'Nhập tên đăng nhập và mật khẩu hợp lệ.');
    }
    if (passwordChecks >= 4) throw new ApiError(429, 'LOGIN_BUSY', 'Có nhiều yêu cầu đăng nhập. Vui lòng thử lại.');
    const account = users.get(normalizeUsername(username));
    let verified;
    passwordChecks++;
    try { verified = await verifyPassword(password, account?.passwordHash); }
    finally { passwordChecks--; }
    const identity = verified && account && await repository.getLoginIdentity(account.kind, account.id);
    if (!identity || users.get(account.username) !== account) {
      throw new ApiError(401, 'INVALID_LOGIN', 'Tên đăng nhập hoặc mật khẩu không đúng.');
    }
    revoke(req);
    const now = Date.now();
    for (const [key, session] of sessions) {
      if (session.expires <= now) sessions.delete(key);
    }
    if (sessions.size >= 1000) throw new ApiError(503, 'SESSION_LIMIT', 'Máy chủ đã đạt giới hạn phiên đăng nhập.');
    const token = randomBytes(32).toString('base64url');
    sessions.set(hashToken(token), { account, expires: now + ttlMs });
    res.cookie(cookieName, token, { ...cookieOptions, maxAge: ttlMs });
    res.json({ data: identity });
  });
  router.get('/me', authenticate, (req, res) => res.json({ data: req.loginIdentity }));
  router.post('/logout', requireOrigin, (req, res) => {
    revoke(req);
    res.clearCookie(cookieName, cookieOptions);
    res.json({ data: null });
  });
  mountPasswordRoutes(router, {
    authenticate, requireOrigin, users, repository, demoMail, persistPassword, revokeUserSessions,
  });
  return { router, authenticate };
}
