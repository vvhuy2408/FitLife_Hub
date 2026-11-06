/*
    Task 1 - Trần Thái Vỹ (24127264): PT, Lịch tập và InBody.
    SQL Server 2022; chạy trong CSDL FitLife Hub đã được nhóm tạo/chọn.
    Nguồn: Task mức vật lí.docx; báo cáo mục 3.1, 3.4, 4.1.2 và 4.2.

    Tạo đúng 9 bảng; mọi FK nằm trong foreign-keys-pt.sql.
    Hai unique filtered index bên dưới bảo đảm toàn vẹn chống trùng lịch,
    thuộc cấu trúc ban đầu, không phải index tối ưu để đo trước/sau.
    BMI là cột lưu, sẽ do thủ tục nhập InBody tính theo mục 4.2.
    Các giới hạn và điểm còn lệch nguồn được ghi trong huong-dan-pt.md.
    Chỉ chạy một lần khi chưa có các bảng này; không xóa/ghi đè bảng cũ.
*/

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.CHUYEN_MON
    (
        MaChuyenMon INT IDENTITY(1,1) NOT NULL,
        TenChuyenMon NVARCHAR(100) NOT NULL,
        LoaiChuyenMon NVARCHAR(50) NOT NULL,

        CONSTRAINT PK_CHUYEN_MON PRIMARY KEY (MaChuyenMon)
    );

    CREATE TABLE dbo.HUAN_LUYEN_VIEN
    (
        -- PK đồng thời là FK đến NHAN_SU; không khai báo IDENTITY.
        MaHLV INT NOT NULL,
        HangHLV NVARCHAR(20) NOT NULL
            CONSTRAINT DF_HUAN_LUYEN_VIEN_HangHLV DEFAULT N'Junior',
        TrangThai NVARCHAR(20) NOT NULL
            CONSTRAINT DF_HUAN_LUYEN_VIEN_TrangThai DEFAULT N'DangLamViec',

        CONSTRAINT PK_HUAN_LUYEN_VIEN PRIMARY KEY (MaHLV),
        CONSTRAINT CK_HUAN_LUYEN_VIEN_HangHLV
            CHECK (HangHLV IN (N'Junior', N'Senior', N'Master'))
    );

    CREATE TABLE dbo.HLV_CHUYEN_MON
    (
        MaHLV INT NOT NULL,
        MaChuyenMon INT NOT NULL,
        -- Giữ NULL theo từ điển 4.1.2; BR-PT07 còn yêu cầu bắt buộc.
        ChungChi NVARCHAR(150) NULL,
        NgayCap DATE NULL,

        CONSTRAINT PK_HLV_CHUYEN_MON PRIMARY KEY (MaHLV, MaChuyenMon)
    );

    CREATE TABLE dbo.CA_DAY
    (
        MaCa INT IDENTITY(1,1) NOT NULL,
        TenCa NVARCHAR(50) NOT NULL,
        GioBatDau TIME(0) NOT NULL,
        GioKetThuc TIME(0) NOT NULL,

        CONSTRAINT PK_CA_DAY PRIMARY KEY (MaCa),
        CONSTRAINT CK_CA_DAY_ThuTuGio CHECK (GioBatDau < GioKetThuc),
        -- BR-PT02: đúng 60 phút; dùng giây để không bỏ qua phần giây.
        CONSTRAINT CK_CA_DAY_ThoiLuong
            CHECK (DATEDIFF(SECOND, GioBatDau, GioKetThuc) = 3600),
        CONSTRAINT CK_CA_DAY_KhungGio
            CHECK (GioBatDau >= CONVERT(TIME(0), '06:00:00')
               AND GioKetThuc <= CONVERT(TIME(0), '21:00:00'))
    );

    CREATE TABLE dbo.LICH_HEN_PT
    (
        MaLichHen INT IDENTITY(1,1) NOT NULL,
        MaHV INT NOT NULL,
        MaHLV INT NOT NULL,
        MaDK INT NOT NULL,
        MaCa INT NOT NULL,
        MaCN INT NOT NULL,
        NgayTap DATE NOT NULL,
        TrangThai NVARCHAR(20) NOT NULL
            CONSTRAINT DF_LICH_HEN_PT_TrangThai DEFAULT N'DaDat',
        ThoiDiemHuy DATETIME2(0) NULL,

        CONSTRAINT PK_LICH_HEN_PT PRIMARY KEY (MaLichHen),
        CONSTRAINT CK_LICH_HEN_PT_TrangThai
            CHECK (TrangThai IN (N'DaDat', N'HoanThanh', N'DaHuy')),
        -- Chỉ kiểm tra sự hiện diện của mốc hủy trên cùng một dòng.
        -- Hạn hủy trước 2 giờ phải đọc CA_DAY trong thủ tục, chưa cài ở đây.
        CONSTRAINT CK_LICH_HEN_PT_ThoiDiemHuy
            CHECK ((TrangThai = N'DaHuy' AND ThoiDiemHuy IS NOT NULL)
                OR (TrangThai <> N'DaHuy' AND ThoiDiemHuy IS NULL))
    );

    -- RB-TUP-01: lịch hoàn thành vẫn chiếm ca; chỉ lịch hủy giải phóng ca.
    CREATE UNIQUE NONCLUSTERED INDEX UQ_LICH_HEN_PT_HLV_NgayTap_MaCa
        ON dbo.LICH_HEN_PT (MaHLV, NgayTap, MaCa)
        WHERE TrangThai <> N'DaHuy';

    -- RB-TUP-10: một hội viên cũng không được đặt hai PT cùng ngày, ca.
    CREATE UNIQUE NONCLUSTERED INDEX UQ_LICH_HEN_PT_HV_NgayTap_MaCa
        ON dbo.LICH_HEN_PT (MaHV, NgayTap, MaCa)
        WHERE TrangThai <> N'DaHuy';

    CREATE TABLE dbo.CHI_TIET_BUOI_TAP
    (
        MaBuoiTap INT IDENTITY(1,1) NOT NULL,
        MaLichHen INT NOT NULL,
        ThoiDiemHoanThanh DATETIME2(0) NOT NULL
            CONSTRAINT DF_CHI_TIET_BUOI_TAP_ThoiDiemHoanThanh
            DEFAULT SYSUTCDATETIME(),
        NoiDungTap NVARCHAR(500) NULL,
        GhiChuTienDo NVARCHAR(500) NULL,

        CONSTRAINT PK_CHI_TIET_BUOI_TAP PRIMARY KEY (MaBuoiTap),
        CONSTRAINT UQ_CHI_TIET_BUOI_TAP_MaLichHen UNIQUE (MaLichHen)
    );

    CREATE TABLE dbo.CHI_SO_THE_HINH
    (
        MaInBody INT IDENTITY(1,1) NOT NULL,
        MaHV INT NOT NULL,
        MaHLV INT NOT NULL,
        -- Không UNIQUE: báo cáo chưa giới hạn số lần đo mỗi buổi.
        MaBuoiTap INT NOT NULL,
        NgayDo DATE NOT NULL,
        ChieuCao DECIMAL(5,2) NOT NULL,
        CanNang DECIMAL(5,2) NOT NULL,
        TyLeMo_PBF DECIMAL(5,2) NOT NULL,
        KhoiLuongCo_SMM DECIMAL(5,2) NOT NULL,
        BMI DECIMAL(5,2) NOT NULL,
        GhiChu NVARCHAR(255) NULL,

        CONSTRAINT PK_CHI_SO_THE_HINH PRIMARY KEY (MaInBody),
        CONSTRAINT CK_CHI_SO_THE_HINH_ChieuCao CHECK (ChieuCao > 0),
        CONSTRAINT CK_CHI_SO_THE_HINH_CanNang CHECK (CanNang > 0),
        CONSTRAINT CK_CHI_SO_THE_HINH_TyLeMo_PBF CHECK (TyLeMo_PBF > 0),
        CONSTRAINT CK_CHI_SO_THE_HINH_KhoiLuongCo_SMM
            CHECK (KhoiLuongCo_SMM > 0),
        CONSTRAINT CK_CHI_SO_THE_HINH_BMI CHECK (BMI > 0)
    );

    CREATE TABLE dbo.DANH_GIA_PT
    (
        MaDanhGia INT IDENTITY(1,1) NOT NULL,
        MaBuoiTap INT NOT NULL,
        SoSao INT NOT NULL,
        NhanXet NVARCHAR(500) NULL,
        NgayDanhGia DATETIME2(0) NOT NULL
            CONSTRAINT DF_DANH_GIA_PT_NgayDanhGia DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_DANH_GIA_PT PRIMARY KEY (MaDanhGia),
        CONSTRAINT UQ_DANH_GIA_PT_MaBuoiTap UNIQUE (MaBuoiTap),
        CONSTRAINT CK_DANH_GIA_PT_SoSao CHECK (SoSao BETWEEN 1 AND 5)
    );

    CREATE TABLE dbo.MUC_TIEU_TAP_LUYEN
    (
        MaMucTieu INT IDENTITY(1,1) NOT NULL,
        MaHV INT NOT NULL,
        LoaiMucTieu NVARCHAR(50) NOT NULL,
        CanNangMucTieu DECIMAL(5,2) NULL,
        HanHoanThanh DATE NULL,
        TrangThai NVARCHAR(20) NOT NULL
            CONSTRAINT DF_MUC_TIEU_TAP_LUYEN_TrangThai DEFAULT N'DangThucHien',

        CONSTRAINT PK_MUC_TIEU_TAP_LUYEN PRIMARY KEY (MaMucTieu),
        CONSTRAINT CK_MUC_TIEU_TAP_LUYEN_LoaiMucTieu
            CHECK (LoaiMucTieu IN (N'Giảm mỡ', N'Tăng cơ', N'Giữ dáng')),
        CONSTRAINT CK_MUC_TIEU_TAP_LUYEN_CanNangMucTieu
            CHECK (CanNangMucTieu IS NULL OR CanNangMucTieu > 0),
        CONSTRAINT CK_MUC_TIEU_TAP_LUYEN_TrangThai
            CHECK (TrangThai IN (N'DangThucHien', N'DatDuoc', N'Huy'))
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
