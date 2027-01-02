const { getPool, toBool } = require('../config/database');

const PRODUCT_SELECT = `
    SELECT
        p."ProductID", p."ProductCode", p."ProductName", p."Category",
        p."Price", p."StockQuantity", p."IsActive", p."Remarks",
        p."CreatedAt", p."UpdatedAt",
        p."Alias", p."TitleID", pt."TitleName",
        p."GroupID", COALESCE(pg."GroupName", p."Category") AS "GroupName",
        p."MfgID", m."MfgName",
        COALESCE(NULLIF(p."HSNCode",''), NULLIF(pt."HSNCode",''), pg."HSNCode", '') AS "HSNCode",
        COALESCE(NULLIF(p."GSTRate", 0), NULLIF(pt."GSTRate", 0), pg."GSTRate", 0) AS "GSTRate",
        p."PackUnitID", pu."UnitCode" AS "PackUnitCode", p."PackSize",
        p."StockUnitID", su."UnitCode" AS "StockUnitCode", p."StockPack",
        p."CaseQty", p."OrderOn", p."OrderQty", p."MinResQty",
        p."PurchaseRate", p."MRP", p."WHCreditRate", p."WHCashRate",
        p."RLCreditRate", p."RLCashRate", p."MFMSId"
    FROM "Products" p
    LEFT JOIN "ProductTitles" pt ON p."TitleID" = pt."TitleID"
    LEFT JOIN "ProductGroups" pg ON COALESCE(p."GroupID", pt."GroupID") = pg."GroupID"
    LEFT JOIN "Manufacturers" m ON p."MfgID" = m."MfgID"
    LEFT JOIN "Units" pu ON p."PackUnitID" = pu."UnitID"
    LEFT JOIN "Units" su ON p."StockUnitID" = su."UnitID"
`;

class ProductModel {
    static async getAll() {
        const result = await getPool().query(`${PRODUCT_SELECT} ORDER BY p."ProductName"`);
        return result.rows;
    }

    static async getById(id) {
        const result = await getPool().query(`${PRODUCT_SELECT} WHERE p."ProductID" = $1`, [id]);
        return result.rows[0];
    }

    static async create(data) {
        const result = await getPool().query(`
            INSERT INTO "Products" (
                "ProductCode", "ProductName", "Category", "Price", "StockQuantity",
                "IsActive", "Remarks",
                "Alias", "TitleID", "GroupID", "MfgID", "HSNCode", "GSTRate",
                "PackUnitID", "PackSize", "StockUnitID", "StockPack", "CaseQty",
                "OrderOn", "OrderQty", "MinResQty", "PurchaseRate", "MRP",
                "WHCreditRate", "WHCashRate", "RLCreditRate", "RLCashRate", "MFMSId",
                "CreatedAt", "UpdatedAt"
            )
            VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22,$23,$24,$25,$26,$27,$28,NOW(),NOW())
            RETURNING "ProductID"
        `, [
            data.ProductCode, data.ProductName, (data.Category || '').slice(0, 50),
            Number(data.Price || 0), Number(data.StockQuantity || 0),
            toBool(data.IsActive, true), data.Remarks || null,
            data.Alias || '', data.TitleID ? Number(data.TitleID) : null,
            data.GroupID ? Number(data.GroupID) : null, data.MfgID ? Number(data.MfgID) : null,
            (data.HSNCode || '').toString().trim(), Number(data.GSTRate || 0),
            data.PackUnitID ? Number(data.PackUnitID) : null, Number(data.PackSize || 1),
            data.StockUnitID ? Number(data.StockUnitID) : null, Number(data.StockPack || 1),
            Number(data.CaseQty || 1), data.OrderOn || 'Case',
            Number(data.OrderQty || 1), Number(data.MinResQty || 0),
            Number(data.PurchaseRate || 0), Number(data.MRP || 0),
            Number(data.WHCreditRate || 0), Number(data.WHCashRate || 0),
            Number(data.RLCreditRate || 0), Number(data.RLCashRate || 0),
            data.MFMSId || ''
        ]);
        return this.getById(result.rows[0].ProductID);
    }

    static async update(id, data) {
        await getPool().query(`
            UPDATE "Products"
            SET
                "ProductCode" = $2, "ProductName" = $3, "Category" = $4,
                "Price" = $5, "StockQuantity" = $6, "IsActive" = $7, "Remarks" = $8,
                "Alias" = $9, "TitleID" = $10, "GroupID" = $11, "MfgID" = $12,
                "HSNCode" = $13, "GSTRate" = $14,
                "PackUnitID" = $15, "PackSize" = $16,
                "StockUnitID" = $17, "StockPack" = $18, "CaseQty" = $19,
                "OrderOn" = $20, "OrderQty" = $21, "MinResQty" = $22,
                "PurchaseRate" = $23, "MRP" = $24,
                "WHCreditRate" = $25, "WHCashRate" = $26,
                "RLCreditRate" = $27, "RLCashRate" = $28, "MFMSId" = $29,
                "UpdatedAt" = NOW()
            WHERE "ProductID" = $1
        `, [
            id, data.ProductCode, data.ProductName, (data.Category || '').slice(0, 50),
            Number(data.Price || 0), Number(data.StockQuantity || 0),
            toBool(data.IsActive, true), data.Remarks || null,
            data.Alias || '', data.TitleID ? Number(data.TitleID) : null,
            data.GroupID ? Number(data.GroupID) : null, data.MfgID ? Number(data.MfgID) : null,
            (data.HSNCode || '').toString().trim(), Number(data.GSTRate || 0),
            data.PackUnitID ? Number(data.PackUnitID) : null, Number(data.PackSize || 1),
            data.StockUnitID ? Number(data.StockUnitID) : null, Number(data.StockPack || 1),
            Number(data.CaseQty || 1), data.OrderOn || 'Case',
            Number(data.OrderQty || 1), Number(data.MinResQty || 0),
            Number(data.PurchaseRate || 0), Number(data.MRP || 0),
            Number(data.WHCreditRate || 0), Number(data.WHCashRate || 0),
            Number(data.RLCreditRate || 0), Number(data.RLCashRate || 0),
            data.MFMSId || ''
        ]);
        return this.getById(id);
    }

    static async updateStatus(id, isActive) {
        const result = await getPool().query(`
            UPDATE "Products" SET "IsActive" = $2, "UpdatedAt" = NOW()
            WHERE "ProductID" = $1 RETURNING *
        `, [id, toBool(isActive, false)]);
        return result.rows[0];
    }

    static async delete(id) {
        await getPool().query(`DELETE FROM "Products" WHERE "ProductID" = $1`, [id]);
        return { success: true };
    }

    static async confirm(id) {
        const result = await getPool().query(`
            UPDATE "Products" SET "IsConfirmed" = TRUE, "UpdatedAt" = NOW()
            WHERE "ProductID" = $1 RETURNING *
        `, [id]);
        return result.rows[0];
    }
}

module.exports = ProductModel;
