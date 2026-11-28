-- B cho KB7: lọc hội viên và khoảng giờ, trả log mới nhất trước.
CREATE NONCLUSTERED INDEX IX_T9_HUY_KB7_CheckIn_HV_GioVao
ON dbo.LICH_SU_CHECKIN (MaHV, GioVao DESC, MaCheckIn DESC)
INCLUDE (MaCN, MaThietBi);
