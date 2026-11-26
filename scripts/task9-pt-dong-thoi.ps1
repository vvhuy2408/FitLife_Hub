<# Task 9 — Vỹ: thư viện thử hai phiên, chỉ dùng trong CSDL GUID riêng.
Dot-source từ runner. Khoảng thời gian có blocker là chứng cứ chờ khóa có
kiểm soát, không dùng làm độ trễ tự nhiên hoặc trung vị hiệu năng KB2.
#>
function Invoke-Task9PtRace {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)][string]$ConnectionString,
        [Parameter(Mandatory=$true)][System.Data.SqlClient.SqlConnection]$ObserverConnection,
        [Parameter(Mandatory=$true)][object[]]$Cases,
        [Parameter(Mandatory=$true)][ValidateSet('TRANH_CA','TRANH_BUOI_CUOI')][string]$Loai,
        [Parameter(Mandatory=$true)][ValidateSet('A','B')][string]$Variant,
        [Parameter(Mandatory=$true)][string]$OutputPath
    )
    $ErrorActionPreference='Stop'
    function RaceSql([string]$body,[System.Data.SqlClient.SqlConnection]$connection=$ObserverConnection) {
        $cmd=$connection.CreateCommand(); $cmd.CommandText=$body; $cmd.CommandTimeout=25
        try { $null=$cmd.ExecuteNonQuery() } finally { $cmd.Dispose() }
    }
    function RaceRows([string]$body,[System.Data.SqlClient.SqlConnection]$connection=$ObserverConnection) {
        $cmd=$connection.CreateCommand(); $cmd.CommandText=$body; $cmd.CommandTimeout=25
        $adapter=[System.Data.SqlClient.SqlDataAdapter]::new($cmd); $table=[System.Data.DataTable]::new()
        try {
            $null=$adapter.Fill($table)
            foreach($row in $table.Rows) {
                $record=[ordered]@{}
                foreach($column in $table.Columns) {
                    $value=$row[$column.ColumnName]
                    if($value -is [DBNull]) { $value=$null }
                    elseif($value -is [datetime]) { $value=$value.ToString('yyyy-MM-ddTHH:mm:ss.fffffff',[Globalization.CultureInfo]::InvariantCulture) }
                    $record[$column.ColumnName]=$value
                }
                [pscustomobject]$record
            }
        } finally { $adapter.Dispose(); $cmd.Dispose(); $table.Dispose() }
    }
    function RaceJson($value) { return ConvertTo-Json -InputObject $value -Depth 20 -Compress }
    $settings='SET NOCOUNT ON; SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'
    if($ObserverConnection.State -ne 'Open') { throw 'ObserverConnection cần đang mở.' }
    $database=[string](@(RaceRows 'SELECT DB_NAME() AS Ten;')[0].Ten)
    $builder=[System.Data.SqlClient.SqlConnectionStringBuilder]::new($ConnectionString)
    if($database -cnotmatch '^FitLife_Task9_PT_Test_[a-f0-9]{32}$' -or $builder.InitialCatalog -cne $database) {
        throw 'Chỉ thử đồng thời trong CSDL GUID FitLife_Task9_PT_Test_ do bộ sinh tạo.'
    }
    if($Cases.Count -ne 2) { throw 'Mỗi thử nghiệm cần đúng hai yêu cầu.' }
    $inputs=@()
    foreach($item in $Cases) {
        $inputCase=[ordered]@{}
        foreach($name in @('MaHV','MaDK','MaHLV','MaCN','MaCa')) {
            $number=0
            if(-not [int]::TryParse([string]$item.$name,[ref]$number) -or $number -le 0) { throw "Mã không hợp lệ: $name." }
            $inputCase[$name]=$number
        }
        $inputCase['NgayTap']=([datetime]$item.NgayTap).ToString('yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture)
        $inputs += [pscustomobject]$inputCase
    }
    $a=$inputs[0]; $b=$inputs[1]
    if($a.MaCN -ne $b.MaCN -or $a.MaHLV -ne $b.MaHLV -or $a.NgayTap -cne $b.NgayTap) {
        throw 'Hai yêu cầu cần cùng PT, chi nhánh và ngày tập.'
    }
    if($Loai -eq 'TRANH_CA' -and ($a.MaHV -eq $b.MaHV -or $a.MaDK -eq $b.MaDK -or $a.MaCa -ne $b.MaCa)) {
        throw 'Tranh ca cần hai hội viên/đăng ký khác nhau và cùng ca.'
    }
    if($Loai -eq 'TRANH_BUOI_CUOI' -and ($a.MaHV -ne $b.MaHV -or $a.MaDK -ne $b.MaDK -or $a.MaCa -eq $b.MaCa)) {
        throw 'Tranh buổi cuối cần cùng hội viên/đăng ký và hai ca khác nhau.'
    }
    $dkList=(@($inputs.MaDK | Sort-Object -Unique) -join ',')
    function RaceSnapshot {
        [pscustomobject][ordered]@{
            DangKy=@(RaceRows @"
SELECT d.MaDK,d.MaHV,d.MaCN,d.SoBuoiTong,d.SoBuoiConLai,d.TrangThai,
 (SELECT COUNT_BIG(*) FROM dbo.LICH_HEN_PT l WHERE l.MaDK=d.MaDK AND l.TrangThai=N'HoanThanh') SoHoanThanh,
 (SELECT COUNT_BIG(*) FROM dbo.LICH_HEN_PT l WHERE l.MaDK=d.MaDK AND l.TrangThai=N'DaDat') SoDaDat
FROM dbo.DANG_KY_GOI d WHERE d.MaDK IN ($dkList) ORDER BY d.MaDK;
"@)
            Lich=@(RaceRows "SELECT * FROM dbo.LICH_HEN_PT WHERE MaDK IN ($dkList) ORDER BY MaLichHen;")
            Tong=@(RaceRows @'
SELECT (SELECT COUNT_BIG(*) FROM dbo.LICH_HEN_PT) SoLich,
 (SELECT COUNT_BIG(*) FROM dbo.CHI_TIET_BUOI_TAP) SoChiTiet,
 (SELECT COUNT_BIG(*) FROM dbo.HOA_HONG_BUOI_TAP) SoHoaHong,
 (SELECT COUNT_BIG(*) FROM dbo.CHI_SO_THE_HINH) SoInBody;
'@)[0]
        }
    }
    function RaceProtectedIndexes {
        @(RaceRows @'
SELECT i.name,i.is_unique,i.is_disabled,i.has_filter,i.filter_definition,
 (SELECT c.name,ic.key_ordinal,ic.is_included_column,ic.is_descending_key
  FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
  WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id
  ORDER BY ic.key_ordinal,ic.index_column_id FOR JSON PATH) Cot
FROM sys.indexes i WHERE i.object_id=OBJECT_ID(N'dbo.LICH_HEN_PT')
 AND i.name IN(N'UQ_LICH_HEN_PT_HLV_NgayTap_MaCa',N'UQ_LICH_HEN_PT_HV_NgayTap_MaCa') ORDER BY i.name;
'@)
    }
    $before=RaceSnapshot
    $protectedBefore=@(RaceProtectedIndexes)
    if($protectedBefore.Count -ne 2 -or @($protectedBefore|Where-Object {-not $_.is_unique -or $_.is_disabled -or -not $_.has_filter -or $_.filter_definition -notmatch 'DaHuy'}).Count) {
        throw 'Thiếu unique filtered index đang bật để bảo vệ PT/hội viên.'
    }
    if($before.DangKy.Count -ne @($inputs.MaDK|Sort-Object -Unique).Count) { throw 'Thiếu đăng ký của ca thử.' }
    foreach($registration in $before.DangKy) {
        if($registration.TrangThai -ne 'DangHoatDong' -or $registration.SoDaDat -ne 0 -or $registration.SoBuoiConLai -le 0 -or
            $registration.SoHoanThanh -ne ($registration.SoBuoiTong-$registration.SoBuoiConLai)) {
            throw 'Nguồn thử phải hoạt động, chưa giữ chỗ và số buổi khớp lịch sử hoàn thành.'
        }
        if($Loai -eq 'TRANH_BUOI_CUOI' -and $registration.SoBuoiConLai -ne 1) { throw 'Ca tranh buổi cuối phải còn đúng một buổi.' }
    }
    $outputFullPath=[IO.Path]::GetFullPath($OutputPath)
    $null=New-Item -ItemType Directory -Path (Split-Path -Parent $outputFullPath) -Force
    $report=[ordered]@{
        Loai=$Loai; BienThe=$Variant; CSDL=$database; ControlledBarrier=$true
        GhiChu='Hai phiên chờ blocker kiểm thử trước khi được giải phóng; thời gian này không phải benchmark độ trễ tự nhiên và không đưa vào trung vị tuần tự.'
        BatDauUTC=[datetime]::UtcNow.ToString('o'); DauVao=$inputs; Truoc=$before
        UniqueFilteredTruoc=$protectedBefore; BlockerSessionId=$null; SessionIds=@(); QuanSatDMV=@(); PhanHoi=@()
        Sau=$null; SauReset=$null; UniqueFilteredSau=@(); IsCorrect=$false; DaKhoiPhuc=$false
    }
    $blocker=$null; $connections=@(); $commands=@(); $pending=@(); $observations=@(); $responses=@()
    $createdIds=[System.Collections.Generic.HashSet[int]]::new()
    $failure=$null; $cleanupFailure=$null; $blockerId=0; $sessionIds=@(); $barrierConfirmed=$false
    try {
        $blocker=[System.Data.SqlClient.SqlConnection]::new($ConnectionString); $blocker.Open()
        RaceSql $settings $blocker
        $blockerId=[int](@(RaceRows 'SELECT @@SPID Id;' $blocker)[0].Id)
        $report['BlockerSessionId']=$blockerId
        RaceSql "BEGIN TRANSACTION; SELECT MaDK FROM dbo.DANG_KY_GOI WITH(UPDLOCK,HOLDLOCK) WHERE MaDK IN ($dkList);" $blocker
        foreach($inputCase in $inputs) {
            $connection=[System.Data.SqlClient.SqlConnection]::new($ConnectionString); $connection.Open(); $connections += $connection
            RaceSql $settings $connection
            $sessionIds += [int](@(RaceRows 'SELECT @@SPID Id;' $connection)[0].Id)
            $cmd=$connection.CreateCommand(); $cmd.CommandTimeout=20
            $cmd.CommandText=@'
DECLARE @Started datetime2(7)=SYSUTCDATETIME(),@Id int=NULL;
BEGIN TRY
 EXEC dbo.sp_DatLichHenPT @MaHV=@hv,@MaDK=@dk,@MaHLV=@pt,@MaCN=@cn,@NgayTap=@ngay,@MaCa=@ca,@MaLichHen=@Id OUTPUT;
 SELECT CONVERT(bit,1) RaceSummary,@@SPID SessionId,@Id MaLichHen,0 MaLoi,CONVERT(nvarchar(4000),NULL) ThongBao,
  @Started BatDauUTC,SYSUTCDATETIME() KetThucUTC,@@TRANCOUNT TranCount;
END TRY
BEGIN CATCH
 SELECT CONVERT(bit,1) RaceSummary,@@SPID SessionId,@Id MaLichHen,ERROR_NUMBER() MaLoi,ERROR_MESSAGE() ThongBao,
  @Started BatDauUTC,SYSUTCDATETIME() KetThucUTC,@@TRANCOUNT TranCount;
END CATCH;
'@
            foreach($pair in @(@('hv',$inputCase.MaHV),@('dk',$inputCase.MaDK),@('pt',$inputCase.MaHLV),@('cn',$inputCase.MaCN),@('ca',$inputCase.MaCa))) {
                $null=$cmd.Parameters.Add('@'+$pair[0],[System.Data.SqlDbType]::Int); $cmd.Parameters['@'+$pair[0]].Value=$pair[1]
            }
            $null=$cmd.Parameters.Add('@ngay',[System.Data.SqlDbType]::Date)
            $cmd.Parameters['@ngay'].Value=[datetime]::ParseExact($inputCase.NgayTap,'yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture)
            $commands += $cmd; $pending += $cmd.ExecuteReaderAsync()
        }
        $report['SessionIds']=$sessionIds
        $sidList=$sessionIds -join ','; $deadline=[datetime]::UtcNow.AddSeconds(3)
        do {
            Start-Sleep -Milliseconds 100
            $current=@(RaceRows "SELECT session_id,blocking_session_id,status,wait_type,wait_resource FROM sys.dm_exec_requests WHERE session_id IN ($sidList) ORDER BY session_id;")
            $byId=@{}; foreach($row in $current) { $byId[[int]$row.session_id]=$row }
            $waiting=0
            foreach($sessionId in $sessionIds) {
                $chain=[System.Collections.Generic.List[int]]::new(); $seen=[System.Collections.Generic.HashSet[int]]::new()
                $id=[int]$sessionId; $reaches=$false
                for($hop=0;$hop -le $sessionIds.Count;$hop++) {
                    $chain.Add($id)
                    if($id -eq $blockerId) { $reaches=$true; break }
                    if(-not $seen.Add($id) -or -not $byId.ContainsKey($id) -or $byId[$id].wait_type -notlike 'LCK_M*') { break }
                    $id=[int]$byId[$id].blocking_session_id
                }
                if($reaches) { $waiting++ }
                $row=$byId[[int]$sessionId]
                $observations += [pscustomobject][ordered]@{
                    ThoiDiemUTC=[datetime]::UtcNow.ToString('o'); SessionId=$sessionId; WaitChain=@($chain.ToArray()); DenBlocker=$reaches
                    BlockingSessionId=if($row){$row.blocking_session_id}else{$null}
                    Status=if($row){$row.status}else{$null}; WaitType=if($row){$row.wait_type}else{$null}; WaitResource=if($row){$row.wait_resource}else{$null}
                }
            }
            if($waiting -eq 2) { $barrierConfirmed=$true; break }
        } while([datetime]::UtcNow -lt $deadline)
        if(-not $barrierConfirmed) { throw 'Không quan sát được cả hai phiên chờ khóa qua blocker kiểm thử.' }
    } catch { $failure=$_ }
    finally {
        # Luôn giải phóng chốt và đọc hết phản hồi để biết chính xác mã vừa tạo.
        if($blocker -and $blocker.State -eq 'Open') {
            try { RaceSql 'IF @@TRANCOUNT>0 COMMIT TRANSACTION;' $blocker }
            catch { if(-not $failure){$failure=$_} }
        }
        for($index=0;$index -lt $pending.Count;$index++) {
            $reader=$null; $summary=$null
            try {
                $reader=$pending[$index].GetAwaiter().GetResult()
                do {
                    $names=@(); for($column=0;$column -lt $reader.FieldCount;$column++){ $names += $reader.GetName($column) }
                    while($reader.Read()) {
                        if($names -contains 'MaLichHen' -and $reader['MaLichHen'] -isnot [DBNull] -and [int]$reader['MaLichHen'] -gt 0) { $null=$createdIds.Add([int]$reader['MaLichHen']) }
                        if($names -contains 'RaceSummary') {
                            $summary=[pscustomobject][ordered]@{
                                SessionId=[int]$reader['SessionId']; MaLichHen=if($reader['MaLichHen'] -is [DBNull]){$null}else{[int]$reader['MaLichHen']}
                                MaLoi=[int]$reader['MaLoi']; ThongBao=if($reader['ThongBao'] -is [DBNull]){$null}else{[string]$reader['ThongBao']}
                                BatDauUTC=([datetime]$reader['BatDauUTC']).ToString('o'); KetThucUTC=([datetime]$reader['KetThucUTC']).ToString('o')
                                TranCount=[int]$reader['TranCount']
                            }
                        }
                    }
                } while($reader.NextResult())
                if(-not $summary) { throw 'Phiên thử không trả phản hồi tổng hợp.' }
                $responses += $summary
            } catch { if(-not $failure){$failure=$_} }
            finally { if($reader){$reader.Dispose()} }
        }
        foreach($command in $commands) { $command.Dispose() }
        foreach($connection in $connections) { $connection.Dispose() }
        if($blocker) { $blocker.Dispose() }
    }
    try {
        $report['QuanSatDMV']=$observations; $report['PhanHoi']=$responses; $report['BarrierDaXacNhan']=$barrierConfirmed
        $after=RaceSnapshot; $report['Sau']=$after
        if(-not $failure) {
            $wins=@($responses|Where-Object {$_.MaLoi -eq 0}); $losses=@($responses|Where-Object {$_.MaLoi -ne 0})
            $expected=if($Loai -eq 'TRANH_CA'){@(56011,56013)}else{@(56007)}
            if($responses.Count -ne 2 -or $wins.Count -ne 1 -or $losses.Count -ne 1 -or $expected -notcontains $losses[0].MaLoi -or
                @($responses|Where-Object {$_.TranCount -ne 0}).Count -or $createdIds.Count -ne 1) { throw 'Kết quả không phải một thành công/một từ chối đúng lý do, giao dịch đóng.' }
            $winningId=[int]$wins[0].MaLichHen
            $winningCase=$inputs[[array]::IndexOf([int[]]$sessionIds,[int]$wins[0].SessionId)]
            $winningRows=@($after.Lich|Where-Object {$_.MaLichHen -eq $winningId})
            if($winningRows.Count -ne 1) { throw 'Không tìm thấy đúng một lịch của yêu cầu thắng.' }
            $winningRow=$winningRows[0]
            foreach($name in @('MaHV','MaDK','MaHLV','MaCN','MaCa')) { if($winningRow.$name -ne $winningCase.$name){throw "Lịch vừa tạo sai $name."} }
            if($winningRow.TrangThai -ne 'DaDat' -or $winningRow.NgayTap.Substring(0,10) -cne $winningCase.NgayTap -or $winningRow.ThoiDiemHuy) { throw 'Lịch vừa tạo sai ngày/trạng thái/mốc hủy.' }
            if((RaceJson @($after.Lich|Where-Object {$_.MaLichHen -ne $winningId})) -cne (RaceJson $before.Lich)) { throw 'Lịch có trước đã thay đổi.' }
            foreach($registration in $before.DangKy) {
                $actual=@($after.DangKy|Where-Object {$_.MaDK -eq $registration.MaDK})[0]
                foreach($name in @('MaDK','MaHV','MaCN','SoBuoiTong','SoBuoiConLai','TrangThai','SoHoanThanh')) { if($actual.$name -ne $registration.$name){throw "Đăng ký thay đổi $name khi chỉ đặt lịch."} }
                $expectedHeld=if($registration.MaDK -eq $winningCase.MaDK){1}else{0}
                if($actual.SoDaDat -ne $expectedHeld) { throw 'Số lịch giữ chỗ sau tranh chấp không đúng.' }
            }
            foreach($name in @('SoChiTiet','SoHoaHong','SoInBody')) { if($after.Tong.$name -ne $before.Tong.$name){throw "Đặt lịch làm đổi $name."} }
            if($after.Tong.SoLich -ne $before.Tong.SoLich+1) { throw 'Tổng lịch sau tranh chấp không tăng đúng một.' }
        }
    } catch { if(-not $failure){$failure=$_} }
    finally {
        try {
            # Chỉ nhận mã lấy từ OUTPUT/resultset của hai phiên, không truy MAX.
            foreach($id in $createdIds) {
                $created=@(RaceRows "SELECT * FROM dbo.LICH_HEN_PT WHERE MaLichHen=$id;")
                if($created.Count -ne 1 -or $created[0].TrangThai -ne 'DaDat' -or @($before.Lich|Where-Object {$_.MaLichHen -eq $id}).Count) { throw 'Không xác nhận được quyền sở hữu lịch để reset.' }
                $matches=@($inputs|Where-Object {$_.MaDK -eq $created[0].MaDK -and $_.MaHV -eq $created[0].MaHV -and $_.MaHLV -eq $created[0].MaHLV -and $_.MaCN -eq $created[0].MaCN -and $_.MaCa -eq $created[0].MaCa -and $_.NgayTap -ceq $created[0].NgayTap.Substring(0,10)})
                if($matches.Count -eq 0) { throw 'Lịch OUTPUT không thuộc đầu vào thử; dừng reset.' }
                RaceSql @"
IF DB_NAME()<>N'$database' THROW 60230,N'CSDL reset đã đổi.',1;
IF EXISTS(SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP WHERE MaLichHen=$id) THROW 60231,N'Lịch thử đã có chi tiết; dừng reset.',1;
DELETE dbo.LICH_HEN_PT WHERE MaLichHen=$id AND MaDK=$($created[0].MaDK) AND MaHV=$($created[0].MaHV)
 AND MaHLV=$($created[0].MaHLV) AND MaCN=$($created[0].MaCN) AND MaCa=$($created[0].MaCa)
 AND NgayTap=CONVERT(date,'$($matches[0].NgayTap)',23) AND TrangThai=N'DaDat';
IF @@ROWCOUNT<>1 THROW 60232,N'Không xóa đúng một lịch do lượt thử tạo.',1;
"@
            }
            $reset=RaceSnapshot; $report['SauReset']=$reset
            $protectedAfter=@(RaceProtectedIndexes); $report['UniqueFilteredSau']=$protectedAfter
            if((RaceJson $reset) -cne (RaceJson $before)) { throw 'Reset chưa khôi phục đầy đủ trạng thái trước thử.' }
            if((RaceJson $protectedAfter) -cne (RaceJson $protectedBefore)) { throw 'Unique filtered index đã thay đổi trong thử nghiệm.' }
            $report['DaKhoiPhuc']=$true
        } catch { $cleanupFailure=$_ }
        $report['IsCorrect']=(-not $failure -and -not $cleanupFailure)
        if($failure) { $report['Loi']=$failure.Exception.Message }
        if($cleanupFailure) { $report['LoiKhoiPhuc']=$cleanupFailure.Exception.Message }
        $report['KetThucUTC']=[datetime]::UtcNow.ToString('o')
        [IO.File]::WriteAllText($outputFullPath,($report|ConvertTo-Json -Depth 24),[Text.UTF8Encoding]::new($false))
    }
    if($cleanupFailure) { throw "Không khôi phục được ca $Loai/$Variant`: $($cleanupFailure.Exception.Message). Xem $outputFullPath" }
    if($failure) { throw "Ca $Loai/$Variant chưa đạt: $($failure.Exception.Message). Xem $outputFullPath" }
    return [pscustomobject]$report
}
