-- ==========================================
-- SCRIPT TẠO DATABASE NhaSachOnline
-- Bao gồm toàn bộ Schema, Dữ liệu mẫu và Stored Procedure
-- ==========================================

-- =========================================
-- TẠO DATABASE
-- =========================================
CREATE DATABASE NhaSachOnline1;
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
    DanhMucID INT PRIMARY KEY IDENTITY(1,1),-- tạo bảng danh mục kdl số nguyên khóa chính tăng tự động lên 1 đơn vị 

    TenDanhMuc NVARCHAR(255) NOT NULL UNIQUE --ràng buộc phải có dữ liệu danh mục khác nhau --NOT NULL không được để trống 
);
GO

-- =========================================
-- 2. BẢNG TÁC GIẢ
-- =========================================
CREATE TABLE TacGia (
    TacGiaID INT PRIMARY KEY IDENTITY(1,1),-- tạo bảng tac gia,kdl số nguyên khóa chính tăng tự động lên 1 đơn vị 

    TenTacGia NVARCHAR(255) NOT NULL, --chuỗi dữ liệu có dấu và không để trống  

    TieuSu NVARCHAR(MAX)--MAX cho phép lưu trữ chuỗi có độ dài tối đa lên đến 2^31-1 ký tự (tức khoảng 2 GB dữ liệu văn bản).
);
GO

-- =========================================
-- 3. BẢNG KHÁCH HÀNG
-- =========================================
CREATE TABLE KhachHang (
    KhachHangID INT PRIMARY KEY IDENTITY(1,1),-- tạo bảng khach hang kdl số nguyên khóa chính tăng tự động lên 1 đơn vị 

    HoTen NVARCHAR(255) NOT NULL, --không được để trống 

    Email NVARCHAR(255) UNIQUE,--ràng buộc phải có dữ liệu Email khác nhau --NOT NULL không được để trống 

    SoDienThoai NVARCHAR(20) UNIQUE,--ràng buộc phải có dữ liệu sdt khác nhau --NOT NULL không được để trống 

    DiaChi NVARCHAR(MAX)--cho phép lưu trữ chuỗi có độ dài tối đa lên đến 2^31-1 ký tự (tức khoảng 2 GB dữ liệu văn bản).
);
GO

-- =========================================
-- 4. BẢNG TÀI KHOẢN
-- =========================================
CREATE TABLE TaiKhoan (
    TaiKhoanID INT PRIMARY KEY IDENTITY(1,1),-- tạo bảng Taikhoan kdl số nguyên khóa chính tăng tự động lên 1 đơn vị 

    TenDangNhap NVARCHAR(50) NOT NULL UNIQUE,--ràng buộc phải có dữ liệu tendangnhap khác nhau --NOT NULL không được để trống 

    MatKhau NVARCHAR(255) NOT NULL, --NOT NULL không được để trống 

    KhachHangID INT NOT NULL,--NOT NULL không được để trống 

    VaiTro NVARCHAR(50) DEFAULT 'Customer', --nếu khi thêm dữ liệu mới mà không nhập giá trị cho cột này, hệ thống sẽ tự động gán giá trị mặc định là 'Customer'.

    -- RÀNG BUỘC KHÓA NGOẠI
    CONSTRAINT FK_TaiKhoan_KhachHang -- CONSTRAINT dùng để đặt tên và định nghĩa một ràng buộc (constraint) trên bảng hoặc cột. Ràng buộc là quy tắc giúp đảm bảo tính toàn vẹn và nhất quán của dữ liệu.
    FOREIGN KEY (KhachHangID) --Khai báo cột KhachHangID trong bảng TaiKhoan là khóa ngoại.
    REFERENCES KhachHang(KhachHangID) --Khóa ngoại này tham chiếu đến cột KhachHangID trong bảng KhachHang.
    ON DELETE CASCADE--Nếu một khách hàng bị xóa trong bảng KhachHang, thì tất cả các tài khoản liên quan trong bảng TaiKhoan cũng sẽ bị xóa theo.
                        --(Tránh tình trạng tài khoản "mồ côi" không còn khách hàng nào gắn với nó.)
    ON UPDATE CASCADE --Nếu giá trị KhachHangID trong bảng KhachHang bị thay đổi, thì giá trị tương ứng trong bảng TaiKhoan cũng sẽ tự động cập nhật theo.
                        --(Giúp giữ dữ liệu đồng bộ khi khóa chính thay đổi.)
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

    Gia DECIMAL(18,0) NOT NULL,--kiểu dữ liệu số thập phân.

                               --18: tổng số chữ số tối đa có thể lưu (precision).

                                --0: số chữ số sau dấu thập phân (scale). Ở đây là 0 → nghĩa là chỉ lưu số nguyên, không có phần thập phân.

    ImageUrl NVARCHAR(MAX),

    MoTa NVARCHAR(MAX),

    SoLuongTon INT DEFAULT 0,--DEFAULT 0: nếu khi thêm bản ghi mới mà bạn không nhập giá trị cho cột này, hệ thống sẽ tự động gán giá trị là 0.

    StatsLikes INT DEFAULT 0,

    StatsHeart INT DEFAULT 0,

    StatsSold INT DEFAULT 0,

    -- KHÓA NGOẠI
    CONSTRAINT FK_Sach_TacGia 
    FOREIGN KEY (TacGiaID)
    REFERENCES TacGia(TacGiaID)--TacGiaID trong bảng Sach tham chiếu đến TacGiaID trong bảng TacGia
    ON DELETE NO ACTION--xóa phải có dk, Ví dụ xóa trong bảng Khachhang, dk: mã kh id=1 (khóa chính) nếu ko thì xóa hết tất cả dữ liệu trong bảng khách hàng sửa phải có dk
    ON UPDATE CASCADE,--nếu ID tác giả thay đổi, giá trị trong bảng Sach cũng sẽ tự động cập nhật theo.

    CONSTRAINT FK_Sach_DanhMuc
    FOREIGN KEY (DanhMucID)
    REFERENCES DanhMuc(DanhMucID)   --nt
    ON DELETE NO ACTION             --nt
    ON UPDATE CASCADE,              --nt

    -- CHECK CONSTRAINT
    CONSTRAINT CK_Sach_Gia
    CHECK (Gia >= 0),               --Đảm bảo giá sách không âm.

    CONSTRAINT CK_Sach_SoLuongTon
    CHECK (SoLuongTon >= 0),         --Đảm bảo số lượng tồn kho không âm.


    CONSTRAINT CK_Sach_Stats
    CHECK (
        StatsLikes >= 0               --Đảm bảo các chỉ số thống kê (lượt thích, lượt yêu thích, số lượng bán) đều không âm.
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

    NgayDat DATETIME DEFAULT GETDATE(), ---Ngày đặt hàng, mặc định là thời điểm hiện tại khi thêm bản ghi

    TongTien DECIMAL(18,0) DEFAULT 0,--- Tổng tiền đơn hàng, kiểu số nguyên lớn, mặc định bằng 0.

    TrangThai NVARCHAR(50) DEFAULT 'Pending',--Trạng thái đơn hàng, mặc định là 'Pending' (chờ xử lý).

    -- KHÓA NGOẠI
    CONSTRAINT FK_DonHang_KhachHang
    FOREIGN KEY (KhachHangID)
    REFERENCES KhachHang(KhachHangID)--Liên kết KhachHangID trong bảng DonHang với KhachHangID trong bảng KhachHang.
    ON DELETE CASCADE                   -- nếu khách hàng bị xóa, tất cả đơn hàng của khách hàng đó cũng bị xóa theo.
    ON UPDATE CASCADE,                  -- nếu mã khách hàng thay đổi, đơn hàng sẽ tự động cập nhật theo.

    -- CHECK
    CONSTRAINT CK_DonHang_TongTien
    CHECK (TongTien >= 0)           --Đảm bảo tổng tiền không âm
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

---------------------------------- 4. TẠO STORED PROCEDURE-----------------------------------------
IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_MuaSach')
    DROP PROCEDURE sp_MuaSach
GO

CREATE PROCEDURE sp_MuaSach
    @KhachHangID INT,
    @SachID INT,
    @SoLuong INT,
    @GiaBan DECIMAL(18,0)---Procedure nhận 4 tham số: mã khách hàng, mã sách, số lượng mua, giá bán
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION---Dùng transaction để đảm bảo các bước thực hiện đồng bộ: nếu lỗi thì rollback, nếu thành công thì commit.
        
        -- 1. Thêm đơn hàng
        INSERT INTO DonHang(KhachHangID, NgayDat, TongTien, TrangThai)   
        VALUES (@KhachHangID, GETDATE(), 0, 'Completed')
         DECLARE @DonHangID INT
        SET @DonHangID = SCOPE_IDENTITY()             --Tạo một đơn hàng mới cho khách hàng.
                                                      --Lấy DonHangID vừa tạo bằng SCOPE_IDENTITY() để dùng cho chi tiết đơn hàng.
        

        -- 2. Kiểm tra tồn kho
        IF EXISTS (
            SELECT * FROM Sach WHERE SachID = @SachID AND SoLuongTon < @SoLuong
        )
        BEGIN
            RAISERROR(N'Số lượng tồn kho không đủ!',16,1)
        END
                                                            --Kiểm tra xem số lượng sách tồn có đủ không.

                                                            --Nếu không đủ thì báo lỗi và dừng.
        -- 3. Thêm chi tiết đơn hàng
        INSERT INTO ChiTietDonHang(DonHangID, SachID, SoLuong, GiaBan)
        VALUES (@DonHangID, @SachID, @SoLuong, @GiaBan)

        -- 4. Trừ tồn kho
        UPDATE Sach SET SoLuongTon = SoLuongTon - @SoLuong WHERE SachID = @SachID
                                                             --Giảm số lượng tồn kho của sách theo số lượng mua.
        -- 5. Cập nhật tổng tiền
        UPDATE DonHang SET TongTien = (SELECT SUM(SoLuong * GiaBan) FROM ChiTietDonHang WHERE DonHangID = @DonHangID) WHERE DonHangID = @DonHangID
                                                              --Tính tổng tiền từ chi tiết đơn hàng và cập nhật vào bảng DonHang.
        COMMIT TRANSACTION
        PRINT N'Đặt hàng thành công. Đã tạo DonHangID: ' + CAST(@DonHangID AS NVARCHAR)
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
                                                               --Nếu có lỗi xảy ra, rollback transaction để không ghi dữ liệu sai.

                                                                  --Lấy thông báo lỗi và báo ra ngoài.
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE()
        RAISERROR(@ErrorMsg, 16, 1)
    END CATCH
END
GO
-------------------------------TRIGGER------------------------------------------


CREATE TRIGGER trg_KiemTraTonKho
ON ChiTietDonHang
INSTEAD OF INSERT           --nghĩa là khi có thao tác INSERT vào bảng ChiTietDonHang, trigger này sẽ chạy thay thế cho lệnh INSERT gốc.
AS                              --Tác dụng: kiểm tra điều kiện trước khi thực sự thêm dữ liệu
BEGIN
    IF EXISTS (
        SELECT *
        FROM inserted i             --inserted: bảng tạm chứa dữ liệu mà người dùng đang cố gắng thêm vào.
        INNER JOIN Sach s            --   Trigger kiểm tra xem có bản ghi nào mà số lượng mua (i.SoLuong) lớn hơn số lượng tồn kho (s.SoLuongTon) hay không.
            ON i.SachID = s.SachID
        WHERE i.SoLuong > s.SoLuongTon      ---Nếu có, nghĩa là người dùng đặt hàng vượt quá số lượng tồn.
    )
    BEGIN
        PRINT N'Số lượng mua vượt quá tồn kho!'
        ROLLBACK TRANSACTION                --ROLLBACK TRANSACTION: hủy bỏ thao tác thêm dữ liệu, không cho phép ghi vào bảng.
    END
    ELSE
    BEGIN
        INSERT INTO ChiTietDonHang(DonHangID, SachID, SoLuong, DonGia)
        SELECT DonHangID, SachID, SoLuong, DonGia
        FROM inserted ----Nếu số lượng hợp lệ (không vượt tồn kho), trigger sẽ thực hiện INSERT dữ liệu từ bảng inserted vào ChiTietDonHang.
    END
END
-----Trigger này đóng vai trò bảo vệ dữ liệu tồn kho.

---- Ngăn không cho người dùng đặt số lượng vượt quá số lượng hiện có trong kho.

-----Nếu hợp lệ thì thêm dữ liệu, nếu không thì báo lỗi và hủy giao dịch.