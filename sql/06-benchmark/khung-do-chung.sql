/*
 Task 3 - Huy. Chay bang sqlcmd hoac SSMS SQLCMD Mode.
 Bat buoc truyen QueryFile (duong dan tuyet doi) va NhanLuot, vi du:
 sqlcmd -S localhost -d <CSDL_THU> -E -C -b -f 65001 -i <file_nay>
        -v QueryFile="D:\...\truy-van-da-dien-tham-so.sql" NhanLuot="KB7_v1_A_TH01_run01"
 Mot luot = mot file SQL da chot tham so. Khong chen SQL reset/doi chieu vao file do.
 Khong goi lai khung nay tu QueryFile. Pham vi do = tat ca cau lenh cua QueryFile.
 Lan warmup va lan lay Actual Plan phai tach khoi 5 luot dung tinh trung vi.
 File nay KHONG tu reset du lieu, cap quyen, mo transaction hay xoa cache.
*/
:On Error exit
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET STATISTICS XML OFF;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    THROW 52000, N'Chon CSDL thu FitLife Hub truoc khi do.', 1;
IF @@TRANCOUNT <> 0
    THROW 52001, N'Ket thuc transaction cu truoc khi do; dung huong dan reset cua chu phan he.', 1;
PRINT N'BEGIN_MEASURE $(NhanLuot)';
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
:r $(QueryFile)
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
PRINT N'END_MEASURE $(NhanLuot)';
GO
