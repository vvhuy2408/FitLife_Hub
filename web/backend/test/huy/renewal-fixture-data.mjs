// Chỉ dùng trong CSDL GUID riêng của registrationFixture.
export async function prepareRenewalFixture({ pool, sql, staffId }) {
  const r = await pool.request().input('Staff', sql.Int, staffId).query(`
    DECLARE @A INT,@B INT;
    EXEC dbo.sp_DangKyHoiVien @HoTen=N'Hội viên gia hạn A',@SDT='0973333301',@CCCD='973333333301',@NgaySinh='20000101',@GioiTinh=N'Nam',@MaCN=1,@MaNV=@Staff,@MaHV=@A OUTPUT;
    EXEC dbo.sp_DangKyHoiVien @HoTen=N'Hội viên gia hạn B',@SDT='0973333302',@CCCD='973333333302',@NgaySinh='20000101',@GioiTinh=N'Nu',@MaCN=1,@MaNV=@Staff,@MaHV=@B OUTPUT;
    SELECT @A AS MaHV,@B AS OtherHV,
      (SELECT MIN(MaGoi) FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'TronGoi') AS TronGoi,
      (SELECT MIN(MaGoi) FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'GoiPT') AS GoiPT;
  `);
  return r.recordset[0];
}
