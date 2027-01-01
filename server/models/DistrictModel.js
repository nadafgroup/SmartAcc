const { getPool, toBool } = require('../config/database');

class DistrictModel {
    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT d.*,
                   (SELECT COUNT(*) FROM "Talukas" WHERE "DistrictID" = d."DistrictID" AND "IsActive" = TRUE) AS "TalukaCount"
            FROM "Districts" d
            WHERE d."IsActive" = TRUE
            ORDER BY d."DistrictCode"
        `);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT * FROM "Districts"
            WHERE "DistrictID" = $1 AND "IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }

    static async create(data) {
        const pool = getPool();
        const result = await pool.query(`
            INSERT INTO "Districts" (
                "DistrictCode", "DistrictName", "StateID", "OpeningBalance", "IsActive", "Remarks"
            )
            VALUES ($1, $2, $3, $4, $5, $6)
            RETURNING "DistrictID"
        `, [
            data.DistrictCode,
            data.DistrictName,
            data.StateID || null,
            data.OpeningBalance || 0,
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return result.rows[0];
    }

    static async update(id, data) {
        const pool = getPool();
        await pool.query(`
            UPDATE "Districts"
            SET "DistrictCode" = $2,
                "DistrictName" = $3,
                "StateID" = $4,
                "OpeningBalance" = $5,
                "IsActive" = $6,
                "Remarks" = $7,
                "ModifiedDate" = NOW()
            WHERE "DistrictID" = $1
        `, [
            id,
            data.DistrictCode,
            data.DistrictName,
            data.StateID || null,
            data.OpeningBalance || 0,
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return this.getById(id);
    }

    static async delete(id) {
        try {
            const pool = getPool();
            const result = await pool.query(`
                DELETE FROM "Districts"
                WHERE "DistrictID" = $1
            `, [id]);
            if (result.rowCount === 0) {
                throw new Error('Record not found or already deleted');
            }
            return true;
        } catch (err) {
            if (err.code === '23503' || (err.message && err.message.toLowerCase().includes('foreign key'))) {
                throw new Error('Cannot delete this District because it has linked Taluka records. Please delete the child records first.');
            }
            throw err;
        }
    }

    static async confirm(id) {
        const pool = getPool();
        const columnCheck = await pool.query(`
            SELECT COUNT(*) AS "hasColumn"
            FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name = 'Districts'
              AND column_name = 'IsConfirmed'
        `);

        if (columnCheck.rows[0].hasColumn > 0) {
            await pool.query(`
                UPDATE "Districts"
                SET "IsConfirmed" = TRUE, "ModifiedDate" = NOW()
                WHERE "DistrictID" = $1
            `, [id]);
        } else {
            await pool.query(`
                UPDATE "Districts"
                SET "ModifiedDate" = NOW()
                WHERE "DistrictID" = $1
            `, [id]);
        }

        const result = await pool.query(`
            SELECT * FROM "Districts" WHERE "DistrictID" = $1 AND "IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }
}

module.exports = DistrictModel;
