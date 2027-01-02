const { getPool } = require('../config/database');
const VoucherModel = require('./VoucherModel');
const { recalcPOStatus, recalcInwardStatus } = require('./PurchaseCycleModel');
const { adjustBatchStock } = require('./BatchStockHelper');
const { computeLineErp, computeHeaderErpTotals, persistHeaderErp, persistLineErp, saveCharges, getCharges, deleteCharges } = require('./ErpCalcHelper');
const { buildPostingLines } = require('./AccountPostingHelper');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');
const { assertEditable } = require('./docLockHelper');

class PurchaseInvoiceModel {
    static async getNextInvoiceNo() {
        const year = new Date().getFullYear();
        const res = await getPool().query(`SELECT COUNT(*) AS cnt FROM "PurchaseInvoices"`);
        const seq = String((res.rows[0].cnt || 0) + 1).padStart(4, '0');
        return `PINV-${year}-${seq}`;
    }

    static async getAll() {
        const params = [];
        const conds = buildScopeConditions('p', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT p.*,
                   ai."AccountName" AS "SupplierName",
                   ai."AccountCode" AS "SupplierCode",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "PurchaseInvoiceItems" pi WHERE pi."PurchaseID" = p."PurchaseID") AS "ItemCount",
                   (SELECT COALESCE(SUM(pi."FreeQty"), 0) FROM "PurchaseInvoiceItems" pi WHERE pi."PurchaseID" = p."PurchaseID") AS "TotalFreeQty"
            FROM "PurchaseInvoices" p
            INNER JOIN "AccountInfo" ai ON p."SupplierAccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON p."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON p."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON p."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY p."InvoiceDate" DESC, p."PurchaseID" DESC
        `, params);
        return res.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT p.*, ai."AccountName" AS "SupplierName", ai."AccountCode" AS "SupplierCode"
            FROM "PurchaseInvoices" p
            INNER JOIN "AccountInfo" ai ON p."SupplierAccountID" = ai."AccountID"
            WHERE p."PurchaseID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;

        const iRes = await pool.query(`
            SELECT pi.*, pr."ProductCode", pr."ProductName", u."UnitCode"
            FROM "PurchaseInvoiceItems" pi
            INNER JOIN "Products" pr ON pi."ProductID" = pr."ProductID"
            LEFT JOIN "Units" u ON pi."UnitID" = u."UnitID"
            WHERE pi."PurchaseID" = $1
            ORDER BY pi."LineNo", pi."ItemID"
        `, [id]);

        const charges = await getCharges('PurchaseInvoice', id);
        return { ...hRes.rows[0], items: iRes.rows, charges };
    }

    static async create(data) {
        if (!data.SupplierAccountID) throw new Error('Supplier account is required.');
        if (!Array.isArray(data.items) || data.items.length === 0) throw new Error('At least one product line item is required.');

        const partyType = data.PartyType || 'Local';
        const normalized = data.items.map((it, idx) => {
            const qty = Number(it.Quantity || 0);
            if (!it.ProductID) throw new Error(`Item ${idx + 1}: Product is required.`);
            if (qty <= 0) throw new Error(`Item ${idx + 1}: Quantity must be greater than 0.`);
            const erp = computeLineErp(it, qty, partyType);
            return {
                LineNo: idx + 1,
                ProductID: Number(it.ProductID),
                UnitID: it.UnitID ? Number(it.UnitID) : null,
                SourcePOID: it.SourcePOID ? Number(it.SourcePOID) : null,
                SourcePOItemID: it.SourcePOItemID ? Number(it.SourcePOItemID) : null,
                SourceInwardID: it.SourceInwardID ? Number(it.SourceInwardID) : null,
                SourceInwardItemID: it.SourceInwardItemID ? Number(it.SourceInwardItemID) : null,
                BatchNo: (it.BatchNo || '').toString().trim() || null,
                MfgDate: it.MfgDate || null,
                ExpiryDate: it.ExpiryDate || null,
                Quantity: qty,
                FreeQty: Math.max(0, Number(it.FreeQty || 0)),
                Rate: Number(it.Rate || 0),
                DiscountPercent: Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0)),
                TaxPercent: Number(it.TaxPercent || (erp.SGSTPercent + erp.CGSTPercent + erp.IGSTPercent) || 0),
                erp
            };
        });

        const totals = computeHeaderErpTotals(data, normalized.map(n => n.erp), data.charges || []);
        const scope = resolveScope(data);
        const invoiceNo = data.InvoiceNo?.trim() || await this.getNextInvoiceNo();
        const refType = data.RefType || (normalized.some(i => i.SourceInwardItemID) ? 'Inward' : (normalized.some(i => i.SourcePOItemID) ? 'PO' : 'Direct'));

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');

            const hRes = await client.query(`
                INSERT INTO "PurchaseInvoices" (
                    "InvoiceNo", "InvoiceDate", "SupplierAccountID", "FirmID", "BranchID", "FinancialYearID",
                    "BillNo", "BillDate", "SubTotal", "DiscountAmount", "TaxAmount", "RoundOff", "NetAmount",
                    "PaymentMode", "Status", "Remarks", "CreatedBy", "RefType", "RefID", "RefNo"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20)
                RETURNING "PurchaseID"
            `, [
                invoiceNo, data.InvoiceDate, Number(data.SupplierAccountID),
                scope.FirmID, scope.BranchID, scope.FinancialYearID,
                data.BillNo || '', data.BillDate || data.InvoiceDate,
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, totals.netAmount,
                data.PaymentMode || 'Credit', data.Status || 'Posted', data.Remarks || '', data.CreatedBy || 'Admin',
                refType, data.RefID ? Number(data.RefID) : null, data.RefNo || ''
            ]);

            const purchaseId = hRes.rows[0].PurchaseID;
            await persistHeaderErp(client, 'PurchaseInvoices', 'PurchaseID', purchaseId, data, totals);
            await saveCharges(client, 'PurchaseInvoice', purchaseId, totals.normCharges);

            const touchedPOs = new Set();
            const touchedInwards = new Set();

            for (const item of normalized) {
                const iRes = await client.query(`
                    INSERT INTO "PurchaseInvoiceItems" (
                        "PurchaseID", "LineNo", "ProductID", "UnitID", "Quantity", "FreeQty", "Rate",
                        "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal",
                        "SourcePOID", "SourcePOItemID", "SourceInwardID", "SourceInwardItemID",
                        "BatchNo", "MfgDate", "ExpiryDate"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18)
                    RETURNING "ItemID"
                `, [
                    purchaseId, item.LineNo, item.ProductID, item.UnitID, item.Quantity, item.FreeQty, item.Rate,
                    item.DiscountPercent, item.TaxPercent, item.erp.TaxAmount, item.erp.LineTotal,
                    item.SourcePOID, item.SourcePOItemID, item.SourceInwardID, item.SourceInwardItemID,
                    item.BatchNo, item.MfgDate, item.ExpiryDate
                ]);
                await persistLineErp(client, 'PurchaseInvoiceItems', 'ItemID', iRes.rows[0].ItemID, item.erp);

                if (item.SourceInwardItemID) {
                    const inwUp = await client.query(`
                        UPDATE "PurchaseInwardItems" SET "InvoicedQty" = "InvoicedQty" + $1
                        WHERE "InwardItemID" = $2 RETURNING "InwardID"
                    `, [item.Quantity, item.SourceInwardItemID]);
                    if (inwUp.rows[0]?.InwardID) touchedInwards.add(inwUp.rows[0].InwardID);
                } else {
                    const totalPhysical = item.Quantity + item.FreeQty;
                    await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalPhysical), item.ProductID]);
                    await adjustBatchStock(client, {
                        ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                        ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: totalPhysical
                    });
                    if (item.SourcePOItemID) {
                        const poUp = await client.query(`
                            UPDATE "PurchaseOrderItems" SET "BilledQty" = "BilledQty" + $1
                            WHERE "POItemID" = $2 RETURNING "POID"
                        `, [item.Quantity, item.SourcePOItemID]);
                        if (poUp.rows[0]?.POID) touchedPOs.add(poUp.rows[0].POID);
                    }
                }
            }

            for (const poId of touchedPOs) await recalcPOStatus(client, poId);
            for (const inwId of touchedInwards) await recalcInwardStatus(client, inwId);

            // Auto-post balanced double-entry Purchase Voucher (Party + Purchase + GST + Charges + Round Off + TDS)
            if (totals.netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'purchase',
                    docKind: 'invoice',
                    docNo: invoiceNo,
                    partyAccountId: Number(data.SupplierAccountID),
                    rcm: data.RCM || 'NO',
                    preferredMainAccountId: data.PurchaseAccountID ? Number(data.PurchaseAccountID) : null,
                    totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `PUR-${invoiceNo}`,
                    VoucherDate: data.InvoiceDate,
                    VoucherType: 'Purchase',
                    FirmID: scope.FirmID,
                    BranchID: scope.BranchID,
                    FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: invoiceNo,
                    Narration: `Auto-posted from Purchase Invoice ${invoiceNo}${data.RefNo ? ' [Ref: ' + data.RefNo + ']' : ''}${data.BillNo ? ' (Bill ' + data.BillNo + ')' : ''}`,
                    lines
                }, client);
                await client.query(`UPDATE "PurchaseInvoices" SET "VoucherID" = $1 WHERE "PurchaseID" = $2`, [voucher.VoucherID, purchaseId]);
            }

            await client.query('COMMIT');
            return await this.getById(purchaseId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async update(id, data) {
        if (!data.SupplierAccountID) throw new Error('Supplier account is required.');
        if (!Array.isArray(data.items) || data.items.length === 0) throw new Error('At least one product line item is required.');
        const partyType = data.PartyType || 'Local';
        const normalized = data.items.map((it, idx) => {
            const qty = Number(it.Quantity || 0);
            if (!it.ProductID) throw new Error(`Item ${idx + 1}: Product is required.`);
            if (qty <= 0) throw new Error(`Item ${idx + 1}: Quantity must be greater than 0.`);
            const erp = computeLineErp(it, qty, partyType);
            return {
                LineNo: idx + 1, ProductID: Number(it.ProductID), UnitID: it.UnitID ? Number(it.UnitID) : null,
                SourcePOID: it.SourcePOID ? Number(it.SourcePOID) : null,
                SourcePOItemID: it.SourcePOItemID ? Number(it.SourcePOItemID) : null,
                SourceInwardID: it.SourceInwardID ? Number(it.SourceInwardID) : null,
                SourceInwardItemID: it.SourceInwardItemID ? Number(it.SourceInwardItemID) : null,
                BatchNo: (it.BatchNo || '').toString().trim() || null,
                MfgDate: it.MfgDate || null, ExpiryDate: it.ExpiryDate || null,
                Quantity: qty, FreeQty: Math.max(0, Number(it.FreeQty || 0)), Rate: Number(it.Rate || 0),
                DiscountPercent: Number(it.DiscPer === 'Pct' ? (it.DiscRate ?? it.DiscountPercent ?? 0) : (it.DiscountPercent || 0)),
                TaxPercent: Number(it.TaxPercent || (erp.SGSTPercent + erp.CGSTPercent + erp.IGSTPercent) || 0),
                erp
            };
        });
        const totals = computeHeaderErpTotals(data, normalized.map(n => n.erp), data.charges || []);
        const scope = resolveScope(data);
        const refType = data.RefType || (normalized.some(i => i.SourceInwardItemID) ? 'Inward' : (normalized.some(i => i.SourcePOItemID) ? 'PO' : 'Direct'));

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const existing = await client.query(`SELECT "InvoiceNo", "Status", "VoucherID" FROM "PurchaseInvoices" WHERE "PurchaseID" = $1`, [id]);
            if (existing.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(existing.rows[0].Status, 'Purchase Invoice');
            const invoiceNo = data.InvoiceNo?.trim() || existing.rows[0].InvoiceNo;
            const oldVoucherId = existing.rows[0].VoucherID;

            const oldItems = await client.query(`
                SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate",
                       "Quantity", "FreeQty", "SourcePOItemID", "SourceInwardItemID"
                FROM "PurchaseInvoiceItems" WHERE "PurchaseID" = $1
            `, [id]);
            const touchedPOs = new Set();
            const touchedInwards = new Set();
            for (const it of oldItems.rows) {
                if (it.SourceInwardItemID) {
                    const inwUp = await client.query(`UPDATE "PurchaseInwardItems" SET "InvoicedQty" = GREATEST(0, "InvoicedQty" - $1) WHERE "InwardItemID" = $2 RETURNING "InwardID"`, [it.Quantity, it.SourceInwardItemID]);
                    if (inwUp.rows[0]?.InwardID) touchedInwards.add(inwUp.rows[0].InwardID);
                } else {
                    const totalOld = Number(it.Quantity || 0) + Number(it.FreeQty || 0);
                    await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalOld), it.ProductID]);
                    await adjustBatchStock(client, {
                        ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                        ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: -totalOld
                    });
                    if (it.SourcePOItemID) {
                        const poUp = await client.query(`UPDATE "PurchaseOrderItems" SET "BilledQty" = GREATEST(0, "BilledQty" - $1) WHERE "POItemID" = $2 RETURNING "POID"`, [it.Quantity, it.SourcePOItemID]);
                        if (poUp.rows[0]?.POID) touchedPOs.add(poUp.rows[0].POID);
                    }
                }
            }
            if (oldVoucherId) {
                await client.query(`UPDATE "PurchaseInvoices" SET "VoucherID" = NULL WHERE "PurchaseID" = $1`, [id]);
                await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [oldVoucherId]);
            }
            await client.query(`
                UPDATE "PurchaseInvoices" SET
                    "InvoiceNo" = $2, "InvoiceDate" = $3, "SupplierAccountID" = $4,
                    "BillNo" = $5, "BillDate" = $6, "SubTotal" = $7, "DiscountAmount" = $8,
                    "TaxAmount" = $9, "RoundOff" = $10, "NetAmount" = $11, "PaymentMode" = $12,
                    "Remarks" = $13, "RefType" = $14, "RefID" = $15, "RefNo" = $16, "ModifiedDate" = NOW()
                WHERE "PurchaseID" = $1
            `, [
                id, invoiceNo, data.InvoiceDate, Number(data.SupplierAccountID),
                data.BillNo || '', data.BillDate || data.InvoiceDate,
                totals.subTotal, Number(data.DiscountAmount || 0), totals.taxAmount, totals.roundOff, totals.netAmount,
                data.PaymentMode || 'Credit', data.Remarks || '', refType, data.RefID ? Number(data.RefID) : null, data.RefNo || ''
            ]);
            await persistHeaderErp(client, 'PurchaseInvoices', 'PurchaseID', id, data, totals);
            await saveCharges(client, 'PurchaseInvoice', id, totals.normCharges);
            await client.query(`DELETE FROM "PurchaseInvoiceItems" WHERE "PurchaseID" = $1`, [id]);
            for (const item of normalized) {
                const iRes = await client.query(`
                    INSERT INTO "PurchaseInvoiceItems" (
                        "PurchaseID", "LineNo", "ProductID", "UnitID", "Quantity", "FreeQty", "Rate",
                        "DiscountPercent", "TaxPercent", "TaxAmount", "LineTotal",
                        "SourcePOID", "SourcePOItemID", "SourceInwardID", "SourceInwardItemID",
                        "BatchNo", "MfgDate", "ExpiryDate"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18)
                    RETURNING "ItemID"
                `, [
                    id, item.LineNo, item.ProductID, item.UnitID, item.Quantity, item.FreeQty, item.Rate,
                    item.DiscountPercent, item.TaxPercent, item.erp.TaxAmount, item.erp.LineTotal,
                    item.SourcePOID, item.SourcePOItemID, item.SourceInwardID, item.SourceInwardItemID,
                    item.BatchNo, item.MfgDate, item.ExpiryDate
                ]);
                await persistLineErp(client, 'PurchaseInvoiceItems', 'ItemID', iRes.rows[0].ItemID, item.erp);
                if (item.SourceInwardItemID) {
                    const inwUp = await client.query(`UPDATE "PurchaseInwardItems" SET "InvoicedQty" = "InvoicedQty" + $1 WHERE "InwardItemID" = $2 RETURNING "InwardID"`, [item.Quantity, item.SourceInwardItemID]);
                    if (inwUp.rows[0]?.InwardID) touchedInwards.add(inwUp.rows[0].InwardID);
                } else {
                    const totalNew = item.Quantity + item.FreeQty;
                    await client.query(`UPDATE "Products" SET "StockQuantity" = "StockQuantity" + $1 WHERE "ProductID" = $2`, [Math.round(totalNew), item.ProductID]);
                    await adjustBatchStock(client, {
                        ProductID: item.ProductID, BatchNo: item.BatchNo, MfgDate: item.MfgDate,
                        ExpiryDate: item.ExpiryDate, UnitID: item.UnitID, Rate: item.Rate, QtyDelta: totalNew
                    });
                    if (item.SourcePOItemID) {
                        const poUp = await client.query(`UPDATE "PurchaseOrderItems" SET "BilledQty" = "BilledQty" + $1 WHERE "POItemID" = $2 RETURNING "POID"`, [item.Quantity, item.SourcePOItemID]);
                        if (poUp.rows[0]?.POID) touchedPOs.add(poUp.rows[0].POID);
                    }
                }
            }
            for (const poId of touchedPOs) await recalcPOStatus(client, poId);
            for (const inwId of touchedInwards) await recalcInwardStatus(client, inwId);
            if (totals.netAmount > 0) {
                const lines = await buildPostingLines(client, {
                    side: 'purchase', docKind: 'invoice', docNo: invoiceNo,
                    partyAccountId: Number(data.SupplierAccountID), rcm: data.RCM || 'NO',
                    preferredMainAccountId: data.PurchaseAccountID ? Number(data.PurchaseAccountID) : null, totals
                });
                const voucher = await VoucherModel.create({
                    VoucherNo: `PUR-${invoiceNo}`, VoucherDate: data.InvoiceDate, VoucherType: 'Purchase',
                    FirmID: scope.FirmID, BranchID: scope.BranchID, FinancialYearID: scope.FinancialYearID,
                    ReferenceNo: invoiceNo,
                    Narration: `Auto-posted from Purchase Invoice ${invoiceNo}${data.RefNo ? ' [Ref: ' + data.RefNo + ']' : ''}${data.BillNo ? ' (Bill ' + data.BillNo + ')' : ''}`,
                    lines
                }, client);
                await client.query(`UPDATE "PurchaseInvoices" SET "VoucherID" = $1 WHERE "PurchaseID" = $2`, [voucher.VoucherID, id]);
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
            const existing = await client.query(`SELECT "VoucherID", "Status" FROM "PurchaseInvoices" WHERE "PurchaseID" = $1`, [id]);
            if (existing.rows.length === 0) { await client.query('ROLLBACK'); return false; }
            assertEditable(existing.rows[0].Status, 'Purchase Invoice');

            const items = await client.query(`
                SELECT "ProductID", "UnitID", "BatchNo", "MfgDate", "ExpiryDate", "Rate",
                       "Quantity", "FreeQty", "SourcePOItemID", "SourceInwardItemID"
                FROM "PurchaseInvoiceItems" WHERE "PurchaseID" = $1
            `, [id]);
            const touchedPOs = new Set();
            const touchedInwards = new Set();

            for (const it of items.rows) {
                if (it.SourceInwardItemID) {
                    const inwUp = await client.query(`
                        UPDATE "PurchaseInwardItems" SET "InvoicedQty" = GREATEST(0, "InvoicedQty" - $1)
                        WHERE "InwardItemID" = $2 RETURNING "InwardID"
                    `, [it.Quantity, it.SourceInwardItemID]);
                    if (inwUp.rows[0]?.InwardID) touchedInwards.add(inwUp.rows[0].InwardID);
                } else {
                    const totalPhysical = Number(it.Quantity || 0) + Number(it.FreeQty || 0);
                    await client.query(`UPDATE "Products" SET "StockQuantity" = GREATEST(0, "StockQuantity" - $1) WHERE "ProductID" = $2`, [Math.round(totalPhysical), it.ProductID]);
                    await adjustBatchStock(client, {
                        ProductID: it.ProductID, BatchNo: it.BatchNo, MfgDate: it.MfgDate,
                        ExpiryDate: it.ExpiryDate, UnitID: it.UnitID, Rate: it.Rate, QtyDelta: -totalPhysical
                    });
                    if (it.SourcePOItemID) {
                        const poUp = await client.query(`
                            UPDATE "PurchaseOrderItems" SET "BilledQty" = GREATEST(0, "BilledQty" - $1)
                            WHERE "POItemID" = $2 RETURNING "POID"
                        `, [it.Quantity, it.SourcePOItemID]);
                        if (poUp.rows[0]?.POID) touchedPOs.add(poUp.rows[0].POID);
                    }
                }
            }

            await deleteCharges(client, 'PurchaseInvoice', id);
            const voucherId = existing.rows[0].VoucherID;
            await client.query(`DELETE FROM "PurchaseInvoices" WHERE "PurchaseID" = $1`, [id]);
            if (voucherId) await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [voucherId]);

            for (const poId of touchedPOs) await recalcPOStatus(client, poId);
            for (const inwId of touchedInwards) await recalcInwardStatus(client, inwId);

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

module.exports = PurchaseInvoiceModel;
