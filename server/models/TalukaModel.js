const { getPool, toBool } = require('../config/database');

class TalukaModel {
    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT t.*,
                   d."DistrictName",
                   d."DistrictCode",
                   d."StateID",
                   s."StateName",
                   (SELECT COUNT(*) FROM "Places" WHERE "TalukaID" = t."TalukaID" AND "IsActive" = TRUE) AS "PlaceCount"
            FROM "Talukas" t
            LEFT JOIN "Districts" d ON t."DistrictID" = d."DistrictID"
            LEFT JOIN "States" s ON d."StateID" = s."StateID"
            ORDER BY t."TalukaName"
        `);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT t.*, d."DistrictName", d."DistrictCode"
            FROM "Talukas" t
            LEFT JOIN "Districts" d ON t."DistrictID" = d."DistrictID"
            WHERE t."TalukaID" = $1 AND t."IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }

    static async create(data) {
        const pool = getPool();
        const result = await pool.query(`
            INSERT INTO "Talukas" (
                "TalukaCode", "TalukaName", "DistrictID", "OpeningBalance", "IsActive", "Remarks"
            )
            VALUES ($1, $2, $3, $4, $5, $6)
            RETURNING "TalukaID"
        `, [
            data.TalukaCode,
            data.TalukaName,
            data.DistrictID || null,
            data.OpeningBalance || 0,
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return result.rows[0];
    }

    static async update(id, data) {
        const pool = getPool();
        await pool.query(`
            UPDATE "Talukas"
            SET "TalukaCode" = $2,
                "TalukaName" = $3,
                "DistrictID" = $4,
                "OpeningBalance" = $5,
                "IsActive" = $6,
                "Remarks" = $7,
                "ModifiedDate" = NOW()
            WHERE "TalukaID" = $1
        `, [
            id,
            data.TalukaCode,
            data.TalukaName,
            data.DistrictID || null,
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
                DELETE FROM "Talukas"
                WHERE "TalukaID" = $1
            `, [id]);
            if (result.rowCount === 0) {
                throw new Error('Record not found or already deleted');
            }
            return true;
        } catch (err) {
            if (err.code === '23503' || (err.message && err.message.toLowerCase().includes('foreign key'))) {
                throw new Error('Cannot delete this Taluka because it has linked Place records. Please delete the child records first.');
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
              AND table_name = 'Talukas'
              AND column_name = 'IsConfirmed'
        `);

        if (columnCheck.rows[0].hasColumn > 0) {
            await pool.query(`
                UPDATE "Talukas"
                SET "IsConfirmed" = TRUE, "ModifiedDate" = NOW()
                WHERE "TalukaID" = $1
            `, [id]);
        } else {
            await pool.query(`
                UPDATE "Talukas"
                SET "ModifiedDate" = NOW()
                WHERE "TalukaID" = $1
            `, [id]);
        }

        const result = await pool.query(`
            SELECT * FROM "Talukas" WHERE "TalukaID" = $1 AND "IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }
}

module.exports = TalukaModel;
