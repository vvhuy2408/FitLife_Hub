// Repository bán lẻ sản phẩm CN11 (Quyên). Chỉ gọi thủ tục SQL có sẵn; API không tự INSERT/UPDATE bảng.
// Thủ tục: sp_TraCuuTonKho, sp_LapPhieuKho, sp_BaoCaoTonKho (task7-kho-loyalty.sql), sp_LapHoaDonBanLe (sp-thanh-toan-ban-le-hoa-don.sql);
// tìm hội viên, voucher và xem hóa đơn dùng chung với màn bán gói (task7-tra-cuu-ban-goi.sql).
import { createBanGoiRepository, normalizeBanGoiRow } from '../ban-goi/repository.mjs';

export function createBanLeRepository(pool, sql) {
  const banGoi = createBanGoiRepository(pool, sql);
  return {
    timHoiVien: banGoi.timHoiVien,
    voucherDungDuoc: banGoi.voucherDungDuoc,
    xemHoaDon: banGoi.xemHoaDon,
    // Tồn kho của chi nhánh nhân viên đang công tác; thủ tục tự kiểm tra công tác (59602).
    async traCuuTonKho(maNV, maCN, maDM, tuKhoa) {
      const result = await pool.request()
        .input('MaNV', sql.Int, maNV)
        .input('MaCN', sql.Int, maCN)
        .input('MaDM', sql.Int, maDM ?? null)
        .input('TuKhoa', sql.NVarChar(100), tuKhoa ?? null)
        .execute('dbo.sp_TraCuuTonKho');
      return (result.recordsets?.[0] || []).map(normalizeBanGoiRow);
    },
    // Hóa đơn, chi tiết, trừ tồn, voucher, điểm nằm trong một transaction của thủ tục.
    async lapHoaDonBanLe(input) {
      const ds = new sql.Table('dbo.DS_SAN_PHAM_BAN');
      ds.columns.add('MaSP', sql.Int, { nullable: true });
      ds.columns.add('SoLuong', sql.Int, { nullable: true });
      for (const dong of input.danhSachSP) ds.rows.add(dong.maSP, dong.soLuong);
      const result = await pool.request()
        .input('MaCN', sql.Int, input.maCN)
        .input('MaNV', sql.Int, input.maNV)
        .input('PhuongThucTT', sql.NVarChar(20), input.phuongThucTT)
        .input('DanhSachSP', ds)
        .input('MaHV', sql.Int, input.maHV ?? null)
        .input('MaDoi', sql.Int, input.maDoi ?? null)
        .output('MaHD', sql.Int)
        .execute('dbo.sp_LapHoaDonBanLe');
      if (!Number.isInteger(result.output.MaHD)) throw new Error('sp_LapHoaDonBanLe không trả MaHD.');
      return { MaHD: result.output.MaHD };
    },
    // CN17: phiếu nhập/điều chỉnh. Ghi phiếu, dòng phiếu và cập nhật tồn trong một transaction của thủ tục.
    // Trả tồn trước/sau từng dòng để màn hình hiển thị đúng số SQL đã ghi.
    async lapPhieuKho(input) {
      const ds = new sql.Table('dbo.DS_DONG_PHIEU_KHO');
      ds.columns.add('MaSP', sql.Int, { nullable: true });
      ds.columns.add('SoLuong', sql.Int, { nullable: true });
      for (const dong of input.danhSach) ds.rows.add(dong.maSP, dong.soLuong);
      const result = await pool.request()
        .input('MaCN', sql.Int, input.maCN)
        .input('MaNV', sql.Int, input.maNV)
        .input('LoaiPhieu', sql.NVarChar(20), input.loaiPhieu)
        .input('DanhSach', ds)
        .input('LyDo', sql.NVarChar(255), input.lyDo ?? null)
        .output('MaPhieu', sql.Int)
        .execute('dbo.sp_LapPhieuKho');
      if (!Number.isInteger(result.output.MaPhieu)) throw new Error('sp_LapPhieuKho không trả MaPhieu.');
      return { MaPhieu: result.output.MaPhieu, LoaiPhieu: input.loaiPhieu, LyDo: input.lyDo ?? null,
        ChiTiet: (result.recordsets?.[0] || []).map(normalizeBanGoiRow) };
    },
    // CN17: tra cứu phiếu kho đã lập; ghép dòng phiếu vào từng đầu phiếu.
    async traCuuPhieuKho({ maNV, maCN, tuNgay, denNgay, loaiPhieu, maPhieu }) {
      const result = await pool.request()
        .input('MaNV', sql.Int, maNV)
        .input('MaCN', sql.Int, maCN)
        .input('TuNgay', sql.Date, tuNgay ?? null)
        .input('DenNgay', sql.Date, denNgay ?? null)
        .input('LoaiPhieu', sql.NVarChar(20), loaiPhieu ?? null)
        .input('MaPhieu', sql.Int, maPhieu ?? null)
        .execute('dbo.sp_TraCuuPhieuKho');
      const dong = (result.recordsets?.[1] || []).map(normalizeBanGoiRow);
      return (result.recordsets?.[0] || []).map(normalizeBanGoiRow)
        .map(p => ({ ...p, ChiTiet: dong.filter(d => d.MaPhieu === p.MaPhieu) }));
    },
    // CN15: báo cáo tồn kho chi nhánh; thủ tục kiểm tra vai trò và phạm vi chi nhánh (59803, 59804).
    async baoCaoTonKho({ maNV, maCN, maDM, nguongSapHet }) {
      const result = await pool.request()
        .input('MaNV', sql.Int, maNV)
        .input('MaCN', sql.Int, maCN)
        .input('MaDM', sql.Int, maDM ?? null)
        .input('NguongSapHet', sql.Int, nguongSapHet ?? null)
        .execute('dbo.sp_BaoCaoTonKho');
      return { SanPham: (result.recordsets?.[0] || []).map(normalizeBanGoiRow),
        DanhMuc: (result.recordsets?.[1] || []).map(normalizeBanGoiRow) };
    },
  };
}
