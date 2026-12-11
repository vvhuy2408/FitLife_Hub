import { ApiError } from '../../utils/api-errors.mjs';
import { fields, id, qr } from '../../utils/request-validation.mjs';

const receptionist = req => {
  if (req.principal.role !== 'LeTan') throw new ApiError(403, 'FORBIDDEN', 'Chỉ lễ tân được tra cứu hội viên tại quầy.');
};
const invalid = () => { throw new ApiError(400, 'VALIDATION', 'Tra cứu bằng đúng một mã hội viên, SĐT, CCCD, mã thẻ hoặc QR hợp lệ.'); };

export function mountLookupRoutes(router, repository) {
  router.get('/hoi-vien/tim-ten', async (req, res) => {
    receptionist(req); fields(req.query, ['hoTen']);
    const value = req.query.hoTen;
    if (typeof value !== 'string' || value.trim().length < 2 || value.trim().length > 100)
      throw new ApiError(400, 'VALIDATION', 'Nhập từ 2 đến 100 ký tự họ tên để tìm.');
    res.json({ data: await repository.searchMemberNames(value.trim()) });
  });
  router.get('/hoi-vien/tra-cuu', async (req, res) => {
    receptionist(req); fields(req.query, ['maHV', 'SDT', 'CCCD', 'maThe', 'MaQR']);
    if (Object.keys(req.query).length !== 1) invalid();
    const [key, value] = Object.entries(req.query)[0];
    let lookup;
    if (key === 'maHV' || key === 'maThe') lookup = { [key === 'maHV' ? 'MaHV' : 'MaThe']: id(value, true) };
    else if (key === 'MaQR') lookup = { MaQR: qr(value) };
    else {
      if (typeof value !== 'string' || !/^[0-9]+$/.test(value.trim()) || value.trim().length > (key === 'SDT' ? 15 : 20)) invalid();
      lookup = { [key]: value.trim() };
    }
    const data = await repository.lookupMember(lookup);
    if (!data) throw new ApiError(404, 'MEMBER_NOT_FOUND', 'Không tìm thấy hội viên theo thông tin này.');
    res.json({ data });
  });
}
