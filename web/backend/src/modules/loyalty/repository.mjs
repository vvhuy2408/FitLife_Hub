// Repository Loyalty cho hội viên (Quyên, CN12–CN13). Chỉ gọi thủ tục trong
// sql/04-procedure-function/task7-kho-loyalty.sql và task7-tra-cuu-ban-goi.sql; không tự đọc/ghi bảng.
const dateOnly = new Set(['TuThang', 'DenThang', 'HanSuDung', 'NgayDoi']);
const vnDateTime = new Set(['ThoiGianVN', 'NgayLapVN', 'NgayDoiHangVN']);

// Cột DATE trả 'YYYY-MM-DD'; cột đã cộng 7 giờ trong SQL trả 'YYYY-MM-DD HH:mm' (giờ Việt Nam).
export function normalizeLoyaltyRow(row) {
  return Object.fromEntries(Object.entries(row).map(([key, value]) => {
    if (value instanceof Date) {
      const iso = value.toISOString();
      return [key, dateOnly.has(key) ? iso.slice(0, 10) : vnDateTime.has(key) ? iso.slice(0, 16).replace('T', ' ') : iso];
    }
    return [key, typeof value === 'bigint' ? String(value) : value];
  }));
}
const table = (result, index = 0) => (result.recordsets?.[index] || []).map(normalizeLoyaltyRow);

export function createLoyaltyRepository(pool, sql) {
  const request = () => pool.request();
  return {
    // sp_TraCuuLoyaltyHoiVien trả 5 bảng: tổng quan, chi tiêu tháng, lịch sử điểm, hóa đơn, lịch sử hạng.
    async traCuuLoyalty(maHV, soDong) {
      const result = await request().input('MaHV', sql.Int, maHV).input('SoDongToiDa', sql.Int, soDong)
        .execute('dbo.sp_TraCuuLoyaltyHoiVien');
      return {
        TongQuan: table(result, 0)[0] ?? null,
        ChiTieuThang: table(result, 1),
        LichSuDiem: table(result, 2),
        HoaDon: table(result, 3),
        LichSuHang: table(result, 4),
      };
    },
    async danhSachUuDai(maHV) {
      return table(await request().input('MaHV', sql.Int, maHV).execute('dbo.sp_DanhSachUuDaiDoiDuoc'));
    },
    async voucherDaDoi(maHV) {
      return table(await request().input('MaHV', sql.Int, maHV).execute('dbo.sp_VoucherDungDuoc'));
    },
    // sp_TraCuuHoaDonCuaToi: bảng 1 tổng theo bộ lọc, bảng 2 hóa đơn của trang.
    async traCuuHoaDon(maHV, loc) {
      const result = await request()
        .input('MaHV', sql.Int, maHV)
        .input('Trang', sql.Int, loc.trang)
        .input('SoDong', sql.Int, loc.soDong)
        .input('KenhBan', sql.NVarChar(20), loc.kenhBan ?? null)
        .input('TuNgay', sql.Date, loc.tuNgay ?? null)
        .input('DenNgay', sql.Date, loc.denNgay ?? null)
        .input('TuKhoa', sql.NVarChar(100), loc.tuKhoa ?? null)
        .execute('dbo.sp_TraCuuHoaDonCuaToi');
      const tong = table(result, 0)[0] ?? { TongSo: 0, TongThanhTien: 0, SoTrang: 1, Trang: loc.trang, SoDong: loc.soDong };
      return { ...tong, HoaDon: table(result, 1) };
    },
    // Trừ điểm, tạo lượt đổi và dòng TruDiem trong một transaction của thủ tục.
    async doiVoucher(maHV, maUuDai) {
      const result = await request().input('MaHV', sql.Int, maHV).input('MaUuDai', sql.Int, maUuDai)
        .output('MaDoi', sql.Int).execute('dbo.sp_DoiDiemLayVoucher');
      const row = table(result, 0)[0];
      if (!row || !Number.isInteger(row.MaDoi)) throw new Error('sp_DoiDiemLayVoucher không trả MaDoi.');
      return row;
    },
  };
}
