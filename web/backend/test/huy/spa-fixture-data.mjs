// Chỉ gọi trong CSDL GUID của registrationFixture, không nạp CSDL đang dùng.
export async function prepareSpaFixture({ pool, sql, file, batches, staffId }) {
  for (const path of ['../../../../data-gen/danh-muc-dich-vu-spa.sql',
    '../../../../sql/04-procedure-function/sp-dat-lich-hen-spa.sql', '../../../../sql/04-procedure-function/sp-huy-lich-hen-spa.sql',
    '../../../../sql/05-trigger/trg-giu-phan-cong-lich-spa.sql', '../../src/modules/spa/quyen-service-spa.sql']) await batches(await file(path));
  const result = await pool.request().input('Staff', sql.Int, staffId).query(`
    DECLARE @A INT,@B INT,@CV INT;
    IF NOT EXISTS(SELECT 1 FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'VeSpaLe')
      INSERT dbo.GOI_DICH_VU(TenGoi,LoaiGoi,ThoiHanThang,SoBuoiPT,GiaTien) VALUES(N'Vé Spa fixture CN06',N'VeSpaLe',NULL,NULL,150000);
    EXEC dbo.sp_DangKyHoiVien @HoTen=N'Hội viên Spa A',@SDT='0976666601',@CCCD='976666666601',@NgaySinh='20000101',@GioiTinh=N'Nam',@MaCN=1,@MaNV=@Staff,@MaHV=@A OUTPUT;
    EXEC dbo.sp_DangKyHoiVien @HoTen=N'Hội viên Spa B',@SDT='0976666602',@CCCD='976666666602',@NgaySinh='20000101',@GioiTinh=N'Nu',@MaCN=1,@MaNV=@Staff,@MaHV=@B OUTPUT;
    IF NOT EXISTS(SELECT 1 FROM dbo.CHUC_VU WHERE TenCV=N'KTV_Spa') INSERT dbo.CHUC_VU(TenCV,HeSoLuong) VALUES(N'KTV_Spa',1);
    SELECT @CV=MaChucVu FROM dbo.CHUC_VU WHERE TenCV=N'KTV_Spa';
    DECLARE @K TABLE(MaNV INT,HoTen NVARCHAR(100),MaCN INT);
    INSERT dbo.NHAN_SU(HoTen,NgaySinh,GioiTinh,Sdt,CCCD,MaChucVu,MaCN_HienTai,LuongCoBan,NgayVaoLam)
      OUTPUT inserted.MaNV,inserted.HoTen,inserted.MaCN_HienTai INTO @K
      VALUES(N'KTV Spa CN06 A','19900101',N'Nam','0986666601','986666666601',@CV,1,10000000,'20200101'),
        (N'KTV Spa CN06 B','19900101',N'Nữ','0986666602','986666666602',@CV,1,10000000,'20200101'),
        (N'KTV Spa CN06 Khác CN','19900101',N'Nam','0986666603','986666666603',@CV,2,10000000,'20200101'),
        (N'KTV Spa CN06 Đã nghỉ','19900101',N'Nam','0986666604','986666666604',@CV,1,10000000,'20200101');
    INSERT dbo.LICH_SU_DIEU_CHUYEN(MaNV,MaCN,NgayBatDau,MaNV_Duyet) SELECT MaNV,MaCN,'20200101',@Staff FROM @K;
    INSERT dbo.KY_THUAT_VIEN(MaKTV,TrangThai) SELECT MaNV,CASE WHEN HoTen=N'KTV Spa CN06 Đã nghỉ' THEN N'DaNghiViec' ELSE N'DangLamViec' END FROM @K;
    DECLARE @Service INT=(SELECT MIN(MaChuyenMon) FROM dbo.CHUYEN_MON WHERE LoaiChuyenMon=N'Spa');
    INSERT dbo.KTV_CHUYEN_MON(MaKTV,MaChuyenMon) SELECT MaNV,@Service FROM @K;
    INSERT dbo.KTV_CHUYEN_MON(MaKTV,MaChuyenMon)
      SELECT k.MaNV,s.MaChuyenMon FROM @K k CROSS JOIN dbo.CHUYEN_MON s WHERE k.HoTen=N'KTV Spa CN06 A' AND s.LoaiChuyenMon=N'Spa' AND s.MaChuyenMon<>@Service;
    IF NOT EXISTS(SELECT 1 FROM dbo.CA_DAY WHERE GioBatDau='09:00' AND GioKetThuc='10:00') INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'Spa 09h','09:00','10:00');
    IF NOT EXISTS(SELECT 1 FROM dbo.CA_DAY WHERE GioBatDau='10:00' AND GioKetThuc='11:00') INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'Spa 10h','10:00','11:00');
    SELECT @A AS MaHV,@B AS OtherHV,@Service AS MaChuyenMon,
      (SELECT MaNV FROM @K WHERE HoTen=N'KTV Spa CN06 A') AS MaKTV,
      (SELECT MaNV FROM @K WHERE HoTen=N'KTV Spa CN06 B') AS OtherKTV,
      (SELECT MaNV FROM @K WHERE HoTen=N'KTV Spa CN06 Khác CN') AS WrongBranchKTV,
      (SELECT MaNV FROM @K WHERE HoTen=N'KTV Spa CN06 Đã nghỉ') AS RetiredKTV,
      (SELECT MIN(MaCa) FROM dbo.CA_DAY WHERE GioBatDau='09:00' AND GioKetThuc='10:00') AS MaCa,
      (SELECT MIN(MaCa) FROM dbo.CA_DAY WHERE GioBatDau='10:00' AND GioKetThuc='11:00') AS OtherCa,
      (SELECT MIN(MaGoi) FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'VeSpaLe') AS MaGoi;
  `);
  return result.recordset[0];
}
