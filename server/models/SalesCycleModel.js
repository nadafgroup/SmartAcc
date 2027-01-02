const { getPool } = require('../config/database');
const VoucherModel = require('./VoucherModel');
const { adjustBatchStock } = require('./BatchStockHelper');
const { computeLineErp, computeHeaderErpTotals, persistHeaderErp, persistLineErp, saveCharges, getCharges, deleteCharges } = require('./ErpCalcHelper');
const { buildPostingLines } = require('./AccountPostingHelper');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');
const { assertEditable } = require('./docLockHelper');

function calcItems(items, qtyKey = 'Quantity') {
    if (!Array.isArray(items) || items.length === 0) {
        throw new Error('At least one product line item is required.');
    }
    let subTotal = 0;
    let totalTax = 0;
    const normalized = items.map((it, idx) => {
        const qty = Number(it[qtyKey] ?? it.Quantity ?? 0);
        const rate = Number(it.Rate || 0);
        const discPct = Number(it.DiscountPercent || 0);
        const taxPct = Number(it.TaxPercent || 0);
        if (!it.ProductID) throw new Error(`Item ${idx + 1}: Product is required.`);
        if (qty <= 0) throw new Error(`Item ${idx + 1}: Quantity must be greater than 0.`);

        const gross = qty * rate;
        const taxable = gross - gross * (discPct / 100);
        const taxAmt = Number((taxable * (taxPct / 100)).toFixed(2));
        const lineTotal = Number((taxable + taxAmt).toFixed(2));
        subTotal += taxable;
        totalTax += taxAmt;
        return {
            LineNo: idx + 1,
            ProductID: Number(it.ProductID),
            UnitID: it.UnitID ? Number(it.UnitID) : null,
            SourceSOID: it.SourceSOID ? Number(it.SourceSOID) : null,
            SourceSOItemID: it.SourceSOItemID ? Number(it.SourceSOItemID) : null,
            SourceChallanID: it.SourceChallanID ? Number(it.SourceChallanID) : null,
            SourceChallanItemID: it.SourceChallanItemID ? Number(it.SourceChallanItemID) : null,
            SourceSaleItemID: it.SourceSaleItemID ? Number(it.SourceSaleItemID) : null,
            BatchNo: (it.BatchNo || '').toString().trim() || null,
            MfgDate: it.MfgDate || null,
            ExpiryDate: it.ExpiryDate || null,
            Qty: qty,
            FreeQty: Math.max(0, Number(it.FreeQty || 0)),
            Rate: rate,
            DiscountPercent: discPct,
            TaxPercent: taxPct,
            TaxAmount: taxAmt,
            LineTotal: lineTotal
        };
    });
    return { normalized, subTotal: Number(subTotal.toFixed(2)), totalTax: Number(totalTax.toFixed(2)) };
}

async function recalcSOStatus(client, soId) {
    if (!soId) return;
    const res = await client.query(`
        SELECT
            COALESCE(SUM("DeliveredQty" + "BilledQty"), 0) AS done_total,
            BOOL_AND(("DeliveredQty" + "BilledQty") >= "OrderedQty") AS all_done
        FROM "SalesOrderItems" WHERE "SOID" = $1
    `, [soId]);
    const r = res.rows[0];
    const status = Number(r.done_total) > 0 ? (r.all_done ? 'Completed' : 'Partial') : 'Pending';
    await client.query(`UPDATE "SalesOrders" SET "Status" = $2, "ModifiedDate" = NOW() WHERE "SOID" = $1`, [soId, status]);
}

async function recalcChallanStatus(client, challanId) {
    if (!challanId) return;
    const res = await client.query(`
        SELECT
            COALESCE(SUM("InvoicedQty"), 0) AS inv_total,
            BOOL_AND("InvoicedQty" >= "DeliveredQty") AS all_done
        FROM "DeliveryChallanItems" WHERE "ChallanID" = $1
    `, [challanId]);
    const r = res.rows[0];
    const status = Number(r.inv_total) > 0 ? (r.all_done ? 'Completed' : 'Partial') : 'Pending';
    await client.query(`UPDATE "DeliveryChallans" SET "Status" = $2, "ModifiedDate" = NOW() WHERE "ChallanID" = $1`, [challanId, status]);
}

class SalesCycleModel {
    // =========================================================================
    // 1. SALES ORDERS
    // =========================================================================
    static async getNextSONo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "SalesOrders"`);
        return `SO-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getSOs() {
        const params = [];
        const conds = buildScopeConditions('so', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT so.*,
                   ai."AccountName" AS "CustomerName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "SalesOrderItems" i WHERE i."SOID" = so."SOID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "SalesOrderItems" i WHERE i."SOID" = so."SOID") AS "TotalFreeQty",
                   (SELECT COALESCE(SUM(GREATEST(0, i."OrderedQty" - i."DeliveredQty" - i."BilledQty")), 0)
                    FROM "SalesOrderItems" i WHERE i."SOID" = so."SOID") AS "PendingQty"
            FROM "SalesOrders" so
            INNER JOIN "AccountInfo" ai ON so."CustomerAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON so."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON so."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON so."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY so."SODate" DESC, so."SOID" DESC
        `, params);
        return res.rows;
    }

    static async getSOById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT so.*, ai."AccountName" AS "CustomerName", ai."AccountCode" AS "CustomerCode"
            FROM "SalesOrders" so
            INNER JOIN "AccountInfo" ai ON so."CustomerAccountID" = ai."AccountID"
            WHERE so."SOID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode",
                   GREATEST(0, i."OrderedQty" - i."DeliveredQty" - i."BilledQty") AS "PendingQty"
            FROM "SalesOrderItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."SOID" = $1 ORDER BY i."LineNo", i."SOItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('SalesOrder', id) };
    }

    static async getPendingSOItems(customerId = null) {
        const params = [];
        const conds = [];
        if (customerId) { params.push(Number(customerId)); conds.push(`so."CustomerAccountID" = $${params.length}`); }
        conds.push(...buildScopeConditions('so', params));
        const custCond = conds.length ? `AND ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT
                so."SOID", so."SONo", so."SODate", so."CustomerAccountID",
                ai."AccountName" AS "CustomerName",
                COALESCE(NULLIF(so."Location", ''), NULLIF(ai."City", ''), '') AS "Location",
                COALESCE(NULLIF(ai."Mobile", ''), NULLIF(ai."Phone", ''), '') AS "MobNo",
                i."SOItemID", i."ProductID", pr."ProductCode", pr."ProductName",
                i."UnitID", u."UnitCode",
                COALESCE(i."Cases", 0) AS "Cases",
                COALESCE(i."MRP", 0) AS "MRP",
                COALESCE(i."GodownName", 'Main Godown') AS "GodownName",
                i."OrderedQty", i."DeliveredQty", i."BilledQty",
                COALESCE(i."FreeQty", 0) AS "FreeQty",
                GREATEST(0, i."OrderedQty" - i."DeliveredQty" - i."BilledQty") AS "PendingQty",
                i."Rate", i."DiscountPercent", i."TaxPercent"
            FROM "SalesOrderItems" i
            INNER JOIN "SalesOrders" so ON i."SOID" = so."SOID"
            INNER JOIN "AccountInfo" ai ON so."CustomerAccountID" = ai."AccountID"
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE so."Status" IN ('Pending', 'Partial')
              AND (i."OrderedQty" - i."DeliveredQty" - i."BilledQty") > 0
              ${custCond}
            ORDER BY so."SODate" DESC, so."SOID" DESC, i."LineNo"
        `, params);
        return res.rows;
    }

    static async createSO(data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        const { normalized } = calcItems(data.items, 'OrderedQty');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.OrderedQty ?? it.Quantity ?? 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);
        const scope = resolveScope(data);
        const soNo = data.SONo?.trim() || await this.getNextSONo();

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "SalesOrders" (
                    "SONo", "SODate", "ExpectedDate", "CustomerAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "SubTotal", "DiscountAmount", "TaxAmount", "NetAmount",
                    "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,'Pending',$12,$13)
                RETURNING "SOID"
            `, [
                soNo, data.SODate, data.ExpectedDate || null, Number(data.CustomerAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.netAmount, data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const soId = hRes.rows[0].SOID;
            await persistHeaderErp(client, 'SalesOrders', 'SOID', soId, data, totals);
            await saveCharges(client, 'SalesOrder', soId, totals.normCharges);
            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "SalesOrderItems" (
                        "SOID", "LineNo", "ProductID", "UnitID", "OrderedQty", "FreeQty",
                        "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11) RETURNING "SOItemID"
                `, [soId, item.LineNo, item.ProductID, item.UnitID, item.Qty, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal]);
                await persistLineErp(client, 'SalesOrderItems', 'SOItemID', iRes.rows[0].SOItemID, erpLines[idx]);
            }
            await client.query('COMMIT');
            return await this.getSOById(soId);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async deleteSO(id) {
        const hRes = await getPool().query(`SELECT "Status" FROM "SalesOrders" WHERE "SOID" = $1`, [id]);
        if (hRes.rows.length === 0) return false;
        assertEditable(hRes.rows[0].Status, 'Sales Order');
        const res = await getPool().query(`SELECT "DeliveredQty", "BilledQty" FROM "SalesOrderItems" WHERE "SOID" = $1`, [id]);
        if (res.rows.some(r => Number(r.DeliveredQty) > 0 || Number(r.BilledQty) > 0)) {
            throw new Error('Cannot delete SO because some items are already delivered (Challan) or billed (Sales Invoice).');
        }
        await getPool().query(`DELETE FROM "SalesOrders" WHERE "SOID" = $1`, [id]);
        return true;
    }

    static async updateSO(id, data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        const { normalized } = calcItems(data.items, 'OrderedQty');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.OrderedQty ?? it.Quantity ?? 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "SONo", "Status" FROM "SalesOrders" WHERE "SOID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(hRes.rows[0].Status, 'Sales Order');

            const oldItems = await client.query(`SELECT "ProductID", "DeliveredQty", "BilledQty" FROM "SalesOrderItems" WHERE "SOID" = $1`, [id]);
            const processedMap = new Map();
            for (const oi of oldItems.rows) {
                const done = Math.max(Number(oi.DeliveredQty || 0), Number(oi.BilledQty || 0));
                if (done > 0) processedMap.set(Number(oi.ProductID), { DeliveredQty: Number(oi.DeliveredQty || 0), BilledQty: Number(oi.BilledQty || 0), done });
            }
            for (const [prodId, info] of processedMap.entries()) {
                const match = normalized.find(n => Number(n.ProductID) === prodId);
                if (!match) throw new Error('Cannot remove a product line that is already partially delivered or billed.');
                if (match.Qty < info.done) throw new Error(`Ordered Qty cannot be less than already processed Qty (${info.done}).`);
            }

            await client.query(`
                UPDATE "SalesOrders" SET
                    "SONo" = $2, "SODate" = $3, "ExpectedDate" = $4, "CustomerAccountID" = $5,
                    "SubTotal" = $6, "DiscountAmount" = $7, "TaxAmount" = $8, "NetAmount" = $9,
                    "Remarks" = $10, "ModifiedDate" = NOW()
                WHERE "SOID" = $1
            `, [
                id, data.SONo?.trim() || hRes.rows[0].SONo, data.SODate, data.ExpectedDate || null,
                Number(data.CustomerAccountID), totals.subTotal, Number(data.DiscountAmount || 0),
                totals.taxAmount, totals.netAmount, data.Remarks || ''
            ]);
            await persistHeaderErp(client, 'SalesOrders', 'SOID', id, data, totals);
            await saveCharges(client, 'SalesOrder', id, totals.normCharges);
            await client.query(`DELETE FROM "SalesOrderItems" WHERE "SOID" = $1`, [id]);
            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const prev = processedMap.get(Number(item.ProductID));
                const deliv = prev ? prev.DeliveredQty : 0;
                const bill = prev ? prev.BilledQty : 0;
                if (prev) processedMap.delete(Number(item.ProductID));
                const iRes = await client.query(`
                    INSERT INTO "SalesOrderItems" (
                        "SOID", "LineNo", "ProductID", "UnitID", "OrderedQty", "DeliveredQty", "BilledQty", "FreeQty",
                        "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13) RETURNING "SOItemID"
                `, [id, item.LineNo, item.ProductID, item.UnitID, item.Qty, deliv, bill, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal]);
                await persistLineErp(client, 'SalesOrderItems', 'SOItemID', iRes.rows[0].SOItemID, erpLines[idx]);
            }
            await recalcSOStatus(client, id);
            await client.query('COMMIT');
            return await this.getSOById(id);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    // =========================================================================
    // 2. DELIVERY CHALLANS / DC (Batch/Expiry + Reduces Stock)
    // =========================================================================
    static async getNextChallanNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "DeliveryChallans"`);
        return `DC-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getChallans() {
        const params = [];
        const conds = buildScopeConditions('dc', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT dc.*,
                   ai."AccountName" AS "CustomerName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "DeliveryChallanItems" i WHERE i."ChallanID" = dc."ChallanID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "DeliveryChallanItems" i WHERE i."ChallanID" = dc."ChallanID") AS "TotalFreeQty",
                   (SELECT COALESCE(SUM(GREATEST(0, i."DeliveredQty" - i."InvoicedQty")), 0)
                    FROM "DeliveryChallanItems" i WHERE i."ChallanID" = dc."ChallanID") AS "PendingInvoiceQty"
            FROM "DeliveryChallans" dc
            INNER JOIN "AccountInfo" ai ON dc."CustomerAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON dc."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON dc."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON dc."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY dc."ChallanDate" DESC, dc."ChallanID" DESC
        `, params);
        return res.rows;
    }

    static async getChallanById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT dc.*, ai."AccountName" AS "CustomerName", ai."AccountCode" AS "CustomerCode"
            FROM "DeliveryChallans" dc
            INNER JOIN "AccountInfo" ai ON dc."CustomerAccountID" = ai."AccountID"
            WHERE dc."ChallanID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode",
                   GREATEST(0, i."DeliveredQty" - i."InvoicedQty") AS "PendingInvoiceQty"
            FROM "DeliveryChallanItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."ChallanID" = $1 ORDER BY i."LineNo", i."ChallanItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('DeliveryChallan', id) };
    }

    static async getPendingChallanItems(customerId = null) {
        const params = [];
        const conds = [];
        if (customerId) { params.push(Number(customerId)); conds.push(`dc."CustomerAccountID" = $${params.length}`); }
        conds.push(...buildScopeConditions('dc', params));
        const custCond = conds.length ? `AND ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT
                dc."ChallanID", dc."ChallanNo", dc."ChallanDate", dc."CustomerAccountID",
                ai."AccountName" AS "CustomerName", dc."RefSONo",
                COALESCE(NULLIF(dc."Location", ''), NULLIF(ai."City", ''), '') AS "Location",
                COALESCE(NULLIF(ai."Mobile", ''), NULLIF(ai."Phone", ''), '') AS "MobNo",
                i."ChallanItemID", i."ProductID", pr."ProductCode", pr."ProductName",
                i."UnitID", u."UnitCode", i."SourceSOID", i."SourceSOItemID",
                COALESCE(i."Cases", 0) AS "Cases",
                COALESCE(i."MRP", 0) AS "MRP",
                COALESCE(i."GodownName", 'Main Godown') AS "GodownName",
                i."BatchNo", i."MfgDate", i."ExpiryDate",
                i."DeliveredQty", i."InvoicedQty",
                COALESCE(i."FreeQty", 0) AS "FreeQty",
                GREATEST(0, i."DeliveredQty" - i."InvoicedQty") AS "PendingQty",
                i."Rate", i."DiscountPercent", i."TaxPercent"
            FROM "DeliveryChallanItems" i
            INNER JOIN "DeliveryChallans" dc ON i."ChallanID" = dc."ChallanID"
            INNER JOIN "AccountInfo" ai ON dc."CustomerAccountID" = ai."AccountID"
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE dc."Status" IN ('Pending', 'Partial')
              AND (i."DeliveredQty" - i."InvoicedQty") > 0
              ${custCond}
            ORDER BY dc."ChallanDate" DESC, dc."ChallanID" DESC, i."LineNo"
        `, params);
        return res.rows;
    }

    static async createChallan(data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        const { normalized } = calcItems(data.items, 'DeliveredQty');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.DeliveredQty ?? it.Quantity ?? 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);
        const scope = resolveScope(data);
        const challanNo = data.ChallanNo?.trim() || await this.getNextChallanNo();

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "DeliveryChallans" (
                    "ChallanNo", "ChallanDate", "CustomerAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "RefSOID", "RefSONo", "VehicleNo", "TransporterName", "LRNo",
                    "SubTotal", "DiscountAmount", "TaxAmount", "NetAmount",
                    "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,'Pending',$16,$17)
                RETURNING "ChallanID"
            `, [
                challanNo, data.ChallanDate, Number(data.CustomerAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                data.RefSOID ? Number(data.RefSOID) : null, data.RefSONo || '',
                data.VehicleNo || '', data.TransporterName || '', data.LRNo || '',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.netAmount, data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const challanId = hRes.rows[0].ChallanID;
            await persistHeaderErp(client, 'DeliveryChallans', 'ChallanID', challanId, data, totals);
            await saveCharges(client, 'DeliveryChallan', challanId, totals.normCharges);
            const touchedSOs = new Set();

            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "DeliveryChallanItems" (
                        "ChallanID", "LineNo", "ProductID", "UnitID",
                        "SourceSOID", "SourceSOItemID", "BatchNo", "MfgDate", "ExpiryDate",
                        "DeliveredQty", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16)
                    RETURNING "ChallanItemID"
                `, [
                    challanId, item.LineNo, item.ProductID, item.UnitID,
                    item.SourceSOID, item.SourceSOItemID, item.BatchNo, item.MfgDate, item.ExpiryDate,
                    item.Qty, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'DeliveryChallanItems', 'ChallanItemID', iRes.rows[0].ChallanItemID, erpLines[idx]);

                // Reduce overall trading stock & batch stock on dispatch including FreeQty
                const totalDcQty = item.Qty + item.FreeQty;
                await client.query(`
                    UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2
                `, [Math.round(totalDcQty), item.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                    ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: -totalDcQty
                });

                if (item.SourceSOItemID) {
                    const soUp = await client.query(`
                        UPDATE "SalesOrderItems" SET "DeliveredQty" = "DeliveredQty" + $1
                        WHERE "SOItemID" = $2 RETURNING "SOID"
                    `, [item.Qty, item.SourceSOItemID]);
                    if (soUp.rows[0]?.SOID) touchedSOs.add(soUp.rows[0].SOID);
                }
            }
            for (const soId of touchedSOs) await recalcSOStatus(client, soId);
            await client.query('COMMIT');
            return await this.getChallanById(challanId);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async deleteChallan(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "Status" FROM "DeliveryChallans" WHERE "ChallanID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            assertEditable(hRes.rows[0].Status, 'Delivery Challan');
            const items = await client.query(`
                SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate",
                       "DeliveredQty", "FreeQty", "InvoicedQty", "SourceSOItemID"
                FROM "DeliveryChallanItems" WHERE "ChallanID" = $1
            `, [id]);
            if (items.rows.some(it => Number(it.InvoicedQty) > 0)) {
                throw new Error('Cannot delete Delivery Challan because some items are already linked to a Sales Invoice.');
            }
            const touchedSOs = new Set();
            for (const it of items.rows) {
                const totalDcQty = Number(it.DeliveredQty || 0) + Number(it.FreeQty || 0);
                await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalDcQty), it.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                    ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: totalDcQty
                });
                if (it.SourceSOItemID) {
                    const soUp = await client.query(`
                        UPDATE "SalesOrderItems" SET "DeliveredQty" = GREATEST(0, "DeliveredQty" - $1)
                        WHERE "SOItemID" = $2 RETURNING "SOID"
                    `, [it.DeliveredQty, it.SourceSOItemID]);
                    if (soUp.rows[0]?.SOID) touchedSOs.add(soUp.rows[0].SOID);
                }
            }
            await client.query(`DELETE FROM "DeliveryChallans" WHERE "ChallanID" = $1`, [id]);
            for (const soId of touchedSOs) await recalcSOStatus(client, soId);
            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async updateChallan(id, data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        const { normalized } = calcItems(data.items, 'DeliveredQty');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.DeliveredQty ?? it.Quantity ?? 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "ChallanNo", "Status" FROM "DeliveryChallans" WHERE "ChallanID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(hRes.rows[0].Status, 'Delivery Challan');
            const oldItems = await client.query(`
                SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate",
                       "DeliveredQty", "FreeQty", "InvoicedQty", "SourceSOItemID"
                FROM "DeliveryChallanItems" WHERE "ChallanID" = $1
            `, [id]);
            if (oldItems.rows.some(it => Number(it.InvoicedQty) > 0)) {
                throw new Error('Cannot edit Delivery Challan because some items are already linked to a Sales Invoice.');
            }
            const touchedSOs = new Set();
            for (const it of oldItems.rows) {
                const totalOld = Number(it.DeliveredQty || 0) + Number(it.FreeQty || 0);
                await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalOld), it.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                    ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: totalOld
                });
                if (it.SourceSOItemID) {
                    const soUp = await client.query(`UPDATE "SalesOrderItems" SET "DeliveredQty" = GREATEST(0, "DeliveredQty" - $1) WHERE "SOItemID" = $2 RETURNING "SOID"`, [it.DeliveredQty, it.SourceSOItemID]);
                    if (soUp.rows[0]?.SOID) touchedSOs.add(soUp.rows[0].SOID);
                }
            }
            await client.query(`
                UPDATE "DeliveryChallans" SET
                    "ChallanNo" = $2, "ChallanDate" = $3, "CustomerAccountID" = $4,
                    "RefSOID" = $5, "RefSONo" = $6, "VehicleNo" = $7, "TransporterName" = $8, "LRNo" = $9,
                    "SubTotal" = $10, "DiscountAmount" = $11, "TaxAmount" = $12, "NetAmount" = $13,
                    "Remarks" = $14, "ModifiedDate" = NOW()
                WHERE "ChallanID" = $1
            `, [
                id, data.ChallanNo?.trim() || hRes.rows[0].ChallanNo, data.ChallanDate, Number(data.CustomerAccountID),
                data.RefSOID ? Number(data.RefSOID) : null, data.RefSONo || '',
                data.VehicleNo || '', data.TransporterName || '', data.LRNo || '',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.netAmount, data.Remarks || ''
            ]);
            await persistHeaderErp(client, 'DeliveryChallans', 'ChallanID', id, data, totals);
            await saveCharges(client, 'DeliveryChallan', id, totals.normCharges);
            await client.query(`DELETE FROM "DeliveryChallanItems" WHERE "ChallanID" = $1`, [id]);
            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "DeliveryChallanItems" (
                        "ChallanID", "LineNo", "ProductID", "UnitID",
                        "SourceSOID", "SourceSOItemID", "BatchNo", "MfgDate", "ExpiryDate",
                        "DeliveredQty", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16) RETURNING "ChallanItemID"
                `, [
                    id, item.LineNo, item.ProductID, item.UnitID,
                    item.SourceSOID, item.SourceSOItemID, item.BatchNo, item.MfgDate, item.ExpiryDate,
                    item.Qty, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'DeliveryChallanItems', 'ChallanItemID', iRes.rows[0].ChallanItemID, erpLines[idx]);
                const totalDcQty = item.Qty + item.FreeQty;
                await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalDcQty), item.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                    ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: -totalDcQty
                });
                if (item.SourceSOItemID) {
                    const soUp = await client.query(`UPDATE "SalesOrderItems" SET "DeliveredQty" = "DeliveredQty" + $1 WHERE "SOItemID" = $2 RETURNING "SOID"`, [item.Qty, item.SourceSOItemID]);
                    if (soUp.rows[0]?.SOID) touchedSOs.add(soUp.rows[0].SOID);
                }
            }
            for (const soId of touchedSOs) await recalcSOStatus(client, soId);
            await client.query('COMMIT');
            return await this.getChallanById(id);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    // =========================================================================
    // 3. SALES INVOICES (Direct / SO / DC ref + Batch/Expiry + Auto Voucher)
    // =========================================================================
    static async getNextInvoiceNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "SalesInvoices"`);
        return `SINV-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getInvoices() {
        const params = [];
        const conds = buildScopeConditions('s', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT s.*,
                   ai."AccountName" AS "CustomerName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "SalesInvoiceItems" i WHERE i."SaleID" = s."SaleID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "SalesInvoiceItems" i WHERE i."SaleID" = s."SaleID") AS "TotalFreeQty"
            FROM "SalesInvoices" s
            INNER JOIN "AccountInfo" ai ON s."CustomerAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON s."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON s."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON s."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY s."InvoiceDate" DESC, s."SaleID" DESC
        `, params);
        return res.rows;
    }

    static async getInvoiceById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT s.*, ai."AccountName" AS "CustomerName", ai."AccountCode" AS "CustomerCode"
            FROM "SalesInvoices" s
            INNER JOIN "AccountInfo" ai ON s."CustomerAccountID" = ai."AccountID"
            WHERE s."SaleID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode"
            FROM "SalesInvoiceItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."SaleID" = $1 ORDER BY i."LineNo", i."SaleItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('SalesInvoice', id) };
    }

    static async createInvoice(data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        const { normalized } = calcItems(data.items, 'Quantity');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.Quantity || 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);
        const scope = resolveScope(data);
        const netAmount = totals.netAmount;
        const invoiceNo = data.InvoiceNo?.trim() || await this.getNextInvoiceNo();
        const refType = data.RefType || (normalized.some(i => i.SourceChallanItemID) ? 'Challan' : (normalized.some(i => i.SourceSOItemID) ? 'SO' : 'Direct'));

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "SalesInvoices" (
                    "InvoiceNo", "InvoiceDate", "CustomerAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "RefType", "RefID", "RefNo",
                    "SubTotal", "DiscountAmount", "TaxAmount", "RoundOff", "NetAmount",
                    "PaymentMode", "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,'Posted',$16,$17)
                RETURNING "SaleID"
            `, [
                invoiceNo, data.InvoiceDate, Number(data.CustomerAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                refType, data.RefID ? Number(data.RefID) : null, data.RefNo || '',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, netAmount,
                data.PaymentMode || 'Credit', data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const saleId = hRes.rows[0].SaleID;
            await persistHeaderErp(client, 'SalesInvoices', 'SaleID', saleId, data, totals);
            await saveCharges(client, 'SalesInvoice', saleId, totals.normCharges);
            const touchedSOs = new Set();
            const touchedDCs = new Set();

            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "SalesInvoiceItems" (
                        "SaleID", "LineNo", "ProductID", "UnitID",
                        "SourceSOID", "SourceSOItemID", "SourceChallanID", "SourceChallanItemID",
                        "BatchNo", "MfgDate", "ExpiryDate",
                        "Quantity", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18)
                    RETURNING "SaleItemID"
                `, [
                    saleId, item.LineNo, item.ProductID, item.UnitID,
                    item.SourceSOID, item.SourceSOItemID, item.SourceChallanID, item.SourceChallanItemID,
                    item.BatchNo, item.MfgDate, item.ExpiryDate,
                    item.Qty, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'SalesInvoiceItems', 'SaleItemID', iRes.rows[0].SaleItemID, erpLines[idx]);

                if (item.SourceChallanItemID) {
                    // Stock was already reduced by Delivery Challan -> avoid double-deduction!
                    const dcUp = await client.query(`
                        UPDATE "DeliveryChallanItems" SET "InvoicedQty" = "InvoicedQty" + $1
                        WHERE "ChallanItemID" = $2 RETURNING "ChallanID"
                    `, [item.Qty, item.SourceChallanItemID]);
                    if (dcUp.rows[0]?.ChallanID) touchedDCs.add(dcUp.rows[0].ChallanID);
                } else {
                    const totalSaleQty = item.Qty + item.FreeQty;
                    await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalSaleQty), item.ProductID]);
                    await adjustBatchStock(client, {
                        ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                        ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: -totalSaleQty
                    });
                    if (item.SourceSOItemID) {
                        const soUp = await client.query(`
                            UPDATE "SalesOrderItems" SET "BilledQty" = "BilledQty" + $1
                            WHERE "SOItemID" = $2 RETURNING "SOID"
                        `, [item.Qty, item.SourceSOItemID]);
                        if (soUp.rows[0]?.SOID) touchedSOs.add(soUp.rows[0].SOID);
                    }
                }
            }
            for (const soId of touchedSOs) await recalcSOStatus(client, soId);
            for (const dcId of touchedDCs) await recalcChallanStatus(client, dcId);

            // Auto-post balanced double-entry Sales Voucher (Dr Customer, Cr Sales + GST + Charges + Round Off)
            if (netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'sales',
                    docKind: 'invoice',
                    docNo: invoiceNo,
                    partyAccountId: Number(data.CustomerAccountID),
                    rcm: data.RCM || 'NO',
                    preferredMainAccountId: data.SalesAccountID ? Number(data.SalesAccountID) : null,
                    totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `SAL-${invoiceNo}`,
                    VoucherDate: data.InvoiceDate,
                    VoucherType: 'Sales',
                    FirmID: scope.FirmID,
                    BranchID: scope.BranchID,
                    FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: invoiceNo,
                    Narration: `Auto-posted from Sales Invoice ${invoiceNo}${data.RefNo ? ' [Ref: ' + data.RefNo + ']' : ''}`,
                    lines
                }, client);
                await client.query(`UPDATE "SalesInvoices" SET "VoucherID" = $1 WHERE "SaleID" = $2`, [voucher.VoucherID, saleId]);
            }

            await client.query('COMMIT');
            return await this.getInvoiceById(saleId);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async updateInvoice(id, data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        const { normalized } = calcItems(data.items, 'Quantity');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.Quantity || 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);
        const scope = resolveScope(data);
        const netAmount = totals.netAmount;
        const refType = data.RefType || (normalized.some(i => i.SourceChallanItemID) ? 'Challan' : (normalized.some(i => i.SourceSOItemID) ? 'SO' : 'Direct'));

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "InvoiceNo", "Status", "VoucherID" FROM "SalesInvoices" WHERE "SaleID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(hRes.rows[0].Status, 'Sales Invoice');
            const invoiceNo = data.InvoiceNo?.trim() || hRes.rows[0].InvoiceNo;
            const oldVoucherId = hRes.rows[0].VoucherID;

            const oldItems = await client.query(`
                SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate",
                       "Quantity", "FreeQty", "SourceSOItemID", "SourceChallanItemID"
                FROM "SalesInvoiceItems" WHERE "SaleID" = $1
            `, [id]);
            const touchedSOs = new Set();
            const touchedDCs = new Set();
            for (const it of oldItems.rows) {
                if (it.SourceChallanItemID) {
                    const dcUp = await client.query(`UPDATE "DeliveryChallanItems" SET "InvoicedQty" = GREATEST(0, "InvoicedQty" - $1) WHERE "ChallanItemID" = $2 RETURNING "ChallanID"`, [it.Quantity, it.SourceChallanItemID]);
                    if (dcUp.rows[0]?.ChallanID) touchedDCs.add(dcUp.rows[0].ChallanID);
                } else {
                    const totalOld = Number(it.Quantity || 0) + Number(it.FreeQty || 0);
                    await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalOld), it.ProductID]);
                    await adjustBatchStock(client, {
                        ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                        ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: totalOld
                    });
                    if (it.SourceSOItemID) {
                        const soUp = await client.query(`UPDATE "SalesOrderItems" SET "BilledQty" = GREATEST(0, "BilledQty" - $1) WHERE "SOItemID" = $2 RETURNING "SOID"`, [it.Quantity, it.SourceSOItemID]);
                        if (soUp.rows[0]?.SOID) touchedSOs.add(soUp.rows[0].SOID);
                    }
                }
            }
            if (oldVoucherId) {
                await client.query(`UPDATE "SalesInvoices" SET "VoucherID" = NULL WHERE "SaleID" = $1`, [id]);
                await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [oldVoucherId]);
            }
            await client.query(`
                UPDATE "SalesInvoices" SET
                    "InvoiceNo" = $2, "InvoiceDate" = $3, "CustomerAccountID" = $4,
                    "RefType" = $5, "RefID" = $6, "RefNo" = $7,
                    "SubTotal" = $8, "DiscountAmount" = $9, "TaxAmount" = $10, "RoundOff" = $11, "NetAmount" = $12,
                    "PaymentMode" = $13, "Remarks" = $14, "ModifiedDate" = NOW()
                WHERE "SaleID" = $1
            `, [
                id, invoiceNo, data.InvoiceDate, Number(data.CustomerAccountID),
                refType, data.RefID ? Number(data.RefID) : null, data.RefNo || '',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, netAmount,
                data.PaymentMode || 'Credit', data.Remarks || ''
            ]);
            await persistHeaderErp(client, 'SalesInvoices', 'SaleID', id, data, totals);
            await saveCharges(client, 'SalesInvoice', id, totals.normCharges);
            await client.query(`DELETE FROM "SalesInvoiceItems" WHERE "SaleID" = $1`, [id]);
            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "SalesInvoiceItems" (
                        "SaleID", "LineNo", "ProductID", "UnitID",
                        "SourceSOID", "SourceSOItemID", "SourceChallanID", "SourceChallanItemID",
                        "BatchNo", "MfgDate", "ExpiryDate",
                        "Quantity", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18) RETURNING "SaleItemID"
                `, [
                    id, item.LineNo, item.ProductID, item.UnitID,
                    item.SourceSOID, item.SourceSOItemID, item.SourceChallanID, item.SourceChallanItemID,
                    item.BatchNo, item.MfgDate, item.ExpiryDate,
                    item.Qty, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'SalesInvoiceItems', 'SaleItemID', iRes.rows[0].SaleItemID, erpLines[idx]);
                if (item.SourceChallanItemID) {
                    const dcUp = await client.query(`UPDATE "DeliveryChallanItems" SET "InvoicedQty" = "InvoicedQty" + $1 WHERE "ChallanItemID" = $2 RETURNING "ChallanID"`, [item.Qty, item.SourceChallanItemID]);
                    if (dcUp.rows[0]?.ChallanID) touchedDCs.add(dcUp.rows[0].ChallanID);
                } else {
                    const totalSaleQty = item.Qty + item.FreeQty;
                    await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalSaleQty), item.ProductID]);
                    await adjustBatchStock(client, {
                        ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                        ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: -totalSaleQty
                    });
                    if (item.SourceSOItemID) {
                        const soUp = await client.query(`UPDATE "SalesOrderItems" SET "BilledQty" = "BilledQty" + $1 WHERE "SOItemID" = $2 RETURNING "SOID"`, [item.Qty, item.SourceSOItemID]);
                        if (soUp.rows[0]?.SOID) touchedSOs.add(soUp.rows[0].SOID);
                    }
                }
            }
            for (const soId of touchedSOs) await recalcSOStatus(client, soId);
            for (const dcId of touchedDCs) await recalcChallanStatus(client, dcId);
            if (netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'sales', docKind: 'invoice', docNo: invoiceNo,
                    partyAccountId: Number(data.CustomerAccountID), rcm: data.RCM || 'NO',
                    preferredMainAccountId: data.SalesAccountID ? Number(data.SalesAccountID) : null, totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `SAL-${invoiceNo}`, VoucherDate: data.InvoiceDate, VoucherType: 'Sales',
                    FirmID: scope.FirmID, BranchID: scope.BranchID, FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: invoiceNo,
                    Narration: `Auto-posted from Sales Invoice ${invoiceNo}${data.RefNo ? ' [Ref: ' + data.RefNo + ']' : ''}`,
                    lines
                }, client);
                await client.query(`UPDATE "SalesInvoices" SET "VoucherID" = $1 WHERE "SaleID" = $2`, [voucher.VoucherID, id]);
            }
            await client.query('COMMIT');
            return await this.getInvoiceById(id);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async deleteInvoice(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "VoucherID", "Status" FROM "SalesInvoices" WHERE "SaleID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            assertEditable(hRes.rows[0].Status, 'Sales Invoice');

            const items = await client.query(`
                SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate",
                       "Quantity", "FreeQty", "SourceSOItemID", "SourceChallanItemID"
                FROM "SalesInvoiceItems" WHERE "SaleID" = $1
            `, [id]);
            const touchedSOs = new Set();
            const touchedDCs = new Set();

            for (const it of items.rows) {
                if (it.SourceChallanItemID) {
                    const dcUp = await client.query(`
                        UPDATE "DeliveryChallanItems" SET "InvoicedQty" = GREATEST(0, "InvoicedQty" - $1)
                        WHERE "ChallanItemID" = $2 RETURNING "ChallanID"
                    `, [it.Quantity, it.SourceChallanItemID]);
                    if (dcUp.rows[0]?.ChallanID) touchedDCs.add(dcUp.rows[0].ChallanID);
                } else {
                    const totalSaleQty = Number(it.Quantity || 0) + Number(it.FreeQty || 0);
                    await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalSaleQty), it.ProductID]);
                    await adjustBatchStock(client, {
                        ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                        ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: totalSaleQty
                    });
                    if (it.SourceSOItemID) {
                        const soUp = await client.query(`
                            UPDATE "SalesOrderItems" SET "BilledQty" = GREATEST(0, "BilledQty" - $1)
                            WHERE "SOItemID" = $2 RETURNING "SOID"
                        `, [it.Quantity, it.SourceSOItemID]);
                        if (soUp.rows[0]?.SOID) touchedSOs.add(soUp.rows[0].SOID);
                    }
                }
            }
            await deleteCharges(client, 'SalesInvoice', id);
            const voucherId = hRes.rows[0].VoucherID;
            await client.query(`DELETE FROM "SalesInvoices" WHERE "SaleID" = $1`, [id]);
            if (voucherId) await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [voucherId]);
            for (const soId of touchedSOs) await recalcSOStatus(client, soId);
            for (const dcId of touchedDCs) await recalcChallanStatus(client, dcId);
            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    // =========================================================================
    // 4. SALES RETURNS (Credit Note + Batch/Expiry + Increases Stock)
    // =========================================================================
    static async getNextReturnNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "SalesReturns"`);
        return `SRET-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getReturns() {
        const params = [];
        const conds = buildScopeConditions('r', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT r.*,
                   ai."AccountName" AS "CustomerName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "SalesReturnItems" i WHERE i."ReturnID" = r."ReturnID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "SalesReturnItems" i WHERE i."ReturnID" = r."ReturnID") AS "TotalFreeQty"
            FROM "SalesReturns" r
            INNER JOIN "AccountInfo" ai ON r."CustomerAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON r."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON r."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON r."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY r."ReturnDate" DESC, r."ReturnID" DESC
        `, params);
        return res.rows;
    }

    static async getReturnById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT r.*, ai."AccountName" AS "CustomerName", ai."AccountCode" AS "CustomerCode"
            FROM "SalesReturns" r
            INNER JOIN "AccountInfo" ai ON r."CustomerAccountID" = ai."AccountID"
            WHERE r."ReturnID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode"
            FROM "SalesReturnItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."ReturnID" = $1 ORDER BY i."LineNo", i."ReturnItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('SalesReturn', id) };
    }

    static async createReturn(data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        const { normalized } = calcItems(data.items, 'ReturnQty');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.ReturnQty ?? it.Quantity ?? 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);
        const scope = resolveScope(data);
        const netAmount = totals.netAmount;
        const returnNo = data.ReturnNo?.trim() || await this.getNextReturnNo();

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "SalesReturns" (
                    "ReturnNo", "ReturnDate", "CustomerAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "SourceSaleID", "SourceInvoiceNo", "Reason",
                    "SubTotal", "DiscountAmount", "TaxAmount", "NetAmount",
                    "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,'Posted',$14,$15)
                RETURNING "ReturnID"
            `, [
                returnNo, data.ReturnDate, Number(data.CustomerAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                data.SourceSaleID ? Number(data.SourceSaleID) : null,
                data.SourceInvoiceNo || '', data.Reason || 'Damaged / Defective',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, netAmount, data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const returnId = hRes.rows[0].ReturnID;
            await persistHeaderErp(client, 'SalesReturns', 'ReturnID', returnId, data, totals);
            await saveCharges(client, 'SalesReturn', returnId, totals.normCharges);
            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "SalesReturnItems" (
                        "ReturnID", "LineNo", "ProductID", "UnitID", "SourceSaleItemID",
                        "BatchNo", "MfgDate", "ExpiryDate",
                        "ReturnQty", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
                    RETURNING "ReturnItemID"
                `, [
                    returnId, item.LineNo, item.ProductID, item.UnitID, item.SourceSaleItemID,
                    item.BatchNo, item.MfgDate, item.ExpiryDate,
                    item.Qty, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'SalesReturnItems', 'ReturnItemID', iRes.rows[0].ReturnItemID, erpLines[idx]);
                const totalRetQty = item.Qty + item.FreeQty;
                await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalRetQty), item.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                    ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: totalRetQty
                });
            }

            // Auto-post balanced Credit Note voucher (Dr Sales Debit Note + GST + Charges + Round Off, Cr Customer)
            if (netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'sales',
                    docKind: 'return',
                    docNo: returnNo,
                    partyAccountId: Number(data.CustomerAccountID),
                    rcm: data.RCM || 'NO',
                    preferredMainAccountId: data.SalesAccountID ? Number(data.SalesAccountID) : null,
                    totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `CN-${returnNo}`,
                    VoucherDate: data.ReturnDate,
                    VoucherType: 'SalesReturn',
                    FirmID: scope.FirmID,
                    BranchID: scope.BranchID,
                    FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: returnNo,
                    Narration: `Sales Return / Credit Note ${returnNo}${data.SourceInvoiceNo ? ' (Inv ' + data.SourceInvoiceNo + ')' : ''}`,
                    lines
                }, client);
                await client.query(`UPDATE "SalesReturns" SET "VoucherID" = $1 WHERE "ReturnID" = $2`, [voucher.VoucherID, returnId]);
            }

            await client.query('COMMIT');
            return await this.getReturnById(returnId);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async updateReturn(id, data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        const { normalized } = calcItems(data.items, 'ReturnQty');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.ReturnQty ?? it.Quantity ?? 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);
        const scope = resolveScope(data);
        const netAmount = totals.netAmount;

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "ReturnNo", "Status", "VoucherID" FROM "SalesReturns" WHERE "ReturnID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(hRes.rows[0].Status, 'Sales Return');
            const returnNo = data.ReturnNo?.trim() || hRes.rows[0].ReturnNo;
            const oldVoucherId = hRes.rows[0].VoucherID;

            const oldItems = await client.query(`SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate", "ReturnQty", "FreeQty" FROM "SalesReturnItems" WHERE "ReturnID" = $1`, [id]);
            for (const it of oldItems.rows) {
                const totalOld = Number(it.ReturnQty || 0) + Number(it.FreeQty || 0);
                await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalOld), it.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                    ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: -totalOld
                });
            }
            if (oldVoucherId) {
                await client.query(`UPDATE "SalesReturns" SET "VoucherID" = NULL WHERE "ReturnID" = $1`, [id]);
                await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [oldVoucherId]);
            }
            await client.query(`
                UPDATE "SalesReturns" SET
                    "ReturnNo" = $2, "ReturnDate" = $3, "CustomerAccountID" = $4,
                    "SourceSaleID" = $5, "SourceInvoiceNo" = $6, "Reason" = $7,
                    "SubTotal" = $8, "DiscountAmount" = $9, "TaxAmount" = $10, "NetAmount" = $11,
                    "Remarks" = $12, "ModifiedDate" = NOW()
                WHERE "ReturnID" = $1
            `, [
                id, returnNo, data.ReturnDate, Number(data.CustomerAccountID),
                data.SourceSaleID ? Number(data.SourceSaleID) : null,
                data.SourceInvoiceNo || '', data.Reason || 'Damaged / Defective',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, netAmount, data.Remarks || ''
            ]);
            await persistHeaderErp(client, 'SalesReturns', 'ReturnID', id, data, totals);
            await saveCharges(client, 'SalesReturn', id, totals.normCharges);
            await client.query(`DELETE FROM "SalesReturnItems" WHERE "ReturnID" = $1`, [id]);
            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "SalesReturnItems" (
                        "ReturnID", "LineNo", "ProductID", "UnitID", "SourceSaleItemID",
                        "BatchNo", "MfgDate", "ExpiryDate",
                        "ReturnQty", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15) RETURNING "ReturnItemID"
                `, [
                    id, item.LineNo, item.ProductID, item.UnitID, item.SourceSaleItemID,
                    item.BatchNo, item.MfgDate, item.ExpiryDate,
                    item.Qty, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'SalesReturnItems', 'ReturnItemID', iRes.rows[0].ReturnItemID, erpLines[idx]);
                const totalRet = item.Qty + item.FreeQty;
                await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalRet), item.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                    ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: totalRet
                });
            }
            if (netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'sales', docKind: 'return', docNo: returnNo,
                    partyAccountId: Number(data.CustomerAccountID), rcm: data.RCM || 'NO',
                    preferredMainAccountId: data.SalesAccountID ? Number(data.SalesAccountID) : null, totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `CN-${returnNo}`, VoucherDate: data.ReturnDate, VoucherType: 'SalesReturn',
                    FirmID: scope.FirmID, BranchID: scope.BranchID, FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: returnNo,
                    Narration: `Sales Return / Credit Note ${returnNo}${data.SourceInvoiceNo ? ' (Inv ' + data.SourceInvoiceNo + ')' : ''}`,
                    lines
                }, client);
                await client.query(`UPDATE "SalesReturns" SET "VoucherID" = $1 WHERE "ReturnID" = $2`, [voucher.VoucherID, id]);
            }
            await client.query('COMMIT');
            return await this.getReturnById(id);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async deleteReturn(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "VoucherID", "Status" FROM "SalesReturns" WHERE "ReturnID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            assertEditable(hRes.rows[0].Status, 'Sales Return');
            const items = await client.query(`SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate", "ReturnQty", "FreeQty" FROM "SalesReturnItems" WHERE "ReturnID" = $1`, [id]);
            for (const it of items.rows) {
                const totalRetQty = Number(it.ReturnQty || 0) + Number(it.FreeQty || 0);
                await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalRetQty), it.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                    ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: -totalRetQty
                });
            }
            await deleteCharges(client, 'SalesReturn', id);
            const voucherId = hRes.rows[0].VoucherID;
            await client.query(`DELETE FROM "SalesReturns" WHERE "ReturnID" = $1`, [id]);
            if (voucherId) await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [voucherId]);
            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    // =========================================================================
    // 5. OTHER SALES (NON-TRADING: Service, Asset Sale, Scrap, Commission)
    // =========================================================================
    static async getNextOtherBillNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "OtherSales"`);
        return `OSAL-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getOtherSales() {
        const params = [];
        const conds = buildScopeConditions('os', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT os.*,
                   ai."AccountName" AS "CustomerName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "OtherSaleItems" i WHERE i."OtherSaleID" = os."OtherSaleID") AS "ItemCount"
            FROM "OtherSales" os
            INNER JOIN "AccountInfo" ai ON os."CustomerAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON os."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON os."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON os."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY os."BillDate" DESC, os."OtherSaleID" DESC
        `, params);
        return res.rows;
    }

    static async getOtherSaleById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT os.*, ai."AccountName" AS "CustomerName", ai."AccountCode" AS "CustomerCode"
            FROM "OtherSales" os
            INNER JOIN "AccountInfo" ai ON os."CustomerAccountID" = ai."AccountID"
            WHERE os."OtherSaleID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, ia."AccountCode" AS "IncomeAccountCode", ia."AccountName" AS "IncomeAccountName"
            FROM "OtherSaleItems" i
            INNER JOIN "AccountInfo" ia ON i."IncomeAccountID" = ia."AccountID"
            WHERE i."OtherSaleID" = $1 ORDER BY i."LineNo", i."OtherItemID"
        `, [id]);
        const charges = await getCharges('OtherSale', id);
        return { ...hRes.rows[0], items: iRes.rows, charges };
    }

    static async createOtherSale(data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        if (!Array.isArray(data.items) || data.items.length === 0) throw new Error('At least one service / income line is required.');

        const partyType = data.PartyType || 'Local';
        const normalized = data.items.map((it, idx) => {
            if (!it.IncomeAccountID) throw new Error(`Line ${idx + 1}: Income / Asset Ledger Account is required.`);
            const qty = Number(it.Quantity || 1);
            if (qty <= 0) throw new Error(`Line ${idx + 1}: Quantity must be greater than 0.`);
            const erp = computeLineErp(it, qty, partyType);
            return {
                LineNo: idx + 1,
                IncomeAccountID: Number(it.IncomeAccountID),
                Description: (it.Description || `${data.Category || 'Service'} Bill`).trim(),
                HSNSAC: (it.HSNSAC || '').trim(),
                Quantity: qty,
                Rate: Number(it.Rate || 0),
                DiscountPercent: Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0)),
                TaxPercent: Number(it.TaxPercent || (erp.SGSTPercent + erp.CGSTPercent + erp.IGSTPercent) || 0),
                TaxAmount: erp.TaxAmount,
                LineTotal: erp.LineTotal,
                erp
            };
        });
        const totals = computeHeaderErpTotals(data, normalized.map(n => n.erp), data.charges || []);
        const scope = resolveScope(data);
        const netAmount = totals.netAmount;
        const billNo = data.BillNo?.trim() || await this.getNextOtherBillNo();

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "OtherSales" (
                    "BillNo", "BillDate", "CustomerAccountID",
                    "FirmID", "BranchID", "FinancialYearID", "Category",
                    "SubTotal", "DiscountAmount", "TaxAmount", "RoundOff", "NetAmount",
                    "PaymentMode", "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,'Posted',$14,$15)
                RETURNING "OtherSaleID"
            `, [
                billNo, data.BillDate, Number(data.CustomerAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                data.Category || 'Service',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, netAmount,
                data.PaymentMode || 'Credit', data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const osId = hRes.rows[0].OtherSaleID;
            await persistHeaderErp(client, 'OtherSales', 'OtherSaleID', osId, data, totals);
            await saveCharges(client, 'OtherSale', osId, totals.normCharges);
            for (const item of normalized) {
                await client.query(`
                    INSERT INTO "OtherSaleItems" (
                        "OtherSaleID", "LineNo", "IncomeAccountID", "Description", "HSNSAC",
                        "Quantity", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
                `, [osId, item.LineNo, item.IncomeAccountID, item.Description, item.HSNSAC, item.Quantity, item.Rate, item.DiscountPercent, item.TaxPercent, item.TaxAmount, item.LineTotal]);
            }

            if (netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'sales',
                    docKind: 'other',
                    docNo: billNo,
                    partyAccountId: Number(data.CustomerAccountID),
                    rcm: data.RCM || 'NO',
                    mainAccountLines: normalized.map(it => ({
                        AccountID: it.IncomeAccountID,
                        TaxableAmount: it.erp.TaxableAmount,
                        Narration: `${data.Category || 'Service'}: ${it.Description}`
                    })),
                    totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `OSV-${billNo}`,
                    VoucherDate: data.BillDate,
                    VoucherType: 'Sales',
                    FirmID: scope.FirmID,
                    BranchID: scope.BranchID,
                    FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: billNo,
                    Narration: `Other Sales (${data.Category || 'Service'}) ${billNo}`,
                    lines
                }, client);
                await client.query(`UPDATE "OtherSales" SET "VoucherID" = $1 WHERE "OtherSaleID" = $2`, [voucher.VoucherID, osId]);
            }

            await client.query('COMMIT');
            return await this.getOtherSaleById(osId);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async updateOtherSale(id, data) {
        if (!data.CustomerAccountID) throw new Error('Customer account is required.');
        if (!Array.isArray(data.items) || data.items.length === 0) throw new Error('At least one service / income line is required.');
        const partyType = data.PartyType || 'Local';
        const normalized = data.items.map((it, idx) => {
            if (!it.IncomeAccountID) throw new Error(`Line ${idx + 1}: Income / Asset Ledger Account is required.`);
            const qty = Number(it.Quantity || 1);
            if (qty <= 0) throw new Error(`Line ${idx + 1}: Quantity must be greater than 0.`);
            const erp = computeLineErp(it, qty, partyType);
            return {
                LineNo: idx + 1, IncomeAccountID: Number(it.IncomeAccountID),
                Description: (it.Description || `${data.Category || 'Service'} Bill`).trim(),
                HSNSAC: (it.HSNSAC || '').trim(), Quantity: qty, Rate: Number(it.Rate || 0),
                DiscountPercent: Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0)),
                TaxPercent: Number(it.TaxPercent || (erp.SGSTPercent + erp.CGSTPercent + erp.IGSTPercent) || 0),
                TaxAmount: erp.TaxAmount, LineTotal: erp.LineTotal, erp
            };
        });
        const totals = computeHeaderErpTotals(data, normalized.map(n => n.erp), data.charges || []);
        const scope = resolveScope(data);
        const netAmount = totals.netAmount;

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "BillNo", "Status", "VoucherID" FROM "OtherSales" WHERE "OtherSaleID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(hRes.rows[0].Status, 'Other Sale');
            const billNo = data.BillNo?.trim() || hRes.rows[0].BillNo;
            const oldVoucherId = hRes.rows[0].VoucherID;
            if (oldVoucherId) {
                await client.query(`UPDATE "OtherSales" SET "VoucherID" = NULL WHERE "OtherSaleID" = $1`, [id]);
                await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [oldVoucherId]);
            }
            await client.query(`
                UPDATE "OtherSales" SET
                    "BillNo" = $2, "BillDate" = $3, "CustomerAccountID" = $4, "Category" = $5,
                    "SubTotal" = $6, "DiscountAmount" = $7, "TaxAmount" = $8, "RoundOff" = $9, "NetAmount" = $10,
                    "PaymentMode" = $11, "Remarks" = $12, "ModifiedDate" = NOW()
                WHERE "OtherSaleID" = $1
            `, [
                id, billNo, data.BillDate, Number(data.CustomerAccountID), data.Category || 'Service',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, netAmount,
                data.PaymentMode || 'Credit', data.Remarks || ''
            ]);
            await persistHeaderErp(client, 'OtherSales', 'OtherSaleID', id, data, totals);
            await saveCharges(client, 'OtherSale', id, totals.normCharges);
            await client.query(`DELETE FROM "OtherSaleItems" WHERE "OtherSaleID" = $1`, [id]);
            for (const item of normalized) {
                await client.query(`
                    INSERT INTO "OtherSaleItems" (
                        "OtherSaleID", "LineNo", "IncomeAccountID", "Description", "HSNSAC",
                        "Quantity", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
                `, [id, item.LineNo, item.IncomeAccountID, item.Description, item.HSNSAC, item.Quantity, item.Rate, item.DiscountPercent, item.TaxPercent, item.TaxAmount, item.LineTotal]);
            }
            if (netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'sales', docKind: 'other', docNo: billNo,
                    partyAccountId: Number(data.CustomerAccountID), rcm: data.RCM || 'NO',
                    mainAccountLines: normalized.map(it => ({ AccountID: it.IncomeAccountID, TaxableAmount: it.erp.TaxableAmount, Narration: `${data.Category || 'Service'}: ${it.Description}` })),
                    totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `OSV-${billNo}`, VoucherDate: data.BillDate, VoucherType: 'Sales',
                    FirmID: scope.FirmID, BranchID: scope.BranchID, FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: billNo, Narration: `Other Sales (${data.Category || 'Service'}) ${billNo}`, lines
                }, client);
                await client.query(`UPDATE "OtherSales" SET "VoucherID" = $1 WHERE "OtherSaleID" = $2`, [voucher.VoucherID, id]);
            }
            await client.query('COMMIT');
            return await this.getOtherSaleById(id);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async deleteOtherSale(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "VoucherID", "Status" FROM "OtherSales" WHERE "OtherSaleID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            assertEditable(hRes.rows[0].Status, 'Other Sale');
            await deleteCharges(client, 'OtherSale', id);
            const voucherId = hRes.rows[0].VoucherID;
            await client.query(`DELETE FROM "OtherSales" WHERE "OtherSaleID" = $1`, [id]);
            if (voucherId) await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [voucherId]);
            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }
}

module.exports = { SalesCycleModel, recalcSOStatus, recalcChallanStatus };
