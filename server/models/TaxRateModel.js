const { getPool, toBool } = require('../config/database');

class TaxRateModel {
    static async getAll() {
        const res = await getPool().query(`SELECT * FROM "TaxRates" ORDER BY "RatePercent", "TaxCode"`);
        return res.rows;
    }

    static async getById(id) {
        const res = await getPool().query(`SELECT * FROM "TaxRates" WHERE "TaxID" = $1`, [id]);
        return res.rows[0];
    }

    static async create(data) {
        const rate = Number(data.RatePercent || 0);
        const cgst = data.CGSTPercent !== undefined && data.CGSTPercent !== null && data.CGSTPercent !== '' ? Number(data.CGSTPercent) : rate / 2;
        const sgst = data.SGSTPercent !== undefined && data.SGSTPercent !== null && data.SGSTPercent !== '' ? Number(data.SGSTPercent) : rate / 2;
        const igst = data.IGSTPercent !== undefined && data.IGSTPercent !== null && data.IGSTPercent !== '' ? Number(data.IGSTPercent) : rate;

        const res = await getPool().query(`
            INSERT INTO "TaxRates" ("TaxCode", "TaxName", "RatePercent", "CGSTPercent", "SGSTPercent", "IGSTPercent", "IsActive", "Remarks")
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
            RETURNING *
        `, [
            data.TaxCode,
            data.TaxName,
            rate,
            cgst,
            sgst,
            igst,
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return res.rows[0];
    }

    static async update(id, data) {
        const rate = Number(data.RatePercent || 0);
        const cgst = data.CGSTPercent !== undefined && data.CGSTPercent !== null && data.CGSTPercent !== '' ? Number(data.CGSTPercent) : rate / 2;
        const sgst = data.SGSTPercent !== undefined && data.SGSTPercent !== null && data.SGSTPercent !== '' ? Number(data.SGSTPercent) : rate / 2;
        const igst = data.IGSTPercent !== undefined && data.IGSTPercent !== null && data.IGSTPercent !== '' ? Number(data.IGSTPercent) : rate;

        const res = await getPool().query(`
            UPDATE "TaxRates"
            SET "TaxCode" = $2,
                "TaxName" = $3,
                "RatePercent" = $4,
                "CGSTPercent" = $5,
                "SGSTPercent" = $6,
                "IGSTPercent" = $7,
                "IsActive" = $8,
                "Remarks" = $9,
                "ModifiedDate" = NOW()
            WHERE "TaxID" = $1
            RETURNING *
        `, [
            id,
            data.TaxCode,
            data.TaxName,
            rate,
            cgst,
            sgst,
            igst,
            toBool(data.IsActive, true),
            data.Remarks || ''
        ]);
        return res.rows[0];
    }

    static async delete(id) {
        const res = await getPool().query(`DELETE FROM "TaxRates" WHERE "TaxID" = $1`, [id]);
        return res.rowCount > 0;
    }
}

module.exports = TaxRateModel;
