const fs = require('fs');
const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '../../.env') });
const sql = require('mssql');
const { Client } = require('pg');

const mssqlConfig = {
    user: process.env.MSSQL_USER || 'sa',
    password: process.env.MSSQL_PASSWORD,
    server: process.env.MSSQL_SERVER || 'HP\\HP2008R2',
    database: process.env.MSSQL_DATABASE || 'AccSmartDB',
    options: {
        encrypt: false,
        enableArithAbort: true,
        trustServerCertificate: true
    }
};

const pgConfig = {
    host: process.env.PGHOST || 'localhost',
    port: parseInt(process.env.PGPORT || '5432', 10),
    user: process.env.PGUSER || 'postgres',
    password: process.env.PGPASSWORD,
    database: process.env.PGDATABASE || 'AccSmartDB'
};

// FK-safe insertion order
const TABLES = [
    { name: 'States', pk: 'StateID' },
    { name: 'Districts', pk: 'DistrictID' },
    { name: 'Talukas', pk: 'TalukaID' },
    { name: 'Places', pk: 'PlaceID' },
    { name: 'Firms', pk: 'FirmID' },
    { name: 'Branches', pk: 'BranchID' },
    { name: 'FinancialYears', pk: 'FinancialYearID' },
    { name: 'PrimaryGroups', pk: 'PrimaryGroupID' },
    { name: 'AccountGroups', pk: 'GroupID' },
    { name: 'AccountInfo', pk: 'AccountID' },
    { name: 'opening_balance', pk: 'OpeningBalanceID' },
    { name: 'Products', pk: 'ProductID' },
    { name: 'Users', pk: 'UserID' }
];

async function ensureDatabaseExists() {
    const adminClient = new Client({
        host: pgConfig.host,
        port: pgConfig.port,
        user: pgConfig.user,
        password: pgConfig.password,
        database: 'postgres'
    });
    await adminClient.connect();
    try {
        const res = await adminClient.query(
            'SELECT 1 FROM pg_database WHERE datname = $1',
            [pgConfig.database]
        );
        if (res.rowCount === 0) {
            await adminClient.query(`CREATE DATABASE "${pgConfig.database}"`);
            console.log(`✅ Created PostgreSQL database "${pgConfig.database}"`);
        } else {
            console.log(`ℹ️ PostgreSQL database "${pgConfig.database}" already exists`);
        }
    } finally {
        await adminClient.end();
    }
}

async function migrate() {
    await ensureDatabaseExists();

    const mssqlPool = await sql.connect(mssqlConfig);
    const pgClient = new Client(pgConfig);
    await pgClient.connect();

    try {
        console.log('📐 Applying PostgreSQL schema...');
        const schemaSql = fs.readFileSync(path.join(__dirname, 'schema-postgres.sql'), 'utf8');
        await pgClient.query(schemaSql);
        console.log('✅ Schema applied successfully');

        // Read identity last_values from SQL Server
        const identRes = await mssqlPool.request().query(`
            SELECT t.name AS table_name, ic.last_value
            FROM sys.identity_columns ic
            JOIN sys.tables t ON ic.object_id = t.object_id
        `);
        const identMap = {};
        for (const row of identRes.recordset) {
            identMap[row.table_name] = row.last_value;
        }

        await pgClient.query('BEGIN');
        try {
            // Clear existing rows in reverse FK order so script is re-runnable
            for (const tbl of [...TABLES].reverse()) {
                await pgClient.query(`DELETE FROM "${tbl.name}"`);
            }

            const summary = [];
            for (const tbl of TABLES) {
                const srcRes = await mssqlPool.request().query(`SELECT * FROM [${tbl.name}]`);
                const rows = srcRes.recordset;

                if (rows.length > 0) {
                    const cols = Object.keys(rows[0]);
                    const colList = cols.map((c) => `"${c}"`).join(', ');
                    const placeholders = cols.map((_, i) => `$${i + 1}`).join(', ');
                    const insertSql = `INSERT INTO "${tbl.name}" (${colList}) OVERRIDING SYSTEM VALUE VALUES (${placeholders})`;

                    for (const row of rows) {
                        const values = cols.map((c) => row[c]);
                        await pgClient.query(insertSql, values);
                    }
                }

                // Sync identity sequence
                const pgCountRes = await pgClient.query(`SELECT COUNT(*)::int AS cnt, COALESCE(MAX("${tbl.pk}"), 0)::int AS max_id FROM "${tbl.name}"`);
                const pgCount = pgCountRes.rows[0].cnt;
                const maxId = Math.max(pgCountRes.rows[0].max_id, Number(identMap[tbl.name] || 0));
                if (maxId > 0) {
                    await pgClient.query(
                        `SELECT setval(pg_get_serial_sequence($1, $2), $3, true)`,
                        [`"${tbl.name}"`, tbl.pk, maxId]
                    );
                }

                summary.push({
                    table: tbl.name,
                    mssqlRows: rows.length,
                    pgRows: pgCount,
                    seqSetTo: maxId,
                    match: rows.length === pgCount
                });
            }

            await pgClient.query('COMMIT');
            console.log('\n📊 Migration Summary:');
            console.table(summary);

            const mismatches = summary.filter((s) => !s.match);
            if (mismatches.length > 0) {
                throw new Error(`Row count mismatch in tables: ${mismatches.map((m) => m.table).join(', ')}`);
            }
            console.log('✅ All 13 tables migrated with matching row counts!');
        } catch (err) {
            await pgClient.query('ROLLBACK');
            throw err;
        }
    } finally {
        await pgClient.end();
        await mssqlPool.close();
    }
}

migrate().catch((err) => {
    console.error('❌ Migration failed:', err);
    process.exit(1);
});
