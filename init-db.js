const { sql, connectDB } = require('./config/db.config');
require('dotenv').config();

const initDB = async () => {
    try {
        await connectDB();
        
        console.log("Creating table 'SachOnline'...");
        await sql.query(`
            IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'SachOnline')
            BEGIN
                CREATE TABLE SachOnline (
                    id INT PRIMARY KEY IDENTITY(1,1),
                    ten NVARCHAR(255) NOT NULL,
                    tac_gia NVARCHAR(255),
                    danh_muc NVARCHAR(255),
                    gia DECIMAL(18, 0),
                    image_url NVARCHAR(MAX),
                    stats_likes INT DEFAULT 0,
                    stats_heart INT DEFAULT 0,
                    stats_sold INT DEFAULT 0
                );
                
                INSERT INTO SachOnline (ten, tac_gia, danh_muc, gia, image_url, stats_likes, stats_heart, stats_sold)
                VALUES 
                (N'SQL Cơ bản', N'Nguyễn Văn A', N'Lập trình', 100000, 'https://images.unsplash.com/photo-1512820790803-83ca734da794?q=80&w=1000&auto=format&fit=crop', 12500, 4200, 1200),
                (N'Lập trình Node.js', N'Trần Văn B', N'Lập trình', 150000, 'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?q=80&w=1000&auto=format&fit=crop', 9800, 3700, 950),
                (N'Truyện Kiều', N'Nguyễn Du', N'Tiểu thuyết', 80000, 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?q=80&w=1000&auto=format&fit=crop', 15100, 6100, 2000);
            END
        `);

        console.log("✅ Database initialized successfully (SachOnline table).");
        process.exit(0);
    } catch (err) {
        console.error("❌ Error initializing database:", err);
        process.exit(1);
    }
};

initDB();
