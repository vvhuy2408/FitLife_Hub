import { rows } from '../utils/sql-results.mjs';
export function createSessionRepository(pool, sql) {
  const request = () => pool.request();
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
      else result = await request().input('MaNV', sql.Int, p.maNV).input('MaCN', sql.Int, p.maCN ?? null).input('Role', sql.NVarChar(50), p.role).query(`
        SELECT ns.MaNV,ns.HoTen,ns.MaCN_HienTai AS MaCN,cn.TenCN FROM dbo.NHAN_SU ns
        JOIN dbo.CHUC_VU cv ON cv.MaChucVu=ns.MaChucVu
        JOIN dbo.CHI_NHANH cn ON cn.MaCN=ns.MaCN_HienTai
        WHERE ns.MaNV=@MaNV AND cv.TenCV=@Role AND (@Role=N'GiamDoc' OR ns.MaCN_HienTai=@MaCN)
          AND ns.NgayVaoLam<=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))
          AND EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=ns.MaNV AND dc.MaCN=ns.MaCN_HienTai
            AND dc.NgayBatDau<=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))
            AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))));`);
      const info = rows(result)[0];
      return info ? { role: p.role, ...info } : null;
    },
  };
}
