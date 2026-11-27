import { Router } from 'express';

export function createBaoCaoRouter({ repository, authenticate }) {
  const router = Router();

  if (typeof authenticate === 'function') {
    router.use((req, res, next) => {
      if (req.get('Authorization')) {
        return authenticate(req, res, next);
      }
      next();
    });
  }

  const getMaNV = (req) => {
    // Ưu tiên từ token danh tính đã xác thực (principal), fallback qua query/body nếu demo
    return req.principal?.maNV || (req.query?.MaNV ? parseInt(req.query.MaNV) : (req.body?.MaNV ? parseInt(req.body.MaNV) : 1));
  };

  // 1. KB5: Báo cáo lấp đầy và doanh thu chi nhánh
  router.get('/lap-day-doanh-thu', async (req, res, next) => {
    try {
      const { MaCN, TuNgay, DenNgay, LoaiKy, MocThoiGian } = req.query;
      const data = await repository.getLapDayVaDoanhThu({
        MaCN: MaCN ? parseInt(MaCN) : (req.principal?.maCN || 1),
        TuNgay: TuNgay || '2026-10-01',
        DenNgay: DenNgay || '2026-10-31',
        LoaiKy: LoaiKy || 'NGAY',
        MocThoiGian: MocThoiGian || new Date().toISOString().replace('T', ' ').slice(0, 19)
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  // 2. KB8: Báo cáo so sánh 12 chi nhánh và gói bán chạy 6 tháng
  router.get('/12-chi-nhanh-6-thang', async (req, res, next) => {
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
        MaCN: MaCN ? parseInt(MaCN) : null,
        MaHLV: MaHLV ? parseInt(MaHLV) : null
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  // 4. KB4: Điều chuyển nhân sự
  router.post('/nhan-su/dieu-chuyen', async (req, res, next) => {
    try {
      const { MaNV, MaCN_Moi, NgayBatDau_Moi, MaNV_Duyet } = req.body;
      const data = await repository.dieuChuyenNhanSu({
        MaNV: parseInt(MaNV),
        MaCN_Moi: parseInt(MaCN_Moi),
        NgayBatDau_Moi,
        MaNV_Duyet: parseInt(MaNV_Duyet || getMaNV(req))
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
        MaNV: getMaNV(req),
        MaCN: MaCN ? parseInt(MaCN) : null,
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
        MaNV: getMaNV(req),
        MaCN: MaCN ? parseInt(MaCN) : null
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
        MaNV: getMaNV(req),
        MaCN: MaCN ? parseInt(MaCN) : null,
        MaNV_CanXem: MaNV_CanXem ? parseInt(MaNV_CanXem) : null,
        CheDoXem: CheDoXem || 'TatCa'
      });
      res.json({ success: true, ...data });
    } catch (err) {
      next(err);
    }
  });

  // 8. CN19: Danh sách thiết bị và tình trạng bảo trì
  router.get('/thiet-bi', async (req, res, next) => {
    try {
      const { MaCN, Loai, TrangThai } = req.query;
      const data = await repository.getThietBiVaBaoTriCN19({
        MaNV: getMaNV(req),
        MaCN: MaCN ? parseInt(MaCN) : null,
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
        MaNV: getMaNV(req),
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
        MaNV: getMaNV(req),
        MaCN: MaCN ? parseInt(MaCN) : null,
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
        MaNV: getMaNV(req),
        MaCN: MaCN ? parseInt(MaCN) : null,
        LoaiGoi, DonGia, TyLeHoaHong, NgayHieuLuc, NgayHetHieuLuc, BanHanhNgay
      });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // 12. Quản lý chính sách hoa hồng: Phê duyệt / Điều chỉnh
  router.post('/chinh-sach-hoa-hong/duyet', async (req, res, next) => {
    try {
      const { MaChinhSach, HanhDong } = req.body;
      const data = await repository.pheDuyetChinhSachHoaHong({
        MaNV_Duyet: getMaNV(req),
        MaChinhSach: parseInt(MaChinhSach),
        HanhDong
      });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // 13. Job 01:00: Kích hoạt làm mới bảng tổng hợp KB5
  router.post('/tong-hop-kb5', async (req, res, next) => {
    try {
      const { TuNgay, DenNgay } = req.body;
      const data = await repository.chayJobTongHopKB5({ TuNgay, DenNgay });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  });

  // Bộ xử lý lỗi nghiệp vụ SQL bảo toàn mã lỗi và thông báo thân thiện
  router.use((err, _req, res, _next) => {
    const number = err.number ?? err.originalError?.info?.number;
    const code = String(number || err.code || 'ERROR');
    const message = err.message || 'Không xử lý được yêu cầu.';
    const status = (number && number >= 50000 && number < 60000) ? 400 : (err.status || 500);
    res.status(status).json({
      success: false,
      code,
      message,
      error: { code, message }
    });
  });

  return router;
}
