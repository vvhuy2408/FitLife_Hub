import { ApiError } from '../../utils/api-errors.mjs';
import { fields, id, dateRange } from '../../utils/request-validation.mjs';

const business = {
  56200: [400, 'Thiếu thông tin đặt lịch Spa.'],
  56201: [403, 'Cần vé Spa lẻ đã thanh toán tại quầy thuộc chính bạn.'],
  56202: [409, 'Kỹ thuật viên đã nghỉ hoặc không còn phụ trách dịch vụ này.'],
  56203: [409, 'Kỹ thuật viên không công tác tại chi nhánh bán vé vào ngày hẹn.'],
  56204: [409, 'Ca hoặc giờ hoạt động chi nhánh không còn hợp lệ.'],
  56205: [409, 'Chỉ được đổi lịch đang đặt của chính bạn, giữ nguyên vé và chi nhánh.'],
  56206: [409, 'Vé đã được giữ chỗ hoặc đã sử dụng. Hãy tải lại lịch.'],
  56207: [409, 'Ca này đã có người đặt. Hãy tải lại ca trống.'],
  56208: [409, 'Ca đã bắt đầu, hóa đơn chưa hợp lệ hoặc lịch đã quá hạn đổi trước 2 giờ.'],
  56210: [404, 'Không tìm thấy lịch Spa thuộc tài khoản của bạn.'],
  56211: [409, 'Lịch không còn ở trạng thái đã đặt. Hãy tải lại lịch.'],
  56212: [409, 'Chỉ được hủy lịch trước giờ bắt đầu ca ít nhất 2 giờ.'],
  2601: [409, 'Vé hoặc ca vừa được giữ chỗ. Hãy tải lại lịch và ca trống.'],
  2627: [409, 'Vé hoặc ca vừa được giữ chỗ. Hãy tải lại lịch và ca trống.'],
  1205: [409, 'Có yêu cầu đồng thời. Hãy tải lại lịch trước khi thao tác tiếp.'],
};
const date = value => dateRange({ tuNgay: value, denNgay: value }).tuNgay;
export function mountSpaRoutes(router, repository) {
  const handle = fn => async (req, res) => {
    if (req.principal.role !== 'HoiVien') throw new ApiError(403, 'FORBIDDEN', 'Chỉ hội viên được đặt và xem lịch Spa của mình.');
    try { await fn(req, res); }
    catch (e) {
      const number = e.number ?? e.originalError?.info?.number;
      if (!(e instanceof ApiError) && business[number]) throw new ApiError(business[number][0], number, business[number][1]);
      throw e;
    }
  };
  router.get('/spa/dich-vu', handle(async (req, res) => {
    fields(req.query, []); res.json({ data: await repository.getServices() });
  }));
  router.get('/spa/ve', handle(async (req, res) => {
    fields(req.query, []); res.json({ data: await repository.getTickets(req.principal.maHV) });
  }));
  router.get('/spa/lich', handle(async (req, res) => {
    res.json({ data: await repository.getAppointments(req.principal.maHV, dateRange(req.query)) });
  }));
  router.get('/spa/ca-trong', handle(async (req, res) => {
    fields(req.query, ['maHD','maChuyenMon','ngayHen','maLichSpa']);
    const maHD = id(req.query.maHD, true), maChuyenMon = id(req.query.maChuyenMon, true), ngayHen = date(req.query.ngayHen);
    const maLichSpa = req.query.maLichSpa === undefined ? null : id(req.query.maLichSpa, true);
    const ticket = (await repository.getTickets(req.principal.maHV)).find(t => t.MaHD === maHD);
    if (!ticket) throw new ApiError(404, 'SPA_TICKET_NOT_FOUND', 'Không tìm thấy vé Spa hợp lệ thuộc tài khoản của bạn.');
    if (maLichSpa === null ? ticket.MaLichSpa != null : ticket.MaLichSpa !== maLichSpa || ticket.TrangThaiSuDung !== 'DaDat')
      throw new ApiError(409, 'SPA_TICKET_UNAVAILABLE', 'Vé đã được giữ chỗ hoặc sử dụng. Chỉ đổi được lịch đang đặt bằng đúng vé cũ.');
    res.json({ data: await repository.getSlots({ maCN: ticket.MaCN, maChuyenMon, ngayHen, maLichSpa }) });
  }));
  for (const editing of [false, true]) {
    router[editing ? 'put' : 'post'](editing ? '/spa/lich/:maLichSpa' : '/spa/lich', handle(async (req, res) => {
      fields(req.query, []); fields(req.body, ['maHD','maKTV','maChuyenMon','ngayHen','maCa']);
      const data = Object.fromEntries(['maHD','maKTV','maChuyenMon','maCa'].map(key => [key, id(req.body[key])]));
      data.ngayHen = date(req.body.ngayHen);
      if (!(await repository.getServices()).DichVu.some(s => s.MaChuyenMon === data.maChuyenMon))
        throw new ApiError(400, 'SPA_SERVICE_INVALID', 'Dịch vụ Spa không hợp lệ. Hãy tải lại danh mục.');
      const result = await repository.book(req.principal.maHV, data, editing ? id(req.params.maLichSpa, true) : null);
      res.status(editing ? 200 : 201).json({ data: result });
    }));
  }
  router.post('/spa/lich/:maLichSpa/huy', handle(async (req, res) => {
    fields(req.query, []); fields(req.body, []);
    res.json({ data: await repository.cancel(req.principal.maHV, id(req.params.maLichSpa, true)) });
  }));
}
