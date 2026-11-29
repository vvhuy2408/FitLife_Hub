// Repository bán gói (Quyên). Chỉ gọi thủ tục SQL có sẵn; API không tự INSERT/UPDATE bảng.
// Thủ tục: task7-tra-cuu-ban-goi.sql và sp-thanh-toan-goi-hoa-don.sql (sql/04-procedure-function).
// sp_XemHoaDon trả thêm TenVoucher, GiaTriVoucher khi hóa đơn dùng voucher (SCRUM-90).
const dateOnly = new Set(['NgayBatDau', 'NgayHetHan', 'HanSuDung']);
const vnDateTime = new Set(['NgayLapVN', 'NgayDoiVN']);

// Cột DATE trả 'YYYY-MM-DD'; cột đã cộng 7 giờ trong SQL trả 'YYYY-MM-DD HH:mm' (giờ Việt Nam).
export function normalizeBanGoiRow(row) {
  return Object.fromEntries(Object.entries(row).map(([key, value]) => {
    if (value instanceof Date) {
      const iso = value.toISOString();
      return [key, dateOnly.has(key) ? iso.slice(0, 10) : vnDateTime.has(key) ? iso.slice(0, 16).replace('T', ' ') : iso];
    }
    return [key, typeof value === 'bigint' ? String(value) : value];
  }));
}
const table = (result, index = 0) => (result.recordsets?.[index] || []).map(normalizeBanGoiRow);

export function createBanGoiRepository(pool, sql) {
  const request = () => pool.request();
  return {
    async timHoiVien(tuKhoa) {
      return table(await request().input('TuKhoa', sql.NVarChar(100), tuKhoa).execute('dbo.sp_TimHoiVienBanGoi'));
    },
    async danhSachGoi(loaiGoi) {
      return table(await request().input('LoaiGoi', sql.NVarChar(50), loaiGoi ?? null).execute('dbo.sp_DanhSachGoiBan'));
    },
    async voucherDungDuoc(maHV) {
      return table(await request().input('MaHV', sql.Int, maHV).execute('dbo.sp_VoucherDungDuoc'));
    },
    async dangKyGiaHan(maHV) {
      return table(await request().input('MaHV', sql.Int, maHV).execute('dbo.sp_DangKyCoTheGiaHan'));
    },
    // Toàn bộ hóa đơn, chi tiết, đăng ký, voucher, điểm nằm trong transaction của thủ tục.
    async lapHoaDonGoi(input) {
      const goi = new sql.Table('dbo.DS_GOI_BAN');
      goi.columns.add('MaGoi', sql.Int, { nullable: false });
      goi.columns.add('SoLuong', sql.Int, { nullable: false });
      for (const dong of input.danhSachGoi) goi.rows.add(dong.maGoi, dong.soLuong);
      // Mua mới tại quầy: chặn Trọn gói thứ hai chồng thời gian (59412/59413) trước khi lập hóa đơn.
      if (input.kenhBan === 'TaiQuay' && input.maDKGiaHan == null)
        await request().input('MaHV', sql.Int, input.maHV).input('DanhSachGoi', goi).execute('dbo.sp_KiemTraMuaMoiTronGoi');
      const result = await request()
        .input('MaHV', sql.Int, input.maHV)
        .input('KenhBan', sql.NVarChar(20), input.kenhBan)
        .input('PhuongThucTT', sql.NVarChar(20), input.phuongThucTT)
        .input('DanhSachGoi', goi)
        .input('MaCN', sql.Int, input.maCN ?? null)
        .input('MaNV', sql.Int, input.maNV ?? null)
        .input('MaDoi', sql.Int, input.maDoi ?? null)
        .input('MaDKGiaHan', sql.Int, input.maDKGiaHan ?? null)
        .output('MaHD', sql.Int)
        .output('SoDangKyTao', sql.Int)
        .execute('dbo.sp_LapHoaDonGoi');
      if (!Number.isInteger(result.output.MaHD)) throw new Error('sp_LapHoaDonGoi không trả MaHD.');
      return { MaHD: result.output.MaHD, SoDangKyTao: result.output.SoDangKyTao };
    },
    // Hóa đơn gần đây của hội viên (SCRUM-90). maCN null: mọi chi nhánh.
    async hoaDonCuaHoiVien(maHV, maCN, soDong) {
      return table(await request()
        .input('MaHV', sql.Int, maHV)
        .input('MaCN', sql.Int, maCN ?? null)
        .input('SoDong', sql.Int, soDong)
        .execute('dbo.sp_HoaDonCuaHoiVien'));
    },
    // sp_XemHoaDon trả 3 bảng: đầu hóa đơn, dòng hóa đơn, đăng ký tạo ra.
    async xemHoaDon(maHD) {
      const result = await request().input('MaHD', sql.Int, maHD).execute('dbo.sp_XemHoaDon');
      const dau = table(result, 0)[0];
      return dau ? { ...dau, ChiTiet: table(result, 1), DangKyMoi: table(result, 2) } : null;
    },
  };
}
