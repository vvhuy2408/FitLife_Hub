import assert from 'node:assert/strict';
import test from 'node:test';
import { registrationFixture } from './registration-fixture.mjs';

test('CN07 HTTP/SQL: tra cứu toàn chuỗi, đúng thẻ/gói, đúng hiệu lực và không ghi dữ liệu', { timeout: 120000 }, async t => {
  const f = await registrationFixture();
  try {
    const { api, query } = f;
    console.log(`CN07 SQL ${f.version.Version}; compatibility ${f.version.Compatibility}; CSDL GUID riêng.`);
    await query(`UPDATE dbo.HOI_VIEN SET HoTen=N'Trùng tên CN07' WHERE MaHV IN(1,2);
      UPDATE dbo.HOI_VIEN SET MaCN=2 WHERE MaHV=2;
      INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai)
        VALUES(2,2,2,1,1,DATEADD(DAY,1,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),N'DaDat');`);
    const snapshot = async () => {
      const result = {};
      for (const table of ['HOI_VIEN','THE_HOI_VIEN','DANG_KY_GOI','LICH_SU_CHECKIN','TAI_KHOAN_LOYALTY','HOA_DON'])
        result[table] = (await query(`SELECT COUNT(*) N,CHECKSUM_AGG(BINARY_CHECKSUM(*)) H FROM dbo.${table}`))[0];
      return result;
    };
    const before = await snapshot();
    await t.test('Lễ tân CN1 tra hội viên cơ sở gốc CN2 bằng cả 5 định danh, chỉ trả đúng thẻ/gói của người đó', async () => {
      for (const [key, value] of [['maHV','2'], ['SDT','0900000006'], ['CCCD','900000000002'], ['maThe','2'], ['MaQR','task8-b']]) {
        const r = await api(`/hoi-vien/tra-cuu?${new URLSearchParams({ [key]: value })}`); assert.equal(r.status, 200, JSON.stringify(r));
        assert.equal(r.data.MaHV, 2); assert.equal(r.data.MaCN, 2);
        assert.ok(r.data.The.every(c => c.MaHV === 2)); assert.ok(r.data.DangKy.every(d => d.MaHV === 2));
        assert.equal(r.data.DangKy[0].SoBuoiConLai, 10); assert.equal(r.data.DangKy[0].SoBuoiDaDat, 1); assert.equal(r.data.DangKy[0].SoBuoiKhaDung, 9);
        if (key === 'maThe' || key === 'MaQR') assert.equal(r.data.MaTheTraCuu, 2);
      }
    });
    await t.test('Tìm tên trùng trả danh sách sơ bộ; tên wildcard không tự khớp tất cả', async () => {
      const r = await api('/hoi-vien/tim-ten?hoTen=' + encodeURIComponent('Trùng tên CN07'));
      assert.equal(r.data.KetQua.length, 2); assert.equal(r.data.ConKetQua, false);
      for (const row of r.data.KetQua) {
        assert.ok(row.SDTAn.includes('***')); assert.equal(row.CCCD, undefined); assert.equal(row.The, undefined); assert.equal(row.DangKy, undefined);
      }
      assert.deepEqual((await api('/hoi-vien/tim-ten?hoTen=%25%25')).data.KetQua, []);
      assert.equal((await api('/hoi-vien/tra-cuu?maHV=999999')).status, 404);
      assert.equal((await api('/hoi-vien/tra-cuu?maHV=2', { actor: 'member' })).status, 403);
    });
    await t.test('Trả đúng thẻ khóa, gói hết buổi và hội viên chưa có gói', async () => {
      const used = (await api('/hoi-vien/tra-cuu?maHV=1')).data;
      assert.equal(used.DangKy[0].TinhTrangSuDung, 'KhongHieuLuc'); // Hợp đồng fixture đã chuyển HetHan.
      const empty = (await api('/hoi-vien/tra-cuu?MaQR=TASK8-LOCKED')).data;
      assert.equal(empty.The[0].TrangThai, 'Khoa'); assert.equal(empty.MaTheTraCuu, 3); assert.deepEqual(empty.DangKy, []);
    });
    await t.test('Tra cứu không làm đổi hồ sơ, thẻ, đăng ký, điểm, hóa đơn hay log check-in', async () => {
      assert.deepEqual(await snapshot(), before);
    });
    await t.test('Trọn gói hết hạn/chưa bắt đầu, PT hết buổi được phân biệt với cờ hợp đồng còn hoạt động', async () => {
      const paid = await api('/ban-goi/hoa-don', { method: 'POST', body: { maHV: 3, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: 1, soLuong: 1 }] } });
      assert.equal(paid.status, 201);
      await query("UPDATE dbo.DANG_KY_GOI SET NgayBatDau='2020-01-01',NgayHetHan='2020-04-01' WHERE MaHV=3;");
      assert.equal((await api('/hoi-vien/tra-cuu?maHV=3')).data.DangKy[0].TinhTrangSuDung, 'HetHan');
      await query("UPDATE dbo.DANG_KY_GOI SET NgayBatDau='2099-01-01',NgayHetHan='2099-04-01' WHERE MaHV=3;");
      assert.equal((await api('/hoi-vien/tra-cuu?maHV=3')).data.DangKy[0].TinhTrangSuDung, 'ChuaBatDau');
      await query("UPDATE dbo.DANG_KY_GOI SET TrangThai=N'DangHoatDong' WHERE MaHV=1;");
      assert.equal((await api('/hoi-vien/tra-cuu?maHV=1')).data.DangKy[0].TinhTrangSuDung, 'HetBuoi');
    });
  } finally { await f.close(); }
});
