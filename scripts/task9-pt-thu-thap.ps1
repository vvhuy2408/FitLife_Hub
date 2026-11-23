<# Task 9 — Vỹ: thư viện thu kết quả một lần gọi SP thật.
Dot-source từ runner. Không reset dữ liệu hoặc thay đổi index tại đây.
Số đo chính thức chỉ từ 24/11/2026 theo ngày Việt Nam.
#>
function Invoke-Task9PtCall {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)][System.Data.SqlClient.SqlConnection]$Connection,
        [Parameter(Mandatory=$true)][System.Data.SqlClient.SqlConnection]$ObserverConnection,
        [Parameter(Mandatory=$true)][ValidateSet('KB2','KB6')][string]$Operation,
        [Parameter(Mandatory=$true)][hashtable]$Parameters,
        [string]$OutputPrefix = '',
        [switch]$CollectMetrics,
        [switch]$CollectPlan
    )
    if($Connection.State -ne 'Open' -or $ObserverConnection.State -ne 'Open') {
        throw 'Bộ thu cần hai connection đang mở.'
    }
    if($Connection.Database -cne $ObserverConnection.Database -or $Connection.DataSource -cne $ObserverConnection.DataSource) {
        throw 'Connection gọi SP và observer phải cùng server/CSDL.'
    }
    if([object]::ReferenceEquals($Connection,$ObserverConnection)) { throw 'Dùng connection observer riêng với connection gọi SP.' }
    if($CollectMetrics -and $CollectPlan) { throw 'Thu Actual Plan ở lượt riêng, không gộp với lượt đo thời gian.' }
    if($CollectMetrics -and [DateTimeOffset]::UtcNow.ToOffset([TimeSpan]::FromHours(7)).Date -lt [datetime]'2026-11-24') {
        throw 'Chỉ thu số đo chính thức từ 24/11/2026 theo giờ Việt Nam; trước đó dùng đối soát.'
    }
    if($CollectPlan -and -not $OutputPrefix) { throw 'Thu Actual Plan cần OutputPrefix để lưu từng file .sqlplan.' }

    $procedure = if($Operation -eq 'KB2') { 'dbo.sp_DatLichHenPT' } else { 'dbo.sp_XemLichDayPT' }
    $requiredInts = if($Operation -eq 'KB2') { @('MaHV','MaDK','MaHLV','MaCN','MaCa') } else { @('MaHLV') }
    foreach($name in $requiredInts) {
        $parsed=0
        if(-not $Parameters.ContainsKey($name) -or -not [int]::TryParse([string]$Parameters[$name],[ref]$parsed) -or $parsed -le 0) {
            throw "Thiếu mã INT dương hợp lệ: $name."
        }
    }
    if(-not $Parameters.ContainsKey('NgayTap')) { throw 'Thiếu NgayTap.' }
    $date=[datetime]$Parameters['NgayTap']

    if($OutputPrefix) {
        $OutputPrefix=[IO.Path]::GetFullPath($OutputPrefix)
        $directory=Split-Path -Parent $OutputPrefix
        $null=New-Item -ItemType Directory -Path $directory -Force
    }
    $utf8=[Text.UTF8Encoding]::new($false)
    $messages=[System.Collections.Generic.List[string]]::new()
    $resultSets=[System.Collections.Generic.List[object]]::new()
    $plans=[System.Collections.Generic.List[object]]::new()
    $metrics=$null
    $failure=$null
    $reader=$null
    $outputId=$null
    $statisticsTouched=$false
    $infoScript={
        param($sender,$eventArgs)
        $messages.Add([string]$eventArgs.Message)
    }.GetNewClosure()
    $infoHandler=[System.Data.SqlClient.SqlInfoMessageEventHandler]$infoScript
    $Connection.add_InfoMessage($infoHandler)

    function Invoke-Task9CollectorSetting([string]$text) {
        $setting=$Connection.CreateCommand(); $setting.CommandText=$text; $setting.CommandTimeout=30
        try { $null=$setting.ExecuteNonQuery() } finally { $setting.Dispose() }
    }
    function Get-Task9CollectorStats {
        $query=$ObserverConnection.CreateCommand(); $query.CommandTimeout=30
        $query.CommandText=@'
SELECT CONVERT(varchar(130),plan_handle,1) AS PlanHandle,cached_time AS CachedTime,
 execution_count AS ExecutionCount,total_logical_reads AS LogicalReads,
 total_worker_time AS CPU_us,total_elapsed_time AS Elapsed_us
FROM sys.dm_exec_procedure_stats
WHERE database_id=DB_ID() AND object_id=OBJECT_ID(@ProcedureName);
'@
        $null=$query.Parameters.Add('@ProcedureName',[System.Data.SqlDbType]::NVarChar,256)
        $query.Parameters['@ProcedureName'].Value=$procedure
        $statsReader=$null
        try {
            $statsReader=$query.ExecuteReader()
            while($statsReader.Read()) {
                [pscustomobject]@{
                    PlanHandle=[string]$statsReader['PlanHandle']
                    CachedTime=[datetime]$statsReader['CachedTime']
                    ExecutionCount=[long]$statsReader['ExecutionCount']
                    LogicalReads=[long]$statsReader['LogicalReads']
                    CPU_us=[long]$statsReader['CPU_us']
                    Elapsed_us=[long]$statsReader['Elapsed_us']
                }
            }
        } finally { if($statsReader) { $statsReader.Dispose() }; $query.Dispose() }
    }

    $command=$Connection.CreateCommand()
    $command.CommandType=[System.Data.CommandType]::StoredProcedure
    $command.CommandText=$procedure
    $command.CommandTimeout=180
    foreach($name in $requiredInts) {
        $null=$command.Parameters.Add('@'+$name,[System.Data.SqlDbType]::Int)
        $command.Parameters['@'+$name].Value=[int]$Parameters[$name]
    }
    $null=$command.Parameters.Add('@NgayTap',[System.Data.SqlDbType]::Date)
    $command.Parameters['@NgayTap'].Value=$date.Date
    if($Operation -eq 'KB2') {
        $null=$command.Parameters.Add('@MaLichHen',[System.Data.SqlDbType]::Int)
        $command.Parameters['@MaLichHen'].Direction=[System.Data.ParameterDirection]::Output
    }
    try {
        if($CollectMetrics) {
            $statisticsTouched=$true
            Invoke-Task9CollectorSetting 'SET STATISTICS XML OFF; SET STATISTICS IO ON; SET STATISTICS TIME ON;'
            $before=@(Get-Task9CollectorStats)
            if($before.Count -ne 1) { throw 'Cần đúng một cached plan của SP sau warmup; không nhận số đo khi plan mơ hồ hoặc chưa có.' }
        } elseif($CollectPlan) {
            $statisticsTouched=$true
            Invoke-Task9CollectorSetting 'SET STATISTICS IO OFF; SET STATISTICS TIME OFF; SET STATISTICS XML ON;'
        }
        # Chỉ RPC nghiệp vụ nằm trong Stopwatch. Chuẩn bị/observer/reset nằm ngoài.
        $watch=[Diagnostics.Stopwatch]::StartNew()
        try {
            $reader=$command.ExecuteReader()
            do {
                if($reader.FieldCount -le 0) { continue }
                $isPlanSet=$reader.FieldCount -eq 1 -and ($reader.GetName(0) -match 'Showplan' -or $reader.GetDataTypeName(0) -eq 'xml')
                $rows=[System.Collections.Generic.List[object]]::new()
                while($reader.Read()) {
                    if($isPlanSet) {
                        $value=$reader.GetValue(0)
                        $xmlText=if($value -is [System.Data.SqlTypes.SqlXml]) { $value.Value } else { [string]$value }
                        $xml=[System.Xml.XmlDocument]::new(); $xml.PreserveWhitespace=$true; $xml.LoadXml($xmlText)
                        if($xml.DocumentElement.LocalName -ne 'ShowPlanXML') { throw 'Result set XML không phải ShowPlanXML.' }
                        if(-not $CollectPlan) { throw 'Có plan ngoài lượt thu plan riêng; kiểm tra SET STATISTICS XML của connection.' }
                        $actual=$null -ne $xml.SelectSingleNode("//*[local-name()='RunTimeCountersPerThread']")
                        $planPath='{0}_plan{1:00}.sqlplan' -f $OutputPrefix,($plans.Count+1)
                        [IO.File]::WriteAllText($planPath,$xmlText,$utf8)
                        $plans.Add([pscustomobject]@{Path=$planPath;SHA256=(Get-FileHash -LiteralPath $planPath -Algorithm SHA256).Hash;HasActualCounters=$actual})
                    } else {
                        $row=[ordered]@{}
                        for($i=0;$i -lt $reader.FieldCount;$i++) {
                            $value=$reader.GetValue($i)
                            if($value -is [DBNull]) { $value=$null }
                            elseif($value -is [datetime]) { $value=$value.ToString("yyyy-MM-dd'T'HH:mm:ss.fffffff",[Globalization.CultureInfo]::InvariantCulture) }
                            $row[$reader.GetName($i)]=$value
                        }
                        $rows.Add([pscustomobject]$row)
                    }
                }
                if(-not $isPlanSet) { $resultSets.Add([object[]]$rows.ToArray()) }
            } while($reader.NextResult())
        } finally {
            if($reader) { $reader.Dispose(); $reader=$null }
            $watch.Stop()
            # OUTPUT chỉ sẵn sàng sau khi reader đóng, kể cả lỗi ở bước thu phía sau.
            if($Operation -eq 'KB2' -and $command.Parameters['@MaLichHen'].Value -isnot [DBNull] -and $null -ne $command.Parameters['@MaLichHen'].Value) {
                $outputId=[int]$command.Parameters['@MaLichHen'].Value
            }
        }
        if($CollectMetrics) {
            $after=@(Get-Task9CollectorStats)
            if($after.Count -ne 1 -or $before[0].PlanHandle -cne $after[0].PlanHandle -or $before[0].CachedTime.Ticks -ne $after[0].CachedTime.Ticks) {
                throw 'Cached plan thay đổi trong lượt đo; giữ raw Messages và chạy lại lượt với warmup mới.'
            }
            $deltaCount=$after[0].ExecutionCount-$before[0].ExecutionCount
            if($deltaCount -ne 1) { throw "Delta execution_count phải bằng 1, thực tế $deltaCount; không nhận số đo có lần gọi khác xen vào." }
            $logicalReads=$after[0].LogicalReads-$before[0].LogicalReads
            $cpu=$after[0].CPU_us-$before[0].CPU_us
            $elapsed=$after[0].Elapsed_us-$before[0].Elapsed_us
            if($logicalReads -lt 0 -or $cpu -lt 0 -or $elapsed -lt 0) { throw 'Bộ đếm DMV giảm trong lượt đo; không nhận số đo.' }
            $metrics=[pscustomobject]@{
                Source='sys.dm_exec_procedure_stats: delta của một lần hoàn tất SP, không cộng Messages câu con'
                LogicalReads=[long]$logicalReads; CPU_us=[long]$cpu; Elapsed_us=[long]$elapsed
                CPU_ms=([decimal]$cpu/1000); Elapsed_ms=([decimal]$elapsed/1000)
                ClientElapsed_ms=[decimal]$watch.Elapsed.TotalMilliseconds
                ExecutionCountDelta=[long]$deltaCount; PlanHandle=$after[0].PlanHandle
                CachedTime=$after[0].CachedTime.ToString('o',[Globalization.CultureInfo]::InvariantCulture)
            }
        }
        if($CollectPlan -and ($plans.Count -eq 0 -or @($plans | Where-Object {$_.HasActualCounters}).Count -eq 0)) {
            throw 'Không thu được Actual Execution Plan có RunTimeCountersPerThread.'
        }
    } catch { $failure=$_ }
    finally {
        if($reader) { $reader.Dispose() }
        if($statisticsTouched -and $Connection.State -eq 'Open') {
            try { Invoke-Task9CollectorSetting 'SET STATISTICS XML OFF; SET STATISTICS IO OFF; SET STATISTICS TIME OFF;' }
            catch { if(-not $failure) { $failure=$_ } }
        }
        $Connection.remove_InfoMessage($infoHandler)
        $command.Dispose()
        if($OutputPrefix) {
            try {
                [IO.File]::WriteAllLines($OutputPrefix+'_messages.txt',$messages.ToArray(),$utf8)
                [IO.File]::WriteAllText($OutputPrefix+'_results.json',(ConvertTo-Json -InputObject ([object[]]$resultSets.ToArray()) -Depth 20),$utf8)
            } catch { if(-not $failure) { $failure=$_ } }
        }
    }
    if($failure) {
        # Runner có thể reset đúng lịch vừa tạo nếu bước thu/ghi bằng chứng thất bại.
        if($null -ne $outputId) { $failure.Exception.Data['Task9MaLichHen']=$outputId }
        throw $failure
    }
    return [pscustomobject]@{
        Results=[object[]]$resultSets.ToArray(); MaLichHen=$outputId
        Messages=[string[]]$messages.ToArray(); Metrics=$metrics; Plans=[object[]]$plans.ToArray()
    }
}
