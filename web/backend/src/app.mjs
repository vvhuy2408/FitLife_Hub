import express from 'express';
import { createPtRouter } from './modules/pt/router.mjs';
import { createDemoAuthentication } from './middleware/auth.mjs';
import { createCheckInRouter } from './modules/check-in/router.mjs';
import { createMemberRouter } from './modules/hoi-vien/router.mjs';
import { createBanGoiRouter } from './modules/ban-goi/router.mjs';
import { errorHandler } from './utils/api-errors.mjs';

export function createApp({ repository, ptRepository = repository, checkInRepository, memberRepository, banGoiRepository, sessionRepository, identities, authenticate }) {
  const app = express();
  app.disable('x-powered-by');
  app.use((req, res, next) => {
    res.set('X-Content-Type-Options', 'nosniff');
    res.set('Cache-Control', 'no-store');
    next();
  });
  const authentication = authenticate ?? createDemoAuthentication(identities);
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
  if (memberRepository) app.use('/api',
    createMemberRouter({ repository: memberRepository, sessionRepository, authenticate: authentication }));
  app.use((req, res) => res.status(404).json({ error: { code: 'NOT_FOUND', message: 'Không có chức năng này.' } }));
  app.use(errorHandler);
  return app;
}
