import assert from 'node:assert/strict';
import test from 'node:test';
import { registrationFixture } from './registration-fixture.mjs';

test('CN04/05 HTTP/SQL: biên giờ VN, phạm vi chi nhánh và các tiêu chí chăm sóc', { timeout: 120000 }, async t => {
  const f = await registrationFixture({ withReports: true });
  try {
    const { api, query } = f, d = f.reportsData, ids = d.members;
    console.log(`CN04/05 SQL ${f.version.Version}; compatibility ${f.version.Compatibility}; CSDL GUID riêng`);
    const attendance = (query = '', actor = 'manager') => api(`/check-in/theo-gio?ngay=${d.NgayVN}${query}`, { actor });
    const care = actor => api('/check-in/can-cham-soc', { actor: actor || 'manager' });
    const snapshot = async () => {
      const rows = {};
      for (const table of ['HOI_VIEN','DANG_KY_GOI','LICH_SU_CHECKIN','HOA_DON','TAI_KHOAN_LOYALTY']) rows[table] = (await query(`SELECT COUNT(*) N,CHECKSUM_AGG(BINARY_CHECKSUM(*)) H FROM dbo.${table}`))[0];
      return rows;
    };
    const before = await snapshot();
    await t.test('CN04 lọc [17,20), giữ nhiều lượt cùng hội viên và không lẫn CN2', async () => {
      const r = await attendance('&tuGio=17&denGio=20'); assert.equal(r.status, 200, JSON.stringify(r));
      assert.equal(r.data.TongLuot, 2); assert.equal(r.data.TongHoiVien, 2);
      assert.deepEqual(r.data.DanhSach.map(l => l.GioVaoVN.slice(11)), ['17:00:00', '19:59:59']);
      assert.ok(r.data.DanhSach.every(l => l.MaCN === 1)); assert.deepEqual(r.data.TongHopGio.map(h => Number(h.SoLuot)), [1, 0, 1]);
      const full = await attendance(); assert.equal(full.data.TongLuot, 6); assert.equal(full.data.TongHoiVien, 2);
      assert.equal(full.data.DanhSach[0].GioVaoVN, `${d.NgayVN} 00:00:00`); assert.equal(full.data.DanhSach.at(-1).GioVaoVN, `${d.NgayVN} 23:59:59`);
      assert.equal((await attendance('&tuGio=20&denGio=24')).data.TongLuot, 2);
    });
    await t.test('CN05 chỉ gói hiệu lực; Trọn gói 0/7/8 ngày và PT 1/3/4/0 buổi', async () => {
      const r = await care(); assert.equal(r.status, 200, JSON.stringify(r));
      const near = r.data.SapHet.DanhSach.map(row => row.MaHV);
      for (const n of [1,8,14,18]) assert.ok(near.includes(ids[n]), String(n));
      for (const n of [2,5,6,7,9,10,11,12,15]) assert.ok(!near.includes(ids[n]), String(n));
      assert.ok(r.data.SapHet.DanhSach.every(row => row.TenGoi && row.NgayBatDau));
    });
    await t.test('CN05 vắng đã đến từ 30 ngày; chưa đến trên 30 ngày; lần cuối tính toàn chuỗi', async () => {
      const r = await care(), absent = r.data.Vang.DanhSach.map(row => row.MaHV);
      assert.ok(absent.includes(ids[1])); assert.ok(absent.includes(ids[4]));
      for (const n of [2,3,5,6,7,10,13]) assert.ok(!absent.includes(ids[n]), String(n));
      const seen = r.data.Vang.DanhSach.find(row => row.MaHV === ids[1]), never = r.data.Vang.DanhSach.find(row => row.MaHV === ids[4]);
      assert.equal(seen.SoNgayVang, 30); assert.ok(seen.LanCuoiVN.endsWith('10:00:00'));
      assert.equal(never.SoNgayVang, 31); assert.equal(never.LanCuoiVN, null);
    });
    await t.test('CN05 Trọn gói theo hồ sơ, PT theo chi nhánh gói; không nhận scope từ client', async () => {
      const r = await care('manager2'), rows = r.data.SapHet.DanhSach;
      assert.ok(rows.some(row => row.MaHV === ids[11])); assert.ok(rows.some(row => row.MaHV === ids[12]));
      assert.ok(!rows.some(row => row.MaHV === ids[8]));
      assert.equal((await api('/check-in/can-cham-soc?maCN=2', { actor: 'manager' })).status, 400);
      assert.equal((await api('/check-in/can-cham-soc', { actor: 'staff' })).status, 403);
      assert.equal((await api('/check-in/can-cham-soc', { actor: 'member' })).status, 403);
    });
    await t.test('Chỉ đọc: hồ sơ, gói, check-in, hóa đơn và Loyalty không đổi', async () => { assert.deepEqual(await snapshot(), before); });
    await t.test('Role dịch vụ có EXECUTE/SELECT cần thiết, không được ghi log hoặc gói trực tiếp', async () => {
      const r = await query(`CREATE USER reports_service_test WITHOUT LOGIN; ALTER ROLE fitlife_member_api ADD MEMBER reports_service_test;
        EXECUTE AS USER=N'reports_service_test';
        SELECT HAS_PERMS_BY_NAME('dbo.sp_DanhSachCheckInTheoGio','OBJECT','EXECUTE') A,HAS_PERMS_BY_NAME('dbo.sp_HoiVienCanChamSoc','OBJECT','EXECUTE') B,
        HAS_PERMS_BY_NAME('dbo.DANG_KY_GOI','OBJECT','SELECT') C,HAS_PERMS_BY_NAME('dbo.LICH_SU_CHECKIN','OBJECT','INSERT') D,HAS_PERMS_BY_NAME('dbo.DANG_KY_GOI','OBJECT','UPDATE') E; REVERT;`);
      assert.deepEqual(r[0], { A: 1, B: 1, C: 1, D: 0, E: 0 });
    });
    await t.test('Mỗi lần gọi kiểm lại công tác quản lý; hết công tác bị chặn trước truy vấn', async () => {
      await query(`UPDATE dbo.LICH_SU_DIEU_CHUYEN SET NgayKetThuc=DATEADD(DAY,-1,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))) WHERE MaNV=${d.Manager1}`);
      assert.equal((await care()).status, 403); assert.equal((await attendance()).status, 403);
    });
  } finally { await f.close(); }
});
