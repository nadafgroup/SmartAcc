const { getPool, toBool } = require('../config/database');

class PlaceModel {
    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT p.*,
                   t."TalukaName",
                   t."TalukaCode",
                   d."DistrictName",
                   d."DistrictCode",
                   d."StateID",
                   s."StateName"
            FROM "Places" p
            LEFT JOIN "Talukas" t ON p."TalukaID" = t."TalukaID"
            LEFT JOIN "Districts" d ON t."DistrictID" = d."DistrictID"
            LEFT JOIN "States" s ON d."StateID" = s."StateID"
            WHERE p."IsActive" = TRUE
            ORDER BY p."PlaceCode"
        `);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT p.*,
                   t."TalukaName", t."TalukaCode",
                   d."DistrictName", d."DistrictCode"
            FROM "Places" p
            LEFT JOIN "Talukas" t ON p."TalukaID" = t."TalukaID"
            LEFT JOIN "Districts" d ON p."DistrictID" = d."DistrictID"
            WHERE p."PlaceID" = $1 AND p."IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }

    static async create(data) {
        const pool = getPool();
        const result = await pool.query(`
            INSERT INTO "Places" (
                "PlaceCode", "PlaceName", "TalukaID", "DistrictID", "Pincode", "OpeningBalance", "IsActive", "Remarks"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
            RETURNING "PlaceID"
        `, [
            data.PlaceCode,
            data.PlaceName,
            data.TalukaID || null,
            data.DistrictID || null,
            data.Pincode || '',
            data.OpeningBalance || 0,
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return result.rows[0];
    }

    static async update(id, data) {
        const pool = getPool();
        await pool.query(`
            UPDATE "Places"
            SET "PlaceCode" = $2,
                "PlaceName" = $3,
                "TalukaID" = $4,
                "DistrictID" = $5,
                "Pincode" = $6,
                "OpeningBalance" = $7,
                "IsActive" = $8,
                "Remarks" = $9,
                "ModifiedDate" = NOW()
            WHERE "PlaceID" = $1
        `, [
            id,
            data.PlaceCode,
            data.PlaceName,
            data.TalukaID || null,
            data.DistrictID || null,
            data.Pincode || '',
            data.OpeningBalance || 0,
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return this.getById(id);
    }

    static async delete(id) {
        const pool = getPool();
        const result = await pool.query(`
            DELETE FROM "Places"
            WHERE "PlaceID" = $1
        `, [id]);
        if (result.rowCount === 0) {
            throw new Error('Record not found or already deleted');
        }
        return true;
    }

    static async confirm(id) {
        const pool = getPool();
        const columnCheck = await pool.query(`
            SELECT COUNT(*) AS "hasColumn"
            FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name = 'Places'
              AND column_name = 'IsConfirmed'
        `);

        if (columnCheck.rows[0].hasColumn > 0) {
            await pool.query(`
                UPDATE "Places"
                SET "IsConfirmed" = TRUE, "ModifiedDate" = NOW()
                WHERE "PlaceID" = $1
            `, [id]);
        } else {
            await pool.query(`
                UPDATE "Places"
                SET "ModifiedDate" = NOW()
                WHERE "PlaceID" = $1
            `, [id]);
        }

        const result = await pool.query(`
            SELECT * FROM "Places" WHERE "PlaceID" = $1 AND "IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }
}

module.exports = PlaceModel;
