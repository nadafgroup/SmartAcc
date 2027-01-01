const { getPool, toBool } = require('../config/database');

class BranchModel {
    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT b.*, f."TradeName" AS "FirmName"
            FROM "Branches" b
            LEFT JOIN "Firms" f ON b."FirmID" = f."FirmID"
            WHERE b."IsActive" = TRUE
            ORDER BY b."Code"
        `);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT b.*, f."TradeName" AS "FirmName"
            FROM "Branches" b
            LEFT JOIN "Firms" f ON b."FirmID" = f."FirmID"
            WHERE b."BranchID" = $1 AND b."IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }

    static async getByFirmId(firmId) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT * FROM "Branches"
            WHERE "FirmID" = $1 AND "IsActive" = TRUE
            ORDER BY "Code"
        `, [firmId]);
        return result.rows;
    }

    static async create(data) {
        const pool = getPool();
        const result = await pool.query(`
            INSERT INTO "Branches" (
                "FirmID", "Code", "Name", "Address1", "Address2", "Place", "State", "Pincode",
                "Phone", "Mobile", "Email", "ContactPerson", "IsActive", "CreatedBy"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)
            RETURNING "BranchID"
        `, [
            data.FirmID,
            data.Code,
            data.Name,
            data.Address1 || '',
            data.Address2 || '',
            data.Place || '',
            data.State || '',
            data.Pincode || '',
            data.Phone || '',
            data.Mobile || '',
            data.Email || '',
            data.ContactPerson || '',
            toBool(data.IsActive, true),
            data.CreatedBy || 'System'
        ]);
        return result.rows[0];
    }

    static async update(id, data) {
        const pool = getPool();
        await pool.query(`
            UPDATE "Branches"
            SET "FirmID" = $2,
                "Code" = $3,
                "Name" = $4,
                "Address1" = $5,
                "Address2" = $6,
                "Place" = $7,
                "State" = $8,
                "Pincode" = $9,
                "Phone" = $10,
                "Mobile" = $11,
                "Email" = $12,
                "ContactPerson" = $13,
                "IsActive" = $14,
                "ModifiedDate" = NOW()
            WHERE "BranchID" = $1
        `, [
            id,
            data.FirmID,
            data.Code,
            data.Name,
            data.Address1 || '',
            data.Address2 || '',
            data.Place || '',
            data.State || '',
            data.Pincode || '',
            data.Phone || '',
            data.Mobile || '',
            data.Email || '',
            data.ContactPerson || '',
            toBool(data.IsActive, true)
        ]);
        return this.getById(id);
    }

    static async delete(id) {
        const pool = getPool();
        await pool.query(`
            DELETE FROM "Branches"
            WHERE "BranchID" = $1
        `, [id]);
        return true;
    }

    static async confirm(id) {
        const pool = getPool();
        const columnCheck = await pool.query(`
            SELECT COUNT(*) AS "hasColumn"
            FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name = 'Branches'
              AND column_name = 'IsConfirmed'
        `);

        if (columnCheck.rows[0].hasColumn > 0) {
            await pool.query(`
                UPDATE "Branches"
                SET "IsConfirmed" = TRUE, "ModifiedDate" = NOW()
                WHERE "BranchID" = $1
            `, [id]);
        } else {
            await pool.query(`
                UPDATE "Branches"
                SET "ModifiedDate" = NOW()
                WHERE "BranchID" = $1
            `, [id]);
        }
        return await this.getById(id);
    }
}

module.exports = BranchModel;
