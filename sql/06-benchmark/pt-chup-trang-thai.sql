/* Task 3 — Vỹ. Chỉ đọc để lưu trạng thái TRUOC/SAU, chạy NGOÀI phần đo.
   Điền mã thật và nhãn lượt. TH05a tranh ca: chụp cả hai MaDK khác nhau.
   TH05b tranh buổi cuối cùng MaDK: chỉ điền MaDK1, để MaDK2 = NULL.
   Lưu toàn bộ Results trước/sau, so từng khóa/giá trị, không chỉ số dòng.
   File không giữ bản chụp trong CSDL, không tự so sánh hoặc reset dữ liệu.
   Phạm vi chỉ gồm hai đăng ký được chọn và các dòng liên quan tới chúng.
   Dữ liệu phải ổn định khi chụp; đây không phải snapshot nhất quán đa bảng
   nếu còn phiên khác đang ghi. Đồng thời: đợi cả hai phiên kết thúc mới chụp SAU.
*/
SET NOCOUNT ON;
DECLARE @MaDK1 INT = NULL;
DECLARE @MaDK2 INT = NULL; -- Tùy chọn: đăng ký của phiên/đối chứng thứ hai.
DECLARE @NhanLuot NVARCHAR(100) = NULL; -- Ví dụ nhãn: KB2_TH01_run01.
DECLARE @GiaiDoan VARCHAR(5) = NULL; -- TRUOC hoặc SAU.

IF @MaDK1 IS NULL OR NULLIF(LTRIM(RTRIM(@NhanLuot)), N'') IS NULL
    OR @GiaiDoan IS NULL OR @GiaiDoan NOT IN ('TRUOC', 'SAU')
    THROW 52120, N'Điền MaDK1, NhanLuot và GiaiDoan TRUOC/SAU trước khi chụp.', 1;
IF @MaDK2 = @MaDK1
    THROW 52121, N'MaDK2 phải khác MaDK1, hoặc để NULL nếu chỉ chụp một đăng ký.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK1)
    OR (@MaDK2 IS NOT NULL AND NOT EXISTS
        (SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK2))
    THROW 52122, N'Mã đăng ký cần chụp không tồn tại trong CSDL đang chọn.', 1;

SELECT @NhanLuot AS NhanLuot, @GiaiDoan AS GiaiDoan,
       DB_NAME() AS CSDL, @@SPID AS SessionID,
       SYSUTCDATETIME() AS ThoiDiemChupUTC, @MaDK1 AS MaDK1, @MaDK2 AS MaDK2;

-- 1. Quyền lợi và số buổi của đúng đăng ký, không suy số dư quá khứ.
SELECT dk.MaDK, dk.MaHV, dk.MaGoi, dk.MaHD, dk.MaCN,
       dk.NgayDangKy, dk.NgayBatDau, dk.NgayHetHan,
       dk.SoBuoiTong, dk.SoBuoiConLai, dk.TrangThai,
       dat.SoLichDaDat, xong.SoLichHoanThanh,
       CONVERT(BIGINT, dk.SoBuoiConLai) - dat.SoLichDaDat AS SoBuoiKhaDung,
       CONVERT(BIGINT, dk.SoBuoiTong) - xong.SoLichHoanThanh AS SoBuoiConLaiTinhLai
FROM dbo.DANG_KY_GOI dk
CROSS APPLY (SELECT COUNT_BIG(*) AS SoLichDaDat FROM dbo.LICH_HEN_PT lh
             WHERE lh.MaDK = dk.MaDK AND lh.TrangThai = N'DaDat') dat
CROSS APPLY (SELECT COUNT_BIG(*) AS SoLichHoanThanh FROM dbo.LICH_HEN_PT lh
             WHERE lh.MaDK = dk.MaDK AND lh.TrangThai = N'HoanThanh') xong
WHERE dk.MaDK IN (@MaDK1, @MaDK2)
ORDER BY dk.MaDK;

-- 2. Lịch: giữ cả lịch hủy để phát hiện thay đổi ngoài ý muốn.
SELECT lh.MaLichHen, lh.MaHV, lh.MaHLV, lh.MaDK, lh.MaCa,
       lh.MaCN, lh.NgayTap, lh.TrangThai, lh.ThoiDiemHuy
FROM dbo.LICH_HEN_PT lh
WHERE lh.MaDK IN (@MaDK1, @MaDK2)
ORDER BY lh.MaLichHen;

-- 3. Chi tiết buổi: hoàn thành lần đầu tăng một dòng, xác nhận lặp không tăng.
SELECT bt.MaBuoiTap, bt.MaLichHen, bt.ThoiDiemHoanThanh,
       bt.NoiDungTap, bt.GhiChuTienDo
FROM dbo.CHI_TIET_BUOI_TAP bt
JOIN dbo.LICH_HEN_PT lh ON lh.MaLichHen = bt.MaLichHen
WHERE lh.MaDK IN (@MaDK1, @MaDK2)
ORDER BY bt.MaBuoiTap;

-- 4. Hoa hồng: kiểm cả tiền và mã PT/chi nhánh, không chỉ COUNT.
-- Không tự diễn giải múi giờ timestamp nguồn: Final.sql hiện dùng GETDATE ở cột này.
SELECT hh.MaHoaHong, hh.MaBuoiTap, hh.MaHLV, hh.MaCN,
       hh.SoTienHoaHong, hh.ThoiGianGhiNhan
FROM dbo.HOA_HONG_BUOI_TAP hh
JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaBuoiTap = hh.MaBuoiTap
JOIN dbo.LICH_HEN_PT lh ON lh.MaLichHen = bt.MaLichHen
WHERE lh.MaDK IN (@MaDK1, @MaDK2)
ORDER BY hh.MaHoaHong;

-- 5. InBody: lọc qua buổi thay vì MaHV lưu dư, để thấy cả dòng gắn sai hội viên.
SELECT ib.MaInBody, ib.MaHV, ib.MaHLV, ib.MaBuoiTap, ib.NgayDo,
       ib.ChieuCao, ib.CanNang, ib.TyLeMo_PBF, ib.KhoiLuongCo_SMM, ib.BMI, ib.GhiChu
FROM dbo.CHI_SO_THE_HINH ib
JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaBuoiTap = ib.MaBuoiTap
JOIN dbo.LICH_HEN_PT lh ON lh.MaLichHen = bt.MaLichHen
WHERE lh.MaDK IN (@MaDK1, @MaDK2)
ORDER BY ib.MaInBody;

-- 6. Đánh giá không thuộc thao tác đang thử, phải giữ nguyên.
SELECT dg.MaDanhGia, dg.MaBuoiTap, dg.SoSao, dg.NhanXet, dg.NgayDanhGia
FROM dbo.DANH_GIA_PT dg
JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaBuoiTap = dg.MaBuoiTap
JOIN dbo.LICH_HEN_PT lh ON lh.MaLichHen = bt.MaLichHen
WHERE lh.MaDK IN (@MaDK1, @MaDK2)
ORDER BY dg.MaDanhGia;
