/* Task 03 — Vỹ: kiểm tra dữ liệu đầu vào cho KB2 (chỉ đọc).
   Căn cứ: BR-PT01–04/06, RB-REL-02/03, RB-TUP-01/10; Final.sql.
   Điền mã thật vào bản sao file, chọn CSDL thử trong công cụ trước khi chạy.
   Không tạo lịch, không gọi thủ tục, không xác thực người gọi.
   DAP_UNG chỉ mô tả dữ liệu đang đọc, chưa phải kết quả chạy tình huống.
   Các SELECT không tạo snapshot nguyên tử; dùng bộ dữ liệu đứng yên.
   Không dùng kết quả kiểm tra trống này để bảo đảm đặt lịch đồng thời.
   Đặt lịch không trừ buổi; gói PT không kiểm tra hạn theo tháng.
*/
DECLARE @MaHV INT = NULL;
DECLARE @MaDK INT = NULL;
DECLARE @MaHLV INT = NULL;
DECLARE @MaCN INT = NULL;
DECLARE @NgayTap DATE = NULL; -- Ngày nghiệp vụ UTC+7, không phải thời điểm UTC.
DECLARE @MaCa INT = NULL;

IF @MaHV IS NULL OR @MaDK IS NULL OR @MaHLV IS NULL OR @MaCN IS NULL
   OR @NgayTap IS NULL OR @MaCa IS NULL
    THROW 53100, N'Điền đủ 6 tham số thật trước khi kiểm tra KB2.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WHERE MaHV = @MaHV)
    THROW 53101, N'MaHV không tồn tại trong CSDL đang chọn.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.DANG_KY_GOI WHERE MaDK = @MaDK)
    THROW 53102, N'MaDK không tồn tại trong CSDL đang chọn.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaHLV)
    THROW 53103, N'MaHLV không tồn tại trong CSDL đang chọn.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_SU WHERE MaNV = @MaHLV)
    THROW 53104, N'HLV chưa có nhân sự tương ứng; cần kiểm tra dữ liệu/FK.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaCN = @MaCN)
    THROW 53105, N'MaCN không tồn tại trong CSDL đang chọn.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.CA_DAY WHERE MaCa = @MaCa)
    THROW 53106, N'MaCa không tồn tại trong CSDL đang chọn.', 1;
IF NOT EXISTS
   (SELECT 1 FROM dbo.DANG_KY_GOI dk
    JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi WHERE dk.MaDK = @MaDK)
    THROW 53107, N'Đăng ký chưa có danh mục gói tương ứng; kiểm tra dữ liệu/FK.', 1;

DECLARE @DKMaHV INT, @DKMaCN INT, @LoaiGoi NVARCHAR(50),
        @DKTrangThai NVARCHAR(20), @NgayBatDau DATE, @NgayHetHan DATE,
        @SoBuoiTong INT, @SoBuoiConLai INT, @HLVTrangThai NVARCHAR(20),
        @GioBatDau TIME(0), @GioKetThuc TIME(0), @GioMoCua TIME(0),
        @GioDongCua TIME(0), @SoDaDat BIGINT, @SoHoanThanh BIGINT,
        @SoLichThieuChiTiet BIGINT, @SoChiTietSaiTrangThai BIGINT,
        @SoCongTacTaiCN BIGINT, @SoCongTacToanBo BIGINT,
        @SoTrungPT BIGINT, @SoTrungHV BIGINT, @SoCaChong BIGINT;
SELECT @DKMaHV = dk.MaHV, @DKMaCN = dk.MaCN, @LoaiGoi = g.LoaiGoi,
       @DKTrangThai = dk.TrangThai, @NgayBatDau = dk.NgayBatDau,
       @NgayHetHan = dk.NgayHetHan, @SoBuoiTong = dk.SoBuoiTong,
       @SoBuoiConLai = dk.SoBuoiConLai
FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
WHERE dk.MaDK = @MaDK;
SELECT @HLVTrangThai = TrangThai FROM dbo.HUAN_LUYEN_VIEN WHERE MaHLV = @MaHLV;
SELECT @GioBatDau = GioBatDau, @GioKetThuc = GioKetThuc
FROM dbo.CA_DAY WHERE MaCa = @MaCa;
SELECT @GioMoCua = GioMoCua, @GioDongCua = GioDongCua
FROM dbo.CHI_NHANH WHERE MaCN = @MaCN;
SELECT @SoDaDat = COUNT_BIG(CASE WHEN TrangThai = N'DaDat' THEN 1 END),
       @SoHoanThanh = COUNT_BIG(CASE WHEN TrangThai = N'HoanThanh' THEN 1 END)
FROM dbo.LICH_HEN_PT WHERE MaDK = @MaDK;
SELECT @SoLichThieuChiTiet = COUNT_BIG(*)
FROM dbo.LICH_HEN_PT lh
WHERE lh.MaDK = @MaDK AND lh.TrangThai = N'HoanThanh'
  AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_BUOI_TAP bt WHERE bt.MaLichHen = lh.MaLichHen);
SELECT @SoChiTietSaiTrangThai = COUNT_BIG(*)
FROM dbo.LICH_HEN_PT lh JOIN dbo.CHI_TIET_BUOI_TAP bt ON bt.MaLichHen = lh.MaLichHen
WHERE lh.MaDK = @MaDK AND lh.TrangThai <> N'HoanThanh';
SELECT @SoCongTacToanBo = COUNT_BIG(*),
       @SoCongTacTaiCN = COUNT_BIG(CASE WHEN MaCN = @MaCN THEN 1 END)
FROM dbo.LICH_SU_DIEU_CHUYEN
WHERE MaNV = @MaHLV AND NgayBatDau <= @NgayTap
  AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayTap);
SELECT @SoTrungPT = COUNT_BIG(CASE WHEN MaHLV = @MaHLV THEN 1 END),
       @SoTrungHV = COUNT_BIG(CASE WHEN MaHV = @MaHV THEN 1 END)
FROM dbo.LICH_HEN_PT
WHERE NgayTap = @NgayTap AND MaCa = @MaCa AND TrangThai <> N'DaHuy';
SELECT @SoCaChong = COUNT_BIG(*) FROM dbo.CA_DAY
WHERE MaCa <> @MaCa AND GioBatDau < @GioKetThuc AND GioKetThuc > @GioBatDau;

-- 1. Ngữ cảnh và dữ liệu đăng ký/gói; chưa phải phản hồi của thao tác đặt.
SELECT DB_NAME() AS CSDL, @@SPID AS SessionID, SYSUTCDATETIME() AS ThoiDiemDocUTC,
       @MaHV AS MaHVYeuCau, @MaDK AS MaDKYeuCau, @MaHLV AS MaHLVYeuCau,
       @MaCN AS MaCNYeuCau, @NgayTap AS NgayTapYeuCau, @MaCa AS MaCaYeuCau;
SELECT dk.MaDK, dk.MaHV, dk.MaGoi, g.TenGoi, g.LoaiGoi, dk.MaHD, dk.MaCN,
       dk.NgayBatDau, dk.NgayHetHan, dk.TrangThai, dk.SoBuoiTong, dk.SoBuoiConLai,
       @SoDaDat AS SoLichDaDat, @SoHoanThanh AS SoLichHoanThanh,
       CONVERT(BIGINT, @SoBuoiConLai) - @SoDaDat AS SoBuoiKhaDung,
       CONVERT(BIGINT, @SoBuoiTong) - @SoHoanThanh AS SoBuoiConLaiTinhLai,
       @SoLichThieuChiTiet AS SoLichHoanThanhThieuChiTiet,
       @SoChiTietSaiTrangThai AS SoChiTietGanLichChuaHoanThanh
FROM dbo.DANG_KY_GOI dk JOIN dbo.GOI_DICH_VU g ON g.MaGoi = dk.MaGoi
WHERE dk.MaDK = @MaDK;

-- 2. Thiếu buổi/trùng lịch là điều kiện của ca thử bị từ chối, không THROW.
-- Các dòng đối soát lịch sử là kiểm tra dữ liệu nền, không phải điều kiện API mới.
SELECT v.STT, v.Nhom, v.DieuKien,
       CASE WHEN v.HopLe = 1 THEN N'DAP_UNG' ELSE N'KHONG_DAP_UNG' END AS TrangThaiDuLieu
FROM (VALUES
 (1, N'Điều kiện đặt', N'Gói thuộc loại GoiPT', CASE WHEN @LoaiGoi = N'GoiPT' THEN 1 ELSE 0 END),
 (2, N'Điều kiện đặt', N'Đăng ký thuộc hội viên yêu cầu', CASE WHEN @DKMaHV = @MaHV THEN 1 ELSE 0 END),
 (3, N'Điều kiện đặt', N'Đăng ký đúng chi nhánh yêu cầu', CASE WHEN @DKMaCN = @MaCN THEN 1 ELSE 0 END),
 (4, N'Điều kiện đặt', N'Đăng ký DangHoatDong', CASE WHEN @DKTrangThai = N'DangHoatDong' THEN 1 ELSE 0 END),
 (5, N'Điều kiện đặt', N'Đã bắt đầu vào ngày tập', CASE WHEN @NgayBatDau <= @NgayTap THEN 1 ELSE 0 END),
 (6, N'Dữ liệu nền', N'Mẫu quyền lợi PT: không hạn tháng, có số buổi hợp lệ',
     CASE WHEN @NgayHetHan IS NULL AND @SoBuoiTong > 0 AND @SoBuoiConLai BETWEEN 0 AND @SoBuoiTong THEN 1 ELSE 0 END),
 (7, N'Điều kiện đặt', N'Còn buổi chưa giữ chỗ của chính MaDK', CASE WHEN @SoBuoiConLai > @SoDaDat THEN 1 ELSE 0 END),
 (8, N'Điều kiện đặt', N'HLV DangLamViec', CASE WHEN @HLVTrangThai = N'DangLamViec' THEN 1 ELSE 0 END),
 (9, N'Điều kiện đặt', N'HLV công tác đúng chi nhánh/ngày và không mơ hồ lịch sử',
     CASE WHEN @SoCongTacTaiCN = 1 AND @SoCongTacToanBo = 1 THEN 1 ELSE 0 END),
 (10, N'Điều kiện đặt', N'Ca đúng 60 phút trong 06:00–21:00',
     CASE WHEN DATEDIFF(SECOND, @GioBatDau, @GioKetThuc) = 3600
          AND @GioBatDau >= CONVERT(TIME(0), '06:00:00') AND @GioKetThuc <= CONVERT(TIME(0), '21:00:00') THEN 1 ELSE 0 END),
 (11, N'Điều kiện đặt', N'Ca nằm trong giờ mở cửa chi nhánh',
     CASE WHEN @GioBatDau >= @GioMoCua AND @GioKetThuc <= @GioDongCua THEN 1 ELSE 0 END),
 (12, N'Dữ liệu nền', N'Ca không chồng giờ với ca khác; được tiếp giáp', CASE WHEN @SoCaChong = 0 THEN 1 ELSE 0 END),
 (13, N'Điều kiện đặt', N'PT chưa có lịch chưa hủy tại ngày/ca', CASE WHEN @SoTrungPT = 0 THEN 1 ELSE 0 END),
 (14, N'Điều kiện đặt', N'Hội viên chưa có lịch chưa hủy tại ngày/ca', CASE WHEN @SoTrungHV = 0 THEN 1 ELSE 0 END),
 (15, N'Dữ liệu nền', N'Số buổi còn lại khớp tổng trừ số lịch hoàn thành',
     CASE WHEN CONVERT(BIGINT, @SoBuoiConLai) = CONVERT(BIGINT, @SoBuoiTong) - @SoHoanThanh THEN 1 ELSE 0 END),
 (16, N'Dữ liệu nền', N'Lịch hoàn thành có chi tiết; lịch chưa hoàn thành không có chi tiết',
     CASE WHEN @SoLichThieuChiTiet = 0 AND @SoChiTietSaiTrangThai = 0 THEN 1 ELSE 0 END)
) v(STT, Nhom, DieuKien, HopLe)
ORDER BY v.STT;

-- 3. Lịch xung đột: HoanThanh vẫn chiếm ca; không giới hạn MaCN ở đây.
SELECT lh.MaLichHen, lh.MaHV, lh.MaHLV, lh.MaDK, lh.MaCN, lh.NgayTap, lh.MaCa,
       lh.TrangThai,
       CONVERT(BIT, CASE WHEN lh.MaHLV = @MaHLV THEN 1 ELSE 0 END) AS TrungPT,
       CONVERT(BIT, CASE WHEN lh.MaHV = @MaHV THEN 1 ELSE 0 END) AS TrungHoiVien
FROM dbo.LICH_HEN_PT lh
WHERE lh.NgayTap = @NgayTap AND lh.MaCa = @MaCa AND lh.TrangThai <> N'DaHuy'
  AND (lh.MaHLV = @MaHLV OR lh.MaHV = @MaHV)
ORDER BY lh.MaLichHen;

-- 4. Các lịch đang giữ chỗ và công tác bao phủ ngày để kiểm tra fixture.
SELECT MaLichHen, MaDK, MaHV, MaHLV, MaCN, NgayTap, MaCa, TrangThai
FROM dbo.LICH_HEN_PT WHERE MaDK = @MaDK AND TrangThai = N'DaDat'
ORDER BY NgayTap, MaCa, MaLichHen;
SELECT dc.MaDieuChuyen, dc.MaNV, ns.HoTen, dc.MaCN, dc.NgayBatDau, dc.NgayKetThuc,
       @HLVTrangThai AS TrangThaiHLV, @GioBatDau AS GioBatDauCa,
       @GioKetThuc AS GioKetThucCa, @GioMoCua AS GioMoCuaCN, @GioDongCua AS GioDongCuaCN
FROM dbo.LICH_SU_DIEU_CHUYEN dc JOIN dbo.NHAN_SU ns ON ns.MaNV = dc.MaNV
WHERE dc.MaNV = @MaHLV AND dc.NgayBatDau <= @NgayTap
  AND (dc.NgayKetThuc IS NULL OR dc.NgayKetThuc >= @NgayTap)
ORDER BY dc.NgayBatDau, dc.MaDieuChuyen;
