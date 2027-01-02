const { getPool } = require('../config/database');
const VoucherModel = require('./VoucherModel');
const { adjustBatchStock } = require('./BatchStockHelper');
const { computeLineErp, computeHeaderErpTotals, persistHeaderErp, persistLineErp, saveCharges, getCharges, deleteCharges } = require('./ErpCalcHelper');
const { buildPostingLines } = require('./AccountPostingHelper');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');
const { assertEditable } = require('./docLockHelper');

async function recalcBranchSaleStatus(client, branchSaleId) {
    if (!branchSaleId) return;
    const res = await client.query(`
        SELECT
            COALESCE(SUM("ReceivedQty"), 0) AS rcv_total,
            BOOL_AND("ReceivedQty" >= "Quantity") AS all_done
        FROM "BranchSaleItems"
        WHERE "BranchSaleID" = $1
    `, [branchSaleId]);
    const r = res.rows[0];
    const status = Number(r.rcv_total) > 0 ? (r.all_done ? 'Received' : 'Partial') : 'Pending';
    await client.query(`UPDATE "BranchSales" SET "Status" = $2, "ModifiedDate" = NOW() WHERE "BranchSaleID" = $1`, [branchSaleId, status]);
}

class BranchTradeModel {
    // =========================================================================
    // 1. BRANCH SALES (Dispatch OUT to another branch)
    // =========================================================================
    static async getNextSaleNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*)::int AS cnt FROM "BranchSales"`);
        return `BSAL-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getSales() {
        const params = [];
        const conds = buildScopeConditions('bs', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT bs.*,
                   fb."Name" AS "FromBranchName",
                   tb."Name" AS "ToBranchName",
                   ai."AccountName" AS "PartyName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*)::int FROM "BranchSaleItems" i WHERE i."BranchSaleID" = bs."BranchSaleID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "BranchSaleItems" i WHERE i."BranchSaleID" = bs."BranchSaleID") AS "TotalFreeQty",
                   (SELECT COALESCE(SUM(GREATEST(0, i."Quantity" - i."ReceivedQty")), 0) FROM "BranchSaleItems" i WHERE i."BranchSaleID" = bs."BranchSaleID") AS "PendingQty"
            FROM "BranchSales" bs
            LEFT JOIN "Branches" fb ON bs."FromBranchID" = fb."BranchID"
            LEFT JOIN "Branches" tb ON bs."ToBranchID" = tb."BranchID"
            LEFT JOIN "AccountInfo" ai ON bs."PartyAccountID" = ai."AccountID"
            LEFT JOIN "FinancialYears" fy ON bs."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY bs."SaleDate" DESC, bs."BranchSaleID" DESC
        `, params);
        return res.rows;
    }

    static async getSaleById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT bs.*,
                   fb."Name" AS "FromBranchName",
                   tb."Name" AS "ToBranchName",
                   ai."AccountName" AS "PartyName"
            FROM "BranchSales" bs
            LEFT JOIN "Branches" fb ON bs."FromBranchID" = fb."BranchID"
            LEFT JOIN "Branches" tb ON bs."ToBranchID" = tb."BranchID"
            LEFT JOIN "AccountInfo" ai ON bs."PartyAccountID" = ai."AccountID"
            WHERE bs."BranchSaleID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode",
                   GREATEST(0, i."Quantity" - i."ReceivedQty") AS "PendingQty"
            FROM "BranchSaleItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."BranchSaleID" = $1
            ORDER BY i."LineNo", i."BranchSaleItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('BranchSale', id) };
    }

    static async getPendingSaleItems(fromBranchId = null) {
        const params = [];
        const conds = [`bs."Status" IN ('Pending', 'Partial')`, `(i."Quantity" - i."ReceivedQty") > 0`];
        if (fromBranchId) {
            params.push(Number(fromBranchId));
            conds.push(`bs."FromBranchID" = $${params.length}`);
        }
        const res = await getPool().query(`
            SELECT
                bs."BranchSaleID", bs."SaleNo", bs."SaleDate",
                bs."FromBranchID", COALESCE(fb."Name", 'Main Branch') AS "FromBranchName",
                bs."ToBranchID", COALESCE(tb."Name", '') AS "ToBranchName",
                COALESCE(NULLIF(bs."Location", ''), fb."Place", '') AS "Location",
                bs."PartyAccountID",
                i."BranchSaleItemID", i."ProductID", pr."ProductCode", pr."ProductName",
                i."UnitID", u."UnitCode",
                COALESCE(i."Cases", 0) AS "Cases",
                COALESCE(i."MRP", 0) AS "MRP",
                COALESCE(i."GodownName", 'Main Godown') AS "GodownName",
                i."BatchNo", i."MfgDate", i."ExpiryDate",
                i."Quantity", i."ReceivedQty",
                COALESCE(i."FreeQty", 0) AS "FreeQty",
                GREATEST(0, i."Quantity" - i."ReceivedQty") AS "PendingQty",
                i."Rate", i."DiscountPercent", i."TaxPercent"
            FROM "BranchSaleItems" i
            INNER JOIN "BranchSales" bs ON i."BranchSaleID" = bs."BranchSaleID"
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Branches" fb ON bs."FromBranchID" = fb."BranchID"
            LEFT JOIN "Branches" tb ON bs."ToBranchID" = tb."BranchID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE ${conds.join(' AND ')}
            ORDER BY bs."SaleDate" DESC, bs."BranchSaleID" DESC, i."LineNo"
        `, params);
        return res.rows;
    }

    static async createSale(data) {
        if (!Array.isArray(data.items) || data.items.length === 0) {
            throw new Error('At least one product line item is required.');
        }
        const scope = resolveScope(data);
        const fromBranchId = data.FromBranchID ? Number(data.FromBranchID) : scope.BranchID;
        const toBranchId = data.ToBranchID ? Number(data.ToBranchID) : null;
        if (fromBranchId && toBranchId && fromBranchId === toBranchId) {
            throw new Error('From Branch and To Branch cannot be the same.');
        }

        const partyType = data.PartyType || 'Local';
        const isExempt = (data.TaxType || '') === 'Exempt';
        const normItems = data.items.map(it => isExempt
            ? { ...it, TaxPercent: 0, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0, CessPercent: 0 }
            : it);
        const normInputCharges = isExempt
            ? (data.charges || []).map(c => ({ ...c, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0 }))
            : (data.charges || []);
        const erpLines = normItems.map((it, idx) => {
            if (!it.ProductID) throw new Error(`Item ${idx + 1}: Product is required.`);
            const qty = Number(it.Quantity || 0);
            if (qty <= 0) throw new Error(`Item ${idx + 1}: Quantity must be greater than 0.`);
            return computeLineErp(it, qty, partyType);
        });
        const totals = computeHeaderErpTotals(data, erpLines, normInputCharges);
        const saleNo = data.SaleNo?.trim() || await this.getNextSaleNo();
        const partyAccountId = data.PartyAccountID ? Number(data.PartyAccountID) : null;

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "BranchSales" (
                    "SaleNo", "SaleDate", "FromBranchID", "ToBranchID", "PartyAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "SubTotal", "DiscountAmount", "TaxAmount", "RoundOff", "NetAmount",
                    "PaymentMode", "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,'Transfer','Pending',$14,$15)
                RETURNING "BranchSaleID"
            `, [
                saleNo, data.SaleDate, fromBranchId, toBranchId, partyAccountId,
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, totals.netAmount,
                data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const bsId = hRes.rows[0].BranchSaleID;
            await persistHeaderErp(client, 'BranchSales', 'BranchSaleID', bsId, data, totals);
            await saveCharges(client, 'BranchSale', bsId, totals.normCharges);

            for (let idx = 0; idx < normItems.length; idx++) {
                const it = normItems[idx];
                const qty = Number(it.Quantity || 0);
                const freeQty = Math.max(0, Number(it.FreeQty || 0));
                const discPct = Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0));
                const taxPct = Number(it.TaxPercent || (erpLines[idx].SGSTPercent + erpLines[idx].CGSTPercent + erpLines[idx].IGSTPercent) || 0);
                const iRes = await client.query(`
                    INSERT INTO "BranchSaleItems" (
                        "BranchSaleID", "LineNo", "ProductID", "UnitID",
                        "Quantity", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal",
                        "BatchNo", "MfgDate", "ExpiryDate"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)
                    RETURNING "BranchSaleItemID"
                `, [
                    bsId, idx + 1, Number(it.ProductID), it.UnitID ? Number(it.UnitID) : null,
                    qty, freeQty, Number(it.Rate || 0), discPct, taxPct,
                    erpLines[idx].TaxAmount, erpLines[idx].LineTotal,
                    (it.BatchNo || '').toString().trim() || null, it.MfgDate || null, it.ExpiryDate || null
                ]);
                await persistLineErp(client, 'BranchSaleItems', 'BranchSaleItemID', iRes.rows[0].BranchSaleItemID, erpLines[idx]);

                // Deduct physical stock + batch stock (Qty + FreeQty) on dispatch
                const totalOut = qty + freeQty;
                await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalOut), Number(it.ProductID)]);
                await adjustBatchStock(client, {
                    ProductID: Number(it.ProductID), BatchNo: it.BatchNo || null,
                    MfgDate: it.MfgDate || null, ExpiryDate: it.ExpiryDate || null,
                    UnitID: it.UnitID ? Number(it.UnitID) : null, Rate: Number(it.Rate || 0), QtyDelta: -totalOut
                });
            }

            // Optional GL posting when Branch Party Ledger is specified
            if (partyAccountId && totals.netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'sales', docKind: 'invoice', docNo: saleNo,
                    partyAccountId, rcm: data.RCM || 'NO', totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `BSV-${saleNo}`, VoucherDate: data.SaleDate, VoucherType: 'Sales',
                    FirmID: scope.FirmID, BranchID: scope.BranchID, FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: saleNo, Narration: `Branch Sales Transfer ${saleNo}`, lines
                }, client);
                await client.query(`UPDATE "BranchSales" SET "VoucherID" = $1 WHERE "BranchSaleID" = $2`, [voucher.VoucherID, bsId]);
            }

            await client.query('COMMIT');
            return await this.getSaleById(bsId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally { client.release(); }
    }

    static async updateSale(id, data) {
        if (!Array.isArray(data.items) || data.items.length === 0) throw new Error('At least one product line item is required.');
        const scope = resolveScope(data);
        const fromBranchId = data.FromBranchID ? Number(data.FromBranchID) : scope.BranchID;
        const toBranchId = data.ToBranchID ? Number(data.ToBranchID) : null;
        if (fromBranchId && toBranchId && fromBranchId === toBranchId) throw new Error('From Branch and To Branch cannot be the same.');

        const partyType = data.PartyType || 'Local';
        const isExempt = (data.TaxType || '') === 'Exempt';
        const normItems = data.items.map(it => isExempt ? { ...it, TaxPercent: 0, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0, CessPercent: 0 } : it);
        const normCharges = isExempt ? (data.charges || []).map(c => ({ ...c, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0 })) : (data.charges || []);
        const erpLines = normItems.map((it, idx) => {
            if (!it.ProductID) throw new Error(`Item ${idx + 1}: Product is required.`);
            const qty = Number(it.Quantity || 0);
            if (qty <= 0) throw new Error(`Item ${idx + 1}: Quantity must be greater than 0.`);
            return computeLineErp(it, qty, partyType);
        });
        const totals = computeHeaderErpTotals(data, erpLines, normCharges);
        const partyAccountId = data.PartyAccountID ? Number(data.PartyAccountID) : null;

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "SaleNo", "Status", "VoucherID" FROM "BranchSales" WHERE "BranchSaleID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(hRes.rows[0].Status, 'Branch Sale', ['Received']);
            const saleNo = data.SaleNo?.trim() || hRes.rows[0].SaleNo;
            const oldVoucherId = hRes.rows[0].VoucherID;

            const oldItems = await client.query(`SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate", "Quantity", "FreeQty", "ReceivedQty" FROM "BranchSaleItems" WHERE "BranchSaleID" = $1`, [id]);
            if (oldItems.rows.some(it => Number(it.ReceivedQty) > 0)) {
                throw new Error('Cannot edit Branch Sale because items are already received in Branch Purchase.');
            }
            for (const it of oldItems.rows) {
                const totalOld = Number(it.Quantity || 0) + Number(it.FreeQty || 0);
                await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalOld), it.ProductID]);
                await adjustBatchStock(client, { ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate, ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: totalOld });
            }
            if (oldVoucherId) {
                await client.query(`UPDATE "BranchSales" SET "VoucherID" = NULL WHERE "BranchSaleID" = $1`, [id]);
                await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [oldVoucherId]);
            }
            await client.query(`
                UPDATE "BranchSales" SET
                    "SaleNo" = $2, "SaleDate" = $3, "FromBranchID" = $4, "ToBranchID" = $5, "PartyAccountID" = $6,
                    "SubTotal" = $7, "DiscountAmount" = $8, "TaxAmount" = $9, "RoundOff" = $10, "NetAmount" = $11,
                    "Remarks" = $12, "ModifiedDate" = NOW()
                WHERE "BranchSaleID" = $1
            `, [id, saleNo, data.SaleDate, fromBranchId, toBranchId, partyAccountId, totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, totals.netAmount, data.Remarks || '']);
            await persistHeaderErp(client, 'BranchSales', 'BranchSaleID', id, data, totals);
            await saveCharges(client, 'BranchSale', id, totals.normCharges);
            await client.query(`DELETE FROM "BranchSaleItems" WHERE "BranchSaleID" = $1`, [id]);
            for (let idx = 0; idx < normItems.length; idx++) {
                const it = normItems[idx];
                const qty = Number(it.Quantity || 0);
                const freeQty = Math.max(0, Number(it.FreeQty || 0));
                const discPct = Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0));
                const taxPct = Number(it.TaxPercent || (erpLines[idx].SGSTPercent + erpLines[idx].CGSTPercent + erpLines[idx].IGSTPercent) || 0);
                const iRes = await client.query(`
                    INSERT INTO "BranchSaleItems" (
                        "BranchSaleID", "LineNo", "ProductID", "UnitID",
                        "Quantity", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal",
                        "BatchNo", "MfgDate", "ExpiryDate"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14) RETURNING "BranchSaleItemID"
                `, [id, idx + 1, Number(it.ProductID), it.UnitID ? Number(it.UnitID) : null, qty, freeQty, Number(it.Rate || 0), discPct, taxPct, erpLines[idx].TaxAmount, erpLines[idx].LineTotal, (it.BatchNo || '').toString().trim() || null, it.MfgDate || null, it.ExpiryDate || null]);
                await persistLineErp(client, 'BranchSaleItems', 'BranchSaleItemID', iRes.rows[0].BranchSaleItemID, erpLines[idx]);
                const totalOut = qty + freeQty;
                await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalOut), Number(it.ProductID)]);
                await adjustBatchStock(client, { ProductID: Number(it.ProductID), BatchNo: it.BatchNo || null, MfgDate: it.MfgDate || null, ExpiryDate: it.ExpiryDate || null, UnitID: it.UnitID ? Number(it.UnitID) : null, Rate: Number(it.Rate || 0), QtyDelta: -totalOut });
            }
            if (partyAccountId && totals.netAmount > 0) {
                const lines = await buildPostingLines(client, { side: 'sales', docKind: 'invoice', docNo: saleNo, partyAccountId, rcm: data.RCM || 'NO', totals });
                const voucher = await VoucherModel.create({ VoucherNo: `BSV-${saleNo}`, VoucherDate: data.SaleDate, VoucherType: 'Sales', FirmID: scope.FirmID, BranchID: scope.BranchID, FinancialYearID: scope.FinancialYearID, ReferenceNo: saleNo, Narration: `Branch Sales Transfer ${saleNo}`, lines }, client);
                await client.query(`UPDATE "BranchSales" SET "VoucherID" = $1 WHERE "BranchSaleID" = $2`, [voucher.VoucherID, id]);
            }
            await client.query('COMMIT');
            return await this.getSaleById(id);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async deleteSale(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "VoucherID", "Status" FROM "BranchSales" WHERE "BranchSaleID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            assertEditable(hRes.rows[0].Status, 'Branch Sale', ['Received']);
            const items = await client.query(`
                SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate",
                       "Quantity", "FreeQty", "ReceivedQty"
                FROM "BranchSaleItems" WHERE "BranchSaleID" = $1
            `, [id]);
            if (items.rows.some(it => Number(it.ReceivedQty) > 0)) {
                throw new Error('Cannot delete Branch Sale because items are already received in Branch Purchase.');
            }
            for (const it of items.rows) {
                const totalOut = Number(it.Quantity || 0) + Number(it.FreeQty || 0);
                await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalOut), it.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                    ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: totalOut
                });
            }
            await deleteCharges(client, 'BranchSale', id);
            const voucherId = hRes.rows[0].VoucherID;
            await client.query(`DELETE FROM "BranchSales" WHERE "BranchSaleID" = $1`, [id]);
            if (voucherId) await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [voucherId]);
            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally { client.release(); }
    }

    // =========================================================================
    // 2. BRANCH PURCHASES (Receive IN from another branch)
    // =========================================================================
    static async getNextPurchaseNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*)::int AS cnt FROM "BranchPurchases"`);
        return `BPUR-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getPurchases() {
        const params = [];
        const conds = buildScopeConditions('bp', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT bp.*,
                   fb."Name" AS "FromBranchName",
                   tb."Name" AS "ToBranchName",
                   ai."AccountName" AS "PartyName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*)::int FROM "BranchPurchaseItems" i WHERE i."BranchPurchaseID" = bp."BranchPurchaseID") AS "ItemCount",
                   (SELECT COALESCE(SUM(i."FreeQty"), 0) FROM "BranchPurchaseItems" i WHERE i."BranchPurchaseID" = bp."BranchPurchaseID") AS "TotalFreeQty"
            FROM "BranchPurchases" bp
            LEFT JOIN "Branches" fb ON bp."FromBranchID" = fb."BranchID"
            LEFT JOIN "Branches" tb ON bp."ToBranchID" = tb."BranchID"
            LEFT JOIN "AccountInfo" ai ON bp."PartyAccountID" = ai."AccountID"
            LEFT JOIN "FinancialYears" fy ON bp."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY bp."PurchaseDate" DESC, bp."BranchPurchaseID" DESC
        `, params);
        return res.rows;
    }

    static async getPurchaseById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT bp.*,
                   fb."Name" AS "FromBranchName",
                   tb."Name" AS "ToBranchName",
                   ai."AccountName" AS "PartyName"
            FROM "BranchPurchases" bp
            LEFT JOIN "Branches" fb ON bp."FromBranchID" = fb."BranchID"
            LEFT JOIN "Branches" tb ON bp."ToBranchID" = tb."BranchID"
            LEFT JOIN "AccountInfo" ai ON bp."PartyAccountID" = ai."AccountID"
            WHERE bp."BranchPurchaseID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;
        const iRes = await pool.query(`
            SELECT i.*, pr."ProductCode", pr."ProductName", u."UnitCode"
            FROM "BranchPurchaseItems" i
            INNER JOIN "Products" pr ON i."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON i."UnitID" = u."UnitID"
            WHERE i."BranchPurchaseID" = $1
            ORDER BY i."LineNo", i."BranchPurchaseItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows, charges: await getCharges('BranchPurchase', id) };
    }

    static async createPurchase(data) {
        if (!Array.isArray(data.items) || data.items.length === 0) {
            throw new Error('At least one product line item is required.');
        }
        const scope = resolveScope(data);
        const fromBranchId = data.FromBranchID ? Number(data.FromBranchID) : null;
        const toBranchId = data.ToBranchID ? Number(data.ToBranchID) : scope.BranchID;
        if (fromBranchId && toBranchId && fromBranchId === toBranchId) {
            throw new Error('From Branch and To Branch cannot be the same.');
        }

        const partyType = data.PartyType || 'Local';
        const isExempt = (data.TaxType || '') === 'Exempt';
        const normItems = data.items.map(it => isExempt
            ? { ...it, TaxPercent: 0, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0, CessPercent: 0 }
            : it);
        const normInputCharges = isExempt
            ? (data.charges || []).map(c => ({ ...c, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0 }))
            : (data.charges || []);
        const erpLines = normItems.map((it, idx) => {
            if (!it.ProductID) throw new Error(`Item ${idx + 1}: Product is required.`);
            const qty = Number(it.Quantity || 0);
            if (qty <= 0) throw new Error(`Item ${idx + 1}: Quantity must be greater than 0.`);
            return computeLineErp(it, qty, partyType);
        });
        const totals = computeHeaderErpTotals(data, erpLines, normInputCharges);
        const purchaseNo = data.PurchaseNo?.trim() || await this.getNextPurchaseNo();
        const partyAccountId = data.PartyAccountID ? Number(data.PartyAccountID) : null;

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "BranchPurchases" (
                    "PurchaseNo", "PurchaseDate", "FromBranchID", "ToBranchID",
                    "RefBranchSaleID", "RefBranchSaleNo", "PartyAccountID",
                    "FirmID", "BranchID", "FinancialYearID",
                    "SubTotal", "DiscountAmount", "TaxAmount", "RoundOff", "NetAmount",
                    "PaymentMode", "Status", "Remarks", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,'Transfer','Received',$16,$17)
                RETURNING "BranchPurchaseID"
            `, [
                purchaseNo, data.PurchaseDate, fromBranchId, toBranchId,
                data.RefBranchSaleID ? Number(data.RefBranchSaleID) : null, data.RefBranchSaleNo || '',
                partyAccountId, scope.FirmID, scope.BranchID, scope.FinancialYearID,
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, totals.netAmount,
                data.Remarks || '', data.CreatedBy || 'Admin'
            ]);
            const bpId = hRes.rows[0].BranchPurchaseID;
            await persistHeaderErp(client, 'BranchPurchases', 'BranchPurchaseID', bpId, data, totals);
            await saveCharges(client, 'BranchPurchase', bpId, totals.normCharges);

            const touchedSales = new Set();
            for (let idx = 0; idx < normItems.length; idx++) {
                const it = normItems[idx];
                const qty = Number(it.Quantity || 0);
                const freeQty = Math.max(0, Number(it.FreeQty || 0));
                const discPct = Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0));
                const taxPct = Number(it.TaxPercent || (erpLines[idx].SGSTPercent + erpLines[idx].CGSTPercent + erpLines[idx].IGSTPercent) || 0);
                const srcSaleId = it.SourceBranchSaleID ? Number(it.SourceBranchSaleID) : null;
                const srcSaleItemId = it.SourceBranchSaleItemID ? Number(it.SourceBranchSaleItemID) : null;

                const iRes = await client.query(`
                    INSERT INTO "BranchPurchaseItems" (
                        "BranchPurchaseID", "LineNo", "ProductID", "UnitID",
                        "SourceBranchSaleID", "SourceBranchSaleItemID",
                        "Quantity", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal",
                        "BatchNo", "MfgDate", "ExpiryDate"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16)
                    RETURNING "BranchPurchaseItemID"
                `, [
                    bpId, idx + 1, Number(it.ProductID), it.UnitID ? Number(it.UnitID) : null,
                    srcSaleId, srcSaleItemId, qty, freeQty, Number(it.Rate || 0), discPct, taxPct,
                    erpLines[idx].TaxAmount, erpLines[idx].LineTotal,
                    (it.BatchNo || '').toString().trim() || null, it.MfgDate || null, it.ExpiryDate || null
                ]);
                await persistLineErp(client, 'BranchPurchaseItems', 'BranchPurchaseItemID', iRes.rows[0].BranchPurchaseItemID, erpLines[idx]);

                // Increase physical stock + batch stock (Qty + FreeQty) on receipt
                const totalIn = qty + freeQty;
                await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalIn), Number(it.ProductID)]);
                await adjustBatchStock(client, {
                    ProductID: Number(it.ProductID), BatchNo: it.BatchNo || null,
                    MfgDate: it.MfgDate || null, ExpiryDate: it.ExpiryDate || null,
                    UnitID: it.UnitID ? Number(it.UnitID) : null, Rate: Number(it.Rate || 0), QtyDelta: totalIn
                });

                if (srcSaleItemId) {
                    const up = await client.query(`
                        UPDATE "BranchSaleItems" SET "ReceivedQty" = "ReceivedQty" + $1
                        WHERE "BranchSaleItemID" = $2 RETURNING "BranchSaleID"
                    `, [qty, srcSaleItemId]);
                    if (up.rows[0]?.BranchSaleID) touchedSales.add(up.rows[0].BranchSaleID);
                }
            }

            for (const bsId of touchedSales) await recalcBranchSaleStatus(client, bsId);

            // Optional GL posting when Branch Party Ledger is specified
            if (partyAccountId && totals.netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'purchase', docKind: 'invoice', docNo: purchaseNo,
                    partyAccountId, rcm: data.RCM || 'NO', totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `BPV-${purchaseNo}`, VoucherDate: data.PurchaseDate, VoucherType: 'Purchase',
                    FirmID: scope.FirmID, BranchID: scope.BranchID, FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: purchaseNo,
                    Narration: `Branch Purchase Receipt ${purchaseNo}${data.RefBranchSaleNo ? ' [Ref: ' + data.RefBranchSaleNo + ']' : ''}`,
                    lines
                }, client);
                await client.query(`UPDATE "BranchPurchases" SET "VoucherID" = $1 WHERE "BranchPurchaseID" = $2`, [voucher.VoucherID, bpId]);
            }

            await client.query('COMMIT');
            return await this.getPurchaseById(bpId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally { client.release(); }
    }

    static async updatePurchase(id, data) {
        if (!Array.isArray(data.items) || data.items.length === 0) throw new Error('At least one product line item is required.');
        const scope = resolveScope(data);
        const fromBranchId = data.FromBranchID ? Number(data.FromBranchID) : null;
        const toBranchId = data.ToBranchID ? Number(data.ToBranchID) : scope.BranchID;
        if (fromBranchId && toBranchId && fromBranchId === toBranchId) throw new Error('From Branch and To Branch cannot be the same.');

        const partyType = data.PartyType || 'Local';
        const isExempt = (data.TaxType || '') === 'Exempt';
        const normItems = data.items.map(it => isExempt ? { ...it, TaxPercent: 0, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0, CessPercent: 0 } : it);
        const normCharges = isExempt ? (data.charges || []).map(c => ({ ...c, SGSTPercent: 0, CGSTPercent: 0, IGSTPercent: 0 })) : (data.charges || []);
        const erpLines = normItems.map((it, idx) => {
            if (!it.ProductID) throw new Error(`Item ${idx + 1}: Product is required.`);
            const qty = Number(it.Quantity || 0);
            if (qty <= 0) throw new Error(`Item ${idx + 1}: Quantity must be greater than 0.`);
            return computeLineErp(it, qty, partyType);
        });
        const totals = computeHeaderErpTotals(data, erpLines, normCharges);
        const partyAccountId = data.PartyAccountID ? Number(data.PartyAccountID) : null;

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "PurchaseNo", "Status", "VoucherID" FROM "BranchPurchases" WHERE "BranchPurchaseID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(hRes.rows[0].Status, 'Branch Purchase');
            const purchaseNo = data.PurchaseNo?.trim() || hRes.rows[0].PurchaseNo;
            const oldVoucherId = hRes.rows[0].VoucherID;

            const oldItems = await client.query(`SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate", "Quantity", "FreeQty", "SourceBranchSaleItemID" FROM "BranchPurchaseItems" WHERE "BranchPurchaseID" = $1`, [id]);
            const touchedSales = new Set();
            for (const it of oldItems.rows) {
                const totalOld = Number(it.Quantity || 0) + Number(it.FreeQty || 0);
                await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalOld), it.ProductID]);
                await adjustBatchStock(client, { ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate, ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: -totalOld });
                if (it.SourceBranchSaleItemID) {
                    const up = await client.query(`UPDATE "BranchSaleItems" SET "ReceivedQty" = GREATEST(0, "ReceivedQty" - $1) WHERE "BranchSaleItemID" = $2 RETURNING "BranchSaleID"`, [it.Quantity, it.SourceBranchSaleItemID]);
                    if (up.rows[0]?.BranchSaleID) touchedSales.add(up.rows[0].BranchSaleID);
                }
            }
            if (oldVoucherId) {
                await client.query(`UPDATE "BranchPurchases" SET "VoucherID" = NULL WHERE "BranchPurchaseID" = $1`, [id]);
                await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [oldVoucherId]);
            }
            await client.query(`
                UPDATE "BranchPurchases" SET
                    "PurchaseNo" = $2, "PurchaseDate" = $3, "FromBranchID" = $4, "ToBranchID" = $5,
                    "RefBranchSaleID" = $6, "RefBranchSaleNo" = $7, "PartyAccountID" = $8,
                    "SubTotal" = $9, "DiscountAmount" = $10, "TaxAmount" = $11, "RoundOff" = $12, "NetAmount" = $13,
                    "Remarks" = $14, "ModifiedDate" = NOW()
                WHERE "BranchPurchaseID" = $1
            `, [id, purchaseNo, data.PurchaseDate, fromBranchId, toBranchId, data.RefBranchSaleID ? Number(data.RefBranchSaleID) : null, data.RefBranchSaleNo || '', partyAccountId, totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, totals.netAmount, data.Remarks || '']);
            await persistHeaderErp(client, 'BranchPurchases', 'BranchPurchaseID', id, data, totals);
            await saveCharges(client, 'BranchPurchase', id, totals.normCharges);
            await client.query(`DELETE FROM "BranchPurchaseItems" WHERE "BranchPurchaseID" = $1`, [id]);
            for (let idx = 0; idx < normItems.length; idx++) {
                const it = normItems[idx];
                const qty = Number(it.Quantity || 0);
                const freeQty = Math.max(0, Number(it.FreeQty || 0));
                const discPct = Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0));
                const taxPct = Number(it.TaxPercent || (erpLines[idx].SGSTPercent + erpLines[idx].CGSTPercent + erpLines[idx].IGSTPercent) || 0);
                const srcSaleId = it.SourceBranchSaleID ? Number(it.SourceBranchSaleID) : null;
                const srcSaleItemId = it.SourceBranchSaleItemID ? Number(it.SourceBranchSaleItemID) : null;
                const iRes = await client.query(`
                    INSERT INTO "BranchPurchaseItems" (
                        "BranchPurchaseID", "LineNo", "ProductID", "UnitID",
                        "SourceBranchSaleID", "SourceBranchSaleItemID",
                        "Quantity", "FreeQty", "Rate", "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal",
                        "BatchNo", "MfgDate", "ExpiryDate"
                    ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16) RETURNING "BranchPurchaseItemID"
                `, [id, idx + 1, Number(it.ProductID), it.UnitID ? Number(it.UnitID) : null, srcSaleId, srcSaleItemId, qty, freeQty, Number(it.Rate || 0), discPct, taxPct, erpLines[idx].TaxAmount, erpLines[idx].LineTotal, (it.BatchNo || '').toString().trim() || null, it.MfgDate || null, it.ExpiryDate || null]);
                await persistLineErp(client, 'BranchPurchaseItems', 'BranchPurchaseItemID', iRes.rows[0].BranchPurchaseItemID, erpLines[idx]);
                const totalIn = qty + freeQty;
                await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalIn), Number(it.ProductID)]);
                await adjustBatchStock(client, { ProductID: Number(it.ProductID), BatchNo: it.BatchNo || null, MfgDate: it.MfgDate || null, ExpiryDate: it.ExpiryDate || null, UnitID: it.UnitID ? Number(it.UnitID) : null, Rate: Number(it.Rate || 0), QtyDelta: totalIn });
                if (srcSaleItemId) {
                    const up = await client.query(`UPDATE "BranchSaleItems" SET "ReceivedQty" = "ReceivedQty" + $1 WHERE "BranchSaleItemID" = $2 RETURNING "BranchSaleID"`, [qty, srcSaleItemId]);
                    if (up.rows[0]?.BranchSaleID) touchedSales.add(up.rows[0].BranchSaleID);
                }
            }
            for (const bsId of touchedSales) await recalcBranchSaleStatus(client, bsId);
            if (partyAccountId && totals.netAmount > 0) {
                const lines = await buildPostingLines(client, { side: 'purchase', docKind: 'invoice', docNo: purchaseNo, partyAccountId, rcm: data.RCM || 'NO', totals });
                const voucher = await VoucherModel.create({ VoucherNo: `BPV-${purchaseNo}`, VoucherDate: data.PurchaseDate, VoucherType: 'Purchase', FirmID: scope.FirmID, BranchID: scope.BranchID, FinancialYearID: scope.FinancialYearID, ReferenceNo: purchaseNo, Narration: `Branch Purchase Receipt ${purchaseNo}${data.RefBranchSaleNo ? ' [Ref: ' + data.RefBranchSaleNo + ']' : ''}`, lines }, client);
                await client.query(`UPDATE "BranchPurchases" SET "VoucherID" = $1 WHERE "BranchPurchaseID" = $2`, [voucher.VoucherID, id]);
            }
            await client.query('COMMIT');
            return await this.getPurchaseById(id);
        } catch (err) {
            await client.query('ROLLBACK'); throw err;
        } finally { client.release(); }
    }

    static async deletePurchase(id) {
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "VoucherID", "Status" FROM "BranchPurchases" WHERE "BranchPurchaseID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            assertEditable(hRes.rows[0].Status, 'Branch Purchase');
            const items = await client.query(`
                SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate",
                       "Quantity", "FreeQty", "SourceBranchSaleItemID"
                FROM "BranchPurchaseItems" WHERE "BranchPurchaseID" = $1
            `, [id]);
            const touchedSales = new Set();
            for (const it of items.rows) {
                const totalIn = Number(it.Quantity || 0) + Number(it.FreeQty || 0);
                await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalIn), it.ProductID]);
                await adjustBatchStock(client, {
                    ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                    ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: -totalIn
                });
                if (it.SourceBranchSaleItemID) {
                    const up = await client.query(`
                        UPDATE "BranchSaleItems" SET "ReceivedQty" = GREATEST(0, "ReceivedQty" - $1)
                        WHERE "BranchSaleItemID" = $2 RETURNING "BranchSaleID"
                    `, [it.Quantity, it.SourceBranchSaleItemID]);
                    if (up.rows[0]?.BranchSaleID) touchedSales.add(up.rows[0].BranchSaleID);
                }
            }
            await deleteCharges(client, 'BranchPurchase', id);
            const voucherId = hRes.rows[0].VoucherID;
            await client.query(`DELETE FROM "BranchPurchases" WHERE "BranchPurchaseID" = $1`, [id]);
            if (voucherId) await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [voucherId]);
            for (const bsId of touchedSales) await recalcBranchSaleStatus(client, bsId);
            await client.query('COMMIT');
            return true;
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally { client.release(); }
    }
}

module.exports = BranchTradeModel;
