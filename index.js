const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const swaggerUi = require('swagger-ui-express');
const swaggerJsDoc = require('swagger-jsdoc');
const { connectDB } = require('./config/db.config');

// Load environment variables
dotenv.config();

const app = express();
const port = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.static('public')); // Serve static files

// --- Cấu hình Swagger ---
// ... (omitted for brevity in instruction, but keeping existing logic)
const swaggerOptions = {
    swaggerDefinition: {
        openapi: '3.0.0',
        info: {
            title: 'Hệ thống Quản lý Nhà Sách Online API',
            version: '1.0.0',
            description: 'Tài liệu API cho hệ thống Quản lý Nhà Sách Online',
            contact: {
                name: "Developer",
                email: "admin@example.com"
            }
        },
        servers: [
            {
                url: `http://localhost:${port}`,
                description: "Local Server"
            },
        ],
    },
    apis: ['./routes/*.js'], 
};

const swaggerDocs = swaggerJsDoc(swaggerOptions);
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerDocs));

// --- API Routes ---
app.use('/api/books', require('./routes/book.routes'));
app.use('/api/auth', require('./routes/auth.routes'));
app.use('/api/cart', require('./routes/cart.routes'));

// --- Định nghĩa Route cơ bản ---
app.get('/api', (req, res) => {
    res.status(200).json({
        message: "Chào mừng bạn đến với API Quản lý Nhà Sách Online",
        documentation: `http://localhost:${port}/api-docs`
    });
});

// --- Khởi chạy Server và kết nối DB ---
const startApp = async () => {
    try {
        // Kết nối Database trước khi chạy server
        await connectDB();
        
        app.listen(port, () => {
            console.log(`🚀 Server đang chạy tại: http://localhost:${port}`);
            console.log(`📑 API Documentation: http://localhost:${port}/api-docs`);
        });
    } catch (error) {
        console.error("❌ Không thể khởi động ứng dụng:", error.message);
    }
};

startApp();
