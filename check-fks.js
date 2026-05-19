const { sql, connectDB } = require('./config/db.config');
require('dotenv').config();
const fs = require('fs');

const checkFKs = async () => {
    try {
        await connectDB();
        const result = await sql.query(`
            SELECT 
                fk.name AS ForeignKeyName,
                tp.name AS ParentTable,
                cp.name AS ParentColumn,
                tr.name AS ReferencedTable,
                cr.name AS ReferencedColumn
            FROM 
                sys.foreign_keys fk
            INNER JOIN 
                sys.tables tp ON fk.parent_object_id = tp.object_id
            INNER JOIN 
                sys.tables tr ON fk.referenced_object_id = tr.object_id
            INNER JOIN 
                sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
            INNER JOIN 
                sys.columns cp ON fkc.parent_column_id = cp.column_id AND fkc.parent_object_id = cp.object_id
            INNER JOIN 
                sys.columns cr ON fkc.referenced_column_id = cr.column_id AND fkc.referenced_object_id = cr.object_id
        `);
        fs.writeFileSync('fks.json', JSON.stringify(result.recordset, null, 2));
        console.log("FKs written to fks.json");
        process.exit(0);
    } catch (err) {
        console.error("Error:", err);
        process.exit(1);
    }
};

checkFKs();
