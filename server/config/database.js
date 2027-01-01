const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '../../.env') });
const { Pool, types } = require('pg');

// Return NUMERIC/DECIMAL as JS number (matches mssql behavior)
types.setTypeParser(1700, (val) => (val === null ? null : parseFloat(val)));
// Return BIGINT (e.g. COUNT(*)) as JS integer (matches mssql behavior)
types.setTypeParser(20, (val) => (val === null ? null : parseInt(val, 10)));
// Return DATE as exact 'YYYY-MM-DD' string (prevents IST/UTC midnight shifts)
types.setTypeParser(1082, (val) => val);

const useDatabaseUrl = Boolean(process.env.DATABASE_URL);
const config = useDatabaseUrl
    ? {
        connectionString: process.env.DATABASE_URL,
        ssl: process.env.PGSSL === 'false' ? false : { rejectUnauthorized: false },
        max: 10,
        idleTimeoutMillis: 30000,
        connectionTimeoutMillis: 10000
    }
    : {
        host: process.env.PGHOST || 'localhost',
        port: parseInt(process.env.PGPORT || '5432', 10),
        database: process.env.PGDATABASE || 'AccSmartDB',
        user: process.env.PGUSER || 'postgres',
        password: process.env.PGPASSWORD,
        ssl: process.env.PGSSL === 'true' ? { rejectUnauthorized: false } : false,
        max: 10,
        idleTimeoutMillis: 30000,
        connectionTimeoutMillis: 5000
    };

let pool = null;

function toBool(value, defaultValue = false) {
    if (value === undefined || value === null) return defaultValue;
    if (typeof value === 'boolean') return value;
    if (typeof value === 'number') return value !== 0;
    if (typeof value === 'string') {
        const lower = value.trim().toLowerCase();
        if (lower === 'true' || lower === '1' || lower === 'yes') return true;
        if (lower === 'false' || lower === '0' || lower === '') return false;
    }
    return Boolean(value);
}

async function connectDB() {
    try {
        if (!pool) {
            pool = new Pool(config);
            pool.on('error', (err) => {
                console.error('Unexpected PostgreSQL pool error:', err.message);
            });
        }
        await pool.query('SELECT 1');
        console.log('✅ Connected to PostgreSQL successfully!');
        console.log(`   Host: ${config.host}:${config.port}`);
        console.log(`   Database: ${config.database}`);
        console.log(`   User: ${config.user}`);
        return pool;
    } catch (err) {
        console.error('❌ Database connection failed:');
        console.error(`   Error: ${err.message}`);
        if (err.code === '28P01') {
            console.error('   Please check PostgreSQL username and password in .env');
        }
        if (err.code === 'ECONNREFUSED') {
            console.error('   Please check that the PostgreSQL service is running');
        }
        if (err.code === '3D000') {
            console.error(`   Database "${config.database}" does not exist`);
        }
        throw err;
    }
}

function getPool() {
    if (!pool) {
        pool = new Pool(config);
        pool.on('error', (err) => {
            console.error('Unexpected PostgreSQL pool error:', err.message);
        });
    }
    return pool;
}

async function query(text, params) {
    return getPool().query(text, params);
}

module.exports = { connectDB, getPool, query, toBool };
