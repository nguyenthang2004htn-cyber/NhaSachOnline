-- ==========================================
-- SCRIPT TẠO DATABASE NhaSachOnline
-- Bao gồm toàn bộ Schema, Dữ liệu mẫu và Stored Procedure
-- ==========================================

-- =========================================
-- TẠO DATABASE
-- =========================================
CREATE DATABASE NhaSachOnline;
GO

USE NhaSachOnline;
GO

-- =========================================
-- XÓA BẢNG NẾU ĐÃ TỒN TẠI
-- =========================================
DROP TABLE IF EXISTS ChiTietDonHang;
DROP TABLE IF EXISTS DonHang;
DROP TABLE IF EXISTS TaiKhoan;
DROP TABLE IF EXISTS Sach;
DROP TABLE IF EXISTS TacGia;
DROP TABLE IF EXISTS TheLoai;
DROP TABLE IF EXISTS KhachHang; -- câu lệnh xóa bảng nếu tồn tại bảng chitietdonhang
GO

-- =========================================
-- 1. BẢNG DANH MỤC
-- =========================================
CREATE TABLE DanhMuc (
    DanhMucID INT PRIMARY KEY IDENTITY(1,1),

    TenDanhMuc NVARCHAR(255) NOT NULL UNIQUE
);
GO

-- =========================================
-- 2. BẢNG TÁC GIẢ
-- =========================================
CREATE TABLE TacGia (
    TacGiaID INT PRIMARY KEY IDENTITY(1,1),

    TenTacGia NVARCHAR(255) NOT NULL,

    TieuSu NVARCHAR(MAX)
);
GO

-- =========================================
-- 3. BẢNG KHÁCH HÀNG
-- =========================================
CREATE TABLE KhachHang (
    KhachHangID INT PRIMARY KEY IDENTITY(1,1),

    HoTen NVARCHAR(255) NOT NULL,

    Email NVARCHAR(255) UNIQUE,

    SoDienThoai NVARCHAR(20) UNIQUE,

    DiaChi NVARCHAR(MAX)
);
GO

-- =========================================
-- 4. BẢNG TÀI KHOẢN
-- =========================================
CREATE TABLE TaiKhoan (
    TaiKhoanID INT PRIMARY KEY IDENTITY(1,1),

    TenDangNhap NVARCHAR(50) NOT NULL UNIQUE,

    MatKhau NVARCHAR(255) NOT NULL,

    KhachHangID INT NOT NULL UNIQUE,

    VaiTro NVARCHAR(50) DEFAULT 'Customer',

    -- RÀNG BUỘC KHÓA NGOẠI
    CONSTRAINT FK_TaiKhoan_KhachHang
    FOREIGN KEY (KhachHangID)
    REFERENCES KhachHang(KhachHangID)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);
GO

-- =========================================
-- 5. BẢNG SÁCH
-- =========================================
CREATE TABLE Sach (
    SachID INT PRIMARY KEY IDENTITY(1,1),

    TenSach NVARCHAR(255) NOT NULL,

    TacGiaID INT NOT NULL,

    DanhMucID INT NOT NULL,

    Gia DECIMAL(18,0) NOT NULL,

    ImageUrl NVARCHAR(MAX),

    MoTa NVARCHAR(MAX),

    SoLuongTon INT DEFAULT 0,

    StatsLikes INT DEFAULT 0,

    StatsHeart INT DEFAULT 0,

    StatsSold INT DEFAULT 0,

    -- KHÓA NGOẠI
    CONSTRAINT FK_Sach_TacGia
    FOREIGN KEY (TacGiaID)
    REFERENCES TacGia(TacGiaID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,

    CONSTRAINT FK_Sach_DanhMuc
    FOREIGN KEY (DanhMucID)
    REFERENCES DanhMuc(DanhMucID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,

    -- CHECK CONSTRAINT
    CONSTRAINT CK_Sach_Gia
    CHECK (Gia >= 0),

    CONSTRAINT CK_Sach_SoLuongTon
    CHECK (SoLuongTon >= 0),

    CONSTRAINT CK_Sach_Stats
    CHECK (
        StatsLikes >= 0
        AND StatsHeart >= 0
        AND StatsSold >= 0
    )
);
GO

-- =========================================
-- 6. BẢNG ĐƠN HÀNG
-- =========================================
CREATE TABLE DonHang (
    DonHangID INT PRIMARY KEY IDENTITY(1,1),

    KhachHangID INT NOT NULL,

    NgayDat DATETIME DEFAULT GETDATE(),

    TongTien DECIMAL(18,0) DEFAULT 0,

    TrangThai NVARCHAR(50) DEFAULT 'Pending',

    -- KHÓA NGOẠI
    CONSTRAINT FK_DonHang_KhachHang
    FOREIGN KEY (KhachHangID)
    REFERENCES KhachHang(KhachHangID)
    ON DELETE CASCADE
    ON UPDATE CASCADE,

    -- CHECK
    CONSTRAINT CK_DonHang_TongTien
    CHECK (TongTien >= 0)
);
GO

-- =========================================
-- 7. BẢNG CHI TIẾT ĐƠN HÀNG
-- =========================================
CREATE TABLE ChiTietDonHang (
    ChiTietID INT PRIMARY KEY IDENTITY(1,1),

    DonHangID INT NOT NULL,

    SachID INT NOT NULL,

    SoLuong INT NOT NULL,

    GiaBan DECIMAL(18,0) NOT NULL,

    -- KHÓA NGOẠI
    CONSTRAINT FK_CTDH_DonHang
    FOREIGN KEY (DonHangID)
    REFERENCES DonHang(DonHangID)
    ON DELETE CASCADE
    ON UPDATE CASCADE,

    CONSTRAINT FK_CTDH_Sach
    FOREIGN KEY (SachID)
    REFERENCES Sach(SachID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,

    -- CHECK
    CONSTRAINT CK_CTDH_SoLuong
    CHECK (SoLuong > 0),

    CONSTRAINT CK_CTDH_GiaBan
    CHECK (GiaBan >= 0)
);
GO

-- =========================================
-- THÊM DỮ LIỆU DANH MỤC
-- =========================================
INSERT INTO DanhMuc (TenDanhMuc)
VALUES
(N'Lập trình'),
(N'Tiểu thuyết'),
(N'Kinh tế'),
(N'Kỹ năng'),
(N'Truyện tranh');
GO

-- =========================================
-- THÊM DỮ LIỆU TÁC GIẢ
-- =========================================
INSERT INTO TacGia (TenTacGia, TieuSu)
VALUES
(N'Nguyễn Văn A', N'Tác giả sách SQL'),
(N'Trần Văn B', N'Tác giả Node.js'),
(N'Nguyễn Du', N'Tác giả Truyện Kiều'),
(N'Bob Martin', N'Chuyên gia Clean Code');
GO

-- =========================================
-- THÊM ADMIN
-- =========================================
INSERT INTO KhachHang (
    HoTen,
    Email,
    SoDienThoai,
    DiaChi
)
VALUES (
    N'Admin Manager',
    'admin@smallbookstore.com',
    '0987654321',
    N'Hồ Chí Minh'
);

DECLARE @AdminKhID INT;

SET @AdminKhID = SCOPE_IDENTITY();

INSERT INTO TaiKhoan (
    TenDangNhap,
    MatKhau,
    KhachHangID,
    VaiTro
)
VALUES (
    'admin',
    '$2b$10$UZBSTtjnyMKG.WCbJk4Erniau3P5kTaB.VCJWA.J',
    @AdminKhID,
    'Admin'
);
GO

-- =========================================
-- THÊM USER THƯỜNG
-- =========================================
INSERT INTO KhachHang (
    HoTen,
    Email,
    SoDienThoai,
    DiaChi
)
VALUES (
    N'Nguyen Van User',
    'user1@example.com',
    '0911111111',
    N'Hà Nội'
);

DECLARE @UserKhID INT;

SET @UserKhID = SCOPE_IDENTITY();

INSERT INTO TaiKhoan (
    TenDangNhap,
    MatKhau,
    KhachHangID,
    VaiTro
)
VALUES (
    'user1',
    '$2b$10$UZBSTtjnyMKG.WCbJk4Erniau3P5kTaB.VCJWA.J',
    @UserKhID,
    'Customer'
);
GO

-- =========================================
-- THÊM SÁCH
-- =========================================
INSERT INTO Sach (
    TenSach,
    TacGiaID,
    DanhMucID,
    Gia,
    ImageUrl,
    MoTa,
    StatsLikes,
    StatsHeart,
    StatsSold,
    SoLuongTon
)
VALUES
(
    N'SQL Cơ bản',
    1,
    1,
    100000,
    'https://images.unsplash.com/photo-1512820790803-83ca734da794?q=80&w=1000&auto=format&fit=crop',
    N'Sách học SQL cơ bản',
    12500,
    4200,
    1200,
    50
),
(
    N'Lập trình Node.js',
    2,
    1,
    150000,
    'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?q=80&w=1000&auto=format&fit=crop',
    N'Sách học Node.js',
    9800,
    3700,
    950,
    20
),
(
    N'Truyện Kiều',
    3,
    2,
    80000,
    'https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=1000&auto=format&fit=crop',
    N'Tác phẩm văn học nổi tiếng',
    15100,
    6100,
    2000,
    100
),
(
    N'Clean Code',
    4,
    1,
    500000,
    'https://images.unsplash.com/photo-1512820790803-83ca734da794?q=80&w=1000&auto=format&fit=crop',
    N'Sách lập trình sạch',
    5000,
    2000,
    800,
    15
);
GO

-- =========================================
-- TẠO ĐƠN HÀNG MẪU
-- =========================================
INSERT INTO DonHang (
    KhachHangID,
    TongTien,
    TrangThai
)
VALUES (
    2,
    250000,
    N'Pending'
);
GO

-- =========================================
-- THÊM CHI TIẾT ĐƠN HÀNG
-- =========================================
INSERT INTO ChiTietDonHang (
    DonHangID,
    SachID,
    SoLuong,
    GiaBan
)
VALUES
(1, 1, 1, 100000),
(1, 2, 1, 150000);
GO

-- =========================================
-- KIỂM TRA DỮ LIỆU
-- =========================================
SELECT * FROM DanhMuc;
SELECT * FROM TacGia;
SELECT * FROM Sach;
SELECT * FROM KhachHang;
SELECT * FROM TaiKhoan;
SELECT * FROM DonHang;
SELECT * FROM ChiTietDonHang;
GO

-- 4. TẠO STORED PROCEDURE
IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_MuaSach')
    DROP PROCEDURE sp_MuaSach
GO

CREATE PROCEDURE sp_MuaSach
    @KhachHangID INT,
    @SachID INT,
    @SoLuong INT,
    @GiaBan DECIMAL(18,0)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION
        
        -- 1. Thêm đơn hàng
        INSERT INTO DonHang(KhachHangID, NgayDat, TongTien, TrangThai)
        VALUES (@KhachHangID, GETDATE(), 0, 'Completed')
        
        DECLARE @DonHangID INT
        SET @DonHangID = SCOPE_IDENTITY()

        -- 2. Kiểm tra tồn kho
        IF EXISTS (
            SELECT * FROM Sach WHERE SachID = @SachID AND SoLuongTon < @SoLuong
        )
        BEGIN
            RAISERROR(N'Số lượng tồn kho không đủ!',16,1)
        END

        -- 3. Thêm chi tiết đơn hàng
        INSERT INTO ChiTietDonHang(DonHangID, SachID, SoLuong, GiaBan)
        VALUES (@DonHangID, @SachID, @SoLuong, @GiaBan)

        -- 4. Trừ tồn kho
        UPDATE Sach SET SoLuongTon = SoLuongTon - @SoLuong WHERE SachID = @SachID

        -- 5. Cập nhật tổng tiền
        UPDATE DonHang SET TongTien = (SELECT SUM(SoLuong * GiaBan) FROM ChiTietDonHang WHERE DonHangID = @DonHangID) WHERE DonHangID = @DonHangID

        COMMIT TRANSACTION
        PRINT N'Đặt hàng thành công. Đã tạo DonHangID: ' + CAST(@DonHangID AS NVARCHAR)
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
            
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE()
        RAISERROR(@ErrorMsg, 16, 1)
    END CATCH
END
GO
CREATE TRIGGER trg_KiemTraTonKho
ON ChiTietDonHang
INSTEAD OF INSERT           
AS                              
BEGIN
    IF EXISTS (
        SELECT *
        FROM inserted i            
        INNER JOIN Sach s            
            ON i.SachID = s.SachID
        WHERE i.SoLuong > s.SoLuongTon      
    )
    BEGIN
        PRINT N'Số lượng mua vượt quá tồn kho!'
        ROLLBACK TRANSACTION               
    END
    ELSE
    BEGIN
        INSERT INTO ChiTietDonHang(DonHangID, SachID, SoLuong, DonGia)
        SELECT DonHangID, SachID, SoLuong, DonGia
        FROM inserted 
END
END