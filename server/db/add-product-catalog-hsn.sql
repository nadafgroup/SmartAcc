-- =============================================================================
-- BizNex ERP — Complete Product Catalog, HSN/SAC Master & GST Rate History
-- Mirrors dssAgri.NET / UNITED2526:
--   dbo.hsn        -> "HsnMaster"
--   dbo.mst012     -> "Units" (enhanced with UQC, MFMSCode, LegacyUnitCode)
--   dbo.mst013     -> "Manufacturers"
--   dbo.mst015     -> "ProductTechnicals"
--   dbo.mst019     -> "ProductGroups"
--   dbo.mst009     -> "ProductTitles"
--   dbo.mst009_01  -> "ProductTitleGstRates"
--   dbo.mst010     -> "Products" (enhanced with HSNCode, GSTRate, Title/Group/Mfg links)
-- =============================================================================

-- 1. HSN / SAC Master (dbo.hsn)
CREATE TABLE IF NOT EXISTS "HsnMaster" (
    "HsnID"         SERIAL PRIMARY KEY,
    "HSNCode"       VARCHAR(20) NOT NULL UNIQUE,
    "Description"   VARCHAR(250) NOT NULL DEFAULT '',
    "GSTRate"       NUMERIC(6,2) NOT NULL DEFAULT 0,
    "SGSTRate"      NUMERIC(6,2) NOT NULL DEFAULT 0,
    "CGSTRate"      NUMERIC(6,2) NOT NULL DEFAULT 0,
    "IGSTRate"      NUMERIC(6,2) NOT NULL DEFAULT 0,
    "CompGSTRate"   NUMERIC(6,2) NOT NULL DEFAULT 0,
    "CompSGSTRate"  NUMERIC(6,2) NOT NULL DEFAULT 0,
    "CompCGSTRate"  NUMERIC(6,2) NOT NULL DEFAULT 0,
    "CompIGSTRate"  NUMERIC(6,2) NOT NULL DEFAULT 0,
    "IsActive"      BOOLEAN NOT NULL DEFAULT TRUE,
    "CreatedDate"   TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"  TIMESTAMP
);

-- 2. Enhance Units (dbo.mst012)
ALTER TABLE "Units"
    ADD COLUMN IF NOT EXISTS "UQC"            VARCHAR(50) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "MFMSCode"       VARCHAR(50) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "LegacyUnitCode" INTEGER;
CREATE UNIQUE INDEX IF NOT EXISTS "UQ_Units_LegacyUnitCode" ON "Units"("LegacyUnitCode") WHERE "LegacyUnitCode" IS NOT NULL;

-- 3. Manufacturers (dbo.mst013)
CREATE TABLE IF NOT EXISTS "Manufacturers" (
    "MfgID"         SERIAL PRIMARY KEY,
    "MfgCode"       VARCHAR(50) NOT NULL UNIQUE,
    "MfgName"       VARCHAR(240) NOT NULL,
    "Alias"         VARCHAR(100) NOT NULL DEFAULT '',
    "Address"       VARCHAR(300) NOT NULL DEFAULT '',
    "Phone"         VARCHAR(100) NOT NULL DEFAULT '',
    "Email"         VARCHAR(150) NOT NULL DEFAULT '',
    "Website"       VARCHAR(150) NOT NULL DEFAULT '',
    "MFMSCode"      VARCHAR(50) NOT NULL DEFAULT '',
    "IsActive"      BOOLEAN NOT NULL DEFAULT TRUE,
    "CreatedDate"   TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"  TIMESTAMP
);

-- 4. Technical / Content Master (dbo.mst015)
CREATE TABLE IF NOT EXISTS "ProductTechnicals" (
    "TechID"         SERIAL PRIMARY KEY,
    "LegacyTechCode" INTEGER UNIQUE,
    "TechName"       VARCHAR(240) NOT NULL,
    "IsActive"       BOOLEAN NOT NULL DEFAULT TRUE,
    "CreatedDate"    TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"   TIMESTAMP
);

-- 5. Product Groups (dbo.mst019)
CREATE TABLE IF NOT EXISTS "ProductGroups" (
    "GroupID"           SERIAL PRIMARY KEY,
    "LegacyGrpCode"     INTEGER UNIQUE,
    "GroupName"         VARCHAR(120) NOT NULL,
    "Alias"             VARCHAR(20) NOT NULL DEFAULT '',
    "SalesAccountID"    INTEGER REFERENCES "AccountInfo"("AccountID") ON DELETE SET NULL,
    "PurchaseAccountID" INTEGER REFERENCES "AccountInfo"("AccountID") ON DELETE SET NULL,
    "TrSalesAccountID"  INTEGER REFERENCES "AccountInfo"("AccountID") ON DELETE SET NULL,
    "TrPurchaseAccountID" INTEGER REFERENCES "AccountInfo"("AccountID") ON DELETE SET NULL,
    "StockAccountID"    INTEGER REFERENCES "AccountInfo"("AccountID") ON DELETE SET NULL,
    "TrackCFTL"         BOOLEAN NOT NULL DEFAULT FALSE,
    "TrackBatchNo"      BOOLEAN NOT NULL DEFAULT TRUE,
    "TrackExpDate"      BOOLEAN NOT NULL DEFAULT TRUE,
    "GSTRate"           NUMERIC(6,2) NOT NULL DEFAULT 0,
    "CompGSTRate"       NUMERIC(6,2) NOT NULL DEFAULT 0,
    "HSNCode"           VARCHAR(20) NOT NULL DEFAULT '',
    "IsActive"          BOOLEAN NOT NULL DEFAULT TRUE,
    "CreatedDate"       TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"      TIMESTAMP
);

-- 6. Product Titles (dbo.mst009)
CREATE TABLE IF NOT EXISTS "ProductTitles" (
    "TitleID"          SERIAL PRIMARY KEY,
    "LegacyTitleCode"  INTEGER UNIQUE,
    "TitleName"        VARCHAR(220) NOT NULL,
    "GroupID"          INTEGER REFERENCES "ProductGroups"("GroupID") ON DELETE SET NULL,
    "TechID"           INTEGER REFERENCES "ProductTechnicals"("TechID") ON DELETE SET NULL,
    "TechName"         VARCHAR(240) NOT NULL DEFAULT '',
    "HSNCode"          VARCHAR(20) NOT NULL DEFAULT '',
    "GSTRate"          NUMERIC(6,2) NOT NULL DEFAULT 0,
    "SGSTRate"         NUMERIC(6,2) NOT NULL DEFAULT 0,
    "CGSTRate"         NUMERIC(6,2) NOT NULL DEFAULT 0,
    "IGSTRate"         NUMERIC(6,2) NOT NULL DEFAULT 0,
    "VAT"              NUMERIC(6,2) NOT NULL DEFAULT 0,
    "OSTax"            NUMERIC(6,2) NOT NULL DEFAULT 0,
    "IsNegotiable"     BOOLEAN NOT NULL DEFAULT FALSE,
    "IsActive"         BOOLEAN NOT NULL DEFAULT TRUE,
    "CreatedDate"      TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"     TIMESTAMP
);
CREATE INDEX IF NOT EXISTS "IX_ProductTitles_GroupID" ON "ProductTitles"("GroupID");
CREATE INDEX IF NOT EXISTS "IX_ProductTitles_HSNCode" ON "ProductTitles"("HSNCode");

-- 7. Product Title GST Rate History (dbo.mst009_01)
CREATE TABLE IF NOT EXISTS "ProductTitleGstRates" (
    "GstRateID"      SERIAL PRIMARY KEY,
    "TitleID"        INTEGER NOT NULL REFERENCES "ProductTitles"("TitleID") ON DELETE CASCADE,
    "EffectiveDate"  DATE NOT NULL,
    "GSTUnderReg"    VARCHAR(20) NOT NULL DEFAULT 'Regular',
    "GSTRate"        NUMERIC(6,2) NOT NULL DEFAULT 0,
    "IGSTRate"       NUMERIC(6,2) NOT NULL DEFAULT 0,
    "SGSTRate"       NUMERIC(6,2) NOT NULL DEFAULT 0,
    "CGSTRate"       NUMERIC(6,2) NOT NULL DEFAULT 0,
    "TaxType"        INTEGER NOT NULL DEFAULT 0,
    "CreatedDate"    TIMESTAMP NOT NULL DEFAULT NOW(),
    "ModifiedDate"   TIMESTAMP,
    UNIQUE ("TitleID", "EffectiveDate", "GSTUnderReg")
);
CREATE INDEX IF NOT EXISTS "IX_ProductTitleGstRates_Title" ON "ProductTitleGstRates"("TitleID", "EffectiveDate" DESC);

-- 8. Enhance Products (dbo.mst010)
ALTER TABLE "Products"
    ADD COLUMN IF NOT EXISTS "LegacyProdCode" INTEGER,
    ADD COLUMN IF NOT EXISTS "Alias"          VARCHAR(50) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "TitleID"        INTEGER REFERENCES "ProductTitles"("TitleID") ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS "GroupID"        INTEGER REFERENCES "ProductGroups"("GroupID") ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS "MfgID"          INTEGER REFERENCES "Manufacturers"("MfgID") ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS "HSNCode"        VARCHAR(20) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS "GSTRate"        NUMERIC(6,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS "PackUnitID"     INTEGER REFERENCES "Units"("UnitID") ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS "PackSize"       NUMERIC(12,3) NOT NULL DEFAULT 1,
    ADD COLUMN IF NOT EXISTS "StockUnitID"    INTEGER REFERENCES "Units"("UnitID") ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS "StockPack"      NUMERIC(12,3) NOT NULL DEFAULT 1,
    ADD COLUMN IF NOT EXISTS "CaseQty"        INTEGER NOT NULL DEFAULT 1,
    ADD COLUMN IF NOT EXISTS "OrderOn"        VARCHAR(20) NOT NULL DEFAULT 'Case',
    ADD COLUMN IF NOT EXISTS "OrderQty"       INTEGER NOT NULL DEFAULT 1,
    ADD COLUMN IF NOT EXISTS "MinResQty"      INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS "PurchaseRate"   NUMERIC(14,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS "MRP"            NUMERIC(14,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS "WHCreditRate"   NUMERIC(14,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS "WHCashRate"     NUMERIC(14,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS "RLCreditRate"   NUMERIC(14,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS "RLCashRate"     NUMERIC(14,2) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS "MFMSId"         VARCHAR(30) NOT NULL DEFAULT '';

CREATE UNIQUE INDEX IF NOT EXISTS "UQ_Products_LegacyProdCode" ON "Products"("LegacyProdCode") WHERE "LegacyProdCode" IS NOT NULL;
CREATE INDEX IF NOT EXISTS "IX_Products_HSNCode" ON "Products"("HSNCode");
CREATE INDEX IF NOT EXISTS "IX_Products_TitleID" ON "Products"("TitleID");
CREATE INDEX IF NOT EXISTS "IX_Products_GroupID" ON "Products"("GroupID");
CREATE INDEX IF NOT EXISTS "IX_Products_MfgID" ON "Products"("MfgID");

-- 9. Add HSNCode snapshot column on trading line-item tables for accurate GSTR-1 HSN Summary
ALTER TABLE "PurchaseOrderItems"    ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "PurchaseInwardItems"   ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "PurchaseInvoiceItems"  ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "PurchaseReturnItems"   ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "SalesQuotationItems"   ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "SalesOrderItems"       ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "DeliveryChallanItems"  ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "SalesInvoiceItems"     ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "SalesReturnItems"      ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "BranchSaleItems"       ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
ALTER TABLE "BranchPurchaseItems"   ADD COLUMN IF NOT EXISTS "HSNCode" VARCHAR(20) NOT NULL DEFAULT '';
