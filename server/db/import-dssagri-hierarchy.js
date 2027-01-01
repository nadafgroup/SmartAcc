/**
 * BizNex ERP — Import Chart of Accounts Hierarchy from SQL Server (HP\HP2008R2)
 *   DssAgriMaster.dbo.mst001 (29 rows) -> PostgreSQL "PrimaryGroups"
 *   UNITED2526.dbo.mst002    (32 rows) -> PostgreSQL "MainGroups" (FK -> PrimaryGroups)
 *   UNITED2526.dbo.mst003    (35 rows) -> PostgreSQL "AccountGroups" (FK -> MainGroups & PrimaryGroups)
 *   UNITED2526.dbo.mst011  (1658 rows) -> PostgreSQL "AccountInfo" (FK -> AccountGroups)
 *   + Auto-maps all GST & Accounting Configuration ledgers in "SystemConfig"
 *
 * Source SQL Server is accessed strictly READ-ONLY.
 */
require('dotenv').config();
const sql = require('mssql');
const { Pool } = require('pg');

const bsToNature = (mgBs, mgHead) => {
    const h = String(mgHead || '').toLowerCase();
    if (h.includes('asset')) return 'Assets';
    if (h.includes('liab')) return 'Liabilities';
    if (h.includes('expense')) return 'Expenses';
    if (h.includes('income')) return 'Income';
    const bs = Number(mgBs || 0);
    if (bs === 1) return 'Assets';
    if (bs === 2) return 'Liabilities';
    if (bs === 3 || bs === 4) return 'Income/Expense';
    return 'Assets';
};

(async () => {
    const msPool = await sql.connect({
        server: 'localhost',
        options: { instanceName: 'HP2008R2', encrypt: false, trustServerCertificate: true, enableArithAbort: true },
        user: process.env.MSSQL_USER || 'sa',
        password: process.env.MSSQL_PASSWORD,
        database: process.env.MSSQL_DATABASE || 'UNITED2526',
        connectionTimeout: 10000, requestTimeout: 30000
    });
    const pgPool = new Pool();
    const pg = await pgPool.connect();

    try {
        // 1. Ensure PostgreSQL schema columns & MainGroups table exist
        await pg.query(`
            ALTER TABLE "PrimaryGroups" ADD COLUMN IF NOT EXISTS "LegacyMgCode" INT;
            ALTER TABLE "PrimaryGroups" ADD COLUMN IF NOT EXISTS "MgType"       INT;
            ALTER TABLE "PrimaryGroups" ADD COLUMN IF NOT EXISTS "MgHead"       VARCHAR(60);
            ALTER TABLE "PrimaryGroups" ADD COLUMN IF NOT EXISTS "MgBS"         INT;
            ALTER TABLE "PrimaryGroups" ADD COLUMN IF NOT EXISTS "TallyName"    VARCHAR(80);

            CREATE TABLE IF NOT EXISTS "MainGroups" (
                "MainGroupID"     SERIAL PRIMARY KEY,
                "LegacyGrpCode"   INT UNIQUE,
                "MainGroupCode"   VARCHAR(30) NOT NULL UNIQUE,
                "MainGroupName"   VARCHAR(120) NOT NULL,
                "PrimaryGroupID"  INT REFERENCES "PrimaryGroups"("PrimaryGroupID"),
                "SrNo"            INT NOT NULL DEFAULT 0,
                "IsActive"        BOOLEAN NOT NULL DEFAULT TRUE,
                "CreatedBy"       VARCHAR(100) DEFAULT 'SQL Import',
                "CreatedDate"     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                "ModifiedDate"    TIMESTAMPTZ NOT NULL DEFAULT NOW()
            );

            ALTER TABLE "AccountGroups" ADD COLUMN IF NOT EXISTS "LegacySgCode" INT;
            ALTER TABLE "AccountGroups" ADD COLUMN IF NOT EXISTS "MainGroupID"  INT REFERENCES "MainGroups"("MainGroupID");
            ALTER TABLE "AccountGroups" ADD COLUMN IF NOT EXISTS "SrNo"         INT NOT NULL DEFAULT 0;
            ALTER TABLE "AccountGroups" ADD COLUMN IF NOT EXISTS "ShowInList"   BOOLEAN NOT NULL DEFAULT TRUE;

            ALTER TABLE "AccountInfo" ADD COLUMN IF NOT EXISTS "LegacyAccID"     INT;
            ALTER TABLE "AccountInfo" ADD COLUMN IF NOT EXISTS "LegacyAccCode"   VARCHAR(60);
            ALTER TABLE "AccountInfo" ADD COLUMN IF NOT EXISTS "CreditLimit"     NUMERIC(18,2) NOT NULL DEFAULT 0;
            ALTER TABLE "AccountInfo" ADD COLUMN IF NOT EXISTS "CreditLimitDays" INT NOT NULL DEFAULT 0;
            ALTER TABLE "AccountInfo" ADD COLUMN IF NOT EXISTS "GSTRegType"      VARCHAR(30);
            ALTER TABLE "AccountInfo" ADD COLUMN IF NOT EXISTS "PartyType"       VARCHAR(30);
            ALTER TABLE "AccountInfo" ADD COLUMN IF NOT EXISTS "HSNCode"         VARCHAR(30);
            ALTER TABLE "AccountInfo" ADD COLUMN IF NOT EXISTS "TCSApplicable"   BOOLEAN NOT NULL DEFAULT FALSE;
            ALTER TABLE "AccountInfo" ADD COLUMN IF NOT EXISTS "TDS194Q"         BOOLEAN NOT NULL DEFAULT FALSE;

            DO $$
            BEGIN
                IF EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'fn_audit_trail') THEN
                    DROP TRIGGER IF EXISTS trg_audit_MainGroups ON "MainGroups";
                    CREATE TRIGGER trg_audit_MainGroups
                        AFTER INSERT OR UPDATE OR DELETE ON "MainGroups"
                        FOR EACH ROW EXECUTE FUNCTION fn_audit_trail();
                END IF;
            END $$;
        `);

        // 2. Fetch all 4 tables from SQL Server (READ-ONLY)
        const m1 = (await msPool.request().query(`SELECT * FROM DssAgriMaster.dbo.mst001 ORDER BY mg_code`)).recordset;
        const m2 = (await msPool.request().query(`SELECT * FROM UNITED2526.dbo.mst002 ORDER BY grp_code`)).recordset;
        const m3 = (await msPool.request().query(`SELECT * FROM UNITED2526.dbo.mst003 ORDER BY sg_code`)).recordset;
        const m11 = (await msPool.request().query(`SELECT * FROM UNITED2526.dbo.mst011 ORDER BY accId`)).recordset;

        await pg.query('BEGIN');

        // 3. Import mst001 -> PrimaryGroups
        const mgToPgId = new Map();
        for (const r of m1) {
            const code = `MG${String(r.mg_code).padStart(3, '0')}`;
            const nature = bsToNature(r.mg_bs, r.mg_head);
            const gType = r.mg_head || nature;
            const exist = await pg.query(
                `SELECT "PrimaryGroupID" FROM "PrimaryGroups" WHERE "LegacyMgCode" = $1 OR "PrimaryGroupCode" = $2 OR LOWER("PrimaryGroupName") = LOWER($3) LIMIT 1`,
                [r.mg_code, code, r.mg_name.trim()]
            );
            let pgId;
            if (exist.rows.length) {
                pgId = exist.rows[0].PrimaryGroupID;
                await pg.query(`
                    UPDATE "PrimaryGroups"
                    SET "PrimaryGroupName" = $2, "GroupType" = $3, "NatureOfAccount" = $4,
                        "LegacyMgCode" = $5, "MgType" = $6, "MgHead" = $7, "MgBS" = $8,
                        "TallyName" = $9, "IsActive" = TRUE, "ModifiedDate" = NOW()
                    WHERE "PrimaryGroupID" = $1
                `, [pgId, r.mg_name.trim(), gType, nature, r.mg_code, r.mg_type, r.mg_head, Number(r.mg_bs || 0), r.tallyName]);
            } else {
                const ins = await pg.query(`
                    INSERT INTO "PrimaryGroups" (
                        "PrimaryGroupCode", "PrimaryGroupName", "GroupType", "NatureOfAccount",
                        "IsActive", "IsConfirmed", "LegacyMgCode", "MgType", "MgHead", "MgBS", "TallyName", "CreatedBy"
                    ) VALUES ($1,$2,$3,$4,TRUE,TRUE,$5,$6,$7,$8,$9,'SQL Import')
                    RETURNING "PrimaryGroupID"
                `, [code, r.mg_name.trim(), gType, nature, r.mg_code, r.mg_type, r.mg_head, Number(r.mg_bs || 0), r.tallyName]);
                pgId = ins.rows[0].PrimaryGroupID;
            }
            mgToPgId.set(r.mg_code, pgId);
        }
        // Legacy aliases in mst002: 100 -> Current Assets (28), 200 -> Current Liabilities (29)
        if (mgToPgId.has(28)) mgToPgId.set(100, mgToPgId.get(28));
        if (mgToPgId.has(29)) mgToPgId.set(200, mgToPgId.get(29));
        console.log(`Imported mst001 -> PrimaryGroups: ${m1.length}`);

        // 4. Import mst002 -> MainGroups
        const grpToMainId = new Map();
        const grpToPgId = new Map();
        for (const r of m2) {
            const code = `GRP${String(r.grp_code).padStart(3, '0')}`;
            const pgId = mgToPgId.get(r.mg_code) || null;
            const up = await pg.query(`
                INSERT INTO "MainGroups" ("LegacyGrpCode", "MainGroupCode", "MainGroupName", "PrimaryGroupID", "SrNo", "IsActive", "ModifiedDate")
                VALUES ($1,$2,$3,$4,$5,TRUE,NOW())
                ON CONFLICT ("LegacyGrpCode") DO UPDATE SET
                    "MainGroupName" = EXCLUDED."MainGroupName",
                    "PrimaryGroupID" = EXCLUDED."PrimaryGroupID",
                    "SrNo" = EXCLUDED."SrNo",
                    "ModifiedDate" = NOW()
                RETURNING "MainGroupID"
            `, [r.grp_code, code, r.grp_name.trim(), pgId, Number(r.Sr_no || 0)]);
            grpToMainId.set(r.grp_code, up.rows[0].MainGroupID);
            grpToPgId.set(r.grp_code, pgId);
        }
        console.log(`Imported mst002 -> MainGroups: ${m2.length}`);

        // 5. Import mst003 -> AccountGroups (keeping FK to both MainGroups & PrimaryGroups!)
        const sgToGroupId = new Map();
        for (const r of m3) {
            const code = `SG${String(r.sg_code).padStart(3, '0')}`;
            const mainId = grpToMainId.get(r.grp_code) || null;
            const pgId = grpToPgId.get(r.grp_code) || null;
            const exist = await pg.query(
                `SELECT "GroupID" FROM "AccountGroups" WHERE "LegacySgCode" = $1 OR "GroupCode" = $2 OR LOWER("GroupName") = LOWER($3) LIMIT 1`,
                [r.sg_code, code, r.sg_name.trim()]
            );
            let gid;
            if (exist.rows.length) {
                gid = exist.rows[0].GroupID;
                await pg.query(`
                    UPDATE "AccountGroups"
                    SET "GroupName" = $2, "MainGroupID" = $3, "ParentGroupID" = $4,
                        "LegacySgCode" = $5, "SrNo" = $6, "ShowInList" = $7, "IsActive" = TRUE, "ModifiedDate" = NOW()
                    WHERE "GroupID" = $1
                `, [gid, r.sg_name.trim(), mainId, pgId, r.sg_code, Number(r.sr_no || 0), Number(r.show) !== 0]);
            } else {
                const pgMeta = pgId ? (await pg.query(`SELECT "GroupType", "NatureOfAccount" FROM "PrimaryGroups" WHERE "PrimaryGroupID" = $1`, [pgId])).rows[0] : null;
                const gType = pgMeta?.GroupType || 'General';
                const nature = pgMeta?.NatureOfAccount || 'Assets';
                const ins = await pg.query(`
                    INSERT INTO "AccountGroups" (
                        "GroupCode", "GroupName", "MainGroupID", "ParentGroupID",
                        "GroupType", "NatureOfAccount",
                        "LegacySgCode", "SrNo", "ShowInList", "IsActive", "CreatedBy"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,TRUE,'SQL Import')
                    RETURNING "GroupID"
                `, [code, r.sg_name.trim(), mainId, pgId, gType, nature, r.sg_code, Number(r.sr_no || 0), Number(r.show) !== 0]);
                gid = ins.rows[0].GroupID;
            }
            sgToGroupId.set(r.sg_code, gid);
        }
        console.log(`Imported mst003 -> AccountGroups: ${m3.length}`);

        // 6. Import mst011 -> AccountInfo (1,658 ledgers — preserving existing 5 demo rows!)
        let inserted = 0, updated = 0;
        const defaultGroupId = sgToGroupId.values().next().value;
        for (const r of m11) {
            const name = String(r.Acc_name || '').trim();
            if (!name) continue;
            const accCode = `ACC${String(r.accId).padStart(5, '0')}`;
            const gid = sgToGroupId.get(r.sg_code) || defaultGroupId;
            const exist = await pg.query(
                `SELECT "AccountID" FROM "AccountInfo" WHERE "LegacyAccID" = $1 OR "LegacyAccCode" = $2 OR "AccountCode" = $3 LIMIT 1`,
                [r.accId, String(r.acc_code || ''), accCode]
            );
            if (exist.rows.length) {
                await pg.query(`
                    UPDATE "AccountInfo" SET
                        "AccountName" = $2, "GroupID" = $3, "GSTIN" = COALESCE(NULLIF($4, ''), "GSTIN"),
                        "CreditLimit" = $5, "CreditLimitDays" = $6, "GSTRegType" = $7,
                        "PartyType" = $8, "HSNCode" = $9, "TCSApplicable" = $10, "TDS194Q" = $11,
                        "LegacyAccID" = $12, "LegacyAccCode" = $13, "ModifiedDate" = NOW()
                    WHERE "AccountID" = $1
                `, [
                    exist.rows[0].AccountID, name, gid, String(r.acc_gstn || '').trim(),
                    Number(r.credit_limit || 0), Number(r.credit_limit_days || 0),
                    String(r.GSTUR || '').trim() || null, String(r.Party_Type || '').trim() || null,
                    String(r.acc_hsn || '').trim() || null, Boolean(r.tcsApplicable), Boolean(r.TDS_194Q),
                    r.accId, String(r.acc_code || '')
                ]);
                updated++;
            } else {
                await pg.query(`
                    INSERT INTO "AccountInfo" (
                        "AccountCode", "AccountName", "GroupID", "GSTIN",
                        "CreditLimit", "CreditLimitDays", "GSTRegType", "PartyType",
                        "HSNCode", "TCSApplicable", "TDS194Q", "OpeningBalance", "BalanceType",
                        "IsActive", "LegacyAccID", "LegacyAccCode", "CreatedBy"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,0,'Dr',TRUE,$12,$13,'SQL Import')
                `, [
                    accCode, name, gid, String(r.acc_gstn || '').trim(),
                    Number(r.credit_limit || 0), Number(r.credit_limit_days || 0),
                    String(r.GSTUR || '').trim() || null, String(r.Party_Type || '').trim() || null,
                    String(r.acc_hsn || '').trim() || null, Boolean(r.tcsApplicable), Boolean(r.TDS_194Q),
                    r.accId, String(r.acc_code || '')
                ]);
                inserted++;
            }
        }
        console.log(`Imported mst011 -> AccountInfo: inserted=${inserted}, updated=${updated}`);

        // 7. Auto-map GST & Accounting Configuration ledgers in SystemConfig!
        const findAcc = async (patterns) => {
            for (const p of patterns) {
                const res = await pg.query(`SELECT "AccountID", "AccountName" FROM "AccountInfo" WHERE LOWER("AccountName") = LOWER($1) LIMIT 1`, [p]);
                if (res.rows.length) return res.rows[0];
            }
            for (const p of patterns) {
                const res = await pg.query(`SELECT "AccountID", "AccountName" FROM "AccountInfo" WHERE LOWER("AccountName") LIKE LOWER($1) ORDER BY LENGTH("AccountName") LIMIT 1`, [`%${p}%`]);
                if (res.rows.length) return res.rows[0];
            }
            return null;
        };

        const mapSpec = [
            ['SGSTAccountID',             ['S G S T', 'SGST']],
            ['CGSTAccountID',             ['C G S T', 'CGST']],
            ['IGSTAccountID',             ['I G S T', 'IGST']],
            ['SGSTRCMAccountID',          ['S G S T Output RCM', 'SGST Output RCM']],
            ['CGSTRCMAccountID',          ['C G S T Output RCM', 'CGST Output RCM']],
            ['IGSTRCMAccountID',          ['I G S T Output RCM', 'IGST Output RCM']],
            ['GSTInputRCMAccountID',      ['G S T Input RCM', 'GST Input RCM']],
            ['CessAccountID',             ['CESS ACCOUNT', 'Cess']],
            ['RoundOffAccountID',         ['Round Off']],
            ['PurDebitNoteAccountID',     ['Purchase Debit Note']],
            ['PurRebateAccountID',        ['Rebet On Purchase', 'Rebate On Purchase']],
            ['PurPFAccountID',            ['P & F Chargers On Purchase', 'P & F Charges On Purchase']],
            ['PurFreightAccountID',       ['Freight On Purchase']],
            ['PurTCSReceivableAccountID', ['T C S Receivable Account', 'TCS Receivable']],
            ['PurTDSPayableAccountID',    ['T D S Payable Account', 'TDS Payable']],
            ['SalDebitNoteAccountID',     ['Sales Debit Note']],
            ['SalRebateAccountID',        ['Rebet On Sales', 'Rebate On Sales']],
            ['SalPFAccountID',            ['P & F Charges On Sale']],
            ['SalFreightAccountID',       ['Freight On Sale']],
            ['SalTCSPayableAccountID',    ['T C S Payable Account', 'TCS Payable']]
        ];

        const mapped = [];
        for (const [col, pats] of mapSpec) {
            const acc = await findAcc(pats);
            if (acc) {
                await pg.query(`UPDATE "SystemConfig" SET "${col}" = $1, "ModifiedDate" = NOW() WHERE "ConfigID" = 1`, [acc.AccountID]);
                mapped.push(`${col} -> ${acc.AccountName} (#${acc.AccountID})`);
            }
        }
        console.log(`\nAuto-mapped ${mapped.length}/${mapSpec.length} GST & Accounting Config ledgers:`);
        for (const m of mapped) console.log('  ✓', m);

        await pg.query('COMMIT');
        console.log('\n✅ FULL HIERARCHY IMPORT COMPLETE!');
    } catch (err) {
        await pg.query('ROLLBACK');
        console.error('❌ IMPORT FAILED (rolled back):', err.message);
        process.exitCode = 1;
    } finally {
        pg.release();
        await pgPool.end();
        await msPool.close();
    }
})();
