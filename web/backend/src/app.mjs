import express from 'express';
import { createPtRouter } from './modules/pt/router.mjs';
import { createDemoAuthentication } from './middleware/auth.mjs';
import { createCheckInRouter } from './modules/check-in/router.mjs';
import { createMemberRouter } from './modules/hoi-vien/router.mjs';
import { createBanGoiRouter } from './modules/ban-goi/router.mjs';
import { createBanLeRouter } from './modules/ban-le/router.mjs';
import { createTonKhoRouter } from './modules/ban-le/ton-kho-router.mjs';
import { createBaoCaoRouter } from './modules/bao-cao/router.mjs';
import { createLoyaltyRouter } from './modules/loyalty/router.mjs';
import { ApiError, errorHandler } from './utils/api-errors.mjs';
import { createBrowserSession } from './modules/auth/browser-session.mjs';

export function createApp({
  repository, ptRepository = repository, checkInRepository, memberRepository,
  banGoiRepository, banLeRepository, baoCaoRepository, loyaltyRepository, sessionRepository, identities, authenticate, browserAuth,
}) {
  const app = express();
  app.disable('x-powered-by');
  app.use((req, res, next) => {
    res.set('X-Content-Type-Options', 'nosniff');
    res.set('Cache-Control', 'no-store');
    next();
  });
  const legacyAuthentication = authenticate ?? (identities && createDemoAuthentication(identities));
  const browserSession = browserAuth && createBrowserSession({ ...browserAuth, repository: sessionRepository });
  if (browserSession) app.use('/api/auth', browserSession.router);
  const authentication = (req, res, next) => {
    if (browserSession && req.get('Authorization') === undefined) return browserSession.authenticate(req, res, next);
    if (legacyAuthentication) return legacyAuthentication(req, res, next);
    throw new ApiError(401, 'UNAUTHENTICATED', 'Vui lòng xác thực trước khi thao tác.');
  };
  // repository là tên cũ của PT, giữ tương thích runner/kiểm thử Vỹ đã bàn giao.
  if (ptRepository) {
    app.use('/api/pt', express.json({ limit: '16kb', strict: true }));
    app.use('/api/pt', createPtRouter({ repository: ptRepository, authenticate: authentication }));
  }
  if (checkInRepository) app.use('/api/check-in', express.json({ limit: '8kb', strict: true }),
    createCheckInRouter({ repository: checkInRepository, sessionRepository, authenticate: authentication }));
  // Bán gói (Quyên) đặt trước router chung /api của Huy.
  if (banGoiRepository) app.use('/api/ban-goi',
    createBanGoiRouter({ repository: banGoiRepository, sessionRepository, authenticate: authentication }));
  // Bán lẻ sản phẩm CN11 (Quyên), cũng đặt trước router chung /api.
  if (banLeRepository) app.use('/api/ban-le',
    createBanLeRouter({ repository: banLeRepository, sessionRepository, authenticate: authentication }));
  if (banLeRepository?.baoCaoTonKho) app.use('/api/ton-kho',
    createTonKhoRouter({ repository: banLeRepository, sessionRepository, authenticate: authentication }));
  // Loyalty hội viên CN12–CN13 (Quyên), đặt trước router chung /api.
  if (loyaltyRepository) app.use('/api/loyalty',
    createLoyaltyRouter({ repository: loyaltyRepository, sessionRepository, authenticate: authentication }));
  if (memberRepository) app.use('/api',
    createMemberRouter({ repository: memberRepository, sessionRepository, authenticate: authentication }));
  if (baoCaoRepository) {
    const reports = createBaoCaoRouter({ repository: baoCaoRepository, sessionRepository, authenticate: authentication });
    app.use('/api/bao-cao', reports);
    // Các đường dẫn nhân sự cũ dùng chung quyền và xử lý với router báo cáo.
    app.use('/api', (req, res, next) => {
      if (/^\/nhan-su(?:\/dieu-chuyen)?\/?$/i.test(req.path)) return reports(req, res, next);
      next();
    });
  }
  app.use((req, res) => res.status(404).json({ error: { code: 'NOT_FOUND', message: 'Không có chức năng này.' } }));
  app.use(errorHandler);
  return app;
}
