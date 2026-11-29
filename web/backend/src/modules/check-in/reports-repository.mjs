import { asDate, normalizeRow } from '../../utils/sql-results.mjs';

const wall = value => value instanceof Date ? value.toISOString().slice(0, 19).replace('T', ' ') : value;
export function createCheckInReportsRepository(pool, sql) {
  return {
    async getAttendance(maCN, { ngay, tuGio, denGio }) {
      const r = await pool.request().input('MaCN', sql.Int, maCN).input('NgayVN', sql.Date, asDate(ngay))
        .input('TuGio', sql.Int, tuGio).input('DenGio', sql.Int, denGio).execute('dbo.sp_DanhSachCheckInTheoGio');
      const devices = (await pool.request().input('MaCN', sql.Int, maCN)
        .query('SELECT MaThietBi,TenThietBi FROM dbo.THIET_BI WHERE MaCN=@MaCN;')).recordset;
      const names = new Map(devices.map(d => [d.MaThietBi, d.TenThietBi]));
      return { logs: (r.recordsets[0] || []).map(row => ({ ...normalizeRow(row), GioVaoVN: wall(row.GioVaoVN), TenThietBi: names.get(row.MaThietBi) ?? `Cổng #${row.MaThietBi}` })),
        hours: (r.recordsets[1] || []).map(normalizeRow) };
    },
    async getFollowUp(maCN) {
      // Tái sử dụng đúng tiêu chí/phạm vi của Task 7; bảng biến chỉ chứa kết quả đọc.
      const r = await pool.request().input('MaCN', sql.Int, maCN).query(`
        DECLARE @Ngay DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
        DECLARE @D TABLE(MaHV INT,HoTen NVARCHAR(100),SDT VARCHAR(15),MaDK INT,LoaiGoi NVARCHAR(50),NgayHetHan DATE,
          SoBuoiConLai INT,LanCuoi DATETIME2(7),SapHet BIT,LauNgayChuaQuayLai BIT);
        INSERT @D EXEC dbo.sp_HoiVienCanChamSoc @MaCN=@MaCN,@NgayVN=@Ngay;
        SELECT d.*,g.TenGoi,dk.NgayBatDau,dk.MaCN AS MaCN_PT,h.MaCN AS MaCNHoSo,
          DATEADD(HOUR,7,d.LanCuoi) AS LanCuoiVN,
          DATEDIFF(DAY,COALESCE(CONVERT(DATE,DATEADD(HOUR,7,d.LanCuoi)),dk.NgayBatDau),@Ngay) AS SoNgayVang
        FROM @D d JOIN dbo.DANG_KY_GOI dk ON dk.MaDK=d.MaDK JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
        JOIN dbo.HOI_VIEN h ON h.MaHV=d.MaHV ORDER BY d.MaHV,d.MaDK;
        SELECT @Ngay AS NgayVN;`);
      return { ngay: (r.recordsets[1][0].NgayVN instanceof Date ? r.recordsets[1][0].NgayVN.toISOString().slice(0, 10) : r.recordsets[1][0].NgayVN),
        registrations: (r.recordsets[0] || []).map(row => ({ ...normalizeRow(row), LanCuoiVN: wall(row.LanCuoiVN) })) };
    },
  };
}
