const { getPool, toBool } = require('../config/database');

class UnitModel {
    static async getAll() {
        const res = await getPool().query(`SELECT * FROM "Units" ORDER BY "UnitCode"`);
        return res.rows;
    }

    static async getById(id) {
        const res = await getPool().query(`SELECT * FROM "Units" WHERE "UnitID" = $1`, [id]);
        return res.rows[0];
    }

    static async create(data) {
        const res = await getPool().query(`
            INSERT INTO "Units" ("UnitCode", "UnitName", "DecimalPlaces", "UQC", "MFMSCode", "IsActive", "Remarks")
            VALUES ($1, $2, $3, $4, $5, $6, $7)
            RETURNING *
        `, [
            data.UnitCode,
            data.UnitName,
            data.DecimalPlaces ?? 2,
            data.UQC || '',
            data.MFMSCode || '',
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return res.rows[0];
    }

    static async update(id, data) {
        const res = await getPool().query(`
            UPDATE "Units"
            SET "UnitCode" = $2,
                "UnitName" = $3,
                "DecimalPlaces" = $4,
                "UQC" = $5,
                "MFMSCode" = $6,
                "IsActive" = $7,
                "Remarks" = $8,
                "ModifiedDate" = NOW()
            WHERE "UnitID" = $1
            RETURNING *
        `, [
            id,
            data.UnitCode,
            data.UnitName,
            data.DecimalPlaces ?? 2,
            data.UQC || '',
            data.MFMSCode || '',
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return res.rows[0];
    }

    static async delete(id) {
        const res = await getPool().query(`DELETE FROM "Units" WHERE "UnitID" = $1`, [id]);
        return res.rowCount > 0;
    }
}

module.exports = UnitModel;
