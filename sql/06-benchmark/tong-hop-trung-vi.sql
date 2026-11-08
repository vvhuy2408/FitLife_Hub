/* Dien SO LIEU THAT tu Messages: 5 dong moi ban A/B, khong tinh warmup/plan.
   Chay rieng tung KB + TH + nhanh truy van + bo tham so + dataset + may do.
   Khong tron cau SELECT, thoi gian compile, client wall time hay job vao CPU/Elapsed.
   NULL la chua do; 0 la gia tri da do (SQL co the tra 0 ms).
*/
SET NOCOUNT ON;
DECLARE @SoLieu TABLE
(
    PhienBan CHAR(1) NOT NULL CHECK (PhienBan IN ('A','B')),
    LanChay TINYINT NOT NULL CHECK (LanChay BETWEEN 1 AND 5),
    LogicalReads BIGINT NULL CHECK (LogicalReads>=0),
    LobLogicalReads BIGINT NULL CHECK (LobLogicalReads>=0),
    CPU_ms DECIMAL(19,3) NULL CHECK (CPU_ms>=0),
    Elapsed_ms DECIMAL(19,3) NULL CHECK (Elapsed_ms>=0),
    PRIMARY KEY (PhienBan,LanChay)
);
INSERT @SoLieu VALUES
('A',1,NULL,NULL,NULL,NULL),('A',2,NULL,NULL,NULL,NULL),('A',3,NULL,NULL,NULL,NULL),
('A',4,NULL,NULL,NULL,NULL),('A',5,NULL,NULL,NULL,NULL),
('B',1,NULL,NULL,NULL,NULL),('B',2,NULL,NULL,NULL,NULL),('B',3,NULL,NULL,NULL,NULL),
('B',4,NULL,NULL,NULL,NULL),('B',5,NULL,NULL,NULL,NULL);
IF EXISTS (SELECT 1 FROM @SoLieu WHERE LogicalReads IS NULL OR LobLogicalReads IS NULL
    OR CPU_ms IS NULL OR Elapsed_ms IS NULL)
    THROW 52002, N'Chua du so lieu that. Dien du 5 luot moi ban A/B; khong thay cho trong bang so gia.', 1;
IF (SELECT COUNT(*) FROM @SoLieu WHERE PhienBan='A')<>5
    OR (SELECT COUNT(*) FROM @SoLieu WHERE PhienBan='B')<>5
    THROW 52003, N'Can dung 5 luot A va 5 luot B cho cung mot phep thu.', 1;
DECLARE @TrungVi TABLE (PhienBan CHAR(1), ChiSo VARCHAR(30), GiaTri DECIMAL(19,3));
;WITH LongForm AS
(
    SELECT PhienBan,LanChay,x.ChiSo,x.GiaTri FROM @SoLieu
    CROSS APPLY (VALUES
        ('LogicalReads',CONVERT(DECIMAL(19,3),LogicalReads)),
        ('LobLogicalReads',CONVERT(DECIMAL(19,3),LobLogicalReads)),
        ('CPU_ms',CPU_ms),('Elapsed_ms',Elapsed_ms)) x(ChiSo,GiaTri)
), Ranked AS
(
    SELECT *,ROW_NUMBER() OVER(PARTITION BY PhienBan,ChiSo ORDER BY GiaTri,LanChay) AS rn
    FROM LongForm
)
INSERT @TrungVi SELECT PhienBan,ChiSo,GiaTri FROM Ranked WHERE rn=3;
SELECT a.ChiSo,a.GiaTri AS TrungVi_A,b.GiaTri AS TrungVi_B,
       CONVERT(DECIMAL(19,2),100.0*(a.GiaTri-b.GiaTri)/NULLIF(a.GiaTri,0)) AS GiamPhanTram
FROM @TrungVi a JOIN @TrungVi b ON a.ChiSo=b.ChiSo AND b.PhienBan='B'
WHERE a.PhienBan='A' ORDER BY a.ChiSo;
-- GiamPhanTram < 0: cham hon/ton hon. A=0: tra NULL, khong the tinh %.
