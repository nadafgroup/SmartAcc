const { getPool, toBool } = require('../config/database');

class StateModel {
    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT * FROM "States"
            WHERE "IsActive" = TRUE
            ORDER BY "StateName"
        `);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT * FROM "States"
            WHERE "StateID" = $1 AND "IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }

    static async create(data) {
        const pool = getPool();
        const result = await pool.query(`
            INSERT INTO "States" (
                "StateCode", "StateName", "OpeningBalance", "IsActive", "Remarks"
            )
            VALUES ($1, $2, $3, $4, $5)
            RETURNING "StateID"
        `, [
            data.StateCode,
            data.StateName,
            data.OpeningBalance || 0,
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return result.rows[0];
    }

    static async update(id, data) {
        const pool = getPool();
        await pool.query(`
            UPDATE "States"
            SET "StateCode" = $2,
                "StateName" = $3,
                "OpeningBalance" = $4,
                "IsActive" = $5,
                "Remarks" = $6,
                "ModifiedDate" = NOW()
            WHERE "StateID" = $1
        `, [
            id,
            data.StateCode,
            data.StateName,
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
                DELETE FROM "States"
                WHERE "StateID" = $1
            `, [id]);
            if (result.rowCount === 0) {
                throw new Error('Record not found or already deleted');
            }
            return true;
        } catch (err) {
            if (err.code === '23503' || (err.message && err.message.toLowerCase().includes('foreign key'))) {
                throw new Error('Cannot delete this State because it has linked District records. Please delete the child records first.');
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
              AND table_name = 'States'
              AND column_name = 'IsConfirmed'
        `);

        if (columnCheck.rows[0].hasColumn > 0) {
            await pool.query(`
                UPDATE "States"
                SET "IsConfirmed" = TRUE, "ModifiedDate" = NOW()
                WHERE "StateID" = $1
            `, [id]);
        } else {
            await pool.query(`
                UPDATE "States"
                SET "ModifiedDate" = NOW()
                WHERE "StateID" = $1
            `, [id]);
        }

        const result = await pool.query(`
            SELECT * FROM "States" WHERE "StateID" = $1 AND "IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }
}

module.exports = StateModel;
