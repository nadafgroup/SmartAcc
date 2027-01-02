const { getPool } = require('../config/database');
const { resolveScope, buildScopeConditions } = require('../utils/requestContext');

class OpeningBalanceModel {
    static async query(sqlString, params = []) {
        const pool = getPool();
        let paramIndex = 0;
        const pgSql = sqlString.replace(/\?/g, () => `$${++paramIndex}`);
        const result = await pool.query(pgSql, params);
        return result.rows;
    }

    static async execute(sqlString, params = []) {
        const pool = getPool();
        let paramIndex = 0;
        const pgSql = sqlString.replace(/\?/g, () => `$${++paramIndex}`);
        return await pool.query(pgSql, params);
    }

    static async getAll() {
        const params = [];
        const conds = buildScopeConditions('ob', params);
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const result = await getPool().query(`
            SELECT
                ob."OpeningBalanceID",
                ob."AccountID",
                ai."AccountCode",
                ai."AccountName",
                ai."GroupID",
                ag."GroupName",
                ob."FirmID",
                ob."BranchID",
                ob."FinancialYearID",
                f."TradeName" AS "FirmName",
                b."Name" AS "BranchName",
                fy."YearCode" AS "YearCode",
                ob."OpeningBalance",
                ob."BalanceType",
                ob."FinancialYear",
                ob."IsPosted",
                ob."PostedDate",
                ob."CreatedDate",
                ob."ModifiedDate"
            FROM opening_balance ob
            INNER JOIN "AccountInfo" ai ON ob."AccountID" = ai."AccountID"
            LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
            LEFT JOIN "Firms" f ON ob."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON ob."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON ob."FinancialYearID" = fy."FinancialYearID"
            ${where}
            ORDER BY ai."AccountCode"
        `, params);
        return result.rows;
    }

    static async getById(id) {
        const result = await getPool().query(`
            SELECT
                ob."OpeningBalanceID",
                ob."AccountID",
                ai."AccountCode",
                ai."AccountName",
                ai."GroupID",
                ag."GroupName",
                ob."FirmID",
                ob."BranchID",
                ob."FinancialYearID",
                f."TradeName" AS "FirmName",
                b."Name" AS "BranchName",
                fy."YearCode" AS "YearCode",
                ob."OpeningBalance",
                ob."BalanceType",
                ob."FinancialYear",
                ob."IsPosted",
                ob."PostedDate",
                ob."CreatedDate",
                ob."ModifiedDate"
            FROM opening_balance ob
            INNER JOIN "AccountInfo" ai ON ob."AccountID" = ai."AccountID"
            LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
            LEFT JOIN "Firms" f ON ob."FirmID" = f."FirmID"
            LEFT JOIN "Branches" b ON ob."BranchID" = b."BranchID"
            LEFT JOIN "FinancialYears" fy ON ob."FinancialYearID" = fy."FinancialYearID"
            WHERE ob."OpeningBalanceID" = $1
        `, [id]);
        return result.rows[0];
    }

    static async getByAccount(accountId) {
        const result = await getPool().query(`
            SELECT
                ob."OpeningBalanceID",
                ob."AccountID",
                ai."AccountCode",
                ai."AccountName",
                ob."OpeningBalance",
                ob."BalanceType",
                ob."FinancialYear",
                ob."IsPosted",
                ob."PostedDate",
                ob."CreatedDate",
                ob."ModifiedDate"
            FROM opening_balance ob
            INNER JOIN "AccountInfo" ai ON ob."AccountID" = ai."AccountID"
            WHERE ob."AccountID" = $1
            ORDER BY ob."CreatedDate" DESC
        `, [accountId]);
        return result.rows;
    }

    static async create(data) {
        const { AccountID, OpeningBalance, BalanceType, FinancialYear } = data;
        const scope = resolveScope(data);
        const result = await getPool().query(`
            INSERT INTO opening_balance (
                "AccountID", "OpeningBalance", "BalanceType", "FinancialYear",
                "FirmID", "BranchID", "FinancialYearID", "IsPosted", "CreatedDate"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, FALSE, NOW())
            RETURNING "OpeningBalanceID" AS id
        `, [AccountID, OpeningBalance, BalanceType, FinancialYear, scope.FirmID, scope.BranchID, scope.FinancialYearID]);

        const newId = result.rows[0]?.id;
        if (newId) {
            return this.getById(newId);
        }
        return null;
    }

    static async update(id, data) {
        const { OpeningBalance, BalanceType, FinancialYear } = data;
        const scope = resolveScope(data);
        const pool = getPool();

        const checkResult = await pool.query(
            `SELECT "IsPosted" FROM opening_balance WHERE "OpeningBalanceID" = $1`,
            [id]
        );
        if (checkResult.rows.length > 0 && checkResult.rows[0].IsPosted) {
            throw new Error('Cannot update a posted opening balance record');
        }

        await pool.query(`
            UPDATE opening_balance
            SET
                "OpeningBalance" = $1,
                "BalanceType" = $2,
                "FinancialYear" = $3,
                "FirmID" = COALESCE($4, "FirmID"),
                "BranchID" = COALESCE($5, "BranchID"),
                "FinancialYearID" = COALESCE($6, "FinancialYearID"),
                "ModifiedDate" = NOW()
            WHERE "OpeningBalanceID" = $7
        `, [OpeningBalance, BalanceType, FinancialYear, scope.FirmID, scope.BranchID, scope.FinancialYearID, id]);

        return await this.getById(id);
    }

    static async delete(id) {
        const pool = getPool();
        const checkResult = await pool.query(
            `SELECT "IsPosted" FROM opening_balance WHERE "OpeningBalanceID" = $1`,
            [id]
        );
        if (checkResult.rows.length > 0 && checkResult.rows[0].IsPosted) {
            throw new Error('Cannot delete a posted opening balance record');
        }
        await pool.query(`DELETE FROM opening_balance WHERE "OpeningBalanceID" = $1`, [id]);
        return true;
    }

    static async post(id) {
        const record = await this.getById(id);
        if (!record) {
            throw new Error('Opening balance record not found');
        }
        if (record.IsPosted) {
            throw new Error('Record is already posted');
        }

        const pool = getPool();
        await pool.query(`
            UPDATE opening_balance
            SET
                "IsPosted" = TRUE,
                "PostedDate" = NOW(),
                "ModifiedDate" = NOW()
            WHERE "OpeningBalanceID" = $1
        `, [id]);

        await pool.query(`
            UPDATE "AccountInfo"
            SET
                "OpeningBalance" = $1,
                "BalanceType" = $2,
                "ModifiedDate" = NOW()
            WHERE "AccountID" = $3
        `, [record.OpeningBalance, record.BalanceType, record.AccountID]);

        return this.getById(id);
    }

    static async confirm(id) {
        const record = await this.getById(id);
        if (!record) {
            throw new Error('Opening balance record not found');
        }
        if (record.IsPosted) {
            throw new Error('Record is already confirmed/posted');
        }
        return this.post(id);
    }

    static async unconfirm(id) {
        const record = await this.getById(id);
        if (!record) {
            throw new Error('Opening balance record not found');
        }
        await getPool().query(`
            UPDATE opening_balance
            SET
                "IsPosted" = FALSE,
                "PostedDate" = NULL,
                "ModifiedDate" = NOW()
            WHERE "OpeningBalanceID" = $1
        `, [id]);
        return this.getById(id);
    }

    static async getAvailableAccounts(financialYear) {
        const result = await getPool().query(`
            SELECT
                ai."AccountID",
                ai."AccountCode",
                ai."AccountName",
                ai."GroupID",
                ag."GroupName",
                ai."OpeningBalance",
                ai."BalanceType"
            FROM "AccountInfo" ai
            LEFT JOIN "AccountGroups" ag ON ai."GroupID" = ag."GroupID"
            WHERE ai."IsActive" = TRUE
              AND ai."AccountID" NOT IN (
                  SELECT "AccountID" FROM opening_balance
                  WHERE "FinancialYear" = $1 AND "IsPosted" = TRUE
              )
            ORDER BY ai."AccountCode"
        `, [financialYear]);
        return result.rows;
    }
}

module.exports = OpeningBalanceModel;
