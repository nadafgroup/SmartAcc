const { getPool, toBool } = require('../config/database');

class AccountGroupModel {
    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT g.*,
                   mg."MainGroupName",
                   pg."PrimaryGroupName",
                   COALESCE(mg."MainGroupName", pg."PrimaryGroupName", p."GroupName") AS "ParentGroupName",
                   (SELECT COUNT(*) FROM "AccountInfo" WHERE "GroupID" = g."GroupID") AS "AccountCount"
            FROM "AccountGroups" g
            LEFT JOIN "MainGroups" mg ON g."MainGroupID" = mg."MainGroupID"
            LEFT JOIN "PrimaryGroups" pg ON COALESCE(mg."PrimaryGroupID", g."ParentGroupID") = pg."PrimaryGroupID"
            LEFT JOIN "AccountGroups" p ON g."ParentGroupID" = p."GroupID"
            WHERE g."IsActive" = TRUE
            ORDER BY g."SrNo", g."GroupCode"
        `);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT g.*, mg."MainGroupName", pg."PrimaryGroupName"
            FROM "AccountGroups" g
            LEFT JOIN "MainGroups" mg ON g."MainGroupID" = mg."MainGroupID"
            LEFT JOIN "PrimaryGroups" pg ON COALESCE(mg."PrimaryGroupID", g."ParentGroupID") = pg."PrimaryGroupID"
            WHERE g."GroupID" = $1 AND g."IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }

    static async create(data) {
        const pool = getPool();
        const result = await pool.query(`
            INSERT INTO "AccountGroups" (
                "GroupCode", "GroupName", "MainGroupID", "ParentGroupID", "GroupType",
                "NatureOfAccount", "OpeningBalance", "SrNo", "IsActive", "Remarks"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
            RETURNING "GroupID"
        `, [
            data.GroupCode,
            data.GroupName,
            data.MainGroupID ? Number(data.MainGroupID) : null,
            data.ParentGroupID ? Number(data.ParentGroupID) : null,
            data.GroupType || 'Assets',
            data.NatureOfAccount || 'Debit',
            data.OpeningBalance || 0,
            Number(data.SrNo || 0),
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return this.getById(result.rows[0].GroupID);
    }

    static async update(id, data) {
        const pool = getPool();
        await pool.query(`
            UPDATE "AccountGroups"
            SET "GroupCode" = $2,
                "GroupName" = $3,
                "MainGroupID" = $4,
                "ParentGroupID" = $5,
                "GroupType" = $6,
                "NatureOfAccount" = $7,
                "OpeningBalance" = $8,
                "SrNo" = $9,
                "IsActive" = $10,
                "Remarks" = $11,
                "ModifiedDate" = NOW()
            WHERE "GroupID" = $1
        `, [
            id,
            data.GroupCode,
            data.GroupName,
            data.MainGroupID ? Number(data.MainGroupID) : null,
            data.ParentGroupID ? Number(data.ParentGroupID) : null,
            data.GroupType || 'Assets',
            data.NatureOfAccount || 'Debit',
            data.OpeningBalance || 0,
            Number(data.SrNo || 0),
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return this.getById(id);
    }

    static async delete(id) {
        try {
            const pool = getPool();
            const result = await pool.query(`DELETE FROM "AccountGroups" WHERE "GroupID" = $1`, [id]);
            if (result.rowCount === 0) throw new Error('Record not found or already deleted');
            return true;
        } catch (err) {
            if (err.code === '23503' || (err.message && err.message.toLowerCase().includes('foreign key'))) {
                throw new Error('Cannot delete this Account Group because it has linked Account Ledger records.');
            }
            throw err;
        }
    }

    static async confirm(id) {
        const pool = getPool();
        await pool.query(`UPDATE "AccountGroups" SET "ModifiedDate" = NOW() WHERE "GroupID" = $1`, [id]);
        return this.getById(id);
    }
}

module.exports = AccountGroupModel;
