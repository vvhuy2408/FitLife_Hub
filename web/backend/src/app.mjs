import express from 'express';
import { createPtRouter } from './modules/pt/router.mjs';
import { createDemoAuthentication } from './middleware/auth.mjs';
import { createCheckInRouter } from './modules/check-in/router.mjs';
import { createMemberRouter } from './modules/hoi-vien/router.mjs';
import { createBanGoiRouter } from './modules/ban-goi/router.mjs';
import { createBanLeRouter } from './modules/ban-le/router.mjs';
import { createBaoCaoRouter } from './modules/bao-cao/router.mjs';
import { errorHandler } from './utils/api-errors.mjs';

export function createApp({
  repository, ptRepository = repository, checkInRepository, memberRepository,
  banGoiRepository, banLeRepository, baoCaoRepository, sessionRepository, identities, authenticate,
}) {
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
  // Bán lẻ sản phẩm CN11 (Quyên), cũng đặt trước router chung /api.
  if (banLeRepository) app.use('/api/ban-le',
    createBanLeRouter({ repository: banLeRepository, sessionRepository, authenticate: authentication }));
  if (memberRepository) app.use('/api',
    createMemberRouter({ repository: memberRepository, sessionRepository, authenticate: authentication }));
  if (baoCaoRepository) {
    app.use('/api/bao-cao', express.json({ limit: '32kb', strict: true }));
    app.use('/api/bao-cao', createBaoCaoRouter({ repository: baoCaoRepository, authenticate: authentication }));
    // Hỗ trợ tương thích ngược endpoint /api/nhan-su
    app.use('/api/nhan-su', express.json({ limit: '32kb', strict: true }));
    app.post('/api/nhan-su/dieu-chuyen', async (req, res, next) => {
      try {
        const data = await baoCaoRepository.dieuChuyenNhanSu(req.body);
        res.json({ success: true, data });
      } catch (err) { next(err); }
    });
    app.get('/api/nhan-su', async (req, res, next) => {
      try {
        const data = await baoCaoRepository.getNhanSuVaLichSuCN18({
          MaNV: req.query.MaNV ? parseInt(req.query.MaNV) : 1,
          MaCN: req.query.MaCN ? parseInt(req.query.MaCN) : null,
          CheDoXem: 'HienTai'
        });
        res.json({ success: true, data: data.nhanSuHienTai });
      } catch (err) { next(err); }
    });
  }
  app.use((req, res) => res.status(404).json({ error: { code: 'NOT_FOUND', message: 'Không có chức năng này.' } }));
  app.use(errorHandler);
  return app;
}
