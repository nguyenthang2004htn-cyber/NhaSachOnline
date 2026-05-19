const { sql, connectDB } = require('./config/db.config');
require('dotenv').config();
const fs = require('fs');

const checkTables = async () => {
    try {
        await connectDB();
        const result = await sql.query(`SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE'`);
        fs.writeFileSync('tables.json', JSON.stringify(result.recordset, null, 2));
        console.log("Tables written to tables.json");
        process.exit(0);
    } catch (err) {
        console.error("Error:", err);
        process.exit(1);
    }
};

checkTables();
