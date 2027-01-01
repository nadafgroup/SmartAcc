const fs = require('fs');
const path = require('path');
const { getPool } = require('../config/database');

async function run() {
    const pool = getPool();
    try {
        console.log('📐 Applying accounting modules migration...');
        const sqlText = fs.readFileSync(path.join(__dirname, 'add-accounting-modules.sql'), 'utf8');
        await pool.query(sqlText);
        console.log('✅ Accounting module tables and seed Units/TaxRates ready.');

        // Ensure core accounting ledger accounts exist for double-entry posting
        const accountsRes = await pool.query(`SELECT "AccountID", "AccountCode", "AccountName" FROM "AccountInfo" ORDER BY "AccountID"`);
        const firmRes = await pool.query(`SELECT "FirmID" FROM "Firms" ORDER BY "FirmID" LIMIT 1`);
        const branchRes = await pool.query(`SELECT "BranchID" FROM "Branches" ORDER BY "BranchID" LIMIT 1`);
        const fyRes = await pool.query(`SELECT "FinancialYearID" FROM "FinancialYears" WHERE "IsCurrent" = TRUE LIMIT 1`);

        const firmId = firmRes.rows[0]?.FirmID || null;
        const branchId = branchRes.rows[0]?.BranchID || null;
        const fyId = fyRes.rows[0]?.FinancialYearID || null;

        // Seed 2 balanced sample vouchers only if Vouchers table is empty
        const vCount = (await pool.query(`SELECT COUNT(*) AS cnt FROM "Vouchers"`)).rows[0].cnt;
        if (vCount === 0 && accountsRes.rows.length >= 2) {
            const accA = accountsRes.rows[0];
            const accB = accountsRes.rows[1];
            const accC = accountsRes.rows[2] || accA;

            const client = await pool.connect();
            try {
                await client.query('BEGIN');

                // Sample Receipt Voucher
                const v1 = await client.query(`
                    INSERT INTO "Vouchers" (
                        "VoucherNo", "VoucherDate", "VoucherType", "FirmID", "BranchID", "FinancialYearID",
                        "ReferenceNo", "Narration", "TotalDebit", "TotalCredit", "Status", "CreatedBy"
                    ) VALUES ('RCPT-2026-0001', '2026-12-20', 'Receipt', $1, $2, $3, 'REF-101', 'Initial receipt entry (sample)', 25000, 25000, 'Posted', 'Admin')
                    RETURNING "VoucherID"
                `, [firmId, branchId, fyId]);
                await client.query(`
                    INSERT INTO "VoucherLines" ("VoucherID", "LineNo", "AccountID", "DebitAmount", "CreditAmount", "Narration")
                    VALUES ($1, 1, $2, 25000, 0, 'Cash/Bank received'), ($1, 2, $3, 0, 25000, 'Received from party')
                `, [v1.rows[0].VoucherID, accA.AccountID, accB.AccountID]);

                // Sample Payment Voucher
                const v2 = await client.query(`
                    INSERT INTO "Vouchers" (
                        "VoucherNo", "VoucherDate", "VoucherType", "FirmID", "BranchID", "FinancialYearID",
                        "ReferenceNo", "Narration", "TotalDebit", "TotalCredit", "Status", "CreatedBy"
                    ) VALUES ('PYMT-2026-0001', '2026-12-28', 'Payment', $1, $2, $3, 'REF-102', 'Office expense payment (sample)', 12500, 12500, 'Posted', 'Admin')
                    RETURNING "VoucherID"
                `, [firmId, branchId, fyId]);
                await client.query(`
                    INSERT INTO "VoucherLines" ("VoucherID", "LineNo", "AccountID", "DebitAmount", "CreditAmount", "Narration")
                    VALUES ($1, 1, $2, 12500, 0, 'Expense booked'), ($1, 2, $3, 0, 12500, 'Paid via cash/bank')
                `, [v2.rows[0].VoucherID, accC.AccountID, accA.AccountID]);

                await client.query('COMMIT');
                console.log('✅ Seeded 2 sample balanced vouchers (RCPT-2026-0001, PYMT-2026-0001).');
            } catch (e) {
                await client.query('ROLLBACK');
                throw e;
            } finally {
                client.release();
            }
        }

        // Verify all tables in PostgreSQL
        const tables = await pool.query(`
            SELECT table_name
            FROM information_schema.tables
            WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
            ORDER BY table_name
        `);
        console.log(`\n📊 Total PostgreSQL tables: ${tables.rows.length}`);
        for (const t of tables.rows) {
            const cnt = await pool.query(`SELECT COUNT(*) AS cnt FROM "${t.table_name}"`);
            console.log(`   - ${t.table_name.padEnd(22)} ${cnt.rows[0].cnt} rows`);
        }
    } finally {
        await pool.end();
    }
}

run().catch((err) => {
    console.error('❌ Migration failed:', err);
    process.exit(1);
});
