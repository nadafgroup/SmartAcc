const { getPool, toBool } = require('../config/database');

class FirmModel {
    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT * FROM "Firms"
            WHERE "IsActive" = TRUE
            ORDER BY "Code"
        `);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT * FROM "Firms"
            WHERE "FirmID" = $1 AND "IsActive" = TRUE
        `, [id]);
        return result.rows[0];
    }

    static async create(data) {
        const pool = getPool();
        const result = await pool.query(`
            INSERT INTO "Firms" (
                "Code", "TradeName", "LegalName", "Alias", "PanNo", "CINNo", "MSMEId",
                "Jurisdiction", "LandlineNo", "MobileNo", "EmailId", "WebAddress",
                "Address1", "Address2", "Place", "State", "Pincode",
                "IsActive", "CreatedBy"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19)
            RETURNING "FirmID"
        `, [
            data.Code,
            data.TradeName,
            data.LegalName || '',
            data.Alias || '',
            data.PanNo || '',
            data.CINNo || '',
            data.MSMEId || '',
            data.Jurisdiction || '',
            data.LandlineNo || '',
            data.MobileNo || '',
            data.EmailId || '',
            data.WebAddress || '',
            data.Address1 || '',
            data.Address2 || '',
            data.Place || '',
            data.State || '',
            data.Pincode || '',
            toBool(data.IsActive, true),
            data.CreatedBy || 'System'
        ]);
        return result.rows[0];
    }

    static async update(id, data) {
        const pool = getPool();
        await pool.query(`
            UPDATE "Firms"
            SET "Code" = $2,
                "TradeName" = $3,
                "LegalName" = $4,
                "Alias" = $5,
                "PanNo" = $6,
                "CINNo" = $7,
                "MSMEId" = $8,
                "Jurisdiction" = $9,
                "LandlineNo" = $10,
                "MobileNo" = $11,
                "EmailId" = $12,
                "WebAddress" = $13,
                "Address1" = $14,
                "Address2" = $15,
                "Place" = $16,
                "State" = $17,
                "Pincode" = $18,
                "IsActive" = $19,
                "ModifiedDate" = NOW()
            WHERE "FirmID" = $1
        `, [
            id,
            data.Code,
            data.TradeName,
            data.LegalName || '',
            data.Alias || '',
            data.PanNo || '',
            data.CINNo || '',
            data.MSMEId || '',
            data.Jurisdiction || '',
            data.LandlineNo || '',
            data.MobileNo || '',
            data.EmailId || '',
            data.WebAddress || '',
            data.Address1 || '',
            data.Address2 || '',
            data.Place || '',
            data.State || '',
            data.Pincode || '',
            toBool(data.IsActive, true)
        ]);
        return this.getById(id);
    }

    static async delete(id) {
        const pool = getPool();
        await pool.query(`
            DELETE FROM "Firms"
            WHERE "FirmID" = $1
        `, [id]);
        return true;
    }
}

module.exports = FirmModel;
