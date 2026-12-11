import { Router, json } from 'express';
import { ApiError } from '../../utils/api-errors.mjs';
import { id } from '../../utils/request-validation.mjs';

function requireDirector(req, _res, next) {
  if (req.principal.role !== 'GiamDoc') {
    throw new ApiError(403, 'FORBIDDEN', 'Chỉ giám đốc được thực hiện thao tác toàn chuỗi.');
  }
  next();
}

function reportBranch(req, requested, defaultBranch = null) {
  const branch = requested == null || requested === '' ? null : id(requested, true);
  if (req.principal.role === 'GiamDoc') return branch ?? defaultBranch;
  if (branch !== null && branch !== req.principal.maCN) {
    throw new ApiError(403, 'FORBIDDEN', 'Quản lý chỉ được xem và thao tác trong chi nhánh của mình.');
  }
  return req.principal.maCN;
}

export function createBaoCaoRouter({ repository, sessionRepository, authenticate }) {
  if (!repository || !sessionRepository?.getSession || typeof authenticate !== 'function') {
    throw new TypeError('Cần repository báo cáo, session repository và authenticate.');
  }
  const router = Router();
  router.use(authenticate, async (req, _res, next) => {
    const principal = req.principal;
    if (!principal) throw new ApiError(401, 'UNAUTHENTICATED', 'Vui lòng xác thực trước khi xem báo cáo.');
    if (!['GiamDoc', 'QuanLy'].includes(principal.role)) {
      throw new ApiError(403, 'FORBIDDEN', 'Chỉ giám đốc hoặc quản lý chi nhánh được xem báo cáo.');
    }
    req.reportSession = await sessionRepository.getSession(principal);
    if (!req.reportSession) {
      throw new ApiError(403, 'INVALID_IDENTITY', 'Tài khoản hoặc công tác hiện tại không còn phù hợp.');
    }
    next();
  });
  router.use(json({ limit: '32kb', strict: true }));
  router.get('/session', (req, res) => res.json({ data: req.reportSession }));
  router.get('/chi-nhanh', async (req, res, next) => {
    try { res.json({ success: true, data: await repository.getBranches(reportBranch(req, undefined)) }); }
    catch (error) { next(error); }
  });

  // 1. KB5: Báo cáo lấp đầy và doanh thu chi nhánh
  router.get('/lap-day-doanh-thu', async (req, res, next) => {
    try {
      const { MaCN, TuNgay, DenNgay, LoaiKy, MocThoiGian } = req.query;
      const data = await repository.getLapDayVaDoanhThu({
        MaCN: reportBranch(req, MaCN, 1),
        TuNgay: TuNgay || '2026-10-01',
        DenNgay: DenNgay || '2026-10-31',
        LoaiKy: LoaiKy || 'NGAY',
        MocThoiGian: MocThoiGian || new Date(Date.now() + 7 * 3600000).toISOString().replace('T', ' ').slice(0, 19)
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  // 2. KB8: Báo cáo so sánh 12 chi nhánh và gói bán chạy 6 tháng
  router.get('/12-chi-nhanh-6-thang', requireDirector, async (req, res, next) => {
    try {
      const { NgayChot } = req.query;
      const data = await repository.get12ChiNhanh6Thang({ NgayChot });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  // 3. KB4: Báo cáo hoa hồng tháng
  router.get('/hoa-hong-thang', async (req, res, next) => {
    try {
      const { Thang, Nam, MaCN, MaHLV } = req.query;
      const data = await repository.getHoaHongThang({
        Thang: parseInt(Thang || 10),
        Nam: parseInt(Nam || 2026),
        MaCN: reportBranch(req, MaCN),
        MaHLV: MaHLV ? parseInt(MaHLV) : null
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  // 4. KB4: Điều chuyển nhân sự
  router.post('/nhan-su/dieu-chuyen', requireDirector, async (req, res, next) => {
    try {
      const { MaNV, MaCN_Moi, NgayBatDau_Moi } = req.body;
      const data = await repository.dieuChuyenNhanSu({
        MaNV: parseInt(MaNV),
        MaCN_Moi: parseInt(MaCN_Moi),
        NgayBatDau_Moi,
        MaNV_Duyet: req.principal.maNV
      });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // 5. CN14: Thống kê gói và sản phẩm bán chạy nhất tại chi nhánh
  router.get('/ban-chay', async (req, res, next) => {
    try {
      const { MaCN, TuNgay, DenNgay, TopGoi, TopSanPham } = req.query;
      const data = await repository.getBanChayCN14({
        MaNV: req.principal.maNV,
        MaCN: reportBranch(req, MaCN),
        TuNgay: TuNgay || '2026-10-01',
        DenNgay: DenNgay || '2026-10-31',
        TopGoi: TopGoi ? parseInt(TopGoi) : 5,
        TopSanPham: TopSanPham ? parseInt(TopSanPham) : 10
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  // 6. CN16: Thống kê tỷ lệ phân bổ hạng hội viên
  router.get('/phan-bo-hang', async (req, res, next) => {
    try {
      const { MaCN } = req.query;
      const data = await repository.getPhanBoHangCN16({
        MaNV: req.principal.maNV,
        MaCN: reportBranch(req, MaCN)
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  // 7. CN18: Danh sách nhân sự và lịch sử điều chuyển
  router.get('/nhan-su-dieu-chuyen', async (req, res, next) => {
    try {
      const { MaCN, MaNV_CanXem, CheDoXem } = req.query;
      const data = await repository.getNhanSuVaLichSuCN18({
        MaNV: req.principal.maNV,
        MaCN: reportBranch(req, MaCN),
        MaNV_CanXem: MaNV_CanXem ? parseInt(MaNV_CanXem) : null,
        CheDoXem: CheDoXem || 'TatCa'
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  router.get('/nhan-su', async (req, res, next) => {
    try {
      const data = await repository.getNhanSuVaLichSuCN18({
        MaNV: req.principal.maNV,
        MaCN: reportBranch(req, req.query.MaCN),
        CheDoXem: 'HienTai'
      });
      res.json({ success: true, data: data.nhanSuHienTai });
    } catch (err) {
      next(err);
    }
  });

  // 7b. CN18 (bổ sung): Tra cứu & cập nhật chuyên môn KTV Spa kèm lịch bảo vệ
  router.get('/nhan-su/:maKTV/chuyen-mon-spa', async (req, res, next) => {
    try {
      const data = await repository.getChuyenMonKtvSpaCN18({
        MaNV: req.principal.maNV,
        MaKTV: id(req.params.maKTV, true)
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  router.post('/nhan-su/:maKTV/chuyen-mon-spa', async (req, res, next) => {
    try {
      const { MaChuyenMon, HanhDong } = req.body || {};
      if (!['Them', 'Go'].includes(HanhDong)) {
        throw new ApiError(400, 'VALIDATION_ERROR', 'Hành động cập nhật chuyên môn phải là Them hoặc Go.');
      }
      const data = await repository.capNhatChuyenMonKtvSpa({
        MaNV: req.principal.maNV,
        MaKTV: id(req.params.maKTV, true),
        MaChuyenMon: id(MaChuyenMon, true),
        HanhDong
      });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // 8. CN19: Danh sách thiết bị và tình trạng bảo trì
  router.get('/thiet-bi', async (req, res, next) => {
    try {
      const { MaCN, Loai, TrangThai } = req.query;
      const data = await repository.getThietBiVaBaoTriCN19({
        MaNV: req.principal.maNV,
        MaCN: reportBranch(req, MaCN),
        Loai, TrangThai
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  // 9. CN19: Cập nhật trạng thái và bảo trì thiết bị
  router.post('/thiet-bi/cap-nhat', async (req, res, next) => {
    try {
      const { MaThietBi, TrangThaiMoi, NgayBaoTriGanNhat, HanBaoTriTiepTheo } = req.body;
      const data = await repository.capNhatTrangThaiThietBi({
        MaNV: req.principal.maNV,
        MaThietBi: parseInt(MaThietBi),
        TrangThaiMoi,
        NgayBaoTriGanNhat,
        HanBaoTriTiepTheo
      });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // 10. Quản lý chính sách hoa hồng: Tra cứu
  router.get('/chinh-sach-hoa-hong', async (req, res, next) => {
    try {
      const { MaCN, LoaiGoi, NgayKhaoSat, TrangThai } = req.query;
      const data = await repository.getChinhSachHoaHong({
        MaNV: req.principal.maNV,
        MaCN: reportBranch(req, MaCN),
        LoaiGoi, NgayKhaoSat, TrangThai
      });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // 11. Quản lý chính sách hoa hồng: Lập / Đề xuất
  router.post('/chinh-sach-hoa-hong/lap', async (req, res, next) => {
    try {
      const { MaCN, LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, BanHanhNgay } = req.body;
      const data = await repository.lapChinhSachHoaHong({
        MaNV: req.principal.maNV,
        MaCN: reportBranch(req, MaCN),
        LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, BanHanhNgay
      });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // 12. Quản lý chính sách hoa hồng: Phê duyệt / Điều chỉnh
  router.post('/chinh-sach-hoa-hong/duyet', requireDirector, async (req, res, next) => {
    try {
      const { MaChinhSach, HanhDong } = req.body;
      const data = await repository.pheDuyetChinhSachHoaHong({
        MaNV_Duyet: req.principal.maNV,
        MaChinhSach: parseInt(MaChinhSach),
        HanhDong
      });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // 13. Job 01:00: Kích hoạt làm mới bảng tổng hợp KB5
  router.post('/tong-hop-kb5', requireDirector, async (req, res, next) => {
    try {
      const { TuNgay, DenNgay } = req.body;
      const data = await repository.chayJobTongHopKB5({ TuNgay, DenNgay });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // Bộ xử lý lỗi nghiệp vụ SQL bảo toàn mã lỗi và thông báo thân thiện
  router.use((err, _req, res, next) => {
    const number = err.number ?? err.originalError?.info?.number;
    if (res.headersSent || !(number >= 50000 && number < 60000)) return next(err);
    const code = String(number);
    const message = err.message || 'Không xử lý được yêu cầu.';
    res.status(400).json({
      success: false,
      code,
      message,
      error: { code, message }
    });
  });

  return router;
}
