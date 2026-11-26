import { rows, asDate } from '../../utils/sql-results.mjs';
export function createMemberRepository(pool, sql) {
  const request = () => pool.request();
  const history = (maHV, range) => request().input('MaHV', sql.Int, maHV)
    .input('TuNgay', sql.Date, asDate(range.tuNgay)).input('DenNgay', sql.Date, asDate(range.denNgay));
  return {
    async getRegistrations(maHV) {
      return rows(await request().input('MaHV', sql.Int, maHV).query(`
        DECLARE @NgayVN DATE = CONVERT(DATE, DATEADD(HOUR, 7, SYSUTCDATETIME()));
        SELECT dk.MaDK,dk.MaHV,dk.MaGoi,g.TenGoi,g.LoaiGoi,dk.MaCN,cn.TenCN,
          dk.NgayDangKy,dk.NgayBatDau,dk.NgayHetHan,dk.SoBuoiTong,dk.SoBuoiConLai,dk.TrangThai,
          CASE
            WHEN dk.TrangThai <> N'DangHoatDong' THEN N'KhongHieuLuc'
            WHEN dk.NgayBatDau > @NgayVN THEN N'ChuaBatDau'
            WHEN g.LoaiGoi = N'TronGoi' AND dk.NgayHetHan < @NgayVN THEN N'HetHan'
            WHEN g.LoaiGoi = N'GoiPT' AND dk.SoBuoiConLai = 0 THEN N'HetBuoi'
            WHEN (g.LoaiGoi = N'TronGoi' AND dk.NgayHetHan >= @NgayVN)
              OR (g.LoaiGoi = N'GoiPT' AND dk.SoBuoiConLai > 0) THEN N'ConHieuLuc'
            ELSE N'KhongHieuLuc'
          END AS TinhTrangSuDung,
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
