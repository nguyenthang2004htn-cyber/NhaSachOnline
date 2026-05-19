const { sql, connectDB } = require('./config/db.config');
require('dotenv').config();

const checkSchema = async () => {
    try {
        await connectDB();
        const result = await sql.query(`
            SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
            FROM INFORMATION_SCHEMA.COLUMNS
            WHERE TABLE_NAME = 'Sach'
        `);
        console.log("Schema of Sach table:", result.recordset);
        process.exit(0);
    } catch (err) {
        console.error("Error:", err);
        process.exit(1);
    }
};

checkSchema();
