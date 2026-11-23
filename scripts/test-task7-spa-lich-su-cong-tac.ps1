<# Dot-source sau ca lifecycle: KTV đã nghỉ, mọi lịch tương lai đã xử lý.
Fixture lịch sử chỉ ở CSDL GUID của runner; vé dùng SP Quyên với ngày mua lịch sử.
Không áp trạng thái KTV/chuyên môn hiện tại ngược lên dịch vụ đã hoàn thành.
#>
if($db.Database -notmatch '^FitLife_Task7_Huy_[0-9a-f]{32}$'){throw 'Historical work tests require isolated runner DB.'}
$fixture=Query @"
DECLARE @Ngay DATE=DATEADD(DAY,-2,CONVERT(DATE,DATEADD(HOUR,7,SYSUTCDATETIME()))),@HV INT,@HD INT,@N INT;
SELECT TOP(1) @HV=MaHV FROM dbo.HOI_VIEN WHERE NgayDangKy<DATEADD(DAY,-10,SYSUTCDATETIME()) ORDER BY MaHV;
IF @HV IS NULL THROW 59521,N'Cần hội viên fixture có hồ sơ trước lịch sử.',1;
DECLARE @Goi INT=(SELECT MIN(MaGoi) FROM dbo.GOI_DICH_VU WHERE LoaiGoi=N'VeSpaLe');
DECLARE @DS dbo.DS_GOI_BAN; INSERT @DS VALUES(@Goi,1);
DECLARE @Mua DATETIME2(0)=DATEADD(HOUR,3,CONVERT(DATETIME2(0),DATEADD(DAY,-1,@Ngay)));
EXEC dbo.sp_LapHoaDonGoi @MaHV=@HV,@KenhBan=N'TaiQuay',@PhuongThucTT=N'TienMat',@DanhSachGoi=@DS,
 @MaCN=1,@MaNV=49,@NgayLapUTC=@Mua,@MaHD=@HD OUTPUT,@SoDangKyTao=@N OUTPUT;
INSERT dbo.LICH_HEN_SPA(MaHV,MaHD,MaKTV,MaCN,MaCa,MaChuyenMon,NgayHen,TrangThai)
VALUES(@HV,@HD,$($m.KTV),1,$($m.CA),$($m.CM),@Ngay,N'DaHoanThanh');
DECLARE @Lich INT=CONVERT(INT,SCOPE_IDENTITY());
SELECT @Lich MaLichSpa,@Ngay NgayHen,@HD MaHD,
 (SELECT MaDieuChuyen FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=$($m.KTV) AND MaCN=1
  AND NgayBatDau<=@Ngay AND (NgayKetThuc IS NULL OR NgayKetThuc>=@Ngay)) MaKyCu;
"@
$historical=$fixture.Tables[$fixture.Tables.Count-1].Rows[0]
$oldPeriod=[int]$historical.MaKyCu
$historicalId=[int]$historical.MaLichSpa
function Work-HistorySnapshot {
 (Query "SELECT (SELECT * FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=$($m.KTV) ORDER BY MaDieuChuyen FOR JSON PATH) J;").Tables[0].Rows[0].J
}
function Spa-HistorySnapshot {
 (Query "SELECT (SELECT * FROM dbo.LICH_HEN_SPA WHERE MaLichSpa=$historicalId FOR JSON PATH) J;").Tables[0].Rows[0].J
}
$workBefore=Work-HistorySnapshot
$spaBefore=Spa-HistorySnapshot
Check ($oldPeriod -gt 0 -and (Query "SELECT TrangThai FROM dbo.KY_THUAT_VIEN WHERE MaKTV=$($m.KTV);").Tables[0].Rows[0].TrangThai -eq 'DaNghiViec') 'Completed Spa has old work coverage even though KTV has retired'
Expect "DELETE dbo.LICH_SU_DIEU_CHUYEN WHERE MaDieuChuyen=$oldPeriod;" 56215 'Cannot delete old work period supporting completed Spa'
Check ((Work-HistorySnapshot) -ceq $workBefore -and (Spa-HistorySnapshot) -ceq $spaBefore) 'Rejected historical deletion preserves period and completed appointment'
$beforeService=$historical.NgayHen.AddDays(-1).ToString('yyyyMMdd')
Expect "UPDATE dbo.LICH_SU_DIEU_CHUYEN SET NgayKetThuc='$beforeService' WHERE MaDieuChuyen=$oldPeriod;" 56215 'Cannot shorten old work period before completed service date'
Check ((Work-HistorySnapshot) -ceq $workBefore -and (Spa-HistorySnapshot) -ceq $spaBefore) 'Rejected historical shortening preserves period and completed appointment'
Expect "UPDATE dbo.LICH_SU_DIEU_CHUYEN SET MaCN=3 WHERE MaDieuChuyen=$oldPeriod;" 56215 'Cannot move historical work coverage to a different branch'
Check ((Work-HistorySnapshot) -ceq $workBefore) 'Rejected historical branch change rolls back'
# Đổi nhiều kỳ một lệnh vẫn phải giữ kỳ cũ, không chỉ xét kỳ đang mở.
Expect "DELETE dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=$($m.KTV);" 56215 'Multi-row period deletion also preserves completed Spa'
Check ((Work-HistorySnapshot) -ceq $workBefore) 'Multi-row historical deletion is atomic'
# Sau khi xử lý lịch tương lai: nghỉ/điều chuyển được phép, lịch sử không bị đổi.
$null=Query "UPDATE dbo.KY_THUAT_VIEN SET TrangThai=N'DangLamViec' WHERE MaKTV=$($m.KTV);"
$next=(Query "SELECT CONVERT(VARCHAR(8),DATEADD(DAY,1,MAX(NgayBatDau)),112) D FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaNV=$($m.KTV);").Tables[0].Rows[0].D
$null=Query "EXEC dbo.sp_DieuChuyenNhanSu $($m.KTV),3,'$next',1;"
Check ((Spa-HistorySnapshot) -ceq $spaBefore -and (Query "SELECT COUNT(*) N FROM dbo.LICH_SU_DIEU_CHUYEN WHERE MaDieuChuyen=$oldPeriod AND MaCN=1;").Tables[0].Rows[0].N -eq 1) 'Valid later My transfer preserves completed Spa work history'
$null=Query "UPDATE dbo.KY_THUAT_VIEN SET TrangThai=N'DaNghiViec' WHERE MaKTV=$($m.KTV);"
Check ((Spa-HistorySnapshot) -ceq $spaBefore -and (Query "SELECT TrangThai FROM dbo.KY_THUAT_VIEN WHERE MaKTV=$($m.KTV);").Tables[0].Rows[0].TrangThai -eq 'DaNghiViec') 'Retirement after future handling still allowed with completed Spa history'
# Cùng một file đối soát phải phát hiện lịch sử sai, và cho qua trạng thái nghỉ hợp lệ.
$auditSource=Get-Content (Join-Path $repo 'scripts/task7-doi-soat-spa.sql') -Raw -Encoding UTF8
$auditSource=$auditSource.Replace('DECLARE @CsdlThu SYSNAME=NULL;',"DECLARE @CsdlThu SYSNAME=N'$($db.Database)';")
$audit=Query $auditSource
Check ($audit.Tables[0].Rows[0].SoLichCanXuLy -eq 0) 'Spa audit accepts completed history of retired/transferred KTV'
@{MaLichSpa=$historicalId;MaKyCu=$oldPeriod;NgayHen=$historical.NgayHen.ToString('yyyy-MM-dd');MaKTV=$m.KTV;
 Status='PASS';Scope='Delete/shorten/move old work period refused; future transfer and retirement allowed';
 AppointmentBefore=$spaBefore;AppointmentAfter=(Spa-HistorySnapshot)}|ConvertTo-Json -Depth 4|
 Set-Content (Join-Path $OutputDirectory 'spa-lich-su-cong-tac.json') -Encoding UTF8
