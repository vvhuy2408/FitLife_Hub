-- B cho KB1 AUTH: tìm các đăng ký theo hội viên và trạng thái.
-- Giữ nguyên chỉ mục UNIQUE của QR và các ràng buộc của schema nền.
CREATE NONCLUSTERED INDEX IX_T9_HUY_KB1_DangKy_HV_TrangThai
ON dbo.DANG_KY_GOI (MaHV, TrangThai)
INCLUDE (MaGoi, NgayBatDau, NgayHetHan, MaCN, SoBuoiConLai);
