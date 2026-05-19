const { sql, connectDB } = require('./config/db.config');
require('dotenv').config();

const initFullDB = async () => {
    try {
        await connectDB();
        
        console.log("Dropping existing tables to recreate schema...");
        await sql.query(`
            IF EXISTS (SELECT * FROM sys.tables WHERE name = 'ChiTietDonHang') DROP TABLE ChiTietDonHang;
            IF EXISTS (SELECT * FROM sys.tables WHERE name = 'ThanhToan') DROP TABLE ThanhToan;
            IF EXISTS (SELECT * FROM sys.tables WHERE name = 'DonHang') DROP TABLE DonHang;
            IF EXISTS (SELECT * FROM sys.tables WHERE name = 'TaiKhoan') DROP TABLE TaiKhoan;
            IF EXISTS (SELECT * FROM sys.tables WHERE name = 'KhachHang') DROP TABLE KhachHang;
            IF EXISTS (SELECT * FROM sys.tables WHERE name = 'SachOnline') DROP TABLE SachOnline;
            IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Sach') DROP TABLE Sach;
            IF EXISTS (SELECT * FROM sys.tables WHERE name = 'TacGia') DROP TABLE TacGia;
            IF EXISTS (SELECT * FROM sys.tables WHERE name = 'DanhMuc') DROP TABLE DanhMuc;
        `);

        console.log("Creating full database schema (7 tables)...");

        // 1. DanhMuc
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'DanhMuc')
            CREATE TABLE DanhMuc (
                DanhMucID INT PRIMARY KEY IDENTITY(1,1),
                TenDanhMuc NVARCHAR(255) NOT NULL
            );
        `);

        // 2. TacGia
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'TacGia')
            CREATE TABLE TacGia (
                TacGiaID INT PRIMARY KEY IDENTITY(1,1),
                TenTacGia NVARCHAR(255) NOT NULL,
                TieuSu NVARCHAR(MAX)
            );
        `);

        // 3. Sach
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Sach')
            CREATE TABLE Sach (
                SachID INT PRIMARY KEY IDENTITY(1,1),
                TenSach NVARCHAR(255) NOT NULL,
                TacGiaID INT FOREIGN KEY REFERENCES TacGia(TacGiaID) ON DELETE SET NULL,
                DanhMucID INT FOREIGN KEY REFERENCES DanhMuc(DanhMucID) ON DELETE SET NULL,
                Gia DECIMAL(18, 0),
                ImageUrl NVARCHAR(MAX),
                MoTa NVARCHAR(MAX),
                SoLuongTon INT DEFAULT 0,
                StatsLikes INT DEFAULT 0,
                StatsHeart INT DEFAULT 0,
                StatsSold INT DEFAULT 0
            );
        `);

        // 4. KhachHang
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'KhachHang')
            CREATE TABLE KhachHang (
                KhachHangID INT PRIMARY KEY IDENTITY(1,1),
                HoTen NVARCHAR(255) NOT NULL,
                Email NVARCHAR(255),
                SoDienThoai NVARCHAR(20),
                DiaChi NVARCHAR(MAX)
            );
        `);

        // 5. TaiKhoan
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'TaiKhoan')
            CREATE TABLE TaiKhoan (
                TaiKhoanID INT PRIMARY KEY IDENTITY(1,1),
                TenDangNhap NVARCHAR(50) NOT NULL UNIQUE,
                MatKhau NVARCHAR(255) NOT NULL,
                KhachHangID INT FOREIGN KEY REFERENCES KhachHang(KhachHangID) ON DELETE CASCADE,
                VaiTro NVARCHAR(50) DEFAULT 'Customer'
            );
        `);

        // 6. DonHang
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'DonHang')
            CREATE TABLE DonHang (
                DonHangID INT PRIMARY KEY IDENTITY(1,1),
                KhachHangID INT FOREIGN KEY REFERENCES KhachHang(KhachHangID) ON DELETE SET NULL,
                NgayDat DATETIME DEFAULT GETDATE(),
                TongTien DECIMAL(18, 0),
                TrangThai NVARCHAR(50) DEFAULT 'Pending'
            );
        `);

        // 7. ChiTietDonHang
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'ChiTietDonHang')
            CREATE TABLE ChiTietDonHang (
                ChiTietID INT PRIMARY KEY IDENTITY(1,1),
                DonHangID INT FOREIGN KEY REFERENCES DonHang(DonHangID) ON DELETE CASCADE,
                SachID INT FOREIGN KEY REFERENCES Sach(SachID) ON DELETE SET NULL,
                SoLuong INT,
                GiaBan DECIMAL(18, 0)
            );
        `);

        console.log("Seeding data...");
        
        // Seed Categories
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM DanhMuc)
            INSERT INTO DanhMuc (TenDanhMuc) VALUES (N'Lập trình'), (N'Tiểu thuyết'), (N'Kinh tế'), (N'Kỹ năng');
        `);

        // Seed Authors
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM TacGia)
            INSERT INTO TacGia (TenTacGia) VALUES (N'Nguyễn Văn A'), (N'Trần Văn B'), (N'Nguyễn Du'), (N'Bob Martin');
        `);

        // Seed Users
        const bcrypt = require('bcryptjs');
        const hashedPassword = await bcrypt.hash('admin123', 10);
        
        await sql.query`
            IF NOT EXISTS (SELECT * FROM KhachHang WHERE HoTen = N'Admin Manager')
            BEGIN
                INSERT INTO KhachHang (HoTen, Email, SoDienThoai) VALUES (N'Admin Manager', 'admin@smallbookstore.com', '0987654321');
                DECLARE @KhID INT = SCOPE_IDENTITY();
                INSERT INTO TaiKhoan (TenDangNhap, MatKhau, KhachHangID, VaiTro) VALUES ('admin', ${hashedPassword}, @KhID, 'Admin');
            END
        `;

        await sql.query`
            IF NOT EXISTS (SELECT * FROM KhachHang WHERE HoTen = N'Nguyen Van User')
            BEGIN
                INSERT INTO KhachHang (HoTen, Email, SoDienThoai) VALUES (N'Nguyen Van User', 'user1@example.com', '0987654321');
                DECLARE @UserKhID INT = SCOPE_IDENTITY();
                INSERT INTO TaiKhoan (TenDangNhap, MatKhau, KhachHangID, VaiTro) VALUES ('user1', ${hashedPassword}, @UserKhID, 'Customer');
            END
        `;

        // Seed Books
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM Sach)
            INSERT INTO Sach (TenSach, TacGiaID, DanhMucID, Gia, ImageUrl, StatsLikes, StatsHeart, StatsSold, SoLuongTon)
            VALUES 
            (N'SQL Cơ bản', 1, 1, 100000, 'https://images.unsplash.com/photo-1512820790803-83ca734da794?q=80&w=1000&auto=format&fit=crop', 12500, 4200, 1200, 50),
            (N'Lập trình Node.js', 2, 1, 150000, 'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?q=80&w=1000&auto=format&fit=crop', 9800, 3700, 950, 20),
            (N'Truyện Kiều', 3, 2, 80000, 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=1000&auto=format&fit=crop', 15100, 6100, 2000, 100),
            (N'Clean Code', 4, 1, 500000, 'https://images.unsplash.com/photo-1512820790803-83ca734da794?q=80&w=1000&auto=format&fit=crop', 5000, 2000, 800, 15);
        `);

        // Create Stored Procedure
        console.log("Creating Stored Procedure sp_MuaSach...");
        await sql.query(`
            IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_MuaSach')
                DROP PROCEDURE sp_MuaSach
        `);

        await sql.query(`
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
        `);

        console.log("✅ Full database schema initialized successfully.");
        process.exit(0);
    } catch (err) {
        console.error("❌ Error initializing full database:", err);
        process.exit(1);
    }
};

initFullDB();
