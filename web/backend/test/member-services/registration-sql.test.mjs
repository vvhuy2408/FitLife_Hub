import assert from 'node:assert/strict';
import test from 'node:test';
import { registrationFixture } from './registration-fixture.mjs';

test('CN01 HTTP/SQL: đăng ký → thanh toán → cấp/khóa/mở/cấp lại thẻ → check-in', { timeout: 120000 }, async t => {
  const f = await registrationFixture();
  try {
    console.log(`CSDL thử: ${f.database}; SQL Server ${f.version.Version}; compatibility ${f.version.Compatibility}`);
    const { api, query } = f;
    const body = { HoTen: 'Hội viên CN01', SDT: '0911111101', CCCD: '911111111101', NgaySinh: '2000-02-29', GioiTinh: 'Nu', Email: 'cn01@example.invalid' };
    let maHV, firstCard, secondCard;
    const cards = body => api(`/hoi-vien/${maHV}/the`, { method: 'POST', body });
    await t.test('Tạo hồ sơ và Loyalty Silver 0 điểm, chưa có thẻ; quyền lấy từ phiên', async () => {
      const r = await api('/hoi-vien', { method: 'POST', body }); assert.equal(r.status, 201, JSON.stringify(r)); maHV = r.data.MaHV;
      const p = (await api(`/hoi-vien?maHV=${maHV}`)).data;
      assert.equal(p.TenHang, 'Silver'); assert.equal(p.DiemHienTai, 0); assert.equal(p.DaMuaGoi, false); assert.equal(p.NgaySinh, '2000-02-29'); assert.deepEqual(p.The, []);
      assert.deepEqual((await query(`SELECT MaCN,MaNV FROM dbo.HOI_VIEN WHERE MaHV=${maHV}`))[0], { MaCN: 1, MaNV: 1 });
      assert.equal((await api(`/hoi-vien?maHV=${maHV}`, { actor: 'member' })).status, 403);
    });
    await t.test('Trùng SĐT/CCCD/email và chưa đủ tuổi bị chặn, không tạo hồ sơ/Loyalty dở dang', async () => {
      const before = (await query('SELECT COUNT(*) N FROM dbo.HOI_VIEN'))[0].N;
      for (const change of [{}, { SDT: '0911111102' }, { SDT: '0911111103', CCCD: '911111111103' }]) {
        const r = await api('/hoi-vien', { method: 'POST', body: { ...body, ...change } }); assert.equal(r.status, 409); assert.equal(r.error.code, '59304');
      }
      const underage = await api('/hoi-vien', { method: 'POST', body: { ...body, SDT: '0911111104', CCCD: '911111111104', Email: '', NgaySinh: '2020-01-01' } });
      assert.equal(underage.error.code, '59301');
      assert.equal((await query('SELECT COUNT(*) N FROM dbo.HOI_VIEN'))[0].N, before);
      assert.equal((await query('SELECT COUNT(*) N FROM dbo.TAI_KHOAN_LOYALTY'))[0].N, before);
    });
    await t.test('Chưa mua gói không cấp thẻ; thanh toán qua API bán gói thật rồi mới cấp được', async () => {
      assert.equal((await cards({ thaoTac: 'CAP' })).error.code, '59313');
      const paid = await api('/ban-goi/hoa-don', { method: 'POST', body: { maHV, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: 1, soLuong: 1 }] } });
      assert.equal(paid.status, 201, JSON.stringify(paid));
      const issued = await cards({ thaoTac: 'CAP' }); assert.equal(issued.status, 201, JSON.stringify(issued)); firstCard = issued.data.MaThe;
      const p = (await api(`/hoi-vien?SDT=${body.SDT}`)).data;
      assert.equal(p.DaMuaGoi, true); assert.equal(p.The.length, 1); assert.ok(p.The[0].MaQR);
      assert.equal((await api('/check-in', { method: 'POST', body: { MaQR: p.The[0].MaQR, MaThietBi: 1 } })).data.DuocVao, true);
    });
    await t.test('Khóa thẻ chặn check-in, mở khóa khôi phục; thẻ sai chủ bị từ chối', async () => {
      assert.equal((await cards({ thaoTac: 'KHOA', maThe: 1 })).error.code, '59312');
      assert.equal((await cards({ thaoTac: 'KHOA', maThe: firstCard })).status, 200);
      const p = (await api(`/hoi-vien?maHV=${maHV}`)).data;
      assert.equal((await api('/check-in', { method: 'POST', body: { MaQR: p.The[0].MaQR, MaThietBi: 1 } })).data.DuocVao, false);
      assert.equal((await cards({ thaoTac: 'MO_KHOA', maThe: firstCard })).status, 200);
      assert.equal((await api('/check-in', { method: 'POST', body: { MaQR: p.The[0].MaQR, MaThietBi: 1 } })).data.DuocVao, true);
    });
    await t.test('Chỉ một thẻ hoạt động; cấp lại giữ thẻ cũ và lịch sử', async () => {
      assert.equal((await cards({ thaoTac: 'CAP' })).error.code, '59314');
      await cards({ thaoTac: 'KHOA', maThe: firstCard });
      const r = await cards({ thaoTac: 'CAP' }); assert.equal(r.status, 201); secondCard = r.data.MaThe; assert.notEqual(secondCard, firstCard);
      assert.equal((await cards({ thaoTac: 'MO_KHOA', maThe: firstCard })).error.code, '59314');
      const p = (await api(`/hoi-vien?CCCD=${body.CCCD}`)).data;
      assert.equal(p.The.length, 2); assert.equal(p.The.filter(c => c.TrangThai === 'DangHoatDong').length, 1);
      assert.equal((await query(`SELECT COUNT(*) N FROM dbo.LICH_SU_CHECKIN WHERE MaHV=${maHV}`))[0].N, 2);
    });
    await t.test('Hai yêu cầu cấp thẻ cùng lúc chỉ tạo một thẻ hoạt động', async () => {
      await cards({ thaoTac: 'KHOA', maThe: secondCard });
      const results = await Promise.all([cards({ thaoTac: 'CAP' }), cards({ thaoTac: 'CAP' })]);
      assert.deepEqual(results.map(r => r.status).sort(), [201, 409]);
      assert.equal((await api(`/hoi-vien?maHV=${maHV}`)).data.The.filter(c => c.TrangThai === 'DangHoatDong').length, 1);
    });
    await t.test('Role dịch vụ có quyền SP/đọc cần thiết, không có quyền ghi bảng trực tiếp', async () => {
      const p = await query(`CREATE USER cn01_service_test WITHOUT LOGIN; ALTER ROLE fitlife_member_api ADD MEMBER cn01_service_test;
        EXECUTE AS USER=N'cn01_service_test'; SELECT HAS_PERMS_BY_NAME('dbo.sp_DangKyHoiVien','OBJECT','EXECUTE') AS CanRegister,
        HAS_PERMS_BY_NAME('dbo.sp_QuanLyTheHoiVien','OBJECT','EXECUTE') AS CanManage,
        HAS_PERMS_BY_NAME('dbo.THE_HOI_VIEN','OBJECT','SELECT') AS CanRead,
        HAS_PERMS_BY_NAME('dbo.THE_HOI_VIEN','OBJECT','INSERT') AS CanInsert; REVERT;`);
      assert.deepEqual(p[0], { CanRegister: 1, CanManage: 1, CanRead: 1, CanInsert: 0 });
    });
  } finally { await f.close(); }
});
