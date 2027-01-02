const { getPool } = require('../config/database');
const { computeLineErp, computeHeaderErpTotals, persistHeaderErp, persistLineErp, saveCharges, getCharges, deleteCharges } = require('./ErpCalcHelper');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');
const { assertEditable } = require('./docLockHelper');

class SalesQuotationModel {
    static async getNextQuotationNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*)::int AS cnt FROM "SalesQuotations"`);
        return `QTN-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getAll() {
        const params = [];
        const conds = buildScopeConditions('q', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT q.*,
                   ai."AccountName" AS "CustomerName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*)::int FROM "SalesQuotationItems" i WHERE i."QuotationID" = q."QuotationID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "SalesQuotationItems" i WHERE i."QuotationID" = q."QuotationID") AS "TotalFreeQty"
            FROM "SalesQuotations" q
            INNER JOIN "AccountInfo" ai ON q."CustomerAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON q."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON q."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON q."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY q."QuotationDate" DESC, q."QuotationID" DESC
        `, params);
        return res.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT q.*, ai."AccountName" AS "CustomerName", ai."AccountCode" AS "CustomerCode",
                   f."TradeName" AS "FirmName", b."Name" AS "BranchName", fy."YearCode" AS "YearCode"
            FROM "SalesQuotations" q
            INNER JOIN "AccountInfo" ai ON q."CustomerAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON q."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON q."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON q."FinancialYearID" = fy."FinancialYearID"
            WHERE q."QuotationID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;

        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode"
            FROM "SalesQuotationItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."QuotationID" = $1
            ORDER BY i."LineNo", i."QuotationItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('SalesQuotation', id) };
    }

    static async getPendingItems(customerId = null) {
        const params = [];
        const conds = [`q."Status" IN ('Open', 'Pending')`];
        if (customerId) {
            params.push(Number(customerId));
            conds.push(`q."CustomerAccountID" = $${params.length}`);
        }
        conds.push(...buildScopeConditions('q', params));
        const res = await getPool().query(`
            SELECT
                q."QuotationID", q."QuotationNo", q."QuotationDate", q."CustomerAccountID",
                ai."AccountName" AS "CustomerName",
                COALESCE(NULLIF(q."Location", ''), NULLIF(ai."City", ''), '') AS "Location",
                COALESCE(NULLIF(ai."Mobile", ''), NULLIF(ai."Phone", ''), '') AS "MobNo",
                i."QuotationItemID", i."ProductID", pr."ProductCode", pr."ProductName",
                i."UnitID", u."UnitCode",
                COALESCE(i."Cases", 0) AS "Cases",
                COALESCE(i."MRP", 0) AS "MRP",
                COALESCE(i."GodownName", 'Main Godown') AS "GodownName",
                i."QuotedQty", i."QuotedQty" AS "PendingQty",
                COALESCE(i."FreeQty", 0) AS "FreeQty",
                i."Rate", i."DiscountPercent", i."TaxPercent"
            FROM "SalesQuotationItems" i
            INNER JOIN "SalesQuotations" q ON i."QuotationID" = q."QuotationID"
            INNER JOIN "AccountInfo" ai ON q."CustomerAccountID" = ai."AccountID"
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE ${conds.join(' AND ')}
            ORDER BY q."QuotationDate" DESC, q."QuotationID" DESC, i."LineNo"
        `, params);
        return res.rows;
    }

    static async create(data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        if (!Array.isArray(data.items) || data.items.length === 0) {
            throw new Error('At least one product line item is required.');
        }

        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it, idx) => {
            if (!it.ProductID) throw new Error(`Item ${idx + 1}: Product is required.`);
            const qty = Number(it.QuotedQty ?? it.Quantity ?? 0);
            if (qty <= 0) throw new Error(`Item ${idx + 1}: Quantity must be greater than 0.`);
            return computeLineErp(it, qty, partyType);
        });
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);
        const scope = resolveScope(data);
        const quotationNo = data.QuotationNo?.trim() || await this.getNextQuotationNo();

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "SalesQuotations" (
                    "QuotationNo", "QuotationDate", "ValidUntil", "CustomerAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "SubTotal", "DiscountAmount", "TaxAmount", "NetAmount",
                    "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,'Open',$12,$13)
                RETURNING "QuotationID"
            `, [
                quotationNo, data.QuotationDate, data.ValidUntil || data.DueDate || null,
                Number(data.CustomerAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.netAmount,
                data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const qId = hRes.rows[0].QuotationID;
            await persistHeaderErp(client, 'SalesQuotations', 'QuotationID', qId, data, totals);
            await saveCharges(client, 'SalesQuotation', qId, totals.normCharges);

            for (let idx = 0; idx < data.items.length; idx++) {
                const it = data.items[idx];
                const qty = Number(it.QuotedQty ?? it.Quantity ?? 0);
                const discPct = Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0));
                const taxPct = Number(it.TaxPercent || (erpLines[idx].SGSTPercent + erpLines[idx].CGSTPercent + erpLines[idx].IGSTPercent) || 0);
                const iRes = await client.query(`
                    INSERT INTO "SalesQuotationItems" (
                        "QuotationID", "LineNo", "ProductID", "UnitID", "QuotedQty", "FreeQty",
                        "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
                    RETURNING "QuotationItemID"
                `, [
                    qId, idx + 1, Number(it.ProductID), it.UnitID ? Number(it.UnitID) : null,
                    qty, Math.max(0, Number(it.FreeQty || 0)), Number(it.Rate || 0), discPct, taxPct,
                    erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'SalesQuotationItems', 'QuotationItemID', iRes.rows[0].QuotationItemID, erpLines[idx]);
            }

            await client.query('COMMIT');
            return await this.getById(qId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async update(id, data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        if (!Array.isArray(data.items) || data.items.length === 0) throw new Error('At least one product line item is required.');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it, idx) => {
            if (!it.ProductID) throw new Error(`Item ${idx + 1}: Product is required.`);
            const qty = Number(it.QuotedQty ?? it.Quantity ?? 0);
            if (qty <= 0) throw new Error(`Item ${idx + 1}: Quantity must be greater than 0.`);
            return computeLineErp(it, qty, partyType);
        });
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "QuotationNo", "Status" FROM "SalesQuotations" WHERE "QuotationID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(hRes.rows[0].Status, 'Sales Quotation');
            await client.query(`
                UPDATE "SalesQuotations" SET
                    "QuotationNo" = $2, "QuotationDate" = $3, "ValidUntil" = $4, "CustomerAccountID" = $5,
                    "SubTotal" = $6, "DiscountAmount" = $7, "TaxAmount" = $8, "NetAmount" = $9,
                    "Remarks" = $10, "ModifiedDate" = NOW()
                WHERE "QuotationID" = $1
            `, [
                id, data.QuotationNo?.trim() || hRes.rows[0].QuotationNo, data.QuotationDate,
                data.ValidUntil || data.DueDate || null, Number(data.CustomerAccountID),
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.netAmount, data.Remarks || ''
            ]);
            await persistHeaderErp(client, 'SalesQuotations', 'QuotationID', id, data, totals);
            await saveCharges(client, 'SalesQuotation', id, totals.normCharges);
            await client.query(`DELETE FROM "SalesQuotationItems" WHERE "QuotationID" = $1`, [id]);
            for (let idx = 0; idx < data.items.length; idx++) {
                const it = data.items[idx];
                const qty = Number(it.QuotedQty ?? it.Quantity ?? 0);
                const discPct = Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0));
                const taxPct = Number(it.TaxPercent || (erpLines[idx].SGSTPercent + erpLines[idx].CGSTPercent + erpLines[idx].IGSTPercent) || 0);
                const iRes = await client.query(`
                    INSERT INTO "SalesQuotationItems" (
                        "QuotationID", "LineNo", "ProductID", "UnitID", "QuotedQty", "FreeQty",
                        "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
                    RETURNING "QuotationItemID"
                `, [
                    id, idx + 1, Number(it.ProductID), it.UnitID ? Number(it.UnitID) : null,
                    qty, Math.max(0, Number(it.FreeQty || 0)), Number(it.Rate || 0), discPct, taxPct,
                    erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'SalesQuotationItems', 'QuotationItemID', iRes.rows[0].QuotationItemID, erpLines[idx]);
            }
            await client.query('COMMIT');
            return await this.getById(id);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async delete(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "Status" FROM "SalesQuotations" WHERE "QuotationID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            assertEditable(hRes.rows[0].Status, 'Sales Quotation');
            await deleteCharges(client, 'SalesQuotation', id);
            const res = await client.query(`DELETE FROM "SalesQuotations" WHERE "QuotationID" = $1`, [id]);
            await client.query('COMMIT');
            return res.rowCount > 0;
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }
}

module.exports = SalesQuotationModel;
