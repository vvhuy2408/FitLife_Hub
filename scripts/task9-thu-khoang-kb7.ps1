# Rollback-only query fixture, not shared PT seed or a PT business-procedure test.
. (Join-Path $PSScriptRoot 'task9-kiem-tra-kb7.ps1')
try {
 $null=Query @'
DROP TABLE IF EXISTS #Mau;
BEGIN TRANSACTION;
DECLARE @HV INT=(SELECT TOP(1) d.MaHV FROM task9_huy.DangKy m JOIN dbo.DANG_KY_GOI d ON d.MaDK=m.MaDK WHERE d.SoBuoiTong IS NOT NULL ORDER BY d.MaHV),
 @DK INT,@HLV INT=18,@Ca INT,@Lich INT,@Buoi INT,@I INT=1;
SELECT @DK=MIN(MaDK) FROM dbo.DANG_KY_GOI WHERE MaHV=@HV AND SoBuoiTong IS NOT NULL;
IF NOT EXISTS(SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV=@HLV) INSERT dbo.HUAN_LUYEN_VIEN(MaHLV) VALUES(@HLV);
INSERT dbo.CA_DAY(TenCa,GioBatDau,GioKetThuc) VALUES(N'T9 rollback history fixture','06:00','07:00');
SET @Ca=CONVERT(INT,SCOPE_IDENTITY());
DECLARE @Dates TABLE(N INT PRIMARY KEY,D DATE);
INSERT @Dates VALUES(1,'20260930'),(2,'20261024'),(3,'20261025'),(4,'20261031'),(5,'20261101');
WHILE @I<=5
BEGIN
 INSERT dbo.LICH_HEN_PT(MaHV,MaHLV,MaDK,MaCa,MaCN,NgayTap,TrangThai)
 SELECT @HV,@HLV,@DK,@Ca,1,D,N'HoanThanh' FROM @Dates WHERE N=@I;
 SET @Lich=CONVERT(INT,SCOPE_IDENTITY());
 INSERT dbo.CHI_TIET_BUOI_TAP(MaLichHen) VALUES(@Lich);
 SET @Buoi=CONVERT(INT,SCOPE_IDENTITY());
 INSERT dbo.CHI_SO_THE_HINH(MaHV,MaHLV,MaBuoiTap,NgayDo,ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM,BMI)
 SELECT @HV,@HLV,@Buoi,D,170,65,20,30,22.49 FROM @Dates WHERE N=@I;
 IF @I=2 INSERT dbo.DANH_GIA_PT(MaBuoiTap,SoSao) VALUES(@Buoi,5);
 IF @I=3 INSERT dbo.CHI_SO_THE_HINH(MaHV,MaHLV,MaBuoiTap,NgayDo,ChieuCao,CanNang,TyLeMo_PBF,KhoiLuongCo_SMM,BMI)
 VALUES(@HV,@HLV,@Buoi,'20261026',170,65,20,30,22.49);
 SET @I+=1;
END;
UPDATE dbo.DANG_KY_GOI SET SoBuoiConLai=SoBuoiTong-5 WHERE MaDK=@DK;
SELECT 'FIXTURE' VaiTro,@HV MaHV,COUNT_BIG(*) SoLuot INTO #Mau FROM dbo.LICH_SU_CHECKIN WHERE MaHV=@HV;
'@
 $manifestSource=Get-Content (Join-Path $repo 'data-gen/task9-doi-soat.sql') -Raw -Encoding UTF8
 $start=$manifestSource.IndexOf('-- Manifest riêng')
 $end=$manifestSource.IndexOf("SELECT N'PT_INBODY_DANHGIA'",$start)
 if($start -lt 0 -or $end -lt 0){throw 'KB7 manifest source not found.'}
 $manifest=Query ("DECLARE @Tu DATE='20261001',@Den DATE='20261101';`n"+$manifestSource.Substring($start,$end-$start))
 $sample=$manifest.Tables[0].Rows[0]
 Check ($sample.SoBuoiPTNgan -eq 2 -and $sample.SoBuoiPTDai -eq 3) 'Independent PT fixture: short=2 long=3, excludes outside windows'
 Check ($sample.SoInBodyNgan -eq 3 -and $sample.SoInBodyDai -eq 4) 'Independent InBody fixture: short=3 long=4, keeps multiple measurements'
 Check ($sample.SoDanhGiaNgan -eq 0 -and $sample.SoDanhGiaDai -eq 1) 'Rating counts use training day window'
 $result=Test-Kb7Windows $manifest.Tables[0]
 $rows=@(foreach($r in $result.Tables[0].Rows){[pscustomobject]@{VaiTro=$r.VaiTro;MaHV=$r.MaHV;Khoang=$r.Khoang;Nhanh=$r.Nhanh;TuNgayVN=$r.TuNgayVN;DenNgayLoaiTru=$r.DenNgayLoaiTru;SoDongManifest=$r.SoDongManifest;SoDongThucTe=$r.SoDongThucTe}})
 ConvertTo-Json -InputObject $rows | Set-Content (Join-Path $OutputDirectory 'kb7-fixture-theo-khoang.json') -Encoding UTF8
} finally {
 $null=Query 'IF @@TRANCOUNT>0 ROLLBACK;'
}
Check ((Query 'SELECT COUNT(*) N FROM dbo.CHI_TIET_BUOI_TAP;').Tables[0].Rows[0].N -eq $beforeSessions) 'PT query fixture rolled back all synthetic sessions'
