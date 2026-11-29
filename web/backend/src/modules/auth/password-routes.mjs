import { randomBytes } from 'node:crypto';
import { json } from 'express';
import { hashToken } from '../../middleware/auth.mjs';
import { ApiError } from '../../utils/api-errors.mjs';
import { hashPassword, normalizeUsername } from './accounts.mjs';

const readBody = json({ limit: '2kb', strict: true });
const normalizeEmail = value => typeof value === 'string' ? value.trim().toLowerCase() : '';
const invalidChallenge = () => new ApiError(400, 'INVALID_RESET', 'Yêu cầu đặt lại đã hết hạn hoặc đã được dùng. Hãy bắt đầu lại.');
const accountChanged = () => new ApiError(409, 'ACCOUNT_CHANGED', 'Mật khẩu đã thay đổi. Hãy bắt đầu lại.');

export function mountPasswordRoutes(router, {
  authenticate, requireOrigin, users, repository, demoMail, persistPassword, revokeUserSessions,
}) {
  if (!persistPassword) return;
  const challenges = new Map();
  const changing = new Set();

  async function changePassword(account, password) {
    if (changing.has(account.username) || users.get(account.username) !== account) throw accountChanged();
    changing.add(account.username);
    try {
      const updated = { ...account, passwordHash: await hashPassword(password) };
      if (!await persistPassword(account, updated)) throw accountChanged();
      users.set(account.username, updated);
      challenges.delete(account.username);
      revokeUserSessions(account.username);
    } catch (error) {
      if (error.code === 'EEXIST') throw new ApiError(409, 'ACCOUNT_BUSY', 'Đang cập nhật tài khoản. Vui lòng thử lại.');
      throw error;
    } finally {
      changing.delete(account.username);
    }
  }

  if (demoMail) {
    router.post('/forgot-password', requireOrigin, readBody, async (req, res) => {
      const username = normalizeUsername(req.body?.username);
      const email = normalizeEmail(req.body?.email);
      if (!/^[a-z0-9][a-z0-9._-]{2,63}$/.test(username) || email.length > 100 || !/^[^\s@]+@[^\s@]+$/.test(email)) {
        throw new ApiError(400, 'VALIDATION', 'Nhập tên đăng nhập và email hợp lệ.');
      }
      const account = users.get(username);
      const storedEmail = account?.kind === 'HoiVien' ? normalizeEmail(await repository.getMemberEmail(account.id)) : '';
      if (storedEmail !== email || users.get(username) !== account) {
        throw new ApiError(400, 'RECOVERY_UNAVAILABLE', 'Không thể đặt lại bằng thông tin này. Hãy kiểm tra tên đăng nhập và email hội viên.');
      }
      const token = randomBytes(32).toString('base64url');
      challenges.set(username, { account, email, hash: hashToken(token), expires: Date.now() + 5 * 60_000 });
      // Chỉ mô phỏng nhận email trên loopback để có thể mở form đặt lại ngay.
      res.json({ data: { token } });
    });
    router.post('/reset-password', requireOrigin, readBody, async (req, res) => {
      const username = normalizeUsername(req.body?.username);
      const { token, password } = req.body || {};
      if (typeof password !== 'string' || password.trim().length < 8 || password.length > 128) {
        throw new ApiError(400, 'VALIDATION', 'Mật khẩu mới cần từ 8 đến 128 ký tự.');
      }
      const challenge = challenges.get(username);
      if (!challenge || challenge.expires <= Date.now() || typeof token !== 'string' ||
          !/^[A-Za-z0-9_-]{43}$/.test(token) || hashToken(token) !== challenge.hash) throw invalidChallenge();
      const email = normalizeEmail(await repository.getMemberEmail(challenge.account.id));
      if (challenges.get(username) !== challenge || challenge.expires <= Date.now() || email !== challenge.email) {
        throw invalidChallenge();
      }
      await changePassword(challenge.account, password);
      res.json({ data: null });
    });
  }

  function director(req, _res, next) {
    if (req.principal.role !== 'GiamDoc') {
      throw new ApiError(403, 'FORBIDDEN', 'Chỉ Giám đốc được cấp lại mật khẩu cho nhân viên.');
    }
    next();
  }
  async function staffAccount(account) {
    if (account?.kind !== 'NhanSu') return null;
    const identity = await repository.getLoginIdentity('NhanSu', account.id);
    if (!identity || identity.role === 'GiamDoc') return null;
    const { MaNV, HoTen, role } = identity;
    return { username: account.username, MaNV, HoTen, role };
  }
  router.get('/staff-accounts', authenticate, director, async (_req, res) => {
    const staff = await Promise.all([...users.values()].map(staffAccount));
    res.json({ data: staff.filter(Boolean) });
  });
  router.post('/staff-accounts/:username/reset-password', authenticate, director, async (req, res) => {
    const account = users.get(normalizeUsername(req.params.username));
    if (!await staffAccount(account)) {
      throw new ApiError(404, 'ACCOUNT_NOT_FOUND', 'Không có tài khoản nhân viên phù hợp để cấp lại mật khẩu.');
    }
    const password = randomBytes(18).toString('base64url');
    await changePassword(account, password);
    res.json({ data: { password } });
  });
}
