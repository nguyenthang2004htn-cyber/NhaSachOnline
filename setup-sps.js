const { sql, connectDB } = require('./config/db.config');

const setup = async () => {
    await connectDB();
    console.log('Creating SPs...');

    await sql.query`
        IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_DangNhap') DROP PROCEDURE sp_DangNhap;
        IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_DangKy') DROP PROCEDURE sp_DangKy;
        IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_GetAllBooks') DROP PROCEDURE sp_GetAllBooks;
        IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_GetBookById') DROP PROCEDURE sp_GetBookById;
        IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_ThemSach') DROP PROCEDURE sp_ThemSach;
        IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_SuaSach') DROP PROCEDURE sp_SuaSach;
        IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_XoaSach') DROP PROCEDURE sp_XoaSach;
    `;

    // 1. sp_DangNhap
    await sql.query`
        CREATE PROCEDURE sp_DangNhap
            @TenDangNhap NVARCHAR(50)
        AS
        BEGIN
            SELECT tk.*, kh.HoTen, kh.Email 
            FROM TaiKhoan tk
            INNER JOIN KhachHang kh ON tk.KhachHangID = kh.KhachHangID
            WHERE tk.TenDangNhap = @TenDangNhap
        END
    `;

    // 2. sp_DangKy
    await sql.query`
        CREATE PROCEDURE sp_DangKy
            @HoTen NVARCHAR(255),
            @TenDangNhap NVARCHAR(50),
            @Email NVARCHAR(255),
            @SoDienThoai NVARCHAR(20),
            @DiaChi NVARCHAR(MAX),
            @MatKhau NVARCHAR(255)
        AS
        BEGIN
            SET NOCOUNT ON;
            BEGIN TRY
                BEGIN TRANSACTION
                IF EXISTS (SELECT * FROM TaiKhoan WHERE TenDangNhap = @TenDangNhap)
                    RAISERROR(N'Tên đăng nhập đã tồn tại', 16, 1)

                INSERT INTO KhachHang (HoTen, Email, SoDienThoai, DiaChi)
                VALUES (@HoTen, @Email, @SoDienThoai, @DiaChi)
                
                DECLARE @KhachHangID INT = SCOPE_IDENTITY()
                
                INSERT INTO TaiKhoan (TenDangNhap, MatKhau, KhachHangID, VaiTro)
                VALUES (@TenDangNhap, @MatKhau, @KhachHangID, 'Customer')

                COMMIT TRANSACTION
            END TRY
            BEGIN CATCH
                IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
                THROW;
            END CATCH
        END
    `;

    // 3. sp_GetAllBooks
    await sql.query`
        CREATE PROCEDURE sp_GetAllBooks
        AS
        BEGIN
            SELECT s.SachID as id, s.TenSach as ten, t.TenTacGia as tac_gia, d.TenDanhMuc as danh_muc, 
                   s.Gia as gia, s.ImageUrl as image_url, s.StatsLikes as stats_likes, 
                   s.StatsHeart as stats_heart, s.StatsSold as stats_sold, s.SoLuongTon as soluongton
            FROM Sach s
            LEFT JOIN TacGia t ON s.TacGiaID = t.TacGiaID
            LEFT JOIN DanhMuc d ON s.DanhMucID = d.DanhMucID
            ORDER BY s.SachID DESC
        END
    `;

    // 4. sp_GetBookById
    await sql.query`
        CREATE PROCEDURE sp_GetBookById
            @SachID INT
        AS
        BEGIN
            SELECT s.SachID as id, s.TenSach as ten, t.TenTacGia as tac_gia, d.TenDanhMuc as danh_muc, 
                   s.Gia as gia, s.ImageUrl as image_url, s.StatsLikes as stats_likes, 
                   s.StatsHeart as stats_heart, s.StatsSold as stats_sold, s.SoLuongTon as soluongton
            FROM Sach s
            LEFT JOIN TacGia t ON s.TacGiaID = t.TacGiaID
            LEFT JOIN DanhMuc d ON s.DanhMucID = d.DanhMucID
            WHERE s.SachID = @SachID
        END
    `;

    // 5. sp_ThemSach
    await sql.query`
        CREATE PROCEDURE sp_ThemSach
            @TenSach NVARCHAR(255),
            @TenTacGia NVARCHAR(255),
            @TenDanhMuc NVARCHAR(255),
            @Gia DECIMAL(18,0),
            @ImageUrl NVARCHAR(MAX),
            @SoLuongTon INT
        AS
        BEGIN
            SET NOCOUNT ON;
            BEGIN TRY
                BEGIN TRANSACTION
                DECLARE @TacGiaID INT = (SELECT TOP 1 TacGiaID FROM TacGia WHERE TenTacGia = @TenTacGia)
                IF @TacGiaID IS NULL
                BEGIN
                    INSERT INTO TacGia (TenTacGia) VALUES (@TenTacGia)
                    SET @TacGiaID = SCOPE_IDENTITY()
                END

                DECLARE @DanhMucID INT = (SELECT TOP 1 DanhMucID FROM DanhMuc WHERE TenDanhMuc = @TenDanhMuc)
                IF @DanhMucID IS NULL
                BEGIN
                    INSERT INTO DanhMuc (TenDanhMuc) VALUES (@TenDanhMuc)
                    SET @DanhMucID = SCOPE_IDENTITY()
                END

                INSERT INTO Sach (TenSach, TacGiaID, DanhMucID, Gia, ImageUrl, SoLuongTon)
                VALUES (@TenSach, @TacGiaID, @DanhMucID, @Gia, @ImageUrl, @SoLuongTon)

                COMMIT TRANSACTION
            END TRY
            BEGIN CATCH
                IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
                THROW;
            END CATCH
        END
    `;

    // 6. sp_SuaSach
    await sql.query`
        CREATE PROCEDURE sp_SuaSach
            @SachID INT,
            @TenSach NVARCHAR(255),
            @TenTacGia NVARCHAR(255),
            @TenDanhMuc NVARCHAR(255),
            @Gia DECIMAL(18,0),
            @ImageUrl NVARCHAR(MAX),
            @SoLuongTon INT
        AS
        BEGIN
            SET NOCOUNT ON;
            BEGIN TRY
                BEGIN TRANSACTION
                DECLARE @TacGiaID INT = (SELECT TOP 1 TacGiaID FROM TacGia WHERE TenTacGia = @TenTacGia)
                IF @TacGiaID IS NULL
                BEGIN
                    INSERT INTO TacGia (TenTacGia) VALUES (@TenTacGia)
                    SET @TacGiaID = SCOPE_IDENTITY()
                END

                DECLARE @DanhMucID INT = (SELECT TOP 1 DanhMucID FROM DanhMuc WHERE TenDanhMuc = @TenDanhMuc)
                IF @DanhMucID IS NULL
                BEGIN
                    INSERT INTO DanhMuc (TenDanhMuc) VALUES (@TenDanhMuc)
                    SET @DanhMucID = SCOPE_IDENTITY()
                END

                UPDATE Sach 
                SET TenSach = @TenSach, TacGiaID = @TacGiaID, DanhMucID = @DanhMucID, Gia = @Gia, ImageUrl = @ImageUrl, SoLuongTon = @SoLuongTon
                WHERE SachID = @SachID

                COMMIT TRANSACTION
            END TRY
            BEGIN CATCH
                IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
                THROW;
            END CATCH
        END
    `;

    // 7. sp_XoaSach
    await sql.query`
        CREATE PROCEDURE sp_XoaSach
            @SachID INT
        AS
        BEGIN
            SET NOCOUNT ON;
            BEGIN TRY
                BEGIN TRANSACTION
                -- Xóa liên kết giỏ hàng
                DELETE FROM ChiTietDonHang WHERE SachID = @SachID
                -- Xóa sách
                DELETE FROM Sach WHERE SachID = @SachID
                COMMIT TRANSACTION
            END TRY
            BEGIN CATCH
                IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
                THROW;
            END CATCH
        END
    `;

    console.log('Done!');
    process.exit(0);
}

setup().catch(err => {
    console.error(err);
    process.exit(1);
});
