import assert from 'node:assert/strict';
import test from 'node:test';
import { registrationFixture } from './registration-fixture.mjs';

test('CN03 HTTP/SQL: gia hạn online nguyên tử, đúng chủ, nối hạn và giữ số buổi PT độc lập', { timeout: 120000 }, async t => {
  const f = await registrationFixture({ withRenewal: true });
  try {
    const d = f.renewalData, { api, query } = f;
    console.log(`CN03 CSDL GUID riêng; SQL ${f.version.Version}; compatibility ${f.version.Compatibility}`);
    const buy = async (maHV, maGoi) => {
      const r = await api('/ban-goi/hoa-don', { method: 'POST', body: { maHV, phuongThucTT: 'TienMat', danhSachGoi: [{ maGoi, soLuong: 1 }] } });
      assert.equal(r.status, 201, JSON.stringify(r)); return r.data;
    };
    const card = async maHV => { const r = await api(`/hoi-vien/${maHV}/the`, { method: 'POST', body: { thaoTac: 'CAP' } }); assert.equal(r.status, 201, JSON.stringify(r)); return r.data.MaThe; };
    const renew = (maDK, maGoi, extra = {}, actor = 'member') => api('/ban-goi/hoa-don', { actor, method: 'POST', body: { phuongThucTT: 'VNPay', maDKGiaHan: maDK, danhSachGoi: [{ maGoi, soLuong: 1 }], ...extra } });
    const counts = async () => (await query(`SELECT (SELECT COUNT(*) FROM dbo.HOA_DON) H,(SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON) C,
      (SELECT COUNT(*) FROM dbo.DANG_KY_GOI) D,(SELECT COUNT(*) FROM dbo.LICH_SU_TICH_DIEM) L,
      (SELECT SUM(DiemHienTai) FROM dbo.TAI_KHOAN_LOYALTY) P,(SELECT SUM(TongChiTieu) FROM dbo.CHI_TIEU_THANG_HOI_VIEN) T;`))[0];
    const first = await buy(d.MaHV, d.TronGoi), originalId = first.DangKyMoi[0].MaDK;
    const original = (await query(`SELECT * FROM dbo.DANG_KY_GOI WHERE MaDK=${originalId}`))[0];
    let activeCard, second, ptId;
    await t.test('Thiếu thẻ hoạt động từ chối và rollback mọi bảng thanh toán/Loyalty', async () => {
      const before = await counts(), r = await renew(originalId, d.TronGoi);
      assert.equal(r.error.code, '52607', JSON.stringify(r)); assert.deepEqual(await counts(), before);
      activeCard = await card(d.MaHV);
    });
    await t.test('Trọn gói tạo đăng ký mới nối tiếp, hóa đơn Online không có nhân viên, giữ nguyên đăng ký cũ', async () => {
      const r = await renew(originalId, d.TronGoi); assert.equal(r.status, 201, JSON.stringify(r)); second = r.data;
      const newId = second.DangKyMoi[0].MaDK;
      const rows = await query(`SELECT IIF(n.NgayBatDau=DATEADD(DAY,1,o.NgayHetHan),1,0) NoiTiep,
        IIF(n.NgayHetHan=DATEADD(MONTH,g.ThoiHanThang,n.NgayBatDau),1,0) DungHan,h.KenhBan,h.MaNV,h.MaHV,h.MaCN
        FROM dbo.DANG_KY_GOI n JOIN dbo.GOI_DICH_VU g ON g.MaGoi=n.MaGoi JOIN dbo.HOA_DON h ON h.MaHD=n.MaHD
        CROSS JOIN dbo.DANG_KY_GOI o WHERE n.MaDK=${newId} AND o.MaDK=${originalId}`);
      assert.deepEqual(rows[0], { NoiTiep: 1, DungHan: 1, KenhBan: 'Online', MaNV: null, MaHV: d.MaHV, MaCN: 1 });
      assert.deepEqual((await query(`SELECT * FROM dbo.DANG_KY_GOI WHERE MaDK=${originalId}`))[0], original);
      assert.equal((await query(`SELECT COUNT(*) N FROM dbo.LICH_SU_TICH_DIEM WHERE MaHD=${second.MaHD} AND LoaiBienDong=N'CongDiem'`))[0].N, 1);
    });
    await t.test('Gia hạn tiếp nối sau cả gói mua trước; đăng ký chưa bắt đầu không dùng làm gốc', async () => {
      const before = await counts(), invalid = await renew(second.DangKyMoi[0].MaDK, d.TronGoi);
      assert.equal(invalid.error.code, '52609'); assert.deepEqual(await counts(), before);
      const third = await renew(originalId, d.TronGoi); assert.equal(third.status, 201, JSON.stringify(third));
      assert.equal((await query(`SELECT IIF(n.NgayBatDau=DATEADD(DAY,1,o.NgayHetHan),1,0) OK FROM dbo.DANG_KY_GOI n CROSS JOIN dbo.DANG_KY_GOI o WHERE n.MaDK=${third.data.DangKyMoi[0].MaDK} AND o.MaDK=${second.DangKyMoi[0].MaDK}`))[0].OK, 1);
    });
    await t.test('Gói đã hết hạn bắt đầu từ ngày thanh toán VN', async () => {
      const b = await buy(d.OtherHV, d.TronGoi), old = b.DangKyMoi[0].MaDK; await card(d.OtherHV);
      await query(`UPDATE dbo.DANG_KY_GOI SET NgayBatDau=DATEADD(DAY,-100,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),NgayHetHan=DATEADD(DAY,-1,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),TrangThai=N'HetHan' WHERE MaDK=${old}`);
      const r = await renew(old, d.TronGoi, {}, 'other'); assert.equal(r.status, 201, JSON.stringify(r));
      assert.equal((await query(`SELECT IIF(d.NgayBatDau=CONVERT(DATE,DATEADD(HOUR,7,h.NgayLap)),1,0) OK FROM dbo.DANG_KY_GOI d JOIN dbo.HOA_DON h ON h.MaHD=d.MaHD WHERE d.MaDK=${r.data.DangKyMoi[0].MaDK}`))[0].OK, 1);
    });
    await t.test('PT tạo định mức riêng, không sửa số buổi cũ và giữ chi nhánh PT cũ', async () => {
      const b = await buy(d.MaHV, d.GoiPT); ptId = b.DangKyMoi[0].MaDK;
      await query(`UPDATE dbo.DANG_KY_GOI SET MaCN=2,SoBuoiConLai=2 WHERE MaDK=${ptId}`);
      const r = await renew(ptId, d.GoiPT, { phuongThucTT: 'The' }); assert.equal(r.status, 201, JSON.stringify(r));
      const row = (await query(`SELECT n.MaCN,n.NgayHetHan,n.SoBuoiTong,n.SoBuoiConLai,g.SoBuoiPT,o.SoBuoiConLai Cu FROM dbo.DANG_KY_GOI n JOIN dbo.GOI_DICH_VU g ON g.MaGoi=n.MaGoi CROSS JOIN dbo.DANG_KY_GOI o WHERE n.MaDK=${r.data.DangKyMoi[0].MaDK} AND o.MaDK=${ptId}`))[0];
      assert.equal(row.MaCN, 2); assert.equal(row.NgayHetHan, null); assert.equal(row.Cu, 2);
      assert.equal(row.SoBuoiTong, row.SoBuoiPT); assert.equal(row.SoBuoiConLai, row.SoBuoiPT);
    });
    await t.test('Sai chủ, sai loại, nhiều gói, tiền mặt và giả danh/giá đều bị chặn, không ghi dở dang', async () => {
      const before = await counts();
      const bad = [await renew(originalId, d.TronGoi, {}, 'other'), await renew(originalId, d.GoiPT),
        await renew(originalId, d.TronGoi, { danhSachGoi: [{ maGoi: d.TronGoi, soLuong: 2 }] }),
        await renew(originalId, d.TronGoi, { danhSachGoi: [{ maGoi: d.TronGoi, soLuong: 1 }, { maGoi: d.GoiPT, soLuong: 1 }] }),
        await renew(originalId, d.TronGoi, { phuongThucTT: 'TienMat' }), await renew(originalId, d.TronGoi, { maHV: d.OtherHV }),
        await renew(originalId, d.TronGoi, { giaTien: 1 }), await renew(originalId, d.TronGoi, { maCN: 2, maNV: 1 })];
      assert.ok(bad.every(r => r.status >= 400 && r.status < 500), JSON.stringify(bad)); assert.deepEqual(await counts(), before);
      assert.equal((await api(`/ban-goi/hoi-vien/${d.OtherHV}/gia-han`, { actor: 'member' })).status, 403);
      assert.equal((await api(`/ban-goi/hoa-don/${second.MaHD}`, { actor: 'other' })).status, 404);
    });
    await t.test('Thẻ khóa rollback; voucher lấy giá phía SQL, dùng một lần và hóa đơn đọc lại được', async () => {
      const v = (await query(`DECLARE @U INT; INSERT dbo.UU_DAI_VOUCHER(TenUuDai,DiemCanDoi,GiaTriGiam) VALUES(N'Voucher CN03 fixture',100,100000); SET @U=SCOPE_IDENTITY();
        INSERT dbo.DOI_VOUCHER(MaTK,MaUuDai,HanSuDung,GiaTriGiam) OUTPUT inserted.MaDoi SELECT MaTK,@U,DATEADD(DAY,7,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),100000 FROM dbo.TAI_KHOAN_LOYALTY WHERE MaHV=${d.MaHV}`))[0].MaDoi;
      await api(`/hoi-vien/${d.MaHV}/the`, { method: 'POST', body: { thaoTac: 'KHOA', maThe: activeCard } });
      const before = await counts(), locked = await renew(ptId, d.GoiPT, { maDoi: v });
      assert.equal(locked.error.code, '52607'); assert.deepEqual(await counts(), before);
      assert.ok((await api(`/ban-goi/hoi-vien/${d.MaHV}/voucher`, { actor: 'member' })).data.some(row => row.MaDoi === v));
      await api(`/hoi-vien/${d.MaHV}/the`, { method: 'POST', body: { thaoTac: 'MO_KHOA', maThe: activeCard } });
      const r = await renew(ptId, d.GoiPT, { maDoi: v }); assert.equal(r.status, 201, JSON.stringify(r));
      const price = (await query(`SELECT GiaTien FROM dbo.GOI_DICH_VU WHERE MaGoi=${d.GoiPT}`))[0].GiaTien;
      assert.equal(r.data.ThanhTien, Math.max(0, price - 100000));
      const used = await counts(); assert.equal((await renew(ptId, d.GoiPT, { maDoi: v })).error.code, '59016'); assert.deepEqual(await counts(), used);
      const read = await api(`/ban-goi/hoa-don/${r.data.MaHD}`, { actor: 'member' }); assert.equal(read.data.MaHD, r.data.MaHD); assert.equal(read.data.DangKyMoi.length, 1);
      assert.ok((await api(`/ban-goi/hoi-vien/${d.MaHV}/hoa-don?soDong=50`, { actor: 'member' })).data.some(h => h.MaHD === r.data.MaHD));
    });
  } finally { await f.close(); }
});
