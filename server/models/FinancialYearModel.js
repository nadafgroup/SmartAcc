const { getPool, toBool } = require('../config/database');

class FinancialYearModel {
    static async getAll() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT
                fy."FinancialYearID",
                fy."FirmID",
                f."TradeName" AS "FirmName",
                fy."YearCode",
                fy."YearName",
                fy."StartDate",
                fy."EndDate",
                fy."IsCurrent",
                fy."IsActive",
                fy."Remarks",
                fy."CreatedBy",
                fy."CreatedDate",
                fy."ModifiedDate"
            FROM "FinancialYears" fy
            INNER JOIN "Firms" f ON fy."FirmID" = f."FirmID"
            ORDER BY fy."YearCode" DESC, fy."FirmID"
        `);
        return result.rows;
    }

    static async getById(id) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT
                fy."FinancialYearID",
                fy."FirmID",
                f."TradeName" AS "FirmName",
                fy."YearCode",
                fy."YearName",
                fy."StartDate",
                fy."EndDate",
                fy."IsCurrent",
                fy."IsActive",
                fy."Remarks",
                fy."CreatedBy",
                fy."CreatedDate",
                fy."ModifiedDate"
            FROM "FinancialYears" fy
            INNER JOIN "Firms" f ON fy."FirmID" = f."FirmID"
            WHERE fy."FinancialYearID" = $1
        `, [id]);
        return result.rows[0];
    }

    static async getByFirmId(firmId) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT
                fy."FinancialYearID",
                fy."FirmID",
                f."TradeName" AS "FirmName",
                fy."YearCode",
                fy."YearName",
                fy."StartDate",
                fy."EndDate",
                fy."IsCurrent",
                fy."IsActive",
                fy."Remarks",
                fy."CreatedBy",
                fy."CreatedDate",
                fy."ModifiedDate"
            FROM "FinancialYears" fy
            INNER JOIN "Firms" f ON fy."FirmID" = f."FirmID"
            WHERE fy."FirmID" = $1
            ORDER BY fy."YearCode" DESC
        `, [firmId]);
        return result.rows;
    }

    static async getCurrentByFirmId(firmId) {
        const pool = getPool();
        const result = await pool.query(`
            SELECT
                fy."FinancialYearID",
                fy."FirmID",
                f."TradeName" AS "FirmName",
                fy."YearCode",
                fy."YearName",
                fy."StartDate",
                fy."EndDate",
                fy."IsCurrent",
                fy."IsActive",
                fy."Remarks",
                fy."CreatedBy",
                fy."CreatedDate",
                fy."ModifiedDate"
            FROM "FinancialYears" fy
            INNER JOIN "Firms" f ON fy."FirmID" = f."FirmID"
            WHERE fy."FirmID" = $1 AND fy."IsCurrent" = TRUE AND fy."IsActive" = TRUE
        `, [firmId]);
        return result.rows[0];
    }

    static async create(data) {
        const pool = getPool();
        const isCurrent = toBool(data.IsCurrent, false);

        if (isCurrent) {
            await pool.query(`
                UPDATE "FinancialYears"
                SET "IsCurrent" = FALSE
                WHERE "FirmID" = $1
            `, [data.FirmID]);
        }

        const result = await pool.query(`
            INSERT INTO "FinancialYears" (
                "FirmID", "YearCode", "YearName", "StartDate", "EndDate",
                "IsCurrent", "IsActive", "Remarks", "CreatedBy", "CreatedDate"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, NOW())
            RETURNING "FinancialYearID"
        `, [
            data.FirmID,
            data.YearCode,
            data.YearName,
            data.StartDate,
            data.EndDate,
            isCurrent,
            toBool(data.IsActive, true),
            data.Remarks || null,
            data.CreatedBy || 'Admin'
        ]);

        const newId = result.rows[0].FinancialYearID;
        return await this.getById(newId);
    }

    static async update(id, data) {
        const pool = getPool();
        const isCurrent = toBool(data.IsCurrent, false);

        if (isCurrent) {
            const existing = await this.getById(id);
            if (existing) {
                await pool.query(`
                    UPDATE "FinancialYears"
                    SET "IsCurrent" = FALSE
                    WHERE "FirmID" = $1 AND "FinancialYearID" <> $2
                `, [existing.FirmID, id]);
            }
        }

        await pool.query(`
            UPDATE "FinancialYears"
            SET
                "FirmID" = $2,
                "YearCode" = $3,
                "YearName" = $4,
                "StartDate" = $5,
                "EndDate" = $6,
                "IsCurrent" = $7,
                "IsActive" = $8,
                "Remarks" = $9,
                "ModifiedDate" = NOW()
            WHERE "FinancialYearID" = $1
        `, [
            id,
            data.FirmID,
            data.YearCode,
            data.YearName,
            data.StartDate,
            data.EndDate,
            isCurrent,
            toBool(data.IsActive, true),
            data.Remarks || null
        ]);

        return await this.getById(id);
    }

    static async delete(id) {
        const pool = getPool();
        const result = await pool.query(`
            DELETE FROM "FinancialYears"
            WHERE "FinancialYearID" = $1
        `, [id]);
        return result.rowCount > 0;
    }

    static async getFirmsDropdown() {
        const pool = getPool();
        const result = await pool.query(`
            SELECT "FirmID", "TradeName"
            FROM "Firms"
            WHERE "IsActive" = TRUE
            ORDER BY "TradeName"
        `);
        return result.rows;
    }

    static async confirm(id) {
        const pool = getPool();
        const columnCheck = await pool.query(`
            SELECT COUNT(*) AS "hasColumn"
            FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name = 'FinancialYears'
              AND column_name = 'IsConfirmed'
        `);

        if (columnCheck.rows[0].hasColumn > 0) {
            await pool.query(`
                UPDATE "FinancialYears"
                SET "IsConfirmed" = TRUE, "ModifiedDate" = NOW()
                WHERE "FinancialYearID" = $1
            `, [id]);
        } else {
            await pool.query(`
                UPDATE "FinancialYears"
                SET "ModifiedDate" = NOW()
                WHERE "FinancialYearID" = $1
            `, [id]);
        }
        return await this.getById(id);
    }
}

module.exports = FinancialYearModel;
