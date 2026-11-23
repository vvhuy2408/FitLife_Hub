import { ApiError } from './errors.mjs';

function invalid(message) { throw new ApiError(400, 'VALIDATION', message); }

export function fields(value, allowed) {
  if (!value || typeof value !== 'object' || Array.isArray(value)) invalid('Dữ liệu gửi lên phải là một đối tượng.');
  const unknown = Object.keys(value).filter((key) => !allowed.includes(key));
  if (unknown.length) invalid('Yêu cầu chứa trường không được phép. Không gửi mã người gọi hoặc trường ngoài hợp đồng API.');
}

export function intId(value, label, fromUrl = false) {
  if (fromUrl) {
    if (typeof value !== 'string' || !/^[1-9]\d{0,9}$/.test(value)) invalid(`${label} phải là số nguyên dương.`);
    value = Number(value);
  }
  if (typeof value !== 'number' || !Number.isInteger(value) || value <= 0 || value > 2147483647) invalid(`${label} phải là số nguyên dương trong miền INT.`);
  return value;
}

export function dateOnly(value, label) {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value) || value < '0001-01-01' || value > '9999-12-31') invalid(`${label} phải có dạng YYYY-MM-DD.`);
  const parsed = new Date(`${value}T00:00:00.000Z`);
  if (!Number.isFinite(parsed.getTime()) || parsed.toISOString().slice(0, 10) !== value) invalid(`${label} không phải ngày hợp lệ.`);
  return value;
}

export function dateRange(from, until) {
  const tuNgay = dateOnly(from, 'Từ ngày');
  const denNgay = dateOnly(until, 'Đến ngày');
  const days = (new Date(`${denNgay}T00:00:00Z`) - new Date(`${tuNgay}T00:00:00Z`)) / 86400000;
  if (days < 0 || days > 92) invalid('Khoảng xem lịch phải theo thứ tự ngày và không quá 93 ngày.');
  return { tuNgay, denNgay };
}

export function optionalText(value, max, label) {
  if (value === undefined || value === null) return null;
  if (typeof value !== 'string' || value.length > max) invalid(`${label} phải là chuỗi tối đa ${max} ký tự.`);
  return value;
}

export function decimal52(value, label) {
  if (typeof value !== 'number' && typeof value !== 'string') invalid(`${label} phải là số dương, tối đa hai chữ số thập phân.`);
  // Xét biểu diễn gốc trước khi driver làm tròn/cắt về DECIMAL(5,2).
  const text = String(value);
  if (!/^\d{1,3}(?:\.\d{1,2})?$/.test(text) || !Number.isFinite(Number(value)) || Number(value) <= 0 || Number(value) > 999.99) invalid(`${label} phải dương, không vượt 999,99 và có tối đa hai chữ số thập phân.`);
  return Number(value);
}

export function inBodyInput(body) {
  fields(body, ['maHV', 'ngayDo', 'chieuCao', 'canNang', 'tyLeMoPBF', 'khoiLuongCoSMM', 'ghiChu']);
  return {
    maHV: intId(body.maHV, 'Mã hội viên'),
    ngayDo: dateOnly(body.ngayDo, 'Ngày đo'),
    chieuCao: decimal52(body.chieuCao, 'Chiều cao'),
    canNang: decimal52(body.canNang, 'Cân nặng'),
    tyLeMoPBF: decimal52(body.tyLeMoPBF, 'Tỷ lệ mỡ'),
    khoiLuongCoSMM: decimal52(body.khoiLuongCoSMM, 'Khối lượng cơ'),
    ghiChu: optionalText(body.ghiChu, 255, 'Ghi chú'),
  };
}
