const dateColumns = new Set(['NgayBatDau', 'NgayHetHan', 'NgayTap', 'NgayDo']);
export function normalizeRow(row) {
  return Object.fromEntries(Object.entries(row).map(([key, value]) => [key,
    value instanceof Date ? (dateColumns.has(key) ? value.toISOString().slice(0, 10) : value.toISOString())
      : key === 'MaCheckIn' && value !== null ? String(value) : typeof value === 'bigint' ? String(value) : value]));
}
export const rows = result => (result.recordset || []).map(normalizeRow);
export const asDate = day => new Date(day + 'T00:00:00.000Z');
