const { getPool } = require('../config/database');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');

class VoucherModel {
    static async getNextVoucherNo(voucherType) {
        const prefixMap = {
            Receipt: 'RCPT',
            Payment: 'PYMT',
            Contra: 'CNTR',
            Journal: 'JRNL',
            Purchase: 'PURC',
            Sales: 'SALE',
            PurchaseReturn: 'PRTN',
            SalesReturn: 'SRTN',
            CreditNote: 'CN',
            DebitNote: 'DN'
        };
        const prefix = prefixMap[voucherType] || 'VCH';
        const year = new Date().getFullYear();
        const res = await getPool().query(
            `SELECT COUNT(*) AS cnt FROM "Vouchers" WHERE "VoucherType" = $1`,
            [voucherType]
        );
        const seq = String((res.rows[0].cnt || 0) + 1).padStart(4, '0');
        return `${prefix}-${year}-${seq}`;
    }

    static async getAll(filters = {}) {
        const conditions = [];
        const params = [];
        if (filters.type) {
            params.push(filters.type);
            conditions.push(`v."VoucherType" = $${params.length}`);
        }
        if (filters.from) {
            params.push(filters.from);
            conditions.push(`v."VoucherDate" >= $${params.length}`);
        }
        if (filters.to) {
            params.push(filters.to);
            conditions.push(`v."VoucherDate" <= $${params.length}`);
        }
        conditions.push(...buildScopeConditions('v', params));
        const where = conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';
        const res = await getPool().query(`
            SELECT v.*,
                   f."TradeName" AS "FirmName",
                   b."Name" AS "BranchName",
                   fy."YearCode" AS "YearCode",
                   (SELECT COUNT(*) FROM "VoucherLines" vl WHERE vl."VoucherID" = v."VoucherID") AS "LineCount"
            FROM "Vouchers" v
            LEFT JOIN "Firms" f ON v."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON v."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON v."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY v."VoucherDate" DESC, v."VoucherID" DESC
        `, params);
        return res.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const vRes = await pool.query(`
            SELECT v.*, f."TradeName" AS "FirmName", b."Name" AS "BranchName", fy."YearCode" AS "YearCode"
            FROM "Vouchers" v
            LEFT JOIN "Firms" f ON v."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON v."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON v."FinancialYearID" = fy."FinancialYearID"
            WHERE v."VoucherID" = $1
        `, [id]);
        if (vRes.rows.length === 0) return null;

        const lRes = await pool.query(`
            SELECT vl.*, ai."AccountCode", ai."AccountName", ag."GroupName"
            FROM "VoucherLines" vl
            INNER JOIN "AccountInfo" ai ON vl."AccountID" = ai."AccountID"
            LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
            WHERE vl."VoucherID" = $1
            ORDER BY vl."LineNo", vl."LineID"
        `, [id]);

        return { ...vRes.rows[0], lines: lRes.rows };
    }

    static validateLines(lines) {
        if (!Array.isArray(lines) || lines.length < 2) {
            throw new Error('At least 2 ledger lines (Debit & Credit) are required.');
        }
        let totalDebit = 0;
        let totalCredit = 0;
        const normalized = lines.map((l, idx) => {
            const dr = Number(l.DebitAmount || 0);
            const cr = Number(l.CreditAmount || 0);
            if (!l.AccountID) throw new Error(`Line ${idx + 1}: Account is required.`);
            if (dr < 0 || cr < 0) throw new Error(`Line ${idx + 1}: Amounts cannot be negative.`);
            if (dr === 0 && cr === 0) throw new Error(`Line ${idx + 1}: Enter either Debit or Credit amount.`);
            totalDebit += dr;
            totalCredit += cr;
            return {
                LineNo: idx + 1,
                AccountID: Number(l.AccountID),
                DebitAmount: Number(dr.toFixed(2)),
                CreditAmount: Number(cr.toFixed(2)),
                Narration: l.Narration || ''
            };
        });
        totalDebit = Number(totalDebit.toFixed(2));
        totalCredit = Number(totalCredit.toFixed(2));
        if (totalDebit <= 0 || totalDebit !== totalCredit) {
            throw new Error(`Voucher is not balanced! Total Debit (${totalDebit.toFixed(2)}) must equal Total Credit (${totalCredit.toFixed(2)}).`);
        }
        return { normalized, totalDebit, totalCredit };
    }

    static async create(data, existingClient = null) {
        const { normalized, totalDebit, totalCredit } = this.validateLines(data.lines);
        const scope = resolveScope(data);
        const voucherNo = data.VoucherNo?.trim() || await this.getNextVoucherNo(data.VoucherType);
        const client = existingClient || await getPool().connect();
        const ownTx = !existingClient;

        try {
            if (ownTx) await client.query('BEGIN');
            const vRes = await client.query(`
                INSERT INTO "Vouchers" (
                    "VoucherNo", "VoucherDate", "VoucherType", "FirmID", "BranchID", "FinancialYearID",
                    "ReferenceNo", "Narration", "TotalDebit", "TotalCredit", "Status", "CreatedBy"
                )
                VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
                RETURNING "VoucherID"
            `, [
                voucherNo,
                data.VoucherDate,
                data.VoucherType,
                scope.FirmID,
                scope.BranchID,
                scope.FinancialYearID,
                data.ReferenceNo || '',
                data.Narration || '',
                totalDebit,
                totalCredit,
                data.Status || 'Posted',
                data.CreatedBy || 'Admin'
            ]);

            const voucherId = vRes.rows[0].VoucherID;
            for (const line of normalized) {
                await client.query(`
                    INSERT INTO "VoucherLines" ("VoucherID", "LineNo", "AccountID", "DebitAmount", "CreditAmount", "Narration")
                    VALUES ($1, $2, $3, $4, $5, $6)
                `, [voucherId, line.LineNo, line.AccountID, line.DebitAmount, line.CreditAmount, line.Narration]);
            }

            if (ownTx) await client.query('COMMIT');
            if (ownTx) return await this.getById(voucherId);
            return { VoucherID: voucherId, VoucherNo: voucherNo };
        } catch (err) {
            if (ownTx) await client.query('ROLLBACK');
            throw err;
        } finally {
            if (ownTx) client.release();
        }
    }

    static async update(id, data) {
        const { normalized, totalDebit, totalCredit } = this.validateLines(data.lines);
        const scope = resolveScope(data);
        const client = await getPool().connect();
        try {
            await client.query('BEGIN');
            await client.query(`
                UPDATE "Vouchers"
                SET "VoucherNo" = $2,
                    "VoucherDate" = $3,
                    "VoucherType" = $4,
                    "FirmID" = COALESCE($5, "FirmID"),
                    "BranchID" = COALESCE($6, "BranchID"),
                    "FinancialYearID" = COALESCE($7, "FinancialYearID"),
                    "ReferenceNo" = $8,
                    "Narration" = $9,
                    "TotalDebit" = $10,
                    "TotalCredit" = $11,
                    "Status" = $12,
                    "ModifiedDate" = NOW()
                WHERE "VoucherID" = $1
            `, [
                id,
                data.VoucherNo,
                data.VoucherDate,
                data.VoucherType,
                scope.FirmID,
                scope.BranchID,
                scope.FinancialYearID,
                data.ReferenceNo || '',
                data.Narration || '',
                totalDebit,
                totalCredit,
                data.Status || 'Posted'
            ]);

            await client.query(`DELETE FROM "VoucherLines" WHERE "VoucherID" = $1`, [id]);
            for (const line of normalized) {
                await client.query(`
                    INSERT INTO "VoucherLines" ("VoucherID", "LineNo", "AccountID", "DebitAmount", "CreditAmount", "Narration")
                    VALUES ($1, $2, $3, $4, $5, $6)
                `, [id, line.LineNo, line.AccountID, line.DebitAmount, line.CreditAmount, line.Narration]);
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
        const res = await getPool().query(`DELETE FROM "Vouchers" WHERE "VoucherID" = $1`, [id]);
        return res.rowCount > 0;
    }
}

module.exports = VoucherModel;
