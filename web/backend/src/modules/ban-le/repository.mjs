// Repository bán lẻ sản phẩm CN11 (Quyên). Chỉ gọi thủ tục SQL có sẵn; API không tự INSERT/UPDATE bảng.
// Thủ tục: sp_TraCuuTonKho (task7-kho-loyalty.sql), sp_LapHoaDonBanLe (sp-thanh-toan-ban-le-hoa-don.sql);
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
  };
}
