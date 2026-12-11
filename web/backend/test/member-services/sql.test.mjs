import assert from 'node:assert/strict';
import { randomUUID, randomBytes } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import { connectDatabase } from '../../src/db/database.mjs';
import { createMemberRepository } from '../../src/modules/hoi-vien/repository.mjs';
import { createCheckInRepository } from '../../src/modules/check-in/repository.mjs';
import { createSessionRepository } from '../../src/db/session-repository.mjs';
import { createSqlPtRepository } from '../../src/modules/pt/repository.mjs';
import { createApp } from '../../src/app.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';
import { createApiClient } from '../../../frontend/src/features/api-client.mjs';

test('HTTP + frontend client + SQL: mua gói → đăng ký → check-in, lịch sử và đánh giá đúng chủ', { timeout: 120000 }, async t => {
  const name = 'FitLife_Member_Test_' + randomUUID().replaceAll('-', '');
  const env = { ...process.env, MSSQL_DRIVER: process.env.MSSQL_DRIVER || 'msnodesqlv8', MSSQL_SERVER: process.env.MSSQL_SERVER || 'localhost',
    MSSQL_TRUSTED_CONNECTION: process.env.MSSQL_TRUSTED_CONNECTION || 'true', MSSQL_ENCRYPT: 'true', MSSQL_TRUST_SERVER_CERTIFICATE: 'true' };
  let master, connection, server, created = false;
  const file = path => readFile(new URL(path, import.meta.url), 'utf8');
  const batches = async text => { for (const batch of text.split(/^\s*GO\s*\r?$/im)) if (batch.trim()) await connection.pool.request().batch(batch); };
  try {
    master = await connectDatabase({ ...env, MSSQL_DATABASE: 'master' });
    assert.match(name, /^FitLife_Member_Test_[a-f0-9]{32}$/);
    await master.pool.request().batch(`CREATE DATABASE [${name}]; ALTER DATABASE [${name}] SET COMPATIBILITY_LEVEL=160;`); created = true;
    connection = await connectDatabase({ ...env, MSSQL_DATABASE: name });
    const version = (await connection.pool.request().query("SELECT @@VERSION AS Version, compatibility_level AS Compat FROM sys.databases WHERE name=DB_NAME();")).recordset[0];
    console.log(`Database: ${name}; SQL: ${version.Version.split('\n')[0]}; compatibility: ${version.Compat}`);
    const ddl = await file('../../../../sql/01-schema/Final.sql');
    const prefix = /^\s*USE\s+master\s*;?\s*GO\s*(?:if\s+DB_ID\('FitLifeHubDB'\)\s+is\s+not\s+null\s+drop\s+database\s+FitLifeHubDB\s*;\s*)?CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*GO\s*USE\s+FitLifeHubDB\s*;?\s*GO\s*/i;
    assert.ok(prefix.test(ddl), 'Final.sql preamble must match before creating test schema');
    const body = ddl.replace(prefix, ''); assert.ok(!/\b(?:USE\s|CREATE\s+DATABASE)/i.test(body));
    await batches(body);
    for (const path of ['sp-kiem-tra-check-in-hoi-vien.sql', 'sp-tao-dang-ky-goi-hoi-vien.sql', 'sp-thanh-toan-chung-hoa-don.sql', 'sp-thanh-toan-goi-hoa-don.sql', 'sp-gui-danh-gia-pt.sql'])
      await batches(await file('../../../../sql/04-procedure-function/' + path));
    await batches(await file('../../src/modules/hoi-vien/quyen-service-hoi-vien.sql'));
    await batches(await file('./fixture.sql'));
    const tokens = Object.fromEntries(['staff','member','other','empty','device'].map(k => [k, randomBytes(32).toString('base64url')]));
    const identities = [
      { role:'LeTan', maNV:1, maCN:1, tokenHash:hashToken(tokens.staff) },
      ...[['member',1],['other',2],['empty',3]].map(([key,maHV]) => ({ role:'HoiVien',maHV,tokenHash:hashToken(tokens[key]) })),
      { role:'ThietBi', maThietBi:2, tokenHash:hashToken(tokens.device) },
    ];
    const app = createApp({ identities,
      ptRepository:createSqlPtRepository(connection.pool,connection.sql),
      checkInRepository:createCheckInRepository(connection.pool,connection.sql),
      memberRepository:createMemberRepository(connection.pool,connection.sql),
      sessionRepository:createSessionRepository(connection.pool,connection.sql),
    });
    server = await new Promise(resolve => { const listener = app.listen(0,'127.0.0.1',() => resolve(listener)); });
    const baseUrl = `http://127.0.0.1:${server.address().port}/api`;
    const client = actor => createApiClient({ baseUrl, getToken:() => tokens[actor] });
    const staff=client('staff'), member=client('member'), other=client('other'), empty=client('empty');
    const scalar = async query => Object.values((await connection.pool.request().query(query)).recordset[0])[0];
    const scan = (qr, gate=1, c=staff) => c('/check-in',{method:'POST',body:{MaQR:qr,MaThietBi:gate}});
    const today = new Date(Date.now()+7*3600000).toISOString().slice(0,10);
    const from = new Date(Date.now()-7*86400000+7*3600000).toISOString().slice(0,10);
    const range = `?tuNgay=${from}&denNgay=${today}`;
    await t.test('Role service chỉ có SELECT/EXECUTE cần thiết, không được INSERT log trực tiếp', async () => {
      const result = await connection.pool.request().batch(`CREATE USER member_service_test WITHOUT LOGIN;
        ALTER ROLE fitlife_member_api ADD MEMBER member_service_test;
        EXECUTE AS USER=N'member_service_test';
        SELECT HAS_PERMS_BY_NAME('dbo.LICH_SU_CHECKIN','OBJECT','SELECT') AS CanRead,
          HAS_PERMS_BY_NAME('dbo.sp_KiemTraCheckIn','OBJECT','EXECUTE') AS CanScan,
          HAS_PERMS_BY_NAME('dbo.LICH_SU_CHECKIN','OBJECT','INSERT') AS CanInsert;
        REVERT;`);
      assert.deepEqual(result.recordset[0], { CanRead:1, CanScan:1, CanInsert:0 });
    });
    await t.test('Phiên, cổng đúng chi nhánh; token cổng không chọn cổng khác', async () => {
      assert.equal((await staff('/identity/session')).data.MaNV,1);
      assert.deepEqual((await staff('/check-in/thiet-bi')).data.map(g=>g.MaThietBi),[1,3]);
      await assert.rejects(scan('TASK8-A',2),e=>e.status===403);
      await assert.rejects(scan('TASK8-A',1,client('device')),e=>e.status===403);
      // Cùng một token hội viên truy cập được hai module trên một app/pool chung.
      const [ptSession, ptRegistrations] = await Promise.all([other('/pt/session'),other('/pt/dang-ky')]);
      assert.equal(ptSession.data.maHV,2); assert.equal(ptRegistrations.data.length,1);
      await assert.rejects(staff('/pt/session'),e=>e.status===401);
    });
    await t.test('Không quyền gói, thẻ khóa, cổng hỏng: từ chối và không ghi log', async () => {
      for (const [qr,gate,code] of [['TASK8-A',1,'GOI_KHONG_DU_DIEU_KIEN'],['TASK8-LOCKED',1,'THE_KHONG_HOP_LE'],['TASK8-A',3,'CONG_KHONG_HOP_LE']]) {
        const row=(await scan(qr,gate)).data; assert.equal(row.DuocVao,false); assert.equal(row.MaKetQua,code);
      }
      assert.equal(await scalar('SELECT COUNT(*) N FROM dbo.LICH_SU_CHECKIN'),0);
    });
    await t.test('Thủ tục thanh toán Quyên gọi tạo đăng ký Huy; gói vừa mua cấp quyền ngay', async () => {
      const result=await connection.pool.request().query(`DECLARE @Lines dbo.DS_GOI_BAN,@HD INT,@N INT;
        INSERT @Lines(MaGoi,SoLuong) VALUES(1,1);
        EXEC dbo.sp_LapHoaDonGoi @MaHV=1,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@Lines,@MaCN=1,@MaNV=1,@MaHD=@HD OUTPUT,@SoDangKyTao=@N OUTPUT;
        SELECT @HD AS MaHD,@N AS SoDangKyTao;`);
      const row=result.recordsets.at(-1)[0]; assert.ok(row.MaHD>2); assert.equal(row.SoDangKyTao,1);
      const output=(await scan('TASK8-A')).data; assert.equal(output.DuocVao,true); assert.equal(output.MaHV,1); assert.equal(typeof output.MaCheckIn,'string');
      console.log(`MaHD=${row.MaHD}; MaCheckIn=${output.MaCheckIn}; registrations=${JSON.stringify((await member('/hoi-vien/1/dang-ky')).data.map(d=>d.MaDK))}`);
      assert.equal(await scalar('SELECT COUNT(*) N FROM dbo.LICH_SU_CHECKIN'),1);
      assert.equal(await scalar('SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=1'),0);
    });
    await t.test('PT đúng chi nhánh được vào, sai chi nhánh bị từ chối; số buổi giữ nguyên', async () => {
      assert.equal((await scan('TASK8-B')).data.DuocVao,true);
      assert.equal((await scan('TASK8-B',2,client('device'))).data.MaKetQua,'GOI_KHONG_DU_DIEU_KIEN');
      assert.equal(await scalar('SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=2'),10);
    });
    await t.test('Lịch sử, gói, InBody đúng chủ; hội viên rỗng và khoảng ngày rỗng', async () => {
      assert.equal((await member('/hoi-vien/1/check-in'+range)).data.length,1);
      assert.equal((await other('/hoi-vien/2/check-in'+range)).data.length,1);
      assert.equal((await member('/hoi-vien/1/buoi-tap'+range)).data.length,1);
      assert.equal((await member('/hoi-vien/1/inbody'+range)).data.length,2);
      for(const path of ['check-in','buoi-tap','inbody']) {
        assert.deepEqual((await empty('/hoi-vien/3/'+path+range)).data,[]);
        await assert.rejects(member('/hoi-vien/2/'+path+range),e=>e.status===403);
      }
      assert.deepEqual((await member('/hoi-vien/1/check-in?tuNgay=2020-01-01&denNgay=2020-01-01')).data,[]);
      assert.ok((await member('/hoi-vien/1/dang-ky')).data.some(row=>row.LoaiGoi==='TronGoi'&&row.TenCN===null));
    });
    await t.test('Biên ngày Việt Nam: gồm 00:00 và cuối ngày, loại 00:00 hôm sau', async () => {
      await connection.pool.request().query(`DECLARE @D DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
        INSERT dbo.LICH_SU_CHECKIN(MaHV,MaCN,MaThietBi,GioVao)
        VALUES(3,1,1,DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@D))),
          (3,1,1,DATEADD(SECOND,-1,DATEADD(HOUR,17,CONVERT(DATETIME2(0),@D)))),
          (3,1,1,DATEADD(HOUR,17,CONVERT(DATETIME2(0),@D)));`);
      assert.equal((await empty(`/hoi-vien/3/check-in?tuNgay=${today}&denNgay=${today}`)).data.length,2);
    });
    await t.test('Đánh giá sai chủ và trùng bị từ chối; đúng chủ lưu và hiện lại; không trừ buổi', async () => {
      await assert.rejects(member('/buoi-tap/2/danh-gia',{method:'POST',body:{soSao:5}}),e=>e.code==='58204');
      await member('/buoi-tap/1/danh-gia',{method:'POST',body:{soSao:5,nhanXet:'Tốt'}});
      const row=(await member('/hoi-vien/1/buoi-tap'+range)).data[0]; assert.equal(row.DaDanhGia,true); assert.equal(row.SoSao,5);
      await assert.rejects(member('/buoi-tap/1/danh-gia',{method:'POST',body:{soSao:4}}),e=>e.code==='58206');
      assert.equal(await scalar('SELECT COUNT(*) N FROM dbo.DANH_GIA_PT'),1);
      assert.equal(await scalar('SELECT SoBuoiConLai FROM dbo.DANG_KY_GOI WHERE MaDK=1'),0);
    });
    await t.test('Hiệu lực gói theo ngày Việt Nam tách khỏi hợp đồng và số buổi đặt được', async () => {
      const db = connection.pool;
      await db.request().query(`DECLARE @NgayVN DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
        INSERT dbo.HOA_DON(MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia)
          VALUES(3,1,1,N'TaiQuay',N'TienMat',1200000,0);
        DECLARE @HD INT=SCOPE_IDENTITY();
        INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES(@HD,1,1,1200000);
        INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,NgayBatDau,NgayHetHan,TrangThai)
          VALUES(3,1,@HD,DATEADD(DAY,-10,@NgayVN),DATEADD(DAY,-1,@NgayVN),N'DangHoatDong');`);
      const getTronGoi = async () => (await empty('/hoi-vien/3/dang-ky')).data[0];
      const expired = await getTronGoi();
      assert.equal(expired.TrangThai, 'DangHoatDong');
      assert.equal(expired.TinhTrangSuDung, 'HetHan');
      await db.request().query(`UPDATE dbo.DANG_KY_GOI SET NgayHetHan=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME())) WHERE MaHV=3;`);
      assert.equal((await getTronGoi()).TinhTrangSuDung, 'ConHieuLuc');
      await db.request().query(`DECLARE @NgayVN DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
        UPDATE dbo.DANG_KY_GOI SET NgayBatDau=DATEADD(DAY,1,@NgayVN),NgayHetHan=DATEADD(DAY,10,@NgayVN) WHERE MaHV=3;`);
      assert.equal((await getTronGoi()).TinhTrangSuDung, 'ChuaBatDau');
      await db.request().query(`UPDATE dbo.DANG_KY_GOI SET TrangThai=N'DaHuy' WHERE MaHV=3;`);
      const cancelled = await getTronGoi();
      assert.equal(cancelled.TrangThai, 'DaHuy');
      assert.equal(cancelled.TinhTrangSuDung, 'KhongHieuLuc');

      const getPt = async () => (await other('/hoi-vien/2/dang-ky')).data[0];
      await db.request().query(`UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=0 WHERE MaDK=2;`);
      assert.equal((await getPt()).TinhTrangSuDung, 'HetBuoi');
      await db.request().query(`UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=1 WHERE MaDK=2;
        INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai)
        VALUES(2,2,2,1,1,DATEADD(DAY,7,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),N'DaDat');`);
      const reserved = await getPt();
      assert.equal(reserved.SoBuoiConLai, 1);
      assert.equal(reserved.SoBuoiKhaDung, 0);
      assert.equal(reserved.TinhTrangSuDung, 'ConHieuLuc');
    });
  } finally {
    if (server) { server.closeAllConnections(); await new Promise(resolve=>server.close(resolve)); }
    await connection?.pool.close();
    if (created) { assert.match(name,/^FitLife_Member_Test_[a-f0-9]{32}$/); await master.pool.request().batch(`ALTER DATABASE [${name}] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [${name}];`); console.log('Dropped test database: '+name); }
    await master?.pool.close();
  }
});
