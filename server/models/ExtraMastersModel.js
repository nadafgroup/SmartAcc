const { getPool, toBool } = require('../config/database');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');

const n = (v, d = 0) => { const x = Number(v); return Number.isFinite(x) ? x : d; };

class ExtraMastersModel {
    // ---- 1. Godowns (dbo.mst014) ----
    static async getGodowns() {
        return (await getPool().query(`SELECT * FROM "Godowns" ORDER BY "IsDefault" DESC, "GodownName"`)).rows;
    }
    static async saveGodown(id, d) {
        const name = (d.GodownName || '').toString().trim();
        if (!name) throw new Error('Godown Name is required.');
        const code = (d.GodownCode || d.Alias || name.slice(0, 10)).toString().trim().toUpperCase();
        const vals = [
            code, name, (d.City || d.Location || d.Address || '').toString().trim(),
            toBool(d.IsDefault, false), toBool(d.IsActive, true),
            d.Alias || '', d.GodownPlace || 'Inside Octroi', d.Address || '',
            d.City || '', d.Pincode || '', d.State || 'MAHARASHTRA',
            d.Phone || '', d.Mobile || '', d.ContactPerson || '', toBool(d.ShowForBank, false)
        ];
        if (id) {
            return (await getPool().query(`
                UPDATE "Godowns" SET
                    "GodownCode"=$2,"GodownName"=$3,"Location"=$4,"IsDefault"=$5,"IsActive"=$6,
                    "Alias"=$7,"GodownPlace"=$8,"Address"=$9,"City"=$10,"Pincode"=$11,"State"=$12,
                    "Phone"=$13,"Mobile"=$14,"ContactPerson"=$15,"ShowForBank"=$16,"ModifiedDate"=NOW()
                WHERE "GodownID"=$1 RETURNING *
            `, [id, ...vals])).rows[0];
        }
        return (await getPool().query(`
            INSERT INTO "Godowns" (
                "GodownCode","GodownName","Location","IsDefault","IsActive",
                "Alias","GodownPlace","Address","City","Pincode","State",
                "Phone","Mobile","ContactPerson","ShowForBank"
            ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15) RETURNING *
        `, vals)).rows[0];
    }
    static async deleteGodown(id) {
        return (await getPool().query(`DELETE FROM "Godowns" WHERE "GodownID"=$1`, [id])).rowCount > 0;
    }

    // ---- 2. Departments / Bill Types (dbo.mst007) ----
    static async getDepartments() {
        return (await getPool().query(`
            SELECT d.*, g."GodownName"
            FROM "Departments" d
            LEFT JOIN "Godowns" g ON d."GodownID" = g."GodownID"
            ORDER BY d."BillType"
        `)).rows;
    }
    static async saveDepartment(id, d) {
        const billType = (d.BillType || '').toString().trim();
        if (!billType) throw new Error('Bill Type / Department Name is required.');
        const vals = [
            billType, d.BillAlias || '', Math.max(1, Math.round(n(d.BillCopies, 3))),
            d.PriceList || 'WholeSale', d.BillFile || '',
            d.GodownID ? Number(d.GodownID) : null,
            toBool(d.IsSubsidyAllowed, false), toBool(d.IsActive, true)
        ];
        if (id) {
            return (await getPool().query(`
                UPDATE "Departments" SET
                    "BillType"=$2,"BillAlias"=$3,"BillCopies"=$4,"PriceList"=$5,"BillFile"=$6,
                    "GodownID"=$7,"IsSubsidyAllowed"=$8,"IsActive"=$9,"ModifiedDate"=NOW()
                WHERE "DepartmentID"=$1 RETURNING *
            `, [id, ...vals])).rows[0];
        }
        return (await getPool().query(`
            INSERT INTO "Departments" ("BillType","BillAlias","BillCopies","PriceList","BillFile","GodownID","IsSubsidyAllowed","IsActive")
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8) RETURNING *
        `, vals)).rows[0];
    }
    static async deleteDepartment(id) {
        return (await getPool().query(`DELETE FROM "Departments" WHERE "DepartmentID"=$1`, [id])).rowCount > 0;
    }

    // ---- 3. Product Openings (dbo.mst010_01) ----
    static async getProductOpenings({ groupId, departmentId, godownId, search } = {}) {
        const params = [];
        const conds = buildScopeConditions('po', params);
        if (groupId) { params.push(Number(groupId)); conds.push(`COALESCE(p."GroupID", pt."GroupID") = $${params.length}`); }
        if (departmentId) { params.push(Number(departmentId)); conds.push(`po."DepartmentID" = $${params.length}`); }
        if (godownId) { params.push(Number(godownId)); conds.push(`po."GodownID" = $${params.length}`); }
        if (search && search.trim()) {
            params.push(`%${search.trim().toLowerCase()}%`);
            conds.push(`(LOWER(p."ProductName") LIKE $${params.length} OR LOWER(po."BatchNo") LIKE $${params.length} OR LOWER(COALESCE(g."GodownName",'')) LIKE $${params.length})`);
        }
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const rows = (await getPool().query(`
            SELECT po.*, p."ProductCode", p."ProductName", p."HSNCode",
                   COALESCE(pg."GroupName", p."Category") AS "GroupName",
                   g."GodownName", d."BillType" AS "DepartmentName"
            FROM "ProductOpenings" po
            INNER JOIN "Products" p ON po."ProductID" = p."ProductID"
            LEFT JOIN "ProductTitles" pt ON p."TitleID" = pt."TitleID"
            LEFT JOIN "ProductGroups" pg ON COALESCE(p."GroupID", pt."GroupID") = pg."GroupID"
            LEFT JOIN "Godowns" g ON po."GodownID" = g."GodownID"
            LEFT JOIN "Departments" d ON po."DepartmentID" = d."DepartmentID"
            ${where}
            ORDER BY p."ProductName", po."OpeningID"
        `, params)).rows;
        const totQty = rows.reduce((s, r) => s + n(r.Qty), 0);
        const totAmt = rows.reduce((s, r) => s + n(r.Amount), 0);
        return { rows, totalCount: rows.length, totalQty: Number(totQty.toFixed(3)), totalAmount: Number(totAmt.toFixed(2)) };
    }
    static async saveProductOpening(id, d) {
        if (!d.ProductID) throw new Error('Product is required.');
        const qty = n(d.Qty);
        const rate = n(d.Rate);
        const amount = d.Amount !== undefined && d.Amount !== null && d.Amount !== '' ? n(d.Amount) : Number((qty * rate).toFixed(2));
        const scope = resolveScope(d);
        const vals = [
            scope.FirmID, scope.BranchID, scope.FinancialYearID,
            d.DepartmentID ? Number(d.DepartmentID) : null,
            Number(d.ProductID),
            d.GodownID ? Number(d.GodownID) : null,
            (d.BatchNo || '').toString().trim(),
            d.MfgDate || null, d.ExpiryDate || null,
            (d.CFTL || '').toString().trim(),
            n(d.Cases), qty, rate, amount, n(d.MRP), n(d.SaleQty)
        ];
        if (id) {
            return (await getPool().query(`
                UPDATE "ProductOpenings" SET
                    "FirmID"=$2,"BranchID"=$3,"FinancialYearID"=$4,
                    "DepartmentID"=$5,"ProductID"=$6,"GodownID"=$7,
                    "BatchNo"=$8,"MfgDate"=$9,"ExpiryDate"=$10,"CFTL"=$11,
                    "Cases"=$12,"Qty"=$13,"Rate"=$14,"Amount"=$15,"MRP"=$16,"SaleQty"=$17,"ModifiedDate"=NOW()
                WHERE "OpeningID"=$1 RETURNING *
            `, [id, ...vals])).rows[0];
        }
        return (await getPool().query(`
            INSERT INTO "ProductOpenings" (
                "FirmID","BranchID","FinancialYearID","DepartmentID","ProductID","GodownID",
                "BatchNo","MfgDate","ExpiryDate","CFTL","Cases","Qty","Rate","Amount","MRP","SaleQty"
            ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16) RETURNING *
        `, vals)).rows[0];
    }
    static async deleteProductOpening(id) {
        return (await getPool().query(`DELETE FROM "ProductOpenings" WHERE "OpeningID"=$1`, [id])).rowCount > 0;
    }

    // ---- 4. Transports (dbo.mst016) ----
    static async getTransports() {
        return (await getPool().query(`SELECT * FROM "Transports" ORDER BY "TransportName"`)).rows;
    }
    static async saveTransport(id, d) {
        const name = (d.TransportName || '').toString().trim();
        if (!name) throw new Error('Transport Name is required.');
        const vals = [name, d.Address || '', d.ContactNo || '', d.Narration || '', toBool(d.IsActive, true)];
        if (id) {
            return (await getPool().query(`
                UPDATE "Transports" SET "TransportName"=$2,"Address"=$3,"ContactNo"=$4,"Narration"=$5,"IsActive"=$6,"ModifiedDate"=NOW()
                WHERE "TransportID"=$1 RETURNING *
            `, [id, ...vals])).rows[0];
        }
        return (await getPool().query(`
            INSERT INTO "Transports" ("TransportName","Address","ContactNo","Narration","IsActive")
            VALUES ($1,$2,$3,$4,$5) RETURNING *
        `, vals)).rows[0];
    }
    static async deleteTransport(id) {
        return (await getPool().query(`DELETE FROM "Transports" WHERE "TransportID"=$1`, [id])).rowCount > 0;
    }

    // ---- 5. Standard Narrations (DssAgriMaster.dbo.mst018) ----
    static async getNarrations() {
        return (await getPool().query(`SELECT * FROM "Narrations" ORDER BY "NarrationText"`)).rows;
    }
    static async saveNarration(id, d) {
        const text = (d.NarrationText || '').toString().trim();
        if (!text) throw new Error('Narration text is required.');
        if (id) {
            return (await getPool().query(`
                UPDATE "Narrations" SET "NarrationText"=$2,"IsActive"=$3,"ModifiedDate"=NOW()
                WHERE "NarrationID"=$1 RETURNING *
            `, [id, text, toBool(d.IsActive, true)])).rows[0];
        }
        return (await getPool().query(`
            INSERT INTO "Narrations" ("NarrationText","IsActive") VALUES ($1,$2) RETURNING *
        `, [text, toBool(d.IsActive, true)])).rows[0];
    }
    static async deleteNarration(id) {
        return (await getPool().query(`DELETE FROM "Narrations" WHERE "NarrationID"=$1`, [id])).rowCount > 0;
    }

    // ---- 6. Price List Update (dbo.mst010) ----
    static async getPriceList(mfgId = null) {
        const params = [];
        let where = 'WHERE p."IsActive" = TRUE';
        if (mfgId) { params.push(Number(mfgId)); where += ` AND p."MfgID" = $${params.length}`; }
        return (await getPool().query(`
            SELECT p."ProductID", p."ProductCode", p."ProductName", p."MfgID", m."MfgName",
                   p."HSNCode", p."WHCashRate", p."WHCreditRate", p."RLCashRate", p."RLCreditRate", p."MRP", p."PurchaseRate"
            FROM "Products" p
            LEFT JOIN "Manufacturers" m ON p."MfgID" = m."MfgID"
            ${where}
            ORDER BY p."ProductName"
        `, params)).rows;
    }
    static async bulkUpdatePriceList(rows = []) {
        const client = await getPool().connect();
        let count = 0;
        try {
            await client.query('BEGIN');
            for (const r of rows) {
                if (!r.ProductID) continue;
                const rlCash = n(r.RLCashRate);
                const rlCredit = n(r.RLCreditRate);
                const whCash = n(r.WHCashRate);
                const whCredit = n(r.WHCreditRate);
                const mrp = n(r.MRP);
                const selling = rlCash || rlCredit || whCash || whCredit || mrp;
                await client.query(`
                    UPDATE "Products" SET
                        "WHCashRate"=$2, "WHCreditRate"=$3, "RLCashRate"=$4, "RLCreditRate"=$5,
                        "MRP"=$6, "Price"=CASE WHEN $7>0 THEN $7 ELSE "Price" END, "UpdatedAt"=NOW()
                    WHERE "ProductID"=$1
                `, [Number(r.ProductID), whCash, whCredit, rlCash, rlCredit, mrp, selling]);
                count++;
            }
            await client.query('COMMIT');
            return { updated: count };
        } catch (e) { await client.query('ROLLBACK'); throw e; } finally { client.release(); }
    }
}

module.exports = ExtraMastersModel;
