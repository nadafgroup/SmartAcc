/**
 * Read-only import from SQL Server HP\HP2008R2 (UNITED2526) -> PostgreSQL AccSmartDB.
 * Imports: dbo.hsn, dbo.mst012, dbo.mst013, dbo.mst015, dbo.mst019, dbo.mst009, dbo.mst009_01, dbo.mst010.
 * Safe & idempotent (re-runnable via UNIQUE keys / UPSERT).
 */
require('dotenv').config();
const fs = require('fs');
const path = require('path');
const sql = require('mssql');
const { getPool } = require('../config/database');

const mssqlCfg = {
    user: process.env.MSSQL_USER || 'sa',
    password: process.env.MSSQL_PASSWORD || 'hpserver',
    server: process.env.MSSQL_SERVER || 'HP\\HP2008R2',
    database: process.env.MSSQL_DATABASE || 'UNITED2526',
    options: { encrypt: false, trustServerCertificate: true, enableArithAbort: true }
};

const s = (v, max = 250) => (v == null ? '' : String(v).replace(/\s+/g, ' ').trim().slice(0, max));
const n = (v, d = 0) => { const x = Number(v); return Number.isFinite(x) ? x : d; };

async function run() {
    const pg = getPool();
    const schemaSql = fs.readFileSync(path.join(__dirname, 'add-product-catalog-hsn.sql'), 'utf8');
    await pg.query(schemaSql);
    console.log('✅ Schema verified: add-product-catalog-hsn.sql');

    const ms = await sql.connect(mssqlCfg);
    console.log(`✅ Connected read-only to SQL Server ${mssqlCfg.server} / ${mssqlCfg.database}`);

    // 1. HSN / SAC Master (dbo.hsn)
    const hsnRows = (await ms.request().query('SELECT * FROM dbo.hsn')).recordset;
    let hsnCount = 0;
    const hsnMap = new Map();
    for (const r of hsnRows) {
        const code = s(r.hsncode, 20);
        if (!code) continue;
        const gst = n(r.gst);
        const sgst = n(r.sgst, gst / 2);
        const cgst = n(r.cgst, gst / 2);
        const igst = n(r.igst, gst);
        const cgstRate = n(r.cmp_gst);
        await pg.query(`
            INSERT INTO "HsnMaster" ("HSNCode","Description","GSTRate","SGSTRate","CGSTRate","IGSTRate","CompGSTRate","CompSGSTRate","CompCGSTRate","CompIGSTRate")
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)
            ON CONFLICT ("HSNCode") DO UPDATE SET
                "Description"=EXCLUDED."Description","GSTRate"=EXCLUDED."GSTRate",
                "SGSTRate"=EXCLUDED."SGSTRate","CGSTRate"=EXCLUDED."CGSTRate","IGSTRate"=EXCLUDED."IGSTRate",
                "CompGSTRate"=EXCLUDED."CompGSTRate","CompSGSTRate"=EXCLUDED."CompSGSTRate",
                "CompCGSTRate"=EXCLUDED."CompCGSTRate","CompIGSTRate"=EXCLUDED."CompIGSTRate",
                "ModifiedDate"=NOW()
        `, [code, s(r.description, 250), gst, sgst, cgst, igst, cgstRate, n(r.cmp_sgst), n(r.cmp_cgst), n(r.cmp_igst)]);
        hsnMap.set(code, gst);
        hsnCount++;
    }
    console.log(`✅ HsnMaster imported: ${hsnCount}`);

    // 2. Units (dbo.mst012)
    const unitRows = (await ms.request().query('SELECT * FROM dbo.mst012')).recordset;
    const unitMap = new Map(); // legacy unit_code -> { UnitID, UnitCode }
    for (const r of unitRows) {
        const uCode = s(r.unit_name, 20).toUpperCase();
        if (!uCode) continue;
        const legacy = Number(r.unit_code);
        const uqc = s(r.uqc, 50);
        const mfms = s(r.mfms_code, 50);
        const existing = await pg.query(`SELECT "UnitID" FROM "Units" WHERE "LegacyUnitCode" = $1 OR UPPER("UnitCode") = $2 LIMIT 1`, [legacy, uCode]);
        let unitId;
        if (existing.rows.length > 0) {
            unitId = existing.rows[0].UnitID;
            await pg.query(`UPDATE "Units" SET "UQC"=$2, "MFMSCode"=$3, "LegacyUnitCode"=$4, "ModifiedDate"=NOW() WHERE "UnitID"=$1`, [unitId, uqc, mfms, legacy]);
        } else {
            const ins = await pg.query(`
                INSERT INTO "Units" ("UnitCode","UnitName","DecimalPlaces","UQC","MFMSCode","LegacyUnitCode","IsActive")
                VALUES ($1,$2,2,$3,$4,$5,TRUE) RETURNING "UnitID"
            `, [uCode, uqc || uCode, uqc, mfms, legacy]);
            unitId = ins.rows[0].UnitID;
        }
        unitMap.set(legacy, { UnitID: unitId, UnitCode: uCode });
    }
    console.log(`✅ Units synced: ${unitMap.size}`);

    // 3. Manufacturers (dbo.mst013)
    const mfgRows = (await ms.request().query('SELECT * FROM dbo.mst013')).recordset;
    const mfgByName = new Map();
    const mfgByCode = new Map();
    let mfgCount = 0;
    for (const r of mfgRows) {
        const code = s(r.mfg_code, 50);
        const name = s(r.mfg_name, 240);
        if (!code || !name) continue;
        const res = await pg.query(`
            INSERT INTO "Manufacturers" ("MfgCode","MfgName","Alias","Address","Phone","Email","Website","MFMSCode")
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8)
            ON CONFLICT ("MfgCode") DO UPDATE SET
                "MfgName"=EXCLUDED."MfgName","Alias"=EXCLUDED."Alias","Address"=EXCLUDED."Address",
                "Phone"=EXCLUDED."Phone","Email"=EXCLUDED."Email","Website"=EXCLUDED."Website",
                "MFMSCode"=EXCLUDED."MFMSCode","ModifiedDate"=NOW()
            RETURNING "MfgID"
        `, [code, name, s(r.mgf_alias, 100), s(r.mfg_address, 300), s(r.mfg_phno, 100), s(r.mfg_email, 150), s(r.mfg_website, 150), s(r.mfms_code, 50)]);
        const id = res.rows[0].MfgID;
        mfgByCode.set(code.toUpperCase(), id);
        mfgByName.set(name.toUpperCase(), id);
        mfgCount++;
    }
    console.log(`✅ Manufacturers imported: ${mfgCount}`);

    // 4. Technical / Content Master (dbo.mst015)
    const techRows = (await ms.request().query('SELECT * FROM dbo.mst015')).recordset;
    const techByName = new Map();
    let techCount = 0;
    for (const r of techRows) {
        const name = s(r.count_name, 240);
        if (!name || name === '-') continue;
        const legacy = Number(r.count_code);
        const res = await pg.query(`
            INSERT INTO "ProductTechnicals" ("LegacyTechCode","TechName")
            VALUES ($1,$2)
            ON CONFLICT ("LegacyTechCode") DO UPDATE SET "TechName"=EXCLUDED."TechName","ModifiedDate"=NOW()
            RETURNING "TechID"
        `, [legacy, name]);
        techByName.set(name.toUpperCase(), res.rows[0].TechID);
        techCount++;
    }
    console.log(`✅ ProductTechnicals imported: ${techCount}`);

    // Build account lookup for linking ProductGroups GL accounts by name
    const accRows = (await pg.query('SELECT "AccountID","AccountName" FROM "AccountInfo"')).rows;
    const findAcc = (keywords) => {
        const hit = accRows.find(a => {
            const name = (a.AccountName || '').toLowerCase();
            return keywords.every(k => name.includes(k));
        });
        return hit ? hit.AccountID : null;
    };

    // 5. Product Groups (dbo.mst019)
    const grpRows = (await ms.request().query('SELECT * FROM dbo.mst019')).recordset;
    const grpMap = new Map(); // legacy grp_code -> { GroupID, GroupName, GSTRate, HSNCode }
    for (const r of grpRows) {
        const legacy = Number(r.grp_code);
        const name = s(r.grp_name, 120);
        if (!name) continue;
        const kw = name.toLowerCase();
        const slAcc = findAcc([kw, 'sale']) || findAcc([kw.replace(/s$/, ''), 'sale']);
        const purAcc = findAcc([kw, 'purchase']) || findAcc([kw.replace(/s$/, ''), 'purchase']);
        const tslAcc = findAcc([kw, 'trans', 'sale']) || findAcc([kw.replace(/s$/, ''), 'trans', 'sale']);
        const tpurAcc = findAcc([kw, 'trans', 'purchase']) || findAcc([kw.replace(/s$/, ''), 'trans', 'purchase']);
        const stkAcc = findAcc([kw, 'stock']) || findAcc([kw.replace(/s$/, ''), 'stock']);
        const hsn = s(r.hsn, 20);
        const gst = n(r.GST);
        const res = await pg.query(`
            INSERT INTO "ProductGroups" (
                "LegacyGrpCode","GroupName","Alias","SalesAccountID","PurchaseAccountID",
                "TrSalesAccountID","TrPurchaseAccountID","StockAccountID",
                "TrackCFTL","TrackBatchNo","TrackExpDate","GSTRate","CompGSTRate","HSNCode"
            )
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)
            ON CONFLICT ("LegacyGrpCode") DO UPDATE SET
                "GroupName"=EXCLUDED."GroupName","Alias"=EXCLUDED."Alias",
                "SalesAccountID"=COALESCE(EXCLUDED."SalesAccountID","ProductGroups"."SalesAccountID"),
                "PurchaseAccountID"=COALESCE(EXCLUDED."PurchaseAccountID","ProductGroups"."PurchaseAccountID"),
                "TrSalesAccountID"=COALESCE(EXCLUDED."TrSalesAccountID","ProductGroups"."TrSalesAccountID"),
                "TrPurchaseAccountID"=COALESCE(EXCLUDED."TrPurchaseAccountID","ProductGroups"."TrPurchaseAccountID"),
                "StockAccountID"=COALESCE(EXCLUDED."StockAccountID","ProductGroups"."StockAccountID"),
                "TrackCFTL"=EXCLUDED."TrackCFTL","TrackBatchNo"=EXCLUDED."TrackBatchNo","TrackExpDate"=EXCLUDED."TrackExpDate",
                "GSTRate"=EXCLUDED."GSTRate","CompGSTRate"=EXCLUDED."CompGSTRate","HSNCode"=EXCLUDED."HSNCode",
                "ModifiedDate"=NOW()
            RETURNING "GroupID"
        `, [legacy, name, s(r.grp_alias, 20), slAcc, purAcc, tslAcc, tpurAcc, stkAcc, Boolean(r.cftl), Boolean(r.batch_no), Boolean(r.exp_date), gst, n(r.cmp_gst), hsn]);
        grpMap.set(legacy, { GroupID: res.rows[0].GroupID, GroupName: name, GSTRate: gst, HSNCode: hsn });
    }
    console.log(`✅ ProductGroups imported: ${grpMap.size}`);

    // 6. Product Titles (dbo.mst009)
    const titleRows = (await ms.request().query('SELECT * FROM dbo.mst009')).recordset;
    const titleMap = new Map(); // legacy yarn_type_code -> { TitleID, TitleName, GroupID, GroupName, HSNCode, GSTRate }
    const client = await pg.connect();
    try {
        await client.query('BEGIN');
        for (const r of titleRows) {
            const legacy = Number(r.yarn_type_code);
            const name = s(r.yarn_type_name, 220);
            if (!name) continue;
            const grp = grpMap.get(Number(r.grp_code));
            const techName = s(r.tech_name, 240);
            const techId = techName ? (techByName.get(techName.toUpperCase()) || null) : null;
            const hsn = s(r.hsn, 20) || (grp?.HSNCode || '');
            const defaultGst = hsn && hsnMap.has(hsn) ? hsnMap.get(hsn) : (grp?.GSTRate || 0);
            const res = await client.query(`
                INSERT INTO "ProductTitles" (
                    "LegacyTitleCode","TitleName","GroupID","TechID","TechName","HSNCode",
                    "GSTRate","SGSTRate","CGSTRate","IGSTRate","VAT","OSTax","IsNegotiable"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)
                ON CONFLICT ("LegacyTitleCode") DO UPDATE SET
                    "TitleName"=EXCLUDED."TitleName","GroupID"=EXCLUDED."GroupID","TechID"=EXCLUDED."TechID",
                    "TechName"=EXCLUDED."TechName","HSNCode"=EXCLUDED."HSNCode",
                    "VAT"=EXCLUDED."VAT","OSTax"=EXCLUDED."OSTax","IsNegotiable"=EXCLUDED."IsNegotiable",
                    "ModifiedDate"=NOW()
                RETURNING "TitleID"
            `, [legacy, name, grp?.GroupID || null, techId, techName, hsn, defaultGst, defaultGst / 2, defaultGst / 2, defaultGst, n(r.stax), n(r.os_tax), Boolean(r.isNego)]);
            titleMap.set(legacy, { TitleID: res.rows[0].TitleID, TitleName: name, GroupID: grp?.GroupID || null, GroupName: grp?.GroupName || 'General', HSNCode: hsn, GSTRate: defaultGst });
        }
        await client.query('COMMIT');
    } catch (e) { await client.query('ROLLBACK'); throw e; } finally { client.release(); }
    console.log(`✅ ProductTitles imported: ${titleMap.size}`);

    // 7. GST Rate Item-Wise History (dbo.mst009_01)
    const gstRows = (await ms.request().query('SELECT * FROM dbo.mst009_01')).recordset;
    let gstCount = 0;
    const client2 = await pg.connect();
    try {
        await client2.query('BEGIN');
        for (const r of gstRows) {
            const t = titleMap.get(Number(r.yarn_type_code));
            if (!t || !r.eff_date) continue;
            const eff = new Date(r.eff_date).toISOString().slice(0, 10);
            const ur = Number(r.GSTUR || 0) === 1 ? 'Composition' : 'Regular';
            const gst = n(r.stax);
            const igst = n(r.os_tax, gst);
            const sgst = n(r.sgst, gst / 2);
            const cgst = n(r.cgst, gst / 2);
            await client2.query(`
                INSERT INTO "ProductTitleGstRates" ("TitleID","EffectiveDate","GSTUnderReg","GSTRate","IGSTRate","SGSTRate","CGSTRate","TaxType")
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8)
                ON CONFLICT ("TitleID","EffectiveDate","GSTUnderReg") DO UPDATE SET
                    "GSTRate"=EXCLUDED."GSTRate","IGSTRate"=EXCLUDED."IGSTRate",
                    "SGSTRate"=EXCLUDED."SGSTRate","CGSTRate"=EXCLUDED."CGSTRate","ModifiedDate"=NOW()
            `, [t.TitleID, eff, ur, gst, igst, sgst, cgst, n(r.taxtype)]);
            gstCount++;
        }
        // Sync latest Regular GST rate back onto ProductTitles
        await client2.query(`
            UPDATE "ProductTitles" pt SET
                "GSTRate" = latest."GSTRate",
                "IGSTRate" = latest."IGSTRate",
                "SGSTRate" = latest."SGSTRate",
                "CGSTRate" = latest."CGSTRate"
            FROM (
                SELECT DISTINCT ON ("TitleID") "TitleID","GSTRate","IGSTRate","SGSTRate","CGSTRate"
                FROM "ProductTitleGstRates"
                WHERE "GSTUnderReg" = 'Regular'
                ORDER BY "TitleID", "EffectiveDate" DESC
            ) latest
            WHERE pt."TitleID" = latest."TitleID"
        `);
        await client2.query('COMMIT');
    } catch (e) { await client2.query('ROLLBACK'); throw e; } finally { client2.release(); }
    console.log(`✅ ProductTitleGstRates imported & synced: ${gstCount}`);

    // Reload synced GSTRate + HSNCode for titles
    const syncedTitles = await pg.query('SELECT "TitleID","GSTRate","HSNCode" FROM "ProductTitles"');
    const titleLatestMap = new Map(syncedTitles.rows.map(r => [r.TitleID, r]));

    // 8. Products (dbo.mst010)
    const prodRows = (await ms.request().query('SELECT * FROM dbo.mst010')).recordset;
    let prodCount = 0;
    const client3 = await pg.connect();
    try {
        await client3.query('BEGIN');
        for (const r of prodRows) {
            const legacy = Number(r.prod_code);
            const t = titleMap.get(Number(r.yarn_type_id));
            if (!t) continue;
            const latest = titleLatestMap.get(t.TitleID);
            const mfgName = s(r.mfgr, 100);
            const mfgId = mfgName ? (mfgByName.get(mfgName.toUpperCase()) || mfgByCode.get(mfgName.toUpperCase()) || null) : null;
            const packUnit = unitMap.get(Number(r.unit_id_pack));
            const stockUnit = unitMap.get(Number(r.unit_id_stock));
            const packNum = n(r.pack, 1);
            const packStr = packNum > 0 ? `${Number.isInteger(packNum) ? packNum : packNum}${packUnit?.UnitCode || ''}` : '';
            const fullName = [
                t.TitleName,
                [packStr, mfgName].filter(Boolean).join('-')
            ].filter(Boolean).join(' ').slice(0, 195);
            const category = s(t.GroupName, 50);
            const prodCode = `P-${legacy}`;
            const orderOn = Number(r.Order_on) === 1 ? 'Unit' : 'Case';
            const hsn = s(latest?.HSNCode || t.HSNCode || '', 20);
            const gstRate = n(latest?.GSTRate ?? t.GSTRate ?? 0);
            const price = n(r.RL_Cash_rate) || n(r.RL_Credit_rate) || n(r.MRP) || n(r.Pur_rate) || 0;

            await client3.query(`
                INSERT INTO "Products" (
                    "ProductCode","ProductName","Category","Price","StockQuantity","IsActive","Remarks",
                    "LegacyProdCode","Alias","TitleID","GroupID","MfgID","HSNCode","GSTRate",
                    "PackUnitID","PackSize","StockUnitID","StockPack","CaseQty",
                    "OrderOn","OrderQty","MinResQty","PurchaseRate","MRP",
                    "WHCreditRate","WHCashRate","RLCreditRate","RLCashRate","MFMSId"
                )
                VALUES ($1,$2,$3,$4,0,TRUE,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22,$23,$24,$25,$26,$27)
                ON CONFLICT ("LegacyProdCode") WHERE "LegacyProdCode" IS NOT NULL DO UPDATE SET
                    "ProductName"=EXCLUDED."ProductName","Category"=EXCLUDED."Category",
                    "Alias"=EXCLUDED."Alias","TitleID"=EXCLUDED."TitleID","GroupID"=EXCLUDED."GroupID","MfgID"=EXCLUDED."MfgID",
                    "HSNCode"=EXCLUDED."HSNCode","GSTRate"=EXCLUDED."GSTRate",
                    "PackUnitID"=EXCLUDED."PackUnitID","PackSize"=EXCLUDED."PackSize",
                    "StockUnitID"=EXCLUDED."StockUnitID","StockPack"=EXCLUDED."StockPack","CaseQty"=EXCLUDED."CaseQty",
                    "OrderOn"=EXCLUDED."OrderOn","OrderQty"=EXCLUDED."OrderQty","MinResQty"=EXCLUDED."MinResQty",
                    "PurchaseRate"=EXCLUDED."PurchaseRate","MRP"=EXCLUDED."MRP",
                    "WHCreditRate"=EXCLUDED."WHCreditRate","WHCashRate"=EXCLUDED."WHCashRate",
                    "RLCreditRate"=EXCLUDED."RLCreditRate","RLCashRate"=EXCLUDED."RLCashRate",
                    "MFMSId"=EXCLUDED."MFMSId","UpdatedAt"=NOW()
            `, [
                prodCode, fullName, category, price, s(r.status, 200),
                legacy, s(r.prod_alias, 50), t.TitleID, t.GroupID, mfgId, hsn, gstRate,
                packUnit?.UnitID || null, packNum, stockUnit?.UnitID || null, n(r.stock_pack, 1), n(r.Case_qty, 1),
                orderOn, n(r.Order_Qty, 1), n(r.Min_res_Qty, 0), n(r.Pur_rate, 0), n(r.MRP, 0),
                n(r.wh_credit_rate, 0), n(r.wh_cash_rate, 0), n(r.RL_Credit_rate, 0), n(r.RL_Cash_rate, 0), s(r.mfms_id, 30)
            ]);
            prodCount++;
        }
        await client3.query('COMMIT');
    } catch (e) { await client3.query('ROLLBACK'); throw e; } finally { client3.release(); }
    console.log(`✅ Products imported from mst010: ${prodCount}`);

    // Final summary
    const summary = {};
    for (const tbl of ['HsnMaster','Units','Manufacturers','ProductTechnicals','ProductGroups','ProductTitles','ProductTitleGstRates','Products']) {
        summary[tbl] = (await pg.query(`SELECT COUNT(*)::int AS cnt FROM "${tbl}"`)).rows[0].cnt;
    }
    const withHsn = (await pg.query(`SELECT COUNT(*)::int AS cnt FROM "Products" WHERE COALESCE("HSNCode",'') <> ''`)).rows[0].cnt;
    console.log('\n=== POSTGRESQL FINAL COUNTS ===', summary, 'Products with HSN:', withHsn);

    await ms.close();
    await pg.end();
}

run().catch(e => { console.error('IMPORT FAILED:', e); process.exit(1); });
