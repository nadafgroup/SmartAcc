/**
 * Read-only import from SQL Server HP\HP2008R2:
 *   UNITED2526:    dbo.mst014 (Godowns), dbo.mst007 (Departments),
 *                  dbo.mst010_01 (ProductOpenings), dbo.mst016 (Transports)
 *   DssAgriMaster: dbo.mst018 (Narrations)
 */
require('dotenv').config();
const fs = require('fs');
const path = require('path');
const sql = require('mssql');
const { getPool } = require('../config/database');

const baseCfg = {
    user: process.env.MSSQL_USER || 'sa',
    password: process.env.MSSQL_PASSWORD || 'hpserver',
    server: process.env.MSSQL_SERVER || 'HP\\HP2008R2',
    options: { encrypt: false, trustServerCertificate: true, enableArithAbort: true }
};

const s = (v, max = 300) => (v == null ? '' : String(v).replace(/\s+/g, ' ').trim().slice(0, max));
const n = (v, d = 0) => { const x = Number(v); return Number.isFinite(x) ? x : d; };
const dt = (v) => {
    if (!v) return null;
    const d = new Date(v);
    return isNaN(d.getTime()) ? null : d.toISOString().slice(0, 10);
};
const stateLabel = (code) => {
    const map = { 27: 'MAHARASHTRA', 29: 'KARNATAKA', 24: 'GUJARAT', 33: 'TAMIL NADU', 32: 'KERALA', 28: 'ANDHRA PRADESH', 36: 'TELANGANA', 7: 'DELHI' };
    return map[Number(code)] || 'MAHARASHTRA';
};

async function run() {
    const pg = getPool();
    await pg.query(fs.readFileSync(path.join(__dirname, 'add-extra-masters.sql'), 'utf8'));
    console.log('✅ Schema verified: add-extra-masters.sql');

    const uPool = await new sql.ConnectionPool({ ...baseCfg, database: 'UNITED2526' }).connect();
    const mPool = await new sql.ConnectionPool({ ...baseCfg, database: 'DssAgriMaster' }).connect();

    // Default Firm / Branch / FY scope
    const firmId = (await pg.query('SELECT "FirmID" FROM "Firms" ORDER BY "FirmID" LIMIT 1')).rows[0]?.FirmID || null;
    const branchId = (await pg.query('SELECT "BranchID" FROM "Branches" ORDER BY "BranchID" LIMIT 1')).rows[0]?.BranchID || null;
    const fyId = (await pg.query('SELECT "FinancialYearID" FROM "FinancialYears" ORDER BY "FinancialYearID" LIMIT 1')).rows[0]?.FinancialYearID || null;

    // 1. Godowns (dbo.mst014)
    const gwnRows = (await uPool.request().query('SELECT * FROM dbo.mst014')).recordset;
    const gwnMap = new Map();
    for (const r of gwnRows) {
        const legacy = Number(r.gwn_code);
        const name = s(r.gwn_name, 100);
        if (!name) continue;
        const code = s(r.Gwn_alias || `G${legacy}`, 20);
        const place = Number(r.gwn_place_id) === 2 ? 'Outside Octroi' : 'Inside Octroi';
        const ex = await pg.query(`SELECT "GodownID" FROM "Godowns" WHERE "LegacyGwnCode"=$1 OR UPPER("GodownName")=UPPER($2) LIMIT 1`, [legacy, name]);
        let gId;
        if (ex.rows.length) {
            gId = ex.rows[0].GodownID;
            await pg.query(`
                UPDATE "Godowns" SET "LegacyGwnCode"=$2,"Alias"=$3,"GodownPlace"=$4,"Address"=$5,"City"=$6,"Pincode"=$7,"State"=$8,
                "Phone"=$9,"Mobile"=$10,"ContactPerson"=$11,"ShowForBank"=$12,"Location"=$13,"ModifiedDate"=NOW()
                WHERE "GodownID"=$1
            `, [gId, legacy, s(r.Gwn_alias, 20), place, s(r.gwn_address, 400), s(r.city, 100), s(r.pinCode, 12), stateLabel(r.state_code), s(r.gwn_phno, 100), s(r.gwn_mono, 100), s(r.gwn_contact_person, 120), Boolean(r.show_for_bank), s(r.city || r.gwn_address, 100)]);
        } else {
            const ins = await pg.query(`
                INSERT INTO "Godowns" ("GodownCode","GodownName","Location","IsDefault","IsActive","LegacyGwnCode","Alias","GodownPlace","Address","City","Pincode","State","Phone","Mobile","ContactPerson","ShowForBank")
                VALUES ($1,$2,$3,FALSE,TRUE,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14) RETURNING "GodownID"
            `, [code, name, s(r.city || r.gwn_address, 100), legacy, s(r.Gwn_alias, 20), place, s(r.gwn_address, 400), s(r.city, 100), s(r.pinCode, 12), stateLabel(r.state_code), s(r.gwn_phno, 100), s(r.gwn_mono, 100), s(r.gwn_contact_person, 120), Boolean(r.show_for_bank)]);
            gId = ins.rows[0].GodownID;
        }
        gwnMap.set(legacy, gId);
    }
    console.log(`✅ Godowns synced: ${gwnMap.size}`);

    // 2. Departments (dbo.mst007)
    const deptRows = (await uPool.request().query('SELECT * FROM dbo.mst007')).recordset;
    const deptMap = new Map();
    for (const r of deptRows) {
        const legacy = Number(r.mill_type_code);
        const name = s(r.mill_type_name, 120);
        if (!name) continue;
        const priceList = Number(r.price_id) === 2 ? 'Retail' : 'WholeSale';
        const gId = r.gwn_code ? (gwnMap.get(Number(r.gwn_code)) || null) : null;
        const res = await pg.query(`
            INSERT INTO "Departments" ("LegacyDeptCode","BillType","BillAlias","BillCopies","PriceList","BillFile","GodownID","IsSubsidyAllowed")
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8)
            ON CONFLICT ("LegacyDeptCode") DO UPDATE SET
                "BillType"=EXCLUDED."BillType","BillAlias"=EXCLUDED."BillAlias","BillCopies"=EXCLUDED."BillCopies",
                "PriceList"=EXCLUDED."PriceList","BillFile"=EXCLUDED."BillFile","GodownID"=EXCLUDED."GodownID",
                "IsSubsidyAllowed"=EXCLUDED."IsSubsidyAllowed","ModifiedDate"=NOW()
            RETURNING "DepartmentID"
        `, [legacy, name, s(r.bill_alias, 30), n(r.bill_copies, 3), priceList, s(r.bill_file, 300), gId, Boolean(r.issubcidy)]);
        deptMap.set(legacy, res.rows[0].DepartmentID);
    }
    console.log(`✅ Departments synced: ${deptMap.size}`);

    // 3. Transports (dbo.mst016)
    const trRows = (await uPool.request().query('SELECT * FROM dbo.mst016')).recordset;
    let trCount = 0;
    for (const r of trRows) {
        const legacy = Number(r.trans_code);
        const name = s(r.trans_name, 240);
        if (!name) continue;
        await pg.query(`
            INSERT INTO "Transports" ("LegacyTransCode","TransportName","Address","ContactNo","Narration")
            VALUES ($1,$2,$3,$4,$5)
            ON CONFLICT ("LegacyTransCode") DO UPDATE SET
                "TransportName"=EXCLUDED."TransportName","Address"=EXCLUDED."Address",
                "ContactNo"=EXCLUDED."ContactNo","Narration"=EXCLUDED."Narration","ModifiedDate"=NOW()
        `, [legacy, name, s(r.trans_address, 300), s(r.trans_phno, 100), s(r.trans_nar, 300)]);
        trCount++;
    }
    console.log(`✅ Transports synced: ${trCount}`);

    // 4. Narrations (DssAgriMaster.dbo.mst018)
    const narRows = (await mPool.request().query('SELECT * FROM dbo.mst018')).recordset;
    let narCount = 0;
    for (const r of narRows) {
        const legacy = Number(r.nar_code);
        const text = s(r.nar_name, 500);
        if (!text) continue;
        await pg.query(`
            INSERT INTO "Narrations" ("LegacyNarCode","NarrationText","NarrationTypeID")
            VALUES ($1,$2,$3)
            ON CONFLICT ("LegacyNarCode") DO UPDATE SET
                "NarrationText"=EXCLUDED."NarrationText","NarrationTypeID"=EXCLUDED."NarrationTypeID","ModifiedDate"=NOW()
        `, [legacy, text, r.nar_type_id != null ? Number(r.nar_type_id) : null]);
        narCount++;
    }
    console.log(`✅ Narrations synced: ${narCount}`);

    // 5. Product Openings (dbo.mst010_01) — batched insert for speed
    const prodMap = new Map((await pg.query('SELECT "ProductID","LegacyProdCode" FROM "Products" WHERE "LegacyProdCode" IS NOT NULL')).rows.map(r => [Number(r.LegacyProdCode), r.ProductID]));
    const opRows = (await uPool.request().query('SELECT * FROM dbo.mst010_01')).recordset;
    const valid = opRows.filter(r => prodMap.has(Number(r.prod_code)) && r.Head_id);
    const client = await pg.connect();
    let opCount = 0;
    try {
        await client.query('BEGIN');
        const BATCH = 150;
        for (let i = 0; i < valid.length; i += BATCH) {
            const chunk = valid.slice(i, i + BATCH);
            const vals = [], params = [];
            chunk.forEach((r, idx) => {
                const b = idx * 17;
                vals.push(`(${Array.from({ length: 17 }, (_, j) => `$${b + j + 1}`).join(',')})`);
                const cftl = Number(r.CFTL) === 1 ? 'CF' : (Number(r.CFTL) === 2 ? 'TL' : '');
                params.push(
                    String(r.Head_id).trim(), firmId, branchId, fyId,
                    r.bill_type ? (deptMap.get(Number(r.bill_type)) || null) : null,
                    prodMap.get(Number(r.prod_code)),
                    r.gwn_code ? (gwnMap.get(Number(r.gwn_code)) || null) : null,
                    s(r.batch_no, 100), dt(r.mfd_date), dt(r.exp_date), cftl,
                    n(r.case_qty), n(r.Qty), n(r.Rate), n(r.Amount), n(r.mrp), n(r.sale_qty)
                );
            });
            await client.query(`
                INSERT INTO "ProductOpenings" (
                    "LegacyHeadId","FirmID","BranchID","FinancialYearID","DepartmentID","ProductID","GodownID",
                    "BatchNo","MfgDate","ExpiryDate","CFTL","Cases","Qty","Rate","Amount","MRP","SaleQty"
                ) VALUES ${vals.join(',')}
                ON CONFLICT ("LegacyHeadId") DO UPDATE SET
                    "DepartmentID"=EXCLUDED."DepartmentID","ProductID"=EXCLUDED."ProductID","GodownID"=EXCLUDED."GodownID",
                    "BatchNo"=EXCLUDED."BatchNo","MfgDate"=EXCLUDED."MfgDate","ExpiryDate"=EXCLUDED."ExpiryDate",
                    "CFTL"=EXCLUDED."CFTL","Cases"=EXCLUDED."Cases","Qty"=EXCLUDED."Qty","Rate"=EXCLUDED."Rate",
                    "Amount"=EXCLUDED."Amount","MRP"=EXCLUDED."MRP","SaleQty"=EXCLUDED."SaleQty","ModifiedDate"=NOW()
            `, params);
            opCount += chunk.length;
        }
        await client.query('COMMIT');
    } catch (e) { await client.query('ROLLBACK'); throw e; } finally { client.release(); }
    console.log(`✅ ProductOpenings synced: ${opCount}`);

    const summary = {};
    for (const t of ['Godowns', 'Departments', 'ProductOpenings', 'Transports', 'Narrations']) {
        summary[t] = (await pg.query(`SELECT COUNT(*)::int AS cnt FROM "${t}"`)).rows[0].cnt;
    }
    const opTotal = (await pg.query(`SELECT COALESCE(SUM("Amount"),0)::numeric(16,2) AS tot FROM "ProductOpenings"`)).rows[0].tot;
    console.log('\n=== POSTGRESQL SUMMARY ===', summary, 'Total Opening Value:', opTotal);

    await uPool.close();
    await mPool.close();
    await pg.end();
}

run().catch(e => { console.error('IMPORT FAILED:', e); process.exit(1); });
