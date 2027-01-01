const { getPool } = require('../config/database');

async function adjustBatchStock(client, { ProductID, BatchNo, MfgDate = null, ExpiryDate = null, UnitID = null, Rate = 0, QtyDelta = 0 }) {
    const cleanBatch = (BatchNo || '').toString().trim();
    const delta = Number(QtyDelta || 0);
    if (!cleanBatch || delta === 0) return;

    if (delta > 0) {
        await client.query(`
            INSERT INTO "ProductBatches" (
                "ProductID", "BatchNo", "MfgDate", "ExpiryDate", "AvailableQty", "UnitID", "PurchaseRate", "ModifiedDate"
            )
            VALUES ($1, $2, $3, $4, $5, $6, $7, NOW())
            ON CONFLICT ("ProductID", "BatchNo")
            DO UPDATE SET
                "AvailableQty" = "ProductBatches"."AvailableQty" + EXCLUDED."AvailableQty",
                "MfgDate"      = COALESCE(EXCLUDED."MfgDate", "ProductBatches"."MfgDate"),
                "ExpiryDate"   = COALESCE(EXCLUDED."ExpiryDate", "ProductBatches"."ExpiryDate"),
                "UnitID"       = COALESCE(EXCLUDED."UnitID", "ProductBatches"."UnitID"),
                "PurchaseRate" = CASE WHEN EXCLUDED."PurchaseRate" > 0 THEN EXCLUDED."PurchaseRate" ELSE "ProductBatches"."PurchaseRate" END,
                "ModifiedDate" = NOW()
        `, [Number(ProductID), cleanBatch, MfgDate || null, ExpiryDate || null, delta, UnitID ? Number(UnitID) : null, Number(Rate || 0)]);
    } else {
        await client.query(`
            UPDATE "ProductBatches"
            SET "AvailableQty" = GREATEST(0, "AvailableQty" + $1),
                "ModifiedDate" = NOW()
            WHERE "ProductID" = $2 AND "BatchNo" = $3
        `, [delta, Number(ProductID), cleanBatch]);
    }
}

async function getBatches({ productId = null, includeZero = false } = {}) {
    const conds = [];
    const params = [];
    if (productId) {
        params.push(Number(productId));
        conds.push(`b."ProductID" = $${params.length}`);
    }
    if (!includeZero) {
        conds.push(`b."AvailableQty" > 0`);
    }
    const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
    const res = await getPool().query(`
        SELECT b.*,
               p."ProductCode", p."ProductName", u."UnitCode",
               (b."ExpiryDate" IS NOT NULL AND b."ExpiryDate" < CURRENT_DATE) AS "IsExpired",
               (b."ExpiryDate" IS NOT NULL AND b."ExpiryDate" >= CURRENT_DATE AND b."ExpiryDate" <= CURRENT_DATE + INTERVAL '30 days') AS "ExpiringSoon"
        FROM "ProductBatches" b
        INNER JOIN "Products" p ON b."ProductID" = p."ProductID"
        LEFT JOIN "Units" u ON b."UnitID" = u."UnitID"
        ${where}
        ORDER BY p."ProductName", b."ExpiryDate" ASC NULLS LAST, b."BatchNo"
    `, params);
    return res.rows;
}

module.exports = { adjustBatchStock, getBatches };
