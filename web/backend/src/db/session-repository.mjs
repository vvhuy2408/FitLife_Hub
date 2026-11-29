import { rows } from '../utils/sql-results.mjs';
export function createSessionRepository(pool, sql) {
  const request = () => pool.request();
  const member = maHV => request().input('MaHV', sql.Int, maHV).query(`
    SELECT hv.MaHV,hv.HoTen,hv.MaCN,cn.TenCN FROM dbo.HOI_VIEN hv
    JOIN dbo.CHI_NHANH cn ON cn.MaCN=hv.MaCN WHERE hv.MaHV=@MaHV;`);
  const staff = (maNV, scope) => {
    const staffRequest = request().input('MaNV', sql.Int, maNV);
    const roleFilter = scope
      ? 'cv.TenCV=@Role AND (@Role=N\'GiamDoc\' OR ns.MaCN_HienTai=@MaCN)'
      : `cv.TenCV IN (N'LeTan',N'QuanLy',N'GiamDoc',N'NhanVienBanHang',N'PT')
          AND (cv.TenCV<>N'PT' OR EXISTS(SELECT 1 FROM dbo.HUAN_LUYEN_VIEN hlv WHERE hlv.MaHLV=ns.MaNV AND hlv.TrangThai=N'DangLamViec'))`;
    if (scope) staffRequest.input('MaCN', sql.Int, scope.maCN ?? null).input('Role', sql.NVarChar(50), scope.role);
    return staffRequest.query(`
      DECLARE @Today DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
      SELECT ns.MaNV,ns.HoTen,ns.MaCN_HienTai AS MaCN,cn.TenCN,cv.TenCV AS role FROM dbo.NHAN_SU ns
      JOIN dbo.CHUC_VU cv ON cv.MaChucVu=ns.MaChucVu
      JOIN dbo.CHI_NHANH cn ON cn.MaCN=ns.MaCN_HienTai
      WHERE ns.MaNV=@MaNV
        AND ${roleFilter}
        AND ns.NgayVaoLam<=@Today
        AND EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=ns.MaNV AND dc.MaCN=ns.MaCN_HienTai
          AND dc.NgayBatDau<=@Today AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@Today));`);
  };
  return {
    async getMemberEmail(maHV) {
      const result = await request().input('MaHV', sql.Int, maHV)
        .query('SELECT Email FROM dbo.HOI_VIEN WHERE MaHV=@MaHV;');
      return rows(result)[0]?.Email;
    },
    async getLoginIdentity(kind, id) {
      const info = rows(await (kind === 'HoiVien' ? member(id) : staff(id)))[0];
      if (!info) return null;
      if (kind === 'HoiVien') return { role: 'HoiVien', ...info };
      return info.role === 'PT' ? { ...info, MaHLV: info.MaNV } : info;
    },
    async getSession(p) {
      let result;
      if (p.role === 'HoiVien') result = await member(p.maHV);
      else if (p.role === 'ThietBi') result = await request().input('Gate', sql.Int, p.maThietBi).query(`
        SELECT t.MaThietBi,t.TenThietBi AS HoTen,t.MaCN,cn.TenCN FROM dbo.THIET_BI t
        JOIN dbo.CHI_NHANH cn ON cn.MaCN=t.MaCN
        WHERE t.MaThietBi=@Gate AND t.Loai=N'ThietBiCong';`);
      else result = await staff(p.maNV, p);
      const info = rows(result)[0];
      return info ? { ...info, role: p.role } : null;
    },
  };
}
