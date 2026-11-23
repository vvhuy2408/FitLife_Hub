import { ApiError } from './api-errors.mjs';
export function fields(value, allowed) {
  if (!value || typeof value !== 'object' || Array.isArray(value) || Object.keys(value).some(k => !allowed.includes(k)))
    throw new ApiError(400, 'VALIDATION', 'Yêu cầu thiếu dữ liệu hoặc chứa trường ngoài hợp đồng API.');
}
export function id(value, fromUrl = false) {
  if (fromUrl && typeof value === 'string' && /^[1-9]\d{0,9}$/.test(value)) value = Number(value);
  if (!Number.isInteger(value) || value < 1 || value > 2147483647) throw new ApiError(400, 'VALIDATION', 'Mã phải là số nguyên dương thuộc INT.');
  return value;
}
export function dateRange(query) {
  fields(query, ['tuNgay', 'denNgay']);
  for (const day of [query.tuNgay, query.denNgay]) {
    const parsed = typeof day === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(day) ? new Date(day + 'T00:00:00Z') : null;
    if (!parsed || !Number.isFinite(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== day || day < '1900-01-01' || day > '9998-12-31')
      throw new ApiError(400, 'VALIDATION', 'Ngày phải hợp lệ, dạng YYYY-MM-DD.');
  }
  const days = (new Date(query.denNgay) - new Date(query.tuNgay)) / 86400000;
  if (days < 0 || days > 365) throw new ApiError(400, 'VALIDATION', 'Khoảng tra cứu tối đa 366 ngày, từ ngày không lớn hơn đến ngày.');
  return { tuNgay: query.tuNgay, denNgay: query.denNgay };
}
export function qr(value) {
  // MaQR là VARCHAR(255); tránh driver âm thầm đổi Unicode hoặc cắt chuỗi.
  if (typeof value !== 'string' || !value.trim() || value.length > 255 || /[^\x20-\x7e]/.test(value))
    throw new ApiError(400, 'VALIDATION', 'Mã QR cần 1–255 ký tự ASCII có thể in.');
  return value;
}
