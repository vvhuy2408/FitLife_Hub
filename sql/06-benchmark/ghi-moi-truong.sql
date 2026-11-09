-- Task 3: chay RIENG truoc phep do, luu Results vao <KB>_<dataset>_<A/B>_environment.txt.
-- So dong sys.partitions la thong ke metadata; doi soat COUNT_BIG rieng khi can so chinh xac.
SET NOCOUNT ON;
SELECT SYSUTCDATETIME() AS ThoiDiemUTC, @@SERVERNAME AS MayChu, DB_NAME() AS CSDL,
       SERVERPROPERTY('ProductVersion') AS EngineVersion,
       SERVERPROPERTY('Edition') AS Edition,
       SERVERPROPERTY('ProductLevel') AS ProductLevel,
       @@VERSION AS VersionDayDu;
SELECT name, compatibility_level, collation_name,
       is_auto_create_stats_on, is_auto_update_stats_on,
       is_auto_update_stats_async_on, is_read_committed_snapshot_on,
       snapshot_isolation_state_desc
FROM sys.databases WHERE database_id = DB_ID();
SELECT name, value, value_for_secondary FROM sys.database_scoped_configurations
WHERE name IN (N'MAXDOP', N'LEGACY_CARDINALITY_ESTIMATION', N'PARAMETER_SNIFFING',
               N'QUERY_OPTIMIZER_HOTFIXES');
SELECT name, value_in_use FROM sys.configurations
WHERE name IN (N'max degree of parallelism', N'cost threshold for parallelism',
               N'max server memory (MB)');
DBCC USEROPTIONS WITH NO_INFOMSGS;
SELECT s.name AS SchemaName, t.name AS TableName, SUM(p.rows) AS SoDongMetadata
FROM sys.tables t JOIN sys.schemas s ON s.schema_id=t.schema_id
JOIN sys.partitions p ON p.object_id=t.object_id AND p.index_id IN (0,1)
WHERE t.is_ms_shipped=0
GROUP BY s.name,t.name ORDER BY s.name,t.name;
SELECT OBJECT_SCHEMA_NAME(i.object_id) AS SchemaName, OBJECT_NAME(i.object_id) AS TableName,
       i.name AS IndexName, i.type_desc, i.is_unique, i.is_primary_key,
       i.is_unique_constraint, i.is_disabled, i.filter_definition,
       ds.name AS DataSpace
FROM sys.indexes i JOIN sys.tables t ON t.object_id=i.object_id
LEFT JOIN sys.data_spaces ds ON ds.data_space_id=i.data_space_id
WHERE t.is_ms_shipped=0 AND i.index_id>0 ORDER BY TableName,i.index_id;
SELECT OBJECT_NAME(s.object_id) AS TableName,s.name AS StatisticsName,
       STATS_DATE(s.object_id,s.stats_id) AS LanCapNhatThongKe,
       s.auto_created,s.user_created,s.no_recompute
FROM sys.stats s JOIN sys.tables t ON t.object_id=s.object_id
WHERE t.is_ms_shipped=0 ORDER BY TableName,s.name;
-- Tu ghi them CPU/RAM/o dia, phien ban du lieu/seed, hash script, tham so,
-- trang thai cache, tac vu nen va script toi uu; SQL khong tu suy ra cac thong tin nay.
