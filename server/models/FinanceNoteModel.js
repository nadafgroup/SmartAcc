const { getPool } = require('../config/database');
const VoucherModel = require('./VoucherModel');
const { getSystemConfig } = require('./AccountPostingHelper');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');
const { assertEditable } = require('./docLockHelper');

const round2 = (n) => Number((Number(n) || 0).toFixed(2));

class FinanceNoteModel {
    static async getNextNoteNo(noteType = 'CreditNote') {
        const prefix = noteType === 'DebitNote' ? 'DN' : 'CN';
        const year = new Date().getFullYear();
        const res = await getPool().query(
            `SELECT COUNT(*)::int AS cnt FROM "FinanceNotes" WHERE "NoteType" = $1`,
            [noteType]
        );
        return `${prefix}-${year}-${String((res.rows[0].cnt || 0) + 1).padStart(4, '0')}`;
    }

    static async getAll(noteType = null) {
        const params = [];
        const conds = [];
        if (noteType) {
            params.push(noteType);
            conds.push(`n."NoteType" = $${params.length}`);
        }
        conds.push(...buildScopeConditions('n', params));
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT n.*,
                   ai."AccountCode",
                   ai."AccountName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*)::int FROM "FinanceNoteItems" i WHERE i."NoteID" = n."NoteID") AS "ItemCount"
            FROM "FinanceNotes" n
            INNER JOIN "AccountInfo" ai ON n."AccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON n."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON n."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON n."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY n."NoteDate" DESC, n."NoteID" DESC
        `, params);
        return res.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const hRes = await pool.query(`
            SELECT n.*,
                   ai."AccountCode",
                   ai."AccountName",
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode"
            FROM "FinanceNotes" n
            INNER JOIN "AccountInfo" ai ON n."AccountID" = ai."AccountID"
            LEFT JOIN "Firms" f ON n."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON n."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON n."FinancialYearID" = fy."FinancialYearID"
            WHERE n."NoteID" = $1
        `, [id]);
        if (hRes.rows.length === 0) return null;

        const iRes = await pool.query(`
            SELECT i.*, ai."AccountCode", ai."AccountName"
            FROM "FinanceNoteItems" i
            INNER JOIN "AccountInfo" ai ON i."AccountID" = ai."AccountID"
            WHERE i."NoteID" = $1
            ORDER BY i."LineNo", i."NoteItemID"
        `, [id]);
        return { ...hRes.rows[0], items: iRes.rows };
    }

    static async create(data) {
        const noteType = data.NoteType === 'DebitNote' ? 'DebitNote' : 'CreditNote';
        if (!data.AccountID) throw new Error('Party Account Name is required.');
        if (!Array.isArray(data.items) || data.items.length === 0) {
            throw new Error('At least one ledger line item is required.');
        }

        const isLocal = (data.PartyType || 'Local') !== 'Interstate';
        let sumTaxable = 0, sumSGST = 0, sumCGST = 0, sumIGST = 0, sumTotal = 0;

        const normalized = data.items.map((it, idx) => {
            if (!it.AccountID) throw new Error(`Line ${idx + 1}: Account is required.`);
            const taxable = round2(it.TaxableAmount || 0);
            const sgstPct = isLocal ? round2(it.SGSTPercent || 0) : 0;
            const cgstPct = isLocal ? round2(it.CGSTPercent || 0) : 0;
            const igstPct = isLocal ? 0 : round2(it.IGSTPercent || 0);
            const sgstAmt = isLocal ? round2(it.SGSTAmount !== undefined && it.SGSTAmount !== null && it.SGSTAmount !== '' ? it.SGSTAmount : taxable * sgstPct / 100) : 0;
            const cgstAmt = isLocal ? round2(it.CGSTAmount !== undefined && it.CGSTAmount !== null && it.CGSTAmount !== '' ? it.CGSTAmount : taxable * cgstPct / 100) : 0;
            const igstAmt = !isLocal ? round2(it.IGSTAmount !== undefined && it.IGSTAmount !== null && it.IGSTAmount !== '' ? it.IGSTAmount : taxable * igstPct / 100) : 0;
            const total = round2(taxable + sgstAmt + cgstAmt + igstAmt);
            sumTaxable = round2(sumTaxable + taxable);
            sumSGST = round2(sumSGST + sgstAmt);
            sumCGST = round2(sumCGST + cgstAmt);
            sumIGST = round2(sumIGST + igstAmt);
            sumTotal = round2(sumTotal + total);
            return {
                LineNo: idx + 1,
                AccountID: Number(it.AccountID),
                TaxableAmount: taxable,
                SGSTPercent: sgstPct,
                SGSTAmount: sgstAmt,
                CGSTPercent: cgstPct,
                CGSTAmount: cgstAmt,
                IGSTPercent: igstPct,
                IGSTAmount: igstAmt,
                TotalAmount: total,
                Narration: (it.Narration || '').toString().trim(),
                AgainstRef: (it.AgainstRef || 'None').toString(),
                LinkedBill: (it.LinkedBill || '').toString().trim(),
                HSNCode: (it.HSNCode || '').toString().trim()
            };
        });

        const activeLines = normalized.filter(l => l.TotalAmount > 0);
        if (activeLines.length === 0) {
            throw new Error('At least one line must have an amount greater than 0.');
        }

        const scope = resolveScope(data);
        const noteNo = data.NoteNo?.trim() || await this.getNextNoteNo(noteType);
        const client = await getPool().connect();

        try {
            await client.query('BEGIN');
            const hRes = await client.query(`
                INSERT INTO "FinanceNotes" (
                    "NoteType", "NoteNo", "NoteDate", "DocNo", "AgainstType", "AccountID",
                    "Reason", "MemoNo", "TaxType", "GSTRegType", "PartyType",
                    "RefNo", "RefDate", "BillNo", "BillDate",
                    "EInvoiceIRN", "EInvoiceAckNo", "EInvoiceAckDate", "EInvoiceCancelDate",
                    "TaxableAmount", "SGSTAmount", "CGSTAmount", "IGSTAmount", "NetAmount",
                    "Remarks", "Status", "FirmID", "BranchID", "FinancialYearID", "CreatedBy"
                )
                VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22,$23,$24,$25,'Posted',$26,$27,$28,$29)
                RETURNING "NoteID"
            `, [
                noteType, noteNo, data.NoteDate, data.DocNo || noteNo,
                data.AgainstType || 'General', Number(data.AccountID),
                data.Reason || 'Post sale discount', data.MemoNo || '',
                data.TaxType || 'GST', data.GSTRegType || 'Regular', data.PartyType || 'Local',
                data.RefNo || '', data.RefDate || null, data.BillNo || '', data.BillDate || null,
                data.EInvoiceIRN || null, data.EInvoiceAckNo || null,
                data.EInvoiceAckDate || null, data.EInvoiceCancelDate || null,
                sumTaxable, sumSGST, sumCGST, sumIGST, sumTotal,
                data.Remarks || '', scope.FirmID, scope.BranchID, scope.FinancialYearID,
                data.CreatedBy || 'Admin'
            ]);
            const noteId = hRes.rows[0].NoteID;

            for (const it of normalized) {
                await client.query(`
                    INSERT INTO "FinanceNoteItems" (
                        "NoteID", "LineNo", "AccountID", "TaxableAmount",
                        "SGSTPercent", "SGSTAmount", "CGSTPercent", "CGSTAmount",
                        "IGSTPercent", "IGSTAmount", "TotalAmount",
                        "Narration", "AgainstRef", "LinkedBill", "HSNCode"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
                `, [
                    noteId, it.LineNo, it.AccountID, it.TaxableAmount,
                    it.SGSTPercent, it.SGSTAmount, it.CGSTPercent, it.CGSTAmount,
                    it.IGSTPercent, it.IGSTAmount, it.TotalAmount,
                    it.Narration, it.AgainstRef, it.LinkedBill, it.HSNCode
                ]);
            }

            // Build balanced double-entry Voucher lines
            // Credit Note: Dr line accounts + Dr GST, Cr Party
            // Debit Note:  Dr Party, Cr line accounts + Cr GST
            const cfg = await getSystemConfig(client);
            const isCreditNote = noteType === 'CreditNote';
            const voucherLines = [];

            const addLine = (accountId, side, amount, narration) => {
                const a = round2(amount);
                if (a <= 0) return;
                voucherLines.push({
                    AccountID: Number(accountId),
                    DebitAmount: side === 'Dr' ? a : 0,
                    CreditAmount: side === 'Cr' ? a : 0,
                    Narration: narration || ''
                });
            };

            const lineSide = isCreditNote ? 'Dr' : 'Cr';
            const partySide = isCreditNote ? 'Cr' : 'Dr';
            const docLabel = isCreditNote ? 'Credit Note' : 'Debit Note';

            for (const it of activeLines) {
                addLine(it.AccountID, lineSide, it.TaxableAmount, it.Narration || `${docLabel} ${noteNo}`);
            }
            if (sumSGST > 0) {
                if (!cfg.SGSTAccountID) throw new Error('SGST Account is not configured in Administration → GST & Accounting Configuration.');
                addLine(cfg.SGSTAccountID, lineSide, sumSGST, `SGST ${docLabel} ${noteNo}`);
            }
            if (sumCGST > 0) {
                if (!cfg.CGSTAccountID) throw new Error('CGST Account is not configured in Administration → GST & Accounting Configuration.');
                addLine(cfg.CGSTAccountID, lineSide, sumCGST, `CGST ${docLabel} ${noteNo}`);
            }
            if (sumIGST > 0) {
                if (!cfg.IGSTAccountID) throw new Error('IGST Account is not configured in Administration → GST & Accounting Configuration.');
                addLine(cfg.IGSTAccountID, lineSide, sumIGST, `IGST ${docLabel} ${noteNo}`);
            }
            addLine(Number(data.AccountID), partySide, sumTotal, `${docLabel} ${noteNo}${data.Reason ? ' (' + data.Reason + ')' : ''}`);

            const voucher = await VoucherModel.create({
                VoucherNo: `${isCreditNote ? 'FCN' : 'FDN'}-${noteNo}`,
                VoucherDate: data.NoteDate,
                VoucherType: noteType,
                FirmID: scope.FirmID,
                BranchID: scope.BranchID,
                FinancialYearID: scope.FinancialYearID,
                ReferenceNo: data.RefNo || noteNo,
                Narration: `${docLabel} (${data.AgainstType || 'General'}) ${noteNo} — ${data.Reason || ''}`.trim(),
                lines: voucherLines
            }, client);

            await client.query(`UPDATE "FinanceNotes" SET "VoucherID" = $1 WHERE "NoteID" = $2`, [voucher.VoucherID, noteId]);
            await client.query('COMMIT');
            return await this.getById(noteId);
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    }

    static async update(id, data) {
        if (!data.AccountID) throw new Error('Party Account Name is required.');
        if (!Array.isArray(data.items) || data.items.length === 0) throw new Error('At least one ledger line item is required.');
        const isLocal = (data.PartyType || 'Local') !== 'Interstate';
        let sumTaxable = 0, sumSGST = 0, sumCGST = 0, sumIGST = 0, sumTotal = 0;
        const normalized = data.items.map((it, idx) => {
            if (!it.AccountID) throw new Error(`Line ${idx + 1}: Account is required.`);
            const taxable = round2(it.TaxableAmount || 0);
            const sgstPct = isLocal ? round2(it.SGSTPercent || 0) : 0;
            const cgstPct = isLocal ? round2(it.CGSTPercent || 0) : 0;
            const igstPct = isLocal ? 0 : round2(it.IGSTPercent || 0);
            const sgstAmt = isLocal ? round2(it.SGSTAmount !== undefined && it.SGSTAmount !== null && it.SGSTAmount !== '' ? it.SGSTAmount : taxable * sgstPct / 100) : 0;
            const cgstAmt = isLocal ? round2(it.CGSTAmount !== undefined && it.CGSTAmount !== null && it.CGSTAmount !== '' ? it.CGSTAmount : taxable * cgstPct / 100) : 0;
            const igstAmt = !isLocal ? round2(it.IGSTAmount !== undefined && it.IGSTAmount !== null && it.IGSTAmount !== '' ? it.IGSTAmount : taxable * igstPct / 100) : 0;
            const total = round2(taxable + sgstAmt + cgstAmt + igstAmt);
            sumTaxable = round2(sumTaxable + taxable); sumSGST = round2(sumSGST + sgstAmt);
            sumCGST = round2(sumCGST + cgstAmt); sumIGST = round2(sumIGST + igstAmt); sumTotal = round2(sumTotal + total);
            return {
                LineNo: idx + 1, AccountID: Number(it.AccountID), TaxableAmount: taxable,
                SGSTPercent: sgstPct, SGSTAmount: sgstAmt, CGSTPercent: cgstPct, CGSTAmount: cgstAmt,
                IGSTPercent: igstPct, IGSTAmount: igstAmt, TotalAmount: total,
                Narration: (it.Narration || '').toString().trim(), AgainstRef: (it.AgainstRef || 'None').toString(),
                LinkedBill: (it.LinkedBill || '').toString().trim(), HSNCode: (it.HSNCode || '').toString().trim()
            };
        });
        const activeLines = normalized.filter(l => l.TotalAmount > 0);
        if (activeLines.length === 0) throw new Error('At least one line must have an amount greater than 0.');
        const scope = resolveScope(data);

        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            const hRes = await client.query(`SELECT "NoteType", "NoteNo", "Status", "VoucherID" FROM "FinanceNotes" WHERE "NoteID" = $1`, [id]);
            if (hRes.rows.length === 0) { await client.query('ROLLBACK'); return null; }
            assertEditable(hRes.rows[0].Status, hRes.rows[0].NoteType === 'DebitNote' ? 'Debit Note' : 'Credit Note');
            const noteType = hRes.rows[0].NoteType;
            const noteNo = data.NoteNo?.trim() || hRes.rows[0].NoteNo;
            const oldVoucherId = hRes.rows[0].VoucherID;
            if (oldVoucherId) {
                await client.query(`UPDATE "FinanceNotes" SET "VoucherID" = NULL WHERE "NoteID" = $1`, [id]);
                await client.query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [oldVoucherId]);
            }
            await client.query(`
                UPDATE "FinanceNotes" SET
                    "NoteNo" = $2, "NoteDate" = $3, "DocNo" = $4, "AgainstType" = $5, "AccountID" = $6,
                    "Reason" = $7, "MemoNo" = $8, "TaxType" = $9, "GSTRegType" = $10, "PartyType" = $11,
                    "RefNo" = $12, "RefDate" = $13, "BillNo" = $14, "BillDate" = $15,
                    "EInvoiceIRN" = $16, "EInvoiceAckNo" = $17, "EInvoiceAckDate" = $18, "EInvoiceCancelDate" = $19,
                    "TaxableAmount" = $20, "SGSTAmount" = $21, "CGSTAmount" = $22, "IGSTAmount" = $23, "NetAmount" = $24,
                    "Remarks" = $25, "ModifiedDate" = NOW()
                WHERE "NoteID" = $1
            `, [
                id, noteNo, data.NoteDate, data.DocNo || noteNo,
                data.AgainstType || 'General', Number(data.AccountID),
                data.Reason || 'Post sale discount', data.MemoNo || '',
                data.TaxType || 'GST', data.GSTRegType || 'Regular', data.PartyType || 'Local',
                data.RefNo || '', data.RefDate || null, data.BillNo || '', data.BillDate || null,
                data.EInvoiceIRN || null, data.EInvoiceAckNo || null,
                data.EInvoiceAckDate || null, data.EInvoiceCancelDate || null,
                sumTaxable, sumSGST, sumCGST, sumIGST, sumTotal, data.Remarks || ''
            ]);
            await client.query(`DELETE FROM "FinanceNoteItems" WHERE "NoteID" = $1`, [id]);
            for (const it of normalized) {
                await client.query(`
                    INSERT INTO "FinanceNoteItems" (
                        "NoteID", "LineNo", "AccountID", "TaxableAmount",
                        "SGSTPercent", "SGSTAmount", "CGSTPercent", "CGSTAmount",
                        "IGSTPercent", "IGSTAmount", "TotalAmount",
                        "Narration", "AgainstRef", "LinkedBill", "HSNCode"
                    )
                    VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
                `, [
                    id, it.LineNo, it.AccountID, it.TaxableAmount,
                    it.SGSTPercent, it.SGSTAmount, it.CGSTPercent, it.CGSTAmount,
                    it.IGSTPercent, it.IGSTAmount, it.TotalAmount,
                    it.Narration, it.AgainstRef, it.LinkedBill, it.HSNCode
                ]);
            }
            const cfg = await getSystemConfig(client);
            const isCreditNote = noteType === 'CreditNote';
            const voucherLines = [];
            const addLine = (accountId, side, amount, narration) => {
                const a = round2(amount); if (a <= 0) return;
                voucherLines.push({ AccountID: Number(accountId), DebitAmount: side === 'Dr' ? a : 0, CreditAmount: side === 'Cr' ? a : 0, Narration: narration || '' });
            };
            const lineSide = isCreditNote ? 'Dr' : 'Cr';
            const partySide = isCreditNote ? 'Cr' : 'Dr';
            const docLabel = isCreditNote ? 'Credit Note' : 'Debit Note';
            for (const it of activeLines) addLine(it.AccountID, lineSide, it.TaxableAmount, it.Narration || `${docLabel} ${noteNo}`);
            if (sumSGST > 0) { if (!cfg.SGSTAccountID) throw new Error('SGST Account is not configured.'); addLine(cfg.SGSTAccountID, lineSide, sumSGST, `SGST ${docLabel} ${noteNo}`); }
            if (sumCGST > 0) { if (!cfg.CGSTAccountID) throw new Error('CGST Account is not configured.'); addLine(cfg.CGSTAccountID, lineSide, sumCGST, `CGST ${docLabel} ${noteNo}`); }
            if (sumIGST > 0) { if (!cfg.IGSTAccountID) throw new Error('IGST Account is not configured.'); addLine(cfg.IGSTAccountID, lineSide, sumIGST, `IGST ${docLabel} ${noteNo}`); }
            addLine(Number(data.AccountID), partySide, sumTotal, `${docLabel} ${noteNo}${data.Reason ? ' (' + data.Reason + ')' : ''}`);
            const voucher = await VoucherModel.create({
                VoucherNo: `${isCreditNote ? 'FCN' : 'FDN'}-${noteNo}`, VoucherDate: data.NoteDate, VoucherType: noteType,
                FirmID: scope.FirmID, BranchID: scope.BranchID, FinancialYearID: scope.FinancialYearID,
                ReferenceNo: data.RefNo || noteNo,
                Narration: `${docLabel} (${data.AgainstType || 'General'}) ${noteNo} — ${data.Reason || ''}`.trim(),
                lines: voucherLines
            }, client);
            await client.query(`UPDATE "FinanceNotes" SET "VoucherID" = $1 WHERE "NoteID" = $2`, [voucher.VoucherID, id]);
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
            const hRes = await client.query(`SELECT "VoucherID", "Status", "NoteType" FROM "FinanceNotes" WHERE "NoteID" = $1`, [id]);
            if (hRes.rows.length === 0) {
                await client.query('ROLLBACK');
                return false;
            }
            assertEditable(hRes.rows[0].Status, hRes.rows[0].NoteType === 'DebitNote' ? 'Debit Note' : 'Credit Note');
            const voucherId = hRes.rows[0].VoucherID;
            await client.query(`DELETE FROM "FinanceNotes" WHERE "NoteID" = $1`, [id]);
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

module.exports = FinanceNoteModel;
