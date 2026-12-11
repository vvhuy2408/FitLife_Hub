import assert from 'node:assert/strict';
import test from 'node:test';
import { registrationFixture } from './registration-fixture.mjs';

test('CN06 HTTP/SQL: vé thật, đặt/đổi/hủy, phân quyền và tranh ca/tranh vé', { timeout: 120000 }, async t => {
  const f = await registrationFixture({ withSpa: true });
  try {
    const { api, query, spaData: d } = f;
    console.log(`CN06 SQL ${f.version.Version}; compatibility ${f.version.Compatibility}; CSDL GUID riêng.`);
    const service = (await api('/spa/dich-vu', { actor: 'member' })).data;
    const plus = n => new Date(new Date(service.NgayVN + 'T00:00:00Z').getTime() + n * 86400000).toISOString().slice(0, 10);
    const buy = async (actor = 'member') => {
      const r = await api('/ban-goi/hoa-don', { method: 'POST', body: { maHV: actor === 'member' ? d.MaHV : d.OtherHV,
        phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi: d.MaGoi, soLuong: 1 }] } });
      assert.equal(r.status, 201, JSON.stringify(r)); return r.data.MaHD;
    };
    const ticket = await buy(), otherTicket = await buy('other');
    const body = (maHD = ticket, ngayHen = plus(2), maKTV = d.MaKTV, maCa = d.MaCa) => ({ maHD, ngayHen, maKTV, maCa, maChuyenMon: d.MaChuyenMon });
    const book = (input, actor = 'member', editing) => api(editing ? `/spa/lich/${editing}` : '/spa/lich', { actor, method: editing ? 'PUT' : 'POST', body: input });
    const cancel = (id, actor = 'member') => api(`/spa/lich/${id}/huy`, { actor, method: 'POST', body: {} });
    const slots = (maHD, date, extra = '', actor = 'member') => api(`/spa/ca-trong?maHD=${maHD}&maChuyenMon=${d.MaChuyenMon}&ngayHen=${date}${extra}`, { actor });
    let appointment;
    await t.test('Vé thuộc đúng người, thanh toán Spa không tạo đăng ký gói; không nhận danh tính giả', async () => {
      const mine = (await api('/spa/ve', { actor: 'member' })).data;
      assert.ok(mine.some(v => v.MaHD === ticket)); assert.ok(!mine.some(v => v.MaHD === otherTicket));
      assert.equal((await query(`SELECT COUNT(*) N FROM dbo.DANG_KY_GOI WHERE MaHV=${d.MaHV}`))[0].N, 0);
      assert.equal((await slots(otherTicket, plus(2))).status, 404);
      assert.equal((await book(body(otherTicket))).error.code, '56201');
      assert.equal((await book({ ...body(), maHV: d.OtherHV })).status, 400);
      assert.equal((await book(body(), 'staff')).status, 403);
    });
    await t.test('Ca trống loại KTV nghỉ/sai chi nhánh; SP chặn sai chuyên môn và công tác', async () => {
      const r = await slots(ticket, plus(2)); assert.equal(r.status, 200, JSON.stringify(r));
      assert.ok(r.data.some(s => s.MaKTV === d.MaKTV && s.MaCa === d.MaCa));
      assert.ok(!r.data.some(s => s.MaKTV === d.RetiredKTV || s.MaKTV === d.WrongBranchKTV));
      assert.equal((await book(body(ticket, plus(2), d.RetiredKTV))).error.code, '56202');
      assert.equal((await book(body(ticket, plus(2), d.WrongBranchKTV))).error.code, '56203');
      const secondService = service.DichVu.find(s => s.MaChuyenMon !== d.MaChuyenMon).MaChuyenMon;
      assert.equal((await book({ ...body(ticket, plus(2), d.OtherKTV), maChuyenMon: secondService })).error.code, '56202');
    });
    await t.test('Đặt thật giữ vé/ca, xem đúng lịch; chỉ ca của lịch đang sửa được bỏ qua khi tra trống', async () => {
      const r = await book(body()); assert.equal(r.status, 201, JSON.stringify(r)); appointment = r.data.MaLichSpa;
      assert.equal((await book(body(ticket, plus(2), d.OtherKTV))).error.code, '56206');
      assert.equal((await book(body(otherTicket), 'other')).error.code, '56207');
      assert.equal((await slots(ticket, plus(2))).status, 409);
      assert.ok((await slots(ticket, plus(2), `&maLichSpa=${appointment}`)).data.some(s => s.MaKTV === d.MaKTV && s.MaCa === d.MaCa));
      const history = (await api(`/spa/lich?tuNgay=${plus(0)}&denNgay=${plus(10)}`, { actor: 'member' })).data;
      assert.equal(history.length, 1); assert.equal(history[0].MaHV, d.MaHV); assert.equal(history[0].CoTheDoiHuy, true);
      assert.deepEqual((await api(`/spa/lich?tuNgay=${plus(0)}&denNgay=${plus(10)}`, { actor: 'other' })).data, []);
    });
    await t.test('Đổi lịch giữ mã lịch/vé, giải phóng ca cũ; sai chủ không hủy/đổi được', async () => {
      const r = await book(body(ticket, plus(2), d.MaKTV, d.OtherCa), 'member', appointment);
      assert.equal(r.status, 200); assert.equal(r.data.MaLichSpa, appointment);
      assert.equal((await cancel(appointment, 'other')).status, 404);
      assert.equal((await book(body(otherTicket), 'other', appointment)).error.code, '56205');
      const old = (await slots(otherTicket, plus(2), '', 'other')).data;
      assert.ok(old.some(s => s.MaKTV === d.MaKTV && s.MaCa === d.MaCa));
      assert.ok(!old.some(s => s.MaKTV === d.MaKTV && s.MaCa === d.OtherCa));
    });
    await t.test('Hủy hợp lệ giải phóng vé và ca, giữ lịch sử; vé hoàn thành không tái sử dụng', async () => {
      assert.equal((await cancel(appointment)).status, 200);
      assert.equal((await cancel(appointment)).error.code, '56211');
      assert.equal((await api('/spa/ve', { actor: 'member' })).data.find(v => v.MaHD === ticket).TrangThaiSuDung, 'ChuaDatLich');
      const again = await book(body(ticket, plus(3))); assert.equal(again.status, 201);
      await query(`UPDATE dbo.LICH_HEN_SPA SET TrangThai=N'DaHoanThanh' WHERE MaLichSpa=${again.data.MaLichSpa};`);
      assert.equal((await book(body(ticket, plus(4)))).error.code, '56206');
      assert.equal((await cancel(again.data.MaLichSpa)).error.code, '56211');
      assert.equal((await query(`SELECT TrangThai FROM dbo.LICH_HEN_SPA WHERE MaLichSpa=${appointment}`))[0].TrangThai, 'DaHuy');
    });
    await t.test('Quá hạn hủy bị từ chối và vé vẫn được giữ', async () => {
      const lateTicket = await buy();
      const result = await query(`INSERT dbo.LICH_HEN_SPA(MaHV,MaKTV,MaCN,MaCa,MaHD,NgayHen,MaChuyenMon)
        OUTPUT inserted.MaLichSpa VALUES(${d.MaHV},${d.MaKTV},1,${d.MaCa},${lateTicket},'${plus(-1)}',${d.MaChuyenMon});`);
      const late = result[0].MaLichSpa;
      assert.equal((await cancel(late)).error.code, '56212');
      assert.equal((await api('/spa/ve', { actor: 'member' })).data.find(v => v.MaHD === lateTicket).TrangThaiSuDung, 'DaDat');
    });
    await t.test('Hai hội viên tranh cùng ca chỉ có một lịch thành công', async () => {
      const a = await buy(), b = await buy('other');
      const results = await Promise.all([book(body(a, plus(5))), book(body(b, plus(5)), 'other')]);
      assert.deepEqual(results.map(r => r.status).sort(), [201, 409]);
      assert.equal((await query(`SELECT COUNT(*) N FROM dbo.LICH_HEN_SPA WHERE MaKTV=${d.MaKTV} AND NgayHen='${plus(5)}' AND MaCa=${d.MaCa} AND TrangThai<>N'DaHuy'`))[0].N, 1);
    });
    await t.test('Hai yêu cầu dùng cùng vé cho hai KTV chỉ có một lịch thành công', async () => {
      const receipt = await buy();
      const results = await Promise.all([book(body(receipt, plus(6))), book(body(receipt, plus(6), d.OtherKTV))]);
      assert.deepEqual(results.map(r => r.status).sort(), [201, 409]);
      assert.equal((await query(`SELECT COUNT(*) N FROM dbo.LICH_HEN_SPA WHERE MaHD=${receipt} AND TrangThai<>N'DaHuy'`))[0].N, 1);
    });
    await t.test('Role dịch vụ có SELECT/EXECUTE Spa, không có quyền ghi trực tiếp lịch', async () => {
      const p = await query(`CREATE USER cn06_service_test WITHOUT LOGIN; ALTER ROLE fitlife_member_api ADD MEMBER cn06_service_test;
        EXECUTE AS USER=N'cn06_service_test'; SELECT HAS_PERMS_BY_NAME('dbo.sp_DatLichHenSpa','OBJECT','EXECUTE') AS CanBook,
          HAS_PERMS_BY_NAME('dbo.sp_HuyLichHenSpa','OBJECT','EXECUTE') AS CanCancel,
          HAS_PERMS_BY_NAME('dbo.KTV_CHUYEN_MON','OBJECT','SELECT') AS CanRead,
          HAS_PERMS_BY_NAME('dbo.LICH_HEN_SPA','OBJECT','INSERT') AS CanInsert; REVERT;`);
      assert.deepEqual(p[0], { CanBook: 1, CanCancel: 1, CanRead: 1, CanInsert: 0 });
    });
  } finally { await f.close(); }
});
