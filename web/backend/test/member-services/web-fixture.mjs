import assert from 'node:assert/strict';
import { randomBytes, randomUUID, createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { createApp } from '../../src/app.mjs';
import { connectDatabase } from '../../src/db/database.mjs';
import { createCheckInRepository } from '../../src/modules/check-in/repository.mjs';
import { createMemberRepository } from '../../src/modules/hoi-vien/repository.mjs';
import { createSessionRepository } from '../../src/db/session-repository.mjs';
import { hashToken } from '../../src/middleware/auth.mjs';

// Fixture riêng cho check-in web; chuẩn bị quyền gói bằng SP thật, không thử UI bán gói.
export async function createWebFixture() {
  const database = 'FitLife_Member_Web_' + randomUUID().replaceAll('-', '');
  const env = { ...process.env, MSSQL_DRIVER:process.env.MSSQL_DRIVER || 'msnodesqlv8',MSSQL_SERVER:process.env.MSSQL_SERVER || 'localhost',
    MSSQL_TRUSTED_CONNECTION:process.env.MSSQL_TRUSTED_CONNECTION || 'true',MSSQL_ENCRYPT:'true',MSSQL_TRUST_SERVER_CERTIFICATE:'true' };
  const sourceHashes = {};
  let master, connection, server, created = false;
  const close = async () => {
    if(server) { server.closeAllConnections();await new Promise(resolve=>server.close(resolve));server=null; }
    await connection?.pool.close();connection=null;
    if(created) { assert.match(database,/^FitLife_Member_Web_[a-f0-9]{32}$/);await master.pool.request().batch(`ALTER DATABASE [${database}] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [${database}];`);created=false; }
    await master?.pool.close();master=null;
  };
  try {
    master=await connectDatabase({...env,MSSQL_DATABASE:'master'});
    await master.pool.request().batch(`CREATE DATABASE [${database}]; ALTER DATABASE [${database}] SET COMPATIBILITY_LEVEL=160;`);created=true;
    connection=await connectDatabase({...env,MSSQL_DATABASE:database});
    const query=async text=>(await connection.pool.request().query(text)).recordset;
    const source=async path=>{const bytes=await readFile(new URL(path,import.meta.url));sourceHashes[path]=createHash('sha256').update(bytes).digest('hex');return bytes.toString('utf8');};
    const batches=async text=>{for(const part of text.split(/^\s*GO\s*\r?$/im))if(part.trim())await connection.pool.request().batch(part);};
    const raw=await source('../../../../sql/01-schema/Final.sql');
    const prefix=/^\s*USE\s+master\s*;?\s*GO\s*(?:if\s+DB_ID\('FitLifeHubDB'\)\s+is\s+not\s+null\s+drop\s+database\s+FitLifeHubDB\s*;\s*)?CREATE\s+DATABASE\s+FitLifeHubDB\s*;?\s*GO\s*USE\s+FitLifeHubDB\s*;?\s*GO\s*/i;
    assert.ok(prefix.test(raw));const ddl=raw.replace(prefix,'');assert.ok(!/\b(?:USE\s|CREATE\s+DATABASE)/i.test(ddl));await batches(ddl);
    for(const name of ['sp-kiem-tra-check-in-hoi-vien.sql','sp-tao-dang-ky-goi-hoi-vien.sql','sp-thanh-toan-chung-hoa-don.sql','sp-thanh-toan-goi-hoa-don.sql','sp-gui-danh-gia-pt.sql'])
      await batches(await source('../../../../sql/04-procedure-function/'+name));
    await batches(await source('./fixture.sql'));
    for(const path of ['./web-fixture.mjs','./web-sql.test.mjs','../../../frontend/src/features/check-in/CheckInPage.jsx',
      '../../../frontend/src/features/check-in/api.js','../../src/modules/check-in/router.mjs','../../src/modules/check-in/repository.mjs'])await source(path);
    await batches(`
      INSERT dbo.HOI_VIEN(HoTen,SDT,CCCD,GioiTinh,NgaySinh,MaCN,MaNV) VALUES(N'Trọn gói hết hạn web','0900000008','900000000004',N'Nam','20000101',1,1);
      INSERT dbo.THE_HOI_VIEN(MaHV,MaQR,TrangThai) VALUES(4,'TASK8-EXPIRED',N'DangHoatDong');
      INSERT dbo.HOA_DON(MaHV,MaNV,MaCN,KenhBan,PhuongThucTT,TongTien,GiamGia) VALUES(4,1,1,N'TaiQuay',N'TienMat',1200000,0);
      DECLARE @HD INT=CONVERT(INT,SCOPE_IDENTITY()),@D DATE=CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()));
      INSERT dbo.CHI_TIET_HOA_DON(MaHD,MaGoi,SoLuong,DonGia) VALUES(@HD,1,1,1200000);
      -- Cố ý chưa đổi cờ trạng thái: check-in phải xét ngày hết hạn thật.
      INSERT dbo.DANG_KY_GOI(MaHV,MaGoi,MaHD,NgayBatDau,NgayHetHan,TrangThai) VALUES(4,1,@HD,DATEADD(MONTH,-4,@D),DATEADD(DAY,-1,@D),N'DangHoatDong');
      DECLARE @Lines dbo.DS_GOI_BAN; INSERT @Lines(MaGoi,SoLuong) VALUES(1,1);
      EXEC dbo.sp_LapHoaDonGoi @MaHV=1,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@Lines,@MaCN=1,@MaNV=1;
    `);
    const token=randomBytes(32).toString('base64url');
    const app=createApp({identities:[{role:'LeTan',maNV:1,maCN:1,tokenHash:hashToken(token)}],
      checkInRepository:createCheckInRepository(connection.pool,connection.sql),memberRepository:createMemberRepository(connection.pool,connection.sql),
      sessionRepository:createSessionRepository(connection.pool,connection.sql)});
    server=await new Promise(resolve=>{const s=app.listen(0,'127.0.0.1',()=>resolve(s));});
    const version=(await query("SELECT CONVERT(VARCHAR(128),SERVERPROPERTY('ProductVersion')) AS version,compatibility_level AS compatibility FROM sys.databases WHERE name=DB_NAME();"))[0];
    return {database,token,baseUrl:`http://127.0.0.1:${server.address().port}`,query,close,
      metadata:{createdAtUTC:new Date().toISOString(),server:env.MSSQL_SERVER,...version,database,sourceHashes,scope:'Fixture tổng hợp riêng; chuẩn bị gói bằng SQL/SP, không thử giao diện bán gói hoặc seed chung.'},
      snapshot:async()=>({
        registrations:await query('SELECT MaHV,MaHD,MaDK,MaGoi,NgayBatDau,NgayHetHan,SoBuoiConLai,TrangThai FROM dbo.DANG_KY_GOI ORDER BY MaDK;'),
        logs:await query('SELECT CONVERT(VARCHAR(20),MaCheckIn) AS MaCheckIn,MaHV,MaCN,MaThietBi,GioVao FROM dbo.LICH_SU_CHECKIN ORDER BY MaCheckIn;'),
      }),
    };
  }catch(error){await close();throw error;}
}
