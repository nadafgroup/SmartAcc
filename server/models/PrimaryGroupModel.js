const { getPool, toBool } = require('../config/database');

class PrimaryGroupModel {
    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT
                pg."PrimaryGroupID",
                pg."PrimaryGroupCode",
                pg."PrimaryGroupName",
                pg."GroupType",
                pg."NatureOfAccount",
                pg."OpeningBalance",
                pg."IsConfirmed",
                pg."ConfirmedDate",
                pg."IsActive",
                pg."Remarks",
                pg."CreatedBy",
                pg."CreatedDate",
                pg."ModifiedDate"
            FROM "PrimaryGroups" pg
            WHERE pg."IsActive" = TRUE
            ORDER BY pg."PrimaryGroupCode"
        `);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT
                pg."PrimaryGroupID",
                pg."PrimaryGroupCode",
                pg."PrimaryGroupName",
                pg."GroupType",
                pg."NatureOfAccount",
                pg."OpeningBalance",
                pg."IsConfirmed",
                pg."ConfirmedDate",
                pg."IsActive",
                pg."Remarks",
                pg."CreatedBy",
                pg."CreatedDate",
                pg."ModifiedDate"
            FROM "PrimaryGroups" pg
            WHERE pg."PrimaryGroupID" = $1 AND pg."IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }

    static async create(data) {
        try {
            const pool = getPool();
            const result = await pool.query(`
                INSERT INTO "PrimaryGroups" (
                    "PrimaryGroupCode", "PrimaryGroupName",
                    "GroupType", "NatureOfAccount", "OpeningBalance", "IsActive", "Remarks", "CreatedBy", "CreatedDate"
                )
                VALUES ($1, $2, $3, $4, $5, $6, $7, $8, NOW())
                RETURNING "PrimaryGroupID"
            `, [
                data.PrimaryGroupCode,
                data.PrimaryGroupName,
                data.GroupType || null,
                data.NatureOfAccount || null,
                data.OpeningBalance || 0,
                toBool(data.IsActive, true),
                data.Remarks || '',
                data.CreatedBy || 'Admin'
            ]);
            const newId = result.rows[0].PrimaryGroupID;
            return await this.getById(newId);
        } catch (err) {
            if (err.code === '23505') {
                throw new Error('Primary Group Code already exists');
            }
            throw err;
        }
    }

    static async update(id, data) {
        try {
            const pool = getPool();
            await pool.query(`
                UPDATE "PrimaryGroups"
                SET
                    "PrimaryGroupCode" = $2,
                    "PrimaryGroupName" = $3,
                    "GroupType" = $4,
                    "NatureOfAccount" = $5,
                    "OpeningBalance" = $6,
                    "IsActive" = $7,
                    "Remarks" = $8,
                    "ModifiedDate" = NOW()
                WHERE "PrimaryGroupID" = $1
            `, [
                id,
                data.PrimaryGroupCode,
                data.PrimaryGroupName,
                data.GroupType || null,
                data.NatureOfAccount || null,
                data.OpeningBalance || 0,
                toBool(data.IsActive, true),
                data.Remarks || ''
            ]);
            return await this.getById(id);
        } catch (err) {
            if (err.code === '23505') {
                throw new Error('Primary Group Code already exists');
            }
            throw err;
        }
    }

    static async delete(id) {
        const pool = getPool();
        const result = await pool.query(`
            DELETE FROM "PrimaryGroups"
            WHERE "PrimaryGroupID" = $1
        `, [id]);
        if (result.rowCount === 0) {
            throw new Error('Record not found or already deleted');
        }
        return true;
    }

    static async confirm(id) {
        const pool = getPool();
        await pool.query(`
            UPDATE "PrimaryGroups"
            SET
                "IsConfirmed" = TRUE,
                "ConfirmedDate" = NOW(),
                "ModifiedDate" = NOW()
            WHERE "PrimaryGroupID" = $1
        `, [id]);
        return await this.getById(id);
    }

    static async getAccountGroups() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT "GroupID", "GroupName"
            FROM "AccountGroups"
            WHERE "IsActive" = TRUE
            ORDER BY "GroupName"
        `);
        return result.rows;
    }

    static async getAccountInfo() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT "AccountID", "AccountName"
            FROM "AccountInfo"
            WHERE "IsActive" = TRUE
            ORDER BY "AccountName"
        `);
        return result.rows;
    }
}

module.exports = PrimaryGroupModel;
