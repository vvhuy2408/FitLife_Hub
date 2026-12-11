import { rows, asDate } from '../../utils/sql-results.mjs';

// Ca/ngày theo giờ Việt Nam; chỉ SP mới ghi lịch và kiểm tra lại dưới khóa.
const start = (alias, date) => `DATEADD(SECOND,DATEDIFF(SECOND,CONVERT(TIME(0),'00:00'),${alias}.GioBatDau),CONVERT(DATETIME2(7),${date}))`;
export function createSpaRepository(pool, sql) {
  const request = () => pool.request();
  return {
    async getServices() {
      const result = await request().query(`SELECT CONVERT(CHAR(10),DATEADD(HOUR,7,SYSUTCDATETIME()),23) AS NgayVN;
        SELECT MaChuyenMon,TenChuyenMon FROM dbo.CHUYEN_MON WHERE LoaiChuyenMon=N'Spa' ORDER BY MaChuyenMon;`);
      return { NgayVN: result.recordsets[0][0].NgayVN, DichVu: rows({ recordset: result.recordsets[1] }) };
    },
    async getTickets(maHV) {
      return rows(await request().input('MaHV', sql.Int, maHV).query(`
        SELECT hd.MaHD,hd.MaCN,cn.TenCN,hd.NgayLap,hd.ThanhTien,g.TenGoi,l.MaLichSpa,
          COALESCE(l.TrangThai,N'ChuaDatLich') AS TrangThaiSuDung
        FROM dbo.HOA_DON hd JOIN dbo.CHI_NHANH cn ON cn.MaCN=hd.MaCN
        JOIN dbo.CHI_TIET_HOA_DON ct ON ct.MaHD=hd.MaHD JOIN dbo.GOI_DICH_VU g ON g.MaGoi=ct.MaGoi
        LEFT JOIN dbo.LICH_HEN_SPA l ON l.MaHD=hd.MaHD AND l.TrangThai<>N'DaHuy'
        WHERE hd.MaHV=@MaHV AND hd.KenhBan=N'TaiQuay' AND hd.NgayLap<=CONVERT(DATETIME2(0),SYSUTCDATETIME())
          AND ct.SoLuong=1 AND ct.MaSP IS NULL AND g.LoaiGoi=N'VeSpaLe'
          AND 1=(SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON other WHERE other.MaHD=hd.MaHD)
        ORDER BY hd.NgayLap DESC,hd.MaHD DESC;`));
    },
    async getAppointments(maHV, range) {
      return rows(await request().input('MaHV', sql.Int, maHV).input('TuNgay', sql.Date, asDate(range.tuNgay))
        .input('DenNgay', sql.Date, asDate(range.denNgay)).query(`
        SELECT l.MaLichSpa,l.MaHV,l.MaHD,l.MaCN,cn.TenCN,l.MaKTV,ns.HoTen AS TenKTV,l.MaChuyenMon,cm.TenChuyenMon,
          CONVERT(CHAR(10),l.NgayHen,23) AS NgayHen,l.MaCa,c.TenCa,
          CONVERT(CHAR(5),c.GioBatDau,108) AS GioBatDau,CONVERT(CHAR(5),c.GioKetThuc,108) AS GioKetThuc,l.TrangThai,l.ThoiDiemHuy,
          CONVERT(BIT,CASE WHEN l.TrangThai=N'DaDat' AND DATEADD(HOUR,7,SYSUTCDATETIME())<=DATEADD(HOUR,-2,${start('c','l.NgayHen')}) THEN 1 ELSE 0 END) AS CoTheDoiHuy
        FROM dbo.LICH_HEN_SPA l JOIN dbo.CHI_NHANH cn ON cn.MaCN=l.MaCN
        JOIN dbo.NHAN_SU ns ON ns.MaNV=l.MaKTV JOIN dbo.CHUYEN_MON cm ON cm.MaChuyenMon=l.MaChuyenMon
        JOIN dbo.CA_DAY c ON c.MaCa=l.MaCa
        WHERE l.MaHV=@MaHV AND l.NgayHen BETWEEN @TuNgay AND @DenNgay ORDER BY l.NgayHen DESC,c.GioBatDau,l.MaLichSpa DESC;`));
    },
    async getSlots({ maCN, maChuyenMon, ngayHen, maLichSpa }) {
      return rows(await request().input('MaCN', sql.Int, maCN).input('MaChuyenMon', sql.Int, maChuyenMon)
        .input('NgayHen', sql.Date, asDate(ngayHen)).input('MaLichSpa', sql.Int, maLichSpa).query(`
        SELECT k.MaKTV,ns.HoTen AS TenKTV,c.MaCa,c.TenCa,
          CONVERT(CHAR(5),c.GioBatDau,108) AS GioBatDau,CONVERT(CHAR(5),c.GioKetThuc,108) AS GioKetThuc
        FROM dbo.KY_THUAT_VIEN k JOIN dbo.NHAN_SU ns ON ns.MaNV=k.MaKTV
        JOIN dbo.KTV_CHUYEN_MON km ON km.MaKTV=k.MaKTV AND km.MaChuyenMon=@MaChuyenMon
        JOIN dbo.CHUYEN_MON cm ON cm.MaChuyenMon=km.MaChuyenMon AND cm.LoaiChuyenMon=N'Spa'
        CROSS JOIN dbo.CA_DAY c JOIN dbo.CHI_NHANH cn ON cn.MaCN=@MaCN
        WHERE k.TrangThai=N'DangLamViec' AND cn.TrangThai=N'HoatDong'
          AND c.GioBatDau>=cn.GioMoCua AND c.GioKetThuc<=cn.GioDongCua
          AND ${start('c','@NgayHen')}>DATEADD(HOUR,7,SYSUTCDATETIME())
          AND 1=(SELECT COUNT(*) FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=k.MaKTV
            AND dc.NgayBatDau<=@NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@NgayHen))
          AND EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEU_CHUYEN dc WHERE dc.MaNV=k.MaKTV AND dc.MaCN=@MaCN
            AND dc.NgayBatDau<=@NgayHen AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc>=@NgayHen))
          AND NOT EXISTS(SELECT 1 FROM dbo.LICH_HEN_SPA l JOIN dbo.CA_DAY old ON old.MaCa=l.MaCa
            WHERE l.MaKTV=k.MaKTV AND l.NgayHen=@NgayHen AND l.TrangThai<>N'DaHuy'
              AND (@MaLichSpa IS NULL OR l.MaLichSpa<>@MaLichSpa)
              AND old.GioBatDau<c.GioKetThuc AND old.GioKetThuc>c.GioBatDau)
        ORDER BY c.GioBatDau,k.MaKTV;`));
    },
    async book(maHV, data, maLichSpa = null) {
      const result = await request().input('MaHV', sql.Int, maHV).input('MaHD', sql.Int, data.maHD)
        .input('MaKTV', sql.Int, data.maKTV).input('MaChuyenMon', sql.Int, data.maChuyenMon)
        .input('NgayHen', sql.Date, asDate(data.ngayHen)).input('MaCa', sql.Int, data.maCa)
        .output('MaLichSpa', sql.Int, maLichSpa).execute('dbo.sp_DatLichHenSpa');
      if (!Number.isInteger(result.output.MaLichSpa)) throw new Error('Spa booking returned no ID.');
      return { MaLichSpa: result.output.MaLichSpa };
    },
    async cancel(maHV, maLichSpa) {
      await request().input('MaHV', sql.Int, maHV).input('MaLichSpa', sql.Int, maLichSpa).execute('dbo.sp_HuyLichHenSpa');
      return { MaLichSpa: maLichSpa, TrangThai: 'DaHuy' };
    },
  };
}
