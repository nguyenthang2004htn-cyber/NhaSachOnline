const { sql, connectDB } = require('./config/db.config');
require('dotenv').config();

const runSP = async () => {
    try {
        await connectDB();
        
        // 1. Cấp thêm ít số lượng tồn kho cho Sách ID 1 để đảm bảo kịch bản chạy thành công
        await sql.query`UPDATE Sach SET SoLuongTon = 50 WHERE SachID = 1`;
        console.log("Đã reset SoLuongTon = 50 cho SachID = 1 để test.");

        // 2. Tạo hoặc Cập nhật Stored Procedure từ đoạn Transaction của bạn
        console.log("Đang tạo Stored Procedure sp_MuaSach...");
        await sql.query`
            IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_MuaSach')
                DROP PROCEDURE sp_MuaSach
        `;

        await sql.query`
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
                    
                    -- Lấy ID đơn hàng vừa tạo
                    DECLARE @DonHangID INT
                    SET @DonHangID = SCOPE_IDENTITY()

                    -- 2. Kiểm tra tồn kho
                    IF EXISTS (
                        SELECT *
                        FROM Sach
                        WHERE SachID = @SachID
                        AND SoLuongTon < @SoLuong
                    )
                    BEGIN
                        RAISERROR(N'Số lượng tồn kho không đủ!',16,1)
                    END

                    -- 3. Thêm chi tiết đơn hàng (Lưu ý: Schema đang dùng GiaBan thay cho DonGia)
                    INSERT INTO ChiTietDonHang(DonHangID, SachID, SoLuong, GiaBan)
                    VALUES (@DonHangID, @SachID, @SoLuong, @GiaBan)

                    -- 4. Trừ tồn kho
                    UPDATE Sach
                    SET SoLuongTon = SoLuongTon - @SoLuong
                    WHERE SachID = @SachID

                    -- 5. Cập nhật tổng tiền
                    UPDATE DonHang
                    SET TongTien = (
                        SELECT SUM(SoLuong * GiaBan)
                        FROM ChiTietDonHang
                        WHERE DonHangID = @DonHangID
                    )
                    WHERE DonHangID = @DonHangID

                    COMMIT TRANSACTION
                    PRINT N'Đặt hàng thành công. Đã tạo DonHangID: ' + CAST(@DonHangID AS NVARCHAR)
                END TRY

                BEGIN CATCH
                    ROLLBACK TRANSACTION
                    DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE()
                    RAISERROR(@ErrorMsg, 16, 1)
                END CATCH
            END
        `;

        // 3. Thực thi Stored Procedure như bạn yêu cầu (ID=1, SL=2, Giá=120000)
        console.log("Đang gọi Stored Procedure: Mua sách ID 1, số lượng 2...");
        
        const request = new sql.Request();
        request.input('KhachHangID', sql.Int, 1);
        request.input('SachID', sql.Int, 1);
        request.input('SoLuong', sql.Int, 2);
        request.input('GiaBan', sql.Decimal(18,0), 120000);
        
        await request.execute('sp_MuaSach');
        
        console.log("✅ Transaction đặt hàng và trừ kho hoàn thành!");
        
        // 4. Kiểm tra dữ liệu sau khi chạy
        const result = await sql.query`SELECT SachID, TenSach, SoLuongTon FROM Sach WHERE SachID = 1`;
        console.log("-> Kết quả dữ liệu:");
        console.table(result.recordset);

        process.exit(0);

    } catch (err) {
        console.error("❌ Lỗi hệ thống:", err.message);
        process.exit(1);
    }
};

runSP();
