const { getPool } = require('../config/database');
const VoucherModel = require('./VoucherModel');
const { adjustBatchStock } = require('./BatchStockHelper');
const { computeLineErp, computeHeaderErpTotals, persistHeaderErp, persistLineErp, saveCharges, getCharges, deleteCharges } = require('./ErpCalcHelper');
const { buildPostingLines } = require('./AccountPostingHelper');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');

function calcProductItems(items, qtyKey = 'Quantity') {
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
            SourcePOID: it.SourcePOID ? Number(it.SourcePOID) : null,
            SourcePOItemID: it.SourcePOItemID ? Number(it.SourcePOItemID) : null,
            SourceInvoiceItemID: it.SourceInvoiceItemID ? Number(it.SourceInvoiceItemID) : null,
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
    subTotal = Number(subTotal.toFixed(2));
    totalTax = Number(totalTax.toFixed(2));
    return { normalized, subTotal, totalTax };
}

async function recalcPOStatus(client, poId) {
    if (!poId) return;
    const res = await client.query(`
        SELECT
            COALESCE(SUM("OrderedQty"), 0) AS ordered_total,
            COALESCE(SUM("ReceivedQty" + "BilledQty"), 0) AS done_total,
            BOOL_AND(("ReceivedQty" + "BilledQty") >= "OrderedQty") AS all_done
        FROM "PurchaseOrderItems"
        WHERE "POID" = $1
    `, [poId]);
    const row = res.rows[0];
    let status = 'Pending';
    if (Number(row.done_total) > 0) {
        status = row.all_done ? 'Completed' : 'Partial';
    }
    await client.query(`UPDATE "PurchaseOrders" SET "Status" = $2, "ModifiedDate" = NOW() WHERE "POID" = $1`, [poId, status]);
}

async function recalcInwardStatus(client, inwardId) {
    if (!inwardId) return;
    const res = await client.query(`
        SELECT
            COALESCE(SUM("InvoicedQty"), 0) AS inv_total,
            BOOL_AND("InvoicedQty" >= "ReceivedQty") AS all_done
        FROM "PurchaseInwardItems"
        WHERE "InwardID" = $1
    `, [inwardId]);
    const row = res.rows[0];
    let status = 'Pending';
    if (Number(row.inv_total) > 0) {
        status = row.all_done ? 'Completed' : 'Partial';
    }
    await client.query(`UPDATE "PurchaseInwards" SET "Status" = $2, "ModifiedDate" = NOW() WHERE "InwardID" = $1`, [inwardId, status]);
}

class PurchaseCycleModel {
    // =========================================================================
    // 1. PURCHASE ORDERS
    // =========================================================================
    static async getNextPONo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "PurchaseOrders"`);
        return `PO-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getPOs() {
        const params = [];
        const conds = buildScopeConditions('po', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT po.*,
                   ai."AccountName" AS "SupplierName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "PurchaseOrderItems" i WHERE i."POID" = po."POID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "PurchaseOrderItems" i WHERE i."POID" = po."POID") AS "TotalFreeQty",
                   (SELECT COALESCE(SUM(GREATEST(0, i."OrderedQty" - i."ReceivedQty" - i."BilledQty")), 0)
                    FROM "PurchaseOrderItems" i WHERE i."POID" = po."POID") AS "PendingQty"
            FROM "PurchaseOrders" po
            INNER JOIN "AccountInfo" ai ON po."SupplierAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON po."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON po."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON po."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY po."PODate" DESC, po."POID" DESC
        `, params);
        return res.rows;
    }

    static async getPOById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT po.*, ai."AccountName" AS "SupplierName", ai."AccountCode" AS "SupplierCode"
            FROM "PurchaseOrders" po
            INNER JOIN "AccountInfo" ai ON po."SupplierAccountID" = ai."AccountID"
            WHERE po."POID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode",
                   GREATEST(0, i."OrderedQty" - i."ReceivedQty" - i."BilledQty") AS "PendingQty"
            FROM "PurchaseOrderItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."POID" = $1
            ORDER BY i."LineNo", i."POItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('PurchaseOrder', id) };
    }

    static async getPendingPOItems(supplierId = null) {
        const params = [];
        const conds = [];
        if (supplierId) {
            params.push(Number(supplierId));
            conds.push(`po."SupplierAccountID" = $${params.length}`);
        }
        conds.push(...buildScopeConditions('po', params));
        const supCond = conds.length ? `AND ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT
                po."POID", po."PONo", po."PODate", po."SupplierAccountID",
                ai."AccountName" AS "SupplierName",
                COALESCE(NULLIF(po."Location", ''), NULLIF(ai."City", ''), '') AS "Location",
                COALESCE(NULLIF(ai."Mobile", ''), NULLIF(ai."Phone", ''), '') AS "MobNo",
                i."POItemID", i."ProductID", pr."ProductCode", pr."ProductName",
                i."UnitID", u."UnitCode",
                COALESCE(i."Cases", 0) AS "Cases",
                COALESCE(i."MRP", 0) AS "MRP",
                COALESCE(i."GodownName", 'Main Godown') AS "GodownName",
                i."OrderedQty", i."ReceivedQty", i."BilledQty",
                COALESCE(i."FreeQty", 0) AS "FreeQty",
                GREATEST(0, i."OrderedQty" - i."ReceivedQty" - i."BilledQty") AS "PendingQty",
                i."Rate", i."DiscountPercent", i."TaxPercent"
            FROM "PurchaseOrderItems" i
            INNER JOIN "PurchaseOrders" po ON i."POID" = po."POID"
            INNER JOIN "AccountInfo" ai ON po."SupplierAccountID" = ai."AccountID"
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE po."Status" IN ('Pending', 'Partial')
              AND (i."OrderedQty" - i."ReceivedQty" - i."BilledQty") > 0
              ${supCond}
            ORDER BY po."PODate" DESC, po."POID" DESC, i."LineNo"
        `, params);
        return res.rows;
    }

    static async createPO(data) {
        if (!data.SupplierAccountID) throw new Error('Supplier account is required.');
        const { normalized, subTotal, totalTax } = calcProductItems(data.items, 'OrderedQty');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.OrderedQty ?? it.Quantity ?? 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);
        const scope = resolveScope(data);
        const poNo = data.PONo?.trim() || await this.getNextPONo();

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "PurchaseOrders" (
                    "PONo", "PODate", "ExpectedDate", "SupplierAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "SubTotal", "DiscountAmount", "TaxAmount", "NetAmount",
                    "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,'Pending',$12,$13)
                RETURNING "POID"
            `, [
                poNo, data.PODate, data.ExpectedDate || null, Number(data.SupplierAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.netAmount, data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const poId = hRes.rows[0].POID;
            await persistHeaderErp(client, 'PurchaseOrders', 'POID', poId, data, totals);
            await saveCharges(client, 'PurchaseOrder', poId, totals.normCharges);

            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "PurchaseOrderItems" (
                        "POID", "LineNo", "ProductID", "UnitID", "OrderedQty", "FreeQty",
                        "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
                    RETURNING "POItemID"
                `, [
                    poId, item.LineNo, item.ProductID, item.UnitID, item.Qty, item.FreeQty,
                    item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'PurchaseOrderItems', 'POItemID', iRes.rows[0].POItemID, erpLines[idx]);
            }
            await client.query('COMMIT');
            return await this.getPOById(poId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async deletePO(id) {
        const res = await getPool().query(`SELECT "ReceivedQty", "BilledQty" FROM "PurchaseOrderItems" WHERE "POID" = $1`, [id]);
        if (res.rows.length === 0) return false;
        const used = res.rows.some(r => Number(r.ReceivedQty) > 0 || Number(r.BilledQty) > 0);
        if (used) throw new Error('Cannot delete PO because some items are already received (Inward) or billed (Purchase Invoice).');
        await getPool().query(`DELETE FROM "PurchaseOrders" WHERE "POID" = $1`, [id]);
        return true;
    }

    // =========================================================================
    // 2. PURCHASE INWARDS / GRN
    // =========================================================================
    static async getNextInwardNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "PurchaseInwards"`);
        return `GRN-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getInwards() {
        const params = [];
        const conds = buildScopeConditions('w', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT w.*,
                   ai."AccountName" AS "SupplierName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "PurchaseInwardItems" i WHERE i."InwardID" = w."InwardID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "PurchaseInwardItems" i WHERE i."InwardID" = w."InwardID") AS "TotalFreeQty",
                   (SELECT COALESCE(SUM(GREATEST(0, i."ReceivedQty" - i."InvoicedQty")), 0)
                    FROM "PurchaseInwardItems" i WHERE i."InwardID" = w."InwardID") AS "PendingInvoiceQty"
            FROM "PurchaseInwards" w
            INNER JOIN "AccountInfo" ai ON w."SupplierAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON w."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON w."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON w."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY w."InwardDate" DESC, w."InwardID" DESC
        `, params);
        return res.rows;
    }

    static async getInwardById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT w.*, ai."AccountName" AS "SupplierName", ai."AccountCode" AS "SupplierCode"
            FROM "PurchaseInwards" w
            INNER JOIN "AccountInfo" ai ON w."SupplierAccountID" = ai."AccountID"
            WHERE w."InwardID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode",
                   GREATEST(0, i."ReceivedQty" - i."InvoicedQty") AS "PendingInvoiceQty"
            FROM "PurchaseInwardItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."InwardID" = $1
            ORDER BY i."LineNo", i."InwardItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('PurchaseInward', id) };
    }

    static async getPendingInwardItems(supplierId = null) {
        const params = [];
        const conds = [];
        if (supplierId) {
            params.push(Number(supplierId));
            conds.push(`w."SupplierAccountID" = $${params.length}`);
        }
        conds.push(...buildScopeConditions('w', params));
        const supCond = conds.length ? `AND ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT
                w."InwardID", w."InwardNo", w."InwardDate", w."SupplierAccountID",
                ai."AccountName" AS "SupplierName", w."ChallanNo", w."RefPONo",
                COALESCE(NULLIF(w."Location", ''), NULLIF(ai."City", ''), '') AS "Location",
                COALESCE(NULLIF(ai."Mobile", ''), NULLIF(ai."Phone", ''), '') AS "MobNo",
                i."InwardItemID", i."ProductID", pr."ProductCode", pr."ProductName",
                i."UnitID", u."UnitCode", i."SourcePOID", i."SourcePOItemID",
                COALESCE(i."Cases", 0) AS "Cases",
                COALESCE(i."MRP", 0) AS "MRP",
                COALESCE(i."GodownName", 'Main Godown') AS "GodownName",
                i."BatchNo", i."MfgDate", i."ExpiryDate",
                i."ReceivedQty", i."InvoicedQty",
                COALESCE(i."FreeQty", 0) AS "FreeQty",
                GREATEST(0, i."ReceivedQty" - i."InvoicedQty") AS "PendingQty",
                i."Rate", i."DiscountPercent", i."TaxPercent"
            FROM "PurchaseInwardItems" i
            INNER JOIN "PurchaseInwards" w ON i."InwardID" = w."InwardID"
            INNER JOIN "AccountInfo" ai ON w."SupplierAccountID" = ai."AccountID"
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE w."Status" IN ('Pending', 'Partial')
              AND (i."ReceivedQty" - i."InvoicedQty") > 0
              ${supCond}
            ORDER BY w."InwardDate" DESC, w."InwardID" DESC, i."LineNo"
        `, params);
        return res.rows;
    }

    static async createInward(data) {
        if (!data.SupplierAccountID) throw new Error('Supplier account is required.');
        const { normalized } = calcProductItems(data.items, 'ReceivedQty');
        const partyType = data.PartyType || 'Local';
        const erpLines = data.items.map((it) => computeLineErp(it, Number(it.ReceivedQty ?? it.Quantity ?? 0), partyType));
        const totals = computeHeaderErpTotals(data, erpLines, data.charges || []);
        const scope = resolveScope(data);
        const inwardNo = data.InwardNo?.trim() || await this.getNextInwardNo();

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "PurchaseInwards" (
                    "InwardNo", "InwardDate", "SupplierAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "RefPOID", "RefPONo", "ChallanNo", "ChallanDate", "VehicleNo",
                    "SubTotal", "DiscountAmount", "TaxAmount", "NetAmount",
                    "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,'Pending',$16,$17)
                RETURNING "InwardID"
            `, [
                inwardNo, data.InwardDate, Number(data.SupplierAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                data.RefPOID ? Number(data.RefPOID) : null, data.RefPONo || '',
                data.ChallanNo || '', data.ChallanDate || null, data.VehicleNo || '',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.netAmount, data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const inwardId = hRes.rows[0].InwardID;
            await persistHeaderErp(client, 'PurchaseInwards', 'InwardID', inwardId, data, totals);
            await saveCharges(client, 'PurchaseInward', inwardId, totals.normCharges);
            const touchedPOs = new Set();

            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "PurchaseInwardItems" (
                        "InwardID", "LineNo", "ProductID", "UnitID",
                        "SourcePOID", "SourcePOItemID", "BatchNo", "MfgDate", "ExpiryDate",
                        "ReceivedQty", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16)
                    RETURNING "InwardItemID"
                `, [
                    inwardId, item.LineNo, item.ProductID, item.UnitID,
                    item.SourcePOID, item.SourcePOItemID, item.BatchNo, item.MfgDate, item.ExpiryDate,
                    item.Qty, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'PurchaseInwardItems', 'InwardItemID', iRes.rows[0].InwardItemID, erpLines[idx]);

                // Trading stock + batch stock increase on Goods Receipt (Inward) including FreeQty
                const totalInwQty = item.Qty + item.FreeQty;
                await client.query(`
                    UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2
                `, [Math.round(totalInwQty), item.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                    ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: totalInwQty
                });

                // Update PO received qty if referenced
                if (item.SourcePOItemID) {
                    const poUpdate = await client.query(`
                        UPDATE "PurchaseOrderItems"
                        SET "ReceivedQty" = "ReceivedQty" + $1
                        WHERE "POItemID" = $2
                        RETURNING "POID"
                    `, [item.Qty, item.SourcePOItemID]);
                    if (poUpdate.rows[0]?.POID) touchedPOs.add(poUpdate.rows[0].POID);
                }
            }

            for (const poId of touchedPOs) {
                await recalcPOStatus(client, poId);
            }

            await client.query('COMMIT');
            return await this.getInwardById(inwardId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async deleteInward(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const items = await client.query(`
                SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate",
                       "ReceivedQty", "FreeQty", "InvoicedQty", "SourcePOItemID"
                FROM "PurchaseInwardItems" WHERE "InwardID" = $1
            `, [id]);
            if (items.rows.length === 0) {
                await client.query('ROLLBACK');
                return false;
            }
            if (items.rows.some(it => Number(it.InvoicedQty) > 0)) {
                throw new Error('Cannot delete Inward because some items are already linked to a Purchase Invoice.');
            }
            const touchedPOs = new Set();
            for (const it of items.rows) {
                const totalInwQty = Number(it.ReceivedQty || 0) + Number(it.FreeQty || 0);
                await client.query(`
                    UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2
                `, [Math.round(totalInwQty), it.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                    ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: -totalInwQty
                });
                if (it.SourcePOItemID) {
                    const poUp = await client.query(`
                        UPDATE "PurchaseOrderItems"
                        SET "ReceivedQty" = GREATEST(0, "ReceivedQty" - $1)
                        WHERE "POItemID" = $2
                        RETURNING "POID"
                    `, [it.ReceivedQty, it.SourcePOItemID]);
                    if (poUp.rows[0]?.POID) touchedPOs.add(poUp.rows[0].POID);
                }
            }
            await client.query(`DELETE FROM "PurchaseInwards" WHERE "InwardID" = $1`, [id]);
            for (const poId of touchedPOs) await recalcPOStatus(client, poId);
            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    // =========================================================================
    // 3. PURCHASE RETURNS (DEBIT NOTE — Trading Products)
    // =========================================================================
    static async getNextReturnNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "PurchaseReturns"`);
        return `PRET-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getReturns() {
        const params = [];
        const conds = buildScopeConditions('r', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT r.*,
                   ai."AccountName" AS "SupplierName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "PurchaseReturnItems" i WHERE i."ReturnID" = r."ReturnID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "PurchaseReturnItems" i WHERE i."ReturnID" = r."ReturnID") AS "TotalFreeQty"
            FROM "PurchaseReturns" r
            INNER JOIN "AccountInfo" ai ON r."SupplierAccountID" = ai."AccountID"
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
            SELECT r.*, ai."AccountName" AS "SupplierName", ai."AccountCode" AS "SupplierCode"
            FROM "PurchaseReturns" r
            INNER JOIN "AccountInfo" ai ON r."SupplierAccountID" = ai."AccountID"
            WHERE r."ReturnID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode"
            FROM "PurchaseReturnItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."ReturnID" = $1
            ORDER BY i."LineNo", i."ReturnItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('PurchaseReturn', id) };
    }

    static async createReturn(data) {
        if (!data.SupplierAccountID) throw new Error('Supplier account is required.');
        const { normalized } = calcProductItems(data.items, 'ReturnQty');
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
                INSERT INTO "PurchaseReturns" (
                    "ReturnNo", "ReturnDate", "SupplierAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "SourcePurchaseID", "SourceInvoiceNo", "Reason",
                    "SubTotal", "DiscountAmount", "TaxAmount", "NetAmount",
                    "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,'Posted',$14,$15)
                RETURNING "ReturnID"
            `, [
                returnNo, data.ReturnDate, Number(data.SupplierAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                data.SourcePurchaseID ? Number(data.SourcePurchaseID) : null,
                data.SourceInvoiceNo || '', data.Reason || 'Damaged / Defective / Excess',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, netAmount, data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const returnId = hRes.rows[0].ReturnID;
            await persistHeaderErp(client, 'PurchaseReturns', 'ReturnID', returnId, data, totals);
            await saveCharges(client, 'PurchaseReturn', returnId, totals.normCharges);

            for (let idx = 0; idx < normalized.length; idx++) {
                const item = normalized[idx];
                const iRes = await client.query(`
                    INSERT INTO "PurchaseReturnItems" (
                        "ReturnID", "LineNo", "ProductID", "UnitID", "SourceInvoiceItemID",
                        "BatchNo", "MfgDate", "ExpiryDate",
                        "ReturnQty", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
                    RETURNING "ReturnItemID"
                `, [
                    returnId, item.LineNo, item.ProductID, item.UnitID, item.SourceInvoiceItemID,
                    item.BatchNo, item.MfgDate, item.ExpiryDate,
                    item.Qty, item.FreeQty, item.Rate, item.DiscountPercent, item.TaxPercent, erpLines[idx].TaxAmount, erpLines[idx].LineTotal
                ]);
                await persistLineErp(client, 'PurchaseReturnItems', 'ReturnItemID', iRes.rows[0].ReturnItemID, erpLines[idx]);
                const totalRetQty = item.Qty + item.FreeQty;
                await client.query(`
                    UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2
                `, [Math.round(totalRetQty), item.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                    ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: -totalRetQty
                });
            }

            // Auto-post balanced Debit Note voucher (Dr Supplier, Cr Purchase Debit Note + GST + Charges + Round Off)
            if (netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'purchase',
                    docKind: 'return',
                    docNo: returnNo,
                    partyAccountId: Number(data.SupplierAccountID),
                    rcm: data.RCM || 'NO',
                    preferredMainAccountId: data.PurchaseAccountID ? Number(data.PurchaseAccountID) : null,
                    totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `DN-${returnNo}`,
                    VoucherDate: data.ReturnDate,
                    VoucherType: 'PurchaseReturn',
                    FirmID: scope.FirmID,
                    BranchID: scope.BranchID,
                    FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: returnNo,
                    Narration: `Purchase Return / Debit Note ${returnNo}${data.SourceInvoiceNo ? ' (Inv ' + data.SourceInvoiceNo + ')' : ''}`,
                    lines
                }, client);
                await client.query(`UPDATE "PurchaseReturns" SET "VoucherID" = $1 WHERE "ReturnID" = $2`, [voucher.VoucherID, returnId]);
            }

            await client.query('COMMIT');
            return await this.getReturnById(returnId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async deleteReturn(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "VoucherID" FROM "PurchaseReturns" WHERE "ReturnID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            const items = await client.query(`SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate", "ReturnQty", "FreeQty" FROM "PurchaseReturnItems" WHERE "ReturnID" = $1`, [id]);
            for (const it of items.rows) {
                const totalRetQty = Number(it.ReturnQty || 0) + Number(it.FreeQty || 0);
                await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalRetQty), it.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                    ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: totalRetQty
                });
            }
            await deleteCharges(client, 'PurchaseReturn', id);
            const voucherId = hRes.rows[0].VoucherID;
            await client.query(`DELETE FROM "PurchaseReturns" WHERE "ReturnID" = $1`, [id]);
            if (voucherId) await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [voucherId]);
            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    // =========================================================================
    // 4. OTHER PURCHASES (NON-TRADING: Service, Fixed Asset, Expense, Utility)
    // =========================================================================
    static async getNextOtherBillNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "OtherPurchases"`);
        return `OPUR-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getOtherPurchases() {
        const params = [];
        const conds = buildScopeConditions('op', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT op.*,
                   ai."AccountName" AS "SupplierName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "OtherPurchaseItems" i WHERE i."OtherPurchaseID" = op."OtherPurchaseID") AS "ItemCount"
            FROM "OtherPurchases" op
            INNER JOIN "AccountInfo" ai ON op."SupplierAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON op."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON op."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON op."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY op."BillDate" DESC, op."OtherPurchaseID" DESC
        `, params);
        return res.rows;
    }

    static async getOtherPurchaseById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT op.*, ai."AccountName" AS "SupplierName", ai."AccountCode" AS "SupplierCode"
            FROM "OtherPurchases" op
            INNER JOIN "AccountInfo" ai ON op."SupplierAccountID" = ai."AccountID"
            WHERE op."OtherPurchaseID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, ea."AccountCode" AS "ExpenseAccountCode", ea."AccountName" AS "ExpenseAccountName"
            FROM "OtherPurchaseItems" i
            INNER JOIN "AccountInfo" ea ON i."ExpenseAccountID" = ea."AccountID"
            WHERE i."OtherPurchaseID" = $1
            ORDER BY i."LineNo", i."OtherItemID"
        `, [id]);
        const charges = await getCharges('OtherPurchase', id);
        return { ...hRes.rows[0], items: iRes.rows, charges };
    }

    static async createOtherPurchase(data) {
        if (!data.SupplierAccountID) throw new Error('Vendor / Supplier account is required.');
        if (!Array.isArray(data.items) || data.items.length === 0) {
            throw new Error('At least one service / asset / expense line is required.');
        }

        const partyType = data.PartyType || 'Local';
        const normalized = data.items.map((it, idx) => {
            if (!it.ExpenseAccountID) throw new Error(`Line ${idx + 1}: Expense / Asset Ledger Account is required.`);
            const qty = Number(it.Quantity || 1);
            if (qty <= 0) throw new Error(`Line ${idx + 1}: Quantity must be greater than 0.`);
            const erp = computeLineErp(it, qty, partyType);
            return {
                LineNo: idx + 1,
                ExpenseAccountID: Number(it.ExpenseAccountID),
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
                INSERT INTO "OtherPurchases" (
                    "BillNo", "BillDate", "SupplierAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "SupplierBillNo", "SupplierBillDate", "Category",
                    "SubTotal", "DiscountAmount", "TaxAmount", "RoundOff", "NetAmount",
                    "PaymentMode", "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,'Posted',$16,$17)
                RETURNING "OtherPurchaseID"
            `, [
                billNo, data.BillDate, Number(data.SupplierAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                data.SupplierBillNo || '', data.SupplierBillDate || data.BillDate,
                data.Category || 'Service',
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, netAmount,
                data.PaymentMode || 'Credit', data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const opId = hRes.rows[0].OtherPurchaseID;
            await persistHeaderErp(client, 'OtherPurchases', 'OtherPurchaseID', opId, data, totals);
            await saveCharges(client, 'OtherPurchase', opId, totals.normCharges);

            for (const item of normalized) {
                await client.query(`
                    INSERT INTO "OtherPurchaseItems" (
                        "OtherPurchaseID", "LineNo", "ExpenseAccountID", "Description", "HSNSAC",
                        "Quantity", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
                `, [
                    opId, item.LineNo, item.ExpenseAccountID, item.Description, item.HSNSAC,
                    item.Quantity, item.Rate, item.DiscountPercent, item.TaxPercent, item.TaxAmount, item.LineTotal
                ]);
            }

            // Auto-post balanced double-entry Voucher: Dr Expense/Asset (Taxable), Dr GST/Charges, Dr/Cr RoundOff, Cr Supplier (+ TDS)
            if (netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'purchase',
                    docKind: 'other',
                    docNo: billNo,
                    partyAccountId: Number(data.SupplierAccountID),
                    rcm: data.RCM || 'NO',
                    mainAccountLines: normalized.map(it => ({
                        AccountID: it.ExpenseAccountID,
                        TaxableAmount: it.erp.TaxableAmount,
                        Narration: `${data.Category || 'Service'}: ${it.Description}`
                    })),
                    totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `OPV-${billNo}`,
                    VoucherDate: data.BillDate,
                    VoucherType: 'Purchase',
                    FirmID: scope.FirmID,
                    BranchID: scope.BranchID,
                    FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: billNo,
                    Narration: `Other Purchase (${data.Category || 'Service'}) ${billNo}${data.SupplierBillNo ? ' / Vendor Bill ' + data.SupplierBillNo : ''}`,
                    lines
                }, client);
                await client.query(`UPDATE "OtherPurchases" SET "VoucherID" = $1 WHERE "OtherPurchaseID" = $2`, [voucher.VoucherID, opId]);
            }

            await client.query('COMMIT');
            return await this.getOtherPurchaseById(opId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async deleteOtherPurchase(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "VoucherID" FROM "OtherPurchases" WHERE "OtherPurchaseID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            await deleteCharges(client, 'OtherPurchase', id);
            const voucherId = hRes.rows[0].VoucherID;
            await client.query(`DELETE FROM "OtherPurchases" WHERE "OtherPurchaseID" = $1`, [id]);
            if (voucherId) await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [voucherId]);
            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }
}

module.exports = { PurchaseCycleModel, recalcPOStatus, recalcInwardStatus };
