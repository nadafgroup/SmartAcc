const { getPool, toBool } = require('../config/database');

const n = (v, d = 0) => { const x = Number(v); return Number.isFinite(x) ? x : d; };

class ProductCatalogModel {
    // ---- 1. HSN / SAC Master (dbo.hsn) ----
    static async getHsnAll() {
        return (await getPool().query(`SELECT * FROM "HsnMaster" ORDER BY "HSNCode"`)).rows;
    }
    static async saveHsn(id, d) {
        const code = (d.HSNCode || '').toString().trim();
        if (!code) throw new Error('HSN / SAC Code is required.');
        const gst = n(d.GSTRate);
        const sgst = n(d.SGSTRate, gst / 2);
        const cgst = n(d.CGSTRate, gst / 2);
        const igst = n(d.IGSTRate, gst);
        const cmp = n(d.CompGSTRate);
        const vals = [code, d.Description || '', gst, sgst, cgst, igst, cmp, n(d.CompSGSTRate, cmp / 2), n(d.CompCGSTRate, cmp / 2), n(d.CompIGSTRate, cmp), toBool(d.IsActive, true)];
        if (id) {
            return (await getPool().query(`
                UPDATE "HsnMaster" SET "HSNCode"=$2,"Description"=$3,"GSTRate"=$4,"SGSTRate"=$5,"CGSTRate"=$6,"IGSTRate"=$7,
                "CompGSTRate"=$8,"CompSGSTRate"=$9,"CompCGSTRate"=$10,"CompIGSTRate"=$11,"IsActive"=$12,"ModifiedDate"=NOW()
                WHERE "HsnID"=$1 RETURNING *
            `, [id, ...vals])).rows[0];
        }
        return (await getPool().query(`
            INSERT INTO "HsnMaster" ("HSNCode","Description","GSTRate","SGSTRate","CGSTRate","IGSTRate","CompGSTRate","CompSGSTRate","CompCGSTRate","CompIGSTRate","IsActive")
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11) RETURNING *
        `, vals)).rows[0];
    }
    static async deleteHsn(id) {
        return (await getPool().query(`DELETE FROM "HsnMaster" WHERE "HsnID"=$1`, [id])).rowCount > 0;
    }

    // ---- 2. Manufacturers (dbo.mst013) ----
    static async getMfgAll() {
        return (await getPool().query(`SELECT * FROM "Manufacturers" ORDER BY "MfgName"`)).rows;
    }
    static async saveMfg(id, d) {
        const code = (d.MfgCode || '').toString().trim();
        const name = (d.MfgName || '').toString().trim();
        if (!code || !name) throw new Error('Short Name (Code) and Full Name are required.');
        const vals = [code, name, d.Alias || '', d.Address || '', d.Phone || '', d.Email || '', d.Website || '', d.MFMSCode || '', toBool(d.IsActive, true)];
        if (id) {
            return (await getPool().query(`
                UPDATE "Manufacturers" SET "MfgCode"=$2,"MfgName"=$3,"Alias"=$4,"Address"=$5,"Phone"=$6,"Email"=$7,"Website"=$8,"MFMSCode"=$9,"IsActive"=$10,"ModifiedDate"=NOW()
                WHERE "MfgID"=$1 RETURNING *
            `, [id, ...vals])).rows[0];
        }
        return (await getPool().query(`
            INSERT INTO "Manufacturers" ("MfgCode","MfgName","Alias","Address","Phone","Email","Website","MFMSCode","IsActive")
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) RETURNING *
        `, vals)).rows[0];
    }
    static async deleteMfg(id) {
        return (await getPool().query(`DELETE FROM "Manufacturers" WHERE "MfgID"=$1`, [id])).rowCount > 0;
    }

    // ---- 3. Technical / Content (dbo.mst015) ----
    static async getTechAll() {
        return (await getPool().query(`SELECT * FROM "ProductTechnicals" ORDER BY "TechName"`)).rows;
    }
    static async saveTech(id, d) {
        const name = (d.TechName || '').toString().trim();
        if (!name) throw new Error('Technical / Content Name is required.');
        if (id) {
            return (await getPool().query(`UPDATE "ProductTechnicals" SET "TechName"=$2,"IsActive"=$3,"ModifiedDate"=NOW() WHERE "TechID"=$1 RETURNING *`, [id, name, toBool(d.IsActive, true)])).rows[0];
        }
        return (await getPool().query(`INSERT INTO "ProductTechnicals" ("TechName","IsActive") VALUES ($1,$2) RETURNING *`, [name, toBool(d.IsActive, true)])).rows[0];
    }
    static async deleteTech(id) {
        return (await getPool().query(`DELETE FROM "ProductTechnicals" WHERE "TechID"=$1`, [id])).rowCount > 0;
    }

    // ---- 4. Product Groups (dbo.mst019) ----
    static async getGroupsAll() {
        return (await getPool().query(`
            SELECT pg.*,
                   sa."AccountName" AS "SalesAccountName",
                   pa."AccountName" AS "PurchaseAccountName",
                   tsa."AccountName" AS "TrSalesAccountName",
                   tpa."AccountName" AS "TrPurchaseAccountName",
                   stka."AccountName" AS "StockAccountName"
            FROM "ProductGroups" pg
            LEFT JOIN "AccountInfo" sa ON pg."SalesAccountID" = sa."AccountID"
            LEFT JOIN "AccountInfo" pa ON pg."PurchaseAccountID" = pa."AccountID"
            LEFT JOIN "AccountInfo" tsa ON pg."TrSalesAccountID" = tsa."AccountID"
            LEFT JOIN "AccountInfo" tpa ON pg."TrPurchaseAccountID" = tpa."AccountID"
            LEFT JOIN "AccountInfo" stka ON pg."StockAccountID" = stka."AccountID"
            ORDER BY pg."GroupName"
        `)).rows;
    }
    static async saveGroup(id, d) {
        const name = (d.GroupName || '').toString().trim();
        if (!name) throw new Error('Group Name is required.');
        const vals = [
            name, d.Alias || '',
            d.SalesAccountID ? Number(d.SalesAccountID) : null,
            d.PurchaseAccountID ? Number(d.PurchaseAccountID) : null,
            d.TrSalesAccountID ? Number(d.TrSalesAccountID) : null,
            d.TrPurchaseAccountID ? Number(d.TrPurchaseAccountID) : null,
            d.StockAccountID ? Number(d.StockAccountID) : null,
            toBool(d.TrackCFTL, false), toBool(d.TrackBatchNo, true), toBool(d.TrackExpDate, true),
            n(d.GSTRate), n(d.CompGSTRate), (d.HSNCode || '').toString().trim(), toBool(d.IsActive, true)
        ];
        if (id) {
            return (await getPool().query(`
                UPDATE "ProductGroups" SET "GroupName"=$2,"Alias"=$3,"SalesAccountID"=$4,"PurchaseAccountID"=$5,
                "TrSalesAccountID"=$6,"TrPurchaseAccountID"=$7,"StockAccountID"=$8,
                "TrackCFTL"=$9,"TrackBatchNo"=$10,"TrackExpDate"=$11,
                "GSTRate"=$12,"CompGSTRate"=$13,"HSNCode"=$14,"IsActive"=$15,"ModifiedDate"=NOW()
                WHERE "GroupID"=$1 RETURNING *
            `, [id, ...vals])).rows[0];
        }
        return (await getPool().query(`
            INSERT INTO "ProductGroups" ("GroupName","Alias","SalesAccountID","PurchaseAccountID","TrSalesAccountID","TrPurchaseAccountID","StockAccountID","TrackCFTL","TrackBatchNo","TrackExpDate","GSTRate","CompGSTRate","HSNCode","IsActive")
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14) RETURNING *
        `, vals)).rows[0];
    }
    static async deleteGroup(id) {
        return (await getPool().query(`DELETE FROM "ProductGroups" WHERE "GroupID"=$1`, [id])).rowCount > 0;
    }

    // ---- 5. Product Titles (dbo.mst009) + Bulk Title-Wise HSN Update ----
    static async getTitlesAll() {
        return (await getPool().query(`
            SELECT pt.*, pg."GroupName", t."TechName" AS "MasterTechName"
            FROM "ProductTitles" pt
            LEFT JOIN "ProductGroups" pg ON pt."GroupID" = pg."GroupID"
            LEFT JOIN "ProductTechnicals" t ON pt."TechID" = t."TechID"
            ORDER BY pt."TitleName"
        `)).rows;
    }
    static async saveTitle(id, d) {
        const name = (d.TitleName || '').toString().trim();
        if (!name) throw new Error('Product Title Name is required.');
        const hsn = (d.HSNCode || '').toString().trim();
        const gst = n(d.GSTRate);
        const vals = [
            name, d.GroupID ? Number(d.GroupID) : null, d.TechID ? Number(d.TechID) : null,
            d.TechName || '', hsn, gst, n(d.SGSTRate, gst / 2), n(d.CGSTRate, gst / 2), n(d.IGSTRate, gst),
            n(d.VAT), n(d.OSTax), toBool(d.IsNegotiable, false), toBool(d.IsActive, true)
        ];
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            let row;
            if (id) {
                row = (await client.query(`
                    UPDATE "ProductTitles" SET "TitleName"=$2,"GroupID"=$3,"TechID"=$4,"TechName"=$5,"HSNCode"=$6,
                    "GSTRate"=$7,"SGSTRate"=$8,"CGSTRate"=$9,"IGSTRate"=$10,"VAT"=$11,"OSTax"=$12,"IsNegotiable"=$13,"IsActive"=$14,"ModifiedDate"=NOW()
                    WHERE "TitleID"=$1 RETURNING *
                `, [id, ...vals])).rows[0];
                // Propagate HSNCode & GSTRate down to Products linked to this Title
                if (row && hsn) {
                    await client.query(`UPDATE "Products" SET "HSNCode"=$2, "GSTRate"=CASE WHEN $3>0 THEN $3 ELSE "GSTRate" END, "UpdatedAt"=NOW() WHERE "TitleID"=$1`, [id, hsn, gst]);
                }
            } else {
                row = (await client.query(`
                    INSERT INTO "ProductTitles" ("TitleName","GroupID","TechID","TechName","HSNCode","GSTRate","SGSTRate","CGSTRate","IGSTRate","VAT","OSTax","IsNegotiable","IsActive")
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13) RETURNING *
                `, vals)).rows[0];
            }
            await client.query('COMMIT');
            return row;
        } catch (e) { await client.query('ROLLBACK'); throw e; } finally { client.release(); }
    }
    static async deleteTitle(id) {
        return (await getPool().query(`DELETE FROM "ProductTitles" WHERE "TitleID"=$1`, [id])).rowCount > 0;
    }
    static async bulkUpdateTitleHsn(updates = []) {
        const client = await getPool().connect();
        let count = 0;
        try {
            await client.query('BEGIN');
            for (const u of updates) {
                if (!u.TitleID) continue;
                const hsn = (u.HSNCode || '').toString().trim();
                await client.query(`UPDATE "ProductTitles" SET "HSNCode"=$2,"ModifiedDate"=NOW() WHERE "TitleID"=$1`, [Number(u.TitleID), hsn]);
                await client.query(`UPDATE "Products" SET "HSNCode"=$2,"UpdatedAt"=NOW() WHERE "TitleID"=$1`, [Number(u.TitleID), hsn]);
                count++;
            }
            await client.query('COMMIT');
            return { updated: count };
        } catch (e) { await client.query('ROLLBACK'); throw e; } finally { client.release(); }
    }

    // ---- 6. GST Rate Item-Wise Update (dbo.mst009_01) ----
    static async getGstRates(effectiveDate = null, gstUnderReg = 'Regular', groupId = null) {
        const params = [gstUnderReg || 'Regular'];
        let extra = '';
        if (groupId) { params.push(Number(groupId)); extra += ` AND pt."GroupID" = $${params.length}`; }
        let dateFilter = '';
        if (effectiveDate) {
            params.push(effectiveDate);
            dateFilter = ` AND r."EffectiveDate" <= $${params.length}`;
        }
        return (await getPool().query(`
            SELECT pt."TitleID", pt."TitleName", pt."GroupID", pg."GroupName", pt."HSNCode",
                   COALESCE(latest."EffectiveDate", CURRENT_DATE) AS "EffectiveDate",
                   COALESCE(latest."GSTRate", pt."GSTRate", 0) AS "GSTRate",
                   COALESCE(latest."IGSTRate", pt."IGSTRate", 0) AS "IGSTRate",
                   COALESCE(latest."SGSTRate", pt."SGSTRate", 0) AS "SGSTRate",
                   COALESCE(latest."CGSTRate", pt."CGSTRate", 0) AS "CGSTRate"
            FROM "ProductTitles" pt
            LEFT JOIN "ProductGroups" pg ON pt."GroupID" = pg."GroupID"
            LEFT JOIN LATERAL (
                SELECT * FROM "ProductTitleGstRates" r
                WHERE r."TitleID" = pt."TitleID" AND r."GSTUnderReg" = $1 ${dateFilter}
                ORDER BY r."EffectiveDate" DESC LIMIT 1
            ) latest ON TRUE
            WHERE pt."IsActive" = TRUE ${extra}
            ORDER BY pg."GroupName", pt."TitleName"
        `, params)).rows;
    }
    static async bulkUpdateGstRates(effectiveDate, gstUnderReg, rows = []) {
        if (!effectiveDate) throw new Error('Effective From Date is required.');
        const ur = gstUnderReg === 'Composition' ? 'Composition' : 'Regular';
        const client = await getPool().connect();
        let count = 0;
        try {
            await client.query('BEGIN');
            for (const r of rows) {
                if (!r.TitleID) continue;
                const gst = n(r.GSTRate);
                const igst = n(r.IGSTRate, gst);
                const sgst = n(r.SGSTRate, gst / 2);
                const cgst = n(r.CGSTRate, gst / 2);
                await client.query(`
                    INSERT INTO "ProductTitleGstRates" ("TitleID","EffectiveDate","GSTUnderReg","GSTRate","IGSTRate","SGSTRate","CGSTRate")
                    VALUES ($1,$2,$3,$4,$5,$6,$7)
                    ON CONFLICT ("TitleID","EffectiveDate","GSTUnderReg") DO UPDATE SET
                        "GSTRate"=EXCLUDED."GSTRate","IGSTRate"=EXCLUDED."IGSTRate",
                        "SGSTRate"=EXCLUDED."SGSTRate","CGSTRate"=EXCLUDED."CGSTRate","ModifiedDate"=NOW()
                `, [Number(r.TitleID), effectiveDate, ur, gst, igst, sgst, cgst]);
                if (ur === 'Regular') {
                    await client.query(`UPDATE "ProductTitles" SET "GSTRate"=$2,"IGSTRate"=$3,"SGSTRate"=$4,"CGSTRate"=$5,"ModifiedDate"=NOW() WHERE "TitleID"=$1`, [Number(r.TitleID), gst, igst, sgst, cgst]);
                    await client.query(`UPDATE "Products" SET "GSTRate"=$2,"UpdatedAt"=NOW() WHERE "TitleID"=$1`, [Number(r.TitleID), gst]);
                }
                count++;
            }
            await client.query('COMMIT');
            return { updated: count };
        } catch (e) { await client.query('ROLLBACK'); throw e; } finally { client.release(); }
    }
}

module.exports = ProductCatalogModel;
