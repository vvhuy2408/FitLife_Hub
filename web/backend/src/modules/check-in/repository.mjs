import { rows } from '../../utils/sql-results.mjs';
import { createCheckInReportsRepository } from './reports-repository.mjs';
export function createCheckInRepository(pool, sql) {
  const request = () => pool.request();
  return {
    ...createCheckInReportsRepository(pool, sql),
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
  };
}
