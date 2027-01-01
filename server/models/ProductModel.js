const { getPool, toBool } = require('../config/database');

class ProductModel {
    static async getAll() {
        const result = await getPool().query(`
            SELECT
                "ProductID",
                "ProductCode",
                "ProductName",
                "Category",
                "Price",
                "StockQuantity",
                "IsActive",
                "Remarks",
                "CreatedAt",
                "UpdatedAt"
            FROM "Products"
            ORDER BY "ProductCode"
        `);
        return result.rows;
    }

    static async getById(id) {
        const result = await getPool().query(`
            SELECT
                "ProductID",
                "ProductCode",
                "ProductName",
                "Category",
                "Price",
                "StockQuantity",
                "IsActive",
                "Remarks",
                "CreatedAt",
                "UpdatedAt"
            FROM "Products"
            WHERE "ProductID" = $1
        `, [id]);
        return result.rows[0];
    }

    static async create(data) {
        const result = await getPool().query(`
            INSERT INTO "Products" (
                "ProductCode",
                "ProductName",
                "Category",
                "Price",
                "StockQuantity",
                "IsActive",
                "Remarks",
                "CreatedAt",
                "UpdatedAt"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, NOW(), NOW())
            RETURNING *
        `, [
            data.ProductCode,
            data.ProductName,
            data.Category,
            data.Price || 0,
            data.StockQuantity || 0,
            toBool(data.IsActive, true),
            data.Remarks || null
        ]);
        return result.rows[0];
    }

    static async update(id, data) {
        const result = await getPool().query(`
            UPDATE "Products"
            SET
                "ProductCode" = $2,
                "ProductName" = $3,
                "Category" = $4,
                "Price" = $5,
                "StockQuantity" = $6,
                "IsActive" = $7,
                "Remarks" = $8,
                "UpdatedAt" = NOW()
            WHERE "ProductID" = $1
            RETURNING *
        `, [
            id,
            data.ProductCode,
            data.ProductName,
            data.Category,
            data.Price,
            data.StockQuantity,
            toBool(data.IsActive, true),
            data.Remarks || null
        ]);
        return result.rows[0];
    }

    static async updateStatus(id, isActive) {
        const result = await getPool().query(`
            UPDATE "Products"
            SET
                "IsActive" = $2,
                "UpdatedAt" = NOW()
            WHERE "ProductID" = $1
            RETURNING *
        `, [id, toBool(isActive, false)]);
        return result.rows[0];
    }

    static async delete(id) {
        await getPool().query(`
            DELETE FROM "Products"
            WHERE "ProductID" = $1
        `, [id]);
        return { success: true };
    }

    static async confirm(id) {
        const pool = getPool();
        const columnCheck = await pool.query(`
            SELECT COUNT(*) AS "hasColumn"
            FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name = 'Products'
              AND column_name = 'IsConfirmed'
        `);

        if (columnCheck.rows[0].hasColumn > 0) {
            const result = await pool.query(`
                UPDATE "Products"
                SET "IsConfirmed" = TRUE, "UpdatedAt" = NOW()
                WHERE "ProductID" = $1
                RETURNING *
            `, [id]);
            return result.rows[0];
        }

        const result = await pool.query(`
            UPDATE "Products"
            SET "UpdatedAt" = NOW()
            WHERE "ProductID" = $1
            RETURNING *
        `, [id]);
        return result.rows[0];
    }
}

module.exports = ProductModel;
