import { ApiError } from '../../utils/api-errors.mjs';
import { fields, id } from '../../utils/request-validation.mjs';

const invalid = message => { throw new ApiError(400, 'VALIDATION', message); };
function text(value, max, name, optional = false) {
  if (optional && (value === undefined || value === null || value === '')) return null;
  if (typeof value !== 'string' || !value.trim() || value.trim().length > max)
    invalid(`${name} cần từ 1 đến ${max} ký tự.`);
  return value.trim();
}
function identifier(value, max, name) {
  const result = text(value, max, name);
  if (!/^[0-9]+$/.test(result)) invalid(`${name} chỉ nhận chữ số.`);
  return result;
}
function receptionist(req) {
  if (req.principal.role !== 'LeTan') throw new ApiError(403, 'FORBIDDEN', 'Chỉ lễ tân được đăng ký hội viên và quản lý thẻ.');
}

// Người lập và chi nhánh lấy từ phiên; SP kiểm tra lại công tác và nghiệp vụ.
export function mountRegistrationRoutes(router, repository) {
  router.get('/hoi-vien', async (req, res) => {
    receptionist(req); fields(req.query, ['maHV', 'SDT', 'CCCD']);
    if (Object.keys(req.query).length !== 1) invalid('Tra cứu bằng đúng một mã hội viên, SĐT hoặc CCCD.');
    const lookup = req.query.maHV !== undefined ? { MaHV: id(req.query.maHV, true) }
      : req.query.SDT !== undefined ? { SDT: identifier(req.query.SDT, 15, 'Số điện thoại') }
        : { CCCD: identifier(req.query.CCCD, 20, 'CCCD') };
    const data = await repository.findMemberForCards(lookup);
    if (!data) throw new ApiError(404, 'MEMBER_NOT_FOUND', 'Chưa tìm thấy hội viên theo thông tin này.');
    res.json({ data });
  });
  router.post('/hoi-vien', async (req, res) => {
    receptionist(req); fields(req.query, []);
    fields(req.body, ['HoTen', 'SDT', 'CCCD', 'NgaySinh', 'GioiTinh', 'Email']);
    const HoTen = text(req.body.HoTen, 100, 'Họ tên');
    const SDT = identifier(req.body.SDT, 15, 'Số điện thoại');
    const CCCD = identifier(req.body.CCCD, 20, 'CCCD');
    const Email = text(req.body.Email, 100, 'Email', true);
    if (Email !== null && (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(Email) || /[^\x20-\x7e]/.test(Email))) invalid('Email không hợp lệ.');
    const { NgaySinh, GioiTinh } = req.body;
    const parsed = typeof NgaySinh === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(NgaySinh) ? new Date(NgaySinh + 'T00:00:00Z') : null;
    if (!parsed || !Number.isFinite(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== NgaySinh || NgaySinh < '1900-01-01' || NgaySinh > '9998-12-31')
      invalid('Ngày sinh không hợp lệ.');
    if (!['Nam', 'Nu', 'Khac'].includes(GioiTinh)) invalid('Giới tính không hợp lệ.');
    const data = await repository.registerMember({ HoTen, SDT, CCCD, NgaySinh, GioiTinh, Email,
      MaNV: req.principal.maNV, MaCN: req.principal.maCN });
    res.status(201).json({ data });
  });
  router.post('/hoi-vien/:maHV/the', async (req, res) => {
    receptionist(req); fields(req.query, []); fields(req.body, ['thaoTac', 'maThe']);
    const { thaoTac } = req.body;
    if (!['CAP', 'KHOA', 'MO_KHOA'].includes(thaoTac)) invalid('Thao tác thẻ không hợp lệ.');
    if (thaoTac === 'CAP' && req.body.maThe !== undefined) invalid('Cấp thẻ mới không nhận mã thẻ cũ.');
    const maThe = thaoTac === 'CAP' ? null : id(req.body.maThe);
    res.status(thaoTac === 'CAP' ? 201 : 200).json({ data: await repository.manageCard({
      MaHV: id(req.params.maHV, true), ThaoTac: thaoTac, MaThe: maThe,
    }) });
  });
}
