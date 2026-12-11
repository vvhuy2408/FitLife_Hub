import { rows, asDate } from '../../utils/sql-results.mjs';
import { createSpaRepository } from '../spa/repository.mjs';
export function createMemberRepository(pool, sql) {
  const request = () => pool.request();
  const history = (maHV, range) => request().input('MaHV', sql.Int, maHV)
    .input('TuNgay', sql.Date, asDate(range.tuNgay)).input('DenNgay', sql.Date, asDate(range.denNgay));
  const repository = {
    spa: createSpaRepository(pool, sql),
    async registerMember(data) {
      const result = await request().input('HoTen', sql.NVarChar(100), data.HoTen)
        .input('SDT', sql.VarChar(15), data.SDT).input('CCCD', sql.VarChar(20), data.CCCD)
        .input('NgaySinh', sql.Date, asDate(data.NgaySinh)).input('GioiTinh', sql.NVarChar(10), data.GioiTinh)
        .input('Email', sql.VarChar(100), data.Email).input('MaCN', sql.Int, data.MaCN)
        .input('MaNV', sql.Int, data.MaNV).output('MaHV', sql.Int).execute('dbo.sp_DangKyHoiVien');
      if (!Number.isInteger(result.output.MaHV)) throw new Error('Registration returned no member.');
      return { MaHV: result.output.MaHV };
    },
    async findMemberForCards({ MaHV = null, SDT = null, CCCD = null, MaThe = null, MaQR = null }) {
      const result = await request().input('MaHV', sql.Int, MaHV).input('SDT', sql.VarChar(15), SDT)
        .input('CCCD', sql.VarChar(20), CCCD).input('MaThe', sql.Int, MaThe).input('MaQR', sql.VarChar(255), MaQR).query(`
        DECLARE @HV INT;
        SELECT @HV=MaHV FROM dbo.HOI_VIEN WHERE (@MaHV IS NOT NULL AND MaHV=@MaHV)
          OR (@SDT IS NOT NULL AND SDT=@SDT) OR (@CCCD IS NOT NULL AND CCCD=@CCCD);
        IF @MaThe IS NOT NULL SELECT @HV=MaHV FROM dbo.THE_HOI_VIEN WHERE MaThe=@MaThe;
        IF @MaQR IS NOT NULL SELECT @HV=MaHV FROM dbo.THE_HOI_VIEN WHERE MaQR=@MaQR;
        SELECT h.MaHV,h.HoTen,h.SDT,h.CCCD,h.NgaySinh,h.GioiTinh,h.Email,h.MaCN,cn.TenCN,
          tk.DiemHienTai,hang.TenHang,
          CONVERT(BIT,CASE WHEN EXISTS(SELECT 1 FROM dbo.DANG_KY_GOI dk
            JOIN dbo.HOA_DON hd ON hd.MaHD=dk.MaHD AND hd.MaHV=dk.MaHV
            WHERE dk.MaHV=h.MaHV AND hd.NgayLap<=CONVERT(DATETIME2(0),SYSUTCDATETIME())
              AND EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON ct WHERE ct.MaHD=hd.MaHD AND ct.MaGoi=dk.MaGoi AND ct.SoLuong>0))
            THEN 1 ELSE 0 END) AS DaMuaGoi
        FROM dbo.HOI_VIEN h JOIN dbo.CHI_NHANH cn ON cn.MaCN=h.MaCN
        LEFT JOIN dbo.TAI_KHOAN_LOYALTY tk ON tk.MaHV=h.MaHV
        LEFT JOIN dbo.HANG_HOI_VIEN hang ON hang.MaHang=tk.MaHang WHERE h.MaHV=@HV;
        SELECT MaThe,MaHV,MaQR,NgayKichHoat,TrangThai,
          CONVERT(BIT,CASE WHEN MaThe=@MaThe OR MaQR=@MaQR THEN 1 ELSE 0 END) AS DuocTraCuu
        FROM dbo.THE_HOI_VIEN WHERE MaHV=@HV ORDER BY MaThe DESC;`);
      const member = rows(result)[0];
      return member ? { ...member, NgaySinh: member.NgaySinh?.slice(0, 10),
        The: rows({ recordset: result.recordsets[1] }) } : null;
    },
    async manageCard({ MaHV, ThaoTac, MaThe }) {
      const result = await request().input('MaHV', sql.Int, MaHV).input('ThaoTac', sql.VarChar(10), ThaoTac)
        .input('MaThe', sql.Int, MaThe).output('MaTheMoi', sql.Int).execute('dbo.sp_QuanLyTheHoiVien');
      return { MaHV, MaThe: result.output.MaTheMoi ?? MaThe, ThaoTac };
    },
    async searchMemberNames(hoTen) {
      // Tìm chuỗi tên theo nghĩa đen; không cho %, _ hoặc [] thành wildcard.
      const pattern = '%' + hoTen.replace(/[~%_\[\]]/g, '~$&') + '%';
      const matches = rows(await request().input('Pattern', sql.NVarChar(202), pattern).query(`
        SELECT TOP(51) hv.MaHV,hv.HoTen,cn.TenCN,
          LEFT(hv.SDT,4)+'***'+RIGHT(hv.SDT,3) AS SDTAn
        FROM dbo.HOI_VIEN hv JOIN dbo.CHI_NHANH cn ON cn.MaCN=hv.MaCN
        WHERE hv.HoTen LIKE @Pattern ESCAPE N'~' ORDER BY hv.HoTen,hv.MaHV;`));
      return { KetQua: matches.slice(0, 50), ConKetQua: matches.length > 50 };
    },
    async lookupMember(lookup) {
      const profile = await repository.findMemberForCards(lookup);
      if (!profile) return null;
      const matched = profile.The.find(c => c.DuocTraCuu);
      return { ...profile, MaTheTraCuu: matched?.MaThe ?? null,
        DangKy: await repository.getRegistrations(profile.MaHV) };
    },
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
  return repository;
}
