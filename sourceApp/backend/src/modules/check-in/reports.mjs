import { ApiError } from '../../utils/api-errors.mjs';
import { dateRange, fields, id } from '../../utils/request-validation.mjs';

const PAGE_SIZE = 50;
const pageNumber = value => value === undefined ? 1 : id(value, true);
const hour = (value, fallback) => {
  if (value === undefined) return fallback;
  if (typeof value !== 'string' || !/^(?:\d|1\d|2[0-4])$/.test(value)) throw new ApiError(400, 'VALIDATION', 'Giờ phải là số nguyên từ 0 đến 24.');
  return Number(value);
};
const page = (rows, number) => ({ DanhSach: rows.slice((number - 1) * PAGE_SIZE, number * PAGE_SIZE),
  Trang: number, TongTrang: Math.max(1, Math.ceil(rows.length / PAGE_SIZE)), TongDong: rows.length,
  TongHoiVien: new Set(rows.map(row => row.MaHV)).size });
const registrationPage = (rows, number) => ({ ...page(rows, number), TongDangKy: rows.length });

export function mountCheckInReportRoutes(router, repository) {
  const manager = req => {
    if (req.principal.role !== 'QuanLy') throw new ApiError(403, 'FORBIDDEN', 'Danh sách check-in và chăm sóc hội viên chỉ dành cho quản lý chi nhánh.');
    return req.principal.maCN;
  };
  router.get('/theo-gio', async (req, res) => {
    const maCN = manager(req);
    fields(req.query, ['ngay', 'tuGio', 'denGio', 'trang']);
    const { tuNgay: ngay } = dateRange({ tuNgay: req.query.ngay, denNgay: req.query.ngay });
    const tuGio = hour(req.query.tuGio, 0), denGio = hour(req.query.denGio, 24), trang = pageNumber(req.query.trang);
    if (tuGio >= denGio) throw new ApiError(400, 'VALIDATION', 'Giờ bắt đầu phải nhỏ hơn giờ kết thúc; không tra khung giờ qua đêm.');
    const { logs, hours } = await repository.getAttendance(maCN, { ngay, tuGio, denGio });
    const hourly = new Map(hours.map(h => [h.GioVN, h]));
    res.json({ data: { MaCN: maCN, NgayVN: ngay, TuGio: tuGio, DenGio: denGio, ...page(logs, trang),
      TongLuot: logs.length, SoDongMoiTrang: PAGE_SIZE,
      TongHopGio: Array.from({ length: denGio - tuGio }, (_, i) => hourly.get(tuGio + i) ?? { GioVN: tuGio + i, SoLuot: 0, SoHoiVien: 0 }) } });
  });
  router.get('/can-cham-soc', async (req, res) => {
    const maCN = manager(req);
    fields(req.query, ['trangSapHet', 'trangVang']);
    const trangSapHet = pageNumber(req.query.trangSapHet), trangVang = pageNumber(req.query.trangVang);
    const r = await repository.getFollowUp(maCN);
    res.json({ data: { MaCN: maCN, NgayVN: r.ngay, SoDongMoiTrang: PAGE_SIZE,
      SapHet: registrationPage(r.registrations.filter(d => d.SapHet), trangSapHet),
      Vang: registrationPage(r.registrations.filter(d => d.LauNgayChuaQuayLai), trangVang) } });
  });
}
