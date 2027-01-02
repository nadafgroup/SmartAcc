const { getPool, toBool } = require('../config/database');

class AccountInfoModel {
    static async getAll(filters = {}) {
        const pool = getPool();
        const params = [];
        const conds = [`a."IsActive" = TRUE`];
        if (filters.mgCodes) {
            const codes = String(filters.mgCodes)
                .split(',')
                .map(x => Number(x.trim()))
                .filter(x => Number.isInteger(x) && x > 0);
            if (codes.length > 0) {
                params.push(codes);
                conds.push(`mg."LegacyGrpCode" = ANY($${params.length}::int[])`);
            }
        }
        const result = await pool.query(`
            SELECT a.*,
                   g."GroupName",
                   g."GroupCode",
                   g."GroupType",
                   g."NatureOfAccount",
                   mg."MainGroupID",
                   mg."MainGroupCode",
                   mg."MainGroupName",
                   mg."LegacyGrpCode" AS "mg_code"
            FROM "AccountInfo" a
            LEFT JOIN "AccountGroups" g ON a."GroupID" = g."GroupID"
            LEFT JOIN "MainGroups" mg ON g."MainGroupID" = mg."MainGroupID"
            WHERE ${conds.join(' AND ')}
            ORDER BY
              CASE WHEN mg."LegacyGrpCode" IN (3, 4, 25) THEN 0 ELSE 1 END,
              a."AccountName" ASC
        `, params);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT a.*,
                   g."GroupName",
                   g."GroupCode",
                   g."GroupType",
                   g."NatureOfAccount",
                   mg."MainGroupID",
                   mg."MainGroupCode",
                   mg."MainGroupName",
                   mg."LegacyGrpCode" AS "mg_code"
            FROM "AccountInfo" a
            LEFT JOIN "AccountGroups" g ON a."GroupID" = g."GroupID"
            LEFT JOIN "MainGroups" mg ON g."MainGroupID" = mg."MainGroupID"
            WHERE a."AccountID" = $1 AND a."IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }

    static async create(data) {
        const pool = getPool();
        const result = await pool.query(`
            INSERT INTO "AccountInfo" (
                "AccountCode", "AccountName", "GroupID", "Address", "City", "State",
                "Pincode", "Phone", "Mobile", "Email", "GSTIN", "PAN",
                "OpeningBalance", "BalanceType", "IsActive", "Remarks"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16)
            RETURNING "AccountID"
        `, [
            data.AccountCode,
            data.AccountName,
            data.GroupID,
            data.Address || '',
            data.City || '',
            data.State || '',
            data.Pincode || '',
            data.Phone || '',
            data.Mobile || '',
            data.Email || '',
            data.GSTIN || '',
            data.PAN || '',
            data.OpeningBalance || 0,
            data.BalanceType || 'Dr',
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return result.rows[0];
    }

    static async update(id, data) {
        const pool = getPool();
        await pool.query(`
            UPDATE "AccountInfo"
            SET "AccountCode" = $2,
                "AccountName" = $3,
                "GroupID" = $4,
                "Address" = $5,
                "City" = $6,
                "State" = $7,
                "Pincode" = $8,
                "Phone" = $9,
                "Mobile" = $10,
                "Email" = $11,
                "GSTIN" = $12,
                "PAN" = $13,
                "OpeningBalance" = $14,
                "BalanceType" = $15,
                "IsActive" = $16,
                "Remarks" = $17,
                "ModifiedDate" = NOW()
            WHERE "AccountID" = $1
        `, [
            id,
            data.AccountCode,
            data.AccountName,
            data.GroupID,
            data.Address || '',
            data.City || '',
            data.State || '',
            data.Pincode || '',
            data.Phone || '',
            data.Mobile || '',
            data.Email || '',
            data.GSTIN || '',
            data.PAN || '',
            data.OpeningBalance || 0,
            data.BalanceType || 'Dr',
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return this.getById(id);
    }

    static async delete(id) {
        const pool = getPool();
        await pool.query(`
            DELETE FROM "AccountInfo"
            WHERE "AccountID" = $1
        `, [id]);
        return true;
    }
}

module.exports = AccountInfoModel;
