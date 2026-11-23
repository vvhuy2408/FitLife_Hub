const dateColumns = new Set(['NgayBatDau', 'NgayHetHan', 'NgayTap', 'NgayDo']);
export function normalizeRow(row) {
  return Object.fromEntries(Object.entries(row).map(([key, value]) => [key,
    value instanceof Date ? (dateColumns.has(key) ? value.toISOString().slice(0, 10) : value.toISOString())
      : key === 'MaCheckIn' && value !== null ? String(value) : typeof value === 'bigint' ? String(value) : value]));
}
const rows = result => (result.recordset || []).map(normalizeRow);
const asDate = day => new Date(day + 'T00:00:00.000Z');
export function createSqlRepository(pool, sql) {
  const request = () => pool.request();
  const history = (maHV, range) => request().input('MaHV', sql.Int, maHV)
    .input('TuNgay', sql.Date, asDate(range.tuNgay)).input('DenNgay', sql.Date, asDate(range.denNgay));
  return {
    async getSession(p) {
      let result;
      if (p.role === 'HoiVien') result = await request().input('MaHV', sql.Int, p.maHV).query(`
        SELECT hv.MaHV,hv.HoTen,hv.MaCN,cn.TenCN FROM dbo.HOI_VIEN hv
        JOIN dbo.CHI_NHANH cn ON cn.MaCN=hv.MaCN WHERE hv.MaHV=@MaHV;`);
      else if (p.role === 'ThietBi') result = await request().input('Gate', sql.Int, p.maThietBi).query(`
        SELECT t.MaThietBi,t.TenThietBi AS HoTen,t.MaCN,cn.TenCN FROM dbo.THIET_BI t
        JOIN dbo.CHI_NHANH cn ON cn.MaCN=t.MaCN
        WHERE t.MaThietBi=@Gate AND t.Loai=N'ThietBiCong';`);
      else result = await request().input('MaNV', sql.Int, p.maNV).input('MaCN', sql.Int, p.maCN).input('Role', sql.NVarChar(50), p.role).query(`
        SELECT ns.MaNV,ns.HoTen,ns.MaCN_HienTai AS MaCN,cn.TenCN FROM dbo.NHAN_SU ns
        JOIN dbo.CHUC_VU cv ON cv.MaChucVu=ns.MaChucVu
        JOIN dbo.CHI_NHANH cn ON cn.MaCN=ns.MaCN_HienTai
        WHERE ns.MaNV=@MaNV AND ns.MaCN_HienTai=@MaCN AND cv.TenCV=@Role
          AND ns.NgayVaoLam<=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))
          AND EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=ns.MaNV AND dc.MaCN=@MaCN
            AND dc.NgayBatDau<=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))
            AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))));`);
      const info = rows(result)[0];
      return info ? { role: p.role, ...info } : null;
    },
    async getGates(p) {
      return rows(await request().input('MaCN', sql.Int, p.maCN ?? null).input('Gate', sql.Int, p.maThietBi ?? null).query(`
        SELECT MaThietBi,MaCN,TenThietBi,TrangThai FROM dbo.THIET_BI
        WHERE Loai=N'ThietBiCong' AND ((@Gate IS NOT NULL AND MaThietBi=@Gate) OR (@Gate IS NULL AND MaCN=@MaCN))
        ORDER BY MaThietBi;`));
    },
    async checkIn({ MaQR, MaThietBi }) {
      const data = rows(await request().input('MaQR', sql.VarChar(8000), MaQR).input('MaThietBi', sql.Int, MaThietBi)
        .execute('dbo.sp_KiemTraCheckIn'))[0];
      if (!data) throw new Error('Check-in returned no result.');
      return data;
    },
    async getGateLog(gateId) {
      return rows(await request().input('Gate', sql.Int, gateId).query(`
        SELECT TOP (20) CONVERT(VARCHAR(20),ci.MaCheckIn) AS MaCheckIn,ci.MaHV,hv.HoTen AS TenHoiVien,ci.MaCN,cn.TenCN,
          ci.MaThietBi,ci.GioVao AS GioVaoUTC,'OK' AS MaKetQua
        FROM dbo.LICH_SU_CHECKIN ci JOIN dbo.HOI_VIEN hv ON hv.MaHV=ci.MaHV
        JOIN dbo.CHI_NHANH cn ON cn.MaCN=ci.MaCN WHERE ci.MaThietBi=@Gate
        ORDER BY ci.GioVao DESC,ci.MaCheckIn DESC;`));
    },
    async getRegistrations(maHV) {
      return rows(await request().input('MaHV', sql.Int, maHV).query(`
        SELECT dk.MaDK,dk.MaHV,dk.MaGoi,g.TenGoi,g.LoaiGoi,dk.MaCN,cn.TenCN,
          dk.NgayDangKy,dk.NgayBatDau,dk.NgayHetHan,dk.SoBuoiTong,dk.SoBuoiConLai,dk.TrangThai,
          giu.SoBuoiDaDat,dk.SoBuoiConLai-giu.SoBuoiDaDat AS SoBuoiKhaDung
        FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
        LEFT JOIN dbo.CHI_NHANH cn ON cn.MaCN=dk.MaCN
        CROSS APPLY(SELECT COUNT(*) AS SoBuoiDaDat FROM dbo.LICH_HEN_PT l WHERE l.MaDK=dk.MaDK AND l.TrangThai=N'DaDat') giu
        WHERE dk.MaHV=@MaHV ORDER BY dk.NgayDangKy DESC,dk.MaDK DESC;`));
    },
    async getCheckInHistory(maHV, range) {
      return rows(await history(maHV, range).query(`
        SELECT CONVERT(VARCHAR(20),ci.MaCheckIn) AS MaCheckIn,ci.MaHV,ci.MaCN,cn.TenCN,ci.MaThietBi,ci.GioVao AS GioVaoUTC
        FROM dbo.LICH_SU_CHECKIN ci JOIN dbo.CHI_NHANH cn ON cn.MaCN=ci.MaCN
        WHERE ci.MaHV=@MaHV AND ci.GioVao>=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@TuNgay))
          AND ci.GioVao<DATEADD(HOUR,-7,CONVERT(DATETIME2(0),DATEADD(DAY,1,@DenNgay)))
        ORDER BY ci.GioVao DESC,ci.MaCheckIn DESC;`));
    },
    async getSessions(maHV, range) {
      return rows(await history(maHV, range).query(`
        SELECT lh.MaLichHen,bt.MaBuoiTap,lh.MaHV,lh.NgayTap,lh.MaHLV,ns.HoTen AS TenHLV,
          bt.NoiDungTap,bt.GhiChuTienDo,dg.MaDanhGia,dg.SoSao,dg.NhanXet,dg.NgayDanhGia,
          CONVERT(BIT,CASE WHEN dg.MaDanhGia IS NULL THEN 0 ELSE 1 END) AS DaDanhGia
        FROM dbo.LICH_HEN_PT lh JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen=lh.MaLichHen
        JOIN dbo.NHAN_SU ns ON ns.MaNV=lh.MaHLV LEFT JOIN dbo.DANH_GIA_PT dg ON dg.MaBuoiTap=bt.MaBuoiTap
        WHERE lh.MaHV=@MaHV AND lh.TrangThai=N'HoanThanh' AND lh.NgayTap BETWEEN @TuNgay AND @DenNgay
        ORDER BY lh.NgayTap DESC,lh.MaLichHen DESC;`));
    },
    async getInBody(maHV, range) {
      return rows(await history(maHV, range).query(`
        SELECT MaInBody,MaHV,MaHLV,MaBuoiTap,NgayDo,ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM,BMI,GhiChu
        FROM dbo.CHI_SO_THE_HINH WHERE MaHV=@MaHV AND NgayDo BETWEEN @TuNgay AND @DenNgay
        ORDER BY NgayDo DESC,MaInBody DESC;`));
    },
    async rate(maHV, { maBuoiTap, soSao, nhanXet }) {
      const row = rows(await request().input('MaHV', sql.Int, maHV).input('MaBuoiTap', sql.Int, maBuoiTap)
        .input('SoSao', sql.Int, soSao).input('NhanXet', sql.NVarChar(500), nhanXet).execute('dbo.sp_GuiDanhGiaPT'))[0];
      if (!row) throw new Error('Rating returned no result.');
      return row;
    },
  };
}
