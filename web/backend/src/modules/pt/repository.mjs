import { ApiError } from './errors.mjs';

const dateColumns = new Set(['NgayTap', 'NgayDo', 'NgayBatDau', 'NgayHetHan', 'HanHoanThanh',
  'DauThang', 'CuoiThang', 'DauKPI', 'NgayBaoCao', 'NgayTapGanNhat']);
const timeColumns = new Set(['GioBatDau', 'GioKetThuc']);

function normalizedRow(row) {
  return Object.fromEntries(Object.entries(row).map(([key, value]) => {
    if (value instanceof Date) {
      if (dateColumns.has(key)) return [key, value.toISOString().slice(0, 10)];
      if (timeColumns.has(key)) return [key, value.toISOString().slice(11, 19)];
      return [key, value.toISOString()];
    }
    return [key, typeof value === 'bigint' ? value.toString() : value];
  }));
}

function rows(result) { return (result.recordset ?? []).map(normalizedRow); }
function resultRows(result, index = 0) {
  return (result.recordsets?.[index] ?? (index === 0 ? result.recordset : null) ?? []).map(normalizedRow);
}
function one(result) {
  const data = rows(result)[0];
  if (!data) throw new Error('SQL procedure returned no result row.');
  return data;
}
const asDate = (value) => new Date(`${value}T00:00:00.000Z`);

// pool do ứng dụng sở hữu. Mỗi request gọi SP độc lập: SP Task6/7 tự quản transaction.
// Dùng driver module tương ứng với pool (mssql hoặc mssql/msnodesqlv8).
export function createSqlPtRepository(pool, sql) {
  if (!pool || !sql) throw new TypeError('Cần pool SQL đã kết nối và driver mssql.');
  const request = () => pool.request();
  const registrations = `
    SELECT dk.MaDK,dk.MaHV,dk.MaGoi,g.TenGoi,dk.MaCN,cn.TenCN,
           dk.NgayBatDau,dk.NgayHetHan,dk.TrangThai,dk.SoBuoiTong,dk.SoBuoiConLai,
           giu.SoBuoiDaDat,dk.SoBuoiConLai-giu.SoBuoiDaDat AS SoBuoiKhaDung
    FROM dbo.DANG_KY_GOI dk
    JOIN dbo.GOI_DICH_VU g ON g.MaGoi=dk.MaGoi
    JOIN dbo.CHI_NHANH cn ON cn.MaCN=dk.MaCN
    CROSS APPLY (SELECT COUNT(*) AS SoBuoiDaDat FROM dbo.LICH_HEN_PT l
                 WHERE l.MaDK=dk.MaDK AND l.TrangThai=N'DaDat') giu
    WHERE dk.MaHV=@MaHV AND g.LoaiGoi=N'GoiPT'
      AND dk.TrangThai=N'DangHoatDong' AND dk.NgayHetHan IS NULL
      AND dk.SoBuoiConLai>0`;

  return {
    async getProfiles({ maCN, ngayTap }) {
      return rows(await request().input('MaCN', sql.Int, maCN).input('NgayTap', sql.Date, asDate(ngayTap))
        .execute('dbo.sp_TraCuuHoSoPT'));
    },
    async updateProgress(maHLV, { maBuoiTap, noiDungTap, ghiChuTienDo }) {
      return one(await request().input('MaHLV', sql.Int, maHLV).input('MaBuoiTap', sql.Int, maBuoiTap)
        .input('NoiDungTap', sql.NVarChar(500), noiDungTap).input('GhiChuTienDo', sql.NVarChar(500), ghiChuTienDo)
        .execute('dbo.sp_CapNhatTienDoBuoiPT'));
    },
    async getPerformance(maHLV, { nam, thang, ngayBaoCao }) {
      const result = await request().input('MaHLV', sql.Int, maHLV).input('Nam', sql.Int, nam).input('Thang', sql.Int, thang)
        .input('NgayBaoCao', sql.Date, ngayBaoCao === null ? null : asDate(ngayBaoCao))
        .execute('dbo.sp_XemHieuSuatCaNhanPT');
      const tongHop = resultRows(result)[0];
      if (!tongHop) throw new Error('SQL performance procedure returned no summary.');
      return { tongHop, theoChiNhanh: resultRows(result, 1) };
    },
    async getBranchPerformance(maNguoiXem, { maCN, nam, thang, ngayBaoCao }) {
      return rows(await request().input('MaNguoiXem', sql.Int, maNguoiXem).input('MaCN', sql.Int, maCN)
        .input('Nam', sql.Int, nam).input('Thang', sql.Int, thang)
        .input('NgayBaoCao', sql.Date, ngayBaoCao === null ? null : asDate(ngayBaoCao))
        .execute('dbo.sp_XemHieuSuatPTChiNhanh'));
    },
    async getStudents(maHLV, ngayXem) {
      const students = rows(await request().input('MaHLV', sql.Int, maHLV)
        .input('NgayXem', sql.Date, ngayXem === null ? null : asDate(ngayXem)).execute('dbo.sp_XemHocVienPT'));
      if (!students.length) return [];
      // Bổ sung tiến độ từ đúng PT và tập đăng ký do SP có kiểm quyền vừa trả.
      // Một truy vấn cho cả danh sách; mã đăng ký truyền bằng tham số JSON, không ghép vào SQL.
      const latest = rows(await request().input('MaHLV', sql.Int, maHLV)
        .input('DangKy', sql.NVarChar(sql.MAX), JSON.stringify(students.map((student) => student.MaDK))).query(`
          SELECT scope.MaDK,p.MaBuoiTapGanNhat,p.NgayTapGanNhat,p.ThoiDiemHoanThanhGanNhat,
                 p.NoiDungTapGanNhat,p.GhiChuTienDoGanNhat
          FROM OPENJSON(@DangKy) WITH (MaDK INT '$') AS scope
          OUTER APPLY (
            SELECT TOP (1) b.MaBuoiTap AS MaBuoiTapGanNhat,l.NgayTap AS NgayTapGanNhat,
                   b.ThoiDiemHoanThanh AS ThoiDiemHoanThanhGanNhat,
                   b.NoiDungTap AS NoiDungTapGanNhat,b.GhiChuTienDo AS GhiChuTienDoGanNhat
            FROM dbo.LICH_HEN_PT l JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaLichHen=l.MaLichHen
            WHERE l.MaDK=scope.MaDK AND l.MaHLV=@MaHLV AND l.TrangThai=N'HoanThanh'
            ORDER BY l.NgayTap DESC,b.ThoiDiemHoanThanh DESC,b.MaBuoiTap DESC
          ) p;`));
      const byRegistration = new Map(latest.map((progress) => [progress.MaDK, progress]));
      return students.map((student) => ({ ...student, ...{
        MaBuoiTapGanNhat: null, NgayTapGanNhat: null, ThoiDiemHoanThanhGanNhat: null,
        NoiDungTapGanNhat: null, GhiChuTienDoGanNhat: null,
      }, ...byRegistration.get(student.MaDK) }));
    },
    async getGoals(maHV) {
      const result = await request().input('MaHV', sql.Int, maHV).execute('dbo.sp_XemMucTieuTapLuyen');
      return { mucTieu: resultRows(result), inBodyGanNhat: resultRows(result, 1)[0] ?? null };
    },
    async saveGoal(maHV, { maMucTieu, loaiMucTieu, canNangMucTieu, hanHoanThanh, trangThai }) {
      return one(await request().input('MaHV', sql.Int, maHV).input('LoaiMucTieu', sql.NVarChar(50), loaiMucTieu)
        .input('CanNangMucTieu', sql.Decimal(5, 2), canNangMucTieu)
        .input('HanHoanThanh', sql.Date, hanHoanThanh === null ? null : asDate(hanHoanThanh))
        .input('TrangThai', sql.NVarChar(20), trangThai).output('MaMucTieu', sql.Int, maMucTieu)
        .execute('dbo.sp_LuuMucTieuTapLuyen'));
    },
    async getRegistrations(maHV) {
      return rows(await request().input('MaHV', sql.Int, maHV).query(`${registrations} ORDER BY dk.MaDK;`));
    },
    async getMemberBookings(maHV, { tuNgay, denNgay }) {
      return rows(await request().input('MaHV', sql.Int, maHV)
        .input('TuNgay', sql.Date, asDate(tuNgay)).input('DenNgay', sql.Date, asDate(denNgay)).query(`
          SELECT l.MaLichHen,l.MaHV,hv.HoTen AS HoTenHoiVien,l.MaHLV,n.HoTen AS HoTenHLV,
                 l.MaDK,l.MaCN,cn.TenCN,l.NgayTap,l.MaCa,c.TenCa,c.GioBatDau,c.GioKetThuc,
                 l.TrangThai,l.ThoiDiemHuy AS ThoiDiemHuyUTC,d.SoBuoiConLai,b.MaBuoiTap
          FROM dbo.LICH_HEN_PT l
          JOIN dbo.HOI_VIEN hv ON hv.MaHV=l.MaHV
          JOIN dbo.NHAN_SU n ON n.MaNV=l.MaHLV
          JOIN dbo.CA_DAY c ON c.MaCa=l.MaCa
          JOIN dbo.DANG_KY_GOI d ON d.MaDK=l.MaDK
          JOIN dbo.CHI_NHANH cn ON cn.MaCN=l.MaCN
          LEFT JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaLichHen=l.MaLichHen
          WHERE l.MaHV=@MaHV AND l.NgayTap BETWEEN @TuNgay AND @DenNgay
          ORDER BY l.NgayTap,c.GioBatDau,l.MaLichHen;`));
    },
    async getAvailableSlots(maHV, { maDK, ngayTap }) {
      const source = rows(await request().input('MaHV', sql.Int, maHV).input('MaDK', sql.Int, maDK)
        .query(`${registrations} AND dk.MaDK=@MaDK;`))[0];
      // Một mã không thuộc chủ và một mã không tồn tại có cùng phản hồi.
      if (!source) throw new ApiError(404, 'REGISTRATION_NOT_FOUND', 'Không tìm thấy đăng ký PT đang hoạt động của bạn.');
      if (ngayTap < source.NgayBatDau) throw new ApiError(409, '56006', 'Đăng ký chưa bắt đầu vào ngày tập.');
      if (source.SoBuoiKhaDung <= 0) throw new ApiError(409, '56007', 'Gói không còn buổi khả dụng sau các lịch giữ chỗ.');
      return rows(await request().input('MaHV', sql.Int, maHV).input('MaCN', sql.Int, source.MaCN)
        .input('NgayTap', sql.Date, asDate(ngayTap)).input('MaHLV', sql.Int, null)
        .execute('dbo.sp_TraCuuLichTrongPT'));
    },
    async book(maHV, { maDK, maHLV, maCN, ngayTap, maCa }) {
      return one(await request().input('MaHV', sql.Int, maHV).input('MaDK', sql.Int, maDK)
        .input('MaHLV', sql.Int, maHLV).input('MaCN', sql.Int, maCN)
        .input('NgayTap', sql.Date, asDate(ngayTap)).input('MaCa', sql.Int, maCa)
        .output('MaLichHen', sql.Int).execute('dbo.sp_DatLichHenPT'));
    },
    async cancel(maHV, maLichHen) {
      return one(await request().input('MaHV', sql.Int, maHV).input('MaLichHen', sql.Int, maLichHen)
        .execute('dbo.sp_HuyLichHenPT'));
    },
    async getTeachingSchedule(maHLV, ngayTap) {
      return rows(await request().input('MaHLV', sql.Int, maHLV).input('NgayTap', sql.Date, asDate(ngayTap))
        .execute('dbo.sp_XemLichDayPT'));
    },
    async getNextTeachingDay(maHLV, tuNgay) {
      return rows(await request().input('MaHLV', sql.Int, maHLV).input('TuNgay', sql.Date, asDate(tuNgay))
        .query(`SELECT TOP (1) l.NgayTap FROM dbo.LICH_HEN_PT l JOIN dbo.CA_DAY c ON c.MaCa=l.MaCa
          WHERE l.MaHLV=@MaHLV AND l.NgayTap>=@TuNgay AND l.TrangThai=N'DaDat'
            AND (l.NgayTap>CONVERT(date,DATEADD(hour,7,SYSUTCDATETIME()))
              OR (l.NgayTap=CONVERT(date,DATEADD(hour,7,SYSUTCDATETIME())) AND c.GioBatDau>=CONVERT(time,DATEADD(hour,7,SYSUTCDATETIME()))))
          ORDER BY l.NgayTap,c.GioBatDau,l.MaLichHen`))[0] ?? null;
    },
    async complete(maHLV, { maLichHen, noiDungTap, ghiChuTienDo }) {
      return one(await request().input('MaHLV', sql.Int, maHLV).input('MaLichHen', sql.Int, maLichHen)
        .input('NoiDungTap', sql.NVarChar(500), noiDungTap).input('GhiChuTienDo', sql.NVarChar(500), ghiChuTienDo)
        .output('MaBuoiTap', sql.Int).execute('dbo.sp_HoanThanhBuoiPT'));
    },
    async getInBody(maHLV, maBuoiTap) {
      const source = (await request().input('MaBuoiTap', sql.Int, maBuoiTap).query(`
        SELECT l.MaHLV,l.TrangThai FROM dbo.CHI_TIET_BUOI_TAP b
        JOIN dbo.LICH_HEN_PT l ON l.MaLichHen=b.MaLichHen WHERE b.MaBuoiTap=@MaBuoiTap;`)).recordset[0];
      if (!source) throw new ApiError(404, 'SESSION_NOT_FOUND', 'Buổi tập không tồn tại.');
      if (source.MaHLV !== maHLV) throw new ApiError(403, 'FORBIDDEN', 'Chỉ PT phụ trách được xem InBody của buổi tập.');
      if (source.TrangThai !== 'HoanThanh') throw new ApiError(409, '58107', 'Chỉ được xem InBody của buổi đã hoàn thành.');
      return rows(await request().input('MaBuoiTap', sql.Int, maBuoiTap).input('MaHLV', sql.Int, maHLV).query(`
        SELECT i.MaInBody,i.MaBuoiTap,i.MaHV,i.MaHLV,i.NgayDo,i.ChieuCao,i.CanNang,
               i.TyLeMo_PBF,i.KhoiLuongCo_SMM,i.BMI,i.GhiChu
        FROM dbo.CHI_SO_THE_HINH i
        JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaBuoiTap=i.MaBuoiTap
        JOIN dbo.LICH_HEN_PT l ON l.MaLichHen=b.MaLichHen
        WHERE i.MaBuoiTap=@MaBuoiTap AND i.MaHLV=@MaHLV
          AND l.MaHLV=@MaHLV AND l.TrangThai=N'HoanThanh'
        ORDER BY i.NgayDo DESC,i.MaInBody DESC;`));
    },
    async saveInBody(maHLV, input) {
      return one(await request().input('MaHLV', sql.Int, maHLV).input('MaHV', sql.Int, input.maHV)
        .input('MaBuoiTap', sql.Int, input.maBuoiTap).input('NgayDo', sql.Date, asDate(input.ngayDo))
        .input('ChieuCao', sql.Decimal(5, 2), input.chieuCao).input('CanNang', sql.Decimal(5, 2), input.canNang)
        .input('TyLeMo_PBF', sql.Decimal(5, 2), input.tyLeMoPBF).input('KhoiLuongCo_SMM', sql.Decimal(5, 2), input.khoiLuongCoSMM)
        .input('GhiChu', sql.NVarChar(255), input.ghiChu).output('MaInBody', sql.Int, input.maInBody)
        .execute('dbo.sp_LuuInBody'));
    },
  };
}
