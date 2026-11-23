import express from 'express';
import { createPtRouter } from './modules/pt/router.mjs';
import { createDemoAuthentication } from './middleware/auth.mjs';

export function createApp({ repository, identities, authenticate }) {
  const app = express();
  app.disable('x-powered-by');
  app.use((req, res, next) => {
    res.set('X-Content-Type-Options', 'nosniff');
    res.set('Cache-Control', 'no-store');
    next();
  });
  // Mỹ mount API vào backend chung hoặc dùng proxy cùng origin của web.
  app.use('/api/pt', express.json({ limit: '16kb', strict: true }));
  app.use('/api/pt', createPtRouter({ repository, authenticate: authenticate ?? createDemoAuthentication(identities) }));
  app.use((req, res) => res.status(404).json({ error: { code: 'NOT_FOUND', message: 'Không có chức năng này.' } }));
  app.use((error, req, res, next) => {
    if (res.headersSent) return next(error);
    const status = error.type === 'entity.too.large' ? 413 : error.type === 'entity.parse.failed' ? 400 : 500;
    res.status(status).json({ error: {
      code: status === 413 ? 'PAYLOAD_TOO_LARGE' : status === 400 ? 'INVALID_JSON' : 'INTERNAL_ERROR',
      message: status === 413 ? 'Dữ liệu gửi lên quá lớn.' : status === 400 ? 'Dữ liệu JSON không hợp lệ.' : 'Không xử lý được yêu cầu. Vui lòng kiểm tra lại.'
    } });
  });
  return app;
}
